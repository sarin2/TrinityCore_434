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

#ifndef NAXXRAMAS_MILITARY_HEROIC_H
#define NAXXRAMAS_MILITARY_HEROIC_H

#include "Creature.h"
#include "MotionMaster.h"

namespace Naxxramas::Heroic
{
// A chase can get stuck on its old path when the victim leaps over a longer distance. After some seconds in one place it starts anew.
// Unlike the bosses (ReachCheck) the lesser creatures do not fetch their victim, they can be kept away with roots and slows
class ChaseCheck
{
public:
    explicit ChaseCheck(Creature* owner) : _owner(owner), _timer(CheckInterval), _seconds(0) { }

    void Reset()
    {
        _timer = CheckInterval;
        _seconds = 0;
    }

    void Update(uint32 diff)
    {
        _timer -= int32(diff);
        if (_timer > 0)
            return;

        _timer = CheckInterval;

        Unit* victim = _owner->GetVictim();
        if (!victim || _owner->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_NOT_MOVE | UNIT_STATE_LOST_CONTROL)
            || (_owner->IsWithinMeleeRange(victim) && _owner->IsWithinLOSInMap(victim)) || _owner->GetExactDist2d(_position) > MovedDistance)
        {
            _position = _owner->GetPosition();
            _seconds = 0;
            return;
        }

        if (++_seconds < SecondsUntilNewChase)
            return;

        _seconds = 0;
        _owner->GetMotionMaster()->Clear();
        _owner->GetMotionMaster()->MoveChase(victim);
    }

private:
    static constexpr int32 CheckInterval        = 1000;
    static constexpr float MovedDistance        = 6.0f;
    static constexpr uint8 SecondsUntilNewChase = 4;

    Creature* _owner;
    Position _position;
    int32 _timer;
    uint8 _seconds;
};
}

#endif
