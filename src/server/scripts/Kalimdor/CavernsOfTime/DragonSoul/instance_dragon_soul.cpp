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

#include "AreaBoundary.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "GridDefines.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "TemporarySummon.h"
#include "dragon_soul.h"

namespace DragonSoul
{
ObjectData const creatureData[] =
{
    { BOSS_MORCHOK,                         DATA_MORCHOK                            },
    { NPC_KOHCROM,                          DATA_KOHCROM                            },
    { BOSS_WARLORD_ZONOZZ,                  DATA_WARLORD_ZONOZZ                     },
    { BOSS_YORSAHJ_THE_UNSLEEPING,          DATA_YORSAHJ_THE_UNSLEEPING             },
    { BOSS_HAGARA_THE_STORMBINDER,          DATA_HAGARA_THE_STORMBINDER             },
    { BOSS_ULTRAXION,                       DATA_ULTRAXION                          },
    { NPC_THRALL_WYRMREST_SUMMIT,           DATA_THRALL_WYRMREST_SUMMIT             },
    { NPC_ALEXSTRASZA_WYRMREST_SUMMIT,      DATA_ALEXSTRASZA_WYRMREST_SUMMIT        },
    { NPC_YSERA_WYRMREST_SUMMIT,            DATA_YSERA_WYRMREST_SUMMIT              },
    { NPC_NOZDORMU_WYRMREST_SUMMIT,         DATA_NOZDORMU_WYRMREST_SUMMIT           },
    { NPC_KALECGOS_WYRMREST_SUMMIT,         DATA_KALECGOS_WYRMREST_SUMMIT           },
    { NPC_THE_DRAGON_SOUL,                  DATA_THE_DRAGON_SOUL                    },
    { BOSS_WARMASTER_BLACKHORN,             DATA_WARMASTER_BLACKHORN                },
    { NPC_GORIONA,                          DATA_GORIONA                            },
    { NPC_THE_SKYFIRE,                      DATA_SKYFIRE                            },
    { BOSS_SPINE_OF_DEATHWING,              DATA_SPINE_OF_DEATHWING                 },
    { NPC_DEATHWING_WYRMREST,               DATA_DEATHWING_WYRMREST                 },
    { NPC_LORD_AFRASASTRASZ,                DATA_LORD_AFRASASTRASZ                  },
    { NPC_IMAGE_OF_TYRYGOSA,                DATA_IMAGE_OF_TYRYGOSA                  },
    { NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY,    DATA_TRAVEL_TO_THE_EYE_OF_ETERNITY      },
    { BOSS_MADNESS_OF_DEATHWING,            DATA_MADNESS_OF_DEATHWING               },
    { NPC_DEATHWING_MADNESS_OF_DEATHWING,   DATA_DEATHWING_MADNESS_OF_DEATHWING     },
    { NPC_THRALL_MADNESS_OF_DEATHWING,      DATA_THRALL_MADNESS_OF_DEATHWING        },
    { NPC_YSERA_MADNESS_OF_DEATHWING,       DATA_YSERA_MADNESS_OF_DEATHWING         },
    { NPC_ALEXSTRASZA_MADNESS_OF_DEATHWING, DATA_ALEXSTRASZA_MADNESS_OF_DEATHWING   },
    { NPC_NOZDORMU_MADNESS_OF_DEATHWING,    DATA_NOZDORMU_MADNESS_OF_DEATHWING      },
    { NPC_KALECGOS_MADNESS_OF_DEATHWING,    DATA_KALECGOS_MADNESS_OF_DEATHWING      },
    { NPC_TAIL_TENTACLE,                    DATA_TAIL_TENTACLE_MADNESS_OF_DEATHWING },
    { 0,                                    0                                       } // END
};

ObjectData const gameobjectData[] =
{
    { 0, 0 } // END
};

DoorData const doorData[] =
{
    { 0, 0, DOOR_TYPE_ROOM } // END
};

BossBoundaryData const boundaries =
{
    { DATA_MORCHOK,                 new CircleBoundary(Position(-1981.03f, -2409.3f), 130.0) },
    { DATA_WARLORD_ZONOZZ,          new CircleBoundary(ZonozzCenterPosition, 120.0)          },
    { DATA_YORSAHJ_THE_UNSLEEPING,  new CircleBoundary(YorsahjCenterPosition, 130.0)         },
    { DATA_HAGARA_THE_STORMBINDER,  new CircleBoundary(HagaraCenterPosition, 60.0)           }
};

// Speeches in which several creatures take part
enum Scenes : uint8
{
    SCENE_SIEGE_FIRST_GROUP = 0,    // The first elemental of the first group on the road to the temple is dead
    SCENE_SIEGE_LAST_GROUP,         // The last group in front of Morchok is under attack
    SCENE_SIEGE_BROKEN,
    SCENE_SUMMIT,
    SCENE_RITUAL,                   // Kalecgos has been told about the Focusing Iris
    SCENE_ULTRAXION_DEFEATED,
    SCENE_MAELSTROM                 // Thrall has been told that the Destroyer is defeated
};

enum SceneTexts
{
    // Morchok
    SAY_MORCHOK_FIRST_GROUP     = 8,
    SAY_MORCHOK_COWARDS         = 9,
    SAY_MORCHOK_LAST_GROUP      = 10,
    SAY_MORCHOK_RUBBLE          = 11,

    // Lord Afrasastrasz
    SAY_AFRASASTRASZ_ATTACK     = 0,
    SAY_AFRASASTRASZ_TYRYGOSA   = 1,
    SAY_AFRASASTRASZ_ADVANCE    = 2,
    SAY_AFRASASTRASZ_DEFEND     = 3,
    SAY_AFRASASTRASZ_VICTORY    = 4,

    // Image of Tyrygosa
    SAY_TYRYGOSA_DEFENSES       = 0,
    SAY_TYRYGOSA_HURRY          = 1,

    // Warlord Zon'ozz and Yor'sahj the Unsleeping, the whisper with the translation is the next group
    SAY_ZONOZZ_INTRO            = 20,
    SAY_YORSAHJ_INTRO           = 28,

    // Wyrmrest Summit
    SAY_THRALL_NO_USE           = 4,
    SAY_THRALL_I_SEE            = 5,
    SAY_THRALL_NO_CHOICE        = 6,
    SAY_THRALL_BURDEN           = 7,
    SAY_THRALL_PROTECT          = 8,
    SAY_THRALL_READY            = 9,
    SAY_THRALL_VICTORY          = 3,
    SAY_ALEXSTRASZA_LOST        = 3,
    SAY_ALEXSTRASZA_RITUAL      = 4,
    SAY_ALEXSTRASZA_VICTORY     = 2,
    SAY_YSERA_TRAP              = 3,
    SAY_YSERA_PRAISE            = 4,
    SAY_NOZDORMU_RITUAL         = 2,
    SAY_KALECGOS_NOT_NECESSARILY = 2,
    SAY_KALECGOS_FOCUSING_IRIS  = 3,
    SAY_KALECGOS_OPEN_THE_WAY   = 4,
    SAY_KALECGOS_RITUAL         = 5,
    SAY_KALECGOS_MAELSTROM      = 6,

    // Sky Captain Swayze
    SAY_SWAYZE_WELCOME          = 10,

    // Maelstrom
    SAY_THRALL_DESTROYER_FALLEN = 0,
    SAY_ALEXSTRASZA_IMPOSSIBLE  = 4,
    SAY_ALEXSTRASZA_CACHE       = 5,
    SAY_NOZDORMU_HURRY          = 5
};

struct SceneLine
{
    Scenes Scene;
    Milliseconds Time;
    uint32 Speaker;
    uint8 TextGroup;
};

static SceneLine const SceneLines[] =
{
    { SCENE_SIEGE_FIRST_GROUP,  0s,             DATA_MORCHOK,                       SAY_MORCHOK_FIRST_GROUP      },
    { SCENE_SIEGE_FIRST_GROUP,  9s,             DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_ATTACK      },
    { SCENE_SIEGE_FIRST_GROUP,  20s,            DATA_IMAGE_OF_TYRYGOSA,             SAY_TYRYGOSA_DEFENSES        },
    { SCENE_SIEGE_FIRST_GROUP,  31s,            DATA_IMAGE_OF_TYRYGOSA,             SAY_TYRYGOSA_HURRY           },
    { SCENE_SIEGE_FIRST_GROUP,  38s,            DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_TYRYGOSA    },
    { SCENE_SIEGE_FIRST_GROUP,  47s,            DATA_MORCHOK,                       SAY_MORCHOK_COWARDS          },
    { SCENE_SIEGE_LAST_GROUP,   0s,             DATA_MORCHOK,                       SAY_MORCHOK_LAST_GROUP       },
    { SCENE_SIEGE_LAST_GROUP,   9s,             DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_ADVANCE     },
    { SCENE_SIEGE_LAST_GROUP,   21s,            DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_DEFEND      },
    { SCENE_SIEGE_LAST_GROUP,   31s,            DATA_MORCHOK,                       SAY_MORCHOK_RUBBLE           },
    { SCENE_SIEGE_BROKEN,       10s + 500ms,    DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_VICTORY     },
    { SCENE_SUMMIT,             5s,             DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_NO_USE            },
    { SCENE_SUMMIT,             18s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_LOST         },
    { SCENE_SUMMIT,             23s,            DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_NOT_NECESSARILY },
    { SCENE_SUMMIT,             32s + 500ms,    DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_FOCUSING_IRIS   },
    { SCENE_SUMMIT,             45s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_I_SEE             },
    { SCENE_SUMMIT,             52s + 500ms,    DATA_YSERA_WYRMREST_SUMMIT,         SAY_YSERA_TRAP               },
    { SCENE_SUMMIT,             64s + 500ms,    DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_NO_CHOICE         },
    { SCENE_SUMMIT,             72s + 500ms,    DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_OPEN_THE_WAY    },
    { SCENE_RITUAL,             0s,             DATA_YSERA_WYRMREST_SUMMIT,         SAY_YSERA_PRAISE             },
    { SCENE_RITUAL,             4s,             DATA_NOZDORMU_WYRMREST_SUMMIT,      SAY_NOZDORMU_RITUAL          },
    { SCENE_RITUAL,             7s,             DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_RITUAL          },
    { SCENE_RITUAL,             12s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_RITUAL       },
    { SCENE_RITUAL,             25s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_BURDEN            },
    { SCENE_RITUAL,             30s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_PROTECT           },
    { SCENE_RITUAL,             39s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_READY             },
    { SCENE_ULTRAXION_DEFEATED, 23s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_VICTORY      },
    { SCENE_ULTRAXION_DEFEATED, 32s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_VICTORY           },
    { SCENE_ULTRAXION_DEFEATED, 53s,            DATA_SKY_CAPTAIN_SWAYZE_DOCKED,     SAY_SWAYZE_WELCOME           },
    { SCENE_ULTRAXION_DEFEATED, 67s,            DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_MAELSTROM       },
    { SCENE_MAELSTROM,          0s,             DATA_THRALL_MADNESS_OF_DEATHWING,       SAY_THRALL_DESTROYER_FALLEN },
    { SCENE_MAELSTROM,          10s + 500ms,    DATA_ALEXSTRASZA_MADNESS_OF_DEATHWING,  SAY_ALEXSTRASZA_IMPOSSIBLE  },
    { SCENE_MAELSTROM,          18s + 500ms,    DATA_ALEXSTRASZA_MADNESS_OF_DEATHWING,  SAY_ALEXSTRASZA_CACHE       },
    { SCENE_MAELSTROM,          30s,            DATA_NOZDORMU_MADNESS_OF_DEATHWING,     SAY_NOZDORMU_HURRY          }
};

enum InstanceEvents
{
    // The lines of the scenes use their index as event id
    EVENT_SUMMON_IMAGE_OF_TYRYGOSA  = 100,
    EVENT_DISMISS_IMAGE_OF_TYRYGOSA,
    EVENT_DESTROY_SIEGE_ENEMIES,
    EVENT_MIDDLE_COLUMN_ENTERS_TEMPLE,
    EVENT_OUTER_COLUMNS_ENTER_TEMPLE,
    EVENT_ATTACK_GATES,
    EVENT_OPEN_EYE_OF_ETERNITY,
    EVENT_RITUAL_EXPLAINED,
    EVENT_DOCK_SKYFIRE,
    EVENT_VICTORY_CELEBRATED
};

static Position const FirstSiegeGroupPosition   = { -2228.f, -2401.f, 85.4f };
static Position const LastSiegeGroupPosition    = { -2054.f, -2407.f, 73.3f };
static Position const SiegeEntrancePosition      = { -2306.f, -2420.f, 83.9f };
static Position const DeathwingSpawnPosition    = { -1383.7f, -2412.7f, 201.4f };
static constexpr float const SiegeGroupRadius   = 35.f;
static constexpr float const SiegeEasternEdge   = -2560.f;
static constexpr float const SiegeColumnLength  = 40.f;
static constexpr float const MawRadius          = 120.f;
static constexpr float const MawEntranceHeight  = 100.f;
static constexpr float const SummitRadius       = 45.f;
static constexpr float const SummitShipDistance = 200.f;
static constexpr float const TempleRadius       = 800.f;
static constexpr float const MinFallHeight      = 10.f;

// A column of the army advances to the next stage when no enemy is left in front of these lines (x coordinate)
static constexpr float const SiegeStageLines[SIEGE_COLUMN_COUNT][SIEGE_STAGE_MORCHOK] =
{
    { -2170.f, -2090.f, -2030.f },
    { -2170.f, -2085.f, -2030.f },
    { -2170.f, -2120.f, -2060.f }
};

struct SiegeEnemy
{
    ObjectGuid Guid;
    SiegeColumn Column;
    float PositionX;
};

class instance_dragon_soul : public InstanceMapScript
{
public:
    instance_dragon_soul() : InstanceMapScript(DSScriptName, DragonSoulMapId) { }

    struct instance_dragon_soul_InstanceMapScript : public InstanceScript
    {
        instance_dragon_soul_InstanceMapScript(InstanceMap* map) : InstanceScript(map), _siegeStages(), _playedScenes(0), _zonozzIntroDone(false), _yorsahjIntroDone(false),
            _summitSpeech(NOT_STARTED), _eyeOfEternityWaves(0), _ritualSpeech(NOT_STARTED), _twilightAssault(NOT_STARTED), _maelstromSpeech(NOT_STARTED), _summitPrepared(false), _skyfireDocked(false), _checkTimer(1 * IN_MILLISECONDS)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadBossBoundaries(boundaries);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameobjectData);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_YSERA_MADNESS_OF_DEATHWING:
                case NPC_ALEXSTRASZA_MADNESS_OF_DEATHWING:
                case NPC_NOZDORMU_MADNESS_OF_DEATHWING:
                case NPC_KALECGOS_MADNESS_OF_DEATHWING:
                    creature->setActive(true); // Ugly as fuck but the boss area is just too big...
                    break;
                case NPC_VALEERA:
                case NPC_EIENDORMI:
                case NPC_NETHESTRASZ:
                case NPC_TYRYGOSA:
                case NPC_THRALL_WYRMREST_SUMMIT:
                case NPC_DEATHWING_WYRMREST:
                case NPC_TRAVEL_TO_WYRMREST_TEMPLE:
                case NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY:
                case NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE:
                case NPC_TRAVEL_TO_WYRMREST_SUMMIT:
                case NPC_TRAVEL_TO_THE_MAELSTROM:
                case NPC_TRAVEL_TO_WYRMREST_BASE:
                case NPC_LORD_AFRASASTRASZ:
                case NPC_WYRMREST_DEFENDER_1:
                case NPC_WYRMREST_DEFENDER_2:
                case NPC_WYRMREST_CAPTAIN:
                case NPC_WYRMREST_PROTECTOR:
                case NPC_CRIMSON_LIFEBINDER:
                    _progressObservers.insert(creature->GetGUID());
                    break;
                case NPC_SKY_CAPTAIN_SWAYZE:
                    AddObject(creature, GetSwayzeType(creature), true);
                    break;
                case NPC_EARTHEN_DESTROYER:
                case NPC_ANCIENT_WATER_LORD:
                    if (creature->GetExactDist2d(&FirstSiegeGroupPosition) < SiegeGroupRadius)
                        _firstSiegeGroup.insert(creature->GetGUID());
                    else if (creature->GetExactDist2d(&LastSiegeGroupPosition) < SiegeGroupRadius)
                        _lastSiegeGroup.insert(creature->GetGUID());
                    [[fallthrough]];
                case NPC_EARTHEN_SOLDIER:
                case NPC_SIEGE_TWILIGHT_PORTAL:
                case NPC_TWILIGHT_SIEGE_CAPTAIN:
                    _siegeEnemies.push_back({ creature->GetGUID(), GetSiegeColumn(creature->GetPositionY()), creature->GetPositionX() });
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _progressObservers.erase(creature->GetGUID());
            if (creature->GetEntry() == NPC_SKY_CAPTAIN_SWAYZE)
                AddObject(creature, GetSwayzeType(creature), false);
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (_firstSiegeGroup.count(unit->GetGUID()) && GetBossState(DATA_MORCHOK) != DONE)
                PlayScene(SCENE_SIEGE_FIRST_GROUP);
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_SUMMIT_SPEECH:
                    return _summitSpeech;
                case DATA_EYE_OF_ETERNITY_WAVES:
                    return GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE ? EyeOfEternityWaveCount : _eyeOfEternityWaves;
                case DATA_RITUAL_SPEECH:
                    return _ritualSpeech;
                case DATA_TWILIGHT_ASSAULT:
                    return _twilightAssault;
                case DATA_SKYFIRE_DOCKED:
                    return _skyfireDocked;
                case DATA_MAELSTROM_SPEECH:
                    return GetBossState(DATA_MADNESS_OF_DEATHWING) == DONE ? uint32(DONE) : _maelstromSpeech;
                default:
                    return 0;
            }
        }

        void SetData(uint32 type, uint32 value) override
        {
            switch (type)
            {
                case DATA_EYE_OF_ETERNITY_WAVES:
                    _eyeOfEternityWaves = value;
                    SaveToDB();
                    if (value >= EyeOfEternityWaveCount)
                        if (Creature* hagara = GetCreature(DATA_HAGARA_THE_STORMBINDER))
                            if (hagara->IsAIEnabled())
                                hagara->AI()->SetData(DATA_EYE_OF_ETERNITY_WAVES, value);
                    break;
                case DATA_RITUAL_SPEECH:
                    PlayScene(SCENE_RITUAL);
                    break;
                case DATA_MAELSTROM_SPEECH:
                    PlayScene(SCENE_MAELSTROM);
                    break;
                case DATA_TWILIGHT_ASSAULT:
                    _twilightAssault = value;
                    if (value == DONE)
                        SaveToDB();
                    // Deathwing waits far away from the summit
                    instance->LoadGrid(DeathwingSpawnPosition.GetPositionX(), DeathwingSpawnPosition.GetPositionY());
                    NotifyObservers(DATA_TWILIGHT_ASSAULT, value);
                    break;
                default:
                    break;
            }
        }

        void Update(uint32 diff) override
        {
            if (!_summitPrepared)
            {
                _summitPrepared = true;
                if (GetBossState(DATA_ULTRAXION) == DONE)
                    DockSkyfire();
                else
                    instance->SpawnGroupSpawn(SPAWN_GROUP_SIEGE_OF_THE_SUMMIT);

                // The army would go back to the entrance if one of the two parts of the battlefield was unloaded
                for (Position const& position : { SiegeEntrancePosition, SummitCenterPosition })
                {
                    instance->LoadGrid(position.GetPositionX(), position.GetPositionY());
                    instance->SetUnloadLock(Trinity::ComputeGridCoord(position.GetPositionX(), position.GetPositionY()), true);
                }

                if (GetBossState(DATA_MORCHOK) == DONE)
                {
                    for (uint8 column = 0; column < SIEGE_COLUMN_COUNT; ++column)
                        SetSiegeStage(column, SIEGE_STAGE_TEMPLE_ARRIVED);
                    AttackGates();
                }
            }

            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
                ExecuteEvent(eventId);

            if (_checkTimer > diff)
            {
                _checkTimer -= diff;
                return;
            }
            _checkTimer = 1 * IN_MILLISECONDS;
            CheckScenes();
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            // The loading of a saved instance does not get past this point
            if (!InstanceScript::SetBossState(type, state))
                return false;

            NotifyObservers(DATA_BOSS_STATE_CHANGED, type);
            if (type == DATA_MORCHOK && state == DONE)
                PlayScene(SCENE_SIEGE_BROKEN);
            else if (type == DATA_ULTRAXION && state == DONE)
                PlayScene(SCENE_ULTRAXION_DEFEATED);
            else if ((type == DATA_WARLORD_ZONOZZ || type == DATA_YORSAHJ_THE_UNSLEEPING) && state == DONE)
            {
                for (ObjectGuid const& guid : _gateFighters[type])
                    if (Creature* fighter = instance->GetCreature(guid))
                        fighter->DespawnOrUnsummon();
                _gateFighters[type].clear();
            }

            return true;
        }

        bool CheckRequiredBosses(uint32 bossId, Player const* player = nullptr) const override
        {
            if (_SkipCheckRequiredBosses(player))
                return true;

            switch (bossId)
            {
                case DATA_WARLORD_ZONOZZ:
                case DATA_YORSAHJ_THE_UNSLEEPING:
                    return GetBossState(DATA_MORCHOK) == DONE;
                case DATA_HAGARA_THE_STORMBINDER:
                    return GetBossState(DATA_WARLORD_ZONOZZ) == DONE && GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) == DONE;
                case DATA_ULTRAXION:
                    return GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE;
                case DATA_WARMASTER_BLACKHORN:
                    return GetBossState(DATA_ULTRAXION) == DONE;
                case DATA_SPINE_OF_DEATHWING:
                    return GetBossState(DATA_WARMASTER_BLACKHORN) == DONE;
                case DATA_MADNESS_OF_DEATHWING:
                    return GetBossState(DATA_SPINE_OF_DEATHWING) == DONE;
                default:
                    return true;
            }
        }

        void OnPlayerEnter(Player* player) override
        {
            if (GetBossState(DATA_MADNESS_OF_DEATHWING) == DONE && instance->GetAreaId(player->GetPhaseShift(), *player) == MaelstromAreaId)
                player->CastSpell(player, SPELL_CALM_MAELSTROM_SKYBOX);

            // Somebody left the game on the back of a drake or while falling into a maw
            if (player->IsAlive() && player->GetExactDist2d(&SummitCenterPosition) < TempleRadius)
            {
                float const ground = instance->GetHeight(player->GetPhaseShift(), *player, true, 400.f);
                if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground > MinFallHeight)
                    player->CastSpell(player, SPELL_PARACHUTE, true);
            }
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << uint32(_summitSpeech == DONE) << ' ' << _eyeOfEternityWaves << ' ' << uint32(_ritualSpeech == DONE) << ' ' << uint32(_twilightAssault == DONE) << ' '
                << uint32(_maelstromSpeech == DONE) << ' ';
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // Older saves do not have these values
            uint32 speechDone = 0;
            uint32 waves = 0;
            uint32 ritualDone = 0;
            uint32 assaultDone = 0;
            uint32 maelstromDone = 0;
            data >> speechDone >> waves >> ritualDone >> assaultDone >> maelstromDone;
            if (speechDone)
                _summitSpeech = DONE;
            _eyeOfEternityWaves = waves;
            if (ritualDone)
                _ritualSpeech = DONE;
            if (assaultDone)
                _twilightAssault = DONE;
            if (maelstromDone)
                _maelstromSpeech = DONE;
        }

    private:
        void NotifyObservers(uint32 type, uint32 value)
        {
            for (ObjectGuid const& guid : _progressObservers)
                if (Creature* observer = instance->GetCreature(guid))
                    if (observer->IsAIEnabled())
                        observer->AI()->SetData(type, value);
        }

        // She stands on the ship beside the summit and on the ship which is attacked by Warmaster Blackhorn
        static uint32 GetSwayzeType(Creature const* swayze)
        {
            return swayze->GetExactDist2d(&SummitCenterPosition) < SummitShipDistance ? DATA_SKY_CAPTAIN_SWAYZE_DOCKED : DATA_SKY_CAPTAIN_SWAYZE;
        }

        void DockSkyfire()
        {
            instance->SpawnGroupSpawn(SPAWN_GROUP_DOCKED_SKYFIRE);
            _skyfireDocked = true;
            NotifyObservers(DATA_SKYFIRE_DOCKED, true);
        }

        // Every scene is played only once
        void PlayScene(Scenes scene)
        {
            if (_playedScenes & (1 << scene))
                return;

            _playedScenes |= 1 << scene;
            // Nobody talks about the siege any longer when Morchok has been defeated quickly
            if (scene == SCENE_SIEGE_BROKEN)
            {
                _events.CancelEvent(EVENT_SUMMON_IMAGE_OF_TYRYGOSA);
                _events.RescheduleEvent(EVENT_DISMISS_IMAGE_OF_TYRYGOSA, 1ms);
            }

            for (uint32 i = 0; i < std::size(SceneLines); ++i)
            {
                if (SceneLines[i].Scene == scene)
                    _events.ScheduleEvent(i + 1, SceneLines[i].Time + 1ms);
                else if (scene == SCENE_SIEGE_BROKEN && SceneLines[i].Scene < scene)
                    _events.CancelEvent(i + 1);
            }

            switch (scene)
            {
                case SCENE_SIEGE_FIRST_GROUP:
                    _events.ScheduleEvent(EVENT_SUMMON_IMAGE_OF_TYRYGOSA, 19s);
                    _events.ScheduleEvent(EVENT_DISMISS_IMAGE_OF_TYRYGOSA, 41s);
                    break;
                case SCENE_SIEGE_BROKEN:
                    _events.ScheduleEvent(EVENT_DESTROY_SIEGE_ENEMIES, 1s + 500ms);
                    _events.ScheduleEvent(EVENT_MIDDLE_COLUMN_ENTERS_TEMPLE, 2s + 500ms);
                    _events.ScheduleEvent(EVENT_OUTER_COLUMNS_ENTER_TEMPLE, 3s);
                    _events.ScheduleEvent(EVENT_ATTACK_GATES, 55s);
                    break;
                case SCENE_SUMMIT:
                    _summitSpeech = IN_PROGRESS;
                    _events.ScheduleEvent(EVENT_OPEN_EYE_OF_ETERNITY, 74s);
                    break;
                case SCENE_RITUAL:
                    _ritualSpeech = IN_PROGRESS;
                    _events.ScheduleEvent(EVENT_RITUAL_EXPLAINED, 41s);
                    instance->LoadGrid(DeathwingSpawnPosition.GetPositionX(), DeathwingSpawnPosition.GetPositionY());
                    NotifyObservers(DATA_RITUAL_SPEECH, IN_PROGRESS);
                    break;
                case SCENE_ULTRAXION_DEFEATED:
                    _events.ScheduleEvent(EVENT_DOCK_SKYFIRE, 48s + 500ms);
                    break;
                case SCENE_MAELSTROM:
                    _maelstromSpeech = IN_PROGRESS;
                    _events.ScheduleEvent(EVENT_VICTORY_CELEBRATED, 32s);
                    break;
                default:
                    break;
            }
        }

        void ExecuteEvent(uint32 eventId)
        {
            switch (eventId)
            {
                case EVENT_SUMMON_IMAGE_OF_TYRYGOSA:
                    if (Creature* afrasastrasz = GetCreature(DATA_LORD_AFRASASTRASZ))
                        afrasastrasz->CastSpell(afrasastrasz, SPELL_SUMMON_IMAGE_OF_TYRYGOSA, true);
                    break;
                case EVENT_DISMISS_IMAGE_OF_TYRYGOSA:
                    if (Creature* image = GetCreature(DATA_IMAGE_OF_TYRYGOSA))
                        image->DespawnOrUnsummon();
                    break;
                case EVENT_DESTROY_SIEGE_ENEMIES:
                    for (SiegeEnemy const& enemy : _siegeEnemies)
                        if (Creature* creature = instance->GetCreature(enemy.Guid))
                        {
                            // The portals close, nothing is left of them
                            if (creature->GetEntry() == NPC_SIEGE_TWILIGHT_PORTAL)
                                creature->DespawnOrUnsummon();
                            else if (creature->IsAlive())
                                creature->KillSelf();
                        }
                    _siegeEnemies.clear();
                    break;
                case EVENT_MIDDLE_COLUMN_ENTERS_TEMPLE:
                    SetSiegeStage(SIEGE_COLUMN_MIDDLE, SIEGE_STAGE_TEMPLE);
                    break;
                case EVENT_OUTER_COLUMNS_ENTER_TEMPLE:
                    SetSiegeStage(SIEGE_COLUMN_WEST, SIEGE_STAGE_TEMPLE);
                    SetSiegeStage(SIEGE_COLUMN_EAST, SIEGE_STAGE_TEMPLE);
                    break;
                case EVENT_ATTACK_GATES:
                    AttackGates();
                    break;
                case EVENT_OPEN_EYE_OF_ETERNITY:
                    _summitSpeech = DONE;
                    SaveToDB();
                    // The portal appears, it is the target of the beam from Kalecgos' hands
                    NotifyObservers(DATA_SUMMIT_SPEECH, DONE);
                    if (Creature* kalecgos = GetCreature(DATA_KALECGOS_WYRMREST_SUMMIT))
                        kalecgos->CastSpell(kalecgos, SPELL_OPEN_EYE_OF_ETERNITY_PORTAL);
                    break;
                case EVENT_RITUAL_EXPLAINED:
                    _ritualSpeech = DONE;
                    SaveToDB();
                    NotifyObservers(DATA_RITUAL_SPEECH, DONE);
                    break;
                case EVENT_DOCK_SKYFIRE:
                    // The ship arrives while everybody watches the film
                    if (Creature* thrall = GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
                        thrall->CastSpell(thrall, SPELL_PLAY_MOVIE_DEATHWING_1, true);
                    instance->SpawnGroupDespawn(SPAWN_GROUP_SIEGE_OF_THE_SUMMIT, true);
                    DockSkyfire();
                    break;
                case EVENT_VICTORY_CELEBRATED:
                    _maelstromSpeech = DONE;
                    SaveToDB();
                    break;
                default:
                {
                    // Nobody talks about the siege when the fight against him has already started
                    SceneLine const& line = SceneLines[eventId - 1];
                    if (Creature* speaker = GetCreature(line.Speaker))
                        if (speaker->IsAlive() && !speaker->IsEngaged() && speaker->IsAIEnabled())
                            speaker->AI()->Talk(line.TextGroup);
                    break;
                }
            }
        }

        void SetSiegeStage(uint8 column, SiegeStage stage)
        {
            _siegeStages[column] = stage;
            NotifyObservers(DATA_SIEGE_STAGE + column, stage);
        }

        // The servants of the Old Gods come out of the maws whose generals are alive
        void AttackGates()
        {
            for (auto const& [general, column] : { std::make_pair(DATA_WARLORD_ZONOZZ, SIEGE_COLUMN_WEST), std::make_pair(DATA_YORSAHJ_THE_UNSLEEPING, SIEGE_COLUMN_EAST) })
            {
                if (GetBossState(general) == DONE)
                    continue;

                std::list<TempSummon*> fighters;
                instance->SummonCreatureGroup(column, &fighters);
                for (TempSummon* fighter : fighters)
                {
                    _gateFighters[general].push_back(fighter->GetGUID());
                    // Nobody is near them while the raid fights in the other maw
                    instance->SetUnloadLock(Trinity::ComputeGridCoord(fighter->GetPositionX(), fighter->GetPositionY()), true);
                }
            }
        }

        // Every column follows the raid as far as its way is free
        void AdvanceSiegeArmy()
        {
            if (std::all_of(_siegeStages.begin(), _siegeStages.end(), [](SiegeStage stage) { return stage >= SIEGE_STAGE_MORCHOK; }))
                return;

            std::array<uint8, SIEGE_COLUMN_COUNT> freeStages;
            freeStages.fill(SIEGE_STAGE_MORCHOK);
            for (SiegeEnemy const& enemy : _siegeEnemies)
            {
                Creature* creature = instance->GetCreature(enemy.Guid);
                if (!creature || !creature->IsAlive() || creature->GetHomePosition().GetPositionY() < SiegeEasternEdge)
                    continue;

                uint8& freeStage = freeStages[enemy.Column];
                while (freeStage > SIEGE_STAGE_ENTRANCE && enemy.PositionX < SiegeStageLines[enemy.Column][freeStage - 1])
                    --freeStage;
            }

            Creature const* leader = GetCreature(DATA_LORD_AFRASASTRASZ);
            bool const isMiddleColumnAhead = leader && leader->GetExactDist2d(&SiegeEntrancePosition) > SiegeColumnLength;
            for (uint8 column = 0; column < SIEGE_COLUMN_COUNT; ++column)
            {
                if (_siegeStages[column] >= SIEGE_STAGE_MORCHOK)
                    continue;

                // The outer columns follow the middle one on the road as long as their own way is blocked
                if (freeStages[column] < SIEGE_STAGE_MORCHOK && freeStages[SIEGE_COLUMN_MIDDLE] == SIEGE_STAGE_MORCHOK && isMiddleColumnAhead)
                    SetSiegeStage(column, SIEGE_STAGE_MORCHOK_ROAD);
                else if (freeStages[column] > _siegeStages[column])
                    SetSiegeStage(column, SiegeStage(freeStages[column]));
            }
        }

        void CheckScenes()
        {
            if (GetBossState(DATA_MORCHOK) != DONE)
            {
                if (std::any_of(_lastSiegeGroup.begin(), _lastSiegeGroup.end(), [this](ObjectGuid const& guid)
                {
                    Creature* creature = instance->GetCreature(guid);
                    return creature && creature->IsEngaged();
                }))
                    PlayScene(SCENE_SIEGE_LAST_GROUP);
                AdvanceSiegeArmy();
                return;
            }

            // The generals of the Old Gods notice the first player who falls into their maw
            if (!_zonozzIntroDone && IsPlayerNear(ZonozzCenterPosition, MawRadius, ZonozzCenterPosition.GetPositionZ() - 20.f, MawEntranceHeight))
            {
                _zonozzIntroDone = true;
                TalkAboutArrival(DATA_WARLORD_ZONOZZ, SAY_ZONOZZ_INTRO);
            }

            if (!_yorsahjIntroDone && IsPlayerNear(YorsahjCenterPosition, MawRadius, YorsahjCenterPosition.GetPositionZ() - 20.f, MawEntranceHeight))
            {
                _yorsahjIntroDone = true;
                TalkAboutArrival(DATA_YORSAHJ_THE_UNSLEEPING, SAY_YORSAHJ_INTRO);
            }

            if (_summitSpeech == NOT_STARTED && GetBossState(DATA_WARLORD_ZONOZZ) == DONE && GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) == DONE && GetBossState(DATA_HAGARA_THE_STORMBINDER) != DONE)
                if (IsPlayerNear(SummitCenterPosition, SummitRadius, SummitCenterPosition.GetPositionZ() - 10.f, SummitCenterPosition.GetPositionZ() + 15.f))
                    PlayScene(SCENE_SUMMIT);
        }

        void TalkAboutArrival(uint32 bossId, uint8 textGroup)
        {
            if (Creature* boss = GetCreature(bossId))
                if (boss->IsAlive() && !boss->IsEngaged() && boss->IsAIEnabled())
                    TalkWithTranslation(boss, textGroup, textGroup + 1, true);
        }

        bool IsPlayerNear(Position const& position, float radius, float minZ, float maxZ) const
        {
            for (MapReference const& ref : instance->GetPlayers())
                if (Player const* player = ref.GetSource())
                    if (player->IsAlive() && !player->IsGameMaster() && player->GetExactDist2d(&position) < radius && player->GetPositionZ() > minZ && player->GetPositionZ() < maxZ)
                        return true;

            return false;
        }

        EventMap _events;
        GuidSet _progressObservers;
        GuidSet _firstSiegeGroup;
        GuidSet _lastSiegeGroup;
        std::vector<SiegeEnemy> _siegeEnemies;
        std::array<SiegeStage, SIEGE_COLUMN_COUNT> _siegeStages;
        std::unordered_map<uint32, GuidVector> _gateFighters; // The key is the general whose servants attack
        uint32 _playedScenes;
        bool _zonozzIntroDone;
        bool _yorsahjIntroDone;
        uint32 _summitSpeech;
        uint32 _eyeOfEternityWaves;
        uint32 _ritualSpeech;
        uint32 _twilightAssault;
        uint32 _maelstromSpeech;
        bool _summitPrepared;
        bool _skyfireDocked;
        uint32 _checkTimer;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_dragon_soul_InstanceMapScript(map);
    }
};

// Criteria 18672 - Stood in the Fire: since patch 4.3.0 the achievement is granted for a death in one of the two battles against Deathwing
class achievement_stood_in_the_fire : public AchievementCriteriaScript
{
public:
    achievement_stood_in_the_fire() : AchievementCriteriaScript("achievement_stood_in_the_fire") { }

    bool OnCheck(Player* source, Unit* /*target*/) override
    {
        if (!source || source->GetMapId() != DragonSoulMapId)
            return false;

        InstanceScript* instance = source->GetInstanceScript();
        return instance && (instance->GetBossState(DATA_SPINE_OF_DEATHWING) == IN_PROGRESS || instance->GetBossState(DATA_MADNESS_OF_DEATHWING) == IN_PROGRESS);
    }
};
}

void AddSC_instance_dragon_soul()
{
    using namespace DragonSoul;
    new instance_dragon_soul();
    new achievement_stood_in_the_fire();
}
