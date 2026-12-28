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
#include "blackwing_lair.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"

namespace BlackwingLair::BroodlordLashlayer
{
enum Say
{
    SAY_AGGRO               = 0,
    SAY_LEASH               = 1
};

enum Spells
{
    SPELL_CLEAVE            = 26350,
    SPELL_BLASTWAVE         = 23331,
    SPELL_MORTALSTRIKE      = 24573,
    SPELL_KNOCKBACK         = 18670,

    // Suppression Device
    SPELL_SUPPRESSION_AURA  = 22247
};

enum Events
{
    EVENT_CLEAVE            = 1,
    EVENT_BLASTWAVE         = 2,
    EVENT_MORTALSTRIKE      = 3,
    EVENT_KNOCKBACK         = 4,
    EVENT_CHECK             = 5,

    // Suppression Device
    EVENT_SUPPRESSION       = 1,
    EVENT_SWITCH_ON         = 2
};

class boss_broodlord : public CreatureScript
{
public:
    boss_broodlord() : CreatureScript("boss_broodlord") { }

    struct boss_broodlordAI : public BossAI
    {
        boss_broodlordAI(Creature* creature) : BossAI(creature, DATA_BROODLORD_LASHLAYER) { }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            Talk(SAY_AGGRO);

            events.ScheduleEvent(EVENT_CLEAVE, 8000);
            events.ScheduleEvent(EVENT_BLASTWAVE, 12000);
            events.ScheduleEvent(EVENT_MORTALSTRIKE, 20000);
            events.ScheduleEvent(EVENT_KNOCKBACK, 30000);
            events.ScheduleEvent(EVENT_CHECK, 1000);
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
                    case EVENT_CLEAVE:
                        DoCastVictim(SPELL_CLEAVE);
                        events.ScheduleEvent(EVENT_CLEAVE, 7000);
                        break;
                    case EVENT_BLASTWAVE:
                        DoCastVictim(SPELL_BLASTWAVE);
                        events.ScheduleEvent(EVENT_BLASTWAVE, urand(8000, 16000));
                        break;
                    case EVENT_MORTALSTRIKE:
                        DoCastVictim(SPELL_MORTALSTRIKE);
                        events.ScheduleEvent(EVENT_MORTALSTRIKE, urand(25000, 35000));
                        break;
                    case EVENT_KNOCKBACK:
                        DoCastVictim(SPELL_KNOCKBACK);
                        if (GetThreat(me->GetVictim()))
                            ModifyThreatByPercent(me->GetVictim(), -50);
                        events.ScheduleEvent(EVENT_KNOCKBACK, urand(15000, 30000));
                        break;
                    case EVENT_CHECK:
                        if (me->GetDistance(me->GetHomePosition()) > 150.0f)
                        {
                            Talk(SAY_LEASH);
                            EnterEvadeMode(EVADE_REASON_BOUNDARY);
                        }
                        events.ScheduleEvent(EVENT_CHECK, 1000);
                        break;
                }
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackwingLairAI<boss_broodlordAI>(creature);
    }
};

// 179784 - Suppression Device
class go_suppression_device : public GameObjectScript
{
public:
    go_suppression_device() : GameObjectScript("go_suppression_device") { }

    struct go_suppression_deviceAI : public GameObjectAI
    {
        go_suppression_deviceAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

        void Reset() override
        {
            events.ScheduleEvent(EVENT_SUPPRESSION, 1ms, 2s);
        }

        void SwitchOff()
        {
            events.Reset();
            me->SetGoState(GO_STATE_ACTIVE);
            me->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
        }

        // Disarm Trap switches it off for a while, the device itself stays
        bool GossipHello(Player* /*player*/) override
        {
            return true;
        }

        void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
        {
            if (!spellInfo->HasEffect(SPELL_EFFECT_OPEN_LOCK) || me->GetGoState() != GO_STATE_READY)
                return;

            SwitchOff();
            events.ScheduleEvent(EVENT_SWITCH_ON, 30s, 2min);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SWITCH_ON:
                        me->SetGoState(GO_STATE_READY);
                        me->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                        [[fallthrough]];
                    case EVENT_SUPPRESSION:
                        if (instance->GetBossState(DATA_BROODLORD_LASHLAYER) == DONE)
                        {
                            SwitchOff();
                            return;
                        }
                        me->CastSpell(nullptr, SPELL_SUPPRESSION_AURA, true);
                        events.ScheduleEvent(EVENT_SUPPRESSION, 2500ms);
                        break;
                    default:
                        break;
                }
            }
        }

    private:
        InstanceScript* instance;
        EventMap events;
    };

    GameObjectAI* GetAI(GameObject* go) const override
    {
        return GetBlackwingLairAI<go_suppression_deviceAI>(go);
    }
};
}

void AddSC_boss_broodlord()
{
    using namespace BlackwingLair;
    using namespace BlackwingLair::BroodlordLashlayer;
    new boss_broodlord();
    new go_suppression_device();
}
