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
#include "MotionMaster.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "zulgurub.h"

namespace ZulGurub::Wushoolay
{
enum Yells
{
    SAY_AGGRO               = 0,
    SAY_SLAY                = 1,
    SAY_LIGHTNING_RUSH      = 2,
    SAY_LIGHTNING_ROD       = 3,
    EMOTE_LIGHTNING_ROD     = 4,
    SAY_DEATH               = 5
};

enum Spells
{
    SPELL_LIGHTNING_CLOUD   = 96710,
    SPELL_FORKED_LIGHTNING  = 96712,
    SPELL_LIGHTNING_RUSH    = 96697,
    SPELL_LIGHTNING_ROD     = 96698
};

enum Events
{
    EVENT_FORKED_LIGHTNING  = 1,
    EVENT_LIGHTNING_CLOUD,
    EVENT_LIGHTNING_RUSH,
    EVENT_RUSH_TO_PLAYER,
    EVENT_LIGHTNING_ROD
};

float constexpr LIGHTNING_RUSH_SPEED = 25.f;

struct boss_wushoolay : public BossAI
{
    boss_wushoolay(Creature* creature) : BossAI(creature, DATA_WUSHOOLAY) { }

    void Reset() override
    {
        _Reset();
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        events.ScheduleEvent(EVENT_FORKED_LIGHTNING, 6s);
        events.ScheduleEvent(EVENT_LIGHTNING_CLOUD, 10s);
        events.ScheduleEvent(EVENT_LIGHTNING_RUSH, 15s + 500ms);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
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
                case EVENT_FORKED_LIGHTNING:
                    DoCastVictim(SPELL_FORKED_LIGHTNING);
                    events.Repeat(12s, 15s);
                    break;
                case EVENT_LIGHTNING_CLOUD:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.f, true))
                        DoCast(target, SPELL_LIGHTNING_CLOUD);
                    events.Repeat(18s, 20s);
                    break;
                case EVENT_LIGHTNING_RUSH:
                    Talk(SAY_LIGHTNING_RUSH);
                    DoCastSelf(SPELL_LIGHTNING_RUSH);
                    events.ScheduleEvent(EVENT_RUSH_TO_PLAYER, 2500ms);
                    events.ScheduleEvent(EVENT_LIGHTNING_ROD, 5s);
                    events.Repeat(25s);
                    break;
                case EVENT_RUSH_TO_PLAYER:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                    {
                        me->SetReactState(REACT_PASSIVE);
                        me->AttackStop();
                        me->GetMotionMaster()->Clear();
                        me->GetMotionMaster()->MovePoint(0, target->GetPosition(), true, LIGHTNING_RUSH_SPEED);
                    }
                    break;
                case EVENT_LIGHTNING_ROD:
                    me->StopMoving();
                    me->GetMotionMaster()->Clear();
                    me->RemoveAurasDueToSpell(SPELL_LIGHTNING_RUSH);
                    me->SetReactState(REACT_AGGRESSIVE);
                    Talk(SAY_LIGHTNING_ROD);
                    Talk(EMOTE_LIGHTNING_ROD);
                    DoCastSelf(SPELL_LIGHTNING_ROD);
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

// 96697 - Lightning Rush
class spell_wushoolay_lightning_rush : public SpellScript
{
    void PreventTrigger(SpellEffIndex effIndex)
    {
        // The triggered spell does not exist
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_wushoolay_lightning_rush::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget.Register(&spell_wushoolay_lightning_rush::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_wushoolay()
{
    using namespace ZulGurub;
    using namespace ZulGurub::Wushoolay;
    RegisterZulGurubCreatureAI(boss_wushoolay);
    RegisterSpellScript(spell_wushoolay_lightning_rush);
}
