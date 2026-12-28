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
#include "black_temple.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"

namespace BlackTemple
{
enum Spells
{
    // Wrathbone Flayer
    SPELL_CLEAVE                = 15496,
    SPELL_IGNORED               = 39544,
    SPELL_SUMMON_CHANNEL        = 40094,

    // Angered Soul Fragment
    SPELL_GREATER_INVISIBILITY  = 41253,
    SPELL_ANGER                 = 41986,

    // Hungering Soul Fragment
    SPELL_CONSUMING_STRIKES     = 41249,

    // Illidari Nightlord
    SPELL_SHADOW_INFERNO_DAMAGE = 39646,

    // Coilskar Harpooner
    SPELL_FIXATE_HARPOONER      = 40085,

    // Illidari Heartseeker
    SPELL_CHEST_PAINS           = 41356,

    // Sister of Pain & Sister of Pleasure
    SPELL_SHARED_BONDS          = 41363
};

enum Creatures
{
    NPC_BLOOD_MAGE               = 22945,
    NPC_DEATHSHAPER              = 22882,
    NPC_SHADOWMOON_FALLEN        = 23371
};

enum Events
{
    // Wrathbone Flayer
    EVENT_GET_CHANNELERS = 1,
    EVENT_SET_CHANNELERS,
    EVENT_CLEAVE,
    EVENT_IGNORED
};

enum Misc
{
    GROUP_OUT_OF_COMBAT = 1
};

struct npc_wrathbone_flayer : public ScriptedAI
{
    npc_wrathbone_flayer(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
        _instance = creature->GetInstanceScript();
    }

    void Initialize()
    {
        _enteredCombat = false;
    }

    void Reset() override
    {
        _events.ScheduleEvent(EVENT_GET_CHANNELERS, 3s);
        Initialize();
        _bloodmageList.clear();
        _deathshaperList.clear();
    }

    void JustDied(Unit* /*killer*/) override { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_CLEAVE, 5s);
        _events.ScheduleEvent(EVENT_IGNORED, 7s);
        _enteredCombat = true;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_enteredCombat)
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GET_CHANNELERS:
                    {
                        std::list<Creature*> BloodMageList;
                        me->GetCreatureListWithEntryInGrid(BloodMageList, NPC_BLOOD_MAGE, 15.0f);

                        if (!BloodMageList.empty())
                            for (std::list<Creature*>::const_iterator itr = BloodMageList.begin(); itr != BloodMageList.end(); ++itr)
                            {
                                _bloodmageList.push_back((*itr)->GetGUID());
                                if ((*itr)->isDead())
                                    (*itr)->Respawn();
                            }

                        std::list<Creature*> DeathShaperList;
                        me->GetCreatureListWithEntryInGrid(DeathShaperList, NPC_DEATHSHAPER, 15.0f);

                        if (!DeathShaperList.empty())
                            for (std::list<Creature*>::const_iterator itr = DeathShaperList.begin(); itr != DeathShaperList.end(); ++itr)
                            {
                                _deathshaperList.push_back((*itr)->GetGUID());
                                if ((*itr)->isDead())
                                    (*itr)->Respawn();
                            }

                        _events.ScheduleEvent(EVENT_SET_CHANNELERS, 3s);

                        break;
                    }
                    case EVENT_SET_CHANNELERS:
                    {
                        for (ObjectGuid guid : _bloodmageList)
                            if (Creature* bloodmage = ObjectAccessor::GetCreature(*me, guid))
                                bloodmage->CastSpell(nullptr, SPELL_SUMMON_CHANNEL);

                        for (ObjectGuid guid : _deathshaperList)
                            if (Creature* deathshaper = ObjectAccessor::GetCreature(*me, guid))
                                deathshaper->CastSpell(nullptr, SPELL_SUMMON_CHANNEL);

                        _events.ScheduleEvent(EVENT_SET_CHANNELERS, 12s);

                        break;
                    }
                    default:
                        break;
                }
            }
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CLEAVE:
                    DoCastVictim(SPELL_CLEAVE);
                    _events.ScheduleEvent(EVENT_CLEAVE, 1s, 2s);
                    break;
                case EVENT_IGNORED:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        DoCast(target, SPELL_IGNORED);
                    _events.ScheduleEvent(EVENT_IGNORED, 10s);
                    break;
                default:
                    break;
            }
        }
        DoMeleeAttackIfReady();
    }

private:
    InstanceScript* _instance;
    EventMap _events;
    GuidList _bloodmageList;
    GuidList _deathshaperList;
    bool _enteredCombat;
};

struct npc_angered_soul_fragment : public ScriptedAI
{
    npc_angered_soul_fragment(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();

        _scheduler.Schedule(Seconds(1), GROUP_OUT_OF_COMBAT, [this](TaskContext invi)
        {
            DoCastSelf(SPELL_GREATER_INVISIBILITY);

            /* Workaround - On Retail creature appear and "vanish" again periodically, but i cant find packets
            with UPDATE_AURA on sniffs about it */
            _scheduler.Schedule(Seconds(5), Seconds(10), GROUP_OUT_OF_COMBAT, [this](TaskContext /*context*/)
            {
                me->RemoveAurasDueToSpell(SPELL_GREATER_INVISIBILITY);
            });

            invi.Repeat(Seconds(15), Seconds(25));
        });
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        me->RemoveAurasDueToSpell(SPELL_GREATER_INVISIBILITY);

        _scheduler.CancelGroup(GROUP_OUT_OF_COMBAT);
        _scheduler.Schedule(Seconds(1), [this](TaskContext anger)
        {
            Unit* target = me->GetVictim();
            if (target && me->IsWithinMeleeRange(target))
                DoCastSelf(SPELL_ANGER);
            else
                anger.Repeat(Seconds(1));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
};

// 39575 - Charge Frenzy
class spell_ashtongue_feral_spirit_charge_frenzy : public AuraScript
{
    void OnPeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Creature* spirit = GetTarget()->ToCreature())
            if (spirit->IsAIEnabled())
                if (Unit* target = spirit->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 50.0f, true))
                    spirit->CastSpell(target, GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_ashtongue_feral_spirit_charge_frenzy::OnPeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 41248 - Consuming Strikes
class spell_soul_fragment_consuming_strikes : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CONSUMING_STRIKES });
    }

    // The spell that the aura triggers does not exist in the client
    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        DamageInfo* damageInfo = eventInfo.GetDamageInfo();
        if (!damageInfo || !damageInfo->GetDamage())
            return;

        GetTarget()->CastSpell(GetTarget(), SPELL_CONSUMING_STRIKES, CastSpellExtraArgs(aurEff).AddSpellBP0(damageInfo->GetDamage()));
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_soul_fragment_consuming_strikes::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 41986 - Anger
class spell_soul_fragment_anger : public SpellScript
{
    void HandleKill()
    {
        if (Creature* caster = GetCaster()->ToCreature())
            caster->DespawnOrUnsummon(Milliseconds(200));
    }

    void Register() override
    {
        AfterCast.Register(&spell_soul_fragment_anger::HandleKill);
    }
};

// 39645 - Shadow Inferno
class spell_illidari_nightlord_shadow_inferno : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHADOW_INFERNO_DAMAGE });
    }

    void OnPeriodic(AuraEffect const* aurEffect)
    {
        PreventDefaultAction();
        int32 bp = aurEffect->GetTickNumber() * aurEffect->GetAmount();
        GetUnitOwner()->CastSpell(GetUnitOwner(), SPELL_SHADOW_INFERNO_DAMAGE, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellBP0(bp));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_illidari_nightlord_shadow_inferno::OnPeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

/* 39649 - Summon Shadowfiends
   41072 - Bloodbolt */
class spell_black_temple_trigger_effect_value : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ uint32(spellInfo->Effects[EFFECT_0].CalcValue()) });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_black_temple_trigger_effect_value::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 40081 - Free Friend
class spell_coilskar_general_free_friend : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->RemoveAurasWithMechanic(IMMUNE_TO_MOVEMENT_IMPAIRMENT_AND_LOSS_CONTROL_MASK);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_coilskar_general_free_friend::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 40084 - Harpooner's Mark
class spell_coilskar_harpooner_mark : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FIXATE_HARPOONER });
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        // Taunts a nearby Dragon Turtle
        GetTarget()->CastSpell(nullptr, SPELL_FIXATE_HARPOONER, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_coilskar_harpooner_mark::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 40892 - Fixate
class spell_dragonmaw_wyrmcaller_fixate : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ uint32(spellInfo->Effects[EFFECT_2].CalcValue()) });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_dragonmaw_wyrmcaller_fixate::HandleScript, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 41071 - Raise Dead
class spell_shadowmoon_deathshaper_raise_dead : public SpellScript
{
    // Only one skeleton can be raised per corpse. The skeletons themselves leave no usable corpse
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        std::list<Creature*> skeletons;
        GetCaster()->GetCreatureListWithEntryInGrid(skeletons, NPC_SHADOWMOON_FALLEN, 2 * GetSpellInfo()->Effects[EFFECT_0].CalcRadius());

        targets.remove_if([&skeletons](WorldObject const* target)
        {
            if (target->GetEntry() == NPC_SHADOWMOON_FALLEN)
                return true;

            return std::any_of(skeletons.begin(), skeletons.end(), [target](Creature const* skeleton)
            {
                return skeleton->GetHomePosition().GetExactDist2d(target) < 1.0f;
            });
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_shadowmoon_deathshaper_raise_dead::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 41170 - Curse of the Bleakheart
class spell_illidari_heartseeker_curse_of_the_bleakheart : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CHEST_PAINS });
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        if (roll_chance_i(20))
            GetTarget()->CastSpell(GetTarget(), SPELL_CHEST_PAINS, true);
    }

    void Register() override
    {
        DoEffectCalcPeriodic.Register(&spell_illidari_heartseeker_curse_of_the_bleakheart::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic.Register(&spell_illidari_heartseeker_curse_of_the_bleakheart::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 41171 - Skeleton Shot
class spell_illidari_heartseeker_skeleton_shot : public AuraScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ uint32(spellInfo->Effects[EFFECT_2].CalcValue()) });
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByDeath))
            GetTarget()->CastSpell(GetTarget(), uint32(GetSpellInfo()->Effects[EFFECT_2].CalcValue()), true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_illidari_heartseeker_skeleton_shot::OnRemove, EFFECT_1, SPELL_AURA_PERIODIC_DAMAGE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 41362 - Shared Bonds
class spell_sister_of_pain_shared_bonds : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHARED_BONDS });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        // The aura is an endless channel. As a real cast it would keep the sisters from using any other ability
        GetCaster()->AddAura(SPELL_SHARED_BONDS, GetHitUnit());
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_sister_of_pain_shared_bonds::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_black_temple()
{
    using namespace BlackTemple;
    RegisterBlackTempleCreatureAI(npc_wrathbone_flayer);
    RegisterBlackTempleCreatureAI(npc_angered_soul_fragment);
    RegisterSpellScript(spell_ashtongue_feral_spirit_charge_frenzy);
    RegisterSpellScript(spell_soul_fragment_consuming_strikes);
    RegisterSpellScript(spell_soul_fragment_anger);
    RegisterSpellScript(spell_illidari_nightlord_shadow_inferno);
    RegisterSpellScript(spell_black_temple_trigger_effect_value);
    RegisterSpellScript(spell_coilskar_general_free_friend);
    RegisterSpellScript(spell_coilskar_harpooner_mark);
    RegisterSpellScript(spell_dragonmaw_wyrmcaller_fixate);
    RegisterSpellScript(spell_shadowmoon_deathshaper_raise_dead);
    RegisterSpellScript(spell_illidari_heartseeker_curse_of_the_bleakheart);
    RegisterSpellScript(spell_illidari_heartseeker_skeleton_shot);
    RegisterSpellScript(spell_sister_of_pain_shared_bonds);
}
