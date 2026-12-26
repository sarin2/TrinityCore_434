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
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "zulgurub.h"

namespace ZulGurub::Renataki
{
enum Yells
{
    SAY_AGGRO               = 0,
    SAY_SLAY                = 1,
    SAY_AMBUSH              = 2,
    SAY_THOUSAND_BLADES     = 3,
    SAY_DEATH               = 4
};

enum Spells
{
    SPELL_DEADLY_POISON     = 96648,
    SPELL_VANISH            = 96639,
    SPELL_AMBUSH            = 96640,
    SPELL_THOUSAND_BLADES   = 96646,
    SPELL_FRENZY            = 8269
};

enum Events
{
    EVENT_DEADLY_POISON     = 1,
    EVENT_VANISH,
    EVENT_AMBUSH,
    EVENT_THOUSAND_BLADES,
    EVENT_THOUSAND_BLADES_END
};

uint8 constexpr FRENZY_HEALTH_PCT = 30;
// Estimate: the blades do their full damage up to 5 yards and a fifth of it from 40 yards on
float constexpr BLADES_FULL_DAMAGE_RANGE = 5.f;
float constexpr BLADES_MIN_DAMAGE_RANGE  = 40.f;
float constexpr BLADES_MIN_DAMAGE        = 0.2f;

struct boss_renataki : public BossAI
{
    boss_renataki(Creature* creature) : BossAI(creature, DATA_RENATAKI), _frenzied(false) { }

    void Reset() override
    {
        _Reset();
        _frenzied = false;
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        events.ScheduleEvent(EVENT_DEADLY_POISON, 4s);
        events.ScheduleEvent(EVENT_VANISH, 15s);
        events.ScheduleEvent(EVENT_THOUSAND_BLADES, 34s);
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

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_frenzied && me->HealthBelowPctDamaged(FRENZY_HEALTH_PCT, damage))
        {
            _frenzied = true;
            DoCastSelf(SPELL_FRENZY, true);
        }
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
                case EVENT_DEADLY_POISON:
                    DoCastVictim(SPELL_DEADLY_POISON);
                    events.Repeat(5s, 6s);
                    break;
                case EVENT_VANISH:
                    me->SetReactState(REACT_PASSIVE);
                    me->AttackStop();
                    DoCastSelf(SPELL_VANISH);
                    events.RescheduleEvent(EVENT_DEADLY_POISON, 5s, 6s);
                    events.ScheduleEvent(EVENT_AMBUSH, 2500ms);
                    events.ScheduleEvent(EVENT_VANISH, 46s + 500ms);
                    break;
                case EVENT_AMBUSH:
                    me->RemoveAurasDueToSpell(SPELL_VANISH);
                    me->SetReactState(REACT_AGGRESSIVE);
                    Talk(SAY_AMBUSH);
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                        DoCast(target, SPELL_AMBUSH);
                    break;
                case EVENT_THOUSAND_BLADES:
                    Talk(SAY_THOUSAND_BLADES);
                    DoCastSelf(SPELL_THOUSAND_BLADES);
                    events.ScheduleEvent(EVENT_THOUSAND_BLADES_END, 9s);
                    events.Repeat(45s);
                    break;
                case EVENT_THOUSAND_BLADES_END:
                    me->RemoveAurasDueToSpell(SPELL_THOUSAND_BLADES);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    bool _frenzied;
};

// 96644, 96645 - Thousand Blades
class spell_renataki_thousand_blades : public SpellScript
{
    // The damage decreases with the distance to Renataki
    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        float const distance = GetCaster()->GetExactDist2d(GetHitUnit());
        if (distance <= BLADES_FULL_DAMAGE_RANGE)
            return;

        float const progress = std::min((distance - BLADES_FULL_DAMAGE_RANGE) / (BLADES_MIN_DAMAGE_RANGE - BLADES_FULL_DAMAGE_RANGE), 1.f);
        SetHitDamage(int32(GetHitDamage() * (1.f - progress * (1.f - BLADES_MIN_DAMAGE))));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_renataki_thousand_blades::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};
}

void AddSC_boss_renataki()
{
    using namespace ZulGurub;
    using namespace ZulGurub::Renataki;
    RegisterZulGurubCreatureAI(boss_renataki);
    RegisterSpellScript(spell_renataki_thousand_blades);
}
