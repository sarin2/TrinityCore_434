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

/* ScriptData
SDName: Instance_Razorfen_Kraul
SD%Complete:
SDComment:
SDCategory: Razorfen Kraul
EndScriptData */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameTime.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "Player.h"
#include "razorfen_kraul.h"

namespace RazorfenKraul
{
#define WARD_KEEPERS_NR 2

// spawn ids of the two Death's Head Ward Keepers, used for instances that were saved without their number
static ObjectGuid::LowType constexpr WardKeeperSpawnIds[WARD_KEEPERS_NR] = { 87481, 87482 };

class instance_razorfen_kraul : public InstanceMapScript
{
public:
    instance_razorfen_kraul() : InstanceMapScript("instance_razorfen_kraul", 47) { }

    struct instance_razorfen_kraul_InstanceMapScript : public InstanceScript
    {
        instance_razorfen_kraul_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            WardKeeperDeath = 0;
        }

        ObjectGuid DoorWardGUID;
        int WardKeeperDeath;

        Player* GetPlayerInMap()
        {
            Map::PlayerList const& players = instance->GetPlayers();
            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            {
                if (Player* player = itr->GetSource())
                    return player;
            }
            TC_LOG_DEBUG("scripts", "Instance Razorfen Kraul: GetPlayerInMap, but PlayerList is empty!");
            return nullptr;
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case 21099:
                    DoorWardGUID = go->GetGUID();
                    if (WardKeeperDeath >= WARD_KEEPERS_NR)
                        OpenWard(go);
                    break;
                case 20920: go->SetFaction(FACTION_NONE); break; // big fat fugly hack
            }
        }

        void OpenWard(GameObject* go)
        {
            go->SetUInt32Value(GAMEOBJECT_FLAGS, 33);
            go->SetGoState(GO_STATE_ACTIVE);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << WardKeeperDeath;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            if (data >> WardKeeperDeath)
                return;

            WardKeeperDeath = 0;
            for (ObjectGuid::LowType spawnId : WardKeeperSpawnIds)
                if (instance->GetCreatureRespawnTime(spawnId) > GameTime::GetGameTime())
                    ++WardKeeperDeath;
        }

        void SetData(uint32 type, uint32 /*data*/) override
        {
            switch (type)
            {
                case EVENT_WARD_KEEPER:
                    if (WardKeeperDeath >= WARD_KEEPERS_NR)
                        break;
                    if (++WardKeeperDeath == WARD_KEEPERS_NR)
                        if (GameObject* go = instance->GetGameObject(DoorWardGUID))
                            OpenWard(go);
                    SaveToDB();
                    break;
            }
        }
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_razorfen_kraul_InstanceMapScript(map);
    }
};
}

void AddSC_instance_razorfen_kraul()
{
    using namespace RazorfenKraul;
    new instance_razorfen_kraul();
}
