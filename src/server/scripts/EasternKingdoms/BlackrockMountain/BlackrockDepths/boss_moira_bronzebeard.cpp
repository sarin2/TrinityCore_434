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
#include "ScriptedCreature.h"

namespace BlackrockDepths::MoiraBronzebeard
{
enum Spells
{
    SPELL_HEAL                                             = 15586,
    SPELL_RENEW                                            = 8362,
    SPELL_MINDBLAST                                        = 15587
};

enum Events
{
    EVENT_MINDBLAST                                        = 1,
    EVENT_RENEW                                            = 2,
    EVENT_HEAL                                             = 3
};

class boss_moira_bronzebeard : public CreatureScript
{
    public:
        boss_moira_bronzebeard() : CreatureScript("boss_moira_bronzebeard") { }

        struct boss_moira_bronzebeardAI : public ScriptedAI
        {
            boss_moira_bronzebeardAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override
            {
                _events.Reset();
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                // These times are probably wrong
                _events.ScheduleEvent(EVENT_HEAL, 12000);
                _events.ScheduleEvent(EVENT_MINDBLAST, 2000);
                _events.ScheduleEvent(EVENT_RENEW, 8000);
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
                        case EVENT_MINDBLAST:
                            DoCastVictim(SPELL_MINDBLAST);
                            _events.ScheduleEvent(EVENT_MINDBLAST, 14000);
                            break;
                        case EVENT_RENEW:
                            if (Unit* target = DoSelectLowestHpFriendly(40.0f, 1))
                                DoCast(target, SPELL_RENEW);
                            _events.ScheduleEvent(EVENT_RENEW, 18000);
                            break;
                        case EVENT_HEAL:
                            if (Unit* target = DoSelectLowestHpFriendly(40.0f, 1))
                                DoCast(target, SPELL_HEAL);
                            _events.ScheduleEvent(EVENT_HEAL, 12000);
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
            return new boss_moira_bronzebeardAI(creature);
        }
};
}

void AddSC_boss_moira_bronzebeard()
{
    using namespace BlackrockDepths;
    using namespace BlackrockDepths::MoiraBronzebeard;
    new boss_moira_bronzebeard();
}
