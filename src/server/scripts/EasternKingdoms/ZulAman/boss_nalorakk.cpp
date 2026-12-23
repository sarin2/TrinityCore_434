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
#include "Player.h"
#include "ScriptedCreature.h"
#include "zulaman.h"

namespace ZulAman::Nalorakk
{
enum Texts
{
    SAY_WAVE_1                  = 0,
    SAY_WAVE_2                  = 1,
    SAY_WAVE_3                  = 2,
    SAY_WAVE_4                  = 3,
    SAY_AGGRO                   = 4,
    SAY_SLAY                    = 5,
    SAY_SURGE                   = 6,
    SAY_ANNOUNCE_SURGE          = 7,
    SAY_ANNOUNCE_BEAR_FORM      = 8,
    SAY_BEAR_FORM               = 9,
    SAY_TROLL_FORM              = 10,
    SAY_DEATH                   = 11
};

enum Spells
{
    SPELL_BRUTAL_STRIKE         = 42384,
    SPELL_SURGE                 = 42402,
    SPELL_SHAPE_OF_THE_BEAR     = 42377,
    SPELL_LACERATING_SLASH      = 42395,
    SPELL_REND_FLESH            = 42397,
    SPELL_DEAFENING_ROAR        = 42398,
    SPELL_BERSERK               = 45078
};

enum Events
{
    EVENT_BRUTAL_STRIKE = 1,
    EVENT_SURGE,
    EVENT_BEAR_FORM,
    EVENT_LACERATING_SLASH,
    EVENT_REND_FLESH,
    EVENT_DEAFENING_ROAR,
    EVENT_TROLL_FORM,
    EVENT_BERSERK
};

enum Phases
{
    PHASE_TROLL = 1,
    PHASE_BEAR  = 2
};

enum Creatures
{
    NPC_AMANISHI_AXE_THROWER    = 23542,
    NPC_AMANISHI_WARBRINGER     = 23580,
    NPC_AMANISHI_MEDICINE_MAN   = 23581,
    NPC_AMANISHI_TRIBESMAN      = 23582
};

uint32 const GauntletCreatures[] = { NPC_AMANISHI_AXE_THROWER, NPC_AMANISHI_WARBRINGER, NPC_AMANISHI_MEDICINE_MAN, NPC_AMANISHI_TRIBESMAN };

// Nalorakk retreats uphill while his guards attack. The stops are the places where he waits for the players.
uint8 constexpr GAUNTLET_WAVE_COUNT = 4;
uint8 constexpr GAUNTLET_POINT_COUNT = 8;

Position const GauntletPath[GAUNTLET_POINT_COUNT] =
{
    {  16.9616f, 1414.6f,   11.9265f },
    { -17.264f,  1419.551f, 12.62f   },
    { -52.642f,  1419.357f, 27.31f   },
    { -69.908f,  1419.721f, 27.31f   },
    { -79.929f,  1395.958f, 27.31f   },
    { -80.072f,  1374.555f, 40.87f   },
    { -80.072f,  1314.398f, 40.87f   },
    { -80.072f,  1295.775f, 48.60f   }
};

uint8 const GauntletStops[GAUNTLET_WAVE_COUNT] = { 0, 2, 5, 7 };
float constexpr GAUNTLET_FINAL_ORIENTATION = 1.6f;
float constexpr GAUNTLET_TRIGGER_RANGE = 40.f;
float constexpr GAUNTLET_GUARD_RANGE = 30.f;

struct boss_nalorakk : public BossAI
{
    boss_nalorakk(Creature* creature) : BossAI(creature, DATA_NALORAKK), _gauntletWave(0), _gauntletPoint(0), _gauntletTimer(1000),
        _gauntletMoving(false), _gauntletWaveSent(false), _gauntletFinished(false) { }

    void Reset() override
    {
        _Reset();
        me->SetImmuneToAll(!_gauntletFinished);
        me->SetReactState(_gauntletFinished ? REACT_AGGRESSIVE : REACT_PASSIVE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);
        ScheduleTrollPhase();
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        Talk(SAY_DEATH);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->RemoveAurasDueToSpell(SPELL_SHAPE_OF_THE_BEAR);
        BossAI::EnterEvadeMode(why);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || _gauntletFinished || id != _gauntletPoint)
            return;

        if (_gauntletPoint == GauntletStops[_gauntletWave])
        {
            _gauntletMoving = false;
            me->SetHomePosition(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), GAUNTLET_FINAL_ORIENTATION);
        }
        else
            _nextGauntletPoint = true;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_gauntletFinished)
        {
            UpdateGauntlet(diff);
            return;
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
                case EVENT_BRUTAL_STRIKE:
                    DoCastVictim(SPELL_BRUTAL_STRIKE);
                    events.Repeat(8s, 12s);
                    break;
                case EVENT_SURGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_MAXDISTANCE, 0, 80.f, true))
                    {
                        Talk(SAY_SURGE);
                        Talk(SAY_ANNOUNCE_SURGE, target);
                        DoCast(target, SPELL_SURGE);
                    }
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_BEAR_FORM:
                    Talk(SAY_BEAR_FORM);
                    Talk(SAY_ANNOUNCE_BEAR_FORM);
                    DoCastSelf(SPELL_SHAPE_OF_THE_BEAR);
                    events.SetPhase(PHASE_BEAR);
                    events.ScheduleEvent(EVENT_LACERATING_SLASH, 4s, 0, PHASE_BEAR);
                    events.ScheduleEvent(EVENT_REND_FLESH, 7s, 0, PHASE_BEAR);
                    events.ScheduleEvent(EVENT_DEAFENING_ROAR, 11s, 0, PHASE_BEAR);
                    // The form lasts 30 seconds after a cast time of one second
                    events.ScheduleEvent(EVENT_TROLL_FORM, 31s, 0, PHASE_BEAR);
                    break;
                case EVENT_LACERATING_SLASH:
                    DoCastVictim(SPELL_LACERATING_SLASH);
                    events.Repeat(10s, 12s);
                    break;
                case EVENT_REND_FLESH:
                    DoCastVictim(SPELL_REND_FLESH);
                    events.Repeat(6s, 9s);
                    break;
                case EVENT_DEAFENING_ROAR:
                    DoCastSelf(SPELL_DEAFENING_ROAR);
                    events.Repeat(10s, 15s);
                    break;
                case EVENT_TROLL_FORM:
                    me->RemoveAurasDueToSpell(SPELL_SHAPE_OF_THE_BEAR);
                    Talk(SAY_TROLL_FORM);
                    ScheduleTrollPhase();
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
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
    void ScheduleTrollPhase()
    {
        events.SetPhase(PHASE_TROLL);
        events.ScheduleEvent(EVENT_BRUTAL_STRIKE, 5s, 0, PHASE_TROLL);
        events.ScheduleEvent(EVENT_SURGE, 8s, 0, PHASE_TROLL);
        events.ScheduleEvent(EVENT_BEAR_FORM, 30s, 0, PHASE_TROLL);
    }

    void GetGuards(std::vector<Creature*>& guards) const
    {
        for (uint32 entry : GauntletCreatures)
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, entry, GAUNTLET_GUARD_RANGE);
            for (Creature* creature : creatures)
                if (creature->IsAlive())
                    guards.push_back(creature);
        }
    }

    void UpdateGauntlet(uint32 diff)
    {
        if (_nextGauntletPoint)
        {
            _nextGauntletPoint = false;
            MoveToGauntletPoint(_gauntletPoint + 1);
            return;
        }

        if (_gauntletMoving)
            return;

        if (_gauntletTimer > diff)
        {
            _gauntletTimer -= diff;
            return;
        }

        _gauntletTimer = 1000;

        if (!_gauntletWaveSent)
        {
            Player* player = me->SelectNearestPlayer(GAUNTLET_TRIGGER_RANGE);
            if (!player || player->IsGameMaster())
                return;

            _gauntletWaveSent = true;

            std::vector<Creature*> guards;
            GetGuards(guards);
            if (!guards.empty())
                Talk(SAY_WAVE_1 + _gauntletWave);

            for (Creature* guard : guards)
                if (guard->IsAIEnabled() && !guard->IsInCombat())
                    guard->AI()->AttackStart(player);

            // He stays and watches the last wave
            if (_gauntletWave + 1 < GAUNTLET_WAVE_COUNT)
            {
                ++_gauntletWave;
                _gauntletWaveSent = false;
                MoveToGauntletPoint(_gauntletPoint + 1);
            }
            return;
        }

        std::vector<Creature*> guards;
        GetGuards(guards);
        if (!guards.empty())
            return;

        _gauntletFinished = true;
        me->SetImmuneToAll(false);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void MoveToGauntletPoint(uint8 point)
    {
        _gauntletPoint = point;
        _gauntletMoving = true;
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(point, GauntletPath[point]);
    }

    uint8 _gauntletWave;
    uint8 _gauntletPoint;
    uint32 _gauntletTimer;
    bool _gauntletMoving;
    bool _gauntletWaveSent;
    bool _gauntletFinished;
    bool _nextGauntletPoint = false;
};
}

void AddSC_boss_nalorakk()
{
    using namespace ZulAman;
    using namespace ZulAman::Nalorakk;
    RegisterZulAamanCreatureAI(boss_nalorakk);
}
