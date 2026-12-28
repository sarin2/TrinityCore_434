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

#ifndef DEF_RUINS_OF_AHNQIRAJ_H
#define DEF_RUINS_OF_AHNQIRAJ_H

#include "CreatureAIImpl.h"

namespace RuinsOfAhnQiraj
{
#define AQ20ScriptName "instance_ruins_of_ahnqiraj"
constexpr char const* DataHeader = "AQR";

enum AQRDataTypes
{
    DATA_KURINNAXX          = 0,
    DATA_RAJAXX             = 1,
    DATA_MOAM               = 2,
    DATA_BURU               = 3,
    DATA_AYAMISS            = 4,
    DATA_OSSIRIAN           = 5,
    NUM_ENCOUNTER           = 6,

    DATA_PARALYZED          = 7,
    DATA_RAJAXX_EVENT       = 8
};

enum AQRRajaxxEventPhases
{
    RAJAXX_EVENT_NONE       = 0,
    RAJAXX_EVENT_TALK       = 1,    // Andorov leads his men to the hall
    RAJAXX_EVENT_WAVES      = 2
};

enum AQRActions
{
    ACTION_ANDOROV_FIGHT    = 1,
    ACTION_ANDOROV_RETURN   = 2,
    ACTION_ANDOROV_VICTORY  = 3
};

enum AQRSpawnGroups
{
    SPAWN_GROUP_ANDOROV         = 670,
    SPAWN_GROUP_RAJAXX_SOLDIERS = 671
};

enum AQRCreatures
{
    NPC_KURINAXX                = 15348,
    NPC_RAJAXX                  = 15341,
    NPC_SWARMGUARD_NEEDLER      = 15344,
    NPC_COLONEL_ZERRAN          = 15385,
    NPC_MAJOR_YEGGETH           = 15386,
    NPC_QIRAJI_WARRIOR          = 15387,
    NPC_MAJOR_PAKKON            = 15388,
    NPC_CAPTAIN_DRENN           = 15389,
    NPC_CAPTAIN_XURREM          = 15390,
    NPC_CAPTAIN_QEEZ            = 15391,
    NPC_CAPTAIN_TUUBID          = 15392,
    NPC_ANDOROV                 = 15471,
    NPC_KALDOREI_ELITE          = 15473,
    NPC_ANUBISATH_WARRIOR       = 15537,
    NPC_ANUBISATH_SWARMGUARD    = 15538,
    NPC_MOAM                    = 15340,
    NPC_BURU                    = 15370,
    NPC_AYAMISS                 = 15369,
    NPC_OSSIRIAN                = 15339,
    NPC_HIVEZARA_HORNET         = 15934,
    NPC_HIVEZARA_SWARMER        = 15546,
    NPC_HIVEZARA_LARVA          = 15555,
    NPC_SAND_VORTEX             = 15428,
    NPC_OSSIRIAN_TRIGGER        = 15590,
    NPC_HATCHLING               = 15521,
    NPC_LARVA                   = 15555,
    NPC_SWARMER                 = 15546,
    NPC_HORNET                  = 15934
};

enum AQRGameObjectIds
{
    GO_SAND_TRAP                = 180647,
    GO_OSSIRIAN_CRYSTAL         = 180619
};

template <class AI, class T>
inline AI* GetAQ20AI(T* obj)
{
    return GetInstanceAI<AI>(obj, AQ20ScriptName);
}

#define RegisterRuinsOfAhnQirajCreatureAI(ai_name) RegisterCreatureAIWithFactory(ai_name, GetAQ20AI)
}

#endif
