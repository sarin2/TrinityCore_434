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
SDName: Instance_Serpent_Shrine
SD%Complete: 100
SDComment: Instance Data Scripts and functions to acquire mobs and set encounter status for use in various Serpent Shrine Scripts
SDCategory: Coilfang Resevoir, Serpent Shrine Cavern
EndScriptData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "ObjectMgr.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellScript.h"
#include "Player.h"
#include "serpent_shrine.h"
#include "TemporarySummon.h"
#include <algorithm>

namespace SerpentShrine
{
#define MAX_ENCOUNTER 6

enum Misc
{
    // Spells
    SPELL_SCALDINGWATER             = 37284,

    // Creatures
    NPC_COILFANG_FRENZY             = 21508,
    NPC_COILFANG_PRIESTESS          = 21220,
    NPC_COILFANG_SHATTERER          = 21301,
    NPC_VASHJIR_HONOR_GUARD         = 21218,
    NPC_GREYHEART_TECHNICIAN        = 21263,

    // Misc
    MAX_FRENZIES                    = 25
};

// The six platforms around The Lurker Below. The water boils only while the packs of all six are dead
static constexpr float PlatformRadius = 45.0f;
static Position const PlatformPositions[] =
{
    {  42.0f, -303.0f, 0.75f },
    { 143.0f, -354.0f, 0.75f },
    { -56.0f, -371.0f, 0.75f },
    { -58.0f, -482.0f, 0.75f },
    { 142.0f, -511.0f, 0.75f },
    {  40.0f, -555.0f, 0.75f }
};

/* Serpentshrine cavern encounters:
0 - Hydross The Unstable event
1 - Leotheras The Blind Event
2 - The Lurker Below Event
3 - Fathom-Lord Karathress Event
4 - Morogrim Tidewalker Event
5 - Lady Vashj Event
*/

class go_bridge_console : public GameObjectScript
{
    public:
        go_bridge_console() : GameObjectScript("go_bridge_console") { }

        struct go_bridge_consoleAI : public GameObjectAI
        {
            go_bridge_consoleAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

            InstanceScript* instance;

            bool GossipHello(Player* /*player*/) override
            {
                if (instance)
                    instance->SetData(DATA_CONTROL_CONSOLE, DONE);
                return true;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetSerpentshrineCavernAI<go_bridge_consoleAI>(go);
        }
};

class instance_serpent_shrine : public InstanceMapScript
{
    public:
        instance_serpent_shrine() : InstanceMapScript(SSCScriptName, 548) { }

        struct instance_serpentshrine_cavern_InstanceMapScript : public InstanceScript
        {
            instance_serpentshrine_cavern_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                memset(&m_auiEncounter, 0, sizeof(m_auiEncounter));

                StrangePool = 0;
                Water = WATERSTATE_FRENZY;

                ShieldGeneratorDeactivated[0] = false;
                ShieldGeneratorDeactivated[1] = false;
                ShieldGeneratorDeactivated[2] = false;
                ShieldGeneratorDeactivated[3] = false;
                FishingTimer = 1000;
                WaterCheckTimer = 500;
                FrenzySpawnTimer = 2000;
                DoSpawnFrenzy = false;
                LoadPlatformPacks();
            }

            // The spawns are known before their grids are loaded
            void LoadPlatformPacks()
            {
                CellObjectGuidsMap const* cells = sObjectMgr->GetMapObjectGuids(instance->GetId(), instance->GetDifficulty());
                if (!cells)
                    return;

                for (auto const& cell : *cells)
                {
                    for (ObjectGuid::LowType spawnId : cell.second.creatures)
                    {
                        CreatureData const* data = sObjectMgr->GetCreatureData(spawnId);
                        if (!data)
                            continue;

                        switch (data->id)
                        {
                            case NPC_COILFANG_PRIESTESS:
                            case NPC_COILFANG_SHATTERER:
                            case NPC_VASHJIR_HONOR_GUARD:
                            case NPC_GREYHEART_TECHNICIAN:
                                break;
                            default:
                                continue;
                        }

                        for (Position const& platform : PlatformPositions)
                        {
                            if (data->spawnPoint.IsInDist2d(&platform, PlatformRadius))
                            {
                                PlatformSpawnIds.push_back(spawnId);
                                break;
                            }
                        }
                    }
                }
            }

            bool ArePlatformPacksDead() const
            {
                for (ObjectGuid::LowType spawnId : PlatformSpawnIds)
                    if (!instance->GetCreatureRespawnTime(spawnId))
                        return false;

                return !PlatformSpawnIds.empty();
            }

            // The Lurker's death ends both the heat and the hunt
            uint32 GetWaterState() const
            {
                if (m_auiEncounter[2] == DONE)
                    return WATERSTATE_NONE;

                return ArePlatformPacksDead() ? WATERSTATE_SCALDING : WATERSTATE_FRENZY;
            }

            void SetWaterState(uint32 state)
            {
                if (Water == state)
                    return;

                Water = state;

                // boiling water and the Lurker's death kill the frenzies
                if (Water != WATERSTATE_FRENZY)
                {
                    for (ObjectGuid guid : Frenzies)
                        if (Creature* frenzy = instance->GetCreature(guid))
                            frenzy->KillSelf();

                    Frenzies.clear();
                }
            }

            bool CanSpawnFrenzy()
            {
                Frenzies.erase(std::remove_if(Frenzies.begin(), Frenzies.end(), [this](ObjectGuid guid)
                {
                    Creature* frenzy = instance->GetCreature(guid);
                    return !frenzy || !frenzy->IsAlive();
                }), Frenzies.end());

                return Frenzies.size() < MAX_FRENZIES;
            }

            bool IsEncounterInProgress() const override
            {
                for (uint8 i = 0; i < MAX_ENCOUNTER; ++i)
                    if (m_auiEncounter[i] == IN_PROGRESS)
                        return true;

                return false;
            }

            void Update(uint32 diff) override
            {
                //Water checks
                if (WaterCheckTimer <= diff)
                {
                    SetWaterState(GetWaterState());

                    Map::PlayerList const& PlayerList = instance->GetPlayers();
                    if (PlayerList.isEmpty())
                        return;
                    for (Map::PlayerList::const_iterator i = PlayerList.begin(); i != PlayerList.end(); ++i)
                    {
                        if (Player* player = i->GetSource())
                        {
                            if (player->IsAlive() && /*i->GetSource()->GetPositionZ() <= -21.434931f*/player->IsInWater())
                            {
                                if (Water == WATERSTATE_SCALDING)
                                {
                                    if (!player->HasAura(SPELL_SCALDINGWATER))
                                        player->CastSpell(player, SPELL_SCALDINGWATER, true);

                                }
                                else if (Water == WATERSTATE_FRENZY)
                                {
                                    //spawn frenzy
                                    if (DoSpawnFrenzy && CanSpawnFrenzy())
                                    {
                                        if (Creature* frenzy = player->SummonCreature(NPC_COILFANG_FRENZY, player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), player->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 2000))
                                        {
                                            frenzy->Attack(player, false);
                                            frenzy->SetSwim(true);
                                            frenzy->SetDisableGravity(true);
                                            Frenzies.push_back(frenzy->GetGUID());
                                        }
                                        DoSpawnFrenzy = false;
                                    }
                                }
                            }
                            if (Water != WATERSTATE_SCALDING || !player->IsInWater())
                                player->RemoveAurasDueToSpell(SPELL_SCALDINGWATER);
                        }

                    }
                    WaterCheckTimer = 500;//remove stress from core
                }
                else
                    WaterCheckTimer -= diff;

                if (FrenzySpawnTimer <= diff)
                {
                    DoSpawnFrenzy = true;
                    FrenzySpawnTimer = 2000;
                }
                else
                    FrenzySpawnTimer -= diff;
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                switch (go->GetEntry())
                {
                    case 184568:
                        ControlConsole = go->GetGUID();
                        go->setActive(true);
                        go->SetFarVisible(true);
                        break;
                    case 184203:
                        BridgePart[0] = go->GetGUID();
                        go->setActive(true);
                        go->SetFarVisible(true);
                        break;
                    case 184204:
                        BridgePart[1] = go->GetGUID();
                        go->setActive(true);
                        go->SetFarVisible(true);
                        break;
                    case 184205:
                        BridgePart[2] = go->GetGUID();
                        go->setActive(true);
                        go->SetFarVisible(true);
                        break;
                    default:
                        break;
                }
            }

            void OnCreatureCreate(Creature* creature) override
            {
                switch (creature->GetEntry())
                {
                    case 21212:
                        LadyVashj = creature->GetGUID();
                        break;
                    case 21214:
                        Karathress = creature->GetGUID();
                        break;
                    case 21966:
                        Sharkkis = creature->GetGUID();
                        break;
                    case 21217:
                        LurkerBelow = creature->GetGUID();
                        break;
                    case 21965:
                        Tidalvess = creature->GetGUID();
                        break;
                    case 21964:
                        Caribdis = creature->GetGUID();
                        break;
                    case 21215:
                        LeotherasTheBlind = creature->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            void SetGuidData(uint32 type, ObjectGuid data) override
            {
                if (type == DATA_KARATHRESSEVENT_STARTER)
                    KarathressEvent_Starter = data;
                if (type == DATA_LEOTHERAS_EVENT_STARTER)
                    LeotherasEventStarter = data;
            }

            ObjectGuid GetGuidData(uint32 identifier) const override
            {
                switch (identifier)
                {
                    case DATA_THELURKERBELOW:
                        return LurkerBelow;
                    case DATA_SHARKKIS:
                        return Sharkkis;
                    case DATA_TIDALVESS:
                        return Tidalvess;
                    case DATA_CARIBDIS:
                        return Caribdis;
                    case DATA_LADYVASHJ:
                        return LadyVashj;
                    case DATA_KARATHRESS:
                        return Karathress;
                    case DATA_KARATHRESSEVENT_STARTER:
                        return KarathressEvent_Starter;
                    case DATA_LEOTHERAS:
                        return LeotherasTheBlind;
                    case DATA_LEOTHERAS_EVENT_STARTER:
                        return LeotherasEventStarter;
                    default:
                        break;
                }
                return ObjectGuid::Empty;
            }

            void SetData(uint32 type, uint32 data) override
            {
                bool const wasInProgress = IsEncounterInProgress();

                switch (type)
                {
                    case DATA_STRANGE_POOL:
                        StrangePool = data;
                        break;
                    case DATA_CONTROL_CONSOLE:
                        if (data == DONE)
                        {
                            HandleGameObject(BridgePart[0], true);
                            HandleGameObject(BridgePart[1], true);
                            HandleGameObject(BridgePart[2], true);
                        }
                        break;
                    case DATA_HYDROSSTHEUNSTABLEEVENT:
                        m_auiEncounter[0] = data;
                        break;
                    case DATA_LEOTHERASTHEBLINDEVENT:
                        m_auiEncounter[1] = data;
                        break;
                    case DATA_THELURKERBELOWEVENT:
                        m_auiEncounter[2] = data;
                        break;
                    case DATA_KARATHRESSEVENT:
                        // his guards can outlive him, their evade must not bring the encounter back
                        if (m_auiEncounter[3] != DONE)
                            m_auiEncounter[3] = data;
                        break;
                    case DATA_MOROGRIMTIDEWALKEREVENT:
                        m_auiEncounter[4] = data;
                        break;
                        //Lady Vashj
                    case DATA_LADYVASHJEVENT:
                        if (data == NOT_STARTED)
                        {
                            ShieldGeneratorDeactivated[0] = false;
                            ShieldGeneratorDeactivated[1] = false;
                            ShieldGeneratorDeactivated[2] = false;
                            ShieldGeneratorDeactivated[3] = false;
                        }
                        m_auiEncounter[5] = data;
                        break;
                    case DATA_SHIELDGENERATOR1:
                        ShieldGeneratorDeactivated[0] = data != 0;
                        break;
                    case DATA_SHIELDGENERATOR2:
                        ShieldGeneratorDeactivated[1] = data != 0;
                        break;
                    case DATA_SHIELDGENERATOR3:
                        ShieldGeneratorDeactivated[2] = data != 0;
                        break;
                    case DATA_SHIELDGENERATOR4:
                        ShieldGeneratorDeactivated[3] = data != 0;
                        break;
                    default:
                        break;
                }

                // the core only does this for encounters with a boss state
                if (!wasInProgress && IsEncounterInProgress())
                {
                    InitializeCombatResurrections();
                    SendEncounterUnit(ENCOUNTER_FRAME_SET_COMBAT_RES_LIMIT);
                }
                else if (wasInProgress && !IsEncounterInProgress())
                    SendEncounterUnit(ENCOUNTER_FRAME_RESET_COMBAT_RES_LIMIT);

                if (data == DONE)
                    SaveToDB();
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_HYDROSSTHEUNSTABLEEVENT:
                        return m_auiEncounter[0];
                    case DATA_LEOTHERASTHEBLINDEVENT:
                        return m_auiEncounter[1];
                    case DATA_THELURKERBELOWEVENT:
                        return m_auiEncounter[2];
                    case DATA_KARATHRESSEVENT:
                        return m_auiEncounter[3];
                    case DATA_MOROGRIMTIDEWALKEREVENT:
                        return m_auiEncounter[4];
                        //Lady Vashj
                    case DATA_LADYVASHJEVENT:
                        return m_auiEncounter[5];
                    case DATA_SHIELDGENERATOR1:
                        return ShieldGeneratorDeactivated[0];
                    case DATA_SHIELDGENERATOR2:
                        return ShieldGeneratorDeactivated[1];
                    case DATA_SHIELDGENERATOR3:
                        return ShieldGeneratorDeactivated[2];
                    case DATA_SHIELDGENERATOR4:
                        return ShieldGeneratorDeactivated[3];
                    case DATA_CANSTARTPHASE3:
                        if (ShieldGeneratorDeactivated[0] && ShieldGeneratorDeactivated[1] && ShieldGeneratorDeactivated[2] && ShieldGeneratorDeactivated[3])
                            return 1;
                        break;
                    case DATA_STRANGE_POOL:
                        return StrangePool;
                    case DATA_WATER:
                        return Water;
                    default:
                        break;
                }

                return 0;
            }

            std::string GetSaveData() override
            {
                OUT_SAVE_INST_DATA;
                std::ostringstream stream;
                stream << m_auiEncounter[0] << ' ' << m_auiEncounter[1] << ' ' << m_auiEncounter[2] << ' '
                    << m_auiEncounter[3] << ' ' << m_auiEncounter[4] << ' ' << m_auiEncounter[5];
                OUT_SAVE_INST_DATA_COMPLETE;
                return stream.str();
            }

            void Load(char const* in) override
            {
                if (!in)
                {
                    OUT_LOAD_INST_DATA_FAIL;
                    return;
                }

                OUT_LOAD_INST_DATA(in);
                std::istringstream stream(in);
                stream >> m_auiEncounter[0] >> m_auiEncounter[1] >> m_auiEncounter[2] >> m_auiEncounter[3]
                    >> m_auiEncounter[4] >> m_auiEncounter[5];

                for (uint8 i = 0; i < MAX_ENCOUNTER; ++i)
                    if (m_auiEncounter[i] == IN_PROGRESS)                // Do not load an encounter as "In Progress" - reset it instead.
                        m_auiEncounter[i] = NOT_STARTED;

                OUT_LOAD_INST_DATA_COMPLETE;
            }

        private:
            ObjectGuid LurkerBelow;
            ObjectGuid Sharkkis;
            ObjectGuid Tidalvess;
            ObjectGuid Caribdis;
            ObjectGuid LadyVashj;
            ObjectGuid Karathress;
            ObjectGuid KarathressEvent_Starter;
            ObjectGuid LeotherasTheBlind;
            ObjectGuid LeotherasEventStarter;

            ObjectGuid ControlConsole;
            ObjectGuid BridgePart[3];
            uint32 StrangePool;
            uint32 FishingTimer;
            uint32 WaterCheckTimer;
            uint32 FrenzySpawnTimer;
            uint32 Water;
            std::vector<ObjectGuid::LowType> PlatformSpawnIds;
            GuidVector Frenzies;

            bool ShieldGeneratorDeactivated[4];
            uint32 m_auiEncounter[MAX_ENCOUNTER];
            bool DoSpawnFrenzy;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_serpentshrine_cavern_InstanceMapScript(map);
        }
};

enum SerpentshrineTrashSpells
{
    SPELL_NETHER_MAGE_BLINK_TELEPORT    = 38643,
    SPELL_SUMMON_RANCID_MUSHROOM        = 38651,
    SPELL_RAMPANT_INFECTION             = 39042
};

// How much stronger the infection gets each time it moves on, and when it burns out (estimates)
static constexpr int32 InfectionDamageIncrease = 500;
static constexpr int32 InfectionDamageLimit = 10000;

// 38642 - Blink
class spell_serpentshrine_blink : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_NETHER_MAGE_BLINK_TELEPORT });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, 1);
    }

    // The enemy moves the caster to his own position
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster(), SPELL_NETHER_MAGE_BLINK_TELEPORT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_serpentshrine_blink::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_serpentshrine_blink::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 38650 - Rancid Mushroom
class spell_serpentshrine_rancid_mushroom : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_RANCID_MUSHROOM });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_SUMMON_RANCID_MUSHROOM, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_serpentshrine_rancid_mushroom::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_serpentshrine_rancid_mushroom::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 39042 - Rampant Infection
class spell_serpentshrine_rampant_infection : public SpellScript
{
    // It moves on to one single player close to the infected one
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (_target)
        {
            targets.clear();
            targets.push_back(_target);
            return;
        }

        targets.remove(GetCaster());
        targets.remove_if([](WorldObject* target) { return !target->IsPlayer(); });
        Trinity::Containers::RandomResize(targets, 1);
        if (!targets.empty())
            _target = targets.front();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_serpentshrine_rampant_infection::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
        OnObjectAreaTargetSelect.Register(&spell_serpentshrine_rampant_infection::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ALLY);
    }

    WorldObject* _target = nullptr;
};

// 39032 - Initial Infection
// 39042 - Rampant Infection
class spell_serpentshrine_infection_aura : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RAMPANT_INFECTION });
    }

    // An infection that was not removed in time jumps to the next player and hurts more
    void HandleRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        int32 damage = aurEff->GetAmount() + InfectionDamageIncrease;
        if (damage > InfectionDamageLimit)
            return;

        GetTarget()->CastSpell(GetTarget(), SPELL_RAMPANT_INFECTION, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellBP0(damage).AddSpellMod(SPELLVALUE_BASE_POINT1, damage));
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_serpentshrine_infection_aura::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_instance_serpentshrine_cavern()
{
    using namespace SerpentShrine;
    new instance_serpent_shrine();
    new go_bridge_console();
    RegisterSpellScript(spell_serpentshrine_blink);
    RegisterSpellScript(spell_serpentshrine_rancid_mushroom);
    RegisterSpellScript(spell_serpentshrine_rampant_infection);
    RegisterSpellScript(spell_serpentshrine_infection_aura);
}
