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
#include "GameObject.h"
#include "GameTime.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "SpellHistory.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::PlagueQuarter
{
enum Spells
{
    // Eye Stalk
    SPELL_MIND_FLAY                 = 130194,
    SPELL_BIRTH                     = 26586,
    SPELL_SUBMERGE_VISUAL           = 26234,

    // Stoneskin Gargoyle
    SPELL_ACID_VOLLEY               = 130240,
    SPELL_STONESKIN                 = 130242,
    SPELL_STONED                    = 10255,
    SPELL_DETECTION                 = 18950
};

// Look and immunity of the Plague Slimes
uint32 const SlimeColorSpells[] =
{
    130244, // black, shadow
    130245, // blue, frost
    130246, // green, nature
    130247  // red, fire
};

enum Events
{
    // Plague Tunnel
    EVENT_SUMMON_EYE                = 1,
    EVENT_CHECK_DOOR,

    // Eye Stalk
    EVENT_LOOK_AROUND,
    EVENT_SUBMERGE,

    // Plague Gauntlet
    EVENT_CHECK_GROUPS,

    // Stoneskin Gargoyle
    EVENT_ACID_VOLLEY,
    EVENT_STONESKIN,

    // Plague Slime
    EVENT_CHANGE_COLOR
};

enum Misc
{
    GO_TUNNEL_EXIT                  = 181496,

    // Bats and grubs in packs, single Plague Beasts
    SPAWN_GROUP_GAUNTLET_FIRST      = 70080,
    SPAWN_GROUP_GAUNTLET_LAST       = 70097
};

// Between the room of Heigan and the room of Loatheb
Position const EyePositions[] =
{
    { 2798.06f, -3788.95f, 274.98f, 1.52f },
    { 2804.25f, -3757.44f, 274.98f, 3.65f },
    { 2867.35f, -3778.54f, 274.98f, 2.48f },
    { 2895.12f, -3779.74f, 274.98f, 2.65f },
    { 2830.70f, -3777.03f, 274.98f, 2.91f },
    { 2851.92f, -3776.44f, 274.98f, 2.53f },
    { 2789.62f, -3752.53f, 274.98f, 2.62f },
    { 2843.34f, -3767.74f, 274.98f, 3.32f },
    { 2797.94f, -3776.81f, 274.98f, 2.36f },
    { 2834.60f, -3751.34f, 274.98f, 4.21f },
    { 2862.27f, -3758.34f, 274.98f, 3.37f },
    { 2813.24f, -3780.76f, 274.98f, 2.50f },
    { 2881.55f, -3782.26f, 274.98f, 2.48f },
    { 2791.84f, -3762.35f, 274.98f, 3.35f },
    { 2877.97f, -3761.82f, 274.98f, 3.65f },
    { 2770.10f, -3782.59f, 274.98f, 1.03f },
    { 2846.52f, -3789.07f, 274.98f, 2.23f }
};

constexpr float EyeAggroRange = 19.0f;
constexpr float EyeSpellRange = 35.0f;
constexpr float MaggotAggroRange = 1.5f;
constexpr float MaggotLeashRange = 40.0f;
constexpr float GargoyleWakeRange = 17.0f;

Position const HubPosition = { 3005.67f, -3434.2f, 304.2f };
constexpr float HubRange = 80.0f;

// Invisible, lets the Eye Stalks appear at changing places of the tunnel and keeps its exit closed until Heigan is dead
struct npc_plague_tunnel_heroic : public ScriptedAI
{
    npc_plague_tunnel_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _places() { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        for (uint8 i = 0; i < (me->GetMap()->Is25ManRaid() ? 5 : 3); ++i)
            _events.ScheduleEvent(EVENT_SUMMON_EYE, randtime(1s, 5s));
        _events.ScheduleEvent(EVENT_CHECK_DOOR, 1s);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        RemoveEye(summon, randtime(21s, 25s));
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        RemoveEye(summon, 0ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SUMMON_EYE:
                    SummonEye();
                    break;
                case EVENT_CHECK_DOOR:
                    if (GameObject* door = me->FindNearestGameObject(GO_TUNNEL_EXIT, 150.0f))
                        _instance->HandleGameObject(ObjectGuid::Empty, _instance->GetBossState(BOSS_HEIGAN) == DONE, door);
                    _events.Repeat(2s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    struct EyePlace
    {
        ObjectGuid Eye;
        uint32 ReadyTime;
    };

    void SummonEye()
    {
        uint32 now = GameTime::GetGameTimeMS();
        std::vector<std::size_t> places;
        for (std::size_t i = 0; i < std::size(EyePositions); ++i)
            if (!_places[i].Eye && _places[i].ReadyTime <= now)
                places.push_back(i);

        if (!places.empty())
        {
            std::size_t place = Trinity::Containers::SelectRandomContainerElement(places);
            if (TempSummon* eye = me->SummonCreature(NPC_H_EYE_STALK, EyePositions[place], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s))
            {
                _places[place].Eye = eye->GetGUID();
                return;
            }
        }

        _events.ScheduleEvent(EVENT_SUMMON_EYE, 1s);
    }

    // Another one appears soon, but not at a place where one has been killed
    void RemoveEye(Creature* summon, Milliseconds pause)
    {
        for (EyePlace& place : _places)
        {
            if (place.Eye == summon->GetGUID())
            {
                place.Eye.Clear();
                place.ReadyTime = GameTime::GetGameTimeMS() + uint32(pause.count());
                _events.ScheduleEvent(EVENT_SUMMON_EYE, randtime(1s, 5s));
                break;
            }
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    std::array<EyePlace, std::size(EyePositions)> _places;
};

struct npc_plague_eye_stalk_heroic : public ScriptedAI
{
    npc_plague_eye_stalk_heroic(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void InitializeAI() override
    {
        me->SetNoCallAssistance(true);
        me->SetControlled(true, UNIT_STATE_ROOT);
        DoCastSelf(SPELL_BIRTH, true);
        _events.ScheduleEvent(EVENT_LOOK_AROUND, 1s);
        _events.ScheduleEvent(EVENT_SUBMERGE, randtime(15s, 20s));
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (me->IsWithinDist(who, EyeAggroRange))
            ScriptedAI::MoveInLineOfSight(who);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LOOK_AROUND:
                    // It may appear next to somebody who does not move
                    if (!me->IsInCombat())
                        if (Player* player = me->SelectNearestPlayer(EyeAggroRange))
                            MoveInLineOfSight(player);
                    _events.Repeat(500ms);
                    break;
                case EVENT_SUBMERGE:
                    _events.Reset();
                    me->SetReactState(REACT_PASSIVE);
                    me->InterruptNonMeleeSpells(false);
                    me->AttackStop();
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    DoCastSelf(SPELL_SUBMERGE_VISUAL, true);
                    me->DespawnOrUnsummon(2s);
                    break;
                default:
                    break;
            }
        }

        if (me->HasReactState(REACT_PASSIVE) || !UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        Unit* target = SelectTarget(SELECT_TARGET_MINDISTANCE, 0, EyeSpellRange, true);
        if (!target)
        {
            EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
            return;
        }

        if (!me->GetSpellHistory()->IsSchoolLocked(SPELL_SCHOOL_MASK_SHADOW))
            DoCast(target, SPELL_MIND_FLAY);

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// Slow, notices only who steps on it
struct npc_plague_maggot_heroic : public ScriptedAI
{
    npc_plague_maggot_heroic(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetNoCallAssistance(true);
        ScriptedAI::InitializeAI();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (me->GetExactDist(who) <= MaggotAggroRange + me->GetCombatReach())
            ScriptedAI::MoveInLineOfSight(who);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        if (me->GetExactDist(me->GetHomePosition()) > MaggotLeashRange)
        {
            EnterEvadeMode(EVADE_REASON_BOUNDARY);
            return;
        }

        DoMeleeAttackIfReady();
    }
};

// Invisible. After the death of Noth the packs between his room and Heigan's room return again and again until Heigan is dead
struct npc_plague_gauntlet_heroic : public ScriptedAI
{
    npc_plague_gauntlet_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->setActive(true);
        for (uint32 groupId = SPAWN_GROUP_GAUNTLET_FIRST; groupId <= SPAWN_GROUP_GAUNTLET_LAST; ++groupId)
        {
            Group& group = _groups[groupId];
            for (auto const& [id, metadata] : sObjectMgr->GetSpawnMetadataForGroup(groupId))
            {
                CreatureData const* data = metadata->type == SPAWN_TYPE_CREATURE ? sObjectMgr->GetCreatureData(metadata->spawnId) : nullptr;
                if (!data)
                    continue;

                group.Members.push_back({ metadata->spawnId, ObjectGuid::Empty });
                if (data->id == NPC_H_PLAGUE_BEAST)
                    group.RespawnTime = 270s;
            }
        }
        _events.ScheduleEvent(EVENT_CHECK_GROUPS, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_CHECK_GROUPS || _instance->GetBossState(BOSS_HEIGAN) == DONE)
            return;

        if (_instance->GetBossState(BOSS_NOTH) == DONE)
            for (auto& [id, group] : _groups)
                CheckGroup(group);
        _events.Repeat(1s);
    }

private:
    struct Member
    {
        ObjectGuid::LowType SpawnId;
        ObjectGuid Summon;
    };

    struct Group
    {
        std::vector<Member> Members;
        Milliseconds RespawnTime = 30s;
        Milliseconds DeadTime = 0ms;
    };

    bool IsAlive(Member const& member) const
    {
        if (!member.Summon.IsEmpty())
        {
            Creature const* summon = ObjectAccessor::GetCreature(*me, member.Summon);
            return summon && summon->IsAlive();
        }

        return !me->GetMap()->GetCreatureRespawnTime(member.SpawnId);
    }

    void CheckGroup(Group& group)
    {
        if (group.Members.empty() || std::any_of(group.Members.begin(), group.Members.end(), [this](Member const& member) { return IsAlive(member); }))
        {
            group.DeadTime = 0ms;
            return;
        }

        group.DeadTime += 1s;
        if (group.DeadTime <= group.RespawnTime || _instance->GetBossState(BOSS_HEIGAN) == IN_PROGRESS)
            return;

        group.DeadTime = 0ms;
        for (Member& member : group.Members)
        {
            // The spawn can have been deleted in the meantime
            CreatureData const* data = sObjectMgr->GetCreatureData(member.SpawnId);
            TempSummon* summon = data ? me->SummonCreature(data->id, data->spawnPoint, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s) : nullptr;
            if (!summon)
                continue;

            // Only the first ones have loot
            summon->SetLootMode(0);
            member.Summon = summon->GetGUID();

            CreatureAddon const* addon = sObjectMgr->GetCreatureAddon(member.SpawnId);
            if (addon && addon->waypointPathId)
            {
                summon->LoadPath(addon->waypointPathId);
                summon->SetDefaultMovementType(WAYPOINT_MOTION_TYPE);
            }
            else if (data->wanderDistance > 0.0f)
            {
                summon->SetWanderDistance(data->wanderDistance);
                summon->SetDefaultMovementType(RANDOM_MOTION_TYPE);
            }
            summon->GetMotionMaster()->Initialize();
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    std::map<uint32, Group> _groups;
};

// Ghouls, bats, grubs, beasts and the undead of Noth, their abilities are in the database.
// The slopes and corners between the rooms have places where a creature does not get to its victim
struct npc_plague_trash_heroic : public SmartAI
{
    npc_plague_trash_heroic(Creature* creature) : SmartAI(creature) { }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);
        _reachCheck.Update(me, diff);
    }

private:
    PackReachCheck _reachCheck;
};

// Most of them sit as statues until somebody comes near
struct npc_plague_gargoyle_heroic : public ScriptedAI
{
    npc_plague_gargoyle_heroic(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        TurnToStone();
    }

    void Reset() override
    {
        _events.Reset();
        _canCastStoneskin = true;
        DoCastSelf(SPELL_DETECTION, true);
    }

    void JustReachedHome() override
    {
        TurnToStone();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (me->IsWithinDist(who, GargoyleWakeRange))
            ScriptedAI::MoveInLineOfSight(who);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        me->RemoveAurasDueToSpell(SPELL_STONED);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        _events.ScheduleEvent(EVENT_ACID_VOLLEY, randtime(3s, 6500ms));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        // They do not leave their quarter
        if (me->IsWithinDist2d(&HubPosition, HubRange))
        {
            EnterEvadeMode(EVADE_REASON_BOUNDARY);
            return;
        }

        _reachCheck.Update(me, diff);
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_canCastStoneskin && HealthBelowPct(31))
        {
            _canCastStoneskin = false;
            _events.ScheduleEvent(EVENT_STONESKIN, 60s);
            DoCastSelf(SPELL_STONESKIN);
            return;
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ACID_VOLLEY:
                    DoCastAOE(SPELL_ACID_VOLLEY);
                    _events.Repeat(8s);
                    break;
                case EVENT_STONESKIN:
                    _canCastStoneskin = true;
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void TurnToStone()
    {
        if (me->GetDefaultMovementType() != IDLE_MOTION_TYPE)
            return;

        me->SetStandState(UNIT_STAND_STATE_SUBMERGED);
        DoCastSelf(SPELL_STONED, true);
    }

    EventMap _events;
    PackReachCheck _reachCheck;
    bool _canCastStoneskin = true;
};

// Changes its color and with it the school of magic that cannot hurt it
struct npc_plague_slime_heroic : public ScriptedAI
{
    npc_plague_slime_heroic(Creature* creature) : ScriptedAI(creature), _color(0) { }

    void Reset() override
    {
        _events.Reset();
        for (uint32 spellId : SlimeColorSpells)
            me->RemoveAurasDueToSpell(spellId);
        _color = 0;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        me->CallForHelp(10.0f);
        ChangeColor();
        _events.ScheduleEvent(EVENT_CHANGE_COLOR, randtime(9s, 12s));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _reachCheck.Update(me, diff);
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_CHANGE_COLOR)
        {
            ChangeColor();
            _events.Repeat(randtime(9s, 12s));
        }

        DoMeleeAttackIfReady();
    }

private:
    void ChangeColor()
    {
        std::vector<uint32> colors(std::begin(SlimeColorSpells), std::end(SlimeColorSpells));
        colors.erase(std::remove(colors.begin(), colors.end(), _color), colors.end());

        if (_color)
            me->RemoveAurasDueToSpell(_color);
        _color = Trinity::Containers::SelectRandomContainerElement(colors);
        DoCastSelf(_color, true);
    }

    EventMap _events;
    PackReachCheck _reachCheck;
    uint32 _color;
};
}

void AddSC_naxxramas_plague_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::PlagueQuarter;
    RegisterNaxxramasCreatureAI(npc_plague_tunnel_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_eye_stalk_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_maggot_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_gauntlet_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_trash_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_gargoyle_heroic);
    RegisterNaxxramasCreatureAI(npc_plague_slime_heroic);
}
