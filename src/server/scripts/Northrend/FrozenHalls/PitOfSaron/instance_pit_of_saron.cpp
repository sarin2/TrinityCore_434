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
#include "InstanceScript.h"
#include "Map.h"
#include "pit_of_saron.h"
#include "Player.h"
#include "TemporarySummon.h"

namespace PitOfSaron
{
// positions for Martin Victus (37591) and Gorkun Ironskull (37592)
Position const SlaveLeaderPos  = {689.7158f, -104.8736f, 513.7360f, 0.0f};
// position for Jaina and Sylvanas
Position const EventLeaderPos2 = {1054.368f, 107.14620f, 628.4467f, 0.0f};
// the freed slaves hold the exit of the cavern while the group fights Tyrannus, their leader comes first
Position const FreedSlavePos[] =
{
    { 1056.5f, 121.5f, 628.7f, 4.9f },
    { 1047.2f, 110.9f, 628.3f, 5.3f },
    { 1051.0f, 111.2f, 628.3f, 5.2f },
    { 1054.9f, 110.2f, 628.5f, 5.1f },
    { 1058.2f, 111.5f, 628.6f, 5.0f },
    { 1063.1f, 114.2f, 628.7f, 4.8f },
    { 1067.8f, 117.0f, 628.5f, 4.6f },
    { 1048.1f, 114.7f, 628.2f, 5.3f },
    { 1054.2f, 114.2f, 628.2f, 5.1f },
    { 1058.3f, 114.9f, 628.3f, 5.0f },
    { 1063.4f, 118.1f, 628.2f, 4.8f },
    { 1071.4f, 120.3f, 628.7f, 4.6f },
    { 1052.0f, 118.6f, 628.2f, 5.2f }
};
uint32 const FreedSlaveEntries[] = { NPC_FREED_SLAVE_1_HORDE, NPC_FREED_SLAVE_2_HORDE, NPC_FREED_SLAVE_3_HORDE };
uint32 const FreedSlaveEntriesAlliance[] = { NPC_FREED_SLAVE_1_ALLIANCE, NPC_FREED_SLAVE_2_ALLIANCE, NPC_FREED_SLAVE_3_ALLIANCE };

enum SlaveLeaderYells
{
    SAY_FORGEMASTER_DEAD    = 3
};

DoorData const Doors[] =
{
    { GO_ICE_WALL,                       DATA_GARFROST,  DOOR_TYPE_PASSAGE },
    { GO_ICE_WALL,                       DATA_ICK,       DOOR_TYPE_PASSAGE },
    { GO_HALLS_OF_REFLECTION_PORTCULLIS, DATA_TYRANNUS,  DOOR_TYPE_PASSAGE },
    { 0,                                 0,              DOOR_TYPE_ROOM    } // END
};

class instance_pit_of_saron : public InstanceMapScript
{
    public:
        instance_pit_of_saron() : InstanceMapScript(PoSScriptName, 658) { }

        struct instance_pit_of_saron_InstanceScript : public InstanceScript
        {
            instance_pit_of_saron_InstanceScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(Doors);
                _teamInInstance = 0;
                _cavernActive = 0;
                _shardsHit = 0;
                _cavernEndReached = false;
                _cavernCleared = false;
                _freedSlavesArrived = false;
            }

            void OnPlayerEnter(Player* player) override
            {
                if (!_teamInInstance)
                    _teamInInstance = player->GetTeam();
            }

            void OnCreatureCreate(Creature* creature) override
            {
                if (!_teamInInstance)
                {
                    Map::PlayerList const& players = instance->GetPlayers();
                    if (!players.isEmpty())
                        if (Player* player = players.begin()->GetSource())
                            _teamInInstance = player->GetTeam();
                }

                switch (creature->GetEntry())
                {
                    case NPC_GARFROST:
                        _garfrostGUID = creature->GetGUID();
                        break;
                    case NPC_KRICK:
                        _krickGUID = creature->GetGUID();
                        break;
                    case NPC_ICK:
                        _ickGUID = creature->GetGUID();
                        break;
                    case NPC_TYRANNUS:
                        _tyrannusGUID = creature->GetGUID();
                        break;
                    case NPC_RIMEFANG:
                        _rimefangGUID = creature->GetGUID();
                        break;
                    case NPC_TYRANNUS_EVENTS:
                        // one of the two spawns hovers at the entrance, the other one patrols above the quarry
                        if (creature->GetPositionX() < 600.0f)
                            _tyrannusOpeningGUID = creature->GetGUID();
                        else
                            _tyrannusEventGUID = creature->GetGUID();
                        break;
                    case NPC_MARTIN_VICTUS_2:
                    case NPC_GORKUN_IRONSKULL_1:
                        _slaveLeaderGUID = creature->GetGUID();
                        break;
                    case NPC_CAVERN_EVENT_TRIGGER:
                        _cavernstriggersVector.push_back(creature->GetGUID());
                        break;
                    case NPC_WRATHBONE_SORCERER:
                        _cavernGuardGUIDs.push_back(creature->GetGUID());
                        break;
                    case NPC_SYLVANAS_PART1:
                    case NPC_SYLVANAS_PART2:
                    case NPC_JAINA_PART1:
                    case NPC_JAINA_PART2:
                        _jainaOrSylvanas1GUID = creature->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (unit->GetEntry() == NPC_WRATHBONE_SORCERER)
                    CheckCavernCleared();
            }

            uint32 GetCreatureEntry(ObjectGuid::LowType /*guidLow*/, CreatureData const* data) override
            {
                uint32 entry = data->id;
                switch (entry)
                {
                    case NPC_SYLVANAS_PART1:
                        return _teamInInstance == ALLIANCE ? NPC_JAINA_PART1 : NPC_SYLVANAS_PART1;
                    case NPC_SYLVANAS_PART2:
                        return _teamInInstance == ALLIANCE ? NPC_JAINA_PART2 : NPC_SYLVANAS_PART2;
                    case NPC_KILARA:
                        return _teamInInstance == ALLIANCE ? NPC_ELANDRA : NPC_KILARA;
                    case NPC_KORALEN:
                        return _teamInInstance == ALLIANCE ? NPC_KORLAEN : NPC_KORALEN;
                    case NPC_CHAMPION_1_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_CHAMPION_1_ALLIANCE : NPC_CHAMPION_1_HORDE;
                    case NPC_CHAMPION_2_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_CHAMPION_2_ALLIANCE : NPC_CHAMPION_2_HORDE;
                    case NPC_CHAMPION_3_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_CHAMPION_2_ALLIANCE : NPC_CHAMPION_3_HORDE;
                    case NPC_HORDE_SLAVE_1:
                        return _teamInInstance == ALLIANCE ? NPC_ALLIANCE_SLAVE_1 : NPC_HORDE_SLAVE_1;
                    case NPC_HORDE_SLAVE_2:
                        return _teamInInstance == ALLIANCE ? NPC_ALLIANCE_SLAVE_2 : NPC_HORDE_SLAVE_2;
                    case NPC_HORDE_SLAVE_3:
                        return _teamInInstance == ALLIANCE ? NPC_ALLIANCE_SLAVE_3 : NPC_HORDE_SLAVE_3;
                    case NPC_HORDE_SLAVE_4:
                        return _teamInInstance == ALLIANCE ? NPC_ALLIANCE_SLAVE_4 : NPC_HORDE_SLAVE_4;
                    case NPC_FREED_SLAVE_1_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_FREED_SLAVE_1_ALLIANCE : NPC_FREED_SLAVE_1_HORDE;
                    case NPC_FREED_SLAVE_2_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_FREED_SLAVE_2_ALLIANCE : NPC_FREED_SLAVE_2_HORDE;
                    case NPC_FREED_SLAVE_3_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_FREED_SLAVE_3_ALLIANCE : NPC_FREED_SLAVE_3_HORDE;
                    case NPC_RESCUED_SLAVE_HORDE:
                        return _teamInInstance == ALLIANCE ? NPC_RESCUED_SLAVE_ALLIANCE : NPC_RESCUED_SLAVE_HORDE;
                    default:
                        return entry;
                }
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                switch (go->GetEntry())
                {
                    case GO_ICE_WALL:
                    case GO_HALLS_OF_REFLECTION_PORTCULLIS:
                        AddDoor(go, true);
                        break;
                }
            }

            void OnGameObjectRemove(GameObject* go) override
            {
                switch (go->GetEntry())
                {
                    case GO_ICE_WALL:
                    case GO_HALLS_OF_REFLECTION_PORTCULLIS:
                        AddDoor(go, false);
                        break;
                }
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_GARFROST:
                        if (state == DONE)
                        {
                            if (Creature* summoner = instance->GetCreature(_garfrostGUID))
                            {
                                if (Creature* leader = summoner->SummonCreature(_teamInInstance == ALLIANCE ? NPC_MARTIN_VICTUS_1 : NPC_GORKUN_IRONSKULL_2, SlaveLeaderPos, TEMPSUMMON_MANUAL_DESPAWN))
                                    leader->m_Events.AddEventAtOffset([leader]() { leader->AI()->Talk(SAY_FORGEMASTER_DEAD); }, 11s);
                            }
                        }
                        break;
                    case DATA_TYRANNUS:
                        if (state == DONE)
                        {
                            if (Creature* summoner = instance->GetCreature(_tyrannusGUID))
                            {
                                if (_teamInInstance == ALLIANCE)
                                    summoner->SummonCreature(NPC_JAINA_PART2, EventLeaderPos2, TEMPSUMMON_MANUAL_DESPAWN);
                                else
                                    summoner->SummonCreature(NPC_SYLVANAS_PART2, EventLeaderPos2, TEMPSUMMON_MANUAL_DESPAWN);
                            }
                        }
                        break;
                    default:
                        break;
                }

                return true;
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_TEAM_IN_INSTANCE:
                        return _teamInInstance;
                    case DATA_ICE_SHARDS_HIT:
                        return _shardsHit;
                    case DATA_CAVERN_ACTIVE:
                        return _cavernActive;
                    default:
                        break;
                }

                return 0;
            }

            void SetData(uint32 type, uint32 data) override
            {
                switch (type)
                {
                    case DATA_ICE_SHARDS_HIT:
                        if (_shardsHit == data)
                            break;

                        _shardsHit = data;
                        SaveToDB();
                        break;
                    case DATA_CAVERN_ACTIVE:
                        if (data)
                        {
                            _cavernActive = data;
                            if (!_cavernCleared)
                                HandleCavernEventTrigger(true);
                        }
                        else
                            HandleCavernEventTrigger(false);
                        break;
                    case DATA_CAVERN_END_REACHED:
                        _cavernEndReached = data != 0;
                        CheckCavernCleared();
                        break;
                    case DATA_FREED_SLAVES:
                        SummonFreedSlaves();
                        break;
                    default:
                        break;
                }
            }

            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_GARFROST:
                        return _garfrostGUID;
                    case DATA_KRICK:
                        return _krickGUID;
                    case DATA_ICK:
                        return _ickGUID;
                    case DATA_TYRANNUS:
                        return _tyrannusGUID;
                    case DATA_RIMEFANG:
                        return _rimefangGUID;
                    case DATA_TYRANNUS_EVENT:
                        return _tyrannusEventGUID;
                    case DATA_TYRANNUS_OPENING:
                        return _tyrannusOpeningGUID;
                    case DATA_SLAVE_LEADER:
                        return _slaveLeaderGUID;
                    case DATA_JAINA_SYLVANAS_1:
                        return _jainaOrSylvanas1GUID;
                    case DATA_JAINA_SYLVANAS_2:
                        return _jainaOrSylvanas2GUID;
                    default:
                        break;
                }

                return ObjectGuid::Empty;
            }

            // They stay when the group has to try it again
            void SummonFreedSlaves()
            {
                if (_freedSlavesArrived)
                    return;

                _freedSlavesArrived = true;
                bool const alliance = _teamInInstance == ALLIANCE;
                // their enemies are only for show, nobody shall draw them into the fight
                if (Creature* leader = instance->SummonCreature(alliance ? NPC_MARTIN_VICTUS_2 : NPC_GORKUN_IRONSKULL_1, FreedSlavePos[0]))
                    leader->SetReactState(REACT_PASSIVE);
                for (std::size_t i = 1; i < std::extent<decltype(FreedSlavePos)>::value; ++i)
                    if (Creature* slave = instance->SummonCreature(alliance ? FreedSlaveEntriesAlliance[i % 3] : FreedSlaveEntries[i % 3], FreedSlavePos[i]))
                    {
                        slave->SetReactState(REACT_PASSIVE);
                        slave->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY1H);
                    }
            }

            void HandleCavernEventTrigger(bool activate)
            {
                for (ObjectGuid guid : _cavernstriggersVector)
                    if (Creature* trigger = instance->GetCreature(guid))
                    {
                        if (activate)
                            trigger->m_Events.AddEvent(new ScheduledIcicleSummons(trigger), trigger->m_Events.CalculateTime(1000));
                        else
                            trigger->m_Events.KillAllEvents(false);
                    }
            }

            // The guards stay dead when the instance is loaded again, the result of the cavern must not be forgotten either
            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << uint32(_shardsHit) << ' ' << uint32(_cavernCleared ? 1 : 0);
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                // Both stay 0 for saves without these values
                uint32 shardsHit = 0, cavernCleared = 0;
                data >> shardsHit >> cavernCleared;
                _shardsHit = uint8(shardsHit);
                _cavernCleared = cavernCleared != 0;
            }

            // The icicles fall until somebody has reached the end of the cavern and its guards are dead
            void CheckCavernCleared()
            {
                if (!_cavernEndReached || _cavernCleared)
                    return;

                for (ObjectGuid guid : _cavernGuardGUIDs)
                    if (Creature* guard = instance->GetCreature(guid))
                        if (guard->IsAlive())
                            return;

                _cavernCleared = true;
                SaveToDB();
                HandleCavernEventTrigger(false);

                if (!_shardsHit)
                    DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_DONT_LOOK_UP_ACHIEV_CREDIT);
            }

        private:
            ObjectGuid _garfrostGUID;
            ObjectGuid _krickGUID;
            ObjectGuid _ickGUID;
            ObjectGuid _tyrannusGUID;
            ObjectGuid _rimefangGUID;

            ObjectGuid _tyrannusEventGUID;
            ObjectGuid _tyrannusOpeningGUID;
            ObjectGuid _slaveLeaderGUID;
            ObjectGuid _jainaOrSylvanas1GUID;
            ObjectGuid _jainaOrSylvanas2GUID;
            GuidVector _cavernstriggersVector;
            GuidVector _cavernGuardGUIDs;

            uint32 _teamInInstance;
            uint8 _shardsHit;
            uint8 _cavernActive;
            bool _cavernEndReached;
            bool _cavernCleared;
            bool _freedSlavesArrived;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_pit_of_saron_InstanceScript(map);
        }
};
}

void AddSC_instance_pit_of_saron()
{
    using namespace PitOfSaron;
    new instance_pit_of_saron();
}
