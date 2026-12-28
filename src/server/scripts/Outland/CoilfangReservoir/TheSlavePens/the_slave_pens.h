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

#ifndef SLAVE_PENS_H
#define SLAVE_PENS_H

#include "CreatureAIImpl.h"

namespace TheSlavePens
{
uint32 const EncounterCount               = 4;

#define SPScriptName "instance_the_slave_pens"
constexpr char const* DataHeader = "SP";

enum SPDataTypes
{
    // Encounters
    DATA_MENNU_THE_BETRAYER               = 0,
    DATA_ROKMAR_THE_CRACKLER              = 1,
    DATA_QUAGMIRRAN                       = 2,
    DATA_AHUNE                            = 3,

    // Additional data
    DATA_AHUNE_BUNNY,
    DATA_FROZEN_CORE,
    DATA_FLAMECALLER_000,
    DATA_FLAMECALLER_001,
    DATA_FLAMECALLER_002,
    DATA_BONFIRE_BUNNY_000,
    DATA_BONFIRE_BUNNY_001,
    DATA_BONFIRE_BUNNY_002,
    DATA_BEAM_BUNNY_000,
    DATA_BEAM_BUNNY_001,
    DATA_BEAM_BUNNY_002,
    DATA_LUMA_SKYMOTHER,

    // Used by the SmartAI of the Coilfang Slavehandlers
    DATA_SLAVEHANDLER_CALL                = 20,
    DATA_SLAVEHANDLER_EVADE               = 21,

    // Used by the conditions of the spawn group
    DATA_AHUNE_TRASH_REMOVED              = 22
};

enum SPCreaturesIds
{
    NPC_AHUNE                            = 25740,
    NPC_FROZEN_CORE                      = 25865,
    NPC_LUMA_SKYMOTHER                   = 25697,
    NPC_AHUNE_LOC_BUNNY                  = 25745,
    NPC_EARTHEN_RING_FLAMECALLER         = 25754,
    NPC_SHAMAN_BONFIRE_BUNNY_000         = 25971,
    NPC_SHAMAN_BONFIRE_BUNNY_001         = 25972,
    NPC_SHAMAN_BONFIRE_BUNNY_002         = 25973,
    NPC_SHAMAN_BEAM_BUNNY_000            = 25964,
    NPC_SHAMAN_BEAM_BUNNY_001            = 25965,
    NPC_SHAMAN_BEAM_BUNNY_002            = 25966,
    NPC_WHISP_DEST_BUNNY                 = 26120,
    NPC_WHISP_SOURCE_BUNNY               = 26121,
    NPC_SKARTHIS_THE_SUMMONER            = 40446,

    NPC_COILFANG_SLAVEHANDLER            = 17959,
    NPC_WASTEWALKER_SLAVE                = 17963,
    NPC_WASTEWALKER_WORKER               = 17964
};

enum SPGameObjectIds
{
    GO_ICE_SPEAR                         = 188077,
    GO_ICE_STONE                         = 187882
};

enum SPMisc
{
    LFG_DUNGEON_AHUNE                    = 286,
    SPAWN_GROUP_AHUNE_TRASH              = 645,
    SPAWN_GROUP_AHUNE_SUMMONER           = 646,
    SPAWN_SKARTHIS_THE_SUMMONER          = 415200
};

template <class AI, class T>
inline AI* GetSlavePensAI(T* obj)
{
    return GetInstanceAI<AI>(obj, SPScriptName);
}
}
#endif // SLAVE_PENS_H
