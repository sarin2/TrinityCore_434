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
SDName: Boss_Warchief_Kargath_Bladefist
SD%Complete: 90
SDComment:
SDCategory: Hellfire Citadel, Shattered Halls
EndScriptData */

/* ContentData
boss_warchief_kargath_bladefist
EndContentData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "shattered_halls.h"
#include <algorithm>

namespace ShatteredHalls::WarchiefKargathBladefist
{
enum Says
{
    SAY_AGGRO                      = 0,
    SAY_SLAY                       = 1,
    SAY_DEATH                      = 2,

    SAY_CALL_EXECUTIONER_A         = 3,
    SAY_CALL_EXECUTIONER_H         = 4,
    SAY_LEFT_ARENA                 = 5
};

enum Spells
{
     SPELL_BLADE_DANCE             = 30739,
     SPELL_SWEEPING_STRIKES        = 12328,
     H_SPELL_CHARGE                = 25821
};

enum Creatures
{
    NPC_SHATTERED_ASSASSIN         = 17695,
    NPC_HEARTHEN_GUARD             = 17621,
    NPC_SHARPSHOOTER_GUARD         = 17622,
    NPC_REAVER_GUARD               = 17623
};

// The guards arrive in this order
uint32 const Guards[] = { NPC_HEARTHEN_GUARD, NPC_REAVER_GUARD, NPC_SHARPSHOOTER_GUARD };

bool IsInArena(Unit const* unit)
{
    return unit->GetPositionX() >= 205.0f && unit->GetPositionX() < 256.0f;
}

uint32 const MAX_DANCE_TARGETS     = 9;
uint32 const MAX_GUARDS_PER_WAVE   = 4;
uint32 const MAX_LIVING_GUARDS     = 12;

float AssassEntrance[3] = { 275.136f, -84.29f, 2.3f  }; // y -8
float AssassExit[3]     = { 184.233f, -84.29f, 2.3f  }; // y -8
float AddsEntrance[3]   = { 306.036f, -84.29f, 1.93f };

class boss_warchief_kargath_bladefist : public CreatureScript
{
    public:
        boss_warchief_kargath_bladefist() : CreatureScript("boss_warchief_kargath_bladefist") { }

        struct boss_warchief_kargath_bladefistAI : public BossAI
        {
            boss_warchief_kargath_bladefistAI(Creature* creature) : BossAI(creature, DATA_KARGATH)
            {
                Initialize();
                target_num = 0;
            }

            void Initialize()
            {
                summoned = 2;
                guardWave = 0;
                danceTargets = urand(3, 4);
                InBlade = false;
                Wait_Timer = 0;

                Charge_timer = 0;
                Blade_Dance_Timer = urand(30000, 33000);
                Summon_Assistant_Timer = 30000;
                Assassins_Timer = 5000;
                SweepingStrikes_Timer = 10000;
                resetcheck_timer = 5000;
            }

            void DoAction(int32 action) override
            {
                if (action == ACTION_EXECUTIONER_TAUNT)
                {
                    switch (instance->GetData(DATA_TEAM_IN_INSTANCE))
                    {
                        case ALLIANCE:
                            Talk(SAY_CALL_EXECUTIONER_A);
                            break;
                        case HORDE:
                            Talk(SAY_CALL_EXECUTIONER_H);
                            break;
                        default:
                            break;
                    }
                }
            }

            void Reset() override
            {
                removeAdds();
                _Reset();
                me->SetSpeedRate(MOVE_RUN, 2);
                me->SetWalk(false);

                Initialize();
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();
                Talk(SAY_DEATH);
                removeAdds();
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_AGGRO);
            }

            void JustSummoned(Creature* summon) override
            {
                switch (summon->GetEntry())
                {
                    case NPC_HEARTHEN_GUARD:
                    case NPC_SHARPSHOOTER_GUARD:
                    case NPC_REAVER_GUARD:
                        summon->AI()->AttackStart(SelectTarget(SELECT_TARGET_RANDOM, 0));
                        adds.push_back(summon->GetGUID());
                        break;
                    case NPC_SHATTERED_ASSASSIN:
                        assassins.push_back(summon->GetGUID());
                        break;
                }
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() == TYPEID_PLAYER)
                {
                    Talk(SAY_SLAY);
                }
            }

            void MovementInform(uint32 type, uint32 id) override
            {
                if (InBlade)
                {
                    if (type != POINT_MOTION_TYPE)
                        return;

                    if (id != 1)
                        return;

                    if (target_num > 0) // to prevent loops
                    {
                        Wait_Timer = 1;
                        DoCast(me, SPELL_BLADE_DANCE, true);
                        target_num--;
                    }
                }
            }

            void removeAdds()
            {
                for (GuidVector::const_iterator itr = adds.begin(); itr!= adds.end(); ++itr)
                {
                    Creature* creature = ObjectAccessor::GetCreature(*me, *itr);
                    if (creature && creature->IsAlive())
                        creature->DespawnOrUnsummon();
                }
                adds.clear();

                for (GuidVector::const_iterator itr = assassins.begin(); itr!= assassins.end(); ++itr)
                {
                    Creature* creature = ObjectAccessor::GetCreature(*me, *itr);
                    if (creature && creature->IsAlive())
                        creature->DespawnOrUnsummon();
                }
                assassins.clear();
            }
            void SpawnAssassin()
            {
                me->SummonCreature(NPC_SHATTERED_ASSASSIN, AssassEntrance[0], AssassEntrance[1]+8, AssassEntrance[2], 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000);
                me->SummonCreature(NPC_SHATTERED_ASSASSIN, AssassEntrance[0], AssassEntrance[1]-8, AssassEntrance[2], 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000);
                me->SummonCreature(NPC_SHATTERED_ASSASSIN, AssassExit[0], AssassExit[1]+8, AssassExit[2], 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000);
                me->SummonCreature(NPC_SHATTERED_ASSASSIN, AssassExit[0], AssassExit[1]-8, AssassExit[2], 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000);
            }

            void UpdateAI(uint32 diff) override
            {
                //Return since we have no target
                if (!UpdateVictim())
                    return;

                if (Assassins_Timer)
                {
                    if (Assassins_Timer <= diff)
                    {
                        SpawnAssassin();
                        Assassins_Timer = 0;
                    }
                    else
                        Assassins_Timer -= diff;
                }

                if (InBlade)
                {
                    if (Wait_Timer)
                    {
                        if (Wait_Timer <= diff)
                        {
                            if (target_num <= 0)
                            {
                                // stop bladedance
                                InBlade = false;
                                me->SetSpeedRate(MOVE_RUN, 2);
                                me->GetMotionMaster()->MoveChase(me->GetVictim());
                                Blade_Dance_Timer = 30000;
                                Wait_Timer = 0;
                                if (IsHeroic())
                                    Charge_timer = 5000;
                            }
                            else
                            {
                                //move in bladedance
                                float x, y, randx, randy;
                                randx = 0.0f + rand32() % 40;
                                randy = 0.0f + rand32() % 40;
                                x = 210+ randx;
                                y = -60- randy;
                                me->GetMotionMaster()->MovePoint(1, x, y, me->GetPositionZ());
                                Wait_Timer = 0;
                            }
                        }
                        else
                            Wait_Timer -= diff;
                    }
                }
                else
                {
                    if (Blade_Dance_Timer)
                    {
                        if (Blade_Dance_Timer <= diff)
                        {
                            target_num = danceTargets;
                            // Every dance has more targets than the last one
                            danceTargets = std::min(danceTargets + urand(1, 2), MAX_DANCE_TARGETS);
                            Wait_Timer = 1;
                            InBlade = true;
                            Blade_Dance_Timer = 0;
                            me->SetSpeedRate(MOVE_RUN, 4);
                            return;
                        }
                        else
                            Blade_Dance_Timer -= diff;
                    }

                    if (Charge_timer)
                    {
                        if (Charge_timer <= diff)
                        {
                            // A charge out of the arena would reset him
                            if (Unit* target = SelectTarget(SELECT_TARGET_MAXDISTANCE, 0, [](Unit* unit) { return unit->GetTypeId() == TYPEID_PLAYER && IsInArena(unit); }))
                                DoCast(target, H_SPELL_CHARGE);
                            Charge_timer = 0;
                        }
                        else
                            Charge_timer -= diff;
                    }

                    if (SweepingStrikes_Timer <= diff)
                    {
                        // Triggered because the spell requires a warrior stance. The spell has a cooldown of 60 seconds, the first cast is an estimate.
                        DoCast(me, SPELL_SWEEPING_STRIKES, true);
                        SweepingStrikes_Timer = 60000;
                    }
                    else
                        SweepingStrikes_Timer -= diff;

                    DoMeleeAttackIfReady();
                }

                if (Summon_Assistant_Timer <= diff)
                {
                    uint32 living = uint32(std::count_if(adds.begin(), adds.end(), [this](ObjectGuid guid)
                    {
                        Creature* guard = ObjectAccessor::GetCreature(*me, guid);
                        return guard && guard->IsAlive();
                    }));
                    for (uint32 i = 0; i < summoned && living < MAX_LIVING_GUARDS; ++i, ++living)
                        me->SummonCreature(Guards[guardWave], AddsEntrance[0], AddsEntrance[1], AddsEntrance[2], 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 30000);

                    guardWave = (guardWave + 1) % std::size(Guards);
                    if (summoned < MAX_GUARDS_PER_WAVE && urand(0, 9) < 2)
                        ++summoned;
                    Summon_Assistant_Timer = 21000;
                }
                else
                    Summon_Assistant_Timer -= diff;

                if (resetcheck_timer <= diff)
                {
                    if (!IsInArena(me))
                    {
                        Talk(SAY_LEFT_ARENA);
                        EnterEvadeMode();
                        return;
                    }
                    resetcheck_timer = 5000;
                }
                else
                    resetcheck_timer -= diff;
            }

            private:
                GuidVector adds;
                GuidVector assassins;
                uint32 Charge_timer;
                uint32 Blade_Dance_Timer;
                uint32 Summon_Assistant_Timer;
                uint32 resetcheck_timer;
                uint32 Wait_Timer;
                uint32 Assassins_Timer;
                uint32 SweepingStrikes_Timer;
                uint32 summoned;
                uint32 guardWave;
                uint32 danceTargets;
                uint32 target_num;
                bool InBlade;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetShatteredHallsAI<boss_warchief_kargath_bladefistAI>(creature);
        }
};
}

void AddSC_boss_warchief_kargath_bladefist()
{
    using namespace ShatteredHalls;
    using namespace ShatteredHalls::WarchiefKargathBladefist;
    new boss_warchief_kargath_bladefist();
}
