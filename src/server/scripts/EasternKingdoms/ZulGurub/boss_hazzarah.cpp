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
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "zulgurub.h"

namespace ZulGurub::Hazzarah
{
enum Yells
{
    SAY_AGGRO               = 0,
    SAY_SLEEP               = 1,
    SAY_DEATH               = 3
};

enum Spells
{
    // Hazza'rah
    SPELL_WRATH             = 96651,
    SPELL_EARTH_SHOCK       = 96650,
    SPELL_SLEEP             = 96654,
    SPELL_AWAKEN_NIGHTMARES = 96658,

    // Sleeping player
    SPELL_NIGHTMARE         = 96670,

    // Nightmare Illusion
    SPELL_CONSUME_SOUL      = 96758
};

enum Events
{
    EVENT_WRATH             = 1,
    EVENT_EARTH_SHOCK,
    EVENT_SLEEP,

    // Nightmare Illusion
    EVENT_WALK_TO_SLEEPER   = 1,
    EVENT_CHECK_SLEEPER
};

constexpr float CONSUME_SOUL_DISTANCE = 3.0f;
// Estimate: the illusions appear 30 yards away and have to arrive before the 16 seconds of Sleep are over
constexpr float ILLUSION_WALK_SPEED   = 2.5f;

struct boss_hazzarah : public BossAI
{
    boss_hazzarah(Creature* creature) : BossAI(creature, DATA_HAZZARAH), _sleepCount(0) { }

    void Reset() override
    {
        _Reset();
        _sleepCount = 0;
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        // The timers are estimates
        events.ScheduleEvent(EVENT_WRATH, 5s);
        events.ScheduleEvent(EVENT_EARTH_SHOCK, 12s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        summons.DespawnAll();
        _EnterEvadeMode();
        me->GetMotionMaster()->MoveTargetedHome();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // Sleep is used once at 66% and once at 33% health
        if ((_sleepCount == 0 && me->HealthBelowPctDamaged(66, damage)) || (_sleepCount == 1 && me->HealthBelowPctDamaged(33, damage)))
        {
            ++_sleepCount;
            events.ScheduleEvent(EVENT_SLEEP, 1ms);
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_SLEEP)
            return;

        // Every sleeping player gets a nightmare that walks towards him
        if (Player* player = target->ToPlayer())
        {
            _sleeperGUID = player->GetGUID();
            player->CastSpell(player, SPELL_NIGHTMARE, me->GetGUID());
        }
    }

    void JustSummoned(Creature* summon) override
    {
        BossAI::JustSummoned(summon);
        if (summon->GetEntry() == NPC_NIGHTMARE_ILLUSION)
            summon->AI()->SetGUID(_sleeperGUID);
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
                case EVENT_WRATH:
                    DoCastVictim(SPELL_WRATH);
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_EARTH_SHOCK:
                    DoCastVictim(SPELL_EARTH_SHOCK);
                    events.Repeat(15s, 18s);
                    break;
                case EVENT_SLEEP:
                    Talk(SAY_SLEEP);
                    DoCastAOE(SPELL_SLEEP);
                    DoCastSelf(SPELL_AWAKEN_NIGHTMARES);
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
    uint8 _sleepCount;
    ObjectGuid _sleeperGUID;
};

struct npc_hazzarah_nightmare_illusion : public ScriptedAI
{
    npc_hazzarah_nightmare_illusion(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(true);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _sleeperGUID = guid;
        _events.ScheduleEvent(EVENT_WALK_TO_SLEEPER, 1s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        // Killing the illusion wakes the player up
        if (Player* sleeper = ObjectAccessor::GetPlayer(*me, _sleeperGUID))
            sleeper->RemoveAurasDueToSpell(SPELL_SLEEP);

        me->DespawnOrUnsummon(3s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId != EVENT_WALK_TO_SLEEPER && eventId != EVENT_CHECK_SLEEPER)
                continue;

            // A player who has already woken up has no nightmare anymore
            Player* sleeper = ObjectAccessor::GetPlayer(*me, _sleeperGUID);
            if (!sleeper || !sleeper->IsAlive() || !sleeper->HasAura(SPELL_SLEEP))
            {
                me->DespawnOrUnsummon();
                return;
            }

            if (eventId == EVENT_WALK_TO_SLEEPER)
                me->GetMotionMaster()->MovePoint(0, sleeper->GetPosition(), true, ILLUSION_WALK_SPEED);
            else if (me->IsWithinDist(sleeper, CONSUME_SOUL_DISTANCE))
            {
                DoCast(sleeper, SPELL_CONSUME_SOUL);
                me->DespawnOrUnsummon(1s);
                return;
            }

            _events.ScheduleEvent(EVENT_CHECK_SLEEPER, 500ms);
        }
    }

private:
    EventMap _events;
    ObjectGuid _sleeperGUID;
};

// 96654 - Sleep
class spell_hazzarah_sleep : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // One random player stays awake
        if (targets.size() > 1)
            Trinity::Containers::RandomResize(targets, targets.size() - 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hazzarah_sleep::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_hazzarah()
{
    using namespace ZulGurub;
    using namespace ZulGurub::Hazzarah;
    RegisterZulGurubCreatureAI(boss_hazzarah);
    RegisterZulGurubCreatureAI(npc_hazzarah_nightmare_illusion);
    RegisterSpellScript(spell_hazzarah_sleep);
}
