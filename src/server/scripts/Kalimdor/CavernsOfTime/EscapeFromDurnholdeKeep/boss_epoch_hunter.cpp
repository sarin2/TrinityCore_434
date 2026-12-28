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
SDName: Boss_Epoch_Hunter
SD%Complete: 95
SDComment: The places of the three waves are estimates
SDCategory: Caverns of Time, Old Hillsbrad Foothills
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "old_hillsbrad.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"

namespace EscapeFromDurnholdeKeep::EpochHunter
{
/*###################
# boss_epoch_hunter #
####################*/

enum EpochHunter
{
    SAY_ENTER                   = 0,
    SAY_AGGRO                   = 1,
    SAY_SLAY                    = 2,
    SAY_BREATH                  = 3,
    SAY_DEATH                   = 4,
    SAY_TARETHA                 = 5,
    SAY_THRALL                  = 6,

    SPELL_SAND_BREATH           = 31914,
    SPELL_IMPENDING_DEATH       = 31916,
    SPELL_MAGIC_DISRUPTION_AURA = 33834,
    SPELL_WING_BUFFET           = 31475,

    NPC_INFINITE_SLAYER         = 18170,
    NPC_INFINITE_DEFILER        = 18171,
    NPC_INFINITE_SABOTEUR       = 18172,

    POINT_LAND                  = 1
};

enum EpochHunterEvents
{
    EVENT_SAND_BREATH           = 1,
    EVENT_IMPENDING_DEATH,
    EVENT_WING_BUFFET,
    EVENT_MAGIC_DISRUPTION_AURA,

    // Before the fight
    EVENT_SPEAK_ABOUT_TARETHA,
    EVENT_CALL_THRALL,
    EVENT_SPEAK_TO_THRALL,
    EVENT_WAVE,
    EVENT_LAND
};

constexpr uint8 WaveCount = 3;

Position const WavePositions[] =
{
    { 2633.5f, 697.0f, 56.0f, 4.71f },
    { 2639.0f, 699.0f, 56.0f, 4.71f },
    { 2644.5f, 697.0f, 56.0f, 4.71f }
};

Position const LandPosition = { 2639.13f, 698.55f, 55.94f, 4.59f };

class boss_epoch_hunter : public CreatureScript
{
public:
    boss_epoch_hunter() : CreatureScript("boss_epoch_hunter") { }

    struct boss_epoch_hunterAI : public BossAI
    {
        boss_epoch_hunterAI(Creature* creature) : BossAI(creature, DATA_EPOCH_HUNTER), _wave(0) { }

        void JustAppeared() override
        {
            BossAI::JustAppeared();

            // He stays in the air until his helpers have been defeated
            me->SetDisableGravity(true);
            me->SetImmuneToAll(true);
            me->SetReactState(REACT_PASSIVE);
            Talk(SAY_ENTER);
            events.ScheduleEvent(EVENT_SPEAK_ABOUT_TARETHA, 10s, 12s);
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);

            events.ScheduleEvent(EVENT_SAND_BREATH, 8s, 16s);
            events.ScheduleEvent(EVENT_IMPENDING_DEATH, 25s, 30s);
            events.ScheduleEvent(EVENT_WING_BUFFET, 35s);
            events.ScheduleEvent(EVENT_MAGIC_DISRUPTION_AURA, 40s);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER || victim->GetEntry() == NPC_THRALL)
                Talk(SAY_SLAY);
        }

        void JustDied(Unit* killer) override
        {
            BossAI::JustDied(killer);
            Talk(SAY_DEATH);

            if (Creature* thrall = instance->GetCreature(DATA_THRALL))
                thrall->AI()->DoAction(ACTION_FINAL_SCENE);
        }

        void EnterEvadeMode(EvadeReason /*why*/) override
        {
            // Thrall returns to Taretha, she can be asked again
            Creature* thrall = instance->GetCreature(DATA_THRALL);
            if (thrall && thrall->IsAlive())
                thrall->AI()->DoAction(ACTION_RESET_EVENT);
            else
                DoAction(ACTION_RESET_EVENT);
        }

        void DoAction(int32 action) override
        {
            if (action != ACTION_RESET_EVENT || !me->IsAlive())
                return;

            events.Reset();
            _wave = 0;
            summons.DespawnAll();
            me->DespawnOrUnsummon();
        }

        void JustSummoned(Creature* summon) override
        {
            BossAI::JustSummoned(summon);

            if (Creature* thrall = instance->GetCreature(DATA_THRALL))
                summon->AI()->AttackStart(thrall);
        }

        void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
        {
            summons.Despawn(summon);
            CheckWave();
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            if (!summon->IsAlive())
                return;

            BossAI::SummonedCreatureDespawn(summon);
            CheckWave();
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != EFFECT_MOTION_TYPE || id != POINT_LAND)
                return;

            me->SetDisableGravity(false);
            me->SetImmuneToAll(false);
            me->SetReactState(REACT_AGGRESSIVE);
            me->SetHomePosition(LandPosition);
            if (Creature* thrall = instance->GetCreature(DATA_THRALL))
                AttackStart(thrall);
            DoZoneInCombat();
        }

        void UpdateAI(uint32 diff) override
        {
            if (!me->IsEngaged())
            {
                events.Update(diff);
                while (uint32 eventId = events.ExecuteEvent())
                    ExecuteEvent(eventId);
                return;
            }

            BossAI::UpdateAI(diff);
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_SAND_BREATH:
                    DoCastVictim(SPELL_SAND_BREATH);
                    Talk(SAY_BREATH);
                    events.Repeat(10s, 20s);
                    break;
                case EVENT_IMPENDING_DEATH:
                    DoCastVictim(SPELL_IMPENDING_DEATH);
                    events.Repeat(25s, 30s);
                    break;
                case EVENT_WING_BUFFET:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        DoCast(target, SPELL_WING_BUFFET);
                    events.Repeat(25s, 35s);
                    break;
                case EVENT_MAGIC_DISRUPTION_AURA:
                    DoCast(me, SPELL_MAGIC_DISRUPTION_AURA);
                    events.Repeat(15s);
                    break;
                case EVENT_SPEAK_ABOUT_TARETHA:
                    Talk(SAY_TARETHA);
                    events.ScheduleEvent(EVENT_CALL_THRALL, 7s);
                    events.ScheduleEvent(EVENT_SPEAK_TO_THRALL, 15s);
                    break;
                case EVENT_CALL_THRALL:
                    if (Creature* thrall = instance->GetCreature(DATA_THRALL))
                        thrall->AI()->DoAction(ACTION_LEAVE_INN);
                    break;
                case EVENT_SPEAK_TO_THRALL:
                    Talk(SAY_THRALL);
                    events.ScheduleEvent(EVENT_WAVE, 23s, 26s);
                    break;
                case EVENT_WAVE:
                    ++_wave;
                    me->SummonCreature(NPC_INFINITE_SLAYER, WavePositions[0], TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000);
                    me->SummonCreature(NPC_INFINITE_DEFILER, WavePositions[1], TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000);
                    me->SummonCreature(NPC_INFINITE_SABOTEUR, WavePositions[2], TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000);
                    break;
                case EVENT_LAND:
                    Talk(SAY_AGGRO);
                    me->GetMotionMaster()->MoveLand(POINT_LAND, LandPosition, 3.5f);
                    break;
                default:
                    break;
            }
        }

    private:
        // The next wave comes 5 to 10 seconds after the last enemy, he follows after the third one
        void CheckWave()
        {
            if (!_wave || !summons.empty())
                return;

            events.ScheduleEvent(_wave < WaveCount ? EVENT_WAVE : EVENT_LAND, 5s, 10s);
        }

        uint8 _wave;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<boss_epoch_hunterAI>(creature);
    }
};
}

void AddSC_boss_epoch_hunter()
{
    using namespace EscapeFromDurnholdeKeep;
    using namespace EscapeFromDurnholdeKeep::EpochHunter;
    new boss_epoch_hunter();
}
