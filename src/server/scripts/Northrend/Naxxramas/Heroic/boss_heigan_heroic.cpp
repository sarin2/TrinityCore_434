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
#include "InstanceScript.h"
#include "Map.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "naxxramas_plague_heroic.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"

namespace Naxxramas::Heroic::Heigan
{
enum Spells
{
    SPELL_ERUPTION              = 130180,
    SPELL_DECREPIT_FEVER        = 130182,
    SPELL_MANA_BURN             = 130184,
    SPELL_TELEPORT_PLAYER       = 130186,
    SPELL_PLAGUE_CLOUD          = 130188,
    SPELL_PLAGUE_CLOUD_TUNNEL   = 130192,
    SPELL_TELEPORT_SELF         = 30211,
    SPELL_BERSERK               = 26662
};

enum Texts
{
    SAY_AGGRO                   = 0,
    SAY_SLAY                    = 1,
    SAY_TAUNT                   = 2,
    SAY_DEATH                   = 3,
    EMOTE_DANCE                 = 4,
    EMOTE_DANCE_END             = 5,
    SAY_DANCE                   = 6,
    EMOTE_DEATH                 = 7
};

enum Events
{
    EVENT_FEVER                 = 1,
    EVENT_MANA_BURN,
    EVENT_TELEPORT_PLAYERS,
    EVENT_DANCE,

    EVENT_DANCE_YELL,
    EVENT_PLAGUE_CLOUD_TUNNEL,
    EVENT_DANCE_END,

    EVENT_ERUPTION,
    EVENT_CLOSE_DOOR,
    EVENT_TAUNT,
    EVENT_CHECK_REACH,
    EVENT_BERSERK
};

enum EventGroups
{
    GROUP_FIGHT                 = 1,
    GROUP_DANCE
};

constexpr uint32 FirstFissureSpawnId = 84980;

// Number of fissures in the four sections of the floor, their spawn ids follow each other. Section 0 is next to the entrance
uint8 const FissureCounts[] = { 15, 25, 23, 13 };
constexpr uint8 SectionCount = uint8(std::size(FissureCounts));

// The floor lies between 273.6 and 274.4, his platform at 276.5
Position const PlatformPosition = { 2793.86f, -3707.38f, 276.55f, 0.0f };
constexpr float PlatformHeight = 275.5f;
constexpr float PlatformRange = 20.0f;

// The corridor in front of the entrance lies in the reach of the fissures, but not in the room
constexpr float EntranceDoorX = 2822.9f;

// Next to the entrance, out of his reach
Position const RoomPosition = { 2818.0f, -3686.0f, 273.8f, 3.14f };

// The tunnel behind his room belongs to the fight, but he does not attack anybody there
bool IsInTunnel(WorldObject const* object)
{
    // East of the passage its niches reach further to the north
    float north = object->GetPositionX() > 2785.0f ? -3735.0f : -3742.0f;
    return object->GetPositionY() < north && object->GetPositionY() > -3830.0f && object->GetPositionX() > 2735.0f && object->GetPositionX() < 2940.0f;
}

// The height alone is not enough, it is also reached by a jump from the floor
bool IsOnPlatform(WorldObject const* object)
{
    return object->GetPositionZ() > PlatformHeight && object->IsInDist2d(&PlatformPosition, PlatformRange);
}

struct boss_heigan_heroic : public BossAI
{
    boss_heigan_heroic(Creature* creature) : BossAI(creature, BOSS_HEIGAN), _safeSection(0), _sectionStep(1), _dancing(false) { }

    void Reset() override
    {
        _Reset();
        _dancing = false;
        _teleportedPlayers.clear();
        _reachCheck.Reset();
        me->SetReactState(REACT_AGGRESSIVE);
        if (instance->GetBossState(BOSS_HEIGAN) != DONE)
            SetDoor(GO_PASSAGE_HEIGAN, false);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (me->IsAlive() && !me->IsInEvadeMode())
        {
            me->CastStop();
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_DECREPIT_FEVER, me));
            // The door to the tunnel closes
            for (Player* player : GetPlayersInTunnel())
                player->NearTeleportTo(RoomPosition);
        }

        BossAI::EnterEvadeMode(why);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);

        FindFissures();
        ResetSafeSection();

        // The door to the tunnel is open during the fight, the entrance closes a little later
        SetDoor(GO_PASSAGE_HEIGAN, true);
        SetDoor(GO_ROOM_HEIGAN, true);

        events.ScheduleEvent(EVENT_CLOSE_DOOR, 15s);
        events.ScheduleEvent(EVENT_TAUNT, randtime(20s, 70s));
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 11min);
        events.ScheduleEvent(EVENT_ERUPTION, 15s);
        events.ScheduleEvent(EVENT_FEVER, randtime(12s, 20s), GROUP_FIGHT);
        events.ScheduleEvent(EVENT_MANA_BURN, 15s, GROUP_FIGHT);
        events.ScheduleEvent(EVENT_TELEPORT_PLAYERS, 40s, GROUP_FIGHT);
        events.ScheduleEvent(EVENT_DANCE, 90s, GROUP_FIGHT);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        Talk(EMOTE_DEATH);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FEVER:
                    DoCastAOE(SPELL_DECREPIT_FEVER);
                    events.Repeat(randtime(20s, 25s));
                    break;
                case EVENT_MANA_BURN:
                    DoCastAOE(SPELL_MANA_BURN);
                    events.Repeat(8s);
                    break;
                case EVENT_TELEPORT_PLAYERS:
                    TeleportPlayers();
                    break;
                case EVENT_DANCE:
                    StartDance();
                    break;
                case EVENT_DANCE_YELL:
                    Talk(SAY_DANCE);
                    break;
                case EVENT_PLAGUE_CLOUD_TUNNEL:
                    // During the dance he attacks nobody and would not notice that the fight is lost
                    if (!IsRaidInRoom())
                    {
                        EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        return;
                    }
                    for (Player* player : GetPlayersInTunnel())
                        DoCast(player, SPELL_PLAGUE_CLOUD_TUNNEL, true);
                    events.Repeat(3s);
                    break;
                case EVENT_DANCE_END:
                    EndDance();
                    break;
                case EVENT_ERUPTION:
                    Erupt();
                    events.Repeat(_dancing ? 3s : 10s);
                    break;
                case EVENT_CLOSE_DOOR:
                    SetDoor(GO_ROOM_HEIGAN, false);
                    break;
                case EVENT_TAUNT:
                    Talk(SAY_TAUNT);
                    events.Repeat(randtime(20s, 70s));
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    if (_dancing)
                        events.Repeat(1s);
                    else
                        DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

    // Every place of the floor belongs to its nearest fissure, so nobody is hit twice and there are no gaps between the fissures
    bool IsEruptionTarget(GameObject const* source, WorldObject const* target) const
    {
        if (IsOnPlatform(target) || IsInTunnel(target) || target->GetPositionX() > EntranceDoorX)
            return false;

        float distance = target->GetExactDist2dSq(source);
        for (std::vector<Fissure> const& section : _fissures)
            for (Fissure const& fissure : section)
                if (target->GetExactDist2dSq(fissure.Pos) < distance)
                    return false;

        return true;
    }

private:
    void SetDoor(uint32 entry, bool open)
    {
        if (GameObject* door = me->FindNearestGameObject(entry, 200.0f))
            instance->HandleGameObject(ObjectGuid::Empty, open, door);
    }

    bool IsRaidInRoom() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && CheckBoundary(player))
                    return true;

        return false;
    }

    std::vector<Player*> GetPlayersInTunnel() const
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && IsInTunnel(player))
                    players.push_back(player);

        return players;
    }

    // Some fissures have several spawns at the same place, one of them is enough
    void FindFissures()
    {
        auto const& gameObjects = me->GetMap()->GetGameObjectBySpawnIdStore();
        uint32 spawnId = FirstFissureSpawnId;
        for (uint8 section = 0; section < SectionCount; ++section)
        {
            _fissures[section].clear();
            std::set<uint32> entries;
            for (uint8 i = 0; i < FissureCounts[section]; ++i)
                for (auto const& [id, fissure] : Trinity::Containers::MapEqualRange(gameObjects, spawnId++))
                    if (entries.insert(fissure->GetEntry()).second)
                        _fissures[section].push_back({ fissure->GetGUID(), fissure->GetPosition() });
        }
    }

    void ResetSafeSection()
    {
        _safeSection = 0;
        _sectionStep = 1;
    }

    void Erupt()
    {
        for (uint8 section = 0; section < SectionCount; ++section)
        {
            if (section == _safeSection)
                continue;

            for (Fissure const& fissure : _fissures[section])
            {
                if (GameObject* source = ObjectAccessor::GetGameObject(*me, fissure.Guid))
                {
                    // Without a unit behind it the spell of a gameobject deals no damage
                    source->SendCustomAnim(0);
                    source->CastSpell(nullptr, SPELL_ERUPTION, CastSpellExtraArgs().SetOriginalCaster(me->GetGUID()));
                }
            }
        }

        if (_safeSection == 0)
            _sectionStep = 1;
        else if (_safeSection == SectionCount - 1)
            _sectionStep = -1;

        _safeSection += _sectionStep;
    }

    // Everybody can be sent away once in every phase, but never the tank and never one of the last two healers of a small raid
    void TeleportPlayers()
    {
        std::vector<Player*> targets;
        uint32 healers = 0;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsAlive() || player->IsGameMaster())
                continue;

            if (IsHealer(player))
                ++healers;

            if (CanAIAttack(player) && player != me->GetVictim() && _teleportedPlayers.find(player->GetGUID()) == _teleportedPlayers.end())
                targets.push_back(player);
        }

        if (!Is25ManRaid() && healers <= 2)
            Trinity::Containers::EraseIf(targets, IsHealer);

        Trinity::Containers::RandomResize(targets, Is25ManRaid() ? 2 : 1);
        for (Player* player : targets)
        {
            _teleportedPlayers.insert(player->GetGUID());
            player->CastSpell(player, SPELL_TELEPORT_PLAYER, true);
        }
    }

    void StartDance()
    {
        events.CancelEventGroup(GROUP_FIGHT);
        _dancing = true;
        ResetSafeSection();

        Talk(EMOTE_DANCE);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->StopMoving();
        DoCastSelf(SPELL_TELEPORT_SELF);
        DoCastSelf(SPELL_PLAGUE_CLOUD);

        events.ScheduleEvent(EVENT_DANCE_YELL, 1500ms, GROUP_DANCE);
        events.ScheduleEvent(EVENT_PLAGUE_CLOUD_TUNNEL, 3s, GROUP_DANCE);
        events.ScheduleEvent(EVENT_DANCE_END, 45s, GROUP_DANCE);
        events.RescheduleEvent(EVENT_ERUPTION, 4s);
    }

    void EndDance()
    {
        events.CancelEventGroup(GROUP_DANCE);
        _dancing = false;
        _teleportedPlayers.clear();
        ResetSafeSection();

        Talk(EMOTE_DANCE_END);
        me->CastStop();
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();

        events.RescheduleEvent(EVENT_ERUPTION, 10s);
        events.ScheduleEvent(EVENT_FEVER, randtime(4s, 8s), GROUP_FIGHT);
        events.ScheduleEvent(EVENT_MANA_BURN, 10s, GROUP_FIGHT);
        events.ScheduleEvent(EVENT_TELEPORT_PLAYERS, 18s, GROUP_FIGHT);
        events.ScheduleEvent(EVENT_TELEPORT_PLAYERS, 48s, GROUP_FIGHT);
        events.ScheduleEvent(EVENT_DANCE, 90s, GROUP_FIGHT);
    }

    struct Fissure
    {
        ObjectGuid Guid;
        Position Pos;
    };

    std::vector<Fissure> _fissures[SectionCount];
    GuidSet _teleportedPlayers;
    ReachCheck _reachCheck;
    uint8 _safeSection;
    int8 _sectionStep;
    bool _dancing;
};

// 130180, 130181 - Eruption
class spell_heigan_heroic_eruption : public SpellScript
{
    // The fissures in the floor are the casters
    bool Load() override
    {
        return GetGObjCaster() && GetGObjCaster()->GetInstanceScript();
    }

    boss_heigan_heroic* GetHeiganAI() const
    {
        GameObject* fissure = GetGObjCaster();
        Creature* heigan = ObjectAccessor::GetCreature(*fissure, fissure->GetInstanceScript()->GetGuidData(DATA_HEIGAN));
        return heigan ? dynamic_cast<boss_heigan_heroic*>(heigan->AI()) : nullptr;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (boss_heigan_heroic* heigan = GetHeiganAI())
        {
            targets.remove_if([heigan, fissure = GetGObjCaster()](WorldObject const* target)
            {
                return !heigan->IsEruptionTarget(fissure, target);
            });
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_heigan_heroic_eruption::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};
}

void AddSC_boss_heigan_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Heigan;
    RegisterNaxxramasCreatureAI(boss_heigan_heroic);
    RegisterSpellScript(spell_heigan_heroic_eruption);
}
