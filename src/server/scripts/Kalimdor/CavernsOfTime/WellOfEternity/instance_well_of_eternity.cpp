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

#include "well_of_eternity.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "TemporarySummon.h"

#include <array>
#include <bitset>
#include <sstream>

namespace WellOfEternity
{
ObjectData const creatureData[] =
{
    { NPC_PEROTHARN,                        BOSS_PEROTHARN                      },
    { NPC_QUEEN_AZSHARA,                    BOSS_QUEEN_AZSHARA                  },
    { NPC_MANNOROTH,                        DATA_MANNOROTH                      },
    { NPC_CAPTAIN_VAROTHEN,                 DATA_VAROTHEN                       },
    { NPC_ILLIDAN_COURTYARD,                DATA_ILLIDAN_COURTYARD              },
    { NPC_ILLIDAN_WELL,                     DATA_ILLIDAN_WELL                   },
    { NPC_TYRANDE,                          DATA_TYRANDE                        },
    { NPC_MALFURION,                        DATA_MALFURION                      },
    { NPC_PORTAL_TO_THE_TWISTING_NETHER,    DATA_PORTAL_TO_THE_TWISTING_NETHER  },
    { NPC_THE_DRAGON_SOUL,                  DATA_DRAGON_SOUL                    },
    { 0,                                    0                                   } // END
};

ObjectData const gameobjectData[] =
{
    { GO_WOE_COURTYARD_DOOR01,  DATA_WOE_COURTYARD_DOOR01   },
    { 0,                        0                           } // END
};

DoorData const doorData[] =
{
    { GO_LARGE_FIREWALL_DOOR,   BOSS_PEROTHARN, DOOR_TYPE_ROOM      },
    { GO_SMALL_FIREWALL_DOOR,   BOSS_PEROTHARN, DOOR_TYPE_ROOM      },
    { GO_INVISIBLE_FIRE_WALL,   BOSS_PEROTHARN, DOOR_TYPE_PASSAGE   },
    { GO_WOE_PALACE_DOORS01,    BOSS_PEROTHARN, DOOR_TYPE_PASSAGE   },
    { 0,                        0,              DOOR_TYPE_ROOM      } // END
};

enum WOEWorldStates
{
    WORLD_STATE_ID_DEMONS_IN_COURTYARD      = 6017,
    WORLD_STATE_ID_SHOW_DEMONS_IN_COURTYARD = 6018,
    WORLD_STATE_ID_THATS_NOT_CANON          = 6112, // Achievement 6070 - That's Not Canon!
    WORLD_STATE_ID_LAZY_EYE_FAILED          = 6241  // Achievement 6127 - Lazy Eye
};

enum WOEEvents
{
    EVENT_CHECK_COURTYARD = 1,
    EVENT_MARCHING_DEMONS,
    EVENT_BRONZE_DRAKES
};

enum WoEArchiveData
{
    QUEST_DOCUMENTING_THE_TIMEWAYS  = 30104,
    ITEM_ALURMIS_VESSEL             = 77955
};

struct ArchiveInfo
{
    uint32 CreatureEntry;
    uint32 VesselSpellId; // Cast by the player on the corpse
    uint32 CreditSpellId; // Sent back by the corpse
};

std::array<ArchiveInfo, 4> constexpr ArchiveSpells =
{{
    { NPC_LEGION_DEMON,         109265, 109266 },
    { NPC_LEGION_DEMON_PALACE,  109265, 109266 },
    { NPC_ROYAL_HANDMAIDEN,     109270, 109271 },
    { NPC_CAPTAIN_VAROTHEN,     109273, 109274 }
}};

struct LegionPortalInfo
{
    uint32 FocusEntry;
    Position FocusPosition;
    Position PortalPosition;
    uint32 CreditEntry;     // Quest 30099 - In Unending Numbers
};

std::array<LegionPortalInfo, PortalCount> const LegionPortals =
{{
    { GO_PORTAL_ENERGY_FOCUS_1, { 3290.06f, -4990.85f, 181.073f }, { 3257.2f, -4941.8f, 181.1f }, 58239 },
    { GO_PORTAL_ENERGY_FOCUS_2, { 3448.94f, -4883.71f, 181.044f }, { 3414.2f, -4843.0f, 181.2f }, 58240 },
    { GO_PORTAL_ENERGY_FOCUS_3, { 3478.31f, -4851.18f, 194.132f }, { 3287.8f, -4817.8f, 181.2f }, 58241 }
}};

Position const CourtyardGatePosition = { 3194.84f, -4933.37f, 187.991f };

// Top of the stairs in front of the palace
Position const MarchingDemonPosition = { 3456.0f, -5080.0f, 213.65f, 2.15f };

Position const BronzeDrakePosition = { 3440.0f, -5440.0f, 250.0f, 1.45f };
constexpr uint32 BronzeDrakeCount = 5;

constexpr std::size_t MaxMarchingDemons     = 72;
constexpr float CourtyardGateGuardDistance  = 25.0f;
constexpr float PortalGuardDistance         = 15.0f;

class instance_well_of_eternity : public InstanceMapScript
{
public:
    instance_well_of_eternity() : InstanceMapScript(WOEScriptName, 939) { }

    struct instance_well_of_eternity_InstanceMapScript : public InstanceScript
    {
        instance_well_of_eternity_InstanceMapScript(InstanceMap* map) : InstanceScript(map),
            _courtyardIntroDone(false), _courtyardGuardsDefeated(false), _escortStarted(false)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameobjectData);
            _events.ScheduleEvent(EVENT_CHECK_COURTYARD, 1s);
            _events.ScheduleEvent(EVENT_MARCHING_DEMONS, 1s);
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            uint32 introDone = 0;
            uint32 guardsDefeated = 0;
            uint32 closedPortals = 0;
            if (!(data >> introDone >> guardsDefeated >> closedPortals))
                return;

            _courtyardIntroDone = introDone != 0;
            _courtyardGuardsDefeated = guardsDefeated != 0;
            _closedPortals = closedPortals;

            // Illidan continues where he has been interrupted
            _escortStarted = _closedPortals.any();
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << uint32(_courtyardIntroDone) << ' ' << uint32(_courtyardGuardsDefeated) << ' ' << _closedPortals.to_ulong();
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_LEGION_DEMON:
                case NPC_CORRUPTED_ARCANIST:
                case NPC_DREADLORD_DEFENDER:
                    _demons.push_back(creature->GetGUID());
                    if (creature->GetHomePosition().GetExactDist2d(CourtyardGatePosition) < CourtyardGateGuardDistance)
                    {
                        _gateGuards.push_back(creature->GetGUID());
                        if (_courtyardIntroDone)
                            creature->SetImmuneToAll(false);
                        break;
                    }

                    for (std::size_t i = 0; i < LegionPortals.size(); ++i)
                    {
                        if (creature->GetHomePosition().GetExactDist2d(LegionPortals[i].FocusPosition) < PortalGuardDistance)
                        {
                            _portalGuards[i].push_back(creature->GetGUID());
                            if (_escortStarted)
                                creature->SetImmuneToAll(false);
                            break;
                        }
                    }
                    break;
                case NPC_GUARDIAN_DEMON:
                    _demons.push_back(creature->GetGUID());
                    break;
                case NPC_LEGION_PORTAL:
                case NPC_PORTAL_CONNECTOR_1:
                case NPC_PORTAL_CONNECTOR_2:
                case NPC_PORTAL_CONNECTOR_3:
                case NPC_FEL_CRYSTAL:
                case NPC_FEL_CRYSTAL_STALKER:
                {
                    std::size_t portalIndex = GetNearestPortal(creature);
                    if (_closedPortals.test(portalIndex))
                        creature->DespawnOrUnsummon(1ms, 7 * 24h);
                    else
                        _portalVisuals[portalIndex].push_back(creature->GetGUID());
                    break;
                }
                case NPC_QUEEN_AZSHARA:
                case NPC_ENCHANTED_MAGUS_FIRE:
                case NPC_ENCHANTED_MAGUS_FROST:
                case NPC_ENCHANTED_MAGUS_ARCANE:
                    if (GetBossState(BOSS_QUEEN_AZSHARA) == DONE)
                        creature->DespawnOrUnsummon(1ms, 7 * 24h);
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);

            if (creature->GetEntry() == NPC_MARCHING_LEGION_DEMON)
                _marchingDemons.erase(creature->GetGUID());
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            switch (go->GetEntry())
            {
                case GO_WOE_COURTYARD_DOOR01:
                    HandleGameObject(ObjectGuid::Empty, _courtyardGuardsDefeated, go);
                    break;
                case GO_PORTAL_ENERGY_FOCUS_1:
                case GO_PORTAL_ENERGY_FOCUS_2:
                case GO_PORTAL_ENERGY_FOCUS_3:
                    for (std::size_t i = 0; i < LegionPortals.size(); ++i)
                        if (LegionPortals[i].FocusEntry == go->GetEntry())
                            _portalFocuses[i] = go->GetGUID();
                    break;
                default:
                    break;
            }
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (type == BOSS_PEROTHARN && state == DONE)
            {
                DoRemoveAurasDueToSpellOnPlayers(SPELL_SHADOWCLOAK);
                DoRemoveAurasDueToSpellOnPlayers(SPELL_SHADOWWALK);
            }

            return true;
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_COURTYARD_INTRO_DONE:
                    return _courtyardIntroDone ? 1 : 0;
                case DATA_COURTYARD_GUARDS_DEFEATED:
                    return _courtyardGuardsDefeated ? 1 : 0;
                case DATA_ILLIDAN_ESCORT_STARTED:
                    return _escortStarted ? 1 : 0;
                case DATA_PORTALS_CLOSED:
                    return uint32(_closedPortals.count());
                case DATA_PORTAL_1_CLOSED:
                case DATA_PORTAL_2_CLOSED:
                case DATA_PORTAL_3_CLOSED:
                    return _closedPortals.test(type - DATA_PORTAL_1_CLOSED) ? 1 : 0;
                default:
                    return 0;
            }
        }

        void SetData(uint32 type, uint32 value) override
        {
            switch (type)
            {
                case DATA_WOE_COURTYARD_DOOR01:
                    // Peroth'arn passes the gate during his introduction
                    if (GameObject* door = GetGameObject(DATA_WOE_COURTYARD_DOOR01))
                        HandleGameObject(ObjectGuid::Empty, value != 0 || _courtyardGuardsDefeated, door);
                    break;
                case DATA_COURTYARD_INTRO_DONE:
                    _courtyardIntroDone = true;
                    MakeAttackable(_gateGuards);
                    SaveToDB();
                    break;
                case DATA_ILLIDAN_ESCORT_STARTED:
                    if (_escortStarted)
                        break;
                    _escortStarted = true;
                    for (GuidVector const& guards : _portalGuards)
                        MakeAttackable(guards);
                    UpdateDemonCount(true);
                    break;
                case DATA_PORTALS_CLOSED:
                    ClosePortal(value);
                    break;
                case DATA_BRONZE_DRAKES:
                    _events.ScheduleEvent(EVENT_BRONZE_DRAKES, 2s);
                    break;
                case DATA_LAZY_EYE_FAILED:
                    DoUpdateWorldState(WORLD_STATE_ID_LAZY_EYE_FAILED, value);
                    break;
                case DATA_VAROTHEN_SACRIFICED:
                    DoUpdateWorldState(WORLD_STATE_ID_THATS_NOT_CANON, value);
                    break;
                default:
                    break;
            }
        }

        void OnUnitDeath(Unit* unit) override
        {
            // Alurmi's Vessel archives the information of the fallen on its own
            auto archive = std::find_if(ArchiveSpells.begin(), ArchiveSpells.end(), [unit](ArchiveInfo const& info) { return info.CreatureEntry == unit->GetEntry(); });
            if (!unit->IsCreature() || archive == ArchiveSpells.end())
                return;

            for (MapReference const& ref : instance->GetPlayers())
            {
                Player* player = ref.GetSource();
                if (!player || player->GetQuestStatus(QUEST_DOCUMENTING_THE_TIMEWAYS) != QUEST_STATUS_INCOMPLETE || !player->HasItemCount(ITEM_ALURMIS_VESSEL))
                    continue;

                // The channel of the vessel must not interrupt a player who is casting
                if (!player->IsNonMeleeSpellCast(false))
                    player->CastSpell(unit, archive->VesselSpellId, true);
                else
                    unit->m_Events.AddEventAtOffset([unit, playerGuid = player->GetGUID(), spellId = archive->CreditSpellId]()
                    {
                        if (Player* target = ObjectAccessor::GetPlayer(*unit, playerGuid))
                            unit->CastSpell(target, spellId, true);
                    }, 1s);
            }
        }

        void Update(uint32 diff) override
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CHECK_COURTYARD:
                        CheckCourtyard();
                        if (GetBossState(BOSS_PEROTHARN) != DONE)
                            _events.Repeat(1s);
                        break;
                    case EVENT_MARCHING_DEMONS:
                        if (_closedPortals.all())
                            break;
                        if (_courtyardIntroDone && instance->HavePlayers())
                            SummonMarchingDemons();
                        _events.Repeat(1s);
                        break;
                    case EVENT_BRONZE_DRAKES:
                        for (uint32 i = 0; i < BronzeDrakeCount; ++i)
                            if (TempSummon* drake = instance->SummonCreature(NPC_BRONZE_DRAKE, BronzeDrakePosition))
                                if (drake->IsAIEnabled())
                                    drake->AI()->SetData(DATA_BRONZE_DRAKES, i);
                        break;
                    default:
                        break;
                }
            }
        }

    private:
        static std::size_t GetNearestPortal(Creature const* creature)
        {
            std::size_t nearestPortal = 0;
            float nearestDistance = std::numeric_limits<float>::max();
            for (std::size_t i = 0; i < LegionPortals.size(); ++i)
            {
                float distance = std::min(creature->GetExactDist2d(LegionPortals[i].FocusPosition), creature->GetExactDist2d(LegionPortals[i].PortalPosition));
                if (distance < nearestDistance)
                {
                    nearestDistance = distance;
                    nearestPortal = i;
                }
            }

            return nearestPortal;
        }

        bool HasAliveCreature(GuidVector const& guids) const
        {
            return std::any_of(guids.begin(), guids.end(), [this](ObjectGuid const& guid)
            {
                Creature* creature = instance->GetCreature(guid);
                return creature && creature->IsAlive();
            });
        }

        void MakeAttackable(GuidVector const& guids)
        {
            for (ObjectGuid const& guid : guids)
                if (Creature* creature = instance->GetCreature(guid))
                    creature->SetImmuneToAll(false);
        }

        void CheckCourtyard()
        {
            if (_courtyardIntroDone && !_courtyardGuardsDefeated && !HasAliveCreature(_gateGuards))
            {
                _courtyardGuardsDefeated = true;
                if (GameObject* door = GetGameObject(DATA_WOE_COURTYARD_DOOR01))
                    HandleGameObject(ObjectGuid::Empty, true, door);
                SaveToDB();
            }

            if (!_escortStarted || _closedPortals.all())
                return;

            // The energy focus of a portal can be used after its guards have been defeated
            for (std::size_t i = 0; i < LegionPortals.size(); ++i)
                if (!_closedPortals.test(i) && !HasAliveCreature(_portalGuards[i]))
                    if (GameObject* focus = instance->GetGameObject(_portalFocuses[i]))
                        focus->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED);

            UpdateDemonCount(true);
        }

        // Demons leave the palace for the open portals until the last of them has been closed
        void SummonMarchingDemons()
        {
            _marchingPortal = (_marchingPortal + 1) % PortalCount;
            if (_closedPortals.test(_marchingPortal))
                return;

            for (uint8 i = 0; i < 2 && _marchingDemons.size() < MaxMarchingDemons; ++i)
            {
                SummonCreatureExtraArgs summonArgs;
                summonArgs.SetSummonDuration(60 * IN_MILLISECONDS);
                TempSummon* demon = instance->SummonCreature(NPC_MARCHING_LEGION_DEMON, MarchingDemonPosition, summonArgs);
                if (!demon)
                    return;

                _marchingDemons.insert(demon->GetGUID());
                if (demon->IsAIEnabled())
                    demon->AI()->DoAction(ACTION_MARCH_TO_PORTAL_1 + int32(_marchingPortal));
            }
        }

        void ClosePortal(uint32 portalIndex)
        {
            if (portalIndex >= PortalCount || _closedPortals.test(portalIndex))
                return;

            _closedPortals.set(portalIndex);
            SaveToDB();

            // Quest 30099 - In Unending Numbers
            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    player->KilledMonsterCredit(LegionPortals[portalIndex].CreditEntry);

            if (GameObject* focus = instance->GetGameObject(_portalFocuses[portalIndex]))
                focus->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED);

            for (ObjectGuid const& guid : _portalVisuals[portalIndex])
                if (Creature* visual = instance->GetCreature(guid))
                    visual->DespawnOrUnsummon(2s, 7 * 24h);

            if (Creature* illidan = GetCreature(DATA_ILLIDAN_COURTYARD))
                if (illidan->IsAIEnabled())
                    illidan->AI()->DoAction(ACTION_PORTAL_CLOSED);

            if (_closedPortals.all())
            {
                UpdateDemonCount(false);
                if (Creature* perotharn = GetCreature(BOSS_PEROTHARN))
                    if (perotharn->IsAIEnabled())
                        perotharn->AI()->DoAction(ACTION_PORTALS_CLOSED);
            }
        }

        void UpdateDemonCount(bool show)
        {
            DoUpdateWorldState(WORLD_STATE_ID_SHOW_DEMONS_IN_COURTYARD, show ? 1 : 0);
            if (!show)
                return;

            DoUpdateWorldState(WORLD_STATE_ID_DEMONS_IN_COURTYARD, uint32(std::count_if(_demons.begin(), _demons.end(), [this](ObjectGuid const& guid)
            {
                Creature* demon = instance->GetCreature(guid);
                return demon && demon->IsAlive();
            })));
        }

        EventMap _events;
        GuidVector _demons;
        GuidVector _gateGuards;
        std::array<GuidVector, PortalCount> _portalGuards;
        std::array<GuidVector, PortalCount> _portalVisuals;
        std::array<ObjectGuid, PortalCount> _portalFocuses;
        std::bitset<PortalCount> _closedPortals;
        GuidUnorderedSet _marchingDemons;
        std::size_t _marchingPortal = 0;
        bool _courtyardIntroDone;
        bool _courtyardGuardsDefeated;
        bool _escortStarted;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_well_of_eternity_InstanceMapScript(map);
    }
};
}

void AddSC_instance_well_of_eternity()
{
    using namespace WellOfEternity;
    new instance_well_of_eternity();
}
