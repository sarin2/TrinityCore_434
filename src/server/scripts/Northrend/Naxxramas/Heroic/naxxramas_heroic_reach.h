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

#ifndef NAXXRAMAS_HEROIC_REACH_H
#define NAXXRAMAS_HEROIC_REACH_H

#include "Creature.h"
#include "MotionMaster.h"
#include <algorithm>
#include <array>

namespace Naxxramas::Heroic
{
// The chase can get stuck on its old path, and beside a pillar or a corner a creature stops in front of a victim whom it does not see.
// Nobody may keep it busy at such a place while the raid attacks: the chase starts anew, a victim that still stays out of reach is fetched
class ReachCheck
{
public:
    // The members of a pack stand next to each other, there the place of one of them is the first choice
    explicit ReachCheck(bool isPack = false) : _isPack(isPack) { }

    void Reset()
    {
        _seconds = 0;
        _wasFetched = false;
    }

    // Has to be called once per second
    void Update(Creature* me)
    {
        Unit* victim = me->GetVictim();

        // Some corners and doorways have a crack in the floor, on the way to a victim in there it sinks through it
        if (me->GetPositionZ() < me->GetHomePosition().GetPositionZ() - LowestFloor && !_isPack)
        {
            _seconds = 0;
            me->NearTeleportTo(me->GetHomePosition());
            if (victim && CanBeFetched(victim))
                victim->NearTeleportTo(me->GetHomePosition());
            return;
        }

        if (!victim || me->HasReactState(REACT_PASSIVE) || me->HasUnitState(UNIT_STATE_CONTROLLED | UNIT_STATE_ROOT))
        {
            _seconds = 0;
            return;
        }

        bool const inRange = me->IsWithinMeleeRange(victim);
        bool const isReached = inRange && me->IsWithinLOSInMap(victim);
        if (isReached)
            _wasFetched = false;

        // Whoever makes such a leap has been fetched by another one of the pack
        bool const hasLeapt = victim->GetExactDist2d(_victimPosition) > LeapDistance;
        _victimPosition = victim->GetPosition();

        if (isReached || hasLeapt || HasNewPlace(me))
        {
            _seconds = 0;
            return;
        }

        if (++_seconds < SecondsUntilNewChase)
            return;

        if (inRange)
        {
            // A wall takes the view. No chase changes that, and at its own place it would often not see the victim either
            Fetch(victim, _isPack && !_wasFetched ? GetSafePlace(me) : me->GetHomePosition());
        }
        else if (_seconds == SecondsUntilNewChase)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveChase(victim);
        }
        else if (_seconds >= SecondsUntilFetch)
            Fetch(victim, GetSafePlace(me)); // a point in front of a wall can be outside of the room
    }

private:
    // While he is feared, confused or charmed, the client of a player is not told about a teleport and he would be stuck. It is done as soon as he is free
    static bool CanBeFetched(Unit const* victim)
    {
        return !victim->IsPlayer() || !victim->HasUnitState(UNIT_STATE_CANT_CLIENT_CONTROL);
    }

    // While a creature sinks through a crack there is nothing below it, the victim would fall out of the room
    static Position GetSafePlace(Creature const* me)
    {
        Position place = me->GetPosition();
        me->UpdateGroundPositionZ(place.GetPositionX(), place.GetPositionY(), place.m_positionZ);
        return me->GetPositionZ() - place.GetPositionZ() > CrackDepth ? me->GetHomePosition() : place;
    }

    void Fetch(Unit* victim, Position const& place)
    {
        if (!CanBeFetched(victim))
            return;

        _seconds = 0;
        _wasFetched = true;
        victim->NearTeleportTo(place);
        _victimPosition = place;
    }

    // Whoever leads it through the room brings it to new places. On a broken path it walks back and forth between two of them
    bool HasNewPlace(Creature const* me)
    {
        // Slow ones can be kept at a distance, also on a way where they have been before
        float const distance = std::min(PlaceDistance, me->GetSpeed(MOVE_RUN) * 0.75f);
        for (Position const& place : _places)
            if (me->GetExactDist2d(place) <= distance)
                return false;

        _places[_nextPlace] = me->GetPosition();
        _nextPlace = (_nextPlace + 1) % _places.size();
        return true;
    }

    static constexpr float PlaceDistance = 6.0f;
    static constexpr float LeapDistance = 15.0f;
    static constexpr float LowestFloor = 15.0f;
    static constexpr float CrackDepth = 5.0f;
    static constexpr uint8 SecondsUntilNewChase = 4;
    static constexpr uint8 SecondsUntilFetch = 8;

    std::array<Position, 4> _places;
    Position _victimPosition;
    bool _isPack;
    bool _wasFetched = false;
    uint8 _nextPlace = 0;
    uint8 _seconds = 0;
};

// The same for trash and adds, can be called with every update
class PackReachCheck
{
public:
    void Update(Creature* me, uint32 diff)
    {
        _timer += diff;
        if (_timer < 1000)
            return;

        _timer = 0;
        _reachCheck.Update(me);
    }

private:
    ReachCheck _reachCheck = ReachCheck(true);
    uint32 _timer = 0;
};
}

#endif
