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
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "hour_of_twilight.h"

#include <algorithm>
#include <array>
#include <sstream>

namespace HourOfTwilight
{
ObjectData const creatureData[] =
{
    { NPC_ARCURION,                 DATA_ARCURION               },
    { NPC_ASIRA_DAWNSLAYER,         DATA_ASIRA_DAWNSLAYER       },
    { NPC_ARCHBISHOP_BENEDICTUS,    DATA_ARCHBISHOP_BENEDICTUS  },
    { NPC_THRALL_ENTRANCE,          DATA_THRALL_ENTRANCE        },
    { NPC_THRALL_ARCURION,          DATA_THRALL_ARCURION        },
    { NPC_THRALL_CANYON,            DATA_THRALL_CANYON          },
    { NPC_THRALL_WYRMREST,          DATA_THRALL_WYRMREST        },
    { NPC_THRALL_BENEDICTUS,        DATA_THRALL_BENEDICTUS      },
    { 0,                            0                           } // END
};

ObjectData const gameobjectData[] =
{
    { 0, 0 } // END
};

DoorData const doorData[] =
{
    { GO_ICE_WALL_ENTRANCE, DATA_ARCURION,  DOOR_TYPE_ROOM      },
    { GO_ICE_WALL_EXIT,     DATA_ARCURION,  DOOR_TYPE_PASSAGE   },
    { 0,                    0,              DOOR_TYPE_ROOM      } // END
};

// The ground between the canyon and the ledge is too steep, neither players nor creatures are able to walk there
Position const LedgePosition = { 4234.0f, 538.0f, 12.5f };

std::array<Position, 5> const LedgeAmbushLandingPositions =
{{
    { 4252.0f, 546.0f, -6.4f, 5.9f },
    { 4255.0f, 552.0f, -6.2f, 5.7f },
    { 4260.0f, 556.0f, -6.0f, 5.2f },
    { 4266.0f, 556.0f, -6.1f, 4.7f },
    { 4272.0f, 552.0f, -6.5f, 4.2f }
}};

// The groups at the edges of the canyon, they run in as soon as Thrall comes close
std::array<Position, 3> const CanyonAmbushPositions =
{{
    { 4292.0f, 389.0f, -8.0f },
    { 4286.5f, 468.0f, -6.5f },
    { 4350.5f, 604.0f, 21.0f }
}};

class instance_hour_of_twilight : public InstanceMapScript
{
public:
    instance_hour_of_twilight() : InstanceMapScript(HOTScriptName, 940) { }

    struct instance_hour_of_twilight_InstanceMapScript : public InstanceScript
    {
        instance_hour_of_twilight_InstanceMapScript(InstanceMap* map) : InstanceScript(map), _canyonAmbushCalled(), _stage(STAGE_ENTRANCE)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameobjectData);
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            uint32 stage = STAGE_ENTRANCE;
            data >> stage;

            // Never fall behind the defeated bosses
            if (GetBossState(DATA_ASIRA_DAWNSLAYER) == DONE)
                stage = std::max<uint32>(stage, STAGE_WYRMREST);
            else if (GetBossState(DATA_ARCURION) == DONE)
                stage = std::max<uint32>(stage, STAGE_CANYON);

            _stage = std::min<uint32>(stage, STAGE_BENEDICTUS);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << _stage;
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_TWILIGHT_SPARK:
                    if (GetBossState(DATA_ARCHBISHOP_BENEDICTUS) == DONE)
                        creature->DespawnOrUnsummon(1ms, 7 * 24h);
                    break;
                case NPC_TWILIGHT_RANGER:
                case NPC_TWILIGHT_SHADOW_WALKER:
                case NPC_TWILIGHT_THUG:
                case NPC_TWILIGHT_BRUISER:
                    // They wait for Thrall, before that nobody can reach them
                    if (creature->GetExactDist(LedgePosition) < 15.0f)
                    {
                        creature->SetImmuneToAll(true);
                        _ledgeAmbushers.push_back(creature->GetGUID());
                    }
                    else if (_stage <= STAGE_CANYON)
                    {
                        for (std::size_t i = 0; i < CanyonAmbushPositions.size(); ++i)
                        {
                            if (_canyonAmbushCalled[i] || creature->GetHomePosition().GetExactDist(CanyonAmbushPositions[i]) > 15.0f)
                                continue;

                            creature->SetVisible(false);
                            creature->SetImmuneToAll(true);
                            _canyonAmbushers[i].push_back(creature->GetGUID());
                        }
                    }
                    break;
                default:
                    break;
            }
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_STAGE:
                    return _stage;
                case DATA_LEDGE_AMBUSH:
                    return uint32(std::count_if(_ledgeAmbushers.begin(), _ledgeAmbushers.end(), [this](ObjectGuid const& guid)
                    {
                        Creature* ambusher = instance->GetCreature(guid);
                        return ambusher && ambusher->IsAlive();
                    }));
                default:
                    return 0;
            }
        }

        void SetData(uint32 type, uint32 value) override
        {
            if (type == DATA_LEDGE_AMBUSH)
            {
                StartLedgeAmbush();
                return;
            }

            if (type == DATA_CANYON_AMBUSH)
            {
                if (value < _canyonAmbushers.size())
                    StartCanyonAmbush(value);
                return;
            }

            // Players are able to skip nothing, but a stage can be reached more than once
            if (type != DATA_STAGE || value <= _stage)
                return;

            _stage = value;
            SaveToDB();

            for (uint32 thrallData : { DATA_THRALL_ENTRANCE, DATA_THRALL_ARCURION, DATA_THRALL_CANYON, DATA_THRALL_WYRMREST, DATA_THRALL_BENEDICTUS })
                if (Creature* thrall = GetCreature(thrallData))
                    if (thrall->IsAIEnabled())
                        thrall->AI()->DoAction(ACTION_STAGE_CHANGED);
        }

    private:
        void StartLedgeAmbush()
        {
            std::size_t index = 0;
            for (ObjectGuid const& guid : _ledgeAmbushers)
            {
                Creature* ambusher = instance->GetCreature(guid);
                if (!ambusher || !ambusher->IsAlive() || !ambusher->IsImmuneToPC())
                    continue;

                Position const& destination = LedgeAmbushLandingPositions[index++ % LedgeAmbushLandingPositions.size()];
                ambusher->SetImmuneToAll(false);
                ambusher->SetHomePosition(destination);
                ambusher->GetMotionMaster()->Clear();
                ambusher->GetMotionMaster()->MoveJump(destination, 20.0f, 14.0f);
            }
        }

        void StartCanyonAmbush(uint32 index)
        {
            _canyonAmbushCalled[index] = true;
            for (ObjectGuid const& guid : _canyonAmbushers[index])
            {
                Creature* ambusher = instance->GetCreature(guid);
                if (!ambusher || !ambusher->IsAlive() || !ambusher->IsImmuneToPC())
                    continue;

                ambusher->SetVisible(true);
                ambusher->SetImmuneToAll(false);
                if (Player* player = ambusher->SelectNearestPlayer(100.0f))
                    ambusher->EngageWithTarget(player);
            }
        }

        GuidVector _ledgeAmbushers;
        std::array<GuidVector, 3> _canyonAmbushers;
        std::array<bool, 3> _canyonAmbushCalled;
        uint32 _stage;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_hour_of_twilight_InstanceMapScript(map);
    }
};
}

void AddSC_instance_hour_of_twilight()
{
    using namespace HourOfTwilight;
    new instance_hour_of_twilight();
}
