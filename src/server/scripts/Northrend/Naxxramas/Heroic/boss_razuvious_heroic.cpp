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
#include "GridNotifiers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellMgr.h"
#include "SpellScript.h"

namespace Naxxramas::Heroic::Razuvious
{
enum Spells
{
    // Instructor Razuvious
    SPELL_UNBALANCING_STRIKE    = 130320,
    SPELL_DISRUPTING_SHOUT      = 130322,
    SPELL_HOPELESS              = 130324,
    SPELL_BERSERK               = 26662,

    // Death Knight Understudy
    SPELL_MIND_EXHAUSTION       = 130328,
    SPELL_UNDERSTUDY_TAUNT      = 130332
};

enum Texts
{
    SAY_AGGRO                   = 0,
    EMOTE_SHOUT                 = 1,
    SAY_TAUNTED                 = 2,
    SAY_DEATH                   = 3
};

enum Events
{
    EVENT_ATTACK                = 1,
    EVENT_UNBALANCING_STRIKE,
    EVENT_DISRUPTING_SHOUT,
    EVENT_TAUNTED_TEXT_READY,
    EVENT_CHECK_REACH,
    EVENT_BERSERK
};

enum SummonGroups
{
    SUMMON_GROUP_10_PLAYERS     = 1,
    SUMMON_GROUP_25_PLAYERS     = 2
};

enum Actions
{
    ACTION_CONTROL_STARTS       = 1
};

// The group on the upper floor in front of the room belongs to him
Position const HallGroup        = { 2809.0f, -3163.0f, 298.0f };
constexpr float HallGroupRange  = 25.0f;

// The boundary of the instance only knows the height. Whoever is in another room does not take part
Position const RoomCenter       = { 2782.0f, -3115.0f, 268.0f };
constexpr float RoomRange       = 110.0f;

constexpr Milliseconds SlayTextPause = 5s;

// The variants of the two raid sizes have different ids, auras are only found with the right one
uint32 GetMindExhaustion(Unit const* unit)
{
    return sSpellMgr->GetSpellIdForDifficulty(SPELL_MIND_EXHAUSTION, unit);
}

struct boss_razuvious_heroic : public BossAI
{
    boss_razuvious_heroic(Creature* creature) : BossAI(creature, BOSS_RAZUVIOUS), _tauntedTextReady(true), _shoutTextReady(false), _nextSlayText(0) { }

    void InitializeAI() override
    {
        if (me->isDead() || instance->GetBossState(BOSS_RAZUVIOUS) == DONE)
            return;

        Reset();
        SummonUnderstudies();
    }

    void Reset() override
    {
        SetCombatMovement(false);
        _Reset();
        _tauntedTextReady = true;
        _shoutTextReady = false;
        _nextSlayText = 0;
        _reachCheck.Reset();
    }

    void JustReachedHome() override
    {
        _JustReachedHome();
        SummonUnderstudies();
        me->GetMotionMaster()->Initialize();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (!me->IsEngaged())
            return;

        me->StopMoving();
        Talk(SAY_AGGRO);
        summons.DoZoneInCombat();
        CallHallGroup(who);

        // He lets his pupils begin and stays where he is for a moment
        events.ScheduleEvent(EVENT_ATTACK, 7s);
        events.ScheduleEvent(EVENT_DISRUPTING_SHOUT, 25s);
        events.ScheduleEvent(EVENT_UNBALANCING_STRIKE, 30s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return BossAI::CanAIAttack(target) && target->GetExactDist2d(RoomCenter) < RoomRange;
    }

    void KilledUnit(Unit* victim) override
    {
        if ((victim->GetTypeId() != TYPEID_PLAYER && victim->GetEntry() != NPC_H_UNDERSTUDY) || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_TAUNTED);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (!_tauntedTextReady || !me->IsAlive() || spellInfo->Id != sSpellMgr->GetSpellIdForDifficulty(SPELL_UNDERSTUDY_TAUNT, me))
            return;

        _tauntedTextReady = false;
        events.ScheduleEvent(EVENT_TAUNTED_TEXT_READY, 10s);
        Talk(SAY_TAUNTED, caster);
    }

    void SpellHitTarget(WorldObject* /*target*/, SpellInfo const* spellInfo) override
    {
        if (!_shoutTextReady || spellInfo->Id != sSpellMgr->GetSpellIdForDifficulty(SPELL_DISRUPTING_SHOUT, me))
            return;

        _shoutTextReady = false;
        Talk(EMOTE_SHOUT);
    }

    void JustDied(Unit* /*killer*/) override
    {
        events.Reset();
        Talk(SAY_DEATH);

        // The pupils stay, but they break down at the next blow
        for (ObjectGuid const& guid : summons)
            if (Creature* understudy = ObjectAccessor::GetCreature(*me, guid))
                understudy->RemoveCharmAuras();

        DoCastAOE(SPELL_HOPELESS, true);
        instance->SetBossState(BOSS_RAZUVIOUS, DONE);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ATTACK:
                    SetCombatMovement(true);
                    if (Unit* victim = me->GetVictim())
                        me->GetMotionMaster()->MoveChase(victim);
                    events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_UNBALANCING_STRIKE:
                    if (DoCastVictim(SPELL_UNBALANCING_STRIKE) == SPELL_CAST_OK)
                        events.Repeat(30s);
                    else
                        events.Repeat(500ms);
                    break;
                case EVENT_DISRUPTING_SHOUT:
                    _shoutTextReady = true;
                    DoCastAOE(SPELL_DISRUPTING_SHOUT);
                    events.Repeat(25s);
                    break;
                case EVENT_TAUNTED_TEXT_READY:
                    _tauntedTextReady = true;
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

private:
    void SummonUnderstudies()
    {
        me->SummonCreatureGroup(SUMMON_GROUP_10_PLAYERS);
        if (Is25ManRaid())
            me->SummonCreatureGroup(SUMMON_GROUP_25_PLAYERS);
    }

    void CallHallGroup(Unit* who)
    {
        std::vector<Creature*> creatures;
        me->GetCreatureListWithEntryInGrid(creatures, 0, 100.0f);
        for (Creature* creature : creatures)
            if (creature != me && creature->IsAlive() && !creature->IsEngaged() && creature->IsAIEnabled() && !creature->IsTrigger()
                && std::abs(creature->GetPositionZ() - HallGroup.GetPositionZ()) < 5.0f && creature->GetExactDist2d(HallGroup) < HallGroupRange && creature->IsHostileTo(who))
                creature->EngageWithTarget(who);
    }

    bool _tauntedTextReady;
    bool _shoutTextReady;
    uint32 _nextSlayText;
    ReachCheck _reachCheck;
};

struct npc_understudy_heroic : public ScriptedAI
{
    npc_understudy_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript())
    {
        creature->LoadEquipment(1);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return ScriptedAI::CanAIAttack(target) && target->GetExactDist2d(RoomCenter) < RoomRange;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        CallRazuvious();
    }

    void JustReachedHome() override
    {
        if (_instance->GetBossState(BOSS_RAZUVIOUS) == DONE)
            me->DespawnOrUnsummon();
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_CONTROL_STARTS)
            return;

        // The control clears the threat list, he takes it up again afterwards
        _threat.clear();
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
            _threat.emplace_back(ref->GetVictim()->GetGUID(), ref->GetThreat());
    }

    void OnCharmed(bool isNew) override
    {
        if (me->IsCharmed())
            CallRazuvious();
        else if (isNew && me->IsAlive())
        {
            for (std::pair<ObjectGuid, float> const& entry : _threat)
                if (Unit* target = ObjectAccessor::GetUnit(*me, entry.first))
                    if (target->IsAlive() && me->IsValidAttackTarget(target))
                        me->GetThreatManager().AddThreat(target, entry.second, nullptr, true, true);

            _threat.clear();
            DoCastSelf(SPELL_MIND_EXHAUSTION, true);
        }

        ScriptedAI::OnCharmed(isNew);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void CallRazuvious()
    {
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
        if (Creature* razuvious = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_RAZUVIOUS)))
            if (razuvious->IsAlive() && razuvious->IsAIEnabled())
                razuvious->AI()->DoZoneInCombat();
    }

    InstanceScript* const _instance;
    std::vector<std::pair<ObjectGuid, float>> _threat;
};

// 130322, 130323 - Disrupting Shout
class spell_naxx_heroic_disrupting_shout : public SpellScript
{
    // Burns a part of the mana, the damage grows with the burned mana. Those who have no mana take the smallest damage
    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        int32 const minDamage = GetEffectValue();
        bool const is25Man = GetCaster()->GetMap()->Is25ManRaid();
        float const damagePerMana = is25Man ? 4.5f : 4.0f;
        int32 const maxDamage = is25Man ? 145000 : 130000;

        int32 const burned = std::min<int32>(target->GetPower(POWER_MANA), CalculatePct(int32(target->GetMaxPower(POWER_MANA)), GetSpellInfo()->Effects[EFFECT_1].BasePoints));
        if (burned > 0)
            target->ModifyPower(POWER_MANA, -burned);

        SetEffectValue(std::max(minDamage, std::min(maxDamage, int32(burned * damagePerMana))));
    }

    void Register() override
    {
        OnEffectLaunchTarget.Register(&spell_naxx_heroic_disrupting_shout::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 130326, 130327 - Force Obedience
class spell_naxx_heroic_force_obedience : public SpellScript
{
    bool Load() override
    {
        return GetCaster()->GetTypeId() == TYPEID_PLAYER;
    }

    static bool CanBeControlled(Creature const* understudy)
    {
        return understudy->IsAlive() && !understudy->IsCharmed() && !understudy->IsInEvadeMode() && !understudy->HasAura(GetMindExhaustion(understudy));
    }

    SpellCastResult CheckUnderstudy()
    {
        if (!GetCaster()->GetCharmedGUID().IsEmpty())
            return SPELL_FAILED_ALREADY_HAVE_CHARM;

        std::vector<Creature*> understudies;
        GetCaster()->GetCreatureListWithEntryInGrid(understudies, NPC_H_UNDERSTUDY, GetSpellInfo()->Effects[EFFECT_0].CalcRadius(GetCaster()));
        if (std::none_of(understudies.begin(), understudies.end(), CanBeControlled))
            return SPELL_FAILED_NO_VALID_TARGETS;

        return SPELL_CAST_OK;
    }

    void SelectNearest(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target)
        {
            return !target->ToCreature() || !CanBeControlled(target->ToCreature());
        });

        if (targets.size() < 2)
            return;

        targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster()));
        targets.resize(1);
    }

    void HandleControl()
    {
        if (Creature* understudy = GetHitCreature())
            if (understudy->IsAIEnabled())
                understudy->AI()->DoAction(ACTION_CONTROL_STARTS);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_naxx_heroic_force_obedience::CheckUnderstudy);
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_force_obedience::SelectNearest, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        BeforeHit.Register(&spell_naxx_heroic_force_obedience::HandleControl);
    }
};
}

void AddSC_boss_razuvious_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Razuvious;
    RegisterNaxxramasCreatureAI(boss_razuvious_heroic);
    RegisterNaxxramasCreatureAI(npc_understudy_heroic);
    RegisterSpellScript(spell_naxx_heroic_disrupting_shout);
    RegisterSpellScript(spell_naxx_heroic_force_obedience);
}
