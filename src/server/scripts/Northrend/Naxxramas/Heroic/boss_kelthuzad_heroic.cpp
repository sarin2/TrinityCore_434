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
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "PlayerAI.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::KelThuzad
{
enum Texts
{
    SAY_ATTACK              = 7,
    SAY_SLAY                = 8,
    SAY_DEATH               = 9,
    SAY_CHAINS              = 10,
    SAY_FROST_BLAST         = 11,
    SAY_REQUEST_AID         = 12,
    EMOTE_PHASE_TWO         = 13,
    SAY_SUMMON_MINIONS      = 14,
    SAY_DETONATE_MANA       = 15,
    SAY_FREE_MINIONS        = 21,
    EMOTE_BERSERK           = 22,

    // The Lich King
    SAY_ANSWER_REQUEST      = 3,

    // Guardian of Icecrown
    EMOTE_GUARDIAN_FLEE     = 0,
    EMOTE_GUARDIAN_APPEAR   = 1
};

enum Spells
{
    // Kel'Thuzad
    SPELL_VISUAL_CHANNEL    = 29423,
    SPELL_FROSTBOLT         = 130770,
    SPELL_FROSTBOLT_VOLLEY  = 130772,
    SPELL_CHAINS            = 130774,
    SPELL_CHAINS_DUMMY      = 28408,
    SPELL_DETONATE_MANA     = 130776,
    SPELL_DETONATE_MANA_DMG = 130778,
    SPELL_SHADOW_FISSURE    = 130780,
    SPELL_FROST_BLAST       = 130784,
    SPELL_FROST_BLAST_DMG   = 130786,
    SPELL_BERSERK           = 130794,

    // Unstoppable Abomination
    SPELL_MORTAL_WOUND      = 28467,

    // Guardian of Icecrown
    SPELL_BLOOD_TAP         = 130788,

    // Soul Crystal
    SPELL_SHACKLE_UNDEAD    = 130790
};

enum Events
{
    // Phase one
    EVENT_FILL_ALCOVE       = 1,
    EVENT_SOLDIER,
    EVENT_ABOMINATION,
    EVENT_SOUL_WEAVER,
    EVENT_LAST_ATTACKER,
    EVENT_PHASE_TWO,

    // Phase two
    EVENT_FROSTBOLT,
    EVENT_FROSTBOLT_VOLLEY,
    EVENT_SHADOW_FISSURE,
    EVENT_DETONATE_MANA,
    EVENT_FROST_BLAST,
    EVENT_CHAINS,
    EVENT_ATTACK_AGAIN,
    EVENT_CHECK_REACH,
    EVENT_BERSERK,

    // Phase three
    EVENT_ANSWER_REQUEST,
    EVENT_GUARDIAN,
    EVENT_CHECK_RAID
};

enum Phases
{
    PHASE_ONE               = 1,
    PHASE_TWO               = 2 // goes on in the third phase
};

enum Actions
{
    ACTION_BEGIN_ENCOUNTER  = 0, // sent by at_kelthuzad_center
    ACTION_PLAYER_DIED,
    ACTION_BREAK_FREE,
    ACTION_FLEE
};

enum Misc
{
    DATA_ALCOVE             = 1,

    GO_SOUL_CRYSTAL         = 300490
};

enum SummonGroups
{
    SUMMON_GROUP_ALCOVE_10  = 5,
    SUMMON_GROUP_ALCOVE_25  = 15
};

constexpr float WaitingGroupDistance = 30.0f;
constexpr float ShackleDistance = 40.0f;
constexpr float FrostBlastDistance = 10.0f;
constexpr float PhaseThreeHealthPct = 40.0f;
constexpr float StartThreat = 10000.0f;
constexpr uint32 FrostBlastTicks = 4;
constexpr int32 FrostBlastPct = 26;

constexpr Milliseconds PhaseOneDuration = 229s;
constexpr Milliseconds PhaseTwoDelay = 15s;

// Effects that hold a guardian: Freezing Trap, Repentance, Shackle Undead and Turn Evil
constexpr std::array<Mechanics, 4> HoldMechanics = { MECHANIC_FREEZE, MECHANIC_KNOCKOUT, MECHANIC_SHACKLE, MECHANIC_TURN };
constexpr uint32 HoldMechanicMask = (1 << MECHANIC_FREEZE) | (1 << MECHANIC_KNOCKOUT) | (1 << MECHANIC_SHACKLE) | (1 << MECHANIC_TURN);

std::array<NAXData64, 4> const WindowData = { DATA_KELTHUZAD_PORTAL01, DATA_KELTHUZAD_PORTAL02, DATA_KELTHUZAD_PORTAL03, DATA_KELTHUZAD_PORTAL04 };

std::array<Position, 7> const AlcoveCenters =
{{
    { 3768.40f, -5072.00f, 143.65f, 3.73f },
    { 3729.30f, -5044.10f, 143.65f, 4.50f },
    { 3683.00f, -5054.05f, 143.65f, 5.27f },
    { 3654.15f, -5093.48f, 143.65f, 6.07f },
    { 3664.55f, -5140.50f, 143.65f, 0.58f },
    { 3704.00f, -5170.00f, 143.65f, 1.38f },
    { 3751.95f, -5158.90f, 143.65f, 2.18f }
}};

std::array<Position, 4> const GuardianPositions =
{{
    { 3732.60f, -5028.03f, 144.12f, 4.50f },
    { 3777.21f, -5066.18f, 143.73f, 3.73f },
    { 3759.62f, -5172.79f, 143.84f, 2.16f },
    { 3700.70f, -5182.37f, 144.00f, 1.37f }
}};

std::array<Position, 4> const SoulCrystalPositions =
{{
    { 3731.00f, -5035.90f, 143.50f, 4.50f },
    { 3770.50f, -5070.60f, 143.50f, 3.73f },
    { 3755.20f, -5166.10f, 143.50f, 2.16f },
    { 3702.30f, -5174.60f, 143.50f, 1.37f }
}};

// Seconds after the pull in the fight of 2006, whose first phase took 320 seconds
std::vector<uint16> const AbominationTimes10 = { 44, 72, 100, 130, 160, 190, 220, 250, 280, 310 };
std::vector<uint16> const AbominationTimes25 = { 44, 72, 100, 130, 153, 176, 193, 212, 232, 252, 268, 285, 300, 318 };
std::vector<uint16> const SoulWeaverTimes10  = { 48, 76, 104, 134, 164, 194, 224, 254, 282, 306 };
std::vector<uint16> const SoulWeaverTimes25  = { 44, 68, 97, 130, 155, 170, 190, 213, 235, 256, 271, 285, 294, 300 };

struct SoldierWave
{
    uint32 Count;
    Milliseconds FirstInterval;
    Milliseconds LastInterval;
    Milliseconds Step;
};

constexpr Milliseconds FirstSoldierTime = 20s;
constexpr SoldierWave SoldierWave10 = { 70, 6400ms, 3400ms, 100ms };
constexpr SoldierWave SoldierWave25 = { 120, 3750ms, 2000ms, 50ms };

constexpr Milliseconds ShortenTime(Milliseconds time)
{
    return time * PhaseOneDuration.count() / Milliseconds(320s).count();
}

// Healers are the favourite victims of the charmed players
class KelThuzadHeroicCharmedPlayerAI : public SimpleCharmedPlayerAI
{
public:
    KelThuzadHeroicCharmedPlayerAI(Player* player) : SimpleCharmedPlayerAI(player) { }

    Unit* SelectAttackTarget() const override
    {
        Creature* charmer = GetCharmer();
        if (!charmer)
            return nullptr;

        if (Unit* target = charmer->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit)
        {
            Player const* player = unit->ToPlayer();
            return player && CanAIAttack(player) && PlayerAI::IsPlayerHealer(player);
        }))
            return target;

        return charmer->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit) { return unit->GetTypeId() == TYPEID_PLAYER && CanAIAttack(unit); });
    }
};

struct boss_kelthuzad_heroic : public BossAI
{
    boss_kelthuzad_heroic(Creature* creature) : BossAI(creature, BOSS_KELTHUZAD)
    {
        Initialize();
    }

    void Initialize()
    {
        _clock = 0ms;
        _lastVolley = _lastFissure = _lastFrostBlast = _lastChains = Milliseconds(-1h);
        _chainsBlockedUntil = 0ms;
        _nextSlayText = 0ms;
        _soldierCount = 0;
        _filledAlcoves = 0;
        _lastAlcove = 0;
        _guardianCount = 0;
        _phaseThree = false;
        _lastDetonateGUID.Clear();
        _livingPlayers.clear();
        _reachCheck.Reset();
    }

    void Reset() override
    {
        if (!me->IsAlive())
            return;

        _Reset();
        Initialize();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToPC(true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        CleanUp();
        SetWindowState(GO_STATE_READY);
        Reset();
        _DespawnAtEvade();
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_BEGIN_ENCOUNTER || instance->GetBossState(BOSS_KELTHUZAD) != NOT_STARTED)
            return;

        me->SetImmuneToPC(false);
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
        events.SetPhase(PHASE_ONE);
        DoZoneInCombat();
        if (!me->IsEngaged())
        {
            Reset();
            return;
        }

        DoCastAOE(SPELL_VISUAL_CHANNEL);
        Talk(SAY_SUMMON_MINIONS);

        events.ScheduleEvent(EVENT_FILL_ALCOVE, 1ms, 0, PHASE_ONE);
        events.ScheduleEvent(EVENT_SOLDIER, ShortenTime(FirstSoldierTime), 0, PHASE_ONE);
        for (uint16 time : Is25ManRaid() ? AbominationTimes25 : AbominationTimes10)
            events.ScheduleEvent(EVENT_ABOMINATION, ShortenTime(Seconds(time)), 0, PHASE_ONE);
        for (uint16 time : Is25ManRaid() ? SoulWeaverTimes25 : SoulWeaverTimes10)
            events.ScheduleEvent(EVENT_SOUL_WEAVER, ShortenTime(Seconds(time)), 0, PHASE_ONE);
        events.ScheduleEvent(EVENT_LAST_ATTACKER, PhaseOneDuration, 0, PHASE_ONE);
        events.ScheduleEvent(EVENT_PHASE_TWO, PhaseOneDuration + PhaseTwoDelay, 0, PHASE_ONE);
    }

    // The creatures of the alcoves wait and the others get their target from him
    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER || _clock < _nextSlayText)
            return;

        _nextSlayText = _clock + 10s;
        Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        for (Creature* guardian : GetGuardians())
        {
            summons.Despawn(guardian);
            guardian->AI()->DoAction(ACTION_FLEE);
        }

        CleanUp();
        _JustDied();
        Talk(SAY_DEATH);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (events.IsInPhase(PHASE_ONE))
            damage = 0;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_CHAINS_DUMMY)
            CastChains();
    }

    PlayerAI* GetAIForCharmedPlayer(Player* player) override
    {
        return new KelThuzadHeroicCharmedPlayerAI(player);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _clock += Milliseconds(diff);
        events.Update(diff);

        if (events.IsInPhase(PHASE_ONE))
        {
            while (uint32 eventId = events.ExecuteEvent())
                HandlePhaseOneEvent(eventId);
            return;
        }

        if (!_phaseThree && me->HealthBelowPct(PhaseThreeHealthPct))
            StartPhaseThree();

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            // A delayed spell keeps its place in the queue
            Milliseconds const pause = GetPauseBefore(eventId);
            if (pause > 0ms)
            {
                events.Repeat(pause);
                continue;
            }

            HandlePhaseTwoEvent(eventId);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void HandlePhaseOneEvent(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_FILL_ALCOVE:
                FillAlcove(_filledAlcoves++);
                if (_filledAlcoves < AlcoveCenters.size())
                    events.Repeat(800ms);
                break;
            case EVENT_SOLDIER:
            {
                // Players outside of the closed room do not keep up a lost fight
                if (GetPlayers().empty())
                {
                    EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                    break;
                }

                SoldierWave const& wave = Is25ManRaid() ? SoldierWave25 : SoldierWave10;
                SummonAttacker(NPC_H_SOLDIER);
                if (++_soldierCount < wave.Count)
                    events.Repeat(ShortenTime(std::max(wave.FirstInterval - wave.Step * (_soldierCount - 1), wave.LastInterval)));
                break;
            }
            case EVENT_ABOMINATION:
                SummonAttacker(NPC_H_ABOMINATION);
                break;
            case EVENT_SOUL_WEAVER:
                SummonAttacker(NPC_H_SOUL_WEAVER);
                break;
            case EVENT_LAST_ATTACKER:
                Talk(EMOTE_PHASE_TWO);
                Talk(SAY_ATTACK);
                DespawnWaitingGroups();
                break;
            case EVENT_PHASE_TWO:
                StartPhaseTwo();
                break;
            default:
                break;
        }
    }

    void HandlePhaseTwoEvent(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_FROSTBOLT:
                DoCastVictim(SPELL_FROSTBOLT);
                events.Repeat(5s, 8s);
                break;
            case EVENT_FROSTBOLT_VOLLEY:
                _lastVolley = _clock;
                DoCastAOE(SPELL_FROSTBOLT_VOLLEY, true);
                events.Repeat(15s, 17s);
                break;
            case EVENT_SHADOW_FISSURE:
                if (Player* target = SelectPlayer([](Player const* /*player*/) { return true; }))
                {
                    _lastFissure = _clock;
                    DoCast(target, SPELL_SHADOW_FISSURE, true);
                }
                if (Is25ManRaid())
                    events.Repeat(10s, 20s);
                else
                    events.Repeat(15s, 25s);
                break;
            case EVENT_DETONATE_MANA:
                CastDetonateMana();
                if (Is25ManRaid())
                    events.Repeat(20s, 30s);
                else
                    events.Repeat(30s, 40s);
                break;
            case EVENT_FROST_BLAST:
                if (Player* target = SelectPlayer([this](Player const* player) { return player != me->GetVictim(); }))
                {
                    _lastFrostBlast = _clock;
                    Talk(SAY_FROST_BLAST);
                    DoCast(target, SPELL_FROST_BLAST, true);
                }
                if (Is25ManRaid())
                    events.Repeat(30s, 60s);
                else
                    events.Repeat(45s, 60s);
                break;
            case EVENT_CHAINS:
                DoCastSelf(SPELL_CHAINS_DUMMY, true);
                if (Is25ManRaid())
                    events.Repeat(60s, 75s);
                else
                    events.Repeat(75s, 90s);
                break;
            case EVENT_ATTACK_AGAIN:
                me->SetReactState(REACT_AGGRESSIVE);
                break;
            case EVENT_CHECK_REACH:
                _reachCheck.Update(me);
                events.Repeat(1s);
                break;
            case EVENT_BERSERK:
                Talk(EMOTE_BERSERK);
                DoCastSelf(SPELL_BERSERK, true);
                break;
            case EVENT_ANSWER_REQUEST:
                if (Creature* lichKing = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_LICH_KING)))
                    lichKing->AI()->Talk(SAY_ANSWER_REQUEST);
                SetWindowState(GO_STATE_ACTIVE);
                SummonSoulCrystals();
                break;
            case EVENT_GUARDIAN:
                SummonGuardian();
                if (_guardianCount < GetGuardianLimit())
                    events.Repeat(7s);
                break;
            case EVENT_CHECK_RAID:
                CheckGuardians();
                CheckDeadPlayers();
                events.Repeat(1s);
                break;
            default:
                break;
        }
    }

    uint32 GetGuardianLimit() const
    {
        return Is25ManRaid() ? 4 : 2;
    }

    // The raid needs some seconds between two strong spells
    Milliseconds GetPauseBefore(uint32 eventId) const
    {
        Milliseconds end = _clock;
        switch (eventId)
        {
            case EVENT_FROSTBOLT_VOLLEY:
                end = std::max(_lastFrostBlast, _lastFissure) + 5s;
                break;
            case EVENT_FROST_BLAST:
                end = std::max<Milliseconds>(_lastVolley + 8s, _lastChains + 10s);
                break;
            case EVENT_CHAINS:
                end = std::max<Milliseconds>(_lastFrostBlast + 10s, _chainsBlockedUntil);
                break;
            default:
                break;
        }
        return end - _clock;
    }

    void FillAlcove(uint8 index)
    {
        std::list<TempSummon*> summoned;
        me->SummonCreatureGroup((Is25ManRaid() ? SUMMON_GROUP_ALCOVE_25 : SUMMON_GROUP_ALCOVE_10) + index, &summoned);
        for (TempSummon* summon : summoned)
            summon->AI()->SetData(DATA_ALCOVE, index + 1);
    }

    void DespawnWaitingGroups()
    {
        std::vector<Creature*> waiting;
        for (ObjectGuid const& guid : summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->AI() && summon->AI()->GetData(DATA_ALCOVE))
                    waiting.push_back(summon);

        for (Creature* summon : waiting)
            summon->DespawnOrUnsummon();
    }

    // The attackers never come twice in a row out of the same alcove. A soldier runs to the next player, the others to anybody
    void SummonAttacker(uint32 entry)
    {
        uint8 alcove = urand(0, AlcoveCenters.size() - 2);
        if (alcove >= _lastAlcove)
            ++alcove;
        _lastAlcove = alcove;

        Creature* attacker = me->SummonCreature(entry, AlcoveCenters[alcove], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 2 * IN_MILLISECONDS);
        if (!attacker)
            return;

        DoZoneInCombat(attacker);

        std::vector<Player*> players = GetPlayers();
        if (players.empty())
            return;

        Player* target = entry == NPC_H_SOLDIER
            ? *std::min_element(players.begin(), players.end(), [attacker](Player const* left, Player const* right) { return attacker->GetExactDist2dSq(left) < attacker->GetExactDist2dSq(right); })
            : Trinity::Containers::SelectRandomContainerElement(players);
        attacker->GetThreatManager().AddThreat(target, StartThreat, nullptr, true, true);
    }

    void StartPhaseTwo()
    {
        me->CastStop();
        me->RemoveAurasDueToSpell(SPELL_VISUAL_CHANNEL);
        events.SetPhase(PHASE_TWO);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        ResetThreatList();
        me->SetReactState(REACT_AGGRESSIVE);

        events.ScheduleEvent(EVENT_FROSTBOLT, 10s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_SHADOW_FISSURE, 14s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_DETONATE_MANA, 20s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_FROSTBOLT_VOLLEY, 30s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_FROST_BLAST, 50s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_CHAINS, 1min, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_BERSERK, 10min, 0, PHASE_TWO);
    }

    void StartPhaseThree()
    {
        _phaseThree = true;
        Talk(SAY_REQUEST_AID);
        events.ScheduleEvent(EVENT_ANSWER_REQUEST, 3s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_GUARDIAN, 8s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_CHECK_RAID, 8s + 500ms, 0, PHASE_TWO);

        // Nobody is charmed while the tanks pick up the guardians
        _chainsBlockedUntil = _clock + 8s + 7s * (GetGuardianLimit() - 1) + 5s;
    }

    bool IsPossibleTarget(Player const* player) const
    {
        return player->IsAlive() && !player->IsGameMaster() && CheckBoundary(player) && me->IsValidAttackTarget(player);
    }

    // All living players in his room who are not charmed
    std::vector<Player*> GetPlayers() const
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (IsPossibleTarget(player))
                    players.push_back(player);
        return players;
    }

    template<typename Predicate>
    Player* SelectPlayer(Predicate predicate) const
    {
        std::vector<Player*> players = GetPlayers();
        players.erase(std::remove_if(players.begin(), players.end(), [&predicate](Player const* player) { return !predicate(player); }), players.end());
        return players.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(players);
    }

    void CastDetonateMana()
    {
        auto isManaUser = [](Player const* player) { return player->GetPowerType() == POWER_MANA && player->GetMaxPower(POWER_MANA) > 0; };
        Player* target = SelectPlayer([this, isManaUser](Player const* player) { return isManaUser(player) && player->GetGUID() != _lastDetonateGUID; });
        if (!target)
            target = SelectPlayer(isManaUser);
        if (!target)
            return;

        _lastDetonateGUID = target->GetGUID();
        if (roll_chance_i(50))
            Talk(SAY_DETONATE_MANA);
        DoCast(target, SPELL_DETONATE_MANA, true);
    }

    // 10 players: one of them, but not the tank. 25 players: the tank and two others. At least one player always keeps his mind
    void CastChains()
    {
        std::vector<Player*> players = GetPlayers();
        std::vector<Player*> targets;
        auto victim = std::find(players.begin(), players.end(), me->GetVictim());
        size_t count = Is25ManRaid() ? 3 : 1;
        count = std::min(count, players.empty() ? 0 : players.size() - 1);
        if (victim != players.end())
        {
            if (Is25ManRaid() && count)
            {
                targets.push_back(*victim);
                --count;
            }
            players.erase(victim);
        }

        Trinity::Containers::RandomResize(players, count);
        targets.insert(targets.end(), players.begin(), players.end());
        if (targets.empty())
            return;

        _lastChains = _clock;
        Talk(SAY_CHAINS);
        for (Player* target : targets)
            DoCast(target, SPELL_CHAINS, true);

        ResetThreatList();
        me->SetReactState(REACT_PASSIVE);
        events.ScheduleEvent(EVENT_ATTACK_AGAIN, 1s, 0, PHASE_TWO);
    }

    void SetWindowState(GOState state)
    {
        for (NAXData64 data : WindowData)
            if (GameObject* window = ObjectAccessor::GetGameObject(*me, instance->GetGuidData(data)))
                window->SetGoState(state);
    }

    void SummonSoulCrystals()
    {
        for (uint8 i = 0; i < SoulCrystalPositions.size(); i += Is25ManRaid() ? 1 : 2)
            if (GameObject* crystal = me->SummonGameObject(GO_SOUL_CRYSTAL, SoulCrystalPositions[i], QuaternionData::fromEulerAnglesZYX(SoulCrystalPositions[i].GetOrientation(), 0.0f, 0.0f), 0))
                _crystals.push_back(crystal->GetGUID());
    }

    void SummonGuardian()
    {
        Creature* guardian = me->SummonCreature(NPC_H_GUARDIAN_ICECROWN, GuardianPositions[_guardianCount++], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
        if (!guardian)
            return;

        guardian->AI()->Talk(EMOTE_GUARDIAN_APPEAR);
        DoZoneInCombat(guardian);

        // It runs to the player with the highest threat behind the tank
        Unit* target = SelectTarget(SELECT_TARGET_MAXTHREAT, 1, 0.0f, true);
        if (!target)
            target = me->GetVictim();
        if (target)
            guardian->GetThreatManager().AddThreat(target, StartThreat, nullptr, true, true);
    }

    std::vector<Creature*> GetGuardians() const
    {
        std::vector<Creature*> guardians;
        for (ObjectGuid const& guid : summons)
            if (guid.GetEntry() == NPC_H_GUARDIAN_ICECROWN)
                if (Creature* guardian = ObjectAccessor::GetCreature(*me, guid))
                    if (guardian->IsAlive() && guardian->AI())
                        guardians.push_back(guardian);
        return guardians;
    }

    // He only allows half of his guardians to be held
    void CheckGuardians()
    {
        std::vector<Creature*> guardians = GetGuardians();
        uint32 const held = std::count_if(guardians.begin(), guardians.end(), [](Creature const* guardian) { return guardian->HasAuraWithMechanic(HoldMechanicMask); });
        if (held <= GetGuardianLimit() / 2)
            return;

        Talk(SAY_FREE_MINIONS);
        for (Creature* guardian : guardians)
            guardian->AI()->DoAction(ACTION_BREAK_FREE);
    }

    void CheckDeadPlayers()
    {
        GuidSet living;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive())
                    living.insert(player->GetGUID());

        uint32 deaths = 0;
        for (ObjectGuid const& guid : _livingPlayers)
            if (living.find(guid) == living.end())
                if (Player const* player = ObjectAccessor::GetPlayer(*me, guid))
                    if (!player->IsAlive())
                        ++deaths;
        _livingPlayers = std::move(living);

        for (Creature* guardian : GetGuardians())
            for (uint32 i = 0; i < deaths; ++i)
                guardian->AI()->DoAction(ACTION_PLAYER_DIED);
    }

    void CleanUp()
    {
        for (uint32 spellId : { SPELL_CHAINS, SPELL_DETONATE_MANA, SPELL_FROST_BLAST })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(spellId, me));

        for (ObjectGuid const& guid : _crystals)
            if (GameObject* crystal = ObjectAccessor::GetGameObject(*me, guid))
                crystal->Delete();
        _crystals.clear();
    }

    Milliseconds _clock;
    Milliseconds _lastVolley;
    Milliseconds _lastFissure;
    Milliseconds _lastFrostBlast;
    Milliseconds _lastChains;
    Milliseconds _chainsBlockedUntil;
    Milliseconds _nextSlayText;
    uint32 _soldierCount;
    uint8 _filledAlcoves;
    uint8 _lastAlcove;
    uint8 _guardianCount;
    bool _phaseThree;
    ObjectGuid _lastDetonateGUID;
    GuidSet _livingPlayers;
    GuidVector _crystals;
    ReachCheck _reachCheck;
};

// The creatures of the encounter never go back as long as Kel'Thuzad fights. He decides when the fight is lost
struct KelThuzadMinionAI : public ScriptedAI
{
    KelThuzadMinionAI(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (_instance->GetBossState(BOSS_KELTHUZAD) == IN_PROGRESS)
            DoZoneInCombat();
    }

protected:
    bool UpdateMinionVictim()
    {
        if (!me->IsEngaged())
            EnterEvadeMode(EVADE_REASON_NO_HOSTILES);

        return UpdateVictim();
    }

    InstanceScript* const _instance;
    PackReachCheck _reachCheck;
};

struct npc_kelthuzad_minion_heroic : public KelThuzadMinionAI
{
    npc_kelthuzad_minion_heroic(Creature* creature) : KelThuzadMinionAI(creature), _alcove(0), _checkTimer(0) { }

    void SetData(uint32 id, uint32 value) override
    {
        if (id != DATA_ALCOVE)
            return;

        _alcove = value;
        me->SetReactState(REACT_PASSIVE);
    }

    uint32 GetData(uint32 id) const override
    {
        return id == DATA_ALCOVE ? _alcove : 0;
    }

    // One of them is enough to call the whole alcove
    void JustEngagedWith(Unit* who) override
    {
        if (!_alcove)
            return;

        uint32 const alcove = _alcove;
        _alcove = 0;
        me->SetReactState(REACT_AGGRESSIVE);
        me->GetThreatManager().AddThreat(who, StartThreat, nullptr, true, true);

        for (uint32 entry : { NPC_H_SOLDIER_WAITING, NPC_H_ABOMINATION_WAITING, NPC_H_SOUL_WEAVER_WAITING })
        {
            std::list<Creature*> neighbours;
            me->GetCreatureListWithEntryInGrid(neighbours, entry, 60.0f);
            for (Creature* neighbour : neighbours)
                if (neighbour->IsAlive() && neighbour->AI() && neighbour->AI()->GetData(DATA_ALCOVE) == alcove)
                    neighbour->EngageWithTarget(who);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_alcove)
        {
            WatchAlcove(diff);
            return;
        }

        if (!UpdateMinionVictim())
            return;

        UpdateAbilities(diff);
        DoMeleeAttackIfReady();
    }

protected:
    virtual void UpdateAbilities(uint32 /*diff*/) { }

private:
    void WatchAlcove(uint32 diff)
    {
        _checkTimer += diff;
        if (_checkTimer < 500)
            return;

        _checkTimer = 0;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (player && player->IsAlive() && player->IsWithinDist(me, WaitingGroupDistance) && me->CanStartAttack(player, true))
            {
                me->EngageWithTarget(player);
                return;
            }
        }
    }

    uint32 _alcove;
    uint32 _checkTimer;
};

struct npc_kelthuzad_abomination_heroic : public npc_kelthuzad_minion_heroic
{
    npc_kelthuzad_abomination_heroic(Creature* creature) : npc_kelthuzad_minion_heroic(creature), _mortalWoundTimer(5000) { }

protected:
    void UpdateAbilities(uint32 diff) override
    {
        _reachCheck.Update(me, diff);

        _mortalWoundTimer -= std::min(_mortalWoundTimer, diff);
        if (_mortalWoundTimer || !me->IsWithinMeleeRange(me->GetVictim()))
            return;

        DoCastVictim(SPELL_MORTAL_WOUND);
        _mortalWoundTimer = 7500;
    }

private:
    uint32 _mortalWoundTimer;
};

struct npc_kelthuzad_guardian_heroic : public KelThuzadMinionAI
{
    npc_kelthuzad_guardian_heroic(Creature* creature) : KelThuzadMinionAI(creature), _bloodTaps(0) { }

    void JustAppeared() override
    {
        // the tanks have some seconds to pick it up
        _scheduler.Schedule(6s, [this](TaskContext context)
        {
            UpdateBloodTap();
            context.Repeat(2s);
        });
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_PLAYER_DIED:
                if (!me->HasUnitState(UNIT_STATE_CONTROLLED))
                    ++_bloodTaps;
                break;
            case ACTION_BREAK_FREE:
                SetImmuneToHold(true);
                me->RemoveAurasWithMechanic(HoldMechanicMask);
                _scheduler.Schedule(10s, [this](TaskContext /*context*/) { SetImmuneToHold(false); });
                break;
            case ACTION_FLEE:
                _scheduler.CancelAll();
                me->SetReactState(REACT_PASSIVE);
                me->RemoveAllAuras();
                me->CombatStop();
                me->SetImmuneToPC(true);
                Talk(EMOTE_GUARDIAN_FLEE);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(0, me->GetHomePosition());
                me->DespawnOrUnsummon(10s);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 /*id*/) override
    {
        if (type == POINT_MOTION_TYPE && !me->IsEngaged())
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateMinionVictim())
            return;

        _reachCheck.Update(me, diff);
        DoMeleeAttackIfReady();
    }

private:
    void SetImmuneToHold(bool apply)
    {
        for (Mechanics mechanic : HoldMechanics)
            me->ApplySpellImmune(SPELL_BLOOD_TAP, IMMUNITY_MECHANIC, mechanic, apply);
    }

    // It becomes stronger whenever it gets another victim or a member of the raid dies, but never while it is held
    void UpdateBloodTap()
    {
        Unit* victim = me->GetVictim();
        if (!victim || me->HasUnitState(UNIT_STATE_CONTROLLED))
            return;

        if (_lastVictimGUID.IsEmpty())
            _lastVictimGUID = victim->GetGUID();

        bool const newVictim = victim->GetGUID() != _lastVictimGUID;
        if ((!newVictim && !_bloodTaps) || !me->IsWithinMeleeRange(victim))
            return;

        if (DoCastVictim(SPELL_BLOOD_TAP) != SPELL_CAST_OK)
            return;

        if (newVictim)
            _lastVictimGUID = victim->GetGUID();
        else
            --_bloodTaps;
    }

    TaskScheduler _scheduler;
    ObjectGuid _lastVictimGUID;
    uint32 _bloodTaps;
};

// 300490 - Soul Crystal: holds the next guardian, for raids without priests
struct go_kelthuzad_heroic_soul_crystal : public GameObjectAI
{
    go_kelthuzad_heroic_soul_crystal(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        if (me->HasFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE) || player->IsNonMeleeSpellCast(false))
            return true;

        Creature* guardian = SelectGuardian(player);
        if (!guardian)
            return true;

        if (player->CastSpell(guardian, SPELL_SHACKLE_UNDEAD) != SPELL_CAST_OK)
            return true;

        me->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
        ObjectGuid const guid = guardian->GetGUID();
        ObjectGuid const playerGUID = player->GetGUID();
        _scheduler.Schedule(2s, [this, guid, playerGUID](TaskContext context)
        {
            // a cast that has been interrupted does not use up the crystal
            Creature* target = ObjectAccessor::GetCreature(*me, guid);
            if (!target || !target->HasAura(SPELL_SHACKLE_UNDEAD, playerGUID))
            {
                me->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
                return;
            }

            context.Schedule(38s, [this](TaskContext /*context*/) { me->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE); });
        });
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    Creature* SelectGuardian(Player* player) const
    {
        std::list<Creature*> guardians;
        player->GetCreatureListWithEntryInGrid(guardians, NPC_H_GUARDIAN_ICECROWN, ShackleDistance);
        guardians.remove_if([player](Creature* guardian) { return !guardian->IsAlive() || guardian->HasAuraWithMechanic(HoldMechanicMask) || !player->IsWithinLOSInMap(guardian); });
        if (guardians.empty())
            return nullptr;

        return *std::min_element(guardians.begin(), guardians.end(), [player](Creature const* left, Creature const* right) { return player->GetExactDistSq(left) < player->GetExactDistSq(right); });
    }

    TaskScheduler _scheduler;
};

// 130766, 130767 - Wail of Souls
class spell_kelthuzad_heroic_wail_of_souls : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster()->ToUnit();
        if (!caster)
            return;

        uint32 count = caster->GetMap()->Is25ManRaid() ? 2 : 1;
        Unit* victim = caster->GetVictim();
        bool const hitsVictim = victim && std::find(targets.begin(), targets.end(), victim) != targets.end();
        if (hitsVictim)
        {
            targets.remove(victim);
            --count;
        }

        Trinity::Containers::RandomResize(targets, count);
        if (hitsVictim)
            targets.push_back(victim);
        _targets = targets;
    }

    // The players who are hit are the ones who are knocked back
    void CopyTargets(std::list<WorldObject*>& targets)
    {
        targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_kelthuzad_heroic_wail_of_souls::FilterTargets, EFFECT_0, TARGET_UNIT_CONE_ENEMY_24);
        OnObjectAreaTargetSelect.Register(&spell_kelthuzad_heroic_wail_of_souls::CopyTargets, EFFECT_1, TARGET_UNIT_CONE_ENEMY_24);
    }

    std::list<WorldObject*> _targets;
};

// 130776, 130777 - Detonate Mana
class spell_kelthuzad_heroic_detonate_mana : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DETONATE_MANA_DMG });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        target->ModifyPower(POWER_MANA, -CalculatePct(int32(target->GetMaxPower(POWER_MANA)), target->GetMap()->Is25ManRaid() ? 20 : 15));
        target->CastSpell(target, SPELL_DETONATE_MANA_DMG, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_kelthuzad_heroic_detonate_mana::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 130778, 130779 - Detonate Mana
class spell_kelthuzad_heroic_detonate_mana_damage : public SpellScript
{
    // The area spells of players lose damage with more than 10 targets, but a raid must not get away with standing close together
    void HandleHit()
    {
        if (GetHitPlayer() && GetHitDamage() > 0)
            SetHitDamage(GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster()));
    }

    void Register() override
    {
        OnHit.Register(&spell_kelthuzad_heroic_detonate_mana_damage::HandleHit);
    }
};

// 130784 - Frost Blast
class spell_kelthuzad_heroic_frost_blast : public SpellScript
{
    // Every player who is hit passes it on to all others next to him
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        std::list<WorldObject*> chain;
        if (WorldObject* first = GetExplTargetUnit())
        {
            targets.remove(first);
            targets.remove_if([](WorldObject const* target) { return target->GetTypeId() != TYPEID_PLAYER; });
            chain.push_back(first);
            for (WorldObject* link : chain)
            {
                for (auto itr = targets.begin(); itr != targets.end();)
                {
                    if ((*itr)->GetExactDist2d(link) <= FrostBlastDistance)
                    {
                        chain.push_back(*itr);
                        itr = targets.erase(itr);
                    }
                    else
                        ++itr;
                }
            }
        }
        targets = std::move(chain);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_kelthuzad_heroic_frost_blast::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_kelthuzad_heroic_frost_blast::FilterTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

class spell_kelthuzad_heroic_frost_blast_aura : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FROST_BLAST_DMG });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (aurEff->GetTickNumber() > FrostBlastTicks)
            return;

        if (Unit* caster = GetCaster())
            caster->CastSpell(GetTarget(), SPELL_FROST_BLAST_DMG, CastSpellExtraArgs(aurEff).AddSpellBP0(int32(GetTarget()->CountPctFromMaxHealth(FrostBlastPct))));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_kelthuzad_heroic_frost_blast_aura::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 130788 - Blood Tap
class spell_kelthuzad_heroic_blood_tap : public AuraScript
{
    // The guardians grow to double their size at most
    void CalculateScale(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        amount = std::min(amount, 100 / int32(std::max<uint8>(GetStackAmount(), 1)));
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_kelthuzad_heroic_blood_tap::CalculateScale, EFFECT_2, SPELL_AURA_MOD_SCALE);
    }
};
}

void AddSC_boss_kelthuzad_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::KelThuzad;
    RegisterNaxxramasCreatureAI(boss_kelthuzad_heroic);
    RegisterNaxxramasCreatureAI(npc_kelthuzad_minion_heroic);
    RegisterNaxxramasCreatureAI(npc_kelthuzad_abomination_heroic);
    RegisterNaxxramasCreatureAI(npc_kelthuzad_guardian_heroic);
    RegisterGameObjectAI(go_kelthuzad_heroic_soul_crystal);
    RegisterSpellScript(spell_kelthuzad_heroic_wail_of_souls);
    RegisterSpellScript(spell_kelthuzad_heroic_detonate_mana);
    RegisterSpellScript(spell_kelthuzad_heroic_detonate_mana_damage);
    RegisterSpellScript(spell_kelthuzad_heroic_frost_blast);
    RegisterSpellScript(spell_kelthuzad_heroic_frost_blast_aura);
    RegisterSpellScript(spell_kelthuzad_heroic_blood_tap);
}
