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
#include "Containers.h"
#include "GameObject.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <map>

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

/*######
## The trials of Archmage Xylem
## Quests 14300, 24478, 24479, achievements 5448, 5546, 5547
## Places of the runes, periods and the speed of the souls are estimates
######*/

enum XylemTrials
{
    NPC_FIRE_PILLAR_BUNNY           = 34773,
    NPC_WEEPING_SOUL                = 35913,

    GO_SHADOW_RUNE                  = 195661,
    GO_PORTAL_OF_WEEPING_SOULS      = 195663,

    // Trial of Fire
    SPELL_FIRE_PILLAR_WARNING       = 66189,
    SPELL_PILLAR_OF_FLAME           = 66190,
    SPELL_FIRE_DANCE                = 66212,
    SPELL_FIZZLE                    = 66222,

    // Trial of Frost
    SPELL_FROSTBURN_AURA            = 66748,

    // Trial of Shadow
    SPELL_SUMMON_WEEPING_SOUL       = 68233,
    SPELL_SOUL_EXHAUSTION           = 68242,
    SPELL_SHADOW_BAIT               = 69862,
    SPELL_ABSORB_DARKNESS           = 69883
};

// 34774 - Fire Pillar Controller Bunny
struct npc_azshara_fire_pillar_controller : public ScriptedAI
{
    npc_azshara_fire_pillar_controller(Creature* creature) : ScriptedAI(creature), _timer(4000) { }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 4000;

        std::vector<Creature*> runes;
        me->GetCreatureListWithEntryInGrid(runes, NPC_FIRE_PILLAR_BUNNY, 40.0f);
        if (runes.empty())
            return;

        // The marked runes burst, all others grow cold
        std::vector<Creature*> burning;
        for (Creature* rune : runes)
        {
            uint8& coldRounds = _coldRounds[rune->GetGUID()];
            if (_marked.count(rune->GetGUID()))
            {
                rune->CastSpell(rune, SPELL_PILLAR_OF_FLAME, true);
                burning.push_back(rune);
                coldRounds = 0;
            }
            else
            {
                rune->CastSpell(rune, SPELL_FIZZLE, true);
                ++coldRounds;
            }
        }

        // The fire hops from every burning rune to the runes around it, nobody can stay in the same rune for long
        _marked.clear();
        for (Creature* rune : burning)
        {
            std::vector<Creature*> neighbors;
            for (Creature* other : runes)
                if (other != rune && other->GetExactDist2d(rune) < 17.0f)
                    neighbors.push_back(other);

            if (!neighbors.empty())
                _marked.insert(Trinity::Containers::SelectRandomContainerElement(neighbors)->GetGUID());
        }

        for (Creature* rune : runes)
            if (_coldRounds[rune->GetGUID()] >= 2)
                _marked.insert(rune->GetGUID());

        while (_marked.size() < runes.size() / 3)
            _marked.insert(Trinity::Containers::SelectRandomContainerElement(runes)->GetGUID());

        for (Creature* rune : runes)
            if (_marked.count(rune->GetGUID()))
                rune->CastSpell(rune, SPELL_FIRE_PILLAR_WARNING, true);
    }

private:
    uint32 _timer;
    std::set<ObjectGuid> _marked;
    std::map<ObjectGuid, uint8> _coldRounds;
};

// 35064 - Eye of Frost
struct npc_azshara_eye_of_frost : public ScriptedAI
{
    npc_azshara_eye_of_frost(Creature* creature) : ScriptedAI(creature), _timer(500) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        DoCastSelf(SPELL_FROSTBURN_AURA, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        // Frostburn is a beam of 8 degrees and hits twice per second
        _timer = 500;
        me->SetFacingTo(Position::NormalizeOrientation(me->GetOrientation() + float(M_PI) * 8.0f / 180.0f));
    }

private:
    uint32 _timer;
};

// 66731 - Frostburn
class spell_azshara_frostburn : public SpellScript
{
    // The frost runes throw a player over the beam
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target)
        {
            return !target->IsPlayer() || target->GetPositionZ() > target->GetFloorZ() + 5.0f;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_azshara_frostburn::FilterTargets, EFFECT_0, TARGET_UNIT_CONE_ENEMY_24);
        OnObjectAreaTargetSelect.Register(&spell_azshara_frostburn::FilterTargets, EFFECT_1, TARGET_UNIT_CONE_ENEMY_24);
    }
};

// 66190 - Pillar of Flame
class spell_azshara_pillar_of_flame : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FIRE_DANCE });
    }

    // The ten dances have to be done in a row, a player in the flames starts again
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->RemoveAurasDueToSpell(SPELL_FIRE_DANCE);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_azshara_pillar_of_flame::HandleHit, EFFECT_1, SPELL_EFFECT_APPLY_AURA);
    }
};

// 66212 - Fire Dance, 68189 - Essence of Ice, 69862 - Shadow Bait
class spell_azshara_trial_progress : public AuraScript
{
    // The amount of the aura is the spell that completes the trial
    void HandleProgress(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (GetStackAmount() >= GetSpellInfo()->StackAmount)
            if (Player* player = GetTarget()->ToPlayer())
                player->CastSpell(player, uint32(GetSpellInfo()->Effects[aurEff->GetEffIndex()].CalcValue()), true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_azshara_trial_progress::HandleProgress, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};

// 68651 - Shadow Puzzle Credit, 68694, 68695, 68696 - See Shadow, Fire and Frost Portal, 69883 - Absorb Darkness, 69888 - Cancel Frost Credit
class spell_azshara_trial_cancel_aura : public SpellScript
{
    void HandleScript(SpellEffIndex effIndex)
    {
        GetHitUnit()->RemoveAurasDueToSpell(uint32(GetEffectValue()));

        // The three portals appear at the same place, only one of them is visible: the last effect names the third one
        if (GetSpellInfo()->Effects[EFFECT_0].ApplyAuraName == SPELL_AURA_MOD_INVISIBILITY_DETECT && effIndex == EFFECT_1)
            GetHitUnit()->RemoveAurasDueToSpell(uint32(GetSpellInfo()->Effects[EFFECT_2].CalcValue()));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_azshara_trial_cancel_aura::HandleScript, EFFECT_ALL, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 69863 - Under the Shadow
class spell_azshara_under_the_shadow : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        std::vector<GameObject*> portals;
        target->GetGameObjectListWithEntryInGrid(portals, GO_PORTAL_OF_WEEPING_SOULS, 80.0f);
        if (portals.empty())
        {
            // The player has left the trial
            Remove();
            return;
        }

        target->CastSpell(Trinity::Containers::SelectRandomContainerElement(portals)->GetPosition(), SPELL_SUMMON_WEEPING_SOUL, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_azshara_under_the_shadow::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 35913 - Weeping Soul
struct npc_azshara_weeping_soul : public ScriptedAI
{
    npc_azshara_weeping_soul(Creature* creature) : ScriptedAI(creature), _timer(250), _finished(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetSpeedRate(MOVE_RUN, 0.7f);
        me->GetMotionMaster()->MoveFollow(summoner, 0.0f, 0.0f);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _finished = true; // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 250;

        Player* player = ObjectAccessor::GetPlayer(*me, _summonerGUID);
        if (!player || !player->IsAlive())
        {
            _finished = true;
            me->DespawnOrUnsummon();
            return;
        }

        if (me->FindNearestGameObject(GO_SHADOW_RUNE, 2.5f))
        {
            _finished = true;
            DoCast(player, SPELL_SHADOW_BAIT, true);
            DoCastSelf(SPELL_SOUL_EXHAUSTION, true);
            me->DespawnOrUnsummon(2s);
        }
        else if (me->GetExactDist(player) < 2.0f)
        {
            _finished = true;
            DoCast(player, SPELL_ABSORB_DARKNESS, true);
            me->DespawnOrUnsummon(500ms);
        }
    }

private:
    ObjectGuid _summonerGUID;
    uint32 _timer;
    bool _finished;
};

/*######
## The Rocketway
######*/

enum Rocketway
{
    MENU_ROCKETWAY                  = 11705,

    OPTION_SOUTHERN_TERMINUS        = 0,
    OPTION_GALLYWIX_EXCHANGE        = 1,
    OPTION_NORTHERN_EXCHANGE        = 2,
    OPTION_NORTHERN_TERMINUS        = 3,

    AREA_SOUTHERN_TERMINUS          = 4828,
    AREA_NORTHERN_TERMINUS          = 2497,

    SPELL_FULL_RIDE_CREDIT          = 92686
};

Position const RocketwayStations[] =
{
    { 2649.970f, -6169.920f, 138.690f, 0.366f },
    { 3555.960f, -4805.340f, 161.290f, 1.553f },
    { 4479.860f, -5716.400f, 146.150f, 3.892f },
    { 4607.200f, -7029.680f, 154.290f, 5.166f }
};

// 43217 - Bilgewater Rocket-jockey
struct npc_bilgewater_rocket_jockey : public ScriptedAI
{
    npc_bilgewater_rocket_jockey(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_ROCKETWAY || gossipListId > OPTION_NORTHERN_TERMINUS)
            return false;

        CloseGossipMenuFor(player);

        // Achievement 5454: from one end to the other without a stop
        // The rocket casts the spell on its summoner. There is no path for the ride, the player arrives at once
        if ((player->GetAreaId() == AREA_SOUTHERN_TERMINUS && gossipListId == OPTION_NORTHERN_TERMINUS) ||
            (player->GetAreaId() == AREA_NORTHERN_TERMINUS && gossipListId == OPTION_SOUTHERN_TERMINUS))
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_FULL_RIDE_CREDIT, 0, 0, me);

        player->NearTeleportTo(RocketwayStations[gossipListId]);
        return true;
    }
};
}

void AddSC_azshara()
{
    using namespace Azshara;
    RegisterCreatureAI(npc_bilgewater_rocket_jockey);
    RegisterSpellScript(spell_azshara_thundering_rush);
    RegisterCreatureAI(npc_azshara_fire_pillar_controller);
    RegisterCreatureAI(npc_azshara_eye_of_frost);
    RegisterCreatureAI(npc_azshara_weeping_soul);
    RegisterSpellScript(spell_azshara_pillar_of_flame);
    RegisterSpellScript(spell_azshara_frostburn);
    RegisterSpellScript(spell_azshara_trial_progress);
    RegisterSpellScript(spell_azshara_trial_cancel_aura);
    RegisterSpellScript(spell_azshara_under_the_shadow);
}
