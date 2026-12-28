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
SDName: Boss_Harbinger_Skyriss
SD%Complete: 90
SDComment: The scene before the fight is in arcatraz.cpp, its reset after a wipe in instance_arcatraz.cpp
SDCategory: Tempest Keep, The Arcatraz
EndScriptData */

/* ContentData
boss_harbinger_skyriss
boss_harbinger_skyriss_illusion
EndContentData */

#include "ScriptMgr.h"
#include "arcatraz.h"
#include "InstanceScript.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"

namespace Arcatraz::HarbingerSkyriss
{
enum Says
{
    SAY_INTRO              = 0,
    SAY_AGGRO              = 1,
    SAY_KILL               = 2,
    SAY_MIND               = 3,
    SAY_FEAR               = 4,
    SAY_IMAGE              = 5,
    SAY_DEATH              = 6
};

enum Spells
{
    SPELL_FEAR              = 39415,
    SPELL_MIND_REND         = 36924,
    H_SPELL_MIND_REND       = 39017,
    SPELL_DOMINATION        = 37162,
    H_SPELL_DOMINATION      = 39019,
    H_SPELL_MANA_BURN       = 39020,
    SPELL_66_ILLUSION       = 36931,                       //entry 21466
    SPELL_33_ILLUSION       = 36932,                       //entry 21467

    SPELL_MIND_REND_IMAGE   = 36929,
    H_SPELL_MIND_REND_IMAGE = 39021
};

enum Events
{
    // Scene
    EVENT_INTRO             = 1,
    EVENT_KILL_MELLICHAR,
    EVENT_ATTACK,

    // Fight
    EVENT_MIND_REND,
    EVENT_MANA_BURN,
    EVENT_FEAR,
    EVENT_DOMINATION
};

class boss_harbinger_skyriss : public CreatureScript
{
    public:
        boss_harbinger_skyriss() : CreatureScript("boss_harbinger_skyriss") { }

        struct boss_harbinger_skyrissAI : public BossAI
        {
            boss_harbinger_skyrissAI(Creature* creature) : BossAI(creature, DATA_HARBINGER_SKYRISS)
            {
                IsImage33 = false;
                IsImage66 = false;
            }

            bool IsImage33;
            bool IsImage66;

            // The encounter state belongs to the whole scene, only the instance takes it back
            void Reset() override
            {
                events.Reset();
                summons.DespawnAll();
                IsImage33 = false;
                IsImage66 = false;
            }

            void JustAppeared() override
            {
                me->SetReactState(REACT_PASSIVE);
                me->SetImmuneToAll(true);
                events.ScheduleEvent(EVENT_INTRO, 5s);
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                events.ScheduleEvent(EVENT_MIND_REND, 4500ms);
                if (IsHeroic())
                    events.ScheduleEvent(EVENT_MANA_BURN, 9500ms);
                events.ScheduleEvent(EVENT_FEAR, 12500ms);
                events.ScheduleEvent(EVENT_DOMINATION, 13s);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                instance->SetBossState(DATA_HARBINGER_SKYRISS, FAIL);
                BossAI::EnterEvadeMode(why);
            }

            void JustDied(Unit* /*killer*/) override
            {
                Talk(SAY_DEATH);
                _JustDied();
            }

            void JustSummoned(Creature* summon) override
            {
                summon->SetHealth(summon->CountPctFromMaxHealth(summon->GetEntry() == NPC_HARBINGER_SKYRISS_66 ? 66 : 33));
                BossAI::JustSummoned(summon);
                summon->SetImmuneToAll(false);
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    summon->AI()->AttackStart(target);
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() == TYPEID_PLAYER)
                    Talk(SAY_KILL);
            }

            void DoSplit(uint32 val)
            {
                if (me->IsNonMeleeSpellCast(false))
                    me->InterruptNonMeleeSpells(false);

                Talk(SAY_IMAGE);

                if (val == 66)
                    DoCast(me, SPELL_66_ILLUSION);
                else
                    DoCast(me, SPELL_33_ILLUSION);
            }

            // Not the player whom he attacks, unless there is nobody else
            Unit* SelectSpellTarget()
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                    return target;

                return me->GetVictim();
            }

            void UpdateAI(uint32 diff) override
            {
                // He is passive until the end of the scene
                if (!me->HasReactState(REACT_PASSIVE) && !UpdateVictim())
                    return;

                if (me->IsEngaged())
                {
                    if (!IsImage66 && !HealthAbovePct(66))
                    {
                        IsImage66 = true;
                        DoSplit(66);
                    }
                    if (!IsImage33 && !HealthAbovePct(33))
                    {
                        IsImage33 = true;
                        DoSplit(33);
                    }
                }

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_INTRO:
                            Talk(SAY_INTRO);
                            instance->HandleGameObject(instance->GetGuidData(DATA_WARDENS_SHIELD), true);
                            events.ScheduleEvent(EVENT_KILL_MELLICHAR, 29s);
                            break;
                        case EVENT_KILL_MELLICHAR:
                            Talk(SAY_AGGRO);
                            if (Creature* mellichar = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_MELLICHAR)))
                                mellichar->KillSelf();
                            events.ScheduleEvent(EVENT_ATTACK, 1500ms);
                            break;
                        case EVENT_ATTACK:
                            me->SetImmuneToAll(false);
                            me->SetReactState(REACT_AGGRESSIVE);
                            DoZoneInCombat();
                            return;
                        case EVENT_MIND_REND:
                            DoCast(SelectSpellTarget(), SPELL_MIND_REND);
                            events.ScheduleEvent(EVENT_MIND_REND, 10s);
                            break;
                        case EVENT_MANA_BURN:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                                DoCast(target, H_SPELL_MANA_BURN);
                            events.ScheduleEvent(EVENT_MANA_BURN, 11s, 14s);
                            break;
                        case EVENT_FEAR:
                            Talk(SAY_FEAR);
                            DoCast(SelectSpellTarget(), SPELL_FEAR);
                            events.ScheduleEvent(EVENT_FEAR, 25s);
                            break;
                        case EVENT_DOMINATION:
                            // Never the last player: without an enemy he would leave the fight and the whole scene would start again
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1, 0.0f, true))
                            {
                                Talk(SAY_MIND);
                                DoCast(target, SPELL_DOMINATION);
                            }
                            events.ScheduleEvent(EVENT_DOMINATION, 28s, 31s);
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
            return GetArcatrazAI<boss_harbinger_skyrissAI>(creature);
        }
};

class boss_harbinger_skyriss_illusion : public CreatureScript
{
    public:
        boss_harbinger_skyriss_illusion() : CreatureScript("boss_harbinger_skyriss_illusion") { }

        struct boss_harbinger_skyriss_illusionAI : public ScriptedAI
        {
            boss_harbinger_skyriss_illusionAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override
            {
                _mindRendTimer = 4500;
                me->SetImmuneToPC(false);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
            }

            void JustEngagedWith(Unit* /*who*/) override { }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                if (_mindRendTimer <= diff)
                {
                    Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1);
                    if (!target)
                        target = me->GetVictim();

                    // the timer is an estimate, it is the one of the boss himself
                    DoCast(target, DUNGEON_MODE(SPELL_MIND_REND_IMAGE, H_SPELL_MIND_REND_IMAGE));
                    _mindRendTimer = 10000;
                }
                else
                    _mindRendTimer -= diff;

                DoMeleeAttackIfReady();
            }

        private:
            uint32 _mindRendTimer = 4500;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetArcatrazAI<boss_harbinger_skyriss_illusionAI>(creature);
        }
};
}

void AddSC_boss_harbinger_skyriss()
{
    using namespace Arcatraz;
    using namespace Arcatraz::HarbingerSkyriss;
    new boss_harbinger_skyriss();
    new boss_harbinger_skyriss_illusion();
}
