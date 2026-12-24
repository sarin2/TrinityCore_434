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

#ifndef TRINITY_WAYPOINTMOVEMENTGENERATOR_H
#define TRINITY_WAYPOINTMOVEMENTGENERATOR_H

/**
 * @page PathMovementGenerator is used to generate movements
 * of waypoints and flight paths.  Each serves the purpose
 * of generate activities so that it generates updated
 * packets for the players.
 */

#include "DBCStructure.h"
#include "MovementGenerator.h"
#include "MoveSplineInitArgs.h"
#include "PathMovementBase.h"
#include "Timer.h"

class Creature;
struct WaypointNode;
struct WaypointPath;

template<class T>
class WaypointMovementGenerator;

template<>
class WaypointMovementGenerator<Creature> : public MovementGeneratorMedium<Creature, WaypointMovementGenerator<Creature>>, public PathMovementBase<Creature, WaypointPath const*>
{
    public:
        explicit WaypointMovementGenerator(uint32 pathId = 0, bool repeating = true);
        explicit WaypointMovementGenerator(WaypointPath& path, bool repeating = true);

        ~WaypointMovementGenerator() { _path = nullptr; }

        void DoInitialize(Creature*);
        void DoFinalize(Creature*);
        void DoReset(Creature*);
        bool DoUpdate(Creature*, uint32 diff);

        MovementGeneratorType GetMovementGeneratorType() const override { return WAYPOINT_MOTION_TYPE; }
        void UnitSpeedChanged() override { _recalculateSpeed = true; }
        void Pause(uint32 timer = 0) override;
        void Resume(uint32 overrideTimer = 0) override;
        bool GetResetPosition(Unit*, float& x, float& y, float& z) override;

    private:
        void ProcessWaypointArrival(Creature*, WaypointNode const&);
        void StartMove(Creature*, bool relaunch = false);
        bool IsPassThroughNode(Creature*, uint32 nodeIndex, Movement::PointsArray const& path) const;
        bool IsRunningOwnSpline(Creature const*) const;
        bool AppendRemainingPath(Creature const*, Movement::PointsArray& path) const;
        void UpdateJoinTime(Creature const*);
        bool IsAllowedToMove(Creature*) const;
        void UpdateWaypointState(Creature*, WaypointNode const&);

        uint32 _lastSplineId;
        std::vector<int32> _splineNodes;    // Path index of every node the running spline still has to reach, the first one belongs to the current node
        uint32 _splineMoveType;
        uint32 _splineMovementFlags;
        int32 _joinTime;                    // Remaining time of the running spline at which the next one takes over, negative when the spline ends in a stop
        bool _splineContinues;              // The last node of the running spline is passed without a stop
        uint32 _pathId;
        int32 _waypointDelay;
        Optional<int32> _pauseTime;
        bool _waypointReached;

        bool _recalculateSpeed;
        bool _repeating;
        bool _loadedFromDB;
        bool _stalled;
        bool _hasBeenStalled;
        bool _done;
};

#endif
