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

#ifndef DEF_HOUROFTWILIGHT_H
#define DEF_HOUROFTWILIGHT_H

#include "CreatureAIImpl.h"
#include "Define.h"

namespace HourOfTwilight
{
constexpr char const* DataHeader = "HOT";
#define HOTScriptName "instance_hour_of_twilight"

uint32 const EncounterCount = 3;

enum HOTDataTypes
{
    // Bosses
    DATA_ARCURION               = 0,
    DATA_ASIRA_DAWNSLAYER       = 1,
    DATA_ARCHBISHOP_BENEDICTUS  = 2,

    // Progress of the escort, see HOTStages
    DATA_STAGE,

    // The group on the ledge above the canyon: any value lets them leap down, returns how many of them are alive
    DATA_LEDGE_AMBUSH,

    // Calls one of the three groups which wait at the edges of the canyon
    DATA_CANYON_AMBUSH,

    // The five spawns of Thrall, in the order in which the players meet them
    DATA_THRALL_ENTRANCE,
    DATA_THRALL_ARCURION,
    DATA_THRALL_CANYON,
    DATA_THRALL_WYRMREST,
    DATA_THRALL_BENEDICTUS
};

// Each stage belongs to one of the spawns of Thrall, all others are hidden
enum HOTStages
{
    STAGE_ENTRANCE              = 0,
    STAGE_ARCURION              = 1,
    STAGE_CANYON                = 2,
    STAGE_WYRMREST              = 3,
    STAGE_BENEDICTUS            = 4
};

enum HOTCreatures
{
    // Bosses
    NPC_ARCURION                = 54590,
    NPC_ASIRA_DAWNSLAYER        = 54968,
    NPC_ARCHBISHOP_BENEDICTUS   = 54938,

    // Thrall
    NPC_THRALL_ENTRANCE         = 54548,
    NPC_THRALL_ARCURION         = 55779,
    NPC_THRALL_CANYON           = 54972,
    NPC_THRALL_WYRMREST         = 54634,
    NPC_THRALL_BENEDICTUS       = 54971,

    // Arcurion
    NPC_FROZEN_SERVITOR         = 54555,
    NPC_FROZEN_SERVITOR_SPAWN   = 54598,
    NPC_SERVITOR_STALKER_1      = 55389,    // at the entrance
    NPC_SERVITOR_STALKER_2      = 55384,
    NPC_SERVITOR_STALKER_3      = 55385,
    NPC_SERVITOR_STALKER_4      = 54560,
    NPC_ARCURION_STALKER        = 57197,
    NPC_CRYSTALLINE_ELEMENTAL   = 55559,
    NPC_FROZEN_SHARD            = 55563,
    NPC_ICY_TOMB                = 54995,

    // Asira Dawnslayer
    NPC_TWILIGHT_ASSASSIN       = 55106,
    NPC_TWILIGHT_RANGER         = 55107,
    NPC_TWILIGHT_SHADOW_WALKER  = 55109,
    NPC_TWILIGHT_THUG           = 55111,
    NPC_TWILIGHT_BRUISER        = 55112,
    NPC_RISING_FIRE_TOTEM       = 55474,
    NPC_LIFE_WARDEN             = 55549,
    NPC_LIFE_WARDEN_SLAIN       = 55415,
    NPC_TWILIGHT_DRAKE          = 55636,

    // Wyrmrest
    NPC_FACELESS_BRUTE          = 54632,
    NPC_FACELESS_SHADOW_WEAVER  = 54633,
    NPC_SHADOW_BORER            = 54686,
    NPC_EARTHCALLER_TORUNSCAR   = 54663,
    NPC_TAWN_WINTERBLUFF        = 54664,
    NPC_HARGOTH_DIMBLAZE        = 54665,
    NPC_STORMCALLER_JALARA      = 54666,

    // Archbishop Benedictus
    NPC_PURIFYING_LIGHT         = 55377,
    NPC_PURIFYING_BLAST         = 55427,
    NPC_WAVE_OF_VIRTUE          = 55441,
    NPC_WATER_SHELL             = 55447,
    NPC_TWILIGHT_SPARK          = 55466,
    NPC_CORRUPTING_TWILIGHT     = 55467,
    NPC_TWILIGHT_BLAST          = 55468,
    NPC_WAVE_OF_TWILIGHT        = 55469
};

enum HOTGameObjectIds
{
    GO_ICE_WALL_EXIT            = 210048,
    GO_ICE_WALL_ENTRANCE        = 210049,
    GO_PORTAL                   = 210026
};

enum HOTActions
{
    ACTION_STAGE_CHANGED = 1,       // Thrall
    ACTION_START_ENCOUNTER,         // Arcurion, Asira Dawnslayer, Archbishop Benedictus
    ACTION_ENCOUNTER_STARTED,       // Thrall
    ACTION_ENCOUNTER_RESET,         // Thrall
    ACTION_ENCOUNTER_DONE,          // Thrall
    ACTION_ICY_TOMB,                // Thrall
    ACTION_ICY_TOMB_DESTROYED,      // Thrall, Arcurion
    ACTION_BLOODLUST,               // Thrall
    ACTION_PURIFYING_LIGHT,         // Thrall
    ACTION_WAVE_OF_VIRTUE,          // Thrall
    ACTION_TWILIGHT_EPIPHANY,       // Thrall
    ACTION_LIFE_WARDEN_ARRIVE,      // Life Warden which is slain by Asira Dawnslayer
    ACTION_LIFE_WARDEN_FALL,
    ACTION_LIFE_WARDEN_LEAVE
};

enum HOTMisc
{
    SPELL_ICE_SPIKE_VISUAL = 103595         // An ice spike grows out of the ground and bursts
};

template<class AI>
AI* GetHourOfTwilightAI(Creature* creature)
{
    return GetInstanceAI<AI>(creature, HOTScriptName);
}

#define RegisterHourOfTwilightCreatureAI(ai_name) RegisterCreatureAIWithFactory(ai_name, GetHourOfTwilightAI)
}

#endif // DEF_HOUROFTWILIGHT_H
