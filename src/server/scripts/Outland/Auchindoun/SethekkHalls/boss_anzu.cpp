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

/*
Name: Boss_Anzu
%Complete: 80%
Comment:
Category: Auchindoun, Sethekk Halls
*/

#include "ScriptMgr.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "sethekk_halls.h"

namespace SethekkHalls::Anzu
{
enum Says
{
    SAY_SUMMON_BROOD            = 0,
    SAY_SPELL_BOMB              = 1,
    SAY_AGGRO                   = 2,
    SAY_DEATH                   = 3
};

enum Spells
{
    SPELL_PARALYZING_SCREECH    = 40184,
    SPELL_SPELL_BOMB            = 40303,
    SPELL_CYCLONE_OF_FEATHERS   = 40321,
    SPELL_BANISH_SELF           = 42354,
    SPELL_FLESH_RIP             = 40199
};

enum Events
{
    EVENT_PARALYZING_SCREECH    = 1,
    EVENT_SPELL_BOMB            = 2,
    EVENT_CYCLONE_OF_FEATHERS   = 3,
    EVENT_FLESH_RIP             = 4
};

Position const PosSummonBrood[7] =
{
    { -118.1717f, 284.5299f, 121.2287f, 2.775074f },
    { -98.15528f, 293.4469f, 109.2385f, 0.174533f },
    { -99.70160f, 270.1699f, 98.27389f, 6.178465f },
    { -69.25543f, 303.0768f, 97.84479f, 5.532694f },
    { -87.59662f, 263.5181f, 92.70478f, 1.658063f },
    { -73.54323f, 276.6267f, 94.25807f, 2.802979f },
    { -81.70527f, 280.8776f, 44.58830f, 0.526849f }
};

class boss_anzu : public CreatureScript
{
    public:
        boss_anzu() : CreatureScript("boss_anzu") { }

        struct boss_anzuAI : public BossAI
        {
            boss_anzuAI(Creature* creature) : BossAI(creature, DATA_ANZU)
            {
                Initialize();
            }

            void Initialize()
            {
                _under35Percent = false;
                _under75Percent = false;
            }

            void Reset() override
            {
                _Reset();
                Initialize();
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_AGGRO);
                events.ScheduleEvent(EVENT_PARALYZING_SCREECH, urand(19000, 20000));
                events.ScheduleEvent(EVENT_CYCLONE_OF_FEATHERS, 7000);
                events.ScheduleEvent(EVENT_FLESH_RIP, urand(9000, 11000));
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();
                Talk(SAY_DEATH);
            }

            void SummonedCreatureDies(Creature* summon, Unit* killer) override
            {
                BossAI::SummonedCreatureDies(summon, killer);

                for (ObjectGuid const& guid : summons)
                    if (Creature* brood = ObjectAccessor::GetCreature(*me, guid))
                        if (brood->IsAlive())
                            return;

                // The fight goes on as soon as the whole brood is dead
                if (me->HasAura(SPELL_BANISH_SELF))
                {
                    me->RemoveAurasDueToSpell(SPELL_BANISH_SELF);
                    events.RescheduleEvent(EVENT_CYCLONE_OF_FEATHERS, urand(10000, 15000));
                }
            }

            void DamageTaken(Unit* /*killer*/, uint32 &damage) override
            {
                if (me->HealthBelowPctDamaged(75, damage) && !_under75Percent)
                {
                    _under75Percent = true;
                    CallBrood();
                }

                if (me->HealthBelowPctDamaged(35, damage) && !_under35Percent)
                {
                    _under35Percent = true;
                    CallBrood();
                }
            }

            void CallBrood()
            {
                Talk(SAY_SUMMON_BROOD);
                scheduler.Schedule(Seconds(3), [this](TaskContext task)
                {
                    // Only if a single blow has taken him below both percentages: the second brood waits for the end of the first one
                    if (me->HasAura(SPELL_BANISH_SELF))
                        task.Repeat(Seconds(1));
                    else
                        SummonBrood();
                });
            }

            void SummonBrood()
            {
                // TODO: Add pathing for Brood of Anzu
                for (Position const& position : PosSummonBrood)
                    me->SummonCreature(NPC_BROOD_OF_ANZU, position, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 46000);

                me->InterruptNonMeleeSpells(false);
                DoCastSelf(SPELL_BANISH_SELF, true);

                // While he is banished he can use Screech and Spell Bomb, but not the Cyclone
                events.ScheduleEvent(EVENT_SPELL_BOMB, 12000);
                events.RescheduleEvent(EVENT_CYCLONE_OF_FEATHERS, urand(55000, 60000));
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                scheduler.Update(diff);
                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    // Screech, Cyclone, Spell Bomb and Flesh Rip share one cooldown category: a spell that is not ready yet is tried again
                    SpellCastResult castResult = SPELL_CAST_OK;

                    switch (eventId)
                    {
                        case EVENT_PARALYZING_SCREECH:
                            castResult = DoCastVictim(SPELL_PARALYZING_SCREECH);
                            events.ScheduleEvent(EVENT_PARALYZING_SCREECH, castResult == SPELL_CAST_OK ? urand(33000, 35000) : 1000);
                            break;
                        case EVENT_CYCLONE_OF_FEATHERS:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                                castResult = DoCast(target, SPELL_CYCLONE_OF_FEATHERS);
                            events.ScheduleEvent(EVENT_CYCLONE_OF_FEATHERS, castResult == SPELL_CAST_OK ? urand(27000, 38000) : 1000);
                            break;
                        case EVENT_FLESH_RIP:
                            // The bleed lasts 15 seconds, the interval is an estimate
                            castResult = DoCastVictim(SPELL_FLESH_RIP);
                            events.ScheduleEvent(EVENT_FLESH_RIP, castResult == SPELL_CAST_OK ? urand(15000, 20000) : 1000);
                            break;
                        case EVENT_SPELL_BOMB:
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [](Unit* unit) { return unit->GetPowerType() == POWER_MANA; }))
                            {
                                castResult = DoCast(target, SPELL_SPELL_BOMB);
                                if (castResult == SPELL_CAST_OK)
                                    Talk(SAY_SPELL_BOMB, target);
                                else
                                    events.ScheduleEvent(EVENT_SPELL_BOMB, 1000);
                            }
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
                bool _under35Percent;
                bool _under75Percent;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetSethekkHallsAI<boss_anzuAI>(creature);
        }
};
}

void AddSC_boss_anzu()
{
    using namespace SethekkHalls;
    using namespace SethekkHalls::Anzu;
    new boss_anzu();
}
