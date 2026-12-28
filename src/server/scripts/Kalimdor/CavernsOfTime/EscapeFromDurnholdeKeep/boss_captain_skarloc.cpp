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

/* ScriptData
SDName: Boss_Captain_Skarloc
SD%Complete: 95
SDComment: His arrival with the two guards is part of Thrall's script
SDCategory: Caverns of Time, Old Hillsbrad Foothills
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "old_hillsbrad.h"
#include "ScriptedCreature.h"

namespace EscapeFromDurnholdeKeep::CaptainSkarloc
{
/*######################
# boss_captain_skarloc #
#######################*/

enum CaptainSkarloc
{
    SAY_ENTER                   = 0,
    SAY_TAUNT1                  = 1,
    SAY_TAUNT2                  = 2,
    SAY_SLAY                    = 3,
    SAY_DEATH                   = 4,

    SPELL_HOLY_LIGHT            = 29427,
    SPELL_CLEANSE               = 29380,
    SPELL_HAMMER_OF_JUSTICE     = 13005,
    SPELL_HOLY_SHIELD           = 31904,
    SPELL_DEVOTION_AURA         = 8258,
    SPELL_CONSECRATION          = 38385
};

enum CaptainSkarlocEvents
{
    EVENT_HOLY_LIGHT            = 1,
    EVENT_CLEANSE,
    EVENT_HAMMER_OF_JUSTICE,
    EVENT_HOLY_SHIELD,
    EVENT_DEVOTION_AURA,
    EVENT_CONSECRATION,
    EVENT_TAUNT
};

class boss_captain_skarloc : public CreatureScript
{
public:
    boss_captain_skarloc() : CreatureScript("boss_captain_skarloc") { }

    struct boss_captain_skarlocAI : public BossAI
    {
        boss_captain_skarlocAI(Creature* creature) : BossAI(creature, DATA_CAPTAIN_SKARLOC) { }

        void JustAppeared() override
        {
            BossAI::JustAppeared();
            Talk(SAY_ENTER);
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            Talk(SAY_TAUNT1);

            events.ScheduleEvent(EVENT_DEVOTION_AURA, 3s);
            events.ScheduleEvent(EVENT_HAMMER_OF_JUSTICE, 4s, 6s);
            events.ScheduleEvent(EVENT_CLEANSE, 10s);
            // The moment of the second taunt is an estimate
            events.ScheduleEvent(EVENT_TAUNT, 12s);
            if (IsHeroic())
                events.ScheduleEvent(EVENT_CONSECRATION, 15s, 18s);
            events.ScheduleEvent(EVENT_HOLY_LIGHT, 20s, 30s);
            events.ScheduleEvent(EVENT_HOLY_SHIELD, 240s);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER || victim->GetEntry() == NPC_THRALL)
                Talk(SAY_SLAY);
        }

        void JustDied(Unit* killer) override
        {
            BossAI::JustDied(killer);
            Talk(SAY_DEATH);
        }

        void EnterEvadeMode(EvadeReason /*why*/) override
        {
            // Thrall notices that he is gone and returns to his cell
            me->DespawnOrUnsummon();
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_HOLY_LIGHT:
                    DoCast(me, SPELL_HOLY_LIGHT);
                    events.Repeat(30s);
                    break;
                case EVENT_CLEANSE:
                    DoCast(me, SPELL_CLEANSE);
                    events.Repeat(10s);
                    break;
                case EVENT_HAMMER_OF_JUSTICE:
                    DoCastVictim(SPELL_HAMMER_OF_JUSTICE);
                    events.Repeat(11s, 16s);
                    break;
                case EVENT_HOLY_SHIELD:
                    DoCast(me, SPELL_HOLY_SHIELD);
                    events.Repeat(240s);
                    break;
                case EVENT_DEVOTION_AURA:
                    DoCast(me, SPELL_DEVOTION_AURA);
                    events.Repeat(45s, 55s);
                    break;
                case EVENT_CONSECRATION:
                    // The spell lasts 20 seconds, the interval is an estimate which avoids two overlapping areas.
                    DoCast(me, SPELL_CONSECRATION);
                    events.Repeat(20s, 25s);
                    break;
                case EVENT_TAUNT:
                    Talk(SAY_TAUNT2);
                    break;
                default:
                    break;
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<boss_captain_skarlocAI>(creature);
    }
};
}

void AddSC_boss_captain_skarloc()
{
    using namespace EscapeFromDurnholdeKeep;
    using namespace EscapeFromDurnholdeKeep::CaptainSkarloc;
    new boss_captain_skarloc();
}
