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

#include "firelands.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "WaypointManager.h"

namespace Firelands::Shannox
{
enum Texts
{
    // Shannox
    SAY_INTRO               = 0,
    SAY_AGGRO               = 1,
    SAY_HURL_SPEAR          = 2,
    SAY_FACE_RAGE           = 3,
    SAY_MAGMA_RUPTURE       = 4,
    SAY_RIPLIMB_DEATH       = 5,
    SAY_RAGEFACE_DEATH      = 6,
    SAY_SLAY                = 7,
    SAY_DEATH               = 8,
    SAY_HUNT                = 9,
    EMOTE_HUNTING_HORN_1    = 10, // used by the instance script
    EMOTE_HUNTING_HORN_2    = 11  // used by the instance script
};

enum Spells
{
    // Shannox
    SPELL_ARCING_SLASH                  = 99931,
    SPELL_THROW_CRYSTAL_PRISON_TRAP     = 99836,
    SPELL_THROW_IMMOLATION_TRAP         = 99839,
    SPELL_SUMMON_SPEAR                  = 99978,
    SPELL_HURL_SPEAR                    = 100002,
    SPELL_CALL_SPEAR                    = 100663,
    SPELL_MAGMA_RUPTURE_SHANNOX         = 99840,
    SPELL_FRENZY                        = 100522,
    SPELL_BERSERK                       = 26662,
    SPELL_JAGGED_TEAR                   = 99937,

    // Riplimb and Rageface
    SPELL_SEPARATION_ANXIETY            = 99835,
    SPELL_FRENZIED_DEVOTION             = 100064,
    SPELL_FEEDING_FRENZY                = 100655,
    SPELL_WARY                          = 100167,

    // Riplimb
    SPELL_LIMB_RIP                      = 99832,
    SPELL_FETCH_SPEAR                   = 100026,

    // Rageface
    SPELL_RAGE                          = 100415,
    SPELL_FACE_RAGE_JUMP                = 99945,
    SPELL_FACE_RAGE                     = 99947,
    SPELL_FACE_RAGE_VULNERABILITY       = 100129,

    // Spear of Shannox
    SPELL_SPEAR_TARGET                  = 99988,
    SPELL_SPEAR_VISUAL                  = 100005,
    SPELL_MAGMA_FLARE                   = 100495,
    SPELL_MAGMA_RUPTURE_MISSILE         = 99841,

    // Traps
    SPELL_CRYSTAL_PRISON_TRAP_EFFECT    = 99837,
    SPELL_IMMOLATION_TRAP_EFFECT        = 99838
};

enum Events
{
    // Shannox
    EVENT_ARCING_SLASH                  = 1,
    EVENT_THROW_IMMOLATION_TRAP,
    EVENT_THROW_CRYSTAL_PRISON_TRAP,
    EVENT_HURL_SPEAR,
    EVENT_MAGMA_RUPTURE,
    EVENT_CHECK_HOUNDS,
    EVENT_BERSERK,

    // Riplimb
    EVENT_LIMB_RIP,
    EVENT_FETCH_SPEAR,
    EVENT_COLLAPSE,
    EVENT_REVIVE,

    // Rageface
    EVENT_CHANGE_TARGET,
    EVENT_RAGE,
    EVENT_FACE_RAGE
};

enum Actions
{
    // Shannox
    ACTION_START_HUNT                   = 1, // used by the instance script
    ACTION_RIPLIMB_DIED,
    ACTION_RIPLIMB_REVIVED,
    ACTION_RAGEFACE_DIED,
    ACTION_SPEAR_RETURNED,
    ACTION_FACE_RAGE,

    // Riplimb and Rageface
    ACTION_FRENZIED_DEVOTION,

    // Riplimb
    ACTION_FETCH_SPEAR
};

enum MiscData
{
    PATH_HUNT                           = 5369100,

    // Fires erupting around the spear. The amount and the pattern are based on estimations
    ERUPTION_ARMS                       = 3,
    ERUPTION_STEPS                      = 12,

    // Each hit of Face Rage is stronger than the previous one
    FACE_RAGE_DAMAGE_INCREASE           = 500
};

static constexpr float const SeparationDistance = 60.0f;
static constexpr float const TrapTriggerDistance = 2.5f;
static constexpr float const SpearInteractionDistance = 4.0f;

// Achievement "Bucket List": Shannox has to be led to all of these places during a single fight
struct BucketListPlace
{
    uint32 AreaId;
    uint32 WorldStateId;
};

std::array<BucketListPlace, 5> const BucketListPlaces =
{{
    { 5765, 5983 }, // Flame Breach
    { 5764, 5984 }, // Beth'tilac's Lair
    { 5766, 5985 }, // Shatterstone
    { 5821, 5986 }, // Path of Corruption
    { 5791, 5987 }  // Ridge of Ancient Flame
}};

struct boss_shannox : public BossAI
{
    boss_shannox(Creature* creature) : BossAI(creature, DATA_SHANNOX), _hunting(false), _hasSpear(true), _devoted(false), _huntTalkTimer(0), _visitedPlaces(0) { }

    void JustAppeared() override
    {
        BossAI::JustAppeared();
        SummonHounds();

        if (instance->GetData(DATA_SHANNOX_HUNTING))
            StartHunt();
    }

    void Reset() override
    {
        BossAI::Reset();
        _hasSpear = true;
        _devoted = false;
        SetEquipmentSlots(true);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_CRYSTAL_PRISON_TRAP_EFFECT);
    }

    void JustEngagedWith(Unit* who) override
    {
        // Shannox is patrolling through the Firelands. Resume the hunt where it has been interrupted
        me->SetHomePosition(me->GetPosition());

        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        summons.DoZoneInCombat();

        events.ScheduleEvent(EVENT_ARCING_SLASH, 4s, 8s);
        events.ScheduleEvent(EVENT_THROW_CRYSTAL_PRISON_TRAP, 8s + 500ms);
        events.ScheduleEvent(EVENT_THROW_IMMOLATION_TRAP, 13s);
        events.ScheduleEvent(EVENT_HURL_SPEAR, 20s);
        events.ScheduleEvent(EVENT_CHECK_HOUNDS, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);

        _visitedPlaces = 0;
        for (BucketListPlace const& place : BucketListPlaces)
            instance->DoUpdateWorldState(place.WorldStateId, 0);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        DisengageEncounterFrames();
        BossAI::EnterEvadeMode(why);
    }

    void JustReachedHome() override
    {
        BossAI::JustReachedHome();
        SummonHounds();
        if (_hunting)
            StartHunt();
    }

    void JustDied(Unit* killer) override
    {
        DisengageEncounterFrames();
        BossAI::JustDied(killer);
        Talk(SAY_DEATH);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_CRYSTAL_PRISON_TRAP_EFFECT);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        switch (summon->GetEntry())
        {
            case NPC_RIPLIMB:
            case NPC_RAGEFACE:
                if (me->IsEngaged())
                    DoZoneInCombat(summon);
                break;
            case NPC_SPEAR_OF_SHANNOX:
                summon->SetReactState(REACT_PASSIVE);
                summon->CastSpell(summon, SPELL_SPEAR_TARGET, true);
                _spearGUID = summon->GetGUID();
                break;
            default:
                break;
        }
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_START_HUNT:
                if (_hunting || me->IsEngaged() || !me->IsAlive())
                    break;
                Talk(SAY_INTRO);
                StartHunt();
                break;
            case ACTION_RIPLIMB_DIED:
                Talk(SAY_RIPLIMB_DEATH);
                DoCastSelf(SPELL_FRENZY, true);
                RecallSpear();
                events.CancelEvent(EVENT_HURL_SPEAR);
                events.RescheduleEvent(EVENT_MAGMA_RUPTURE, 10s);
                break;
            case ACTION_RIPLIMB_REVIVED:
                events.CancelEvent(EVENT_MAGMA_RUPTURE);
                events.RescheduleEvent(EVENT_HURL_SPEAR, 20s);
                if (_devoted)
                    if (Creature* riplimb = instance->GetCreature(DATA_RIPLIMB))
                        if (riplimb->IsAIEnabled())
                            riplimb->AI()->DoAction(ACTION_FRENZIED_DEVOTION);
                break;
            case ACTION_RAGEFACE_DIED:
                Talk(SAY_RAGEFACE_DEATH);
                DoCastSelf(SPELL_FRENZY, true);
                break;
            case ACTION_SPEAR_RETURNED:
                TakeSpear();
                break;
            case ACTION_FACE_RAGE:
                Talk(SAY_FACE_RAGE);
                break;
            default:
                break;
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_devoted && me->HealthBelowPctDamaged(30, damage))
        {
            _devoted = true;
            for (uint32 hound : { DATA_RIPLIMB, DATA_RAGEFACE })
                if (Creature* creature = instance->GetCreature(hound))
                    if (creature->IsAlive() && creature->IsAIEnabled())
                        creature->AI()->DoAction(ACTION_FRENZIED_DEVOTION);
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_HURL_SPEAR || target->GetGUID() != _spearGUID)
            return;

        if (Creature* spear = target->ToCreature())
        {
            spear->CastSpell(spear, SPELL_SPEAR_VISUAL, true);
            spear->CastSpell(spear, SPELL_MAGMA_FLARE, CastSpellExtraArgs(TRIGGERED_FULL_MASK).SetOriginalCaster(me->GetGUID()));
            StartEruptions(spear->GetPosition());
            instance->SetData(DATA_CHARGE_FOCUS, NPC_DULL_EMBERSTONE_FOCUS);
        }

        if (Creature* riplimb = instance->GetCreature(DATA_RIPLIMB))
            if (riplimb->IsAlive() && riplimb->IsAIEnabled())
                riplimb->AI()->DoAction(ACTION_FETCH_SPEAR);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        switch (spell->Id)
        {
            case SPELL_HURL_SPEAR:
                if (reason == SPELL_FINISHED_SUCCESSFUL_CAST)
                {
                    SetEquipmentSlots(false, EQUIP_UNEQUIP);
                    Talk(SAY_HURL_SPEAR);
                }
                else if (reason == SPELL_FINISHED_CANCELED && !_hasSpear)
                    TakeSpear();
                break;
            case SPELL_MAGMA_RUPTURE_SHANNOX:
                if (reason == SPELL_FINISHED_SUCCESSFUL_CAST)
                    StartEruptions(me->GetPosition());
                break;
            default:
                break;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_ARCING_SLASH:
                // Shannox can only use his slash while he is wielding his spear
                if (_hasSpear)
                {
                    DoCastVictim(SPELL_ARCING_SLASH);
                    events.Repeat(11s, 13s + 500ms);
                }
                else
                    events.Repeat(1s);
                break;
            case EVENT_THROW_IMMOLATION_TRAP:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                    DoCast(target, SPELL_THROW_IMMOLATION_TRAP);
                events.Repeat(25s);
                break;
            case EVENT_THROW_CRYSTAL_PRISON_TRAP:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                    DoCast(target, SPELL_THROW_CRYSTAL_PRISON_TRAP);
                events.Repeat(25s + 500ms, 28s);
                break;
            case EVENT_HURL_SPEAR:
                if (_hasSpear)
                {
                    HurlSpear();
                    events.Repeat(42s);
                }
                else
                    events.Repeat(1s);
                break;
            case EVENT_MAGMA_RUPTURE:
                Talk(SAY_MAGMA_RUPTURE);
                DoCastAOE(SPELL_MAGMA_RUPTURE_SHANNOX);
                events.Repeat(15s);
                break;
            case EVENT_CHECK_HOUNDS:
                for (uint32 data : { DATA_RIPLIMB, DATA_RAGEFACE })
                {
                    Creature* hound = instance->GetCreature(data);
                    if (!hound || !hound->IsAlive() || hound->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
                        continue;

                    if (!me->IsWithinDist(hound, SeparationDistance))
                    {
                        DoCastSelf(SPELL_SEPARATION_ANXIETY, true);
                        hound->CastSpell(hound, SPELL_SEPARATION_ANXIETY, true);
                    }
                }
                events.Repeat(1s);
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsEngaged() && _hunting)
        {
            _huntTalkTimer += diff;
            if (_huntTalkTimer >= 90 * IN_MILLISECONDS)
            {
                _huntTalkTimer = 0;
                if (me->SelectNearestPlayer(100.0f))
                    Talk(SAY_HUNT);
            }
        }

        if (me->IsEngaged())
        {
            for (std::size_t i = 0; i < BucketListPlaces.size(); ++i)
            {
                if ((_visitedPlaces & (1 << i)) || me->GetAreaId() != BucketListPlaces[i].AreaId)
                    continue;

                _visitedPlaces |= 1 << i;
                instance->DoUpdateWorldState(BucketListPlaces[i].WorldStateId, 1);
            }
        }

        BossAI::UpdateAI(diff);
    }

private:
    // Shannox and his hounds are walking in circles on the road around the Molten Fields.
    // The hunt has to be continued at the closest point of the path after leaving combat.
    void StartHunt()
    {
        _hunting = true;
        me->setActive(true);

        WaypointPath const* path = sWaypointMgr->GetPath(PATH_HUNT);
        if (!path || path->Nodes.empty())
            return;

        // Do not walk through the rocks at the border of the road if there is a free way to another point
        auto getDistance = [this](WaypointNode const& node)
        {
            return std::make_pair(!me->IsWithinLOS(node.X, node.Y, node.Z + 2.0f), me->GetExactDist2dSq(node.X, node.Y));
        };
        auto closestNode = std::min_element(path->Nodes.begin(), path->Nodes.end(), [&getDistance](WaypointNode const& left, WaypointNode const& right)
        {
            return getDistance(left) < getDistance(right);
        });

        me->GetMotionMaster()->MoveIdle(); // the active generator must not use the path while it is being changed
        _huntPath.Id = path->Id;
        _huntPath.Nodes.assign(closestNode, path->Nodes.end());
        _huntPath.Nodes.insert(_huntPath.Nodes.end(), path->Nodes.begin(), closestNode);
        me->GetMotionMaster()->MovePath(_huntPath, true);
    }

    void SummonHounds()
    {
        for (uint32 entry : { NPC_RIPLIMB, NPC_RAGEFACE })
        {
            float angle = entry == NPC_RIPLIMB ? float(M_PI_4) : -float(M_PI_4);
            if (Creature* hound = DoSummon(entry, me->GetNearPosition(6.0f, angle), 0, TEMPSUMMON_MANUAL_DESPAWN))
                hound->GetMotionMaster()->MoveFollow(me, 6.0f, angle);
        }
    }

    void DisengageEncounterFrames()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        for (uint32 data : { DATA_RIPLIMB, DATA_RAGEFACE })
            if (Creature* hound = instance->GetCreature(data))
                instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, hound);
    }

    void HurlSpear()
    {
        Creature* riplimb = instance->GetCreature(DATA_RIPLIMB);
        if (!riplimb || !riplimb->IsAlive())
            return;

        // The spear is being thrown at a random location close to Riplimb
        _spearGUID.Clear();
        DoCast(riplimb, SPELL_SUMMON_SPEAR, true);
        if (Creature* spear = ObjectAccessor::GetCreature(*me, _spearGUID))
        {
            _hasSpear = false;
            DoCast(spear, SPELL_HURL_SPEAR);
        }
    }

    void TakeSpear()
    {
        _hasSpear = true;
        SetEquipmentSlots(true);
        summons.DespawnEntry(NPC_SPEAR_OF_SHANNOX);
        _spearGUID.Clear();
    }

    // Riplimb is not able to bring the spear back anymore
    void RecallSpear()
    {
        if (_hasSpear)
            return;

        if (Creature* spear = ObjectAccessor::GetCreature(*me, _spearGUID))
            DoCast(spear, SPELL_CALL_SPEAR, true);
        TakeSpear();
    }

    // Fires are erupting around the spear in a spiral
    void StartEruptions(Position const& center)
    {
        float const startAngle = frand(0.0f, float(M_PI) * 2.0f);
        for (uint32 step = 0; step < ERUPTION_STEPS; ++step)
        {
            me->m_Events.AddEventAtOffset([this, center, startAngle, step]()
            {
                if (!me->IsAlive() || !me->IsEngaged())
                    return;

                for (uint32 arm = 0; arm < ERUPTION_ARMS; ++arm)
                {
                    float const angle = startAngle + arm * (float(M_PI) * 2.0f / float(ERUPTION_ARMS)) + step * 0.35f;
                    float const distance = 4.0f + step * 2.75f;
                    Position destination = center;
                    destination.m_positionX += distance * std::cos(angle);
                    destination.m_positionY += distance * std::sin(angle);
                    me->UpdateAllowedPositionZ(destination.m_positionX, destination.m_positionY, destination.m_positionZ);
                    me->CastSpell(destination, SPELL_MAGMA_RUPTURE_MISSILE, true);
                }
            }, Milliseconds(400 * step));
        }
    }

    bool _hunting;
    bool _hasSpear;
    bool _devoted;
    ObjectGuid _spearGUID;
    uint32 _huntTalkTimer;
    uint8 _visitedPlaces;
    WaypointPath _huntPath;
};

struct npc_shannox_hound : public ScriptedAI
{
    npc_shannox_hound(Creature* creature) : ScriptedAI(creature), instance(creature->GetInstanceScript()) { }

    void JustEngagedWith(Unit* who) override
    {
        if (Creature* shannox = instance->GetCreature(DATA_SHANNOX))
            if (!shannox->IsEngaged())
                shannox->EngageWithTarget(who);

        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, me->GetEntry() == NPC_RIPLIMB ? 2 : 3);
        if (IsHeroic())
            DoCastSelf(SPELL_FEEDING_FRENZY, true);

        ScheduleEvents();
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // Shannox despawns and resummons his hounds when he leaves combat
        Creature* shannox = instance->GetCreature(DATA_SHANNOX);
        if (shannox && shannox->IsAlive() && shannox->IsEngaged() && shannox->IsAIEnabled())
            shannox->AI()->EnterEvadeMode(why);
        else if (_EnterEvadeMode(why))
        {
            events.Reset();
            if (shannox && shannox->IsAlive())
                me->GetMotionMaster()->MoveFollow(shannox, 6.0f, me->GetEntry() == NPC_RIPLIMB ? float(M_PI_4) : -float(M_PI_4));
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        events.Reset();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        if (Creature* shannox = instance->GetCreature(DATA_SHANNOX))
            if (shannox->IsAlive() && shannox->IsAIEnabled())
                shannox->AI()->DoAction(me->GetEntry() == NPC_RIPLIMB ? ACTION_RIPLIMB_DIED : ACTION_RAGEFACE_DIED);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_FRENZIED_DEVOTION)
            DoCastSelf(SPELL_FRENZIED_DEVOTION, true);
    }

    virtual void ScheduleEvents() = 0;

protected:
    InstanceScript* instance;
    EventMap events;
};

struct npc_shannox_riplimb : public npc_shannox_hound
{
    npc_shannox_riplimb(Creature* creature) : npc_shannox_hound(creature), _fetchState(FetchState::None), _collapsed(false) { }

    void ScheduleEvents() override
    {
        events.ScheduleEvent(EVENT_LIMB_RIP, 5s + 500ms, 9s);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_FETCH_SPEAR)
        {
            if (_collapsed)
                return;

            _fetchState = FetchState::MovingToSpear;
            me->AttackStop();
            me->SetReactState(REACT_PASSIVE);
            events.ScheduleEvent(EVENT_FETCH_SPEAR, 1s);
        }
        else
            npc_shannox_hound::DoAction(action);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_collapsed)
        {
            damage = 0;
            return;
        }

        // Riplimb cannot be slain on heroic difficulty as long as Shannox is alive
        if (!IsHeroic() || damage < me->GetHealth())
            return;

        Creature* shannox = instance->GetCreature(DATA_SHANNOX);
        if (!shannox || !shannox->IsAlive())
            return;

        damage = me->GetHealth() - 1;
        _collapsed = true;
        events.Reset();
        events.ScheduleEvent(EVENT_COLLAPSE, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING) && !_collapsed)
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LIMB_RIP:
                    if (_fetchState == FetchState::None)
                        DoCastVictim(SPELL_LIMB_RIP);
                    events.Repeat(8s + 500ms, 9s + 700ms);
                    break;
                case EVENT_FETCH_SPEAR:
                    UpdateFetchState();
                    break;
                case EVENT_COLLAPSE:
                    Collapse();
                    break;
                case EVENT_REVIVE:
                    Revive();
                    break;
                default:
                    break;
            }
        }

        if (_fetchState == FetchState::None && !_collapsed)
            DoMeleeAttackIfReady();
    }

private:
    enum class FetchState : uint8
    {
        None,
        MovingToSpear,
        MovingToShannox
    };

    void UpdateFetchState()
    {
        Creature* shannox = instance->GetCreature(DATA_SHANNOX);
        if (!shannox || _fetchState == FetchState::None)
            return;

        if (_fetchState == FetchState::MovingToSpear)
        {
            Creature* spear = me->FindNearestCreature(NPC_SPEAR_OF_SHANNOX, 200.0f);
            if (!spear)
            {
                FinishFetching();
                return;
            }

            if (me->IsWithinDist(spear, SpearInteractionDistance))
            {
                _fetchState = FetchState::MovingToShannox;
                DoCastSelf(SPELL_FETCH_SPEAR, true);
                spear->DespawnOrUnsummon();
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveFollow(shannox, 1.0f, 0.0f);
            }
            else if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
                me->GetMotionMaster()->MovePoint(0, spear->GetPosition());
        }
        else if (me->IsWithinDist(shannox, SpearInteractionDistance) && !me->HasUnitState(UNIT_STATE_STUNNED))
        {
            if (shannox->IsAIEnabled())
                shannox->AI()->DoAction(ACTION_SPEAR_RETURNED);
            FinishFetching();
            return;
        }

        events.Repeat(500ms);
    }

    void FinishFetching()
    {
        _fetchState = FetchState::None;
        me->RemoveAurasDueToSpell(SPELL_FETCH_SPEAR);
        me->GetMotionMaster()->Clear();
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void Collapse()
    {
        _fetchState = FetchState::None;
        me->InterruptNonMeleeSpells(false);
        me->RemoveAllAurasExceptType(SPELL_AURA_PROC_TRIGGER_SPELL); // keeps Feeding Frenzy
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->StopMoving();
        me->GetMotionMaster()->Clear();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);

        if (Creature* shannox = instance->GetCreature(DATA_SHANNOX))
            if (shannox->IsAIEnabled())
                shannox->AI()->DoAction(ACTION_RIPLIMB_DIED);

        events.ScheduleEvent(EVENT_REVIVE, 30s);
    }

    void Revive()
    {
        _collapsed = false;
        me->SetFullHealth();
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
        me->SetReactState(REACT_AGGRESSIVE);
        ScheduleEvents();

        if (Creature* shannox = instance->GetCreature(DATA_SHANNOX))
            if (shannox->IsAIEnabled())
                shannox->AI()->DoAction(ACTION_RIPLIMB_REVIVED);
    }

    FetchState _fetchState;
    bool _collapsed;
};

struct npc_shannox_rageface : public npc_shannox_hound
{
    npc_shannox_rageface(Creature* creature) : npc_shannox_hound(creature), _stopFaceRage(false) { }

    void ScheduleEvents() override
    {
        events.ScheduleEvent(EVENT_CHANGE_TARGET, 1s);
        events.ScheduleEvent(EVENT_FACE_RAGE, 15s);
    }

    // A single strong attack knocks Rageface off his victim
    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (_stopFaceRage)
            return;

        AuraEffect const* vulnerability = me->GetAuraEffect(sSpellMgr->GetSpellIdForDifficulty(SPELL_FACE_RAGE_VULNERABILITY, me), EFFECT_1);
        if (vulnerability && int32(damage) >= vulnerability->GetAmount())
        {
            _stopFaceRage = true;
            if (Player* player = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr)
                _rescuerGUID = player->GetGUID();
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != EVENT_JUMP)
            return;

        Player* target = ObjectAccessor::GetPlayer(*me, _faceRageTargetGUID);
        if (!target || !target->IsAlive() || me->HasUnitState(UNIT_STATE_STUNNED))
            return;

        // Rageface hunts the player who has knocked him off his victim
        _rescuerGUID.Clear();
        DoCast(target, SPELL_FACE_RAGE);
        events.RescheduleEvent(EVENT_RAGE, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (_stopFaceRage)
        {
            _stopFaceRage = false;
            me->InterruptSpell(CURRENT_CHANNELED_SPELL, false);
        }

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHANGE_TARGET:
                    // Rageface cannot be controlled by a tank, he runs from player to player
                    if (Unit* target = SelectVictimPlayer())
                    {
                        ResetThreatList();
                        AddThreat(target, 1000000.0f);
                    }
                    events.Repeat(15s);
                    break;
                case EVENT_RAGE:
                {
                    Unit* target = ObjectAccessor::GetPlayer(*me, _rescuerGUID);
                    if (!target || !target->IsAlive() || !me->IsValidAttackTarget(target))
                        target = SelectVictimPlayer(_faceRageTargetGUID);
                    if (target)
                    {
                        DoCast(target, SPELL_RAGE, true);
                        events.RescheduleEvent(EVENT_CHANGE_TARGET, 15s);
                    }
                    break;
                }
                case EVENT_FACE_RAGE:
                    if (Unit* target = SelectVictimPlayer())
                    {
                        if (Creature* shannox = instance->GetCreature(DATA_SHANNOX))
                            if (shannox->IsAIEnabled())
                                shannox->AI()->DoAction(ACTION_FACE_RAGE);
                        _faceRageTargetGUID = target->GetGUID();
                        DoCast(target, SPELL_FACE_RAGE_JUMP);
                    }
                    events.Repeat(30s);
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
    Unit* SelectVictimPlayer(ObjectGuid const& excludedGUID = ObjectGuid::Empty)
    {
        return SelectTarget(SELECT_TARGET_RANDOM, 0, [this, &excludedGUID](Unit const* target)
        {
            return target->IsPlayer() && target->GetGUID() != excludedGUID && me->IsWithinDist(target, 60.0f) && !target->HasAura(SPELL_CRYSTAL_PRISON_TRAP_EFFECT);
        });
    }

    ObjectGuid _faceRageTargetGUID;
    ObjectGuid _rescuerGUID;
    bool _stopFaceRage;
};

struct npc_shannox_trap : public NullCreatureAI
{
    npc_shannox_trap(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _checkTimer(2 * IN_MILLISECONDS) { }

    void UpdateAI(uint32 diff) override
    {
        // The first check happens after the trap has been armed
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 250;

        Unit* target = SelectTrapTarget();
        Creature* shannox = _instance->GetCreature(DATA_SHANNOX);
        if (!target || !shannox || !shannox->IsAIEnabled())
            return;

        CastSpellExtraArgs args(TRIGGERED_FULL_MASK);
        args.SetOriginalCaster(shannox->GetGUID());
        if (me->GetEntry() == NPC_IMMOLATION_TRAP)
        {
            me->CastSpell(target, SPELL_IMMOLATION_TRAP_EFFECT, args);
            if (target->IsCreature())
                target->CastSpell(target, SPELL_WARY, true);
        }
        else
        {
            me->CastSpell(target, SPELL_CRYSTAL_PRISON_TRAP_EFFECT, args);
            if (Creature* prison = shannox->SummonCreature(NPC_CRYSTAL_PRISON, target->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 3 * IN_MILLISECONDS))
                if (prison->IsAIEnabled())
                    prison->AI()->SetGUID(target->GetGUID());
        }

        _checkTimer = std::numeric_limits<uint32>::max();
        me->DespawnOrUnsummon(500ms);
    }

private:
    Unit* SelectTrapTarget() const
    {
        // The hounds are more careful after having been caught in a trap
        for (uint32 data : { DATA_RIPLIMB, DATA_RAGEFACE })
            if (Creature* hound = _instance->GetCreature(data))
                if (hound->IsAlive() && me->GetExactDist2d(hound) <= TrapTriggerDistance && !hound->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE)
                    && !hound->HasAura(SPELL_CRYSTAL_PRISON_TRAP_EFFECT) && !hound->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_WARY, hound)))
                    return hound;

        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDist3d(me, TrapTriggerDistance) && !player->HasAura(SPELL_CRYSTAL_PRISON_TRAP_EFFECT))
                    return player;

        return nullptr;
    }

    InstanceScript* _instance;
    uint32 _checkTimer;
};

struct npc_shannox_crystal_prison : public NullCreatureAI
{
    npc_shannox_crystal_prison(Creature* creature) : NullCreatureAI(creature), _checkTimer(1 * IN_MILLISECONDS) { }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _prisonerGUID = guid;
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Unit* prisoner = ObjectAccessor::GetUnit(*me, _prisonerGUID))
        {
            prisoner->RemoveAurasDueToSpell(SPELL_CRYSTAL_PRISON_TRAP_EFFECT);
            if (prisoner->IsCreature() && prisoner->IsAlive())
                prisoner->CastSpell(prisoner, SPELL_WARY, true);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsAlive())
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1 * IN_MILLISECONDS;

        Unit* prisoner = ObjectAccessor::GetUnit(*me, _prisonerGUID);
        if (!prisoner || !prisoner->HasAura(SPELL_CRYSTAL_PRISON_TRAP_EFFECT))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _prisonerGUID;
    uint32 _checkTimer;
};

// 99947 - Face Rage
class spell_shannox_face_rage : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The damage is stored in the amount of the periodic effect
        if (AuraEffect* effect = GetEffect(aurEff->GetEffIndex()))
            effect->SetAmount(effect->GetAmount() + FACE_RAGE_DAMAGE_INCREASE);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            caster->RemoveAurasDueToSpell(sSpellMgr->GetSpellIdForDifficulty(SPELL_FACE_RAGE_VULNERABILITY, caster));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_shannox_face_rage::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL_WITH_VALUE);
        AfterEffectRemove.Register(&spell_shannox_face_rage::AfterRemove, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

// 99931, 101201, 101202, 101203 - Arcing Slash
// 99832 - Limb Rip
class spell_shannox_jagged_tear : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_JAGGED_TEAR });
    }

    void HandleTriggerSpell(SpellEffIndex effIndex)
    {
        // Jagged Tear has no range of its own: the triggered cast fails for a target that is in melee range but outside of both combat reaches
        PreventHitDefaultEffect(effIndex);

        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target)
            return;

        if (caster->CastSpell(target, SPELL_JAGGED_TEAR, true) == SPELL_FAILED_OUT_OF_RANGE)
            caster->AddAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_JAGGED_TEAR, caster), target);
    }

    void Register() override
    {
        OnEffectLaunchTarget.Register(&spell_shannox_jagged_tear::HandleTriggerSpell, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_shannox()
{
    using namespace Firelands;
    using namespace Firelands::Shannox;
    RegisterFirelandsCreatureAI(boss_shannox);
    RegisterFirelandsCreatureAI(npc_shannox_riplimb);
    RegisterFirelandsCreatureAI(npc_shannox_rageface);
    RegisterFirelandsCreatureAI(npc_shannox_trap);
    RegisterFirelandsCreatureAI(npc_shannox_crystal_prison);
    RegisterSpellScript(spell_shannox_face_rage);
    RegisterSpellScript(spell_shannox_jagged_tear);
}
