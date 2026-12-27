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
#include "ChatTextBuilder.h"
#include "CreatureAI.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "Item.h"
#include "Map.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "Spell.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "ulduar.h"
#include "Vehicle.h"
#include "WorldPacket.h"

namespace Ulduar
{
// The voice of the radio before Flame Leviathan breaks through the gate
Position const LeviathanRadioPos = { 354.8771f, -12.9024f, 409.8037f, 0.0f };

Position const TramPos          = { 2307.0f, 284.632f, 424.288f, 0.0f };
Position const TramButtonOffset = { 0.0f, -10.3064f, 0.0f, 1.5708f };

Position const KeepersGatePos   = { 1903.96f, 252.687f, 418.044f, 0.0f };

enum UlduarBroadcastTexts
{
    BROADCAST_TEXT_KEEPERS_GATE_UNLOCKS = 34401
};

static BossBoundaryData const boundaries =
{
    { DATA_FLAME_LEVIATHAN, new RectangleBoundary(148.0f, 401.3f, -155.0f, 90.0f) },
    { DATA_IGNIS, new RectangleBoundary(495.0f, 680.0f, 90.0f, 400.0f) },
    { DATA_RAZORSCALE, new RectangleBoundary(370.0f, 810.0f, -542.0f, -55.0f) },
    { DATA_XT002, new RectangleBoundary(755.0f, 940.0f, -125.0f, 95.0f) },
    { DATA_ALGALON, new CircleBoundary(Position(1632.668f, -307.7656f), 45.0) },
    { DATA_ALGALON, new ZRangeBoundary(410.0f, 470.0f) },
    { DATA_HODIR, new EllipseBoundary(Position(2001.5f, -240.0f), 50.0, 75.0) },
    // Thorim sets boundaries dynamically
    { DATA_FREYA, new RectangleBoundary(2094.6f, 2520.0f, -250.0f, 200.0f) },
    { DATA_MIMIRON, new CircleBoundary(Position(2744.0f, 2569.0f), 70.0) },
    { DATA_VEZAX, new RectangleBoundary(1740.0f, 1930.0f, 31.0f, 228.0f) },
    { DATA_YOGG_SARON, new CircleBoundary(Position(1980.42f, -27.68f), 105.0) }
};

static DoorData const doorData[] =
{
    { GO_LEVIATHAN_DOOR,                DATA_FLAME_LEVIATHAN,   DOOR_TYPE_ROOM },
    { GO_XT_002_DOOR,                   DATA_XT002,             DOOR_TYPE_ROOM },
    { GO_IRON_COUNCIL_DOOR,             DATA_ASSEMBLY_OF_IRON,  DOOR_TYPE_ROOM },
    { GO_ARCHIVUM_DOOR,                 DATA_ASSEMBLY_OF_IRON,  DOOR_TYPE_PASSAGE },
    { GO_HODIR_ENTRANCE,                DATA_HODIR,             DOOR_TYPE_ROOM },
    { GO_HODIR_DOOR,                    DATA_HODIR,             DOOR_TYPE_PASSAGE },
    { GO_HODIR_ICE_DOOR,                DATA_HODIR,             DOOR_TYPE_PASSAGE },
    { GO_MIMIRON_DOOR_1,                DATA_MIMIRON,           DOOR_TYPE_ROOM },
    { GO_MIMIRON_DOOR_2,                DATA_MIMIRON,           DOOR_TYPE_ROOM },
    { GO_MIMIRON_DOOR_3,                DATA_MIMIRON,           DOOR_TYPE_ROOM },
    { GO_THORIM_ENCOUNTER_DOOR,         DATA_THORIM,            DOOR_TYPE_ROOM },
    { GO_VEZAX_DOOR,                    DATA_VEZAX,             DOOR_TYPE_PASSAGE },
    { GO_YOGG_SARON_DOOR,               DATA_YOGG_SARON,        DOOR_TYPE_ROOM },
    { GO_DOODAD_UL_SIGILDOOR_03,        DATA_ALGALON,           DOOR_TYPE_ROOM },
    { GO_DOODAD_UL_UNIVERSEFLOOR_01,    DATA_ALGALON,           DOOR_TYPE_ROOM },
    { GO_DOODAD_UL_UNIVERSEFLOOR_02,    DATA_ALGALON,           DOOR_TYPE_SPAWN_HOLE },
    { GO_DOODAD_UL_UNIVERSEGLOBE01,     DATA_ALGALON,           DOOR_TYPE_SPAWN_HOLE },
    { GO_DOODAD_UL_ULDUAR_TRAPDOOR_03,  DATA_ALGALON,           DOOR_TYPE_SPAWN_HOLE },
    { 0,                                0,                      DOOR_TYPE_ROOM },
};

ObjectData const creatureData[] =
{
    { NPC_FLAME_LEVIATHAN,          DATA_FLAME_LEVIATHAN         },
    { NPC_IGNIS,                    DATA_IGNIS                  },
    { NPC_RAZORSCALE,               DATA_RAZORSCALE             },
    { NPC_XT002,                    DATA_XT002                  },
    { NPC_KOLOGARN,                 DATA_KOLOGARN               },
    { NPC_AURIAYA,                  DATA_AURIAYA                },
    { NPC_HODIR,                    DATA_HODIR                  },
    { NPC_THORIM,                   DATA_THORIM                 },
    { NPC_FREYA,                    DATA_FREYA                  },
    { NPC_MIMIRON,                  DATA_MIMIRON                },
    { NPC_VEZAX,                    DATA_VEZAX                  },
    { NPC_YOGG_SARON,               DATA_YOGG_SARON             },
    { NPC_ALGALON,                  DATA_ALGALON                },
    { BOSS_STEELBREAKER,            DATA_STEELBREAKER           },
    { BOSS_RUNEMASTER_MOLGEIM,      DATA_RUNEMASTER_MOLGEIM     },
    { BOSS_STORMCALLER_BRUNDIR,     DATA_STORMCALLER_BRUNDIR    },


    { NPC_EXPEDITION_COMMANDER,     DATA_EXPEDITION_COMMANDER     },
    { NPC_RAZORSCALE_CONTROLLER,    DATA_RAZORSCALE_CONTROL       },
    { NPC_SIF,                      DATA_SIF                      },
    { NPC_RUNIC_COLOSSUS,           DATA_RUNIC_COLOSSUS           },
    { NPC_RUNE_GIANT,               DATA_RUNE_GIANT               },
    { NPC_THORIM_CONTROLLER,        DATA_THORIM_CONTROLLER        },
    { NPC_COMPUTER,                 DATA_COMPUTER                 },
    { NPC_WORLD_TRIGGER_MIMIRON,    DATA_MIMIRON_WORLD_TRIGGER    },
    { NPC_VOICE_OF_YOGG_SARON,      DATA_VOICE_OF_YOGG_SARON      },
    { NPC_SARA,                     DATA_SARA                     },
    { NPC_BRAIN_OF_YOGG_SARON,      DATA_BRAIN_OF_YOGG_SARON      },
    { NPC_BRANN_BRONZBEARD_ALG,     DATA_BRANN_BRONZEBEARD_ALG    },
    { NPC_BRANN_BRONZEBEARD_INTRO,  DATA_BRANN_BRONZEBEARD_INTRO  },
    { NPC_LORE_KEEPER_OF_NORGANNON, DATA_LORE_KEEPER_OF_NORGANNON },
    { NPC_HIGH_EXPLORER_DELLORAH,   DATA_DELLORAH                 },
    { NPC_BRONZEBEARD_RADIO,        DATA_BRONZEBEARD_RADIO        },
    { 0,                            0,                            }
};

ObjectData const objectData[] =
{
    { GO_MIMIRON_ELEVATOR,             DATA_MIMIRON_ELEVATOR },
    { GO_MIMIRON_BUTTON,               DATA_MIMIRON_BUTTON   },
    { GO_DOODAD_UL_UNIVERSEGLOBE01,    DATA_UNIVERSE_GLOBE   },
    { GO_DOODAD_UL_ULDUAR_TRAPDOOR_03, DATA_ALGALON_TRAPDOOR },
    { GO_RAZOR_HARPOON_1,              GO_RAZOR_HARPOON_1    },
    { GO_RAZOR_HARPOON_2,              GO_RAZOR_HARPOON_2    },
    { GO_RAZOR_HARPOON_3,              GO_RAZOR_HARPOON_3    },
    { GO_RAZOR_HARPOON_4,              GO_RAZOR_HARPOON_4    },
    { GO_THORIM_LEVER,                 DATA_THORIM_LEVER     },
    { GO_THORIM_STONE_DOOR,            DATA_STONE_DOOR       },
    { GO_THORIM_RUNIC_DOOR,            DATA_RUNIC_DOOR       },
    { 0,                               0                     }
};

class instance_ulduar : public InstanceMapScript
{
    public:
        instance_ulduar() : InstanceMapScript(UlduarScriptName, 603) { }

        struct instance_ulduar_InstanceMapScript : public InstanceScript
        {
            instance_ulduar_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(MAX_ENCOUNTER);
                LoadBossBoundaries(boundaries);
                LoadDoorData(doorData);
                LoadObjectData(creatureData, objectData);

                _algalonTimer = 61;
                _maxArmorItemLevel = 0;
                _maxWeaponItemLevel = 0;
                TeamInInstance = 0;
                HodirRareCacheData = 0;
                ColossusData = 0;
                elderCount = 0;
                illusion = 0;
                keepersCount = 0;
                conSpeedAtory = false;
                lumberjacked = false;
                Unbroken = true;
                leviathanAttempted = false;
                LeviathanTowers = 0;
                brundirLightningDamage = false;
                IsDriveMeCrazyEligible = true;
                _algalonSummoned = false;
                _summonAlgalon = false;
                _CoUAchivePlayerDeathMask = 0;
                _tramRiding = false;
                _keepersGateClosed = false;

                memset(_summonObservationRingKeeper, 0, sizeof(_summonObservationRingKeeper));
                memset(_summonYSKeeper, 0, sizeof(_summonYSKeeper));

                _events.ScheduleEvent(EVENT_SARA_SCREAM, urand(10, 20) * MINUTE * IN_MILLISECONDS);
            }

            // Creatures
            GuidVector LeviathanVehicleGUIDs;

            ObjectGuid XTToyPileGUIDs[4];

            ObjectGuid ElderGUIDs[3];
            ObjectGuid MimironVehicleGUIDs[3];
            ObjectGuid KeeperGUIDs[4];

            // GameObjects
            ObjectGuid LeviathanGateGUID;
            ObjectGuid KologarnChestGUID;
            ObjectGuid KologarnBridgeGUID;
            ObjectGuid ThorimDarkIronPortcullisGUID;
            ObjectGuid CacheOfStormsGUID;
            ObjectGuid CacheOfStormsHardmodeGUID;
            ObjectGuid HodirRareCacheGUID;
            ObjectGuid HodirChestGUID;
            ObjectGuid MimironTramGUID;
            ObjectGuid TramButtonGUID;
            ObjectGuid CallTramRingGUID;
            ObjectGuid CallTramMimironGUID;
            ObjectGuid KeepersGateGUID;

            ObjectGuid BrainRoomDoorGUIDs[3];
            ObjectGuid AlgalonSigilDoorGUID[3];
            ObjectGuid AlgalonFloorGUID[2];

            ObjectGuid GiftOfTheObserverGUID;

            // Miscellaneous
            uint32 TeamInInstance;
            uint32 HodirRareCacheData;
            uint32 ColossusData;
            uint32 LeviathanTowers;
            uint8 elderCount;
            uint8 illusion;
            uint8 keepersCount;
            bool conSpeedAtory;
            bool lumberjacked;
            bool Unbroken;
            bool leviathanAttempted;
            bool brundirLightningDamage;
            bool IsDriveMeCrazyEligible;

            void OnPlayerEnter(Player* player) override
            {
                if (!TeamInInstance)
                    TeamInInstance = player->GetTeam();

                if (_summonAlgalon)
                {
                    _summonAlgalon = false;
                    TempSummon* algalon = instance->SummonCreature(NPC_ALGALON, AlgalonTheObserver::AlgalonLandPos);
                    if (_algalonTimer && _algalonTimer <= 60)
                        algalon->AI()->DoAction(ACTION_INIT_ALGALON);
                    else
                        algalon->SetImmuneToPC(false);
                }

                // Keepers at Observation Ring
                if (GetBossState(DATA_FREYA) == DONE && _summonObservationRingKeeper[0] && !KeeperGUIDs[0])
                {
                    _summonObservationRingKeeper[0] = false;
                    instance->SummonCreature(NPC_FREYA_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[0]);
                }
                if (GetBossState(DATA_HODIR) == DONE && _summonObservationRingKeeper[1] && !KeeperGUIDs[1])
                {
                    _summonObservationRingKeeper[1] = false;
                    instance->SummonCreature(NPC_HODIR_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[1]);
                }
                if (GetBossState(DATA_THORIM) == DONE && _summonObservationRingKeeper[2] && !KeeperGUIDs[2])
                {
                    _summonObservationRingKeeper[2] = false;
                    instance->SummonCreature(NPC_THORIM_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[2]);
                }
                if (GetBossState(DATA_MIMIRON) == DONE && _summonObservationRingKeeper[3] && !KeeperGUIDs[3])
                {
                    _summonObservationRingKeeper[3] = false;
                    instance->SummonCreature(NPC_MIMIRON_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[3]);
                }

                // Keepers in Yogg-Saron's room
                if (_summonYSKeeper[0])
                    instance->SummonCreature(NPC_FREYA_YS, YoggSaron::YSKeepersPos[0]);
                if (_summonYSKeeper[1])
                    instance->SummonCreature(NPC_HODIR_YS, YoggSaron::YSKeepersPos[1]);
                if (_summonYSKeeper[2])
                    instance->SummonCreature(NPC_THORIM_YS, YoggSaron::YSKeepersPos[2]);
                if (_summonYSKeeper[3])
                    instance->SummonCreature(NPC_MIMIRON_YS, YoggSaron::YSKeepersPos[3]);
            }

            // This hook is being called when the instance is created for the first time without a instance save. Handle the Assembly of Iron initial spawn procedure in here.
            void Create() override
            {
                SetBossState(DATA_ASSEMBLY_OF_IRON, NOT_STARTED);
                instance->SpawnGroupSpawn(SPAWN_GROUP_ASSEMBLY_OF_IRON, true);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                if (!TeamInInstance)
                {
                    Map::PlayerList const& Players = instance->GetPlayers();
                    if (!Players.isEmpty())
                        if (Player* player = Players.begin()->GetSource())
                            TeamInInstance = player->GetTeam();
                }

                switch (creature->GetEntry())
                {
                    case NPC_SALVAGED_DEMOLISHER:
                    case NPC_SALVAGED_SIEGE_ENGINE:
                    case NPC_SALVAGED_CHOPPER:
                        if (GetBossState(DATA_FLAME_LEVIATHAN) == DONE)
                            DespawnLeviatanVehicle(creature);
                        else
                            LeviathanVehicleGUIDs.push_back(creature->GetGUID());
                        break;
                    case NPC_FLAME_LEVIATHAN:
                        // The colossi at the gate were killed before the instance was saved (or his grid unloaded), he has to break through it again
                        if (ColossusData >= 2 && GetBossState(DATA_FLAME_LEVIATHAN) != DONE)
                            _events.RescheduleEvent(EVENT_LEVIATHAN_BREAK_DOOR, 1 * IN_MILLISECONDS);
                        break;

                    // XT-002 Deconstructor
                    case NPC_XT_TOY_PILE:
                        for (uint8 i = 0; i < 4; ++i)
                        {
                            if (!XTToyPileGUIDs[i])
                            {
                                XTToyPileGUIDs[i] = creature->GetGUID();
                                break;
                            }
                        }
                        break;
                    // Hodir
                    case NPC_EIVI_NIGHTFEATHER:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_TOR_GREYCLOUD);
                        break;
                    case NPC_ELLIE_NIGHTFEATHER:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_KAR_GREYCLOUD);
                        break;
                    case NPC_ELEMENTALIST_MAHFUUN:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_SPIRITWALKER_TARA);
                        break;
                    case NPC_ELEMENTALIST_AVUUN:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_SPIRITWALKER_YONA);
                        break;
                    case NPC_MISSY_FLAMECUFFS:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_AMIRA_BLAZEWEAVER);
                        break;
                    case NPC_SISSY_FLAMECUFFS:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_VEESHA_BLAZEWEAVER);
                        break;
                    case NPC_FIELD_MEDIC_PENNY:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_BATTLE_PRIEST_ELIZA);
                        break;
                    case NPC_FIELD_MEDIC_JESSI:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_BATTLE_PRIEST_GINA);
                        break;

                    // Thorim
                    case NPC_MERCENARY_CAPTAIN_H:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_MERCENARY_CAPTAIN_A);
                        break;
                    case NPC_MERCENARY_SOLDIER_H:
                        if (TeamInInstance == HORDE)
                            creature->UpdateEntry(NPC_MERCENARY_SOLDIER_A);
                        break;

                    // Freya
                    case NPC_IRONBRANCH:
                        ElderGUIDs[0] = creature->GetGUID();
                        if (GetBossState(DATA_FREYA) == DONE)
                            creature->DespawnOrUnsummon();
                        break;
                    case NPC_BRIGHTLEAF:
                        ElderGUIDs[1] = creature->GetGUID();
                        if (GetBossState(DATA_FREYA) == DONE)
                            creature->DespawnOrUnsummon();
                        break;
                    case NPC_STONEBARK:
                        ElderGUIDs[2] = creature->GetGUID();
                        if (GetBossState(DATA_FREYA) == DONE)
                            creature->DespawnOrUnsummon();
                        break;

                    // Mimiron
                    case NPC_LEVIATHAN_MKII:
                        MimironVehicleGUIDs[0] = creature->GetGUID();
                        break;
                    case NPC_VX_001:
                        MimironVehicleGUIDs[1] = creature->GetGUID();
                        break;
                    case NPC_AERIAL_COMMAND_UNIT:
                        MimironVehicleGUIDs[2] = creature->GetGUID();
                        break;

                    // Summoned once, when their part of the raid is done or the raid returns on another day.
                    // They have to stay when the grid would be unloaded, nothing summons them again
                    case NPC_FREYA_OBSERVATION_RING:
                    case NPC_HODIR_OBSERVATION_RING:
                    case NPC_THORIM_OBSERVATION_RING:
                    case NPC_MIMIRON_OBSERVATION_RING:
                    case NPC_ALGALON:
                        creature->setActive(true);
                        break;

                    // Yogg-Saron
                    case NPC_FREYA_YS:
                        creature->setActive(true);
                        KeeperGUIDs[0] = creature->GetGUID();
                        _summonYSKeeper[0] = false;
                        SaveToDB();
                        ++keepersCount;
                        DoUpdateWorldState(WORLD_STATE_YOGG_SARON_KEEPERS, keepersCount);
                        break;
                    case NPC_HODIR_YS:
                        creature->setActive(true);
                        KeeperGUIDs[1] = creature->GetGUID();
                        _summonYSKeeper[1] = false;
                        SaveToDB();
                        ++keepersCount;
                        DoUpdateWorldState(WORLD_STATE_YOGG_SARON_KEEPERS, keepersCount);
                        break;
                    case NPC_THORIM_YS:
                        creature->setActive(true);
                        KeeperGUIDs[2] = creature->GetGUID();
                        _summonYSKeeper[2] = false;
                        SaveToDB();
                        ++keepersCount;
                        DoUpdateWorldState(WORLD_STATE_YOGG_SARON_KEEPERS, keepersCount);
                        break;
                    case NPC_MIMIRON_YS:
                        creature->setActive(true);
                        KeeperGUIDs[3] = creature->GetGUID();
                        _summonYSKeeper[3] = false;
                        SaveToDB();
                        ++keepersCount;
                        DoUpdateWorldState(WORLD_STATE_YOGG_SARON_KEEPERS, keepersCount);
                        break;
                    case NPC_SANITY_WELL:
                        creature->SetReactState(REACT_PASSIVE);
                        break;
                    case NPC_RUNE_OF_POWER:
                        if (Creature* molgeim = GetCreature(DATA_RUNEMASTER_MOLGEIM))
                            if (molgeim->IsAIEnabled())
                                molgeim->AI()->JustSummoned(creature);
                        break;
                    // Algalon
                    //! These creatures are summoned by something else than Algalon
                    //! but need to be controlled/despawned by him - so they need to be
                    //! registered in his summon list
                    case NPC_ALGALON_VOID_ZONE_VISUAL_STALKER:
                    case NPC_ALGALON_STALKER_ASTEROID_TARGET_01:
                    case NPC_ALGALON_STALKER_ASTEROID_TARGET_02:
                    case NPC_UNLEASHED_DARK_MATTER:
                        if (Creature* algalon = GetCreature(DATA_ALGALON))
                            algalon->AI()->JustSummoned(creature);
                        break;
                }
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);

                switch (creature->GetEntry())
                {
                    case NPC_XT_TOY_PILE:
                        for (uint8 i = 0; i < 4; ++i)
                        {
                            if (XTToyPileGUIDs[i] == creature->GetGUID())
                            {
                                XTToyPileGUIDs[i].Clear();
                                break;
                            }
                        }
                        break;
                    default:
                        break;
                }
            }

            void OnGameObjectCreate(GameObject* gameObject) override
            {
                InstanceScript::OnGameObjectCreate(gameObject);

                switch (gameObject->GetEntry())
                {
                    case GO_KOLOGARN_CHEST_HERO:
                    case GO_KOLOGARN_CHEST:
                        KologarnChestGUID = gameObject->GetGUID();
                        break;
                    case GO_KOLOGARN_BRIDGE:
                        KologarnBridgeGUID = gameObject->GetGUID();
                        if (GetBossState(DATA_KOLOGARN) == DONE)
                            HandleGameObject(ObjectGuid::Empty, false, gameObject);
                        break;
                    case GO_THORIM_DARK_IRON_PORTCULLIS:
                        ThorimDarkIronPortcullisGUID = gameObject->GetGUID();
                        break;
                    case GO_CACHE_OF_STORMS_10:
                    case GO_CACHE_OF_STORMS_25:
                        CacheOfStormsGUID = gameObject->GetGUID();
                        break;
                    case GO_CACHE_OF_STORMS_HARDMODE_10:
                    case GO_CACHE_OF_STORMS_HARDMODE_25:
                        CacheOfStormsHardmodeGUID = gameObject->GetGUID();
                        break;
                    case GO_HODIR_RARE_CACHE_OF_WINTER_HERO:
                    case GO_HODIR_RARE_CACHE_OF_WINTER:
                        HodirRareCacheGUID = gameObject->GetGUID();
                        break;
                    case GO_HODIR_CHEST_HERO:
                    case GO_HODIR_CHEST:
                        HodirChestGUID = gameObject->GetGUID();
                        break;
                    case GO_MIMIRON_TRAM:
                        MimironTramGUID = gameObject->GetGUID();
                        // It has to be in the world before it can take a passenger
                        _events.RescheduleEvent(EVENT_CREATE_TRAM_BUTTON, 1s);
                        break;
                    case GO_CALL_TRAM_RING:
                        CallTramRingGUID = gameObject->GetGUID();
                        UpdateTramButton(gameObject);
                        break;
                    case GO_CALL_TRAM_MIMIRON:
                        CallTramMimironGUID = gameObject->GetGUID();
                        UpdateTramButton(gameObject);
                        break;
                    case GO_ANCIENT_GATE_OF_THE_KEEPERS:
                        KeepersGateGUID = gameObject->GetGUID();
                        if (AreKeepersFree() && !_keepersGateClosed)
                            gameObject->SetGoState(GO_STATE_ACTIVE);
                        break;
                    case GO_LEVIATHAN_GATE:
                        LeviathanGateGUID = gameObject->GetGUID();
                        if (GetBossState(DATA_FLAME_LEVIATHAN) == DONE)
                            gameObject->SetGoState(GO_STATE_ACTIVE_ALTERNATIVE);
                        break;
                    case GO_MOLE_MACHINE:
                        if (GetBossState(DATA_RAZORSCALE) == IN_PROGRESS)
                            gameObject->SetGoState(GO_STATE_ACTIVE);
                        break;
                    case GO_BRAIN_ROOM_DOOR_1:
                        BrainRoomDoorGUIDs[0] = gameObject->GetGUID();
                        break;
                    case GO_BRAIN_ROOM_DOOR_2:
                        BrainRoomDoorGUIDs[1] = gameObject->GetGUID();
                        break;
                    case GO_BRAIN_ROOM_DOOR_3:
                        BrainRoomDoorGUIDs[2] = gameObject->GetGUID();
                        break;
                    case GO_CELESTIAL_PLANETARIUM_ACCESS_10:
                    case GO_CELESTIAL_PLANETARIUM_ACCESS_25:
                        if (_algalonSummoned)
                            gameObject->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_IN_USE);
                        break;
                    case GO_DOODAD_UL_SIGILDOOR_01:
                        AlgalonSigilDoorGUID[0] = gameObject->GetGUID();
                        if (_algalonSummoned)
                            gameObject->SetGoState(GO_STATE_ACTIVE);
                        break;
                    case GO_DOODAD_UL_SIGILDOOR_02:
                        AlgalonSigilDoorGUID[1] = gameObject->GetGUID();
                        if (_algalonSummoned)
                            gameObject->SetGoState(GO_STATE_ACTIVE);
                        break;
                    case GO_DOODAD_UL_SIGILDOOR_03:
                        AlgalonSigilDoorGUID[2] = gameObject->GetGUID();
                        break;
                    case GO_DOODAD_UL_UNIVERSEFLOOR_01:
                        AlgalonFloorGUID[0] = gameObject->GetGUID();
                        break;
                    case GO_DOODAD_UL_UNIVERSEFLOOR_02:
                        AlgalonFloorGUID[1] = gameObject->GetGUID();
                        break;
                    case GO_GIFT_OF_THE_OBSERVER_10:
                    case GO_GIFT_OF_THE_OBSERVER_25:
                        GiftOfTheObserverGUID = gameObject->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            void OnUnitDeath(Unit* unit) override
            {
                // Champion/Conqueror of Ulduar
                if (unit->GetTypeId() == TYPEID_PLAYER)
                {
                    for (uint8 i = 0; i < DATA_ALGALON; ++i)
                    {
                        if (GetBossState(i) == IN_PROGRESS)
                        {
                            _CoUAchivePlayerDeathMask |= (1 << i);
                            SaveToDB();
                        }
                    }
                }

                Creature* creature = unit->ToCreature();
                if (!creature)
                    return;

                switch (creature->GetEntry())
                {
                    case NPC_CORRUPTED_SERVITOR:
                    case NPC_MISGUIDED_NYMPH:
                    case NPC_GUARDIAN_LASHER:
                    case NPC_FOREST_SWARMER:
                    case NPC_MANGROVE_ENT:
                    case NPC_IRONROOT_LASHER:
                    case NPC_NATURES_BLADE:
                    case NPC_GUARDIAN_OF_LIFE:
                        if (!conSpeedAtory)
                        {
                            TriggerGameEvent(CRITERIA_CON_SPEED_ATORY);
                            conSpeedAtory = true;
                        }
                        break;
                    case NPC_IRONBRANCH:
                    case NPC_STONEBARK:
                    case NPC_BRIGHTLEAF:
                        if (!lumberjacked)
                        {
                            TriggerGameEvent(CRITERIA_LUMBERJACKED);
                            lumberjacked = true;
                        }
                        break;
                    default:
                        break;
                }
            }

            bool AreKeepersFree() const
            {
                return GetBossState(DATA_FREYA) == DONE && GetBossState(DATA_HODIR) == DONE && GetBossState(DATA_THORIM) == DONE && GetBossState(DATA_MIMIRON) == DONE;
            }

            void OpenKeepersGate()
            {
                _keepersGateClosed = false;
                instance->LoadGrid(KeepersGatePos.GetPositionX(), KeepersGatePos.GetPositionY());
                GameObject* gate = instance->GetGameObject(KeepersGateGUID);
                if (!gate)
                    return;

                gate->SetGoState(GO_STATE_ACTIVE);

                // The whole raid reads it, none of the keepers stands near enough to everybody
                Trinity::BroadcastTextBuilder builder(gate, CHAT_MSG_RAID_BOSS_EMOTE, BROADCAST_TEXT_KEEPERS_GATE_UNLOCKS, GENDER_MALE);
                Trinity::LocalizedPacketDo<Trinity::BroadcastTextBuilder> localizer(builder);
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        localizer(player);
            }

            // Nothing can be used during the ride, at a stop only the button on the tram and the one at the other end
            void UpdateTramButton(GameObject* button) const
            {
                GameObject* tram = instance->GetGameObject(MimironTramGUID);
                bool const atMimiron = tram && tram->GetGoState() != GO_STATE_TRANSPORT_ACTIVE;
                bool const usable = !_tramRiding && (button->GetEntry() == GO_ACTIVATE_TRAM || (button->GetEntry() == GO_CALL_TRAM_RING) == atMimiron);
                button->ApplyModFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE, !usable);
            }

            void SetTramRiding(bool riding)
            {
                _tramRiding = riding;
                for (ObjectGuid const& guid : { TramButtonGUID, CallTramRingGUID, CallTramMimironGUID })
                    if (GameObject* button = instance->GetGameObject(guid))
                        UpdateTramButton(button);
            }

            void UseTramButton(uint32 entry)
            {
                if (_tramRiding)
                    return;

                // Whoever comes by the teleporter calls it from the other end
                instance->LoadGrid(TramPos.GetPositionX(), TramPos.GetPositionY());
                GameObject* tram = instance->GetGameObject(MimironTramGUID);
                if (!tram)
                    return;

                bool const atMimiron = tram->GetGoState() != GO_STATE_TRANSPORT_ACTIVE;
                if ((entry == GO_CALL_TRAM_RING && !atMimiron) || (entry == GO_CALL_TRAM_MIMIRON && atMimiron))
                    return;

                tram->SetGoState(atMimiron ? GO_STATE_TRANSPORT_ACTIVE : GO_STATE_TRANSPORT_STOPPED);
                SetTramRiding(true);
            }

            void CreateTramButton()
            {
                GameObject* tram = instance->GetGameObject(MimironTramGUID);
                if (!tram || !tram->IsInWorld() || instance->GetGameObject(TramButtonGUID))
                    return;

                TransportBase* transport = tram->ToTransportBase();
                float x, y, z, o;
                TramButtonOffset.GetPosition(x, y, z, o);
                transport->CalculatePassengerPosition(x, y, z, &o);

                GameObject* button = new GameObject();
                if (!button->Create(instance->GenerateLowGuid<HighGuid::GameObject>(), GO_ACTIVATE_TRAM, instance, { x, y, z, o }, QuaternionData::fromEulerAnglesZYX(o, 0.0f, 0.0f), 255, GO_STATE_READY))
                {
                    delete button;
                    return;
                }

                PhasingHandler::InheritPhaseShift(button, tram);
                button->setActive(true); // the ride leads through grids without players
                transport->AddPassenger(button);
                button->m_movementInfo.transport.pos.Relocate(TramButtonOffset);
                if (!instance->AddToMap(button))
                {
                    delete button;
                    return;
                }

                TramButtonGUID = button->GetGUID();
                UpdateTramButton(button);
            }

            void TowerDestroyed(int32 action)
            {
                instance->LoadGrid(364.0f, -16.0f); // make sure leviathan is loaded, some of the towers are far away from him
                if (Creature* flameLeviathan = GetCreature(DATA_FLAME_LEVIATHAN))
                    flameLeviathan->AI()->DoAction(action);
            }

            void ProcessEvent(WorldObject* /*gameObject*/, uint32 eventId, WorldObject* /*invoker*/) override
            {
                switch (eventId)
                {
                    // Flame Leviathan's Tower Event triggers
                    case EVENT_TOWER_OF_STORM_DESTROYED:
                        TowerDestroyed(ACTION_TOWER_OF_STORM_DESTROYED);
                        break;
                    case EVENT_TOWER_OF_FROST_DESTROYED:
                        TowerDestroyed(ACTION_TOWER_OF_FROST_DESTROYED);
                        break;
                    case EVENT_TOWER_OF_FLAMES_DESTROYED:
                        TowerDestroyed(ACTION_TOWER_OF_FLAMES_DESTROYED);
                        break;
                    case EVENT_TOWER_OF_LIFE_DESTROYED:
                        TowerDestroyed(ACTION_TOWER_OF_LIFE_DESTROYED);
                        break;

                    // Yogg-Saron Event triggers
                    case EVENT_ACTIVATE_SANITY_WELL:
                        if (Creature* freya = instance->GetCreature(KeeperGUIDs[0]))
                            freya->AI()->DoAction(4/*ACTION_SANITY_WELLS*/);
                        break;
                    case EVENT_HODIRS_PROTECTIVE_GAZE_PROC:
                        if (Creature* hodir = instance->GetCreature(KeeperGUIDs[1]))
                            hodir->AI()->DoAction(5/*ACTION_FLASH_FREEZE*/);
                        break;

                    // Tram to Mimiron
                    case EVENT_TRAM_REACHED_RING:
                    case EVENT_TRAM_REACHED_MIMIRON:
                        SetTramRiding(false);
                        break;
                }
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                if (state == DONE && (type == DATA_FREYA || type == DATA_HODIR || type == DATA_THORIM || type == DATA_MIMIRON) && AreKeepersFree())
                {
                    _keepersGateClosed = true;
                    _events.ScheduleEvent(EVENT_OPEN_KEEPERS_GATE, 30s);
                }

                switch (type)
                {
                    case DATA_FLAME_LEVIATHAN:
                        if (state == IN_PROGRESS)
                        {
                            // Unbroken has to be done with the first attempt
                            if (leviathanAttempted)
                                Unbroken = false;
                            leviathanAttempted = true;
                            SaveToDB();
                        }
                        else if (state == DONE)
                            _events.ScheduleEvent(EVENT_DESPAWN_LEVIATHAN_VEHICLES, 5 * IN_MILLISECONDS);
                        break;
                    case DATA_ASSEMBLY_OF_IRON:
                        if (state == IN_PROGRESS)
                            brundirLightningDamage = false;
                        else if (state == FAIL)
                        {
                            instance->SpawnGroupDespawn(SPAWN_GROUP_ASSEMBLY_OF_IRON);
                            _events.ScheduleEvent(EVENT_RESPAWN_ASSEMBLY_OF_IRON, 30s);
                        }
                        break;
                    case DATA_IGNIS:
                    case DATA_RAZORSCALE:
                    case DATA_XT002:
                    case DATA_AURIAYA:
                    case DATA_VEZAX:
                    case DATA_YOGG_SARON:
                        break;
                    case DATA_MIMIRON:
                        if (state == DONE)
                            instance->SummonCreature(NPC_MIMIRON_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[3]);
                        break;
                    case DATA_FREYA:
                        if (state == DONE)
                            instance->SummonCreature(NPC_FREYA_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[0]);
                        break;
                    case DATA_IRONBRANCH:
                    case DATA_STONEBARK:
                    case DATA_BRIGHTLEAF:
                        // The credit spell has no effect and hits nobody, the criteria have to be updated directly
                        if (state == DONE && GetBossState(DATA_BRIGHTLEAF) == DONE && GetBossState(DATA_IRONBRANCH) == DONE && GetBossState(DATA_STONEBARK) == DONE && GetBossState(DATA_FREYA) != DONE)
                            DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_LUMBERJACKED_CREDIT);
                        break;
                    case DATA_KOLOGARN:
                        if (state == DONE)
                        {
                            if (GameObject* gameObject = instance->GetGameObject(KologarnChestGUID))
                            {
                                gameObject->SetRespawnTime(gameObject->GetRespawnDelay());
                                gameObject->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                            }
                            HandleGameObject(KologarnBridgeGUID, false);
                        }
                        break;
                    case DATA_HODIR:
                        if (state == DONE)
                        {
                            if (GetData(DATA_HODIR_RARE_CACHE))
                            {
                                if (GameObject* HodirRareCache = instance->GetGameObject(HodirRareCacheGUID))
                                {
                                    HodirRareCache->SetRespawnTime(HodirRareCache->GetRespawnDelay());
                                    HodirRareCache->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                                }
                            }
                            if (GameObject* HodirChest = instance->GetGameObject(HodirChestGUID))
                                HodirChest->SetRespawnTime(HodirChest->GetRespawnDelay());

                            instance->SummonCreature(NPC_HODIR_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[1]);
                        }
                        break;
                    case DATA_THORIM:
                        if (state == DONE)
                        {
                            if (Creature* thorim = GetCreature(DATA_THORIM))
                            {
                                if (GameObject* cache = instance->GetGameObject(thorim->AI()->GetData(DATA_THORIM_HARDMODE) ? CacheOfStormsHardmodeGUID : CacheOfStormsGUID))
                                {
                                    cache->SetLootRecipient(thorim->GetLootRecipient());
                                    cache->SetRespawnTime(cache->GetRespawnDelay());
                                    cache->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED | GO_FLAG_NOT_SELECTABLE | GO_FLAG_NODESPAWN);
                                }
                            }

                            instance->SummonCreature(NPC_THORIM_OBSERVATION_RING, YoggSaron::ObservationRingKeepersPos[2]);
                        }
                        else
                        {
                            DoCloseDoorOrButton(GetGuidData(DATA_THORIM_LEVER));
                            DoCloseDoorOrButton(ThorimDarkIronPortcullisGUID);
                        }
                        break;
                    case DATA_ALGALON:
                        if (state == DONE)
                        {
                            _algalonTimer = 61;
                            if (GameObject* gameObject = instance->GetGameObject(GiftOfTheObserverGUID))
                                gameObject->SetRespawnTime(gameObject->GetRespawnDelay());
                            // get item level (recheck weapons)
                            Map::PlayerList const& players = instance->GetPlayers();
                            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                                if (Player* player = itr->GetSource())
                                    for (uint8 slot = EQUIPMENT_SLOT_MAINHAND; slot <= EQUIPMENT_SLOT_RANGED; ++slot)
                                        if (Item* item = player->GetItemByPos(INVENTORY_SLOT_BAG_0, slot))
                                            if (item->GetTemplate()->GetBaseItemLevel() > _maxWeaponItemLevel)
                                                _maxWeaponItemLevel = item->GetTemplate()->GetBaseItemLevel();
                        }
                        else if (state == IN_PROGRESS)
                        {
                            // every attempt counts for itself
                            _maxArmorItemLevel = 0;
                            _maxWeaponItemLevel = 0;

                            // get item level (armor cannot be swapped in combat)
                            Map::PlayerList const& players = instance->GetPlayers();
                            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                            {
                                if (Player* player = itr->GetSource())
                                {
                                    for (uint8 slot = EQUIPMENT_SLOT_START; slot < EQUIPMENT_SLOT_END; ++slot)
                                    {
                                        if (slot == EQUIPMENT_SLOT_TABARD || slot == EQUIPMENT_SLOT_BODY)
                                            continue;

                                        if (Item* item = player->GetItemByPos(INVENTORY_SLOT_BAG_0, slot))
                                        {
                                            if (slot >= EQUIPMENT_SLOT_MAINHAND && slot <= EQUIPMENT_SLOT_RANGED)
                                            {
                                                if (item->GetTemplate()->GetBaseItemLevel() > _maxWeaponItemLevel)
                                                    _maxWeaponItemLevel = item->GetTemplate()->GetBaseItemLevel();
                                            }
                                            else if (item->GetTemplate()->GetBaseItemLevel() > _maxArmorItemLevel)
                                                _maxArmorItemLevel = item->GetTemplate()->GetBaseItemLevel();
                                        }
                                    }
                                }
                            }
                        }
                        break;
                }

                return true;
            }

            void SetData(uint32 type, uint32 data) override
            {
                switch (type)
                {
                    case DATA_COLOSSUS:
                        ColossusData = data;
                        if (data >= 2 && GetBossState(DATA_FLAME_LEVIATHAN) == NOT_STARTED)
                        {
                            // Not when the instance is loaded again: nobody is here yet and the rest of the saved data is not read yet, see OnCreatureCreate
                            if (!instance->HavePlayers())
                                break;

                            if (Creature* radio = instance->SummonCreature(NPC_BRONZEBEARD_RADIO, LeviathanRadioPos))
                                radio->AI()->DoAction(ACTION_MOVE_TO_CENTER_POSITION);
                            _events.ScheduleEvent(EVENT_LEVIATHAN_BREAK_DOOR, 12 * IN_MILLISECONDS);
                            SaveToDB();
                        }
                        break;
                    case DATA_LEVIATHAN_TOWERS:
                        if (LeviathanTowers == data)
                            break;

                        LeviathanTowers = data;
                        SaveToDB();
                        break;
                    case DATA_HODIR_RARE_CACHE:
                        // the rare cache stays hidden until Hodir is defeated in time
                        HodirRareCacheData = data;
                        break;
                    case DATA_UNBROKEN:
                        if (Unbroken == (data != 0))
                            break;

                        Unbroken = data != 0;
                        SaveToDB();
                        break;
                    case DATA_BRUNDIR_LIGHTNING_DAMAGE:
                        brundirLightningDamage = data != 0;
                        break;
                    case DATA_ILLUSION:
                        illusion = data;
                        break;
                    case DATA_DRIVE_ME_CRAZY:
                        IsDriveMeCrazyEligible = data ? true : false;
                        break;
                    case DATA_TRAM_BUTTON:
                        UseTramButton(data);
                        break;
                    case DATA_ALGALON_FIRST_PULL:
                        // He leaves no more after one hour since patch 4.0.3, the saved value only tells that he was fought already
                        _algalonTimer = 60;
                        SaveToDB();
                        break;
                    case DATA_ALGALON_SUMMON_STATE:
                        _algalonSummoned = true;
                        break;
                    default:
                        break;
                }
            }

            void SetGuidData(uint32 /*type*/, ObjectGuid /*data*/) override
            {
            }

            ObjectGuid GetGuidData(uint32 data) const override
            {
                switch (data)
                {
                    // XT-002 Deconstructor
                    case DATA_TOY_PILE_0:
                    case DATA_TOY_PILE_1:
                    case DATA_TOY_PILE_2:
                    case DATA_TOY_PILE_3:
                        return XTToyPileGUIDs[data - DATA_TOY_PILE_0];
                    // Freya
                    case DATA_IRONBRANCH:
                        return ElderGUIDs[0];
                    case DATA_BRIGHTLEAF:
                        return ElderGUIDs[1];
                    case DATA_STONEBARK:
                        return ElderGUIDs[2];

                    // Mimiron
                    case DATA_LEVIATHAN_MK_II:
                        return MimironVehicleGUIDs[0];
                    case DATA_VX_001:
                        return MimironVehicleGUIDs[1];
                    case DATA_AERIAL_COMMAND_UNIT:
                        return MimironVehicleGUIDs[2];

                    // Yogg-Saron
                    case GO_BRAIN_ROOM_DOOR_1:
                        return BrainRoomDoorGUIDs[0];
                    case GO_BRAIN_ROOM_DOOR_2:
                        return BrainRoomDoorGUIDs[1];
                    case GO_BRAIN_ROOM_DOOR_3:
                        return BrainRoomDoorGUIDs[2];
                    case DATA_FREYA_YS:
                        return KeeperGUIDs[0];
                    case DATA_HODIR_YS:
                        return KeeperGUIDs[1];
                    case DATA_THORIM_YS:
                        return KeeperGUIDs[2];
                    case DATA_MIMIRON_YS:
                        return KeeperGUIDs[3];

                    // Algalon
                    case DATA_SIGILDOOR_01:
                        return AlgalonSigilDoorGUID[0];
                    case DATA_SIGILDOOR_02:
                        return AlgalonSigilDoorGUID[1];
                    case DATA_SIGILDOOR_03:
                        return AlgalonSigilDoorGUID[2];
                    case DATA_UNIVERSE_FLOOR_01:
                        return AlgalonFloorGUID[0];
                    case DATA_UNIVERSE_FLOOR_02:
                        return AlgalonFloorGUID[1];
                }

                return InstanceScript::GetGuidData(data);
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_COLOSSUS:
                        return ColossusData;
                    case DATA_LEVIATHAN_TOWERS:
                        return LeviathanTowers;
                    case DATA_HODIR_RARE_CACHE:
                        return HodirRareCacheData;
                    case DATA_UNBROKEN:
                        return uint32(Unbroken);
                    case DATA_BRUNDIR_LIGHTNING_DAMAGE:
                        return uint32(brundirLightningDamage);
                    case DATA_ILLUSION:
                        return illusion;
                    case DATA_KEEPERS_COUNT:
                        return keepersCount;
                    default:
                        break;
                }

                return 0;
            }

            bool CheckAchievementCriteriaMeet(uint32 criteriaId, Player const*, Unit const* /* = nullptr */, uint32 /* = 0 */) override
            {
                switch (criteriaId)
                {
                    case CRITERIA_HERALD_OF_TITANS:
                        // Since patch 4.0.1 nobody in the raid may be above level 80
                        for (MapReference const& ref : instance->GetPlayers())
                            if (ref.GetSource()->getLevel() > MAX_HERALD_PLAYER_LEVEL)
                                return false;

                        return _maxArmorItemLevel <= MAX_HERALD_ARMOR_ITEMLEVEL && _maxWeaponItemLevel <= MAX_HERALD_WEAPON_ITEMLEVEL;
                    case CRITERIA_WAITS_DREAMING_STORMWIND_25:
                    case CRITERIA_WAITS_DREAMING_STORMWIND_10:
                        return illusion == STORMWIND_ILLUSION;
                    case CRITERIA_WAITS_DREAMING_CHAMBER_25:
                    case CRITERIA_WAITS_DREAMING_CHAMBER_10:
                        return illusion == CHAMBER_ILLUSION;
                    case CRITERIA_WAITS_DREAMING_ICECROWN_25:
                    case CRITERIA_WAITS_DREAMING_ICECROWN_10:
                        return illusion == ICECROWN_ILLUSION;
                    case CRITERIA_DRIVE_ME_CRAZY_10:
                    case CRITERIA_DRIVE_ME_CRAZY_25:
                        return IsDriveMeCrazyEligible;
                    case CRITERIA_THREE_LIGHTS_IN_THE_DARKNESS_10:
                    case CRITERIA_THREE_LIGHTS_IN_THE_DARKNESS_25:
                        return keepersCount <= 3;
                    case CRITERIA_TWO_LIGHTS_IN_THE_DARKNESS_10:
                    case CRITERIA_TWO_LIGHTS_IN_THE_DARKNESS_25:
                        return keepersCount <= 2;
                    case CRITERIA_ONE_LIGHT_IN_THE_DARKNESS_10:
                    case CRITERIA_ONE_LIGHT_IN_THE_DARKNESS_25:
                        return keepersCount <= 1;
                    case CRITERIA_ALONE_IN_THE_DARKNESS_10:
                    case CRITERIA_ALONE_IN_THE_DARKNESS_25:
                    case CRITERIA_REALM_FIRST_DEATHS_DEMISE:
                        return keepersCount == 0;
                    case CRITERIA_CHEESE_THE_FREEZE_10:
                    case CRITERIA_CHEESE_THE_FREEZE_25:
                        return GetHodirData(DATA_HODIR_CHEESE_THE_FREEZE);
                    case CRITERIA_COOLEST_FRIENDS_10:
                    case CRITERIA_COOLEST_FRIENDS_25:
                        return GetHodirData(DATA_HODIR_COOLEST_FRIENDS);
                    case CRITERIA_GETTING_COLD_IN_HERE_10:
                    case CRITERIA_GETTING_COLD_IN_HERE_25:
                        return GetHodirData(DATA_HODIR_GETTING_COLD_IN_HERE);
                    case CRITERIA_THIS_CACHE_WAS_RARE_10:
                    case CRITERIA_THIS_CACHE_WAS_RARE_25:
                        return GetHodirData(DATA_HODIR_RARE_CACHE);
                    // The client data already requires the two other auras on the player
                    case CRITERIA_BUFFED_ALL_WINTER_FIRE_10:
                    case CRITERIA_BUFFED_ALL_WINTER_STARLIGHT_10:
                    case CRITERIA_BUFFED_ALL_WINTER_STORM_10:
                    case CRITERIA_BUFFED_ALL_WINTER_FIRE_25:
                    case CRITERIA_BUFFED_ALL_WINTER_STARLIGHT_25:
                    case CRITERIA_BUFFED_ALL_WINTER_STORM_25:
                        return true;
                    case CRITERIA_C_O_U_LEVIATHAN_10:
                    case CRITERIA_C_O_U_LEVIATHAN_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_FLAME_LEVIATHAN)) == 0;
                    case CRITERIA_C_O_U_IGNIS_10:
                    case CRITERIA_C_O_U_IGNIS_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_IGNIS)) == 0;
                    case CRITERIA_C_O_U_RAZORSCALE_10:
                    case CRITERIA_C_O_U_RAZORSCALE_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_RAZORSCALE)) == 0;
                    case CRITERIA_C_O_U_XT002_10:
                    case CRITERIA_C_O_U_XT002_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_XT002)) == 0;
                    case CRITERIA_C_O_U_IRON_COUNCIL_10:
                    case CRITERIA_C_O_U_IRON_COUNCIL_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_ASSEMBLY_OF_IRON)) == 0;
                    case CRITERIA_C_O_U_KOLOGARN_10:
                    case CRITERIA_C_O_U_KOLOGARN_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_KOLOGARN)) == 0;
                    case CRITERIA_C_O_U_AURIAYA_10:
                    case CRITERIA_C_O_U_AURIAYA_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_AURIAYA)) == 0;
                    case CRITERIA_C_O_U_HODIR_10:
                    case CRITERIA_C_O_U_HODIR_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_HODIR)) == 0;
                    case CRITERIA_C_O_U_THORIM_10:
                    case CRITERIA_C_O_U_THORIM_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_THORIM)) == 0;
                    case CRITERIA_C_O_U_FREYA_10:
                    case CRITERIA_C_O_U_FREYA_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_FREYA)) == 0;
                    case CRITERIA_C_O_U_MIMIRON_10:
                    case CRITERIA_C_O_U_MIMIRON_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_MIMIRON)) == 0;
                    case CRITERIA_C_O_U_VEZAX_10:
                    case CRITERIA_C_O_U_VEZAX_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_VEZAX)) == 0;
                    case CRITERIA_C_O_U_YOGG_SARON_10:
                    case CRITERIA_C_O_U_YOGG_SARON_25:
                        return (_CoUAchivePlayerDeathMask & (1 << DATA_YOGG_SARON)) == 0;
                }

                return false;
            }

            // Asks the script of Hodir which hard modes of the running attempt are still intact
            bool GetHodirData(uint32 type)
            {
                Creature* hodir = GetCreature(DATA_HODIR);
                return hodir && hodir->IsAIEnabled() && hodir->AI()->GetData(type);
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << ColossusData << ' ' << _algalonTimer << ' ' << uint32(_algalonSummoned ? 1 : 0);

                for (uint8 i = 0; i < 4; ++i)
                    data << ' ' << uint32(KeeperGUIDs[i] ? 1 : 0);

                data << ' ' << _CoUAchivePlayerDeathMask << ' ' << uint32(leviathanAttempted ? 1 : 0) << ' ' << uint32(Unbroken ? 1 : 0) << ' ' << LeviathanTowers;
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                uint32 tempState;
                data >> tempState;
                SetData(DATA_COLOSSUS, tempState);

                data >> _algalonTimer;
                data >> tempState;
                _algalonSummoned = tempState != 0;
                if (_algalonSummoned && GetBossState(DATA_ALGALON) != DONE)
                    _summonAlgalon = true;

                for (uint8 i = 0; i < 4; ++i)
                {
                    data >> tempState;
                    _summonYSKeeper[i] = tempState != 0;
                }

                if (GetBossState(DATA_FREYA) == DONE && !_summonYSKeeper[0])
                    _summonObservationRingKeeper[0] = true;
                if (GetBossState(DATA_HODIR) == DONE && !_summonYSKeeper[1])
                    _summonObservationRingKeeper[1] = true;
                if (GetBossState(DATA_THORIM) == DONE && !_summonYSKeeper[2])
                    _summonObservationRingKeeper[2] = true;
                if (GetBossState(DATA_MIMIRON) == DONE && !_summonYSKeeper[3])
                    _summonObservationRingKeeper[3] = true;

                data >> _CoUAchivePlayerDeathMask;

                // Older saves do not have these values
                uint32 attempted = 0, unbroken = 0;
                if (data >> attempted >> unbroken)
                {
                    leviathanAttempted = attempted != 0;
                    Unbroken = unbroken != 0;
                }

                uint32 towers = 0;
                if (data >> towers && (towers & LEVIATHAN_HARD_MODE))
                {
                    LeviathanTowers = towers;
                    uint32 activeTowers = 0;
                    for (uint32 tower : { LEVIATHAN_TOWER_OF_STORMS, LEVIATHAN_TOWER_OF_FROST, LEVIATHAN_TOWER_OF_FLAMES, LEVIATHAN_TOWER_OF_LIFE })
                        if (towers & tower)
                            ++activeTowers;

                    DoUpdateWorldState(WORLD_STATE_FLAME_LEVIATHAN_DESTROYED_TOWERS, 4 - activeTowers);
                }

                if (GetBossState(DATA_ASSEMBLY_OF_IRON) != DONE)
                    instance->SpawnGroupSpawn(SPAWN_GROUP_ASSEMBLY_OF_IRON, true);
            }

            void Update(uint32 diff) override
            {
                if (_events.Empty())
                    return;

                _events.Update(diff);

                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_DESPAWN_LEVIATHAN_VEHICLES:
                            // Eject all players from vehicles and make them untargetable.
                            // They will be despawned after a while
                            for (auto const& vehicleGuid : LeviathanVehicleGUIDs)
                                if (Creature* vehicleCreature = instance->GetCreature(vehicleGuid))
                                    DespawnLeviatanVehicle(vehicleCreature);
                            break;
                        case EVENT_LEVIATHAN_BREAK_DOOR:
                            if (Creature* leviathan = GetCreature(DATA_FLAME_LEVIATHAN))
                                leviathan->AI()->DoAction(ACTION_MOVE_TO_CENTER_POSITION);
                            if (GameObject* gameObject = instance->GetGameObject(LeviathanGateGUID))
                                gameObject->SetGoState(GO_STATE_ACTIVE_ALTERNATIVE);
                            break;
                        case EVENT_RESPAWN_ASSEMBLY_OF_IRON:
                            SetBossState(DATA_ASSEMBLY_OF_IRON, NOT_STARTED);
                            instance->SpawnGroupSpawn(SPAWN_GROUP_ASSEMBLY_OF_IRON, true);
                            break;
                        case EVENT_CREATE_TRAM_BUTTON:
                            CreateTramButton();
                            break;
                        case EVENT_OPEN_KEEPERS_GATE:
                            OpenKeepersGate();
                            break;
                        case EVENT_SARA_SCREAM:
                            // She cries for help until the raid stands before the prison, silent while nobody is near enough to load her grid
                            if (GetBossState(DATA_VEZAX) == DONE)
                                break;

                            if (Creature* sara = GetCreature(DATA_SARA))
                                if (sara->IsAIEnabled() && !sara->IsInCombat())
                                    sara->AI()->Talk(urand(0, 1)); // SAY_SARA_ULDUAR_SCREAM_1, SAY_SARA_ULDUAR_SCREAM_2
                            _events.ScheduleEvent(EVENT_SARA_SCREAM, urand(10, 20) * MINUTE * IN_MILLISECONDS);
                            break;
                        default:
                            break;
                    }
                }
            }

            void DespawnLeviatanVehicle(Creature* vehicleCreature)
            {
                if (Vehicle* vehicle = vehicleCreature->GetVehicleKit())
                {
                    vehicle->RemoveAllPassengers();
                    vehicleCreature->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    vehicleCreature->DespawnOrUnsummon(5 * MINUTE * IN_MILLISECONDS);
                }
            }

            void UpdateDoorState(GameObject* door) override
            {
                // Leviathan doors are set to DOOR_TYPE_ROOM except the one it uses to enter the room
                // which has to be set to DOOR_TYPE_PASSAGE
                if (door->GetEntry() == GO_LEVIATHAN_DOOR && door->GetPositionX() > 400.f)
                    door->SetGoState(GetBossState(DATA_FLAME_LEVIATHAN) == DONE ? GO_STATE_ACTIVE : GO_STATE_READY);
                else
                    InstanceScript::UpdateDoorState(door);
            }

            void AddDoor(GameObject* door, bool add) override
            {
                // Leviathan doors are South except the one it uses to enter the room
                // which is North and should not be used for boundary checks in BossAI::CheckBoundary()
                if (door->GetEntry() == GO_LEVIATHAN_DOOR && door->GetPositionX() > 400.f)
                {
                    if (add)
                        GetBossInfo(DATA_FLAME_LEVIATHAN)->door[DOOR_TYPE_PASSAGE].insert(door->GetGUID());
                    else
                        GetBossInfo(DATA_FLAME_LEVIATHAN)->door[DOOR_TYPE_PASSAGE].erase(door->GetGUID());

                    if (add)
                        UpdateDoorState(door);
                }
                else
                    InstanceScript::AddDoor(door, add);
            }

        private:
            EventMap _events;
            uint32 _algalonTimer;
            bool _summonAlgalon;
            bool _algalonSummoned;
            bool _summonObservationRingKeeper[4];
            bool _summonYSKeeper[4];
            uint32 _maxArmorItemLevel;
            uint32 _maxWeaponItemLevel;
            uint32 _CoUAchivePlayerDeathMask;
            bool _tramRiding;
            bool _keepersGateClosed; // all keepers are free, but the gate follows later
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_ulduar_InstanceMapScript(map);
        }
};

class go_ulduar_tram_button : public GameObjectScript
{
    public:
        go_ulduar_tram_button() : GameObjectScript("go_ulduar_tram_button") { }

        struct go_ulduar_tram_buttonAI : public GameObjectAI
        {
            go_ulduar_tram_buttonAI(GameObject* go) : GameObjectAI(go) { }

            bool GossipHello(Player* /*player*/) override
            {
                if (me->HasFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE))
                    return true;

                me->UseDoorOrButton(3 * IN_MILLISECONDS);
                if (InstanceScript* instance = me->GetInstanceScript())
                    instance->SetData(DATA_TRAM_BUTTON, me->GetEntry());
                return true;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetUlduarAI<go_ulduar_tram_buttonAI>(go);
        }
};

class spell_ulduar_teleporter : public SpellScriptLoader
{
    public:
        spell_ulduar_teleporter() : SpellScriptLoader("spell_ulduar_teleporter") { }

        class spell_ulduar_teleporter_SpellScript : public SpellScript
        {
            SpellCastResult CheckRequirement()
            {
                if (GetExplTargetUnit()->GetTypeId() != TYPEID_PLAYER)
                    return SPELL_FAILED_DONT_REPORT;

                if (GetExplTargetUnit()->IsInCombat())
                {
                    Spell::SendCastResult(GetExplTargetUnit()->ToPlayer(), GetSpellInfo(), 0, SPELL_FAILED_AFFECTING_COMBAT);
                    return SPELL_FAILED_AFFECTING_COMBAT;
                }

                return SPELL_CAST_OK;
            }

            void Register() override
            {
                OnCheckCast.Register(&spell_ulduar_teleporter_SpellScript::CheckRequirement);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_ulduar_teleporter_SpellScript();
        }
};
}

void AddSC_instance_ulduar()
{
    using namespace Ulduar;
    new instance_ulduar();
    new go_ulduar_tram_button();
    new spell_ulduar_teleporter();
}
