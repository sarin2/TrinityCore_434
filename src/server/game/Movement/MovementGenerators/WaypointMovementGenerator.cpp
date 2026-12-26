/*
 * This file is part of the TrinityCore Project. See AUTHORS file for Copyright information
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#include "WaypointMovementGenerator.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "G3DPosition.hpp"
#include "Log.h"
#include "Map.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "ObjectMgr.h"
#include "PathGenerator.h"
#include "Transport.h"
#include "WaypointManager.h"
#include <algorithm>

namespace
{
    // Nodes without a stop are joined into one spline until it has this length. The next spline takes over before the end is reached
    constexpr float JoinedPathLength = 100.0f;
    constexpr size_t JoinedPathMaxNodes = 20;

    // MoveSplineInitArgs::Validate rejects points which are closer to each other
    constexpr float MinPointDistance = 0.1f;

    // Generated points next to a node leave no room to round the corner
    constexpr float MinGeneratedPointDistance = 2.0f;

    // Movement flags which select the speed and the kind of the spline
    constexpr uint32 SplineMovementFlags = MOVEMENTFLAG_SWIMMING | MOVEMENTFLAG_FLYING | MOVEMENTFLAG_CAN_FLY | MOVEMENTFLAG_DISABLE_GRAVITY;

    // Creatures which turn back walk up to the node and turn around there (150 degrees)
    constexpr float TurnBackCosine = -0.866f;

    // Appends the way from the end of the path to the node
    void AppendPathToNode(Creature* creature, WaypointNode const& node, Movement::PointsArray& path)
    {
        Movement::PointsArray points;
        float minDistance = MinPointDistance;

        if (!node.SplinePoints.empty())
        {
            points = node.SplinePoints;
            points.emplace_back(node.X, node.Y, node.Z);
        }
        else
        {
            PathGenerator generator(creature);
            if (generator.CalculatePath(path.back(), G3D::Vector3(node.X, node.Y, node.Z)) && !(generator.GetPathType() & PATHFIND_NOPATH))
            {
                points.assign(generator.GetPath().begin() + 1, generator.GetPath().end());
                minDistance = MinGeneratedPointDistance;
            }
            else
                points.emplace_back(node.X, node.Y, node.Z);
        }

        G3D::Vector3 const end = points.back();
        points.pop_back();

        for (G3D::Vector3 const& point : points)
            if ((point - path.back()).length() >= minDistance && (end - point).length() >= minDistance)
                path.push_back(point);

        if ((end - path.back()).length() >= MinPointDistance)
            path.push_back(end);
    }

    /*
        The catmullrom curve of flying creatures swings out wide around a node between long distances and turns a loop when a short distance is followed by a long one.
        Additional points on the straight line between two points keep the curve close to the nodes.
    */
    void AddCurveSupportPoints(Movement::PointsArray& path, std::vector<int32>& nodeIndices)
    {
        struct CurvePoint
        {
            G3D::Vector3 Position;
            int32 PathIndex;        // -1 for added points
        };

        constexpr float MaxCurveDistance = 10.0f;
        constexpr float MaxDistanceRatio = 3.0f;

        std::vector<CurvePoint> points;
        points.reserve(path.size());
        for (size_t i = 0; i < path.size(); ++i)
            points.push_back({ path[i], int32(i) });

        // The distances may grow only slowly in both directions
        for (uint8 direction = 0; direction < 2; ++direction)
        {
            std::vector<CurvePoint> result;
            result.reserve(points.size() * 2);
            for (CurvePoint const& point : points)
            {
                while (result.size() > 1)
                {
                    CurvePoint const& last = result.back();
                    float previousDistance = (last.Position - result[result.size() - 2].Position).length();
                    if (last.PathIndex >= 0)
                        previousDistance = std::min(previousDistance, MaxCurveDistance);

                    G3D::Vector3 const line = point.Position - last.Position;
                    float const distance = line.length();
                    if (distance <= previousDistance * MaxDistanceRatio)
                        break;

                    result.push_back({ last.Position + line * (previousDistance * 2.0f / distance), -1 });
                }
                result.push_back(point);
            }
            std::reverse(result.begin(), result.end());
            points = std::move(result);
        }

        std::vector<int32> newIndices(path.size());
        path.clear();
        for (CurvePoint const& point : points)
        {
            if (point.PathIndex >= 0)
                newIndices[point.PathIndex] = int32(path.size());
            path.push_back(point.Position);
        }

        for (int32& index : nodeIndices)
            index = newIndices[index];
    }
}

WaypointMovementGenerator<Creature>::WaypointMovementGenerator(uint32 pathId, bool repeating) : _lastSplineId(0), _splineMoveType(0), _splineMovementFlags(0), _joinTime(-1), _splineContinues(false), _pathId(pathId), _waypointDelay(0),
    _waypointReached(true), _recalculateSpeed(false), _repeating(repeating), _loadedFromDB(true), _stalled(false), _hasBeenStalled(false), _done(false)
{
}

WaypointMovementGenerator<Creature>::WaypointMovementGenerator(WaypointPath& path, bool repeating) : _lastSplineId(0), _splineMoveType(0), _splineMovementFlags(0), _joinTime(-1), _splineContinues(false), _pathId(0), _waypointDelay(0),
    _waypointReached(true), _recalculateSpeed(false), _repeating(repeating), _loadedFromDB(false), _stalled(false), _hasBeenStalled(false), _done(false)
{
    _path = &path;
}

void WaypointMovementGenerator<Creature>::DoInitialize(Creature* creature)
{
    _done = false;

    if (_loadedFromDB)
    {
        if (!_pathId)
            _pathId = creature->GetWaypointPath();

        _path = sWaypointMgr->GetPath(_pathId);
    }

    if (!_path)
    {
        // No path id found for entry
        TC_LOG_ERROR("sql.sql", "WaypointMovementGenerator::DoInitialize: creature %s (Entry: %u GUID: %u DB GUID: %u) doesn't have waypoint path id: %u", creature->GetName().c_str(), creature->GetEntry(), creature->GetGUID().GetCounter(), creature->GetSpawnId(), _pathId);
        return;
    }

    // Determine our first waypoint that we want to approach.
    if (CreatureData const* creatureData = creature->GetCreatureData())
    {
        if (_path->Nodes.size() > creatureData->currentwaypoint)
        {
            creature->UpdateCurrentWaypointInfo(creatureData->currentwaypoint, _path->Id);
            _currentNode = creatureData->currentwaypoint;
        }
    }

    // inform AI
    if (CreatureAI* AI = creature->AI())
        AI->WaypointPathStarted(_path->Id);
}

void WaypointMovementGenerator<Creature>::DoFinalize(Creature* creature)
{
    // Do not run through all the remaining nodes of the spline when nothing else moves the creature
    if (_splineNodes.size() > 1 && IsRunningOwnSpline(creature))
        creature->StopMoving();

    creature->ClearUnitState(UNIT_STATE_ROAMING | UNIT_STATE_ROAMING_MOVE);
    creature->SetWalk(false);
}

void WaypointMovementGenerator<Creature>::DoReset(Creature* creature)
{
    // We did not reach our last waypoint before reset, treat this scenario as resuming movement.
    if (!_done && !_waypointReached)
        _hasBeenStalled = true;
    else if (_done)
    {
        // mimic IdleMovementGenerator
        if (!creature->IsStopped())
            creature->StopMoving();
    }
}

inline void UpdateHomePosition(Creature* creature, WaypointNode const& waypointNode)
{
    float x = waypointNode.X;
    float y = waypointNode.Y;
    float z = waypointNode.Z;
    float o = creature->GetOrientation();

    if (!creature->GetTransGUID().IsEmpty())
        creature->SetHomePosition(x, y, z, o);
    else
    {
        if (TransportBase* trans = creature->GetTransport())
        {
            o -= trans->GetTransportOrientation();
            creature->SetTransportHomePosition(x, y, z, o);
            trans->CalculatePassengerPosition(x, y, z, &o);
            creature->SetHomePosition(x, y, z, o);
        }
    }
}

void WaypointMovementGenerator<Creature>::ProcessWaypointArrival(Creature* creature, WaypointNode const& waypoint)
{
    if (_waypointReached)
        return;

    if (waypoint.Delay > 0)
    {
        creature->ClearUnitState(UNIT_STATE_ROAMING_MOVE);
        _waypointDelay = waypoint.Delay;
    }

    // Check if the waypoint path has reached its end and may not repeat. Inform AI.
    if ((_currentNode == _path->Nodes.size() - 1) && !_repeating && !_done)
    {
        _done = true;
        creature->UpdateCurrentWaypointInfo(0, 0);

        // Inform the AI that the path has ended.
        if (CreatureAI* AI = creature->AI())
            AI->WaypointPathEnded(waypoint.Id, _path->Id);
    }

    UpdateHomePosition(creature, waypoint);

    if (waypoint.EventId && urand(0, 99) < waypoint.EventChance)
    {
        TC_LOG_DEBUG("maps.script", "Creature movement start script %u at point %u for %s.", waypoint.EventId, _currentNode, creature->GetGUID().ToString().c_str());
        creature->ClearUnitState(UNIT_STATE_ROAMING_MOVE);
        creature->GetMap()->ScriptsStart(sWaypointScripts, waypoint.EventId, creature, nullptr);
    }

    creature->UpdateCurrentWaypointInfo(waypoint.Id, _path->Id);

    // inform AI
    if (CreatureAI* AI = creature->AI())
    {
        AI->MovementInform(WAYPOINT_MOTION_TYPE, _currentNode);
        AI->WaypointReached(waypoint.Id, _path->Id);
    }

    _waypointReached = true;

    // All hooks called and infos updated. Time to increment the waypoint node id
    if (!_path || _path->Nodes.empty()) // ensure that the path has not been changed in one of the hooks.
        return;

    _currentNode = (_currentNode + 1) % _path->Nodes.size();

    // One of the hooks has started another movement or another path
    if (creature->GetMotionMaster()->topOrNull() != this)
        return;

    // The spline does not end here but leads on to the next node
    if (_splineNodes.size() > 1 && IsRunningOwnSpline(creature))
    {
        if (!IsAllowedToMove(creature) || (creature->IsFormationLeader() && !creature->IsFormationLeaderMoveAllowed()))
        {
            creature->StopMoving();
            return;
        }

        _splineNodes.erase(_splineNodes.begin());

        // A change of the speed needs a new spline, it is launched from here
        WaypointNode const& nextWaypoint = _path->Nodes[_currentNode];
        if (nextWaypoint.MoveType == _splineMoveType && (creature->GetUnitMovementFlags() & SplineMovementFlags) == _splineMovementFlags)
        {
            _waypointReached = false;
            UpdateJoinTime(creature);

            if (CreatureAI* AI = creature->AI())
                AI->WaypointStarted(nextWaypoint.Id, _path->Id);
        }
    }
}

bool WaypointMovementGenerator<Creature>::IsRunningOwnSpline(Creature const* creature) const
{
    return !creature->movespline->Finalized() && creature->movespline->GetId() == _lastSplineId;
}

// Appends the points of the running spline which lead to the current node. Starting over on the way to a node would lead back to the first of its spline points
bool WaypointMovementGenerator<Creature>::AppendRemainingPath(Creature const* creature, Movement::PointsArray& path) const
{
    if (_splineNodes.empty() || !IsRunningOwnSpline(creature))
        return false;

    Movement::MoveSpline::MySpline const& spline = creature->movespline->_Spline();
    int32 const nodeIndex = spline.first() + _splineNodes.front();
    if (nodeIndex > spline.last() || creature->movespline->_currentSplineIdx() >= nodeIndex)
        return false;

    for (int32 i = creature->movespline->_currentSplineIdx() + 1; i <= nodeIndex; ++i)
        if ((spline.getPoint(i) - path.back()).length() >= MinPointDistance)
            path.push_back(spline.getPoint(i));

    return true;
}

// The next spline has to take over on the way to the last node, otherwise the creature would stop there
void WaypointMovementGenerator<Creature>::UpdateJoinTime(Creature const* creature)
{
    _joinTime = -1;
    if (_splineContinues && _splineNodes.size() == 1 && IsRunningOwnSpline(creature))
        _joinTime = std::min(creature->movespline->timeRemaining() / 2, int32(JoinedPathLength / 2.0f / creature->movespline->Velocity() * 1000.0f));
}

bool WaypointMovementGenerator<Creature>::IsPassThroughNode(Creature* creature, uint32 nodeIndex, Movement::PointsArray const& path) const
{
    // The end of the path
    if (!_repeating && nodeIndex + 1 >= _path->Nodes.size())
        return false;

    // Waypoints on transports are offsets, there is no path between them that could be generated
    if (!creature->GetTransGUID().IsEmpty())
        return false;

    WaypointNode const& node = _path->Nodes[nodeIndex];
    WaypointNode const& nextNode = _path->Nodes[(nodeIndex + 1) % _path->Nodes.size()];
    if (node.Delay || node.EventId)
        return false;

    // Everything that is set for a whole spline has to be the same on both sides
    if (node.MoveType > WAYPOINT_MOVE_TYPE_RUN || nextNode.MoveType != node.MoveType || nextNode.Velocity != node.Velocity)
        return false;

    // There is no navigation mesh yet for the way to the next node, it would lead through the air or through the ground
    if (!creature->GetMap()->IsGridLoaded(nextNode.X, nextNode.Y))
        return false;

    if (path.size() > 1)
    {
        G3D::Vector3 const arrival = path.back() - path[path.size() - 2];
        G3D::Vector3 const departure = G3D::Vector3(nextNode.X, nextNode.Y, nextNode.Z) - path.back();
        if (arrival.dot(departure) < arrival.length() * departure.length() * TurnBackCosine)
            return false;
    }

    // Reactions of the AI are expected to happen at the node and not on the way to the next one
    if (!node.SmoothTransition)
        if (CreatureAI const* AI = creature->AI())
            if (AI->HasWaypointEvent(node.Id, _path->Id))
                return false;

    return true;
}

void WaypointMovementGenerator<Creature>::StartMove(Creature* creature, bool relaunch /*= false*/)
{
    // Formation checks. Do not launch a new spline when one of our formation members is currently in combat.
    if (!relaunch)
    {
        if (!IsAllowedToMove(creature) || (creature->IsFormationLeader() && !creature->IsFormationLeaderMoveAllowed()))
        {
            _waypointDelay = 1000;
            return;
        }
    }

    // The running spline is only extended on the way to its last node, the speed changes at the nodes
    bool const isExtension = relaunch && !_waypointReached && !_recalculateSpeed && !_hasBeenStalled && IsRunningOwnSpline(creature);

    // Step two: node selection is done, build spline data
    creature->AddUnitState(UNIT_STATE_ROAMING_MOVE);
    WaypointNode const& waypoint = _path->Nodes.at(_currentNode);
    bool const useTransportPath = !creature->GetTransGUID().IsEmpty();

    Movement::MoveSplineInit init(creature);
    //! If the creature is on transport, we assume waypoints set in DB are already transport offsets
    if (useTransportPath)
        init.DisableTransportPathTransformations();

    uint32 lastNode = _currentNode;
    bool hasDatabaseSplinePoints = !waypoint.SplinePoints.empty();
    _splineContinues = false;

    if (useTransportPath && !hasDatabaseSplinePoints)
    {
        _splineNodes.clear();
        init.MoveTo(waypoint.X, waypoint.Y, waypoint.Z);
        _splineNodes.push_back(int32(init.Path().size()) - 1);
    }
    else
    {
        // Join the nodes up to the next stop into one spline. The creature does not halt at the nodes in between and the client is able to round the corners
        Movement::PointsArray& path = init.Path();
        path.push_back(PositionToVector3(creature->GetPosition()));
        bool hasPathToNode = !useTransportPath && !_waypointReached && AppendRemainingPath(creature, path);
        _splineNodes.clear();

        float length = 0.0f;
        while (true)
        {
            size_t const start = hasPathToNode ? 1 : path.size();
            if (!hasPathToNode)
                AppendPathToNode(creature, _path->Nodes[lastNode], path);
            hasPathToNode = false;

            for (size_t i = start; i < path.size(); ++i)
                length += (path[i] - path[i - 1]).length();

            _splineNodes.push_back(int32(path.size()) - 1);
            if (!IsPassThroughNode(creature, lastNode, path))
                break;

            if (length >= JoinedPathLength || _splineNodes.size() >= JoinedPathMaxNodes)
            {
                _splineContinues = true;
                break;
            }

            lastNode = (lastNode + 1) % _path->Nodes.size();
            hasDatabaseSplinePoints = hasDatabaseSplinePoints || !_path->Nodes[lastNode].SplinePoints.empty();
        }

        // The creature is already there
        if (path.size() == 1)
            path.push_back(path.front());
    }

    WaypointNode const& lastWaypoint = _path->Nodes[lastNode];
    if (lastWaypoint.Orientation.has_value() && lastWaypoint.Delay > 0)
        init.SetFacing(*lastWaypoint.Orientation);

    switch (waypoint.MoveType)
    {
        case WAYPOINT_MOVE_TYPE_LAND:
            init.SetAnimation(AnimTier::Ground);
            break;
        case WAYPOINT_MOVE_TYPE_TAKEOFF:
            init.SetAnimation(AnimTier::Hover);
            break;
        case WAYPOINT_MOVE_TYPE_RUN:
            init.SetWalk(false);
            break;
        case WAYPOINT_MOVE_TYPE_WALK:
            init.SetWalk(true);
            break;
        default:
            break;
    }

    if (creature->CanFly())
    {
        if (!hasDatabaseSplinePoints)
            AddCurveSupportPoints(init.Path(), _splineNodes);

        init.SetFly();
        init.SetSmooth();
        init.SetUncompressed();
    }

    if (waypoint.Velocity > 0.f)
        init.SetVelocity(waypoint.Velocity);
    else if (isExtension)
        init.SetVelocity(creature->movespline->Velocity());

    // Do not try again with every update when the path is invalid
    if (init.Launch() > 0)
        _lastSplineId = creature->movespline->GetId();
    else
        _waypointDelay = 1000;

    _splineMoveType = waypoint.MoveType;
    if (!isExtension)
        _splineMovementFlags = creature->GetUnitMovementFlags() & SplineMovementFlags;
    UpdateJoinTime(creature);

    // Inform formation
    creature->SignalFormationMovement();

    // Inform AI
    if (!relaunch)
        if (CreatureAI* AI = creature->AI())
            AI->WaypointStarted(waypoint.Id, _path->Id);

    _waypointReached = false;
    _recalculateSpeed = false;
    _hasBeenStalled = false;
}

bool WaypointMovementGenerator<Creature>::DoUpdate(Creature* creature, uint32 diff)
{
    if (!creature || !creature->IsAlive())
        return true;

    if (_done || !_path || _path->Nodes.empty())
        return true;

    // The path has been reloaded with less nodes
    if (_currentNode >= _path->Nodes.size())
        _currentNode = 0;

    // Basic movement check: if the creature's waypoint movement is paused or if it's rooted or casting a non-movement spell, stop movement
    if (!IsAllowedToMove(creature) && !creature->movespline->Finalized())
    {
        creature->StopMoving();
        _lastSplineId = 0;
        if (!_waypointReached)
            _hasBeenStalled = true;
    }

    // Something else has stopped the creature on its way, for example a stun
    if (!_waypointReached && creature->movespline->Finalized() && creature->movespline->GetId() != _lastSplineId)
        _hasBeenStalled = true;

    WaypointNode const& waypoint = _path->Nodes.at(_currentNode);

    // Set home position to current position.
    if (!creature->movespline->Finalized())
        if (creature->GetTransGUID().IsEmpty())
            creature->SetHomePosition(creature->GetPosition());

    UpdateWaypointState(creature, waypoint);

    // The AI has stopped the path at the node which has been reached (SmartAI empties its path then) or has started another movement
    if (creature->GetMotionMaster()->topOrNull() != this || _path->Nodes.empty())
        return true;

    // Process movement preventing timers
    if (_waypointDelay > 0)
    {
        _waypointDelay -= diff;
        if (_waypointDelay > 0)
            return true;
    }

    if (_pauseTime.has_value())
    {
        *_pauseTime -= diff;
        if (*_pauseTime > 0)
            return true;
        else
            _pauseTime.reset();
    }

    // Timers are ready, let's try to move
    if (IsAllowedToMove(creature) && (_waypointReached || _recalculateSpeed || _hasBeenStalled))
        StartMove(creature, _recalculateSpeed || _hasBeenStalled);
    else if (_joinTime >= 0 && IsRunningOwnSpline(creature) && creature->movespline->timeRemaining() <= _joinTime
        && IsAllowedToMove(creature) && (!creature->IsFormationLeader() || creature->IsFormationLeaderMoveAllowed()))
        StartMove(creature, true);

    return true;
}

void WaypointMovementGenerator<Creature>::Pause(uint32 timer /*= 0*/)
{
    _stalled = timer ? false : true;
    _hasBeenStalled = !_waypointReached;
    _pauseTime = timer;
}

void WaypointMovementGenerator<Creature>::Resume(uint32 overrideTimer /*= 0*/)
{
    _hasBeenStalled = !_waypointReached;
    _stalled = false;
    if (overrideTimer)
        _pauseTime = overrideTimer;
}

bool WaypointMovementGenerator<Creature>::GetResetPosition(Unit* /*owner*/, float& x, float& y, float& z)
{
    // prevent a crash at empty waypoint path.
    if (!_path || _path->Nodes.empty())
        return false;

    // The path may have been reloaded with less nodes while the creature was busy with something else
    WaypointNode const& waypoint = _path->Nodes[_currentNode < _path->Nodes.size() ? _currentNode : 0];

    x = waypoint.X;
    y = waypoint.Y;
    z = waypoint.Z;
    return true;
}

bool WaypointMovementGenerator<Creature>::IsAllowedToMove(Creature* creature) const
{
    if (_stalled || _done)
        return false;

    if (_pauseTime.has_value())
        return false;

    if (creature->HasUnitState(UNIT_STATE_NOT_MOVE) || creature->IsMovementPreventedByCasting())
        return false;

    return true;
}

void WaypointMovementGenerator<Creature>::UpdateWaypointState(Creature* creature, WaypointNode const& waypointNode)
{
    if (creature->movespline->GetId() != _lastSplineId)
        return;

    if (creature->movespline->Finalized() || (!_splineNodes.empty() && creature->movespline->currentPathIdx() >= _splineNodes.front()))
        ProcessWaypointArrival(creature, WaypointNode(waypointNode)); // a copy, the hooks may empty or replace the path which holds the node
}
