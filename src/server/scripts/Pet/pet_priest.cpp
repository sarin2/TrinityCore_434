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
 * Ordered alphabetically using scriptname.
 * Scriptnames of files in this file should be prefixed with "npc_pet_pri_".
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "PetAI.h"
#include "SpellAuraEffects.h"

namespace Pets::Priest
{
enum PriestSpells
{
    SPELL_PRIEST_GLYPH_OF_SHADOWFIEND       = 58228,
    SPELL_PRIEST_SHADOWFIEND_DEATH          = 57989,
    SPELL_PRIEST_LIGHTWELL_CHARGES          = 59907,
    SPELL_PRIEST_PET_SCALING_05             = 89962,

    // Shadowfiend and Shadowy Apparition
    SPELL_PRIEST_ITEM_T13_SHADOW_4P_BONUS   = 105844,
    SPELL_PRIEST_SHADOW_ORB                 = 77487,

    // Shadowy Apparition
    SPELL_PRIEST_APPARITION_CLONE_CASTER    = 87213,
    SPELL_PRIEST_APPARITION_VISUAL          = 87427,
    SPELL_PRIEST_APPARITION_DEATH_VISUAL    = 87529,
    SPELL_PRIEST_APPARITION_DAMAGE          = 87532
};

// 105844 - Item - Priest T13 Shadow 4P Bonus (Shadowfiend and Shadowy Apparition)
// Has to be called whenever one of the two damages an enemy
void HandleT13ShadowBonus(Unit* priest)
{
    AuraEffect const* chance = priest->GetAuraEffect(SPELL_PRIEST_ITEM_T13_SHADOW_4P_BONUS, EFFECT_0);
    AuraEffect const* orbCount = priest->GetAuraEffect(SPELL_PRIEST_ITEM_T13_SHADOW_4P_BONUS, EFFECT_1);
    if (!chance || !orbCount || !roll_chance_i(chance->GetAmount()))
        return;

    // The orbs are as strong as those of the Shadow Orbs passive, the mastery Shadow Orb Power increases their bonus
    int32 orbBonus = 10;
    if (AuraEffect const* mastery = priest->GetAuraEffect(SPELL_AURA_PROC_TRIGGER_SPELL, SPELLFAMILY_PRIEST, 0, 0, 0x00100000))
        orbBonus += mastery->GetAmount();

    for (int32 i = 0; i < orbCount->GetAmount(); ++i)
        priest->CastSpell(priest, SPELL_PRIEST_SHADOW_ORB, CastSpellExtraArgs(orbCount).AddSpellBP0(orbBonus));
}

class npc_pet_pri_lightwell : public CreatureScript
{
    public:
        npc_pet_pri_lightwell() : CreatureScript("npc_pet_pri_lightwell") { }

        struct npc_pet_pri_lightwellAI : public PassiveAI
        {
            npc_pet_pri_lightwellAI(Creature* creature) : PassiveAI(creature)
            {
                DoCast(me, SPELL_PRIEST_LIGHTWELL_CHARGES, false);
            }

            void EnterEvadeMode(EvadeReason /*why*/) override
            {
                if (!me->IsAlive())
                    return;

                me->CombatStop(true);
                EngagementOver();
                me->ResetPlayerDamageReq();
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_pet_pri_lightwellAI(creature);
        }
};

class npc_pet_pri_shadowfiend : public CreatureScript
{
    public:
        npc_pet_pri_shadowfiend() : CreatureScript("npc_pet_pri_shadowfiend") { }

        struct npc_pet_pri_shadowfiendAI : public PetAI
        {
            npc_pet_pri_shadowfiendAI(Creature* creature) : PetAI(creature) { }

            void IsSummonedBy(Unit* summoner) override
            {
                // The melee attacks of the Shadowfiend use the critical strike chance of the priest's shadow spells
                if (summoner->GetTypeId() == TYPEID_PLAYER)
                    DoCastSelf(SPELL_PRIEST_PET_SCALING_05, CastSpellExtraArgs(TRIGGERED_FULL_MASK)
                        .AddSpellBP0(int32(summoner->GetFloatValue(PLAYER_SPELL_CRIT_PERCENTAGE1 + AsUnderlyingType(SPELL_SCHOOL_SHADOW))))
                        .AddSpellMod(SPELLVALUE_BASE_POINT2, 0));

                if (summoner->HasAura(SPELL_PRIEST_GLYPH_OF_SHADOWFIEND))
                    DoCastAOE(SPELL_PRIEST_SHADOWFIEND_DEATH);
            }

            void DamageDealt(Unit* /*victim*/, uint32& damage, DamageEffectType damageType) override
            {
                if (damage && damageType == DIRECT_DAMAGE)
                    if (Unit* owner = me->GetOwner())
                        HandleT13ShadowBonus(owner);
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_pet_pri_shadowfiendAI(creature);
        }
};

// 46954 - Shadowy Apparition
// Walks to the victim of Shadow Word: Pain, damages it on arrival and disappears.
// The target is set by the talent (spell_pri_shadowy_apparition)
struct npc_pet_pri_shadowy_apparition : public NullCreatureAI
{
    npc_pet_pri_shadowy_apparition(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        summoner->CastSpell(me, SPELL_PRIEST_APPARITION_CLONE_CASTER, true);
        DoCastSelf(SPELL_PRIEST_APPARITION_VISUAL, true);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        if (_targetGUID.IsEmpty())
            _targetGUID = guid;
    }

    void SpellHitTarget(WorldObject* /*target*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_PRIEST_APPARITION_DAMAGE)
            if (Unit* owner = me->GetOwner())
                HandleT13ShadowBonus(owner);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _finished = true;
        me->DespawnOrUnsummon(1s);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (_finished || _targetGUID.IsEmpty())
            return;

        Unit* target = ObjectAccessor::GetUnit(*me, _targetGUID);
        if (!target || !me->IsValidAttackTarget(target))
        {
            Disappear();
            return;
        }

        if (me->GetVictim() != target)
        {
            if (!me->Attack(target, false))
            {
                Disappear();
                return;
            }

            me->GetMotionMaster()->MoveChase(target);
        }

        // The chase movement switches to running whenever it starts
        me->SetWalk(true);

        // The damage belongs to the priest. When the cast fails the target is not in reach or sight yet
        if (me->IsWithinMeleeRange(target))
            if (me->CastSpell(target, SPELL_PRIEST_APPARITION_DAMAGE, CastSpellExtraArgs(me->GetOwnerGUID())) == SPELL_CAST_OK)
                Disappear();
    }

private:
    void Disappear()
    {
        _finished = true;
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        DoCastSelf(SPELL_PRIEST_APPARITION_DEATH_VISUAL, true);
        me->DespawnOrUnsummon(1s);
    }

    ObjectGuid _targetGUID;
    bool _finished = false;
};
}

void AddSC_priest_pet_scripts()
{
    using namespace Pets::Priest;
    new npc_pet_pri_lightwell();
    new npc_pet_pri_shadowfiend();
    RegisterCreatureAI(npc_pet_pri_shadowy_apparition);
}
