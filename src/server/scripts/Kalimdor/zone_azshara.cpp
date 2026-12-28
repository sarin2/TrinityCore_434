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

enum FadeToBlack
{
    QUEST_FADE_TO_BLACK                 = 24467,

    NPC_TWILIGHT_LORD_KATRANA           = 36638,
    NPC_KALECGOS                        = 36689,

    SPELL_ARCANE_BOLT                   = 15230,
    SPELL_MALICION_KILL_CREDIT          = 69853,
    SPELL_KALECGOS_TO_KALEC_TRANSFORM   = 69852,

    SAY_MALICION_SEIZE                  = 0,
    SAY_KALECGOS_RESCUE                 = 0,

    EVENT_MALICION_WATCH_KATRANA        = 1,
    EVENT_MALICION_TAKE_OFF,
    EVENT_MALICION_FIND_PLAYER,
    EVENT_MALICION_SEIZE,
    EVENT_MALICION_RISE,
    EVENT_MALICION_KALECGOS_ARRIVES,
    EVENT_MALICION_KALECGOS_SPEAKS,
    EVENT_MALICION_ARCANE_BOLT,
    EVENT_MALICION_DIE,

    POINT_MALICION_FLIGHT               = 1
};

Position const MalicionAltarPosition    = { 4766.2f, -7328.0f, 142.0f, 1.3f };
Position const KalecgosArrivalPosition  = { 4735.0f, -7275.0f, 165.0f, 5.24f };

/*
 * 36649 - Malicion
 * Level 83, he is not meant to be fought: he watches the fight with Twilight Lord Katrana from above, seizes a player after her
 * death and is killed by Kalecgos
 */
struct npc_azshara_malicion : public ScriptedAI
{
    npc_azshara_malicion(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_MALICION_WATCH_KATRANA, 1s);
        _playerGUID.Clear();
        _kalecgosGUID.Clear();
        _katranaGUID.Clear();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void AttackStart(Unit* /*target*/) override { }

    void JustReachedHome() override
    {
        me->SetDisableGravity(false);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MALICION_WATCH_KATRANA:
                    if (!WatchKatrana())
                        return;
                    break;
                case EVENT_MALICION_TAKE_OFF:
                    FlyTo(MalicionAltarPosition);
                    break;
                case EVENT_MALICION_FIND_PLAYER:
                {
                    Player* player = FindPlayer();
                    if (!player)
                    {
                        EnterEvadeMode(EVADE_REASON_OTHER);
                        return;
                    }

                    _playerGUID = player->GetGUID();
                    Talk(SAY_MALICION_SEIZE, player);
                    Position pos = player->GetPosition();
                    pos.m_positionZ += 2.0f;
                    FlyTo(pos);
                    _events.ScheduleEvent(EVENT_MALICION_SEIZE, 2500ms);
                    break;
                }
                case EVENT_MALICION_SEIZE:
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
                    if (!player || !player->IsAlive() || !me->IsWithinDistInMap(player, 60.0f))
                    {
                        EnterEvadeMode(EVADE_REASON_OTHER);
                        return;
                    }

                    player->EnterVehicle(me, 0);
                    _events.ScheduleEvent(EVENT_MALICION_RISE, 500ms);
                    break;
                }
                case EVENT_MALICION_RISE:
                {
                    // Not higher than a player can fall without harm
                    Position pos = me->GetPosition();
                    pos.m_positionZ += 7.0f;
                    FlyTo(pos);
                    _events.ScheduleEvent(EVENT_MALICION_KALECGOS_ARRIVES, 2500ms);
                    break;
                }
                case EVENT_MALICION_KALECGOS_ARRIVES:
                    if (Creature* kalecgos = me->SummonCreature(NPC_KALECGOS, KalecgosArrivalPosition, TEMPSUMMON_TIMED_DESPAWN, 2 * MINUTE * IN_MILLISECONDS))
                    {
                        _kalecgosGUID = kalecgos->GetGUID();
                        kalecgos->SetReactState(REACT_PASSIVE);
                        kalecgos->SetImmuneToAll(true);
                        kalecgos->SetDisableGravity(true);
                        float const angle = me->GetAngle(kalecgos);
                        kalecgos->GetMotionMaster()->MovePoint(POINT_MALICION_FLIGHT, me->GetPositionX() + 22.0f * std::cos(angle), me->GetPositionY() + 22.0f * std::sin(angle), me->GetPositionZ() + 6.0f, false);
                    }
                    _events.ScheduleEvent(EVENT_MALICION_KALECGOS_SPEAKS, 3s);
                    break;
                case EVENT_MALICION_KALECGOS_SPEAKS:
                    if (Creature* kalecgos = ObjectAccessor::GetCreature(*me, _kalecgosGUID))
                    {
                        kalecgos->SetFacingToObject(me);
                        kalecgos->AI()->Talk(SAY_KALECGOS_RESCUE);
                    }
                    _events.ScheduleEvent(EVENT_MALICION_ARCANE_BOLT, 2s);
                    break;
                case EVENT_MALICION_ARCANE_BOLT:
                    if (Creature* kalecgos = ObjectAccessor::GetCreature(*me, _kalecgosGUID))
                    {
                        me->SetImmuneToNPC(false);
                        kalecgos->SetImmuneToNPC(false);
                        kalecgos->CastSpell(me, SPELL_ARCANE_BOLT, true);
                    }
                    _events.ScheduleEvent(EVENT_MALICION_DIE, 1200ms);
                    break;
                case EVENT_MALICION_DIE:
                    Die();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Returns false if he goes home
    bool WatchKatrana()
    {
        // Set while she fights
        if (!_katranaGUID)
        {
            if (Creature* katrana = me->FindNearestCreature(NPC_TWILIGHT_LORD_KATRANA, 60.0f))
            {
                if (katrana->IsInCombat())
                {
                    _katranaGUID = katrana->GetGUID();
                    _events.ScheduleEvent(EVENT_MALICION_TAKE_OFF, 3500ms);
                }
            }

            _events.Repeat(500ms);
            return true;
        }

        Creature* katrana = ObjectAccessor::GetCreature(*me, _katranaGUID);
        if (katrana && !katrana->IsAlive())
        {
            _events.CancelEvent(EVENT_MALICION_TAKE_OFF);
            _events.ScheduleEvent(EVENT_MALICION_FIND_PLAYER, 1s);
            return true;
        }

        if (!katrana || !katrana->IsInCombat())
        {
            EnterEvadeMode(EVADE_REASON_OTHER);
            return false;
        }

        _events.Repeat(500ms);
        return true;
    }

    void FlyTo(Position const& pos)
    {
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(POINT_MALICION_FLIGHT, pos, false);
    }

    // Players on the quest first
    Player* FindPlayer() const
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);

        Player* nearest = nullptr;
        for (Player* player : players)
        {
            if (!player->IsAlive() || player->IsGameMaster() || player->GetVehicle())
                continue;

            if (player->GetQuestStatus(QUEST_FADE_TO_BLACK) != QUEST_STATUS_INCOMPLETE)
                continue;

            if (!nearest || me->GetDistanceOrder(player, nearest))
                nearest = player;
        }

        return nearest;
    }

    void Die()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (player && player->GetVehicleBase() == me)
            player->ExitVehicle();

        DoCastSelf(SPELL_MALICION_KILL_CREDIT, true);

        if (Creature* kalecgos = ObjectAccessor::GetCreature(*me, _kalecgosGUID))
        {
            kalecgos->CombatStop(true);
            kalecgos->SetImmuneToAll(true);

            // He lands at the place of the dead drake and can take the quest
            Position const pos = me->GetHomePosition();
            kalecgos->m_Events.AddEventAtOffset([kalecgos, pos]()
            {
                kalecgos->GetMotionMaster()->MoveLand(0, pos);
            }, 2s);
            kalecgos->m_Events.AddEventAtOffset([kalecgos]()
            {
                kalecgos->SetDisableGravity(false);
                kalecgos->CastSpell(kalecgos, SPELL_KALECGOS_TO_KALEC_TRANSFORM, true);
            }, 9s);
        }

        me->KillSelf();
    }

    EventMap _events;
    ObjectGuid _katranaGUID;
    ObjectGuid _playerGUID;
    ObjectGuid _kalecgosGUID;
};

// 69202 - Cryomatic 16 Freezing Lens
class spell_azshara_cryomatic_freezing_lens : public AuraScript
{
    // The frozen drake drops out of the sky
    void HandleApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Creature* target = GetTarget()->ToCreature();
        if (!target)
            return;

        target->CastSpell(target, aurEff->GetAmount(), true);
        target->SetDisableGravity(false);
        target->GetMotionMaster()->MoveFall();
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Creature* target = GetTarget()->ToCreature())
            if (target->IsAlive())
                target->SetDisableGravity(target->GetMovementTemplate().IsGravityInitiallyDisabled());
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_azshara_cryomatic_freezing_lens::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_azshara_cryomatic_freezing_lens::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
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
    RegisterCreatureAI(npc_azshara_malicion);
    RegisterSpellScript(spell_azshara_cryomatic_freezing_lens);
}
