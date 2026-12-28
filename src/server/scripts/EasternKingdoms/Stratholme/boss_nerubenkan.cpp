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

/* ScriptData
SDName: Boss_Nerubenkan
SD%Complete: 70
SDComment:
SDCategory: Stratholme
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "ScriptedCreature.h"
#include "stratholme.h"

namespace Stratholme::Nerubenkan
{
enum Spells
{
    SPELL_ENCASINGWEBS          = 4962,
    SPELL_PIERCEARMOR           = 6016,
    SPELL_CRYPT_SCARABS         = 31602,
    SPELL_RAISEUNDEADSCARAB     = 17235
};

enum Events
{
    EVENT_CRYPT_SCARABS         = 1,
    EVENT_ENCASING_WEBS         = 2,
    EVENT_PIERCE_ARMOR          = 3,
    EVENT_RAISE_UNDEAD_SCARAB   = 4
};

class boss_nerubenkan : public CreatureScript
{
public:
    boss_nerubenkan() : CreatureScript("boss_nerubenkan") { }

    struct boss_nerubenkanAI : public ScriptedAI
    {
        boss_nerubenkanAI(Creature* creature) : ScriptedAI(creature), summons(creature)
        {
            instance = me->GetInstanceScript();
        }

        InstanceScript* instance;
        SummonList summons;
        EventMap events;

        void Reset() override
        {
            events.Reset();
            summons.DespawnAll();
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            events.ScheduleEvent(EVENT_CRYPT_SCARABS, 3s);
            events.ScheduleEvent(EVENT_ENCASING_WEBS, 6100ms);
            events.ScheduleEvent(EVENT_PIERCE_ARMOR, 8s);
            events.ScheduleEvent(EVENT_RAISE_UNDEAD_SCARAB, 8500ms);
        }

        void JustSummoned(Creature* summoned) override
        {
            summons.Summon(summoned);
            if (Unit* victim = me->GetVictim())
                summoned->AI()->AttackStart(victim);
        }

        void JustDied(Unit* /*killer*/) override
        {
            instance->SetData(TYPE_NERUB, IN_PROGRESS);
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
                    case EVENT_CRYPT_SCARABS:
                        DoCastVictim(SPELL_CRYPT_SCARABS);
                        events.Repeat(20s);
                        break;
                    case EVENT_ENCASING_WEBS:
                        DoCastVictim(SPELL_ENCASINGWEBS);
                        events.Repeat(10900ms);
                        break;
                    case EVENT_PIERCE_ARMOR:
                        // Comes with the next swing, the cooldown of 45 seconds starts then
                        events.Repeat(DoCastVictim(SPELL_PIERCEARMOR) == SPELL_CAST_OK ? 45s : 2s);
                        break;
                    case EVENT_RAISE_UNDEAD_SCARAB:
                        DoCastSelf(SPELL_RAISEUNDEADSCARAB);
                        events.Repeat(27900ms);
                        break;
                    default:
                        break;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetStratholmeAI<boss_nerubenkanAI>(creature);
    }
};
}

void AddSC_boss_nerubenkan()
{
    using namespace Stratholme;
    using namespace Stratholme::Nerubenkan;
    new boss_nerubenkan();
}
