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
#include "EventMap.h"
#include "Containers.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptMgr.h"

#include <algorithm>
#include <array>

namespace EndTime
{
ObjectData const creatureData[] =
{
    { BOSS_ECHO_OF_BAINE,       DATA_ECHO_OF_BAINE      },
    { BOSS_ECHO_OF_SYLVANAS,    DATA_ECHO_OF_SYLVANAS   },
    { BOSS_ECHO_OF_TYRANDE,     DATA_ECHO_OF_TYRANDE    },
    { BOSS_MUROZOND,            DATA_MUROZOND           },
    { NPC_ARCANE_CIRCLE,        DATA_ARCANE_CIRCLE      },
    { 0,                        0                       } // END
};

ObjectData const gameobjectData[] =
{
    { GO_HOURGLASS_OF_TIME, DATA_HOURGLASS_OF_TIME },
    { 0,                    0                      } // END
};

DoorData const doorData[] =
{
    { GO_BAINE_FIRE_WALL,   DATA_ECHO_OF_BAINE, DOOR_TYPE_ROOM },
    { 0,                    0,                  DOOR_TYPE_ROOM } // END
};

enum ETEvents
{
    EVENT_RESPAWN_MUROZOND = 1
};

enum ETSpawnGroups
{
    SPAWN_GROUP_ID_MUROZOND_CHEST   = 437,
    SPAWN_GROUP_ID_ECHO_OF_JAINA    = 460
};

enum ETAreaIds
{
    AREA_ID_BRONZE_DRAGON_SHRINE = 5795
};

enum ETWorldStates
{
    WORLD_STATE_ID_SHOW_COLLECTED_STAVE_FRAGMENTS   = 6046,
    WORLD_STATE_ID_COLLECTED_STAVE_FRAGMENTS        = 6025,
    WORLD_STATE_ID_MOON_GUARD_FAILED                = 6044  // Achievement 5995 - Moon Guard
};

enum ETPoolsOfMoonlight
{
    POOLS_CLEARED                   = 1,
    POOLS_CLEARED_MOON_GUARD_FAILED = 2
};

enum ETMapEvents
{
    MAP_EVENT_AZURE_DRAGONSHRINE_ENTERED = 29225,
    MAP_EVENT_MOON_GUARD_FAILED          = 29235  // Sent when the healer is hit on the way to the Echo of Tyrande
};

enum ETSpells
{
    SPELL_SUMMON_PHANTOM        = 102200,

    // Encounter credits, see `instance_encounters`
    SPELL_CREDIT_FIRST_ECHO     = 72959,
    SPELL_CREDIT_SECOND_ECHO    = 94981
};

enum ETArchivalPurposes
{
    QUEST_ARCHIVAL_PURPOSES     = 30097,
    ITEM_ALURMIS_VESSEL         = 77955
};

struct ArchiveInfo
{
    uint32 CreatureEntry;
    uint32 VesselSpellId; // Cast by the player on the corpse
    uint32 CreditSpellId; // Sent back by the corpse
};

std::array<ArchiveInfo, 4> constexpr ArchiveSpells =
{{
    { BOSS_ECHO_OF_SYLVANAS,    109277, 109278 },
    { BOSS_ECHO_OF_JAINA,       109283, 109284 },
    { BOSS_ECHO_OF_BAINE,       109287, 109288 },
    { BOSS_ECHO_OF_TYRANDE,     109291, 109292 }
}};

std::array<Position const, 2> MurozondSpawnPositions =
{
    Position(4288.125f, -456.40277f, 160.4989f,  2.98451f), // Initial spawn position
    Position(4181.117f, -420.21933f, 138.38057f, 3.10668f)  // Respawn position
};

class instance_end_time : public InstanceMapScript
{
public:
    instance_end_time() : InstanceMapScript(ETScriptName, 938) { }

    struct instance_end_time_InstanceMapScript : public InstanceScript
    {
        instance_end_time_InstanceMapScript(InstanceMap* map) : InstanceScript(map),
            _killedInfiniteDragonkins(0), _collectedStaffFragments(0), _poolsOfMoonlightCleared(0)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameobjectData);

            // Only two of the four echoes have to be defeated, picked at random for every instance
            _echoes = { DATA_ECHO_OF_BAINE, DATA_ECHO_OF_JAINA, DATA_ECHO_OF_SYLVANAS, DATA_ECHO_OF_TYRANDE };
            Trinity::Containers::RandomShuffle(_echoes);
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            uint32 firstEcho = 0;
            uint32 secondEcho = 0;
            uint32 poolsOfMoonlightCleared = 0;
            if (!(data >> firstEcho >> secondEcho >> poolsOfMoonlightCleared) || firstEcho > DATA_ECHO_OF_TYRANDE || secondEcho > DATA_ECHO_OF_TYRANDE || firstEcho == secondEcho)
            {
                // Saved before the echoes were picked at random, keep those which have been defeated already
                std::stable_partition(_echoes.begin(), _echoes.end(), [this](uint32 echo) { return GetBossState(echo) == DONE; });
                return;
            }

            _echoes[0] = firstEcho;
            _echoes[1] = secondEcho;
            _poolsOfMoonlightCleared = poolsOfMoonlightCleared;
            if (_poolsOfMoonlightCleared == POOLS_CLEARED_MOON_GUARD_FAILED)
                SetData(DATA_TYRANDE_ACHIEVEMENT_FAILED, 1);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << _echoes[0] << ' ' << _echoes[1] << ' ' << _poolsOfMoonlightCleared;
        }

        void ProcessEvent(WorldObject* /*obj*/, uint32 eventId, WorldObject* /*invoker*/) override
        {
            if (_executedMapEvents.find(eventId) != _executedMapEvents.end())
                return;

            switch (eventId)
            {
                case MAP_EVENT_AZURE_DRAGONSHRINE_ENTERED:
                    if (GetBossState(DATA_ECHO_OF_JAINA) == DONE)
                        break;
                    DoUpdateWorldState(WORLD_STATE_ID_SHOW_COLLECTED_STAVE_FRAGMENTS, 1);
                    break;
                case MAP_EVENT_MOON_GUARD_FAILED:
                    SetData(DATA_TYRANDE_ACHIEVEMENT_FAILED, 1);
                    return;
                default:
                    break;
            }

            _executedMapEvents.insert(eventId);
        }

        void Create() override
        {
            InstanceScript::Create();

            // Store the picked echoes
            SaveToDB();

            // The instance has been created without save data, just spawn Murozond at his initial position.
            instance->SummonCreature(BOSS_MUROZOND, MurozondSpawnPositions[0]);
        }

        void Load(char const* data) override
        {
            InstanceScript::Load(data);

            // The instance has been created from existing save data, but Murozond has not been defeated yet. Spawn him at his initial position.
            if (GetBossState(DATA_MUROZOND) != DONE)
                instance->SummonCreature(BOSS_MUROZOND, MurozondSpawnPositions[0]);
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (!unit->IsCreature())
                return;

            switch (unit->GetEntry())
            {
                case NPC_INFINITE_SUPRESSOR:
                case NPC_INFINITE_WARDEN:
                    ++_killedInfiniteDragonkins;
                    if (_killedInfiniteDragonkins == 4 || _killedInfiniteDragonkins == 8)
                        if (Creature* murozond = GetCreature(DATA_MUROZOND))
                            if (murozond->IsAIEnabled())
                                murozond->AI()->SetData(DATA_MUROZOND_INTRO, _killedInfiniteDragonkins == 4 ? IN_PROGRESS : DONE);
                    break;
                case BOSS_ECHO_OF_BAINE:
                case BOSS_ECHO_OF_JAINA:
                case BOSS_ECHO_OF_SYLVANAS:
                case BOSS_ECHO_OF_TYRANDE:
                    ArchiveEcho(unit);
                    break;
                default:
                    break;
            }
        }

        // Alurmi's Vessel archives the information of the defeated echo on its own
        void ArchiveEcho(Unit* echo)
        {
            auto archive = std::find_if(ArchiveSpells.begin(), ArchiveSpells.end(), [echo](ArchiveInfo const& info) { return info.CreatureEntry == echo->GetEntry(); });
            if (archive == ArchiveSpells.end())
                return;

            for (MapReference const& ref : instance->GetPlayers())
            {
                Player* player = ref.GetSource();
                if (!player || player->GetQuestStatus(QUEST_ARCHIVAL_PURPOSES) != QUEST_STATUS_INCOMPLETE || !player->HasItemCount(ITEM_ALURMIS_VESSEL))
                    continue;

                // The channel of the vessel must not interrupt a player who is casting
                if (!player->IsNonMeleeSpellCast(false))
                    player->CastSpell(echo, archive->VesselSpellId, true);
                else
                    echo->m_Events.AddEventAtOffset([echo, playerGuid = player->GetGUID(), spellId = archive->CreditSpellId]()
                    {
                        if (Player* target = ObjectAccessor::GetPlayer(*echo, playerGuid))
                            echo->CastSpell(target, spellId, true);
                    }, 1s);
            }
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_NOZDORMU_DRAGON_SHRINES:
                    if (creature->GetAreaId() == AREA_ID_BRONZE_DRAGON_SHRINE)
                        AddObject(creature, DATA_NOZDORMU_BRONZE_DRAGON_SHRINE, true);
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);

            switch (creature->GetEntry())
            {
                case NPC_NOZDORMU_DRAGON_SHRINES:
                    if (creature->GetAreaId() == AREA_ID_BRONZE_DRAGON_SHRINE)
                        AddObject(creature, DATA_NOZDORMU_BRONZE_DRAGON_SHRINE, false);
                    break;
                default:
                    break;
            }
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (type < DATA_MUROZOND && state == DONE)
            {
                uint32 defeatedEchoes = 0;
                for (uint32 echo : { DATA_ECHO_OF_BAINE, DATA_ECHO_OF_JAINA, DATA_ECHO_OF_SYLVANAS, DATA_ECHO_OF_TYRANDE })
                    if (GetBossState(echo) == DONE)
                        ++defeatedEchoes;

                UpdateEncounterStateForSpellCast(defeatedEchoes > 1 ? SPELL_CREDIT_SECOND_ECHO : SPELL_CREDIT_FIRST_ECHO, nullptr);
                SaveToDB();
            }

            switch (type)
            {
                case DATA_MUROZOND:
                    if (state == FAIL)
                        _events.ScheduleEvent(EVENT_RESPAWN_MUROZOND, 2min);
                    else if (state == DONE)
                        instance->SpawnGroupSpawn(SPAWN_GROUP_ID_MUROZOND_CHEST);
                    break;
                case DATA_ECHO_OF_JAINA:
                    if (state == IN_PROGRESS)
                    {
                        DoUpdateWorldState(WORLD_STATE_ID_SHOW_COLLECTED_STAVE_FRAGMENTS, 0);
                        if (Creature* circle = GetCreature(DATA_ARCANE_CIRCLE))
                            circle->DespawnOrUnsummon();
                    }
                    break;
                default:
                    break;
            }

            return true;
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_FIRST_ECHO:
                    return _echoes[0];
                case DATA_SECOND_ECHO:
                    return _echoes[1];
                case DATA_TYRANDE_POOLS_OF_MOONLIGHT:
                    return _poolsOfMoonlightCleared;
                default:
                    return 0;
            }
        }

        void SetData(uint32 type, uint32 value) override
        {
            switch (type)
            {
                case DATA_TYRANDE_POOLS_OF_MOONLIGHT:
                    _poolsOfMoonlightCleared = _moonGuardFailed ? POOLS_CLEARED_MOON_GUARD_FAILED : POOLS_CLEARED;
                    SaveToDB();
                    break;
                case DATA_TYRANDE_ACHIEVEMENT_FAILED:
                    _moonGuardFailed = value != 0;
                    DoUpdateWorldState(WORLD_STATE_ID_MOON_GUARD_FAILED, value);
                    break;
                case DATA_COLLECTED_FRAGMENT_OF_JAINAS_STAFF:
                    if (GetBossState(DATA_ECHO_OF_JAINA) == DONE)
                        break;

                    ++_collectedStaffFragments;
                    DoUpdateWorldState(WORLD_STATE_ID_COLLECTED_STAVE_FRAGMENTS, _collectedStaffFragments);

                    if (_collectedStaffFragments < 16)
                    {
                        if (Creature* circle = GetCreature(DATA_ARCANE_CIRCLE))
                            circle->CastSpell(nullptr, SPELL_SUMMON_PHANTOM);
                    }
                    else
                        instance->SpawnGroupSpawn(SPAWN_GROUP_ID_ECHO_OF_JAINA);
                    break;
                default:
                    break;
            }
        }

        void Update(uint32 diff) override
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_RESPAWN_MUROZOND:
                        instance->SummonCreature(BOSS_MUROZOND, MurozondSpawnPositions[1]);
                        break;
                    default:
                        break;
                }
            }
        }

    private:
        EventMap _events;
        uint8 _killedInfiniteDragonkins;
        uint8 _collectedStaffFragments;
        uint32 _poolsOfMoonlightCleared;
        bool _moonGuardFailed = false;
        std::array<uint32, 4> _echoes;

        std::unordered_set<uint32> _executedMapEvents;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_end_time_InstanceMapScript(map);
    }
};
}

void AddSC_instance_end_time()
{
    using namespace EndTime;
    new instance_end_time();
}
