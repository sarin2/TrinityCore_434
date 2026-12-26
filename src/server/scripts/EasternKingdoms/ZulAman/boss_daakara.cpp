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
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "zulaman.h"

namespace ZulAman::Daakara
{
enum Texts
{
    SAY_AGGRO                       = 1,
    SAY_BEAR_FORM                   = 2,
    SAY_EAGLE_FORM                  = 3,
    SAY_LYNX_FORM                   = 4,
    SAY_DRAGONHAWK_FORM             = 5,
    SAY_FLAME_WHIRL                 = 6,
    SAY_ANNOUNCE_LYNX_SPIRIT        = 10,
    SAY_ANNOUNCE_DRAGONHAWK_SPIRIT  = 11,
    SAY_DEATH                       = 12,
    SAY_SLAY                        = 13
};

enum Spells
{
    // Stage one
    SPELL_WHIRLWIND                 = 17207,
    SPELL_GRIEVOUS_THROW            = 97639,
    SPELL_BERSERK                   = 45078,

    // Essence of the bear
    SPELL_SHAPE_OF_THE_BEAR         = 42594,
    SPELL_SURGE                     = 42402,
    SPELL_OVERPOWER                 = 43456,
    SPELL_CREEPING_PARALYSIS        = 43095,

    // Essence of the lynx
    SPELL_SHAPE_OF_THE_LYNX         = 42607,
    SPELL_CLAW_RAGE_CHARGE          = 42583,
    SPELL_CLAW_RAGE_DAMAGE          = 43150,
    SPELL_LYNX_RUSH                 = 43153,

    // Essence of the eagle
    SPELL_SHAPE_OF_THE_EAGLE        = 42606,
    SPELL_LIGHTNING_TOTEM           = 97930,
    SPELL_SWEEPING_WINDS            = 97647,
    SPELL_ENERGY_STORM              = 43983,
    SPELL_ZAP                       = 97646,

    // Essence of the dragonhawk
    SPELL_SHAPE_OF_THE_DRAGONHAWK   = 42608,
    SPELL_FLAME_BREATH              = 43140,
    SPELL_FLAME_WHIRL               = 43213,
    SPELL_COLUMN_OF_FIRE            = 43216,

    // Animal spirits
    SPELL_SPIRIT_VISUAL             = 42466
};

enum Events
{
    EVENT_WHIRLWIND = 1,
    EVENT_GRIEVOUS_THROW,
    EVENT_SURGE,
    EVENT_OVERPOWER,
    EVENT_CREEPING_PARALYSIS,
    EVENT_CLAW_RAGE,
    EVENT_CLAW_RAGE_DAMAGE,
    EVENT_LYNX_RUSH,
    EVENT_LYNX_RUSH_CHARGE,
    EVENT_LIGHTNING_TOTEM,
    EVENT_SWEEPING_WINDS,
    EVENT_FLAME_BREATH,
    EVENT_FLAME_WHIRL,
    EVENT_COLUMN_OF_FIRE,
    EVENT_BERSERK
};

enum Phases
{
    PHASE_TROLL         = 1,
    PHASE_BEAR          = 2,
    PHASE_LYNX          = 3,
    PHASE_EAGLE         = 4,
    PHASE_DRAGONHAWK    = 5
};

enum Creatures
{
    NPC_AMANI_LYNX_SPIRIT           = 23877,
    NPC_AMANI_BEAR_SPIRIT           = 23878,
    NPC_AMANI_DRAGONHAWK_SPIRIT     = 23879,
    NPC_AMANI_EAGLE_SPIRIT          = 23880,
    NPC_AMANI_LYNX                  = 24043,
    NPC_FEATHER_VORTEX              = 24136
};

uint8 constexpr STAGE_TWO_HEALTH_PCT = 80;
uint8 constexpr STAGE_THREE_HEALTH_PCT = 40;
uint8 constexpr CLAW_RAGE_HITS = 10;
uint8 constexpr LYNX_RUSH_CHARGES = 8;
float constexpr FEATHER_VORTEX_SPEED = 20.f;
float constexpr ENERGY_STORM_ZAP_RANGE = 10.f;

uint32 const AnimalSpirits[] = { NPC_AMANI_LYNX_SPIRIT, NPC_AMANI_BEAR_SPIRIT, NPC_AMANI_DRAGONHAWK_SPIRIT, NPC_AMANI_EAGLE_SPIRIT };
uint32 const AnimalForms[] = { SPELL_SHAPE_OF_THE_BEAR, SPELL_SHAPE_OF_THE_LYNX, SPELL_SHAPE_OF_THE_EAGLE, SPELL_SHAPE_OF_THE_DRAGONHAWK };

Position const CourtyardCenter = { 120.1488f, 703.7137f, 45.1115f, 1.5708f };

// Achievement "Ring Out": the teal floor in the center of the courtyard, taken from the floor of the temple model.
// Players who are standing on the edge are still within the area
float constexpr TEAL_FLOOR_MIN_X = 105.7f;
float constexpr TEAL_FLOOR_MAX_X = 134.8f;
float constexpr TEAL_FLOOR_MIN_Y = 698.4f;
float constexpr TEAL_FLOOR_MAX_Y = 714.4f;
float constexpr TEAL_FLOOR_TOLERANCE = 1.5f;

struct boss_daakara : public BossAI
{
    boss_daakara(Creature* creature) : BossAI(creature, DATA_DAAKARA), _stage(1), _remainingAttacks(0) { }

    void Reset() override
    {
        _Reset();
        _stage = 1;
        _remainingAttacks = 0;
        SetCombatMovement(true);
        RemoveAnimalForms();
        SetEquipmentSlots(true);

        for (uint32 entry : AnimalSpirits)
            if (Creature* spirit = me->FindNearestCreature(entry, 200.f))
                spirit->CastSpell(spirit, SPELL_SPIRIT_VISUAL, true);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);
        _isRingOut = false;
        _ringOutCheckTimer = 1 * IN_MILLISECONDS;
        instance->DoUpdateWorldState(WORLD_STATE_ID_RING_OUT, 0);
        instance->TriggerGameEvent(GAME_EVENT_RING_OUT);
        events.SetPhase(PHASE_TROLL);
        events.ScheduleEvent(EVENT_WHIRLWIND, 7s, 0, PHASE_TROLL);
        events.ScheduleEvent(EVENT_GRIEVOUS_THROW, 10s, 0, PHASE_TROLL);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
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

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        BossAI::EnterEvadeMode(why);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        if (summon->GetEntry() == NPC_FEATHER_VORTEX)
        {
            summon->SetReactState(REACT_PASSIVE);
            summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        }
        else if (summon->GetEntry() == NPC_AMANI_LYNX)
            DoZoneInCombat(summon);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_stage == 1 && me->HealthBelowPctDamaged(STAGE_TWO_HEALTH_PCT, damage))
        {
            _stage = 2;
            _pendingPhase = RAND(PHASE_BEAR, PHASE_LYNX);
        }
        else if (_stage == 2 && me->HealthBelowPctDamaged(STAGE_THREE_HEALTH_PCT, damage))
        {
            _stage = 3;
            _pendingPhase = RAND(PHASE_EAGLE, PHASE_DRAGONHAWK);
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_SWEEPING_WINDS || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        // Every vortex rushes towards the position of a player
        for (ObjectGuid const& guid : summons)
        {
            Creature* vortex = ObjectAccessor::GetCreature(*me, guid);
            if (!vortex || vortex->GetEntry() != NPC_FEATHER_VORTEX)
                continue;

            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                vortex->GetMotionMaster()->MovePoint(0, target->GetPosition(), false, FEATHER_VORTEX_SPEED);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        CheckRingOut(diff);

        if (_pendingPhase)
        {
            uint8 const phase = _pendingPhase;
            _pendingPhase = 0;
            EnterAnimalPhase(phase);
            return;
        }

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WHIRLWIND:
                    DoCastSelf(SPELL_WHIRLWIND);
                    events.Repeat(15s, 18s);
                    break;
                case EVENT_GRIEVOUS_THROW:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 80.f, true, true, -SPELL_GRIEVOUS_THROW))
                        DoCast(target, SPELL_GRIEVOUS_THROW);
                    events.Repeat(10s, 12s);
                    break;
                case EVENT_SURGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_MAXDISTANCE, 0, 80.f, true))
                        DoCast(target, SPELL_SURGE);
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_OVERPOWER:
                    DoCastVictim(SPELL_OVERPOWER);
                    events.Repeat(8s, 12s);
                    break;
                case EVENT_CREEPING_PARALYSIS:
                    DoCastSelf(SPELL_CREEPING_PARALYSIS);
                    events.Repeat(20s, 24s);
                    break;
                case EVENT_CLAW_RAGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 80.f, true))
                    {
                        _clawRageTargetGUID = target->GetGUID();
                        _remainingAttacks = CLAW_RAGE_HITS;
                        me->GetMotionMaster()->Clear();
                        DoCast(target, SPELL_CLAW_RAGE_CHARGE);
                        events.DelayEvents(6s);
                        events.ScheduleEvent(EVENT_CLAW_RAGE_DAMAGE, 1s, 0, PHASE_LYNX);
                        events.ScheduleEvent(EVENT_CLAW_RAGE, 26s, 0, PHASE_LYNX);
                    }
                    else
                        events.ScheduleEvent(EVENT_CLAW_RAGE, 5s, 0, PHASE_LYNX);
                    break;
                case EVENT_CLAW_RAGE_DAMAGE:
                {
                    Unit* target = ObjectAccessor::GetUnit(*me, _clawRageTargetGUID);
                    if (target && target->IsAlive() && _remainingAttacks)
                    {
                        --_remainingAttacks;
                        me->SetFacingToObject(target);
                        DoCast(target, SPELL_CLAW_RAGE_DAMAGE, true);
                        events.Repeat(500ms);
                    }
                    else
                        EndSpecialAttack();
                    break;
                }
                case EVENT_LYNX_RUSH:
                    _remainingAttacks = LYNX_RUSH_CHARGES;
                    me->GetMotionMaster()->Clear();
                    events.DelayEvents(7s);
                    events.ScheduleEvent(EVENT_LYNX_RUSH_CHARGE, 1ms, 0, PHASE_LYNX);
                    events.ScheduleEvent(EVENT_LYNX_RUSH, 26s, 0, PHASE_LYNX);
                    break;
                case EVENT_LYNX_RUSH_CHARGE:
                {
                    Unit* target = _remainingAttacks ? SelectTarget(SELECT_TARGET_RANDOM, 0, 80.f, true) : nullptr;
                    if (target)
                    {
                        --_remainingAttacks;
                        DoCast(target, SPELL_LYNX_RUSH, true);
                        events.Repeat(750ms);
                    }
                    else
                        EndSpecialAttack();
                    break;
                }
                case EVENT_LIGHTNING_TOTEM:
                    DoCastSelf(SPELL_LIGHTNING_TOTEM);
                    events.Repeat(15s, 18s);
                    break;
                case EVENT_SWEEPING_WINDS:
                    DoCastSelf(SPELL_SWEEPING_WINDS);
                    events.Repeat(12s);
                    break;
                case EVENT_FLAME_BREATH:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50.f, true))
                    {
                        me->SetFacingToObject(target);
                        DoCast(target, SPELL_FLAME_BREATH);
                    }
                    events.Repeat(10s, 12s);
                    break;
                case EVENT_FLAME_WHIRL:
                    Talk(SAY_FLAME_WHIRL);
                    DoCastSelf(SPELL_FLAME_WHIRL);
                    events.Repeat(12s, 15s);
                    break;
                case EVENT_COLUMN_OF_FIRE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 80.f, true))
                        DoCast(target, SPELL_COLUMN_OF_FIRE);
                    events.Repeat(10s, 12s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!events.IsInPhase(PHASE_EAGLE) && !_remainingAttacks)
            DoMeleeAttackIfReady();
    }

private:
    void RemoveAnimalForms()
    {
        for (uint32 spellId : AnimalForms)
            me->RemoveAurasDueToSpell(spellId);
        me->RemoveAurasDueToSpell(SPELL_ENERGY_STORM);
    }

    void AbsorbSpirit(uint32 entry)
    {
        if (Creature* spirit = me->FindNearestCreature(entry, 200.f))
            spirit->RemoveAurasDueToSpell(SPELL_SPIRIT_VISUAL);
    }

    void EndSpecialAttack()
    {
        _remainingAttacks = 0;
        if (Unit* victim = me->GetVictim())
            me->GetMotionMaster()->MoveChase(victim);
    }

    void EnterAnimalPhase(uint8 phase)
    {
        me->InterruptNonMeleeSpells(true);
        RemoveAnimalForms();
        _remainingAttacks = 0;
        SetEquipmentSlots(false, EQUIP_UNEQUIP, EQUIP_UNEQUIP, EQUIP_UNEQUIP);
        me->GetMotionMaster()->Clear();
        me->NearTeleportTo(CourtyardCenter);
        ResetThreatList();
        events.SetPhase(phase);

        switch (phase)
        {
            case PHASE_BEAR:
                AbsorbSpirit(NPC_AMANI_BEAR_SPIRIT);
                Talk(SAY_BEAR_FORM);
                DoCastSelf(SPELL_SHAPE_OF_THE_BEAR);
                events.ScheduleEvent(EVENT_OVERPOWER, 5s, 0, PHASE_BEAR);
                events.ScheduleEvent(EVENT_SURGE, 9s, 0, PHASE_BEAR);
                events.ScheduleEvent(EVENT_CREEPING_PARALYSIS, 12s, 0, PHASE_BEAR);
                break;
            case PHASE_LYNX:
                AbsorbSpirit(NPC_AMANI_LYNX_SPIRIT);
                Talk(SAY_LYNX_FORM);
                Talk(SAY_ANNOUNCE_LYNX_SPIRIT);
                DoCastSelf(SPELL_SHAPE_OF_THE_LYNX);
                for (uint8 i = 0; i < 2; ++i)
                    DoSummon(NPC_AMANI_LYNX, me, 5.f, 5000, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
                events.ScheduleEvent(EVENT_CLAW_RAGE, 5s, 0, PHASE_LYNX);
                events.ScheduleEvent(EVENT_LYNX_RUSH, 14s, 0, PHASE_LYNX);
                break;
            case PHASE_EAGLE:
            {
                AbsorbSpirit(NPC_AMANI_EAGLE_SPIRIT);
                Talk(SAY_EAGLE_FORM);
                SetCombatMovement(false);
                DoCastSelf(SPELL_SHAPE_OF_THE_EAGLE);
                DoCastSelf(SPELL_ENERGY_STORM, true);

                // One vortex for each living player
                Map::PlayerList const& players = me->GetMap()->GetPlayers();
                for (auto itr = players.begin(); itr != players.end(); ++itr)
                    if (Player* player = itr->GetSource())
                        if (player->IsAlive() && !player->IsGameMaster())
                            DoSummon(NPC_FEATHER_VORTEX, me, 15.f, 0, TEMPSUMMON_MANUAL_DESPAWN);

                events.ScheduleEvent(EVENT_SWEEPING_WINDS, 3s, 0, PHASE_EAGLE);
                events.ScheduleEvent(EVENT_LIGHTNING_TOTEM, 12s, 0, PHASE_EAGLE);
                break;
            }
            case PHASE_DRAGONHAWK:
                AbsorbSpirit(NPC_AMANI_DRAGONHAWK_SPIRIT);
                Talk(SAY_DRAGONHAWK_FORM);
                Talk(SAY_ANNOUNCE_DRAGONHAWK_SPIRIT);
                DoCastSelf(SPELL_SHAPE_OF_THE_DRAGONHAWK);
                events.ScheduleEvent(EVENT_FLAME_WHIRL, 5s, 0, PHASE_DRAGONHAWK);
                events.ScheduleEvent(EVENT_FLAME_BREATH, 9s, 0, PHASE_DRAGONHAWK);
                events.ScheduleEvent(EVENT_COLUMN_OF_FIRE, 11s, 0, PHASE_DRAGONHAWK);
                break;
            default:
                break;
        }

        if (phase != PHASE_EAGLE)
            if (Unit* victim = me->SelectVictim())
            {
                me->Attack(victim, true);
                me->GetMotionMaster()->MoveChase(victim);
            }
    }

    uint8 _stage;
    uint8 _remainingAttacks;
    // Not a part of the event map because it must neither be delayed nor wait for casts
    void CheckRingOut(uint32 diff)
    {
        if (_isRingOut)
            return;

        if (_ringOutCheckTimer > diff)
        {
            _ringOutCheckTimer -= diff;
            return;
        }

        _ringOutCheckTimer = 1 * IN_MILLISECONDS;

        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || player->IsGameMaster() || !player->IsAlive())
                continue;

            if (player->GetPositionX() < TEAL_FLOOR_MIN_X - TEAL_FLOOR_TOLERANCE || player->GetPositionX() > TEAL_FLOOR_MAX_X + TEAL_FLOOR_TOLERANCE
                || player->GetPositionY() < TEAL_FLOOR_MIN_Y - TEAL_FLOOR_TOLERANCE || player->GetPositionY() > TEAL_FLOOR_MAX_Y + TEAL_FLOOR_TOLERANCE)
            {
                _isRingOut = true;
                instance->DoUpdateWorldState(WORLD_STATE_ID_RING_OUT, 1);
                return;
            }
        }
    }

    uint8 _pendingPhase = 0;
    bool _isRingOut = false;
    uint32 _ringOutCheckTimer = 0;
    ObjectGuid _clawRageTargetGUID;
};

// 97639, 43093 - Grievous Throw
class spell_daakara_grievous_throw : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        // The bleeding stops as soon as the target has been healed to full health
        if (GetTarget()->IsFullHealth())
        {
            PreventDefaultAction();
            Remove();
        }
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_daakara_grievous_throw::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
    }
};

// 42577 - Energy Storm
class spell_daakara_energy_storm : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ZAP });
    }

    void HandleZap(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Unit* vortex = GetHitUnit();
        if (caster && vortex->IsWithinDist(caster, ENERGY_STORM_ZAP_RANGE))
            vortex->CastSpell(caster, SPELL_ZAP, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_daakara_energy_storm::HandleZap, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_boss_daakara()
{
    using namespace ZulAman;
    using namespace ZulAman::Daakara;
    RegisterZulAamanCreatureAI(boss_daakara);
    RegisterSpellScript(spell_daakara_grievous_throw);
    RegisterSpellScript(spell_daakara_energy_storm);
}
