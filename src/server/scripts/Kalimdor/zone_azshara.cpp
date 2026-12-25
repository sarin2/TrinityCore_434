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
#include "SpellInfo.h"
#include "SpellScript.h"
#include "Unit.h"

namespace Azshara
{
// 80957 - Thundering Rush (Thunderhead Hippogryph)
class spell_azshara_thundering_rush : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ uint32(spellInfo->Effects[EFFECT_1].CalcValue()) });
    }

    // Leaves a trail of lightning along the way of the charge, the caster has to be at the starting point for this
    void HandleLightningTrail(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        SpellEffectInfo const& trail = GetSpellInfo()->Effects[EFFECT_1];
        float const step = GetSpellInfo()->Effects[effIndex].CalcRadius(caster) / std::max(trail.MiscValue, 1);
        for (int32 i = 1; i <= trail.MiscValue; ++i)
        {
            Position const pos = caster->GetFirstCollisionPosition(step * i, 0.0f);
            caster->CastSpell(pos, trail.CalcValue(caster), true);

            // The charge ends at an obstacle
            if (caster->GetExactDist2d(pos) < step * i - 1.0f)
                break;
        }
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_azshara_thundering_rush::HandleLightningTrail, EFFECT_0, SPELL_EFFECT_CHARGE_DEST);
    }
};
}

void AddSC_azshara()
{
    using namespace Azshara;
    RegisterSpellScript(spell_azshara_thundering_rush);
}
