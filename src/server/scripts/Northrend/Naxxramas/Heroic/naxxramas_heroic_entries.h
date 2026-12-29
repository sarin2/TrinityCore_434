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

#ifndef DEF_NAXXRAMAS_HEROIC_ENTRIES_H
#define DEF_NAXXRAMAS_HEROIC_ENTRIES_H

#include "Define.h"

namespace Naxxramas::Heroic
{
// Entry of the creature of the normal modes a creature of the heroic modes stands for, other entries are returned unchanged
inline uint32 GetNormalEntry(uint32 entry)
{
    switch (entry)
    {
        case 70000: return 15956; // Anub'Rekhan
        case 70005: return 15953; // Grand Widow Faerlina
        case 70065: return 15936; // Heigan the Unclean
        case 70140: return 16061; // Instructor Razuvious
        case 70145: return 16060; // Gothik the Harvester
        case 70185: return 30549; // Highlord Mograine
        case 70186: return 16064; // Thane Korth'azz
        case 70187: return 16065; // Lady Blaumeux
        case 70188: return 16063; // Sir Zeliek
        case 70234: return 15932; // Gluth
        case 70236: return 15928; // Thaddius
        case 70237: return 15929; // Stalagg
        case 70238: return 15930; // Feugen
        case 70310: return 15989; // Sapphiron
        case 70313: return 15990; // Kel'Thuzad
        case 70314: return 16980; // The Lich King
        case 70315: return 16998; // Mr. Bigglesworth
        default: return entry;
    }
}
}

#endif
