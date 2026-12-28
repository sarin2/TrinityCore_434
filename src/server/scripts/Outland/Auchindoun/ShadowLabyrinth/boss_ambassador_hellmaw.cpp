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
SDName: Boss_Ambassador_Hellmaw
SD%Complete: 80
SDComment: Enrage spell missing/not known
SDCategory: Auchindoun, Shadow Labyrinth
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ScriptedCreature.h"
#include "shadow_labyrinth.h"

namespace ShadowLabyrinth::AmbassadorHellmaw
{
enum Yells
{
    SAY_INTRO       = 0,
    SAY_AGGRO       = 1,
    SAY_HELP        = 2,
    SAY_SLAY        = 3,
    SAY_DEATH       = 4
};

enum Spells
{
    SPELL_BANISH            = 30231,
    SPELL_CORROSIVE_ACID    = 33551,
    SPELL_FEAR              = 33547,
    SPELL_ENRAGE            = 34970
};

enum Events
{
    EVENT_CORROSIVE_ACID = 1,
    EVENT_FEAR,
    EVENT_BERSERK
};

enum Paths
{
    PATH_ROOM               = 415400, // once around his room after the release
    PATH_HALLWAY            = 415401  // up and down the western passage to the entrance hall
};

struct boss_ambassador_hellmaw : public BossAI
{
    boss_ambassador_hellmaw(Creature* creature) : BossAI(creature, DATA_AMBASSADOR_HELLMAW) { }

    void JustAppeared() override
    {
        BossAI::JustAppeared();

        if (instance->GetData(DATA_HELLMAW_RELEASED))
        {
            RemoveBanish();
            me->GetMotionMaster()->MovePath(PATH_HALLWAY, true);
        }
        else
        {
            // The immunity to banish follows with the release, it would keep away his own one as well
            me->SetImmuneToAll(true);
            DoCastSelf(SPELL_BANISH, true);
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_AMBASSADOR_HELLMAW_INTRO || !me->IsAlive())
            return;

        RemoveBanish();
        Talk(SAY_INTRO);
        me->GetMotionMaster()->MovePath(PATH_ROOM, false);
    }

    void WaypointPathEnded(uint32 /*nodeId*/, uint32 pathId) override
    {
        if (pathId == PATH_ROOM)
            me->GetMotionMaster()->MovePath(PATH_HALLWAY, true);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);

        events.ScheduleEvent(EVENT_CORROSIVE_ACID, urand(5000, 10000));
        events.ScheduleEvent(EVENT_FEAR, urand(15000, 25000));
        if (IsHeroic())
            events.ScheduleEvent(EVENT_BERSERK, 180000);
    }

    void KilledUnit(Unit* who) override
    {
        if (who->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CORROSIVE_ACID:
                DoCastVictim(SPELL_CORROSIVE_ACID);
                events.ScheduleEvent(EVENT_CORROSIVE_ACID, urand(15000, 25000));
                break;
            case EVENT_FEAR:
                DoCastAOE(SPELL_FEAR);
                events.ScheduleEvent(EVENT_FEAR, urand(25000, 30000));
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_ENRAGE, true);
                break;
            default:
                break;
        }
    }

private:
    void RemoveBanish()
    {
        me->RemoveAurasDueToSpell(SPELL_BANISH);
        me->SetImmuneToAll(false);
        me->ApplySpellImmune(0, IMMUNITY_MECHANIC, MECHANIC_BANISH, true);
    }
};
}

void AddSC_boss_ambassador_hellmaw()
{
    using namespace ShadowLabyrinth;
    using namespace ShadowLabyrinth::AmbassadorHellmaw;
    RegisterCreatureAIWithFactory(boss_ambassador_hellmaw, GetShadowLabyrinthAI);
}
