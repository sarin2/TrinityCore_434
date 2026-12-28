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
SDName: Boss_Majordomo_Executus
SD%Complete: 30
SDComment: Correct spawning and Event NYI
SDCategory: Molten Core
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "molten_core.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "MotionMaster.h"

namespace MoltenCore::MajordomoExecutus
{
enum Texts
{
    SAY_AGGRO           = 0,
    SAY_SPAWN           = 1,
    SAY_SLAY            = 2,
    SAY_SPECIAL         = 3,
    SAY_DEFEAT          = 4,

    SAY_SUMMON_MAJ      = 5,
    SAY_ARRIVAL2_MAJ    = 6,

    SAY_LAST_HELPER     = 7,
    SAY_DEFEAT_2        = 8,
    SAY_DEFEAT_3        = 9,
    SAY_SUMMON_1        = 10,
    SAY_SUMMON_2        = 11
};

enum Spells
{
    SPELL_SUMMON_RAGNAROS   = 19774,
    SPELL_TELEPORT          = 20618,
    SPELL_MAGIC_REFLECTION  = 20619,
    SPELL_AEGIS_OF_RAGNAROS = 20620,
    SPELL_DAMAGE_REFLECTION = 21075,
    SPELL_ENCOURAGEMENT     = 21086,
    SPELL_SEPARATION_ANXIETY = 21095
};

enum Extras
{
    MENU_OPTION_YOU_CHALLENGED_US = 4108
};

enum Events
{
    EVENT_SHIELD            = 1,
    EVENT_CHECK_DISTANCE    = 2,
    EVENT_TELEPORT          = 4,

    EVENT_OUTRO_1           = 5,
    EVENT_OUTRO_2           = 6,
    EVENT_OUTRO_3           = 7,
    EVENT_DEFEAT_2          = 8,
    EVENT_DEFEAT_3          = 9,

    EVENT_SUMMON_CAST       = 10,
    EVENT_SUMMON_TALK       = 11,
    EVENT_RAGNAROS_RISES    = 12
};

enum Misc
{
    HELPERS                 = 8,
    HELPERS_UNTIL_IMMUNITY  = 4,

    // everything that takes a healer out of the fight
    CROWD_CONTROL_MECHANICS = (1 << MECHANIC_POLYMORPH) | (1 << MECHANIC_SLEEP) | (1 << MECHANIC_SHACKLE) | (1 << MECHANIC_FREEZE)
        | (1 << MECHANIC_KNOCKOUT) | (1 << MECHANIC_BANISH) | (1 << MECHANIC_SAPPED) | (1 << MECHANIC_DISORIENTED) | (1 << MECHANIC_FEAR) | (1 << MECHANIC_CHARM)
};

// estimate
float const MaxHelperDistance = 45.0f;

Position const SummonPositions[9] =
{
    { 744.162f, -1151.63f, -119.726f, 4.58204f },
    { 751.247f, -1152.82f, -119.744f, 4.49673f },
    { 759.206f, -1155.09f, -120.051f, 4.30104f },
    { 755.973f, -1152.33f, -120.029f, 4.25588f },
    { 731.712f, -1147.56f, -120.195f, 4.95955f },
    { 726.499f, -1149.80f, -120.156f, 5.24055f },
    { 722.408f, -1152.41f, -120.029f, 5.33087f },
    { 718.994f, -1156.36f, -119.805f, 5.75738f },
    { 838.510f, -829.840f, -232.000f, 2.00000f }
};

class boss_majordomo : public CreatureScript
{
    public:
        boss_majordomo() : CreatureScript("boss_majordomo") { }

        struct boss_majordomoAI : public BossAI
        {
            boss_majordomoAI(Creature* creature) : BossAI(creature, BOSS_MAJORDOMO_EXECUTUS), _deadHelpers(0) { }

            void JustReachedHome() override
            {
                BossAI::JustReachedHome();
                me->setActive(true); // see SummonMajordomoExecutus
            }

            void KilledUnit(Unit* /*victim*/) override
            {
                if (urand(0, 99) < 25)
                    Talk(SAY_SLAY);
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_AGGRO);
                for (ObjectGuid const& guid : summons)
                    if (Creature* helper = ObjectAccessor::GetCreature(*me, guid))
                        if (helper->IsAlive())
                            DoZoneInCombat(helper);

                events.ScheduleEvent(EVENT_SHIELD, urand(26000, 30000));
                events.ScheduleEvent(EVENT_TELEPORT, 20000);
                events.ScheduleEvent(EVENT_CHECK_DISTANCE, 5000);
            }

            void Reset() override
            {
                _Reset();
                _deadHelpers = 0;
                if (instance->GetBossState(BOSS_MAJORDOMO_EXECUTUS) == DONE)
                    return;

                DoSummon(NPC_FLAMEWAKER_HEALER, SummonPositions[0]);
                DoSummon(NPC_FLAMEWAKER_HEALER, SummonPositions[1]);
                DoSummon(NPC_FLAMEWAKER_HEALER, SummonPositions[2]);
                DoSummon(NPC_FLAMEWAKER_HEALER, SummonPositions[3]);
                DoSummon(NPC_FLAMEWAKER_ELITE, SummonPositions[4]);
                DoSummon(NPC_FLAMEWAKER_ELITE, SummonPositions[5]);
                DoSummon(NPC_FLAMEWAKER_ELITE, SummonPositions[6]);
                DoSummon(NPC_FLAMEWAKER_ELITE, SummonPositions[7]);
            }

            void SummonedCreatureDies(Creature* /*helper*/, Unit* /*killer*/) override
            {
                if (instance->GetBossState(BOSS_MAJORDOMO_EXECUTUS) == DONE)
                    return;

                // every loss encourages the others
                if (++_deadHelpers < HELPERS)
                    DoCastSelf(SPELL_ENCOURAGEMENT, true);

                if (_deadHelpers == HELPERS - 1)
                    Talk(SAY_LAST_HELPER);

                if (_deadHelpers == HELPERS_UNTIL_IMMUNITY)
                {
                    for (ObjectGuid const& guid : summons)
                    {
                        Creature* helper = ObjectAccessor::GetCreature(*me, guid);
                        if (!helper || !helper->IsAlive() || helper->GetEntry() != NPC_FLAMEWAKER_HEALER)
                            continue;

                        for (uint32 mechanic = 1; mechanic < 32; ++mechanic)
                            if (CROWD_CONTROL_MECHANICS & (1 << mechanic))
                                helper->ApplySpellImmune(0, IMMUNITY_MECHANIC, mechanic, true);
                        helper->RemoveAurasWithMechanic(CROWD_CONTROL_MECHANICS);
                    }
                }
            }

            void UpdateAI(uint32 diff) override
            {
                if (instance->GetBossState(BOSS_MAJORDOMO_EXECUTUS) != DONE)
                {
                    if (!UpdateVictim())
                        return;

                    events.Update(diff);

                    if (_deadHelpers >= HELPERS)
                    {
                        instance->UpdateEncounterStateForKilledCreature(me->GetEntry(), me);
                        me->SetFaction(FACTION_FRIENDLY);
                        Talk(SAY_DEFEAT);
                        _JustDied();
                        me->AttackStop();
                        me->SetReactState(REACT_PASSIVE);
                        me->GetMotionMaster()->MoveTargetedHome();
                        me->GetThreatManager().ClearAllThreat();
                        me->CombatStop(true);
                        if (IsEngaged())
                            EngagementOver();
                        // the times of his last two lines are estimates
                        events.ScheduleEvent(EVENT_DEFEAT_2, 10000);
                        events.ScheduleEvent(EVENT_DEFEAT_3, 20000);
                        events.ScheduleEvent(EVENT_OUTRO_1, 32000);
                        return;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;

                    if (HealthBelowPct(50) && !me->HasAura(SPELL_AEGIS_OF_RAGNAROS))
                        DoCast(me, SPELL_AEGIS_OF_RAGNAROS, true);

                    while (uint32 eventId = events.ExecuteEvent())
                    {
                        switch (eventId)
                        {
                            case EVENT_SHIELD:
                                // both shields share a category cooldown of 30 seconds
                                DoCast(me, RAND(SPELL_MAGIC_REFLECTION, SPELL_DAMAGE_REFLECTION));
                                events.ScheduleEvent(EVENT_SHIELD, 31000);
                                break;
                            case EVENT_CHECK_DISTANCE:
                                for (ObjectGuid const& guid : summons)
                                    if (Creature* helper = ObjectAccessor::GetCreature(*me, guid))
                                        if (helper->IsAlive() && !me->IsWithinDist(helper, MaxHelperDistance))
                                            helper->CastSpell(helper, SPELL_SEPARATION_ANXIETY, true);
                                events.ScheduleEvent(EVENT_CHECK_DISTANCE, 5000);
                                break;
                            case EVENT_TELEPORT:
                                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                                    DoCast(target, SPELL_TELEPORT);
                                events.ScheduleEvent(EVENT_TELEPORT, urand(25000, 31000));
                                break;
                            default:
                                break;
                        }

                        if (me->HasUnitState(UNIT_STATE_CASTING))
                            return;
                    }

                    DoMeleeAttackIfReady();
                }
                else
                {
                    events.Update(diff);

                    while (uint32 eventId = events.ExecuteEvent())
                    {
                        switch (eventId)
                        {
                            case EVENT_DEFEAT_2:
                                Talk(SAY_DEFEAT_2);
                                break;
                            case EVENT_DEFEAT_3:
                                Talk(SAY_DEFEAT_3);
                                break;
                            case EVENT_OUTRO_1:
                                me->NearTeleportTo(RagnarosTelePos.GetPositionX(), RagnarosTelePos.GetPositionY(), RagnarosTelePos.GetPositionZ(), RagnarosTelePos.GetOrientation());
                                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                                break;
                            case EVENT_SUMMON_CAST:
                                DoCastSelf(SPELL_SUMMON_RAGNAROS);
                                break;
                            case EVENT_SUMMON_TALK:
                                Talk(SAY_SUMMON_2);
                                break;
                            case EVENT_OUTRO_2:
                                Talk(SAY_SUMMON_MAJ);
                                break;
                            case EVENT_RAGNAROS_RISES:
                                instance->instance->SummonCreature(NPC_RAGNAROS, RagnarosSummonPos);
                                break;
                            case EVENT_OUTRO_3:
                                Talk(SAY_ARRIVAL2_MAJ);
                                break;
                            default:
                                break;
                        }
                    }
                }
            }

            void DoAction(int32 action) override
            {
                if (action == ACTION_START_RAGNAROS)
                {
                    me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                    me->SetUnkillable(false); // Ragnaros punishes him
                    // the fight starts 83 seconds after the cast
                    events.ScheduleEvent(EVENT_SUMMON_CAST, 3000);
                    events.ScheduleEvent(EVENT_SUMMON_TALK, 15000); // estimate
                    events.ScheduleEvent(EVENT_OUTRO_2, 24500);
                    events.ScheduleEvent(EVENT_RAGNAROS_RISES, 31000);
                    events.ScheduleEvent(EVENT_OUTRO_3, 49000);
                }
                else if (action == ACTION_START_RAGNAROS_ALT)
                {
                    me->SetFaction(FACTION_FRIENDLY);
                    me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                }
                else if (action == ACTION_MAJORDOMO_APPEARS)
                    Talk(SAY_SPAWN);
            }

            bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
            {
                if (menuId != MENU_OPTION_YOU_CHALLENGED_US)
                    return false;

                CloseGossipMenuFor(player);
                Talk(SAY_SUMMON_1, player);
                DoAction(ACTION_START_RAGNAROS);
                return true;
            }

            void DamageTaken(Unit* /*attacker*/, uint32& damage) override
            {
                if (instance->GetBossState(BOSS_MAJORDOMO_EXECUTUS) != DONE && damage >= me->GetHealth())
                    damage = me->GetHealth() - 1;
            }

        private:
            uint8 _deadHelpers;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetMoltenCoreAI<boss_majordomoAI>(creature);
        }
};
}

void AddSC_boss_majordomo()
{
    using namespace MoltenCore;
    using namespace MoltenCore::MajordomoExecutus;
    new boss_majordomo();
}
