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
#include "ScriptedCreature.h"
#include "sethekk_halls.h"
#include "TemporarySummon.h"

namespace SethekkHalls
{
enum CharmingTotem
{
    SPELL_CHARM         = 35120,

    EVENT_CHARM         = 1
};

// 20343 - Charming Totem, placed by the Time-Lost Controllers
struct npc_charming_totem : public ScriptedAI
{
    npc_charming_totem(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_CHARM, 1000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsAlive())
            return;

        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_CHARM)
            return;

        // The charm lasts as long as the totem. Whoever holds the controller is spared, so nobody loses him by it (estimate)
        TempSummon const* totem = me->ToTempSummon();
        if (Unit* summoner = totem ? totem->GetSummoner() : nullptr)
            if (summoner->IsAIEnabled())
                if (Unit* target = summoner->GetAI()->SelectTarget(SELECT_TARGET_RANDOM, 1, 100.0f, true))
                    DoCast(target, SPELL_CHARM);
    }

private:
    EventMap _events;
};
}

void AddSC_sethekk_halls()
{
    using namespace SethekkHalls;
    RegisterCreatureAIWithFactory(npc_charming_totem, GetSethekkHallsAI);
}
