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

#ifndef DEF_OLD_HILLSBRAD_H
#define DEF_OLD_HILLSBRAD_H

#include "CreatureAIImpl.h"

namespace EscapeFromDurnholdeKeep
{
#define OHScriptName "instance_old_hillsbrad"
constexpr char const* DataHeader = "OH";

constexpr uint32 EncounterCount = 3;

enum OHDataTypes
{
    // Encounter States/Boss GUIDs
    DATA_LIEUTENANT_DRAKE   = 0,
    DATA_CAPTAIN_SKARLOC    = 1,
    DATA_EPOCH_HUNTER       = 2,

    // Additional Data
    DATA_BURNED_LODGES      = 3,    // GetData: number of lodges, SetGuidData: barrel which has been used
    DATA_THRALL_STATION     = 4,
    DATA_THRALL_EVENT       = 5,
    DATA_THRALL             = 6,
    DATA_TARETHA            = 7
};

// The places where Thrall stands again after his death. They depend on the finished parts of his way
enum OHThrallStations
{
    THRALL_STATION_CELL     = 0,
    THRALL_STATION_BARN     = 1,    // Captain Skarloc has been defeated
    THRALL_STATION_INN      = 2     // Taretha has been found
};

enum OHCreatureIds
{
    NPC_LIEUTENANT_DRAKE    = 17848,
    NPC_CAPTAIN_SKARLOC     = 17862,
    NPC_THRALL              = 17876,
    NPC_EPOCH_HUNTER        = 18096,
    NPC_EROZION             = 18723,
    NPC_TARETHA             = 18887
};

enum OHActions
{
    ACTION_LEAVE_INN        = 1,    // Thrall: goes out to Epoch Hunter
    ACTION_RESET_EVENT      = 2,    // Thrall: returns to his last station, Epoch Hunter: disappears with his helpers
    ACTION_FINAL_SCENE      = 3     // Thrall: Epoch Hunter has been defeated
};

enum OHWorldStateIds
{
    WORLD_STATE_OH              = 2436
};

template <class AI, class T>
inline AI* GetOldHillsbradAI(T* obj)
{
    return GetInstanceAI<AI>(obj, OHScriptName);
}
}

#endif
