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
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "naxxramas_plague_heroic.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellHistory.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "WorldPacket.h"

namespace Naxxramas::Heroic::Loatheb
{
enum Spells
{
    SPELL_CORRUPTED_MIND            = 130210,
    SPELL_CORRUPTED_MIND_LOCK       = 130212,
    SPELL_INEVITABLE_DOOM           = 130214,
    SPELL_POISON_AURA               = 130216,
    SPELL_SUMMON_SPORE              = 130218,
    SPELL_FUNGAL_BLOOM              = 130220,
    SPELL_REMOVE_CURSE              = 30281,
    SPELL_BERSERK                   = 26662
};

// Spells of the players
enum HealingSpells
{
    SPELL_DISPEL_MAGIC              = 527,
    SPELL_MASS_DISPEL               = 32375,
    SPELL_PENANCE                   = 47540,
    SPELL_PRAYER_OF_MENDING         = 33076,
    SPELL_LIGHTWELL                 = 724,
    SPELL_HOLY_WORD_CHASTISE        = 88625,
    SPELL_HOLY_WORD_SERENITY        = 88684,
    SPELL_HOLY_WORD_SANCTUARY       = 88685,
    SPELL_GUARDIAN_SPIRIT           = 47788,
    SPELL_ATONEMENT_R1              = 14523,
    SPELL_ATONEMENT_R2              = 81749,
    SPELL_HOLY_SHOCK                = 20473,
    SPELL_EARTH_SHIELD              = 974,
    SPELL_HEALING_STREAM_TOTEM      = 5394,
    SPELL_HEALING_RAIN              = 73920,
    SPELL_UNLEASH_ELEMENTS          = 73680,
    SPELL_RECUPERATE                = 73651
};

enum Events
{
    EVENT_REMOVE_CURSE              = 1,
    EVENT_CORRUPTED_MIND,
    EVENT_POISON_AURA,
    EVENT_SPORE,
    EVENT_INEVITABLE_DOOM,
    EVENT_CHECK_REACH,
    EVENT_BERSERK
};

constexpr uint32 MapNaxxramas = 533;

// All spores of a fight appear at the same place, away from the raid
Position const SporePositions[] =
{
    { 2951.0f, -4016.0f, 274.0f },
    { 2870.0f, -3978.0f, 274.0f }
};

struct boss_loatheb_heroic : public BossAI
{
    boss_loatheb_heroic(Creature* creature) : BossAI(creature, BOSS_LOATHEB), _dooms(0), _sporePosition(0) { }

    void Reset() override
    {
        _Reset();
        RemovePlayerAuras();
        _dooms = 0;
        _reachCheck.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        _sporePosition = urand(0, std::size(SporePositions) - 1);
        events.ScheduleEvent(EVENT_REMOVE_CURSE, 3s);
        events.ScheduleEvent(EVENT_CORRUPTED_MIND, 5s);
        events.ScheduleEvent(EVENT_POISON_AURA, 6s);
        events.ScheduleEvent(EVENT_SPORE, randtime(11s, 13s));
        events.ScheduleEvent(EVENT_INEVITABLE_DOOM, 121s);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        RemovePlayerAuras();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_REMOVE_CURSE:
                    DoCastSelf(SPELL_REMOVE_CURSE, true);
                    events.Repeat(30500ms);
                    break;
                case EVENT_CORRUPTED_MIND:
                    CorruptMinds();
                    events.Repeat(10s);
                    break;
                case EVENT_POISON_AURA:
                    DoCastAOE(SPELL_POISON_AURA, true);
                    events.Repeat(14500ms);
                    break;
                case EVENT_SPORE:
                    me->CastSpell(SporePositions[_sporePosition], SPELL_SUMMON_SPORE, true);
                    events.Repeat(Is25ManRaid() ? 18s : 36s);
                    break;
                case EVENT_INEVITABLE_DOOM:
                    DoCastAOE(SPELL_INEVITABLE_DOOM, true);
                    events.Repeat(GetNextDoomTime(++_dooms));
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    // After five minutes the Dooms follow each other much faster
    static Milliseconds GetNextDoomTime(uint32 dooms)
    {
        bool odd = (dooms % 2) != 0;
        if (dooms < 7)
            return odd ? 29000ms : 32500ms;

        if (dooms == 7)
            return 10000ms;

        return odd ? 11500ms : 19500ms;
    }

    void CorruptMinds()
    {
        uint32 mind = sSpellMgr->GetSpellIdForDifficulty(SPELL_CORRUPTED_MIND, me);
        uint32 lock = sSpellMgr->GetSpellIdForDifficulty(SPELL_CORRUPTED_MIND_LOCK, me);
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && CanAIAttack(player) && !player->HasAura(mind) && !player->HasAura(lock))
                    DoCast(player, SPELL_CORRUPTED_MIND, true);
    }

    void RemovePlayerAuras()
    {
        for (uint32 spellId : { SPELL_CORRUPTED_MIND, SPELL_CORRUPTED_MIND_LOCK, SPELL_FUNGAL_BLOOM })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(spellId, me));
    }

    ReachCheck _reachCheck;
    uint32 _dooms;
    uint32 _sporePosition;
};

// Walks slowly to a player, never attacks
struct npc_loatheb_spore_heroic : public ScriptedAI
{
    npc_loatheb_spore_heroic(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(true);
        _events.ScheduleEvent(EVENT_SELECT_PLAYER, 1s);
    }

    void AttackStart(Unit* /*who*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        DoCastSelf(SPELL_FUNGAL_BLOOM, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_SELECT_PLAYER)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _player);
            if (!player || !player->IsAlive())
                FollowRandomPlayer();
            _events.Repeat(2s);
        }
    }

private:
    enum SporeEvents
    {
        EVENT_SELECT_PLAYER = 1
    };

    void FollowRandomPlayer()
    {
        TempSummon* summon = me->ToTempSummon();
        Unit* summoner = summon ? summon->GetSummoner() : nullptr;
        Creature* loatheb = summoner ? summoner->ToCreature() : nullptr;
        if (!loatheb || !loatheb->IsAIEnabled())
            return;

        if (Unit* target = loatheb->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
        {
            _player = target->GetGUID();
            me->GetMotionMaster()->MoveFollow(target, 1.0f, 0.0f);
        }
    }

    EventMap _events;
    ObjectGuid _player;
};

// Healing, absorb and dispel spells. Self heals that come from attacks and cooldowns that only reduce damage do not count
bool IsHealingSpell(SpellInfo const* spellInfo)
{
    switch (spellInfo->Id)
    {
        case SPELL_DISPEL_MAGIC:
        case SPELL_MASS_DISPEL:
        case SPELL_PENANCE:
        case SPELL_PRAYER_OF_MENDING:
        case SPELL_LIGHTWELL:
        case SPELL_HOLY_WORD_SANCTUARY:
        case SPELL_HOLY_SHOCK:
        case SPELL_EARTH_SHIELD:
        case SPELL_HEALING_STREAM_TOTEM:
        case SPELL_HEALING_RAIN:
        case SPELL_UNLEASH_ELEMENTS:
            return true;
        case SPELL_GUARDIAN_SPIRIT:
        case SPELL_RECUPERATE:
            return false;
        default:
            break;
    }

    if (spellInfo->IsPassive() || !spellInfo->IsPositive())
        return false;

    for (SpellEffectInfo const& effect : spellInfo->Effects)
    {
        switch (effect.Effect)
        {
            case SPELL_EFFECT_HEAL:
            case SPELL_EFFECT_HEAL_PCT:
            case SPELL_EFFECT_HEAL_MAX_HEALTH:
            case SPELL_EFFECT_DISPEL:
                return true;
            default:
                break;
        }

        switch (effect.ApplyAuraName)
        {
            case SPELL_AURA_PERIODIC_HEAL:
            case SPELL_AURA_OBS_MOD_HEALTH:
                return true;
            case SPELL_AURA_SCHOOL_ABSORB:
                if (effect.TargetA.GetTarget() != TARGET_UNIT_CASTER)
                    return true;
                break;
            case SPELL_AURA_PERIODIC_TRIGGER_SPELL:
                if (SpellInfo const* triggered = sSpellMgr->GetSpellInfo(effect.TriggerSpell))
                    if (triggered->HasEffect(SPELL_EFFECT_HEAL))
                        return true;
                break;
            default:
                break;
        }
    }

    return false;
}

// The healing of these spells is not calculated at the time of the cast
bool HealsLater(uint32 spellId)
{
    switch (spellId)
    {
        case SPELL_PRAYER_OF_MENDING:
        case SPELL_LIGHTWELL:
        case SPELL_HOLY_WORD_SANCTUARY:
        case SPELL_EARTH_SHIELD:
        case SPELL_HEALING_STREAM_TOTEM:
        case SPELL_HEALING_RAIN:
            return true;
        default:
            return false;
    }
}

// 130210, 130211 - Corrupted Mind
class spell_loatheb_heroic_corrupted_mind : public AuraScript
{
    // The double healing belongs to the one spell of the healers. Heals that other players get from their attacks work at half strength
    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
        Player const* player = GetUnitOwner()->ToPlayer();
        if (player && (!IsHealer(player) || player->HasAura(SPELL_ATONEMENT_R1) || player->HasAura(SPELL_ATONEMENT_R2)))
            amount = -50;
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_loatheb_heroic_corrupted_mind::CalculateAmount, EFFECT_1, SPELL_AURA_MOD_HEALING_DONE_PERCENT);
    }
};

// 130212, 130213 - Corrupted Mind
class spell_loatheb_heroic_corrupted_mind_lock : public AuraScript
{
    void PreventRecalculation(AuraEffect const* /*aurEff*/, int32& /*amount*/, bool& canBeRecalculated)
    {
        canBeRecalculated = false;
    }

    // The first tick comes right after the cast of the healing spell, later ones catch spells that start their own shorter cooldown
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        LockSpells();

        // The spell that caused the lock heals for the double amount until its last tick
        Spell const* channel = GetTarget()->GetCurrentSpell(CURRENT_CHANNELED_SPELL);
        if (aurEff->GetAmount() != 0 || (channel && IsHealingSpell(channel->GetSpellInfo())))
            return;

        AuraEffect* healing = GetEffect(EFFECT_0);
        if (healing && healing->GetAmount() > 0)
            healing->ChangeAmount(-healing->GetAmount());
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
        {
            UnlockSpells();
            return;
        }

        Creature* loatheb = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        if (loatheb && loatheb->IsInCombat() && loatheb->IsAIEnabled() && GetTarget()->IsAlive() && loatheb->AI()->CanAIAttack(GetTarget()))
            loatheb->CastSpell(GetTarget(), SPELL_CORRUPTED_MIND, true);
    }

    void LockSpells()
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        for (auto const& [spellId, playerSpell] : player->GetSpellMap())
        {
            if (playerSpell.state == PLAYERSPELL_REMOVED || playerSpell.disabled)
                continue;

            LockSpell(player, spellId);
            // They replace this spell while the priest is in the right Chakra
            if (spellId == SPELL_HOLY_WORD_CHASTISE)
            {
                LockSpell(player, SPELL_HOLY_WORD_SERENITY);
                LockSpell(player, SPELL_HOLY_WORD_SANCTUARY);
            }
        }
    }

    void LockSpell(Player* player, uint32 spellId)
    {
        SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(spellId);
        if (!spellInfo || spellInfo->IsCooldownStartedOnEvent() || !IsHealingSpell(spellInfo))
            return;

        uint32 duration = uint32(std::max(GetDuration(), 0));
        SpellHistory* history = player->GetSpellHistory();
        if (history->GetRemainingCooldown(spellInfo) + IN_MILLISECONDS / 2 >= duration)
            return;

        history->AddCooldown(spellId, 0, Milliseconds(duration));
        _lockedSpells.insert(spellId);

        WorldPacket data;
        history->BuildCooldownPacket(data, SPELL_COOLDOWN_FLAG_NONE, spellId, duration);
        player->SendDirectMessage(&data);
    }

    // Only the cooldowns of the lock, not a longer one that the spell got in the meantime
    void UnlockSpells()
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        uint32 duration = uint32(std::max(GetDuration(), 0));
        SpellHistory* history = player->GetSpellHistory();
        for (uint32 spellId : _lockedSpells)
            if (history->GetRemainingCooldown(sSpellMgr->AssertSpellInfo(spellId)) <= duration + IN_MILLISECONDS / 2)
                history->ResetCooldown(spellId, true);
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_loatheb_heroic_corrupted_mind_lock::PreventRecalculation, EFFECT_0, SPELL_AURA_MOD_HEALING_DONE_PERCENT);
        OnEffectPeriodic.Register(&spell_loatheb_heroic_corrupted_mind_lock::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove.Register(&spell_loatheb_heroic_corrupted_mind_lock::HandleRemove, EFFECT_0, SPELL_AURA_MOD_HEALING_DONE_PERCENT, AURA_EFFECT_HANDLE_REAL);
    }

    std::set<uint32> _lockedSpells;
};

// 130220, 130221 - Fungal Bloom
class spell_loatheb_heroic_fungal_bloom : public SpellScript
{
    // The nearest players, those without the effect first
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target)
        {
            return !target->IsPlayer();
        });
        targets.sort([caster = GetCaster(), spellId = GetSpellInfo()->Id](WorldObject const* left, WorldObject const* right)
        {
            bool leftHasAura = left->ToUnit()->HasAura(spellId);
            bool rightHasAura = right->ToUnit()->HasAura(spellId);
            if (leftHasAura != rightHasAura)
                return rightHasAura;

            return caster->GetExactDistSq(left) < caster->GetExactDistSq(right);
        });
        if (targets.size() > GetSpellInfo()->MaxAffectedTargets)
            targets.resize(GetSpellInfo()->MaxAffectedTargets);

        _targets = targets;
    }

    void SetTargets(std::list<WorldObject*>& targets)
    {
        targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_loatheb_heroic_fungal_bloom::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_loatheb_heroic_fungal_bloom::SetTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_loatheb_heroic_fungal_bloom::SetTargets, EFFECT_2, TARGET_UNIT_SRC_AREA_ENEMY);
    }

    std::list<WorldObject*> _targets;
};

// Corrupted Mind: the first healing spell that a player starts himself locks all others
class player_loatheb_heroic_corrupted_mind : public PlayerScript
{
public:
    player_loatheb_heroic_corrupted_mind() : PlayerScript("player_loatheb_heroic_corrupted_mind") { }

    void OnSpellCast(Player* player, Spell* spell, bool skipCheck) override
    {
        if (player->GetMapId() != MapNaxxramas || !player->GetMap()->IsHeroic())
            return;

        uint32 mind = sSpellMgr->GetSpellIdForDifficulty(SPELL_CORRUPTED_MIND, player);
        Aura const* aura = player->GetAura(mind);
        if (!aura || spell->IsTriggered() || spell->m_CastItem || !IsHealingSpell(spell->GetSpellInfo()))
            return;

        // Some of the spells have another effect on enemies
        if (Unit const* target = spell->m_targets.GetUnitTarget())
            if (player->IsValidAttackTarget(target))
                return;

        // A spell that fails at the end of its cast time does not count
        if (!skipCheck && spell->CheckCast(false) != SPELL_CAST_OK)
            return;

        CastSpellExtraArgs args(TRIGGERED_FULL_MASK);
        args.SetOriginalCaster(aura->GetCasterGUID());
        args.AddSpellMod(SPELLVALUE_BASE_POINT0, 100);
        args.AddSpellMod(SPELLVALUE_BASE_POINT1, HealsLater(spell->GetSpellInfo()->Id) ? 1 : 0);
        player->CastSpell(player, SPELL_CORRUPTED_MIND_LOCK, args);
        player->RemoveAurasDueToSpell(mind);
    }
};
}

void AddSC_boss_loatheb_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Loatheb;
    RegisterNaxxramasCreatureAI(boss_loatheb_heroic);
    RegisterNaxxramasCreatureAI(npc_loatheb_spore_heroic);
    RegisterSpellScript(spell_loatheb_heroic_corrupted_mind);
    RegisterSpellScript(spell_loatheb_heroic_corrupted_mind_lock);
    RegisterSpellScript(spell_loatheb_heroic_fungal_bloom);
    new player_loatheb_heroic_corrupted_mind();
}
