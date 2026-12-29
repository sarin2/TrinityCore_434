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
#include "GameTime.h"
#include "InstanceScript.h"
#include "Map.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuras.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::FourHorsemen
{
enum Spells
{
    // All
    SPELL_MARK_OF_MOGRAINE          = 130430,
    SPELL_MARK_OF_KORTHAZZ          = 130432,
    SPELL_MARK_OF_BLAUMEUX          = 130434,
    SPELL_MARK_OF_ZELIEK            = 130436,
    SPELL_MARK_DAMAGE               = 28836,
    SPELL_SHIELD_WALL               = 29061,
    SPELL_BERSERK                   = 26662,

    // Highlord Mograine
    SPELL_RIGHTEOUS_FIRE            = 130440,   // triggered by the aura 130438 of his addon

    // Thane Korth'azz
    SPELL_METEOR                    = 130442,

    // Lady Blaumeux
    SPELL_VOID_ZONE                 = 130444,
    SPELL_CONSUMPTION               = 130446,

    // Sir Zeliek
    SPELL_HOLY_WRATH                = 130448,

    // Spirits
    SPELL_SPIRIT_VISUAL             = 130445
};

enum Texts
{
    SAY_AGGRO                       = 0,
    SAY_SPECIAL                     = 2,
    SAY_SLAY                        = 3,
    SAY_DEATH                       = 4
};

enum Events
{
    EVENT_ABILITY                   = 1,
    EVENT_SHIELD_WALL_READY,
    EVENT_CHECK_REACH,
    EVENT_BERSERK,
    EVENT_CONSUMPTION
};

enum Actions
{
    ACTION_REMOVE_SUMMONS           = 1
};

constexpr NAXData64 Horsemen[]      = { DATA_BARON, DATA_THANE, DATA_LADY, DATA_SIR }; // Mograine has the place of Baron Rivendare

constexpr int32 FirstMark           = 20000;
constexpr int32 MarkInterval        = 12900;
constexpr float AbilityRange        = 45.0f;
constexpr Milliseconds SlayTextPause = 5s;
constexpr float BackMarkRange       = 45.0f;    // radius of the marks of Blaumeux and Zeliek
constexpr int32 SpecialSayChance    = 20;

// Damage of the second to the fifth mark, every further one adds the last value
constexpr int32 MarkDamage10[]      = { 0, 8000, 30000, 85000, 150000, 30000 };
constexpr int32 MarkDamage25[]      = { 0, 9000, 33000, 95000, 165000, 33000 };
constexpr uint8 MarksToLoseThreat   = 3;

struct HorsemanAI : public BossAI
{
    HorsemanAI(Creature* creature, uint32 mark, uint32 spirit, Milliseconds firstAbility) : BossAI(creature, BOSS_HORSEMEN),
        _mark(mark), _spirit(spirit), _firstAbility(firstAbility), _markTimer(FirstMark), _shieldWalls(0), _shieldWallReady(true), _nextSlayText(0)
    {
        // Loaded dead although the others are not defeated
        if (!me->IsAlive() && instance->GetBossState(BOSS_HORSEMEN) != DONE)
            me->SetRespawnTime(10);
    }

    void Reset() override
    {
        _Reset();
        _markTimer = FirstMark;
        _shieldWalls = 0;
        _shieldWallReady = true;
        _nextSlayText = 0;
        _reachCheck.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        bool const isPull = instance->GetBossState(BOSS_HORSEMEN) != IN_PROGRESS;
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(BOSS_HORSEMEN) != IN_PROGRESS)
            return;

        events.ScheduleEvent(EVENT_BERSERK, 12min);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        if (_firstAbility > 0ms)
            events.ScheduleEvent(EVENT_ABILITY, _firstAbility);

        if (isPull)
        {
            Talk(SAY_AGGRO);
            PullOthers(who);
        }
    }

    // The four fight, win and lose together
    void EnterEvadeMode(EvadeReason why) override
    {
        if (instance->GetBossState(BOSS_HORSEMEN) != IN_PROGRESS)
        {
            BossAI::EnterEvadeMode(why);
            return;
        }

        // A player who has just been brought back to life may be the only one left for him, but is not on his threat list yet
        if (why == EVADE_REASON_NO_HOSTILES)
        {
            DoZoneInCombat();
            if (me->GetThreatManager().GetCurrentVictim())
                return;
        }

        instance->SetBossState(BOSS_HORSEMEN, FAIL);
        EndEncounter();
        for (uint32 id : Horsemen)
            if (Creature* horseman = GetHorseman(id))
                horseman->DespawnOrUnsummon(0, 15s);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_REMOVE_SUMMONS)
            summons.DespawnAll();
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void KilledUnit(Unit* victim) override
    {
        if (!victim->IsPlayer() || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_SLAY);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!me->IsEngaged() || damage >= me->GetHealth())
            return;

        uint8 const shieldWalls = me->HealthBelowPctDamaged(20, damage) ? 2 : me->HealthBelowPctDamaged(50, damage) ? 1 : 0;
        if (shieldWalls <= _shieldWalls)
            return;

        // The second one is lost if it is due less than 30 seconds after the first
        _shieldWalls = shieldWalls;
        if (!_shieldWallReady)
            return;

        _shieldWallReady = false;
        events.ScheduleEvent(EVENT_SHIELD_WALL_READY, 30s);
        DoCastSelf(SPELL_SHIELD_WALL, true);
    }

    void JustDied(Unit* killer) override
    {
        if (instance->GetBossState(BOSS_HORSEMEN) != IN_PROGRESS && killer)
            PullOthers(killer);

        events.Reset();
        Talk(SAY_DEATH);

        for (uint32 id : Horsemen)
        {
            Creature* horseman = GetHorseman(id);
            if (horseman && horseman->IsAlive())
            {
                // His spirit stays where he fell and keeps marking
                me->SummonCreature(_spirit, *me, TEMPSUMMON_MANUAL_DESPAWN);
                return;
            }
        }

        EndEncounter();
        _JustDied();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim() || !CheckInRoom())
            return;

        // All four mark at the same moment, whatever they are doing
        _markTimer -= int32(diff);
        if (_markTimer <= 0)
        {
            _markTimer += MarkInterval;
            DoCastAOE(_mark, true);
        }

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ABILITY:
                    if (Unit* target = SelectAbilityTarget())
                        UseAbility(target);
                    events.Repeat(11300ms, 16200ms);
                    break;
                case EVENT_SHIELD_WALL_READY:
                    _shieldWallReady = true;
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

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void UseAbility(Unit* /*target*/) { }

    void SaySpecial()
    {
        if (roll_chance_i(SpecialSayChance))
            Talk(SAY_SPECIAL);
    }

private:
    Creature* GetHorseman(uint32 id) const
    {
        return ObjectAccessor::GetCreature(*me, instance->GetGuidData(id));
    }

    void PullOthers(Unit* who)
    {
        for (uint32 id : Horsemen)
        {
            Creature* horseman = GetHorseman(id);
            if (horseman && horseman != me && horseman->IsAlive() && !horseman->IsEngaged())
                horseman->EngageWithTarget(who);
        }
    }

    // The spirits, the void zones and the marks vanish, whoever they belong to
    void EndEncounter()
    {
        for (uint32 id : Horsemen)
            if (Creature* horseman = GetHorseman(id))
                horseman->AI()->DoAction(ACTION_REMOVE_SUMMONS);

        for (uint32 mark : { SPELL_MARK_OF_MOGRAINE, SPELL_MARK_OF_KORTHAZZ, SPELL_MARK_OF_BLAUMEUX, SPELL_MARK_OF_ZELIEK })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(mark, me));
    }

    // The one who holds him is only chosen if nobody else is there
    Unit* SelectAbilityTarget()
    {
        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit)
        {
            return unit->IsPlayer() && unit != me->GetVictim() && me->IsWithinCombatRange(unit, AbilityRange) && me->IsWithinLOSInMap(unit);
        }))
            return target;

        return SelectTarget(SELECT_TARGET_RANDOM, 0, AbilityRange, true);
    }

    uint32 const _mark;
    uint32 const _spirit;
    Milliseconds const _firstAbility;
    int32 _markTimer;
    uint8 _shieldWalls;
    bool _shieldWallReady;
    uint32 _nextSlayText;
    ReachCheck _reachCheck;
};

struct boss_mograine_heroic : public HorsemanAI
{
    boss_mograine_heroic(Creature* creature) : HorsemanAI(creature, SPELL_MARK_OF_MOGRAINE, NPC_H_SPIRIT_MOGRAINE, 0ms) { }

    void SpellHitTarget(WorldObject* /*target*/, SpellInfo const* spell) override
    {
        if (spell->Id == sSpellMgr->GetSpellIdForDifficulty(SPELL_RIGHTEOUS_FIRE, me))
            SaySpecial();
    }
};

struct boss_korthazz_heroic : public HorsemanAI
{
    boss_korthazz_heroic(Creature* creature) : HorsemanAI(creature, SPELL_MARK_OF_KORTHAZZ, NPC_H_SPIRIT_KORTHAZZ, 21s) { }

    void UseAbility(Unit* target) override
    {
        DoCast(target, SPELL_METEOR);
        SaySpecial();
    }
};

// Blaumeux and Zeliek are held without taunts. The threat of the healers in the other corners must not pull them away while somebody stands in their corner
struct BackHorsemanAI : public HorsemanAI
{
    using HorsemanAI::HorsemanAI;

    void Reset() override
    {
        HorsemanAI::Reset();
        _someoneNear = false;
    }

    bool CanAIAttack(Unit const* who) const override
    {
        return (!_someoneNear || me->GetExactDist2d(who) <= BackMarkRange) && HorsemanAI::CanAIAttack(who);
    }

    void UpdateAI(uint32 diff) override
    {
        _someoneNear = me->IsEngaged() && IsSomeoneNear();
        HorsemanAI::UpdateAI(diff);
    }

private:
    // Only counts who can become his victim: nobody who feigns death, has vanished or is not in combat yet after a resurrection
    bool IsSomeoneNear() const
    {
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive() && !player->HasUnitState(UNIT_STATE_DIED) && me->GetExactDist2d(player) <= BackMarkRange
                    && me->GetThreatManager().IsThreatenedBy(player, true) && me->IsValidAttackTarget(player) && HorsemanAI::CanAIAttack(player))
                    return true;

        return false;
    }

    bool _someoneNear = false;
};

struct boss_blaumeux_heroic : public BackHorsemanAI
{
    boss_blaumeux_heroic(Creature* creature) : BackHorsemanAI(creature, SPELL_MARK_OF_BLAUMEUX, NPC_H_SPIRIT_BLAUMEUX, 12s) { }

    void UseAbility(Unit* target) override
    {
        DoCast(target, SPELL_VOID_ZONE, true);
        SaySpecial();
    }
};

struct boss_zeliek_heroic : public BackHorsemanAI
{
    boss_zeliek_heroic(Creature* creature) : BackHorsemanAI(creature, SPELL_MARK_OF_ZELIEK, NPC_H_SPIRIT_ZELIEK, 21s) { }

    void UseAbility(Unit* target) override
    {
        DoCast(target, SPELL_HOLY_WRATH, true);
        SaySpecial();
    }
};

struct npc_horsemen_spirit_heroic : public ScriptedAI
{
    npc_horsemen_spirit_heroic(Creature* creature) : ScriptedAI(creature), _markTimer(FirstMark)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetControlled(true, UNIT_STATE_ROOT);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        DoCastSelf(SPELL_SPIRIT_VISUAL, true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _markTimer -= int32(diff);
        if (_markTimer > 0)
            return;

        _markTimer += MarkInterval;
        DoCastAOE(GetMark(), true);
    }

private:
    uint32 GetMark() const
    {
        switch (me->GetEntry())
        {
            case NPC_H_SPIRIT_KORTHAZZ:
                return SPELL_MARK_OF_KORTHAZZ;
            case NPC_H_SPIRIT_BLAUMEUX:
                return SPELL_MARK_OF_BLAUMEUX;
            case NPC_H_SPIRIT_ZELIEK:
                return SPELL_MARK_OF_ZELIEK;
            default:
                return SPELL_MARK_OF_MOGRAINE;
        }
    }

    int32 _markTimer;
};

struct npc_horsemen_void_zone_heroic : public ScriptedAI
{
    npc_horsemen_void_zone_heroic(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_CONSUMPTION, 1s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_CONSUMPTION)
        {
            DoCastAOE(SPELL_CONSUMPTION, true);
            _events.Repeat(1s);
        }
    }

private:
    EventMap _events;
};

// 130430 to 130437 - Mark of Mograine, Korth'azz, Blaumeux, Zeliek
class spell_naxx_heroic_horsemen_mark : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MARK_DAMAGE });
    }

    // The marks of a horseman and of his spirit share one aura, so the caster of the aura may already be gone
    void HandleMark()
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        Aura const* mark = GetHitAura();
        if (!mark)
            return;

        auto const& table = caster->GetMap()->Is25ManRaid() ? MarkDamage25 : MarkDamage10;
        constexpr uint8 tableStacks = std::size(MarkDamage10) - 1;
        uint8 const stacks = mark->GetStackAmount();
        int32 const damage = table[std::min(stacks, tableStacks) - 1] + std::max(stacks - tableStacks, 0) * table[tableStacks];
        if (damage)
            caster->CastSpell(target, SPELL_MARK_DAMAGE, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellBP0(damage));

        // Whoever holds Blaumeux or Zeliek cannot taunt, so the third mark hands them over to the next player
        bool const clearsThreat = GetSpellInfo()->Id >= SPELL_MARK_OF_BLAUMEUX && stacks >= MarksToLoseThreat;
        caster->GetThreatManager().ModifyThreatByPercent(target, clearsThreat ? -100 : -50);
    }

    void Register() override
    {
        AfterHit.Register(&spell_naxx_heroic_horsemen_mark::HandleMark);
    }
};

// 130442, 130443 - Meteor
class spell_naxx_heroic_meteor : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        _targetCount = targets.size();
    }

    void ShareDamage()
    {
        if (_targetCount)
            SetHitDamage(GetHitDamage() / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_meteor::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnHit.Register(&spell_naxx_heroic_meteor::ShareDamage);
    }

    std::size_t _targetCount = 0;
};
}

void AddSC_boss_four_horsemen_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::FourHorsemen;
    RegisterNaxxramasCreatureAI(boss_mograine_heroic);
    RegisterNaxxramasCreatureAI(boss_korthazz_heroic);
    RegisterNaxxramasCreatureAI(boss_blaumeux_heroic);
    RegisterNaxxramasCreatureAI(boss_zeliek_heroic);
    RegisterNaxxramasCreatureAI(npc_horsemen_spirit_heroic);
    RegisterNaxxramasCreatureAI(npc_horsemen_void_zone_heroic);
    RegisterSpellScript(spell_naxx_heroic_horsemen_mark);
    RegisterSpellScript(spell_naxx_heroic_meteor);
}
