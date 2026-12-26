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
#include "Containers.h"
#include "CreatureData.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ScriptedCreature.h"
#include "MotionMaster.h"
#include "zulaman.h"
#include <array>
#include <bitset>
#include <unordered_map>

namespace ZulAman
{
ObjectData const creatureData[] =
{
    { BOSS_AKILZON,                     DATA_ALKILZON                   },
    { BOSS_NALORAKK,                    DATA_NALORAKK                   },
    { BOSS_JANALAI,                     DATA_JANALAI                    },
    { BOSS_HALAZZI,                     DATA_HALAZZI                    },
    { BOSS_HEXLORD_MALACRASS,           DATA_HEXLORD_MALACRASS          },
    { BOSS_DAAKARA,                     DATA_DAAKARA                    },
    { NPC_VOLJIN,                       DATA_VOLJIN                     },
    { NPC_HEXLORD_MALACRASS_TRIGGER,    DATA_HEXLORD_MALACRASS_TRIGGER  },
    { 0,                                0                               } // END
};

ObjectData const gameobjectData[] =
{
    { GO_STRANGE_GONG,                  DATA_STRANGE_GONG               },
    { GO_MASSIVE_GATE,                  DATA_MASSIVE_GATE               },
    { 0,                                0                               } // END
};

DoorData const doorData[] =
{
    { GO_DOODAD_ZULAMAN_WIND_DOOR,      DATA_ALKILZON,          DOOR_TYPE_ROOM      },
    { GO_LYNX_TEMPLE_ENTRANCE,          DATA_HALAZZI,           DOOR_TYPE_ROOM      },
    { GO_LYNX_TEMPLE_EXIT,              DATA_HALAZZI,           DOOR_TYPE_PASSAGE   },
    { GO_WOODEN_DOOR,                   DATA_HEXLORD_MALACRASS, DOOR_TYPE_PASSAGE   },
    { GO_DOODAD_ZULAMAN_FIRE_DOOR,      DATA_DAAKARA,           DOOR_TYPE_ROOM      },
    { 0,                                0,                      DOOR_TYPE_ROOM      } // END
};

enum HexlordMalacrassTriggerTexts
{
    SAY_SPEEDRUN_STARTED    = 0,
    SAY_SPEEDRUN_COMPLETED  = 2
};

enum DaakaraTexts
{
    SAY_DAAKARA_INTRO       = 0
};

// While the group is on its way the bosses mock it from time to time
struct BossTaunt
{
    uint32 BossId;
    uint32 SpeakerId;
    uint8 TextGroupId;
};

std::array<BossTaunt, 5> const BossTaunts =
{{
    { DATA_ALKILZON,            DATA_ALKILZON,                  5   },
    { DATA_NALORAKK,            DATA_NALORAKK,                  12  },
    { DATA_JANALAI,             DATA_JANALAI,                   0   },
    { DATA_HALAZZI,             DATA_HALAZZI,                   6   },
    { DATA_HEXLORD_MALACRASS,   DATA_HEXLORD_MALACRASS_TRIGGER, 1   }
}};

Seconds constexpr BOSS_TAUNT_INTERVAL = 190s;

// The prisoners next to the first four bosses can be saved while the timed run is active
struct PrisonerData
{
    uint32 BossId;
    uint32 CageEntry;
    uint32 ChestEntry;
};

PrisonerData const Prisoners[] =
{
    { DATA_ALKILZON,    GO_BAKKALZUS_CAGE,  GO_BAKKALZUS_SATCHEL    },
    { DATA_NALORAKK,    GO_HAZLEKS_CAGE,    GO_HAZLEKS_TRUNK        },
    { DATA_JANALAI,     GO_NORKANIS_CAGE,   GO_NORKANIS_PACKAGE     },
    { DATA_HALAZZI,     GO_KASHAS_CAGE,     GO_KASHAS_BAG           }
};

uint8 constexpr SPEEDRUN_EXTENDING_KILLS = 2;
uint32 constexpr SPEEDRUN_EXTENSION_MINUTES = 5;
uint32 constexpr SPELL_BEAR_MOUNT_ACHIEVEMENT = 100938;

Position const AmanishiGuardianDistanceCheckPos = { 120.223f, 1585.766f, 43.43f  };
Position const AmanishiSavageDistanceCheckPos   = { 122.176f, 1528.203f, 21.233f };

// Hex Lord Malacrass can be reached after two of the four avatars
uint8 constexpr HEXLORD_ENTRANCE_KILLS = 2;

class instance_zulaman : public InstanceMapScript
{
public:
    instance_zulaman() : InstanceMapScript(ZulAmanScriptName, 568) { }

    struct instance_zulaman_InstanceScript : public InstanceScript
    {
        instance_zulaman_InstanceScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadObjectData(creatureData, gameobjectData);
            LoadDoorData(doorData);
            _remainingSpeedRunTime = 0;
            _savagesAtGateTriggered = false;
            _speedRunState = NOT_STARTED;
            _savedPrisoners = 0;

            std::vector<uint32> minions(std::begin(MalacrassMinions), std::end(MalacrassMinions));
            Trinity::Containers::RandomShuffle(minions);
            _malacrassMinions = { minions[0], minions[1] };
        }

        uint32 GetCreatureEntry(ObjectGuid::LowType /*guidLow*/, CreatureData const* data) override
        {
            switch (data->id)
            {
                case NPC_ALYSON_ANTILLE:
                    return _malacrassMinions[0];
                case NPC_DARKHEART:
                    return _malacrassMinions[1];
                default:
                    return data->id;
            }
        }

        void Load(char const* data) override
        {
            InstanceScript::Load(data);

            // If players enter the instance after a soft-reset, the speedrun is failed
            if (_speedRunState == IN_PROGRESS)
                _speedRunState = FAIL;
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_AMANISHI_GUARDIAN:
                    if (creature->GetExactDist2d(AmanishiGuardianDistanceCheckPos) < 30.0f)
                        _amanishiGuardianGUIDs.push_back(creature->GetGUID());
                    break;
                case NPC_AMANISHI_SAVAGE:
                    if (creature->GetExactDist2d(AmanishiSavageDistanceCheckPos) < 100.0f)
                        _amanishiSavageGUIDs.push_back(creature->GetGUID());
                    break;
                case NPC_AMANI_DRAGONHAWK_HATCHLING:
                    if (Creature* janalai = GetCreature(DATA_JANALAI))
                        if (janalai->IsAIEnabled())
                            janalai->AI()->JustSummoned(creature);
                    break;
                default:
                    break;
            }
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            switch (go->GetEntry())
            {
                case GO_MASSIVE_GATE:
                    if (_speedRunState != NOT_STARTED)
                        go->SetGoState(GO_STATE_ACTIVE);
                    break;
                case GO_HAZLEKS_CAGE:
                case GO_BAKKALZUS_CAGE:
                case GO_NORKANIS_CAGE:
                case GO_KASHAS_CAGE:
                case GO_HAZLEKS_TRUNK:
                case GO_NORKANIS_PACKAGE:
                case GO_KASHAS_BAG:
                case GO_BAKKALZUS_SATCHEL:
                    _prisonerObjectGUIDs[go->GetEntry()] = go->GetGUID();
                    for (std::size_t i = 0; i < std::size(Prisoners); ++i)
                        if ((_savedPrisoners & (1 << i)) && (Prisoners[i].CageEntry == go->GetEntry() || Prisoners[i].ChestEntry == go->GetEntry()))
                            UnlockPrisonerObject(go);
                    break;
                case GO_HEXLORD_ENTRANCE:
                    _hexlordEntranceGUID = go->GetGUID();
                    go->SetGoState(CanEnterHexlordRoom() ? GO_STATE_ACTIVE : GO_STATE_READY);
                    break;
                default:
                    break;
            }
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case DATA_ZULAMAN_SPEEDRUN_STATE:
                    if (data == IN_PROGRESS)
                    {
                        _remainingSpeedRunTime = 15;
                        _speedRunState = IN_PROGRESS;

                        if (Creature* trigger = GetCreature(DATA_HEXLORD_MALACRASS_TRIGGER))
                            if (trigger->IsAIEnabled())
                                trigger->AI()->Talk(SAY_SPEEDRUN_STARTED);

                        DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER_ENABLED, 1);
                        DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER, _remainingSpeedRunTime);
                        events.ScheduleEvent(EVENT_UPDATE_SPEED_RUN_TIMER, 1min);
                        events.ScheduleEvent(EVENT_BOSS_TAUNT, BOSS_TAUNT_INTERVAL);
                        SaveToDB();
                    }
                    break;
                case DATA_TRIGGER_AMANISHI_GUARDIANS:
                    for (ObjectGuid guid : _amanishiGuardianGUIDs)
                    {
                        if (Creature* guardian = instance->GetCreature(guid))
                            if (guardian->IsAIEnabled())
                                guardian->AI()->DoAction(ACTION_ALERT_AMANISHI_GUARDIANS);
                    }
                    break;
                case DATA_TRIGGER_AMANISHI_SAVAGES:
                    if (_savagesAtGateTriggered)
                        return;
                    for (ObjectGuid guid : _amanishiSavageGUIDs)
                    {
                        if (Creature* savage = instance->GetCreature(guid))
                            savage->GetMotionMaster()->MovePath(savage->GetSpawnId() * 10, false);
                    }
                    _savagesAtGateTriggered = true;
                    break;
                default:
                    break;
            }
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_ZULAMAN_SPEEDRUN_STATE:
                    return _speedRunState;
                default:
                    break;
            }

            return 0;
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (state == DONE && _speedRunState == IN_PROGRESS)
            {
                SavePrisoner(type);
                if (_speedRunState == DONE)
                    events.ScheduleEvent(EVENT_SPEED_RUN_COMPLETED, 20s);
            }

            // Daakara speaks while the group is leaving the room of the hex lord
            if (type == DATA_HEXLORD_MALACRASS && state == DONE)
                events.ScheduleEvent(EVENT_DAAKARA_INTRO, 8s);

            if (CanEnterHexlordRoom())
                if (GameObject* entrance = instance->GetGameObject(_hexlordEntranceGUID))
                    entrance->SetGoState(GO_STATE_ACTIVE);

            return true;
        }

        bool CanEnterHexlordRoom() const
        {
            uint8 defeatedAvatars = 0;
            for (PrisonerData const& prisoner : Prisoners)
                if (GetBossState(prisoner.BossId) == DONE)
                    ++defeatedAvatars;

            return defeatedAvatars >= HEXLORD_ENTRANCE_KILLS;
        }

        void UnlockPrisonerObject(GameObject* go)
        {
            if (go->GetGoType() == GAMEOBJECT_TYPE_CHEST)
                go->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED | GO_FLAG_NOT_SELECTABLE);
            else
                go->SetGoState(GO_STATE_ACTIVE);
        }

        void SavePrisoner(uint32 bossId)
        {
            for (std::size_t i = 0; i < std::size(Prisoners); ++i)
            {
                if (Prisoners[i].BossId != bossId || (_savedPrisoners & (1 << i)))
                    continue;

                _savedPrisoners |= 1 << i;

                for (uint32 entry : { Prisoners[i].CageEntry, Prisoners[i].ChestEntry })
                    if (GameObject* go = instance->GetGameObject(_prisonerObjectGUIDs[entry]))
                        UnlockPrisonerObject(go);

                std::size_t const savedCount = std::bitset<32>(_savedPrisoners).count();
                if (savedCount == std::size(Prisoners))
                {
                    // All prisoners have been saved in time
                    _speedRunState = DONE;
                    events.CancelEvent(EVENT_UPDATE_SPEED_RUN_TIMER);
                    DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER_ENABLED, 0);
                    DoCastSpellOnPlayers(SPELL_BEAR_MOUNT_ACHIEVEMENT);
                }
                else if (savedCount <= SPEEDRUN_EXTENDING_KILLS)
                {
                    _remainingSpeedRunTime += SPEEDRUN_EXTENSION_MINUTES;
                    DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER, _remainingSpeedRunTime);
                }

                SaveToDB();
                break;
            }
        }

        void ProcessEvent(WorldObject* /*obj*/, uint32 eventId, WorldObject* /*invoker*/) override
        {
            switch (eventId)
            {
                case EVENT_RIUAL_OF_POWER:
                    if (Creature* voljin = GetCreature(DATA_VOLJIN))
                        if (voljin->IsAIEnabled())
                            voljin->AI()->DoAction(ACTION_OPEN_MASSIVE_GATES);
                    break;
                default:
                    break;
            }
        }

        void Update(uint32 diff) override
        {
            if (events.Empty())
                return;

            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_UPDATE_SPEED_RUN_TIMER:
                        _remainingSpeedRunTime--;
                        DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER, _remainingSpeedRunTime);
                        if (_remainingSpeedRunTime)
                            events.Repeat(1min);
                        else
                        {
                            DoUpdateWorldState(WORLD_STATE_ZULAMAN_TIMER_ENABLED, 0);
                            _speedRunState = FAIL;
                        }
                        SaveToDB();
                        break;
                    case EVENT_SPEED_RUN_COMPLETED:
                        if (Creature* trigger = GetCreature(DATA_HEXLORD_MALACRASS_TRIGGER))
                            if (trigger->IsAIEnabled())
                                trigger->AI()->Talk(SAY_SPEEDRUN_COMPLETED);
                        break;
                    case EVENT_DAAKARA_INTRO:
                        if (Creature* daakara = GetCreature(DATA_DAAKARA))
                            if (daakara->IsAlive() && daakara->IsAIEnabled() && !daakara->IsEngaged())
                                daakara->AI()->Talk(SAY_DAAKARA_INTRO);
                        break;
                    case EVENT_BOSS_TAUNT:
                        TauntPlayers();
                        events.Repeat(BOSS_TAUNT_INTERVAL);
                        break;
                    default:
                        break;
                }
            }
        }

        void TauntPlayers()
        {
            // Nobody speaks when the chosen one is dead or busy
            BossTaunt const& taunt = Trinity::Containers::SelectRandomContainerElement(BossTaunts);
            EncounterState const state = GetBossState(taunt.BossId);
            if (state == DONE || state == IN_PROGRESS)
                return;

            if (Creature* speaker = GetCreature(taunt.SpeakerId))
                if (speaker->IsAlive() && speaker->IsAIEnabled())
                    speaker->AI()->Talk(taunt.TextGroupId);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << _speedRunState << ' '
                << _remainingSpeedRunTime << ' '
                << _savedPrisoners;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            data >> _speedRunState;
            data >> _remainingSpeedRunTime;
            data >> _savedPrisoners;

            if (_speedRunState != NOT_STARTED)
                events.RescheduleEvent(EVENT_BOSS_TAUNT, BOSS_TAUNT_INTERVAL);
        }

    protected:
        EventMap events;
        GuidVector _amanishiGuardianGUIDs;
        GuidVector _amanishiSavageGUIDs;
        uint32 _remainingSpeedRunTime;
        uint32 _speedRunState;
        uint32 _savedPrisoners;
        std::array<uint32, 2> _malacrassMinions;
        std::unordered_map<uint32, ObjectGuid> _prisonerObjectGUIDs;
        ObjectGuid _hexlordEntranceGUID;
        bool _savagesAtGateTriggered;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_zulaman_InstanceScript(map);
    }
};
}

void AddSC_instance_zulaman()
{
    using namespace ZulAman;
    new instance_zulaman();
}
