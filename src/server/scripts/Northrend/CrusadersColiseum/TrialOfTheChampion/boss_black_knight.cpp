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
#include "MotionMaster.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "trial_of_the_champion.h"
#include "Vehicle.h"

namespace TrialOfTheChampion::BlackKnight
{
enum Texts
{
    SAY_INTRO_1             = 0,
    SAY_INTRO_2             = 1,
    SAY_INTRO_3             = 2,
    SAY_AGGRO               = 3,
    SAY_PHASE_2             = 4,
    SAY_PHASE_3             = 5,
    SAY_SLAY                = 6,
    SAY_DEATH               = 7,

    // King Varian Wrynn or Garrosh Hellscream
    SAY_LEADER_AGGRO        = 51
};

enum Spells
{
    // Intro
    SPELL_DEATHS_RESPITE_ANNOUNCER  = 66798,

    // Phase 1 and 2
    SPELL_PLAGUE_STRIKE     = 67724,
    SPELL_ICY_TOUCH         = 67718,
    SPELL_OBLITERATE        = 67725,

    // Phase 1
    SPELL_DEATHS_RESPITE    = 67745,

    // Phase 2
    SPELL_ARMY_OF_THE_DEAD  = 67761,
    SPELL_DESECRATION       = 67778,
    SPELL_GHOUL_EXPLODE     = 67751,

    // Phase 3
    SPELL_DEATHS_BITE       = 67808,
    SPELL_MARKED_FOR_DEATH  = 67823,

    SPELL_KILL_CREDIT       = 68663,

    // Ghouls
    SPELL_CLAW              = 67774,
    SPELL_LEAP              = 67749,
    SPELL_EXPLODE           = 67729,
    SPELL_EXPLODE_H         = 67886
};

enum Events
{
    // Intro
    EVENT_INTRO_1 = 1,
    EVENT_KILL_ANNOUNCER,
    EVENT_ANNOUNCER_DIES,
    EVENT_INTRO_2,
    EVENT_INTRO_3,
    EVENT_READY,

    // Combat
    EVENT_PLAGUE_STRIKE,
    EVENT_ICY_TOUCH,
    EVENT_OBLITERATE,
    EVENT_DEATHS_RESPITE,
    EVENT_DESECRATION,
    EVENT_GHOUL_EXPLODE,
    EVENT_DEATHS_BITE,
    EVENT_MARKED_FOR_DEATH,
    EVENT_RESURRECT,

    // Ghouls
    EVENT_CLAW,
    EVENT_LEAP,
    EVENT_EXPLODE
};

enum Models
{
    MODEL_SKELETON          = 29846,
    MODEL_GHOST             = 21300
};

enum Phases
{
    PHASE_UNDEAD            = 1,
    PHASE_SKELETON          = 2,
    PHASE_GHOST             = 3
};

uint8 constexpr ANNOUNCER_EXPLODE_HEALTH_PCT = 30;

struct boss_black_knight : public BossAI
{
    boss_black_knight(Creature* creature) : BossAI(creature, DATA_BLACK_KNIGHT), _phase(PHASE_UNDEAD), _resurrecting(false), _introDone(false), _ghoulExplosionHit(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void Reset() override
    {
        _Reset();
        _phase = PHASE_UNDEAD;
        _resurrecting = false;
        _ghoulExplosionHit = false;
        me->SetDisplayId(me->GetNativeDisplayId());
        me->SetStandState(UNIT_STAND_STATE_STAND);

        if (_introDone)
        {
            me->SetImmuneToAll(false);
            me->SetReactState(REACT_AGGRESSIVE);
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_BLACK_KNIGHT_LANDED)
            return;

        me->SetHomePosition(me->GetPosition());
        if (Creature* announcer = instance->GetCreature(DATA_ANNOUNCER))
            me->SetFacingToObject(announcer);
        events.ScheduleEvent(EVENT_INTRO_1, 3s);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_GHOUL_EXPLOSION_HIT)
            _ghoulExplosionHit = value != 0;
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_GHOUL_EXPLOSION_HIT ? uint32(_ghoulExplosionHit) : 0;
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);

        if (Creature* leader = instance->GetCreature(instance->GetData(DATA_TEAM_IN_INSTANCE) == ALLIANCE ? DATA_VARIAN : DATA_GARROSH))
            leader->AI()->Talk(SAY_LEADER_AGGRO);

        // The dead announcer is raised as a ghoul
        if (Creature* announcer = instance->GetCreature(DATA_ANNOUNCER))
        {
            announcer->SetVisible(false);
            DoSummon(announcer->GetEntry() == NPC_ARELAS ? NPC_RISEN_ARELAS : NPC_RISEN_JAEREN, announcer->GetPosition(), 5000, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
        }

        ScheduleStrikes();
        events.ScheduleEvent(EVENT_DEATHS_RESPITE, 15s, 16s);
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

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        DoZoneInCombat(summon);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_resurrecting)
        {
            damage = 0;
            return;
        }

        if (_phase == PHASE_GHOST || damage < me->GetHealth())
            return;

        damage = 0;
        _resurrecting = true;
        events.Reset();
        events.ScheduleEvent(EVENT_RESURRECT, 5s);
        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetHealth(1);
        me->SetStandState(UNIT_STAND_STATE_DEAD);
        summons.DoAction(ACTION_EXPLODE, DummyEntryCheckPredicate());
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        Talk(SAY_DEATH);
        DoCastAOE(SPELL_KILL_CREDIT, true);

        if (Creature* announcer = instance->GetCreature(DATA_ANNOUNCER))
            announcer->AI()->DoAction(ACTION_BLACK_KNIGHT_DEFEATED);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_introDone)
        {
            UpdateIntro(diff);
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
                case EVENT_PLAGUE_STRIKE:
                    // the strikes share a cooldown, a strike that comes too early is tried again
                    events.Repeat(DoCastVictim(SPELL_PLAGUE_STRIKE) == SPELL_CAST_OK ? randtime(12s, 15s) : 1s);
                    break;
                case EVENT_ICY_TOUCH:
                    DoCastVictim(SPELL_ICY_TOUCH);
                    events.Repeat(5s, 7s);
                    break;
                case EVENT_OBLITERATE:
                    events.Repeat(DoCastVictim(SPELL_OBLITERATE) == SPELL_CAST_OK ? randtime(17s, 19s) : 1s);
                    break;
                case EVENT_DEATHS_RESPITE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50.f, true))
                        DoCast(target, SPELL_DEATHS_RESPITE);
                    events.Repeat(15s, 16s);
                    break;
                case EVENT_DESECRATION:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50.f, true))
                        DoCast(target, SPELL_DESECRATION);
                    events.Repeat(15s, 16s);
                    break;
                case EVENT_GHOUL_EXPLODE:
                    DoCastAOE(SPELL_GHOUL_EXPLODE);
                    events.Repeat(8s);
                    break;
                case EVENT_DEATHS_BITE:
                    DoCastAOE(SPELL_DEATHS_BITE);
                    events.Repeat(2s, 4s);
                    break;
                case EVENT_MARKED_FOR_DEATH:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                        DoCast(target, SPELL_MARKED_FOR_DEATH);
                    events.Repeat(10s);
                    break;
                case EVENT_RESURRECT:
                    Resurrect();
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!_resurrecting)
            DoMeleeAttackIfReady();
    }

private:
    void UpdateIntro(uint32 diff)
    {
        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_INTRO_1:
                    Talk(SAY_INTRO_1);
                    events.ScheduleEvent(EVENT_KILL_ANNOUNCER, 2s);
                    break;
                case EVENT_KILL_ANNOUNCER:
                    if (Creature* announcer = instance->GetCreature(DATA_ANNOUNCER))
                        DoCast(announcer, SPELL_DEATHS_RESPITE_ANNOUNCER);
                    events.ScheduleEvent(EVENT_ANNOUNCER_DIES, 4s);
                    break;
                case EVENT_ANNOUNCER_DIES:
                    if (Creature* announcer = instance->GetCreature(DATA_ANNOUNCER))
                    {
                        announcer->RemoveAurasDueToSpell(SPELL_DEATHS_RESPITE_ANNOUNCER);
                        announcer->AI()->DoAction(ACTION_ANNOUNCER_KILLED);
                    }
                    events.ScheduleEvent(EVENT_INTRO_2, 5s);
                    break;
                case EVENT_INTRO_2:
                    Talk(SAY_INTRO_2);
                    events.ScheduleEvent(EVENT_INTRO_3, 15s);
                    break;
                case EVENT_INTRO_3:
                    Talk(SAY_INTRO_3);
                    events.ScheduleEvent(EVENT_READY, 4s);
                    break;
                case EVENT_READY:
                    _introDone = true;
                    me->SetImmuneToAll(false);
                    me->SetReactState(REACT_AGGRESSIVE);
                    return;
                default:
                    break;
            }
        }
    }

    void ScheduleStrikes()
    {
        events.ScheduleEvent(EVENT_ICY_TOUCH, 5s, 9s);
        events.ScheduleEvent(EVENT_PLAGUE_STRIKE, 10s, 13s);
        events.ScheduleEvent(EVENT_OBLITERATE, 17s, 19s);
    }

    void Resurrect()
    {
        _resurrecting = false;
        ++_phase;
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetFullHealth();
        me->SetReactState(REACT_AGGRESSIVE);

        if (_phase == PHASE_SKELETON)
        {
            me->SetDisplayId(MODEL_SKELETON);
            Talk(SAY_PHASE_2);
            DoCastSelf(SPELL_ARMY_OF_THE_DEAD);
            ScheduleStrikes();
            events.ScheduleEvent(EVENT_DESECRATION, 15s, 16s);
            events.ScheduleEvent(EVENT_GHOUL_EXPLODE, 11500ms);
        }
        else
        {
            me->SetDisplayId(MODEL_GHOST);
            Talk(SAY_PHASE_3);
            events.ScheduleEvent(EVENT_DEATHS_BITE, 2s, 4s);
            events.ScheduleEvent(EVENT_MARKED_FOR_DEATH, 100ms);
        }

        if (Unit* victim = me->SelectVictim())
            AttackStart(victim);
    }

    uint8 _phase;
    bool _resurrecting;
    bool _introDone;
    bool _ghoulExplosionHit;
};

struct npc_risen_ghoul : public ScriptedAI
{
    npc_risen_ghoul(Creature* creature) : ScriptedAI(creature), _exploding(false) { }

    void Reset() override
    {
        _events.Reset();
        _exploding = false;
    }

    // The ghouls explode when the Black Knight falls
    void DoAction(int32 action) override
    {
        if (action == ACTION_EXPLODE)
            Explode();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // The dead announcer does not wait for his master
        if (me->GetEntry() != NPC_RISEN_CHAMPION && me->HealthBelowPctDamaged(ANNOUNCER_EXPLODE_HEALTH_PCT, damage))
            Explode();
    }

    // Achievement 3804 (I've Had Worse)
    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if ((spell->Id != SPELL_EXPLODE && spell->Id != SPELL_EXPLODE_H) || !target->IsPlayer())
            return;

        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* blackKnight = instance->GetCreature(DATA_BLACK_KNIGHT))
                blackKnight->AI()->SetData(DATA_GHOUL_EXPLOSION_HIT, 1);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_LEAP, 1s);
        _events.ScheduleEvent(EVENT_CLAW, 3s, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LEAP:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* target) { return target->IsPlayer() && me->IsInRange(target, 5.f, 30.f); }))
                        DoCast(target, SPELL_LEAP);
                    _events.Repeat(3500ms);
                    break;
                case EVENT_CLAW:
                    // the victim may be out of reach after a leap
                    _events.Repeat(DoCastVictim(SPELL_CLAW) == SPELL_CAST_OK ? randtime(6s, 8s) : 1s);
                    break;
                case EVENT_EXPLODE:
                    DoCastSelf(SPELL_EXPLODE);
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
    void Explode()
    {
        if (_exploding || !me->IsAlive())
            return;

        _exploding = true;
        _events.ScheduleEvent(EVENT_EXPLODE, 1ms);
    }

    EventMap _events;
    bool _exploding;
};

uint8 constexpr GRYPHON_PATH_SIZE = 10;
uint32 constexpr POINT_GRYPHON_EXIT = 100;

Position const GryphonPath[GRYPHON_PATH_SIZE] =
{
    { 754.709f, 646.999f, 442.961f },
    { 738.85f,  637.289f, 439.134f },
    { 727.272f, 619.164f, 438.186f },
    { 733.524f, 608.939f, 433.711f },
    { 745.537f, 605.399f, 428.795f },
    { 754.46f,  607.124f, 426.542f },
    { 763.48f,  616.796f, 422.603f },
    { 761.823f, 625.299f, 418.482f },
    { 755.923f, 631.506f, 413.966f },
    { 744.841f, 634.505f, 411.575f }
};

Position const GryphonExitPosition = { 769.834f, 651.915f, 447.035f };

struct npc_black_knight_skeletal_gryphon : public ScriptedAI
{
    npc_black_knight_skeletal_gryphon(Creature* creature) : ScriptedAI(creature), _nextPoint(0), _moveToNextPoint(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetDisableGravity(true);
        me->SetCanFly(true);
        _moveToNextPoint = true;
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != _nextPoint)
            return;

        if (++_nextPoint < GRYPHON_PATH_SIZE)
        {
            _moveToNextPoint = true;
            return;
        }

        DropBlackKnight();
        me->GetMotionMaster()->MovePoint(POINT_GRYPHON_EXIT, GryphonExitPosition, false);
        me->DespawnOrUnsummon(8s);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!_moveToNextPoint)
            return;

        _moveToNextPoint = false;
        me->GetMotionMaster()->MovePoint(_nextPoint, GryphonPath[_nextPoint], false);
    }

private:
    void DropBlackKnight()
    {
        Creature* knight = nullptr;
        if (Vehicle* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
                knight = passenger->ToCreature();

        if (knight)
            knight->ExitVehicle();
        else
            knight = me->SummonCreature(NPC_BLACK_KNIGHT, me->GetPosition());

        if (knight)
            knight->AI()->DoAction(ACTION_BLACK_KNIGHT_LANDED);
    }

    uint8 _nextPoint;
    bool _moveToNextPoint;
};

// 67751 - Ghoul Explode
class spell_black_knight_ghoul_explode : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_EXPLODE });
    }

    void HandleExplode(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_EXPLODE);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_black_knight_ghoul_explode::HandleExplode, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_boss_black_knight()
{
    using namespace TrialOfTheChampion;
    using namespace TrialOfTheChampion::BlackKnight;
    RegisterTrialOfTheChampionCreatureAI(boss_black_knight);
    RegisterTrialOfTheChampionCreatureAI(npc_risen_ghoul);
    RegisterTrialOfTheChampionCreatureAI(npc_black_knight_skeletal_gryphon);
    RegisterSpellScript(spell_black_knight_ghoul_explode);
}
