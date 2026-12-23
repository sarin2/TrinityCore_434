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

/*
The bosses of this instance are scripted in SmartAI. The instance script is needed for
dungeon finding to be able to give credit after the boss defined in lastEncounterDungeon is killed,
and it handles the five pylons which power the force field around Immol'thar.
*/

#include "ScriptMgr.h"
#include "Creature.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include <array>
#include <sstream>

// Bosses (East)
// 0 - Pusillin
// 1 - Lethtendris
// 2 - Hydrospawn
// 3 - Zevrim Thornhoof
// 4 - Alzzin the Wildshaper

// West
// 5 - Tendris Warpwood
// 6 - Magister Kalendris
// 7 - Tsu'zee
// 8 - Illyanna Ravenoak
// 9 - Immol'thar
// 10 - Prince Tortheldrin

// North
// 11 - Guard Mol'dar
// 12 - Stomper Kreeg
// 13 - Guard Fengus
// 14 - Guard Slip'kik
// 15 - Captain Kromcrush
// 16 - King Gordok

namespace DireMaul
{
constexpr char const* DataHeader = "DM";

uint8 const EncounterCount = 17;
uint8 const PylonCount = 5;

enum DMCreatures
{
    NPC_ARCANE_ABERRATION   = 11480,
    NPC_MANA_REMNANT        = 11483
};

enum DMGameObjects
{
    GO_FORCE_FIELD          = 179503
};

struct PylonData
{
    uint32 GameObjectEntry;
    Position Pos;
};

// Each pylon is guarded by two Arcane Aberrations and two Mana Remnants
std::array<PylonData, PylonCount> const Pylons =
{{
    { 177257, {  -92.0f, 443.0f,  29.0f } },
    { 177258, {  121.0f, 429.0f,  28.0f } },
    { 177259, {   13.0f, 278.0f,  -9.0f } },
    { 179504, {   78.0f, 737.0f, -25.0f } },
    { 179505, { -155.0f, 734.0f, -25.0f } }
}};

float const PylonGuardDistance = 45.0f;

class instance_dire_maul : public InstanceMapScript
{
public:
    instance_dire_maul() : InstanceMapScript("instance_dire_maul", 429) { }

    struct instance_dire_maul_InstanceMapScript : public InstanceScript
    {
        instance_dire_maul_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            _pylonDisabled.fill(false);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            if (creature->GetEntry() != NPC_ARCANE_ABERRATION && creature->GetEntry() != NPC_MANA_REMNANT)
                return;

            uint8 const pylon = GetGuardedPylon(creature);
            if (pylon < PylonCount && creature->IsAlive())
                _pylonGuards[pylon].insert(creature->GetGUID());
        }

        void OnUnitDeath(Unit* unit) override
        {
            for (uint8 pylon = 0; pylon < PylonCount; ++pylon)
                if (_pylonGuards[pylon].erase(unit->GetGUID()) && _pylonGuards[pylon].empty())
                    DisablePylon(pylon);
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            if (go->GetEntry() == GO_FORCE_FIELD)
            {
                _forceFieldGUID = go->GetGUID();
                if (AreAllPylonsDisabled())
                    HandleGameObject(ObjectGuid::Empty, true, go);
                return;
            }

            for (uint8 pylon = 0; pylon < PylonCount; ++pylon)
            {
                if (go->GetEntry() != Pylons[pylon].GameObjectEntry)
                    continue;

                _pylonGUIDs[pylon] = go->GetGUID();
                if (_pylonDisabled[pylon])
                    HandleGameObject(ObjectGuid::Empty, true, go);
            }
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            for (bool disabled : _pylonDisabled)
                data << uint32(disabled) << ' ';
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            for (bool& disabled : _pylonDisabled)
            {
                uint32 state = 0;
                data >> state;
                disabled = state != 0;
            }
        }

    private:
        static uint8 GetGuardedPylon(Creature const* creature)
        {
            for (uint8 pylon = 0; pylon < PylonCount; ++pylon)
                if (creature->GetHomePosition().GetExactDist(&Pylons[pylon].Pos) < PylonGuardDistance)
                    return pylon;

            return PylonCount;
        }

        bool AreAllPylonsDisabled() const
        {
            for (bool disabled : _pylonDisabled)
                if (!disabled)
                    return false;

            return true;
        }

        void DisablePylon(uint8 pylon)
        {
            if (_pylonDisabled[pylon])
                return;

            _pylonDisabled[pylon] = true;
            HandleGameObject(_pylonGUIDs[pylon], true);

            if (AreAllPylonsDisabled())
                HandleGameObject(_forceFieldGUID, true);

            SaveToDB();
        }

        std::array<GuidSet, PylonCount> _pylonGuards;
        std::array<ObjectGuid, PylonCount> _pylonGUIDs;
        std::array<bool, PylonCount> _pylonDisabled;
        ObjectGuid _forceFieldGUID;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_dire_maul_InstanceMapScript(map);
    }

};
}

void AddSC_instance_dire_maul()
{
    using namespace DireMaul;
    new instance_dire_maul();
}
