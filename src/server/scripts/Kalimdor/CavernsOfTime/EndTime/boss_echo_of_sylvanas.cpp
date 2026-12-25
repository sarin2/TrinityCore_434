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


#include "end_time.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

#include <array>

namespace EndTime::EchoOfSylvanas
{
enum Spells
{
    // Echo of Sylvanas
    SPELL_SHRIEK_OF_THE_HIGHBORNE       = 101412,
    SPELL_UNHOLY_SHOT                   = 101411,
    SPELL_BLACK_ARROW                   = 101404,
    SPELL_BLIGHTED_ARROWS               = 101401,
    SPELL_TELEPORT                      = 101398,
    SPELL_DEATH_GRIP                    = 101397,
    SPELL_CALLING_OF_THE_HIGHBORNE      = 100686, // immunity
    SPELL_CALLING_OF_THE_HIGHBORNE_2    = 102581, // visual

    // Blighted Arrows
    SPELL_BLIGHTED_ARROWS_GROUND        = 101552,
    SPELL_BLIGHTED_ARROWS_IMPACT        = 100763,

    // Risen Ghoul
    SPELL_WRACKING_PAIN_LINK            = 100865,
    SPELL_WRACKING_PAIN                 = 101221,
    SPELL_SACRIFICE                     = 101348
};

enum Events
{
    EVENT_SHRIEK_OF_THE_HIGHBORNE = 1,
    EVENT_UNHOLY_SHOT,
    EVENT_BLACK_ARROW,
    EVENT_BLIGHTED_ARROWS,
    EVENT_BLIGHTED_ARROWS_SHOOT,
    EVENT_BLIGHTED_ARROWS_IMPACT,
    EVENT_CALLING_OF_THE_HIGHBORNE,
    EVENT_CALLING_PULL_PLAYERS,
    EVENT_CALLING_SUMMON_GHOULS,
    EVENT_CALLING_CHECK_RING
};

enum Phases
{
    PHASE_COMBAT    = 1,
    PHASE_CALLING   = 2
};

enum Texts
{
    SAY_AGGRO   = 0,
    SAY_CALLING = 1,
    SAY_SLAY    = 2,
    SAY_RESET   = 3,
    SAY_DEATH   = 4
};

enum MovePoints
{
    POINT_LEAP = 1,
    POINT_RISE,
    POINT_LAND,
    POINT_SYLVANAS
};

constexpr uint8 GhoulCount          = 8;
constexpr float GhoulRingRadius     = 25.0f;
constexpr float GhoulWalkSpeed      = 1.0f;     // yards per second
constexpr float DarknessRadius      = 60.0f;    // the darkness behind the ghouls ends here
constexpr float LeapHeight          = 14.0f;
constexpr float CallingHeight       = 8.0f;

// Achievement 6130 - Severed Ties
constexpr uint32 WorldStateSeveredTies = 6225;
constexpr uint8 SeveredTiesGhoulCount = 2;

Position const RubyDragonshrineCenter = { 3840.03f, 914.043f, 56.0167f, 2.2689f };

struct npc_echo_of_sylvanas_risen_ghoul : public ScriptedAI
{
    npc_echo_of_sylvanas_risen_ghoul(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _linkedGhoulGUID = guid;
        DoCastSelf(SPELL_WRACKING_PAIN_LINK, true);
        me->GetMotionMaster()->MovePoint(POINT_SYLVANAS, RubyDragonshrineCenter, true, GhoulWalkSpeed);
    }

    ObjectGuid GetGUID(int32 /*id*/) const override
    {
        return _linkedGhoulGUID;
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_SYLVANAS)
            return;

        RemoveLink();
        DoCastAOE(SPELL_SACRIFICE, true);
        me->DespawnOrUnsummon(1000);
    }

    void JustDied(Unit* /*killer*/) override
    {
        RemoveLink();
        me->DespawnOrUnsummon(4000);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    void RemoveLink()
    {
        if (Creature* ghoul = ObjectAccessor::GetCreature(*me, _linkedGhoulGUID))
            ghoul->RemoveAurasDueToSpell(SPELL_WRACKING_PAIN_LINK, me->GetGUID());

        me->RemoveAurasDueToSpell(SPELL_WRACKING_PAIN_LINK);
        _linkedGhoulGUID.Clear();
    }

    ObjectGuid _linkedGhoulGUID;
};

struct boss_echo_of_sylvanas : public BossAI
{
    boss_echo_of_sylvanas(Creature* creature) : BossAI(creature, DATA_ECHO_OF_SYLVANAS), _killedGhouls(0) { }

    void Reset() override
    {
        _Reset();
        _ghouls.fill(ObjectGuid::Empty);
        _arrowStalkerGUID.Clear();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        instance->DoUpdateWorldState(WorldStateSeveredTies, 0);
        events.SetPhase(PHASE_COMBAT);
        ScheduleCombatEvents();
        events.ScheduleEvent(EVENT_CALLING_OF_THE_HIGHBORNE, 30s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        Talk(SAY_RESET);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        _DespawnAtEvade();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        if (summon->GetEntry() == NPC_RISEN_GHOUL)
            DoZoneInCombat(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetEntry() == NPC_RISEN_GHOUL && ++_killedGhouls == SeveredTiesGhoulCount)
            instance->DoUpdateWorldState(WorldStateSeveredTies, 1);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_LEAP:
                events.ScheduleEvent(EVENT_BLIGHTED_ARROWS_SHOOT, 1ms, 0, PHASE_COMBAT);
                break;
            case POINT_LAND:
                me->SetDisableGravity(false);
                me->SetReactState(REACT_AGGRESSIVE);
                break;
            default:
                break;
        }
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
            switch (eventId)
            {
                case EVENT_SHRIEK_OF_THE_HIGHBORNE:
                    // These spells share a cooldown of 3 seconds, try again soon when another one was used just before
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                    {
                        if (DoCast(target, SPELL_SHRIEK_OF_THE_HIGHBORNE) == SPELL_FAILED_NOT_READY)
                        {
                            events.Repeat(1s);
                            break;
                        }
                    }
                    events.Repeat(12s, 15s);
                    break;
                case EVENT_UNHOLY_SHOT:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.0f, true))
                    {
                        if (DoCast(target, SPELL_UNHOLY_SHOT) == SPELL_FAILED_NOT_READY)
                        {
                            events.Repeat(1s);
                            break;
                        }
                    }
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_BLACK_ARROW:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.0f, true))
                    {
                        if (DoCast(target, SPELL_BLACK_ARROW) == SPELL_FAILED_NOT_READY)
                        {
                            events.Repeat(1s);
                            break;
                        }
                    }
                    events.Repeat(10s, 12s);
                    break;
                case EVENT_BLIGHTED_ARROWS:
                    LeapIntoTheAir();
                    events.Repeat(25s);
                    break;
                case EVENT_BLIGHTED_ARROWS_SHOOT:
                    DoCastAOE(SPELL_BLIGHTED_ARROWS);
                    events.ScheduleEvent(EVENT_BLIGHTED_ARROWS_IMPACT, 2s, 0, PHASE_COMBAT);
                    break;
                case EVENT_BLIGHTED_ARROWS_IMPACT:
                    if (Creature* stalker = ObjectAccessor::GetCreature(*me, _arrowStalkerGUID))
                    {
                        stalker->RemoveAurasDueToSpell(SPELL_BLIGHTED_ARROWS_GROUND);
                        stalker->CastSpell(nullptr, SPELL_BLIGHTED_ARROWS_IMPACT, true);
                        stalker->DespawnOrUnsummon(2000);
                    }
                    _arrowStalkerGUID.Clear();
                    me->GetMotionMaster()->MoveLand(POINT_LAND, _groundPosition, 20.0f);
                    break;
                case EVENT_CALLING_OF_THE_HIGHBORNE:
                    StartCalling();
                    break;
                case EVENT_CALLING_PULL_PLAYERS:
                    DoCastAOE(SPELL_DEATH_GRIP, true);
                    me->SetDisableGravity(true);
                    me->GetMotionMaster()->MoveTakeoff(POINT_RISE, { RubyDragonshrineCenter.GetPositionX(), RubyDragonshrineCenter.GetPositionY(),
                        RubyDragonshrineCenter.GetPositionZ() + CallingHeight, RubyDragonshrineCenter.GetOrientation() }, 8.0f);
                    events.ScheduleEvent(EVENT_CALLING_SUMMON_GHOULS, 1s, 0, PHASE_CALLING);
                    break;
                case EVENT_CALLING_SUMMON_GHOULS:
                    _killedGhouls = 0;
                    SummonGhouls();
                    events.ScheduleEvent(EVENT_CALLING_CHECK_RING, 1s + 500ms, 0, PHASE_CALLING);
                    break;
                case EVENT_CALLING_CHECK_RING:
                    if (HasActiveGhoul())
                    {
                        DamagePlayersInDarkness();
                        events.Repeat(1s);
                    }
                    else
                        StopCalling();
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (me->GetReactState() == REACT_AGGRESSIVE)
            DoMeleeAttackIfReady();
    }

private:
    void ScheduleCombatEvents()
    {
        events.ScheduleEvent(EVENT_UNHOLY_SHOT, 3s, 5s, 0, PHASE_COMBAT);
        events.ScheduleEvent(EVENT_SHRIEK_OF_THE_HIGHBORNE, 7s, 9s, 0, PHASE_COMBAT);
        events.ScheduleEvent(EVENT_BLACK_ARROW, 10s, 12s, 0, PHASE_COMBAT);
        events.ScheduleEvent(EVENT_BLIGHTED_ARROWS, 15s, 0, PHASE_COMBAT);
    }

    void LeapIntoTheAir()
    {
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.0f, true);
        if (!target)
            return;

        if (Creature* stalker = me->SummonCreature(NPC_BLIGHTED_ARROWS, target->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 15s))
        {
            _arrowStalkerGUID = stalker->GetGUID();
            stalker->CastSpell(stalker, SPELL_BLIGHTED_ARROWS_GROUND, true);
        }

        _groundPosition = me->GetPosition();
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MoveTakeoff(POINT_LEAP, { me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + LeapHeight, me->GetOrientation() }, 20.0f);
    }

    void StartCalling()
    {
        // Sylvanas is still in the air, wait until the arrows have been fired
        if (me->GetReactState() != REACT_AGGRESSIVE)
        {
            events.Repeat(1s);
            return;
        }

        events.SetPhase(PHASE_CALLING);
        for (uint32 eventId : { EVENT_SHRIEK_OF_THE_HIGHBORNE, EVENT_UNHOLY_SHOT, EVENT_BLACK_ARROW, EVENT_BLIGHTED_ARROWS })
            events.CancelEvent(eventId);

        Talk(SAY_CALLING);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        DoCastSelf(SPELL_TELEPORT, true);
        DoCastSelf(SPELL_CALLING_OF_THE_HIGHBORNE, true);
        DoCastSelf(SPELL_CALLING_OF_THE_HIGHBORNE_2, true);
        events.ScheduleEvent(EVENT_CALLING_PULL_PLAYERS, 500ms, 0, PHASE_CALLING);
    }

    void SummonGhouls()
    {
        std::array<Creature*, GhoulCount> ghouls = { };
        for (uint8 i = 0; i < GhoulCount; ++i)
        {
            float angle = Position::NormalizeOrientation(float(i) * 2.0f * float(M_PI) / float(GhoulCount));
            Position position =
            {
                RubyDragonshrineCenter.GetPositionX() + std::cos(angle) * GhoulRingRadius,
                RubyDragonshrineCenter.GetPositionY() + std::sin(angle) * GhoulRingRadius,
                RubyDragonshrineCenter.GetPositionZ() + 5.0f,
                Position::NormalizeOrientation(angle + float(M_PI))
            };
            me->UpdateGroundPositionZ(position.m_positionX, position.m_positionY, position.m_positionZ);

            ghouls[i] = me->SummonCreature(NPC_RISEN_GHOUL, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 4s);
            _ghouls[i] = ghouls[i] ? ghouls[i]->GetGUID() : ObjectGuid::Empty;
        }

        // Every ghoul is linked to its left neighbour
        for (uint8 i = 0; i < GhoulCount; ++i)
            if (ghouls[i] && ghouls[i]->IsAIEnabled())
                ghouls[i]->AI()->SetGUID(_ghouls[(i + 1) % GhoulCount], 0);
    }

    Creature* GetActiveGhoul(uint8 index) const
    {
        Creature* ghoul = ObjectAccessor::GetCreature(*me, _ghouls[index]);
        if (!ghoul || !ghoul->IsAlive())
            return nullptr;

        // Ghouls which have reached Sylvanas have already sacrificed themselves
        if (ghoul->GetExactDist2d(RubyDragonshrineCenter) < 1.0f)
            return nullptr;

        return ghoul;
    }

    bool HasActiveGhoul() const
    {
        for (uint8 i = 0; i < GhoulCount; ++i)
            if (GetActiveGhoul(i))
                return true;

        return false;
    }

    // Returns true when the target stands behind the line that connects both ghouls
    static bool IsBehindLine(Position const& target, Position const& ghoul, Position const& neighbour)
    {
        auto cross = [](Position const& a, Position const& b)
        {
            Position const& center = RubyDragonshrineCenter;
            return (a.GetPositionX() - center.GetPositionX()) * (b.GetPositionY() - center.GetPositionY())
                - (a.GetPositionY() - center.GetPositionY()) * (b.GetPositionX() - center.GetPositionX());
        };

        // Outside of the wedge between both ghouls
        if (cross(ghoul, target) < 0.0f || cross(target, neighbour) < 0.0f)
            return false;

        float side = (neighbour.GetPositionX() - ghoul.GetPositionX()) * (target.GetPositionY() - ghoul.GetPositionY())
            - (neighbour.GetPositionY() - ghoul.GetPositionY()) * (target.GetPositionX() - ghoul.GetPositionX());
        return side < 0.0f;
    }

    void DamagePlayersInDarkness()
    {
        for (uint8 i = 0; i < GhoulCount; ++i)
        {
            Creature* ghoul = GetActiveGhoul(i);
            Creature* neighbour = GetActiveGhoul((i + 1) % GhoulCount);
            if (!ghoul || !neighbour)
                continue;

            for (MapReference const& ref : me->GetMap()->GetPlayers())
            {
                Player* player = ref.GetSource();
                if (!player || !player->IsAlive() || player->IsGameMaster())
                    continue;

                if (player->GetExactDist2d(RubyDragonshrineCenter) > DarknessRadius)
                    continue;

                if (IsBehindLine(player->GetPosition(), ghoul->GetPosition(), neighbour->GetPosition()))
                    player->CastSpell(player, SPELL_WRACKING_PAIN, CastSpellExtraArgs(TRIGGERED_FULL_MASK).SetOriginalCaster(me->GetGUID()));
            }
        }
    }

    void StopCalling()
    {
        _ghouls.fill(ObjectGuid::Empty);
        me->RemoveAurasDueToSpell(SPELL_CALLING_OF_THE_HIGHBORNE);
        me->RemoveAurasDueToSpell(SPELL_CALLING_OF_THE_HIGHBORNE_2);
        me->GetMotionMaster()->MoveLand(POINT_LAND, RubyDragonshrineCenter, 8.0f);
        events.SetPhase(PHASE_COMBAT);
        ScheduleCombatEvents();
        events.ScheduleEvent(EVENT_CALLING_OF_THE_HIGHBORNE, 40s);
    }

    std::array<ObjectGuid, GhoulCount> _ghouls;
    ObjectGuid _arrowStalkerGUID;
    uint8 _killedGhouls;
    Position _groundPosition;
};

// 101397 - Death Grip
class spell_echo_of_sylvanas_death_grip : public SpellScript
{
    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster()->GetPosition(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_echo_of_sylvanas_death_grip::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 100865 - Wracking Pain
class spell_echo_of_sylvanas_wracking_pain_link : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* ghoul = GetCaster()->ToCreature();
        ObjectGuid linkedGhoulGUID = ghoul && ghoul->IsAIEnabled() ? ghoul->AI()->GetGUID(0) : ObjectGuid::Empty;
        targets.remove_if([linkedGhoulGUID](WorldObject const* target)
        {
            return target->GetGUID() != linkedGhoulGUID;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_echo_of_sylvanas_wracking_pain_link::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
    }
};
}

void AddSC_boss_echo_of_sylvanas()
{
    using namespace EndTime;
    using namespace EndTime::EchoOfSylvanas;
    RegisterEndTimeCreatureAI(boss_echo_of_sylvanas);
    RegisterEndTimeCreatureAI(npc_echo_of_sylvanas_risen_ghoul);
    RegisterSpellScript(spell_echo_of_sylvanas_death_grip);
    RegisterSpellScript(spell_echo_of_sylvanas_wracking_pain_link);
}
