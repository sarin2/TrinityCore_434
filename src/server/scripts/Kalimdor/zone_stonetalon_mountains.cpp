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
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Vehicle.h"

namespace StonetalonMountains
{
enum SaveTheChildren
{
    AREA_STONETALON_PEAK        = 467,
    AREA_THALDARAH_OVERLOOK     = 4937,
    AREA_BATTLESCAR_VALLEY      = 4938,
    AREA_THALDARAH_GROVE        = 4944,

    SPELL_HIPPOGRYPH_PARACHUTE  = 45472
};

// 41529 - Thal'darah's Hippogryph, called with the item 56168 (quest 25889 - Save the Children!)
struct npc_stonetalon_thaldarahs_hippogryph : public NullCreatureAI
{
    npc_stonetalon_thaldarahs_hippogryph(Creature* creature) : NullCreatureAI(creature), _checkTimer(1000), _secondsAway(0), _secondsAlone(0) { }

    static constexpr uint32 MAX_SECONDS_AWAY = 5;
    static constexpr uint32 MAX_SECONDS_ALONE = 10;
    static constexpr float FLIGHT_SPEED_RATE = 2.0f;
    static constexpr float SAFE_HEIGHT = 5.0f;

    void InitializeAI() override
    {
        NullCreatureAI::InitializeAI();
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeedRate(MOVE_FLIGHT, FLIGHT_SPEED_RATE);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (apply || seatId != 0)
            return;

        Player* player = passenger->ToPlayer();
        if (player && player->IsAlive() && player->GetPositionZ() > player->GetFloorZ() + SAFE_HEIGHT)
            player->CastSpell(player, SPELL_HIPPOGRYPH_PARACHUTE, true);

        // It does not wait, the whistle calls it again
        me->DespawnOrUnsummon(2s);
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
            if (++_secondsAlone >= MAX_SECONDS_ALONE)
                me->DespawnOrUnsummon();
            return;
        }

        _secondsAlone = 0;

        if (IsAreaOfFlight(me->GetAreaId()))
            _secondsAway = 0;
        else if (++_secondsAway >= MAX_SECONDS_AWAY)
            passenger->ExitVehicle();
    }

private:
    static bool IsAreaOfFlight(uint32 areaId)
    {
        switch (areaId)
        {
            case AREA_STONETALON_PEAK:
            case AREA_THALDARAH_OVERLOOK:
            case AREA_BATTLESCAR_VALLEY:
            case AREA_THALDARAH_GROVE:
                return true;
            default:
                return false;
        }
    }

    uint32 _checkTimer;
    uint32 _secondsAway;
    uint32 _secondsAlone;
};
}

void AddSC_stonetalon_mountains()
{
    using namespace StonetalonMountains;
    RegisterCreatureAI(npc_stonetalon_thaldarahs_hippogryph);
}
