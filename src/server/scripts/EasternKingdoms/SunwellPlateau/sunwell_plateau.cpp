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

/* ScriptData
SDName: Sunwell_Plateau
SD%Complete: 0
SDComment: Placeholder, Epilogue after Kil'jaeden, Captain Selana Gossips
EndScriptData */

/* ContentData
npc_prophet_velen
npc_captain_selana
EndContentData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "sunwell_plateau.h"

namespace SunwellPlateau
{
/*######
## npc_prophet_velen
######*/

enum ProphetSpeeches
{
    PROPHET_SAY1 = -1580099,
    PROPHET_SAY2 = -1580100,
    PROPHET_SAY3 = -1580101,
    PROPHET_SAY4 = -1580102,
    PROPHET_SAY5 = -1580103,
    PROPHET_SAY6 = -1580104,
    PROPHET_SAY7 = -1580105,
    PROPHET_SAY8 = -1580106
};

enum LiadrinnSpeeches
{
    LIADRIN_SAY1 = -1580107,
    LIADRIN_SAY2 = -1580108,
    LIADRIN_SAY3 = -1580109
};

/*######
## npc_captain_selana
######*/

#define CS_GOSSIP1 "Give me a situation report, Captain."
#define CS_GOSSIP2 "What went wrong?"
#define CS_GOSSIP3 "Why did they stop?"
#define CS_GOSSIP4 "Your insight is appreciated."

enum SunwellTrashSpells
{
    // Sunblade Arch Mage
    SPELL_BLINK_TELEPORT        = 46571
};

uint32 const CataclysmBreathSpells[] =
{
    46293, // Corrosive Poison
    46294, // Fevered Fatigue
    46295, // Hex
    46296, // Necrotic Poison
    46297, // Piercing Shadow
    46298, // Shrink
    46299, // Wavering Will
    46300  // Withered Touch
};

// 46573 - Blink
class spell_sunblade_arch_mage_blink : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BLINK_TELEPORT });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!targets.empty())
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_BLINK_TELEPORT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sunblade_arch_mage_blink::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_sunblade_arch_mage_blink::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 46292 - Cataclysm Breath
class spell_cataclysm_hound_cataclysm_breath : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo(CataclysmBreathSpells);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        // The number of the effects is an estimate
        for (uint8 i = 0; i < 4; ++i)
            GetCaster()->CastSpell(GetHitUnit(), Trinity::Containers::SelectRandomContainerElement(CataclysmBreathSpells), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_cataclysm_hound_cataclysm_breath::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_sunwell_plateau()
{
    using namespace SunwellPlateau;
    RegisterSpellScript(spell_sunblade_arch_mage_blink);
    RegisterSpellScript(spell_cataclysm_hound_cataclysm_breath);
}
