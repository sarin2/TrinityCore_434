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
#include "GameObject.h"
#include "GameTime.h"
#include "InstanceScript.h"
#include "naxxramas_heroic.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::Faerlina
{
enum Spells
{
    // Grand Widow Faerlina
    SPELL_ENRAGE                    = 130020,
    SPELL_POISON_BOLT_VOLLEY        = 130024,
    SPELL_RAIN_OF_FIRE              = 130026,
    SPELL_BERSERK                   = 26662,

    // Naxxramas Worshipper
    SPELL_WIDOWS_EMBRACE            = 130022,   // also on the action bar of a player who controls him
    SPELL_FIREBALL                  = 130028,

    // Naxxramas Follower
    SPELL_SILENCE                   = 130030,
    SPELL_BERSERKER_CHARGE          = 130032
};

enum Texts
{
    SAY_AGGRO                       = 1,        // also at every Enrage
    SAY_SLAY                        = 2,
    SAY_DEATH                       = 3,
    EMOTE_WIDOWS_EMBRACE            = 4,
    EMOTE_ENRAGE                    = 5
};

enum Events
{
    // Grand Widow Faerlina
    EVENT_POISON_BOLT_VOLLEY        = 1,
    EVENT_RAIN_OF_FIRE,
    EVENT_ENRAGE,
    EVENT_BERSERK,

    // Naxxramas Follower
    EVENT_SILENCE,
    EVENT_BERSERKER_CHARGE
};

enum GameObjects
{
    GO_WEB                          = 181235    // closes the entrance during the fight
};

Position const WorshipperPositions[] =
{
    { 3362.66f, -3620.97f, 261.08f, 4.57276f },
    { 3356.71f, -3620.05f, 261.08f, 4.57276f },
    { 3350.26f, -3619.11f, 261.08f, 4.69494f },
    { 3344.3f,  -3618.31f, 261.08f, 4.69494f }
};

// One Follower with 10 players, two with 25 players
Position const FollowerPositions[] =
{
    { 3359.69f, -3620.51f, 261.08f, 4.57276f },
    { 3347.28f, -3618.71f, 261.08f, 4.69494f }
};

constexpr Milliseconds EnrageInterval = 60s;
constexpr Milliseconds EnrageDelayByEarlyEmbrace = 30s;
constexpr Milliseconds SlayTextPause = 5s;

struct boss_faerlina_heroic : public BossAI
{
    boss_faerlina_heroic(Creature* creature) : BossAI(creature, BOSS_FAERLINA), _nextSlayText(0) { }

    void InitializeAI() override
    {
        if (me->isDead() || instance->GetBossState(BOSS_FAERLINA) == DONE)
            return;

        Reset();
        SummonServants();
    }

    void Reset() override
    {
        _Reset();
        _usedWorshippers.clear();
        _nextSlayText = 0;
        SetWebClosed(false);
    }

    void JustReachedHome() override
    {
        _JustReachedHome();
        SummonServants();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        summons.DoZoneInCombat();
        SetWebClosed(true);
        events.ScheduleEvent(EVENT_POISON_BOLT_VOLLEY, 8s);
        events.ScheduleEvent(EVENT_RAIN_OF_FIRE, 16s);
        events.ScheduleEvent(EVENT_ENRAGE, EnrageInterval);
        events.ScheduleEvent(EVENT_BERSERK, 8min);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Her living servants stay and have to be killed
        events.Reset();
        Talk(SAY_DEATH);
        SetWebClosed(false);
        instance->SetBossState(BOSS_FAERLINA, DONE);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != GetVariant(SPELL_WIDOWS_EMBRACE) || !me->IsAlive() || !me->IsEngaged())
            return;

        // The hit of a dying or of a controlled Worshipper, each of them counts once
        Creature* worshipper = caster ? caster->ToCreature() : nullptr;
        if (!worshipper || !_usedWorshippers.insert(worshipper->GetGUID()).second)
            return;

        Talk(EMOTE_WIDOWS_EMBRACE, worshipper);

        uint32 const enrageId = GetVariant(SPELL_ENRAGE);
        if (me->HasAura(enrageId))
        {
            me->RemoveAurasDueToSpell(enrageId);
            events.RescheduleEvent(EVENT_ENRAGE, EnrageInterval);
        }
        else
        {
            // Too early: the next Enrage is only pushed back. An overdue event has no valid remaining time
            Milliseconds remaining = Milliseconds(events.GetTimeUntilEvent(EVENT_ENRAGE));
            if (remaining > EnrageInterval || remaining < EnrageDelayByEarlyEmbrace)
                remaining = EnrageDelayByEarlyEmbrace;

            events.RescheduleEvent(EVENT_ENRAGE, remaining);
        }

        if (worshipper->IsAlive())
            Unit::Kill(me, worshipper);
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
                case EVENT_POISON_BOLT_VOLLEY:
                    // Widow's Embrace silences her nature spells
                    if (me->HasAura(GetVariant(SPELL_WIDOWS_EMBRACE)))
                    {
                        events.Repeat(2s + 500ms);
                        break;
                    }
                    DoCastAOE(SPELL_POISON_BOLT_VOLLEY);
                    events.Repeat(randtime(10s, 12s));
                    break;
                case EVENT_RAIN_OF_FIRE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.0f, true))
                        DoCast(target, SPELL_RAIN_OF_FIRE);
                    events.Repeat(randtime(8s, 12s));
                    break;
                case EVENT_ENRAGE:
                    if (Aura const* embrace = me->GetAura(GetVariant(SPELL_WIDOWS_EMBRACE)))
                    {
                        events.Repeat(Milliseconds(std::max(embrace->GetDuration(), 0) + 100));
                        break;
                    }
                    // It stays until a Worshipper is used
                    DoCastSelf(SPELL_ENRAGE, true);
                    Talk(SAY_AGGRO);
                    Talk(EMOTE_ENRAGE);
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
    uint32 GetVariant(uint32 spellId) const
    {
        return sSpellMgr->GetSpellIdForDifficulty(spellId, me);
    }

    void SummonServants()
    {
        for (Position const& position : WorshipperPositions)
            me->SummonCreature(NPC_H_WORSHIPPER, position, TEMPSUMMON_MANUAL_DESPAWN);

        for (uint8 i = 0; i < (Is25ManRaid() ? 2 : 1); ++i)
            me->SummonCreature(NPC_H_FOLLOWER, FollowerPositions[i], TEMPSUMMON_MANUAL_DESPAWN);
    }

    void SetWebClosed(bool closed)
    {
        if (GameObject* web = me->FindNearestGameObject(GO_WEB, 250.0f))
            web->SetGoState(closed ? GO_STATE_READY : GO_STATE_ACTIVE);
    }

    GuidSet _usedWorshippers;
    uint32 _nextSlayText;
};

struct npc_faerlina_servant_heroic : public ScriptedAI
{
    npc_faerlina_servant_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (Creature* faerlina = GetFaerlina())
            if (faerlina->IsAlive() && !faerlina->IsEngaged())
                faerlina->AI()->DoZoneInCombat();
    }

protected:
    Creature* GetFaerlina() const
    {
        return ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_FAERLINA));
    }

private:
    InstanceScript* const _instance;
};

struct npc_worshipper_heroic : public npc_faerlina_servant_heroic
{
    npc_worshipper_heroic(Creature* creature) : npc_faerlina_servant_heroic(creature) { }

    void JustDied(Unit* /*killer*/) override
    {
        // Reaches her only if he dies near her
        if (Creature* faerlina = GetFaerlina())
            if (faerlina->IsAlive() && faerlina->IsEngaged())
                DoCastAOE(SPELL_WIDOWS_EMBRACE, true);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        // Melee only while he is silenced or cannot reach his victim with the spell
        DoCastVictim(SPELL_FIREBALL);
        DoMeleeAttackIfReady();
    }
};

struct npc_follower_heroic : public npc_faerlina_servant_heroic
{
    npc_follower_heroic(Creature* creature) : npc_faerlina_servant_heroic(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        npc_faerlina_servant_heroic::JustEngagedWith(who);
        _events.ScheduleEvent(EVENT_SILENCE, randtime(5s, 7s));
        _events.ScheduleEvent(EVENT_BERSERKER_CHARGE, randtime(6s, 10s));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CHARGING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SILENCE:
                    DoCastAOE(SPELL_SILENCE);
                    _events.Repeat(randtime(11s, 15s));
                    break;
                case EVENT_BERSERKER_CHARGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit)
                    {
                        return unit->GetTypeId() == TYPEID_PLAYER && !me->IsWithinCombatRange(unit, 8.0f) && me->IsWithinCombatRange(unit, 40.0f) && me->IsWithinLOSInMap(unit);
                    }))
                    {
                        DoCast(target, SPELL_BERSERKER_CHARGE);
                        // The players around the target are silenced on arrival if the Silence is almost ready
                        if (_events.GetTimeUntilEvent(EVENT_SILENCE) < 5 * IN_MILLISECONDS)
                            _events.RescheduleEvent(EVENT_SILENCE, 1s);
                        _events.Repeat(randtime(16s, 21s));
                    }
                    else
                        _events.Repeat(2s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CHARGING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 130024, 130025 - Poison Bolt Volley
class spell_faerlina_heroic_poison_bolt_volley : public SpellScript
{
    // Pets and totems do not take the place of a player
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return target->GetTypeId() != TYPEID_PLAYER; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_faerlina_heroic_poison_bolt_volley::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_faerlina_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Faerlina;
    RegisterNaxxramasCreatureAI(boss_faerlina_heroic);
    RegisterNaxxramasCreatureAI(npc_worshipper_heroic);
    RegisterNaxxramasCreatureAI(npc_follower_heroic);
    RegisterSpellScript(spell_faerlina_heroic_poison_bolt_volley);
}
