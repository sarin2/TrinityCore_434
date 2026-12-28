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
#include "blackrock_spire.h"
#include "GameObject.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"

namespace BlackrockSpire::RendBlackhand
{
enum Spells
{
    SPELL_WHIRLWIND                 = 13736, // sniffed
    SPELL_CLEAVE                    = 15284,
    SPELL_MORTAL_STRIKE             = 16856,
    SPELL_FRENZY                    = 8269,
    SPELL_KNOCKDOWN                 = 13360, // On spawn during Gyth fight
    // Victor Nefarius
    SPELL_CHROMATIC_CHAOS           = 16337,
    SPELL_VAELASTRASZZ_SPAWN        = 16354
};

enum Says
{
    // Rend Blackhand
    SAY_REND_WAVE_DEAD              = 0,
    SAY_REND_MOUNTS                 = 1,
    EMOTE_REND_DISMOUNT             = 2,
    SAY_REND_PLAYER_DEAD            = 3,
    // Victor Nefarius
    SAY_NEFARIUS_INTRO_1            = 0,
    SAY_NEFARIUS_INTRO_2            = 1,
    SAY_NEFARIUS_WAVE               = 2,
    SAY_NEFARIUS_WAVE_DEAD_1        = 3, // and the two following groups
    SAY_NEFARIUS_FREEZE             = 6,
    SAY_NEFARIUS_WAVES_COMPLETE_1   = 7,
    SAY_NEFARIUS_WAVES_COMPLETE_2   = 8,
    SAY_NEFARIUS_CHAOS              = 9,
    SAY_NEFARIUS_DEFEAT             = 10,
    SAY_NEFARIUS_VICTORY            = 11,
    EMOTE_NEFARIUS_PACES            = 16,
    SAY_NEFARIUS_PLAYER_DEAD        = 17
};

enum Misc
{
    NPC_CHROMATIC_WHELP             = 10442,
    NPC_CHROMATIC_DRAGONSPAWN       = 10447,
    NPC_BLACKHAND_DRAGON_HANDLER    = 10742,

    NEFARIUS_PATH_1                 = 1379670,
    NEFARIUS_PATH_2                 = 1379671,
    REND_PATH_1                     = 1379680
};

struct WaveSpawn
{
    uint8 Group;
    uint32 Entry;
    Position Pos;
};

// The first group waits behind the portcullis
WaveSpawn const WaveSpawns[] =
{
    { 0, NPC_CHROMATIC_DRAGONSPAWN,    { 202.5110f, -421.3070f, 110.9870f, 3.12414f   } },
    { 0, NPC_CHROMATIC_WHELP,          { 204.0150f, -418.4430f, 110.9890f, 3.19395f   } },
    { 0, NPC_CHROMATIC_WHELP,          { 203.1420f, -423.9990f, 110.9860f, 3.07178f   } },
    { 0, NPC_CHROMATIC_WHELP,          { 201.0080f, -416.6480f, 110.9740f, 3.22886f   } },

    { 1, NPC_CHROMATIC_DRAGONSPAWN,    { 209.8637f, -428.2729f, 110.9877f, 0.6632251f } },
    { 1, NPC_CHROMATIC_WHELP,          { 209.3122f, -430.8724f, 110.9814f, 2.9147f    } },
    { 1, NPC_CHROMATIC_WHELP,          { 211.3309f, -425.9111f, 111.0006f, 1.727876f  } },

    { 2, NPC_BLACKHAND_DRAGON_HANDLER, { 208.6493f, -424.5787f, 110.9872f, 5.8294f    } },
    { 2, NPC_CHROMATIC_DRAGONSPAWN,    { 203.9482f, -428.9446f, 110.9820f, 4.677482f  } },
    { 2, NPC_CHROMATIC_WHELP,          { 203.3441f, -426.8668f, 110.9772f, 4.712389f  } },
    { 2, NPC_CHROMATIC_WHELP,          { 206.3079f, -424.7509f, 110.9943f, 4.08407f   } },

    { 3, NPC_BLACKHAND_DRAGON_HANDLER, { 212.3541f, -412.6826f, 111.0352f, 5.88176f   } },
    { 3, NPC_CHROMATIC_DRAGONSPAWN,    { 212.5754f, -410.2841f, 111.0296f, 2.740167f  } },
    { 3, NPC_CHROMATIC_WHELP,          { 212.3449f, -414.8659f, 111.0348f, 2.356194f  } },
    { 3, NPC_CHROMATIC_WHELP,          { 210.6568f, -412.1552f, 111.0124f, 0.9773844f } },

    { 4, NPC_BLACKHAND_DRAGON_HANDLER, { 210.2188f, -410.6686f, 111.0211f, 5.8294f    } },
    { 4, NPC_CHROMATIC_DRAGONSPAWN,    { 209.4078f, -414.1300f, 111.0264f, 4.677482f  } },
    { 4, NPC_CHROMATIC_WHELP,          { 208.0858f, -409.3145f, 111.0118f, 4.642576f  } },
    { 4, NPC_CHROMATIC_WHELP,          { 207.9811f, -413.0728f, 111.0098f, 5.288348f  } },
    { 4, NPC_CHROMATIC_WHELP,          { 208.0854f, -412.1505f, 111.0057f, 4.08407f   } },

    { 5, NPC_BLACKHAND_DRAGON_HANDLER, { 213.9138f, -426.5120f, 111.0013f, 3.316126f  } },
    { 5, NPC_CHROMATIC_DRAGONSPAWN,    { 213.7121f, -429.8102f, 110.9888f, 1.413717f  } },
    { 5, NPC_CHROMATIC_DRAGONSPAWN,    { 213.7157f, -424.4268f, 111.0090f, 3.001966f  } },
    { 5, NPC_CHROMATIC_WHELP,          { 210.8935f, -423.9130f, 111.0125f, 5.969026f  } },
    { 5, NPC_CHROMATIC_WHELP,          { 212.2642f, -430.7648f, 110.9807f, 5.934119f  } }
};

// The last wave comes while Rend mounts his drake
uint8 const WaveOrder[] = { 0, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5, 3, 1 };
uint8 const MAX_WAVES                = 12;
uint32 const MAX_WAVE_CREATURES      = 8;

Position const GythLoc =      { 211.762f,  -397.5885f, 111.1817f,  4.747295f   };
Position const Teleport1Loc = { 194.2993f, -474.0814f, 121.4505f, -0.01225555f };
Position const Teleport2Loc = { 216.485f,  -434.93f,   110.888f,  -0.01225555f };
Position const RendFloorLoc = { 163.0f,    -420.5f,    110.472f,   3.124139f   };

enum Events
{
    // Rend Blackhand
    EVENT_PATH_REND                 = 1,
    EVENT_TELEPORT_1,
    EVENT_TELEPORT_2,
    EVENT_DISMOUNT,
    EVENT_WHIRLWIND,
    EVENT_CLEAVE,
    EVENT_MORTAL_STRIKE,
    // Victor Nefarius
    EVENT_INTRO_1,
    EVENT_INTRO_2,
    EVENT_INTRO_3,
    EVENT_TURN_TO_ARENA,
    EVENT_WAVE,
    EVENT_CHECK_WAVES,
    EVENT_WAVES_COMPLETE_1,
    EVENT_WAVES_COMPLETE_2,
    EVENT_WAVES_COMPLETE_3,
    EVENT_WAVES_COMPLETE_4,
    EVENT_LAST_WAVE,
    EVENT_PREPARE,
    EVENT_PATH_2,
    EVENT_CHAOS_1,
    EVENT_CHAOS_2,
    EVENT_FREEZE_TEXT,
    EVENT_PLAYER_DEAD_LINE,
    EVENT_DEFEAT_1,
    EVENT_DEFEAT_2
};

class boss_rend_blackhand : public CreatureScript
{
public:
    boss_rend_blackhand() : CreatureScript("boss_rend_blackhand") { }

    struct boss_rend_blackhandAI : public BossAI
    {
        boss_rend_blackhandAI(Creature* creature) : BossAI(creature, DATA_WARCHIEF_REND_BLACKHAND) { }

        void Reset() override
        {
            _Reset();
        }

        void JustAppeared() override
        {
            BossAI::JustAppeared();
            // Gyth is dead already, only he himself is left
            if (instance->GetBossState(DATA_GYTH) == DONE)
                EnterArena(RendFloorLoc);
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            events.ScheduleEvent(EVENT_WHIRLWIND,     urand(13000, 15000));
            events.ScheduleEvent(EVENT_CLEAVE,        urand(15000, 17000));
            events.ScheduleEvent(EVENT_MORTAL_STRIKE, urand(17000, 19000));
        }

        void JustDied(Unit* /*killer*/) override
        {
            _JustDied();
            _rideEvents.Reset();
            if (Creature* victor = me->FindNearestCreature(NPC_LORD_VICTOR_NEFARIUS, 100.0f, true))
                victor->AI()->DoAction(ACTION_REND_DEAD);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_REND_MOUNT:
                    _rideEvents.ScheduleEvent(EVENT_PATH_REND, 1000);
                    break;
                case ACTION_REND_DISMOUNT:
                    if (Creature* gyth = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_GYTH)))
                    {
                        EnterArena(gyth->GetNearPosition(3.0f, 0.0f));
                        _rideEvents.ScheduleEvent(EVENT_DISMOUNT, 500);
                    }
                    break;
                case ACTION_STADIUM_FAILED:
                {
                    _rideEvents.Reset();
                    float x, y, z, o;
                    me->GetRespawnPosition(x, y, z, &o);
                    me->SetHomePosition(x, y, z, o);
                    if (me->IsInCombat())
                        EnterEvadeMode(EVADE_REASON_OTHER);
                    me->GetMotionMaster()->Clear();
                    _JustReachedHome();
                    // he does not walk home, he is there at once
                    me->ClearUnitState(UNIT_STATE_EVADE);
                    me->NearTeleportTo(x, y, z, o);
                    me->SetFullHealth();
                    me->SetImmuneToPC(true);
                    me->SetVisible(true);
                    break;
                }
                default:
                    break;
            }
        }

        void EnterArena(Position const& pos)
        {
            _rideEvents.Reset();
            me->GetMotionMaster()->Clear();
            me->SetHomePosition(pos);
            me->NearTeleportTo(pos);
            me->SetVisible(true);
            me->SetImmuneToPC(false);
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type == WAYPOINT_MOTION_TYPE)
            {
                switch (id)
                {
                    case 5:
                        _rideEvents.ScheduleEvent(EVENT_TELEPORT_1, 2000);
                        break;
                    case 11:
                        // he rides Gyth until he is knocked off
                        if (Creature* gyth = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_GYTH)))
                            gyth->AI()->SetData(1, 1);
                        me->SetVisible(false);
                        break;
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            _rideEvents.Update(diff);

            while (uint32 eventId = _rideEvents.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_PATH_REND:
                        me->GetMotionMaster()->MovePath(REND_PATH_1, false);
                        break;
                    case EVENT_TELEPORT_1:
                        me->NearTeleportTo(Teleport1Loc);
                        _rideEvents.ScheduleEvent(EVENT_TELEPORT_2, 69000);
                        break;
                    case EVENT_TELEPORT_2:
                        me->NearTeleportTo(Teleport2Loc);
                        if (Creature* victor = me->FindNearestCreature(NPC_LORD_VICTOR_NEFARIUS, 100.0f, true))
                            victor->AI()->DoAction(ACTION_SUMMON_GYTH);
                        break;
                    case EVENT_DISMOUNT:
                        Talk(EMOTE_REND_DISMOUNT);
                        DoZoneInCombat();
                        break;
                    default:
                        break;
                }
            }

            if (!UpdateVictim())
                return;

            events.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_WHIRLWIND:
                        DoCast(SPELL_WHIRLWIND);
                        events.ScheduleEvent(EVENT_WHIRLWIND, urand(13000, 18000));
                        break;
                    case EVENT_CLEAVE:
                        DoCastVictim(SPELL_CLEAVE);
                        events.ScheduleEvent(EVENT_CLEAVE, urand(10000, 14000));
                        break;
                    case EVENT_MORTAL_STRIKE:
                        DoCastVictim(SPELL_MORTAL_STRIKE);
                        events.ScheduleEvent(EVENT_MORTAL_STRIKE, urand(14000, 16000));
                        break;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }
            DoMeleeAttackIfReady();
        }

        private:
            EventMap _rideEvents;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackrockSpireAI<boss_rend_blackhandAI>(creature);
    }
};

// Lord Victor Nefarius leads the event from the balcony of the arena
class npc_victor_nefarius_stadium : public CreatureScript
{
public:
    npc_victor_nefarius_stadium() : CreatureScript("npc_victor_nefarius_stadium") { }

    struct npc_victor_nefarius_stadiumAI : public ScriptedAI
    {
        npc_victor_nefarius_stadiumAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _wave(creature), _waveCount(0) { }

        void JustAppeared() override
        {
            ScriptedAI::JustAppeared();
            if (_instance->GetBossState(DATA_GYTH) != DONE && _instance->GetBossState(DATA_WARCHIEF_REND_BLACKHAND) != DONE)
                _events.ScheduleEvent(EVENT_PREPARE, 1000);
        }

        void JustSummoned(Creature* summon) override
        {
            if (summon->GetEntry() == NPC_GYTH)
                _gythGUID = summon->GetGUID();
            else
                _wave.Summon(summon);
        }

        void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
        {
            if (summon->GetGUID() == _gythGUID)
                return;

            _wave.Despawn(summon);
            if (_wave.empty() && _instance->GetBossState(DATA_GYTH) == IN_PROGRESS && _waveCount < MAX_WAVES && roll_chance_i(35))
            {
                if (roll_chance_i(60))
                    Talk(SAY_NEFARIUS_WAVE_DEAD_1 + urand(0, 2));
                else if (Creature* rend = GetRend())
                    rend->AI()->Talk(SAY_REND_WAVE_DEAD);
            }
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            _wave.Despawn(summon);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_START_STADIUM:
                    if (!_waveCount && _wave.empty())
                        SummonWave();
                    _events.Reset();
                    _playerDeadLine = false;
                    _events.ScheduleEvent(EVENT_INTRO_1, 1000);
                    break;
                case ACTION_STADIUM_FAILED:
                    Talk(SAY_NEFARIUS_VICTORY);
                    _events.Reset();
                    _wave.DespawnAll();
                    if (Creature* gyth = ObjectAccessor::GetCreature(*me, _gythGUID))
                        gyth->DespawnOrUnsummon();
                    _gythGUID.Clear();
                    _waveCount = 0;
                    _playerDeadLine = false;
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveTargetedHome();
                    _events.ScheduleEvent(EVENT_PREPARE, 5000);
                    break;
                case ACTION_PLAYER_DIED:
                    if (_waveCount < MAX_WAVES && !_playerDeadLine && roll_chance_i(50))
                    {
                        _playerDeadLine = true;
                        _events.ScheduleEvent(EVENT_PLAYER_DEAD_LINE, 15000);
                        if (roll_chance_i(40))
                            Talk(SAY_NEFARIUS_PLAYER_DEAD);
                        else if (Creature* rend = GetRend())
                            rend->AI()->Talk(SAY_REND_PLAYER_DEAD);
                    }
                    break;
                case ACTION_SUMMON_GYTH:
                    me->SummonCreature(NPC_GYTH, GythLoc);
                    break;
                case ACTION_GYTH_MOUNTED:
                    me->GetMotionMaster()->Clear();
                    me->StopMoving();
                    _events.ScheduleEvent(EVENT_PATH_2, 9000);
                    _events.ScheduleEvent(EVENT_FREEZE_TEXT, 45000);
                    break;
                case ACTION_REND_DEAD:
                    _events.Reset();
                    _events.ScheduleEvent(EVENT_DEFEAT_1, 5000);
                    break;
                default:
                    break;
            }
        }

        Creature* GetRend() const
        {
            return ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_WARCHIEF_REND_BLACKHAND));
        }

        void SummonWave()
        {
            for (WaveSpawn const& spawn : WaveSpawns)
                if (spawn.Group == WaveOrder[_waveCount])
                    me->SummonCreature(spawn.Entry, spawn.Pos, TEMPSUMMON_DEAD_DESPAWN);
        }

        void SendWave()
        {
            if (_waveCount)
                SummonWave();
            ++_waveCount;

            if (GameObject* portcullis = me->FindNearestGameObject(GO_DR_PORTCULLIS, 50.0f))
                portcullis->UseDoorOrButton();
            AttackPlayers();
        }

        void AttackPlayers()
        {
            for (ObjectGuid const& guid : _wave)
                if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                    if (creature->IsAlive() && !creature->IsInCombat() && !creature->IsInEvadeMode())
                        if (Player* player = creature->SelectNearestPlayer(95.0f))
                            creature->AI()->AttackStart(player);
        }

        void UpdateAI(uint32 diff) override
        {
            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_PREPARE:
                        if (!_waveCount && _wave.empty())
                            SummonWave();
                        break;
                    case EVENT_INTRO_1:
                        TurnToPlayers();
                        Talk(SAY_NEFARIUS_INTRO_1);
                        _events.ScheduleEvent(EVENT_INTRO_2, 4000);
                        break;
                    case EVENT_INTRO_2:
                        TurnToPlayers();
                        me->HandleEmoteCommand(EMOTE_ONESHOT_POINT);
                        _events.ScheduleEvent(EVENT_INTRO_3, 4000);
                        break;
                    case EVENT_INTRO_3:
                        Talk(SAY_NEFARIUS_INTRO_2);
                        _events.ScheduleEvent(EVENT_WAVE, 2000);
                        _events.ScheduleEvent(EVENT_CHECK_WAVES, 5000);
                        _events.ScheduleEvent(EVENT_TURN_TO_ARENA, 4000);
                        break;
                    case EVENT_TURN_TO_ARENA:
                        me->SetFacingTo(1.518436f);
                        break;
                    case EVENT_WAVE:
                        // the next group has to wait if the arena is full
                        if (_wave.size() > MAX_WAVE_CREATURES)
                        {
                            _events.ScheduleEvent(EVENT_WAVE, 5000);
                            break;
                        }
                        SendWave();
                        if (roll_chance_i(35))
                        {
                            TurnToPlayers();
                            Talk(SAY_NEFARIUS_WAVE);
                            _events.RescheduleEvent(EVENT_TURN_TO_ARENA, 4000);
                        }
                        if (_waveCount < MAX_WAVES)
                            _events.ScheduleEvent(EVENT_WAVE, 35000);
                        else
                        {
                            _completeTries = 0;
                            _events.ScheduleEvent(EVENT_WAVES_COMPLETE_1, 53000);
                        }
                        break;
                    case EVENT_CHECK_WAVES:
                        AttackPlayers();
                        _events.ScheduleEvent(EVENT_CHECK_WAVES, 3000);
                        break;
                    case EVENT_WAVES_COMPLETE_1:
                        // he waits up to half a minute for the end of the last group
                        if (!_wave.empty() && ++_completeTries <= 10)
                        {
                            _events.ScheduleEvent(EVENT_WAVES_COMPLETE_1, 3000);
                            break;
                        }
                        TurnToPlayers();
                        Talk(SAY_NEFARIUS_WAVES_COMPLETE_1);
                        _events.ScheduleEvent(EVENT_WAVES_COMPLETE_2, 1800);
                        break;
                    case EVENT_WAVES_COMPLETE_2:
                        if (Creature* rend = GetRend())
                        {
                            rend->AI()->Talk(SAY_REND_MOUNTS);
                            rend->AI()->DoAction(ACTION_REND_MOUNT);
                        }
                        _events.ScheduleEvent(EVENT_WAVES_COMPLETE_3, 1400);
                        break;
                    case EVENT_WAVES_COMPLETE_3:
                        Talk(SAY_NEFARIUS_WAVES_COMPLETE_2);
                        _events.ScheduleEvent(EVENT_WAVES_COMPLETE_4, 3000);
                        _events.ScheduleEvent(EVENT_LAST_WAVE, 19000);
                        break;
                    case EVENT_WAVES_COMPLETE_4:
                        Talk(EMOTE_NEFARIUS_PACES);
                        me->GetMotionMaster()->MovePath(NEFARIUS_PATH_1, true);
                        break;
                    case EVENT_LAST_WAVE:
                        if (_wave.size() <= MAX_WAVE_CREATURES)
                            SendWave();
                        break;
                    case EVENT_PATH_2:
                        me->GetMotionMaster()->MovePath(NEFARIUS_PATH_2, false);
                        _events.ScheduleEvent(EVENT_CHAOS_1, 7000);
                        break;
                    case EVENT_CHAOS_1:
                        if (Creature* gyth = ObjectAccessor::GetCreature(*me, _gythGUID))
                            if (gyth->IsAlive())
                            {
                                me->SetFacingToObject(gyth);
                                Talk(SAY_NEFARIUS_CHAOS);
                                _events.ScheduleEvent(EVENT_CHAOS_2, 2000);
                            }
                        break;
                    case EVENT_CHAOS_2:
                        DoCast(SPELL_CHROMATIC_CHAOS);
                        me->SetFacingTo(1.570796f);
                        break;
                    case EVENT_FREEZE_TEXT:
                        if (Creature* gyth = ObjectAccessor::GetCreature(*me, _gythGUID))
                            if (gyth->IsAlive())
                                Talk(SAY_NEFARIUS_FREEZE);
                        break;
                    case EVENT_PLAYER_DEAD_LINE:
                        _playerDeadLine = false;
                        break;
                    case EVENT_DEFEAT_1:
                        TurnToPlayers();
                        Talk(SAY_NEFARIUS_DEFEAT);
                        _events.ScheduleEvent(EVENT_DEFEAT_2, 4000);
                        break;
                    case EVENT_DEFEAT_2:
                        DoCastSelf(SPELL_VAELASTRASZZ_SPAWN);
                        me->DespawnOrUnsummon(1000, 24h * 7);
                        break;
                    default:
                        break;
                }
            }
        }

        void TurnToPlayers()
        {
            if (Player* player = me->SelectNearestPlayer(60.0f))
                me->SetFacingToObject(player);
        }

    private:
        InstanceScript* _instance;
        EventMap _events;
        SummonList _wave;
        ObjectGuid _gythGUID;
        uint8 _waveCount;
        uint8 _completeTries = 0;
        bool _playerDeadLine = false;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackrockSpireAI<npc_victor_nefarius_stadiumAI>(creature);
    }
};
}

void AddSC_boss_rend_blackhand()
{
    using namespace BlackrockSpire;
    using namespace BlackrockSpire::RendBlackhand;
    new boss_rend_blackhand();
    new npc_victor_nefarius_stadium();
}
