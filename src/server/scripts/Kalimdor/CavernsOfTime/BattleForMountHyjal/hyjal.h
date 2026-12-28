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

#ifndef DEF_HYJAL_H
#define DEF_HYJAL_H

#include "CreatureAIImpl.h"

namespace BattleForMountHyjal
{
#define HyjalScriptName "instance_hyjal"

uint32 const EncounterCount     = 5;

enum HYBosses
{
    BOSS_RAGE_WINTERCHILL       = 0,
    BOSS_ANETHERON              = 1,
    BOSS_KAZROGAL               = 2,
    BOSS_AZGALOR                = 3,
    BOSS_ARCHIMONDE             = 4
};

enum HYDataTypes
{
    DATA_ANETHERON              = 1,
    DATA_ANETHERONEVENT         = 2,
    DATA_ARCHIMONDE             = 3,
    DATA_ARCHIMONDEEVENT        = 4,
    DATA_AZGALOR                = 5,
    DATA_AZGALOREVENT           = 6,
    DATA_JAINAPROUDMOORE        = 7,
    DATA_KAZROGAL               = 8,
    DATA_KAZROGALEVENT          = 9,
    DATA_RAGEWINTERCHILL        = 10,
    DATA_RAGEWINTERCHILLEVENT   = 11,
    DATA_THRALL                 = 12,
    DATA_TYRANDEWHISPERWIND     = 13,
    DATA_TRASH                  = 14,
    DATA_RESET_TRASH_COUNT      = 15,
    DATA_ALLIANCE_RETREAT       = 16,
    DATA_HORDE_RETREAT          = 17,
    DATA_RAIDDAMAGE             = 18,
    DATA_RESET_RAIDDAMAGE       = 19,
    DATA_CHANNEL_TARGET         = 21,
    DATA_FALLEN_PLAYER          = 22
};

enum HYWorldStateIds
{
    WORLD_STATE_WAVES           = 2842,
    WORLD_STATE_ENEMY           = 2453,
    WORLD_STATE_ENEMYCOUNT      = 2454
};

enum HYCreaturesIds
{
    // Trash Mobs summoned in waves
    NECROMANCER                 = 17899,
    ABOMINATION                 = 17898,
    GHOUL                       = 17895,
    BANSHEE                     = 17905,
    CRYPT_FIEND                 = 17897,
    GARGOYLE                    = 17906,
    FROST_WYRM                  = 17907,
    GIANT_INFERNAL              = 17908,
    FEL_STALKER                 = 17916,

    JAINA                       = 17772,
    THRALL                      = 17852,
    TYRANDE                     = 17948,

    // Defenders of the Alliance base
    NPC_ALLIANCE_FOOTMAN        = 17919,
    NPC_ALLIANCE_KNIGHT         = 17920,
    NPC_ALLIANCE_RIFLEMAN       = 17921,
    NPC_ALLIANCE_SORCERESS      = 17922,
    NPC_ALLIANCE_PRIEST         = 17928,
    NPC_ALLIANCE_PEASANT        = 17931,

    // Defenders of the Horde base
    NPC_HORDE_GRUNT             = 17932,
    NPC_TAUREN_WARRIOR          = 17933,
    NPC_HORDE_HEADHUNTER        = 17934,
    NPC_HORDE_WITCH_DOCTOR      = 17935,
    NPC_HORDE_SHAMAN            = 17936,
    NPC_HORDE_PEON              = 17937,

    // Helpers of the leaders
    NPC_WATER_ELEMENTAL         = 18001,
    NPC_DIRE_WOLF               = 17854,

    // Bosses summoned after every 8 waves
    RAGE_WINTERCHILL            = 17767,
    ANETHERON                   = 17808,
    KAZROGAL                    = 17888,
    AZGALOR                     = 17842,
    ARCHIMONDE                  = 17968,
    NPC_WORLD_TRIGGER_TINY      = 21987,
    NPC_CHANNEL_TARGET          = 22418
};

enum HYGameobjectIds
{
    GO_HORDE_ENCAMPMENT_PORTAL  = 182060,
    GO_NIGHT_ELF_VILLAGE_PORTAL = 182061,
    GO_ANCIENT_VEIN             = 185557,
    GO_ROARING_FLAME            = 182592
};

// The leader of a camp and everybody who leaves it together with him
inline bool IsCampDefender(uint32 entry, bool horde)
{
    switch (entry)
    {
        case JAINA:
        case NPC_ALLIANCE_FOOTMAN:
        case NPC_ALLIANCE_KNIGHT:
        case NPC_ALLIANCE_RIFLEMAN:
        case NPC_ALLIANCE_SORCERESS:
        case NPC_ALLIANCE_PRIEST:
        case NPC_ALLIANCE_PEASANT:
            return !horde;
        case THRALL:
        case NPC_HORDE_GRUNT:
        case NPC_TAUREN_WARRIOR:
        case NPC_HORDE_HEADHUNTER:
        case NPC_HORDE_WITCH_DOCTOR:
        case NPC_HORDE_SHAMAN:
        case NPC_HORDE_PEON:
            return horde;
        default:
            return false;
    }
}

#define MINRAIDDAMAGE 700000 // minimal damage before trash can drop loot and reputation, resets if faction leader dies

template <class AI, class T>
inline AI* GetHyjalAI(T* obj)
{
    return GetInstanceAI<AI>(obj, HyjalScriptName);
}
}

#endif
