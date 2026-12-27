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
#include "PathGenerator.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"

namespace Doomwalker
{
enum Texts
{
    SAY_AGGRO       = 0,
    SAY_EARTHQUAKE  = 1,
    SAY_OVERRUN     = 2,
    SAY_SLAY        = 3,
    SAY_DEATH       = 4
};

enum Spells
{
    SPELL_EARTHQUAKE        = 32686,
    SPELL_SUNDER_ARMOR      = 33661,
    SPELL_CHAIN_LIGHTNING   = 33665,
    SPELL_OVERRUN           = 32636,
    SPELL_ENRAGE            = 33653,
    SPELL_MARK_DEATH        = 37128,
    SPELL_AURA_DEATH        = 37131
};

enum Events
{
    EVENT_ENRAGE    = 1,
    EVENT_ARMOR     = 2,
    EVENT_CHAIN     = 3,
    EVENT_QUAKE     = 4,
    EVENT_OVERRUN   = 5
};

enum Points
{
    POINT_VICTIM    = 1
};

class boss_doomwalker : public CreatureScript
{
    public:
        boss_doomwalker() : CreatureScript("boss_doomwalker") { }

        struct boss_doomwalkerAI : public ScriptedAI
        {
            boss_doomwalkerAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override
            {
                _events.Reset();
                _events.ScheduleEvent(EVENT_ENRAGE, 0);
                _events.ScheduleEvent(EVENT_ARMOR, urand(5000, 13000));
                _events.ScheduleEvent(EVENT_CHAIN, urand(10000, 30000));
                _events.ScheduleEvent(EVENT_QUAKE, urand(30000, 35000));
                _events.ScheduleEvent(EVENT_OVERRUN, urand(24000, 30000));
            }

            void KilledUnit(Unit* victim) override
            {
                victim->CastSpell(victim, SPELL_MARK_DEATH);

                if (urand(0, 4))
                    return;

                Talk(SAY_SLAY);
            }

            void JustDied(Unit* /*killer*/) override
            {
                Talk(SAY_DEATH);
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                Talk(SAY_AGGRO);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                // On single spots he finds no way to the point in front of his victim, but to the victim itself: leave the spot instead of giving up
                if (why == EVADE_REASON_NO_PATH)
                {
                    if (Unit* victim = me->GetVictim())
                    {
                        PathGenerator path(me);
                        if (path.CalculatePath(victim->GetPosition()) && path.GetPathType() == PATHFIND_NORMAL)
                        {
                            me->GetMotionMaster()->MovePoint(POINT_VICTIM, victim->GetPosition());
                            return;
                        }
                    }
                }

                ScriptedAI::EnterEvadeMode(why);
            }

            void MovementInform(uint32 type, uint32 id) override
            {
                if (type == POINT_MOTION_TYPE && id == POINT_VICTIM)
                    if (Unit* victim = me->GetVictim())
                        me->GetMotionMaster()->MoveChase(victim);
            }

            void MoveInLineOfSight(Unit* who) override

            {
                if (who && who->GetTypeId() == TYPEID_PLAYER && me->IsValidAttackTarget(who))
                    if (who->HasAura(SPELL_MARK_DEATH))
                        who->CastSpell(who, SPELL_AURA_DEATH, 1);

                // Attack whoever comes near, the override must not hide the default behaviour
                ScriptedAI::MoveInLineOfSight(who);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                _events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = _events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_ENRAGE:
                            if (!HealthAbovePct(20))
                                DoCast(me, SPELL_ENRAGE);
                            else
                                _events.ScheduleEvent(EVENT_ENRAGE, 1000);
                            break;
                        case EVENT_OVERRUN:
                            Talk(SAY_OVERRUN);
                            DoCastVictim(SPELL_OVERRUN);
                            _events.ScheduleEvent(EVENT_OVERRUN, urand(42000, 47000));
                            break;
                        case EVENT_QUAKE:
                            Talk(SAY_EARTHQUAKE);
                            DoCast(me, SPELL_EARTHQUAKE);
                            _events.ScheduleEvent(EVENT_QUAKE, urand(60000, 70000));
                            break;
                        case EVENT_CHAIN:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1, 0.0f, true))
                                DoCast(target, SPELL_CHAIN_LIGHTNING);
                            _events.ScheduleEvent(EVENT_CHAIN, urand(7000, 27000));
                            break;
                        case EVENT_ARMOR:
                            // out of reach while he runs to a new victim
                            if (DoCastVictim(SPELL_SUNDER_ARMOR) == SPELL_CAST_OK)
                                _events.ScheduleEvent(EVENT_ARMOR, urand(10000, 25000));
                            else
                                _events.ScheduleEvent(EVENT_ARMOR, 1000);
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
                EventMap _events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new boss_doomwalkerAI(creature);
        }
};

// 32637 - Overrun
class spell_doomwalker_overrun : public SpellScript
{
    // The chase ends in front of the target, he would evade when there is no path to that point
    static bool CanReach(Creature* caster, Unit* target)
    {
        Position destination = target->GetPosition();
        target->MovePositionToFirstCollision(destination, caster->GetCombatReach() + target->GetCombatReach(), target->GetRelativeAngle(caster));
        PathGenerator path(caster);
        return path.CalculatePath(destination) && !(path.GetPathType() & PATHFIND_NOPATH);
    }

    // forgets everybody and turns against a random player
    void HandleThreat(SpellEffIndex /*effIndex*/)
    {
        Creature* caster = GetHitCreature();
        if (!caster || !caster->IsAIEnabled())
            return;

        caster->GetThreatManager().ResetAllThreat();
        if (Unit* target = caster->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, [caster](Unit* unit)
        {
            return unit->IsPlayer() && unit != caster->GetVictim() && CanReach(caster, unit);
        }))
        {
            caster->GetThreatManager().AddThreat(target, 1.0f);
            caster->AI()->AttackStart(target);
        }
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_doomwalker_overrun::HandleThreat, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_boss_doomwalker()
{
    using namespace Doomwalker;
    new boss_doomwalker();
    RegisterSpellScript(spell_doomwalker_overrun);
}
