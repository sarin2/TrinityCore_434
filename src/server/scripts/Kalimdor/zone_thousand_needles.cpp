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

#include "ScriptMgr.h"
#include "Map.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Vehicle.h"

namespace ThousandNeedles
{
enum RiverBoat
{
    ZONE_THOUSAND_NEEDLES = 400
};

// 40854 - River Boat, called with the item 55121
struct npc_thousand_needles_river_boat : public NullCreatureAI
{
    npc_thousand_needles_river_boat(Creature* creature) : NullCreatureAI(creature), _checkTimer(1000), _secondsAshore(0), _secondsAlone(0) { }

    static constexpr uint32 MAX_SECONDS_ASHORE = 3;
    static constexpr uint32 MAX_SECONDS_ALONE = 5;
    static constexpr float MAX_WATER_DISTANCE = 4.0f;

    void InitializeAI() override
    {
        NullCreatureAI::InitializeAI();
        me->SetWaterWalking(true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Unit* passenger = me->GetVehicleKit() ? me->GetVehicleKit()->GetPassenger(0) : nullptr;
        if (!passenger)
        {
            // The boat does not wait, the item calls it again
            if (++_secondsAlone >= MAX_SECONDS_ALONE)
                me->DespawnOrUnsummon();
            return;
        }

        _secondsAlone = 0;

        // It can only be used on the water of Thousand Needles
        if (IsOnWater())
            _secondsAshore = 0;
        else if (++_secondsAshore >= MAX_SECONDS_ASHORE)
            passenger->ExitVehicle();
    }

private:
    bool IsOnWater() const
    {
        if (me->GetZoneId() != ZONE_THOUSAND_NEEDLES)
            return false;

        float waterLevel = me->GetMap()->GetWaterLevel(me->GetPhaseShift(), me->GetPositionX(), me->GetPositionY());
        return std::fabs(me->GetPositionZ() - waterLevel) <= MAX_WATER_DISTANCE;
    }

    uint32 _checkTimer;
    uint32 _secondsAshore;
    uint32 _secondsAlone;
};
}

void AddSC_thousand_needles()
{
    using namespace ThousandNeedles;
    RegisterCreatureAI(npc_thousand_needles_river_boat);
}
