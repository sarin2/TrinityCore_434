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

#include "CreatureGroups.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "ThreatManager.h"
#include "ruins_of_ahnqiraj.h"

namespace RuinsOfAhnQiraj::Rajaxx
{
enum Yells
{
    SAY_ANDOROV_INTRO         = 0,   // Before for the first wave
    SAY_ANDOROV_ATTACK        = 1,   // Beginning the event
    SAY_ANDOROV_LIED          = 2,
    SAY_ANDOROV_INCOMING      = 3,   // The first wave
    SAY_ANDOROV_ENGAGE        = 4,
    SAY_ANDOROV_VICTORY       = 5,
    SAY_ANDOROV_LEAVE         = 6,

    SAY_WAVE3                 = 0,
    SAY_WAVE4                 = 1,
    SAY_WAVE5                 = 2,
    SAY_WAVE6                 = 3,
    SAY_WAVE7                 = 4,
    SAY_INTRO                 = 5,
    SAY_UNK1                  = 6,
    SAY_UNK2                  = 7,
    SAY_UNK3                  = 8,
    SAY_DEATH                 = 9,
    SAY_CHANGEAGGRO           = 10,
    SAY_KILLS_ANDOROV         = 11,
    SAY_COMPLETE_QUEST        = 12    // Yell when realm complete quest 8743 for world event
};

enum Spells
{
    SPELL_DISARM            = 6713,
    SPELL_FRENZY            = 8269,
    SPELL_THUNDERCRASH      = 25599,

    // Lieutenant General Andorov
    SPELL_AURA_OF_COMMAND   = 25516,
    SPELL_BASH              = 25515,
    SPELL_STRIKE            = 22591,

    // Kaldorei Elite
    SPELL_CLEAVE            = 26350,
    SPELL_MORTAL_STRIKE     = 16856
};

enum Events
{
    EVENT_DISARM            = 1,        // 03:58:27, 03:58:49
    EVENT_THUNDERCRASH      = 2,        // 03:58:29, 03:58:50
    EVENT_CHANGE_AGGRO      = 3,

    // Lieutenant General Andorov
    EVENT_AURA_OF_COMMAND   = 1,
    EVENT_BASH,
    EVENT_STRIKE,

    EVENT_ANDOROV_LIED,
    EVENT_ANDOROV_INTRO,
    EVENT_ANDOROV_INCOMING,
    EVENT_ANDOROV_LEAVE,

    // Kaldorei Elite
    EVENT_CLEAVE            = 1,
    EVENT_MORTAL_STRIKE
};

enum AndorovMisc
{
    GOSSIP_MENU_ANDOROV_START   = 6629,
    PATH_ANDOROV_ARRIVAL        = 1547100,
    PATH_ANDOROV_DEPARTURE      = 1547101
};

Position const AndorovWaitingPosition = { -8877.0f, 1651.0f, 21.39f, 4.4f };
Position const AndorovBattlePosition = { -8940.0f, 1551.0f, 21.54f, 3.08f };

class boss_rajaxx : public CreatureScript
{
    public:
        boss_rajaxx() : CreatureScript("boss_rajaxx") { }

        struct boss_rajaxxAI : public BossAI
        {
            boss_rajaxxAI(Creature* creature) : BossAI(creature, DATA_RAJAXX)
            {
                Initialize();
            }

            void Initialize()
            {
                enraged = false;
            }

            void Reset() override
            {
                _Reset();
                Initialize();
                events.ScheduleEvent(EVENT_DISARM, 10000);
                events.ScheduleEvent(EVENT_THUNDERCRASH, 12000);
                events.ScheduleEvent(EVENT_CHANGE_AGGRO, 25s, 35s);
            }

            void DamageTaken(Unit* /*attacker*/, uint32& damage) override
            {
                if (!enraged && damage < me->GetHealth() && me->HealthBelowPctDamaged(30, damage))
                {
                    enraged = true;
                    DoCast(me, SPELL_FRENZY, true);
                }
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() == TYPEID_PLAYER || victim->GetEntry() == NPC_ANDOROV)
                    Talk(SAY_KILLS_ANDOROV);
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();
                Talk(SAY_DEATH);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_DISARM:
                            DoCastVictim(SPELL_DISARM);
                            events.ScheduleEvent(EVENT_DISARM, 22000);
                            break;
                        case EVENT_THUNDERCRASH:
                            DoCast(me, SPELL_THUNDERCRASH);
                            events.ScheduleEvent(EVENT_THUNDERCRASH, 21000);
                            break;
                        case EVENT_CHANGE_AGGRO:
                            if (me->GetThreatManager().GetThreatListSize() > 1)
                            {
                                Talk(SAY_CHANGEAGGRO, me->GetVictim());
                                me->GetThreatManager().ModifyThreatByPercent(me->GetVictim(), -100);
                            }
                            events.Repeat(25s, 35s);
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
                bool enraged;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new boss_rajaxxAI(creature);
        }
};

struct npc_lieutenant_general_andorov : public ScriptedAI
{
    npc_lieutenant_general_andorov(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _isReady(false), _hasEngaged(false) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustAppeared() override
    {
        me->GetMotionMaster()->MovePath(PATH_ANDOROV_ARRIVAL, false);
    }

    void WaypointPathEnded(uint32 /*nodeId*/, uint32 pathId) override
    {
        if (pathId == PATH_ANDOROV_DEPARTURE)
        {
            me->GetMap()->SpawnGroupDespawn(SPAWN_GROUP_ANDOROV);
            return;
        }

        me->GetMotionMaster()->MoveIdle();
        me->SetHomePosition(AndorovWaitingPosition);
        _isReady = true;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (!_hasEngaged)
        {
            _hasEngaged = true;
            Talk(SAY_ANDOROV_ENGAGE);
        }

        me->SetHomePosition(AndorovBattlePosition); // it has been moved to the place where the enemy met him
        _events.ScheduleEvent(EVENT_AURA_OF_COMMAND, 1s);
        _events.ScheduleEvent(EVENT_STRIKE, 5s, 8s);
        _events.ScheduleEvent(EVENT_BASH, 8s, 12s);
    }

    // He holds his ground between two waves
    void EnterEvadeMode(EvadeReason why) override
    {
        if (_instance->GetBossState(DATA_RAJAXX) != IN_PROGRESS)
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        if (!_EnterEvadeMode(why))
            return;

        Reset();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(0, me->GetHomePosition());
    }

    void JustReachedHome() override
    {
        // The way home ends at once for a stunned creature
        if (me->GetExactDist(me->GetHomePosition()) > 5.0f)
            me->GetMotionMaster()->MovePoint(0, me->GetHomePosition());
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        _sceneEvents.Reset();
    }

    bool GossipHello(Player* player) override
    {
        if (!IsReady())
            return false;

        player->PrepareGossipMenu(me, GOSSIP_MENU_ANDOROV_START, true);
        player->SendPreparedGossip(me);
        return true;
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_ANDOROV_START)
            return false;

        CloseGossipMenuFor(player);
        if (IsReady())
        {
            Talk(SAY_ANDOROV_ATTACK);
            PrepareForBattle();
            _instance->SetData(DATA_RAJAXX_EVENT, RAJAXX_EVENT_TALK);
            _sceneEvents.ScheduleEvent(EVENT_ANDOROV_LIED, 3500ms);
            _sceneEvents.ScheduleEvent(EVENT_ANDOROV_INTRO, 21400ms);
            _sceneEvents.ScheduleEvent(EVENT_ANDOROV_INCOMING, 31s);
        }
        return true;
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ANDOROV_FIGHT:
                if (_sceneEvents.Empty())
                    Talk(SAY_ANDOROV_ATTACK);
                PrepareForBattle();
                break;
            case ACTION_ANDOROV_RETURN:
                _sceneEvents.Reset();
                _hasEngaged = false;
                _isReady = true;
                me->SetHomePosition(AndorovWaitingPosition);
                EnterEvadeMode(EVADE_REASON_OTHER);
                break;
            case ACTION_ANDOROV_VICTORY:
                _sceneEvents.Reset();
                Talk(SAY_ANDOROV_VICTORY);
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_VENDOR);
                EnterEvadeMode(EVADE_REASON_OTHER);
                _sceneEvents.ScheduleEvent(EVENT_ANDOROV_LEAVE, 2min);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _sceneEvents.Update(diff);
        while (uint32 eventId = _sceneEvents.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ANDOROV_LIED:
                    Talk(SAY_ANDOROV_LIED);
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(0, AndorovBattlePosition);
                    break;
                case EVENT_ANDOROV_INTRO:
                    Talk(SAY_ANDOROV_INTRO);
                    break;
                case EVENT_ANDOROV_INCOMING:
                    Talk(SAY_ANDOROV_INCOMING);
                    _instance->SetData(DATA_RAJAXX_EVENT, RAJAXX_EVENT_WAVES);
                    break;
                case EVENT_ANDOROV_LEAVE:
                    Talk(SAY_ANDOROV_LEAVE);
                    me->SetUInt32Value(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
                    me->GetMotionMaster()->MovePath(PATH_ANDOROV_DEPARTURE, false);
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        switch (_events.ExecuteEvent())
        {
            case EVENT_AURA_OF_COMMAND:
                DoCast(me, SPELL_AURA_OF_COMMAND);
                _events.Repeat(30s);
                break;
            case EVENT_BASH:
                DoCastVictim(SPELL_BASH);
                _events.Repeat(12s, 18s);
                break;
            case EVENT_STRIKE:
                DoCastVictim(SPELL_STRIKE);
                _events.Repeat(6s, 9s);
                break;
            default:
                break;
        }

        DoMeleeAttackIfReady();
    }

private:
    bool IsReady() const
    {
        return _isReady && _instance->GetBossState(DATA_RAJAXX) == NOT_STARTED;
    }

    void PrepareForBattle()
    {
        _sceneEvents.Reset();
        _isReady = false;
        me->GetMotionMaster()->MoveIdle();
        me->SetHomePosition(AndorovBattlePosition);
    }

    InstanceScript* _instance;
    EventMap _events;
    EventMap _sceneEvents;
    bool _isReady;
    bool _hasEngaged;
};

struct npc_kaldorei_elite : public ScriptedAI
{
    npc_kaldorei_elite(Creature* creature) : ScriptedAI(creature), _catchUpTimer(0) { }

    void Reset() override
    {
        _events.Reset();
    }

    // He fell and returns while Andorov is already in front of the hall
    void JustAppeared() override
    {
        if (Creature* andorov = GetAndorov())
            if (!me->IsWithinDist(andorov, 30.0f))
                me->GetMotionMaster()->MovePath(PATH_ANDOROV_ARRIVAL, false);
    }

    void WaypointPathEnded(uint32 /*nodeId*/, uint32 /*pathId*/) override
    {
        me->GetMotionMaster()->MoveIdle();
    }

    // They stay with their leader
    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_EnterEvadeMode(why))
            return;

        Reset();
        me->GetMotionMaster()->Clear();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_CLEAVE, 4s, 8s);
        _events.ScheduleEvent(EVENT_MORTAL_STRIKE, 6s, 12s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            CatchUpWithAndorov(diff);
            return;
        }

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        switch (_events.ExecuteEvent())
        {
            case EVENT_CLEAVE:
                DoCastVictim(SPELL_CLEAVE);
                _events.Repeat(7s, 11s);
                break;
            case EVENT_MORTAL_STRIKE:
                DoCastVictim(SPELL_MORTAL_STRIKE);
                _events.Repeat(10s, 14s);
                break;
            default:
                break;
        }

        DoMeleeAttackIfReady();
    }

private:
    // The formation stops as soon as its leader stops, whoever is far behind has to walk on
    void CatchUpWithAndorov(uint32 diff)
    {
        _catchUpTimer += diff;
        if (_catchUpTimer < 2000)
            return;

        _catchUpTimer = 0;

        MovementGeneratorType const movement = me->GetMotionMaster()->GetCurrentMovementGeneratorType();
        if (me->IsInEvadeMode() || movement == WAYPOINT_MOTION_TYPE || movement == FOLLOW_MOTION_TYPE)
            return;

        if (Creature* andorov = GetAndorov())
            if (andorov->movespline->Finalized() && !me->IsWithinDist(andorov, 15.0f))
                me->GetMotionMaster()->MoveFollow(andorov, 3.0f, frand(float(M_PI) * 0.75f, float(M_PI) * 1.25f));
    }

    Creature* GetAndorov() const
    {
        CreatureGroup* formation = me->GetFormation();
        Creature* andorov = formation ? formation->getLeader() : nullptr;
        return andorov && andorov != me && andorov->IsAlive() ? andorov : nullptr;
    }

    EventMap _events;
    uint32 _catchUpTimer;
};

// 25471 - Attack Order
class spell_captain_tuubid_attack_order : public AuraScript
{
    std::vector<Creature*> GetSoldiers() const
    {
        std::vector<Creature*> soldiers, needlers;
        GetTarget()->GetCreatureListWithEntryInGrid(soldiers, NPC_QIRAJI_WARRIOR, 100.0f);
        GetTarget()->GetCreatureListWithEntryInGrid(needlers, NPC_SWARMGUARD_NEEDLER, 100.0f);
        soldiers.insert(soldiers.end(), needlers.begin(), needlers.end());
        return soldiers;
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (Creature* soldier : GetSoldiers())
            if (soldier->IsAlive() && soldier->IsInCombatWith(GetTarget()))
            {
                soldier->GetThreatManager().AddThreat(GetTarget(), 0.0f, nullptr, true, true);
                soldier->GetThreatManager().FixateTarget(GetTarget());
            }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        for (Creature* soldier : GetSoldiers())
            if (soldier->GetThreatManager().GetFixateTarget() == GetTarget())
                soldier->GetThreatManager().ClearFixate();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_captain_tuubid_attack_order::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_captain_tuubid_attack_order::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 25425 - Shockwave
class spell_captain_xurrem_shockwave : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_2].TriggerSpell });
    }

    // The triggered spell only targets its caster, the victims have to cast it and not the boss
    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleDisarm(SpellEffIndex effIndex)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), GetSpellInfo()->Effects[effIndex].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_captain_xurrem_shockwave::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget.Register(&spell_captain_xurrem_shockwave::HandleDisarm, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_rajaxx()
{
    using namespace RuinsOfAhnQiraj;
    using namespace RuinsOfAhnQiraj::Rajaxx;
    new boss_rajaxx();
    RegisterRuinsOfAhnQirajCreatureAI(npc_lieutenant_general_andorov);
    RegisterRuinsOfAhnQirajCreatureAI(npc_kaldorei_elite);
    RegisterSpellScript(spell_captain_tuubid_attack_order);
    RegisterSpellScript(spell_captain_xurrem_shockwave);
}
