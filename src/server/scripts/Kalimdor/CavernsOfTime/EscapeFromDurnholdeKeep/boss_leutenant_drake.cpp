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
SDName: Boss_Luetenant_Drake
SD%Complete: 100
SDComment: Script for GO (barrels) quest 29598
SDCategory: Caverns of Time, Old Hillsbrad Foothills
EndScriptData */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "old_hillsbrad.h"
#include "ScriptedCreature.h"

namespace EscapeFromDurnholdeKeep::LeutenantDrake
{
/*######
## go_barrel_old_hillsbrad
######*/

class go_barrel_old_hillsbrad : public GameObjectScript
{
public:
    go_barrel_old_hillsbrad() : GameObjectScript("go_barrel_old_hillsbrad") { }

    struct go_barrel_old_hillsbradAI : public GameObjectAI
    {
        go_barrel_old_hillsbradAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

        InstanceScript* instance;

        bool GossipHello(Player* /*player*/) override
        {
            instance->SetGuidData(DATA_BURNED_LODGES, me->GetGUID());
            return false;
        }
    };

    GameObjectAI* GetAI(GameObject* go) const override
    {
        return GetOldHillsbradAI<go_barrel_old_hillsbradAI>(go);
    }
};

/*######
## boss_lieutenant_drake
######*/

enum LieutenantDrake
{
    SAY_ENTER               = 0,
    SAY_AGGRO               = 1,
    SAY_SLAY                = 2,
    SAY_MORTAL              = 3,
    SAY_SHOUT               = 4,
    SAY_DEATH               = 5,

    SPELL_WHIRLWIND         = 31909,
    SPELL_HAMSTRING         = 9080,
    SPELL_MORTAL_STRIKE     = 31911,
    SPELL_FRIGHTENING_SHOUT = 33789,

    PATH_LIEUTENANT_DRAKE   = 415800
};

enum LieutenantDrakeEvents
{
    EVENT_WHIRLWIND         = 1,
    EVENT_FRIGHTENING_SHOUT,
    EVENT_MORTAL_STRIKE,
    EVENT_HAMSTRING,

    EVENT_ATTACKABLE
};

class boss_lieutenant_drake : public CreatureScript
{
public:
    boss_lieutenant_drake() : CreatureScript("boss_lieutenant_drake") { }

    struct boss_lieutenant_drakeAI : public BossAI
    {
        boss_lieutenant_drakeAI(Creature* creature) : BossAI(creature, DATA_LIEUTENANT_DRAKE) { }

        void JustAppeared() override
        {
            BossAI::JustAppeared();

            // He is not a spawn of the grid and has to stay when the players leave the keep
            me->setActive(true);
            Talk(SAY_ENTER);
            me->SetImmuneToPC(true);
            events.ScheduleEvent(EVENT_ATTACKABLE, 3300ms);
            me->GetMotionMaster()->MovePath(PATH_LIEUTENANT_DRAKE, true);
        }

        void JustReachedHome() override { }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            Talk(SAY_AGGRO);

            events.ScheduleEvent(EVENT_HAMSTRING, 10s);
            events.ScheduleEvent(EVENT_WHIRLWIND, 10s, 15s);
            events.ScheduleEvent(EVENT_FRIGHTENING_SHOUT, 18s, 20s);
            events.ScheduleEvent(EVENT_MORTAL_STRIKE, 45s);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void JustDied(Unit* killer) override
        {
            BossAI::JustDied(killer);
            Talk(SAY_DEATH);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!me->IsEngaged())
            {
                events.Update(diff);
                if (events.ExecuteEvent() == EVENT_ATTACKABLE)
                    me->SetImmuneToPC(false);
                return;
            }

            BossAI::UpdateAI(diff);
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_WHIRLWIND:
                    DoCastVictim(SPELL_WHIRLWIND);
                    events.Repeat(20s, 25s);
                    break;
                case EVENT_FRIGHTENING_SHOUT:
                    Talk(SAY_SHOUT);
                    DoCastVictim(SPELL_FRIGHTENING_SHOUT);
                    events.Repeat(25s, 35s);
                    break;
                case EVENT_MORTAL_STRIKE:
                    Talk(SAY_MORTAL);
                    DoCastVictim(SPELL_MORTAL_STRIKE);
                    events.Repeat(20s, 30s);
                    break;
                case EVENT_HAMSTRING:
                    // The interval is an estimate
                    DoCastVictim(SPELL_HAMSTRING);
                    events.Repeat(12s, 18s);
                    break;
                default:
                    break;
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<boss_lieutenant_drakeAI>(creature);
    }
};
}

void AddSC_boss_lieutenant_drake()
{
    using namespace EscapeFromDurnholdeKeep;
    using namespace EscapeFromDurnholdeKeep::LeutenantDrake;
    new go_barrel_old_hillsbrad();
    new boss_lieutenant_drake();
}
