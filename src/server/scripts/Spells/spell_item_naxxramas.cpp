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

/*
 * Set bonuses, trinkets and weapons of the heroic modes of Naxxramas.
 * The names of the scripts in this file start with "spell_item_nax40_".
 */

#include "ScriptMgr.h"
#include "CombatManager.h"
#include "Containers.h"
#include "Group.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellHistory.h"
#include "SpellMgr.h"
#include "SpellScript.h"

namespace Spells::Items::Naxxramas
{
enum NaxxramasItemSpells
{
    // Set bonuses
    SPELL_BONESCYTHE_HARVEST_HEAL       = 131062,
    SPELL_REVEALED_FLAW                 = 131063,
    SPELL_ARMOR_OF_FAITH                = 131072,

    // Weapons
    SPELL_GUARDIANS_ECHO_HEAL           = 131401,
    SPELL_ASHEN_VERDICT_SHIELD          = 131421,
    SPELL_OATH_OF_MOGRAINE_PROTECTION   = 131424,
    SPELL_OATH_OF_MOGRAINE_COOLDOWN     = 131425,

    // Class spells
    SPELL_DRUID_STARSURGE               = 78674,
    SPELL_PALADIN_HOLY_SHOCK_HEAL       = 25914,
    SPELL_PRIEST_PENANCE_HEAL           = 47750,
    SPELL_PRIEST_SHADOW_ORB             = 77487,
    SPELL_SHAMAN_LIGHTNING_SHIELD       = 324,
    SPELL_SHAMAN_MAELSTROM_WEAPON       = 53817
};

// The spells of a trinket follow the id of its equip effect
enum NaxxramasTrinketSpellOffsets
{
    TRINKET_OFFSET_HASTE                = 2,
    TRINKET_OFFSET_CRITICAL_STRIKE      = 3,
    TRINKET_OFFSET_MASTERY              = 4,
    TRINKET_OFFSET_STRENGTH             = 2,
    TRINKET_OFFSET_AGILITY              = 3,
    TRINKET_OFFSET_INTELLECT            = 4,
    TRINKET_OFFSET_EXTRA                = 5,
    TRINKET_OFFSET_EXTRA_2              = 6
};

static uint32 GetTalentTree(Unit const* unit)
{
    if (Player const* player = unit->ToPlayer())
        return player->GetPrimaryTalentTree(player->GetActiveSpec());

    return 0;
}

// Combat rating that helps the specialization of the wearer the most
static uint32 GetRatingOffset(Unit const* unit)
{
    switch (GetTalentTree(unit))
    {
        case TALENT_TREE_WARRIOR_PROTECTION:
        case TALENT_TREE_PALADIN_PROTECTION:
        case TALENT_TREE_PALADIN_RETRIBUTION:
        case TALENT_TREE_ROGUE_ASSASSINATION:
        case TALENT_TREE_PRIEST_DISCIPLINE:
        case TALENT_TREE_DEATH_KNIGHT_BLOOD:
        case TALENT_TREE_SHAMAN_ENHANCEMENT:
        case TALENT_TREE_MAGE_ARCANE:
        case TALENT_TREE_WARLOCK_DEMONOLOGY:
        case TALENT_TREE_DRUID_FERAL_COMBAT:
            return TRINKET_OFFSET_MASTERY;
        case TALENT_TREE_WARRIOR_ARMS:
        case TALENT_TREE_WARRIOR_FURY:
        case TALENT_TREE_HUNTER_MARKSMANSHIP:
        case TALENT_TREE_MAGE_FIRE:
            return TRINKET_OFFSET_CRITICAL_STRIKE;
        default:
            return TRINKET_OFFSET_HASTE;
    }
}

// Living member of the group within range and line of sight who has the lowest health in percent
static Player* SelectMostInjuredMember(Player* player, float range, Unit const* except = nullptr)
{
    Player* result = nullptr;
    auto check = [&](Player* member)
    {
        if (!member || member == except || !member->IsAlive() || !player->IsWithinDistInMap(member, range) || !player->IsWithinLOSInMap(member))
            return;

        if (!result || member->GetHealthPct() < result->GetHealthPct())
            result = member;
    };

    check(player);
    if (Group* group = player->GetGroup())
        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            if (itr->GetSource() != player)
                check(itr->GetSource());

    return result;
}

// Adds stacks of a buff that is limited by its own stack amount
static void AddStacks(Unit* target, uint32 spellId, uint8 stacks)
{
    target->CastSpell(target, spellId, true);
    if (Aura* aura = target->GetAura(spellId, target->GetGUID()))
        aura->SetStackAmount(uint8(std::min<uint32>(aura->GetStackAmount() + stacks - 1, aura->GetSpellInfo()->StackAmount)));
}

// 131011 - Item - Warrior Naxxramas Protection 4P Bonus
class spell_item_nax40_cheat_death : public AuraScript
{
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damageInfo = eventInfo.GetDamageInfo();
        // The damage has already been dealt
        return damageInfo && damageInfo->GetDamage() && GetTarget()->IsAlive()
            && GetTarget()->HealthBelowPct(GetSpellInfo()->Effects[EFFECT_0].BasePoints);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, aurEff);
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_cheat_death::CheckProc);
        OnEffectProc.Register(&spell_item_nax40_cheat_death::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 131040 - Item - Paladin Naxxramas Retribution 2P Bonus
class spell_item_nax40_art_of_war : public AuraScript
{
    // Only The Art of War makes Exorcism an instant spell
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Spell const* spell = eventInfo.GetProcSpell();
        return spell && !spell->GetCastTime();
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_art_of_war::CheckProc);
    }
};

// 131060 - Item - Rogue Naxxramas 2P Bonus
class spell_item_nax40_bonescythe_harvest : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BONESCYTHE_HARVEST_HEAL });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        if (Player* target = SelectMostInjuredMember(GetTarget()->ToPlayer(), float(aurEff->GetAmount())))
            GetTarget()->CastSpell(target, SPELL_BONESCYTHE_HARVEST_HEAL, aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_bonescythe_harvest::HandleProc, EFFECT_1, SPELL_AURA_DUMMY);
    }
};

// 131061 - Item - Rogue Naxxramas 4P Bonus
class spell_item_nax40_revealed_flaw : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_REVEALED_FLAW });
    }

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        Player const* player = GetTarget()->ToPlayer();
        return player && roll_chance_i(player->GetComboPoints() * GetSpellInfo()->Effects[EFFECT_0].BasePoints);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        GetTarget()->CastSpell(GetTarget(), SPELL_REVEALED_FLAW, aurEff);
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_revealed_flaw::CheckProc);
        OnEffectProc.Register(&spell_item_nax40_revealed_flaw::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131070 - Item - Priest Naxxramas Healer 2P Bonus
class spell_item_nax40_armor_of_faith : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ARMOR_OF_FAITH });
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        HealInfo* healInfo = eventInfo.GetHealInfo();
        Unit* target = eventInfo.GetProcTarget();
        if (!healInfo || !target)
            return;

        int32 absorb = CalculatePct(int32(healInfo->GetHeal()), aurEff->GetAmount());

        // What is left of the previous armor is not lost
        if (AuraEffect const* armor = target->GetAuraEffect(SPELL_ARMOR_OF_FAITH, EFFECT_0, GetTarget()->GetGUID()))
            absorb += armor->GetAmount();

        absorb = std::min(absorb, int32(target->CountPctFromMaxHealth(40)));
        if (absorb > 0)
            GetTarget()->CastSpell(target, SPELL_ARMOR_OF_FAITH, CastSpellExtraArgs(aurEff).AddSpellBP0(absorb));
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_armor_of_faith::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131121 - Item - Shaman Naxxramas Enhancement 4P Bonus
class spell_item_nax40_maelstrom_power : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHAMAN_MAELSTROM_WEAPON });
    }

    bool CheckProc(ProcEventInfo& /*eventInfo*/)
    {
        Aura const* maelstrom = GetTarget()->GetAura(SPELL_SHAMAN_MAELSTROM_WEAPON);
        return maelstrom && maelstrom->GetStackAmount() >= maelstrom->GetSpellInfo()->StackAmount;
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_maelstrom_power::CheckProc);
    }
};

// 131200, 131210 - Kiss of the Spider
// 131240, 131250 - The Restrained Essence of Sapphiron
// 131280, 131290 - Eye of the Dead
class spell_item_nax40_spec_rating : public AuraScript
{
    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        GetTarget()->CastSpell(GetTarget(), GetId() + GetRatingOffset(GetTarget()), aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_spec_rating::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131221, 131231 - Slayer's Crest
// 131261, 131271 - Eye of Diminution
class spell_item_nax40_spec_rating_use : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        // The equip effect precedes the use effect
        caster->CastSpell(caster, GetSpellInfo()->Id - 1 + GetRatingOffset(caster), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_item_nax40_spec_rating_use::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 131222 - 131224, 131232 - 131234 - Slayer's Fury
class spell_item_nax40_slayers_fury : public AuraScript
{
    static constexpr int32 EXECUTE_HEALTH_PCT = 35;
    static constexpr int32 EXTRA_DURATION = 5 * IN_MILLISECONDS;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (auto const& ref : GetTarget()->GetCombatManager().GetPvECombatRefs())
        {
            if (!ref.second->GetOther(GetTarget())->HealthBelowPct(EXECUTE_HEALTH_PCT))
                continue;

            SetMaxDuration(GetMaxDuration() + EXTRA_DURATION);
            SetDuration(GetMaxDuration());
            break;
        }
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_item_nax40_slayers_fury::HandleApply, EFFECT_0, SPELL_AURA_MOD_RATING, AURA_EFFECT_HANDLE_REAL);
    }
};

// 131242 - 131244, 131252 - 131254 - Essence of Sapphiron
class spell_item_nax40_essence_of_sapphiron : public AuraScript
{
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // The explosion must not pull enemies who are not part of the fight
        auto isEnemyInCombat = [player](Unit* unit)
        {
            return unit && player->IsValidAttackTarget(unit) && player->IsInCombatWith(unit);
        };

        Unit* enemy = player->GetSelectedUnit();
        if (!isEnemyInCombat(enemy))
            enemy = player->GetVictim();

        // The offsets of the three ratings are below the one of the explosion
        if (isEnemyInCombat(enemy))
            player->CastSpell(enemy, GetId() - GetId() % 10 + TRINKET_OFFSET_EXTRA, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_item_nax40_essence_of_sapphiron::HandleRemove, EFFECT_0, SPELL_AURA_MOD_RATING, AURA_EFFECT_HANDLE_REAL);
    }
};

// 131281, 131291 - Eye of the Dead
class spell_item_nax40_eye_of_the_dead : public AuraScript
{
    // Every healing spell uses up a charge, including those that only heal over time
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        if (eventInfo.GetSpellTypeMask() & PROC_SPELL_TYPE_HEAL)
            return true;

        SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
        return spellInfo && spellInfo->HasAura(SPELL_AURA_PERIODIC_HEAL);
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_eye_of_the_dead::CheckProc);
    }
};

// 131301, 131311 - Warmth of Forgiveness
class spell_item_nax40_warmth_of_forgiveness : public SpellScript
{
    bool Load() override
    {
        return GetCaster()->GetTypeId() == TYPEID_PLAYER;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Player* target = SelectMostInjuredMember(GetCaster()->ToPlayer(), 40.0f))
            GetCaster()->CastSpell(target, GetSpellInfo()->Id - 1 + TRINKET_OFFSET_EXTRA_2, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_item_nax40_warmth_of_forgiveness::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// 131340, 131350 - Loatheb's Reflection
class spell_item_nax40_loathebs_reflection : public AuraScript
{
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        DamageInfo* damageInfo = eventInfo.GetDamageInfo();
        // The damage has already been dealt
        return damageInfo && damageInfo->GetDamage() && GetTarget()->IsAlive()
            && GetTarget()->HealthBelowPct(GetSpellInfo()->Effects[EFFECT_0].BasePoints);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        int32 absorb = CalculatePct(int32(eventInfo.GetDamageInfo()->GetDamage()), GetSpellInfo()->Effects[EFFECT_1].BasePoints);
        GetTarget()->CastSpell(GetTarget(), GetId() + TRINKET_OFFSET_EXTRA, CastSpellExtraArgs(aurEff).AddSpellBP0(absorb));
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_loathebs_reflection::CheckProc);
        OnEffectProc.Register(&spell_item_nax40_loathebs_reflection::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131360, 131370 - Mark of the Champion (strength or agility)
class spell_item_nax40_mark_of_the_champion_phys : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHAMAN_MAELSTROM_WEAPON });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    void Energize(PowerType power, int32 amount)
    {
        GetTarget()->EnergizeBySpell(GetTarget(), GetId() + TRINKET_OFFSET_EXTRA, amount, power);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        Player* target = GetTarget()->ToPlayer();
        uint32 attribute = TRINKET_OFFSET_AGILITY;

        switch (GetTalentTree(target))
        {
            case TALENT_TREE_WARRIOR_ARMS:
            case TALENT_TREE_WARRIOR_FURY:
            case TALENT_TREE_WARRIOR_PROTECTION:
                attribute = TRINKET_OFFSET_STRENGTH;
                Energize(POWER_RAGE, 300);
                break;
            case TALENT_TREE_PALADIN_PROTECTION:
            case TALENT_TREE_PALADIN_RETRIBUTION:
                attribute = TRINKET_OFFSET_STRENGTH;
                Energize(POWER_HOLY_POWER, 3);
                break;
            case TALENT_TREE_DEATH_KNIGHT_BLOOD:
            case TALENT_TREE_DEATH_KNIGHT_FROST:
            case TALENT_TREE_DEATH_KNIGHT_UNHOLY:
                attribute = TRINKET_OFFSET_STRENGTH;
                Energize(POWER_RUNIC_POWER, 300);
                break;
            case TALENT_TREE_HUNTER_BEAST_MASTERY:
            case TALENT_TREE_HUNTER_MARKSMANSHIP:
            case TALENT_TREE_HUNTER_SURVIVAL:
                Energize(POWER_FOCUS, 50);
                break;
            case TALENT_TREE_SHAMAN_ENHANCEMENT:
                AddStacks(target, SPELL_SHAMAN_MAELSTROM_WEAPON, 5);
                break;
            default:
                if (target->GetPowerType() == POWER_RAGE)
                    Energize(POWER_RAGE, 300);
                else
                    Energize(POWER_ENERGY, 60);
                break;
        }

        target->CastSpell(target, GetId() + attribute, aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_mark_of_the_champion_phys::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131380, 131390 - Mark of the Champion (intellect)
class spell_item_nax40_mark_of_the_champion_magic : public AuraScript
{
    static constexpr uint8 MAX_LIGHTNING_SHIELD_CHARGES = 9;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DRUID_STARSURGE, SPELL_PRIEST_SHADOW_ORB, SPELL_SHAMAN_LIGHTNING_SHIELD });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    void Energize(PowerType power, int32 amount)
    {
        GetTarget()->EnergizeBySpell(GetTarget(), GetId() + TRINKET_OFFSET_EXTRA, amount, power);
    }

    void AddLightningShieldCharges(uint8 charges)
    {
        Unit* target = GetTarget();
        if (!target->HasAura(SPELL_SHAMAN_LIGHTNING_SHIELD, target->GetGUID()))
            target->CastSpell(target, SPELL_SHAMAN_LIGHTNING_SHIELD, true);

        // Rolling Thunder raises the limit
        if (Aura* shield = target->GetAura(SPELL_SHAMAN_LIGHTNING_SHIELD, target->GetGUID()))
            shield->SetCharges(std::max<uint8>(shield->GetCharges(), std::min<uint8>(shield->GetCharges() + charges, MAX_LIGHTNING_SHIELD_CHARGES)));
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        Player* target = GetTarget()->ToPlayer();

        switch (GetTalentTree(target))
        {
            case TALENT_TREE_SHAMAN_ELEMENTAL:
                AddLightningShieldCharges(3);
                break;
            case TALENT_TREE_PRIEST_SHADOW:
                AddStacks(target, SPELL_PRIEST_SHADOW_ORB, 3);
                break;
            case TALENT_TREE_DRUID_BALANCE:
                target->GetSpellHistory()->ResetCooldown(SPELL_DRUID_STARSURGE, true);
                break;
            case TALENT_TREE_WARLOCK_AFFLICTION:
            case TALENT_TREE_WARLOCK_DEMONOLOGY:
            case TALENT_TREE_WARLOCK_DESTRUCTION:
                Energize(POWER_SOUL_SHARDS, 1);
                break;
            default:
                Energize(POWER_MANA, CalculatePct(int32(target->GetMaxPower(POWER_MANA)), 6));
                break;
        }

        target->CastSpell(target, GetId() + TRINKET_OFFSET_INTELLECT, aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_mark_of_the_champion_magic::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131400 - Guardian's Echo (Atiesh, Greatstaff of the Guardian)
class spell_item_nax40_atiesh_echo : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_GUARDIANS_ECHO_HEAL, SPELL_PALADIN_HOLY_SHOCK_HEAL, SPELL_PRIEST_PENANCE_HEAL });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    // Holy Shock and Penance heal by a triggered spell, no other triggered heal is repeated
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        Spell const* spell = eventInfo.GetProcSpell();
        SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
        return spell && spellInfo && (!spell->IsTriggered() || spellInfo->Id == SPELL_PALADIN_HOLY_SHOCK_HEAL || spellInfo->Id == SPELL_PRIEST_PENANCE_HEAL);
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        HealInfo* healInfo = eventInfo.GetHealInfo();
        if (!healInfo || !healInfo->GetHeal())
            return;

        if (Player* target = SelectMostInjuredMember(GetTarget()->ToPlayer(), 40.0f, eventInfo.GetProcTarget()))
        {
            int32 heal = CalculatePct(int32(healInfo->GetHeal()), aurEff->GetAmount());
            GetTarget()->CastSpell(target, SPELL_GUARDIANS_ECHO_HEAL, CastSpellExtraArgs(aurEff).AddSpellBP0(heal));
        }
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_item_nax40_atiesh_echo::CheckProc);
        OnEffectProc.Register(&spell_item_nax40_atiesh_echo::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131420 - Ashen Verdict (Corrupted Ashbringer)
class spell_item_nax40_ashen_verdict : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ASHEN_VERDICT_SHIELD });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        Player* target = GetTarget()->ToPlayer();
        target->CastSpell(target, SPELL_ASHEN_VERDICT_SHIELD, CastSpellExtraArgs(aurEff).AddSpellBP0(target->CountPctFromMaxHealth(aurEff->GetAmount())));

        switch (target->getClass())
        {
            case CLASS_WARRIOR:
                target->EnergizeBySpell(target, SPELL_ASHEN_VERDICT_SHIELD, 300, POWER_RAGE);
                break;
            case CLASS_PALADIN:
                target->EnergizeBySpell(target, SPELL_ASHEN_VERDICT_SHIELD, 3, POWER_HOLY_POWER);
                break;
            case CLASS_DRUID:
                if (target->GetPowerType() == POWER_RAGE)
                    target->EnergizeBySpell(target, SPELL_ASHEN_VERDICT_SHIELD, 300, POWER_RAGE);
                break;
            case CLASS_DEATH_KNIGHT:
                for (uint8 i = 0; i < MAX_RUNES; ++i)
                {
                    if (target->GetBaseRune(i) != RuneType::Blood || target->GetRuneCooldown(i) <= 0.0f)
                        continue;

                    target->SetRuneCooldown(i, 0.0f);
                    target->AddRunePower(1 << i);
                    break;
                }
                break;
            default:
                break;
        }
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_item_nax40_ashen_verdict::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 131423 - Oath of Mograine (Corrupted Ashbringer)
class spell_item_nax40_oath_of_mograine : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_OATH_OF_MOGRAINE_PROTECTION, SPELL_OATH_OF_MOGRAINE_COOLDOWN });
    }

    bool Load() override
    {
        return GetUnitOwner()->GetTypeId() == TYPEID_PLAYER;
    }

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        // Set absorbtion amount to unlimited
        amount = -1;
    }

    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* target = GetTarget();
        if (target->HasAura(SPELL_OATH_OF_MOGRAINE_COOLDOWN))
            return;

        // The order of absorb effects is not fixed, shields that will still be used must not be ignored
        uint64 effectiveHealth = target->GetHealth();
        for (AuraEffect const* absorb : target->GetAuraEffectsByType(SPELL_AURA_SCHOOL_ABSORB))
            if (absorb->GetAmount() > 0 && (absorb->GetMiscValue() & dmgInfo.GetSchoolMask()))
                effectiveHealth += absorb->GetAmount();

        if (dmgInfo.GetDamage() < effectiveHealth)
            return;

        target->CastSpell(target, SPELL_OATH_OF_MOGRAINE_COOLDOWN, aurEff);
        target->CastSpell(target, SPELL_OATH_OF_MOGRAINE_PROTECTION, aurEff);

        absorbAmount = dmgInfo.GetDamage();
        target->SetHealth(target->CountPctFromMaxHealth(GetSpellInfo()->Effects[EFFECT_1].BasePoints));
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_item_nax40_oath_of_mograine::CalculateAmount, EFFECT_0, SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb.Register(&spell_item_nax40_oath_of_mograine::Absorb, EFFECT_0);
    }
};

// 131431, 131436 - Wrath of Menethil
class spell_item_nax40_menethils_wrath : public AuraScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_0].TriggerSpell });
    }

    // The strength has no duration of its own
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(GetSpellInfo()->Effects[EFFECT_0].TriggerSpell);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_item_nax40_menethils_wrath::HandleRemove, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// 131441, 131446 - Soul Chase
class spell_item_nax40_soul_chase : public SpellScript
{
    static constexpr std::size_t MAX_ALLIES = 3;

    // The limit of the spell counts the caster, who must not lose his share to a fourth ally
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove(GetCaster());
        Trinity::Containers::RandomResize(targets, MAX_ALLIES);
        targets.push_back(GetCaster());
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_item_nax40_soul_chase::FilterTargets, EFFECT_1, TARGET_UNIT_CASTER_AREA_RAID);
    }
};

// 131471, 131476 - Hungering Cold
class spell_item_nax40_hungering_cold : public SpellScript
{
    void CalculateDamage(SpellEffIndex effIndex)
    {
        // The value is given in tenths of a percent of the maximum health of the caster
        SetEffectValue(CalculatePct(int32(GetCaster()->GetMaxHealth()), GetSpellInfo()->Effects[effIndex].BasePoints / 10.0f));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_item_nax40_hungering_cold::CalculateDamage, EFFECT_0, SPELL_EFFECT_HEALTH_LEECH);
    }
};
}

void AddSC_item_naxxramas_spell_scripts()
{
    using namespace Spells::Items::Naxxramas;
    RegisterSpellScript(spell_item_nax40_cheat_death);
    RegisterSpellScript(spell_item_nax40_art_of_war);
    RegisterSpellScript(spell_item_nax40_bonescythe_harvest);
    RegisterSpellScript(spell_item_nax40_revealed_flaw);
    RegisterSpellScript(spell_item_nax40_armor_of_faith);
    RegisterSpellScript(spell_item_nax40_maelstrom_power);
    RegisterSpellScript(spell_item_nax40_spec_rating);
    RegisterSpellScript(spell_item_nax40_spec_rating_use);
    RegisterSpellScript(spell_item_nax40_slayers_fury);
    RegisterSpellScript(spell_item_nax40_essence_of_sapphiron);
    RegisterSpellScript(spell_item_nax40_eye_of_the_dead);
    RegisterSpellScript(spell_item_nax40_warmth_of_forgiveness);
    RegisterSpellScript(spell_item_nax40_loathebs_reflection);
    RegisterSpellScript(spell_item_nax40_mark_of_the_champion_phys);
    RegisterSpellScript(spell_item_nax40_mark_of_the_champion_magic);
    RegisterSpellScript(spell_item_nax40_atiesh_echo);
    RegisterSpellScript(spell_item_nax40_ashen_verdict);
    RegisterSpellScript(spell_item_nax40_oath_of_mograine);
    RegisterSpellScript(spell_item_nax40_menethils_wrath);
    RegisterSpellScript(spell_item_nax40_soul_chase);
    RegisterSpellScript(spell_item_nax40_hungering_cold);
}
