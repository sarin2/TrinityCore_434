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
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "naxxramas_heroic.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "WaypointManager.h"

namespace Naxxramas::Heroic::ConstructQuarter
{
enum Spells
{
    // Patchwork Golem
    SPELL_WAR_STOMP             = 130610,
    SPELL_CLEAVE                = 130612,
    SPELL_EXECUTE               = 7160,

    // Bile Retcher
    SPELL_BILE_VOMIT            = 130618,
    SPELL_SLAM                  = 130620,

    // Sludge Belcher, Bile Sludge
    SPELL_ACIDIC_SLUDGE         = 130622,
    SPELL_SUMMON_BILE_SLUDGE    = 130648,
    SPELL_CLONE                 = 130649,

    // Laboratory
    SPELL_MANA_BURN             = 130624,
    SPELL_GREAT_HEAL            = 130626,
    SPELL_CHAIN_LIGHTNING       = 130628,
    SPELL_FEAR                  = 130630,
    SPELL_LIGHTNING_TOTEM       = 130632,
    SPELL_SHOCK                 = 130634,
    SPELL_MIND_FLAY             = 130636,

    // Embalming Slime
    SPELL_EMBALMING_CLOUD       = 130638,

    // Stitched Spewer
    SPELL_SLIME_BOLT            = 130640,
    SPELL_SLIME_BURST           = 130642,
    SPELL_KNOCKBACK             = 130644,

    // Living Poison
    SPELL_EXPLODE               = 130646
};

enum Texts
{
    EMOTE_BELCHES_SLUDGE        = 0
};

enum Events
{
    EVENT_WAR_STOMP             = 1,
    EVENT_CLEAVE,
    EVENT_EXECUTE,
    EVENT_BILE_VOMIT,
    EVENT_SLAM,
    EVENT_ACIDIC_SLUDGE,
    EVENT_SUMMON_BILE_SLUDGE,
    EVENT_MANA_BURN,
    EVENT_GREAT_HEAL,
    EVENT_CHAIN_LIGHTNING,
    EVENT_FEAR,
    EVENT_LIGHTNING_TOTEM,
    EVENT_SHOCK,
    EVENT_MIND_FLAY,
    EVENT_EMBALMING_CLOUD,
    EVENT_SLIME_BOLT,
    EVENT_SLIME_BURST,
    EVENT_KNOCKBACK,
    EVENT_SUMMON_LIVING_POISON
};

enum Misc
{
    DATA_NO_STOMP               = 1,
    DATA_MAY_DIVIDE             = 2,
    DATA_NO_CLEAVE              = 3
};

// Timers in the way of the bosses: one ability at a time, nothing is lost when two are due together
struct ConstructTrashAI : public ScriptedAI
{
    ConstructTrashAI(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        ScheduleEvents();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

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
    virtual void ScheduleEvents() = 0;
    virtual void ExecuteEvent(uint32 eventId) = 0;

    // A group fights together, also when its members stand apart
    void CallGroup(Unit* who, std::initializer_list<uint32> entries, float range)
    {
        for (uint32 entry : entries)
        {
            std::list<Creature*> members;
            me->GetCreatureListWithEntryInGrid(members, entry, range);
            for (Creature* member : members)
                if (member != me && member->IsAlive() && !member->IsEngaged() && !member->IsInEvadeMode() && member->IsWithinLOSInMap(me))
                    member->EngageWithTarget(who);
        }
    }

    Unit* SelectPlayer(float range)
    {
        return SelectTarget(SELECT_TARGET_RANDOM, 0, range, true);
    }

    EventMap _events;
};

struct npc_patchwork_golem_heroic : public ConstructTrashAI
{
    npc_patchwork_golem_heroic(Creature* creature) : ConstructTrashAI(creature), _noStomp(0), _noCleave(0) { }

    void JustEngagedWith(Unit* who) override
    {
        ConstructTrashAI::JustEngagedWith(who);
        CallGroup(who, { NPC_H_PATCHWORK_GOLEM, NPC_H_BILE_RETCHER }, 22.0f);
    }

    void SetData(uint32 id, uint32 value) override
    {
        if (id == DATA_NO_STOMP)
            _noStomp = value;
        else if (id == DATA_NO_CLEAVE)
            _noCleave = value;
    }

    void UpdateAI(uint32 diff) override
    {
        _noStomp = _noStomp > diff ? _noStomp - diff : 0;
        _noCleave = _noCleave > diff ? _noCleave - diff : 0;
        ConstructTrashAI::UpdateAI(diff);
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_CLEAVE, 6s);
        _events.ScheduleEvent(EVENT_WAR_STOMP, 7s);
        _events.ScheduleEvent(EVENT_EXECUTE, 1s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_WAR_STOMP:
                // The golems of a group stomp one after the other
                if (_noStomp)
                {
                    _events.Repeat(Milliseconds(_noStomp));
                    break;
                }
                HoldOthers(DATA_NO_STOMP, 2200);
                DoCastAOE(SPELL_WAR_STOMP, true);
                _events.Repeat(16s);
                break;
            case EVENT_CLEAVE:
                // Their cleaves as well: all at once would kill a tank who holds more than one of them
                if (_noCleave)
                {
                    _events.Repeat(Milliseconds(_noCleave));
                    break;
                }
                HoldOthers(DATA_NO_CLEAVE, 1200);
                DoCastAOE(SPELL_CLEAVE, true);
                _events.Repeat(6s);
                break;
            case EVENT_EXECUTE:
                if (me->IsWithinMeleeRange(me->GetVictim()) && me->EnsureVictim()->HasAuraState(AURA_STATE_HEALTHLESS_20_PERCENT))
                {
                    DoCastVictim(SPELL_EXECUTE, true);
                    _events.Repeat(15s);
                }
                else
                    _events.Repeat(1s);
                break;
            default:
                break;
        }
    }

private:
    void HoldOthers(uint32 ability, uint32 time)
    {
        std::list<Creature*> golems;
        me->GetCreatureListWithEntryInGrid(golems, NPC_H_PATCHWORK_GOLEM, 40.0f);
        for (Creature* golem : golems)
            if (golem != me && golem->IsAlive() && golem->IsAIEnabled())
                golem->AI()->SetData(ability, time);
    }

    uint32 _noStomp;
    uint32 _noCleave;
};

struct npc_bile_retcher_heroic : public ConstructTrashAI
{
    npc_bile_retcher_heroic(Creature* creature) : ConstructTrashAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        ConstructTrashAI::JustEngagedWith(who);
        CallGroup(who, { NPC_H_PATCHWORK_GOLEM, NPC_H_BILE_RETCHER }, 22.0f);
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_BILE_VOMIT, 10s);
        _events.ScheduleEvent(EVENT_SLAM, 15s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_BILE_VOMIT:
                DoCastVictim(SPELL_BILE_VOMIT, true);
                _events.Repeat(15s);
                break;
            case EVENT_SLAM:
                DoCastAOE(SPELL_SLAM, true);
                ResetThreatList();
                _events.Repeat(15s);
                break;
            default:
                break;
        }
    }
};

// Patrol routes of the belchers, the one that ends at the own spawn position is used
uint32 const SludgeBelcherPaths[] = { 977180, 977240, 977360, 977470, 1281360 };

struct npc_sludge_belcher_heroic : public ConstructTrashAI
{
    npc_sludge_belcher_heroic(Creature* creature) : ConstructTrashAI(creature), _sludges(creature) { }

    void JustAppeared() override
    {
        ConstructTrashAI::JustAppeared();

        Position const home = me->GetHomePosition();
        for (uint32 pathId : SludgeBelcherPaths)
        {
            WaypointPath const* path = sWaypointMgr->GetPath(pathId);
            if (!path || path->Nodes.empty() || home.GetExactDist2d(path->Nodes.back().X, path->Nodes.back().Y) > 5.0f)
                continue;

            me->LoadPath(pathId);
            me->SetDefaultMovementType(WAYPOINT_MOTION_TYPE);
            me->GetMotionMaster()->Initialize();
            break;
        }
    }

    void Reset() override
    {
        ConstructTrashAI::Reset();
        _sludges.DespawnAll();
    }

    void JustSummoned(Creature* summon) override
    {
        _sludges.Summon(summon);
        if (Unit* target = SelectPlayer(100.0f))
            summon->AI()->AttackStart(target);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _sludges.Despawn(summon);
    }

    void JustDied(Unit* killer) override
    {
        // Two sludges are set free; they and the living ones go on without him
        for (uint8 i = 0; i < 2; ++i)
        {
            Position position = me->GetPosition();
            me->MovePositionToFirstCollision(position, 3.0f, float(M_PI) * i);
            if (Creature* sludge = me->SummonCreature(NPC_H_BILE_SLUDGE, position, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 5 * MINUTE * IN_MILLISECONDS))
            {
                sludge->AI()->SetData(DATA_MAY_DIVIDE, 1);
                if (killer && !sludge->IsEngaged())
                    sludge->AI()->AttackStart(killer);
            }
        }
        _sludges.clear();
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_ACIDIC_SLUDGE, 2s);
        _events.ScheduleEvent(EVENT_SUMMON_BILE_SLUDGE, 15s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_ACIDIC_SLUDGE:
                if (Unit* target = SelectPlayer(45.0f))
                    DoCast(target, SPELL_ACIDIC_SLUDGE);
                _events.Repeat(6s);
                break;
            case EVENT_SUMMON_BILE_SLUDGE:
                if (_sludges.size() < MaxBileSludges)
                {
                    Talk(EMOTE_BELCHES_SLUDGE);
                    DoCastSelf(SPELL_SUMMON_BILE_SLUDGE, true);
                }
                _events.Repeat(15s);
                break;
            default:
                break;
        }
    }

private:
    static constexpr std::size_t MaxBileSludges = 8;

    SummonList _sludges;
};

struct npc_bile_sludge_heroic : public ScriptedAI
{
    npc_bile_sludge_heroic(Creature* creature) : ScriptedAI(creature), _mayDivide(true) { }

    void SetData(uint32 id, uint32 value) override
    {
        if (id == DATA_MAY_DIVIDE)
            _mayDivide = value != 0;
    }

    void JustSummoned(Creature* summon) override
    {
        // The second half does not divide again
        summon->AI()->SetData(DATA_MAY_DIVIDE, 0);
        if (Unit* victim = me->GetVictim())
            summon->AI()->AttackStart(victim);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_mayDivide || damage >= me->GetHealth() || !me->HealthBelowPctDamaged(15, damage))
            return;

        _mayDivide = false;
        DoCastSelf(SPELL_CLONE, true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->DespawnOrUnsummon();
    }

private:
    bool _mayDivide;
};

// The scientists, assistants and the monstrosity of one table
struct LaboratoryAI : public ConstructTrashAI
{
    LaboratoryAI(Creature* creature) : ConstructTrashAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        ConstructTrashAI::JustEngagedWith(who);
        CallGroup(who, { NPC_H_MAD_SCIENTIST, NPC_H_SURGICAL_ASSISTANT, NPC_H_LIVING_MONSTROSITY }, 16.0f);
    }
};

struct npc_mad_scientist_heroic : public LaboratoryAI
{
    npc_mad_scientist_heroic(Creature* creature) : LaboratoryAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_MANA_BURN, 6s, 10s);
        _events.ScheduleEvent(EVENT_GREAT_HEAL, 10s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_MANA_BURN:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit) { return unit->IsPlayer() && unit->GetPowerType() == POWER_MANA && me->IsWithinDist(unit, 40.0f); }))
                    DoCast(target, SPELL_MANA_BURN);
                _events.Repeat(10s);
                break;
            case EVENT_GREAT_HEAL:
                if (Creature* friendly = SelectWounded())
                {
                    DoCast(friendly, SPELL_GREAT_HEAL);
                    _events.Repeat(10s);
                }
                else
                    _events.Repeat(1s, 3s);
                break;
            default:
                break;
        }
    }

private:
    Creature* SelectWounded() const
    {
        Creature* wounded = nullptr;
        for (uint32 entry : { NPC_H_MAD_SCIENTIST, NPC_H_SURGICAL_ASSISTANT, NPC_H_LIVING_MONSTROSITY })
        {
            std::list<Creature*> friends;
            me->GetCreatureListWithEntryInGrid(friends, entry, 40.0f);
            for (Creature* friendly : friends)
                if (friendly->IsAlive() && friendly->IsInCombat() && friendly->HealthBelowPct(50) && (!wounded || friendly->GetHealthPct() < wounded->GetHealthPct()) && me->IsWithinLOSInMap(friendly))
                    wounded = friendly;
        }
        return wounded;
    }
};

struct npc_living_monstrosity_heroic : public LaboratoryAI
{
    npc_living_monstrosity_heroic(Creature* creature) : LaboratoryAI(creature), _totems(creature) { }

    void Reset() override
    {
        LaboratoryAI::Reset();
        _totems.DespawnAll();
    }

    void JustSummoned(Creature* summon) override
    {
        _totems.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _totems.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _totems.DespawnAll();
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_LIGHTNING_TOTEM, 3s);
        _events.ScheduleEvent(EVENT_CHAIN_LIGHTNING, 5s);
        _events.ScheduleEvent(EVENT_FEAR, 6s, 12s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_LIGHTNING_TOTEM:
                DoCastSelf(SPELL_LIGHTNING_TOTEM);
                _events.Repeat(1min);
                break;
            case EVENT_CHAIN_LIGHTNING:
                if (Unit* target = SelectPlayer(45.0f))
                    DoCast(target, SPELL_CHAIN_LIGHTNING);
                _events.Repeat(10s);
                break;
            case EVENT_FEAR:
                if (Unit* target = SelectPlayer(20.0f))
                    DoCast(target, SPELL_FEAR);
                _events.Repeat(12s);
                break;
            default:
                break;
        }
    }

private:
    SummonList _totems;
};

struct npc_lightning_totem_heroic : public ScriptedAI
{
    npc_lightning_totem_heroic(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_SHOCK, 2500ms);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_SHOCK)
        {
            DoCastAOE(SPELL_SHOCK);
            _events.Repeat(2500ms);
        }
    }

private:
    EventMap _events;
};

struct npc_surgical_assistant_heroic : public LaboratoryAI
{
    npc_surgical_assistant_heroic(Creature* creature) : LaboratoryAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_MIND_FLAY, 2s, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId != EVENT_MIND_FLAY)
            return;

        if (Unit* target = SelectPlayer(40.0f))
            DoCast(target, SPELL_MIND_FLAY);
        _events.Repeat(10s);
    }
};

struct npc_embalming_slime_heroic : public ConstructTrashAI
{
    npc_embalming_slime_heroic(Creature* creature) : ConstructTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_EMBALMING_CLOUD, 1s, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId != EVENT_EMBALMING_CLOUD)
            return;

        DoCastAOE(SPELL_EMBALMING_CLOUD, true);
        _events.Repeat(5s);
    }
};

struct npc_stitched_spewer_heroic : public ConstructTrashAI
{
    npc_stitched_spewer_heroic(Creature* creature) : ConstructTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_SLIME_BOLT, 2s);
        _events.ScheduleEvent(EVENT_KNOCKBACK, 3s);
        _events.ScheduleEvent(EVENT_SLIME_BURST, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SLIME_BOLT:
                if (Unit* target = SelectPlayer(30.0f))
                    DoCast(target, SPELL_SLIME_BOLT);
                _events.Repeat(8s);
                break;
            case EVENT_KNOCKBACK:
                DoCastVictim(SPELL_KNOCKBACK, true);
                _events.Repeat(10s);
                break;
            case EVENT_SLIME_BURST:
                // Has a minimum range, the players at his feet are out of danger
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit) { return unit->IsPlayer() && !me->IsWithinCombatRange(unit, 5.5f) && me->IsWithinCombatRange(unit, 30.0f); }))
                {
                    DoCast(target, SPELL_SLIME_BURST, true);
                    _events.Repeat(9s);
                }
                else
                    _events.Repeat(1s);
                break;
            default:
                break;
        }
    }
};

// Living Poison: crosses the corridor and explodes at everybody who comes close
struct npc_living_poison_heroic : public ScriptedAI
{
    npc_living_poison_heroic(Creature* creature) : ScriptedAI(creature), _checkTimer(0) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 200;
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && me->GetExactDist(player) <= ExplodeRange && me->IsWithinLOSInMap(player))
                {
                    DoCastAOE(SPELL_EXPLODE, true);
                    return;
                }
    }

private:
    static constexpr float ExplodeRange = 5.0f;

    uint32 _checkTimer;
};

struct LivingPoisonPath
{
    Position Start;
    Position Middle;
    Position End;
    Milliseconds MiddleTime;
};

LivingPoisonPath const LivingPoisonPaths[] =
{
    { { 3175.4f, -3134.52f, 293.38f, 4.45f }, { 3167.05f, -3150.39f, 294.06f }, { 3158.18f, -3163.79f, 293.31f }, 5500ms },
    { { 3154.52f, -3125.65f, 293.44f, 4.65f }, { 3149.71f, -3143.0f, 294.06f }, { 3145.94f, -3158.58f, 293.32f }, 6s },
    { { 3128.61f, -3119.23f, 293.42f, 4.72f }, { 3128.87f, -3140.03f, 294.06f }, { 3129.54f, -3156.75f, 293.32f }, 7s }
};

struct npc_living_poison_spawner_heroic : public NullCreatureAI
{
    npc_living_poison_spawner_heroic(Creature* creature) : NullCreatureAI(creature)
    {
        _events.ScheduleEvent(EVENT_SUMMON_LIVING_POISON, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_SUMMON_LIVING_POISON)
            return;

        for (LivingPoisonPath const& path : LivingPoisonPaths)
            SendPoison(path);

        _events.Repeat(6s);
    }

private:
    void SendPoison(LivingPoisonPath const& path)
    {
        Creature* poison = me->SummonCreature(NPC_H_LIVING_POISON, path.Start, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 8500);
        if (!poison)
            return;

        Walk(poison, path.Middle);
        poison->m_Events.AddEventAtOffset([poison, end = path.End]()
        {
            if (!poison->IsAlive())
                return;

            Walk(poison, end);
            poison->DespawnOrUnsummon(Milliseconds(poison->movespline->Duration()) + 500ms);
        }, path.MiddleTime);
    }

    static void Walk(Creature* poison, Position const& destination)
    {
        Movement::MoveSplineInit init(poison);
        init.MoveTo(destination.GetPositionX(), destination.GetPositionY(), destination.GetPositionZ());
        init.SetWalk(true);
        poison->GetMotionMaster()->LaunchMoveSpline(std::move(init));
    }

    EventMap _events;
};

// 130624, 130625 - Mana Burn
class spell_naxx_heroic_mana_burn : public SpellScript
{
    // A part of the maximum mana, the damage has an upper limit
    void HandleBurn(SpellEffIndex effIndex)
    {
        int32 const maxDamage = GetCaster()->GetMap()->Is25ManRaid() ? 28000 : 25000;
        float const damagePerMana = GetSpellInfo()->Effects[effIndex].CalcValueMultiplier(GetCaster());
        int32 const mana = CalculatePct(int32(GetHitUnit()->GetMaxPower(POWER_MANA)), GetEffectValue());
        SetEffectValue(std::min(mana, int32(maxDamage / damagePerMana)));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_naxx_heroic_mana_burn::HandleBurn, EFFECT_0, SPELL_EFFECT_POWER_BURN);
    }
};
}

void AddSC_naxxramas_construct_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::ConstructQuarter;
    RegisterNaxxramasCreatureAI(npc_patchwork_golem_heroic);
    RegisterNaxxramasCreatureAI(npc_bile_retcher_heroic);
    RegisterNaxxramasCreatureAI(npc_sludge_belcher_heroic);
    RegisterNaxxramasCreatureAI(npc_bile_sludge_heroic);
    RegisterNaxxramasCreatureAI(npc_mad_scientist_heroic);
    RegisterNaxxramasCreatureAI(npc_living_monstrosity_heroic);
    RegisterNaxxramasCreatureAI(npc_lightning_totem_heroic);
    RegisterNaxxramasCreatureAI(npc_surgical_assistant_heroic);
    RegisterNaxxramasCreatureAI(npc_embalming_slime_heroic);
    RegisterNaxxramasCreatureAI(npc_stitched_spewer_heroic);
    RegisterNaxxramasCreatureAI(npc_living_poison_heroic);
    RegisterNaxxramasCreatureAI(npc_living_poison_spawner_heroic);
    RegisterSpellScript(spell_naxx_heroic_mana_burn);
}
