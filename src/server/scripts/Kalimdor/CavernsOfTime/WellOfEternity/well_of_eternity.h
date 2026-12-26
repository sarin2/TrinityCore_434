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

#ifndef DEF_WELLOFETERNITY_H
#define DEF_WELLOFETERNITY_H

#include "CreatureAIImpl.h"
#include "Define.h"

namespace WellOfEternity
{
constexpr char const* DataHeader = "WOE";
#define WOEScriptName "instance_well_of_eternity"

    uint32 const EncounterCount = 3;
    uint32 const PortalCount = 3;

    enum WOEDataTypes
    {
        // Bosses
        BOSS_PEROTHARN = 0,
        BOSS_QUEEN_AZSHARA = 1,
        BOSS_MANNOROTH_AND_VAROTHEN = 2,

        // Misc
        DATA_WOE_COURTYARD_DOOR01,
        DATA_COURTYARD_GATE_FIREWALL,

        // Progress in front of Peroth'arn
        DATA_COURTYARD_INTRO_DONE,
        DATA_COURTYARD_GUARDS_DEFEATED,
        DATA_ILLIDAN_ESCORT_STARTED,
        DATA_PORTALS_CLOSED,            // number of closed portals, SetData closes the portal with the given index
        DATA_PORTAL_1_CLOSED,
        DATA_PORTAL_2_CLOSED,
        DATA_PORTAL_3_CLOSED,

        // Allies
        DATA_ILLIDAN_COURTYARD,
        DATA_ILLIDAN_WELL,
        DATA_TYRANDE,
        DATA_MALFURION,

        // Mannoroth and Varo'then
        DATA_MANNOROTH,
        DATA_VAROTHEN,
        DATA_PORTAL_TO_THE_TWISTING_NETHER,

        // Flight to the Well
        DATA_BRONZE_DRAKES,
        DATA_DRAGON_SOUL,

        // Achievements
        DATA_LAZY_EYE_FAILED,
        DATA_VAROTHEN_SACRIFICED
    };

    enum WOECreatures
    {
        // Bosses
        NPC_PEROTHARN                       = 55085,
        NPC_QUEEN_AZSHARA                   = 54853,
        NPC_MANNOROTH                       = 54969,
        NPC_CAPTAIN_VAROTHEN                = 55419,

        // Archived by Alurmi's Vessel
        NPC_LEGION_DEMON_PALACE             = 54500,
        NPC_ROYAL_HANDMAIDEN                = 54645,

        // Courtyard
        NPC_ILLIDAN_COURTYARD               = 55500,
        NPC_LEGION_DEMON                    = 55503,
        NPC_CORRUPTED_ARCANIST              = 55654,
        NPC_DREADLORD_DEFENDER              = 55656,
        NPC_GUARDIAN_DEMON                  = 54927,
        NPC_MARCHING_LEGION_DEMON           = 54500,
        NPC_LEGION_PORTAL                   = 54513,
        NPC_PORTAL_CONNECTOR_1              = 55541,
        NPC_PORTAL_CONNECTOR_2              = 55542,
        NPC_PORTAL_CONNECTOR_3              = 55543,
        NPC_FEL_CRYSTAL                     = 55917,
        NPC_FEL_CRYSTAL_STALKER             = 55965,

        // Peroth'arn
        NPC_HUNTING_STALKER                 = 56189,
        NPC_EYE_OF_PEROTHARN_1              = 55868,
        NPC_EYE_OF_PEROTHARN_2              = 55879,
        NPC_FEL_FLAMES_STALKER              = 57329,

        // Queen Azshara
        NPC_ENCHANTED_MAGUS_FIRE            = 54882,
        NPC_ENCHANTED_MAGUS_FROST           = 54883,
        NPC_ENCHANTED_MAGUS_ARCANE          = 54884,
        NPC_HAND_OF_THE_QUEEN               = 54728,
        NPC_ARCANE_CIRCLE                   = 54639,

        // Flight to the Well
        NPC_BRONZE_DRAKE                    = 57107,
        NPC_THE_DRAGON_SOUL                 = 55078,
        NPC_AN_UNKNOWN_EVIL                 = 57201,
        NPC_ALEXSTRASZA                     = 55394,
        NPC_YSERA                           = 55393,
        NPC_NELTHARION                      = 55400,

        // The Well of Eternity
        NPC_ILLIDAN_WELL                    = 55532,
        NPC_TYRANDE                         = 55524,
        NPC_MALFURION                       = 55570,
        NPC_CHROMIE                         = 57913,
        NPC_NOZDORMU_WELL                   = 56102,
        NPC_PORTAL_TO_THE_TWISTING_NETHER   = 56087,
        NPC_DOOMGUARD_ANNIHILATOR           = 55519,
        NPC_ABYSSAL_DOOMBRINGER             = 55510,
        NPC_HIGHGUARD_ELITE                 = 55426,
        NPC_SHADOWBAT_OF_THE_HIGHGUARD      = 57117,
        NPC_DREADLORD_DEBILITATOR           = 55762,
        NPC_DOOMGUARD_DEVASTATOR            = 55739,    // flies out of the portal, Tyrande takes care of it
        NPC_DOOMGUARD_DEVASTATOR_PHASE_2    = 57410,
        NPC_FELHOUND                        = 56001,
        NPC_FELGUARD                        = 56002,
        NPC_INFERNAL                        = 56036,
        NPC_VAROTHENS_MAGICAL_BLADE         = 55837,
        NPC_FEL_FLAMES                      = 55502
    };

    enum WOEGameObjectIds
    {
        GO_WOE_COURTYARD_DOOR01         = 210084,
        GO_WOE_PALACE_DOORS01           = 209937,
        GO_INVISIBLE_FIRE_WALL          = 210097,
        GO_LARGE_FIREWALL_DOOR          = 210234,
        GO_SMALL_FIREWALL_DOOR          = 210130,
        GO_PORTAL_ENERGY_FOCUS_1        = 209366,
        GO_PORTAL_ENERGY_FOCUS_2        = 209447,
        GO_PORTAL_ENERGY_FOCUS_3        = 209448,
        GO_TIME_TRANSIT_DEVICE_ENTRANCE = 209998,
        GO_TIME_TRANSIT_DEVICE_GARDEN   = 209997,
        GO_TIME_TRANSIT_DEVICE_PALACE   = 210000,
        GO_TIME_TRANSIT_DEVICE_WELL     = 209999
    };

    enum WOESpells
    {
        SPELL_SHADOWCLOAK   = 103004,
        SPELL_SHADOWWALK    = 102994
    };

    enum WOEActions
    {
        ACTION_COURTYARD_INTRO = 1,     // Peroth'arn: leaves the courtyard gate to his minions
        ACTION_PORTALS_CLOSED,          // Peroth'arn: comes out of the palace
        ACTION_PLAYER_FOUND,            // Peroth'arn: one of his eyes has found a player
        ACTION_PORTAL_CLOSED,           // Illidan (courtyard): continue to the next portal
        ACTION_INTERRUPT_DRAIN_ESSENCE, // Illidan (courtyard)
        ACTION_HUNT_STARTED,            // Illidan (courtyard)
        ACTION_HUNT_ENDED,              // Illidan (courtyard)
        ACTION_ACTIVATE_MAGUS,          // Enchanted Magus
        ACTION_RESET_MAGUS,
        ACTION_MAGUS_DIED,              // Queen Azshara
        ACTION_ENCOUNTER_STARTED,       // Illidan (both), Tyrande (Well of Eternity)
        ACTION_ENCOUNTER_RESET,
        ACTION_VAROTHEN_DIED,           // Mannoroth, Illidan (Well of Eternity)
        ACTION_BLADE_EMBEDDED,
        ACTION_NETHER_PORTAL,
        ACTION_FINAL_PHASE,
        ACTION_ENCOUNTER_DONE,
        ACTION_WATERS_OF_ETERNITY,
        ACTION_DRAGON_SOUL_SCENE,       // The Dragon Soul: the first drake has taken off
        ACTION_FLY_TO_THE_WELL,         // Bronze Drake
        ACTION_HOLD_DEMON,              // Legion Demon: stopped by the barrier of Illidan
        ACTION_RELEASE_DEMON,
        ACTION_MARCH_TO_PORTAL_1,       // Legion Demon: marches from the palace to one of the portals
        ACTION_MARCH_TO_PORTAL_2,
        ACTION_MARCH_TO_PORTAL_3
    };

    template<class AI>
    AI* GetWellOfEternityAI(Creature* creature)
    {
        return GetInstanceAI<AI>(creature, WOEScriptName);
    }

#define RegisterWellOfEternityCreatureAI(ai_name) RegisterCreatureAIWithFactory(ai_name, GetWellOfEternityAI)
}

#endif // DEF_WELLOFETERNITY_H
