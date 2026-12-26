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

#ifndef DEF_TOC_H
#define DEF_TOC_H

#include "CreatureAIImpl.h"
#include "Position.h"

class Creature;

namespace TrialOfTheChampion
{
#define ToCScriptName "instance_trial_of_the_champion"
constexpr char const* DataHeader = "TC";

uint32 constexpr EncounterCount = 3;

enum TCDataTypes
{
    // Encounter States
    DATA_GRAND_CHAMPIONS        = 0,
    DATA_ARGENT_CHALLENGE       = 1,
    DATA_BLACK_KNIGHT           = 2,

    // Additional Data
    DATA_ANNOUNCER              = 3,
    DATA_TIRION                 = 4,
    DATA_MAIN_GATE              = 5,
    DATA_TEAM_IN_INSTANCE       = 6,
    DATA_ARGENT_CHAMPION        = 7,
    DATA_ARENA_MOUNTS           = 8,
    DATA_SUPPRESSED_MEMORY      = 9,
    DATA_GHOUL_EXPLOSION_HIT    = 10
};

enum TCActions
{
    // Announcer
    ACTION_RESET_EVENT          = 1,
    ACTION_LESSER_CHAMPION_DIED,
    ACTION_CHAMPION_UNHORSED,
    ACTION_CHAMPION_DEFEATED,
    ACTION_ARGENT_SOLDIER_DIED,
    ACTION_ARGENT_CHAMPION_DEFEATED,
    ACTION_ANNOUNCER_KILLED,
    ACTION_BLACK_KNIGHT_DEFEATED,

    // Participants of the challenges
    ACTION_START_JOUST,
    ACTION_GATHER,
    ACTION_START_FIGHT,
    ACTION_LEAVE,
    ACTION_BLACK_KNIGHT_LANDED
};

enum TCPoints
{
    POINT_ARENA                 = 1,
    POINT_GATE                  = 2
};

enum TCCreatureIds
{
    // Grand Champions of the Horde and their mounts
    NPC_MOKRA                   = 35572,
    NPC_ERESSEA                 = 35569,
    NPC_RUNOK                   = 35571,
    NPC_ZULTORE                 = 35570,
    NPC_VISCERI                 = 35617,

    // Grand Champions of the Alliance
    NPC_JACOB                   = 34705,
    NPC_AMBROSE                 = 34702,
    NPC_COLOSOS                 = 34701,
    NPC_JAELYNE                 = 34657,
    NPC_LANA                    = 34703,

    // Lesser champions
    NPC_ORGRIMMAR_CHAMPION      = 35314,
    NPC_SENJIN_CHAMPION         = 35323,
    NPC_THUNDER_BLUFF_CHAMPION  = 35325,
    NPC_SILVERMOON_CHAMPION     = 35326,
    NPC_UNDERCITY_CHAMPION      = 35327,
    NPC_STORMWIND_CHAMPION      = 35328,
    NPC_IRONFORGE_CHAMPION      = 35329,
    NPC_EXODAR_CHAMPION         = 35330,
    NPC_GNOMEREGAN_CHAMPION     = 35331,
    NPC_DARNASSUS_CHAMPION      = 35332,

    // Argent Challenge
    NPC_EADRIC                  = 35119,
    NPC_PALETRESS               = 34928,
    NPC_ARGENT_LIGHTWIELDER     = 35309,
    NPC_ARGENT_MONK             = 35305,
    NPC_ARGENT_PRIESTESS        = 35307,

    // The Black Knight
    NPC_BLACK_KNIGHT            = 35451,
    NPC_BLACK_KNIGHTS_GRYPHON   = 35491,
    NPC_RISEN_JAEREN            = 35545,
    NPC_RISEN_ARELAS            = 35564,

    // Event
    NPC_JAEREN                  = 35004,
    NPC_ARELAS                  = 35005,
    NPC_TIRION                  = 34996,

    // Mounts of the players
    NPC_ARGENT_WARHORSE         = 35644,
    NPC_ARGENT_BATTLEWORG       = 36558
};

enum TCGameObjects
{
    GO_MAIN_GATE                = 195647,

    GO_CHAMPIONS_CACHE          = 195709,
    GO_CHAMPIONS_CACHE_H        = 195710,
    GO_EADRICS_CACHE            = 195374,
    GO_EADRICS_CACHE_H          = 195375,
    GO_CONFESSORS_CACHE         = 195323,
    GO_CONFESSORS_CACHE_H       = 195324
};

enum TCEncounterCredits
{
    SPELL_CREDIT_GRAND_CHAMPIONS    = 68572,
    SPELL_CREDIT_ARGENT_CHALLENGE   = 68574,

    // Used by achievements only
    SPELL_CREDIT_EADRIC             = 68575,
    SPELL_CREDIT_CONFESSOR          = 68206
};

enum TCAchievementCriteria
{
    CRITERIA_IVE_HAD_WORSE          = 11789
};

struct GrandChampionInfo
{
    uint32 Entry;
    uint32 LesserChampionEntry;
    uint32 MountDisplayId;
    uint8 AnnouncementTextGroup;
};

uint8 constexpr GRAND_CHAMPIONS_PER_FACTION = 5;

// Announced by Arelas Brightstar, opponents of the Alliance
GrandChampionInfo const HordeChampions[GRAND_CHAMPIONS_PER_FACTION] =
{
    { NPC_ERESSEA,  NPC_SILVERMOON_CHAMPION,    28607,  3 },
    { NPC_ZULTORE,  NPC_SENJIN_CHAMPION,        29261,  4 },
    { NPC_MOKRA,    NPC_ORGRIMMAR_CHAMPION,     29879,  5 },
    { NPC_VISCERI,  NPC_UNDERCITY_CHAMPION,     10718,  6 },
    { NPC_RUNOK,    NPC_THUNDER_BLUFF_CHAMPION, 29880,  7 }
};

// Announced by Jaeren Sunsworn, opponents of the Horde
GrandChampionInfo const AllianceChampions[GRAND_CHAMPIONS_PER_FACTION] =
{
    { NPC_COLOSOS,  NPC_EXODAR_CHAMPION,        29255,  3 },
    { NPC_JAELYNE,  NPC_DARNASSUS_CHAMPION,     9991,   4 },
    { NPC_AMBROSE,  NPC_GNOMEREGAN_CHAMPION,    28571,  5 },
    { NPC_JACOB,    NPC_STORMWIND_CHAMPION,     29284,  6 },
    { NPC_LANA,     NPC_IRONFORGE_CHAMPION,     2787,   7 }
};

struct ConfessorCriteriaInfo
{
    uint32 CriteriaId;
    uint32 MemoryEntry;
};

// Achievement 3802 (Argent Confessor) has one criterion for each memory, all of them use the same spell
ConfessorCriteriaInfo const ConfessorCriteria[] =
{
    { 11863, 34942 }, // Hogger
    { 11904, 35028 }, // VanCleef
    { 11905, 35029 }, // Mutanus
    { 11906, 35030 }, // Herod
    { 11907, 35031 }, // Lucifron
    { 11908, 35032 }, // Thunderaan
    { 11909, 35033 }, // Chromaggus
    { 11910, 35034 }, // Hakkar
    { 11911, 35036 }, // Vek'nilash
    { 11912, 35037 }, // Kalithresh
    { 11913, 35038 }, // Malchezaar
    { 11914, 35039 }, // Gruul
    { 11915, 35040 }, // Vashj
    { 11916, 35041 }, // Archimonde
    { 11917, 35042 }, // Illidan
    { 11918, 35043 }, // Delrissa
    { 11919, 35044 }, // M'uru (Entropius)
    { 11920, 35045 }, // Ingvar
    { 11921, 35046 }, // Cyanigosa
    { 11922, 35047 }, // Eck
    { 11923, 35048 }, // Onyxia
    { 11924, 35049 }, // Heigan
    { 11925, 35050 }, // Ignis
    { 11926, 35051 }, // Vezax
    { 11927, 35052 }  // Algalon
};

Position const ArenaCenter      = { 746.88f,  618.74f,  411.06f, 4.712389f };
Position const GatePosition     = { 746.261f, 657.401f, 411.681f, 4.65f    };

// Makes the creature attackable and engages every living player along with the mount the player is riding
void EngagePlayers(Creature* creature);

template <class AI, class T>
inline AI* GetTrialOfTheChampionAI(T* obj)
{
    return GetInstanceAI<AI>(obj, ToCScriptName);
}

#define RegisterTrialOfTheChampionCreatureAI(ai_name) RegisterCreatureAIWithFactory(ai_name, GetTrialOfTheChampionAI)
}

#endif
