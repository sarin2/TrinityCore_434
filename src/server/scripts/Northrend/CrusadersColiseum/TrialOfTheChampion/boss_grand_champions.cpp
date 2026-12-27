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
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "trial_of_the_champion.h"
#include "Vehicle.h"

namespace TrialOfTheChampion::GrandChampions
{
enum Texts
{
    EMOTE_TRAMPLED                  = 0
};

enum Spells
{
    // Mounted combat
    SPELL_CHARGE                    = 63010,
    SPELL_SHIELD_BREAKER            = 68504,
    SPELL_DEFEND                    = 66482,
    SPELL_TRAMPLED                  = 67867,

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
    SPELL_POISON_BOTTLE             = 67701,

    // Spell scripts
    SPELL_LIGHTNING_ARROWS_BUFF     = 66085,
    SPELL_HEX_OF_MENDING_HEAL       = 67535,
    SPELL_EARTH_SHIELD_HEAL         = 67537
};

enum Events
{
    EVENT_DEFEND = 1,
    EVENT_CHARGE,
    EVENT_SHIELD_BREAKER,
    EVENT_SEARCH_TARGETS,
    EVENT_UNHORSED,
    EVENT_GET_UP,
    EVENT_CHECK_TRAMPLE,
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
float constexpr TRAMPLE_RANGE = 5.f;
uint8 constexpr MAX_ABILITIES = 4;
uint32 constexpr DISENGAGE_COOLDOWN = 15 * IN_MILLISECONDS;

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
    { SPELL_MULTI_SHOT,         AbilityTarget::DistantPlayer,   12s, 15s }, // minimum range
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

    void JustDied(Unit* killer) override
    {
        _events.Reset();
        CheerForWinner(me, killer);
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
    boss_toc5_grand_champion(Creature* creature) : MountedChampionAI(creature), _abilities(GetAbilities(creature->GetEntry())), _nextDisengage(0), _fighting(false), _defeated(false), _runsToMount(false) { }

    void JustAppeared() override
    {
        MountedChampionAI::JustAppeared();
        MountUp();
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_START_JOUST:
                StartJoust();
                break;
            case ACTION_STAY_DOWN:
                _runsToMount = false;
                _events.Reset();
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveIdle();
                break;
            case ACTION_GATHER:
                _defeated = false;
                me->RemoveAurasDueToSpell(SPELL_TRAMPLED);
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->SetFullHealth();
                me->GetMotionMaster()->MovePoint(POINT_GATE, me->GetHomePosition());
                break;
            case ACTION_START_FIGHT:
                // The champions wait for the first attack of the players
                _fighting = true;
                me->SetImmuneToAll(false);
                me->SetReactState(REACT_AGGRESSIVE);
                break;
            case ACTION_ENGAGE:
                if (_fighting && !_defeated)
                    EngagePlayers(me);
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

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (!_fighting)
            return;

        _nextDisengage = 0;
        for (uint8 i = 0; i < MAX_ABILITIES; ++i)
            if (_abilities[i].SpellId)
                _events.RescheduleEvent(EVENT_ABILITY_1 + i, _abilities[i].InitialDelay);

        ReportToAnnouncer(ACTION_CHAMPION_PULLED);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        MountedChampionAI::MovementInform(type, pointId);

        if (type != POINT_MOTION_TYPE)
            return;

        if (pointId == POINT_GATE)
            me->SetFacingTo(GatePosition.GetOrientation());
        else if (pointId == POINT_MOUNT && _runsToMount)
        {
            _runsToMount = false;
            _defeated = false;
            _events.Reset();
            MountUp();
            me->SetFullHealth();
            ReportToAnnouncer(ACTION_CHAMPION_MOUNTED);
            StartJoust();
        }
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
        CheerForWinner(me, attacker);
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
                    _events.ScheduleEvent(EVENT_GET_UP, 3s);
                    ReportToAnnouncer(ACTION_CHAMPION_UNHORSED);
                    return;
                case EVENT_GET_UP:
                    RunToMount();
                    return;
                case EVENT_CHECK_TRAMPLE:
                    if (IsRiddenOver())
                    {
                        // clearing the movement in the moment of the arrival must not count as reaching the mount
                        _runsToMount = false;
                        me->GetMotionMaster()->Clear();
                        me->GetMotionMaster()->MoveIdle();
                        me->SetStandState(UNIT_STAND_STATE_DEAD);
                        DoCastSelf(SPELL_TRAMPLED, true);
                        Talk(EMOTE_TRAMPLED, me);
                        _events.ScheduleEvent(EVENT_GET_UP, 15s);
                    }
                    else
                        _events.Repeat(1s);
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
    void MountUp()
    {
        for (GrandChampionInfo const& info : HordeChampions)
            if (info.Entry == me->GetEntry())
                MountUp(info.MountDisplayId, ITEM_HORDE_LANCE);

        for (GrandChampionInfo const& info : AllianceChampions)
            if (info.Entry == me->GetEntry())
                MountUp(info.MountDisplayId, ITEM_ALLIANCE_LANCE);
    }

    void MountUp(uint32 displayId, uint32 lance)
    {
        me->Mount(displayId);
        me->SetSpeedRate(MOVE_RUN, 1.4f);
        SetEquipmentSlots(false, lance, EQUIP_UNEQUIP, EQUIP_NO_CHANGE);
    }

    // An unhorsed champion takes the nearest mount that is not used by a player
    void RunToMount()
    {
        std::vector<Creature*> mounts;
        for (uint32 entry : { NPC_ARGENT_WARHORSE, NPC_ARGENT_BATTLEWORG })
            me->GetCreatureListWithEntryInGrid(mounts, entry, 150.f);

        Creature* nearestMount = nullptr;
        for (Creature* mount : mounts)
        {
            Vehicle const* vehicle = mount->GetVehicleKit();
            if (!mount->IsAlive() || !mount->IsVisible() || !vehicle || vehicle->IsVehicleInUse())
                continue;

            if (!nearestMount || me->GetDistanceOrder(mount, nearestMount))
                nearestMount = mount;
        }

        if (!nearestMount)
        {
            _events.ScheduleEvent(EVENT_GET_UP, 3s);
            return;
        }

        Position destination;
        nearestMount->GetContactPoint(me, destination.m_positionX, destination.m_positionY, destination.m_positionZ);
        me->RemoveAurasDueToSpell(SPELL_TRAMPLED);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        _runsToMount = true;
        me->GetMotionMaster()->MovePoint(POINT_MOUNT, destination);
        _events.ScheduleEvent(EVENT_CHECK_TRAMPLE, 1s);
    }

    bool IsRiddenOver() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (Unit* mount = player->GetVehicleBase())
                    if (me->IsWithinDist(mount, TRAMPLE_RANGE))
                        return true;

        return false;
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

        // Hunters leap away from players in melee range, the shot follows after the landing
        if (ability.SpellId == SPELL_SHOOT && target && me->IsWithinMeleeRange(target) && _events.GetTimer() >= _nextDisengage)
        {
            _nextDisengage = _events.GetTimer() + DISENGAGE_COOLDOWN;
            DoCast(target, SPELL_DISENGAGE, true);
            _events.ScheduleEvent(eventId, 1s);
            return;
        }

        // without a target in range or because of a shared cooldown: try again soon
        bool const success = target && DoCast(target, ability.SpellId) == SPELL_CAST_OK;
        _events.ScheduleEvent(eventId, success ? ability.Cooldown : 1s);
    }

    ChampionAbility const* _abilities;
    uint32 _nextDisengage;
    bool _fighting;
    bool _defeated;
    bool _runsToMount;
};

// 66083 - Lightning Arrows
class spell_toc5_lightning_arrows : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_LIGHTNING_ARROWS_BUFF });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // the arrows are charged when the channel is finished
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            GetTarget()->CastSpell(GetTarget(), SPELL_LIGHTNING_ARROWS_BUFF, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_toc5_lightning_arrows::HandleRemove, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// 67530 - Earth Shield
class spell_toc5_earth_shield : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_EARTH_SHIELD_HEAL });
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), SPELL_EARTH_SHIELD_HEAL, aurEff);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_toc5_earth_shield::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

// 67534 - Hex of Mending
class spell_toc5_hex_of_mending : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_HEX_OF_MENDING_HEAL });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo* healInfo = eventInfo.GetHealInfo();
        return healInfo && healInfo->GetHeal();
    }

    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();

        // the client data has no amount: the enemies around receive as much as the hexed player
        GetTarget()->CastSpell(nullptr, SPELL_HEX_OF_MENDING_HEAL, CastSpellExtraArgs(aurEff).AddSpellBP0(eventInfo.GetHealInfo()->GetHeal()));
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_toc5_hex_of_mending::CheckProc);
        OnEffectProc.Register(&spell_toc5_hex_of_mending::HandleProc, EFFECT_0, SPELL_AURA_DUMMY);
    }
};
}

void AddSC_boss_grand_champions()
{
    using namespace TrialOfTheChampion;
    using namespace TrialOfTheChampion::GrandChampions;
    RegisterTrialOfTheChampionCreatureAI(npc_toc5_lesser_champion);
    RegisterTrialOfTheChampionCreatureAI(boss_toc5_grand_champion);
    RegisterSpellScript(spell_toc5_lightning_arrows);
    RegisterSpellScript(spell_toc5_earth_shield);
    RegisterSpellScript(spell_toc5_hex_of_mending);
}
