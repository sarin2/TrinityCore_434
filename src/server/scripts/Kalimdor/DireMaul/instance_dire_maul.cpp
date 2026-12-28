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
it handles the five pylons which power the force field around Immol'thar
and the Gordok Tribute, which grows with the number of ogres that are alive when their king dies.
*/

#include "ScriptMgr.h"
#include "Creature.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <algorithm>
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
    NPC_MANA_REMNANT        = 11483,
    NPC_KING_GORDOK         = 11501,
    NPC_GUARD_FENGUS        = 14321,
    NPC_GUARD_SLIPKIK       = 14323,
    NPC_CHORUSH             = 14324,
    NPC_CAPTAIN_KROMCRUSH   = 14325,
    NPC_GUARD_MOLDAR        = 14326,
    NPC_MIZZLE_THE_CRAFTY   = 14353
};

enum DMGameObjects
{
    GO_FORCE_FIELD          = 179503,
    GO_GORDOK_TRIBUTE       = 179564
};

std::array<uint32, 5> const TributePayers = {{ NPC_GUARD_MOLDAR, NPC_GUARD_FENGUS, NPC_GUARD_SLIPKIK, NPC_CAPTAIN_KROMCRUSH, NPC_CHORUSH }};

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

enum DMTribute
{
    DATA_TRIBUTE            = 1,        // set by the scripts of Mizzle the Crafty and of the chest

    TRIBUTE_NONE            = 0,
    TRIBUTE_KING_DEAD       = 1,
    TRIBUTE_PAID            = 2,        // the chest is there
    TRIBUTE_TAKEN           = 3,        // somebody has opened the chest

    DATA_MIZZLE             = 1,        // smart_scripts of Mizzle the Crafty
    MIZZLE_ARRIVES          = 1,
    MIZZLE_WAITS            = 2
};

Position const MizzleArrivalPosition = { 683.297f, 484.384f, 29.5445f, 0.0174533f };
Position const MizzleWaitingPosition = { 816.53f, 482.302f, 37.3182f, 0.0f };
float const MizzleDistance = 100.0f;

int32 const MaxEyes = 10;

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
            _deadTributePayers = 0;
            _tribute = TRIBUTE_NONE;
            _mizzleArrives = false;
            _checkTimer = 1000;
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            if (creature->GetEntry() == NPC_CHORUSH && _tribute != TRIBUTE_NONE)
                creature->SetImmuneToAll(true);

            if (creature->GetEntry() != NPC_ARCANE_ABERRATION && creature->GetEntry() != NPC_MANA_REMNANT)
                return;

            uint8 const pylon = GetGuardedPylon(creature);
            if (pylon < PylonCount && creature->IsAlive())
                _pylonGuards[pylon].insert(creature->GetGUID());
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);

            // Unloaded with their grid: they are created again with another guid
            for (GuidSet& guards : _pylonGuards)
                guards.erase(creature->GetGUID());
        }

        void OnUnitDeath(Unit* unit) override
        {
            for (uint8 pylon = 0; pylon < PylonCount; ++pylon)
                if (_pylonGuards[pylon].erase(unit->GetGUID()) && _pylonGuards[pylon].empty())
                    DisablePylon(pylon);

            if (_tribute != TRIBUTE_NONE)
                return;

            for (uint8 i = 0; i < TributePayers.size(); ++i)
            {
                if (unit->GetEntry() != TributePayers[i])
                    continue;

                _deadTributePayers |= 1 << i;
                SaveToDB();
            }

            if (unit->GetEntry() == NPC_KING_GORDOK)
            {
                _tribute = TRIBUTE_KING_DEAD;
                _mizzleArrives = true;
                SaveToDB();
            }
        }

        void SetData(uint32 type, uint32 data) override
        {
            if (type != DATA_TRIBUTE)
                return;

            _tribute = data;
            SaveToDB();
        }

        void Update(uint32 diff) override
        {
            if (_tribute != TRIBUTE_KING_DEAD && _tribute != TRIBUTE_PAID)
                return;

            if (_checkTimer > diff)
            {
                _checkTimer -= diff;
                return;
            }

            _checkTimer = 1000;

            // He and the chest are gone when their grid was unloaded, but he still owes the tribute
            if (instance->GetCreature(_mizzleGUID) || instance->GetGameObject(_tributeGUID))
                return;

            if (!IsAnyPlayerNearThrone())
                return;

            if (Creature* mizzle = instance->SummonCreature(NPC_MIZZLE_THE_CRAFTY, _mizzleArrives ? MizzleArrivalPosition : MizzleWaitingPosition))
            {
                _mizzleGUID = mizzle->GetGUID();
                mizzle->AI()->SetData(DATA_MIZZLE, _mizzleArrives ? MIZZLE_ARRIVES : MIZZLE_WAITS);
                _mizzleArrives = false;
            }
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

            // One loot mode (and with it one item) for every ogre who can pay
            if (go->GetEntry() == GO_GORDOK_TRIBUTE)
            {
                uint16 lootMode = LOOT_MODE_DEFAULT;
                for (uint8 i = 0; i < TributePayers.size(); ++i)
                    if (!(_deadTributePayers & (1 << i)))
                        lootMode |= LOOT_MODE_DEFAULT << (i + 1);

                go->SetLootMode(lootMode);
                _tributeGUID = go->GetGUID();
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

            data << _deadTributePayers << ' ' << _tribute << ' ';
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            for (bool& disabled : _pylonDisabled)
            {
                uint32 state = 0;
                data >> state;
                disabled = state != 0;
            }

            // Older saves end here
            uint32 deadTributePayers = 0;
            uint32 tribute = TRIBUTE_NONE;
            if (data >> deadTributePayers >> tribute)
            {
                _deadTributePayers = deadTributePayers;
                _tribute = tribute;
            }
        }

    private:
        bool IsAnyPlayerNearThrone() const
        {
            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsWithinDist3d(&MizzleWaitingPosition, MizzleDistance))
                        return true;

            return false;
        }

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
        uint32 _deadTributePayers;
        uint32 _tribute;
        uint32 _checkTimer;
        ObjectGuid _mizzleGUID;
        ObjectGuid _tributeGUID;
        bool _mizzleArrives;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_dire_maul_InstanceMapScript(map);
    }

};

// 179564 - Gordok Tribute
struct go_dire_maul_gordok_tribute : public GameObjectAI
{
    go_dire_maul_gordok_tribute(GameObject* go) : GameObjectAI(go) { }

    void OnLootStateChanged(uint32 state, Unit* /*unit*/) override
    {
        if (state != GO_ACTIVATED)
            return;

        if (InstanceScript* instance = me->GetInstanceScript())
            instance->SetData(DATA_TRIBUTE, TRIBUTE_TAKEN);
    }
};

// 22899 - Eye of Immol'thar
class spell_immolthar_eye_of_immolthar : public SpellScript
{
    SpellCastResult CheckEyes()
    {
        std::list<Creature*> eyes;
        GetCaster()->GetCreatureListWithEntryInGrid(eyes, GetSpellInfo()->Effects[EFFECT_0].MiscValue, 100.0f);
        return std::count_if(eyes.begin(), eyes.end(), [](Creature const* eye) { return eye->IsAlive(); }) < MaxEyes ? SPELL_CAST_OK : SPELL_FAILED_DONT_REPORT;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_immolthar_eye_of_immolthar::CheckEyes);
    }
};
}

void AddSC_instance_dire_maul()
{
    using namespace DireMaul;
    new instance_dire_maul();
    RegisterGameObjectAI(go_dire_maul_gordok_tribute);
    RegisterSpellScript(spell_immolthar_eye_of_immolthar);
}
