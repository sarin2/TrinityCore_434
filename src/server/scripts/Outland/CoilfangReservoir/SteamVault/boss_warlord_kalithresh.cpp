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
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "steam_vault.h"

namespace SteamVault::WarlordKalithresh
{
enum Yells
{
    SAY_INTRO                   = 0,
    SAY_REGEN                   = 1,
    SAY_AGGRO                   = 2,
    SAY_SLAY                    = 3,
    SAY_DEATH                   = 4,
    EMOTE_DISTILLER             = 5
};

enum Spells
{
    SPELL_SPELL_REFLECTION      = 31534,
    SPELL_IMPALE                = 39061,
    SPELL_HEAD_CRACK            = 16172,
    SPELL_WARLORDS_RAGE         = 37081,    // channelled by the boss, triggers 36453 after 12 seconds

    // Naga Distiller
    SPELL_WARLORDS_RAGE_NAGA    = 31543,
    SPELL_WARLORDS_RAGE_GROWING = 37076
};

enum Events
{
    // Abilities, they wait while he uses a distiller
    EVENT_IMPALE                = 1,
    EVENT_HEAD_CRACK,

    // Warlord's Rage
    EVENT_WARLORDS_RAGE,
    EVENT_START_CHANNEL,
    EVENT_END_CHANNEL,

    // Its time goes on while he uses a distiller
    EVENT_SPELL_REFLECTION
};

enum Misc
{
    ACTION_START_DISTILLER      = 1,
    ACTION_STOP_DISTILLER,
    ACTION_DISTILLER_DESTROYED,

    POINT_DISTILLER             = 1
};

class npc_naga_distiller : public CreatureScript
{
public:
    npc_naga_distiller() : CreatureScript("npc_naga_distiller") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSteamVaultAI<npc_naga_distillerAI>(creature);
    }

    struct npc_naga_distillerAI : public ScriptedAI
    {
        npc_naga_distillerAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript())
        {
            me->SetReactState(REACT_PASSIVE);
        }

        void Reset() override
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        }

        // Can be attacked only while the Warlord uses it
        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_START_DISTILLER:
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
                    DoCastSelf(SPELL_WARLORDS_RAGE_NAGA, true);
                    break;
                case ACTION_STOP_DISTILLER:
                    if (me->IsEngaged())
                        EnterEvadeMode();
                    else
                    {
                        me->InterruptNonMeleeSpells(true);
                        Reset();
                    }
                    break;
                default:
                    break;
            }
        }

        void JustDied(Unit* /*killer*/) override
        {
            if (Creature* kalithresh = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_WARLORD_KALITHRESH)))
                if (kalithresh->IsAIEnabled())
                    kalithresh->AI()->DoAction(ACTION_DISTILLER_DESTROYED);
        }

        void UpdateAI(uint32 /*diff*/) override
        {
            UpdateVictim();
        }

    private:
        InstanceScript* _instance;
    };
};

class boss_warlord_kalithresh : public CreatureScript
{
public:
    boss_warlord_kalithresh() : CreatureScript("boss_warlord_kalithresh") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSteamVaultAI<boss_warlord_kalithreshAI>(creature);
    }

    struct boss_warlord_kalithreshAI : public BossAI
    {
        boss_warlord_kalithreshAI(Creature* creature) : BossAI(creature, DATA_WARLORD_KALITHRESH), _introDone(false) { }

        void Reset() override
        {
            _Reset();
            StopRage();
            _rageEvents.Reset();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!_introDone && who->GetTypeId() == TYPEID_PLAYER && !who->ToPlayer()->IsGameMaster() && me->IsAlive() && me->IsWithinDistInMap(who, 50.0f))
            {
                _introDone = true;
                Talk(SAY_INTRO);
            }

            BossAI::MoveInLineOfSight(who);
        }

        void JustEngagedWith(Unit* who) override
        {
            _introDone = true;
            Talk(SAY_AGGRO);
            BossAI::JustEngagedWith(who);

            events.ScheduleEvent(EVENT_IMPALE, 7s, 14s);
            events.ScheduleEvent(EVENT_HEAD_CRACK, 10s, 15s);
            _rageEvents.ScheduleEvent(EVENT_WARLORDS_RAGE, 8s, 16s);
            _rageEvents.ScheduleEvent(EVENT_SPELL_REFLECTION, 18s, 22s);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(SAY_DEATH);
            _JustDied();
            StopRage();
        }

        void DoAction(int32 action) override
        {
            if (action != ACTION_DISTILLER_DESTROYED || _distillerGUID.IsEmpty() || !me->IsAlive())
                return;

            me->InterruptNonMeleeSpells(true);
            StopRage();
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type == POINT_MOTION_TYPE && pointId == POINT_DISTILLER && !_distillerGUID.IsEmpty())
                _rageEvents.RescheduleEvent(EVENT_START_CHANNEL, 1ms);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            _rageEvents.Update(diff);

            if (_distillerGUID.IsEmpty() && me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = _rageEvents.ExecuteEvent())
                ExecuteEvent(eventId);

            if (!_distillerGUID.IsEmpty())
                return;

            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                ExecuteEvent(eventId);
                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }

            DoMeleeAttackIfReady();
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_WARLORDS_RAGE:
                    // Destroyed distillers do not come back during the fight
                    if (Creature* distiller = me->FindNearestCreature(NPC_NAGA_DISTILLER, 150.0f))
                    {
                        Talk(SAY_REGEN);
                        _distillerGUID = distiller->GetGUID();
                        me->SetReactState(REACT_PASSIVE);
                        me->AttackStop();

                        Position pos;
                        distiller->GetContactPoint(me, pos.m_positionX, pos.m_positionY, pos.m_positionZ);
                        me->GetMotionMaster()->Clear();
                        me->GetMotionMaster()->MovePoint(POINT_DISTILLER, pos);

                        // In case he cannot get there
                        _rageEvents.ScheduleEvent(EVENT_START_CHANNEL, Milliseconds(3000 + uint32(me->GetExactDist(distiller) / me->GetSpeed(MOVE_RUN) * float(IN_MILLISECONDS))));
                        _rageEvents.ScheduleEvent(EVENT_WARLORDS_RAGE, 46s, 51s);
                    }
                    break;
                case EVENT_START_CHANNEL:
                    if (Creature* distiller = ObjectAccessor::GetCreature(*me, _distillerGUID))
                    {
                        me->GetMotionMaster()->Clear();
                        me->StopMoving();
                        me->SetFacingToObject(distiller);
                        Talk(EMOTE_DISTILLER);
                        DoCastSelf(SPELL_WARLORDS_RAGE);
                        distiller->AI()->DoAction(ACTION_START_DISTILLER);
                        _rageEvents.ScheduleEvent(EVENT_END_CHANNEL, 12500ms);
                    }
                    else
                        StopRage();
                    break;
                case EVENT_END_CHANNEL:
                    StopRage();
                    break;
                case EVENT_SPELL_REFLECTION:
                    if (!_distillerGUID.IsEmpty())
                    {
                        _rageEvents.Repeat(1s);
                        break;
                    }

                    DoCastSelf(SPELL_SPELL_REFLECTION);
                    _rageEvents.Repeat(26s, 34s);
                    break;
                case EVENT_IMPALE:
                    // The thrown weapon has a minimum range: targets next to him would always fail with 'too close'
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit) { return unit->GetTypeId() == TYPEID_PLAYER && me->GetExactDist(unit) >= 5.0f + me->GetMeleeRange(unit) && me->IsWithinCombatRange(unit, 30.0f); }))
                        DoCast(target, SPELL_IMPALE);
                    events.Repeat(7500ms, 12500ms);
                    break;
                case EVENT_HEAD_CRACK:
                    // The effect lasts 15 seconds, the interval is an estimate
                    DoCastVictim(SPELL_HEAD_CRACK);
                    events.Repeat(15s, 20s);
                    break;
                default:
                    break;
            }
        }

    private:
        void StopRage()
        {
            _rageEvents.CancelEvent(EVENT_START_CHANNEL);
            _rageEvents.CancelEvent(EVENT_END_CHANNEL);
            me->SetReactState(REACT_AGGRESSIVE);

            if (Creature* distiller = ObjectAccessor::GetCreature(*me, _distillerGUID))
                if (distiller->IsAlive())
                    distiller->AI()->DoAction(ACTION_STOP_DISTILLER);
            _distillerGUID.Clear();
        }

        EventMap _rageEvents;
        ObjectGuid _distillerGUID;
        bool _introDone;
    };
};

// 31543 - Warlord's Rage
class spell_kalithresh_warlords_rage_naga : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_WARLORDS_RAGE_GROWING });
    }

    // The triggered spell has neither a range nor a radius, so it finds nobody by itself
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (Unit* caster = GetCaster())
            caster->AddAura(SPELL_WARLORDS_RAGE_GROWING, GetTarget());
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(SPELL_WARLORDS_RAGE_GROWING);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_kalithresh_warlords_rage_naga::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove.Register(&spell_kalithresh_warlords_rage_naga::HandleRemove, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_boss_warlord_kalithresh()
{
    using namespace SteamVault;
    using namespace SteamVault::WarlordKalithresh;
    new npc_naga_distiller();
    new boss_warlord_kalithresh();
    RegisterSpellScript(spell_kalithresh_warlords_rage_naga);
}
