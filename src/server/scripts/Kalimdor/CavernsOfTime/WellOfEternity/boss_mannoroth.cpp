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

#include <array>

namespace WellOfEternity::Mannoroth
{
enum Spells
{
    // Mannoroth
    SPELL_FEL_FIRESTORM             = 103888,
    SPELL_FELBLADE                  = 103966,
    SPELL_FEL_DRAIN                 = 104961,
    SPELL_NETHER_PORTAL             = 104625,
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
    EVENT_NETHER_PORTAL,
    EVENT_SUMMON_DEVASTATOR,
    EVENT_SUMMON_DEBILITATOR,
    EVENT_SUMMON_FELHOUNDS,
    EVENT_SUMMON_FELGUARD,
    EVENT_SUMMON_INFERNAL,
    EVENT_KEEP_THREAT,
    EVENT_FINAL_PHASE,
    EVENT_PORTAL_COLLAPSE,
    EVENT_DIE,

    // Captain Varo'then
    EVENT_MAGISTRIKE,

    // Dreadlord Debilitator
    EVENT_DEBILITATING_FLAY
};

enum Texts
{
    // Mannoroth
    SAY_MANNOROTH_START             = 0,
    SAY_MANNOROTH_AGGRO             = 1,
    SAY_MANNOROTH_PHASE_2           = 2,
    SAY_MANNOROTH_PHASE_3           = 3,
    SAY_MANNOROTH_FEL_DRAIN         = 4,
    SAY_MANNOROTH_SLAY              = 5,
    SAY_MANNOROTH_FIRESTORM         = 6,
    SAY_MANNOROTH_DEATH             = 7,

    // Captain Varo'then
    SAY_VAROTHEN_AGGRO              = 0,
    SAY_VAROTHEN_SLAY               = 1,
    SAY_VAROTHEN_DEATH              = 2,
    SAY_VAROTHEN_SACRIFICED         = 3,

    // Tyrande
    SAY_TYRANDE_PORTAL_COLLAPSE     = 8
};

enum MovePoints
{
    POINT_MANNOROTH = 1
};

// Mannoroth summons his demons out of the portal at the shore of the well
Position const DemonSummonPosition          = { 3403.0f, -5741.0f, 16.5f, 3.0f };
Position const DevastatorSummonPosition     = { 3402.0f, -5640.0f, 40.0f, 4.2f };
std::array<Position, 2> const DebilitatorPositions =
{{
    { 3295.4f, -5687.2f, 14.2f, 5.74f },
    { 3324.5f, -5694.3f, 14.0f, 3.18f }
}};

constexpr uint32 GroupDemons = 1;

struct boss_mannoroth : public BossAI
{
    boss_mannoroth(Creature* creature) : BossAI(creature, BOSS_MANNOROTH_AND_VAROTHEN),
        _varothenDefeated(false), _drainStarted(false), _finalPhase(false), _collapsing(false), _demonTypes(0), _debilitatorIndex(0) { }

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
        _finalPhase = false;
        _collapsing = false;
        _demonTypes = 0;
        _debilitatorIndex = 0;
        me->SetImmuneToAll(true);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                me->SetImmuneToAll(false);
                Talk(SAY_MANNOROTH_START);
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
                Talk(SAY_MANNOROTH_PHASE_2);
                NotifyAllies(ACTION_VAROTHEN_DIED);
                events.CancelEvent(EVENT_SUMMON_DEVASTATOR);
                events.CancelEvent(EVENT_SUMMON_DEBILITATOR);
                events.CancelEvent(EVENT_FEL_DRAIN);
                // Nether Portal starts a category cooldown of 10 minutes, Fel Firestorm is only used during the first phase
                events.CancelEvent(EVENT_FEL_FIRESTORM);
                events.ScheduleEvent(EVENT_NETHER_PORTAL, 4s);
                break;
            case ACTION_BLADE_EMBEDDED:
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
        events.ScheduleEvent(EVENT_FELBLADE, 6s);
        events.ScheduleEvent(EVENT_FEL_FIRESTORM, 15s);
        events.ScheduleEvent(EVENT_SUMMON_DEVASTATOR, 5s);
        events.ScheduleEvent(EVENT_SUMMON_DEBILITATOR, 30s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_collapsing)
            return;

        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->RemoveAurasDueToSpell(SPELL_EMBEDDED_BLADE);
        me->RemoveAurasDueToSpell(SPELL_EMBEDDED_BLADE_VISUAL);
        summons.DespawnAll();

        if (Creature* varothen = instance->GetCreature(DATA_VAROTHEN))
        {
            if (!varothen->IsAlive())
                varothen->Respawn(true);
            else if (varothen->IsAIEnabled() && !varothen->IsInEvadeMode())
                varothen->AI()->EnterEvadeMode(why);
        }

        NotifyAllies(ACTION_ENCOUNTER_RESET);
        BossAI::EnterEvadeMode(why);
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
        if (me->HealthBelowPctDamaged(5, damage))
        {
            damage = me->GetHealth() > me->CountPctFromMaxHealth(4) ? std::min<uint32>(damage, me->GetHealth() - me->CountPctFromMaxHealth(4)) : 0;
            if (_varothenDefeated && !_collapsing)
            {
                _collapsing = true;
                events.Reset();
                events.ScheduleEvent(EVENT_PORTAL_COLLAPSE, 1ms);
            }
        }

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

        static constexpr std::array<std::pair<int32, uint32>, 4> demonStages =
        {{
            { 85, EVENT_SUMMON_FELHOUNDS    },
            { 70, EVENT_SUMMON_FELGUARD     },
            { 60, EVENT_SUMMON_DEVASTATOR   },
            { 50, EVENT_SUMMON_INFERNAL     }
        }};

        while (_demonTypes < demonStages.size() && me->HealthBelowPctDamaged(demonStages[_demonTypes].first, damage))
        {
            events.ScheduleEvent(demonStages[_demonTypes].second, 1s, GroupDemons);
            ++_demonTypes;
        }

        if (!_finalPhase && me->HealthBelowPctDamaged(25, damage))
        {
            _finalPhase = true;
            events.ScheduleEvent(EVENT_FINAL_PHASE, 1ms);
        }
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
                case EVENT_FEL_FIRESTORM:
                    Talk(SAY_MANNOROTH_FIRESTORM);
                    DoCastSelf(SPELL_FEL_FIRESTORM);
                    NotifyAllies(ACTION_WATERS_OF_ETERNITY);
                    events.Repeat(35s, 40s);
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
                case EVENT_NETHER_PORTAL:
                    DoCastAOE(SPELL_NETHER_PORTAL);
                    break;
                case EVENT_FELFLAME_WHIRL:
                    DoCastAOE(SPELL_FELFLAME_WHIRL, true);
                    events.Repeat(12s);
                    break;
                case EVENT_SUMMON_DEVASTATOR:
                    if (_varothenDefeated)
                        me->SummonCreature(NPC_DOOMGUARD_DEVASTATOR_PHASE_2, DemonSummonPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    else
                        me->SummonCreature(NPC_DOOMGUARD_DEVASTATOR, DevastatorSummonPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    events.Repeat(_varothenDefeated ? 20s : 8s);
                    break;
                case EVENT_SUMMON_DEBILITATOR:
                    me->SummonCreature(NPC_DREADLORD_DEBILITATOR, DebilitatorPositions[_debilitatorIndex % DebilitatorPositions.size()], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    ++_debilitatorIndex;
                    events.Repeat(45s);
                    break;
                case EVENT_SUMMON_FELHOUNDS:
                    SummonDemons(NPC_FELHOUND, 4);
                    events.Repeat(15s);
                    break;
                case EVENT_SUMMON_FELGUARD:
                    SummonDemons(NPC_FELGUARD, 2);
                    events.Repeat(20s);
                    break;
                case EVENT_SUMMON_INFERNAL:
                    me->SummonCreature(NPC_INFERNAL, me->GetRandomNearPosition(35.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
                    events.Repeat(25s);
                    break;
                case EVENT_FINAL_PHASE:
                    // Tyrande destroys all of the demons with her last strength, Illidan embraces the power of Sargeras
                    Talk(SAY_MANNOROTH_PHASE_3);
                    events.CancelEventGroup(GroupDemons);
                    NotifyAllies(ACTION_FINAL_PHASE);
                    break;
                case EVENT_PORTAL_COLLAPSE:
                    me->InterruptNonMeleeSpells(true);
                    me->SetReactState(REACT_PASSIVE);
                    me->AttackStop();
                    summons.DespawnAll();
                    Talk(SAY_MANNOROTH_DEATH);
                    DoCastSelf(SPELL_FINAL_ANIMATION, true);
                    if (Creature* tyrande = instance->GetCreature(DATA_TYRANDE))
                        tyrande->AI()->Talk(SAY_TYRANDE_PORTAL_COLLAPSE);
                    events.ScheduleEvent(EVENT_DIE, 9s);
                    break;
                case EVENT_DIE:
                    Defeated();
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

    void SummonDemons(uint32 entry, uint8 count)
    {
        for (uint8 i = 0; i < count; ++i)
        {
            Position position = DemonSummonPosition;
            position.m_positionY += (i - (count - 1) / 2.0f) * 4.0f;
            me->SummonCreature(entry, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s);
        }
    }

    void Defeated()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        DoCastAOE(SPELL_ENCOUNTER_CREDIT, true);
        instance->UpdateEncounterStateForSpellCast(SPELL_ENCOUNTER_CREDIT, me);
        NotifyAllies(ACTION_ENCOUNTER_DONE);
        me->KillSelf();
    }

    bool _varothenDefeated;
    bool _drainStarted;
    bool _finalPhase;
    bool _collapsing;
    uint8 _demonTypes;
    uint8 _debilitatorIndex;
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
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        ScriptedAI::EnterEvadeMode(why);

        // Both of them have to be fought together
        if (Creature* mannoroth = _instance->GetCreature(DATA_MANNOROTH))
            if (mannoroth->IsAIEnabled() && mannoroth->IsEngaged() && !mannoroth->IsInEvadeMode())
                mannoroth->AI()->EnterEvadeMode(why);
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
        _events.ScheduleEvent(EVENT_DEBILITATING_FLAY, 1s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* tyrande = instance->GetCreature(DATA_TYRANDE))
                tyrande->RemoveAurasDueToSpell(SPELL_DEBILITATING_FLAY);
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
