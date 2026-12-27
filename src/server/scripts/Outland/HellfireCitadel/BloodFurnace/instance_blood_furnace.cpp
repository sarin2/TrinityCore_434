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
#include "blood_furnace.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include <cmath>
#include <set>

namespace BloodFurnace
{
DoorData const doorData[] =
{
    { GO_PRISON_DOOR_01, DATA_KELIDAN_THE_BREAKER, DOOR_TYPE_PASSAGE },
    { GO_PRISON_DOOR_02, DATA_THE_MAKER,           DOOR_TYPE_ROOM },
    { GO_PRISON_DOOR_03, DATA_THE_MAKER,           DOOR_TYPE_PASSAGE },
    { GO_PRISON_DOOR_04, DATA_BROGGOK,             DOOR_TYPE_PASSAGE },
    { GO_PRISON_DOOR_05, DATA_BROGGOK,             DOOR_TYPE_ROOM },
    { GO_SUMMON_DOOR,    DATA_KELIDAN_THE_BREAKER, DOOR_TYPE_PASSAGE },
    { 0,                 0,                        DOOR_TYPE_ROOM } // END
};

// The cells of Broggok's room in the order in which they are opened
uint8 const BroggokCellCount = 4;
uint8 const BroggokCells[BroggokCellCount] = { DATA_PRISON_CELL8, DATA_PRISON_CELL6, DATA_PRISON_CELL7, DATA_PRISON_CELL5 };
// The places in front of the bars
Position const BroggokCellFronts[BroggokCellCount] =
{
    { 489.0f, 84.4f,  9.7f, 3.14159f },
    { 423.0f, 83.6f,  9.7f, 0.0f     },
    { 489.0f, 115.2f, 9.7f, 3.14159f },
    { 423.0f, 114.7f, 9.7f, 0.0f     }
};

class instance_blood_furnace : public InstanceMapScript
{
    public:
        instance_blood_furnace() : InstanceMapScript(BFScriptName, 542) { }

        struct instance_blood_furnace_InstanceMapScript : public InstanceScript
        {
            instance_blood_furnace_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);
                OpenCell = 0;
                CellCheckTimer = 1000;
            }

            void OnCreatureCreate(Creature* creature) override
            {
                switch (creature->GetEntry())
                {
                    case NPC_THE_MAKER:
                        TheMakerGUID = creature->GetGUID();
                        break;
                    case NPC_BROGGOK:
                        BroggokGUID = creature->GetGUID();
                        break;
                    case NPC_KELIDAN_THE_BREAKER:
                        KelidanTheBreakerGUID = creature->GetGUID();
                        break;
                    case NPC_PRISONER:
                    case NPC_FEL_ORC_NEOPHYTE:
                        StorePrisoner(creature);
                        break;
                    default:
                        break;
                }
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);

                for (GuidSet& prisoners : Prisoners)
                    prisoners.erase(creature->GetGUID());
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (unit->GetTypeId() == TYPEID_UNIT && (unit->GetEntry() == NPC_PRISONER || unit->GetEntry() == NPC_FEL_ORC_NEOPHYTE))
                    PrisonerDied(unit->GetGUID());
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                InstanceScript::OnGameObjectCreate(go);

                switch (go->GetEntry())
                {
                    case GO_PRISON_DOOR_04:
                        PrisonDoor4GUID = go->GetGUID();
                        break;
                    case GO_BROGGOK_LEVER:
                        BroggokLeverGUID = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_1:
                        PrisonCellGUIDs[DATA_PRISON_CELL1 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_2:
                        PrisonCellGUIDs[DATA_PRISON_CELL2 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_3:
                        PrisonCellGUIDs[DATA_PRISON_CELL3 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_4:
                        PrisonCellGUIDs[DATA_PRISON_CELL4 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_5:
                        PrisonCellGUIDs[DATA_PRISON_CELL5 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_6:
                        PrisonCellGUIDs[DATA_PRISON_CELL6 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_7:
                        PrisonCellGUIDs[DATA_PRISON_CELL7 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    case GO_PRISON_CELL_DOOR_8:
                        PrisonCellGUIDs[DATA_PRISON_CELL8 - DATA_PRISON_CELL1] = go->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_THE_MAKER:
                        return TheMakerGUID;
                    case DATA_BROGGOK:
                        return BroggokGUID;
                    case DATA_KELIDAN_THE_BREAKER:
                        return KelidanTheBreakerGUID;
                    case DATA_BROGGOK_LEVER:
                        return BroggokLeverGUID;
                }

                return ObjectGuid::Empty;
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_BROGGOK:
                        switch (state)
                        {
                            case IN_PROGRESS:
                                ActivateCell(0);
                                break;
                            case NOT_STARTED:
                                ResetPrisons();
                                if (GameObject* lever = instance->GetGameObject(BroggokLeverGUID))
                                    lever->Respawn();
                                break;
                            default:
                                break;
                        }
                        break;
                    default:
                        break;
                }

                return true;
            }

            void ResetPrisons()
            {
                OpenCell = 0;
                for (uint8 cell = 0; cell < BroggokCellCount; ++cell)
                {
                    HandleGameObject(PrisonCellGUIDs[BroggokCells[cell] - DATA_PRISON_CELL1], false);

                    for (ObjectGuid const& guid : Prisoners[cell])
                        if (Creature* prisoner = instance->GetCreature(guid))
                            if (prisoner->IsAlive())
                                LockPrisoner(prisoner);

                    // The dead ones return as new creatures and are stored again
                    for (ObjectGuid::LowType spawnId : PrisonerSpawns[cell])
                        instance->Respawn(SPAWN_TYPE_CREATURE, spawnId);
                }
            }

            void LockPrisoner(Creature* prisoner)
            {
                prisoner->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                prisoner->SetImmuneToAll(true);
            }

            void ReleasePrisoner(Creature* prisoner)
            {
                prisoner->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                prisoner->SetImmuneToAll(false);
                if (prisoner->IsAIEnabled())
                    prisoner->AI()->DoZoneInCombat();
            }

            void StorePrisoner(Creature* creature)
            {
                float posX = creature->GetPositionX();
                float posY = creature->GetPositionY();
                uint8 door = 0;

                if (posX >= 405.0f && posX <= 423.0f)
                {
                    if (posY >= 106.0f && posY <= 123.0f)
                        door = DATA_PRISON_CELL5;
                    else if (posY >= 76.0f && posY <= 91.0f)
                        door = DATA_PRISON_CELL6;
                }
                else if (posX >= 490.0f && posX <= 506.0f)
                {
                    if (posY >= 106.0f && posY <= 123.0f)
                        door = DATA_PRISON_CELL7;
                    else if (posY >= 76.0f && posY <= 91.0f)
                        door = DATA_PRISON_CELL8;
                }

                for (uint8 cell = 0; cell < BroggokCellCount; ++cell)
                {
                    if (BroggokCells[cell] != door)
                        continue;

                    Prisoners[cell].insert(creature->GetGUID());
                    PrisonerSpawns[cell].insert(creature->GetSpawnId());

                    // He may return while the next try has already begun
                    if (cell == OpenCell && GetBossState(DATA_BROGGOK) == IN_PROGRESS)
                        ReleasePrisoner(creature);
                    else
                        LockPrisoner(creature);
                }
            }

            void PrisonerDied(ObjectGuid guid)
            {
                if (GetBossState(DATA_BROGGOK) != IN_PROGRESS || OpenCell >= BroggokCellCount || Prisoners[OpenCell].find(guid) == Prisoners[OpenCell].end())
                    return;

                if (!HasLivingPrisoner(OpenCell))
                    ActivateCell(OpenCell + 1);
            }

            // Nobody stays behind the bars when the cells are closed after a wipe
            void FreePlayers()
            {
                if (GetBossState(DATA_BROGGOK) == DONE)
                    return;

                for (MapReference const& ref : instance->GetPlayers())
                {
                    Player* player = ref.GetSource();
                    if (!player || !player->IsAlive() || player->IsGameMaster())
                        continue;

                    for (uint8 cell = GetBossState(DATA_BROGGOK) == IN_PROGRESS ? OpenCell + 1 : 0; cell < BroggokCellCount; ++cell)
                    {
                        Position const& front = BroggokCellFronts[cell];
                        float const depth = std::fabs(player->GetPositionX() - front.GetPositionX());
                        if (depth > 8.0f && depth < 20.0f && std::fabs(player->GetPositionY() - front.GetPositionY()) < 9.0f && std::fabs(player->GetPositionZ() - front.GetPositionZ()) < 10.0f
                            && (player->GetPositionX() < front.GetPositionX()) == (front.GetOrientation() == 0.0f))
                            player->NearTeleportTo(front);
                    }
                }
            }

            void Update(uint32 diff) override
            {
                if (CellCheckTimer <= diff)
                {
                    CellCheckTimer = 1000;
                    FreePlayers();
                }
                else
                    CellCheckTimer -= diff;
            }

            bool HasLivingPrisoner(uint8 cell) const
            {
                for (ObjectGuid const& guid : Prisoners[cell])
                    if (Creature* prisoner = instance->GetCreature(guid))
                        if (prisoner->IsAlive())
                            return true;

                return false;
            }

            void ActivateCell(uint8 cell)
            {
                // The dead prisoners of an interrupted try are missing after a restart
                while (cell < BroggokCellCount && !HasLivingPrisoner(cell))
                    HandleGameObject(PrisonCellGUIDs[BroggokCells[cell++] - DATA_PRISON_CELL1], true);

                OpenCell = cell;

                if (cell < BroggokCellCount)
                {
                    HandleGameObject(PrisonCellGUIDs[BroggokCells[cell] - DATA_PRISON_CELL1], true);
                    for (ObjectGuid const& guid : Prisoners[cell])
                        if (Creature* prisoner = instance->GetCreature(guid))
                            if (prisoner->IsAlive())
                                ReleasePrisoner(prisoner);
                }
                else
                {
                    HandleGameObject(PrisonDoor4GUID, true);
                    if (Creature* broggok = instance->GetCreature(BroggokGUID))
                        broggok->AI()->DoAction(ACTION_ACTIVATE_BROGGOK);
                }
            }

        protected:
            ObjectGuid TheMakerGUID;
            ObjectGuid BroggokGUID;
            ObjectGuid KelidanTheBreakerGUID;

            ObjectGuid BroggokLeverGUID;
            ObjectGuid PrisonDoor4GUID;

            ObjectGuid PrisonCellGUIDs[8];

            GuidSet Prisoners[BroggokCellCount];
            std::set<ObjectGuid::LowType> PrisonerSpawns[BroggokCellCount];
            uint8 OpenCell;
            uint32 CellCheckTimer;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_blood_furnace_InstanceMapScript(map);
        }
};
}

void AddSC_instance_blood_furnace()
{
    using namespace BloodFurnace;
    new instance_blood_furnace();
}
