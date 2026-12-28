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
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "steam_vault.h"

namespace SteamVault::MekgineerSteamrigger
{
enum Yells
{
    SAY_MECHANICS               = 0,
    SAY_AGGRO                   = 1,
    SAY_SLAY                    = 2,
    SAY_DEATH                   = 3
};

enum Spells
{
    SPELL_SUPER_SHRINK_RAY      = 31485,
    SPELL_SAW_BLADE             = 31486,
    SPELL_ELECTRIFIED_NET       = 35107,
    SPELL_BERSERK               = 26662,

    SPELL_REPAIR                = 31532
};

enum Events
{
    EVENT_SUPER_SHRINK_RAY      = 1,
    EVENT_SAW_BLADE,
    EVENT_ELECTRIFIED_NET,
    EVENT_BERSERK
};

class boss_mekgineer_steamrigger : public CreatureScript
{
public:
    boss_mekgineer_steamrigger() : CreatureScript("boss_mekgineer_steamrigger") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSteamVaultAI<boss_mekgineer_steamriggerAI>(creature);
    }

    struct boss_mekgineer_steamriggerAI : public BossAI
    {
        boss_mekgineer_steamriggerAI(Creature* creature) : BossAI(creature, DATA_MEKGINEER_STEAMRIGGER), _nextMechanicsPct(75) { }

        void Reset() override
        {
            _Reset();
            _nextMechanicsPct = 75;
        }

        void JustEngagedWith(Unit* who) override
        {
            Talk(SAY_AGGRO);
            BossAI::JustEngagedWith(who);

            events.ScheduleEvent(EVENT_SUPER_SHRINK_RAY, 20s);
            events.ScheduleEvent(EVENT_SAW_BLADE, 15s);
            events.ScheduleEvent(EVENT_ELECTRIFIED_NET, 10s);
            if (IsHeroic())
                events.ScheduleEvent(EVENT_BERSERK, 5min);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(SAY_DEATH);
            _JustDied();
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void JustSummoned(Creature* summon) override
        {
            // They repair him and fight only when they are attacked
            summons.Summon(summon);
        }

        //no known summon spells exist
        void SummonMechanics()
        {
            Talk(SAY_MECHANICS);

            DoSpawnCreature(NPC_STEAMRIGGER_MECHANIC, 5, 5, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 240000);
            DoSpawnCreature(NPC_STEAMRIGGER_MECHANIC, -5, 5, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 240000);
            DoSpawnCreature(NPC_STEAMRIGGER_MECHANIC, -5, -5, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 240000);

            if (rand32() % 2)
                DoSpawnCreature(NPC_STEAMRIGGER_MECHANIC, 5, -7, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 240000);
            if (rand32() % 2)
                DoSpawnCreature(NPC_STEAMRIGGER_MECHANIC, 7, -5, 0, 0, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 240000);
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_SUPER_SHRINK_RAY:
                    DoCastVictim(SPELL_SUPER_SHRINK_RAY);
                    events.Repeat(20s);
                    break;
                case EVENT_SAW_BLADE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                        DoCast(target, SPELL_SAW_BLADE);
                    else
                        DoCastVictim(SPELL_SAW_BLADE);
                    events.Repeat(15s);
                    break;
                case EVENT_ELECTRIFIED_NET:
                    DoCastVictim(SPELL_ELECTRIFIED_NET);
                    events.Repeat(10s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (me->IsAlive() && me->IsEngaged() && _nextMechanicsPct && HealthBelowPct(_nextMechanicsPct))
            {
                SummonMechanics();
                _nextMechanicsPct -= 25;
            }

            BossAI::UpdateAI(diff);
        }

    private:
        uint8 _nextMechanicsPct;
    };
};

class npc_steamrigger_mechanic : public CreatureScript
{
public:
    npc_steamrigger_mechanic() : CreatureScript("npc_steamrigger_mechanic") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSteamVaultAI<npc_steamrigger_mechanicAI>(creature);
    }

    struct npc_steamrigger_mechanicAI : public ScriptedAI
    {
        npc_steamrigger_mechanicAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _repairTimer(2000), _following(false) { }

        void Reset() override
        {
            _repairTimer = 2000;
            _following = false;
        }

        void MoveInLineOfSight(Unit* /*who*/) override
        {
            //react only if attacked
        }

        // Whoever is hurt stops repairing and fights
        void DamageTaken(Unit* attacker, uint32& damage) override
        {
            if (damage && attacker && attacker != me && me->GetUInt32Value(UNIT_CHANNEL_SPELL))
                me->InterruptNonMeleeSpells(true);
        }

        void UpdateAI(uint32 diff) override
        {
            if (UpdateVictim())
            {
                DoMeleeAttackIfReady();
                return;
            }

            if (_repairTimer > diff)
            {
                _repairTimer -= diff;
                return;
            }

            _repairTimer = 1000;
            if (me->IsInEvadeMode())
                return;

            Creature* mekgineer = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_MEKGINEER_STEAMRIGGER));
            if (!mekgineer || _instance->GetBossState(DATA_MEKGINEER_STEAMRIGGER) != IN_PROGRESS)
            {
                if (_following)
                {
                    _following = false;
                    me->GetMotionMaster()->MoveTargetedHome();
                }
                return;
            }

            if (me->GetUInt32Value(UNIT_CHANNEL_SPELL))
                return;

            if (me->IsWithinDistInMap(mekgineer, _following ? 7.0f : 13.0f))
            {
                if (_following)
                {
                    _following = false;
                    me->GetMotionMaster()->MoveIdle();
                    me->StopMoving();
                }
                DoCastSelf(SPELL_REPAIR, true);
                _repairTimer = 5000;
            }
            else if (!_following)
            {
                _following = true;
                me->GetMotionMaster()->MoveFollow(mekgineer, 3.0f, mekgineer->GetRelativeAngle(me));
            }
        }

    private:
        InstanceScript* _instance;
        uint32 _repairTimer;
        bool _following;
    };
};
}

void AddSC_boss_mekgineer_steamrigger()
{
    using namespace SteamVault;
    using namespace SteamVault::MekgineerSteamrigger;
    new boss_mekgineer_steamrigger();
    new npc_steamrigger_mechanic();
}
