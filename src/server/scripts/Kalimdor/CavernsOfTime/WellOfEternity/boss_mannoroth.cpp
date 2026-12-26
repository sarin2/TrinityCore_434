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
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

#include <algorithm>
#include <array>

namespace WellOfEternity::Mannoroth
{
enum Spells
{
    // Mannoroth
    SPELL_FEL_FIRESTORM             = 103888,
    SPELL_FELBLADE                  = 103966,
    SPELL_FEL_DRAIN                 = 104961,
    SPELL_NETHER_TEAR               = 105041,
    SPELL_NETHER_PORTAL             = 104625,
    SPELL_NETHER_PORTAL_VISUAL      = 104648,
    SPELL_FELFLAME_WHIRL            = 105093,
    SPELL_EMBEDDED_BLADE            = 104820,
    SPELL_EMBEDDED_BLADE_VISUAL     = 104823,
    SPELL_FINAL_ANIMATION           = 105422,
    SPELL_ENCOUNTER_CREDIT          = 105576,

    // Captain Varo'then
    SPELL_MAGISTRIKE                = 103669,

    // Dreadlord Debilitator
    SPELL_DEBILITATING_FLAY         = 104678,

    // Varo'then's Magical Blade
    SPELL_BLADE_VISUAL              = 104819
};

enum Events
{
    // Mannoroth
    EVENT_FEL_FIRESTORM = 1,
    EVENT_FELBLADE,
    EVENT_FEL_DRAIN,
    EVENT_FELFLAME_WHIRL,
    EVENT_AGGRO_TEXT,
    EVENT_SWORD_FALLS,
    EVENT_CALL_SARGERAS,
    EVENT_NETHER_TEAR,
    EVENT_NETHER_PORTAL,
    EVENT_PORTAL_OPEN,
    EVENT_LAST_FIRESTORM,
    EVENT_BURNING_EYES,
    EVENT_SUMMON_DEVASTATOR,
    EVENT_SUMMON_DEBILITATORS,
    EVENT_SUMMON_FELHOUND,
    EVENT_SUMMON_FELGUARD,
    EVENT_SUMMON_DOOMGUARD,
    EVENT_SUMMON_INFERNAL,
    EVENT_KEEP_THREAT,
    EVENT_FINAL_PHASE,
    EVENT_PORTAL_COLLAPSE,
    EVENT_DEATH_TEXT,
    EVENT_DIE,

    // Captain Varo'then
    EVENT_MAGISTRIKE,

    // Dreadlord Debilitator
    EVENT_DEBILITATING_FLAY
};

enum Texts
{
    // Mannoroth
    SAY_MANNOROTH_AGGRO             = 1,
    SAY_MANNOROTH_PHASE_2           = 2,
    SAY_MANNOROTH_PHASE_3           = 3,
    SAY_MANNOROTH_FEL_DRAIN         = 4,
    SAY_MANNOROTH_SLAY              = 5,
    SAY_MANNOROTH_BLADE_EMBEDDED    = 6,
    SAY_MANNOROTH_DEATH             = 7,
    SAY_MANNOROTH_CALL_DEBILITATORS = 8,
    EMOTE_SWORD_FALLS               = 9,
    EMOTE_PORTAL_OPENS              = 10,
    EMOTE_FELGUARD                  = 11,
    EMOTE_DOOMGUARD                 = 12,
    EMOTE_INFERNALS                 = 13,
    EMOTE_FEL_FIRESTORM             = 14,

    // Captain Varo'then
    SAY_VAROTHEN_SLAY               = 1,
    SAY_VAROTHEN_DEATH              = 2,
    SAY_VAROTHEN_AGGRO              = 3,
    SAY_VAROTHEN_SACRIFICED         = 3
};

enum MovePoints
{
    POINT_DEBILITATOR = 1
};

// Mannoroth summons his demons out of the portal at the shore of the well
Position const DemonSummonPosition          = { 3403.0f, -5741.0f, 16.5f, 3.0f };
Position const DevastatorSummonPosition     = { 3402.0f, -5640.0f, 40.0f, 4.2f };
std::array<Position, 2> const DebilitatorPositions =
{{
    { 3295.4f, -5687.2f, 14.2f, 5.74f },
    { 3324.5f, -5694.3f, 14.0f, 3.18f }
}};

// Both of the bosses are gone for a while after a wipe
constexpr Seconds RespawnDelay = 30s;
constexpr std::ptrdiff_t MaxInfernalCount = 4;

struct boss_mannoroth : public BossAI
{
    boss_mannoroth(Creature* creature) : BossAI(creature, BOSS_MANNOROTH_AND_VAROTHEN),
        _varothenDefeated(false), _drainStarted(false), _portalStarted(false), _portalOpen(false), _burningEyes(false), _finalPhase(false), _collapsing(false), _demonTypes(0), _firestormCount(0) { }

    void InitializeAI() override
    {
        SetCombatMovement(false);
        BossAI::InitializeAI();
    }

    void Reset() override
    {
        _Reset();
        _varothenDefeated = false;
        _drainStarted = false;
        _portalStarted = false;
        _portalOpen = false;
        _burningEyes = false;
        _finalPhase = false;
        _collapsing = false;
        _demonTypes = 0;
        _firestormCount = 0;
        me->SetImmuneToAll(true);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                me->SetImmuneToAll(false);
                if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_WELL))
                {
                    AddThreat(illidan, 1000000.0f);
                    AttackStart(illidan);
                }
                DoZoneInCombat();
                break;
            case ACTION_VAROTHEN_DIED:
                if (_varothenDefeated || !me->IsEngaged())
                    break;
                _varothenDefeated = true;
                events.CancelEvent(EVENT_FEL_DRAIN);
                events.ScheduleEvent(EVENT_SWORD_FALLS, 5s);
                CheckHealth(0);
                break;
            case ACTION_BLADE_EMBEDDED:
                Talk(SAY_MANNOROTH_BLADE_EMBEDDED);
                DoCastSelf(SPELL_EMBEDDED_BLADE, true);
                DoCastSelf(SPELL_EMBEDDED_BLADE_VISUAL, true);
                NotifyAllies(ACTION_BLADE_EMBEDDED);
                events.RescheduleEvent(EVENT_FELFLAME_WHIRL, 8s);
                break;
            default:
                break;
        }
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        instance->SetData(DATA_VAROTHEN_SACRIFICED, 0);

        events.ScheduleEvent(EVENT_KEEP_THREAT, 1s);
        events.ScheduleEvent(EVENT_AGGRO_TEXT, 4s);
        events.ScheduleEvent(EVENT_FELBLADE, 6s);
        events.ScheduleEvent(EVENT_FEL_FIRESTORM, 15s);
        events.ScheduleEvent(EVENT_SUMMON_DEVASTATOR, 5s);
        events.ScheduleEvent(EVENT_SUMMON_DEBILITATORS, 65s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_collapsing)
            return;

        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->RemoveAurasDueToSpell(SPELL_EMBEDDED_BLADE);
        me->RemoveAurasDueToSpell(SPELL_EMBEDDED_BLADE_VISUAL);
        summons.DespawnAll();
        ClosePortal();

        if (Creature* varothen = instance->GetCreature(DATA_VAROTHEN))
        {
            instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, varothen);
            if (!varothen->IsAlive())
                varothen->Respawn(true);
            varothen->DespawnOrUnsummon(0ms, RespawnDelay);
        }

        NotifyAllies(ACTION_ENCOUNTER_RESET);
        _EnterEvadeMode(why);
        _DespawnAtEvade(RespawnDelay);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_FEL_FLAMES:
            case NPC_VAROTHENS_MAGICAL_BLADE:
                break;
            default:
                DoZoneInCombat(summon);
                break;
        }
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_MANNOROTH_SLAY);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!me->IsEngaged())
            return;

        // Mannoroth stays alive until the portal collapses
        if (me->HealthBelowPctDamaged(25, damage))
        {
            damage = me->GetHealth() > me->CountPctFromMaxHealth(24) ? std::min<uint32>(damage, me->GetHealth() - me->CountPctFromMaxHealth(24)) : 0;
            if (_varothenDefeated && !_collapsing)
            {
                _collapsing = true;
                events.Reset();
                events.ScheduleEvent(EVENT_PORTAL_COLLAPSE, 1ms);
            }
        }

        if (_collapsing)
            return;

        if (!_varothenDefeated)
        {
            // He sacrifices Varo'then to heal himself
            if (!_drainStarted && me->HealthBelowPctDamaged(90, damage))
            {
                _drainStarted = true;
                events.ScheduleEvent(EVENT_FEL_DRAIN, 1ms);
            }
            return;
        }

        CheckHealth(damage);
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_FEL_DRAIN && target->GetEntry() == NPC_CAPTAIN_VAROTHEN)
            instance->SetData(DATA_VAROTHEN_SACRIFICED, 1);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_collapsing && !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_KEEP_THREAT:
                    // Illidan keeps Mannoroth busy during the entire encounter
                    if (Creature* illidan = instance->GetCreature(DATA_ILLIDAN_WELL))
                        AddThreat(illidan, 1000000.0f);

                    if (!IsPlayerNearby())
                    {
                        EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        return;
                    }
                    events.Repeat(1s);
                    break;
                case EVENT_FELBLADE:
                    DoCastSelf(SPELL_FELBLADE);
                    events.Repeat(20s, 25s);
                    break;
                case EVENT_AGGRO_TEXT:
                    Talk(SAY_MANNOROTH_AGGRO);
                    break;
                case EVENT_FEL_FIRESTORM:
                    CastFelFirestorm();
                    if (++_firestormCount < 2)
                        events.Repeat(29s + 500ms);
                    break;
                case EVENT_LAST_FIRESTORM:
                    CastFelFirestorm();
                    break;
                case EVENT_FEL_DRAIN:
                    if (Creature* varothen = instance->GetCreature(DATA_VAROTHEN))
                    {
                        if (varothen->IsAlive())
                        {
                            Talk(SAY_MANNOROTH_FEL_DRAIN);
                            DoCast(varothen, SPELL_FEL_DRAIN);
                        }
                    }
                    break;
                case EVENT_SWORD_FALLS:
                    Talk(EMOTE_SWORD_FALLS);
                    break;
                case EVENT_CALL_SARGERAS:
                    Talk(SAY_MANNOROTH_PHASE_2);
                    events.CancelEvent(EVENT_SUMMON_DEVASTATOR);
                    events.CancelEvent(EVENT_SUMMON_DEBILITATORS);
                    events.CancelEvent(EVENT_FEL_FIRESTORM);
                    events.ScheduleEvent(EVENT_NETHER_TEAR, 1s);
                    // The tear is still on its way to the well when the portal opens
                    events.ScheduleEvent(EVENT_NETHER_PORTAL, 10s);
                    break;
                case EVENT_NETHER_TEAR:
                    DoCastAOE(SPELL_NETHER_TEAR);
                    break;
                case EVENT_NETHER_PORTAL:
                    DoCastAOE(SPELL_NETHER_PORTAL);
                    events.ScheduleEvent(EVENT_PORTAL_OPEN, 4s);
                    events.ScheduleEvent(EVENT_LAST_FIRESTORM, 26s);
                    break;
                case EVENT_PORTAL_OPEN:
                    NotifyAllies(ACTION_NETHER_PORTAL);
                    _portalOpen = true;
                    CheckHealth(0);
                    break;
                case EVENT_BURNING_EYES:
                    Talk(SAY_MANNOROTH_PHASE_3);
                    break;
                case EVENT_FELFLAME_WHIRL:
                    DoCastAOE(SPELL_FELFLAME_WHIRL, true);
                    events.Repeat(12s);
                    break;
                case EVENT_SUMMON_DEVASTATOR:
                    me->SummonCreature(NPC_DOOMGUARD_DEVASTATOR, DevastatorSummonPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    events.Repeat(8s);
                    break;
                case EVENT_SUMMON_DEBILITATORS:
                    Talk(SAY_MANNOROTH_CALL_DEBILITATORS);
                    for (Position const& position : DebilitatorPositions)
                        if (Creature* debilitator = me->SummonCreature(NPC_DREADLORD_DEBILITATOR, DemonSummonPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s))
                            debilitator->GetMotionMaster()->MovePoint(POINT_DEBILITATOR, position);
                    break;
                case EVENT_SUMMON_FELHOUND:
                    SummonDemon(NPC_FELHOUND);
                    events.Repeat(3s);
                    break;
                case EVENT_SUMMON_FELGUARD:
                    SummonDemon(NPC_FELGUARD);
                    events.Repeat(4s);
                    break;
                case EVENT_SUMMON_DOOMGUARD:
                    SummonDemon(NPC_DOOMGUARD_DEVASTATOR_PHASE_2);
                    events.Repeat(5s);
                    break;
                case EVENT_SUMMON_INFERNAL:
                    if (std::count_if(summons.begin(), summons.end(), [](ObjectGuid guid) { return guid.GetEntry() == NPC_INFERNAL; }) < MaxInfernalCount)
                        me->SummonCreature(NPC_INFERNAL, me->GetRandomNearPosition(35.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    events.Repeat(25s);
                    break;
                case EVENT_FINAL_PHASE:
                    // Tyrande collapses under the masses of demons, Illidan embraces the power of Sargeras
                    Talk(EMOTE_INFERNALS);
                    events.ScheduleEvent(EVENT_SUMMON_INFERNAL, 1ms);
                    NotifyAllies(ACTION_FINAL_PHASE);
                    break;
                case EVENT_PORTAL_COLLAPSE:
                    me->InterruptNonMeleeSpells(true);
                    me->SetReactState(REACT_PASSIVE);
                    me->AttackStop();
                    NotifyAllies(ACTION_ENCOUNTER_DONE);
                    summons.DespawnAll();
                    ClosePortal();
                    Defeated();
                    events.ScheduleEvent(EVENT_DEATH_TEXT, 11s);
                    break;
                case EVENT_DEATH_TEXT:
                    Talk(SAY_MANNOROTH_DEATH);
                    DoCastSelf(SPELL_FINAL_ANIMATION, true);
                    events.ScheduleEvent(EVENT_DIE, 9s);
                    break;
                case EVENT_DIE:
                    me->KillSelf();
                    return;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!_collapsing)
            DoMeleeAttackIfReady();
    }

private:
    bool IsPlayerNearby() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, 150.0f))
                    return true;

        return false;
    }

    void NotifyAllies(int32 action)
    {
        for (uint32 type : { DATA_ILLIDAN_WELL, DATA_TYRANDE, DATA_MALFURION })
            if (Creature* ally = instance->GetCreature(type))
                if (ally->IsAIEnabled())
                    ally->AI()->DoAction(action);
    }

    void CheckHealth(uint32 damage)
    {
        if (!_portalStarted && me->HealthBelowPctDamaged(85, damage))
        {
            _portalStarted = true;
            events.ScheduleEvent(EVENT_CALL_SARGERAS, 1ms);
        }

        struct DemonStage
        {
            int32 HealthPct;
            uint32 EventId;
            uint8 TextId;
        };

        static constexpr std::array<DemonStage, 3> demonStages =
        {{
            { 85, EVENT_SUMMON_FELHOUND,  EMOTE_PORTAL_OPENS    },
            { 70, EVENT_SUMMON_FELGUARD,  EMOTE_FELGUARD        },
            { 60, EVENT_SUMMON_DOOMGUARD, EMOTE_DOOMGUARD       }
        }};

        while (_portalOpen && _demonTypes < demonStages.size() && me->HealthBelowPctDamaged(demonStages[_demonTypes].HealthPct, damage))
        {
            Talk(demonStages[_demonTypes].TextId);
            events.ScheduleEvent(demonStages[_demonTypes].EventId, 1s);
            ++_demonTypes;
        }

        if (!_burningEyes && me->HealthBelowPctDamaged(50, damage))
        {
            _burningEyes = true;
            events.ScheduleEvent(EVENT_BURNING_EYES, 1ms);
        }

        if (!_finalPhase && me->HealthBelowPctDamaged(45, damage))
        {
            _finalPhase = true;
            events.ScheduleEvent(EVENT_FINAL_PHASE, 1ms);
        }
    }

    void CastFelFirestorm()
    {
        Talk(EMOTE_FEL_FIRESTORM);
        // Nether Portal starts a category cooldown of 10 minutes
        DoCastSelf(SPELL_FEL_FIRESTORM, CastSpellExtraArgs(TRIGGERED_IGNORE_SPELL_AND_CATEGORY_CD));
        NotifyAllies(ACTION_WATERS_OF_ETERNITY);
    }

    // Every demon vanishes after 30 seconds, this limits the size of the stream
    void SummonDemon(uint32 entry)
    {
        Position position = DemonSummonPosition;
        position.m_positionY += frand(-6.0f, 6.0f);
        me->SummonCreature(entry, position, TEMPSUMMON_TIMED_DESPAWN, 30s);
    }

    void ClosePortal()
    {
        if (Creature* portal = instance->GetCreature(DATA_PORTAL_TO_THE_TWISTING_NETHER))
        {
            portal->RemoveAurasDueToSpell(SPELL_NETHER_TEAR);
            portal->RemoveAurasDueToSpell(SPELL_NETHER_PORTAL_VISUAL);
        }
    }

    // The encounter is won as soon as the portal collapses, he only dies a moment later
    void Defeated()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        DoCastAOE(SPELL_ENCOUNTER_CREDIT, true);
        instance->UpdateEncounterStateForSpellCast(SPELL_ENCOUNTER_CREDIT, me);
        instance->SetBossState(BOSS_MANNOROTH_AND_VAROTHEN, DONE);
    }

    bool _varothenDefeated;
    bool _drainStarted;
    bool _portalStarted;
    bool _portalOpen;
    bool _burningEyes;
    bool _finalPhase;
    bool _collapsing;
    uint8 _demonTypes;
    uint8 _firestormCount;
};

struct boss_captain_varothen : public ScriptedAI
{
    boss_captain_varothen(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void Reset() override
    {
        _events.Reset();
        me->SetImmuneToAll(true);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_ENCOUNTER_STARTED)
            return;

        me->SetImmuneToAll(false);
        DoZoneInCombat();
        if (Unit* target = SelectTarget(SELECT_TARGET_MINDISTANCE, 0, 100.0f, true))
            AttackStart(target);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_VAROTHEN_AGGRO);
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 2);
        _events.ScheduleEvent(EVENT_MAGISTRIKE, 5s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // Both of them have to be fought together
        if (Creature* mannoroth = _instance->GetCreature(DATA_MANNOROTH))
        {
            if (mannoroth->IsAIEnabled() && mannoroth->IsEngaged() && !mannoroth->IsInEvadeMode())
            {
                mannoroth->AI()->EnterEvadeMode(why);
                return;
            }
        }

        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        ScriptedAI::EnterEvadeMode(why);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return target->IsControlledByPlayer();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_VAROTHEN_SLAY);
    }

    void JustDied(Unit* killer) override
    {
        Talk(killer && killer->GetEntry() == NPC_MANNOROTH ? SAY_VAROTHEN_SACRIFICED : SAY_VAROTHEN_DEATH);
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);

        if (Creature* mannoroth = _instance->GetCreature(DATA_MANNOROTH))
        {
            if (!mannoroth->IsAIEnabled())
                return;

            // His sword remains and can be thrown at Mannoroth
            mannoroth->SummonCreature(NPC_VAROTHENS_MAGICAL_BLADE, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN);
            mannoroth->AI()->DoAction(ACTION_VAROTHEN_DIED);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MAGISTRIKE:
                    DoCastVictim(SPELL_MAGISTRIKE);
                    _events.Repeat(5s, 7s);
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
};

struct npc_mannoroth_varothens_magical_blade : public NullCreatureAI
{
    npc_mannoroth_varothens_magical_blade(Creature* creature) : NullCreatureAI(creature) { }

    void InitializeAI() override
    {
        DoCastSelf(SPELL_BLADE_VISUAL, true);
    }

    void OnSpellClick(Unit* /*clicker*/, bool& /*result*/) override
    {
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->DespawnOrUnsummon(500ms);
    }
};

struct npc_mannoroth_dreadlord_debilitator : public ScriptedAI
{
    npc_mannoroth_dreadlord_debilitator(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        SetCombatMovement(false);
        ScriptedAI::InitializeAI();
    }

    void Reset() override
    {
        _events.Reset();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_DEBILITATOR)
            _events.ScheduleEvent(EVENT_DEBILITATING_FLAY, 1ms);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* tyrande = instance->GetCreature(DATA_TYRANDE))
                tyrande->RemoveAurasDueToSpell(SPELL_DEBILITATING_FLAY, me->GetGUID());
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_DEBILITATING_FLAY)
            DoCastAOE(SPELL_DEBILITATING_FLAY);

        if (!UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 104817 - Varo'then's Magical Blade
class spell_mannoroth_varothens_magical_blade : public SpellScript
{
    void HandleScript(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        if (Creature* mannoroth = GetHitCreature())
            if (mannoroth->IsAIEnabled())
                mannoroth->AI()->DoAction(ACTION_BLADE_EMBEDDED);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_mannoroth_varothens_magical_blade::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_boss_mannoroth()
{
    using namespace WellOfEternity;
    using namespace WellOfEternity::Mannoroth;
    RegisterWellOfEternityCreatureAI(boss_mannoroth);
    RegisterWellOfEternityCreatureAI(boss_captain_varothen);
    RegisterWellOfEternityCreatureAI(npc_mannoroth_varothens_magical_blade);
    RegisterWellOfEternityCreatureAI(npc_mannoroth_dreadlord_debilitator);
    RegisterSpellScript(spell_mannoroth_varothens_magical_blade);
}
