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
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "ScriptMgr.h"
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
    { BOSS_WARMASTER_BLACKHORN,             DATA_WARMASTER_BLACKHORN                },
    { NPC_GORIONA,                          DATA_GORIONA                            },
    { NPC_THE_SKYFIRE,                      DATA_SKYFIRE                            },
    { NPC_SKY_CAPTAIN_SWAYZE,               DATA_SKY_CAPTAIN_SWAYZE                 },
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
    { DATA_WARLORD_ZONOZZ,          new CircleBoundary(ZonozzCenterPosition, 100.0)          },
    { DATA_YORSAHJ_THE_UNSLEEPING,  new CircleBoundary(YorsahjCenterPosition, 100.0)         },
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
    SCENE_ULTRAXION_DEFEATED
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
    SAY_SWAYZE_WELCOME          = 10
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
    { SCENE_SIEGE_BROKEN,       7s,             DATA_LORD_AFRASASTRASZ,             SAY_AFRASASTRASZ_VICTORY     },
    { SCENE_SUMMIT,             0s,             DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_NO_USE            },
    { SCENE_SUMMIT,             13s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_LOST         },
    { SCENE_SUMMIT,             18s,            DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_NOT_NECESSARILY },
    { SCENE_SUMMIT,             27s + 500ms,    DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_FOCUSING_IRIS   },
    { SCENE_SUMMIT,             40s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_I_SEE             },
    { SCENE_SUMMIT,             47s + 500ms,    DATA_YSERA_WYRMREST_SUMMIT,         SAY_YSERA_TRAP               },
    { SCENE_SUMMIT,             59s + 500ms,    DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_NO_CHOICE         },
    { SCENE_SUMMIT,             67s + 500ms,    DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_OPEN_THE_WAY    },
    { SCENE_RITUAL,             0s,             DATA_YSERA_WYRMREST_SUMMIT,         SAY_YSERA_PRAISE             },
    { SCENE_RITUAL,             4s,             DATA_NOZDORMU_WYRMREST_SUMMIT,      SAY_NOZDORMU_RITUAL          },
    { SCENE_RITUAL,             7s,             DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_RITUAL          },
    { SCENE_RITUAL,             12s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_RITUAL       },
    { SCENE_RITUAL,             25s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_BURDEN            },
    { SCENE_RITUAL,             30s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_PROTECT           },
    { SCENE_RITUAL,             39s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_READY             },
    { SCENE_ULTRAXION_DEFEATED, 23s,            DATA_ALEXSTRASZA_WYRMREST_SUMMIT,   SAY_ALEXSTRASZA_VICTORY      },
    { SCENE_ULTRAXION_DEFEATED, 31s,            DATA_THRALL_WYRMREST_SUMMIT,        SAY_THRALL_VICTORY           },
    { SCENE_ULTRAXION_DEFEATED, 51s,            DATA_SKY_CAPTAIN_SWAYZE,            SAY_SWAYZE_WELCOME           },
    { SCENE_ULTRAXION_DEFEATED, 68s,            DATA_KALECGOS_WYRMREST_SUMMIT,      SAY_KALECGOS_MAELSTROM       }
};

enum InstanceEvents
{
    // The lines of the scenes use their index as event id
    EVENT_SUMMON_IMAGE_OF_TYRYGOSA  = 100,
    EVENT_DISMISS_IMAGE_OF_TYRYGOSA,
    EVENT_OPEN_EYE_OF_ETERNITY,
    EVENT_EYE_OF_ETERNITY_OPENED,
    EVENT_RITUAL_EXPLAINED,
    EVENT_PLAY_DEATHWING_MOVIE,
    EVENT_DOCK_SKYFIRE
};

static Position const FirstSiegeGroupPosition   = { -2228.f, -2401.f, 85.4f };
static Position const LastSiegeGroupPosition    = { -2054.f, -2407.f, 73.3f };
static Position const DeathwingSpawnPosition    = { -1383.7f, -2412.7f, 201.4f };
static Position const SwayzeSpawnPosition       = { 13463.f, -12140.f, 151.2f };
static constexpr float const SiegeGroupRadius   = 35.f;
static constexpr float const MawRadius          = 120.f;
static constexpr float const MawEntranceHeight  = 100.f;
static constexpr float const SummitRadius       = 45.f;

class instance_dragon_soul : public InstanceMapScript
{
public:
    instance_dragon_soul() : InstanceMapScript(DSScriptName, 967) { }

    struct instance_dragon_soul_InstanceMapScript : public InstanceScript
    {
        instance_dragon_soul_InstanceMapScript(InstanceMap* map) : InstanceScript(map), _playedScenes(0), _zonozzIntroDone(false), _yorsahjIntroDone(false),
            _summitSpeech(NOT_STARTED), _eyeOfEternityWaves(0), _ritualSpeech(NOT_STARTED), _twilightAssault(NOT_STARTED), _summitPrepared(false), _skyfireDocked(false), _checkTimer(1 * IN_MILLISECONDS)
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
                    _progressObservers.insert(creature->GetGUID());
                    break;
                case NPC_EARTHEN_DESTROYER:
                case NPC_ANCIENT_WATER_LORD:
                    if (creature->GetExactDist2d(&FirstSiegeGroupPosition) < SiegeGroupRadius)
                        _firstSiegeGroup.insert(creature->GetGUID());
                    else if (creature->GetExactDist2d(&LastSiegeGroupPosition) < SiegeGroupRadius)
                        _lastSiegeGroup.insert(creature->GetGUID());
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _progressObservers.erase(creature->GetGUID());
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
            if (GetBossState(DATA_MADNESS_OF_DEATHWING) == DONE)
                player->CastSpell(player, SPELL_CALM_MAELSTROM_SKYBOX);
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << uint32(_summitSpeech == DONE) << ' ' << _eyeOfEternityWaves << ' ' << uint32(_ritualSpeech == DONE) << ' ' << uint32(_twilightAssault == DONE) << ' ';
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // Older saves do not have these values
            uint32 speechDone = 0;
            uint32 waves = 0;
            uint32 ritualDone = 0;
            uint32 assaultDone = 0;
            data >> speechDone >> waves >> ritualDone >> assaultDone;
            if (speechDone)
                _summitSpeech = DONE;
            _eyeOfEternityWaves = waves;
            if (ritualDone)
                _ritualSpeech = DONE;
            if (assaultDone)
                _twilightAssault = DONE;
        }

    private:
        void NotifyObservers(uint32 type, uint32 value)
        {
            for (ObjectGuid const& guid : _progressObservers)
                if (Creature* observer = instance->GetCreature(guid))
                    if (observer->IsAIEnabled())
                        observer->AI()->SetData(type, value);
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
            for (uint32 i = 0; i < std::size(SceneLines); ++i)
                if (SceneLines[i].Scene == scene)
                    _events.ScheduleEvent(i + 1, SceneLines[i].Time + 1ms);

            switch (scene)
            {
                case SCENE_SIEGE_FIRST_GROUP:
                    _events.ScheduleEvent(EVENT_SUMMON_IMAGE_OF_TYRYGOSA, 19s);
                    _events.ScheduleEvent(EVENT_DISMISS_IMAGE_OF_TYRYGOSA, 41s);
                    break;
                case SCENE_SUMMIT:
                    _summitSpeech = IN_PROGRESS;
                    _events.ScheduleEvent(EVENT_OPEN_EYE_OF_ETERNITY, 69s);
                    _events.ScheduleEvent(EVENT_EYE_OF_ETERNITY_OPENED, 77s);
                    break;
                case SCENE_RITUAL:
                    _ritualSpeech = IN_PROGRESS;
                    _events.ScheduleEvent(EVENT_RITUAL_EXPLAINED, 41s);
                    instance->LoadGrid(DeathwingSpawnPosition.GetPositionX(), DeathwingSpawnPosition.GetPositionY());
                    NotifyObservers(DATA_RITUAL_SPEECH, IN_PROGRESS);
                    break;
                case SCENE_ULTRAXION_DEFEATED:
                    _events.ScheduleEvent(EVENT_PLAY_DEATHWING_MOVIE, 43s);
                    _events.ScheduleEvent(EVENT_DOCK_SKYFIRE, 45s);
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
                case EVENT_OPEN_EYE_OF_ETERNITY:
                    if (Creature* kalecgos = GetCreature(DATA_KALECGOS_WYRMREST_SUMMIT))
                        kalecgos->CastSpell(kalecgos, SPELL_OPEN_EYE_OF_ETERNITY_PORTAL);
                    break;
                case EVENT_EYE_OF_ETERNITY_OPENED:
                    _summitSpeech = DONE;
                    SaveToDB();
                    NotifyObservers(DATA_SUMMIT_SPEECH, DONE);
                    break;
                case EVENT_RITUAL_EXPLAINED:
                    _ritualSpeech = DONE;
                    SaveToDB();
                    NotifyObservers(DATA_RITUAL_SPEECH, DONE);
                    break;
                case EVENT_PLAY_DEATHWING_MOVIE:
                    // Nobody watches a film while Warmaster Blackhorn attacks the ship
                    if (GetCreature(DATA_WARMASTER_BLACKHORN))
                        break;
                    if (Creature* thrall = GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
                        thrall->CastSpell(thrall, SPELL_PLAY_MOVIE_DEATHWING_1, true);
                    break;
                case EVENT_DOCK_SKYFIRE:
                    instance->SpawnGroupDespawn(SPAWN_GROUP_SIEGE_OF_THE_SUMMIT, true);
                    DockSkyfire();
                    // The captain is heard up here
                    instance->LoadGrid(SwayzeSpawnPosition.GetPositionX(), SwayzeSpawnPosition.GetPositionY());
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
                    TalkWithTranslation(boss, textGroup, textGroup + 1);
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
        uint32 _playedScenes;
        bool _zonozzIntroDone;
        bool _yorsahjIntroDone;
        uint32 _summitSpeech;
        uint32 _eyeOfEternityWaves;
        uint32 _ritualSpeech;
        uint32 _twilightAssault;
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
        if (!source || source->GetMapId() != 967)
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
