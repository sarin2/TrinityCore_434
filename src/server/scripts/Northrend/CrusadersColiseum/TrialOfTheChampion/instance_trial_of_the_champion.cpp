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
#include "Creature.h"
#include "CreatureAI.h"
#include "CreatureData.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "trial_of_the_champion.h"
#include "Vehicle.h"
#include <sstream>

namespace TrialOfTheChampion
{
ObjectData const creatureData[] =
{
    { NPC_JAEREN,       DATA_ANNOUNCER      },
    { NPC_ARELAS,       DATA_ANNOUNCER      },
    { NPC_TIRION,       DATA_TIRION         },
    { NPC_VARIAN,       DATA_VARIAN         },
    { NPC_GARROSH,      DATA_GARROSH        },
    { NPC_THRALL,       DATA_THRALL         },
    { NPC_BLACK_KNIGHT, DATA_BLACK_KNIGHT   },
    { 0,                0                   } // END
};

ObjectData const gameobjectData[] =
{
    { GO_MAIN_GATE,     DATA_MAIN_GATE      },
    { 0,                0                   } // END
};

uint32 constexpr WIPE_CHECK_INTERVAL = 3 * IN_MILLISECONDS;

class instance_trial_of_the_champion : public InstanceMapScript
{
public:
    instance_trial_of_the_champion() : InstanceMapScript(ToCScriptName, 650) { }

    struct instance_trial_of_the_champion_InstanceMapScript : public InstanceScript
    {
        instance_trial_of_the_champion_InstanceMapScript(InstanceMap* map) : InstanceScript(map),
            _teamInInstance(0), _argentChampion(RAND(NPC_EADRIC, NPC_PALETRESS)), _suppressedMemory(0), _wipeCheckTimer(WIPE_CHECK_INTERVAL)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadObjectData(creatureData, gameobjectData);
        }

        void OnPlayerEnter(Player* player) override
        {
            if (!_teamInInstance)
                _teamInInstance = player->GetTeam();
        }

        uint32 GetCreatureEntry(ObjectGuid::LowType /*guidLow*/, CreatureData const* data) override
        {
            if (!_teamInInstance)
            {
                Map::PlayerList const& players = instance->GetPlayers();
                if (!players.isEmpty())
                    if (Player* player = players.begin()->GetSource())
                        _teamInInstance = player->GetTeam();
            }

            switch (data->id)
            {
                case NPC_JAEREN:
                case NPC_ARELAS:
                    return _teamInInstance == ALLIANCE ? NPC_ARELAS : NPC_JAEREN;
                case NPC_ARGENT_WARHORSE:
                case NPC_ARGENT_BATTLEWORG:
                    return _teamInInstance == ALLIANCE ? NPC_ARGENT_WARHORSE : NPC_ARGENT_BATTLEWORG;
                default:
                    return data->id;
            }
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_ARGENT_WARHORSE:
                case NPC_ARGENT_BATTLEWORG:
                    _mountGUIDs.insert(creature->GetGUID());
                    if (GetBossState(DATA_GRAND_CHAMPIONS) == DONE)
                        creature->SetVisible(false);
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _mountGUIDs.erase(creature->GetGUID());
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            switch (go->GetEntry())
            {
                case GO_CHAMPIONS_CACHE:
                case GO_CHAMPIONS_CACHE_H:
                    _championsCacheGUID = go->GetGUID();
                    break;
                case GO_EADRICS_CACHE:
                case GO_EADRICS_CACHE_H:
                    _eadricsCacheGUID = go->GetGUID();
                    break;
                case GO_CONFESSORS_CACHE:
                case GO_CONFESSORS_CACHE_H:
                    _confessorsCacheGUID = go->GetGUID();
                    break;
                default:
                    break;
            }
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (state == DONE)
            {
                switch (type)
                {
                    case DATA_GRAND_CHAMPIONS:
                        SpawnCache(_championsCacheGUID);
                        UpdateEncounterStateForSpellCast(SPELL_CREDIT_GRAND_CHAMPIONS, GetCreature(DATA_ANNOUNCER));
                        // The five criteria of a faction share the spell, any three champions complete all of them
                        DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_GRAND_CHAMPIONS, 0, GetCreature(DATA_ANNOUNCER));
                        break;
                    case DATA_ARGENT_CHALLENGE:
                        SpawnCache(_argentChampion == NPC_EADRIC ? _eadricsCacheGUID : _confessorsCacheGUID);
                        UpdateEncounterStateForSpellCast(SPELL_CREDIT_ARGENT_CHALLENGE, GetCreature(DATA_ANNOUNCER));
                        if (_argentChampion == NPC_EADRIC)
                            DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_EADRIC, 0, GetCreature(DATA_ANNOUNCER));
                        else
                        {
                            DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_ARGENT_CHALLENGE, 0, GetCreature(DATA_ANNOUNCER));
                            if (_suppressedMemory)
                                DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_CREDIT_CONFESSOR, 0, GetCreature(DATA_ANNOUNCER));
                        }
                        break;
                    default:
                        break;
                }
            }

            return true;
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case DATA_ARENA_MOUNTS:
                    SetArenaMountsAvailable(data != 0);
                    break;
                case DATA_SUPPRESSED_MEMORY:
                    _suppressedMemory = data;
                    break;
                default:
                    break;
            }
        }

        bool CheckAchievementCriteriaMeet(uint32 criteriaId, Player const* /*source*/, Unit const* /*target*/, uint32 /*miscValue1*/) override
        {
            if (criteriaId == CRITERIA_IVE_HAD_WORSE)
            {
                Creature* blackKnight = GetCreature(DATA_BLACK_KNIGHT);
                return blackKnight && blackKnight->IsAIEnabled() && !blackKnight->AI()->GetData(DATA_GHOUL_EXPLOSION_HIT);
            }

            for (ConfessorCriteriaInfo const& criteria : ConfessorCriteria)
                if (criteria.CriteriaId == criteriaId)
                    return criteria.MemoryEntry == _suppressedMemory;

            return false;
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_TEAM_IN_INSTANCE:
                    return _teamInInstance;
                case DATA_ARGENT_CHAMPION:
                    return _argentChampion;
                default:
                    return 0;
            }
        }

        void Update(uint32 diff) override
        {
            // The Black Knight stays in the arena after a wipe, the other challenges start over
            if (GetBossState(DATA_GRAND_CHAMPIONS) != IN_PROGRESS && GetBossState(DATA_ARGENT_CHALLENGE) != IN_PROGRESS)
                return;

            if (_wipeCheckTimer > diff)
            {
                _wipeCheckTimer -= diff;
                return;
            }

            _wipeCheckTimer = WIPE_CHECK_INTERVAL;

            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsAlive())
                        return;

            if (Creature* announcer = GetCreature(DATA_ANNOUNCER))
                announcer->AI()->DoAction(ACTION_RESET_EVENT);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << _argentChampion;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            uint32 argentChampion = 0;
            data >> argentChampion;
            if (argentChampion == NPC_EADRIC || argentChampion == NPC_PALETRESS)
                _argentChampion = argentChampion;
        }

    private:
        void SpawnCache(ObjectGuid guid)
        {
            DoRespawnGameObject(guid, DAY);
            if (GameObject* cache = instance->GetGameObject(guid))
                cache->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
        }

        void SetArenaMountsAvailable(bool available)
        {
            // Respawning a mount changes the container
            GuidSet const mounts = _mountGUIDs;
            for (ObjectGuid const& guid : mounts)
            {
                Creature* mount = instance->GetCreature(guid);
                if (!mount)
                    continue;

                if (Vehicle* vehicle = mount->GetVehicleKit())
                    vehicle->RemoveAllPassengers();

                mount->SetVisible(available);
                if (!available)
                    continue;

                if (mount->IsAlive())
                {
                    mount->SetFullHealth();
                    mount->NearTeleportTo(mount->GetHomePosition());
                }
                else
                    mount->Respawn(true);
            }
        }

        uint32 _teamInInstance;
        uint32 _argentChampion;
        uint32 _suppressedMemory;
        uint32 _wipeCheckTimer;
        GuidSet _mountGUIDs;
        ObjectGuid _championsCacheGUID;
        ObjectGuid _eadricsCacheGUID;
        ObjectGuid _confessorsCacheGUID;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_trial_of_the_champion_InstanceMapScript(map);
    }
};
}

void AddSC_instance_trial_of_the_champion()
{
    using namespace TrialOfTheChampion;
    new instance_trial_of_the_champion();
}
