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
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Firelands::Bethtilac
{
enum Texts
{
    SAY_ANNOUNCE_SMOLDERING_DEVASTATION = 0,
    SAY_ANNOUNCE_SPIDERLINGS            = 1,
    SAY_ANNOUNCE_SPINNERS               = 2
};

enum Spells
{
    // Beth'tilac
    SPELL_EMBER_FLARE_WEB               = 98934,
    SPELL_EMBER_FLARE_GROUND            = 99859,
    SPELL_METEOR_BURN                   = 99073,
    SPELL_CONSUME_BETHTILAC             = 99332,
    SPELL_SMOLDERING_DEVASTATION        = 99052,
    SPELL_FRENZY                        = 99497,
    SPELL_WIDOWS_KISS                   = 99476,
    SPELL_WIDOWS_KISS_DEBUFF            = 99506,
    SPELL_BERSERK                       = 26662,

    // Cinderweb Spinner
    SPELL_BURNING_ACID_SPINNER          = 98471,
    SPELL_FIERY_WEB_SPIN                = 97202,

    // Spiderweb Filament
    SPELL_SPIDERWEB_FILAMENT            = 98149,

    // Cinderweb Drone
    SPELL_BOILING_SPLATTER              = 99463,
    SPELL_BURNING_ACID_DRONE            = 99934,
    SPELL_FIXATE_DRONE                  = 99526,
    SPELL_FIXATE_DRONE_TAUNT            = 99559,
    SPELL_CONSUME_DRONE                 = 100642,
    SPELL_LEECH_VENOM                   = 99411,

    // Cinderweb Spiderling
    SPELL_SEEPING_VENOM_TARGETING       = 99130,
    SPELL_SEEPING_VENOM                 = 97079,
    SPELL_BURNING_AMBUSH                = 99127,
    SPELL_INSTAKILL_CONSUMED            = 99316,

    // Engorged Broodling
    SPELL_VOLATILE_BURST                = 99990,
    SPELL_VOLATILE_POISON               = 99276,

    // Web Rip
    SPELL_METEOR_BURN_FALL              = 99146
};

enum Events
{
    // Beth'tilac
    EVENT_CLIMB_WEB                     = 1,
    EVENT_REACH_WEB,
    EVENT_DESCEND,
    EVENT_REACH_GROUND,
    EVENT_EMBER_FLARE,
    EVENT_METEOR_BURN,
    EVENT_CONSUME,
    EVENT_DRAIN_ENERGY,
    EVENT_SUMMON_SPINNERS,
    EVENT_SUMMON_SPIDERLINGS,
    EVENT_SUMMON_DRONE,
    EVENT_SUMMON_BROODLING,
    EVENT_FRENZY,
    EVENT_WIDOWS_KISS,
    EVENT_BERSERK,

    // Cinderweb Spinner
    EVENT_BURNING_ACID,
    EVENT_FIERY_WEB_SPIN,

    // Cinderweb Drone
    EVENT_BOILING_SPLATTER,
    EVENT_FIXATE,
    EVENT_CLIMB_TO_BETHTILAC,
    EVENT_LEECH_VENOM,

    // Cinderweb Spiderling
    EVENT_MOVE,
    EVENT_SEEPING_VENOM,

    // Engorged Broodling
    EVENT_EXPLODE
};

enum Phases
{
    PHASE_CINDERWEB                     = 1,
    PHASE_FRENZY                        = 2
};

enum MovePoints
{
    POINT_WEB                           = 1,
    POINT_DESCEND,
    POINT_GROUND,
    POINT_HANG
};

enum MiscData
{
    MAX_SMOLDERING_DEVASTATIONS         = 3,
    MAX_SPINNER_WAVES                   = 3,

    // Beth'tilac loses all of her fire energy within this many seconds
    ENERGY_DURATION                     = 82,
    // Amount of seconds until a drone starts to climb up to Beth'tilac
    DRONE_ENERGY_DURATION               = 65,

    // A drone has been killed below the web
    WORLD_STATE_ID_DEATH_FROM_ABOVE     = 5937
};

// Everything above this height is considered to be on top of the Cinderweb
static constexpr float const WebMinHeight = 100.0f;
static constexpr float const SpinnerHangHeight = 88.0f;
static constexpr float const GroundHeight = 74.2f;
static constexpr float const DescendSpeed = 9.0f;

Position const WebPosition      = { 58.0f, 382.0f, 110.4f, 1.93f };
Position const GroundPosition   = { 58.17f, 397.62f, 74.19f, 1.93f };

// Locations below the web where the spinners are coming down
std::array<Position, 5> const SpinnerPositions =
{{
    { 43.1927f, 379.504f, 107.0f },
    { 56.7691f, 368.255f, 107.0f },
    { 73.276f,  372.05f,  107.0f },
    { 45.1719f, 406.601f, 107.0f },
    { 61.0295f, 405.193f, 107.0f }
}};

// Caves from which the spiderlings and drones are crawling out
std::array<Position, 4> const CavePositions =
{{
    { 23.1198f, 296.748f, 82.7261f },
    { 134.87f,  359.465f, 85.5022f },
    { 97.9861f, 451.188f, 86.2171f },
    { 17.0f,    484.189f, 78.3f    }
}};

// Egg satchels at the borders of the web
std::array<Position, 6> const BroodlingPositions =
{{
    { 37.5f, 380.5f, 111.1f },
    { 54.7f, 369.6f, 110.6f },
    { 49.6f, 407.9f, 111.2f },
    { 82.0f, 374.3f, 110.6f },
    { 69.4f, 409.0f, 110.6f },
    { 45.6f, 433.1f, 111.5f }
}};

inline bool IsOnWeb(WorldObject const* object)
{
    return object->GetPositionZ() > WebMinHeight;
}

// The spiders are not leaving combat as long as the raid is fighting on the other level
inline void UpdateReactState(Creature* creature)
{
    ReactStates reactState = REACT_PASSIVE;
    for (ThreatReference const* ref : creature->GetThreatManager().GetUnsortedThreatList())
        if (Unit const* victim = ref->GetVictim())
            if (victim->IsAlive() && IsOnWeb(victim) == IsOnWeb(creature))
                reactState = REACT_AGGRESSIVE;

    if (!creature->HasReactState(reactState))
        creature->SetReactState(reactState);
}

struct boss_bethtilac : public BossAI
{
    boss_bethtilac(Creature* creature) : BossAI(creature, DATA_BETHTILAC), _smolderingDevastations(0), _spinnerWaves(0), _moving(false) { }

    void Reset() override
    {
        BossAI::Reset();
        _smolderingDevastations = 0;
        _spinnerWaves = 0;
        _moving = false;
        me->SetReactState(REACT_AGGRESSIVE);
        // The fire energy of Beth'tilac only changes by her abilities
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_REGENERATE_POWER);
        me->SetFullPower(POWER_MANA);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->DoUpdateWorldState(WORLD_STATE_ID_DEATH_FROM_ABOVE, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);

        events.SetPhase(PHASE_CINDERWEB);
        events.ScheduleEvent(EVENT_CLIMB_WEB, 1ms);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    // Prevents that a chase movement replaces the scripted movement
    void AttackStart(Unit* who) override
    {
        if (!me->IsEngaged() || !me->HasReactState(REACT_PASSIVE))
            BossAI::AttackStart(who);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        BossAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
    }

    // Beth'tilac only fights against players on her own level
    bool CanAIAttack(Unit const* who) const override
    {
        return !me->IsEngaged() || IsOnWeb(me) == IsOnWeb(who);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        switch (summon->GetEntry())
        {
            case NPC_CINDERWEB_SPINNER:
            case NPC_CINDERWEB_DRONE:
            case NPC_CINDERWEB_SPIDERLING:
            case NPC_ENGORGED_BROODLING:
                DoZoneInCombat(summon);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_WEB:
                events.ScheduleEvent(EVENT_REACH_WEB, 1ms);
                break;
            case POINT_GROUND:
                events.ScheduleEvent(EVENT_REACH_GROUND, 1ms);
                break;
            default:
                break;
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_SMOLDERING_DEVASTATION || reason != SPELL_FINISHED_SUCCESSFUL_CAST || !me->IsEngaged())
            return;

        instance->SetData(DATA_CHARGE_FOCUS, NPC_DULL_CHITINOUS_FOCUS);

        if (++_smolderingDevastations >= MAX_SMOLDERING_DEVASTATIONS)
        {
            // Beth'tilac leaves the web and does not call for new spiders anymore
            events.Reset();
            events.SetPhase(PHASE_FRENZY);
            _moving = true;
            me->AttackStop();
            me->SetReactState(REACT_PASSIVE);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MovePoint(POINT_DESCEND, GroundPosition.GetPositionX(), GroundPosition.GetPositionY(), WebPosition.GetPositionZ(), false);
            events.ScheduleEvent(EVENT_DESCEND, 4s);
            events.ScheduleEvent(EVENT_BERSERK, 5min);
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CLIMB_WEB:
                _moving = true;
                me->AttackStop();
                me->SetReactState(REACT_PASSIVE);
                me->SetDisableGravity(true);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_WEB, WebPosition);
                break;
            case EVENT_REACH_WEB:
                _moving = false;
                events.ScheduleEvent(EVENT_DRAIN_ENERGY, 1s, 0, PHASE_CINDERWEB);
                events.ScheduleEvent(EVENT_EMBER_FLARE, 6s);
                events.ScheduleEvent(EVENT_SUMMON_SPINNERS, 9s, 0, PHASE_CINDERWEB);
                events.ScheduleEvent(EVENT_SUMMON_SPIDERLINGS, 10s, 0, PHASE_CINDERWEB);
                events.ScheduleEvent(EVENT_METEOR_BURN, 15s, 0, PHASE_CINDERWEB);
                events.ScheduleEvent(EVENT_SUMMON_DRONE, 42s, 0, PHASE_CINDERWEB);
                events.ScheduleEvent(EVENT_CONSUME, 5s);
                if (IsHeroic())
                    events.ScheduleEvent(EVENT_SUMMON_BROODLING, 20s, 0, PHASE_CINDERWEB);
                break;
            case EVENT_DESCEND:
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_GROUND, GroundPosition, false, DescendSpeed);
                break;
            case EVENT_REACH_GROUND:
                _moving = false;
                events.ScheduleEvent(EVENT_FRENZY, 5s, 0, PHASE_FRENZY);
                events.ScheduleEvent(EVENT_EMBER_FLARE, 6s);
                events.ScheduleEvent(EVENT_CONSUME, 5s);
                events.ScheduleEvent(EVENT_WIDOWS_KISS, 36s, 0, PHASE_FRENZY);
                break;
            case EVENT_EMBER_FLARE:
                DoCastAOE(events.IsInPhase(PHASE_FRENZY) ? SPELL_EMBER_FLARE_GROUND : SPELL_EMBER_FLARE_WEB);
                events.Repeat(6s);
                break;
            case EVENT_METEOR_BURN:
                CastMeteorBurn();
                events.Repeat(15s, 18s);
                break;
            case EVENT_CONSUME:
                if (me->FindNearestCreature(NPC_CINDERWEB_SPIDERLING, 30.0f))
                    DoCastAOE(SPELL_CONSUME_BETHTILAC, true);
                events.Repeat(5s);
                break;
            case EVENT_DRAIN_ENERGY:
                me->ModifyPower(POWER_MANA, -CalculatePct(me->GetMaxPower(POWER_MANA), 100.0f / float(ENERGY_DURATION)));
                if (me->GetPower(POWER_MANA) <= 0)
                {
                    Talk(SAY_ANNOUNCE_SMOLDERING_DEVASTATION);
                    DoCastSelf(SPELL_SMOLDERING_DEVASTATION);
                    if (_smolderingDevastations + 1 < MAX_SMOLDERING_DEVASTATIONS)
                    {
                        _spinnerWaves = 0;
                        events.RescheduleEvent(EVENT_SUMMON_SPINNERS, 15s, 0, PHASE_CINDERWEB);
                    }
                    else
                        for (uint32 summonEvent : { EVENT_SUMMON_SPINNERS, EVENT_SUMMON_SPIDERLINGS, EVENT_SUMMON_DRONE, EVENT_SUMMON_BROODLING })
                            events.CancelEvent(summonEvent);
                    // 8 seconds cast time and 4 seconds to restore the energy
                    events.Repeat(12s);
                }
                else
                    events.Repeat(1s);
                break;
            case EVENT_SUMMON_SPINNERS:
                if (!_spinnerWaves)
                    Talk(SAY_ANNOUNCE_SPINNERS);
                SummonSpinners();
                if (++_spinnerWaves < MAX_SPINNER_WAVES)
                    events.Repeat(_spinnerWaves > 1 ? 11s : _smolderingDevastations ? 14s : 12s);
                break;
            case EVENT_SUMMON_SPIDERLINGS:
            {
                Talk(SAY_ANNOUNCE_SPIDERLINGS);
                Position const& cave = Trinity::Containers::SelectRandomContainerElement(CavePositions);
                uint32 const amount = RAID_MODE<uint32>(6, 10, 6, 10);
                for (uint32 i = 0; i < amount; ++i)
                    SummonAtCave(NPC_CINDERWEB_SPIDERLING, cave, 6.0f);
                events.Repeat(30s);
                break;
            }
            case EVENT_SUMMON_DRONE:
                SummonAtCave(NPC_CINDERWEB_DRONE, Trinity::Containers::SelectRandomContainerElement(CavePositions), 1.0f);
                events.Repeat(60s);
                break;
            case EVENT_SUMMON_BROODLING:
                me->SummonCreature(NPC_ENGORGED_BROODLING, Trinity::Containers::SelectRandomContainerElement(BroodlingPositions), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 35 * IN_MILLISECONDS);
                events.Repeat(20s);
                break;
            case EVENT_FRENZY:
                DoCastSelf(SPELL_FRENZY);
                events.Repeat(5s);
                break;
            case EVENT_WIDOWS_KISS:
                DoCastVictim(SPELL_WIDOWS_KISS);
                events.Repeat(32s);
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
        if (me->IsEngaged() && !_moving)
            UpdateReactState(me);

        BossAI::UpdateAI(diff);
    }

private:
    void SummonSpinners()
    {
        std::vector<Position> positions(SpinnerPositions.begin(), SpinnerPositions.end());
        Trinity::Containers::RandomResize(positions, RAID_MODE<uint32>(2, 4, 2, 4));
        for (Position const& position : positions)
            me->SummonCreature(NPC_CINDERWEB_SPINNER, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5 * IN_MILLISECONDS);
    }

    void SummonAtCave(uint32 entry, Position const& cave, float distance)
    {
        // The caves are narrow, the additional summons are only spread along the way into the cavern
        float const angle = cave.GetAngle(GroundPosition);
        float const forward = frand(0.0f, distance);
        float const sideways = frand(-distance, distance) / 3.0f;
        Position position = cave;
        position.m_positionX += forward * std::cos(angle) - sideways * std::sin(angle);
        position.m_positionY += forward * std::sin(angle) + sideways * std::cos(angle);
        position.SetOrientation(angle);
        me->UpdateAllowedPositionZ(position.m_positionX, position.m_positionY, position.m_positionZ);
        me->SummonCreature(entry, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5 * IN_MILLISECONDS);
    }

    // The meteor is falling down on a random player on top of the web
    void CastMeteorBurn()
    {
        Creature* webRip = me->FindNearestCreature(NPC_WEB_RIP, 100.0f);
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [](Unit const* target) { return target->IsPlayer() && IsOnWeb(target); });
        if (!webRip || !target)
            return;

        webRip->CastSpell(target->GetPosition(), SPELL_METEOR_BURN, CastSpellExtraArgs(TRIGGERED_FULL_MASK).SetOriginalCaster(me->GetGUID()));
    }

    uint8 _smolderingDevastations;
    uint8 _spinnerWaves;
    bool _moving;
};

struct npc_bethtilac_cinderweb_spinner : public ScriptedAI
{
    npc_bethtilac_cinderweb_spinner(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _hanging(true) { }

    void JustAppeared() override
    {
        me->SetDisableGravity(true);
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->MovePoint(POINT_HANG, me->GetPositionX(), me->GetPositionY(), SpinnerHangHeight);
        _events.ScheduleEvent(EVENT_BURNING_ACID, 6s, 10s);
        if (IsHeroic())
            _events.ScheduleEvent(EVENT_FIERY_WEB_SPIN, 12s, 16s);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        // Taunts are pulling the spinner down
        if (_hanging && (spell->HasAura(SPELL_AURA_MOD_TAUNT) || spell->HasEffect(SPELL_EFFECT_ATTACK_ME)))
            Fall();
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The thread remains and can be used to climb up to the web
        if (Creature* bethtilac = _instance->GetCreature(DATA_BETHTILAC))
            if (bethtilac->IsAlive() && bethtilac->IsEngaged())
                bethtilac->SummonCreature(NPC_SPIDERWEB_FILAMENT, _threadPosition, TEMPSUMMON_TIMED_DESPAWN, 25 * IN_MILLISECONDS);

        _hanging = false;
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BURNING_ACID:
                    DoCastAOE(SPELL_BURNING_ACID_SPINNER);
                    _events.Repeat(8s, 12s);
                    break;
                case EVENT_FIERY_WEB_SPIN:
                    if (_hanging)
                        DoCastAOE(SPELL_FIERY_WEB_SPIN);
                    _events.Repeat(20s, 25s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        _threadPosition = Position(me->GetPositionX(), me->GetPositionY(), GroundHeight);
    }

private:
    void Fall()
    {
        _hanging = false;
        me->SetDisableGravity(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFall();
        if (me->IsAlive())
            me->SetReactState(REACT_AGGRESSIVE);
    }

    InstanceScript* _instance;
    EventMap _events;
    Position _threadPosition;
    bool _hanging;
};

struct npc_bethtilac_spiderweb_filament : public NullCreatureAI
{
    npc_bethtilac_spiderweb_filament(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_SPIDERWEB_FILAMENT, true);
    }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        if (!result || !clicker->IsPlayer() || !clicker->IsAlive() || IsOnWeb(clicker) || clicker->HasUnitState(UNIT_STATE_CONTROLLED | UNIT_STATE_JUMPING))
            return;

        // Climb up to the web
        Position destination = me->GetPosition();
        destination.m_positionX += frand(-2.0f, 2.0f);
        destination.m_positionY += frand(-2.0f, 2.0f);
        float const height = me->GetMap()->GetHeight(me->GetPhaseShift(), destination.m_positionX, destination.m_positionY, 120.0f, true, 20.0f);
        destination.m_positionZ = (height > WebMinHeight ? height : WebPosition.GetPositionZ()) + 1.0f;
        clicker->GetMotionMaster()->MoveJump(destination, 20.0f, 15.0f);
    }
};

struct npc_bethtilac_cinderweb_drone : public ScriptedAI
{
    npc_bethtilac_cinderweb_drone(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _climbing(false) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_REGENERATE_POWER);
        me->SetFullPower(POWER_MANA);
    }

    void JustAppeared() override
    {
        _events.ScheduleEvent(EVENT_BURNING_ACID, 8s, 10s);
        _events.ScheduleEvent(EVENT_BOILING_SPLATTER, 12s, 15s);
        _events.ScheduleEvent(EVENT_CONSUME, 5s);
        _events.ScheduleEvent(EVENT_DRAIN_ENERGY, 1s);
        if (IsHeroic())
            _events.ScheduleEvent(EVENT_FIXATE, 13s, 16s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        if (!IsOnWeb(me))
            _instance->DoUpdateWorldState(WORLD_STATE_ID_DEATH_FROM_ABOVE, 1);
    }

    bool CanAIAttack(Unit const* who) const override
    {
        return IsOnWeb(me) == IsOnWeb(who);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_WEB)
            return;

        _climbing = false;
        _events.ScheduleEvent(EVENT_LEECH_VENOM, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsEngaged() && !_climbing)
            UpdateReactState(me);

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BURNING_ACID:
                    DoCastAOE(SPELL_BURNING_ACID_DRONE);
                    _events.Repeat(8s, 10s);
                    break;
                case EVENT_BOILING_SPLATTER:
                    DoCastVictim(SPELL_BOILING_SPLATTER);
                    _events.Repeat(15s, 20s);
                    break;
                case EVENT_CONSUME:
                    if (me->FindNearestCreature(NPC_CINDERWEB_SPIDERLING, 10.0f))
                        DoCastAOE(SPELL_CONSUME_DRONE, true);
                    _events.Repeat(3s);
                    break;
                case EVENT_FIXATE:
                    DoCastAOE(SPELL_FIXATE_DRONE, true);
                    _events.Repeat(40s);
                    break;
                case EVENT_DRAIN_ENERGY:
                    me->SetPower(POWER_MANA, me->GetMaxPower(POWER_MANA) - int32(me->GetMaxPower(POWER_MANA) * ++_elapsedSeconds / DRONE_ENERGY_DURATION));
                    if (_elapsedSeconds >= DRONE_ENERGY_DURATION)
                        ClimbToBethtilac();
                    else
                        _events.Repeat(1s);
                    break;
                case EVENT_LEECH_VENOM:
                    if (Creature* bethtilac = _instance->GetCreature(DATA_BETHTILAC))
                    {
                        if (IsOnWeb(bethtilac))
                            DoCastAOE(SPELL_LEECH_VENOM, true);
                        _events.Repeat(20s);
                    }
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
    void ClimbToBethtilac()
    {
        // Beth'tilac has already left her web
        Creature* bethtilac = _instance->GetCreature(DATA_BETHTILAC);
        if (!bethtilac || !IsOnWeb(bethtilac))
            return;

        _climbing = true;
        me->RemoveAurasDueToSpell(SPELL_FIXATE_DRONE_TAUNT);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_WEB, bethtilac->GetNearPosition(8.0f, frand(0.0f, float(M_PI) * 2.0f)));
        for (uint32 eventId : { EVENT_BOILING_SPLATTER, EVENT_FIXATE })
            _events.CancelEvent(eventId);
    }

    InstanceScript* _instance;
    EventMap _events;
    uint32 _elapsedSeconds = 0;
    bool _climbing;
};

struct npc_bethtilac_cinderweb_spiderling : public ScriptedAI
{
    npc_bethtilac_cinderweb_spiderling(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        _events.ScheduleEvent(EVENT_MOVE, 1ms);
        _events.ScheduleEvent(EVENT_SEEPING_VENOM, 3s, 5s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset(); // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOVE:
                    MoveToDrone();
                    _events.Repeat(1s);
                    break;
                case EVENT_SEEPING_VENOM:
                    if (!me->HasAura(SPELL_BURNING_AMBUSH))
                        DoCastAOE(SPELL_SEEPING_VENOM_TARGETING, true);
                    _events.Repeat(2s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    // Spiderlings are always moving towards the closest drone to feed it. Beth'tilac consumes them herself after leaving her web
    void MoveToDrone()
    {
        Creature* target = me->FindNearestCreature(NPC_CINDERWEB_DRONE, 200.0f);
        if (target && IsOnWeb(target))
            target = nullptr;

        if (!target)
        {
            Creature* bethtilac = _instance->GetCreature(DATA_BETHTILAC);
            if (bethtilac && bethtilac->IsAlive() && !IsOnWeb(bethtilac))
                target = bethtilac;
        }

        ObjectGuid const targetGUID = target ? target->GetGUID() : ObjectGuid::Empty;
        if (_moveStarted && targetGUID == _targetGUID)
            return;

        _moveStarted = true;
        _targetGUID = targetGUID;
        me->GetMotionMaster()->Clear();
        if (target)
            me->GetMotionMaster()->MoveFollow(target, 2.0f, frand(0.0f, float(M_PI) * 2.0f));
        else
            me->GetMotionMaster()->MovePoint(0, GroundPosition.GetPositionX() + frand(-8.0f, 8.0f), GroundPosition.GetPositionY() + frand(-8.0f, 8.0f), GroundPosition.GetPositionZ());
    }

    InstanceScript* _instance;
    EventMap _events;
    ObjectGuid _targetGUID;
    bool _moveStarted = false;
};

struct npc_bethtilac_engorged_broodling : public ScriptedAI
{
    npc_bethtilac_engorged_broodling(Creature* creature) : ScriptedAI(creature), _exploded(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_FIXATE, 1s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // The broodling bursts on death as well and leaves a pool of volatile poison behind
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_exploded)
            damage = 0;
        else if (damage >= me->GetHealth())
        {
            damage = me->GetHealth() - 1;
            _events.RescheduleEvent(EVENT_EXPLODE, 1ms);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_exploded)
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FIXATE:
                    if (UpdateFixateTarget())
                        Explode();
                    else
                        _events.Repeat(500ms);
                    break;
                case EVENT_EXPLODE:
                    Explode();
                    break;
                default:
                    break;
            }
        }
    }

private:
    // Returns true when the broodling has reached its target
    bool UpdateFixateTarget()
    {
        Unit* target = ObjectAccessor::GetUnit(*me, _targetGUID);
        if (!target || !target->IsAlive() || !IsOnWeb(target))
        {
            target = SelectPlayer();
            _targetGUID = target ? target->GetGUID() : ObjectGuid::Empty;
            me->GetMotionMaster()->Clear();
            if (target)
                me->GetMotionMaster()->MoveFollow(target, 0.5f, 0.0f);
        }

        return target && me->IsWithinDist(target, 3.0f);
    }

    void Explode()
    {
        _exploded = true;
        _events.Reset();
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_VOLATILE_BURST, true);
        DoCastSelf(SPELL_VOLATILE_POISON, true);
        me->DespawnOrUnsummon(30s);
    }

    Player* SelectPlayer() const
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && IsOnWeb(player))
                    players.push_back(player);

        return players.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(players);
    }

    EventMap _events;
    ObjectGuid _targetGUID;
    bool _exploded;
};

// Hole in the web which has been burned by a meteor
struct npc_bethtilac_web_rip : public NullCreatureAI
{
    npc_bethtilac_web_rip(Creature* creature) : NullCreatureAI(creature), _checkTimer(1 * IN_MILLISECONDS) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 500;

        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsAlive() || player->IsGameMaster() || !IsOnWeb(player) || !player->IsWithinDist2d(me, 3.0f) || player->HasUnitState(UNIT_STATE_JUMPING))
                continue;

            // The web itself is solid, so move the player below it
            player->CastSpell(player, SPELL_METEOR_BURN_FALL, true);
            player->NearTeleportTo(player->GetPositionX(), player->GetPositionY(), me->GetPositionZ() - 8.0f, player->GetOrientation());
        }
    }

private:
    uint32 _checkTimer;
};

// 98934, 99859 - Ember Flare
// 99052 - Smoldering Devastation
class spell_bethtilac_same_level : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        bool const casterOnWeb = IsOnWeb(GetCaster());
        targets.remove_if([casterOnWeb](WorldObject const* target) { return IsOnWeb(target) != casterOnWeb; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_same_level::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 98471, 99934 - Burning Acid
// 97202 - Fiery Web Spin
class spell_bethtilac_random_target : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Prefer players on the ground. Spinners and drones are fighting below the web
        bool const casterOnWeb = IsOnWeb(GetCaster());
        targets.remove_if([casterOnWeb](WorldObject const* target)
        {
            return IsOnWeb(target) != casterOnWeb || !target->IsPlayer() || target->ToPlayer()->HasAura(SPELL_FIERY_WEB_SPIN);
        });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_random_target::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 99332, 100642 - Consume
class spell_bethtilac_consume : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_INSTAKILL_CONSUMED });
    }

    void HandleScript(SpellEffIndex effIndex)
    {
        // Prevents the visual spell of the Corehound which is being used by the default effect
        PreventHitDefaultEffect(effIndex);
        if (Unit* spiderling = GetHitUnit())
            GetCaster()->CastSpell(spiderling, SPELL_INSTAKILL_CONSUMED, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_bethtilac_consume::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 99476 - The Widow's Kiss
class spell_bethtilac_widows_kiss : public AuraScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_WIDOWS_KISS_DEBUFF });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The triggered spell is missing in the client data. Its damage to nearby allies is growing with every stack.
        // The size of the steps (one more base damage per tick) is an estimate
        PreventDefaultAction();
        CastSpellExtraArgs args(aurEff);
        args.AddSpellBP0(sSpellMgr->AssertSpellInfo(SPELL_WIDOWS_KISS_DEBUFF)->Effects[EFFECT_0].BasePoints * aurEff->GetTickNumber());
        GetTarget()->CastSpell(GetTarget(), SPELL_WIDOWS_KISS_DEBUFF, args);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_bethtilac_widows_kiss::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 99506 - The Widow's Kiss
class spell_bethtilac_widows_kiss_damage : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove(GetCaster());
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_widows_kiss_damage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
    }
};

// 99990 - Volatile Burst
class spell_bethtilac_volatile_burst : public SpellScript
{
    void PreventKill(SpellEffIndex effIndex)
    {
        // The broodling itself turns into a pool of volatile poison and despawns later
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_bethtilac_volatile_burst::PreventKill, EFFECT_2, SPELL_EFFECT_INSTAKILL);
    }
};

// 99526 - Fixate
class spell_bethtilac_drone_fixate : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_FIXATE_DRONE_TAUNT });
    }

    void SelectTarget(std::list<WorldObject*>& targets)
    {
        bool const casterOnWeb = IsOnWeb(GetCaster());
        targets.remove_if([casterOnWeb](WorldObject const* target) { return IsOnWeb(target) != casterOnWeb || !target->IsPlayer(); });
        Trinity::Containers::RandomResize(targets, 1);
        _targets = targets;
    }

    void SetTarget(std::list<WorldObject*>& targets)
    {
        targets = _targets;
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster(), SPELL_FIXATE_DRONE_TAUNT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_drone_fixate::SelectTarget, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_drone_fixate::SetTarget, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_bethtilac_drone_fixate::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }

    std::list<WorldObject*> _targets;
};

// 99130 - Seeping Venom
class spell_bethtilac_seeping_venom : public SpellScript
{
    bool Validate(SpellInfo const* /*spell*/) override
    {
        return ValidateSpellInfo({ SPELL_SEEPING_VENOM });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_SEEPING_VENOM, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_bethtilac_seeping_venom::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_bethtilac_seeping_venom::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_boss_bethtilac()
{
    using namespace Firelands;
    using namespace Firelands::Bethtilac;
    RegisterFirelandsCreatureAI(boss_bethtilac);
    RegisterFirelandsCreatureAI(npc_bethtilac_cinderweb_spinner);
    RegisterFirelandsCreatureAI(npc_bethtilac_spiderweb_filament);
    RegisterFirelandsCreatureAI(npc_bethtilac_cinderweb_drone);
    RegisterFirelandsCreatureAI(npc_bethtilac_cinderweb_spiderling);
    RegisterFirelandsCreatureAI(npc_bethtilac_engorged_broodling);
    RegisterFirelandsCreatureAI(npc_bethtilac_web_rip);
    RegisterSpellScript(spell_bethtilac_same_level);
    RegisterSpellScript(spell_bethtilac_random_target);
    RegisterSpellScript(spell_bethtilac_consume);
    RegisterSpellScript(spell_bethtilac_widows_kiss);
    RegisterSpellScript(spell_bethtilac_widows_kiss_damage);
    RegisterSpellScript(spell_bethtilac_volatile_burst);
    RegisterSpellScript(spell_bethtilac_drone_fixate);
    RegisterSpellScript(spell_bethtilac_seeping_venom);
}
