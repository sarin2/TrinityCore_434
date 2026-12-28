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
#include "gnomeregan.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "Player.h"

namespace Gnomeregan
{
#define    MAX_ENCOUNTER  1

enum EncounterBits
{
    ENCOUNTER_BIT_GRUBBIS = 2 // DungeonEncounter.dbc
};

class instance_gnomeregan : public InstanceMapScript
{
public:
    instance_gnomeregan() : InstanceMapScript(GNOScriptName, 90) { }

    struct instance_gnomeregan_InstanceMapScript : public InstanceScript
    {
        instance_gnomeregan_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            memset(&m_auiEncounter, 0, sizeof(m_auiEncounter));
        }

        uint32 m_auiEncounter[MAX_ENCOUNTER];

        ObjectGuid uiCaveInLeftGUID;
        ObjectGuid uiCaveInRightGUID;

        ObjectGuid uiBastmasterEmiShortfuseGUID;
        ObjectGuid uiMekgineerThermapluggGUID;

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << m_auiEncounter[0];
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // instances that were saved without the number: the encounter mask knows whether Grubbis is dead
            if (!(data >> m_auiEncounter[0]))
                m_auiEncounter[0] = (GetCompletedEncounterMask() & (1 << ENCOUNTER_BIT_GRUBBIS)) ? DONE : NOT_STARTED;

            if (m_auiEncounter[0] != DONE)
                m_auiEncounter[0] = NOT_STARTED;
        }

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case NPC_BLASTMASTER_EMI_SHORTFUSE: uiBastmasterEmiShortfuseGUID = creature->GetGUID(); break;
                case NPC_MEKGINEER_THERMAPLUGG:     uiMekgineerThermapluggGUID = creature->GetGUID();   break;
            }
        }

        void OnUnitDeath(Unit* unit) override
        {
            // Emi can be dead or gone when he dies: she must not call another one
            if (unit->GetEntry() == NPC_GRUBBIS && m_auiEncounter[0] != DONE)
                SetData(TYPE_EVENT, DONE);
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case GO_CAVE_IN_LEFT:
                    uiCaveInLeftGUID = go->GetGUID();
                    if (m_auiEncounter[0] == DONE || m_auiEncounter[0] == NOT_STARTED)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_CAVE_IN_RIGHT:
                    uiCaveInRightGUID = go->GetGUID();
                    if (m_auiEncounter[0] == DONE || m_auiEncounter[0] == NOT_STARTED)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
            }
        }

        void SetData(uint32 uiType, uint32 uiData) override
        {
            switch (uiType)
            {
                case TYPE_EVENT:
                    m_auiEncounter[0] = uiData;
                    if (uiData == DONE)
                        SaveToDB();
                    break;
            }
        }

        uint32 GetData(uint32 uiType) const override
        {
            switch (uiType)
            {
                case TYPE_EVENT:    return m_auiEncounter[0];
            }
            return 0;
        }

        ObjectGuid GetGuidData(uint32 uiType) const override
        {
            switch (uiType)
            {
                case DATA_GO_CAVE_IN_LEFT:              return uiCaveInLeftGUID;
                case DATA_GO_CAVE_IN_RIGHT:             return uiCaveInRightGUID;
                case DATA_NPC_BASTMASTER_EMI_SHORTFUSE: return uiBastmasterEmiShortfuseGUID;
                case DATA_NPC_MEKGINEER_THERMAPLUGG:    return uiMekgineerThermapluggGUID;
            }

            return ObjectGuid::Empty;
        }
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_gnomeregan_InstanceMapScript(map);
    }
};
}

void AddSC_instance_gnomeregan()
{
    using namespace Gnomeregan;
    new instance_gnomeregan();
}
