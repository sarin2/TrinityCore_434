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
SDName: Boss_Magistrate_Barthilas
SD%Complete: 70
SDComment:
SDCategory: Stratholme
EndScriptData */

#include "ScriptMgr.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "stratholme.h"

namespace Stratholme::MagistrateBarthilas
{
enum Spells
{
    SPELL_DRAININGBLOW      = 16793,
    SPELL_CROWDPUMMEL       = 10887,
    SPELL_MIGHTYBLOW        = 14099,
    SPELL_FURIOUS_ANGER     = 16791
};

enum Says
{
    SAY_WARN_BARON          = 0
};

enum Misc
{
    PATH_WARN_BARON         = 104350,
    NODE_SLAUGHTER_SQUARE   = 5
};

// Before the portcullis of Slaughter Square
Position const GuardPos = { 4068.284f, -3535.678f, 122.771f, 2.5f };

float const GuardRadius = 60.0f;
float const AlarmDistance = 45.0f;

enum Models
{
    MODEL_NORMAL            = 10433,
    MODEL_HUMAN             = 3637
};

class boss_magistrate_barthilas : public CreatureScript
{
public:
    boss_magistrate_barthilas() : CreatureScript("boss_magistrate_barthilas") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new boss_magistrate_barthilasAI(creature);
    }

    struct boss_magistrate_barthilasAI : public ScriptedAI
    {
        boss_magistrate_barthilasAI(Creature* creature) : ScriptedAI(creature), _isWarningBaron(false)
        {
            Initialize();
        }

        void Initialize()
        {
            DrainingBlow_Timer = 20000;
            CrowdPummel_Timer = 11800;
            MightyBlow_Timer = 10100;
            FuriousAnger_Timer = 5000;
            AngerCount = 0;
        }

        uint32 DrainingBlow_Timer;
        uint32 CrowdPummel_Timer;
        uint32 MightyBlow_Timer;
        uint32 FuriousAnger_Timer;
        uint32 AngerCount;
        bool _isWarningBaron;

        void Reset() override
        {
            Initialize();

            if (me->IsAlive())
                me->SetDisplayId(MODEL_NORMAL);
            else
                me->SetDisplayId(MODEL_HUMAN);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (_isWarningBaron || me->GetExactDist2d(&GuardPos) < GuardRadius)
            {
                ScriptedAI::MoveInLineOfSight(who);
                return;
            }

            // He does not fight the intruders at the service entrance but warns his lord
            Player* player = who->ToPlayer();
            if (!player || player->IsGameMaster() || !player->IsAlive() || me->IsEngaged() || me->IsInEvadeMode() || !me->IsWithinDistInMap(player, AlarmDistance))
                return;

            _isWarningBaron = true;
            Talk(SAY_WARN_BARON);
            me->SetReactState(REACT_PASSIVE);
            me->setActive(true);
            me->GetMotionMaster()->MovePath(PATH_WARN_BARON, false);
        }

        void WaypointReached(uint32 nodeId, uint32 pathId) override
        {
            if (pathId != PATH_WARN_BARON || nodeId != NODE_SLAUGHTER_SQUARE)
                return;

            _isWarningBaron = false;
            me->SetReactState(REACT_AGGRESSIVE);
            me->setActive(false);
        }

        // Stopped on his way: he goes on after the fight
        void JustReachedHome() override
        {
            if (_isWarningBaron)
                me->SetReactState(REACT_PASSIVE);
        }

        void JustDied(Unit* /*killer*/) override
        {
            me->SetDisplayId(MODEL_HUMAN);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            me->SetReactState(REACT_AGGRESSIVE);
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            if (FuriousAnger_Timer <= diff)
            {
                FuriousAnger_Timer = 4000;
                if (AngerCount > 25)
                    return;

                ++AngerCount;
                DoCast(me, SPELL_FURIOUS_ANGER, false);
            } else FuriousAnger_Timer -= diff;

            //DrainingBlow
            if (DrainingBlow_Timer <= diff)
            {
                DoCastVictim(SPELL_DRAININGBLOW);
                DrainingBlow_Timer = 15000;
            } else DrainingBlow_Timer -= diff;

            //CrowdPummel
            if (CrowdPummel_Timer <= diff)
            {
                DoCastVictim(SPELL_CROWDPUMMEL);
                CrowdPummel_Timer = 15800;
            } else CrowdPummel_Timer -= diff;

            //MightyBlow
            if (MightyBlow_Timer <= diff)
            {
                DoCastVictim(SPELL_MIGHTYBLOW);
                MightyBlow_Timer = 11300;
            } else MightyBlow_Timer -= diff;

            DoMeleeAttackIfReady();
        }
    };
};
}

void AddSC_boss_magistrate_barthilas()
{
    using namespace Stratholme;
    using namespace Stratholme::MagistrateBarthilas;
    new boss_magistrate_barthilas();
}
