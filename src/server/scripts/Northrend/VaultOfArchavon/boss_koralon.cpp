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
#include "SpellHistory.h"
#include "SpellScript.h"
#include "vault_of_archavon.h"

namespace VaultOfArchavon::Koralon
{
enum Emotes
{
    EMOTE_METEOR_FISTS      = 0
};

enum Events
{
    // Koralon
    EVENT_BURNING_BREATH    = 1,
    EVENT_BURNING_FURY      = 2,
    EVENT_FLAME_CINDER      = 3,
    EVENT_METEOR_FISTS      = 4,

    // Flame Warder
    EVENT_FW_LAVA_BIRST     = 5,
    EVENT_FW_METEOR_FISTS   = 6
};

enum Spells
{
    // Spells Koralon
    SPELL_BURNING_BREATH                        = 66665,
    SPELL_BURNING_FURY                          = 66721,
    SPELL_FLAMING_CINDER                        = 66681, // casts 66690 every second, which launches 66682 at its targets
    SPELL_METEOR_FISTS                          = 66725,
    SPELL_METEOR_FISTS_DAMAGE                   = 66765,

    // Spells Flame Warder
    SPELL_FW_LAVA_BIRST                         = 66813,
    SPELL_FW_METEOR_FISTS                       = 66808,
    SPELL_FW_METEOR_FISTS_DAMAGE                = 66809
};

class boss_koralon : public CreatureScript
{
    public:
        boss_koralon() : CreatureScript("boss_koralon") { }

        struct boss_koralonAI : public BossAI
        {
            boss_koralonAI(Creature* creature) : BossAI(creature, DATA_KORALON)
            {
            }

            void JustEngagedWith(Unit* who) override
            {
                DoCast(me, SPELL_BURNING_FURY);

                events.ScheduleEvent(EVENT_BURNING_FURY, 20000);    /// @todo check timer
                events.ScheduleEvent(EVENT_BURNING_BREATH, 12000);
                events.ScheduleEvent(EVENT_METEOR_FISTS, 30000);
                events.ScheduleEvent(EVENT_FLAME_CINDER, 30000);    /// @todo check timer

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
                    // these spells share a cooldown category, wait for it instead of losing the cast
                    if ((eventId == EVENT_BURNING_BREATH || eventId == EVENT_FLAME_CINDER) && me->GetSpellHistory()->HasCooldown(SPELL_BURNING_BREATH))
                    {
                        events.ScheduleEvent(eventId, 1000);
                        continue;
                    }

                    switch (eventId)
                    {
                        case EVENT_BURNING_FURY:
                            DoCast(me, SPELL_BURNING_FURY);
                            events.ScheduleEvent(EVENT_BURNING_FURY, 20000);
                            break;
                        case EVENT_BURNING_BREATH:
                            DoCast(me, SPELL_BURNING_BREATH);
                            events.ScheduleEvent(EVENT_BURNING_BREATH, 45000);
                            break;
                        case EVENT_METEOR_FISTS:
                            Talk(EMOTE_METEOR_FISTS);
                            DoCast(me, SPELL_METEOR_FISTS);
                            events.ScheduleEvent(EVENT_METEOR_FISTS, Seconds(45), Seconds(48));
                            break;
                        case EVENT_FLAME_CINDER:
                            DoCast(me, SPELL_FLAMING_CINDER);
                            events.ScheduleEvent(EVENT_FLAME_CINDER, 30000);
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
            return GetVaultOfArchavonAI<boss_koralonAI>(creature);
        }
};

/*######
##  Npc Flame Warder
######*/
class npc_flame_warder : public CreatureScript
{
    public:
        npc_flame_warder() : CreatureScript("npc_flame_warder") { }

        struct npc_flame_warderAI : public ScriptedAI
        {
            npc_flame_warderAI(Creature* creature) : ScriptedAI(creature)
            {
            }

            void Reset() override
            {
                events.Reset();
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                DoZoneInCombat();

                events.ScheduleEvent(EVENT_FW_LAVA_BIRST, 5000);
                events.ScheduleEvent(EVENT_FW_METEOR_FISTS, 10000);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_FW_LAVA_BIRST:
                            DoCastVictim(SPELL_FW_LAVA_BIRST);
                            events.ScheduleEvent(EVENT_FW_LAVA_BIRST, 15000);
                            break;
                        case EVENT_FW_METEOR_FISTS:
                            DoCast(me, SPELL_FW_METEOR_FISTS);
                            events.ScheduleEvent(EVENT_FW_METEOR_FISTS, 20000);
                            break;
                        default:
                            break;
                    }
                }

                DoMeleeAttackIfReady();
            }

        private:
            EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetVaultOfArchavonAI<npc_flame_warderAI>(creature);
        }
};

class spell_koralon_meteor_fists : public SpellScriptLoader
{
    public:
        spell_koralon_meteor_fists() : SpellScriptLoader("spell_koralon_meteor_fists") { }

        class spell_koralon_meteor_fists_AuraScript : public AuraScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_METEOR_FISTS_DAMAGE });
            }

            void TriggerFists(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
            {
                PreventDefaultAction();
                GetTarget()->CastSpell(eventInfo.GetProcTarget(), SPELL_METEOR_FISTS_DAMAGE, aurEff);
            }

            void Register() override
            {
                OnEffectProc.Register(&spell_koralon_meteor_fists_AuraScript::TriggerFists, EFFECT_0, SPELL_AURA_DUMMY);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_koralon_meteor_fists_AuraScript();
        }
};

class spell_koralon_meteor_fists_damage : public SpellScriptLoader
{
    public:
        spell_koralon_meteor_fists_damage() : SpellScriptLoader("spell_koralon_meteor_fists_damage") { }

        class spell_koralon_meteor_fists_damage_SpellScript : public SpellScript
        {
        public:
            spell_koralon_meteor_fists_damage_SpellScript()
            {
                _chainTargets = 0;
            }

        private:
            void FilterTargets(std::list<WorldObject*>& targets)
            {
                _chainTargets = targets.size();
            }

            void CalculateSplitDamage()
            {
                if (_chainTargets)
                    SetHitDamage(GetHitDamage() / (_chainTargets + 1));
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_koralon_meteor_fists_damage_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_TARGET_ENEMY);
                OnHit.Register(&spell_koralon_meteor_fists_damage_SpellScript::CalculateSplitDamage);
            }

        private:
            uint8 _chainTargets;
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_koralon_meteor_fists_damage_SpellScript();
        }
};

// 66690 - Flaming Cinder
class spell_koralon_flaming_cinder : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ uint32(spellInfo->Effects[EFFECT_0].CalcValue()) });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, GetCaster()->GetMap()->Is25ManRaid() ? 3 : 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_koralon_flaming_cinder::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_koralon_flaming_cinder::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

class spell_flame_warder_meteor_fists : public SpellScriptLoader
{
    public:
        spell_flame_warder_meteor_fists() : SpellScriptLoader("spell_flame_warder_meteor_fists") { }

        class spell_flame_warder_meteor_fists_AuraScript : public AuraScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_FW_METEOR_FISTS_DAMAGE });
            }

            void TriggerFists(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
            {
                PreventDefaultAction();
                GetTarget()->CastSpell(eventInfo.GetProcTarget(), SPELL_FW_METEOR_FISTS_DAMAGE, aurEff);
            }

            void Register() override
            {
                OnEffectProc.Register(&spell_flame_warder_meteor_fists_AuraScript::TriggerFists, EFFECT_0, SPELL_AURA_DUMMY);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_flame_warder_meteor_fists_AuraScript();
        }
};
}

void AddSC_boss_koralon()
{
    using namespace VaultOfArchavon;
    using namespace VaultOfArchavon::Koralon;
    new boss_koralon();
    new npc_flame_warder();
    new spell_koralon_meteor_fists();
    new spell_koralon_meteor_fists_damage();
    RegisterSpellScript(spell_koralon_flaming_cinder);
    new spell_flame_warder_meteor_fists();
}
