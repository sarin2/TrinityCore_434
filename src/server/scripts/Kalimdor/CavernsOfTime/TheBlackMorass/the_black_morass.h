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

#ifndef DEF_THEBLACKMORASS_H
#define DEF_THEBLACKMORASS_H

#include "CreatureAIImpl.h"

namespace TheBlackMorass
{
#define TBMScriptName "instance_the_black_morass"
constexpr char const* DataHeader = "TBM";

uint32 const EncounterCount             = 3;

enum TBMDataTypes
{
    // Encounters
    DATA_CHRONO_LORD_DEJA               = 0,
    DATA_TEMPORUS                       = 1,
    DATA_AEONUS                         = 2,

    // Additional data
    DATA_MEDIVH                         = 3,
    DATA_EVENT                          = 4,        // state of the whole event
    DATA_PORTAL_COUNT                   = 5,
    DATA_SHIELD                         = 6         // SetData takes away one percent
};

enum TBMActions
{
    ACTION_RESET_EVENT                  = 1,
    ACTION_FINISH_EVENT
};

enum TBMWorldStateIds
{
    WORLD_STATE_BM                      = 2541,
    WORLD_STATE_BM_SHIELD               = 2540,
    WORLD_STATE_BM_RIFT                 = 2784
};

enum TBMQuestIds
{
    QUEST_OPENING_PORTAL                = 10297,
    QUEST_MASTER_TOUCH                  = 9836
};

enum TBMCreatureIds
{
    NPC_MEDIVH                          = 15608,
    NPC_TIME_RIFT                       = 17838,
    NPC_TIME_KEEPER                     = 17918,
    NPC_RIFT_KEEPER                     = 21104,
    NPC_RIFT_LORD                       = 17839,
    NPC_CRONO_LORD_DEJA                 = 17879,
    NPC_TEMPORUS                        = 17880,
    NPC_AEONUS                          = 17881,
    NPC_INFINITE_CHRONO_LORD            = 21697,
    NPC_INFINITE_TIMEREAVER             = 21698,
    NPC_INFINITE_ASSASIN                = 17835,
    NPC_INFINITE_WHELP                  = 21818,
    NPC_INFINITE_CRONOMANCER            = 17892,
    NPC_INFINITE_EXECUTIONER            = 18994,
    NPC_INFINITE_VANQUISHER             = 18995
};

// Sends a creature on foot to the place from which it attacks the shield of Medivh. It returns there after a fight
void SendToMedivh(Creature* creature, Creature* medivh);

template <class AI, class T>
inline AI* GetBlackMorassAI(T* obj)
{
    return GetInstanceAI<AI>(obj, TBMScriptName);
}
}

#endif
