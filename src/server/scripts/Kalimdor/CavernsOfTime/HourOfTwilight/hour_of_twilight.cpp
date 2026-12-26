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

#include "hour_of_twilight.h"
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

#include <algorithm>
#include <array>

namespace HourOfTwilight
{
enum Spells
{
    // Portal
    SPELL_TELEPORT_ARCURION_DEAD    = 108928,
    SPELL_TELEPORT_ASIRA_DEAD       = 108929,
    SPELL_TELEPORT_BENEDICTUS       = 108930,

    // Thrall
    SPELL_LAVA_BURST                = 107980,
    SPELL_LAVA_BURST_SERVITOR       = 102475,
    SPELL_HEALING_WAVE              = 103641,
    SPELL_BLOODLUST                 = 103834,
    SPELL_ICY_TOMB_STUN             = 103251,
    SPELL_RISING_FIRE_TOTEM         = 108374,
    SPELL_PURIFY_SPIRIT             = 103550,
    SPELL_CHAIN_LIGHTNING           = 103637,
    SPELL_WATER_SHELL_SUMMON        = 103686,
    SPELL_LAVA_BURST_BENEDICTUS     = 108442,
    SPELL_RIGHTEOUS_SHEAR           = 103151,

    // Rising Fire Totem
    SPELL_RISING_FIRE               = 103813,

    // Faceless Brute
    SPELL_SQUEEZE_LIFELESS          = 102861,

    // Faceless Shadow Weaver
    SPELL_SHADOW_BOLT_VOLLEY        = 102992,
    SPELL_MIND_FLAY                 = 103024,

    // Shadow Borer
    SPELL_SHADOW_BORE               = 102995,

    // Life Warden
    SPELL_ANCESTRAL_SPIRIT          = 103947,
    SPELL_PARACHUTE                 = 110660
};

enum Events
{
    // Thrall
    EVENT_CHECK = 1,
    EVENT_LEAVE,
    EVENT_FAREWELL,
    EVENT_START_ENCOUNTER,
    EVENT_DIALOGUE_1,
    EVENT_DIALOGUE_2,
    EVENT_DIALOGUE_3,
    EVENT_DIALOGUE_4,
    EVENT_DIALOGUE_5,
    EVENT_DIALOGUE_6,
    EVENT_DIALOGUE_7,
    EVENT_SERVITOR,
    EVENT_CHAIN_LIGHTNING,
    EVENT_WATER_SHELL,
    EVENT_PURIFY_SPIRIT,
    EVENT_ICE_SPIKES,
    EVENT_LOOK_OUT,
    EVENT_SERVITORS,
    EVENT_ANNOUNCE_ENEMIES,
    EVENT_REVIVE_LIFE_WARDEN,

    // Fights of Thrall and the faceless ones
    EVENT_LAVA_BURST,
    EVENT_HEALING_WAVE,
    EVENT_RISING_FIRE_TOTEM,
    EVENT_FACELESS_SPELL_1,
    EVENT_FACELESS_SPELL_2,

    // Life Warden
    EVENT_CHECK_ASIRA,
    EVENT_ARRIVED,
    EVENT_TAKE_OFF,
    EVENT_LOOK_THERE,
    EVENT_TWILIGHT_DRAKES
};

enum Texts
{
    // Thrall at the entrance and at Arcurion
    SAY_ARCURION_START          = 0,
    SAY_ARCURION_AMBUSH_1       = 1,
    SAY_ARCURION_MAGIC          = 2,
    SAY_ARCURION_LOOK_OUT       = 3,
    SAY_ARCURION_HURRY          = 4,
    SAY_ARCURION_AMBUSH_2       = 5,
    SAY_ARCURION_TAKE_A_MOMENT  = 6,
    SAY_ARCURION_SHOW_YOURSELF  = 7,
    SAY_ARCURION_SURROUNDED     = 8,
    SAY_ARCURION_BLOODLUST      = 9,
    SAY_ARCURION_DISCOVERED     = 10,

    // Arcurion
    YELL_ARCURION_DRAGON_SOUL   = 0,
    YELL_ARCURION_DESTROY       = 2,

    // Thrall in the canyon
    SAY_ASIRA_ENEMIES_1         = 1,
    SAY_ASIRA_ENEMIES_2         = 2,
    SAY_ASIRA_ENEMIES_4         = 4,
    SAY_ASIRA_DRAKES            = 5,
    SAY_ASIRA_ABOVE_US          = 6,
    SAY_ASIRA_ASSASSIN          = 7,
    SAY_ASIRA_AGGRO             = 8,
    SAY_ASIRA_DEAD              = 9,
    SAY_ASIRA_FLY_AHEAD         = 10,

    // Twilight Thug
    YELL_THUG_DEATH             = 0,

    // Life Warden
    WHISPER_LOOK_THERE          = 0,

    // Twilight Drake
    YELL_DRAKE_DEATH            = 0,

    // Thrall on the way to Wyrmrest Temple
    EMOTE_OLD_GOD_SPAWN         = 0,

    // Thrall at Archbishop Benedictus
    SAY_BENEDICTUS_REFUSE       = 0,
    SAY_BENEDICTUS_BETRAYAL     = 1,

    // Archbishop Benedictus
    SAY_ARCHBISHOP_GET_INSIDE   = 0,
    SAY_ARCHBISHOP_DRAGON_SOUL  = 1,
    SAY_ARCHBISHOP_THIS_WAY     = 5,
    SAY_ARCHBISHOP_POWER        = 6,
    SAY_ARCHBISHOP_MASTERS      = 7,

    NO_TEXT                     = 0xFF
};

enum Misc
{
    POINT_ESCORT                = 1,
    POINT_DRAKE_LANDING         = 1,
    POINT_DRAKE_ARRIVAL         = 2,
    POINT_DRAKE_FALL            = 3,

    ACTION_EMERGE               = 100
};

struct EscortStep
{
    Position Destination;
    uint8 Text;                 // spoken on arrival
};

std::array<EscortStep, 6> const EntranceSteps =
{{
    { { 4929.0f, 288.0f, 97.0f }, NO_TEXT                    },
    { { 4929.0f, 272.0f, 97.3f }, NO_TEXT                    },
    { { 4902.0f, 222.0f, 99.0f }, SAY_ARCURION_MAGIC         },
    { { 4893.0f, 206.0f, 99.8f }, NO_TEXT                    },
    { { 4884.0f, 160.0f, 100.7f }, SAY_ARCURION_AMBUSH_2     },
    { { 4864.3f, 159.2f, 97.5f }, SAY_ARCURION_TAKE_A_MOMENT }
}};

constexpr uint8 EntranceStepSecondAmbush = 2;

std::array<EscortStep, 4> const ArcurionSteps =
{{
    { { 4862.0f, 146.0f, 96.0f }, NO_TEXT                    },
    { { 4840.0f, 122.0f, 85.2f }, NO_TEXT                    },
    { { 4805.0f, 90.0f, 75.5f }, NO_TEXT                     },
    { { 4782.0f, 74.0f, 69.6f }, SAY_ARCURION_SHOW_YOURSELF  }
}};

std::array<EscortStep, 3> const CanyonExitSteps =
{{
    { { 4764.0f, 62.0f, 66.4f }, NO_TEXT                   },
    { { 4720.0f, 32.0f, 64.9f }, NO_TEXT                   },
    { { 4692.0f, 23.0f, 65.6f }, NO_TEXT                   }
}};

std::array<EscortStep, 13> const CanyonSteps =
{{
    { { 4393.0f, 440.0f, 26.1f }, NO_TEXT                  },
    { { 4383.0f, 426.0f, 14.6f }, NO_TEXT                  },
    { { 4360.0f, 415.0f, -1.1f }, NO_TEXT                  },
    { { 4340.0f, 405.0f, -8.1f }, NO_TEXT                  },
    { { 4314.0f, 396.0f, -8.1f }, NO_TEXT                  },
    { { 4338.0f, 430.0f, -7.6f }, NO_TEXT                  },
    { { 4338.0f, 480.0f, -8.3f }, NO_TEXT                  },
    { { 4305.0f, 495.0f, -7.2f }, NO_TEXT                  },
    { { 4316.0f, 525.0f, -8.8f }, NO_TEXT                  },
    { { 4338.0f, 562.0f, -3.5f }, NO_TEXT                  },
    { { 4310.0f, 560.0f, -8.2f }, NO_TEXT                  },
    { { 4288.0f, 548.0f, -6.6f }, NO_TEXT                  },
    { { 4266.0f, 538.0f, -6.5f }, NO_TEXT                  }
}};

// Steps at which the groups from the edges of the canyon start to run towards Thrall
constexpr std::array<uint8, 3> CanyonAmbushSteps = { 3, 6, 9 };

// The first Life Warden comes close to the ledge of Asira Dawnslayer, circles above the canyon and falls down there
Position const SlainDrakeArrivalPosition = { 4236.0f, 562.0f, 24.0f };
Position const SlainDrakeFallPosition = { 4246.0f, 570.0f, -6.3f, 5.5f };

std::array<EscortStep, 11> const WyrmrestSteps =
{{
    { { 3925.0f, 276.0f, 11.0f }, NO_TEXT                    },
    { { 3913.0f, 266.0f, 8.2f }, NO_TEXT                     },
    { { 3882.0f, 287.0f, -4.6f }, NO_TEXT                    },
    { { 3850.0f, 296.0f, -19.1f }, NO_TEXT                   },
    { { 3826.0f, 303.0f, -31.5f }, NO_TEXT                   },
    { { 3801.0f, 303.0f, -45.5f }, NO_TEXT                   },
    { { 3768.0f, 299.0f, -62.5f }, NO_TEXT                   },
    { { 3742.0f, 287.0f, -81.5f }, NO_TEXT                   },
    { { 3706.0f, 279.0f, -105.4f }, NO_TEXT                  },
    { { 3677.0f, 281.0f, -118.0f }, NO_TEXT                  },
    { { 3650.0f, 283.0f, -120.1f }, NO_TEXT                  }
}};

constexpr std::array<uint32, 11> EnemiesOfThrall =
{
    NPC_FROZEN_SERVITOR, NPC_CRYSTALLINE_ELEMENTAL, NPC_FROZEN_SHARD,
    NPC_TWILIGHT_ASSASSIN, NPC_TWILIGHT_RANGER, NPC_TWILIGHT_SHADOW_WALKER, NPC_TWILIGHT_THUG, NPC_TWILIGHT_BRUISER,
    NPC_FACELESS_BRUTE, NPC_FACELESS_SHADOW_WEAVER, NPC_SHADOW_BORER
};

bool IsAnyPlayerWithin(WorldObject const* object, float distance)
{
    for (MapReference const& ref : object->GetMap()->GetPlayers())
        if (Player* player = ref.GetSource())
            if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(object, distance))
                return true;

    return false;
}

// Thrall accompanies the players through the whole dungeon. Every part of the way has its own spawn which is only visible at its stage
struct ThrallAI : public ScriptedAI
{
    ThrallAI(Creature* creature, uint32 stage) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _stage(stage),
        _steps(nullptr), _stepCount(0), _step(0), _stageActive(false), _escortActive(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        UpdateStage();
        _events.ScheduleEvent(EVENT_CHECK, 1s);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_STAGE_CHANGED)
            UpdateStage();
    }

    void AttackStart(Unit* target) override
    {
        AttackStartCaster(target, 18.0f);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        StopFighting();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // The Aspects are still waiting for him
        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (!_stageActive)
            return;

        _events.Update(diff);

        if (!me->HasUnitState(UNIT_STATE_CASTING))
        {
            while (uint32 eventId = _events.ExecuteEvent())
            {
                if (eventId == EVENT_CHECK)
                {
                    Check();
                    _events.ScheduleEvent(EVENT_CHECK, 1s);
                }
                else
                    HandleEvent(eventId);

                if (!_stageActive || me->HasUnitState(UNIT_STATE_CASTING))
                    break;
            }
        }

        if (!_stageActive || !me->IsEngaged() || !UpdateVictim())
            return;

        _combatEvents.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        switch (uint32 eventId = _combatEvents.ExecuteEvent())
        {
            case EVENT_LAVA_BURST:
                DoCastVictim(SPELL_LAVA_BURST);
                _combatEvents.Repeat(4s, 6s);
                break;
            case EVENT_HEALING_WAVE:
                if (HealthBelowPct(50))
                {
                    DoCastSelf(SPELL_HEALING_WAVE);
                    _combatEvents.Repeat(15s);
                }
                else
                    _combatEvents.Repeat(2s);
                break;
            case EVENT_RISING_FIRE_TOTEM:
                if (!me->FindNearestCreature(NPC_RISING_FIRE_TOTEM, 60.0f))
                    DoCastSelf(SPELL_RISING_FIRE_TOTEM);
                _combatEvents.Repeat(23s);
                break;
            default:
                break;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void HandleEvent(uint32 /*eventId*/) { }
    virtual void EscortStepReached(uint8 /*step*/) { }
    virtual void EscortFinished() { }
    virtual void CheckIdle() { }
    // His part in the boss encounters is scripted
    virtual bool IsInEncounter() const { return false; }

    template<std::size_t Size>
    void StartEscort(std::array<EscortStep, Size> const& steps)
    {
        _steps = steps.data();
        _stepCount = uint8(Size);
        _step = 0;
        _escortActive = true;
        me->setActive(true);
        MoveToStep();
    }

    void PauseEscort()
    {
        _escortActive = false;
        me->GetMotionMaster()->Clear();
        me->StopMoving();
    }

    void ResumeEscort()
    {
        _escortActive = true;
        MoveToStep();
    }

    void Fight(Unit* target)
    {
        _combatEvents.Reset();
        _combatEvents.ScheduleEvent(EVENT_LAVA_BURST, 1s);
        _combatEvents.ScheduleEvent(EVENT_HEALING_WAVE, 5s);
        if (_stage == STAGE_CANYON)
            _combatEvents.ScheduleEvent(EVENT_RISING_FIRE_TOTEM, 2s);
        me->SetReactState(REACT_AGGRESSIVE);
        AttackStart(target);
    }

    void StopFighting()
    {
        _combatEvents.Reset();
        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        // Otherwise he would evade again and again, which interrupts everything he casts
        if (IsEngaged())
            EngagementOver();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetFullHealth();
    }

    Creature* SelectEnemy() const
    {
        Creature* nearest = nullptr;
        for (uint32 entry : EnemiesOfThrall)
        {
            std::vector<Creature*> enemies;
            me->GetCreatureListWithEntryInGrid(enemies, entry, 45.0f);
            for (Creature* enemy : enemies)
            {
                if (!enemy->IsAlive() || enemy->IsInEvadeMode() || enemy->HasStealthAura() || enemy->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
                    continue;

                // Everything which fights against the players or stands in his way
                if (!enemy->IsInCombat() && !enemy->IsWithinDistInMap(me, 22.0f))
                    continue;

                if (me->IsValidAttackTarget(enemy) && me->IsWithinLOSInMap(enemy) && (!nearest || me->GetDistanceOrder(enemy, nearest)))
                    nearest = enemy;
            }
        }

        return nearest;
    }

    InstanceScript* _instance;
    EventMap _events;
    EventMap _combatEvents;

private:
    void UpdateStage()
    {
        _stageActive = _instance->GetData(DATA_STAGE) == _stage;
        me->SetVisible(_stageActive);
        me->SetImmuneToNPC(!_stageActive);
        if (!_stageActive)
        {
            _escortActive = false;
            StopFighting();
            me->setActive(false);
        }
        else
        {
            _events.Reset();
            _events.ScheduleEvent(EVENT_CHECK, 1s);
        }
    }

    void MoveToStep()
    {
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_ESCORT + _step, _steps[_step].Destination);
    }

    void Check()
    {
        if (me->IsInCombat() && !IsInEncounter())
        {
            // His enemies would never return to their home as long as he keeps on fighting
            if (!IsAnyPlayerWithin(me, 100.0f))
            {
                StopFighting();
                return;
            }

            if (me->GetVictim())
                return;

            if (Creature* enemy = SelectEnemy())
            {
                Fight(enemy);
                return;
            }

            // Nobody is left whom he could attack, the tentacles of the Old God cannot be targeted
            StopFighting();
        }

        if (!_escortActive)
        {
            CheckIdle();
            return;
        }

        if (!IsAnyPlayerWithin(me, 50.0f))
            return;

        if (Creature* enemy = SelectEnemy())
        {
            Fight(enemy);
            return;
        }

        if (me->GetExactDist2d(_steps[_step].Destination) > 2.0f)
        {
            if (!me->isMoving())
                MoveToStep();
            return;
        }

        uint8 reachedStep = _step;
        if (_steps[reachedStep].Text != NO_TEXT)
            Talk(_steps[reachedStep].Text);

        if (_step + 1u < _stepCount)
        {
            ++_step;
            MoveToStep();
            EscortStepReached(reachedStep);
            return;
        }

        _escortActive = false;
        EscortStepReached(reachedStep);
        EscortFinished();
    }

    uint32 _stage;
    EscortStep const* _steps;
    uint8 _stepCount;
    uint8 _step;
    bool _stageActive;
    bool _escortActive;
};

// 54548 - Thrall
struct npc_hour_of_twilight_thrall_entrance : public ThrallAI
{
    npc_hour_of_twilight_thrall_entrance(Creature* creature) : ThrallAI(creature, STAGE_ENTRANCE), _ambushCount(0), _servitorsAttack(false) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (!me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            return true;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Talk(SAY_ARCURION_START);
        _events.ScheduleEvent(EVENT_START_ENCOUNTER, 8s);
        return true;
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_START_ENCOUNTER:
                ArcurionYells(YELL_ARCURION_DRAGON_SOUL);
                _events.ScheduleEvent(EVENT_ICE_SPIKES, 500ms);
                break;
            case EVENT_ICE_SPIKES:
                for (Creature* stalker : GetAmbushStalkers())
                    stalker->CastSpell(stalker, SPELL_ICE_SPIKE_VISUAL, true);
                if (_ambushCount == 1)
                    _events.ScheduleEvent(EVENT_LOOK_OUT, 700ms);
                _events.ScheduleEvent(EVENT_SERVITORS, 1s + 500ms);
                break;
            case EVENT_LOOK_OUT:
                Talk(SAY_ARCURION_LOOK_OUT);
                break;
            case EVENT_SERVITORS:
                SummonServitors();
                break;
            case EVENT_DIALOGUE_1:
                ArcurionYells(YELL_ARCURION_DESTROY);
                break;
            default:
                break;
        }
    }

    void EscortStepReached(uint8 step) override
    {
        if (step != EntranceStepSecondAmbush)
            return;

        PauseEscort();
        _events.ScheduleEvent(EVENT_ICE_SPIKES, 1s + 500ms);
        _events.ScheduleEvent(EVENT_DIALOGUE_1, 4s + 500ms);
    }

    void CheckIdle() override
    {
        if (!_servitorsAttack)
            return;

        for (ObjectGuid const& guid : _servitors)
            if (Creature* servitor = ObjectAccessor::GetCreature(*me, guid))
                if (servitor->IsAlive())
                {
                    if (!servitor->IsInEvadeMode() && IsAnyPlayerWithin(me, 50.0f))
                        Fight(servitor);
                    return;
                }

        _servitorsAttack = false;
        if (_ambushCount == 1)
        {
            Talk(SAY_ARCURION_AMBUSH_1);
            StartEscort(EntranceSteps);
        }
        else
            ResumeEscort();
    }

    void EscortFinished() override
    {
        _instance->SetData(DATA_STAGE, STAGE_ARCURION);
    }

private:
    void ArcurionYells(uint8 text)
    {
        // His voice can be heard long before the players reach him
        me->GetMap()->LoadGrid(4764.0f, 62.0f);
        if (Creature* arcurion = _instance->GetCreature(DATA_ARCURION))
            arcurion->AI()->Talk(text);
    }

    std::vector<Creature*> GetAmbushStalkers() const
    {
        std::vector<Creature*> stalkers;
        if (_ambushCount == 0)
            me->GetCreatureListWithEntryInGrid(stalkers, NPC_SERVITOR_STALKER_1, 100.0f);
        else
        {
            for (uint32 entry : { NPC_SERVITOR_STALKER_2, NPC_SERVITOR_STALKER_3, NPC_SERVITOR_STALKER_4 })
                if (Creature* stalker = me->FindNearestCreature(entry, 60.0f))
                    stalkers.push_back(stalker);
        }

        return stalkers;
    }

    void SummonServitors()
    {
        _servitors.clear();
        for (Creature* stalker : GetAmbushStalkers())
        {
            Position position = stalker->GetPosition();
            position.SetOrientation(stalker->GetAngle(me));
            if (Creature* servitor = stalker->SummonCreature(NPC_FROZEN_SERVITOR, position, TEMPSUMMON_DEAD_DESPAWN))
            {
                _servitors.push_back(servitor->GetGUID());
                if (Player* player = servitor->SelectNearestPlayer(60.0f))
                    servitor->EngageWithTarget(player);
            }
        }

        ++_ambushCount;
        _servitorsAttack = true;
    }

    GuidVector _servitors;
    uint8 _ambushCount;
    bool _servitorsAttack;
};

// 55779 - Thrall
struct npc_hour_of_twilight_thrall_arcurion : public ThrallAI
{
    npc_hour_of_twilight_thrall_arcurion(Creature* creature) : ThrallAI(creature, STAGE_ARCURION), _state(State::Waiting) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (_state == State::Done && me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
        {
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
            StartEscort(CanyonExitSteps);
            return true;
        }

        if (_state != State::Waiting)
            return true;

        _state = State::Escort;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Talk(SAY_ARCURION_HURRY);
        StartEscort(ArcurionSteps);
        return true;
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                _state = State::Encounter;
                _events.ScheduleEvent(EVENT_DIALOGUE_1, 2s);
                _events.ScheduleEvent(EVENT_SERVITOR, 8s);
                break;
            case ACTION_ENCOUNTER_RESET:
                if (_state == State::Done)
                    break;
                _events.CancelEvent(EVENT_DIALOGUE_1);
                _events.CancelEvent(EVENT_SERVITOR);
                me->RemoveAurasDueToSpell(SPELL_ICY_TOMB_STUN);
                me->RemoveAurasDueToSpell(SPELL_BLOODLUST);
                _state = State::Ready;
                _events.RescheduleEvent(EVENT_START_ENCOUNTER, 12s);
                break;
            case ACTION_ENCOUNTER_DONE:
                _state = State::Done;
                _events.CancelEvent(EVENT_DIALOGUE_1);
                _events.CancelEvent(EVENT_SERVITOR);
                _events.CancelEvent(EVENT_START_ENCOUNTER);
                me->RemoveAurasDueToSpell(SPELL_ICY_TOMB_STUN);
                me->setActive(true);
                if (Creature* arcurion = _instance->GetCreature(DATA_ARCURION))
                    me->GetMotionMaster()->MovePoint(0, arcurion->GetNearPosition(4.0f, arcurion->GetRelativeAngle(me)));
                _events.ScheduleEvent(EVENT_LEAVE, 6s);
                break;
            case ACTION_ICY_TOMB:
                me->InterruptNonMeleeSpells(true);
                break;
            case ACTION_ICY_TOMB_DESTROYED:
                me->RemoveAurasDueToSpell(SPELL_ICY_TOMB_STUN);
                break;
            case ACTION_BLOODLUST:
                Talk(SAY_ARCURION_BLOODLUST);
                DoCastSelf(SPELL_BLOODLUST, true);
                break;
            default:
                ThrallAI::DoAction(action);
                break;
        }
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_START_ENCOUNTER:
                if (_state != State::Ready)
                    break;
                if (IsAnyPlayerWithin(me, 35.0f))
                {
                    if (Creature* arcurion = _instance->GetCreature(DATA_ARCURION))
                        arcurion->AI()->DoAction(ACTION_START_ENCOUNTER);
                }
                // Arcurion ignores all further calls as soon as he has shown up
                _events.ScheduleEvent(EVENT_START_ENCOUNTER, 2s);
                break;
            case EVENT_SERVITOR:
                if (!me->HasAura(SPELL_ICY_TOMB_STUN))
                    if (Creature* servitor = me->FindNearestCreature(NPC_FROZEN_SERVITOR, 100.0f))
                    {
                        me->SetFacingToObject(servitor);
                        DoCast(servitor, SPELL_LAVA_BURST_SERVITOR);
                    }
                _events.ScheduleEvent(EVENT_SERVITOR, 5s);
                break;
            case EVENT_DIALOGUE_1:
                Talk(SAY_ARCURION_SURROUNDED);
                break;
            case EVENT_LEAVE:
                Talk(SAY_ARCURION_DISCOVERED);
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                break;
            default:
                break;
        }
    }

    bool IsInEncounter() const override
    {
        return _state == State::Encounter;
    }

    void EscortFinished() override
    {
        if (_state == State::Done)
        {
            _instance->SetData(DATA_STAGE, STAGE_CANYON);
            return;
        }

        _state = State::Ready;
        _events.ScheduleEvent(EVENT_START_ENCOUNTER, 2s);
    }

private:
    enum class State : uint8
    {
        Waiting,
        Escort,
        Ready,
        Encounter,
        Done
    };

    State _state;
};

// 54995 - Icy Tomb
struct npc_hour_of_twilight_icy_tomb : public NullCreatureAI
{
    npc_hour_of_twilight_icy_tomb(Creature* creature) : NullCreatureAI(creature) { }

    void InitializeAI() override
    {
        me->SetControlled(true, UNIT_STATE_ROOT);

        // The tomb is created by Thrall himself, but it has to be destroyed together with Arcurion
        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* arcurion = instance->GetCreature(DATA_ARCURION))
                if (arcurion->IsAIEnabled())
                    arcurion->AI()->JustSummoned(me);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (InstanceScript* instance = me->GetInstanceScript())
            for (uint32 type : { DATA_THRALL_ARCURION, DATA_ARCURION })
                if (Creature* creature = instance->GetCreature(type))
                    creature->AI()->DoAction(ACTION_ICY_TOMB_DESTROYED);

        me->DespawnOrUnsummon(2s);
    }
};

// 54972 - Thrall
struct npc_hour_of_twilight_thrall_canyon : public ThrallAI
{
    npc_hour_of_twilight_thrall_canyon(Creature* creature) : ThrallAI(creature, STAGE_CANYON), _ambushStep(0), _asiraDead(false), _ambushActive(false) { }

    void InitializeAI() override
    {
        ThrallAI::InitializeAI();
        // The instance has been saved after the death of Asira, but before Thrall has left
        _asiraDead = _instance->GetBossState(DATA_ASIRA_DAWNSLAYER) == DONE;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (!me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            return true;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        StartEscort(CanyonSteps);
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        // The players do not have to wait for him after the death of Arcurion
        if (_instance->GetData(DATA_STAGE) == STAGE_ARCURION && _instance->GetBossState(DATA_ARCURION) == DONE && IsAnyPlayerWithin(me, 80.0f))
            _instance->SetData(DATA_STAGE, STAGE_CANYON);

        ThrallAI::UpdateAI(diff);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                if (Creature* asira = _instance->GetCreature(DATA_ASIRA_DAWNSLAYER))
                {
                    if (!me->IsWithinDistInMap(asira, 80.0f))
                        break;

                    Fight(asira);
                    _combatEvents.RescheduleEvent(EVENT_RISING_FIRE_TOTEM, 19s);
                    _events.ScheduleEvent(EVENT_START_ENCOUNTER, 6s);
                }
                break;
            case ACTION_ENCOUNTER_RESET:
                _events.CancelEvent(EVENT_START_ENCOUNTER);
                StopFighting();
                break;
            case ACTION_ENCOUNTER_DONE:
                _asiraDead = true;
                StopFighting();
                me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                _events.Reset();
                _events.ScheduleEvent(EVENT_CHECK, 1s);
                _events.ScheduleEvent(EVENT_FAREWELL, 8s);
                break;
            default:
                ThrallAI::DoAction(action);
                break;
        }
    }

protected:
    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_ANNOUNCE_ENEMIES:
                Talk(_ambushStep == CanyonAmbushSteps[0] ? SAY_ASIRA_ENEMIES_1 : SAY_ASIRA_ENEMIES_2);
                break;
            case EVENT_LOOK_OUT:
                Talk(SAY_ASIRA_ENEMIES_4);
                break;
            case EVENT_DIALOGUE_1:
                Talk(SAY_ASIRA_DRAKES);
                _events.ScheduleEvent(EVENT_DIALOGUE_3, 10s);
                break;
            case EVENT_DIALOGUE_3:
                Talk(SAY_ASIRA_ABOVE_US);
                if (Creature* asira = _instance->GetCreature(DATA_ASIRA_DAWNSLAYER))
                    asira->AI()->DoAction(ACTION_START_ENCOUNTER);
                _events.ScheduleEvent(EVENT_DIALOGUE_4, 11s + 500ms);
                break;
            case EVENT_DIALOGUE_4:
                Talk(SAY_ASIRA_ASSASSIN);
                break;
            case EVENT_START_ENCOUNTER:
                Talk(SAY_ASIRA_AGGRO);
                break;
            case EVENT_FAREWELL:
                Talk(SAY_ASIRA_DEAD);
                if (Creature* lifeWarden = GetSlainLifeWarden())
                {
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(0, lifeWarden->GetNearPosition(5.0f, lifeWarden->GetRelativeAngle(me)));
                }
                _events.ScheduleEvent(EVENT_REVIVE_LIFE_WARDEN, 12s);
                break;
            case EVENT_REVIVE_LIFE_WARDEN:
                if (Creature* lifeWarden = GetSlainLifeWarden())
                {
                    // Any movement would interrupt the cast
                    if (me->isMoving())
                    {
                        _events.ScheduleEvent(EVENT_REVIVE_LIFE_WARDEN, 500ms);
                        break;
                    }
                    DoCast(lifeWarden, SPELL_ANCESTRAL_SPIRIT);
                }
                _events.ScheduleEvent(EVENT_DIALOGUE_2, 7s);
                break;
            case EVENT_DIALOGUE_2:
                Talk(SAY_ASIRA_FLY_AHEAD);
                _events.ScheduleEvent(EVENT_TAKE_OFF, 3s);
                break;
            case EVENT_TAKE_OFF:
                me->SetWalk(false);
                if (Creature* lifeWarden = GetSlainLifeWarden())
                {
                    me->EnterVehicle(lifeWarden);
                    lifeWarden->AI()->DoAction(ACTION_LIFE_WARDEN_LEAVE);
                }
                _events.ScheduleEvent(EVENT_LEAVE, 7s);
                break;
            case EVENT_LEAVE:
                me->ExitVehicle();
                _instance->SetData(DATA_STAGE, STAGE_WYRMREST);
                break;
            default:
                break;
        }
    }

    void EscortStepReached(uint8 step) override
    {
        for (uint8 i = 0; i < CanyonAmbushSteps.size(); ++i)
        {
            if (step != CanyonAmbushSteps[i])
                continue;

            _ambushStep = step;
            _instance->SetData(DATA_CANYON_AMBUSH, i);
            if (i < 2)
                _events.ScheduleEvent(EVENT_ANNOUNCE_ENEMIES, 2s);
        }
    }

    void EscortFinished() override
    {
        if (_asiraDead)
            return;

        // The last group leaps down from the ledge
        _ambushActive = true;
        _instance->SetData(DATA_LEDGE_AMBUSH, 1);
        if (Creature* thug = me->FindNearestCreature(NPC_TWILIGHT_THUG, 60.0f))
            thug->AI()->Talk(YELL_THUG_DEATH);
        _events.ScheduleEvent(EVENT_LOOK_OUT, 500ms);
    }

    void CheckIdle() override
    {
        if (!_ambushActive)
            return;

        // Asira Dawnslayer appears as soon as the group from the ledge has been defeated
        if (Creature* enemy = SelectEnemy())
            Fight(enemy);
        else if (!_instance->GetData(DATA_LEDGE_AMBUSH))
        {
            _ambushActive = false;
            if (!_asiraDead)
                _events.ScheduleEvent(EVENT_DIALOGUE_1, 6s);
        }
    }

private:
    Creature* GetSlainLifeWarden() const
    {
        return me->FindNearestCreature(NPC_LIFE_WARDEN_SLAIN, 100.0f);
    }

    uint8 _ambushStep;
    bool _asiraDead;
    bool _ambushActive;
};

// 54634 - Thrall
struct npc_hour_of_twilight_thrall_wyrmrest : public ThrallAI
{
    npc_hour_of_twilight_thrall_wyrmrest(Creature* creature) : ThrallAI(creature, STAGE_WYRMREST) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (!me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            return true;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        for (uint32 entry : { NPC_EARTHCALLER_TORUNSCAR, NPC_TAWN_WINTERBLUFF, NPC_HARGOTH_DIMBLAZE, NPC_STORMCALLER_JALARA })
            if (Creature* companion = me->FindNearestCreature(entry, 60.0f))
                companion->AI()->SetGUID(me->GetGUID(), 0);

        StartEscort(WyrmrestSteps);
        return true;
    }

protected:
    void EscortStepReached(uint8 /*step*/) override
    {
        // The faceless ones emerge from the blood of the Old God as soon as Thrall comes close to them
        bool emerged = false;
        for (uint32 entry : { NPC_FACELESS_BRUTE, NPC_FACELESS_SHADOW_WEAVER, NPC_SHADOW_BORER })
        {
            std::vector<Creature*> faceless;
            me->GetCreatureListWithEntryInGrid(faceless, entry, 30.0f);
            for (Creature* creature : faceless)
            {
                if (!creature->IsAlive() || !creature->IsAIEnabled())
                    continue;

                emerged = emerged || !creature->IsVisible();
                creature->AI()->DoAction(ACTION_EMERGE);
            }
        }

        if (emerged)
            Talk(EMOTE_OLD_GOD_SPAWN);
    }

    void EscortFinished() override
    {
        _instance->SetData(DATA_STAGE, STAGE_BENEDICTUS);
    }
};

// 54663 - Earthcaller Torunscar
// 54664 - Tawn Winterbluff
// 54665 - Hargoth Dimblaze
// 54666 - Stormcaller Jalara
struct npc_hour_of_twilight_earthen_ring : public ScriptedAI
{
    npc_hour_of_twilight_earthen_ring(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        // Their faction is not friendly towards players without a reputation
        me->SetImmuneToPC(true);
        ScriptedAI::InitializeAI();
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _thrallGUID = guid;
        FollowThrall();
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_thrallGUID.IsEmpty())
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        me->CombatStop(true);
        FollowThrall();
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void FollowThrall()
    {
        Unit* thrall = ObjectAccessor::GetUnit(*me, _thrallGUID);
        if (!thrall)
            return;

        float angle = float(M_PI) * (0.6f + 0.25f * float(me->GetEntry() - NPC_EARTHCALLER_TORUNSCAR));
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(thrall, 5.0f, angle);
    }

    ObjectGuid _thrallGUID;
};

// 54632 - Faceless Brute
// 54633 - Faceless Shadow Weaver
// 54686 - Shadow Borer
struct npc_hour_of_twilight_faceless : public ScriptedAI
{
    npc_hour_of_twilight_faceless(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetVisible(false);
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_EMERGE || me->GetReactState() != REACT_PASSIVE)
            return;

        me->SetVisible(true);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToAll(false);
        me->SetReactState(REACT_AGGRESSIVE);
        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* thrall = instance->GetCreature(DATA_THRALL_WYRMREST))
                AttackStart(thrall);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        switch (me->GetEntry())
        {
            case NPC_FACELESS_BRUTE:
                _events.ScheduleEvent(EVENT_FACELESS_SPELL_1, 10s, 14s);
                break;
            case NPC_FACELESS_SHADOW_WEAVER:
                _events.ScheduleEvent(EVENT_FACELESS_SPELL_1, 4s, 8s);
                _events.ScheduleEvent(EVENT_FACELESS_SPELL_2, 2s, 4s);
                break;
            case NPC_SHADOW_BORER:
                _events.ScheduleEvent(EVENT_FACELESS_SPELL_1, 3s, 6s);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        switch (_events.ExecuteEvent())
        {
            case EVENT_FACELESS_SPELL_1:
                switch (me->GetEntry())
                {
                    case NPC_FACELESS_BRUTE:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.0f, true))
                            DoCast(target, SPELL_SQUEEZE_LIFELESS);
                        _events.Repeat(30s, 35s);
                        break;
                    case NPC_FACELESS_SHADOW_WEAVER:
                        DoCastAOE(SPELL_SHADOW_BOLT_VOLLEY);
                        _events.Repeat(12s, 16s);
                        break;
                    default:
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50.0f, true))
                            DoCast(target, SPELL_SHADOW_BORE);
                        _events.Repeat(12s, 16s);
                        break;
                }
                break;
            case EVENT_FACELESS_SPELL_2:
                DoCastVictim(SPELL_MIND_FLAY);
                _events.Repeat(8s, 12s);
                break;
            default:
                break;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 54971 - Thrall
struct npc_hour_of_twilight_thrall_benedictus : public ThrallAI
{
    npc_hour_of_twilight_thrall_benedictus(Creature* creature) : ThrallAI(creature, STAGE_BENEDICTUS), _started(false), _dialogueDone(false) { }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                _events.ScheduleEvent(EVENT_PURIFY_SPIRIT, 5s);
                break;
            case ACTION_ENCOUNTER_RESET:
                CancelHelp();
                _started = false;
                break;
            case ACTION_ENCOUNTER_DONE:
                CancelHelp();
                break;
            case ACTION_PURIFYING_LIGHT:
                // Helping the players is more important than Lava Burst
                me->InterruptNonMeleeSpells(false, SPELL_LAVA_BURST_BENEDICTUS);
                _events.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 3s);
                break;
            case ACTION_WAVE_OF_VIRTUE:
                me->InterruptNonMeleeSpells(false, SPELL_LAVA_BURST_BENEDICTUS);
                _events.ScheduleEvent(EVENT_WATER_SHELL, 1ms);
                break;
            case ACTION_TWILIGHT_EPIPHANY:
                me->InterruptNonMeleeSpells(true);
                CancelHelp();
                break;
            default:
                ThrallAI::DoAction(action);
                break;
        }
    }

protected:
    void CheckIdle() override
    {
        if (_started || _instance->GetBossState(DATA_ARCHBISHOP_BENEDICTUS) == DONE)
            return;

        Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS);
        if (!benedictus || !benedictus->IsAlive() || benedictus->IsInEvadeMode())
            return;

        if (!_greetingDone && IsAnyPlayerWithin(me, 90.0f))
        {
            _greetingDone = true;
            benedictus->AI()->Talk(SAY_ARCHBISHOP_GET_INSIDE);
        }

        if (!IsAnyPlayerWithin(me, 30.0f))
            return;

        _started = true;
        _events.ScheduleEvent(_dialogueDone ? EVENT_DIALOGUE_4 : EVENT_DIALOGUE_1, 4s);
    }

    bool IsInEncounter() const override
    {
        return _instance->GetBossState(DATA_ARCHBISHOP_BENEDICTUS) == IN_PROGRESS;
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_DIALOGUE_1:
                _dialogueDone = true;
                if (Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
                    benedictus->AI()->Talk(SAY_ARCHBISHOP_DRAGON_SOUL);
                _events.ScheduleEvent(EVENT_DIALOGUE_2, 6s);
                break;
            case EVENT_DIALOGUE_2:
                Talk(SAY_BENEDICTUS_REFUSE);
                _events.ScheduleEvent(EVENT_DIALOGUE_5, 6s);
                break;
            case EVENT_DIALOGUE_5:
                if (Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
                    benedictus->AI()->Talk(SAY_ARCHBISHOP_THIS_WAY);
                _events.ScheduleEvent(EVENT_DIALOGUE_3, 11s + 500ms);
                break;
            case EVENT_DIALOGUE_3:
                Talk(SAY_BENEDICTUS_BETRAYAL);
                _events.ScheduleEvent(EVENT_DIALOGUE_6, 8s + 500ms);
                break;
            case EVENT_DIALOGUE_6:
                if (Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
                    benedictus->AI()->Talk(SAY_ARCHBISHOP_POWER);
                _events.ScheduleEvent(EVENT_DIALOGUE_7, 10s);
                break;
            case EVENT_DIALOGUE_7:
                if (Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
                    benedictus->AI()->Talk(SAY_ARCHBISHOP_MASTERS);
                _events.ScheduleEvent(EVENT_DIALOGUE_4, 9s + 500ms);
                break;
            case EVENT_DIALOGUE_4:
                if (Creature* benedictus = _instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
                    benedictus->AI()->DoAction(ACTION_START_ENCOUNTER);
                break;
            case EVENT_CHAIN_LIGHTNING:
                // Destroys up to two of the three orbs
                if (Creature* orb = me->FindNearestCreature(NPC_PURIFYING_LIGHT, 100.0f))
                    DoCast(orb, SPELL_CHAIN_LIGHTNING);
                break;
            case EVENT_WATER_SHELL:
                DoCastSelf(SPELL_WATER_SHELL_SUMMON, true);
                break;
            case EVENT_PURIFY_SPIRIT:
                for (MapReference const& ref : me->GetMap()->GetPlayers())
                {
                    Player* player = ref.GetSource();
                    if (player && player->IsAlive() && player->HasAura(SPELL_RIGHTEOUS_SHEAR) && player->IsWithinDistInMap(me, 40.0f))
                    {
                        DoCast(player, SPELL_PURIFY_SPIRIT);
                        break;
                    }
                }
                _events.ScheduleEvent(EVENT_PURIFY_SPIRIT, 8s);
                break;
            default:
                break;
        }
    }

private:
    void CancelHelp()
    {
        _events.CancelEvent(EVENT_PURIFY_SPIRIT);
        _events.CancelEvent(EVENT_CHAIN_LIGHTNING);
        _events.CancelEvent(EVENT_WATER_SHELL);
    }

    bool _started;
    bool _dialogueDone;
    bool _greetingDone = false;
};

// 55474 - Rising Fire Totem
struct npc_hour_of_twilight_rising_fire_totem : public NullCreatureAI
{
    npc_hour_of_twilight_rising_fire_totem(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            me->SetFaction(summoner->GetFaction());

        me->CastSpell(me, SPELL_RISING_FIRE, true);
    }
};

// 55415 - Life Warden
struct npc_hour_of_twilight_life_warden_slain : public ScriptedAI
{
    npc_hour_of_twilight_life_warden_slain(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        if (InstanceScript* instance = me->GetInstanceScript())
            if (instance->GetBossState(DATA_ASIRA_DAWNSLAYER) == DONE)
                me->SetVisible(false);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_LIFE_WARDEN_ARRIVE:
                me->setActive(true);
                me->SetCanFly(true);
                me->SetDisableGravity(true);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_DRAKE_ARRIVAL, SlainDrakeArrivalPosition, false, 25.0f);
                break;
            case ACTION_LIFE_WARDEN_FALL:
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveJump(SlainDrakeFallPosition, 12.0f, 1.0f, POINT_DRAKE_FALL);
                break;
            case ACTION_LIFE_WARDEN_LEAVE:
            {
                Position const path[] =
                {
                    { me->GetPositionX() - 15.0f, me->GetPositionY() - 5.0f, me->GetPositionZ() + 25.0f },
                    { 4190.0f, 520.0f, 95.0f },
                    { 4060.0f, 480.0f, 115.0f }
                };
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveSmoothPath(POINT_DRAKE_LANDING, path, std::size(path), false, true, 18.0f);
                me->DespawnOrUnsummon(12s, 7 * 24h);
                break;
            }
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_DRAKE_ARRIVAL)
            me->GetMotionMaster()->MoveCirclePath(SlainDrakeArrivalPosition.GetPositionX() + 12.0f, SlainDrakeArrivalPosition.GetPositionY(), SlainDrakeArrivalPosition.GetPositionZ(), 12.0f, true, 12, 14.0f);
        else if (type == EFFECT_MOTION_TYPE && pointId == POINT_DRAKE_FALL)
            SetDead(true);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_ANCESTRAL_SPIRIT)
            SetDead(false);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    // He is only revived a moment later, his corpse must not disappear
    void SetDead(bool apply)
    {
        me->SetCanFly(!apply);
        me->SetDisableGravity(!apply);
        me->SetAnimTier(apply ? AnimTier::Ground : AnimTier::Fly);
        me->SetStandState(apply ? UNIT_STAND_STATE_DEAD : UNIT_STAND_STATE_STAND);
        if (apply)
            me->SetFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
        else
            me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
    }
};

// 55549 - Life Warden
struct npc_hour_of_twilight_life_warden : public ScriptedAI
{
    npc_hour_of_twilight_life_warden(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _asiraWasAlive(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetVisible(false);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        _events.ScheduleEvent(EVENT_CHECK_ASIRA, 1s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!apply || !passenger->IsPlayer())
            return;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->setActive(true);
        _passengerGUID = passenger->GetGUID();
        _events.ScheduleEvent(EVENT_TAKE_OFF, 1s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        // The id of a finished chase is the guid of its target, not a point
        if (type == CHASE_MOTION_TYPE)
            return;

        if (pointId != POINT_DRAKE_LANDING)
            return;

        // The players are thrown off above the Path of the Titans
        if (Player* player = ObjectAccessor::GetPlayer(*me, _passengerGUID))
            if (player->IsOnVehicle(me))
                player->CastSpell(player, SPELL_PARACHUTE, true);

        if (Vehicle* vehicle = me->GetVehicleKit())
            vehicle->RemoveAllPassengers();

        for (ObjectGuid const& guid : _twilightDrakes)
            if (Creature* drake = ObjectAccessor::GetCreature(*me, guid))
            {
                drake->UpdateSpeed(MOVE_RUN);
                drake->UpdateSpeed(MOVE_FLIGHT);
                drake->AI()->EnterEvadeMode();
            }

        // Return to the canyon for those who still have to come
        me->DespawnOrUnsummon(2s, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        switch (_events.ExecuteEvent())
        {
            case EVENT_CHECK_ASIRA:
                CheckAsira();
                break;
            case EVENT_ARRIVED:
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                break;
            case EVENT_TAKE_OFF:
            {
                Position const path[] =
                {
                    { me->GetPositionX() - 20.0f, me->GetPositionY(), me->GetPositionZ() + 45.0f },
                    { 4190.0f, 520.0f, 95.0f },
                    { 4060.0f, 480.0f, 115.0f },
                    { 4030.0f, 390.0f, 105.0f },
                    { 4000.0f, 320.0f, 70.0f },
                    { 3956.9f, 284.9f, 44.0f }
                };
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveSmoothPath(POINT_DRAKE_LANDING, path, std::size(path), false, true, 18.0f);
                _events.ScheduleEvent(EVENT_LOOK_THERE, 11s);
                _events.ScheduleEvent(EVENT_TWILIGHT_DRAKES, 15s);
                break;
            }
            case EVENT_LOOK_THERE:
                if (Player* player = ObjectAccessor::GetPlayer(*me, _passengerGUID))
                    Talk(WHISPER_LOOK_THERE, player);
                break;
            case EVENT_TWILIGHT_DRAKES:
                AttractTwilightDrakes();
                break;
            default:
                break;
        }
    }

private:
    // The drakes arrive after the death of Asira Dawnslayer
    void CheckAsira()
    {
        if (_instance->GetBossState(DATA_ASIRA_DAWNSLAYER) != DONE)
        {
            _asiraWasAlive = true;
            _events.ScheduleEvent(EVENT_CHECK_ASIRA, 2s);
            return;
        }

        // Thrall announces them before he leaves
        if (_asiraWasAlive)
        {
            _asiraWasAlive = false;
            _events.ScheduleEvent(EVENT_CHECK_ASIRA, 44s);
            return;
        }

        Position const destination = me->GetHomePosition();
        me->NearTeleportTo(destination.GetPositionX() - 45.0f, destination.GetPositionY() + 10.0f, destination.GetPositionZ() + 65.0f, destination.GetOrientation());
        me->SetVisible(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_DRAKE_ARRIVAL, destination, false, 20.0f);
        _events.ScheduleEvent(EVENT_ARRIVED, 5s);
    }

    void AttractTwilightDrakes()
    {
        std::vector<Creature*> drakes;
        me->GetCreatureListWithEntryInGrid(drakes, NPC_TWILIGHT_DRAKE, 200.0f);
        Trinity::Containers::EraseIf(drakes, [](Creature const* drake) { return !drake->IsAlive() || drake->IsInCombat(); });
        Trinity::Containers::RandomResize(drakes, 2);
        for (std::size_t i = 0; i < drakes.size(); ++i)
        {
            // Those which pursue somebody else are not called again
            if (drakes[i]->GetMotionMaster()->GetCurrentMovementGeneratorType() == FOLLOW_MOTION_TYPE)
                continue;

            _twilightDrakes.push_back(drakes[i]->GetGUID());
            drakes[i]->AI()->Talk(YELL_DRAKE_DEATH);
            drakes[i]->SetCanFly(true);
            drakes[i]->SetDisableGravity(true);
            drakes[i]->SetSpeedRate(MOVE_RUN, 3.0f);
            drakes[i]->SetSpeedRate(MOVE_FLIGHT, 3.0f);
            drakes[i]->GetMotionMaster()->MoveFollow(me, 6.0f, i ? float(M_PI) * 0.75f : float(M_PI) * 1.25f);
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    ObjectGuid _passengerGUID;
    GuidVector _twilightDrakes;
    bool _asiraWasAlive;
};

// 210026 - Portal
struct go_hour_of_twilight_portal : public GameObjectAI
{
    go_hour_of_twilight_portal(GameObject* gameObject) : GameObjectAI(gameObject), _instance(gameObject->GetInstanceScript()) { }

    bool GossipHello(Player* player) override
    {
        if (_instance->GetData(DATA_STAGE) == STAGE_BENEDICTUS)
            player->CastSpell(player, SPELL_TELEPORT_BENEDICTUS, true);
        else if (_instance->GetBossState(DATA_ASIRA_DAWNSLAYER) == DONE)
            player->CastSpell(player, SPELL_TELEPORT_ASIRA_DEAD, true);
        else if (_instance->GetBossState(DATA_ARCURION) == DONE)
            player->CastSpell(player, SPELL_TELEPORT_ARCURION_DEAD, true);
        return true;
    }

private:
    InstanceScript* _instance;
};
}

void AddSC_hour_of_twilight()
{
    using namespace HourOfTwilight;
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_thrall_entrance);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_thrall_arcurion);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_icy_tomb);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_thrall_canyon);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_thrall_wyrmrest);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_earthen_ring);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_faceless);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_thrall_benedictus);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_rising_fire_totem);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_life_warden_slain);
    RegisterHourOfTwilightCreatureAI(npc_hour_of_twilight_life_warden);
    RegisterGameObjectAI(go_hour_of_twilight_portal);
}
