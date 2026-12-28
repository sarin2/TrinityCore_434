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

#ifndef DEF_DRAGONSOUL_H
#define DEF_DRAGONSOUL_H

#include "Define.h"
#include "Creature.h"
#include "CreatureAIImpl.h"
#include "Position.h"
#include <vector>

namespace DragonSoul
{
constexpr char const* DataHeader = "DS";
#define DSScriptName "instance_dragon_soul"

uint32 const EncounterCount = 8;

enum DSDataTypes
{
    // Bosses
    DATA_MORCHOK                = 0,
    DATA_WARLORD_ZONOZZ         = 1,
    DATA_YORSAHJ_THE_UNSLEEPING = 2,
    DATA_HAGARA_THE_STORMBINDER = 3,
    DATA_ULTRAXION              = 4,
    DATA_WARMASTER_BLACKHORN    = 5,
    DATA_SPINE_OF_DEATHWING     = 6,
    DATA_MADNESS_OF_DEATHWING   = 7,

    // Additional Data
    DATA_DEATHWING_MADNESS_OF_DEATHWING,
    DATA_THRALL_MADNESS_OF_DEATHWING,
    DATA_YSERA_MADNESS_OF_DEATHWING,
    DATA_ALEXSTRASZA_MADNESS_OF_DEATHWING,
    DATA_NOZDORMU_MADNESS_OF_DEATHWING,
    DATA_KALECGOS_MADNESS_OF_DEATHWING,
    DATA_TAIL_TENTACLE_MADNESS_OF_DEATHWING,

    DATA_KOHCROM,
    DATA_THRALL_WYRMREST_SUMMIT,
    DATA_ALEXSTRASZA_WYRMREST_SUMMIT,
    DATA_YSERA_WYRMREST_SUMMIT,
    DATA_NOZDORMU_WYRMREST_SUMMIT,
    DATA_KALECGOS_WYRMREST_SUMMIT,
    DATA_SKYFIRE,
    DATA_SKY_CAPTAIN_SWAYZE,
    DATA_GORIONA,
    DATA_DEATHWING_WYRMREST,
    DATA_LORD_AFRASASTRASZ,
    DATA_IMAGE_OF_TYRYGOSA,
    DATA_TRAVEL_TO_THE_EYE_OF_ETERNITY,
    DATA_SKY_CAPTAIN_SWAYZE_DOCKED,
    DATA_THE_DRAGON_SOUL,

    // Sent to the creatures which react to the progress of the raid, the value is the boss id
    DATA_BOSS_STATE_CHANGED     = 100,

    // The Aspects have told the raid about the Focusing Iris, the value is an EncounterState
    DATA_SUMMIT_SPEECH          = 101,

    // Number of defeated waves in the Eye of Eternity
    DATA_EYE_OF_ETERNITY_WAVES  = 102,

    // The Aspects have told the raid about their ritual, the value is an EncounterState
    DATA_RITUAL_SPEECH          = 103,

    // The attack of the twilight drakes before Ultraxion, the value is an EncounterState
    DATA_TWILIGHT_ASSAULT       = 104,

    // The Skyfire lies beside the summit after the film about Ultraxion's defeat
    DATA_SKYFIRE_DOCKED         = 105,

    // The columns of the Wyrmrest Accord advance, the value is a SiegeStage. The type is increased by the SiegeColumn
    DATA_SIEGE_STAGE            = 106,

    // The raid and the Aspects have celebrated the fall of Deathwing in the Maelstrom, the value is an EncounterState
    DATA_MAELSTROM_SPEECH       = 109
};

enum SiegeColumn : uint8
{
    SIEGE_COLUMN_MIDDLE = 0,    // On the road to the temple
    SIEGE_COLUMN_WEST,
    SIEGE_COLUMN_EAST,
    SIEGE_COLUMN_COUNT
};

enum SiegeStage : uint8
{
    SIEGE_STAGE_ENTRANCE = 0,
    SIEGE_STAGE_FIRST_GROUP,
    SIEGE_STAGE_SECOND_GROUP,
    SIEGE_STAGE_MORCHOK,
    SIEGE_STAGE_MORCHOK_ROAD,   // Place of the outer columns when their own way is not free
    SIEGE_STAGE_TEMPLE,
    SIEGE_STAGE_TEMPLE_ARRIVED  // The instance has been loaded after the siege
};

uint32 const DragonSoulMapId = 967;
uint32 const EyeOfEternityWaveCount = 5;
uint32 const MaelstromAreaId = 5893;

enum DSCreatures
{
    // Bosses
    BOSS_MORCHOK                                = 55265,
    BOSS_WARLORD_ZONOZZ                         = 55308,
    BOSS_YORSAHJ_THE_UNSLEEPING                 = 55312,
    BOSS_HAGARA_THE_STORMBINDER                 = 55689,
    BOSS_ULTRAXION                              = 55294,
    BOSS_WARMASTER_BLACKHORN                    = 56427,
    BOSS_SPINE_OF_DEATHWING                     = 53879,
    BOSS_MADNESS_OF_DEATHWING                   = 56173,

    // Travel
    NPC_LIFE_WARDEN                             = 57473,
    NPC_TIME_WARDEN                             = 57474,
    NPC_DREAM_WARDEN                            = 57475,
    NPC_VALEERA                                 = 57289,
    NPC_EIENDORMI                               = 57288,
    NPC_NETHESTRASZ                             = 57287,
    NPC_TRAVEL_TO_WYRMREST_TEMPLE               = 57328,
    NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY           = 57377,
    NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE       = 57378,
    NPC_TRAVEL_TO_WYRMREST_SUMMIT               = 57379,
    NPC_TRAVEL_TO_THE_MAELSTROM                 = 57443,
    NPC_TRAVEL_TO_WYRMREST_BASE                 = 57882,

    NPC_LORD_AFRASASTRASZ                       = 55476,
    NPC_TYRYGOSA                                = 57682,
    NPC_IMAGE_OF_TYRYGOSA                       = 57684,

    // Siege of Wyrmrest Temple
    NPC_EARTHEN_DESTROYER                       = 57158,
    NPC_EARTHEN_SOLDIER                         = 57159,
    NPC_ANCIENT_WATER_LORD                      = 57160,
    NPC_SIEGE_TWILIGHT_PORTAL                   = 57231,
    NPC_TWILIGHT_SIEGE_CAPTAIN                  = 57280,
    NPC_WYRMREST_DEFENDER_1                     = 57334,
    NPC_WYRMREST_DEFENDER_2                     = 57348,
    NPC_WYRMREST_CAPTAIN                        = 57380,
    NPC_WYRMREST_PROTECTOR                      = 57398,
    NPC_CRIMSON_LIFEBINDER                      = 57632,
    NPC_FACELESS_CORRUPTOR                      = 57749,
    NPC_RUIN_TENTACLE                           = 57751,
    NPC_GUNSHIP_CANNON                          = 58287,

    // Vendors in Wyrmrest Temple
    NPC_DALORMI                                 = 27943,
    NPC_LETHECUS                                = 27940,
    NPC_DEMESTRASZ                              = 58036,
    NPC_FERITHOS                                = 27935,
    NPC_TRIZORMU                                = 27938,

    // Wyrmrest Summit
    NPC_DEATHWING_WYRMREST                      = 55971,
    NPC_ALEXSTRASZA_WYRMREST_SUMMIT             = 56630,
    NPC_YSERA_WYRMREST_SUMMIT                   = 56665,
    NPC_NOZDORMU_WYRMREST_SUMMIT                = 56666,
    NPC_KALECGOS_WYRMREST_SUMMIT                = 56664,
    NPC_THRALL_WYRMREST_SUMMIT                  = 56667,
    NPC_THE_DRAGON_SOUL                         = 56668,
    NPC_TWILIGHT_ASSAULTER_1                    = 56249,
    NPC_TWILIGHT_ASSAULTER_2                    = 56250,
    NPC_TWILIGHT_ASSAULTER_3                    = 56251,
    NPC_TWILIGHT_ASSAULTER_4                    = 56252,
    NPC_TWILIGHT_ASSAULTER_FLAMES               = 57281,

    /*Morchok*/
    NPC_KOHCROM                                 = 57773,
    NPC_RESONATING_CRYSTAL                      = 55346,
    NPC_EARTHEN_VORTEX                          = 55723,

    /*Warlord Zon'ozz*/
    NPC_VOID_OF_THE_UNMAKING                    = 55334,
    NPC_EYE_OF_GORATH                           = 55416,
    NPC_FLAIL_OF_GORATH                         = 55417,
    NPC_CLAW_OF_GORATH                          = 55418,

    /*Yor'sahj the Unsleeping*/
    NPC_ACIDIC_GLOBULE                          = 55862,
    NPC_SHADOWED_GLOBULE                        = 55863,
    NPC_GLOWING_GLOBULE                         = 55864,
    NPC_CRIMSON_GLOBULE                         = 55865,
    NPC_COBALT_GLOBULE                          = 55866,
    NPC_DARK_GLOBULE                            = 55867,
    NPC_MANA_VOID                               = 56231,
    NPC_FORGOTTEN_ONE                           = 56265,
    NPC_MAW_OF_SHUMA                            = 55544,

    /*Hagara the Stormbinder*/
    NPC_ICE_TOMB                                = 55695,
    NPC_ICE_WAVE                                = 56104,
    NPC_ICE_LANCE                               = 56108,
    NPC_FROZEN_BINDING_CRYSTAL                  = 56136,
    NPC_CRYSTAL_CONDUCTOR                       = 56165,
    NPC_BOUND_LIGHTNING_ELEMENTAL               = 56700,
    NPC_COLLAPSING_ICICLE                       = 57867,
    NPC_HAGARA_DURING_THE_WAVES                 = 57926,
    NPC_TWILIGHT_FROST_EVOKER                   = 57807,
    NPC_HAGARA_TRASH_TWILIGHT_PORTAL            = 57809,
    NPC_STORMBORN_MYRMIDON                      = 57817,
    NPC_CORRUPTED_FRAGMENT                      = 57819,
    NPC_LIEUTENANT_SHARA                        = 57821,
    NPC_STORMBINDER_ADEPT                       = 57823,

    /*Warmaster Blackhorn*/
    NPC_THE_SKYFIRE                             = 56598,
    NPC_SKY_CAPTAIN_SWAYZE                      = 55870,
    NPC_GORIONA                                 = 56781,
    NPC_TWILIGHT_ASSAULT_DRAKE_1                = 56587,
    NPC_TWILIGHT_ASSAULT_DRAKE_2                = 56855,
    NPC_TWILIGHT_ELITE_SLAYER                   = 56848,
    NPC_TWILIGHT_ELITE_DREADBLADE               = 56854,
    NPC_TWILIGHT_INFILTRATOR                    = 56922,
    NPC_TWILIGHT_SAPPER                         = 56923,
    NPC_SKYFIRE_HARPOON_GUN                     = 56681,
    NPC_ENGINE_STALKER                          = 57190,
    NPC_ONSLAUGHT_TARGET                        = 57238,
    NPC_TWILIGHT_FLAMES                         = 57268,
    NPC_DECK_FIRE_CONTROLLER                    = 57920,

    /*Spine of Deathwing*/
    NPC_CORRUPTION_1                            = 53891,
    NPC_CORRUPTION_2                            = 56161,
    NPC_CORRUPTION_3                            = 56162,
    NPC_CORRUPTED_BLOOD                         = 53889,
    NPC_HIDEOUS_AMALGAMATION                    = 53890,
    NPC_SPINE_SPAWNER                           = 53888,
    NPC_BURNING_TENDONS_LEFT                    = 56341,
    NPC_BURNING_TENDONS_RIGHT                   = 56575,

    /*Madness of Deathwing*/
    NPC_DEATHWING_MADNESS_OF_DEATHWING          = 57962,
    NPC_ARM_TENTACLE_1                          = 56167,
    NPC_ARM_TENTACLE_2                          = 56846,
    NPC_WING_TENTACLE                           = 56168,
    NPC_TAIL_TENTACLE                           = 56844,
    NPC_MUTATED_CORRUPTION                      = 56471,
    NPC_CRUSH_TARGET                            = 56581,
    NPC_PLATFORM                                = 56307,
    NPC_HEMORRHAGE_TARGET                       = 56359,
    NPC_ELEMENTIUM_BOLT                         = 56262,
    NPC_BLISTERING_TENTACLE                     = 56188,
    NPC_TIME_ZONE_TARGET                        = 56332,
    NPC_TIME_ZONE                               = 56311,
    NPC_COSMETIC_TENTACLE                       = 57693,
    NPC_ELEMENTIUM_FRAGMENT                     = 56724,
    NPC_ELEMENTIUM_TERROR                       = 56710,
    NPC_CORRUPTING_PARASITE                     = 57479,
    NPC_CORRUPTING_PARASITE_TENTACLE            = 57480,
    NPC_CONGEALING_BLOOD                        = 57798,
    NPC_CONGEALING_BLOOD_TARGET                 = 57788,
    NPC_JUMP_PAD                                = 56699,
    NPC_THRALL_MADNESS_OF_DEATHWING             = 56103,
    NPC_YSERA_MADNESS_OF_DEATHWING              = 56100,
    NPC_ALEXSTRASZA_MADNESS_OF_DEATHWING        = 56099,
    NPC_NOZDORMU_MADNESS_OF_DEATHWING           = 56102,
    NPC_KALECGOS_MADNESS_OF_DEATHWING           = 56101
};

enum DSGameObjectIds
{
    GO_ELEMENTIUM_FRAGMENT_10_NORMAL = 210079,
    GO_ELEMENTIUM_FRAGMENT_25_NORMAL = 210218,
    GO_ELEMENTIUM_FRAGMENT_25_LFR    = 210220,
    GO_ELEMENTIUM_FRAGMENT_10_HEROIC = 210219,
    GO_ELEMENTIUM_FRAGMENT_25_HEROIC = 210217,

    GO_MORCHOK_FALLING_FRAGMENT      = 209596,

    // Hagara the Stormbinder
    GO_THE_FOCUSING_IRIS             = 210132,

    // Ultraxion
    GO_GIFT_OF_LIFE                  = 209873,
    GO_ESSENCE_OF_DREAMS             = 209874,
    GO_SOURCE_OF_MAGIC               = 209875,
    GO_LESSER_CACHE_10_NORMAL        = 210161,
    GO_LESSER_CACHE_25_NORMAL        = 210163,
    GO_LESSER_CACHE_10_HEROIC        = 210162,
    GO_LESSER_CACHE_25_HEROIC        = 210160,

    // Spine of Deathwing
    GO_DEATHWING_BACK_PLATE_1        = 209623,
    GO_DEATHWING_BACK_PLATE_2        = 209631,
    GO_DEATHWING_BACK_PLATE_3        = 209632,
    GO_GREATER_CACHE_10_NORMAL       = 209895,
    GO_GREATER_CACHE_25_NORMAL       = 209897,
    GO_GREATER_CACHE_10_HEROIC       = 209896,
    GO_GREATER_CACHE_25_HEROIC       = 209894
};

enum DSSpells
{
    SPELL_CALM_MAELSTROM_SKYBOX         = 109480,
    SPELL_PARACHUTE                     = 45472,
    SPELL_SUMMON_IMAGE_OF_TYRYGOSA      = 108924,
    SPELL_OPEN_EYE_OF_ETERNITY_PORTAL   = 109527,
    SPELL_PLAY_MOVIE_DEATHWING_1        = 106087
};

enum DSSpawnGroups
{
    // Deathwing and the distant Skyfire, they leave the temple when Ultraxion is dead
    SPAWN_GROUP_SIEGE_OF_THE_SUMMIT     = 466,
    SPAWN_GROUP_DOCKED_SKYFIRE          = 467
};

enum DSMapObjIds
{
    /*
    * Data Values:
    * 1, 0, 60,  0, 0, 0  -- Talk
    * 1, 0, 213, 0, 0, 0  -- Scream in Agony
    */
    MAP_OBJ_ID_SPINE_OF_DEATHWING_HEAD  = 6574436,
    /*
    * Data Values:
    * 1, 1, [(0 - 100)], 0, 0, 0 -- Skybox cloud speed
    */
    MAP_OBJ_ID_SKYFIRE_SKYBOX           = 6858573
};

// Conditions of the raid achievements
enum DSWorldStateIds
{
    WORLD_STATE_ID_MINUTES_TO_MIDNIGHT          = 6131, // A player has been hit twice by Ultraxion's Hour of Twilight
    WORLD_STATE_ID_DECK_DEFENDER                = 6205, // The Skyfire has been damaged by a Twilight Barrage
    WORLD_STATE_ID_PING_PONG_CHAMPION           = 6218, // The Void of the Unmaking has bounced ten times
    WORLD_STATE_ID_BLACK_AND_YELLOW             = 6221, // Colors of the globules which have been absorbed by Yor'sahj together
    WORLD_STATE_ID_RED_AND_GREEN                = 6222,
    WORLD_STATE_ID_BLACK_AND_BLUE               = 6223,
    WORLD_STATE_ID_PURPLE_AND_YELLOW            = 6224,
    WORLD_STATE_ID_MAYBE_HE_WILL_GET_DIZZY      = 6234, // Deathwing has rolled left, right, left and right
    WORLD_STATE_ID_ALEXSTRASZA_ASSAULTED_FIRST  = 6258, // The platform where the fight against Deathwing has been started
    WORLD_STATE_ID_NOZDORMU_ASSAULTED_FIRST     = 6259,
    WORLD_STATE_ID_YSERA_ASSAULTED_FIRST        = 6260,
    WORLD_STATE_ID_KALECGOS_ASSAULTED_FIRST     = 6261,
    WORLD_STATE_ID_DONT_STAND_SO_CLOSE_TO_ME    = 6269  // Players stood too close to each other during the Black Blood of the Earth
};

// The arenas of the two generals are deep below the maws, both stand on the shallow pool in their center
Position const ZonozzCenterPosition     = { -1769.f, -1919.f, -225.8f, 1.25664f };
Position const YorsahjCenterPosition    = { -1766.f, -3034.f, -181.9f, 3.5514f };
Position const HagaraCenterPosition     = { 13587.5f, 13612.f, 122.42f, 0.f };
Position const SummitCenterPosition     = { -1786.f, -2393.f, 341.44f, 0.f };

// The three ways from the entrance to the temple
SiegeColumn GetSiegeColumn(float positionY);

// The Old God's minions speak in Shath'Yar, every player gets a whisper with the translation
void TalkWithTranslation(Creature* speaker, uint8 textGroup, uint8 whisperGroup, bool wholeMap = false);

// Returns the area triggers which were created by the given spell
std::vector<AreaTrigger*> GetAreaTriggersOfSpell(WorldObject const* source, uint32 spellId, float range);

template<class AI>
AI* GetDragonSoulAI(Creature* creature)
{
    return GetInstanceAI<AI>(creature, DSScriptName);
}

#define RegisterDragonSoulCreatureAI(ai_name) RegisterCreatureAIWithFactory(ai_name, GetDragonSoulAI)
}

#endif // DEF_DRAGONSOUL_H
