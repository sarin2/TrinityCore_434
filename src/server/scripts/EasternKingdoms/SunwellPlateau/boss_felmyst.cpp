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

/* ScriptData
SDName: Boss_Felmyst
SD%Complete: 0
SDComment:
EndScriptData */

#include "ScriptMgr.h"
#include "CellImpl.h"
#include "Containers.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "sunwell_plateau.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace SunwellPlateau::Felwyst
{
enum Yells
{
    YELL_BIRTH                                    = 0,
    YELL_KILL                                     = 1,
    YELL_BREATH                                   = 2,
    YELL_TAKEOFF                                  = 3,
    YELL_BERSERK                                  = 4,
    YELL_DEATH                                    = 5,
    EMOTE_DEEP_BREATH                             = 7,

    YELL_KALECGOS                                 = 11
};

enum Spells
{
    //Aura
    AURA_SUNWELL_RADIANCE                         = 45769,
    AURA_NOXIOUS_FUMES                            = 47002,

    //Land phase
    SPELL_CLEAVE                                  = 19983,
    SPELL_CORROSION                               = 45866,
    SPELL_GAS_NOVA                                = 45855,
    SPELL_ENCAPSULATE_CHANNEL                     = 45661,
    // SPELL_ENCAPSULATE_EFFECT                      = 45665,
    // SPELL_ENCAPSULATE_AOE                         = 45662,

    //Flight phase
    SPELL_VAPOR_SELECT                            = 45391,   // fel to player, force cast 45392, 50000y selete target
    SPELL_VAPOR_SUMMON                            = 45392,   // player summon vapor, radius around caster, 5y,
    SPELL_VAPOR_FORCE                             = 45388,   // vapor to fel, force cast 45389
    SPELL_VAPOR_CHANNEL                           = 45389,   // fel to vapor, green beam channel
    SPELL_VAPOR_TRIGGER                           = 45411,   // linked to 45389, vapor to self, trigger 45410 and 46931
    SPELL_VAPOR_DAMAGE                            = 46931,   // vapor damage, 4000
    SPELL_TRAIL_SUMMON                            = 45410,   // vapor summon trail
    SPELL_TRAIL_TRIGGER                           = 45399,   // trail to self, trigger 45402
    SPELL_TRAIL_DAMAGE                            = 45402,   // trail damage, 2000 + 2000 dot
    SPELL_DEAD_SUMMON                             = 45400,   // summon blazing dead, 5min
    SPELL_DEAD_PASSIVE                            = 45415,
    SPELL_FOG_BREATH                              = 45495,   // fel to self, speed burst
    SPELL_FOG_TRIGGER                             = 45582,   // fog to self, trigger 45782
    SPELL_FOG_FORCE                               = 45782,   // fog to player, force cast 45714
    SPELL_FOG_INFORM                              = 45714,   // player let fel cast 45717, script effect
    SPELL_FOG_CHARM                               = 45717,   // fel to player
    SPELL_FOG_CHARM2                              = 45726,   // link to 45717

    SPELL_TRANSFORM_TRIGGER                       = 44885,   // madrigosa to self, trigger 46350
    SPELL_TRANSFORM_VISUAL                        = 46350,   // 46411stun?
    SPELL_TRANSFORM_VISUAL_FELMYST                = 45068,   // become fel
    SPELL_FELMYST_SUMMON                          = 45069,

    //Other
    SPELL_BERSERK                                 = 45078,
    SPELL_CLOUD_VISUAL                            = 45212,
    SPELL_CLOUD_SUMMON                            = 45884
};

enum PhaseFelmyst
{
    PHASE_NONE,
    PHASE_GROUND,
    PHASE_FLIGHT,
    PHASE_LANDING
};

enum EventFelmyst
{
    EVENT_NONE,
    EVENT_BERSERK,

    EVENT_CLEAVE,
    EVENT_CORROSION,
    EVENT_GAS_NOVA,
    EVENT_ENCAPSULATE,
    EVENT_FLIGHT,

    EVENT_TAKEOFF,
    EVENT_VAPOR,
    EVENT_VAPOR_END,
    EVENT_FLY_TO_LANE,
    EVENT_DEEP_BREATH,
    EVENT_SUMMON_FOG,
    EVENT_LAND
};

enum PointsFelmyst
{
    POINT_FLIGHT_START                            = 1,
    POINT_TAKEOFF,
    POINT_LANE,
    POINT_LANE_END,
    POINT_LAND
};

// The breath crosses the garden on one of three lanes from one flight target to the other, the places of the two outer lanes are estimated
float const BreathLanes[]     = { 0.0f, 30.0f, 60.0f };
Position const LaneLeft       = { 1468.38f, 730.267f, 60.0833f, 0.0f };
Position const LaneRight      = { 1458.17f, 501.295f, 60.0833f, 0.0f };
float constexpr FogDistance   = 9.0f;
float constexpr BreathSpeed   = 90.0f;

class boss_felmyst : public CreatureScript
{
public:
    boss_felmyst() : CreatureScript("boss_felmyst") { }

    struct boss_felmystAI : public ScriptedAI
    {
        boss_felmystAI(Creature* creature) : ScriptedAI(creature), skeletons(me)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            phase = PHASE_NONE;
            breathCount = 0;
            fogCount = 0;
            onLeftSide = false;
        }

        InstanceScript* instance;
        PhaseFelmyst phase;
        EventMap events;
        SummonList skeletons;

        uint32 breathCount;
        uint32 fogCount;
        bool onLeftSide;
        Position laneStart;
        Position laneEnd;

        void Reset() override
        {
            Initialize();

            events.Reset();

            me->SetDisableGravity(true);
            me->SetFloatValue(UNIT_FIELD_BOUNDINGRADIUS, 10);
            me->SetFloatValue(UNIT_FIELD_COMBATREACH, 10);

            DespawnSummons(NPC_VAPOR_TRAIL);
            skeletons.DespawnAll();
            me->setActive(true); // she has no spawn, an unloaded grid would remove her for good

            // The charm has no duration
            instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_FOG_CHARM);
            instance->SetBossState(DATA_FELMYST, NOT_STARTED);
        }

        void IsSummonedBy(Unit* /*summoner*/) override
        {
            Talk(YELL_BIRTH);
        }

        void JustAppeared() override
        {
            me->SetHomePosition(FelmystFlightStart);
            me->GetMotionMaster()->MoveTakeoff(POINT_FLIGHT_START, FelmystFlightStart, 10.0f);
        }

        void JustReachedHome() override
        {
            StartCircling();
        }

        void StartCircling()
        {
            me->SetDisableGravity(true); // lost on the way home
            // radius and speed are estimated
            me->GetMotionMaster()->MoveCirclePath(FelmystFlightCenter.GetPositionX(), FelmystFlightCenter.GetPositionY(), FelmystFlightCenter.GetPositionZ(),
                FelmystFlightCenter.GetExactDist2d(FelmystFlightStart), true, 16, 8.0f);
        }

        void JustEngagedWith(Unit* who) override
        {
            events.ScheduleEvent(EVENT_BERSERK, 600000);

            DoZoneInCombat();
            DoCast(me, AURA_SUNWELL_RADIANCE, true);
            DoCast(me, AURA_NOXIOUS_FUMES, true);

            ScheduleGroundEvents();
            Land(who);

            instance->SetBossState(DATA_FELMYST, IN_PROGRESS);
        }

        void AttackStart(Unit* who) override
        {
            if (phase == PHASE_GROUND)
                ScriptedAI::AttackStart(who);
            else if (who) // without a new victim she evades when the current one dies or is charmed
                me->Attack(who, false);
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (phase == PHASE_NONE || phase == PHASE_GROUND)
                ScriptedAI::MoveInLineOfSight(who);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(YELL_KILL);
        }

        void JustDied(Unit* /*killer*/) override
        {
            events.Reset();
            Talk(YELL_DEATH);

            instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_FOG_CHARM);
            instance->SetBossState(DATA_FELMYST, DONE);

            // the moment and the place are estimated
            if (Creature* kalecgos = me->SummonCreature(NPC_KALECGOS_KJ, FelmystFlightCenter.GetPositionX(), FelmystFlightCenter.GetPositionY(), FelmystFlightCenter.GetPositionZ() + 40.0f, 0.0f, TEMPSUMMON_TIMED_DESPAWN, 20000))
                kalecgos->m_Events.AddEventAtOffset([kalecgos]() { kalecgos->AI()->Talk(YELL_KALECGOS); }, 8s);
        }

        void SpellHit(WorldObject* caster, SpellInfo const* spell) override
        {
            if (!caster || !caster->IsUnit())
                return;

            Unit* unitCaster = caster->ToUnit();

            // workaround for linked aura
            /*if (spell->Id == SPELL_VAPOR_FORCE)
            {
                caster->CastSpell(caster, SPELL_VAPOR_TRIGGER, true);
            }*/
            // SPELL_FOG_CHARM2 is linked to the charm in spell_linked_spell
            if (spell->Id == SPELL_FOG_INFORM && !unitCaster->HasAura(SPELL_FOG_CHARM))
                me->CastSpell(unitCaster, SPELL_FOG_CHARM, true);
        }

        void JustSummoned(Creature* summon) override
        {
            if (summon->GetEntry() == NPC_DEAD)
            {
                skeletons.Summon(summon);
                summon->AI()->AttackStart(SelectTarget(SELECT_TARGET_RANDOM));
                DoZoneInCombat(summon);
                summon->CastSpell(summon, SPELL_DEAD_PASSIVE, true);
            }
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            skeletons.Despawn(summon);
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            // The id of a finished chase is the guid of its target, not a point
            if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
                return;

            switch (id)
            {
                case POINT_FLIGHT_START:
                    if (phase == PHASE_NONE)
                        StartCircling();
                    break;
                case POINT_LANE:
                    if (phase == PHASE_FLIGHT)
                        me->SetFacingTo(me->GetAngle(&laneEnd));
                    break;
                case POINT_LANE_END:
                    if (phase == PHASE_FLIGHT)
                    {
                        SummonFog();
                        events.CancelEvent(EVENT_SUMMON_FOG); // only while she breathes
                        me->RemoveAurasDueToSpell(SPELL_FOG_BREATH);
                        onLeftSide = !onLeftSide;
                        if (breathCount < 3)
                            FlyToLane();
                    }
                    break;
                case POINT_LAND:
                    if (phase == PHASE_LANDING)
                    {
                        me->SetDisableGravity(false);
                        me->SetSpeedRate(MOVE_RUN, 2.0f);
                        phase = PHASE_GROUND;
                        if (breathCount) // not after the pull
                            ScheduleGroundEvents();
                        if (Unit* target = SelectTarget(SELECT_TARGET_MAXTHREAT))
                        {
                            AttackStart(target);
                            DoStartMovement(target); // the victim may be the same as before the flight
                        }
                    }
                    break;
                default:
                    break;
            }
        }

        void DamageTaken(Unit*, uint32 &damage) override
        {
            if (phase != PHASE_GROUND && damage >= me->GetHealth())
                damage = 0;
        }

        void ScheduleGroundEvents()
        {
            events.ScheduleEvent(EVENT_CLEAVE, urand(5000, 10000));
            events.ScheduleEvent(EVENT_CORROSION, urand(11000, 17000));
            events.ScheduleEvent(EVENT_GAS_NOVA, 17000);
            events.ScheduleEvent(EVENT_ENCAPSULATE, 30000); // the next one would not end before the flight
            events.ScheduleEvent(EVENT_FLIGHT, breathCount ? 64000 : 60000);
        }

        void StartFlight()
        {
            phase = PHASE_FLIGHT;
            breathCount = 0;
            events.CancelEvent(EVENT_CLEAVE);
            events.CancelEvent(EVENT_CORROSION);
            events.CancelEvent(EVENT_GAS_NOVA);
            events.CancelEvent(EVENT_ENCAPSULATE);

            me->GetMotionMaster()->Clear(false);
            me->StopMoving();
            me->HandleEmoteCommand(EMOTE_ONESHOT_LIFTOFF);
            Talk(YELL_TAKEOFF);

            events.ScheduleEvent(EVENT_TAKEOFF, 2000);
            events.ScheduleEvent(EVENT_VAPOR, 5000);
            events.ScheduleEvent(EVENT_VAPOR, 17000);
            events.ScheduleEvent(EVENT_VAPOR_END, 15000);
            events.ScheduleEvent(EVENT_VAPOR_END, 27000);
            events.ScheduleEvent(EVENT_FLY_TO_LANE, 27500);
            events.ScheduleEvent(EVENT_DEEP_BREATH, 43000);
            events.ScheduleEvent(EVENT_DEEP_BREATH, 61300);
            events.ScheduleEvent(EVENT_DEEP_BREATH, 79600);
            events.ScheduleEvent(EVENT_LAND, 98000);
        }

        void FlyToLane()
        {
            float lane = Trinity::Containers::SelectRandomContainerElement(BreathLanes);
            laneStart = onLeftSide ? LaneLeft : LaneRight;
            laneEnd = onLeftSide ? LaneRight : LaneLeft;
            laneStart.m_positionX += lane;
            laneEnd.m_positionX += lane;
            me->GetMotionMaster()->MovePoint(POINT_LANE, laneStart, false, 20.0f);
        }

        void SummonVapor()
        {
            Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 150, true);
            if (!target)
                target = ObjectAccessor::GetUnit(*me, instance->GetGuidData(DATA_PLAYER_GUID));

            if (!target)
            {
                EnterEvadeMode();
                return;
            }

            //target->CastSpell(target, SPELL_VAPOR_SUMMON, true); need core support
            if (Creature* Vapor = me->SummonCreature(NPC_VAPOR, target->GetPositionX() - 5 + rand32() % 10, target->GetPositionY() - 5 + rand32() % 10, target->GetPositionZ(), 0, TEMPSUMMON_TIMED_DESPAWN, 9000))
            {
                Vapor->AI()->AttackStart(target);
                me->InterruptNonMeleeSpells(false);
                DoCast(Vapor, SPELL_VAPOR_CHANNEL, false); // core bug
                Vapor->CastSpell(Vapor, SPELL_VAPOR_TRIGGER, true);
            }
        }

        // The whole way behind her is filled with fog
        void SummonFog()
        {
            float const length = laneStart.GetExactDist2d(&laneEnd);
            float const passed = std::min(laneStart.GetExactDist2d(me), length);
            for (; fogCount * FogDistance <= passed; ++fogCount)
            {
                float const part = fogCount * FogDistance / length;
                float const x = laneStart.GetPositionX() + (laneEnd.GetPositionX() - laneStart.GetPositionX()) * part;
                float const y = laneStart.GetPositionY() + (laneEnd.GetPositionY() - laneStart.GetPositionY()) * part;
                float const z = me->GetMapHeight(x, y, 40.0f); // below the roofs
                if (z <= INVALID_HEIGHT)
                    continue;

                if (Creature* Fog = me->SummonCreature(NPC_VAPOR_TRAIL, x, y, z, 0, TEMPSUMMON_TIMED_DESPAWN, 10000))
                {
                    Fog->RemoveAurasDueToSpell(SPELL_TRAIL_TRIGGER);
                    Fog->CastSpell(Fog, SPELL_FOG_TRIGGER, true);
                }
            }
        }

        void Land(Unit* target)
        {
            phase = PHASE_LANDING;
            float x, y, z;
            target->GetContactPoint(me, x, y, z);
            me->GetMotionMaster()->MoveLand(POINT_LAND, { x, y, z }, 18.0f);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
            {
                if (phase == PHASE_FLIGHT && !me->IsInEvadeMode())
                    EnterEvadeMode();
                return;
            }

            events.Update(diff);

            if (me->IsNonMeleeSpellCast(false))
                return;

            switch (events.ExecuteEvent())
            {
                case EVENT_BERSERK:
                    Talk(YELL_BERSERK);
                    DoCast(me, SPELL_BERSERK, true);
                    break;
                case EVENT_CLEAVE:
                    DoCastVictim(SPELL_CLEAVE, false);
                    events.ScheduleEvent(EVENT_CLEAVE, urand(5000, 10000));
                    break;
                case EVENT_CORROSION:
                    Talk(YELL_BREATH);
                    DoCastVictim(SPELL_CORROSION, false);
                    events.ScheduleEvent(EVENT_CORROSION, urand(32000, 37000));
                    break;
                case EVENT_GAS_NOVA:
                    DoCast(me, SPELL_GAS_NOVA, false);
                    events.ScheduleEvent(EVENT_GAS_NOVA, urand(19000, 21000));
                    break;
                case EVENT_ENCAPSULATE:
                {
                    // shares its category cooldown with Gas Nova
                    Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.0f, true);
                    if (!target || DoCast(target, SPELL_ENCAPSULATE_CHANNEL, false) != SPELL_CAST_OK)
                        events.ScheduleEvent(EVENT_ENCAPSULATE, 1000);
                    break;
                }
                case EVENT_FLIGHT:
                    if (phase == PHASE_GROUND)
                        StartFlight();
                    else
                        events.ScheduleEvent(EVENT_FLIGHT, 1000);
                    break;
                case EVENT_TAKEOFF:
                {
                    me->SetDisableGravity(true);
                    Position pos = me->GetPosition();
                    pos.m_positionZ += 10.0f;
                    me->GetMotionMaster()->MoveTakeoff(POINT_TAKEOFF, pos);
                    break;
                }
                case EVENT_VAPOR:
                    SummonVapor();
                    break;
                case EVENT_VAPOR_END:
                    DespawnSummons(NPC_VAPOR_TRAIL);
                    break;
                case EVENT_FLY_TO_LANE:
                    onLeftSide = me->GetExactDist2d(&LaneLeft) < me->GetExactDist2d(&LaneRight);
                    FlyToLane();
                    break;
                case EVENT_DEEP_BREATH:
                    ++breathCount;
                    fogCount = 0;
                    laneStart = me->GetPosition();
                    Talk(EMOTE_DEEP_BREATH);
                    DoCast(me, SPELL_FOG_BREATH, true);
                    me->GetMotionMaster()->MovePoint(POINT_LANE_END, laneEnd, false, BreathSpeed);
                    events.ScheduleEvent(EVENT_SUMMON_FOG, 100);
                    break;
                case EVENT_SUMMON_FOG:
                    SummonFog();
                    events.ScheduleEvent(EVENT_SUMMON_FOG, 100);
                    break;
                case EVENT_LAND:
                    if (Unit* target = SelectTarget(SELECT_TARGET_MAXTHREAT))
                        Land(target);
                    else
                        EnterEvadeMode();
                    return;
                default:
                    break;
            }

            if (phase == PHASE_GROUND)
                DoMeleeAttackIfReady();
        }

        void DespawnSummons(uint32 entry)
        {
            std::list<Creature*> templist;
            float x, y, z;
            me->GetPosition(x, y, z);

            Trinity::AllCreaturesOfEntryInRange check(me, entry, 100);
            Trinity::CreatureListSearcher<Trinity::AllCreaturesOfEntryInRange> searcher(me, templist, check);
            Cell::VisitGridObjects(me, searcher, me->GetGridActivationRange());

            for (std::list<Creature*>::const_iterator i = templist.begin(); i != templist.end(); ++i)
            {
                if (entry == NPC_VAPOR_TRAIL && phase == PHASE_FLIGHT)
                {
                    (*i)->GetPosition(x, y, z);
                    me->SummonCreature(NPC_DEAD, x, y, z, 0, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 5000);
                }
                (*i)->SetVisible(false);
                (*i)->DespawnOrUnsummon();
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<boss_felmystAI>(creature);
    }
};

class npc_felmyst_vapor : public CreatureScript
{
public:
    npc_felmyst_vapor() : CreatureScript("npc_felmyst_vapor") { }

    struct npc_felmyst_vaporAI : public ScriptedAI
    {
        npc_felmyst_vaporAI(Creature* creature) : ScriptedAI(creature)
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetSpeedRate(MOVE_RUN, 0.8f);
        }

        void Reset() override { }
        void JustEngagedWith(Unit* /*who*/) override
        {
            DoZoneInCombat();
            //DoCast(me, SPELL_VAPOR_FORCE, true); core bug
        }

        void UpdateAI(uint32 /*diff*/) override
        {
            if (!me->GetVictim())
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true))
                    AttackStart(target);
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_felmyst_vaporAI>(creature);
    }
};

class npc_felmyst_trail : public CreatureScript
{
public:
    npc_felmyst_trail() : CreatureScript("npc_felmyst_trail") { }

    struct npc_felmyst_trailAI : public ScriptedAI
    {
        npc_felmyst_trailAI(Creature* creature) : ScriptedAI(creature)
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            DoCast(me, SPELL_TRAIL_TRIGGER, true);
            me->SetTarget(me->GetGUID());
            me->SetFloatValue(UNIT_FIELD_BOUNDINGRADIUS, 0.01f); // core bug
        }

        void Reset() override { }
        void JustEngagedWith(Unit* /*who*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }

        void UpdateAI(uint32 /*diff*/) override { }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<npc_felmyst_trailAI>(creature);
    }
};

// 25703 - Brutallus Death Cloud
struct npc_brutallus_death_cloud : public ScriptedAI
{
    npc_brutallus_death_cloud(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setActive(true);
        DoCastSelf(SPELL_CLOUD_VISUAL, true);

        // the corpse of Madrigosa becomes Felmyst
        _scheduler.Schedule(60s, [this](TaskContext /*context*/)
        {
            if (Creature* madrigosa = _instance->GetCreature(DATA_MADRIGOSA))
                madrigosa->CastSpell(madrigosa, SPELL_TRANSFORM_TRIGGER, true);
        })
        .Schedule(81s, [this](TaskContext /*context*/)
        {
            if (Creature* madrigosa = _instance->GetCreature(DATA_MADRIGOSA))
                madrigosa->CastSpell(madrigosa, SPELL_TRANSFORM_VISUAL_FELMYST, true);
        })
        .Schedule(83s, [this](TaskContext /*context*/)
        {
            if (Creature* madrigosa = _instance->GetCreature(DATA_MADRIGOSA))
            {
                madrigosa->SummonCreature(NPC_FELMYST, madrigosa->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN);
                madrigosa->DespawnOrUnsummon();
            }
            else
                me->SummonCreature(NPC_FELMYST, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN);
            me->DespawnOrUnsummon();
        });
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    InstanceScript* _instance;
    TaskScheduler _scheduler;
};
}

void AddSC_boss_felmyst()
{
    using namespace SunwellPlateau;
    using namespace SunwellPlateau::Felwyst;
    new boss_felmyst();
    new npc_felmyst_vapor();
    new npc_felmyst_trail();
    RegisterSunwellPlateauCreatureAI(npc_brutallus_death_cloud);
}
