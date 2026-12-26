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
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "bastion_of_twilight.h"
#include <array>

namespace BastionOfTwilight::Sinestra
{
enum Texts
{
    // Sinestra
    SAY_AGGRO                   = 0,
    SAY_SLAY                    = 1,
    SAY_SUMMON_WHELPS           = 2,
    SAY_PHASE_TWO               = 4,
    SAY_HARNESS_EGGS            = 5,
    SAY_ANNOUNCE_HARNESS_EGGS   = 7,
    SAY_PHASE_THREE             = 9,
    SAY_DEATH                   = 10,

    // Calen
    SAY_CALEN_APPEAR            = 0,
    SAY_CALEN_DUEL              = 1,
    SAY_CALEN_LOW_POWER         = 3,
    SAY_CALEN_WINNING           = 4,
    SAY_CALEN_SACRIFICE         = 5,
    SAY_CALEN_DEFEATED          = 6,

    // Twilight Whelp
    SAY_WHELP_DIED              = 0,
    SAY_WHELP_REVIVED           = 1,
    SAY_WHELP_DISINTEGRATED     = 2
};

enum Spells
{
    // Sinestra
    SPELL_DRAINED                       = 89350,
    SPELL_WRACK                         = 89421,
    SPELL_WRACK_JUMP                    = 89435,
    SPELL_FLAME_BREATH                  = 90125,
    SPELL_TWILIGHT_BLAST                = 89280,
    SPELL_TWILIGHT_EXTINCTION           = 86227,
    SPELL_TWILIGHT_EXTINCTION_DAMAGE    = 86226,
    SPELL_TWILIGHT_EXTINCTION_WIPE      = 87945, // Ignores every damage reduction
    SPELL_MANA_BARRIER                  = 87299,
    SPELL_TWILIGHT_POWER                = 87220,

    // Calen
    SPELL_FIERY_BARRIER                 = 87229,
    SPELL_FIERY_BARRIER_VISUAL          = 96431,
    SPELL_FIERY_RESOLVE_BEAM            = 87221,
    SPELL_FIERY_RESOLVE                 = 87323,
    SPELL_ESSENCE_OF_THE_RED            = 87946,

    // Shadow Orb
    SPELL_CHASE_PREY                    = 89281,
    SPELL_TWILIGHT_PULSE                = 92957,
    SPELL_TWILIGHT_SLICER               = 92851,

    // Pulsing Twilight Egg
    SPELL_TWILIGHT_CARAPACE             = 87654,
    SPELL_TWILIGHT_INFUSION             = 87655,

    // Twilight Flames
    SPELL_FLAMES                        = 95823,

    // Twilight Whelp
    SPELL_TWILIGHT_SPIT                 = 89299,

    // Twilight Essence
    SPELL_TWILIGHT_ESSENCE              = 89284,
    SPELL_TWILIGHT_ESSENCE_GROWTH       = 89288,

    // Twilight Spitecaller
    SPELL_SPAWN_VISUAL                  = 95790,
    SPELL_INDOMITABLE_PERIODIC          = 90044,
    SPELL_INDOMITABLE                   = 90045,
    SPELL_UNLEASH_ESSENCE               = 90028,

    // Twilight Drake
    SPELL_TWILIGHT_BREATH               = 90083,
    SPELL_ABSORB_ESSENCE                = 90107,
    SPELL_ABSORB_ESSENCE_VISUAL         = 95792
};

enum Events
{
    // Sinestra
    EVENT_WRACK = 1,
    EVENT_FLAME_BREATH,
    EVENT_TWILIGHT_SLICER,
    EVENT_SUMMON_WHELPS,
    EVENT_CHECK_MELEE_RANGE,
    EVENT_CALEN_APPEAR,
    EVENT_CALEN_WINNING,
    EVENT_TWILIGHT_EXTINCTION,
    EVENT_TWILIGHT_EXTINCTION_DAMAGE,
    EVENT_MANA_BARRIER,
    EVENT_START_DUEL,
    EVENT_DUEL_TICK,
    EVENT_HARNESS_EGGS,
    EVENT_DROP_CARAPACES,
    EVENT_RESTORE_CARAPACES,
    EVENT_SUMMON_BROOD,
    EVENT_DUEL_LOST,
    EVENT_ENGAGE_PHASE_THREE,

    // Calen
    EVENT_CALEN_SACRIFICE,
    EVENT_CALEN_ESSENCE_OF_THE_RED,
    EVENT_CALEN_DIE,

    // Shadow Orb
    EVENT_ORB_ACTIVATE,
    EVENT_ORB_CHECK_PREY,

    // Twilight Whelp
    EVENT_TWILIGHT_SPIT,
    EVENT_DISINTEGRATE,

    // Twilight Essence
    EVENT_GROW,

    // Twilight Spitecaller
    EVENT_UNLEASH_ESSENCE,

    // Twilight Drake
    EVENT_TWILIGHT_BREATH,
    EVENT_ABSORB_ESSENCE
};

enum Phases
{
    PHASE_ONE   = 1,
    PHASE_TWO   = 2,
    PHASE_THREE = 3
};

enum Actions
{
    // Sinestra
    ACTION_EGG_DESTROYED        = 1,

    // Calen
    ACTION_CALEN_APPEAR         = 1,
    ACTION_CALEN_DROP_BARRIER   = 2,
    ACTION_CALEN_START_DUEL     = 3,
    ACTION_CALEN_WINNING        = 4,
    ACTION_CALEN_SACRIFICE      = 5,
    ACTION_CALEN_DEFEATED       = 6,

    // Pulsing Twilight Egg
    ACTION_DROP_CARAPACE        = 1,
    ACTION_RESTORE_CARAPACE     = 2,

    // Twilight Flames
    ACTION_IGNITE               = 1,
    ACTION_EXTINGUISH           = 2,

    // Shadow Orb
    ACTION_ORB_CHANNEL_SLICER   = 1,

    // Twilight Whelp
    ACTION_REVIVE               = 1,

    // Twilight Essence
    ACTION_SHRINK               = 1
};

enum Data
{
    // Shadow Orb
    DATA_ORB_PREY       = 1,
    DATA_ORB_PARTNER    = 2,

    // Twilight Whelp
    DATA_WHELP_IS_DEAD  = 1
};

enum MovePoints
{
    POINT_LAND = 1
};

// Sinestra stands in a pit of lava. The players are fighting on the platform in front of her, two ledges are leading from there to the eggs
Position const PlatformCenterPos = { -985.0f, -770.0f, 439.0f };

// Both ends of the platform, next to the flames which are blocking the way to the eggs
std::array<Position, 2> const ShadowOrbSpawnPositions =
{{
    { -985.0f, -742.0f, 440.0f },
    { -940.0f, -770.0f, 440.0f }
}};

// The holes in the walls of the lair, taken from the spawns of the Sinestra Whelp Spawner creatures
std::array<Position, 5> const BroodSpawnPositions =
{{
    { -1146.2f, -684.1f, 459.4f },
    { -1139.6f, -668.3f, 457.5f },
    { -1003.6f, -588.1f, 456.0f },
    { -961.9f,  -592.0f, 453.8f },
    { -837.8f,  -761.0f, 466.4f }
}};

std::array<uint32, 5> constexpr WhelpEntries = { NPC_TWILIGHT_WHELP_1, NPC_TWILIGHT_WHELP_2, NPC_TWILIGHT_WHELP_3, NPC_TWILIGHT_WHELP_4, NPC_TWILIGHT_WHELP_5 };

float constexpr LandingRadius               = 12.0f;
float constexpr LandingSpeed                = 30.0f;
float constexpr SpitecallerEggDistance      = 15.0f;
float constexpr EssenceBaseRadius           = 4.0f;
float constexpr TwilightSlicerWidth         = 2.0f;
int32 constexpr WrackInitialDamage          = 2000;
float constexpr WrackDamageIncrease         = 1.3f;

// Values of the magical duel. All of them are percentages of the maximum per second.
float constexpr ManaBarrierBaseCost         = 1.5f;
float constexpr ManaBarrierHealingCost      = 2.0f;     // Mana for every percent of restored health
float constexpr EggManaRestore              = 2.0f;     // For every egg
float constexpr CalenBeamCost               = 1.5f;
float constexpr CalenHealthBurn             = 2.0f;
float constexpr CalenManaGain               = 3.0f;
float constexpr CalenMinimumHealth          = 10.0f;

// Position of the collision between both beams. 0 = Sinestra, 1 = Calen
float constexpr DuelStartProgress           = 0.67f;
float constexpr DuelMinProgress             = 0.33f;
float constexpr DuelLostProgress            = 0.95f;
float constexpr DuelProgressPerManaPercent  = 0.0003f;

float GetManaPct(Unit const* unit)
{
    int32 maxMana = unit->GetMaxPower(POWER_MANA);
    return maxMana > 0 ? 100.0f * unit->GetPower(POWER_MANA) / maxMana : 0.0f;
}

void ModifyManaByPct(Unit* unit, float pct)
{
    unit->ModifyPower(POWER_MANA, int32(unit->GetMaxPower(POWER_MANA) * pct / 100.0f));
}

// Adds are flying in from the holes in the walls and land on the platform before they are attacking
void FlyToLandingPoint(Creature* creature)
{
    float angle = frand(0.0f, 2.0f * float(M_PI));
    float distance = frand(0.0f, LandingRadius);
    float x = PlatformCenterPos.GetPositionX() + std::cos(angle) * distance;
    float y = PlatformCenterPos.GetPositionY() + std::sin(angle) * distance;
    float z = creature->GetMap()->GetHeight(creature->GetPhaseShift(), x, y, PlatformCenterPos.GetPositionZ() + 5.0f);
    if (z <= INVALID_HEIGHT)
        z = PlatformCenterPos.GetPositionZ();

    creature->SetReactState(REACT_PASSIVE);
    creature->SetDisableGravity(true);
    creature->GetMotionMaster()->MovePoint(POINT_LAND, x, y, z, false, LandingSpeed);
}

struct boss_sinestra final : public BossAI
{
    boss_sinestra(Creature* creature) : BossAI(creature, DATA_SINESTRA)
    {
        Initialize();
        SetCombatMovement(false);
    }

    void Initialize()
    {
        _carapacesDropped = false;
        _duelLost = false;
        _duelProgress = DuelStartProgress;
    }

    void Reset() override
    {
        _Reset();
        Initialize();

        // Sinestra can only be killed in the third phase
        me->SetUnkillable(true);

        // Sinestra is still weakened from her previous battles
        me->setRegeneratingHealth(false);
        if (!me->HasAura(SPELL_DRAINED))
            DoCastSelf(SPELL_DRAINED, true);
        me->SetHealth(me->CountPctFromMaxHealth(60));
        me->SetFullPower(POWER_MANA);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        events.SetPhase(PHASE_ONE);
        ScheduleCombatEvents(PHASE_ONE);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        _EnterEvadeMode();
        CleanupEncounter();
        summons.DespawnAll();
        ResetHelpers();
        _DespawnAtEvade();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        CleanupEncounter();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (events.IsInPhase(PHASE_ONE) && me->HealthBelowPctDamaged(30, damage))
            EnterPhaseTwo();
        else if (events.IsInPhase(PHASE_THREE) && damage >= me->GetHealth() && HasDeadRaidMember())
            instance->DoUpdateWorldState(WORLD_STATE_ID_CANT_HEAR_YOU_HOW_AWESOME_I_AM, 1);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_EGG_DESTROYED && events.IsInPhase(PHASE_TWO) && !_duelLost && GetLivingEggs().empty())
            EnterPhaseThree();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        // Sinestra is channeling during the whole second phase
        if (me->HasUnitState(UNIT_STATE_CASTING) && !events.IsInPhase(PHASE_TWO))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WRACK:
                {
                    Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true, false);
                    if (!target)
                        target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true);
                    if (target)
                        DoCast(target, SPELL_WRACK);
                    events.Repeat(61s);
                    break;
                }
                case EVENT_FLAME_BREATH:
                    DoCastAOE(SPELL_FLAME_BREATH);
                    events.Repeat(21s, 23s);
                    break;
                case EVENT_TWILIGHT_SLICER:
                    SummonShadowOrbs();
                    events.Repeat(28s);
                    break;
                case EVENT_SUMMON_WHELPS:
                    Talk(SAY_SUMMON_WHELPS);
                    for (std::size_t i = 0; i < WhelpEntries.size(); ++i)
                        me->SummonCreature(WhelpEntries[i], BroodSpawnPositions[i], TEMPSUMMON_MANUAL_DESPAWN);
                    events.Repeat(50s);
                    break;
                case EVENT_CHECK_MELEE_RANGE:
                    if (CastTwilightBlastIfNeeded())
                        events.Repeat(3s);
                    else
                        events.Repeat(1s);
                    break;
                case EVENT_CALEN_APPEAR:
                    if (Creature* calen = instance->GetCreature(DATA_CALEN))
                        calen->AI()->DoAction(ACTION_CALEN_APPEAR);
                    break;
                case EVENT_CALEN_WINNING:
                    if (Creature* calen = instance->GetCreature(DATA_CALEN))
                        calen->AI()->DoAction(ACTION_CALEN_WINNING);
                    break;
                case EVENT_TWILIGHT_EXTINCTION:
                    DoCastSelf(SPELL_TWILIGHT_EXTINCTION);
                    events.ScheduleEvent(EVENT_TWILIGHT_EXTINCTION_DAMAGE, 15s + 750ms, 0, PHASE_TWO);
                    break;
                case EVENT_TWILIGHT_EXTINCTION_DAMAGE:
                    // Only the players within Calen's barrier survive this
                    DoCastAOE(SPELL_TWILIGHT_EXTINCTION_DAMAGE, true);
                    events.ScheduleEvent(EVENT_MANA_BARRIER, 2s, 0, PHASE_TWO);
                    break;
                case EVENT_MANA_BARRIER:
                    me->SetFullPower(POWER_MANA);
                    DoCastSelf(SPELL_MANA_BARRIER);
                    if (Creature* calen = instance->GetCreature(DATA_CALEN))
                        calen->AI()->DoAction(ACTION_CALEN_DROP_BARRIER);
                    events.ScheduleEvent(EVENT_START_DUEL, 3s + 500ms, 0, PHASE_TWO);
                    break;
                case EVENT_START_DUEL:
                    if (Creature* channelTarget = instance->GetCreature(DATA_SINESTRA_CHANNEL_TARGET))
                        DoCast(channelTarget, SPELL_TWILIGHT_POWER);
                    if (Creature* calen = instance->GetCreature(DATA_CALEN))
                        calen->AI()->DoAction(ACTION_CALEN_START_DUEL);

                    // The flames in front of the eggs are vanishing
                    DoHelperAction(NPC_TWILIGHT_FLAMES, ACTION_EXTINGUISH);
                    events.ScheduleEvent(EVENT_DUEL_TICK, 3s, 0, PHASE_TWO);
                    events.ScheduleEvent(EVENT_SUMMON_BROOD, 8s, 0, PHASE_TWO);
                    break;
                case EVENT_DUEL_TICK:
                    if (UpdateDuel())
                        events.Repeat(1s);
                    break;
                case EVENT_HARNESS_EGGS:
                    Talk(SAY_HARNESS_EGGS);
                    Talk(SAY_ANNOUNCE_HARNESS_EGGS);
                    events.ScheduleEvent(EVENT_DROP_CARAPACES, 4s + 500ms, 0, PHASE_TWO);
                    events.ScheduleEvent(EVENT_CALEN_WINNING, 14s, 0, PHASE_TWO);
                    events.ScheduleEvent(EVENT_CALEN_WINNING, 54s, 0, PHASE_TWO);
                    events.Repeat(1min);
                    break;
                case EVENT_DROP_CARAPACES:
                    _carapacesDropped = true;
                    DoHelperAction(NPC_PULSING_TWILIGHT_EGG, ACTION_DROP_CARAPACE);
                    events.ScheduleEvent(EVENT_RESTORE_CARAPACES, 30s, 0, PHASE_TWO);
                    break;
                case EVENT_RESTORE_CARAPACES:
                    _carapacesDropped = false;
                    DoHelperAction(NPC_PULSING_TWILIGHT_EGG, ACTION_RESTORE_CARAPACE);
                    break;
                case EVENT_SUMMON_BROOD:
                    SummonTwilightBrood();
                    events.Repeat(40s);
                    break;
                case EVENT_DUEL_LOST:
                    DoCastAOE(SPELL_TWILIGHT_EXTINCTION_WIPE, true);
                    events.Repeat(3s);
                    break;
                case EVENT_ENGAGE_PHASE_THREE:
                    me->SetUnkillable(false);
                    me->RemoveAurasDueToSpell(SPELL_DRAINED);
                    me->SetReactState(REACT_AGGRESSIVE);
                    ScheduleCombatEvents(PHASE_THREE);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING) && !events.IsInPhase(PHASE_TWO))
                return;
        }

        if (!events.IsInPhase(PHASE_TWO))
            DoMeleeAttackIfReady();
    }

private:
    bool HasDeadRaidMember() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (!player->IsGameMaster() && !player->IsAlive())
                    return true;

        return false;
    }

    void ScheduleCombatEvents(uint8 phase)
    {
        // The third phase starts 5 seconds after her announcement
        bool isPhaseThree = phase == PHASE_THREE;
        events.ScheduleEvent(EVENT_CHECK_MELEE_RANGE, 3s, 0, phase);
        events.ScheduleEvent(EVENT_WRACK, 15s, 0, phase);
        events.ScheduleEvent(EVENT_SUMMON_WHELPS, isPhaseThree ? 45s : 16s, 0, phase);
        events.ScheduleEvent(EVENT_FLAME_BREATH, isPhaseThree ? 18s : 21s, 0, phase);
        events.ScheduleEvent(EVENT_TWILIGHT_SLICER, isPhaseThree ? 26s : 29s, 0, phase);
    }

    void EnterPhaseTwo()
    {
        events.Reset();
        events.SetPhase(PHASE_TWO);
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        summons.DespawnEntry(NPC_SHADOW_ORB);
        Talk(SAY_PHASE_TWO);

        events.ScheduleEvent(EVENT_TWILIGHT_EXTINCTION, 10s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_CALEN_APPEAR, 15s, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_CALEN_WINNING, 53s + 500ms, 0, PHASE_TWO);
        events.ScheduleEvent(EVENT_HARNESS_EGGS, 59s + 500ms, 0, PHASE_TWO);
    }

    void EnterPhaseThree()
    {
        events.Reset();
        events.SetPhase(PHASE_THREE);
        me->InterruptNonMeleeSpells(false);
        me->RemoveAurasDueToSpell(SPELL_TWILIGHT_POWER);
        me->RemoveAurasDueToSpell(SPELL_MANA_BARRIER);
        Talk(SAY_PHASE_THREE);

        if (Creature* calen = instance->GetCreature(DATA_CALEN))
            calen->AI()->DoAction(ACTION_CALEN_SACRIFICE);

        events.ScheduleEvent(EVENT_ENGAGE_PHASE_THREE, 5s, 0, PHASE_THREE);
    }

    // Returns false when the duel has been decided
    bool UpdateDuel()
    {
        Creature* calen = instance->GetCreature(DATA_CALEN);
        Creature* channelTarget = instance->GetCreature(DATA_SINESTRA_CHANNEL_TARGET);
        if (!calen || !calen->IsAlive())
        {
            LoseDuel(calen);
            return false;
        }

        if (_carapacesDropped)
            ModifyManaByPct(me, EggManaRestore * GetLivingEggs().size());

        // The one with more mana pushes the beam of the opponent back
        _duelProgress -= (GetManaPct(calen) - GetManaPct(me)) * DuelProgressPerManaPercent;
        _duelProgress = std::max(_duelProgress, DuelMinProgress);
        if (_duelProgress >= DuelLostProgress)
        {
            LoseDuel(calen);
            return false;
        }

        if (channelTarget)
        {
            float x = me->GetPositionX() + (calen->GetPositionX() - me->GetPositionX()) * _duelProgress;
            float y = me->GetPositionY() + (calen->GetPositionY() - me->GetPositionY()) * _duelProgress;
            channelTarget->GetMotionMaster()->MovePoint(0, x, y, channelTarget->GetHomePosition().GetPositionZ(), false, 4.0f);
        }

        return true;
    }

    void LoseDuel(Creature* calen)
    {
        _duelLost = true;
        if (calen && calen->IsAlive())
            calen->AI()->DoAction(ACTION_CALEN_DEFEATED);

        me->InterruptNonMeleeSpells(false);
        events.CancelEvent(EVENT_SUMMON_BROOD);
        events.CancelEvent(EVENT_HARNESS_EGGS);
        events.CancelEvent(EVENT_CALEN_WINNING);
        events.ScheduleEvent(EVENT_DUEL_LOST, 2s, 0, PHASE_TWO);
    }

    // Returns true if Twilight Blast has been cast
    bool CastTwilightBlastIfNeeded()
    {
        Unit* victim = me->GetVictim();
        if (!victim || me->IsWithinMeleeRange(victim))
            return false;

        bool hasTargetInMeleeRange = false;
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
        {
            Unit* target = ref->GetVictim();
            if (target->GetTypeId() == TYPEID_PLAYER && target->IsAlive() && me->IsWithinMeleeRange(target))
            {
                hasTargetInMeleeRange = true;
                break;
            }
        }

        if (hasTargetInMeleeRange)
        {
            // Sinestra does not leave her place, so she has to turn towards someone she can reach
            ResetThreat(victim);
            return false;
        }

        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
        {
            DoCast(target, SPELL_TWILIGHT_BLAST);
            return true;
        }

        return false;
    }

    void SummonShadowOrbs()
    {
        std::list<Unit*> targets;
        SelectTargetList(targets, 2, SELECT_TARGET_RANDOM, 0, 0.0f, true, false);
        if (targets.empty())
            SelectTargetList(targets, 1, SELECT_TARGET_RANDOM, 0, 0.0f, true);
        if (targets.empty())
            return;

        std::array<Creature*, 2> orbs = { };
        for (std::size_t i = 0; i < orbs.size(); ++i)
        {
            // The orbs are active for 15 seconds after they have been charged for 3 seconds
            orbs[i] = me->SummonCreature(NPC_SHADOW_ORB, ShadowOrbSpawnPositions[i], TEMPSUMMON_TIMED_DESPAWN, 18 * IN_MILLISECONDS);
            if (!orbs[i])
                return;
        }

        orbs[0]->AI()->SetGUID(targets.front()->GetGUID(), DATA_ORB_PREY);
        orbs[1]->AI()->SetGUID(targets.back()->GetGUID(), DATA_ORB_PREY);
        orbs[0]->AI()->SetGUID(orbs[1]->GetGUID(), DATA_ORB_PARTNER);
        orbs[1]->AI()->SetGUID(orbs[0]->GetGUID(), DATA_ORB_PARTNER);
        orbs[0]->AI()->DoAction(ACTION_ORB_CHANNEL_SLICER);
    }

    void SummonTwilightBrood()
    {
        // One Spitecaller appears on the ledge in front of every egg
        for (Creature* egg : GetLivingEggs())
        {
            Position pos = egg->GetPosition();
            float angle = egg->GetAngle(&PlatformCenterPos);
            pos.m_positionX += std::cos(angle) * SpitecallerEggDistance;
            pos.m_positionY += std::sin(angle) * SpitecallerEggDistance;
            pos.SetOrientation(angle);
            float z = me->GetMap()->GetHeight(me->GetPhaseShift(), pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ() + 5.0f);
            if (z > INVALID_HEIGHT)
                pos.m_positionZ = z;

            me->SummonCreature(NPC_TWILIGHT_SPITECALLER, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
        }

        std::vector<Position> spawns(BroodSpawnPositions.begin(), BroodSpawnPositions.end());
        Trinity::Containers::RandomResize(spawns, Is25ManRaid() ? 2 : 1);
        for (Position const& pos : spawns)
            me->SummonCreature(NPC_TWILIGHT_DRAKE, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS);
    }

    std::vector<Creature*> GetLivingEggs() const
    {
        std::vector<Creature*> eggs;
        GetCreatureListWithEntryInGrid(eggs, me, NPC_PULSING_TWILIGHT_EGG, 200.0f);
        eggs.erase(std::remove_if(eggs.begin(), eggs.end(), [](Creature const* egg) { return !egg->IsAlive(); }), eggs.end());
        return eggs;
    }

    void DoHelperAction(uint32 entry, int32 action)
    {
        std::vector<Creature*> helpers;
        GetCreatureListWithEntryInGrid(helpers, me, entry, 200.0f);
        for (Creature* helper : helpers)
            if (helper->IsAlive() && helper->AI())
                helper->AI()->DoAction(action);
    }

    void CleanupEncounter()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_WRACK, me));
        instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_WRACK_JUMP, me));
    }

    void ResetHelpers()
    {
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_ESSENCE_OF_THE_RED);
        DoHelperAction(NPC_TWILIGHT_FLAMES, ACTION_IGNITE);

        std::vector<Creature*> eggs;
        GetCreatureListWithEntryInGrid(eggs, me, NPC_PULSING_TWILIGHT_EGG, 200.0f);
        for (Creature* egg : eggs)
            egg->DespawnOrUnsummon(0ms, 30s);

        if (Creature* calen = instance->GetCreature(DATA_CALEN))
            calen->DespawnOrUnsummon(0ms, 30s);

        if (Creature* channelTarget = instance->GetCreature(DATA_SINESTRA_CHANNEL_TARGET))
        {
            channelTarget->GetMotionMaster()->Clear();
            channelTarget->NearTeleportTo(channelTarget->GetHomePosition());
        }
    }

    bool _carapacesDropped;
    bool _duelLost;
    float _duelProgress;
};

struct npc_sinestra_calen final : public ScriptedAI
{
    npc_sinestra_calen(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript())
    {
        SetCombatMovement(false);
    }

    void Reset() override
    {
        _events.Reset();
        _dueling = false;
        _saidLowPower = false;
        DespawnBarrier();
        // The corpse has to stay until the end of the encounter, Sinestra respawns Calen when she evades
        me->SetCorpseDelay(DAY);
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        me->SetFullHealth();
        me->SetFullPower(POWER_MANA);
        // Calen is hiding until Sinestra shows her true power
        me->SetVisible(false);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_BARRIER_COSMETIC_STALKER)
            return;

        _barrierGUID = summon->GetGUID();
        summon->CastSpell(summon, SPELL_FIERY_BARRIER_VISUAL, true);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        _dueling = false;
        DespawnBarrier();
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DoAction(int32 action) override
    {
        if (!me->IsAlive())
            return;

        switch (action)
        {
            case ACTION_CALEN_APPEAR:
                me->SetVisible(true);
                Talk(SAY_CALEN_APPEAR);
                DoCastSelf(SPELL_FIERY_BARRIER, true);
                break;
            case ACTION_CALEN_DROP_BARRIER:
                me->RemoveAurasDueToSpell(SPELL_FIERY_BARRIER);
                DespawnBarrier();
                break;
            case ACTION_CALEN_START_DUEL:
                _dueling = true;
                Talk(SAY_CALEN_DUEL);
                DoCastSelf(SPELL_FIERY_RESOLVE, true);
                if (Creature* channelTarget = _instance->GetCreature(DATA_SINESTRA_CHANNEL_TARGET))
                    DoCast(channelTarget, SPELL_FIERY_RESOLVE_BEAM);
                break;
            case ACTION_CALEN_WINNING:
                Talk(SAY_CALEN_WINNING);
                break;
            case ACTION_CALEN_SACRIFICE:
                StopDuel();
                _events.ScheduleEvent(EVENT_CALEN_SACRIFICE, 13s);
                break;
            case ACTION_CALEN_DEFEATED:
                StopDuel();
                Talk(SAY_CALEN_DEFEATED);
                me->KillSelf();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_dueling && !_saidLowPower && GetManaPct(me) < 30.0f)
        {
            _saidLowPower = true;
            Talk(SAY_CALEN_LOW_POWER);
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CALEN_SACRIFICE:
                    Talk(SAY_CALEN_SACRIFICE);
                    _events.ScheduleEvent(EVENT_CALEN_ESSENCE_OF_THE_RED, 11s);
                    break;
                case EVENT_CALEN_ESSENCE_OF_THE_RED:
                    DoCastAOE(SPELL_ESSENCE_OF_THE_RED, true);
                    _events.ScheduleEvent(EVENT_CALEN_DIE, 2s);
                    break;
                case EVENT_CALEN_DIE:
                    me->KillSelf();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void StopDuel()
    {
        _dueling = false;
        _events.Reset();
        me->InterruptNonMeleeSpells(false);
        me->RemoveAurasDueToSpell(SPELL_FIERY_RESOLVE_BEAM);
        me->RemoveAurasDueToSpell(sSpellMgr->GetSpellIdForDifficulty(SPELL_FIERY_RESOLVE, me));
    }

    void DespawnBarrier()
    {
        if (_barrierGUID.IsEmpty())
            return;

        if (Creature* barrier = ObjectAccessor::GetCreature(*me, _barrierGUID))
            barrier->DespawnOrUnsummon();
        _barrierGUID.Clear();
    }

    InstanceScript* _instance;
    EventMap _events;
    ObjectGuid _barrierGUID;
    bool _dueling = false;
    bool _saidLowPower = false;
};

struct npc_sinestra_pulsing_twilight_egg final : public NullCreatureAI
{
    npc_sinestra_pulsing_twilight_egg(Creature* creature) : NullCreatureAI(creature) { }

    void Reset() override
    {
        // The corpse has to stay until the end of the encounter, Sinestra respawns the eggs when she evades
        me->SetCorpseDelay(DAY);
        me->setRegeneratingHealth(false);
        me->SetFullHealth();
        RestoreCarapace();
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_DROP_CARAPACE:
                me->RemoveAurasDueToSpell(SPELL_TWILIGHT_CARAPACE);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->SetImmuneToPC(false);
                if (Creature* sinestra = GetSinestra())
                    DoCast(sinestra, SPELL_TWILIGHT_INFUSION);
                break;
            case ACTION_RESTORE_CARAPACE:
                me->InterruptNonMeleeSpells(false);
                RestoreCarapace();
                break;
            default:
                break;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Creature* sinestra = GetSinestra())
        {
            sinestra->RemoveAurasDueToSpell(SPELL_TWILIGHT_INFUSION, me->GetGUID());
            sinestra->AI()->DoAction(ACTION_EGG_DESTROYED);
        }
    }

private:
    void RestoreCarapace()
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToPC(true);
        DoCastSelf(SPELL_TWILIGHT_CARAPACE, true);
    }

    Creature* GetSinestra() const
    {
        InstanceScript* instance = me->GetInstanceScript();
        return instance ? instance->GetCreature(DATA_SINESTRA) : nullptr;
    }
};

struct npc_sinestra_twilight_flames final : public NullCreatureAI
{
    npc_sinestra_twilight_flames(Creature* creature) : NullCreatureAI(creature) { }

    void Reset() override
    {
        InstanceScript* instance = me->GetInstanceScript();
        if (instance && instance->GetBossState(DATA_SINESTRA) != DONE)
            DoCastSelf(SPELL_FLAMES, true);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_IGNITE:
                if (!me->HasAura(SPELL_FLAMES))
                    DoCastSelf(SPELL_FLAMES, true);
                break;
            case ACTION_EXTINGUISH:
                me->RemoveAurasDueToSpell(SPELL_FLAMES);
                break;
            default:
                break;
        }
    }
};

struct npc_sinestra_shadow_orb final : public ScriptedAI
{
    npc_sinestra_shadow_orb(Creature* creature) : ScriptedAI(creature), _channelsSlicer(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        DoCastSelf(SPELL_CHASE_PREY, true);
        _events.ScheduleEvent(EVENT_ORB_ACTIVATE, 3s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_ORB_PREY)
            _preyGUID = guid;
        else if (id == DATA_ORB_PARTNER)
            _partnerGUID = guid;
    }

    ObjectGuid GetGUID(int32 id) const override
    {
        return id == DATA_ORB_PARTNER ? _partnerGUID : _preyGUID;
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_ORB_CHANNEL_SLICER)
            _channelsSlicer = true;
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ORB_ACTIVATE:
                    DoCastSelf(SPELL_TWILIGHT_PULSE, true);
                    if (_channelsSlicer)
                        if (Creature* partner = ObjectAccessor::GetCreature(*me, _partnerGUID))
                            DoCast(partner, SPELL_TWILIGHT_SLICER, true);

                    if (Player* prey = ObjectAccessor::GetPlayer(*me, _preyGUID))
                        me->GetMotionMaster()->MoveFollow(prey, 0.0f, 0.0f, false, false, true);
                    _events.ScheduleEvent(EVENT_ORB_CHECK_PREY, 1s);
                    break;
                case EVENT_ORB_CHECK_PREY:
                {
                    Player* prey = ObjectAccessor::GetPlayer(*me, _preyGUID);
                    if (!prey || !prey->IsAlive())
                    {
                        // The prey is gone, hunt the next one
                        if (Player* newPrey = me->SelectNearestPlayer(100.0f))
                        {
                            _preyGUID = newPrey->GetGUID();
                            me->GetMotionMaster()->Clear();
                            me->GetMotionMaster()->MoveFollow(newPrey, 0.0f, 0.0f, false, false, true);
                        }
                    }
                    _events.Repeat(1s);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _preyGUID;
    ObjectGuid _partnerGUID;
    bool _channelsSlicer;
};

struct npc_sinestra_twilight_whelp final : public ScriptedAI
{
    npc_sinestra_twilight_whelp(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _hasLanded(false), _isDead(false) { }

    void JustAppeared() override
    {
        FlyToLandingPoint(me);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_LAND || _isDead)
            return;

        _hasLanded = true;
        me->SetDisableGravity(false);
        StartAttacking();
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_WHELP_IS_DEAD && _isDead ? 1 : 0;
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_isDead)
            damage = 0;
        else if (damage >= me->GetHealth())
        {
            // Do not leave the corpse and the essence in the air
            damage = _hasLanded ? 0 : me->GetHealth() - 1;
            if (_hasLanded)
                FakeDeath();
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_REVIVE || !_isDead)
            return;

        _isDead = false;
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToPC(false);
        me->SetFullHealth();
        Talk(SAY_WHELP_REVIVED);
        StartAttacking();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_isDead && !UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TWILIGHT_SPIT:
                    DoCastVictim(SPELL_TWILIGHT_SPIT);
                    _events.Repeat(5s, 7s);
                    break;
                case EVENT_DISINTEGRATE:
                    Talk(SAY_WHELP_DISINTEGRATED);
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }

        if (!_isDead)
            DoMeleeAttackIfReady();
    }

private:
    void StartAttacking()
    {
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();
        _events.Reset();
        _events.ScheduleEvent(EVENT_TWILIGHT_SPIT, 3s, 6s);
    }

    // The whelps are leaking their essence when they die and can be revived by the essence of their siblings until their corpse disintegrates
    void FakeDeath()
    {
        _isDead = true;
        _events.Reset();
        _events.ScheduleEvent(EVENT_DISINTEGRATE, 10s);
        Talk(SAY_WHELP_DIED);
        me->SetHealth(1);
        me->InterruptNonMeleeSpells(false);
        me->RemoveAllAuras();
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->SetDisableGravity(false);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToPC(true, true);
        me->SetStandState(UNIT_STAND_STATE_DEAD);

        Creature* sinestra = _instance->GetCreature(DATA_SINESTRA);
        if (!sinestra || !sinestra->IsEngaged())
            return;

        if (Creature* essence = sinestra->SummonCreature(NPC_TWILIGHT_ESSENCE, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN))
            essence->AI()->SetGUID(me->GetGUID());
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _hasLanded;
    bool _isDead;
};

struct npc_sinestra_twilight_essence final : public NullCreatureAI
{
    npc_sinestra_twilight_essence(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_TWILIGHT_ESSENCE, true);
        _events.ScheduleEvent(EVENT_GROW, 6s);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _whelpGUID = guid;
    }

    ObjectGuid GetGUID(int32 /*id*/) const override
    {
        return _whelpGUID;
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_SHRINK)
            return;

        // The pool vanishes once there is nothing left to absorb
        Aura* growth = me->GetAura(SPELL_TWILIGHT_ESSENCE_GROWTH);
        if (growth && growth->GetStackAmount() > 2)
            growth->ModStackAmount(-2);
        else
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_GROW)
            {
                DoCastSelf(SPELL_TWILIGHT_ESSENCE_GROWTH, true);
                _events.Repeat(6s);
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _whelpGUID;
};

struct npc_sinestra_twilight_spitecaller final : public ScriptedAI
{
    npc_sinestra_twilight_spitecaller(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_SPAWN_VISUAL, true);
        DoCastSelf(SPELL_INDOMITABLE_PERIODIC, true);
        DoZoneInCombat();
        _events.ScheduleEvent(EVENT_UNLEASH_ESSENCE, 8s, 10s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING) || me->HasUnitState(UNIT_STATE_CONTROLLED))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_UNLEASH_ESSENCE:
                    DoCastSelf(SPELL_UNLEASH_ESSENCE);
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

private:
    EventMap _events;
};

struct npc_sinestra_twilight_drake final : public ScriptedAI
{
    npc_sinestra_twilight_drake(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        FlyToLandingPoint(me);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_LAND)
            return;

        me->SetDisableGravity(false);
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();
        _events.ScheduleEvent(EVENT_TWILIGHT_BREATH, 6s, 9s);
        _events.ScheduleEvent(EVENT_ABSORB_ESSENCE, 1s);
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
            switch (eventId)
            {
                case EVENT_TWILIGHT_BREATH:
                    DoCastVictim(SPELL_TWILIGHT_BREATH);
                    _events.Repeat(12s, 15s);
                    break;
                case EVENT_ABSORB_ESSENCE:
                    AbsorbNearbyEssence();
                    _events.Repeat(2s);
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
    void AbsorbNearbyEssence()
    {
        std::vector<Creature*> essences;
        GetCreatureListWithEntryInGrid(essences, me, NPC_TWILIGHT_ESSENCE, 80.0f);
        for (Creature* essence : essences)
        {
            if (!essence->IsAlive() || essence->GetExactDist2d(me) > essence->GetObjectScale() * EssenceBaseRadius)
                continue;

            essence->CastSpell(me, SPELL_ABSORB_ESSENCE_VISUAL, true);
            DoCastSelf(SPELL_ABSORB_ESSENCE, true);
            essence->AI()->DoAction(ACTION_SHRINK);
            break;
        }
    }

    EventMap _events;
};

// 89421, 92955, 89435, 92956 - Wrack
class spell_sinestra_wrack : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_WRACK_JUMP });
    }

    void HandlePeriodicUpdate(AuraEffect* aurEff)
    {
        // The damage starts at a low value and increases rapidly
        if (uint32 tick = aurEff->GetTickNumber())
            aurEff->SetAmount(int32(WrackInitialDamage * std::pow(WrackDamageIncrease, float(tick - 1))));
    }

    void HandleDispel(DispelInfo* /*dispelInfo*/)
    {
        int32 remainingDuration = GetDuration();
        if (remainingDuration <= 0)
            return;

        // The remaining duration is kept while the damage starts from the beginning
        Unit* target = GetUnitOwner();
        target->CastSpell(target, SPELL_WRACK_JUMP, CastSpellExtraArgs(TRIGGERED_FULL_MASK)
            .SetOriginalCaster(GetCasterGUID())
            .AddSpellBP0(WrackInitialDamage)
            .AddSpellMod(SPELLVALUE_BASE_POINT1, remainingDuration)
            .AddSpellMod(SPELLVALUE_DURATION, remainingDuration));
    }

    void Register() override
    {
        OnEffectUpdatePeriodic.Register(&spell_sinestra_wrack::HandlePeriodicUpdate, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE);
        AfterDispel.Register(&spell_sinestra_wrack::HandleDispel);
    }
};

// 89435, 92956 - Wrack
class spell_sinestra_wrack_jump : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        uint32 wrackId = sSpellMgr->GetSpellIdForDifficulty(SPELL_WRACK, caster);
        uint32 wrackJumpId = sSpellMgr->GetSpellIdForDifficulty(SPELL_WRACK_JUMP, caster);

        targets.remove_if([&](WorldObject* target)
        {
            Player* player = target->ToPlayer();
            return !player || player == caster || !player->IsAlive() || player->IsGameMaster() || player->HasAura(wrackId) || player->HasAura(wrackJumpId);
        });

        targets.sort(Trinity::ObjectDistanceOrderPred(caster));
        if (targets.size() > 2)
            targets.resize(2);

        _targets = targets;
    }

    void CopyTargets(std::list<WorldObject*>& targets)
    {
        targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sinestra_wrack_jump::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_sinestra_wrack_jump::CopyTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
    }

    std::list<WorldObject*> _targets;
};

// 92852, 92954 - Twilight Slicer
class spell_sinestra_twilight_slicer : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Only targets between both orbs are touching the beam
        Creature* orb = GetCaster()->ToCreature();
        Creature* partner = orb && orb->AI() ? ObjectAccessor::GetCreature(*orb, orb->AI()->GetGUID(DATA_ORB_PARTNER)) : nullptr;
        if (!partner)
        {
            targets.clear();
            return;
        }

        targets.remove_if([orb, partner](WorldObject* target)
        {
            return !target->IsInBetween(orb, partner, TwilightSlicerWidth);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sinestra_twilight_slicer::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 88146, 92950 - Twilight Essence
class spell_sinestra_twilight_essence : public SpellScript
{
    void FilterWhelps(std::list<WorldObject*>& targets)
    {
        Creature* essence = GetCaster()->ToCreature();
        if (!essence || !essence->AI())
        {
            targets.clear();
            return;
        }

        ObjectGuid ownWhelpGUID = essence->AI()->GetGUID();
        targets.remove_if([&](WorldObject* target)
        {
            Creature* whelp = target->ToCreature();
            if (!whelp || !whelp->AI() || whelp->GetGUID() == ownWhelpGUID)
                return true;

            if (std::find(WhelpEntries.begin(), WhelpEntries.end(), whelp->GetEntry()) == WhelpEntries.end())
                return true;

            return !whelp->AI()->GetData(DATA_WHELP_IS_DEAD) || !IsWithinPool(whelp);
        });
    }

    void FilterEnemies(std::list<WorldObject*>& targets)
    {
        targets.remove_if([&](WorldObject* target) { return !IsWithinPool(target); });
    }

    void HandleRevive(SpellEffIndex /*effIndex*/)
    {
        if (Creature* whelp = GetHitCreature())
            if (whelp->AI())
                whelp->AI()->DoAction(ACTION_REVIVE);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_sinestra_twilight_essence::FilterWhelps, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_sinestra_twilight_essence::FilterEnemies, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_sinestra_twilight_essence::HandleRevive, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }

private:
    // The spell itself covers the whole lair, the size of the pool determines who is affected
    bool IsWithinPool(WorldObject const* target)
    {
        return GetCaster()->GetExactDist2d(target) <= GetCaster()->GetObjectScale() * EssenceBaseRadius;
    }
};

// 87299 - Mana Barrier
class spell_sinestra_mana_barrier : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        float cost = ManaBarrierBaseCost;
        uint32 missingHealth = target->GetMaxHealth() - target->GetHealth();
        if (missingHealth && target->GetPower(POWER_MANA) > 0)
        {
            cost += ManaBarrierHealingCost * 100.0f * missingHealth / target->GetMaxHealth();
            target->SetHealth(target->GetMaxHealth());
        }

        ModifyManaByPct(target, -cost);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_sinestra_mana_barrier::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 87323, 92941 - Fiery Resolve
class spell_sinestra_fiery_resolve : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        // Calen burns his own health to restore the mana which he needs for the duel
        Unit* target = GetTarget();
        ModifyManaByPct(target, -CalenBeamCost);
        if (target->GetHealthPct() <= CalenMinimumHealth || GetManaPct(target) >= 100.0f - CalenBeamCost / 2.0f)
            return;

        target->SetHealth(target->GetHealth() - uint32(target->GetMaxHealth() * CalenHealthBurn / 100.0f));
        ModifyManaByPct(target, CalenManaGain);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_sinestra_fiery_resolve::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 90044 - Indomitable
class spell_sinestra_indomitable : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_INDOMITABLE });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        if (!target->HasUnitState(UNIT_STATE_CONTROLLED))
        {
            _controlledTicks = 0;
            return;
        }

        if (++_controlledTicks < aurEff->GetAmount())
            return;

        _controlledTicks = 0;
        target->CastSpell(target, SPELL_INDOMITABLE, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_sinestra_indomitable::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
    }

    int32 _controlledTicks = 0;
};
}

void AddSC_boss_sinestra()
{
    using namespace BastionOfTwilight;
    using namespace BastionOfTwilight::Sinestra;
    RegisterBastionOfTwilightCreatureAI(boss_sinestra);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_calen);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_pulsing_twilight_egg);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_twilight_flames);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_shadow_orb);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_twilight_whelp);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_twilight_essence);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_twilight_spitecaller);
    RegisterBastionOfTwilightCreatureAI(npc_sinestra_twilight_drake);
    RegisterSpellScript(spell_sinestra_wrack);
    RegisterSpellScript(spell_sinestra_wrack_jump);
    RegisterSpellScript(spell_sinestra_twilight_slicer);
    RegisterSpellScript(spell_sinestra_twilight_essence);
    RegisterSpellScript(spell_sinestra_mana_barrier);
    RegisterSpellScript(spell_sinestra_fiery_resolve);
    RegisterSpellScript(spell_sinestra_indomitable);
}
