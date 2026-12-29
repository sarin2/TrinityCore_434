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

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "Map.h"
#include "naxxramas_heroic.h"
#include "Player.h"
#include "Spell.h"
#include "SpellScript.h"

namespace Naxxramas::Heroic::FrostwyrmLair
{
// 72617 - Naxxramas Teleport - Sapphiron Entry
class spell_naxxramas_heroic_frostwyrm_lair : public SpellScript
{
    // Kel'Thuzad only lets those in who have defeated the masters of all four wings
    SpellCastResult CheckWings()
    {
        // The caster is the orb, not a unit
        Unit* target = GetExplTargetUnit();
        Player* player = target ? target->ToPlayer() : nullptr;
        if (!player || !player->GetMap()->IsHeroic())
            return SPELL_CAST_OK;

        InstanceScript const* instance = player->GetInstanceScript();
        if (!instance)
            return SPELL_CAST_OK;

        for (uint32 boss : { BOSS_MAEXXNA, BOSS_LOATHEB, BOSS_THADDIUS, BOSS_HORSEMEN })
        {
            if (instance->GetBossState(boss) == DONE)
                continue;

            Spell::SendCastResult(player, GetSpellInfo(), 0, SPELL_FAILED_NOT_HERE);
            return SPELL_FAILED_NOT_HERE;
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_naxxramas_heroic_frostwyrm_lair::CheckWings);
    }
};
}

void AddSC_naxxramas_frostwyrm_heroic()
{
    using namespace Naxxramas::Heroic::FrostwyrmLair;
    RegisterSpellScript(spell_naxxramas_heroic_frostwyrm_lair);
}
