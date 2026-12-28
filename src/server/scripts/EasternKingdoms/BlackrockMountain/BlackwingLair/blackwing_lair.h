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

#ifndef DEF_BLACKWING_LAIR_H
#define DEF_BLACKWING_LAIR_H

#include "CreatureAIImpl.h"

namespace BlackwingLair
{
uint32 const EncounterCount     = 8;

#define BRLScriptName "instance_blackwing_lair"
constexpr char const* DataHeader =    "BWL";

enum BWLEncounter
{
    // Encounter States/Boss GUIDs
    DATA_RAZORGORE_THE_UNTAMED  = 0,
    DATA_VAELASTRAZ_THE_CORRUPT = 1,
    DATA_BROODLORD_LASHLAYER    = 2,
    DATA_FIREMAW                = 3,
    DATA_EBONROC                = 4,
    DATA_FLAMEGOR               = 5,
    DATA_CHROMAGGUS             = 6,
    DATA_NEFARIAN               = 7,

    // Additional Data
    DATA_LORD_VICTOR_NEFARIUS   = 8,
    DATA_CHROMAGGUS_CAGE        = 9,
    DATA_CHROMAGGUS_LEVER       = 10,
    DATA_NEFARIUS_AWAY          = 11,
    DATA_NEFARIAN_COLOR_1       = 12,
    DATA_NEFARIAN_COLOR_2       = 13,
    DATA_CHROMAGGUS_BREATH_1    = 14,
    DATA_CHROMAGGUS_BREATH_2    = 15,
    DATA_VAELASTRASZ_INTRO      = 16
};

enum BWLCreatureIds
{
    NPC_RAZORGORE               = 12435,
    NPC_GRETHOK                 = 12557,
    NPC_BLACKWING_GUARDSMAN     = 14456,
    NPC_VAELASTRAZ              = 13020,
    NPC_BLACKWING_TECHNICIAN    = 13996,
    NPC_BROODLORD               = 12017,
    NPC_FIREMAW                 = 11983,
    NPC_EBONROC                 = 14601,
    NPC_FLAMEGOR                = 11981,
    NPC_CHROMAGGUS              = 14020,
    NPC_VICTOR_NEFARIUS         = 10162,
    NPC_NEFARIAN                = 11583
};

enum BWLGameObjectIds
{
    GO_BLACK_DRAGON_EGG         = 177807,
    GO_RAZORGORE_ENTRANCE       = 176964,
    GO_RAZORGORE_EXIT           = 176965,
    GO_VAELASTRASZ_EXIT         = 179364,
    GO_BROODLORD_EXIT           = 179365,
    GO_CHROMAGGUS_ENTRANCE      = 179115,
    GO_CHROMAGGUS_CAGE          = 179116,
    GO_CHROMAGGUS_EXIT          = 179117,
    GO_CHROMAGGUS_LEVER         = 179148,
    GO_NEFARIAN_ENTRANCE        = 176966
};

enum BWLSpells
{
    // Brood Afflictions of Chromaggus
    SPELL_BROODAF_BLUE          = 23153,
    SPELL_BROODAF_BLACK         = 23154,
    SPELL_BROODAF_RED           = 23155,
    SPELL_BROODAF_GREEN         = 23169,
    SPELL_BROODAF_BRONZE        = 23170
};

enum BWLEvents
{
    EVENT_RAZOR_ROOM_RESET  = 1,
    EVENT_RAZOR_PHASE_TWO   = 2,
    EVENT_RESPAWN_NEFARIUS  = 3
};

enum BWLMisc
{
    // Razorgore Egg Event
    ACTION_PHASE_TWO            = 1,
    DATA_EGG_EVENT,
    ACTION_EGG_DESTROYED,
    // Lord Victor Nefarius
    ACTION_NEFARIAN_DEAD
};

template <class AI, class T>
inline AI* GetBlackwingLairAI(T* obj)
{
    return GetInstanceAI<AI>(obj, BRLScriptName);
}
}

#endif
