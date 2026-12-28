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
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "../coilfang_slaves.h"
#include "steam_vault.h"
#include <sstream>
#include <unordered_set>

namespace SteamVault
{
class go_main_chambers_access_panel : public GameObjectScript
{
    public:
        go_main_chambers_access_panel() : GameObjectScript("go_main_chambers_access_panel") { }

        struct go_main_chambers_access_panelAI : public GameObjectAI
        {
            go_main_chambers_access_panelAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

            InstanceScript* instance;

            bool GossipHello(Player* /*player*/) override
            {
                instance->SetData(me->GetEntry() == GO_ACCESS_PANEL_HYDRO ? DATA_ACCESS_PANEL_HYDRO : DATA_ACCESS_PANEL_MEK, DONE);
                return true;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetSteamVaultAI<go_main_chambers_access_panelAI>(go);
        }
};

ObjectData const gameObjectData[] =
{
    { GO_ACCESS_PANEL_HYDRO, DATA_ACCESS_PANEL_HYDRO },
    { GO_ACCESS_PANEL_MEK,   DATA_ACCESS_PANEL_MEK   },
    { 0,                     0                       } // END
};

class instance_steam_vault : public InstanceMapScript
{
    public:
        instance_steam_vault() : InstanceMapScript(SteamVaultScriptName, 545) { }

        struct instance_steam_vault_InstanceMapScript : public InstanceScript
        {
            instance_steam_vault_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadObjectData(nullptr, gameObjectData);

                HydroPanelUsed       = false;
                MekPanelUsed         = false;
            }

            void OnCreatureCreate(Creature* creature) override
            {
                switch (creature->GetEntry())
                {
                    case NPC_HYDROMANCER_THESPIA:
                        ThespiaGUID = creature->GetGUID();
                        break;
                    case NPC_MEKGINEER_STEAMRIGGER:
                        MekgineerGUID = creature->GetGUID();
                        break;
                    case NPC_WARLORD_KALITHRESH:
                        KalithreshGUID = creature->GetGUID();
                        break;
                    case NPC_COILFANG_WATER_ELEMENTAL:
                        AddCompanion(DATA_HYDROMANCER_THESPIA, creature);
                        break;
                    case NPC_STEAMRIGGER_MECHANIC:
                        AddCompanion(DATA_MEKGINEER_STEAMRIGGER, creature);
                        break;
                    case NPC_NAGA_DISTILLER:
                        AddCompanion(DATA_WARLORD_KALITHRESH, creature);
                        break;
                    case NPC_DREGHOOD_SLAVE:
                        Slaves.AddSlave(creature);
                        break;
                    default:
                        break;
                }
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);

                if (creature->GetEntry() == NPC_DREGHOOD_SLAVE)
                    Slaves.RemoveSlave(creature);
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (unit->GetEntry() == NPC_COILFANG_SLAVEMASTER)
                    Slaves.Free(unit->ToCreature());
            }

            void SetGuidData(uint32 type, ObjectGuid guid) override
            {
                Creature* creature = instance->GetCreature(guid);
                if (!creature)
                    return;

                if (type == DATA_SLAVEMASTER_CALL)
                    Slaves.Call(creature);
                else if (type == DATA_SLAVEMASTER_EVADE)
                    Slaves.SendBack(creature);
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                switch (go->GetEntry())
                {
                    case GO_MAIN_CHAMBERS_DOOR:
                        MainChambersDoorGUID = go->GetGUID();
                        UpdateMainChambersDoor(go);
                        break;
                    case GO_ACCESS_PANEL_HYDRO:
                        UpdatePanel(go, DATA_HYDROMANCER_THESPIA, HydroPanelUsed);
                        break;
                    case GO_ACCESS_PANEL_MEK:
                        UpdatePanel(go, DATA_MEKGINEER_STEAMRIGGER, MekPanelUsed);
                        break;
                    default:
                        break;
                }

                InstanceScript::OnGameObjectCreate(go);
            }

            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_HYDROMANCER_THESPIA:
                        return ThespiaGUID;
                    case DATA_MEKGINEER_STEAMRIGGER:
                        return MekgineerGUID;
                    case DATA_WARLORD_KALITHRESH:
                        return KalithreshGUID;
                    default:
                        break;
                }
                return ObjectGuid::Empty;
            }

            void SetData(uint32 type, uint32 data) override
            {
                if (data != DONE)
                    return;

                switch (type)
                {
                    case DATA_ACCESS_PANEL_HYDRO:
                        if (GetBossState(DATA_HYDROMANCER_THESPIA) != DONE || HydroPanelUsed)
                            return;
                        HydroPanelUsed = true;
                        break;
                    case DATA_ACCESS_PANEL_MEK:
                        if (GetBossState(DATA_MEKGINEER_STEAMRIGGER) != DONE || MekPanelUsed)
                            return;
                        MekPanelUsed = true;
                        break;
                    default:
                        return;
                }

                UpdateObjects();
                SaveToDB();
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                if (state == DONE)
                    UpdateObjects();
                else if (state == NOT_STARTED)
                    for (ObjectGuid::LowType spawnId : Companions[type])
                        instance->Respawn(SPAWN_TYPE_CREATURE, spawnId);

                return true;
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << uint32(HydroPanelUsed) << ' ' << uint32(MekPanelUsed) << ' ';
            }

            // Instances saved without this part keep usable panels
            void ReadSaveDataMore(std::istringstream& data) override
            {
                uint32 hydro = 0, mek = 0;
                data >> hydro >> mek;
                HydroPanelUsed = hydro != 0;
                MekPanelUsed = mek != 0;
                UpdateObjects();
            }

        protected:
            // Those who stand with a boss come back for the next try
            void AddCompanion(uint32 bossId, Creature const* creature)
            {
                if (creature->GetSpawnId())
                    Companions[bossId].insert(creature->GetSpawnId());
            }

            void UpdateObjects()
            {
                if (GameObject* panel = GetGameObject(DATA_ACCESS_PANEL_HYDRO))
                    UpdatePanel(panel, DATA_HYDROMANCER_THESPIA, HydroPanelUsed);
                if (GameObject* panel = GetGameObject(DATA_ACCESS_PANEL_MEK))
                    UpdatePanel(panel, DATA_MEKGINEER_STEAMRIGGER, MekPanelUsed);
                if (GameObject* door = instance->GetGameObject(MainChambersDoorGUID))
                    UpdateMainChambersDoor(door);
            }

            void UpdatePanel(GameObject* panel, uint32 bossId, bool used)
            {
                if (GetBossState(bossId) == DONE && !used)
                    panel->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                else
                    panel->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);

                panel->SetGoState(used ? GO_STATE_ACTIVE : GO_STATE_READY);
            }

            void UpdateMainChambersDoor(GameObject* door)
            {
                bool const open = (HydroPanelUsed && MekPanelUsed) || GetBossState(DATA_WARLORD_KALITHRESH) == DONE;
                door->SetGoState(open ? GO_STATE_ACTIVE : GO_STATE_READY);
            }

            ObjectGuid ThespiaGUID;
            ObjectGuid MekgineerGUID;
            ObjectGuid KalithreshGUID;

            ObjectGuid MainChambersDoorGUID;
            bool HydroPanelUsed;
            bool MekPanelUsed;

            std::unordered_set<ObjectGuid::LowType> Companions[EncounterCount];
            CoilfangSlaves Slaves;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_steam_vault_InstanceMapScript(map);
        }
};
}

void AddSC_instance_steam_vault()
{
    using namespace SteamVault;
    new go_main_chambers_access_panel();
    new instance_steam_vault();
}
