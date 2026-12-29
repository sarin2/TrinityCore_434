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
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::Sapphiron
{
enum Texts
{
    EMOTE_AIR_PHASE         = 0,
    EMOTE_GROUND_PHASE      = 1,
    EMOTE_BREATH            = 2,
    EMOTE_BERSERK           = 3
};

enum Spells
{
    SPELL_FROST_AURA            = 130700,
    SPELL_LIFE_DRAIN            = 130702,
    SPELL_CHILL                 = 130704,
    SPELL_CLEAVE                = 130706,
    SPELL_TAIL_SWEEP            = 130708,
    SPELL_ICEBOLT               = 130710,
    SPELL_FROST_BREATH_VISUAL   = 130712,
    SPELL_FROST_BREATH          = 130713,
    SPELL_FROST_BREATH_PLATFORM = 130714, // ignores the line of sight, for those who hide on the entrance platform
    SPELL_BERSERK               = 26662,
    SPELL_DIES                  = 29357
};

enum Events
{
    EVENT_CLEAVE                = 1,
    EVENT_TAIL_SWEEP,
    EVENT_LIFE_DRAIN,
    EVENT_BLIZZARD,
    EVENT_FLIGHT,
    EVENT_LIFTOFF,
    EVENT_ICEBOLT,
    EVENT_BREATH,
    EVENT_EXPLOSION,
    EVENT_LAND,
    EVENT_GROUND,
    EVENT_CHECK_REACH,
    EVENT_BERSERK
};

enum EventGroups
{
    GROUP_GROUND                = 1
};

enum Misc
{
    GO_ICE_BLOCK                = 181247,

    ACTION_BIRTH                = 1, // sent by go_sapphiron_birth
    POINT_FLIGHT                = 1,
    DATA_BLIZZARD_TARGET        = 1
};

constexpr float FlightMinHealthPct = 10.0f;
constexpr float IceboltMinDistance = 12.0f;
constexpr float BlizzardMinDistance = 15.0f;

struct boss_sapphiron_heroic : public BossAI
{
    boss_sapphiron_heroic(Creature* creature) : BossAI(creature, BOSS_SAPPHIRON), _flying(false), _berserkPending(false) { }

    void InitializeAI() override
    {
        if (instance->GetBossState(BOSS_SAPPHIRON) == DONE)
            return;

        if (!instance->GetData(DATA_HAD_SAPPHIRON_BIRTH))
        {
            me->SetVisible(false);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            me->SetReactState(REACT_PASSIVE);
        }

        BossAI::InitializeAI();
    }

    void Reset() override
    {
        _Reset();

        if (_flying)
        {
            _flying = false;
            me->SetReactState(REACT_AGGRESSIVE);
        }

        RemoveIcebolts();
        _berserkPending = false;
        _buffetGUID.Clear();
        _tankGUID.Clear();
        _iceboltTargets.clear();
        _reachCheck.Reset();
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // He lands before he goes home, otherwise he stays above the ground
        if (me->IsAlive() && me->IsHovering())
        {
            me->HandleEmoteCommand(EMOTE_ONESHOT_LAND);
            me->SetHover(false);
        }

        BossAI::EnterEvadeMode(why);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_BIRTH)
            return;

        scheduler.Schedule(23s, [this](TaskContext /*context*/)
        {
            me->SetVisible(true);
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            me->SetReactState(REACT_AGGRESSIVE);
        });
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        DoCastSelf(SPELL_FROST_AURA, true);

        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 15min);
        events.ScheduleEvent(EVENT_FLIGHT, 40s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_LIFE_DRAIN, 12s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_TAIL_SWEEP, 12s, GROUP_GROUND);
        ScheduleGroundEvents();
    }

    // He lands before he dies
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_flying && damage >= me->GetHealth())
            damage = me->GetHealth() - 1;
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        RemoveIcebolts();
        DoCastSelf(SPELL_DIES, true);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_FLIGHT && _flying && !me->IsHovering())
            events.RescheduleEvent(EVENT_LIFTOFF, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CLEAVE:
                    DoCastVictim(SPELL_CLEAVE);
                    events.Repeat(6s, 10s);
                    break;
                case EVENT_TAIL_SWEEP:
                    DoCastAOE(SPELL_TAIL_SWEEP);
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_LIFE_DRAIN:
                    DoCastAOE(SPELL_LIFE_DRAIN);
                    events.Repeat(24s);
                    break;
                case EVENT_BLIZZARD:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                        me->SummonCreature(NPC_H_SAPPHIRON_BLIZZARD, target->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, Is25ManRaid() ? 30 * IN_MILLISECONDS : 22 * IN_MILLISECONDS);
                    events.Repeat(Is25ManRaid() ? 20s : 24s);
                    break;
                case EVENT_FLIGHT:
                    // The last part of the fight takes place on the ground
                    if (me->HealthAbovePct(FlightMinHealthPct))
                        StartFlight();
                    break;
                case EVENT_LIFTOFF:
                    HandleLiftoff();
                    break;
                case EVENT_ICEBOLT:
                    CastIcebolt();
                    break;
                case EVENT_BREATH:
                    Talk(EMOTE_BREATH);
                    DoCastAOE(SPELL_FROST_BREATH_VISUAL);
                    break;
                case EVENT_EXPLOSION:
                    DoCastAOE(SPELL_FROST_BREATH, true);
                    DoCastAOE(SPELL_FROST_BREATH_PLATFORM, true);
                    RemoveIcebolts();
                    break;
                case EVENT_LAND:
                    if (Creature* buffet = ObjectAccessor::GetCreature(*me, _buffetGUID))
                        buffet->DespawnOrUnsummon();
                    me->HandleEmoteCommand(EMOTE_ONESHOT_LAND);
                    me->SetHover(false);
                    break;
                case EVENT_GROUND:
                    HandleGroundPhase();
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    if (_flying)
                        _berserkPending = true;
                    else
                        GoBerserk();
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
    void ScheduleGroundEvents()
    {
        events.ScheduleEvent(EVENT_CLEAVE, 6s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_BLIZZARD, 10s, GROUP_GROUND);
    }

    void StartFlight()
    {
        _flying = true;
        _tankGUID = me->GetVictim() ? me->GetVictim()->GetGUID() : ObjectGuid::Empty;
        events.CancelEventGroup(GROUP_GROUND);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->MovePoint(POINT_FLIGHT, me->GetHomePosition());
        // in case he cannot reach the middle of the room
        events.ScheduleEvent(EVENT_LIFTOFF, 12s);
    }

    void HandleLiftoff()
    {
        Talk(EMOTE_AIR_PHASE);
        me->HandleEmoteCommand(EMOTE_ONESHOT_LIFTOFF);
        me->SetHover(true);

        if (Creature* buffet = DoSummon(NPC_H_SAPPHIRON_WING_BUFFET, me, 0.0f, 0, TEMPSUMMON_MANUAL_DESPAWN))
            _buffetGUID = buffet->GetGUID();

        _iceboltTargets.clear();
        _frozen.clear();
        for (uint8 i = 0; i < (Is25ManRaid() ? 3 : 2); ++i)
            if (Player* target = SelectIceboltTarget())
                _iceboltTargets.push_back(target->GetGUID());

        // With fewer ice blocks they start later, so the length of the flight is the same
        if (Is25ManRaid())
            events.ScheduleEvent(EVENT_ICEBOLT, 8s + 500ms);
        events.ScheduleEvent(EVENT_ICEBOLT, 12s + 500ms);
        events.ScheduleEvent(EVENT_ICEBOLT, 16s + 500ms);
        events.ScheduleEvent(EVENT_BREATH, 18s);
        events.ScheduleEvent(EVENT_EXPLOSION, 25s);
        events.ScheduleEvent(EVENT_LAND, 27s);
        events.ScheduleEvent(EVENT_GROUND, 29s + 500ms);
    }

    void HandleGroundPhase()
    {
        _flying = false;
        Talk(EMOTE_GROUND_PHASE);
        me->SetReactState(REACT_AGGRESSIVE);
        events.ScheduleEvent(EVENT_LIFE_DRAIN, 5s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_TAIL_SWEEP, 10s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_FLIGHT, 60s, 70s, GROUP_GROUND);
        ScheduleGroundEvents();

        if (_berserkPending)
        {
            _berserkPending = false;
            GoBerserk();
        }
    }

    void GoBerserk()
    {
        Talk(EMOTE_BERSERK);
        DoCastSelf(SPELL_BERSERK, true);
        // the damage of an aura is calculated when it is applied
        me->RemoveAurasDueToSpell(sSpellMgr->GetSpellIdForDifficulty(SPELL_FROST_AURA, me));
        DoCastSelf(SPELL_FROST_AURA, true);
    }

    void CastIcebolt()
    {
        Player* target = nullptr;
        if (!_iceboltTargets.empty())
        {
            target = ObjectAccessor::GetPlayer(*me, _iceboltTargets.front());
            _iceboltTargets.erase(_iceboltTargets.begin());
        }

        // a chosen player who died in the meantime is replaced, the raid needs the ice block
        if (!target || !IsPossibleTarget(target))
            target = SelectIceboltTarget();

        if (!target)
            return;

        _frozen.push_back(target->GetGUID());
        DoCast(target, SPELL_ICEBOLT, true);
    }

    bool IsPossibleTarget(Player const* player) const
    {
        return player->IsAlive() && !player->IsGameMaster() && CheckBoundary(player) && me->IsValidAttackTarget(player);
    }

    // The tank is only taken if nobody else is left, and the players should not stand close to each other
    Player* SelectIceboltTarget() const
    {
        std::vector<Player*> chosen;
        for (GuidVector const* list : { &_iceboltTargets, &_frozen })
            for (ObjectGuid const& guid : *list)
                if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                    chosen.push_back(player);

        std::vector<Player*> candidates;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (IsPossibleTarget(player) && std::find(chosen.begin(), chosen.end(), player) == chosen.end())
                    candidates.push_back(player);

        if (candidates.size() > 1)
            candidates.erase(std::remove_if(candidates.begin(), candidates.end(), [this](Player const* player) { return player->GetGUID() == _tankGUID; }), candidates.end());

        if (candidates.empty())
            return nullptr;

        std::vector<Player*> distant;
        for (Player* player : candidates)
            if (std::none_of(chosen.begin(), chosen.end(), [player](Player const* other) { return player->GetExactDist2d(other) < IceboltMinDistance; }))
                distant.push_back(player);

        return Trinity::Containers::SelectRandomContainerElement(distant.empty() ? candidates : distant);
    }

    void RemoveIcebolts()
    {
        instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_ICEBOLT, me));
    }

    GuidVector _iceboltTargets;
    GuidVector _frozen;
    ObjectGuid _buffetGUID;
    ObjectGuid _tankGUID;
    ReachCheck _reachCheck;
    bool _flying;
    bool _berserkPending;
};

struct npc_sapphiron_blizzard_heroic : public ScriptedAI
{
    npc_sapphiron_blizzard_heroic(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetReactState(REACT_PASSIVE);

        _scheduler.Schedule(1ms, [this](TaskContext context)
        {
            DoCastSelf(SPELL_CHILL, true);
            context.Repeat(2s);
        });

        _scheduler.Schedule(1ms, [this](TaskContext context)
        {
            SelectNewTarget();
            context.Repeat(8s, 10s);
        });
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    ObjectGuid GetGUID(int32 id) const override
    {
        return id == DATA_BLIZZARD_TARGET ? _targetGUID : ObjectGuid::Empty;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    // He follows a player who is not close to him, never the same twice and never one who is followed by another blizzard
    void SelectNewTarget()
    {
        std::vector<Creature*> blizzards;
        me->GetCreatureListWithEntryInGrid(blizzards, me->GetEntry(), 200.0f);

        std::vector<Player*> candidates, distant;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsAlive() || player->IsGameMaster() || !player->IsWithinDist(me, 200.0f) || player->GetGUID() == _targetGUID)
                continue;

            if (std::any_of(blizzards.begin(), blizzards.end(), [&](Creature const* blizzard) { return blizzard != me && blizzard->AI() && blizzard->AI()->GetGUID(DATA_BLIZZARD_TARGET) == player->GetGUID(); }))
                continue;

            candidates.push_back(player);
            if (player->GetExactDist2d(me) >= BlizzardMinDistance)
                distant.push_back(player);
        }

        if (candidates.empty())
            return;

        Player* target = Trinity::Containers::SelectRandomContainerElement(distant.empty() ? candidates : distant);
        _targetGUID = target->GetGUID();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(target, 0.1f, 0.0f);
    }

    TaskScheduler _scheduler;
    ObjectGuid _targetGUID;
};

// 130702, 130703 - Life Drain
class spell_sapphiron_heroic_life_drain : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster()->ToUnit();
        if (!caster)
            return;

        uint32 const count = caster->GetMap()->Is25ManRaid() ? 6 : 3;
        targets.remove_if([](WorldObject const* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        // the tank is only taken if the others are not enough
        if (targets.size() > count && caster->GetVictim())
            targets.remove(caster->GetVictim());
        Trinity::Containers::RandomResize(targets, count);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sapphiron_heroic_life_drain::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 130710, 130711 - Icebolt
class spell_sapphiron_heroic_icebolt : public AuraScript
{
    // Nothing made of frost can hurt a player inside the ice: neither the aura nor the breath nor the next icebolt
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->ApplySpellImmune(GetId(), IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_FROST, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->ApplySpellImmune(GetId(), IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_FROST, false);
        if (GameObject* block = ObjectAccessor::GetGameObject(*GetTarget(), _blockGUID))
            block->Delete();
    }

    // The block appears as soon as the player stands on the ground
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (!_blockGUID.IsEmpty() || GetTarget()->isMoving())
            return;

        if (GameObject* block = GetTarget()->SummonGameObject(GO_ICE_BLOCK, GetTarget()->GetPosition(), QuaternionData(), 25))
            _blockGUID = block->GetGUID();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_sapphiron_heroic_icebolt::HandleApply, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_sapphiron_heroic_icebolt::HandleRemove, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_sapphiron_heroic_icebolt::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }

    ObjectGuid _blockGUID;
};

// 130714 - Frost Breath
class spell_sapphiron_heroic_frost_breath_platform : public SpellScript
{
    // Behind the stairs at the entrance nobody is in the sight of the breath
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return target->GetPositionY() > -5330.0f; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sapphiron_heroic_frost_breath_platform::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

// 130716 - Sapphiron's Wing Buffet
class spell_sapphiron_heroic_wing_buffet : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        uint32 const icebolt = sSpellMgr->GetSpellIdForDifficulty(SPELL_ICEBOLT, GetCaster());
        targets.remove_if([icebolt](WorldObject* target) { return !target->ToUnit() || target->ToUnit()->HasAura(icebolt); });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sapphiron_heroic_wing_buffet::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_sapphiron_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Sapphiron;
    RegisterNaxxramasCreatureAI(boss_sapphiron_heroic);
    RegisterNaxxramasCreatureAI(npc_sapphiron_blizzard_heroic);
    RegisterSpellScript(spell_sapphiron_heroic_life_drain);
    RegisterSpellScript(spell_sapphiron_heroic_icebolt);
    RegisterSpellScript(spell_sapphiron_heroic_frost_breath_platform);
    RegisterSpellScript(spell_sapphiron_heroic_wing_buffet);
}
