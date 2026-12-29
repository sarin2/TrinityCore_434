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
#include "AreaBoundary.h"
#include "Containers.h"
#include "CreatureAIImpl.h"
#include "GameTime.h"
#include "GridNotifiers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "naxxramas_heroic.h"
#include "naxxramas_military_heroic.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include <array>

namespace Naxxramas::Heroic::Gothik
{
enum Spells
{
    // Gothik the Harvester
    SPELL_HARVEST_SOUL          = 130340,
    SPELL_SHADOW_BOLT           = 130342,
    SPELL_TELEPORT_DEAD         = 28025,
    SPELL_TELEPORT_LIVE         = 28026,
    SPELL_BERSERK               = 26662,

    // Unrelenting Trainee
    SPELL_EAGLE_CLAW            = 130344,
    SPELL_KNOCKDOWN             = 130346,

    // Unrelenting Death Knight
    SPELL_INTERCEPT             = 130348,
    SPELL_SHADOW_MARK           = 130350,

    // Unrelenting Rider
    SPELL_SHADOW_BOLT_VOLLEY    = 130352,

    // Spectral Trainee
    SPELL_ARCANE_EXPLOSION      = 130358,

    // Spectral Death Knight
    SPELL_CLEAVE                = 130360,
    SPELL_SUNDER_ARMOR          = 130362,
    SPELL_MANA_BURN             = 130364,
    SPELL_WHIRLWIND             = 130366,

    // Spectral Rider
    SPELL_DRAIN_LIFE            = 130368,
    SPELL_UNHOLY_FRENZY         = 130370,

    // Spectral Horse
    SPELL_STOMP                 = 130372,

    // The way of a soul to the other side
    SPELL_ANCHOR_1_TRAINEE      = 130380,
    SPELL_ANCHOR_1_DK           = 130381,
    SPELL_ANCHOR_1_RIDER        = 130382,
    SPELL_ANCHOR_2_TRAINEE      = 130383,
    SPELL_ANCHOR_2_DK           = 130384,
    SPELL_ANCHOR_2_RIDER        = 130385,
    SPELL_SKULLS_TRAINEE        = 130386,
    SPELL_SKULLS_DK             = 130387,
    SPELL_SKULLS_RIDER          = 130388
};

enum Texts
{
    SAY_INTRO_1                 = 0,
    SAY_INTRO_2                 = 1,
    SAY_INTRO_3                 = 2,
    SAY_INTRO_4                 = 3,
    SAY_PHASE_TWO               = 4,
    SAY_DEATH                   = 5,
    SAY_KILL                    = 6,
    EMOTE_PHASE_TWO             = 7,
    EMOTE_GATE_OPENED           = 8
};

enum Events
{
    // Gothik
    EVENT_INTRO_2               = 1,
    EVENT_INTRO_3,
    EVENT_INTRO_4,
    EVENT_WAVE,
    EVENT_CHECK_SIDES,
    EVENT_PHASE_TWO,
    EVENT_LANDED,
    EVENT_SHADOW_BOLT,
    EVENT_TELEPORT,
    EVENT_HARVEST_SOUL,
    EVENT_BERSERK,

    // Minions
    EVENT_EAGLE_CLAW,
    EVENT_KNOCKDOWN,
    EVENT_INTERCEPT,
    EVENT_SHADOW_MARK,
    EVENT_SHADOW_BOLT_VOLLEY,
    EVENT_ARCANE_EXPLOSION,
    EVENT_CLEAVE,
    EVENT_SUNDER_ARMOR,
    EVENT_MANA_BURN,
    EVENT_WHIRLWIND,
    EVENT_DRAIN_LIFE,
    EVENT_UNHOLY_FRENZY,
    EVENT_STOMP
};

enum Actions
{
    ACTION_GATE_OPENED          = 1,
    ACTION_ACQUIRE_TARGET
};

enum Data
{
    DATA_GATE_IS_OPEN           = 1
};

enum Side
{
    SIDE_NONE,
    SIDE_LIVING,
    SIDE_DEAD
};

RectangleBoundary const LivingSide(2633.84f, 2750.49f, -3434.0f, -3360.78f);
RectangleBoundary const DeadSide(2633.84f, 2750.49f, -3360.78f, -3285.0f);

Side GetSide(Position const* who)
{
    if (LivingSide.IsWithinBoundary(who))
        return SIDE_LIVING;
    if (DeadSide.IsWithinBoundary(who))
        return SIDE_DEAD;
    return SIDE_NONE;
}

bool IsOnSameSide(Position const* who, Position const* other)
{
    return GetSide(who) == GetSide(other);
}

// Living players in the room who can be attacked by the creature. Whoever feigns death does not count
template<typename Predicate>
std::vector<Player*> GetOpponents(Creature const* me, Predicate&& predicate)
{
    std::vector<Player*> players;
    for (MapReference const& ref : me->GetMap()->GetPlayers())
        if (Player* player = ref.GetSource())
            if (player->IsAlive() && !player->HasUnitState(UNIT_STATE_DIED) && GetSide(player) != SIDE_NONE && me->IsValidAttackTarget(player)
                && predicate(player))
                players.push_back(player);
    return players;
}

// Seconds after the pull and the minions that enter then. The number of minions depends on the size of the raid
struct Wave
{
    Seconds Time;
    bool Trainees;
    bool DeathKnights;
    bool Rider;
};

std::array<Wave, 18> const Waves =
{{
    {  27s, true,  false, false },
    {  47s, true,  false, false },
    {  67s, true,  false, false },
    {  77s, false, true,  false },
    {  87s, true,  false, false },
    { 102s, false, true,  false },
    { 107s, true,  false, false },
    { 127s, true,  true,  false },
    { 137s, false, false, true  },
    { 147s, true,  false, false },
    { 152s, false, true,  false },
    { 167s, true,  false, true  },
    { 177s, false, true,  false },
    { 187s, true,  false, false },
    { 197s, false, false, true  },
    { 202s, false, true,  false },
    { 207s, true,  false, false },
    { 227s, true,  true,  true  }
}};

Position const RiderEntrance = { 2692.16f, -3430.75f, 268.646f, 1.5708f };
// Death knights enter at the first places, trainees at the last ones
std::array<Position, 3> const Entrances =
{{
    { 2714.56f, -3430.61f, 268.646f, 1.5708f },
    { 2692.21f, -3428.78f, 268.646f, 1.5708f },
    { 2669.58f, -3428.86f, 268.646f, 1.5708f }
}};

constexpr float GateOpenHealthPct = 30.0f;
constexpr uint8 RandomShadowBolt = 5;
constexpr Milliseconds SlayTextPause = 5s;

struct boss_gothik_heroic : public BossAI
{
    boss_gothik_heroic(Creature* creature) : BossAI(creature, BOSS_GOTHIK), _nextSlayText(0), _wave(0), _shadowBolts(0), _gateIsOpen(true), _fighting(false), _finalPhase(false), _onDeadSide(false) { }

    void Reset() override
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        instance->SetData(DATA_GOTHIK_GATE, GO_STATE_ACTIVE);
        _Reset();
        _nextSlayText = 0;
        _wave = 0;
        _shadowBolts = 0;
        _gateIsOpen = true;
        _fighting = false;
        _finalPhase = false;
        _onDeadSide = false;
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (!me->IsEngaged())
            return;

        // He stays out of reach on his balcony until the last wave has come
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        instance->SetData(DATA_GOTHIK_GATE, GO_STATE_READY);
        _gateIsOpen = false;

        Talk(SAY_INTRO_1);
        events.ScheduleEvent(EVENT_INTRO_2, 4s);
        events.ScheduleEvent(EVENT_INTRO_3, 9s);
        events.ScheduleEvent(EVENT_INTRO_4, 14s);
        events.ScheduleEvent(EVENT_CHECK_SIDES, 10s);
        events.ScheduleEvent(EVENT_WAVE, Waves[0].Time);
        events.ScheduleEvent(EVENT_PHASE_TWO, 4min + 34s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return BossAI::CanAIAttack(target) && (_gateIsOpen || !_fighting || IsOnSameSide(me, target));
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_GATE_IS_OPEN ? _gateIsOpen : 0;
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        if (!me->IsAlive() || instance->GetBossState(BOSS_GOTHIK) != IN_PROGRESS)
        {
            summon->DespawnOrUnsummon();
            return;
        }

        if (_gateIsOpen)
            summon->AI()->DoAction(ACTION_GATE_OPENED);
        DoZoneInCombat(summon);
        summon->AI()->DoAction(ACTION_ACQUIRE_TARGET);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_KILL);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_fighting)
            damage = 0;
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_DEATH);

        // His minions fall with him, their bodies vanish by themselves
        GuidVector minions(summons.begin(), summons.end());
        summons.clear();
        for (ObjectGuid const& guid : minions)
            if (Creature* minion = ObjectAccessor::GetCreature(*me, guid))
                if (minion->IsAlive())
                    minion->KillSelf();

        _JustDied();
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // Nobody on his threat list can be reached, but there are living players in the room
        if (why == EVADE_REASON_NO_HOSTILES && HasOpponents(SIDE_NONE))
        {
            // Those who have been brought back to life are not in combat with him yet
            DoZoneInCombat();
            if (me->GetThreatManager().GetCurrentVictim())
                return;

            if (_fighting && !_gateIsOpen)
            {
                OpenGate();
                return;
            }
        }

        BossAI::EnterEvadeMode(why);
        me->NearTeleportTo(me->GetHomePosition());
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        if (_fighting && !_finalPhase && me->HealthBelowPct(GateOpenHealthPct))
        {
            _finalPhase = true;
            OpenGate();
            events.CancelEvent(EVENT_TELEPORT);
            events.ScheduleEvent(EVENT_HARVEST_SOUL, 15s);
        }

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            ExecuteEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_INTRO_2:
                Talk(SAY_INTRO_2);
                break;
            case EVENT_INTRO_3:
                Talk(SAY_INTRO_3);
                break;
            case EVENT_INTRO_4:
                Talk(SAY_INTRO_4);
                break;
            case EVENT_WAVE:
                SummonWave(Waves[_wave]);
                if (++_wave < Waves.size())
                    events.Repeat(Waves[_wave].Time - Waves[_wave - 1].Time);
                break;
            case EVENT_CHECK_SIDES:
                events.Repeat(1s);
                if (!HasOpponents(SIDE_NONE))
                    EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                else if (!_gateIsOpen && (!HasOpponents(SIDE_LIVING) || !HasOpponents(SIDE_DEAD)))
                    OpenGate();
                break;
            case EVENT_PHASE_TWO:
                Talk(SAY_PHASE_TWO);
                Talk(EMOTE_PHASE_TWO);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                _fighting = true;
                Teleport(false);
                break;
            case EVENT_TELEPORT:
                Teleport(!_onDeadSide);
                break;
            case EVENT_LANDED:
                DoZoneInCombat();
                me->SetReactState(REACT_AGGRESSIVE);
                CastHarvestSoul();
                events.ScheduleEvent(EVENT_SHADOW_BOLT, 0s);
                break;
            case EVENT_HARVEST_SOUL:
                CastHarvestSoul();
                events.Repeat(15s);
                break;
            case EVENT_SHADOW_BOLT:
                events.Repeat(CastShadowBolt() ? 1200ms : 200ms);
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

private:
    bool HasOpponents(Side side) const
    {
        return !GetOpponents(me, [side](Player const* player) { return side == SIDE_NONE || GetSide(player) == side; }).empty();
    }

    void OpenGate()
    {
        if (_gateIsOpen)
            return;

        _gateIsOpen = true;
        instance->SetData(DATA_GOTHIK_GATE, GO_STATE_ACTIVE);
        Talk(EMOTE_GATE_OPENED);
        summons.DoAction(ACTION_GATE_OPENED, [](ObjectGuid const& /*guid*/) { return true; });
    }

    void SummonWave(Wave const& wave)
    {
        uint8 const trainees = Is25ManRaid() ? 3 : 2;
        uint8 const deathKnights = Is25ManRaid() ? 2 : 1;

        if (wave.Rider)
            SummonMinion(NPC_H_UNRELENTING_RIDER, RiderEntrance);
        if (wave.DeathKnights)
            for (uint8 i = 0; i < deathKnights; ++i)
                SummonMinion(NPC_H_UNRELENTING_DEATH_KNIGHT, Entrances[i]);
        if (wave.Trainees)
            for (uint8 i = 0; i < trainees; ++i)
                SummonMinion(NPC_H_UNRELENTING_TRAINEE, Entrances[Entrances.size() - 1 - i]);
    }

    void SummonMinion(uint32 entry, Position const& position)
    {
        me->SummonCreature(entry, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 15s);
    }

    void Teleport(bool toDeadSide)
    {
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        ResetThreatList();
        DoCastSelf(toDeadSide ? SPELL_TELEPORT_DEAD : SPELL_TELEPORT_LIVE, true);
        _onDeadSide = toDeadSide;
        events.CancelEvent(EVENT_SHADOW_BOLT);
        events.ScheduleEvent(EVENT_LANDED, 1s);
        events.RescheduleEvent(EVENT_TELEPORT, 20s);
    }

    void CastHarvestSoul()
    {
        DoCastAOE(SPELL_HARVEST_SOUL, true);
    }

    // Now and then a bolt flies to somebody else in the room, the closed gate does not stop it
    bool CastShadowBolt()
    {
        Unit* target = me->GetVictim();
        if (!target)
            return false;

        if (++_shadowBolts % RandomShadowBolt == 0)
        {
            std::vector<Player*> players = GetOpponents(me, [target](Player const* player) { return player != target; });
            if (!players.empty())
                target = Trinity::Containers::SelectRandomContainerElement(players);
        }

        DoCast(target, SPELL_SHADOW_BOLT);
        return true;
    }

    uint32 _nextSlayText;
    uint8 _wave;
    uint32 _shadowBolts;
    bool _gateIsOpen;
    bool _fighting;
    bool _finalPhase;
    bool _onDeadSide;
};

struct npc_gothik_minion_heroic : public ScriptedAI
{
    npc_gothik_minion_heroic(Creature* creature, uint32 soulSpell = 0) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _soulSpell(soulSpell), _chaseCheck(creature), _gateIsOpen(false) { }

    void Reset() override
    {
        _events.Reset();
        _chaseCheck.Reset();
        // Shroud of Death (addon aura of the spectral minions) is only a visual here, it must not hide them from living players
        me->m_serverSideVisibility.SetValue(SERVERSIDE_VISIBILITY_GHOST, GHOST_VISIBILITY_ALIVE);
        me->m_serverSideVisibilityDetect.SetValue(SERVERSIDE_VISIBILITY_GHOST, GHOST_VISIBILITY_ALIVE);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        ScheduleAbilities();
    }

    // While the gate is closed the minions fight only with the players on their own side
    bool CanAIAttack(Unit const* target) const override
    {
        return _gateIsOpen || IsOnSameSide(me, target);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (!_gateIsOpen && attacker != me && (!attacker || !IsOnSameSide(me, attacker)))
            damage = 0;
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_GATE_IS_OPEN ? _gateIsOpen : 0;
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_GATE_OPENED:
                _gateIsOpen = true;
                break;
            case ACTION_ACQUIRE_TARGET:
            {
                std::vector<Player*> players = GetOpponents(me, [this](Player const* player) { return CanAIAttack(player); });
                if (players.empty())
                    return;

                Player* target = *std::min_element(players.begin(), players.end(), [this](Player const* left, Player const* right) { return me->GetExactDistSq(left) < me->GetExactDistSq(right); });
                AddThreat(target, 1.0f);
                AttackStart(target);
                break;
            }
            default:
                break;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_soulSpell && _instance->GetBossState(BOSS_GOTHIK) == IN_PROGRESS)
            if (Creature* gothik = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_GOTHIK)))
                if (gothik->IsAlive())
                    DoCastAOE(_soulSpell, true);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // Nobody is left on this side: wait until the gate opens or somebody comes back to life
        if (_instance->GetBossState(BOSS_GOTHIK) == IN_PROGRESS)
        {
            me->AttackStop();
            DoAction(ACTION_ACQUIRE_TARGET);
            return;
        }

        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _chaseCheck.Update(diff);
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            ExecuteEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void ScheduleAbilities() = 0;
    virtual void ExecuteEvent(uint32 eventId) = 0;

    void RepeatAfterCast(SpellCastResult result, Milliseconds minTime, Milliseconds maxTime)
    {
        if (result == SPELL_CAST_OK)
            _events.Repeat(minTime, maxTime);
        else
            _events.Repeat(1s);
    }

    // For abilities around the caster: only useful if the victim is close enough
    void CastAround(uint32 spellId, float range, Milliseconds minTime, Milliseconds maxTime)
    {
        if (me->IsWithinCombatRange(me->GetVictim(), range))
            RepeatAfterCast(DoCastAOE(spellId), minTime, maxTime);
        else
            _events.Repeat(1s);
    }

    void CastInMelee(uint32 spellId, Milliseconds minTime, Milliseconds maxTime)
    {
        if (me->IsWithinMeleeRange(me->GetVictim()))
            RepeatAfterCast(DoCastVictim(spellId), minTime, maxTime);
        else
            _events.Repeat(1s);
    }

    template<typename Predicate>
    void CastOnRandomPlayer(uint32 spellId, Milliseconds minTime, Milliseconds maxTime, Predicate&& predicate)
    {
        std::vector<Player*> players = GetOpponents(me, [&](Player const* player) { return CanAIAttack(player) && predicate(player); });
        if (players.empty())
            _events.Repeat(1s);
        else
            RepeatAfterCast(DoCast(Trinity::Containers::SelectRandomContainerElement(players), spellId), minTime, maxTime);
    }

    EventMap _events;
    InstanceScript* _instance;

private:
    uint32 const _soulSpell;
    ChaseCheck _chaseCheck;
    bool _gateIsOpen;
};

struct npc_unrelenting_trainee_heroic : public npc_gothik_minion_heroic
{
    npc_unrelenting_trainee_heroic(Creature* creature) : npc_gothik_minion_heroic(creature, SPELL_ANCHOR_1_TRAINEE) { }

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_EAGLE_CLAW, 1s, 5s);
        _events.ScheduleEvent(EVENT_KNOCKDOWN, 4s, 6s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_EAGLE_CLAW:
                CastInMelee(SPELL_EAGLE_CLAW, 10s, 20s);
                break;
            case EVENT_KNOCKDOWN:
                CastOnRandomPlayer(SPELL_KNOCKDOWN, 7s, 10s, [this](Player const* player) { return me->IsWithinCombatRange(player, 10.0f); });
                break;
            default:
                break;
        }
    }
};

struct npc_unrelenting_death_knight_heroic : public npc_gothik_minion_heroic
{
    npc_unrelenting_death_knight_heroic(Creature* creature) : npc_gothik_minion_heroic(creature, SPELL_ANCHOR_1_DK) { }

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_SHADOW_MARK, 1s, 4s);
        _events.ScheduleEvent(EVENT_INTERCEPT, 1s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SHADOW_MARK:
                CastAround(SPELL_SHADOW_MARK, 8.0f, 17s, 20s);
                break;
            case EVENT_INTERCEPT:
                CastOnRandomPlayer(SPELL_INTERCEPT, 20s, 25s, [this](Player const* player) { return me->IsWithinCombatRange(player, 25.0f) && !me->IsWithinCombatRange(player, 8.0f) && me->IsWithinLOSInMap(player); });
                break;
            default:
                break;
        }
    }
};

struct npc_unrelenting_rider_heroic : public npc_gothik_minion_heroic
{
    npc_unrelenting_rider_heroic(Creature* creature) : npc_gothik_minion_heroic(creature, SPELL_ANCHOR_1_RIDER) { }

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_SHADOW_BOLT_VOLLEY, 2s, 4s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId != EVENT_SHADOW_BOLT_VOLLEY)
            return;

        // The bolts only find players with the mark of a death knight
        uint32 const shadowMark = sSpellMgr->GetSpellIdForDifficulty(SPELL_SHADOW_MARK, me);
        if (GetOpponents(me, [this, shadowMark](Player const* player) { return CanAIAttack(player) && player->HasAura(shadowMark); }).empty())
            _events.Repeat(2s);
        else
            RepeatAfterCast(DoCastAOE(SPELL_SHADOW_BOLT_VOLLEY), 9s, 15s);
    }
};

struct npc_spectral_trainee_heroic : public npc_gothik_minion_heroic
{
    using npc_gothik_minion_heroic::npc_gothik_minion_heroic;

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_ARCANE_EXPLOSION, 3s, 6s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId == EVENT_ARCANE_EXPLOSION)
            CastAround(SPELL_ARCANE_EXPLOSION, 20.0f, 7s, 9s);
    }
};

struct npc_spectral_death_knight_heroic : public npc_gothik_minion_heroic
{
    using npc_gothik_minion_heroic::npc_gothik_minion_heroic;

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_SUNDER_ARMOR, 5s, 9s);
        _events.ScheduleEvent(EVENT_WHIRLWIND, 8s, 12s);
        _events.ScheduleEvent(EVENT_CLEAVE, 8s, 12s);
        _events.ScheduleEvent(EVENT_MANA_BURN, 14s, 17s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SUNDER_ARMOR:
                CastInMelee(SPELL_SUNDER_ARMOR, 5s, 9s);
                break;
            case EVENT_WHIRLWIND:
                CastAround(SPELL_WHIRLWIND, 5.0f, 20s, 24s);
                break;
            case EVENT_CLEAVE:
                CastInMelee(SPELL_CLEAVE, 8s, 12s);
                break;
            case EVENT_MANA_BURN:
                CastOnRandomPlayer(SPELL_MANA_BURN, 15s, 20s, [this](Player const* player)
                {
                    return player->GetPowerType() == POWER_MANA && player->GetPower(POWER_MANA) > 0 && me->IsWithinCombatRange(player, 30.0f) && me->IsWithinLOSInMap(player);
                });
                break;
            default:
                break;
        }
    }
};

struct npc_spectral_rider_heroic : public npc_gothik_minion_heroic
{
    using npc_gothik_minion_heroic::npc_gothik_minion_heroic;

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_DRAIN_LIFE, 1s);
        _events.ScheduleEvent(EVENT_UNHOLY_FRENZY, 20s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_DRAIN_LIFE:
                if (me->HealthBelowPct(50))
                    RepeatAfterCast(DoCastVictim(SPELL_DRAIN_LIFE), 18s, 25s);
                else
                    _events.Repeat(1s);
                break;
            case EVENT_UNHOLY_FRENZY:
                if (Creature* ally = SelectFrenzyTarget())
                    RepeatAfterCast(DoCast(ally, SPELL_UNHOLY_FRENZY), 20s, 26s);
                else
                    _events.Repeat(2s);
                break;
            default:
                break;
        }
    }

private:
    Creature* SelectFrenzyTarget()
    {
        static constexpr std::array<uint32, 4> Priority = { NPC_H_SPECTRAL_DEATH_KNIGHT, NPC_H_SPECTRAL_RIDER, NPC_H_SPECTRAL_HORSE, NPC_H_GOTHIK };

        std::list<Creature*> const allies = DoFindFriendlyMissingBuff(30.0f, sSpellMgr->GetSpellIdForDifficulty(SPELL_UNHOLY_FRENZY, me));
        for (uint32 entry : Priority)
            for (Creature* ally : allies)
                if (ally != me && ally->GetEntry() == entry && ally->IsAlive() && me->IsWithinLOSInMap(ally))
                    return ally;

        return nullptr;
    }
};

struct npc_spectral_horse_heroic : public npc_gothik_minion_heroic
{
    using npc_gothik_minion_heroic::npc_gothik_minion_heroic;

protected:
    void ScheduleAbilities() override
    {
        _events.ScheduleEvent(EVENT_STOMP, 3s, 6s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId == EVENT_STOMP)
            CastAround(SPELL_STOMP, 10.0f, 12s, 16s);
    }
};

// The soul of a minion flies from the living side over two anchors to a pile of skulls, where it rises again
struct npc_gothik_soul_anchor_heroic : public ScriptedAI
{
    npc_gothik_soul_anchor_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript())
    {
        creature->SetDisableGravity(true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void JustEngagedWith(Unit* /*who*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        switch (spellInfo->Id)
        {
            case SPELL_ANCHOR_1_TRAINEE:
                DoCastAOE(SPELL_ANCHOR_2_TRAINEE, true);
                break;
            case SPELL_ANCHOR_1_DK:
                DoCastAOE(SPELL_ANCHOR_2_DK, true);
                break;
            case SPELL_ANCHOR_1_RIDER:
                DoCastAOE(SPELL_ANCHOR_2_RIDER, true);
                break;
            case SPELL_ANCHOR_2_TRAINEE:
                SendToSkullPile(SPELL_SKULLS_TRAINEE);
                break;
            case SPELL_ANCHOR_2_DK:
                SendToSkullPile(SPELL_SKULLS_DK);
                break;
            case SPELL_ANCHOR_2_RIDER:
                SendToSkullPile(SPELL_SKULLS_RIDER);
                break;
            case SPELL_SKULLS_TRAINEE:
                Raise({ NPC_H_SPECTRAL_TRAINEE });
                break;
            case SPELL_SKULLS_DK:
                Raise({ NPC_H_SPECTRAL_DEATH_KNIGHT });
                break;
            case SPELL_SKULLS_RIDER:
                Raise({ NPC_H_SPECTRAL_RIDER, NPC_H_SPECTRAL_HORSE });
                break;
            default:
                break;
        }
    }

    // The spectral minions belong to Gothik
    void JustSummoned(Creature* summon) override
    {
        if (Creature* gothik = GetGothik())
            gothik->AI()->JustSummoned(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        if (Creature* gothik = GetGothik())
            gothik->AI()->SummonedCreatureDespawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    Creature* GetGothik() const
    {
        return ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_GOTHIK));
    }

    void SendToSkullPile(uint32 spellId)
    {
        std::list<Creature*> skullPiles;
        me->GetCreatureListWithEntryInGrid(skullPiles, NPC_H_SKULL_PILE, 150.0f);
        if (!skullPiles.empty())
            DoCast(Trinity::Containers::SelectRandomContainerElement(skullPiles), spellId, true);
    }

    void Raise(std::vector<uint32> const& entries)
    {
        _scheduler.Schedule(2s, 3s, [this, entries](TaskContext /*context*/)
        {
            if (_instance->GetBossState(BOSS_GOTHIK) != IN_PROGRESS)
                return;

            for (uint32 entry : entries)
                me->SummonCreature(entry, me->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 15s);
        });
    }

    InstanceScript* _instance;
    TaskScheduler _scheduler;
};

// Nobody is hit through the closed gate
class GateFilter
{
public:
    explicit GateFilter(Unit const* caster) : _caster(caster)
    {
        Creature const* creature = caster->ToCreature();
        _gateIsOpen = !creature || !creature->IsAIEnabled() || creature->AI()->GetData(DATA_GATE_IS_OPEN);
    }

    bool operator()(WorldObject const* target) const
    {
        return !_gateIsOpen && !IsOnSameSide(_caster, target);
    }

private:
    Unit const* _caster;
    bool _gateIsOpen;
};

class spell_naxx_heroic_gothik_side : public SpellScript
{
protected:
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if(GateFilter(GetCaster()));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_gothik_side::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_naxx_heroic_gothik_stomp : public spell_naxx_heroic_gothik_side
{
    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_gothik_stomp::FilterTargets, EFFECT_0, TARGET_UNIT_CONE_180_DEG_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_gothik_stomp::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_naxx_heroic_gothik_shadow_bolt_volley : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHADOW_MARK });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if(GateFilter(GetCaster()));
        targets.remove_if(Trinity::UnitAuraCheck(false, sSpellMgr->GetSpellIdForDifficulty(SPELL_SHADOW_MARK, GetCaster())));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_gothik_shadow_bolt_volley::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_naxx_heroic_gothik_mana_burn : public SpellScript
{
    // The effect value is a part of the maximum mana
    void HandleBurn(SpellEffIndex /*effIndex*/)
    {
        static constexpr int32 MaxBurnedMana = 30000;
        SetEffectValue(std::min(MaxBurnedMana, int32(CalculatePct(GetHitUnit()->GetMaxPower(POWER_MANA), GetEffectValue()))));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_naxx_heroic_gothik_mana_burn::HandleBurn, EFFECT_0, SPELL_EFFECT_POWER_BURN);
    }
};
}

void AddSC_boss_gothik_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Gothik;
    RegisterNaxxramasCreatureAI(boss_gothik_heroic);
    RegisterNaxxramasCreatureAI(npc_unrelenting_trainee_heroic);
    RegisterNaxxramasCreatureAI(npc_unrelenting_death_knight_heroic);
    RegisterNaxxramasCreatureAI(npc_unrelenting_rider_heroic);
    RegisterNaxxramasCreatureAI(npc_spectral_trainee_heroic);
    RegisterNaxxramasCreatureAI(npc_spectral_death_knight_heroic);
    RegisterNaxxramasCreatureAI(npc_spectral_rider_heroic);
    RegisterNaxxramasCreatureAI(npc_spectral_horse_heroic);
    RegisterNaxxramasCreatureAI(npc_gothik_soul_anchor_heroic);
    RegisterSpellScript(spell_naxx_heroic_gothik_side);
    RegisterSpellScript(spell_naxx_heroic_gothik_stomp);
    RegisterSpellScript(spell_naxx_heroic_gothik_shadow_bolt_volley);
    RegisterSpellScript(spell_naxx_heroic_gothik_mana_burn);
}
