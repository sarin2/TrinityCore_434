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
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "TaskScheduler.h"
#include "Vehicle.h"
#include "WaypointManager.h"

namespace Deepholm
{
enum VehicleSeatIds
{
    SEAT_1 = 0,
    SEAT_2 = 1
};

enum Xariona
{
    // Events
    EVENT_FURY_OF_THE_TWILIGHT_FLIGHT = 1,
    EVENT_TWILIGHT_BREATH,
    EVENT_TWILIGHT_BUFFET,
    EVENT_TWILIGHT_FISSURE,
    EVENT_TWILIGHT_ZONE,

    // Spells
    SPELL_ZERO_POWER                        = 87239,
    SPELL_ROGUE_CLASS_CRIT_DODGE_DEBUFF     = 73059,
    SPELL_FURY_OF_THE_TWILIGHT_FLIGHT       = 93554,
    SPELL_TWILIGHT_BREATH                   = 93544,
    SPELL_TWILIGHT_BUFFET_TARGETING         = 95385,
    SPELL_UNLEASHED_MAGIC                   = 93556,
    SPELL_TWILIGHT_FISSURE                  = 93546,
    SPELL_VOID_BLAST                        = 93545,
    SPELL_TWILIGHT_ZONE                     = 93553,

    // Creatures
    NPC_TWILIGHT_FISSURE                    = 50431,
};

struct npc_deepholm_xariona : public ScriptedAI
{
    npc_deepholm_xariona(Creature* creature) : ScriptedAI(creature)
    {
        me->SetPowerType(POWER_ENERGY);
        me->SetMaxPower(POWER_ENERGY, 100);
    }

    void JustEnteredCombat(Unit* /*who*/) override
    {
        me->SetHomePosition(me->GetPosition());
    }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_ZERO_POWER);
        DoCastSelf(SPELL_ROGUE_CLASS_CRIT_DODGE_DEBUFF);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who`*/) override
    {
        _events.ScheduleEvent(EVENT_FURY_OF_THE_TWILIGHT_FLIGHT, 1s);
        _events.ScheduleEvent(EVENT_TWILIGHT_BREATH, 14s);
        _events.ScheduleEvent(EVENT_TWILIGHT_BUFFET, 10s);
        _events.ScheduleEvent(EVENT_TWILIGHT_FISSURE, 23s);
        _events.ScheduleEvent(EVENT_TWILIGHT_ZONE, 31s);
    }

    void JustSummoned(Creature* summon) override
    {
        switch (summon->GetEntry())
        {
            case NPC_TWILIGHT_FISSURE:
                summon->m_Events.AddEventAtOffset([summon]()
                {
                    summon->CastSpell(summon, SPELL_VOID_BLAST);
                    summon->DespawnOrUnsummon(4s);
                }, 4s); // Tooltip states 5 seconds but sniffs say 4
                break;
            default:
                break;
        }
    }

    // She flies back to the place of the pull and keeps her energy for the next fight
    void EnterEvadeMode(EvadeReason why) override
    {
        int32 const energy = me->GetPower(POWER_ENERGY);
        ScriptedAI::EnterEvadeMode(why);
        if (!me->IsAlive())
            return;

        DoCastSelf(SPELL_ZERO_POWER, true);
        DoCastSelf(SPELL_ROGUE_CLASS_CRIT_DODGE_DEBUFF, true);
        me->SetPower(POWER_ENERGY, energy);
    }

    // Goes on with her round at the next point of the ring, the default movement would cross the Temple of Earth to its first point
    void JustReachedHome() override
    {
        ScriptedAI::JustReachedHome();

        WaypointPath const* path = sWaypointMgr->GetPath(me->GetCyclicSplinePathId());
        if (!path || path->Nodes.empty())
            return;

        size_t nearest = 0;
        for (size_t i = 1; i < path->Nodes.size(); ++i)
            if (me->GetExactDist2dSq(path->Nodes[i].X, path->Nodes[i].Y) < me->GetExactDist2dSq(path->Nodes[nearest].X, path->Nodes[nearest].Y))
                nearest = i;

        std::vector<Position> round = { me->GetPosition() };
        for (size_t i = 1; i <= path->Nodes.size(); ++i)
        {
            WaypointNode const& node = path->Nodes[(nearest + i) % path->Nodes.size()];
            round.emplace_back(node.X, node.Y, node.Z);
        }

        me->GetMotionMaster()->MoveCyclicPath(round.data(), round.size(), false, true, path->Nodes.front().Velocity);
        me->setActive(true); // cyclic splines have to be tracked all the time
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            // Creatures do not attack anybody who is far away from their home, so it has to move along with her round
            if (!me->IsInEvadeMode())
                me->SetHomePosition(me->GetPosition());
            return;
        }

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FURY_OF_THE_TWILIGHT_FLIGHT:
                    DoCastSelf(SPELL_FURY_OF_THE_TWILIGHT_FLIGHT);
                    _events.Repeat(30s + 500ms);
                    break;
                case EVENT_TWILIGHT_BREATH:
                    DoCastVictim(SPELL_TWILIGHT_BREATH);
                    _events.Repeat(18s, 20s);
                    break;
                case EVENT_TWILIGHT_BUFFET:
                    DoCastAOE(SPELL_TWILIGHT_BUFFET_TARGETING, CastSpellExtraArgs().AddSpellMod(SPELLVALUE_MAX_TARGETS, 1));
                    _events.Repeat(20s, 22s);
                    break;
                case EVENT_TWILIGHT_FISSURE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.f, true))
                        DoCast(target, SPELL_TWILIGHT_FISSURE);
                    _events.Repeat(23s);
                    break;
                case EVENT_TWILIGHT_ZONE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 55.f, true))
                        DoCast(target, SPELL_TWILIGHT_ZONE);
                    _events.Repeat(31s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        // Costs all of her energy and has the lowest priority of her spells
        if (me->GetPower(POWER_ENERGY) >= 100 && DoCastAOE(SPELL_UNLEASHED_MAGIC) == SPELL_CAST_OK)
        {
            _events.DelayEvents(5s);
            _events.RescheduleEvent(EVENT_FURY_OF_THE_TWILIGHT_FLIGHT, 1ms);
            return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

enum DeepholmTheRealmOfEarth
{
    // Spells
    SPELL_CAMERA_1                      = 84364,
    SPELL_FORCECAST_AGGRA_PING          = 96123,
    SPELL_FORCECAST_TELEPORT            = 84093,
    SPELL_EJECT_PASSENGER_2             = 62539,

    // Events
    EVENT_PING_AGGRA                    = 1,
    EVENT_APPROACH_MAELSTROM,

    // Move Points
    POINT_ID_INTRO_FLIGHT = 0,
    POINT_ID_LEAVE_PLAYER,

    // Creature
    NPC_WYVERN_TEMPLE_OF_EARTH          = 45024
};

struct npc_deepholm_wyvern : public NullCreatureAI
{
    npc_deepholm_wyvern(Creature* creature) : NullCreatureAI(creature) { }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!passenger || !passenger->IsPlayer())
            return;

        if (apply && seatId == SEAT_2)
        {
            if (me->GetEntry() != NPC_WYVERN_TEMPLE_OF_EARTH)
                DoCastSelf(SPELL_CAMERA_1);
            else
                me->GetMotionMaster()->MovePath(me->GetEntry() * 100, false);

            _events.ScheduleEvent(EVENT_PING_AGGRA, 400ms);
        }
    }

    void MovementInform(uint32 motionType, uint32 pointId) override
    {
        if (motionType != WAYPOINT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_ID_INTRO_FLIGHT:
                if (me->GetEntry() != NPC_WYVERN_TEMPLE_OF_EARTH)
                    DoCastSelf(SPELL_FORCECAST_TELEPORT);
                else
                    DoCastSelf(SPELL_EJECT_PASSENGER_2);
                break;
            case POINT_ID_LEAVE_PLAYER:
                me->DespawnOrUnsummon(3s);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_PING_AGGRA:
                    if (Vehicle const* vehicle = me->GetVehicleKit())
                        if (Unit* aggra = vehicle->GetPassenger(SEAT_1))
                            DoCast(aggra, SPELL_FORCECAST_AGGRA_PING);

                    if (me->GetEntry() != NPC_WYVERN_TEMPLE_OF_EARTH)
                        _events.ScheduleEvent(EVENT_APPROACH_MAELSTROM, 800ms);
                    break;
                case EVENT_APPROACH_MAELSTROM:
                    me->GetMotionMaster()->MovePath(me->GetEntry() * 100, false);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
};

// 95385 - Twilight Buffet Targeting
class spell_deepholm_twilight_buffet_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.empty())
            return;

        // Xariona never hits her current victim with Twilight Buffed
        targets.remove_if([&](WorldObject* target)
        {
            return GetCaster()->GetVictim() == target;
        });
    }

    void HandleDummyEffect(SpellEffIndex effIndex)
    {
        if (Unit* caster = GetCaster())
            caster->CastSpell(GetHitUnit(), GetSpellInfo()->Effects[effIndex].BasePoints, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_deepholm_twilight_buffet_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_deepholm_twilight_buffet_targeting::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

/*######
## Fungalmancer Glop, daily quest 28390 (achievement 5445)
######*/

enum FungalmancerGlop
{
    QUEST_GLOP_SON_OF_GLOP          = 28390,

    SPELL_FUNGAL_EVOLUTION          = 81304,
    SPELL_BOOMSHROOM_EXPLOSION      = 81319,
    SPELL_THROW_BOOMSHROOM          = 81320,
    SPELL_FUNGALOPHOBIA_CHECK       = 95540,

    SAY_GLOP_AGGRO                  = 0,
    SAY_GLOP_MUSHROOMS              = 1,
    SAY_GLOP_DEATH                  = 2
};

// 43372 - Fungalmancer Glop
struct npc_fungalmancer_glop : public ScriptedAI
{
    npc_fungalmancer_glop(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _summons.DespawnAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_GLOP_AGGRO);

        // Achievement check: whoever keeps this aura until the end was not hit by a Boomshroom
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 100.0f);
        for (Player* player : players)
            if (player->GetQuestStatus(QUEST_GLOP_SON_OF_GLOP) == QUEST_STATUS_INCOMPLETE)
                player->CastSpell(player, SPELL_FUNGALOPHOBIA_CHECK, true);

        _scheduler.Schedule(5s, [this](TaskContext context)
        {
            DoCastVictim(SPELL_THROW_BOOMSHROOM);
            context.Repeat(7s, 9s);
        })
        .Schedule(20s, [this](TaskContext /*context*/) { Talk(SAY_GLOP_MUSHROOMS); });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_GLOP_DEATH);
        _summons.DespawnAll();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        if (!me->HasUnitState(UNIT_STATE_CASTING))
            DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    SummonList _summons;
};

// 43501 - Boomshroom, it explodes when it has grown to its normal size. The time is an estimate
struct npc_glop_boomshroom : public ScriptedAI
{
    npc_glop_boomshroom(Creature* creature) : ScriptedAI(creature), _step(0) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetControlled(true, UNIT_STATE_ROOT);
        me->SetObjectScale(0.2f);
        DoCastSelf(SPELL_FUNGAL_EVOLUTION, true);

        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            if (++_step < 8)
            {
                me->SetObjectScale(0.2f + 0.1f * _step);
                context.Repeat(1s);
                return;
            }

            me->SetObjectScale(1.0f);
            DoCastSelf(SPELL_BOOMSHROOM_EXPLOSION, true);
            me->DespawnOrUnsummon(1s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    uint8 _step;
};

// 81319 - Boomshroom Explosion
class spell_glop_boomshroom_explosion : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->RemoveAurasDueToSpell(SPELL_FUNGALOPHOBIA_CHECK);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_glop_boomshroom_explosion::HandleHit, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};
}

void AddSC_deepholm()
{
    using namespace Deepholm;
    RegisterCreatureAI(npc_fungalmancer_glop);
    RegisterCreatureAI(npc_glop_boomshroom);
    RegisterSpellScript(spell_glop_boomshroom_explosion);
    RegisterCreatureAI(npc_deepholm_xariona);
    RegisterCreatureAI(npc_deepholm_wyvern);
    RegisterSpellScript(spell_deepholm_twilight_buffet_targeting);
}
