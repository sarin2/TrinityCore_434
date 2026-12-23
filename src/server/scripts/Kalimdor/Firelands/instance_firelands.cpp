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
#include "AreaBoundary.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "Containers.h"
#include "EventProcessor.h"
#include "firelands.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"

namespace Firelands
{
ObjectData const creatureData[] =
{
    { BOSS_BETHTILAC,                           DATA_BETHTILAC                          },
    { BOSS_SHANNOX,                             DATA_SHANNOX,                           },
    { BOSS_LORD_RHYOLITH,                       DATA_LORD_RHYOLITH                      },
    { BOSS_ALYSRAZOR,                           DATA_ALYSRAZOR                          },
    { BOSS_BALEROC,                             DATA_BALEROC                            },
    { BOSS_MAJORDOMO_STAGHELM,                  DATA_MAJORDOMO_STAGHELM                 },
    { BOSS_RAGNAROS,                            DATA_RAGNAROS                           },
    { NPC_MOVEMENT_CONTROLLER_LORD_RHYOLITH,    DATA_LORD_RHYOLITH_MOVEMENT_CONTROLLER  },
    { NPC_LEFT_FOOT,                            DATA_LEFT_FOOT                          },
    { NPC_RIGHT_FOOT,                           DATA_RIGHT_FOOT                         },
    { NPC_SULFURAS_SMASH_2,                     DATA_SULFURAS_SMASH                     },
    { NPC_SULFURAS_HAND_OF_RAGNAROS,            DATA_SULFURAS_HAND_OF_RAGNAROS          },
    { NPC_ARCHDRUID_HAMUUL_RUNETOTEM,           DATA_ARCHDRUID_HAMUUL_RUNETOTEM         },
    { NPC_DREADFLAME,                           DATA_DREADFLAME_CONTROLLER              },
    { NPC_CENARIUS,                             DATA_CENARIUS                           },
    { NPC_RIPLIMB,                              DATA_RIPLIMB                            },
    { NPC_RAGEFACE,                             DATA_RAGEFACE                           },
    { 0,                                        0,                                      } // END
};

ObjectData const gameObjectData[] =
{
    { GO_RAGNAROS_PLATFORM,     DATA_RAGNAROS_PLATFORM },
    { 0,                        0                       } // END
};

DoorData const doorData[] =
{
    { GO_LORD_RHYOLITH_BRIDGE,  DATA_LORD_RHYOLITH,         DOOR_TYPE_ROOM      },
    { GO_BETH_TILAC_DOOR,       DATA_BETHTILAC,             DOOR_TYPE_ROOM      },
    // Baleroc can only be reached once the four bosses of the outer ring are dead
    { GO_BALEROC_FIREWALL,      DATA_BETHTILAC,             DOOR_TYPE_PASSAGE   },
    { GO_BALEROC_FIREWALL,      DATA_LORD_RHYOLITH,         DOOR_TYPE_PASSAGE   },
    { GO_BALEROC_FIREWALL,      DATA_SHANNOX,               DOOR_TYPE_PASSAGE   },
    { GO_BALEROC_FIREWALL,      DATA_ALYSRAZOR,             DOOR_TYPE_PASSAGE   },
    { GO_BALEROC_FIREWALL,      DATA_BALEROC,               DOOR_TYPE_ROOM      },
    { GO_MAJORDOMO_FIREWALL,    DATA_MAJORDOMO_STAGHELM,    DOOR_TYPE_PASSAGE   },
    { GO_MAJORDOMO_EXIT_FIREWALL, DATA_MAJORDOMO_STAGHELM,  DOOR_TYPE_PASSAGE   },
    { GO_RAGNAROS_DOOR,         DATA_RAGNAROS,              DOOR_TYPE_ROOM      },
    { 0,                        0,                          DOOR_TYPE_ROOM      }, //END
};

enum Spells
{
    SPELL_MAGMA = 108773
};

BossBoundaryData const boundaries =
{
    { DATA_LORD_RHYOLITH,  new CircleBoundary(Position(-371.577393f, -318.680725f), 60.f) }
};

enum BridgeFormingWallSpawnIds
{
    // Invisible walls on the slopes towards Lord Rhyolith
    SPAWN_ID_RHYOLITH_SLOPE_WALL_1  = 200177,
    SPAWN_ID_RHYOLITH_SLOPE_WALL_2  = 200178,
    // Invisible wall in front of the Sulfuron Bridge
    SPAWN_ID_SULFURON_BRIDGE_WALL   = 200174
};

enum FirelandsMisc
{
    // Shannox starts hunting the raid after this many trash creatures have been slain
    SHANNOX_REQUIRED_TRASH_KILLS    = 15,

    // The Sulfuron Bridge is a destructible building whose "destroyed" state is the completely formed bridge
    SULFURON_BRIDGE_FORMED_FLAGS    = 0x00100000 /*map object*/ | GO_FLAG_DESTROYED | GO_FLAG_NODESPAWN
};

class DelayedAttackStartEvent : public BasicEvent
{
public:
    DelayedAttackStartEvent(Creature* owner) : _owner(owner) {}

    bool Execute(uint64 /*e_time*/, uint32 /*p_time*/) override
    {
        _owner->AI()->DoZoneInCombat(_owner);
        return true;
    }

private:
    Creature* _owner;
};

enum MajordomoStaghelmActions
{
    ACTION_BALEROC_DIED             = 2, // Action 0 and 1 used by encounter
    ACTION_DRUID_OF_THE_FLAME_DIED  = 3
};

enum ShannoxActions
{
    ACTION_START_HUNT               = 1
};

enum Events
{
    EVENT_RESPAWN_MAJORDOMO_STAGHELM = 1,
    EVENT_FORM_SULFURON_BRIDGE,
    EVENT_START_SHANNOX_HUNT
};

Position const MajordomoStaghelmSpawnPosition   = { 570.2274f, -61.82986f,  90.42272f, 3.1415927f };
Position const MajordomoStaghelmRespawnPosition = { 523.4965f, -61.987846f, 83.94701f, 3.1415927f };
Position const ShannoxSpawnPosition             = { 47.88f,    -66.98f,     53.73f,    3.1415927f };

class instance_firelands : public InstanceMapScript
{
    public:
        instance_firelands() : InstanceMapScript(FirelandsScriptName, 720) { }

        struct instance_firelands_InstanceScript : public InstanceScript
        {
            instance_firelands_InstanceScript(InstanceMap* map) : InstanceScript(map), _firstRagnarosSpawn(true), _slainTrashCount(0), _shannoxHunting(false), _alysrazorIntroStarted(false)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadObjectData(creatureData, gameObjectData);
                LoadDoorData(doorData);
                LoadBossBoundaries(boundaries);
            }

            void Create() override
            {
                InstanceScript::Create();
                instance->SummonCreature(BOSS_MAJORDOMO_STAGHELM, MajordomoStaghelmSpawnPosition);
            }

            void Load(char const* data) override
            {
                InstanceScript::Load(data);
                if (GetBossState(DATA_MAJORDOMO_STAGHELM) != DONE)
                    instance->SummonCreature(BOSS_MAJORDOMO_STAGHELM, MajordomoStaghelmSpawnPosition);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                switch (creature->GetEntry())
                {
                    case NPC_SMOULDERING_HATCHLING:
                        // Cannot directly start attacking here as the creature is not yet on map
                        creature->m_Events.AddEvent(new DelayedAttackStartEvent(creature), creature->m_Events.CalculateTime(500));
                        break;
                    case NPC_SULFURAS_SMASH_1:
                    case NPC_LAVA_WAVE:
                    case NPC_SULFURAS_HAND_OF_RAGNAROS:
                    case NPC_MOLTEN_ELEMENTAL:
                    case NPC_BLAZING_HEAT:
                    case NPC_ENTRAPPING_ROOTS:
                    case NPC_CLOUDBURST:
                    case NPC_BREADTH_OF_FROST:
                        if (Creature* ragnaros = GetCreature(DATA_RAGNAROS))
                            if (CreatureAI* ai = ragnaros->AI())
                                ai->JustSummoned(creature);
                        break;
                    case NPC_SPLITTING_BLOW:
                        _splittingBlowGUIDs.push_back(creature->GetGUID());
                        break;
                    case NPC_MAGMA:
                        _magmaGUIDs.push_back(creature->GetGUID());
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
                    case GO_SULFURON_BRIDGE:
                        _sulfuronBridgeGUID = go->GetGUID();
                        if (GetBossState(DATA_BALEROC) == DONE)
                            FormSulfuronBridge(go);
                        break;
                    case GO_BRIDGE_FORMING_WALL:
                        switch (go->GetSpawnId())
                        {
                            case SPAWN_ID_RHYOLITH_SLOPE_WALL_1:
                            case SPAWN_ID_RHYOLITH_SLOPE_WALL_2:
                                go->SetGoState(GO_STATE_ACTIVE);
                                break;
                            case SPAWN_ID_SULFURON_BRIDGE_WALL:
                                _sulfuronBridgeWallGUID = go->GetGUID();
                                if (GetBossState(DATA_BALEROC) == DONE)
                                    go->SetGoState(GO_STATE_ACTIVE);
                                break;
                            default:
                                break;
                        }
                        break;
                    default:
                        break;
                }
            }

            void FormSulfuronBridge(GameObject* bridge)
            {
                bridge->SetUInt32Value(GAMEOBJECT_FLAGS, SULFURON_BRIDGE_FORMED_FLAGS);
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (!unit->IsCreature())
                    return;

                if (!_shannoxHunting && unit->ToCreature()->GetSpawnId() && unit->ToCreature()->isElite() && !unit->ToCreature()->IsDungeonBoss())
                    if (++_slainTrashCount >= SHANNOX_REQUIRED_TRASH_KILLS)
                        StartShannoxHunt();

                switch (unit->GetEntry())
                {
                    case NPC_DRUID_OF_THE_FLAME:
                        if (Creature* majordomo = GetCreature(DATA_MAJORDOMO_STAGHELM))
                            if (majordomo->IsAIEnabled())
                                majordomo->AI()->DoAction(ACTION_DRUID_OF_THE_FLAME_DIED);
                        break;
                    default:
                        break;
                }
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_BETHTILAC:
                    case DATA_LORD_RHYOLITH:
                    case DATA_ALYSRAZOR:
                        // Shannox must always be reachable, even if the raid has avoided all trash creatures
                        if (state == DONE)
                            StartShannoxHunt();
                        break;
                    case DATA_BALEROC:
                        if (state == DONE)
                        {
                            if (Creature* majordomo = GetCreature(DATA_MAJORDOMO_STAGHELM))
                                if (majordomo->IsAIEnabled())
                                    majordomo->AI()->DoAction(ACTION_BALEROC_DIED);
                            _events.ScheduleEvent(EVENT_FORM_SULFURON_BRIDGE, 22s);
                        }
                        break;
                    case DATA_MAJORDOMO_STAGHELM:
                        if (state == FAIL)
                            _events.ScheduleEvent(EVENT_RESPAWN_MAJORDOMO_STAGHELM, 30s);
                        break;
                    case DATA_RAGNAROS:
                        if (state == FAIL)
                        {
                            _splittingBlowGUIDs.clear();
                            _magmaGUIDs.clear();
                        }
                        break;
                    default:
                        break;
                }

                return true;
            }

            void Update(uint32 diff) override
            {
                _events.Update(diff);

                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_RESPAWN_MAJORDOMO_STAGHELM:
                            instance->SummonCreature(BOSS_MAJORDOMO_STAGHELM, MajordomoStaghelmRespawnPosition);
                            break;
                        case EVENT_FORM_SULFURON_BRIDGE:
                            if (GameObject* bridge = instance->GetGameObject(_sulfuronBridgeGUID))
                                FormSulfuronBridge(bridge);
                            if (GameObject* wall = instance->GetGameObject(_sulfuronBridgeWallGUID))
                                wall->SetGoState(GO_STATE_ACTIVE);
                            break;
                        case EVENT_START_SHANNOX_HUNT:
                            // Shannox's grid might not have been loaded yet
                            if (GetBossState(DATA_SHANNOX) == DONE)
                                break;
                            instance->LoadGrid(ShannoxSpawnPosition.GetPositionX(), ShannoxSpawnPosition.GetPositionY());
                            if (Creature* shannox = GetCreature(DATA_SHANNOX))
                                if (shannox->IsAIEnabled())
                                    shannox->AI()->DoAction(ACTION_START_HUNT);
                            break;
                        default:
                            break;
                    }
                }
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_FIRST_RAGNAROS_SPAWN:
                        return uint8(_firstRagnarosSpawn);
                    case DATA_SHANNOX_HUNTING:
                        return uint8(_shannoxHunting);
                    case DATA_ALYSRAZOR_INTRO_STARTED:
                        return uint8(_alysrazorIntroStarted);
                    default:
                        break;
                }

                return 0;
            }

            void SetData(uint32 type, uint32 value) override
            {
                switch (type)
                {
                    case DATA_FIRST_RAGNAROS_SPAWN:
                        _firstRagnarosSpawn = value != 0;
                        break;
                    case DATA_ALYSRAZOR_INTRO_STARTED:
                        _alysrazorIntroStarted = value != 0;
                        break;
                    case DATA_MAGMA_KNOCKBACK:
                        for (ObjectGuid const& guid : _magmaGUIDs)
                        {
                            if (Creature* magma = instance->GetCreature(guid))
                            {
                                magma->CastSpell(magma, SPELL_MAGMA);
                                magma->DespawnOrUnsummon(100ms);
                            }
                        }
                        break;
                    default:
                        break;
                }
            }


            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_RANDOM_SPLITTING_BLOW_GUID:
                        return Trinity::Containers::SelectRandomContainerElement(_splittingBlowGUIDs);
                    default:
                        return InstanceScript::GetGuidData(type);
                }
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << uint32(_shannoxHunting);
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                uint32 shannoxHunting = 0;
                data >> shannoxHunting;

                // Instances which have been saved before the hunt was part of the save data
                for (uint32 bossId : { DATA_BETHTILAC, DATA_LORD_RHYOLITH, DATA_ALYSRAZOR })
                    if (GetBossState(bossId) == DONE)
                        shannoxHunting = 1;

                _shannoxHunting = shannoxHunting != 0;
            }

        private:
            void StartShannoxHunt()
            {
                if (_shannoxHunting)
                    return;

                _shannoxHunting = true;
                _events.ScheduleEvent(EVENT_START_SHANNOX_HUNT, 5s);
                SaveToDB();
            }

            bool _firstRagnarosSpawn;
            uint32 _slainTrashCount;
            bool _shannoxHunting;
            bool _alysrazorIntroStarted;
            EventMap _events;
            ObjectGuid _sulfuronBridgeGUID;
            ObjectGuid _sulfuronBridgeWallGUID;
            GuidVector _splittingBlowGUIDs;
            GuidVector _magmaGUIDs;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_firelands_InstanceScript(map);
        }
};
}

void AddSC_instance_firelands()
{
    using namespace Firelands;
    new instance_firelands();
}
