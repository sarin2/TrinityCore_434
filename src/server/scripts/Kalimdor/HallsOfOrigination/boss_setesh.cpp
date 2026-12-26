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
#include "SpellInfo.h"
#include "SpellScript.h"
#include "halls_of_origination.h"

namespace HallsOfOrigination::Setesh
{
enum Texts
{
    SAY_DEATH                       = 0,
    SAY_AGGRO                       = 1,
    SAY_CHAOS_PORTAL                = 2,
    SAY_SLAY                        = 3
};

enum Spells
{
    // Setesh
    SPELL_CHAOS_BOLT                = 77069,
    SPELL_REIGN_OF_CHAOS            = 77023,
    SPELL_CHAOS_BLAST_TARGET        = 76674,    // The target summons the Chaos Blast
    SPELL_CHAOS_BLAST_MISSILE       = 76676,
    SPELL_SEED_OF_CHAOS             = 76888,
    SPELL_CHANNEL_CHAOS_PORTAL      = 76784,

    // Chaos Blast
    SPELL_CHAOS_BLAST               = 76681,

    // Reign of Chaos
    SPELL_REIGN_OF_CHAOS_PERIODIC   = 77026,

    // Chaos Seed
    SPELL_SEED_OF_CHAOS_VISUAL      = 76865,
    SPELL_SEED_OF_CHAOS_EXPLOSION   = 76870,

    // Chaos Portal
    SPELL_CHAOS_PORTAL_VISUAL       = 76714,

    // Void Sentinel
    SPELL_VOID_BARRIER              = 76959,
    SPELL_CHARGED_FISTS             = 77238,

    // Void Seeker
    SPELL_ANTI_MAGIC_PRISON         = 76903
};

enum Creatures
{
    NPC_VOID_SEEKER                 = 41148,
    NPC_VOID_SENTINEL               = 41208,
    NPC_VOID_WURM                   = 41212
};

enum Events
{
    // Setesh
    EVENT_CHAOS_BOLT                = 1,
    EVENT_REIGN_OF_CHAOS,
    EVENT_CHAOS_BLAST,
    EVENT_SEED_OF_CHAOS,
    EVENT_CHAOS_PORTAL,
    EVENT_CHANNEL_CHAOS_PORTAL,
    EVENT_CONTINUE_FIGHT,

    // Summons
    EVENT_LAUNCH_MISSILE,
    EVENT_EXPLODE,
    EVENT_SEARCH_PLAYERS,
    EVENT_OPEN_PORTAL,
    EVENT_SUMMON_VOID_WURMS,
    EVENT_SUMMON_VOID_SEEKER,
    EVENT_SUMMON_VOID_SENTINEL,
    EVENT_SUMMON_REINFORCEMENTS,
    EVENT_CLOSE_PORTAL,
    EVENT_CHARGED_FISTS,
    EVENT_ANTI_MAGIC_PRISON
};

enum Actions
{
    ACTION_OPEN_PORTAL              = 1,
    ACTION_CLOSE_PORTAL
};

enum Points
{
    POINT_CHAOS_PORTAL              = 1
};

float constexpr SETESH_ROOM_SIZE = 80.f;
float constexpr SETESH_WANDER_DISTANCE = 15.f;
float constexpr CHAOS_BLAST_MIN_DISTANCE = 15.f;
uint8 constexpr CHAOS_SEED_COUNT = 3;
uint8 constexpr MAX_VOID_CREATURES = 24;

// Setesh wanders through the room and never uses melee attacks
struct boss_setesh : public BossAI
{
    boss_setesh(Creature* creature) : BossAI(creature, DATA_SETESH) { }

    void Reset() override
    {
        _Reset();
        _portalGUID.Clear();
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void AttackStart(Unit* /*target*/) override { }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->MoveRandom(SETESH_WANDER_DISTANCE);
        events.ScheduleEvent(EVENT_CHAOS_BOLT, 1s);
        events.ScheduleEvent(EVENT_SEED_OF_CHAOS, 8s, 10s);
        events.ScheduleEvent(EVENT_CHAOS_BLAST, 26s, 28s);
        events.ScheduleEvent(EVENT_CHAOS_PORTAL, 11s);
        events.ScheduleEvent(EVENT_REIGN_OF_CHAOS, 43s, 45s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        ClosePortals();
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
        ClosePortals();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_CHAOS_PORTAL)
            return;

        if (Creature* portal = ObjectAccessor::GetCreature(*me, _portalGUID))
            me->SetFacingToObject(portal);

        // Turning would interrupt the channel
        events.ScheduleEvent(EVENT_CHANNEL_CHAOS_PORTAL, 500ms);
        events.ScheduleEvent(EVENT_CONTINUE_FIGHT, 5s);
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
                case EVENT_CHAOS_BOLT:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true))
                        DoCast(target, SPELL_CHAOS_BOLT);
                    events.Repeat(3s, 4s);
                    break;
                case EVENT_REIGN_OF_CHAOS:
                    // Not while he walks to a portal and opens it
                    if (!_portalGUID.IsEmpty())
                    {
                        events.Repeat(500ms);
                        break;
                    }
                    DoCastSelf(SPELL_REIGN_OF_CHAOS);
                    events.Repeat(52s, 57s);
                    // Two portals between two Reigns of Chaos
                    events.RescheduleEvent(EVENT_CHAOS_PORTAL, 18s);
                    break;
                case EVENT_CHAOS_BLAST:
                    DoCastAOE(SPELL_CHAOS_BLAST_TARGET);
                    events.Repeat(35s, 40s);
                    break;
                case EVENT_SEED_OF_CHAOS:
                    for (uint8 i = 0; i < CHAOS_SEED_COUNT; ++i)
                        DoCastSelf(SPELL_SEED_OF_CHAOS, true);
                    events.Repeat(20s, 25s);
                    break;
                case EVENT_CHAOS_PORTAL:
                    MoveToPortal();
                    events.Repeat(23s);
                    break;
                case EVENT_CHANNEL_CHAOS_PORTAL:
                    if (Creature* portal = ObjectAccessor::GetCreature(*me, _portalGUID))
                    {
                        DoCastSelf(SPELL_CHANNEL_CHAOS_PORTAL);
                        portal->AI()->DoAction(ACTION_OPEN_PORTAL);
                    }
                    break;
                case EVENT_CONTINUE_FIGHT:
                    _portalGUID.Clear();
                    me->GetMotionMaster()->MoveRandom(SETESH_WANDER_DISTANCE);
                    events.ScheduleEvent(EVENT_CHAOS_BOLT, 1s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }
    }

private:
    std::vector<Creature*> GetPortals() const
    {
        std::vector<Creature*> portals;
        me->GetCreatureListWithEntryInGrid(portals, NPC_SETESH_CHAOS_PORTAL, SETESH_ROOM_SIZE);
        return portals;
    }

    void MoveToPortal()
    {
        std::vector<Creature*> portals = GetPortals();
        Trinity::Containers::EraseIf(portals, [](Creature const* portal) { return !portal->IsAlive() || portal->HasAura(SPELL_CHAOS_PORTAL_VISUAL); });
        if (portals.empty())
            return;

        Creature const* portal = Trinity::Containers::SelectRandomContainerElement(portals);
        _portalGUID = portal->GetGUID();
        events.CancelEvent(EVENT_CHAOS_BOLT);

        // Stop in front of the portal
        float const angle = portal->GetAngle(me);
        Position const destination = { portal->GetPositionX() + 8.f * std::cos(angle), portal->GetPositionY() + 8.f * std::sin(angle), me->GetPositionZ() };
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_CHAOS_PORTAL, destination);
    }

    void ClosePortals()
    {
        for (Creature* portal : GetPortals())
        {
            if (!portal->IsAlive())
                portal->Respawn();
            portal->AI()->DoAction(ACTION_CLOSE_PORTAL);
        }
    }

    ObjectGuid _portalGUID;
};

struct npc_setesh_chaos_blast : public ScriptedAI
{
    npc_setesh_chaos_blast(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        _events.ScheduleEvent(EVENT_LAUNCH_MISSILE, 1s);
        _events.ScheduleEvent(EVENT_EXPLODE, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* setesh = _instance->GetCreature(DATA_SETESH);
            if (!setesh || !setesh->IsEngaged())
            {
                me->DespawnOrUnsummon();
                return;
            }

            if (eventId == EVENT_LAUNCH_MISSILE)
                setesh->CastSpell(me, SPELL_CHAOS_BLAST_MISSILE, true);
            else if (eventId == EVENT_EXPLODE)
                DoCastSelf(SPELL_CHAOS_BLAST, true);
        }
    }

private:
    InstanceScript* _instance;
    EventMap _events;
};

struct npc_setesh_reign_of_chaos : public ScriptedAI
{
    npc_setesh_reign_of_chaos(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_REIGN_OF_CHAOS_PERIODIC, true);
        me->DespawnOrUnsummon(5500ms);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

struct npc_setesh_chaos_seed : public ScriptedAI
{
    npc_setesh_chaos_seed(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetFaction(FACTION_MONSTER);
        DoCastSelf(SPELL_SEED_OF_CHAOS_VISUAL, true);
        _events.ScheduleEvent(EVENT_SEARCH_PLAYERS, 3s);
        me->DespawnOrUnsummon(40s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_SEARCH_PLAYERS)
            return;

        if (!me->SelectNearestPlayer(3.f))
        {
            _events.Repeat(500ms);
            return;
        }

        me->RemoveAurasDueToSpell(SPELL_SEED_OF_CHAOS_VISUAL);
        DoCastAOE(SPELL_SEED_OF_CHAOS_EXPLOSION, true);
        me->DespawnOrUnsummon(2s);
    }

private:
    EventMap _events;
};

struct npc_setesh_chaos_portal : public ScriptedAI
{
    npc_setesh_chaos_portal(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(false);
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage < me->GetHealth())
            return;

        // A destroyed portal only closes: Setesh opens portals at the same places again
        damage = me->GetHealth() - 1;
        _events.RescheduleEvent(EVENT_CLOSE_PORTAL, 1ms);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_OPEN_PORTAL:
                // The channel of Setesh ignores a portal which already has this aura
                _events.ScheduleEvent(EVENT_OPEN_PORTAL, 2s);
                if (IsHeroic())
                {
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_SENTINEL, 5s);
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_WURMS, 11s);
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_SEEKER, 21s);
                    _events.ScheduleEvent(EVENT_SUMMON_REINFORCEMENTS, 36s);
                }
                else
                {
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_WURMS, 6500ms);
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_SEEKER, 18500ms);
                    _events.ScheduleEvent(EVENT_SUMMON_VOID_SENTINEL, 33500ms);
                    _events.ScheduleEvent(EVENT_CLOSE_PORTAL, 34500ms);
                }
                break;
            case ACTION_CLOSE_PORTAL:
                _events.Reset();
                me->RemoveAurasDueToSpell(SPELL_CHAOS_PORTAL_VISUAL);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->CombatStop(true);
                me->SetFullHealth();
                break;
            default:
                break;
        }
    }

    void JustSummoned(Creature* summon) override
    {
        // Setesh keeps track of all creatures of the encounter
        if (Creature* setesh = _instance->GetCreature(DATA_SETESH))
            setesh->AI()->JustSummoned(summon);

        DoZoneInCombat(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_OPEN_PORTAL:
                    DoCastSelf(SPELL_CHAOS_PORTAL_VISUAL, true);
                    // Stays open until it is destroyed in heroic difficulty
                    if (IsHeroic())
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    break;
                case EVENT_SUMMON_VOID_WURMS:
                    SummonVoidCreature(NPC_VOID_WURM);
                    SummonVoidCreature(NPC_VOID_WURM);
                    break;
                case EVENT_SUMMON_VOID_SEEKER:
                    SummonVoidCreature(NPC_VOID_SEEKER);
                    break;
                case EVENT_SUMMON_VOID_SENTINEL:
                    SummonVoidCreature(NPC_VOID_SENTINEL);
                    break;
                case EVENT_SUMMON_REINFORCEMENTS:
                    // Either two wurms or one seeker
                    _events.ScheduleEvent(roll_chance_i(50) ? EVENT_SUMMON_VOID_WURMS : EVENT_SUMMON_VOID_SEEKER, 0s);
                    _events.Repeat(15s);
                    break;
                case EVENT_CLOSE_PORTAL:
                    DoAction(ACTION_CLOSE_PORTAL);
                    return;
                default:
                    break;
            }
        }
    }

private:
    void SummonVoidCreature(uint32 entry)
    {
        // Open portals never stop in heroic difficulty
        uint32 count = 0;
        for (uint32 voidEntry : { NPC_VOID_SEEKER, NPC_VOID_SENTINEL, NPC_VOID_WURM })
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, voidEntry, SETESH_ROOM_SIZE);
            count += std::count_if(creatures.begin(), creatures.end(), [](Creature const* creature) { return creature->IsAlive(); });
        }

        if (count >= MAX_VOID_CREATURES)
            return;

        me->SummonCreature(entry, me->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5000);
    }

    InstanceScript* _instance;
    EventMap _events;
};

struct npc_setesh_void_creature : public ScriptedAI
{
    npc_setesh_void_creature(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (me->GetEntry() == NPC_VOID_SENTINEL)
        {
            // Added without the endless channel, which would stop all attacks of the sentinel
            me->AddAura(SPELL_VOID_BARRIER, me);
            _events.ScheduleEvent(EVENT_CHARGED_FISTS, 6s, 8s);
        }
        else if (me->GetEntry() == NPC_VOID_SEEKER)
            _events.ScheduleEvent(EVENT_ANTI_MAGIC_PRISON, 3s, 5s);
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
            if (eventId == EVENT_CHARGED_FISTS)
            {
                DoCastSelf(SPELL_CHARGED_FISTS);
                _events.Repeat(18s, 22s);
            }
            else if (eventId == EVENT_ANTI_MAGIC_PRISON)
            {
                // The range is only 20 yards
                _events.Repeat(DoCastVictim(SPELL_ANTI_MAGIC_PRISON) == SPELL_CAST_OK ? 35s : 1s);
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 76674 - Chaos Blast
class spell_setesh_chaos_blast : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        WorldObject* caster = GetCaster();
        targets.remove_if([caster](WorldObject* target)
        {
            return !target->IsPlayer() || target->GetExactDist2d(caster) < CHAOS_BLAST_MIN_DISTANCE;
        });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_setesh_chaos_blast::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_setesh()
{
    using namespace HallsOfOrigination;
    using namespace HallsOfOrigination::Setesh;
    RegisterHallsOfOriginationCreatureAI(boss_setesh);
    RegisterHallsOfOriginationCreatureAI(npc_setesh_chaos_blast);
    RegisterHallsOfOriginationCreatureAI(npc_setesh_reign_of_chaos);
    RegisterHallsOfOriginationCreatureAI(npc_setesh_chaos_seed);
    RegisterHallsOfOriginationCreatureAI(npc_setesh_chaos_portal);
    RegisterHallsOfOriginationCreatureAI(npc_setesh_void_creature);
    RegisterSpellScript(spell_setesh_chaos_blast);
}
