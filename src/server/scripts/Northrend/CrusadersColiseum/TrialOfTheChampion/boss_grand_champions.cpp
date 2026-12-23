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
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "trial_of_the_champion.h"

namespace TrialOfTheChampion::GrandChampions
{
enum Spells
{
    // Mounted combat
    SPELL_CHARGE                    = 63010,
    SPELL_SHIELD_BREAKER            = 68504,
    SPELL_DEFEND                    = 66482,

    // Marshal Jacob Alerius and Mokra the Skullcrusher
    SPELL_MORTAL_STRIKE             = 68783,
    SPELL_BLADESTORM                = 63784,
    SPELL_INTERCEPT                 = 67540,
    SPELL_ROLLING_THROW             = 47115,

    // Ambrose Boltspark and Eressea Dawnsinger
    SPELL_FIREBALL                  = 66042,
    SPELL_BLAST_WAVE                = 66044,
    SPELL_HASTE                     = 66045,
    SPELL_POLYMORPH                 = 66043,

    // Colosos and Runok Wildmane
    SPELL_CHAIN_LIGHTNING           = 67529,
    SPELL_EARTH_SHIELD              = 67530,
    SPELL_HEALING_WAVE              = 67528,
    SPELL_HEX_OF_MENDING            = 67534,

    // Jaelyne Evensong and Zul'tore
    SPELL_DISENGAGE                 = 68340,
    SPELL_LIGHTNING_ARROWS          = 66083,
    SPELL_MULTI_SHOT                = 66081,
    SPELL_SHOOT                     = 65868,

    // Lana Stouthammer and Deathstalker Visceri
    SPELL_EVISCERATE                = 67709,
    SPELL_FAN_OF_KNIVES             = 67706,
    SPELL_POISON_BOTTLE             = 67701
};

enum Events
{
    EVENT_DEFEND = 1,
    EVENT_CHARGE,
    EVENT_SHIELD_BREAKER,
    EVENT_SEARCH_TARGETS,
    EVENT_UNHORSED,
    EVENT_DEFEATED,
    EVENT_ABILITY_1,
    EVENT_ABILITY_2,
    EVENT_ABILITY_3,
    EVENT_ABILITY_4
};

enum Lances
{
    ITEM_HORDE_LANCE                = 46089,
    ITEM_ALLIANCE_LANCE             = 46090
};

uint8 constexpr MAX_DEFEND_STACKS = 3;
uint8 constexpr MAX_ABILITIES = 4;

enum class AbilityTarget : uint8
{
    None,
    Self,
    Victim,
    RandomPlayer,
    DistantPlayer,      // Outside of melee range
    InjuredAlly
};

struct ChampionAbility
{
    uint32 SpellId;
    AbilityTarget Target;
    Seconds InitialDelay;
    Seconds Cooldown;
};

ChampionAbility const WarriorAbilities[MAX_ABILITIES] =
{
    { SPELL_INTERCEPT,          AbilityTarget::DistantPlayer,   7s,  7s  },
    { SPELL_MORTAL_STRIKE,      AbilityTarget::Victim,          9s,  10s },
    { SPELL_BLADESTORM,         AbilityTarget::Self,            16s, 20s },
    { SPELL_ROLLING_THROW,      AbilityTarget::Self,            22s, 24s }
};

ChampionAbility const MageAbilities[MAX_ABILITIES] =
{
    { SPELL_FIREBALL,           AbilityTarget::Victim,          2s,  5s  },
    { SPELL_POLYMORPH,          AbilityTarget::RandomPlayer,    8s,  11s },
    { SPELL_BLAST_WAVE,         AbilityTarget::Self,            12s, 13s },
    { SPELL_HASTE,              AbilityTarget::Self,            22s, 22s }
};

ChampionAbility const ShamanAbilities[MAX_ABILITIES] =
{
    { SPELL_CHAIN_LIGHTNING,    AbilityTarget::RandomPlayer,    5s,  8s  },
    { SPELL_HEALING_WAVE,       AbilityTarget::InjuredAlly,     12s, 12s },
    { SPELL_EARTH_SHIELD,       AbilityTarget::InjuredAlly,     15s, 32s },
    { SPELL_HEX_OF_MENDING,     AbilityTarget::RandomPlayer,    20s, 22s }
};

ChampionAbility const HunterAbilities[MAX_ABILITIES] =
{
    { SPELL_SHOOT,              AbilityTarget::Victim,          2s,  4s  },
    { SPELL_LIGHTNING_ARROWS,   AbilityTarget::Self,            7s,  15s },
    { SPELL_MULTI_SHOT,         AbilityTarget::RandomPlayer,    12s, 15s },
    { 0,                        AbilityTarget::None,            0s,  0s  }
};

ChampionAbility const RogueAbilities[MAX_ABILITIES] =
{
    { SPELL_EVISCERATE,         AbilityTarget::Victim,          8s,  8s  },
    { SPELL_FAN_OF_KNIVES,      AbilityTarget::Self,            14s, 14s },
    { SPELL_POISON_BOTTLE,      AbilityTarget::RandomPlayer,    19s, 19s },
    { 0,                        AbilityTarget::None,            0s,  0s  }
};

ChampionAbility const* GetAbilities(uint32 entry)
{
    switch (entry)
    {
        case NPC_JACOB:
        case NPC_MOKRA:
            return WarriorAbilities;
        case NPC_AMBROSE:
        case NPC_ERESSEA:
            return MageAbilities;
        case NPC_COLOSOS:
        case NPC_RUNOK:
            return ShamanAbilities;
        case NPC_JAELYNE:
        case NPC_ZULTORE:
            return HunterAbilities;
        default:
            return RogueAbilities;
    }
}

// The joust shared by the grand champions and the lesser champions
struct MountedChampionAI : public ScriptedAI
{
    MountedChampionAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _jousting(false) { }

    void JustAppeared() override
    {
        me->SetFaction(FACTION_MONSTER);
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_ARENA)
            me->SetFacingTo(me->GetAngle(ArenaCenter.GetPositionX(), ArenaCenter.GetPositionY()));
    }

    void JustReachedHome() override
    {
        // Players without a mount cannot always be attacked, the champions keep fighting as long as somebody is left
        if (_jousting)
            EngagePlayers(me);
    }

protected:
    void StartJoust()
    {
        _jousting = true;
        EngagePlayers(me);
        _events.ScheduleEvent(EVENT_DEFEND, 1ms);
        _events.ScheduleEvent(EVENT_CHARGE, 1s, 4s);
        _events.ScheduleEvent(EVENT_SHIELD_BREAKER, 5s, 8s);
        _events.ScheduleEvent(EVENT_SEARCH_TARGETS, 3s);
    }

    // Only riders are able to hurt a mounted champion
    static bool IsJousting(Unit* attacker)
    {
        return attacker && (attacker->IsVehicle() || attacker->GetVehicle());
    }

    bool ExecuteJoustEvent(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_DEFEND:
                if (me->GetAuraCount(SPELL_DEFEND) < MAX_DEFEND_STACKS)
                    DoCastSelf(SPELL_DEFEND, true);
                _events.ScheduleEvent(EVENT_DEFEND, me->GetAuraCount(SPELL_DEFEND) < MAX_DEFEND_STACKS ? 1s : 10s);
                return true;
            case EVENT_CHARGE:
                if (Unit* target = SelectJoustTarget(8.f, 25.f))
                    DoCast(target, SPELL_CHARGE);
                _events.ScheduleEvent(EVENT_CHARGE, 6s, 9s);
                return true;
            case EVENT_SHIELD_BREAKER:
                if (Unit* target = SelectJoustTarget(10.f, 30.f))
                    DoCast(target, SPELL_SHIELD_BREAKER);
                _events.ScheduleEvent(EVENT_SHIELD_BREAKER, 7s, 10s);
                return true;
            case EVENT_SEARCH_TARGETS:
                // Players may have changed their mount
                EngagePlayers(me);
                _events.ScheduleEvent(EVENT_SEARCH_TARGETS, 3s);
                return true;
            default:
                return false;
        }
    }

    Unit* SelectJoustTarget(float minRange, float maxRange)
    {
        return SelectTarget(SELECT_TARGET_RANDOM, 0, [this, minRange, maxRange](Unit* target)
        {
            return me->IsInRange(target, minRange, maxRange) && me->IsValidAttackTarget(target);
        });
    }

    void ReportToAnnouncer(int32 action)
    {
        if (Creature* announcer = _instance->GetCreature(DATA_ANNOUNCER))
            announcer->AI()->DoAction(action);
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _jousting;
};

struct npc_toc5_lesser_champion : public MountedChampionAI
{
    npc_toc5_lesser_champion(Creature* creature) : MountedChampionAI(creature) { }

    void DoAction(int32 action) override
    {
        if (action == ACTION_START_JOUST)
            StartJoust();
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (!_jousting || !IsJousting(attacker))
            damage = 0;
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        ReportToAnnouncer(ACTION_LESSER_CHAMPION_DIED);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_jousting || !UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
            ExecuteJoustEvent(eventId);

        DoMeleeAttackIfReady();
    }
};

struct boss_toc5_grand_champion : public MountedChampionAI
{
    boss_toc5_grand_champion(Creature* creature) : MountedChampionAI(creature), _abilities(GetAbilities(creature->GetEntry())), _fighting(false), _defeated(false) { }

    void JustAppeared() override
    {
        MountedChampionAI::JustAppeared();

        for (GrandChampionInfo const& info : HordeChampions)
            if (info.Entry == me->GetEntry())
                MountUp(info.MountDisplayId, ITEM_HORDE_LANCE);

        for (GrandChampionInfo const& info : AllianceChampions)
            if (info.Entry == me->GetEntry())
                MountUp(info.MountDisplayId, ITEM_ALLIANCE_LANCE);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_START_JOUST:
                StartJoust();
                break;
            case ACTION_GATHER:
                _defeated = false;
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->SetFullHealth();
                me->GetMotionMaster()->MovePoint(POINT_GATE, me->GetHomePosition());
                break;
            case ACTION_START_FIGHT:
                _fighting = true;
                EngagePlayers(me);
                for (uint8 i = 0; i < MAX_ABILITIES; ++i)
                    if (_abilities[i].SpellId)
                        _events.ScheduleEvent(EVENT_ABILITY_1 + i, _abilities[i].InitialDelay);
                break;
            case ACTION_LEAVE:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->SetWalk(true);
                me->GetMotionMaster()->MovePoint(POINT_GATE, GatePosition);
                me->DespawnOrUnsummon(12s);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        MountedChampionAI::MovementInform(type, pointId);

        if (type == POINT_MOTION_TYPE && pointId == POINT_GATE)
            me->SetFacingTo(GatePosition.GetOrientation());
    }

    void JustReachedHome() override
    {
        if (_fighting)
            EngagePlayers(me);
        else
            MountedChampionAI::JustReachedHome();
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (_defeated || (!_jousting && !_fighting) || (_jousting && !IsJousting(attacker)))
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        // The grand champions give up instead of dying
        damage = 0;
        _defeated = true;
        _events.Reset();
        _events.ScheduleEvent(_jousting ? EVENT_UNHORSED : EVENT_DEFEATED, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_defeated && !UpdateVictim())
            return;

        _events.Update(diff);

        if (!_defeated && me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_UNHORSED:
                    _jousting = false;
                    StopFighting();
                    me->Dismount();
                    me->SetSpeedRate(MOVE_RUN, me->GetCreatureTemplate()->speed_run);
                    SetEquipmentSlots(true);
                    me->SetStandState(UNIT_STAND_STATE_DEAD);
                    ReportToAnnouncer(ACTION_CHAMPION_UNHORSED);
                    return;
                case EVENT_DEFEATED:
                    _fighting = false;
                    StopFighting();
                    me->SetStandState(UNIT_STAND_STATE_KNEEL);
                    ReportToAnnouncer(ACTION_CHAMPION_DEFEATED);
                    return;
                case EVENT_ABILITY_1:
                case EVENT_ABILITY_2:
                case EVENT_ABILITY_3:
                case EVENT_ABILITY_4:
                    UseAbility(eventId);
                    break;
                default:
                    ExecuteJoustEvent(eventId);
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void MountUp(uint32 displayId, uint32 lance)
    {
        me->Mount(displayId);
        me->SetSpeedRate(MOVE_RUN, 1.4f);
        SetEquipmentSlots(false, lance, EQUIP_UNEQUIP, EQUIP_NO_CHANGE);
    }

    void StopFighting()
    {
        me->InterruptNonMeleeSpells(true);
        me->RemoveAllAuras();
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->SetImmuneToAll(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetHealth(1);
    }

    void UseAbility(uint32 eventId)
    {
        ChampionAbility const& ability = _abilities[eventId - EVENT_ABILITY_1];
        Unit* target = nullptr;
        switch (ability.Target)
        {
            case AbilityTarget::Self:
                target = me;
                break;
            case AbilityTarget::Victim:
                target = me->GetVictim();
                break;
            case AbilityTarget::RandomPlayer:
                target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true);
                break;
            case AbilityTarget::DistantPlayer:
                target = SelectJoustTarget(8.f, 25.f);
                break;
            case AbilityTarget::InjuredAlly:
                target = DoSelectLowestHpFriendly(40.f);
                break;
            default:
                break;
        }

        // Hunters keep their distance to players in melee range
        if (ability.SpellId == SPELL_SHOOT && target && me->IsWithinMeleeRange(target))
            DoCast(target, SPELL_DISENGAGE, true);

        if (target)
            DoCast(target, ability.SpellId);

        _events.ScheduleEvent(eventId, ability.Cooldown);
    }

    ChampionAbility const* _abilities;
    bool _fighting;
    bool _defeated;
};
}

void AddSC_boss_grand_champions()
{
    using namespace TrialOfTheChampion;
    using namespace TrialOfTheChampion::GrandChampions;
    RegisterTrialOfTheChampionCreatureAI(npc_toc5_lesser_champion);
    RegisterTrialOfTheChampionCreatureAI(boss_toc5_grand_champion);
}
