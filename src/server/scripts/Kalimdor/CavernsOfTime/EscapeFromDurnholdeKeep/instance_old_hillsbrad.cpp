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
#include "EventMap.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "old_hillsbrad.h"
#include "Player.h"
#include "TemporarySummon.h"
#include <bitset>
#include <map>
#include <tuple>

namespace EscapeFromDurnholdeKeep
{
ObjectData const creatureData[] =
{
    { NPC_LIEUTENANT_DRAKE, DATA_LIEUTENANT_DRAKE   },
    { NPC_CAPTAIN_SKARLOC,  DATA_CAPTAIN_SKARLOC    },
    { NPC_EPOCH_HUNTER,     DATA_EPOCH_HUNTER       },
    { NPC_THRALL,           DATA_THRALL             },
    { NPC_TARETHA,          DATA_TARETHA            },
    { 0,                    0                       } // END
};

enum OldHillsbradMisc
{
    GO_BARREL                       = 182589,
    GO_ROARING_FLAME                = 182592,

    NPC_INFINITE_SLAYER             = 18170,
    NPC_INFINITE_DEFILER            = 18171,
    NPC_INFINITE_SABOTEUR           = 18172,

    LODGE_QUEST_TRIGGER             = 20155,

    EVENT_LODGES_BURNED             = 1,
    EVENT_SUMMON_LIEUTENANT_DRAKE
};

constexpr size_t LodgeCount = 5;

// The middle of the internment lodges
Position const LodgePositions[LodgeCount] =
{
    { 2066.0f, 112.0f, 54.6f },
    { 2075.0f,  71.0f, 53.8f },
    { 2105.0f,  50.0f, 53.6f },
    { 2165.0f, 250.0f, 53.9f },
    { 2211.0f, 255.0f, 54.1f }
};

Position const LieutenantDrakeSummonPosition = { 2128.43f, 71.01f, 64.42f, 1.74f };
Position const ThrallSpawnPosition = { 2231.89f, 119.956f, 82.2979f };

class instance_old_hillsbrad : public InstanceMapScript
{
public:
    instance_old_hillsbrad() : InstanceMapScript(OHScriptName, 560) { }

    struct instance_old_hillsbrad_InstanceMapScript : public InstanceScript
    {
        instance_old_hillsbrad_InstanceMapScript(InstanceMap* map) : InstanceScript(map), _thrallStation(THRALL_STATION_CELL)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadObjectData(creatureData, nullptr);
        }

        void OnPlayerEnter(Player* /*player*/) override
        {
            // Thrall moves from his spawn point to his last station, the way there may not lead through the grid of his cell
            if (_thrallStation != THRALL_STATION_CELL)
                instance->LoadGrid(ThrallSpawnPosition.GetPositionX(), ThrallSpawnPosition.GetPositionY());
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            if (!creature->IsSummon())
                return;

            // The attackers of Thrall come again at every new try, but altogether they pay only as much as in a single one
            AttackerPlace const place(creature->GetEntry(), int32(creature->GetPositionX()), int32(creature->GetPositionY()));
            _attackers[creature->GetGUID()] = place;

            auto itr = _paidAttackers.find(place);
            if (itr != _paidAttackers.end() && itr->second >= GetAttackerCount(creature->GetEntry()))
            {
                creature->SetLootMode(0);
                creature->SetDisableReputationGain(true);
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _attackers.erase(creature->GetGUID());
        }

        void OnUnitDeath(Unit* unit) override
        {
            Creature* creature = unit->ToCreature();
            if (!creature || !creature->hasLootRecipient())
                return;

            auto itr = _attackers.find(creature->GetGUID());
            if (itr != _attackers.end())
                ++_paidAttackers[itr->second];
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            switch (go->GetEntry())
            {
                case GO_BARREL:
                case GO_ROARING_FLAME:
                {
                    size_t const lodge = GetLodge(go);
                    _lodgeObjects[lodge].insert(go->GetGUID());
                    if (_burnedLodges.test(lodge))
                        SetOnFire(go);
                    break;
                }
                default:
                    break;
            }
        }

        void OnGameObjectRemove(GameObject* go) override
        {
            InstanceScript::OnGameObjectRemove(go);

            if (go->GetEntry() == GO_BARREL || go->GetEntry() == GO_ROARING_FLAME)
                _lodgeObjects[GetLodge(go)].erase(go->GetGUID());
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (type == DATA_CAPTAIN_SKARLOC && state == DONE)
                SetData(DATA_THRALL_STATION, THRALL_STATION_BARN);

            return true;
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case DATA_THRALL_STATION:
                    if (data > _thrallStation)
                    {
                        _thrallStation = data;
                        SaveToDB();
                    }
                    break;
                case DATA_THRALL_EVENT:
                    if (data == FAIL)
                        for (uint32 bossId : { DATA_CAPTAIN_SKARLOC, DATA_EPOCH_HUNTER })
                            if (GetBossState(bossId) == IN_PROGRESS)
                                SetBossState(bossId, FAIL);
                    break;
                default:
                    break;
            }
        }

        void SetGuidData(uint32 type, ObjectGuid data) override
        {
            if (type != DATA_BURNED_LODGES)
                return;

            GameObject* barrel = instance->GetGameObject(data);
            if (!barrel)
                return;

            size_t const lodge = GetLodge(barrel);
            if (_burnedLodges.test(lodge))
                return;

            _burnedLodges.set(lodge);
            for (ObjectGuid const& guid : _lodgeObjects[lodge])
                if (GameObject* go = instance->GetGameObject(guid))
                    SetOnFire(go);

            DoUpdateWorldState(WORLD_STATE_OH, uint32(_burnedLodges.count()));
            SaveToDB();

            if (_burnedLodges.all())
                _events.ScheduleEvent(EVENT_LODGES_BURNED, 17s + 200ms);
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_BURNED_LODGES:
                    return uint32(_burnedLodges.count());
                case DATA_THRALL_STATION:
                    return _thrallStation;
                default:
                    break;
            }
            return 0;
        }

        void Update(uint32 diff) override
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_LODGES_BURNED:
                        for (MapReference const& ref : instance->GetPlayers())
                            if (Player* player = ref.GetSource())
                                player->KilledMonsterCredit(LODGE_QUEST_TRIGGER);
                        [[fallthrough]];
                    case EVENT_SUMMON_LIEUTENANT_DRAKE:
                        instance->SummonCreature(NPC_LIEUTENANT_DRAKE, LieutenantDrakeSummonPosition);
                        break;
                    default:
                        break;
                }
            }
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << _burnedLodges.to_ulong() << ' ' << _thrallStation;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // Older saves contain nothing but the header
            if (data.fail())
                for (uint32 bossId = 0; bossId < EncounterCount; ++bossId)
                    SetBossState(bossId, NOT_STARTED);

            uint32 burnedLodges = 0;
            uint32 thrallStation = THRALL_STATION_CELL;
            data >> burnedLodges >> thrallStation;

            _burnedLodges = std::bitset<LodgeCount>(burnedLodges);
            _thrallStation = std::min<uint32>(thrallStation, THRALL_STATION_INN);

            DoUpdateWorldState(WORLD_STATE_OH, uint32(_burnedLodges.count()));

            if (_burnedLodges.all() && GetBossState(DATA_LIEUTENANT_DRAKE) != DONE)
                _events.ScheduleEvent(EVENT_SUMMON_LIEUTENANT_DRAKE, 1s);
        }

    private:
        // Entry and place of appearance
        using AttackerPlace = std::tuple<uint32, int32, int32>;

        // How often an attacker appears at the same place on the way of Thrall
        static uint32 GetAttackerCount(uint32 entry)
        {
            switch (entry)
            {
                case NPC_INFINITE_SLAYER:
                case NPC_INFINITE_DEFILER:
                case NPC_INFINITE_SABOTEUR:
                    return 3;
                default:
                    return 1;
            }
        }

        static size_t GetLodge(GameObject const* go)
        {
            return std::distance(std::begin(LodgePositions), std::min_element(std::begin(LodgePositions), std::end(LodgePositions), [go](Position const& left, Position const& right)
            {
                return go->GetExactDist2dSq(left) < go->GetExactDist2dSq(right);
            }));
        }

        // The flames are not spawned by default and burn until the instance is reset
        static void SetOnFire(GameObject* go)
        {
            if (go->GetEntry() == GO_BARREL)
                go->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
            else
                go->SetRespawnTime(7 * DAY);
        }

        EventMap _events;
        std::bitset<LodgeCount> _burnedLodges;
        GuidSet _lodgeObjects[LodgeCount];
        uint32 _thrallStation;
        std::map<ObjectGuid, AttackerPlace> _attackers;
        std::map<AttackerPlace, uint32> _paidAttackers;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_old_hillsbrad_InstanceMapScript(map);
    }
};
}

void AddSC_instance_old_hillsbrad()
{
    using namespace EscapeFromDurnholdeKeep;
    new instance_old_hillsbrad();
}
