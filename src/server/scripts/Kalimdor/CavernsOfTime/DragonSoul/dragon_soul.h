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

    // Sent to the creatures which react to the progress of the raid, the value is the boss id
    DATA_BOSS_STATE_CHANGED     = 100
};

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

    // Wyrmrest Summit
    NPC_DEATHWING_WYRMREST                      = 55971,
    NPC_ALEXSTRASZA_WYRMREST_SUMMIT             = 56630,
    NPC_YSERA_WYRMREST_SUMMIT                   = 56665,
    NPC_NOZDORMU_WYRMREST_SUMMIT                = 56666,
    NPC_KALECGOS_WYRMREST_SUMMIT                = 56664,
    NPC_THRALL_WYRMREST_SUMMIT                  = 56667,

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

    /*Hagara the Stormbinder*/
    NPC_ICE_TOMB                                = 55695,
    NPC_ICE_WAVE                                = 56104,
    NPC_ICE_LANCE                               = 56108,
    NPC_FROZEN_BINDING_CRYSTAL                  = 56136,
    NPC_CRYSTAL_CONDUCTOR                       = 56165,
    NPC_BOUND_LIGHTNING_ELEMENTAL               = 56700,
    NPC_COLLAPSING_ICICLE                       = 57867,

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
    SPELL_CALM_MAELSTROM_SKYBOX = 109480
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

// The arenas of the two generals are deep below the maws
Position const ZonozzCenterPosition     = { -1766.f, -3034.f, -182.4f, 3.5514f };
Position const YorsahjCenterPosition    = { -1769.f, -1919.f, -226.3f, 1.25664f };
Position const HagaraCenterPosition     = { 13587.5f, 13612.f, 122.42f, 0.f };

// The Old God's minions speak in Shath'Yar, every player gets a whisper with the translation
void TalkWithTranslation(Creature* speaker, uint8 textGroup, uint8 whisperGroup);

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
