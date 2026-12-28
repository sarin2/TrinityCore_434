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
#include "EventMap.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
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

enum Gauntlet
{
    SAY_BRING_FORTH_THE_IMPS    = 0,
    SPELL_BURNING_WINDS         = 46308,
    EVENT_SEND_IMP              = 1,
    POINT_GAUNTLET_FOOT         = 1
};

// From the top of the ramp down into the Dead Scar, read off the navigation mesh
Position const GauntletPath[] =
{
    { 1685.1f, 524.9f, 85.3f },
    { 1671.5f, 544.5f, 85.2f },
    { 1645.9f, 563.7f, 85.7f },
    { 1626.3f, 577.4f, 84.9f },
    { 1611.8f, 582.0f, 84.9f },
    { 1602.5f, 576.9f, 83.1f },
    { 1612.7f, 564.6f, 75.6f },
    { 1628.0f, 546.0f, 64.2f },
    { 1643.2f, 527.5f, 54.7f },
    { 1648.3f, 521.3f, 51.7f },
    { 1645.0f, 516.5f, 50.6f },
    { 1616.3f, 532.7f, 50.6f },
    { 1581.8f, 552.9f, 50.6f },
    { 1573.0f, 561.5f, 50.6f },
    { 1569.0f, 558.0f, 48.0f },
    { 1574.9f, 543.1f, 40.7f },
    { 1580.0f, 530.0f, 33.2f },
    { 1580.8f, 512.0f, 32.5f }
};

// 25848 - Gauntlet Imp Trigger
struct npc_sunwell_gauntlet_imp_trigger : public ScriptedAI
{
    npc_sunwell_gauntlet_imp_trigger(Creature* creature) : ScriptedAI(creature) { }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_GAUNTLET || !_events.Empty())
            return;

        Creature* commander = me->FindNearestCreature(NPC_SHADOWSWORD_COMMANDER, 40.0f);
        if (!commander)
            return;

        _commanderGUID = commander->GetGUID();
        commander->AI()->Talk(SAY_BRING_FORTH_THE_IMPS);
        me->setActive(true);
        _events.ScheduleEvent(EVENT_SEND_IMP, 2s);
    }

    void JustSummoned(Creature* summon) override
    {
        // They leave the sight of the raid on their way
        summon->setActive(true);
        summon->SetDisableReputationGain(true);
        summon->CastSpell(summon, SPELL_BURNING_WINDS, true);
        summon->GetMotionMaster()->MoveSmoothPath(POINT_GAUNTLET_FOOT, GauntletPath, std::size(GauntletPath));
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_SEND_IMP)
            return;

        // Ends with the commander, and after a wipe until the next fight
        Creature* commander = ObjectAccessor::GetCreature(*me, _commanderGUID);
        if (!commander || !commander->IsAlive() || !IsRaidNear())
        {
            me->setActive(false);
            return;
        }

        me->SummonCreature(NPC_VOLATILE_FIEND, me->GetPosition(), TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 90000);
        _events.Repeat(8s); // estimate
    }

private:
    bool IsRaidNear() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDist2d(player, 250.0f))
                    return true;

        return false;
    }

    EventMap _events;
    ObjectGuid _commanderGUID;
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
    RegisterSunwellPlateauCreatureAI(npc_sunwell_gauntlet_imp_trigger);
    RegisterSpellScript(spell_sunblade_arch_mage_blink);
    RegisterSpellScript(spell_cataclysm_hound_cataclysm_breath);
}
