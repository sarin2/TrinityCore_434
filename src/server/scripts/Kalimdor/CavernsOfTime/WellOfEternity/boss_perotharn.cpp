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

#include "well_of_eternity.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace WellOfEternity::Perotharn
{
enum Spells
{
    // Peroth'arn
    SPELL_FEL_DECAY             = 105544,
    SPELL_FEL_FLAMES            = 108141,
    SPELL_DRAIN_ESSENCE         = 104905,
    SPELL_CAMOUFLAGE            = 105341,
    SPELL_HUNT_CHANNEL          = 105353,
    SPELL_FEL_QUICKENING        = 105526,
    SPELL_ENFEEBLED             = 105442,
    SPELL_ENDLESS_FRENZY        = 105521,
    SPELL_CORRUPTING_TOUCH      = 108101,

    // Players
    SPELL_EASY_PREY             = 105493,
    SPELL_EASY_PREY_VISUAL      = 105760
};

enum Events
{
    // Outside of combat
    EVENT_CHECK_PLAYERS = 1,
    EVENT_INTRO_1,
    EVENT_INTRO_2,
    EVENT_INTRO_LEAVE,
    EVENT_INTRO_DONE,
    EVENT_LEAVE_PALACE,
    EVENT_ARRIVE_AT_COURTYARD,
    EVENT_CHALLENGE_PLAYERS,

    // Combat
    EVENT_FEL_DECAY,
    EVENT_FEL_FLAMES,
    EVENT_DRAIN_ESSENCE,
    EVENT_INTERRUPT_DRAIN_ESSENCE,
    EVENT_START_HUNT,
    EVENT_VANISH,
    EVENT_SUMMON_EYES,
    EVENT_HUNT_TAUNT,
    EVENT_AMBUSH,
    EVENT_END_HUNT,
    EVENT_ENDLESS_FRENZY,

    // Eye of Peroth'arn
    EVENT_SEARCH_PLAYERS,
    EVENT_MOVE
};

enum Phases
{
    PHASE_COMBAT    = 1,
    PHASE_HUNT      = 2
};

enum Texts
{
    SAY_INTRO_1             = 0,
    SAY_INTRO_2             = 2,
    SAY_INTRO_3             = 3,
    SAY_PORTALS_CLOSED_1    = 4,
    SAY_PORTALS_CLOSED_2    = 5,
    SAY_AGGRO               = 6,
    SAY_DRAIN_ESSENCE       = 7,
    SAY_HUNT_START          = 8,
    EMOTE_HUNT_EYES         = 9,
    SAY_HUNT_TAUNT          = 10,
    SAY_PLAYER_FOUND        = 11,
    SAY_NOBODY_FOUND        = 12,
    SAY_DEATH               = 13,
    SAY_ENDLESS_FRENZY      = 14,
    EMOTE_VANISH            = 15,
    EMOTE_AMBUSH            = 16
};

enum MovePoints
{
    POINT_LEAVE_GATE    = 1,
    POINT_COURTYARD     = 2
};

Position const GateLeavePosition    = { 3176.6f, -4889.4f, 194.45f, 1.7f    };
Position const PalacePosition       = { 3464.0f, -5086.0f, 213.9f,  2.13f   };
Position const CourtyardPosition    = { 3335.4f, -4892.6f, 181.1f,  4.7f    };

constexpr float IntroDistance       = 50.0f;
constexpr float ChallengeDistance   = 40.0f;
constexpr uint8 EyeCount        = 8;
constexpr float EyeSightRange   = 6.0f;
constexpr float EyeSpeed        = 5.0f;

struct boss_perotharn : public BossAI
{
    boss_perotharn(Creature* creature) : BossAI(creature, BOSS_PEROTHARN), _drainedEssence(false), _frenzied(false), _arrived(false) { }

    void Reset() override
    {
        _Reset();
        _drainedEssence = false;
        _frenzied = false;
        _interruptPending = false;
        _foundPlayer.Clear();

        me->SetReactState(REACT_AGGRESSIVE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);

        if (instance->GetData(DATA_PORTALS_CLOSED) >= PortalCount)
        {
            // The portals have been closed already, wait in the courtyard
            if (!_arrived)
                ArriveAtCourtyard(true);
            else if (!_challengeDone)
                events.ScheduleEvent(EVENT_CHALLENGE_PLAYERS, 1s);
        }
        else if (instance->GetData(DATA_COURTYARD_INTRO_DONE))
            me->SetVisible(false);
        else
            events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_PORTALS_CLOSED || _arrived)
            return;

        events.Reset();
        me->setActive(true);
        events.ScheduleEvent(EVENT_LEAVE_PALACE, 15s);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != ACTION_PLAYER_FOUND || !events.IsInPhase(PHASE_HUNT))
            return;

        if (_foundPlayer.IsEmpty() && ObjectAccessor::GetPlayer(*me, guid))
            PlayerFound(guid);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_COURTYARD && !_arrived)
            ArriveAtCourtyard(false);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        instance->SetData(DATA_LAZY_EYE_FAILED, 0);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_SHADOWWALK);

        if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_COURTYARD))
            if (illidan->IsAIEnabled())
                illidan->AI()->AttackStart(me);

        IllidanAction(ACTION_ENCOUNTER_STARTED);
        events.SetPhase(PHASE_COMBAT);
        ScheduleCombatEvents(5s, 9s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_SHADOWWALK);
        me->RemoveAurasDueToSpell(SPELL_CAMOUFLAGE);
        me->RemoveAurasDueToSpell(SPELL_HUNT_CHANNEL);
        summons.DespawnAll();
        IllidanAction(ACTION_ENCOUNTER_RESET);
        BossAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);

        if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_COURTYARD))
            if (illidan->IsAIEnabled())
                illidan->AI()->DoAction(ACTION_ENCOUNTER_DONE);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        // Illidan supports the players, but does not take their role as tank
        return target->IsControlledByPlayer() && BossAI::CanAIAttack(target);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!me->IsEngaged())
            return;

        if (!_drainedEssence && me->HealthBelowPctDamaged(60, damage))
        {
            _drainedEssence = true;
            events.ScheduleEvent(EVENT_DRAIN_ESSENCE, 1ms, 0, PHASE_COMBAT);
        }

        if (!_frenzied && me->HealthBelowPctDamaged(20, damage))
        {
            _frenzied = true;
            events.ScheduleEvent(EVENT_ENDLESS_FRENZY, 1ms, 0, PHASE_COMBAT);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsEngaged() && !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_STUNNED) && events.IsInPhase(PHASE_COMBAT) && !_interruptPending)
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    if (IsPlayerNearby(IntroDistance))
                    {
                        me->setActive(true);
                        instance->SetData(DATA_WOE_COURTYARD_DOOR01, 1);
                        Talk(SAY_INTRO_1);
                        events.ScheduleEvent(EVENT_INTRO_1, 5500ms);
                    }
                    else
                        events.Repeat(1s);
                    break;
                case EVENT_INTRO_1:
                    Talk(SAY_INTRO_2);
                    events.ScheduleEvent(EVENT_INTRO_2, 4s);
                    break;
                case EVENT_INTRO_2:
                    Talk(SAY_INTRO_3);
                    events.ScheduleEvent(EVENT_INTRO_LEAVE, 3s);
                    break;
                case EVENT_INTRO_LEAVE:
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_LEAVE_GATE, GateLeavePosition);
                    instance->SetData(DATA_WOE_COURTYARD_DOOR01, 0);
                    events.ScheduleEvent(EVENT_INTRO_DONE, 4s);
                    break;
                case EVENT_INTRO_DONE:
                    me->SetVisible(false);
                    me->setActive(false);
                    instance->SetData(DATA_COURTYARD_INTRO_DONE, 1);
                    break;
                case EVENT_LEAVE_PALACE:
                    me->NearTeleportTo(PalacePosition);
                    me->SetVisible(true);
                    Talk(SAY_PORTALS_CLOSED_1);
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_COURTYARD, CourtyardPosition);
                    events.ScheduleEvent(EVENT_ARRIVE_AT_COURTYARD, 40s);
                    break;
                case EVENT_ARRIVE_AT_COURTYARD:
                    if (!_arrived)
                        ArriveAtCourtyard(true);
                    break;
                case EVENT_CHALLENGE_PLAYERS:
                    if (me->IsEngaged())
                        break;
                    if (IsPlayerNearby(ChallengeDistance))
                    {
                        _challengeDone = true;
                        Talk(SAY_PORTALS_CLOSED_2);
                    }
                    else
                        events.Repeat(1s);
                    break;
                case EVENT_FEL_DECAY:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                        DoCast(target, SPELL_FEL_DECAY);
                    events.Repeat(17s, 20s);
                    break;
                case EVENT_FEL_FLAMES:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                        DoCast(target, SPELL_FEL_FLAMES);
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_DRAIN_ESSENCE:
                    Talk(SAY_DRAIN_ESSENCE);
                    DoCastAOE(SPELL_DRAIN_ESSENCE);
                    _interruptPending = true;
                    events.CancelEvent(EVENT_FEL_FLAMES);
                    events.CancelEvent(EVENT_FEL_DECAY);
                    events.ScheduleEvent(EVENT_INTERRUPT_DRAIN_ESSENCE, 3500ms, 0, PHASE_COMBAT);
                    return;
                case EVENT_INTERRUPT_DRAIN_ESSENCE:
                    if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_COURTYARD))
                        if (illidan->IsAIEnabled())
                            illidan->AI()->DoAction(ACTION_INTERRUPT_DRAIN_ESSENCE);
                    me->InterruptNonMeleeSpells(false);
                    instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_DRAIN_ESSENCE);
                    _interruptPending = false;
                    events.ScheduleEvent(EVENT_START_HUNT, 5500ms, 0, PHASE_COMBAT);
                    break;
                case EVENT_START_HUNT:
                    Talk(SAY_HUNT_START);
                    events.ScheduleEvent(EVENT_VANISH, 750ms, 0, PHASE_COMBAT);
                    break;
                case EVENT_VANISH:
                    StartHunt();
                    return;
                case EVENT_SUMMON_EYES:
                    Talk(EMOTE_HUNT_EYES);
                    for (uint8 i = 0; i < EyeCount; ++i)
                        me->SummonCreature((i % 2) ? NPC_EYE_OF_PEROTHARN_2 : NPC_EYE_OF_PEROTHARN_1, CourtyardPosition, TEMPSUMMON_MANUAL_DESPAWN);
                    break;
                case EVENT_HUNT_TAUNT:
                    Talk(SAY_HUNT_TAUNT);
                    events.Repeat(10s);
                    break;
                case EVENT_AMBUSH:
                {
                    // The found player may have died in the meantime
                    Player* foundPlayer = ObjectAccessor::GetPlayer(*me, _foundPlayer);
                    EndHunt(foundPlayer && foundPlayer->IsAlive() ? foundPlayer : nullptr);
                    return;
                }
                case EVENT_END_HUNT:
                    EndHunt(nullptr);
                    return;
                case EVENT_ENDLESS_FRENZY:
                    Talk(SAY_ENDLESS_FRENZY);
                    DoCastSelf(SPELL_ENDLESS_FRENZY, true);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (events.IsInPhase(PHASE_COMBAT))
            DoMeleeAttackIfReady();
    }

private:
    bool IsPlayerNearby(float distance) const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, distance))
                    return true;

        return false;
    }

    void ArriveAtCourtyard(bool teleport)
    {
        _arrived = true;
        events.CancelEvent(EVENT_ARRIVE_AT_COURTYARD);
        me->setActive(true);
        me->SetHomePosition(CourtyardPosition);
        if (teleport)
            me->NearTeleportTo(CourtyardPosition);

        me->SetVisible(true);
        me->SetImmuneToAll(false);
        events.ScheduleEvent(EVENT_CHALLENGE_PLAYERS, 1s);
    }

    void ScheduleCombatEvents(Milliseconds felFlamesTimer, Milliseconds felDecayTimer)
    {
        events.ScheduleEvent(EVENT_FEL_FLAMES, felFlamesTimer, 0, PHASE_COMBAT);
        events.ScheduleEvent(EVENT_FEL_DECAY, felDecayTimer, 0, PHASE_COMBAT);
    }

    void IllidanAction(int32 action)
    {
        if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_COURTYARD))
            if (illidan->IsAIEnabled())
                illidan->AI()->DoAction(action);
    }

    // Peroth'arn disappears and sends out his eyes, players have to stay out of their sight
    void StartHunt()
    {
        Talk(EMOTE_VANISH);
        events.Reset();
        events.SetPhase(PHASE_HUNT);
        _foundPlayer.Clear();
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->RemoveAllAttackers();
        DoCastSelf(SPELL_CAMOUFLAGE, true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->NearTeleportTo(CourtyardPosition);
        DoCastSelf(SPELL_HUNT_CHANNEL, true);

        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && player->IsWithinDistInMap(me, 150.0f))
                    player->CastSpell(player, SPELL_SHADOWWALK, true);

        IllidanAction(ACTION_HUNT_STARTED);
        events.ScheduleEvent(EVENT_HUNT_TAUNT, 5500ms, 0, PHASE_HUNT);
        events.ScheduleEvent(EVENT_SUMMON_EYES, 8s, 0, PHASE_HUNT);
        events.ScheduleEvent(EVENT_END_HUNT, 48s, 0, PHASE_HUNT);
    }

    void PlayerFound(ObjectGuid const& guid)
    {
        _foundPlayer = guid;
        Talk(SAY_PLAYER_FOUND);
        instance->SetData(DATA_LAZY_EYE_FAILED, 1);
        events.Reset();
        events.SetPhase(PHASE_HUNT);
        events.ScheduleEvent(EVENT_AMBUSH, 3s, 0, PHASE_HUNT);
    }

    void EndHunt(Player* foundPlayer)
    {
        events.Reset();
        events.SetPhase(PHASE_COMBAT);
        summons.DespawnEntry(NPC_EYE_OF_PEROTHARN_1);
        summons.DespawnEntry(NPC_EYE_OF_PEROTHARN_2);
        me->RemoveAurasDueToSpell(SPELL_HUNT_CHANNEL);
        me->RemoveAurasDueToSpell(SPELL_CAMOUFLAGE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_SHADOWWALK);
        me->SetReactState(REACT_AGGRESSIVE);

        if (foundPlayer)
        {
            Talk(EMOTE_AMBUSH);
            foundPlayer->CastSpell(foundPlayer, SPELL_EASY_PREY, true);
            foundPlayer->CastSpell(foundPlayer, SPELL_EASY_PREY_VISUAL, true);
            me->NearTeleportTo(foundPlayer->GetNearPosition(4.0f, 0.0f));
            DoCastSelf(SPELL_FEL_QUICKENING, true);
            ResetThreatList();
            AddThreat(foundPlayer, 1000000.0f);
            AttackStart(foundPlayer);
        }
        else if (_foundPlayer.IsEmpty())
        {
            Talk(SAY_NOBODY_FOUND);
            DoCastSelf(SPELL_ENFEEBLED, true);
        }

        if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_COURTYARD))
            if (illidan->IsAIEnabled())
                illidan->AI()->AttackStart(me);

        IllidanAction(ACTION_HUNT_ENDED);
        ScheduleCombatEvents(17500ms, 21s);
        if (_frenzied && !me->HasAura(SPELL_ENDLESS_FRENZY))
            events.ScheduleEvent(EVENT_ENDLESS_FRENZY, 1ms, 0, PHASE_COMBAT);
    }

    bool _drainedEssence;
    bool _frenzied;
    bool _arrived;
    bool _challengeDone = false;
    bool _interruptPending = false;
    ObjectGuid _foundPlayer;
};

// Wanders between the hunting stalkers of the courtyard and looks out for players
struct npc_perotharn_eye_of_perotharn : public NullCreatureAI
{
    npc_perotharn_eye_of_perotharn(Creature* creature) : NullCreatureAI(creature) { }

    void InitializeAI() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_MOVE, 100ms);
        _events.ScheduleEvent(EVENT_SEARCH_PLAYERS, 3s);
    }

    void MovementInform(uint32 type, uint32 /*pointId*/) override
    {
        if (type == POINT_MOTION_TYPE)
            _events.RescheduleEvent(EVENT_MOVE, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOVE:
                {
                    std::vector<Creature*> stalkers;
                    me->GetCreatureListWithEntryInGrid(stalkers, NPC_HUNTING_STALKER, 40.0f);
                    Trinity::Containers::EraseIf(stalkers, [this](Creature* stalker) { return stalker->IsWithinDist(me, 8.0f); });
                    if (!stalkers.empty())
                        me->GetMotionMaster()->MovePoint(0, Trinity::Containers::SelectRandomContainerElement(stalkers)->GetPosition(), true, EyeSpeed);
                    _events.ScheduleEvent(EVENT_MOVE, 12s);
                    break;
                }
                case EVENT_SEARCH_PLAYERS:
                    if (Player* player = FindPlayer())
                    {
                        if (InstanceScript* instance = me->GetInstanceScript())
                            if (Creature* perotharn = instance->GetCreature(BOSS_PEROTHARN))
                                if (perotharn->IsAIEnabled())
                                    perotharn->AI()->SetGUID(player->GetGUID(), ACTION_PLAYER_FOUND);
                        return;
                    }
                    _events.Repeat(250ms);
                    break;
                default:
                    break;
            }
        }
    }

private:
    Player* FindPlayer() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, EyeSightRange)
                    && me->HasInArc(float(M_PI), player) && me->IsWithinLOSInMap(player))
                    return player;

        return nullptr;
    }

    EventMap _events;
};

// 104939 - Corrupting Touch
class spell_perotharn_corrupting_touch : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CORRUPTING_TOUCH });
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        // The triggered spell has a range of 0 yards and could never be cast on another unit
        PreventDefaultAction();
        if (Unit* target = eventInfo.GetActionTarget())
            GetTarget()->AddAura(SPELL_CORRUPTING_TOUCH, target);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_perotharn_corrupting_touch::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 104906 - Drain Essence
class spell_perotharn_drain_essence_damage : public SpellScript
{
    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        SetHitDamage(GetHitUnit()->CountPctFromMaxHealth(10));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_perotharn_drain_essence_damage::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 108124 - Fel Decay
class spell_perotharn_fel_decay_heal_aura : public AuraScript
{
    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();

        HealInfo* healInfo = eventInfo.GetHealInfo();
        Unit* caster = GetCaster();
        if (!caster || !healInfo || !healInfo->GetHealer() || !healInfo->GetHeal())
            return;

        // The healer suffers from the healing he has done to the target
        SpellNonMeleeDamage damageInfo(caster, healInfo->GetHealer(), GetId(), GetSpellInfo()->SchoolMask);
        damageInfo.damage = CalculatePct(healInfo->GetHeal(), aurEff->GetAmount());
        caster->SendSpellNonMeleeDamageLog(&damageInfo);
        caster->DealSpellDamage(&damageInfo, false);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_perotharn_fel_decay_heal_aura::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};
}

void AddSC_boss_perotharn()
{
    using namespace WellOfEternity;
    using namespace WellOfEternity::Perotharn;
    RegisterWellOfEternityCreatureAI(boss_perotharn);
    RegisterWellOfEternityCreatureAI(npc_perotharn_eye_of_perotharn);
    RegisterSpellScript(spell_perotharn_corrupting_touch);
    RegisterSpellScript(spell_perotharn_drain_essence_damage);
    RegisterSpellScript(spell_perotharn_fel_decay_heal_aura);
}
