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
#include "Map.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "the_underbog.h"

namespace TheUnderbog::TheBlackStalker
{
enum Spells
{
    SPELL_LEVITATE              = 31704,
    SPELL_SUSPENSION            = 31719,
    SPELL_LEVITATION_PULSE      = 31701,
    SPELL_MAGNETIC_PULL         = 31705,
    SPELL_CHAIN_LIGHTNING       = 31717,
    SPELL_STATIC_CHARGE         = 31715,
    SPELL_SUMMON_SPORE_STRIDER  = 38755
};

enum BlackStalkerCreatures
{
    NPC_SPORE_STRIDER           = 22299
};

enum BlackStalkerEvents
{
    EVENT_SPORE_STRIDER         = 1,
    EVENT_LEVITATE,
    EVENT_CHAIN_LIGHTNING,
    EVENT_STATIC_CHARGE,

    // These have to happen while the boss channels Levitate
    EVENT_CHECK_HOME,
    EVENT_MAGNETIC_PULL,
    EVENT_SUSPENSION
};

enum BlackStalkerMisc
{
    MAX_SPORE_STRIDERS          = 12
};

class boss_the_black_stalker : public CreatureScript
{
public:
    boss_the_black_stalker() : CreatureScript("boss_the_black_stalker") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetTheUnderbogAI<boss_the_black_stalkerAI>(creature);
    }

    struct boss_the_black_stalkerAI : public ScriptedAI
    {
        boss_the_black_stalkerAI(Creature* creature) : ScriptedAI(creature), _striders(creature) { }

        void Reset() override
        {
            _events.Reset();
            _castEvents.Reset();
            _striders.DespawnAll();
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            _events.ScheduleEvent(EVENT_CHECK_HOME, 5s);
            _castEvents.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 2500ms, 3500ms);
            _castEvents.ScheduleEvent(EVENT_STATIC_CHARGE, 10s);
            _castEvents.ScheduleEvent(EVENT_LEVITATE, 12s);
            if (IsHeroic())
                _castEvents.ScheduleEvent(EVENT_SPORE_STRIDER, 10s, 15s);
        }

        void JustSummoned(Creature* summon) override
        {
            if (summon->GetEntry() != NPC_SPORE_STRIDER)
                return;

            _striders.Summon(summon);
            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                summon->AI()->AttackStart(target);
            else if (me->GetVictim())
                summon->AI()->AttackStart(me->GetVictim());
        }

        void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
        {
            _striders.Despawn(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            _striders.Despawn(summon);
        }

        void JustDied(Unit* /*killer*/) override
        {
            _striders.DespawnAll();
        }

        ObjectGuid GetGUID(int32 /*id*/) const override
        {
            return _levitateTarget;
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CHECK_HOME:
                        if (!me->IsWithinDist3d(&me->GetHomePosition(), 60.0f))
                        {
                            EnterEvadeMode();
                            return;
                        }
                        _events.Repeat(1s);
                        break;
                    case EVENT_MAGNETIC_PULL:
                        if (Unit* target = GetLevitatedTarget())
                        {
                            target->CastSpell(target, SPELL_MAGNETIC_PULL, true);
                            _events.ScheduleEvent(EVENT_SUSPENSION, 1500ms);
                        }
                        break;
                    case EVENT_SUSPENSION:
                        if (Unit* target = GetLevitatedTarget())
                            target->AddAura(SPELL_SUSPENSION, target);
                        break;
                    default:
                        break;
                }
            }

            _castEvents.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = _castEvents.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SPORE_STRIDER:
                        if (_striders.size() < MAX_SPORE_STRIDERS)
                            DoCast(me, SPELL_SUMMON_SPORE_STRIDER);
                        _castEvents.Repeat(10s, 15s);
                        break;
                    case EVENT_LEVITATE:
                        // Only players are pulled into the air afterwards
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1, 0.0f, true))
                        {
                            _levitateTarget = target->GetGUID();
                            DoCast(target, SPELL_LEVITATE);
                            _events.RescheduleEvent(EVENT_MAGNETIC_PULL, 2s);
                        }
                        _castEvents.Repeat(12s, 15s);
                        break;
                    case EVENT_CHAIN_LIGHTNING:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                            DoCast(target, SPELL_CHAIN_LIGHTNING);
                        _castEvents.Repeat(9s, 20s);
                        break;
                    case EVENT_STATIC_CHARGE:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30, true))
                            DoCast(target, SPELL_STATIC_CHARGE);
                        _castEvents.Repeat(10s);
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
        Unit* GetLevitatedTarget()
        {
            for (MapReference const& ref : me->GetMap()->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->HasAura(SPELL_LEVITATE, me->GetGUID()))
                        return player;

            return nullptr;
        }

        EventMap _events;           // go on while the boss is casting
        EventMap _castEvents;       // wait until the boss has finished a cast
        ObjectGuid _levitateTarget;
        SummonList _striders;
    };
};

// 31704 - Levitate
class spell_black_stalker_levitate : public SpellScript
{
    // The spell has no explicit target and would choose any enemy around the boss
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster || !caster->IsAIEnabled())
            return;

        ObjectGuid const targetGuid = caster->AI()->GetGUID();
        auto itr = std::find_if(targets.begin(), targets.end(), [targetGuid](WorldObject const* target) { return target->GetGUID() == targetGuid; });
        if (itr != targets.end())
            targets = { *itr };
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_black_stalker_levitate::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_the_black_stalker()
{
    using namespace TheUnderbog;
    using namespace TheUnderbog::TheBlackStalker;
    new boss_the_black_stalker();
    RegisterSpellScript(spell_black_stalker_levitate);
}
