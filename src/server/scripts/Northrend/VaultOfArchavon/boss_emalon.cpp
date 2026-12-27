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
#include "InstanceScript.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "vault_of_archavon.h"

namespace VaultOfArchavon::Emalon
{
enum Spells
{
    SPELL_OVERCHARGE            = 64218,    // Cast every 45 sec on a random Tempest Minion
    SPELL_BERSERK               = 26662,

    SPELL_SHOCK                 = 64363,
    SPELL_OVERCHARGED           = 64217,    // Triggered by 64218 every 2 sec
    SPELL_OVERCHARGED_BLAST     = 64219,    // Cast when Overcharged reaches 10 stacks. Mob dies after that
    SPELL_CHAIN_LIGHTNING       = 64213,
    SPELL_LIGHTNING_NOVA        = 64216
};

enum Emotes
{
    EMOTE_OVERCHARGE            = 0,
    EMOTE_MINION_RESPAWN        = 1,
    EMOTE_BERSERK               = 2
};

enum Events
{
    EVENT_CHAIN_LIGHTNING       = 1,
    EVENT_LIGHTNING_NOVA        = 2,
    EVENT_OVERCHARGE            = 3,
    EVENT_BERSERK               = 4,
    EVENT_SHOCK                 = 5,
};

enum Npcs
{
    NPC_TEMPEST_MINION          = 33998
};

enum Misc
{
    MAX_TEMPEST_MINIONS         = 4
};

Position const TempestMinions[MAX_TEMPEST_MINIONS] =
{
    {-203.980103f, -281.287720f, 91.650223f, 1.598807f},
    {-233.489410f, -281.139282f, 91.652412f, 1.598807f},
    {-233.267578f, -297.104645f, 91.681915f, 1.598807f},
    {-203.842529f, -297.097015f, 91.745163f, 1.598807f}
};

/*######
##  Emalon the Storm Watcher
######*/
class boss_emalon : public CreatureScript
{
    public:
        boss_emalon() : CreatureScript("boss_emalon") { }

        struct boss_emalonAI : public BossAI
        {
            boss_emalonAI(Creature* creature) : BossAI(creature, DATA_EMALON)
            {
            }

            void Reset() override
            {
                _Reset();

                for (uint8 i = 0; i < MAX_TEMPEST_MINIONS; ++i)
                    me->SummonCreature(NPC_TEMPEST_MINION, TempestMinions[i], TEMPSUMMON_CORPSE_DESPAWN, 0);
            }

            void JustSummoned(Creature* summoned) override
            {
                BossAI::JustSummoned(summoned);

                // AttackStart has nullptr-check for victim
                if (summoned->AI())
                    summoned->AI()->AttackStart(me->GetVictim());
            }

            void JustEngagedWith(Unit* who) override
            {
                if (!summons.empty())
                {
                    for (SummonList::const_iterator itr = summons.begin(); itr != summons.end(); ++itr)
                    {
                        Creature* minion = ObjectAccessor::GetCreature(*me, *itr);
                        if (minion && minion->IsAlive() && !minion->GetVictim() && minion->AI())
                            minion->AI()->AttackStart(who);
                    }
                }

                events.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 5000);
                events.ScheduleEvent(EVENT_LIGHTNING_NOVA, 20000);
                events.ScheduleEvent(EVENT_BERSERK, 360000);
                events.ScheduleEvent(EVENT_OVERCHARGE, 45000);

                BossAI::JustEngagedWith(who);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_CHAIN_LIGHTNING:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                                DoCast(target, SPELL_CHAIN_LIGHTNING);
                            events.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 25000);
                            break;
                        case EVENT_LIGHTNING_NOVA:
                            DoCastAOE(SPELL_LIGHTNING_NOVA);
                            break;
                        case EVENT_OVERCHARGE:
                            Talk(EMOTE_OVERCHARGE);
                            DoCastSelf(SPELL_OVERCHARGE, { SPELLVALUE_MAX_TARGETS, 1 });
                            // both spells share a recovery of 20 seconds, the nova always follows the overcharge
                            events.RescheduleEvent(EVENT_LIGHTNING_NOVA, Seconds(22), Seconds(35));
                            events.ScheduleEvent(EVENT_OVERCHARGE, 45000);
                            break;
                        case EVENT_BERSERK:
                            DoCast(me, SPELL_BERSERK);
                            Talk(EMOTE_BERSERK);
                            break;
                        default:
                            break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                DoMeleeAttackIfReady();
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetVaultOfArchavonAI<boss_emalonAI>(creature);
        }
};

/*######
##  Tempest Minion
######*/
class npc_tempest_minion : public CreatureScript
{
    public:
        npc_tempest_minion() : CreatureScript("npc_tempest_minion") { }

        struct npc_tempest_minionAI : public ScriptedAI
        {
            npc_tempest_minionAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = creature->GetInstanceScript();
            }

            void Reset() override
            {
                events.Reset();
            }

            void SummonReplacement()
            {
                if (Creature* emalon = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_EMALON)))
                {
                    if (emalon->IsAlive())
                    {
                        emalon->SummonCreature(NPC_TEMPEST_MINION, 0, 0, 0, 0, TEMPSUMMON_CORPSE_DESPAWN, 0);
                        emalon->AI()->Talk(EMOTE_MINION_RESPAWN);
                    }
                }
            }

            void JustDied(Unit* /*killer*/) override
            {
                SummonReplacement();
            }

            void JustEngagedWith(Unit* who) override
            {
                DoZoneInCombat();
                events.ScheduleEvent(EVENT_SHOCK, 20000);

                if (Creature* pEmalon = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_EMALON)))
                {
                    if (!pEmalon->GetVictim() && pEmalon->AI())
                        pEmalon->AI()->AttackStart(who);
                }
            }

            void UpdateAI(uint32 diff) override
            {
                //Return since we have no target
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                if (me->GetAuraCount(SPELL_OVERCHARGED) >= 10)
                {
                    DoCast(me, SPELL_OVERCHARGED_BLAST);
                    SummonReplacement();
                    me->DespawnOrUnsummon();
                    return;
                }

                if (events.ExecuteEvent() == EVENT_SHOCK)
                {
                    DoCastVictim(SPELL_SHOCK);
                    events.ScheduleEvent(EVENT_SHOCK, 20000);
                }

                DoMeleeAttackIfReady();
            }

        private:
            InstanceScript* instance;
            EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetVaultOfArchavonAI<npc_tempest_minionAI>(creature);
        }
};
}

void AddSC_boss_emalon()
{
    using namespace VaultOfArchavon;
    using namespace VaultOfArchavon::Emalon;
    new boss_emalon();
    new npc_tempest_minion();
}
