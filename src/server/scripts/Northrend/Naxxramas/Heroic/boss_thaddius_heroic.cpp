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
#include "GameTime.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"

namespace Naxxramas::Heroic::Thaddius
{
enum Spells
{
    // Stalagg and Feugen
    SPELL_POWER_SURGE               = 130570,
    SPELL_STATIC_FIELD              = 130572,
    SPELL_WAR_STOMP                 = 130574,
    SPELL_MAGNETIC_PULL             = 130596,
    SPELL_MAGNETIC_PULL_EFFECT      = 28337,
    SPELL_ROOT_SELF                 = 75215,

    // Tesla Coil
    SPELL_STALAGG_CHAIN             = 130598,
    SPELL_FEUGEN_CHAIN              = 130599,
    SPELL_TESLA_SHOCK               = 130576,
    SPELL_SHOCK_VISUAL              = 130600,

    // Thaddius
    SPELL_THADDIUS_SPAWN            = 28160,
    SPELL_THADDIUS_LIGHTNING_VISUAL = 28136,
    SPELL_POLARITY_SHIFT            = 130578,
    SPELL_POSITIVE_CHARGE           = 130580,
    SPELL_NEGATIVE_CHARGE           = 130584,
    SPELL_POSITIVE_CHARGE_BONUS     = 130588,
    SPELL_NEGATIVE_CHARGE_BONUS     = 130590,
    SPELL_CHAIN_LIGHTNING           = 130592,
    SPELL_BALL_LIGHTNING            = 130594,
    SPELL_BERSERK                   = 27680
};

enum Texts
{
    // Stalagg and Feugen
    SAY_MINION_AGGRO                = 0,
    SAY_MINION_SLAY                 = 1,
    EMOTE_MINION_DIES               = 3,
    EMOTE_MINION_REVIVED            = 4,

    // Tesla Coil
    EMOTE_COIL_LOSES_LINK           = 0,
    EMOTE_COIL_OVERLOADS            = 1,

    // Thaddius
    SAY_AGGRO                       = 1,
    SAY_SLAY                        = 2,
    SAY_POLARITY_SHIFTED            = 3,
    SAY_DEATH                       = 4,
    SAY_SCREAM                      = 5,
    EMOTE_POLARITY_SHIFTED          = 6
};

enum Phases
{
    PHASE_DORMANT                   = 1,
    PHASE_MINIONS,
    PHASE_TRANSITION,
    PHASE_THADDIUS
};

enum Events
{
    // Stalagg and Feugen
    EVENT_WAR_STOMP                 = 1,
    EVENT_POWER_SURGE,
    EVENT_STATIC_FIELD,

    // Thaddius
    EVENT_SCREAM,
    EVENT_MAGNETIC_PULL,
    EVENT_REVIVE_MINION,
    EVENT_CHECK_RAID,
    EVENT_COILS_OVERLOAD,
    EVENT_COILS_SHOCK,
    EVENT_AWAKEN,
    EVENT_POLARITY_SHIFT,
    EVENT_CHAIN_LIGHTNING,
    EVENT_CHARGE_BONUS,
    EVENT_BERSERK
};

enum Actions
{
    ACTION_MINION_ENGAGED           = 1,
    ACTION_MINION_FALLEN,
    ACTION_RESET_ENCOUNTER,
    ACTION_REVIVE,
    ACTION_COIL_OVERLOADS,
    ACTION_COIL_SHOCKS,
    ACTION_COIL_OFF
};

enum Misc
{
    DATA_FALLEN                     = 1,
    GO_TESLA_COIL_FEUGEN            = 181477,
    GO_TESLA_COIL_STALAGG           = 181478
};

constexpr float CoilLinkRange       = 28.0f;
constexpr float ChargeRadius        = 13.0f;
constexpr float ScreamRange         = 120.0f;
constexpr Milliseconds SlayTextPause = 5s;

uint32 GetSpellForMode(uint32 spellId, Unit const* unit)
{
    return sSpellMgr->GetSpellIdForDifficulty(spellId, unit);
}

// Stalagg and Feugen: both fight at a coil that raises them again as long as the other one lives
struct MinionAI : public ScriptedAI
{
    MinionAI(Creature* creature, uint32 partner, uint32 chain, uint32 coilObject) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _partner(partner), _chain(chain), _coilObject(coilObject),
        _linkTimer(0), _nextSlayText(0), _fallen(false), _overloading(false), _coilOff(false)
    {
        SetBoundary(_instance->GetBossBoundary(BOSS_THADDIUS));
    }

    void Reset() override
    {
        _events.Reset();
        _linkTimer = 0;
        _nextSlayText = 0;
        _overloading = false;
        _coilOff = false;
        StandUp();
        SetCoilObject(true);
    }

    bool CanAIAttack(Unit const* who) const override
    {
        return CheckBoundary(who) && ScriptedAI::CanAIAttack(who);
    }

    uint32 GetData(uint32 id) const override
    {
        return id == DATA_FALLEN && _fallen ? 1 : 0;
    }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_MINION_AGGRO);
        me->setActive(true);
        ScheduleAbilities();

        if (Creature* partner = GetPartner())
            if (partner->IsAlive() && !partner->IsEngaged())
                partner->EngageWithTarget(who);

        if (Creature* thaddius = GetThaddius())
            thaddius->AI()->DoAction(ACTION_MINION_ENGAGED);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        ScriptedAI::EnterEvadeMode(why);

        if (Creature* thaddius = GetThaddius())
            thaddius->AI()->DoAction(ACTION_RESET_ENCOUNTER);
    }

    void JustReachedHome() override
    {
        me->setActive(false);

        // The other one was attacked again while he was still on his way back
        if (Creature* partner = GetPartner())
            if (partner->IsEngaged())
                DoZoneInCombat();
    }

    void KilledUnit(Unit* victim) override
    {
        if (!victim->IsPlayer() || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_MINION_SLAY);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage < me->GetHealth())
            return;

        damage = me->GetHealth() - 1;
        if (_fallen)
            return;

        _fallen = true;
        _overloading = false;
        _events.Reset();
        Talk(EMOTE_MINION_DIES);

        me->InterruptNonMeleeSpells(true);
        me->RemoveAllAuras();
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetControlled(true, UNIT_STATE_ROOT);
        me->SetStandState(UNIT_STAND_STATE_DEAD);

        if (Creature* thaddius = GetThaddius())
            thaddius->AI()->DoAction(ACTION_MINION_FALLEN);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_RESET_ENCOUNTER:
                if (!me->IsAlive())
                    break;

                StandUp(); // nobody walks home while he lies on the ground
                ScriptedAI::EnterEvadeMode(EVADE_REASON_OTHER);
                break;
            case ACTION_REVIVE:
                StandUp();
                Talk(EMOTE_MINION_REVIVED);
                ScheduleAbilities();
                DoZoneInCombat();
                break;
            case ACTION_COIL_OVERLOADS:
                _coilOff = true;
                if (Creature* coil = GetCoil())
                {
                    coil->CastStop();
                    coil->AI()->Talk(EMOTE_COIL_OVERLOADS);
                }
                me->RemoveAurasDueToSpell(_chain);
                break;
            case ACTION_COIL_SHOCKS:
                if (Creature* coil = GetCoil())
                    coil->CastSpell(coil, SPELL_SHOCK_VISUAL, true);
                break;
            case ACTION_COIL_OFF:
                SetCoilObject(false);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_linkTimer <= diff)
        {
            UpdateLink();
            _linkTimer = 1000;
        }
        else
            _linkTimer -= diff;

        if (_fallen || !UpdateVictim() || !CheckInRoom())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WAR_STOMP:
                    DoCastAOE(SPELL_WAR_STOMP, true);
                    _events.Repeat(10s);
                    break;
                case EVENT_POWER_SURGE:
                    DoCastSelf(SPELL_POWER_SURGE, true);
                    _events.Repeat(26s);
                    break;
                case EVENT_STATIC_FIELD:
                    DoCastAOE(SPELL_STATIC_FIELD, true);
                    _events.Repeat(6s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void ScheduleAbilities()
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_WAR_STOMP, 9s);
    }

    EventMap _events;

private:
    Creature* GetThaddius() const { return ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_THADDIUS)); }
    Creature* GetPartner() const { return ObjectAccessor::GetCreature(*me, _instance->GetGuidData(_partner)); }

    // Each of the two has the coil next to his platform
    Creature* GetCoil()
    {
        if (Creature* coil = ObjectAccessor::GetCreature(*me, _coil))
            return coil;

        std::list<Creature*> coils;
        me->GetCreatureListWithEntryInGrid(coils, NPC_H_TESLA_COIL, 200.0f);
        Position const home = me->GetHomePosition();
        auto nearest = std::min_element(coils.begin(), coils.end(), [&home](Creature const* left, Creature const* right) { return left->GetExactDistSq(home) < right->GetExactDistSq(home); });
        if (nearest == coils.end())
            return nullptr;

        _coil = (*nearest)->GetGUID();
        return *nearest;
    }

    void SetCoilObject(bool active)
    {
        if (GameObject* object = me->FindNearestGameObject(_coilObject, 200.0f))
            object->SetGoState(active ? GO_STATE_ACTIVE : GO_STATE_READY);
    }

    void StandUp()
    {
        _fallen = false;
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetReactState(REACT_AGGRESSIVE);
        me->SetFullHealth();
    }

    // The coil holds him with a beam. When he is dragged away from his platform the beam breaks and the coil shocks the raid until he is back
    void UpdateLink()
    {
        if (_coilOff || !me->IsAlive())
            return;

        Creature* coil = GetCoil();
        if (!coil)
            return;

        if (me->IsEngaged() && !_fallen && !me->GetHomePosition().IsInDist(me, CoilLinkRange))
        {
            if (!_overloading)
            {
                _overloading = true;
                coil->CastStop();
                coil->SetImmuneToPC(false);
                coil->AI()->Talk(EMOTE_COIL_LOSES_LINK);
                me->RemoveAurasDueToSpell(_chain);
            }

            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                coil->CastSpell(target, SPELL_TESLA_SHOCK, true);
        }
        else if (_overloading || !me->HasAura(_chain))
        {
            _overloading = false;
            coil->CastStop();
            coil->CombatStop(true);
            coil->SetImmuneToPC(true);
            coil->CastSpell(coil, _chain, true);
        }
    }

    InstanceScript* _instance;
    uint32 const _partner;
    uint32 const _chain;
    uint32 const _coilObject;
    ObjectGuid _coil;
    uint32 _linkTimer;
    uint32 _nextSlayText;
    bool _fallen;
    bool _overloading;
    bool _coilOff;
};

struct npc_stalagg_heroic : public MinionAI
{
    npc_stalagg_heroic(Creature* creature) : MinionAI(creature, DATA_FEUGEN, SPELL_STALAGG_CHAIN, GO_TESLA_COIL_STALAGG) { }

    void ScheduleAbilities() override
    {
        MinionAI::ScheduleAbilities();
        _events.ScheduleEvent(EVENT_POWER_SURGE, 11s);
    }
};

struct npc_feugen_heroic : public MinionAI
{
    npc_feugen_heroic(Creature* creature) : MinionAI(creature, DATA_STALAGG, SPELL_FEUGEN_CHAIN, GO_TESLA_COIL_FEUGEN) { }

    void ScheduleAbilities() override
    {
        MinionAI::ScheduleAbilities();
        _events.ScheduleEvent(EVENT_STATIC_FIELD, 6s);
    }
};

// Only a tool of the two minions: it never fights, never evades and cannot be hurt
struct npc_thaddius_coil_heroic : public ScriptedAI
{
    npc_thaddius_coil_heroic(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

struct boss_thaddius_heroic : public BossAI
{
    boss_thaddius_heroic(Creature* creature) : BossAI(creature, BOSS_THADDIUS), _outOfReach(0), _nextSlayText(0), _someoneInReach(false)
    {
        SetCombatMovement(false);
    }

    void Reset() override
    {
        _Reset();
        _outOfReach = 0;
        _nextSlayText = 0;
        _someoneInReach = false;

        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_STUNNED);
        me->SetImmuneToPC(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFullHealth();
        if (!me->HasAura(SPELL_THADDIUS_SPAWN))
            DoCastSelf(SPELL_THADDIUS_SPAWN, true);

        events.SetPhase(PHASE_DORMANT);
        events.ScheduleEvent(EVENT_SCREAM, 30s, 60s);
    }

    // Only those are in the threat list for his blows who stand at him; without anybody there the whole raid is
    bool CanAIAttack(Unit const* who) const override
    {
        return (!_someoneInReach || me->IsWithinMeleeRange(who)) && BossAI::CanAIAttack(who);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        ResetEncounter();
    }

    void KilledUnit(Unit* victim) override
    {
        if (!victim->IsPlayer() || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        RemoveCharges();

        for (uint32 minion : { DATA_STALAGG, DATA_FEUGEN })
            if (Creature* creature = GetMinion(minion))
            {
                creature->setActive(false);
                if (creature->IsAlive())
                    creature->KillSelf();
            }

        me->setActive(false);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_MINION_ENGAGED:
                if (!events.IsInPhase(PHASE_DORMANT))
                    break;

                events.SetPhase(PHASE_MINIONS);
                if (!instance->CheckRequiredBosses(BOSS_THADDIUS))
                {
                    ResetEncounter();
                    break;
                }

                instance->SetBossState(BOSS_THADDIUS, IN_PROGRESS);
                me->setActive(true);
                for (uint32 minion : { DATA_STALAGG, DATA_FEUGEN })
                    if (Creature* creature = GetMinion(minion))
                        creature->AI()->DoZoneInCombat();
                events.ScheduleEvent(EVENT_MAGNETIC_PULL, 20500ms, 0, PHASE_MINIONS);
                break;
            case ACTION_MINION_FALLEN:
                if (!events.IsInPhase(PHASE_MINIONS))
                    break;

                if (HasFallen(DATA_STALAGG) && HasFallen(DATA_FEUGEN))
                {
                    events.SetPhase(PHASE_TRANSITION);
                    events.CancelEvent(EVENT_REVIVE_MINION);
                    events.CancelEvent(EVENT_MAGNETIC_PULL);
                    events.CancelEvent(EVENT_SCREAM);
                    events.ScheduleEvent(EVENT_CHECK_RAID, 1s, 0, PHASE_TRANSITION);
                    events.ScheduleEvent(EVENT_COILS_OVERLOAD, 10s, 0, PHASE_TRANSITION);
                    events.ScheduleEvent(EVENT_COILS_SHOCK, 12s, 0, PHASE_TRANSITION);
                    events.ScheduleEvent(EVENT_AWAKEN, 14s, 0, PHASE_TRANSITION);
                }
                else
                    events.ScheduleEvent(EVENT_REVIVE_MINION, 5s, 0, PHASE_MINIONS);
                break;
            case ACTION_RESET_ENCOUNTER:
                ResetEncounter();
                break;
            default:
                break;
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason == SPELL_FINISHED_SUCCESSFUL_CAST && spell->Id == GetSpellForMode(SPELL_POLARITY_SHIFT, me))
        {
            Talk(SAY_POLARITY_SHIFTED);
            Talk(EMOTE_POLARITY_SHIFTED);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (events.IsInPhase(PHASE_THADDIUS))
        {
            _someoneInReach = IsSomeoneInReach();
            if (!UpdateVictim())
                return;

            if (_someoneInReach)
                _outOfReach = 0;
            else
                _outOfReach += diff;
        }

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SCREAM:
                    if (me->SelectNearestPlayer(ScreamRange))
                        Talk(SAY_SCREAM);
                    events.Repeat(30s, 60s);
                    break;
                case EVENT_MAGNETIC_PULL:
                    PullTanks();
                    events.Repeat(20500ms);
                    break;
                case EVENT_REVIVE_MINION:
                    for (uint32 minion : { DATA_STALAGG, DATA_FEUGEN })
                        if (HasFallen(minion))
                            GetMinion(minion)->AI()->DoAction(ACTION_REVIVE);
                    break;
                case EVENT_CHECK_RAID:
                    if (!HasLivingPlayers())
                    {
                        ResetEncounter();
                        return;
                    }
                    events.Repeat(1s);
                    break;
                case EVENT_COILS_OVERLOAD:
                    DoMinionAction(ACTION_COIL_OVERLOADS);
                    break;
                case EVENT_COILS_SHOCK:
                    DoCastSelf(SPELL_THADDIUS_LIGHTNING_VISUAL, true);
                    DoMinionAction(ACTION_COIL_SHOCKS);
                    break;
                case EVENT_AWAKEN:
                    Awaken();
                    return;
                case EVENT_POLARITY_SHIFT:
                    me->CastStop();
                    DoCastAOE(SPELL_POLARITY_SHIFT);
                    events.Repeat(30s);
                    break;
                case EVENT_CHAIN_LIGHTNING:
                    if (me->FindCurrentSpellBySpellId(GetSpellForMode(SPELL_POLARITY_SHIFT, me)))
                    {
                        events.Repeat(500ms);
                        break;
                    }
                    DoCastVictim(SPELL_CHAIN_LIGHTNING, true);
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_CHARGE_BONUS:
                    UpdateChargeBonus();
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        if (!events.IsInPhase(PHASE_THADDIUS) || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_someoneInReach)
            DoMeleeAttackIfReady();
        else if (_outOfReach >= 2000)
            DoCastVictim(SPELL_BALL_LIGHTNING);
    }

private:
    Creature* GetMinion(uint32 data) const { return ObjectAccessor::GetCreature(*me, instance->GetGuidData(data)); }

    bool HasFallen(uint32 data) const
    {
        Creature* minion = GetMinion(data);
        return minion && minion->AI()->GetData(DATA_FALLEN);
    }

    void DoMinionAction(int32 action)
    {
        for (uint32 minion : { DATA_STALAGG, DATA_FEUGEN })
            if (Creature* creature = GetMinion(minion))
                creature->AI()->DoAction(action);
    }

    bool HasLivingPlayers() const
    {
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && CheckBoundary(player))
                    return true;

        return false;
    }

    bool IsSomeoneInReach() const
    {
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinMeleeRange(player) && BossAI::CanAIAttack(player))
                    return true;

        return false;
    }

    // Wipe in any phase: he falls asleep again, the minions return to their platforms
    void ResetEncounter()
    {
        if (events.IsInPhase(PHASE_DORMANT) || !me->IsAlive() || instance->GetBossState(BOSS_THADDIUS) == DONE)
            return;

        events.SetPhase(PHASE_DORMANT);
        RemoveCharges();
        _EnterEvadeMode();
        me->SetFacingTo(me->GetHomePosition().GetOrientation());
        Reset();
        me->setActive(false);
        DoMinionAction(ACTION_RESET_ENCOUNTER);
    }

    void Awaken()
    {
        DoMinionAction(ACTION_COIL_OFF);
        DoCastSelf(SPELL_THADDIUS_LIGHTNING_VISUAL, true);
        me->RemoveAurasDueToSpell(SPELL_THADDIUS_SPAWN);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_STUNNED);
        me->SetImmuneToPC(false);
        me->SetReactState(REACT_AGGRESSIVE);

        events.SetPhase(PHASE_THADDIUS);
        events.CancelEvent(EVENT_CHECK_RAID);

        Player* nearest = me->SelectNearestPlayer(200.0f);
        if (!nearest)
        {
            ResetEncounter();
            return;
        }

        Talk(SAY_AGGRO);
        AttackStart(nearest);
        DoZoneInCombat();

        events.ScheduleEvent(EVENT_CHARGE_BONUS, 1s, 0, PHASE_THADDIUS);
        events.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 8s, 0, PHASE_THADDIUS);
        events.ScheduleEvent(EVENT_POLARITY_SHIFT, 10s, 0, PHASE_THADDIUS);
        events.ScheduleEvent(EVENT_BERSERK, 5min, 0, PHASE_THADDIUS);
    }

    // The tanks change their platforms and take over the threat of each other
    void PullTanks()
    {
        Creature* stalagg = GetMinion(DATA_STALAGG);
        Creature* feugen = GetMinion(DATA_FEUGEN);
        if (!stalagg || !feugen || HasFallen(DATA_STALAGG) || HasFallen(DATA_FEUGEN))
            return;

        Unit* stalaggTank = stalagg->GetVictim();
        Unit* feugenTank = feugen->GetVictim();
        if (!stalaggTank || !feugenTank)
            return;

        feugen->CastSpell(feugen, SPELL_MAGNETIC_PULL, true);

        ThreatManager& stalaggThreat = stalagg->GetThreatManager();
        ThreatManager& feugenThreat = feugen->GetThreatManager();
        for (Unit* tank : { stalaggTank, feugenTank })
        {
            float const difference = feugenThreat.GetThreat(tank) - stalaggThreat.GetThreat(tank);
            stalaggThreat.AddThreat(tank, difference, nullptr, true, true);
            feugenThreat.AddThreat(tank, -difference, nullptr, true, true);
            if (stalaggTank == feugenTank)
                break;
        }

        if (stalaggTank == feugenTank)
        {
            feugen->CastSpell(stalaggTank, SPELL_MAGNETIC_PULL_EFFECT, true);
            return;
        }

        feugenTank->CastSpell(stalaggTank, SPELL_MAGNETIC_PULL_EFFECT, true);
        stalaggTank->CastSpell(feugenTank, SPELL_MAGNETIC_PULL_EFFECT, true);

        // They wait on their platforms while the tanks are in the air
        stalagg->AddAura(SPELL_ROOT_SELF, stalagg);
        feugen->AddAura(SPELL_ROOT_SELF, feugen);
        stalagg->AI()->AttackStart(feugenTank);
        feugen->AI()->AttackStart(stalaggTank);
    }

    // One stack for every other player of the same charge who stands close enough
    void UpdateChargeBonus()
    {
        std::vector<Player*> players;
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive())
                    players.push_back(player);

        for (auto const& [charge, bonus] : { std::make_pair(SPELL_POSITIVE_CHARGE, SPELL_POSITIVE_CHARGE_BONUS), std::make_pair(SPELL_NEGATIVE_CHARGE, SPELL_NEGATIVE_CHARGE_BONUS) })
        {
            uint32 const chargeId = GetSpellForMode(charge, me);
            uint32 const bonusId = GetSpellForMode(bonus, me);
            int32 const limit = Is25ManRaid() ? 13 : 5;

            for (Player* player : players)
            {
                int32 neighbours = 0;
                if (player->HasAura(chargeId))
                    neighbours = std::count_if(players.begin(), players.end(), [&](Player* other) { return other != player && other->HasAura(chargeId) && player->GetExactDist(other) <= ChargeRadius; });

                if (!neighbours)
                    player->RemoveAurasDueToSpell(bonusId);
                else
                {
                    if (!player->HasAura(bonusId))
                        player->AddAura(bonusId, player);
                    player->SetAuraStack(bonusId, player, std::min(neighbours, limit));
                }
            }
        }
    }

    void RemoveCharges()
    {
        for (uint32 spell : { SPELL_POSITIVE_CHARGE, SPELL_NEGATIVE_CHARGE, SPELL_POSITIVE_CHARGE_BONUS, SPELL_NEGATIVE_CHARGE_BONUS })
            instance->DoRemoveAurasDueToSpellOnPlayers(GetSpellForMode(spell, me));
    }

    uint32 _outOfReach;
    uint32 _nextSlayText;
    bool _someoneInReach;
};

// 130572, 130573 - Static Field
class spell_naxx_heroic_static_field : public SpellScript
{
    // The burn is a part of the maximum
    void HandleBurn(SpellEffIndex /*effIndex*/)
    {
        SetEffectValue(CalculatePct(GetHitUnit()->GetMaxPower(POWER_MANA), GetEffectValue()));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_naxx_heroic_static_field::HandleBurn, EFFECT_1, SPELL_EFFECT_POWER_BURN);
    }
};

// 130578, 130579 - Polarity Shift
class spell_naxx_heroic_polarity_shift : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_POSITIVE_CHARGE, SPELL_NEGATIVE_CHARGE });
    }

    // Two halves of the raid that never differ by more than one player
    void DealCharges(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !target->IsPlayer(); });

        std::vector<WorldObject*> players(targets.begin(), targets.end());
        Trinity::Containers::RandomShuffle(players);

        size_t half = players.size() / 2;
        if (players.size() % 2)
            half += urand(0, 1);

        for (size_t i = 0; i < half; ++i)
            _positive.insert(players[i]->GetGUID());
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();

        // The old charge is taken away, so that the first damage comes five seconds after the shift
        for (uint32 charge : { SPELL_POSITIVE_CHARGE, SPELL_NEGATIVE_CHARGE })
            target->RemoveAurasDueToSpell(GetSpellForMode(charge, target));

        target->CastSpell(target, _positive.count(target->GetGUID()) ? SPELL_POSITIVE_CHARGE : SPELL_NEGATIVE_CHARGE, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_polarity_shift::DealCharges, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_naxx_heroic_polarity_shift::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }

    GuidSet _positive;
};

// 130580, 130581 - Positive Charge
// 130584, 130585 - Negative Charge
class spell_naxx_heroic_charge_aura : public AuraScript
{
public:
    spell_naxx_heroic_charge_aura(uint32 bonus) : _bonus(bonus) { }

private:
    void RemoveBonus(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RemoveAurasDueToSpell(GetSpellForMode(_bonus, GetTarget()));
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_naxx_heroic_charge_aura::RemoveBonus, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

    uint32 _bonus;
};

// 130582, 130583 - Positive Charge (damage)
// 130586, 130587 - Negative Charge (damage)
class spell_naxx_heroic_charge_damage : public SpellScript
{
public:
    spell_naxx_heroic_charge_damage(uint32 other) : _other(other) { }

private:
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        uint32 const other = GetSpellForMode(_other, GetCaster());
        targets.remove_if([other](WorldObject* target) { return !target->IsPlayer() || !target->ToPlayer()->HasAura(other); });
    }

    // The area spells of players lose damage with more than 10 targets, but every wrong neighbour has to hurt as much as the first
    void HandleHit()
    {
        if (GetHitPlayer() && GetHitDamage() > 0)
            SetHitDamage(GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster()));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_naxx_heroic_charge_damage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
        OnHit.Register(&spell_naxx_heroic_charge_damage::HandleHit);
    }

    uint32 _other;
};
}

void AddSC_boss_thaddius_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Thaddius;
    RegisterNaxxramasCreatureAI(boss_thaddius_heroic);
    RegisterNaxxramasCreatureAI(npc_stalagg_heroic);
    RegisterNaxxramasCreatureAI(npc_feugen_heroic);
    RegisterNaxxramasCreatureAI(npc_thaddius_coil_heroic);
    RegisterSpellScript(spell_naxx_heroic_static_field);
    RegisterSpellScript(spell_naxx_heroic_polarity_shift);
    RegisterSpellScriptWithArgs(spell_naxx_heroic_charge_aura, "spell_naxx_heroic_positive_charge_aura", SPELL_POSITIVE_CHARGE_BONUS);
    RegisterSpellScriptWithArgs(spell_naxx_heroic_charge_aura, "spell_naxx_heroic_negative_charge_aura", SPELL_NEGATIVE_CHARGE_BONUS);
    RegisterSpellScriptWithArgs(spell_naxx_heroic_charge_damage, "spell_naxx_heroic_positive_charge", SPELL_NEGATIVE_CHARGE);
    RegisterSpellScriptWithArgs(spell_naxx_heroic_charge_damage, "spell_naxx_heroic_negative_charge", SPELL_POSITIVE_CHARGE);
}
