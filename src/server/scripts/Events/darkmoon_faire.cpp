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
#include "Battleground.h"
#include "Containers.h"
#include "DBCStores.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DarkmoonFaire
{
// The first spell of a game takes the token, only the next one looks for the place of the game. Do not take a token for nothing.
bool IsAtGame(Player* player, uint32 focusEntry, uint32 gameSpellId)
{
    if (player->FindNearestGameObject(focusEntry, 0.5f))
        return true;

    Spell::SendCastResult(player, sSpellMgr->AssertSpellInfo(gameSpellId), 0, SPELL_FAILED_REQUIRES_SPELL_FOCUS);
    return false;
}

/*######
## The Humanoid Cannonball
######*/

enum Cannon
{
    NPC_DARKMOON_FAIRE_CANNON           = 15218,
    NPC_CANNON_TARGET_BUNNY             = 33068,

    SPELL_CANNON_TOKEN                  = 101898,
    SPELL_IN_THE_CANNON                 = 102112,
    SPELL_TELEPORT_INTO_CANNON          = 102113,
    SPELL_MAGIC_WINGS                   = 102116,
    SPELL_CANCEL_WINGS_ACTION_BAR       = 102121,
    SPELL_CANNONBALL                    = 62244,
    SPELL_LANDED                        = 62187,
    SPELL_LANDING_RESULTS               = 62180,
    SPELL_LANDING_RESULTS_KILL_CREDIT   = 100962,
    SPELL_BULLSEYE                      = 62173,
    SPELL_GREAT_SHOT                    = 62175,
    SPELL_POOR_SHOT                     = 62179,

    GOSSIP_MENU_MAXIMA                  = 6575,
    GOSSIP_OPTION_LAUNCH                = 1,

    // Ticks of 200 ms before the first look at the ground, the launch itself needs some time to arrive
    CANNONBALL_MIN_FLIGHT_TICKS         = 10
};

// The radii of the three area auras of the target: 62171, 62174 and 62178
constexpr float BullseyeRadius  = 3.0f;
constexpr float GreatShotRadius = 7.0f;
constexpr float PoorShotRadius  = 15.0f;

struct npc_darkmoon_maxima_blastenheimer : public ScriptedAI
{
    npc_darkmoon_maxima_blastenheimer(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_MAXIMA || gossipListId != GOSSIP_OPTION_LAUNCH)
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_CANNON_TOKEN);
        return true;
    }
};

// 101898 - Cannon (takes the game token)
class spell_darkmoon_cannon_token : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_IN_THE_CANNON, SPELL_TELEPORT_INTO_CANNON });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        caster->Dismount();
        caster->CastSpell(caster, SPELL_TELEPORT_INTO_CANNON, true);
        caster->CastSpell(caster, SPELL_IN_THE_CANNON, true);
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_darkmoon_cannon_token::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 102112 - Cannon (the five seconds inside of the cannon)
class spell_darkmoon_cannon_loaded : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MAGIC_WINGS, SPELL_CANCEL_WINGS_ACTION_BAR, SPELL_CANNONBALL });
    }

    void PreventTrigger(AuraEffect const* /*aurEff*/)
    {
        // The client data has no spell here
        PreventDefaultAction();
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->SetControlled(true, UNIT_STATE_ROOT);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        target->SetControlled(false, UNIT_STATE_ROOT);
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        // The cannon stands behind the player, the knock back of the wings goes straight to the target in the water
        if (Creature* cannon = target->FindNearestCreature(NPC_DARKMOON_FAIRE_CANNON, 30.0f))
        {
            // The wings need the aura of the action bar on the target
            target->CastSpell(target, SPELL_CANCEL_WINGS_ACTION_BAR, true);
            cannon->CastSpell(target, SPELL_MAGIC_WINGS, true);
            target->CastSpell(target, SPELL_CANNONBALL, true);
        }
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_darkmoon_cannon_loaded::HandleApply, EFFECT_0, SPELL_AURA_TRANSFORM, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_darkmoon_cannon_loaded::HandleRemove, EFFECT_0, SPELL_AURA_TRANSFORM, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_darkmoon_cannon_loaded::PreventTrigger, EFFECT_2, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 62244 - Cannonball!
class spell_darkmoon_cannonball : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MAGIC_WINGS, SPELL_CANCEL_WINGS_ACTION_BAR, SPELL_LANDED, SPELL_LANDING_RESULTS });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        Unit* target = GetTarget();
        if (aurEff->GetTickNumber() < CANNONBALL_MIN_FLIGHT_TICKS || target->IsFalling())
            return;

        target->RemoveAurasDueToSpell(SPELL_MAGIC_WINGS);
        target->RemoveAurasDueToSpell(SPELL_CANCEL_WINGS_ACTION_BAR);
        target->CastSpell(target, SPELL_LANDED, true);
        target->CastSpell(target, SPELL_LANDING_RESULTS, true);
        Remove();
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_darkmoon_cannonball::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 62180 - [DND] Landing Results!
class spell_darkmoon_landing_results : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BULLSEYE, SPELL_GREAT_SHOT, SPELL_POOR_SHOT, SPELL_LANDING_RESULTS_KILL_CREDIT });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Creature* bunny = caster->FindNearestCreature(NPC_CANNON_TARGET_BUNNY, 60.0f);
        if (!bunny)
            return;

        float const distance = caster->GetExactDist2d(bunny);
        uint32 resultSpell = SPELL_POOR_SHOT;
        uint8 points = 1;
        if (distance <= BullseyeRadius)
        {
            resultSpell = SPELL_BULLSEYE;
            points = 5;
        }
        else if (distance <= GreatShotRadius)
        {
            resultSpell = SPELL_GREAT_SHOT;
            points = 3;
        }
        else if (distance > PoorShotRadius)
            return;

        caster->CastSpell(caster, resultSpell, true);
        for (uint8 i = 0; i < points; ++i)
            caster->CastSpell(caster, SPELL_LANDING_RESULTS_KILL_CREDIT, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_darkmoon_landing_results::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/*######
## Shooting Gallery
######*/

enum ShootingGallery
{
    NPC_SHOOTING_GALLERY_TARGET         = 24171,

    GO_SHOOTING_GALLERY_FOCUS           = 186624,

    SPELL_CREATE_RIFLE_GOSSIP           = 101991, // the player answers with 101990, which takes the game token
    SPELL_CRACK_SHOT                    = 101871,
    SPELL_TARGET_INDICATOR              = 45723,
    SPELL_TARGET_INDICATOR_QUICK_SHOT   = 101010,
    SPELL_TARGET_HIT                    = 43300,
    SPELL_QUICK_SHOT                    = 101012,

    GOSSIP_MENU_RINLING                 = 6225,
    GOSSIP_OPTION_SHOOT                 = 1
};

constexpr float ShootingGalleryRange    = 40.0f;
// Half of the width of a target
constexpr float ShootingTargetSize      = 1.0f;

struct npc_darkmoon_rinling : public ScriptedAI
{
    npc_darkmoon_rinling(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _lastTarget(0) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_RINLING || gossipListId != GOSSIP_OPTION_SHOOT)
            return false;

        CloseGossipMenuFor(player);
        if (IsAtGame(player, GO_SHOOTING_GALLERY_FOCUS, SPELL_CRACK_SHOT))
            me->CastSpell(player, SPELL_CREATE_RIFLE_GOSSIP, true);
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        // The next target lights up when the last one goes out
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 500;
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, ShootingGalleryRange);
        if (std::none_of(players.begin(), players.end(), [](Player* player) { return player->HasAura(SPELL_CRACK_SHOT); }))
            return;

        std::vector<Creature*> targets;
        me->GetCreatureListWithEntryInGrid(targets, NPC_SHOOTING_GALLERY_TARGET, ShootingGalleryRange);
        if (std::any_of(targets.begin(), targets.end(), [](Creature* target) { return target->HasAura(SPELL_TARGET_INDICATOR); }))
            return;

        if (targets.size() > 1)
            targets.erase(std::remove_if(targets.begin(), targets.end(), [this](Creature* target) { return target->GetSpawnId() == _lastTarget; }), targets.end());

        if (targets.empty())
            return;

        Creature* target = Trinity::Containers::SelectRandomContainerElement(targets);
        _lastTarget = target->GetSpawnId();
        target->CastSpell(target, SPELL_TARGET_INDICATOR, true);
        target->CastSpell(target, SPELL_TARGET_INDICATOR_QUICK_SHOT, true);
    }

private:
    uint32 _checkTimer;
    ObjectGuid::LowType _lastTarget;
};

// 101872 - Shoot
class spell_darkmoon_shooting_gallery_shoot : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_TARGET_HIT, SPELL_QUICK_SHOT });
    }

    // The cone of the client data is one degree wide and counts to the middle of the target. Take the target that the shot really touches.
    void SelectTarget(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Unit* caster = GetCaster();
        std::list<Creature*> bunnies;
        caster->GetCreatureListWithEntryInGrid(bunnies, NPC_SHOOTING_GALLERY_TARGET, ShootingGalleryRange);

        Creature* best = nullptr;
        float bestOffset = ShootingTargetSize;
        for (Creature* bunny : bunnies)
        {
            float const angle = Position::NormalizeOrientation(caster->GetAngle(bunny) - caster->GetOrientation());
            if (std::cos(angle) <= 0.0f)
                continue;

            float const offset = std::fabs(std::sin(angle)) * caster->GetExactDist2d(bunny);
            if (offset <= bestOffset)
            {
                bestOffset = offset;
                best = bunny;
            }
        }

        if (best)
            targets.push_back(best);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!target->HasAura(SPELL_TARGET_INDICATOR))
            return;

        Unit* caster = GetCaster();
        caster->CastSpell(caster, SPELL_TARGET_HIT, true);
        if (target->HasAura(SPELL_TARGET_INDICATOR_QUICK_SHOT))
            caster->CastSpell(caster, SPELL_QUICK_SHOT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_darkmoon_shooting_gallery_shoot::SelectTarget, EFFECT_0, TARGET_UNIT_CONE_ENTRY);
        OnEffectHitTarget.Register(&spell_darkmoon_shooting_gallery_shoot::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

/*######
## Tonk Challenge
######*/

enum TonkChallenge
{
    NPC_DARKMOON_STEAM_TONK             = 54588,
    NPC_FINLAY_COOLSHOT                 = 54605,
    NPC_TONK_TARGET                     = 33081,

    GO_TONK_CONSOLE                     = 209342,

    SPELL_TONK_GOSSIP                   = 102191, // the player answers with 102192, which takes the game token
    SPELL_SUMMON_DARKMOON_TONK          = 102190,
    SPELL_TONKED                        = 102178,
    SPELL_TONK_TARGET_HIT               = 62265,
    SPELL_ENEMY_TONK_HIT                = 110162,
    SPELL_MARKED                        = 102341,
    SPELL_CANNON_SHOT                   = 102227,

    GOSSIP_MENU_FINLAY                  = 13019,
    GOSSIP_OPTION_TONK                  = 1,

    // Control 3 (the player steers the summoned creature), faction of the tonks
    SUMMON_PROPERTIES_TONK              = 428,

    MAX_TONK_TARGETS                    = 12,
    ENEMY_TONK_SHOT_DAMAGE              = 8
};

// Middle of the paper town, area trigger 7340
Position const TonkArena = { -4135.69f, 6304.55f, 13.2001f, 0.0f };
constexpr float TonkArenaRadius     = 16.0f;
constexpr float EnemyTonkRange      = 12.0f;
constexpr float EnemyTonkShotRadius = 2.0f;
constexpr Milliseconds TonkGameTime = 60s;

struct npc_darkmoon_finlay_coolshot : public ScriptedAI
{
    npc_darkmoon_finlay_coolshot(Creature* creature) : ScriptedAI(creature), _summons(creature), _checkTimer(1000) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_FINLAY || gossipListId != GOSSIP_OPTION_TONK)
            return false;

        CloseGossipMenuFor(player);
        if (IsAtGame(player, GO_TONK_CONSOLE, SPELL_SUMMON_DARKMOON_TONK))
            me->CastSpell(player, SPELL_TONK_GOSSIP, true);
        return true;
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);
        if (std::none_of(players.begin(), players.end(), [](Player* player) { return player->HasAura(SPELL_TONKED); }))
        {
            _summons.DespawnAll();
            return;
        }

        for (std::size_t i = _summons.size(); i < MAX_TONK_TARGETS; ++i)
        {
            float const angle = frand(0.0f, float(M_PI) * 2.0f);
            float const distance = TonkArenaRadius * std::sqrt(frand(0.0f, 1.0f));
            Position const pos(TonkArena.GetPositionX() + distance * std::cos(angle), TonkArena.GetPositionY() + distance * std::sin(angle), TonkArena.GetPositionZ(), angle);
            me->SummonCreature(NPC_TONK_TARGET, pos, TEMPSUMMON_MANUAL_DESPAWN);
        }
    }

private:
    SummonList _summons;
    uint32 _checkTimer;
};

// 102190 - Summon Darkmoon Tonk
class spell_darkmoon_summon_tonk : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_TONKED });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetCharmed() || player->GetVehicle())
            return;

        player->Dismount();

        SummonCreatureExtraArgs args;
        args.SummonProperties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_TONK);
        args.Summoner = player;
        args.SummonDuration = uint32(TonkGameTime.count());
        // Between the consoles and the paper town
        Position pos = TonkArena;
        pos.m_positionX += 4.0f;
        pos.m_positionY += 12.0f;
        pos.SetOrientation(float(M_PI) * 1.5f);
        if (player->GetMap()->SummonCreature(NPC_DARKMOON_STEAM_TONK, pos, args))
            player->CastSpell(player, SPELL_TONKED, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_darkmoon_summon_tonk::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 102178 - Tonked!
class spell_darkmoon_tonked : public AuraScript
{
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* charm = GetTarget()->GetCharmed())
            if (charm->GetEntry() == NPC_DARKMOON_STEAM_TONK)
                if (Creature* tonk = charm->ToCreature())
                    tonk->DespawnOrUnsummon(1ms);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_darkmoon_tonked::HandleRemove, EFFECT_1, SPELL_AURA_ENABLE_ALT_POWER, AURA_EFFECT_HANDLE_REAL);
    }
};

// Tonk Target, Enemy Tonk and Enemy MiniZep
struct npc_darkmoon_tonk_target : public ScriptedAI
{
    npc_darkmoon_tonk_target(Creature* creature) : ScriptedAI(creature), _shotTimer(urand(2000, 5000)), _hit(false)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void Reset() override
    {
        _hit = false;
    }

    void AttackStart(Unit* /*who*/) override { }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (damage < me->GetHealth() || _hit)
        {
            if (_hit)
                damage = 0;
            return;
        }

        Player* player = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!player || !player->HasAura(SPELL_TONKED))
            return;

        // The credit comes from the spell, a real kill would count twice
        damage = 0;
        _hit = true;
        player->CastSpell(player, me->GetEntry() == NPC_TONK_TARGET ? SPELL_TONK_TARGET_HIT : SPELL_ENEMY_TONK_HIT, true);
        me->CombatStop();
        me->DespawnOrUnsummon(1ms, 10s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->GetEntry() == NPC_TONK_TARGET || _hit)
            return;

        if (_shotTimer > diff)
        {
            _shotTimer -= diff;
            return;
        }

        _shotTimer = urand(4000, 6000);
        Creature* tonk = me->FindNearestCreature(NPC_DARKMOON_STEAM_TONK, EnemyTonkRange);
        if (!tonk)
            return;

        // The shot flies to the place where the tonk was when it got marked
        Position const place = tonk->GetPosition();
        me->SetFacingToObject(tonk);
        me->CastSpell(tonk, SPELL_MARKED, true);
        me->CastSpell(place, SPELL_CANNON_SHOT, true);
        me->m_Events.AddEventAtOffset([this, place]()
        {
            if (!me->IsAlive() || _hit)
                return;

            if (Creature* target = me->FindNearestCreature(NPC_DARKMOON_STEAM_TONK, EnemyTonkRange * 2.0f))
            {
                if (target->GetExactDist2d(place) > EnemyTonkShotRadius)
                    return;

                Player* player = target->GetCharmerOrOwnerPlayerOrPlayerItself();
                Unit::DealDamage(me, target, ENEMY_TONK_SHOT_DAMAGE);
                // The game is over when the tonk is destroyed. The tonk itself has the AI of a possessed creature and can not tell it
                if (player && !target->IsAlive())
                    player->RemoveAurasDueToSpell(SPELL_TONKED);
            }
        }, 2500ms);
    }

private:
    uint32 _shotTimer;
    bool _hit;
};

/*######
## Darkmoon artifacts of the battlegrounds
######*/

enum Artifacts
{
    ITEM_DARKMOON_ADVENTURERS_GUIDE     = 71634,
    ITEM_BANNER_OF_THE_FALLEN           = 71951,
    ITEM_CAPTURED_INSIGNIA              = 71952,
    ITEM_FALLEN_ADVENTURERS_JOURNAL     = 71953
};

// Chance for one of the three artifacts per kill
constexpr float ArtifactChance = 10.0f;

class player_darkmoon_battleground_artifacts : public PlayerScript
{
public:
    player_darkmoon_battleground_artifacts() : PlayerScript("player_darkmoon_battleground_artifacts") { }

    void OnPVPKill(Player* killer, Player* killed) override
    {
        // Same rules as for honor: no arenas, nobody of the own team and no victims of a much lower level
        if (killer == killed || !killer->InBattleground() || killer->InArena() || killer->GetBGTeam() == killed->GetBGTeam() || !killer->isHonorOrXPTarget(killed))
            return;

        if (!killer->HasItemCount(ITEM_DARKMOON_ADVENTURERS_GUIDE) || !roll_chance_f(ArtifactChance))
            return;

        std::vector<uint32> artifacts;
        for (uint32 item : { ITEM_BANNER_OF_THE_FALLEN, ITEM_CAPTURED_INSIGNIA, ITEM_FALLEN_ADVENTURERS_JOURNAL })
            if (!killer->HasItemCount(item, 1, true))
                artifacts.push_back(item);

        if (!artifacts.empty())
            killer->AddItem(Trinity::Containers::SelectRandomContainerElement(artifacts), 1);
    }
};

/*######
## Quest 29506: A Fizzy Fusion
######*/

enum FizzyFusion
{
    QUEST_A_FIZZY_FUSION                = 29506,
    QUEST_A_FIZZY_FUSION_TRACKER        = 30562
};

class player_darkmoon_fizzy_fusion : public PlayerScript
{
public:
    player_darkmoon_fizzy_fusion() : PlayerScript("player_darkmoon_fizzy_fusion") { }

    void OnQuestStatusChange(Player* player, uint32 questId) override
    {
        if (questId != QUEST_A_FIZZY_FUSION || !player->GetQuestRewardStatus(QUEST_A_FIZZY_FUSION))
            return;

        // The achievement asks for the hidden quest. The reward spell 114513 completes it, but that does not update the achievement before the next login
        if (!player->GetQuestRewardStatus(QUEST_A_FIZZY_FUSION_TRACKER))
            player->SetRewardedQuest(QUEST_A_FIZZY_FUSION_TRACKER);

        player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_COMPLETE_QUEST, QUEST_A_FIZZY_FUSION_TRACKER);
    }
};
}

void AddSC_event_darkmoon_faire()
{
    using namespace DarkmoonFaire;
    RegisterCreatureAI(npc_darkmoon_maxima_blastenheimer);
    RegisterSpellScript(spell_darkmoon_cannon_token);
    RegisterSpellScript(spell_darkmoon_cannon_loaded);
    RegisterSpellScript(spell_darkmoon_cannonball);
    RegisterSpellScript(spell_darkmoon_landing_results);
    RegisterCreatureAI(npc_darkmoon_rinling);
    RegisterSpellScript(spell_darkmoon_shooting_gallery_shoot);
    RegisterCreatureAI(npc_darkmoon_finlay_coolshot);
    RegisterSpellScript(spell_darkmoon_summon_tonk);
    RegisterSpellScript(spell_darkmoon_tonked);
    RegisterCreatureAI(npc_darkmoon_tonk_target);
    new player_darkmoon_battleground_artifacts();
    new player_darkmoon_fizzy_fusion();
}
