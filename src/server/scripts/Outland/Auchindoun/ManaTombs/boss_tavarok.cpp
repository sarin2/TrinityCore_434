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
#include "mana_tombs.h"

namespace ManaTombs::Tavarok
{
enum Spells
{
    SPELL_EARTHQUAKE        = 33919,
    SPELL_CRYSTAL_PRISON    = 32361,
    SPELL_ARCING_SMASH      = 8374,
    SPELL_ARCING_SMASH_H    = 38761
};

enum Events
{
    EVENT_EARTHQUAKE        = 1,
    EVENT_CRYSTAL_PRISON,
    EVENT_ARCING_SMASH
};

struct boss_tavarok : public BossAI
{
    boss_tavarok(Creature* creature) : BossAI(creature, DATA_TAVAROK) { }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        events.ScheduleEvent(EVENT_EARTHQUAKE, urand(10000, 14200));
        events.ScheduleEvent(EVENT_CRYSTAL_PRISON, urand(12000, 23500));
        events.ScheduleEvent(EVENT_ARCING_SMASH, urand(12000, 20700));
    }

    void ExecuteEvent(uint32 eventId) override
    {
        // Earthquake and Crystal Prison share a cooldown of 6 seconds: a spell that is not ready yet is tried again
        SpellCastResult castResult = SPELL_CAST_OK;

        switch (eventId)
        {
            case EVENT_EARTHQUAKE:
                castResult = DoCastAOE(SPELL_EARTHQUAKE);
                events.ScheduleEvent(EVENT_EARTHQUAKE, castResult == SPELL_FAILED_NOT_READY ? 1000 : urand(20000, 38600));
                break;
            case EVENT_CRYSTAL_PRISON:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    castResult = DoCast(target, SPELL_CRYSTAL_PRISON);
                events.ScheduleEvent(EVENT_CRYSTAL_PRISON, castResult == SPELL_FAILED_NOT_READY ? 1000 : urand(14100, 24500));
                break;
            case EVENT_ARCING_SMASH:
                DoCastVictim(DUNGEON_MODE(SPELL_ARCING_SMASH, SPELL_ARCING_SMASH_H));
                events.ScheduleEvent(EVENT_ARCING_SMASH, urand(7400, 15500));
                break;
            default:
                break;
        }
    }
};
}

void AddSC_boss_tavarok()
{
    using namespace ManaTombs;
    using namespace ManaTombs::Tavarok;
    RegisterCreatureAIWithFactory(boss_tavarok, GetManaTombsAI);
}
