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
#include "GameObject.h"
#include "GameTime.h"
#include "Group.h"
#include "InstanceScript.h"
#include "LFGMgr.h"
#include "Map.h"
#include "Player.h"
#include "../coilfang_slaves.h"
#include "the_slave_pens.h"

namespace TheSlavePens
{
class instance_the_slave_pens : public InstanceMapScript
{
public:
    instance_the_slave_pens() : InstanceMapScript(SPScriptName, 547) { }

    struct instance_the_slave_pens_InstanceMapScript : public InstanceScript
    {
        instance_the_slave_pens_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);

            SummonerDead = false;
            AhuneTrashRemoved = false;
        }

        // In the version of the dungeon finder nobody but the servants of Ahune is in his way.
        // Skar'this only exists there, he is far too strong for the groups of the normal dungeon
        void OnPlayerEnter(Player* player) override
        {
            if (AhuneTrashRemoved)
                return;

            Group const* group = player->GetGroup();
            if (group && group->isLFGGroup() && sLFGMgr->GetDungeon(group->GetGUID()) == LFG_DUNGEON_AHUNE)
            {
                AhuneTrashRemoved = true;
                instance->SpawnGroupDespawn(SPAWN_GROUP_AHUNE_TRASH, true);
                instance->SpawnGroupSpawn(SPAWN_GROUP_AHUNE_SUMMONER);
                if (GameObject* iceStone = instance->GetGameObject(IceStoneGUID))
                    UpdateIceStone(iceStone);
            }
        }

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case NPC_AHUNE:
                    AhuneGUID = creature->GetGUID();
                    break;
                case NPC_FROZEN_CORE:
                    FrozenCoreGUID = creature->GetGUID();
                    break;
                case NPC_AHUNE_LOC_BUNNY:
                    AhuneBunnyGUID = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BONFIRE_BUNNY_000:
                    BonfireBunnyGUIDs[0] = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BONFIRE_BUNNY_001:
                    BonfireBunnyGUIDs[1] = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BONFIRE_BUNNY_002:
                    BonfireBunnyGUIDs[2] = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BEAM_BUNNY_000:
                    BeamBunnyGUIDs[0] = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BEAM_BUNNY_001:
                    BeamBunnyGUIDs[1] = creature->GetGUID();
                    break;
                case NPC_SHAMAN_BEAM_BUNNY_002:
                    BeamBunnyGUIDs[2] = creature->GetGUID();
                    break;
                case NPC_LUMA_SKYMOTHER:
                    LumaGUID = creature->GetGUID();
                    break;
                case NPC_EARTHEN_RING_FLAMECALLER:
                    for (ObjectGuid& flameCallerGUID : FlameCallerGUIDs)
                    {
                        if (flameCallerGUID.IsEmpty() || !instance->GetCreature(flameCallerGUID))
                        {
                            flameCallerGUID = creature->GetGUID();
                            break;
                        }
                    }
                    break;
                case NPC_WASTEWALKER_SLAVE:
                case NPC_WASTEWALKER_WORKER:
                    Slaves.AddSlave(creature);
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);

            if (creature->GetEntry() == NPC_WASTEWALKER_SLAVE || creature->GetEntry() == NPC_WASTEWALKER_WORKER)
                Slaves.RemoveSlave(creature);
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            if (go->GetEntry() == GO_ICE_STONE)
            {
                IceStoneGUID = go->GetGUID();
                UpdateIceStone(go);
            }

            InstanceScript::OnGameObjectCreate(go);
        }

        void OnUnitDeath(Unit* unit) override
        {
            switch (unit->GetEntry())
            {
                case NPC_COILFANG_SLAVEHANDLER:
                    Slaves.Free(unit->ToCreature());
                    break;
                case NPC_SKARTHIS_THE_SUMMONER:
                    SummonerDead = true;
                    if (GameObject* iceStone = instance->GetGameObject(IceStoneGUID))
                        UpdateIceStone(iceStone);
                    break;
                default:
                    break;
            }
        }

        void SetGuidData(uint32 type, ObjectGuid guid) override
        {
            Creature* creature = instance->GetCreature(guid);
            if (!creature)
                return;

            if (type == DATA_SLAVEHANDLER_CALL)
                Slaves.Call(creature);
            else if (type == DATA_SLAVEHANDLER_EVADE)
                Slaves.SendBack(creature);
        }

        uint32 GetData(uint32 type) const override
        {
            return type == DATA_AHUNE_TRASH_REMOVED && AhuneTrashRemoved ? 1 : 0;
        }

        ObjectGuid GetGuidData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_AHUNE:
                    return AhuneGUID;
                case DATA_AHUNE_BUNNY:
                    return AhuneBunnyGUID;
                case DATA_FROZEN_CORE:
                    return FrozenCoreGUID;
                case DATA_FLAMECALLER_000:
                    return FlameCallerGUIDs[0];
                case DATA_FLAMECALLER_001:
                    return FlameCallerGUIDs[1];
                case DATA_FLAMECALLER_002:
                    return FlameCallerGUIDs[2];
                case DATA_BONFIRE_BUNNY_000:
                    return BonfireBunnyGUIDs[0];
                case DATA_BONFIRE_BUNNY_001:
                    return BonfireBunnyGUIDs[1];
                case DATA_BONFIRE_BUNNY_002:
                    return BonfireBunnyGUIDs[2];
                case DATA_BEAM_BUNNY_000:
                    return BeamBunnyGUIDs[0];
                case DATA_BEAM_BUNNY_001:
                    return BeamBunnyGUIDs[1];
                case DATA_BEAM_BUNNY_002:
                    return BeamBunnyGUIDs[2];
                case DATA_LUMA_SKYMOTHER:
                    return LumaGUID;
                default:
                    break;
            }
            return ObjectGuid::Empty;
        }

    protected:
        // Skar'this has to die first (if he is there), and there is nobody left to call once Ahune was defeated
        void UpdateIceStone(GameObject* iceStone)
        {
            if (GetBossState(DATA_AHUNE) == DONE)
            {
                iceStone->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                iceStone->DespawnOrUnsummon(1s, 7 * 24h);
            }
            else if (!AhuneTrashRemoved || SummonerDead || instance->GetCreatureRespawnTime(SPAWN_SKARTHIS_THE_SUMMONER) > GameTime::GetGameTime())
                iceStone->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
            else
                iceStone->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
        }

        ObjectGuid AhuneGUID;
        ObjectGuid AhuneBunnyGUID;
        ObjectGuid FrozenCoreGUID;
        ObjectGuid LumaGUID;
        ObjectGuid FlameCallerGUIDs[3];
        ObjectGuid BonfireBunnyGUIDs[3];
        ObjectGuid BeamBunnyGUIDs[3];
        ObjectGuid IceStoneGUID;
        bool SummonerDead;
        bool AhuneTrashRemoved;
        CoilfangSlaves Slaves;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_the_slave_pens_InstanceMapScript(map);
    }
};
}
void AddSC_instance_the_slave_pens()
{
    using namespace TheSlavePens;
    new instance_the_slave_pens();
}
