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

#include "dragon_soul.h"
#include "AreaTrigger.h"
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::Hagara
{
enum Texts
{
    SAY_AGGRO                       = 1,
    SAY_FROZEN_TEMPEST              = 2,
    SAY_LIGHTNING_STORM             = 3,
    SAY_ICE_TOMB                    = 4,
    SAY_ICE_LANCE                   = 5,
    SAY_CRYSTAL_DESTROYED           = 6,
    SAY_ONE_CRYSTAL_REMAINING       = 7,
    SAY_CONDUCTOR_OVERLOADED        = 8,
    SAY_SLAY                        = 9,
    SAY_DEATH                       = 10,
    SAY_ANNOUNCE_OVERLOAD           = 11,
    SAY_LAST_CRYSTAL_DESTROYED      = 12,
    SAY_LAST_CONDUCTOR_OVERLOADED   = 13,

    // Hagara the Stormbinder during the waves
    SAY_WAVES_ARRIVAL               = 0,
    SAY_WAVES_DEFEATED              = 4
};

enum Spells
{
    // Rogue, steals the Cryptomancer's Decoder Ring of the legendary quest line
    SPELL_PICK_POCKET               = 921,

    // Hagara the Stormbinder
    SPELL_FOCUSED_ASSAULT           = 107851,
    SPELL_SHATTERING_ICE            = 105289,
    SPELL_ICE_LANCE_TARGETING       = 105298,
    SPELL_ICE_TOMB                  = 104448,
    SPELL_ICE_TOMB_MISSILE          = 104449,
    SPELL_ICE_TOMB_STUN             = 104451,
    SPELL_FEEDBACK                  = 108934,
    SPELL_LIGHTNING_WEAPONS         = 109670,
    SPELL_FROST_WEAPONS             = 109671,
    SPELL_BERSERK                   = 26662,

    // Frozen Tempest
    SPELL_FROZEN_TEMPEST            = 105256,
    SPELL_WATERY_ENTRENCHMENT_AREA  = 105259,
    SPELL_WATERY_ENTRENCHMENT       = 110317,
    SPELL_ICICLE                    = 109315,
    SPELL_FROSTFLAKE                = 109325,
    SPELL_FROSTFLAKE_SNARE_AREA     = 109337,
    SPELL_FROSTFLAKE_SNARE          = 110316,
    SPELL_CRYSTALLINE_TETHER_FROST  = 105311,

    // Lightning Storm
    SPELL_WATER_SHIELD              = 105409,
    SPELL_STORM_PILLAR              = 109557,
    SPELL_CRYSTALLINE_TETHER_STORM  = 105482,
    SPELL_OVERLOADED                = 105487,
    SPELL_LIGHTNING_CONDUIT_VISUAL  = 105367,
    SPELL_LIGHTNING_CONDUIT         = 105369,
    SPELL_HOLDING_HANDS_CREDIT      = 110520, // Not in DBC

    // Ice Lance
    SPELL_ICE_LANCE_VISUAL          = 105269,
    SPELL_ICE_LANCE_TARGET          = 105285,
    SPELL_ICE_LANCE_MISSILE         = 105313,

    // Ice Wave
    SPELL_ICE_WAVE                  = 105265,

    // Collapsing Icicle
    SPELL_ICICLE_FALL_VISUAL        = 69428,
    SPELL_ICE_SHARDS                = 69425
};

enum Events
{
    // Hagara the Stormbinder
    EVENT_FOCUSED_ASSAULT = 1,
    EVENT_ICE_LANCE,
    EVENT_SHATTERING_ICE,
    EVENT_ICE_TOMB,
    EVENT_MOVE_TO_CENTER,
    EVENT_START_SPECIAL,
    EVENT_FROSTFLAKE,
    EVENT_ICICLE,
    EVENT_CHECK_ICE_ZONES,
    EVENT_BOUND_LIGHTNING_ELEMENTAL,
    EVENT_STORM_PILLAR,
    EVENT_LIGHTNING_CONDUIT,
    EVENT_RECOVER,
    EVENT_BERSERK,

    // Ice Lance
    EVENT_SHOOT_ICE_LANCE,

    // Collapsing Icicle
    EVENT_ICICLE_FALL,
    EVENT_ICICLE_IMPACT,

    // Hagara during the waves
    EVENT_CHECK_PLAYERS,
    EVENT_ARRIVE,
    EVENT_ARRIVAL_SPEECH,
    EVENT_OPEN_PORTALS,
    EVENT_CLOSE_PORTALS,
    EVENT_SEND_WAVE,
    EVENT_FLY_TO_CENTER,
    EVENT_LEAVE_DISK,
    EVENT_HIDE_DISK
};

enum MovePoints
{
    POINT_CENTER = 1
};

enum Data
{
    DATA_ICE_TOMB_TARGET = 1
};

static constexpr float const CrystalDistance            = 38.f;
static constexpr float const ConductorDistance          = 47.f; // the rim of the platform
static constexpr float const InnerConductorDistance     = 29.f;
static constexpr float const ElementalDistance          = 30.f; // north of the center, next to the entrance portal
static constexpr float const OverloadRange              = 15.f;
static constexpr float const ConduitRange               = 10.f;
static constexpr float const IceLanceDistance           = 46.f;
static constexpr float const WateryEntrenchmentRadius   = 29.f;
static constexpr float const FrostflakeSnareRadius      = 10.f;
static constexpr float const IcicleMinDistance          = 40.f;
static constexpr float const IcicleMaxDistance          = 47.f;
static constexpr int32 const IcicleDamage               = 100000;
static constexpr uint8 const IcicleWaveSize             = 10;

// Every wave is a line of creatures which covers the ring around the inner disc, all of them turn with the same angular speed
static constexpr uint8 const IceWaveCount               = 4;
static constexpr std::array<float, 4> const IceWaveDistances = { 31.f, 36.f, 41.f, 46.f };
static constexpr float const IceWaveAngularSpeed        = 0.125f;
static constexpr uint8 const IceWaveStepCount           = 36;

static Position GetPlatformPosition(WorldObject const* source, float angle, float distance)
{
    Position pos = HagaraCenterPosition;
    pos.m_positionX += std::cos(angle) * distance;
    pos.m_positionY += std::sin(angle) * distance;
    pos.m_positionZ += 3.f;
    source->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
    pos.SetOrientation(pos.GetAngle(&HagaraCenterPosition));
    return pos;
}

// The creatures of a wave come out of portals at the rim of the platform
struct WaveGroup
{
    uint8 Wave;
    float PortalAngle;
    uint32 Entry;
    uint8 Count;
};

// Hagara comes out of the portal opposite to the entrance
static constexpr float const HagaraPortalAngle          = float(M_PI);

static WaveGroup const WaveGroups[] =
{
    { 0, HagaraPortalAngle,                      NPC_STORMBORN_MYRMIDON,     2 },
    { 0, HagaraPortalAngle,                      NPC_TWILIGHT_FROST_EVOKER,  2 },
    { 1, HagaraPortalAngle - float(M_PI) / 6.f,  NPC_CORRUPTED_FRAGMENT,     3 },
    { 1, HagaraPortalAngle + float(M_PI) / 6.f,  NPC_CORRUPTED_FRAGMENT,     3 },
    { 1, HagaraPortalAngle + float(M_PI) / 6.f,  NPC_STORMBINDER_ADEPT,      1 },
    { 2, HagaraPortalAngle - float(M_PI) / 3.f,  NPC_STORMBORN_MYRMIDON,     1 },
    { 2, HagaraPortalAngle - float(M_PI) / 3.f,  NPC_STORMBINDER_ADEPT,      1 },
    { 2, HagaraPortalAngle - float(M_PI) / 3.f,  NPC_TWILIGHT_FROST_EVOKER,  1 },
    { 2, HagaraPortalAngle + float(M_PI) / 3.f,  NPC_STORMBORN_MYRMIDON,     1 },
    { 2, HagaraPortalAngle + float(M_PI) / 3.f,  NPC_STORMBINDER_ADEPT,      1 },
    { 2, HagaraPortalAngle + float(M_PI) / 3.f,  NPC_TWILIGHT_FROST_EVOKER,  1 },
    { 3, HagaraPortalAngle + float(M_PI) / 6.f,  NPC_CORRUPTED_FRAGMENT,     10 },
    { 4, HagaraPortalAngle + float(M_PI) / 3.f,  NPC_LIEUTENANT_SHARA,       1 }
};

// Time between the death of a wave and the portals of the next one
static constexpr std::array<Milliseconds, EyeOfEternityWaveCount> const WaveDelays = {{ 0s, 2s, 8s, 5s, 4s }};
static constexpr std::array<uint8, EyeOfEternityWaveCount> const WaveTexts = {{ 0, 1, 2, 0, 3 }}; // 0 = nothing to say
static constexpr float const PortalDistance             = 50.f;
static constexpr float const WaveDistance               = 38.f;
static constexpr float const WaveSpacing                = 4.f;
static constexpr float const GroupDistance              = 25.f;
static constexpr uint8 const WaveRowSize                = 5;
static constexpr float const PlatformRadius             = 60.f;
static constexpr float const DiskSpeed                  = 40.f;
static constexpr float const DiskHeight                 = 0.5f; // above the center of the platform

template<class T>
static bool Contains(std::vector<T> const& container, T const& value)
{
    return std::find(container.begin(), container.end(), value) != container.end();
}

struct boss_hagara_the_stormbinder : public BossAI
{
    boss_hagara_the_stormbinder(Creature* creature) : BossAI(creature, DATA_HAGARA_THE_STORMBINDER), _frozenTempestNext(false), _specialActive(false), _firstCycle(true), _focusedAssaultCount(0), _icicleCount(0) { }

    void Reset() override
    {
        BossAI::Reset();
        me->SetReactState(REACT_AGGRESSIVE);
        _conductors.clear();
        _specialActive = false;
        _firstCycle = true;
        _focusedAssaultCount = 0;
        _frozenTempestNext = roll_chance_i(50);
    }

    void JustAppeared() override
    {
        BossAI::JustAppeared();
        UpdateWeapons();
        SetHidden(instance->GetData(DATA_EYE_OF_ETERNITY_WAVES) < EyeOfEternityWaveCount);
    }

    // The last wave is defeated, she leaves her disk
    void SetData(uint32 type, uint32 /*value*/) override
    {
        if (type == DATA_EYE_OF_ETERNITY_WAVES && !me->IsVisible())
            SetHidden(false);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) != IN_PROGRESS)
            return;

        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        events.ScheduleEvent(EVENT_FOCUSED_ASSAULT, 4s);
        events.ScheduleEvent(EVENT_ICE_LANCE, 10s);
        events.ScheduleEvent(EVENT_SHATTERING_ICE, 10s + 500ms, 15s);
        events.ScheduleEvent(EVENT_MOVE_TO_CENTER, 28s);
        events.ScheduleEvent(EVENT_BERSERK, 8min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        CleanUp();
        summons.DespawnAll();
        _EnterEvadeMode();
        instance->SetBossState(DATA_HAGARA_THE_STORMBINDER, FAIL);
        _DespawnAtEvade(10s);
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        Talk(SAY_DEATH);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        // Every rogue of the raid has to be able to steal the decoder ring
        if (spellInfo->Id == SPELL_PICK_POCKET)
            me->ResetPickPocketRefillTimer();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_CENTER && me->IsEngaged())
            events.RescheduleEvent(EVENT_START_SPECIAL, 1ms);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_FROZEN_BINDING_CRYSTAL:
                summon->SetReactState(REACT_PASSIVE);
                summon->SetControlled(true, UNIT_STATE_ROOT);
                summon->CastSpell(me, SPELL_CRYSTALLINE_TETHER_FROST, true);
                break;
            case NPC_CRYSTAL_CONDUCTOR:
                summon->SetReactState(REACT_PASSIVE);
                summon->SetControlled(true, UNIT_STATE_ROOT);
                summon->CastSpell(me, SPELL_CRYSTALLINE_TETHER_STORM, true);
                break;
            case NPC_BOUND_LIGHTNING_ELEMENTAL:
                summon->SetUnkillable(false);
                DoZoneInCombat(summon);
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        BossAI::SummonedCreatureDies(summon, killer);
        if (!_specialActive)
            return;

        if (summon->GetEntry() == NPC_FROZEN_BINDING_CRYSTAL)
        {
            me->RemoveAurasDueToSpell(SPELL_CRYSTALLINE_TETHER_FROST, summon->GetGUID());
            summons.Despawn(summon);
            summon->DespawnOrUnsummon(3s);

            uint32 const remaining = std::count_if(summons.begin(), summons.end(), [](ObjectGuid const& guid) { return guid.GetEntry() == NPC_FROZEN_BINDING_CRYSTAL; });
            if (!remaining)
            {
                Talk(SAY_LAST_CRYSTAL_DESTROYED);
                EndSpecial();
            }
            else
                Talk(remaining == 1 ? SAY_ONE_CRYSTAL_REMAINING : SAY_CRYSTAL_DESTROYED);
        }
        else if (summon->GetEntry() == NPC_BOUND_LIGHTNING_ELEMENTAL)
        {
            // The elemental charges a conductor which is close enough
            Creature* closest = nullptr;
            for (std::pair<ObjectGuid const, bool> const& conductor : _conductors)
                if (!conductor.second)
                    if (Creature* creature = ObjectAccessor::GetCreature(*me, conductor.first))
                        if (creature->IsWithinDist(summon, OverloadRange) && (!closest || summon->GetExactDist2d(creature) < summon->GetExactDist2d(closest)))
                            closest = creature;

            if (closest)
                OverloadConductor(closest);

            summon->DespawnOrUnsummon(5s);
            if (_specialActive)
                events.RescheduleEvent(EVENT_BOUND_LIGHTNING_ELEMENTAL, 8s);
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason != SPELL_FINISHED_SUCCESSFUL_CAST || !_specialActive)
            return;

        if (spell->Id == sSpellMgr->GetSpellIdForDifficulty(SPELL_FROZEN_TEMPEST, me))
        {
            SummonIceWaves();
            _icicleCount = 0;
            events.ScheduleEvent(EVENT_CHECK_ICE_ZONES, 500ms);
            if (IsHeroic())
                events.ScheduleEvent(EVENT_FROSTFLAKE, 3s);
            events.ScheduleEvent(EVENT_ICICLE, 4s);
        }
        else if (spell->Id == sSpellMgr->GetSpellIdForDifficulty(SPELL_WATER_SHIELD, me))
        {
            events.ScheduleEvent(EVENT_BOUND_LIGHTNING_ELEMENTAL, 1s);
            events.ScheduleEvent(EVENT_LIGHTNING_CONDUIT, 1s);
            if (IsHeroic())
                events.ScheduleEvent(EVENT_STORM_PILLAR, 5s);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        // Water Shield is channeled, everything that happens during the storm goes on meanwhile
        if (me->HasUnitState(UNIT_STATE_CASTING) && !_specialActive)
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            ExecuteEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING) && !_specialActive)
                return;
        }

        DoMeleeAttackIfReady();
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_FOCUSED_ASSAULT:
                DoCastVictim(SPELL_FOCUSED_ASSAULT);
                if (++_focusedAssaultCount < (_firstCycle ? 2 : 3))
                    events.Repeat(15s);
                break;
            case EVENT_ICE_LANCE:
                Talk(SAY_ICE_LANCE);
                DoCastAOE(SPELL_ICE_LANCE_TARGETING, true);
                if (!_firstCycle && events.GetTimeUntilEvent(EVENT_MOVE_TO_CENTER) > 35 * IN_MILLISECONDS)
                    events.Repeat(30s);
                break;
            case EVENT_SHATTERING_ICE:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                    DoCast(target, SPELL_SHATTERING_ICE);
                events.Repeat(10s + 500ms, 15s);
                break;
            case EVENT_ICE_TOMB:
                Talk(SAY_ICE_TOMB);
                DoCastAOE(SPELL_ICE_TOMB);
                break;
            case EVENT_MOVE_TO_CENTER:
                events.CancelEvent(EVENT_FOCUSED_ASSAULT);
                events.CancelEvent(EVENT_ICE_LANCE);
                events.CancelEvent(EVENT_SHATTERING_ICE);
                events.CancelEvent(EVENT_ICE_TOMB);
                me->SetReactState(REACT_PASSIVE);
                me->AttackStop();
                me->GetMotionMaster()->MovePoint(POINT_CENTER, HagaraCenterPosition);
                // The special ability also starts when something holds her on the way
                events.ScheduleEvent(EVENT_START_SPECIAL, 8s);
                break;
            case EVENT_START_SPECIAL:
                StartSpecial();
                break;
            case EVENT_CHECK_ICE_ZONES:
                CheckIceZones();
                events.Repeat(500ms);
                break;
            case EVENT_FROSTFLAKE:
                DoCastAOE(SPELL_FROSTFLAKE, true);
                events.Repeat(5s);
                break;
            case EVENT_ICICLE:
                // The icicles of a wave fall one after the other within two seconds
                DoCastSelf(SPELL_ICICLE, true);
                if (++_icicleCount % IcicleWaveSize)
                    events.Repeat(200ms);
                else
                    events.Repeat(13s, 14s);
                break;
            case EVENT_BOUND_LIGHTNING_ELEMENTAL:
                DoSummon(NPC_BOUND_LIGHTNING_ELEMENTAL, GetPlatformPosition(me, 0.f, ElementalDistance), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
                break;
            case EVENT_STORM_PILLAR:
                DoCastAOE(SPELL_STORM_PILLAR, true);
                events.Repeat(5s);
                break;
            case EVENT_LIGHTNING_CONDUIT:
                events.Repeat(1s);
                UpdateLightningConduits();
                break;
            case EVENT_RECOVER:
                me->SetReactState(REACT_AGGRESSIVE);
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

private:
    // She does not take part in the fight against the waves
    void SetHidden(bool hidden)
    {
        me->SetVisible(!hidden);
        me->SetImmuneToAll(hidden);
        me->SetReactState(hidden ? REACT_PASSIVE : REACT_AGGRESSIVE);
    }

    // The weapons show which special ability is the next one
    void UpdateWeapons()
    {
        me->RemoveAurasDueToSpell(_frozenTempestNext ? SPELL_LIGHTNING_WEAPONS : SPELL_FROST_WEAPONS);
        DoCastSelf(_frozenTempestNext ? SPELL_FROST_WEAPONS : SPELL_LIGHTNING_WEAPONS, true);
    }

    void StartSpecial()
    {
        events.CancelEvent(EVENT_START_SPECIAL);
        if (_specialActive)
            return;

        _specialActive = true;
        _conductors.clear();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        if (_frozenTempestNext)
        {
            Talk(SAY_FROZEN_TEMPEST);
            for (uint8 i = 0; i < 4; ++i)
                DoSummon(NPC_FROZEN_BINDING_CRYSTAL, GetPlatformPosition(me, float(M_PI) / 4.f + float(M_PI) / 2.f * float(i), CrystalDistance), 0, TEMPSUMMON_MANUAL_DESPAWN);
            DoCastAOE(SPELL_FROZEN_TEMPEST);
        }
        else
        {
            Talk(SAY_LIGHTNING_STORM);
            for (uint8 i = 0; i < 4; ++i)
                SummonConductor(float(M_PI) / 2.f * float(i), ConductorDistance);

            // Ten heroes have four more conductors between the outer ones
            if (me->GetMap()->GetDifficulty() == RAID_DIFFICULTY_10MAN_HEROIC)
                for (uint8 i = 0; i < 4; ++i)
                    SummonConductor(float(M_PI) / 4.f + float(M_PI) / 2.f * float(i), InnerConductorDistance);
            DoCastSelf(SPELL_WATER_SHIELD);
        }
    }

    void SummonConductor(float angle, float distance)
    {
        if (Creature* conductor = DoSummon(NPC_CRYSTAL_CONDUCTOR, GetPlatformPosition(me, angle, distance), 0, TEMPSUMMON_MANUAL_DESPAWN))
            _conductors[conductor->GetGUID()] = false;
    }

    void EndSpecial()
    {
        CleanUpSpecial();
        DoCastSelf(SPELL_FEEDBACK, true);

        _frozenTempestNext = !_frozenTempestNext;
        UpdateWeapons();

        _firstCycle = false;
        _focusedAssaultCount = 0;
        events.ScheduleEvent(EVENT_ICE_LANCE, 12s);
        events.ScheduleEvent(EVENT_RECOVER, 15s);
        events.ScheduleEvent(EVENT_FOCUSED_ASSAULT, 15s + 500ms);
        events.ScheduleEvent(EVENT_ICE_TOMB, 20s);
        events.ScheduleEvent(EVENT_SHATTERING_ICE, 24s, 28s);
        events.ScheduleEvent(EVENT_MOVE_TO_CENTER, 60s);
    }

    void CleanUpSpecial()
    {
        _specialActive = false;
        _conductors.clear();
        for (uint32 eventId : { EVENT_START_SPECIAL, EVENT_FROSTFLAKE, EVENT_ICICLE, EVENT_CHECK_ICE_ZONES, EVENT_BOUND_LIGHTNING_ELEMENTAL, EVENT_STORM_PILLAR, EVENT_LIGHTNING_CONDUIT })
            events.CancelEvent(eventId);

        me->InterruptNonMeleeSpells(true);
        for (uint32 spellId : { SPELL_FROZEN_TEMPEST, SPELL_WATER_SHIELD, SPELL_CRYSTALLINE_TETHER_FROST, SPELL_CRYSTALLINE_TETHER_STORM })
            me->RemoveAurasDueToSpell(sSpellMgr->GetSpellIdForDifficulty(spellId, me));

        for (uint32 entry : { NPC_FROZEN_BINDING_CRYSTAL, NPC_ICE_WAVE, NPC_COLLAPSING_ICICLE, NPC_CRYSTAL_CONDUCTOR, NPC_BOUND_LIGHTNING_ELEMENTAL })
            summons.DespawnEntry(entry);

        for (uint32 spellId : { SPELL_WATERY_ENTRENCHMENT, SPELL_FROSTFLAKE, SPELL_FROSTFLAKE_SNARE, SPELL_LIGHTNING_CONDUIT })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(spellId, me));

        for (uint32 spellId : { SPELL_WATERY_ENTRENCHMENT_AREA, SPELL_FROSTFLAKE_SNARE_AREA })
            for (AreaTrigger* areaTrigger : GetAreaTriggersOfSpell(me, spellId, 150.f))
                areaTrigger->Remove();
    }

    void CleanUp()
    {
        CleanUpSpecial();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_ICE_TOMB_STUN);
    }

    void SummonIceWaves()
    {
        for (uint8 i = 0; i < IceWaveCount; ++i)
        {
            for (float distance : IceWaveDistances)
            {
                Creature* wave = DoSummon(NPC_ICE_WAVE, GetPlatformPosition(me, float(2 * M_PI) / float(IceWaveCount) * float(i), distance), 0, TEMPSUMMON_MANUAL_DESPAWN);
                if (!wave)
                    continue;

                wave->SetReactState(REACT_PASSIVE);
                wave->CastSpell(wave, SPELL_ICE_WAVE, true);
                wave->GetMotionMaster()->MoveCirclePath(HagaraCenterPosition.GetPositionX(), HagaraCenterPosition.GetPositionY(), wave->GetPositionZ(), distance, true, IceWaveStepCount, IceWaveAngularSpeed * distance);
            }
        }
    }

    void CheckIceZones()
    {
        std::vector<AreaTrigger*> const snares = GetAreaTriggersOfSpell(me, SPELL_FROSTFLAKE_SNARE_AREA, 100.f);
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            bool const isTarget = player->IsAlive() && !player->IsGameMaster();
            UpdateZoneAura(player, SPELL_WATERY_ENTRENCHMENT, isTarget && player->GetExactDist2d(&HagaraCenterPosition) < WateryEntrenchmentRadius);
            UpdateZoneAura(player, SPELL_FROSTFLAKE_SNARE, isTarget && std::any_of(snares.begin(), snares.end(), [player](AreaTrigger const* snare)
            {
                return player->GetExactDist2d(snare) < FrostflakeSnareRadius;
            }));
        });
    }

    void UpdateZoneAura(Player* player, uint32 spellId, bool inside)
    {
        if (!inside)
            player->RemoveAurasDueToSpell(spellId);
        else if (!player->HasAura(spellId))
            me->AddAura(spellId, player);
    }

    void OverloadConductor(Creature* conductor)
    {
        _conductors[conductor->GetGUID()] = true;
        me->RemoveAurasDueToSpell(SPELL_CRYSTALLINE_TETHER_STORM, conductor->GetGUID());
        conductor->CastSpell(conductor, SPELL_OVERLOADED, true);
        conductor->CastSpell(conductor, SPELL_LIGHTNING_CONDUIT_VISUAL, true);
        Talk(SAY_ANNOUNCE_OVERLOAD);

        if (std::all_of(_conductors.begin(), _conductors.end(), [](std::pair<ObjectGuid const, bool> const& itr) { return itr.second; }))
        {
            if (IsWholeRaidLinked())
                instance->DoUpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, SPELL_HOLDING_HANDS_CREDIT, 0, me);
            Talk(SAY_LAST_CONDUCTOR_OVERLOADED);
            EndSpecial();
        }
        else
            Talk(SAY_CONDUCTOR_OVERLOADED);
    }

    // Achievement "Holding Hands"
    bool IsWholeRaidLinked() const
    {
        bool isLinked = true;
        uint32 const conduitSpellId = sSpellMgr->GetSpellIdForDifficulty(SPELL_LIGHTNING_CONDUIT, me);
        me->GetMap()->DoOnPlayers([&isLinked, conduitSpellId](Player* player)
        {
            if (!player->IsGameMaster() && !player->HasAura(conduitSpellId))
                isLinked = false;
        });
        return isLinked;
    }

    // The electricity of every overloaded conductor jumps from player to player and charges the conductors in its reach
    void UpdateLightningConduits()
    {
        std::vector<Player*> players;
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDist(player, 80.f))
                players.push_back(player);
        });

        std::vector<Player*> linkedPlayers;
        std::vector<Creature*> chargedConductors;
        for (std::pair<ObjectGuid const, bool> const& conductor : _conductors)
        {
            Creature* source = conductor.second ? ObjectAccessor::GetCreature(*me, conductor.first) : nullptr;
            for (Unit* node = source; node; )
            {
                if (node != source)
                    for (std::pair<ObjectGuid const, bool> const& other : _conductors)
                        if (!other.second)
                            if (Creature* creature = ObjectAccessor::GetCreature(*me, other.first))
                                if (node->GetExactDist2d(creature) <= ConduitRange && !Contains(chargedConductors, creature))
                                    chargedConductors.push_back(creature);

                Player* next = nullptr;
                for (Player* player : players)
                    if (node->GetExactDist2d(player) <= ConduitRange && !Contains(linkedPlayers, player))
                        if (!next || node->GetExactDist2d(player) < node->GetExactDist2d(next))
                            next = player;

                if (next)
                {
                    linkedPlayers.push_back(next);
                    if (!next->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_LIGHTNING_CONDUIT, me)))
                        node->CastSpell(next, SPELL_LIGHTNING_CONDUIT, CastSpellExtraArgs(true).SetOriginalCaster(me->GetGUID()));
                }
                node = next;
            }
        }

        for (Player* player : players)
            if (!Contains(linkedPlayers, player))
                player->RemoveAurasDueToSpell(sSpellMgr->GetSpellIdForDifficulty(SPELL_LIGHTNING_CONDUIT, me));

        for (Creature* conductor : chargedConductors)
            if (_specialActive)
                OverloadConductor(conductor);
    }

    // The value tells if the conductor is overloaded
    std::map<ObjectGuid, bool> _conductors;
    bool _frozenTempestNext;
    bool _specialActive;
    bool _firstCycle;
    uint8 _focusedAssaultCount;
    uint32 _icicleCount;
};

// 57926 - Hagara the Stormbinder
// Sends the waves of her servants from a Hover Disk before she fights herself. She comes as soon as somebody touches the Focusing Iris
struct npc_hagara_waves : public NullCreatureAI
{
    npc_hagara_waves(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _summons(creature), _wave(0), _active(false) { }

    void JustAppeared() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        me->setActive(true);
        _wave = _instance->GetData(DATA_EYE_OF_ETERNITY_WAVES);
        // She has not entered the disk yet
        _events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1ms);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _summons.Despawn(summon);
        if (!_active || HasWaveCreatures() || _events.GetNextEventTime(EVENT_SEND_WAVE))
            return;

        ++_wave;
        _instance->SetData(DATA_EYE_OF_ETERNITY_WAVES, _wave);
        if (_wave < EyeOfEternityWaveCount)
        {
            _events.ScheduleEvent(EVENT_OPEN_PORTALS, WaveDelays[_wave]);
            return;
        }

        _summons.DespawnAll();
        _events.Reset();
        _events.ScheduleEvent(EVENT_FLY_TO_CENTER, 1s);
    }

    // The Focusing Iris has been touched
    void SetData(uint32 type, uint32 /*value*/) override
    {
        if (type != DATA_EYE_OF_ETERNITY_WAVES || _active || _wave >= EyeOfEternityWaveCount)
            return;

        // The Iris vanishes on its own as soon as its animation is over
        _active = true;
        _irisGUID.Clear();
        _events.ScheduleEvent(EVENT_ARRIVE, 2s + 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    if (_wave >= EyeOfEternityWaveCount)
                    {
                        Leave();
                        break;
                    }
                    CheckPlayers();
                    _events.Repeat(1s);
                    break;
                case EVENT_ARRIVE:
                    SetHidden(false);
                    OpenPortals();
                    // Her own portal closes again when the wave comes from another one
                    if (_wave && std::none_of(std::begin(WaveGroups), std::end(WaveGroups), [this](WaveGroup const& group) { return group.Wave == _wave && group.PortalAngle == HagaraPortalAngle; }))
                        if (Creature* portal = SummonPortal(HagaraPortalAngle))
                            _oldPortals.push_back(portal->GetGUID());
                    _events.ScheduleEvent(EVENT_SEND_WAVE, 1s + 700ms);
                    if (!_wave)
                        _events.ScheduleEvent(EVENT_ARRIVAL_SPEECH, 3s);
                    break;
                case EVENT_ARRIVAL_SPEECH:
                    Talk(SAY_WAVES_ARRIVAL);
                    break;
                case EVENT_OPEN_PORTALS:
                    if (WaveTexts[_wave])
                        Talk(WaveTexts[_wave]);
                    OpenPortals();
                    _events.ScheduleEvent(EVENT_SEND_WAVE, 3s);
                    break;
                case EVENT_CLOSE_PORTALS:
                    for (ObjectGuid const& guid : _oldPortals)
                        if (Creature* portal = ObjectAccessor::GetCreature(*me, guid))
                            portal->DespawnOrUnsummon();
                    _oldPortals.clear();
                    break;
                case EVENT_SEND_WAVE:
                    SendWave();
                    break;
                case EVENT_FLY_TO_CENTER:
                    Talk(SAY_WAVES_DEFEATED);
                    FlyToCenter();
                    _events.ScheduleEvent(EVENT_LEAVE_DISK, 6s + 400ms);
                    break;
                case EVENT_LEAVE_DISK:
                    // The boss takes her place on the ground
                    if (Creature* hagara = _instance->GetCreature(DATA_HAGARA_THE_STORMBINDER))
                        if (hagara->IsAIEnabled())
                            hagara->AI()->SetData(DATA_EYE_OF_ETERNITY_WAVES, _wave);
                    me->SetVisible(false);
                    _events.ScheduleEvent(EVENT_HIDE_DISK, 1s);
                    break;
                case EVENT_HIDE_DISK:
                    Leave();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void SetHidden(bool hidden)
    {
        // The passenger must not appear before the disk
        Creature* disk = me->GetVehicleCreatureBase();
        if (disk && !hidden)
            disk->SetVisible(true);
        me->SetVisible(!hidden);
        if (disk && hidden)
            disk->SetVisible(false);
    }

    void Leave()
    {
        _events.Reset();
        SetHidden(true);
        me->setActive(false);
    }

    void FlyToCenter()
    {
        Creature* disk = me->GetVehicleCreatureBase();
        if (!disk)
            return;

        Movement::MoveSplineInit init(disk);
        init.MoveTo(HagaraCenterPosition.GetPositionX(), HagaraCenterPosition.GetPositionY(), HagaraCenterPosition.GetPositionZ() + DiskHeight, false);
        init.SetFly();
        init.SetVelocity(DiskSpeed);
        init.SetFacing(HagaraCenterPosition.GetOrientation());
        disk->GetMotionMaster()->LaunchMoveSpline(std::move(init));
    }

    bool HasWaveCreatures() const
    {
        return std::any_of(_summons.begin(), _summons.end(), [](ObjectGuid const& guid) { return guid.GetEntry() != NPC_HAGARA_TRASH_TWILIGHT_PORTAL; });
    }

    // The Focusing Iris returns when the raid has been defeated or has left the platform, the waves go on with the one that was not defeated
    void CheckPlayers()
    {
        if (!_active)
        {
            PlaceIris();
            return;
        }

        bool hasPlayers = false;
        me->GetMap()->DoOnPlayers([&hasPlayers](Player* player)
        {
            if (player->IsAlive() && player->GetExactDist(&HagaraCenterPosition) < PlatformRadius)
                hasPlayers = true;
        });

        if (hasPlayers)
        {
            CallGroups();
            return;
        }

        _active = false;
        for (uint32 eventId : { EVENT_ARRIVE, EVENT_ARRIVAL_SPEECH, EVENT_OPEN_PORTALS, EVENT_CLOSE_PORTALS, EVENT_SEND_WAVE })
            _events.CancelEvent(eventId);
        _oldPortals.clear();
        _summons.DespawnAll();
        PlaceIris();
    }

    void PlaceIris()
    {
        SetHidden(true);
        if (ObjectAccessor::GetGameObject(*me, _irisGUID))
            return;

        if (GameObject* iris = me->SummonGameObject(GO_THE_FOCUSING_IRIS, HagaraCenterPosition, QuaternionData(), 0))
        {
            iris->RemoveFlag(GAMEOBJECT_FLAGS, GO_FLAG_IN_USE);
            _irisGUID = iris->GetGUID();
        }
    }

    // The creatures of a portal fight together
    void CallGroups()
    {
        std::vector<Creature*> idle, engaged;
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() != NPC_HAGARA_TRASH_TWILIGHT_PORTAL)
                if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                    (creature->IsEngaged() ? engaged : idle).push_back(creature);

        for (Creature* creature : idle)
            for (Creature* helper : engaged)
                if (Unit* victim = helper->GetVictim())
                    if (creature->IsAIEnabled() && creature->GetHomePosition().GetExactDist2d(helper->GetHomePosition()) < GroupDistance)
                    {
                        creature->AI()->AttackStart(victim);
                        break;
                    }
    }

    void OpenPortals()
    {
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == NPC_HAGARA_TRASH_TWILIGHT_PORTAL)
                _oldPortals.push_back(guid);
        _events.ScheduleEvent(EVENT_CLOSE_PORTALS, 3s);

        float lastAngle = -1.f;
        for (WaveGroup const& group : WaveGroups)
        {
            if (group.Wave != _wave || group.PortalAngle == lastAngle)
                continue;

            lastAngle = group.PortalAngle;
            SummonPortal(group.PortalAngle);
        }
    }

    Creature* SummonPortal(float angle)
    {
        return me->SummonCreature(NPC_HAGARA_TRASH_TWILIGHT_PORTAL, GetPlatformPosition(me, angle, PortalDistance), TEMPSUMMON_MANUAL_DESPAWN);
    }

    // They stand in rows in front of their portal
    void SendWave()
    {
        std::map<float, uint8> sizes, positions;
        for (WaveGroup const& group : WaveGroups)
            if (group.Wave == _wave)
                sizes[group.PortalAngle] += group.Count;

        for (WaveGroup const& group : WaveGroups)
        {
            if (group.Wave != _wave)
                continue;

            for (uint8 i = 0; i < group.Count; ++i)
            {
                uint8 const index = positions[group.PortalAngle]++;
                float const distance = WaveDistance - float(index / WaveRowSize) * WaveSpacing;
                uint8 const rowSize = std::min<uint8>(sizes[group.PortalAngle] - index / WaveRowSize * WaveRowSize, WaveRowSize);
                float const angle = group.PortalAngle + (float(index % WaveRowSize) - float(rowSize - 1) / 2.f) * WaveSpacing / distance;
                if (Creature* creature = me->SummonCreature(group.Entry, GetPlatformPosition(me, group.PortalAngle, PortalDistance - 2.f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 2 * MINUTE * IN_MILLISECONDS))
                {
                    Position const destination = GetPlatformPosition(me, angle, distance);
                    creature->SetHomePosition(destination);
                    creature->GetMotionMaster()->MovePoint(0, destination, true);
                }
            }
        }
    }

    InstanceScript* const _instance;
    EventMap _events;
    SummonList _summons;
    GuidVector _oldPortals;
    ObjectGuid _irisGUID;
    uint32 _wave;
    bool _active;
};

// 210132 - The Focusing Iris
struct go_hagara_the_focusing_iris : public GameObjectAI
{
    go_hagara_the_focusing_iris(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* /*player*/) override
    {
        if (Creature* hagara = me->FindNearestCreature(NPC_HAGARA_DURING_THE_WAVES, 200.f))
            if (hagara->IsAIEnabled())
                hagara->AI()->SetData(DATA_EYE_OF_ETERNITY_WAVES, 0);
        return false;
    }
};

// 55695 - Ice Tomb
struct npc_hagara_ice_tomb : public NullCreatureAI
{
    npc_hagara_ice_tomb(Creature* creature) : NullCreatureAI(creature), _checkTimer(1 * IN_MILLISECONDS)
    {
        me->SetControlled(true, UNIT_STATE_ROOT);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_ICE_TOMB_TARGET)
            _targetGUID = guid;
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Player* target = ObjectAccessor::GetPlayer(*me, _targetGUID))
            target->RemoveAurasDueToSpell(SPELL_ICE_TOMB_STUN);
        me->DespawnOrUnsummon(2s);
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
        Player* target = ObjectAccessor::GetPlayer(*me, _targetGUID);
        if (!target || !target->HasAura(SPELL_ICE_TOMB_STUN))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _targetGUID;
    uint32 _checkTimer;
};

// 56108 - Ice Lance
struct npc_hagara_ice_lance : public NullCreatureAI
{
    npc_hagara_ice_lance(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript())
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        me->SetControlled(true, UNIT_STATE_ROOT);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _targetGUID = summoner->GetGUID();
        me->SetFacingToObject(summoner);
        DoCastSelf(SPELL_ICE_LANCE_VISUAL, true);
        DoCast(summoner, SPELL_ICE_LANCE_TARGET, true);
        _events.ScheduleEvent(EVENT_SHOOT_ICE_LANCE, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId != EVENT_SHOOT_ICE_LANCE)
                continue;

            Player* target = ObjectAccessor::GetPlayer(*me, _targetGUID);
            if (!target || !target->IsAlive() || _instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) != IN_PROGRESS)
            {
                me->DespawnOrUnsummon();
                return;
            }

            me->SetFacingToObject(target);
            DoCast(GetFirstPlayerInLine(target), SPELL_ICE_LANCE_MISSILE, true);
            _events.Repeat(1s);
        }
    }

private:
    // The lance hits the first player on its way to the target
    Player* GetFirstPlayerInLine(Player* target) const
    {
        Player* first = target;
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (player == target || !player->IsAlive() || player->IsGameMaster() || me->GetExactDist2d(player) >= me->GetExactDist2d(first))
                return;

            // Distance between the player and the line from the lance to the target
            float const angle = me->GetAngle(player) - me->GetAngle(target);
            if (std::cos(angle) > 0.f && std::fabs(std::sin(angle)) * me->GetExactDist2d(player) < 1.5f)
                first = player;
        });
        return first;
    }

    InstanceScript* const _instance;
    EventMap _events;
    ObjectGuid _targetGUID;
};

// 57867 - Collapsing Icicle
struct npc_hagara_collapsing_icicle : public NullCreatureAI
{
    npc_hagara_collapsing_icicle(Creature* creature) : NullCreatureAI(creature)
    {
        me->SetDisplayFromModel(0);
    }

    void JustAppeared() override
    {
        _events.ScheduleEvent(EVENT_ICICLE_FALL, 3s + 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ICICLE_FALL:
                    DoCastSelf(SPELL_ICICLE_FALL_VISUAL);
                    _events.ScheduleEvent(EVENT_ICICLE_IMPACT, 1s + 700ms);
                    break;
                case EVENT_ICICLE_IMPACT:
                    DoCastAOE(SPELL_ICE_SHARDS, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, IcicleDamage));
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
};

// 107851, 110898, 110899, 110900 - Focused Assault
class spell_hagara_focused_assault : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The strikes hit the current victim
        PreventDefaultAction();
        Unit* target = GetTarget();
        if (Unit* victim = target->GetVictim())
            if (target->IsWithinMeleeRange(victim))
                target->CastSpell(victim, GetSpellInfo()->Effects[EFFECT_1].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_hagara_focused_assault::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 104448 - Ice Tomb
class spell_hagara_ice_tomb : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* victim = GetCaster()->GetVictim();
        targets.remove_if([victim](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER || target == victim; });

        Map* map = GetCaster()->GetMap();
        Trinity::Containers::RandomResize(targets, map->Is25ManRaid() ? (map->IsHeroic() ? 6 : 5) : 2);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_ICE_TOMB_MISSILE, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hagara_ice_tomb::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_hagara_ice_tomb::HandleHit, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 104449 - Ice Tomb
class spell_hagara_ice_tomb_missile : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_ICE_TOMB_STUN, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_hagara_ice_tomb_missile::HandleHit, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 104451 - Ice Tomb
class spell_hagara_ice_tomb_stun : public AuraScript
{
    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (Unit* caster = GetCaster())
            if (Creature* tomb = caster->SummonCreature(NPC_ICE_TOMB, target->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5 * IN_MILLISECONDS))
                tomb->AI()->SetGUID(target->GetGUID(), DATA_ICE_TOMB_TARGET);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_hagara_ice_tomb_stun::AfterApply, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

// 105298 - Ice Lance
class spell_hagara_ice_lance_targeting : public SpellScript
{
    bool Load() override
    {
        _angle = frand(0.f, float(2 * M_PI));
        return true;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        Trinity::Containers::RandomResize(targets, 3);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        // Each target gets its own crystal, they are spread around the platform
        GetHitUnit()->CastSpell(GetPlatformPosition(GetCaster(), _angle, IceLanceDistance), uint32(GetEffectValue()), true);
        _angle += float(2 * M_PI) / 3.f;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hagara_ice_lance_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_hagara_ice_lance_targeting::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }

    float _angle = 0.f;
};

// 105285 - Target
class spell_hagara_ice_lance_target : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        // The Ice Lance chooses the player who gets hit
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_hagara_ice_lance_target::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 109315 - Icicle
class spell_hagara_icicle : public SpellScript
{
    bool Load() override
    {
        _destination = GetPlatformPosition(GetCaster(), frand(0.f, float(2 * M_PI)), frand(IcicleMinDistance, IcicleMaxDistance));
        return true;
    }

    void SelectDestination(SpellDestination& dest)
    {
        // Falls on the edge of the platform
        dest.Relocate(_destination);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_hagara_icicle::SelectDestination, EFFECT_0, TARGET_DEST_CASTER);
        OnDestinationTargetSelect.Register(&spell_hagara_icicle::SelectDestination, EFFECT_1, TARGET_DEST_CASTER);
    }

    Position _destination;
};

// 109325 - Frostflake
class spell_hagara_frostflake : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!_target)
        {
            targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER || target->ToPlayer()->HasAura(SPELL_FROSTFLAKE); });
            if (targets.empty())
                return;
            _target = Trinity::Containers::SelectRandomContainerElement(targets);
        }

        targets.clear();
        targets.push_back(_target);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hagara_frostflake::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
    }

    WorldObject* _target = nullptr;
};

class spell_hagara_frostflake_AuraScript : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        // The target gets slower every second
        if (GetStackAmount() < GetSpellInfo()->StackAmount)
            SetStackAmount(GetStackAmount() + 1);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The ice remains on the ground unless the target died or the tempest ended
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired) && !GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByEnemySpell))
            return;

        if (Unit* caster = GetCaster())
            caster->CastSpell(GetTarget(), SPELL_FROSTFLAKE_SNARE_AREA, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_hagara_frostflake_AuraScript::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove.Register(&spell_hagara_frostflake_AuraScript::AfterRemove, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 109557 - Storm Pillar
class spell_hagara_storm_pillar : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hagara_storm_pillar::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_hagara_storm_pillar::HandleHit, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_boss_hagara_the_stormbinder()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Hagara;
    RegisterDragonSoulCreatureAI(boss_hagara_the_stormbinder);
    RegisterDragonSoulCreatureAI(npc_hagara_waves);
    RegisterGameObjectAI(go_hagara_the_focusing_iris);
    RegisterDragonSoulCreatureAI(npc_hagara_ice_tomb);
    RegisterDragonSoulCreatureAI(npc_hagara_ice_lance);
    RegisterDragonSoulCreatureAI(npc_hagara_collapsing_icicle);
    RegisterSpellScript(spell_hagara_focused_assault);
    RegisterSpellScript(spell_hagara_ice_tomb);
    RegisterSpellScript(spell_hagara_ice_tomb_missile);
    RegisterSpellScript(spell_hagara_ice_tomb_stun);
    RegisterSpellScript(spell_hagara_ice_lance_targeting);
    RegisterSpellScript(spell_hagara_ice_lance_target);
    RegisterSpellScript(spell_hagara_icicle);
    RegisterSpellAndAuraScriptPair(spell_hagara_frostflake, spell_hagara_frostflake_AuraScript);
    RegisterSpellScript(spell_hagara_storm_pillar);
}
