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
#include "Containers.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "halls_of_origination.h"

namespace HallsOfOrigination::Isiset
{
enum Texts
{
    SAY_AGGRO                       = 0,
    SAY_SUPERNOVA                   = 1,
    EMOTE_SUPERNOVA                 = 2,
    SAY_SLAY                        = 3,
    SAY_DEATH                       = 4
};

enum Spells
{
    // Isiset
    SPELL_SUPERNOVA                 = 74136,
    SPELL_ASTRAL_SHIFT              = 74312,
    SPELL_ASTRAL_SHIFT_EXPLOSION    = 74333,
    SPELL_CALL_OF_SKY               = 90750,

    // Mirror images: one for each of the abilities
    SPELL_MIRROR_IMAGE_NORTH        = 74263,    // Celestial Call
    SPELL_MIRROR_IMAGE_EAST         = 74262,    // Astral Rain
    SPELL_MIRROR_IMAGE_WEST         = 74261,    // Veil of Sky
    SPELL_CELESTIAL_CALL_VISUAL     = 74289,
    SPELL_ASTRAL_RAIN_VISUAL        = 74265,
    SPELL_VEIL_OF_SKY_VISUAL        = 74266,

    // Celestial Familiar
    SPELL_FAMILIAR_VISUAL           = 74356,
    SPELL_ARCANE_BARRAGE            = 74374,

    // Astral Shift Explosion Visual
    SPELL_ASTRAL_SHIFT_VISUAL       = 74331,

    // Veil of Sky
    SPELL_VEIL_OF_SKY_DAMAGE        = 79370,

    // Energy Flux
    SPELL_ENERGY_FLUX_BEAM          = 74043,    // Channeled on the Spatial Flux
    SPELL_ENERGY_FLUX_PERIODIC      = 74044
};

enum Creatures
{
    NPC_ASTRAL_RAIN                 = 39720,
    NPC_CELESTIAL_CALL              = 39721,
    NPC_VEIL_OF_SKY                 = 39722,
    NPC_ASTRAL_SHIFT_EXPLOSION      = 39787,
    NPC_CELESTIAL_FAMILIAR          = 39795,
    NPC_SPATIAL_FLUX                = 48707,
    NPC_ENERGY_FLUX                 = 48709
};

enum Events
{
    EVENT_SUPERNOVA                 = 1,
    EVENT_ASTRAL_RAIN,
    EVENT_CELESTIAL_CALL,
    EVENT_VEIL_OF_SKY,
    EVENT_CALL_OF_SKY,

    // Mirror images and other summons
    EVENT_ACTIVATE,
    EVENT_ABILITY
};

enum Actions
{
    ACTION_IMAGE_DIED               = 1         // + ability
};

enum Abilities : uint8
{
    ABILITY_ASTRAL_RAIN             = 0,
    ABILITY_CELESTIAL_CALL,
    ABILITY_VEIL_OF_SKY,
    MAX_ABILITIES
};

// The remaining abilities become stronger with each destroyed image
uint8 constexpr MAX_ABILITY_RANKS = 3;

uint8 constexpr MAX_CELESTIAL_FAMILIARS = 12;

uint32 const AstralRainSpells[MAX_ABILITY_RANKS]    = { 74134, 74365, 74371 };
uint32 const VeilOfSkySpells[MAX_ABILITY_RANKS]     = { 74133, 74372, 74373 };
uint32 const CelestialCallSpells[MAX_ABILITY_RANKS] = { 74353, 74354, 74363 }; // One familiar each

uint32 const MirrorImageSpells[MAX_ABILITIES] = { SPELL_MIRROR_IMAGE_EAST, SPELL_MIRROR_IMAGE_NORTH, SPELL_MIRROR_IMAGE_WEST };

struct boss_isiset : public BossAI
{
    boss_isiset(Creature* creature) : BossAI(creature, DATA_ISISET), _lostAbilities{ }, _lostAbilityCount(0), _split(false) { }

    void Reset() override
    {
        _Reset();
        _lostAbilities = { };
        _lostAbilityCount = 0;
        if (_split)
            Merge();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);
        ScheduleAbilities();
        if (IsHeroic())
            events.ScheduleEvent(EVENT_CALL_OF_SKY, 1s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        BossAI::EnterEvadeMode(why);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        Talk(SAY_DEATH);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        if (summon->GetEntry() == NPC_ASTRAL_SHIFT_EXPLOSION)
            summon->CastSpell(summon, SPELL_ASTRAL_SHIFT_VISUAL, true);
    }

    void DoAction(int32 action) override
    {
        uint8 const ability = uint8(action - ACTION_IMAGE_DIED);
        if (!_split || ability >= MAX_ABILITIES)
            return;

        // The other images disappear, Isiset returns without the ability of the destroyed image
        _lostAbilities[ability] = true;
        ++_lostAbilityCount;
        summons.DespawnEntry(NPC_ASTRAL_RAIN);
        summons.DespawnEntry(NPC_CELESTIAL_CALL);
        summons.DespawnEntry(NPC_VEIL_OF_SKY);
        Merge();
        ScheduleAbilities();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_split)
        {
            damage = 0;
            return;
        }

        // 66% and 33%
        if (_lostAbilityCount < MAX_ABILITIES - 1 && me->HealthBelowPctDamaged(66 - 33 * _lostAbilityCount, damage))
            Split();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_split)
        {
            if (!me->IsInCombat())
                EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
            return;
        }

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SUPERNOVA:
                    Talk(SAY_SUPERNOVA);
                    Talk(EMOTE_SUPERNOVA);
                    DoCastSelf(SPELL_SUPERNOVA);
                    events.Repeat(45s);
                    break;
                case EVENT_ASTRAL_RAIN:
                    DoCastSelf(AstralRainSpells[_lostAbilityCount]);
                    events.Repeat(16s, 18s);
                    break;
                case EVENT_CELESTIAL_CALL:
                {
                    // The familiars arrive a moment after the cast, so they are counted once for all casts of this call
                    auto familiars = std::count_if(summons.begin(), summons.end(), [](ObjectGuid const& guid) { return guid.GetEntry() == NPC_CELESTIAL_FAMILIAR; });
                    for (uint8 i = 0; i <= _lostAbilityCount && familiars < MAX_CELESTIAL_FAMILIARS; ++i, ++familiars)
                        DoCastSelf(CelestialCallSpells[i], true);
                    events.Repeat(27s, 28s);
                    break;
                }
                case EVENT_VEIL_OF_SKY:
                    DoCastSelf(VeilOfSkySpells[_lostAbilityCount]);
                    events.Repeat(20s);
                    break;
                case EVENT_CALL_OF_SKY:
                    DoCastSelf(SPELL_CALL_OF_SKY);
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
    void ScheduleAbilities()
    {
        events.Reset();
        events.ScheduleEvent(EVENT_SUPERNOVA, 13s, 16s);
        if (!_lostAbilities[ABILITY_CELESTIAL_CALL])
            events.ScheduleEvent(EVENT_CELESTIAL_CALL, 6s);
        if (!_lostAbilities[ABILITY_ASTRAL_RAIN])
            events.ScheduleEvent(EVENT_ASTRAL_RAIN, 6s);
        if (!_lostAbilities[ABILITY_VEIL_OF_SKY])
            events.ScheduleEvent(EVENT_VEIL_OF_SKY, 7s, 8s);
    }

    void Split()
    {
        _split = true;
        events.Reset();
        me->InterruptNonMeleeSpells(true);
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        for (uint32 spellId : AstralRainSpells)
            me->RemoveAurasDueToSpell(spellId);
        for (uint32 spellId : VeilOfSkySpells)
            me->RemoveAurasDueToSpell(spellId);

        DoCastSelf(SPELL_ASTRAL_SHIFT_EXPLOSION, true);
        for (uint8 i = 0; i < MAX_ABILITIES; ++i)
            if (!_lostAbilities[i])
                DoCastSelf(MirrorImageSpells[i], true);

        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_ASTRAL_SHIFT, true);
    }

    void Merge()
    {
        _split = false;
        me->RemoveAurasDueToSpell(SPELL_ASTRAL_SHIFT);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    }

    std::array<bool, MAX_ABILITIES> _lostAbilities;
    uint8 _lostAbilityCount;
    bool _split;
};

struct npc_isiset_mirror_image : public ScriptedAI
{
    npc_isiset_mirror_image(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _ability(GetAbility(creature->GetEntry())) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        DoCastSelf(_ability == ABILITY_ASTRAL_RAIN ? SPELL_ASTRAL_RAIN_VISUAL : (_ability == ABILITY_CELESTIAL_CALL ? SPELL_CELESTIAL_CALL_VISUAL : SPELL_VEIL_OF_SKY_VISUAL), true);
        _events.ScheduleEvent(EVENT_ACTIVATE, 3s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Creature* isiset = _instance->GetCreature(DATA_ISISET))
            isiset->AI()->DoAction(ACTION_IMAGE_DIED + _ability);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (!me->HasReactState(REACT_PASSIVE) && !UpdateVictim())
            return;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ACTIVATE:
                    me->SetImmuneToAll(false);
                    me->SetReactState(REACT_AGGRESSIVE);
                    DoZoneInCombat();
                    _events.ScheduleEvent(EVENT_ABILITY, 1s, 2s);
                    break;
                case EVENT_ABILITY:
                    switch (_ability)
                    {
                        case ABILITY_ASTRAL_RAIN:
                            DoCastSelf(AstralRainSpells[0]);
                            _events.Repeat(12s);
                            break;
                        case ABILITY_CELESTIAL_CALL:
                            DoCastAOE(SPELL_ARCANE_BARRAGE);
                            _events.Repeat(4s, 6s);
                            break;
                        default:
                            DoCastSelf(VeilOfSkySpells[0]);
                            _events.Repeat(30s);
                            break;
                    }
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!me->HasReactState(REACT_PASSIVE))
            DoMeleeAttackIfReady();
    }

private:
    static uint8 GetAbility(uint32 entry)
    {
        switch (entry)
        {
            case NPC_ASTRAL_RAIN:
                return ABILITY_ASTRAL_RAIN;
            case NPC_CELESTIAL_CALL:
                return ABILITY_CELESTIAL_CALL;
            default:
                return ABILITY_VEIL_OF_SKY;
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    uint8 _ability;
};

struct npc_isiset_celestial_familiar : public ScriptedAI
{
    npc_isiset_celestial_familiar(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_FAMILIAR_VISUAL, true);
        DoZoneInCombat();
        _events.ScheduleEvent(EVENT_ABILITY, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_events.ExecuteEvent() == EVENT_ABILITY)
        {
            DoCastAOE(SPELL_ARCANE_BARRAGE);
            _events.Repeat(4s, 6s);
        }
    }

private:
    EventMap _events;
};

// Sends one energy flux after another to a random player: until the end of the fight at Isiset (heroic only, opened by Call of Sky), while its group fights elsewhere
struct npc_hoo_spatial_flux : public ScriptedAI
{
    npc_hoo_spatial_flux(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(false);
        if (me->GetEntry() == NPC_SPATIAL_FLUX)
            _events.ScheduleEvent(EVENT_ABILITY, 1s);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (me->GetEntry() == NPC_SPATIAL_FLUX_TRASH)
            _events.RescheduleEvent(EVENT_ABILITY, 6s);
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason why) override
    {
        _events.Reset();
        ScriptedAI::EnterEvadeMode(why);
    }

    void JustSummoned(Creature* summon) override
    {
        if (me->GetEntry() == NPC_SPATIAL_FLUX)
            if (Creature* isiset = _instance->GetCreature(DATA_ISISET))
                isiset->AI()->JustSummoned(summon);

        summon->SetReactState(REACT_PASSIVE);
        summon->SetWalk(true);
        summon->CastSpell(summon, SPELL_ENERGY_FLUX_PERIODIC, true);
        summon->CastSpell(summon, SPELL_ENERGY_FLUX_BEAM, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_ABILITY)
            return;

        _events.Repeat(6s);

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 60.f);
        Trinity::Containers::EraseIf(players, [](Player const* player) { return !player->IsAlive() || player->IsGameMaster(); });
        if (players.empty())
            return;

        Player* target = Trinity::Containers::SelectRandomContainerElement(players);
        if (Creature* flux = me->SummonCreature(me->GetEntry() == NPC_SPATIAL_FLUX ? NPC_ENERGY_FLUX : NPC_ENERGY_FLUX_TRASH, target->GetNearPosition(5.f, frand(0.f, float(M_PI) * 2.f)), TEMPSUMMON_TIMED_DESPAWN, 6000))
            flux->GetMotionMaster()->MoveFollow(target, 0.f, 0.f);
    }

private:
    InstanceScript* _instance;
    EventMap _events;
};

// 74137, 76670 - Supernova
class spell_isiset_supernova : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Players who look away are safe
        WorldObject* caster = GetCaster();
        targets.remove_if([caster](WorldObject* target)
        {
            return !target->HasInArc(float(M_PI), caster);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_isiset_supernova::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 74374 - Arcane Barrage
class spell_isiset_arcane_barrage : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_isiset_arcane_barrage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 74133, 74372, 74373 - Veil of Sky
class spell_isiset_veil_of_sky : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_VEIL_OF_SKY_DAMAGE });
    }

    void HandleReflect(AuraEffect* /*aurEff*/, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* attacker = dmgInfo.GetAttacker();
        if (!attacker || dmgInfo.GetDamageType() != SPELL_DIRECT_DAMAGE || !roll_chance_i(GetSpellInfo()->Effects[EFFECT_1].CalcValue()))
            return;

        GetTarget()->CastSpell(attacker, SPELL_VEIL_OF_SKY_DAMAGE, CastSpellExtraArgs(true).AddSpellBP0(int32(absorbAmount)));
    }

    void Register() override
    {
        AfterEffectManaShield.Register(&spell_isiset_veil_of_sky::HandleReflect, EFFECT_0);
    }
};

// 90755 - Call of Sky
class spell_isiset_call_of_sky : public SpellScript
{
    void HandleSummon(SpellEffIndex /*effIndex*/)
    {
        if (WorldLocation const* dest = GetHitDest())
            GetCaster()->SummonCreature(NPC_SPATIAL_FLUX, *dest);
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_isiset_call_of_sky::HandleSummon, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_boss_isiset()
{
    using namespace HallsOfOrigination;
    using namespace HallsOfOrigination::Isiset;
    RegisterHallsOfOriginationCreatureAI(boss_isiset);
    RegisterHallsOfOriginationCreatureAI(npc_isiset_mirror_image);
    RegisterHallsOfOriginationCreatureAI(npc_isiset_celestial_familiar);
    RegisterHallsOfOriginationCreatureAI(npc_hoo_spatial_flux);
    RegisterSpellScript(spell_isiset_supernova);
    RegisterSpellScript(spell_isiset_arcane_barrage);
    RegisterSpellScript(spell_isiset_veil_of_sky);
    RegisterSpellScript(spell_isiset_call_of_sky);
}
