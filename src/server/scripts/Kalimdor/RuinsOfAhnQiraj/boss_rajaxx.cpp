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

#include "ObjectMgr.h"
#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "ThreatManager.h"
#include "ruins_of_ahnqiraj.h"

namespace RuinsOfAhnQiraj::Rajaxx
{
enum Yells
{
    // The time of our retribution is at hand! Let darkness reign in the hearts of our enemies! Sound: 8645 Emote: 35
    SAY_ANDOROV_INTRO         = 0,   // Before for the first wave
    SAY_ANDOROV_ATTACK        = 1,   // Beginning the event

    SAY_WAVE3                 = 0,
    SAY_WAVE4                 = 1,
    SAY_WAVE5                 = 2,
    SAY_WAVE6                 = 3,
    SAY_WAVE7                 = 4,
    SAY_INTRO                 = 5,
    SAY_UNK1                  = 6,
    SAY_UNK2                  = 7,
    SAY_UNK3                  = 8,
    SAY_DEATH                 = 9,
    SAY_CHANGEAGGRO           = 10,
    SAY_KILLS_ANDOROV         = 11,
    SAY_COMPLETE_QUEST        = 12    // Yell when realm complete quest 8743 for world event
    // Warriors, Captains, continue the fight! Sound: 8640
};

enum Spells
{
    SPELL_DISARM            = 6713,
    SPELL_FRENZY            = 8269,
    SPELL_THUNDERCRASH      = 25599
};

enum Creatures
{
    NPC_QIRAJI_WARRIOR      = 15387,
    NPC_SWARMGUARD_NEEDLER  = 15344
};

enum Events
{
    EVENT_DISARM            = 1,        // 03:58:27, 03:58:49
    EVENT_THUNDERCRASH      = 2,        // 03:58:29, 03:58:50
    EVENT_CHANGE_AGGRO      = 3,
};

class boss_rajaxx : public CreatureScript
{
    public:
        boss_rajaxx() : CreatureScript("boss_rajaxx") { }

        struct boss_rajaxxAI : public BossAI
        {
            boss_rajaxxAI(Creature* creature) : BossAI(creature, DATA_RAJAXX)
            {
                Initialize();
            }

            void Initialize()
            {
                enraged = false;
            }

            void Reset() override
            {
                _Reset();
                Initialize();
                events.ScheduleEvent(EVENT_DISARM, 10000);
                events.ScheduleEvent(EVENT_THUNDERCRASH, 12000);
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
                        case EVENT_DISARM:
                            DoCastVictim(SPELL_DISARM);
                            events.ScheduleEvent(EVENT_DISARM, 22000);
                            break;
                        case EVENT_THUNDERCRASH:
                            DoCast(me, SPELL_THUNDERCRASH);
                            events.ScheduleEvent(EVENT_THUNDERCRASH, 21000);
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
                bool enraged;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new boss_rajaxxAI(creature);
        }
};

// 25471 - Attack Order
class spell_captain_tuubid_attack_order : public AuraScript
{
    std::vector<Creature*> GetSoldiers() const
    {
        std::vector<Creature*> soldiers, needlers;
        GetTarget()->GetCreatureListWithEntryInGrid(soldiers, NPC_QIRAJI_WARRIOR, 100.0f);
        GetTarget()->GetCreatureListWithEntryInGrid(needlers, NPC_SWARMGUARD_NEEDLER, 100.0f);
        soldiers.insert(soldiers.end(), needlers.begin(), needlers.end());
        return soldiers;
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (Creature* soldier : GetSoldiers())
            if (soldier->IsAlive() && soldier->IsInCombatWith(GetTarget()))
            {
                soldier->GetThreatManager().AddThreat(GetTarget(), 0.0f, nullptr, true, true);
                soldier->GetThreatManager().FixateTarget(GetTarget());
            }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (Creature* soldier : GetSoldiers())
            if (soldier->GetThreatManager().GetFixateTarget() == GetTarget())
                soldier->GetThreatManager().ClearFixate();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_captain_tuubid_attack_order::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_captain_tuubid_attack_order::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 25425 - Shockwave
class spell_captain_xurrem_shockwave : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_2].TriggerSpell });
    }

    // The triggered spell only targets its caster, the victims have to cast it and not the boss
    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleDisarm(SpellEffIndex effIndex)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), GetSpellInfo()->Effects[effIndex].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_captain_xurrem_shockwave::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget.Register(&spell_captain_xurrem_shockwave::HandleDisarm, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_rajaxx()
{
    using namespace RuinsOfAhnQiraj;
    using namespace RuinsOfAhnQiraj::Rajaxx;
    new boss_rajaxx();
    RegisterSpellScript(spell_captain_tuubid_attack_order);
    RegisterSpellScript(spell_captain_xurrem_shockwave);
}
