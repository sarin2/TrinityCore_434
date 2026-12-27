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

/*
 * Comment: Visuals missing, de-germanize code, wow 3.3.5a-ize
 * Patch 3.3.2 (2010-01-02): Jedoga Shadowseeker now only ascends once during the encounter.
 */

#include "ScriptMgr.h"
#include "ahnkahet.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace Ankahet::JedogaShadowseeker
{
enum Yells
{
    TEXT_AGGRO          = 0,
    TEXT_SACRIFICE_1    = 1,
    TEXT_SACRIFICE_2    = 2,
    TEXT_SLAY           = 3,
    TEXT_DEATH          = 4,
    TEXT_PREACHING      = 5,

    // Twilight Volunteer
    SAY_CHOSEN          = 0
};

enum Spells
{
    SPELL_SPHERE_VISUAL                           = 56075, // purple, Jedoga
    SPELL_SPHERE_VISUAL_VOLUNTEER                 = 56102, // blue
    SPELL_SACRIFICE_VISUAL                        = 56133,
    SPELL_GIFT_OF_THE_HERALD                      = 56219,
    SPELL_CYCLONE_STRIKE                          = 56855, // Self
    SPELL_LIGHTNING_BOLT                          = 56891, // 40Y
    SPELL_THUNDERSHOCK                            = 56926  // 30Y
};

const Position JedogaPosition[2] =
{
    {372.330994f, -705.278015f, -0.624178f,  5.427970f},
    {372.330994f, -705.278015f, -16.179716f, 5.427970f}
};

enum Misc
{
    ACTION_VOLUNTEER_KILLED                     = 1,
    ACTION_VOLUNTEER_CHOSEN,
    ACTION_VOLUNTEER_ARRIVED,
    ACTION_VOLUNTEER_DIED,
    DATA_VOLUNTEER_WORK                         = 2,
    SUMMON_GROUP_VOLUNTEERS                     = 1,
    POINT_VOLUNTEER_RING                        = 1,
    POINT_VOLUNTEER_SACRIFICE                   = 2,
    POINT_ASCEND                                = 3,
    POINT_LAND                                  = 4
};

float const VolunteerRingRadius                 = 22.0f;
float const DescentVelocity                     = 5.0f;

class boss_jedoga_shadowseeker : public CreatureScript
{
public:
    boss_jedoga_shadowseeker() : CreatureScript("boss_jedoga_shadowseeker") { }

    struct boss_jedoga_shadowseekerAI : public ScriptedAI
    {
        boss_jedoga_shadowseekerAI(Creature* creature) : ScriptedAI(creature), volunteers(me)
        {
            Initialize();
            instance = creature->GetInstanceScript();
            bFirstTime = true;
            bPreDone = false;
        }

        void Initialize()
        {
            uiCycloneTimer = urand(12 * IN_MILLISECONDS, 15 * IN_MILLISECONDS);
            uiBoltTimer = 7 * IN_MILLISECONDS;
            uiThunderTimer = 12 * IN_MILLISECONDS;

            bOnGround = false;
            bLanding = false;
            bAscended = false;
            volunteerWork = true;
        }

        InstanceScript* instance;

        uint32 uiCycloneTimer;
        uint32 uiBoltTimer;
        uint32 uiThunderTimer;

        bool bPreDone;
        bool bOnGround;
        bool bLanding;
        bool bAscended;
        bool volunteerWork;
        bool bFirstTime;

        SummonList volunteers;
        ObjectGuid sacrificeCircleGUID;
        TaskScheduler scheduler;

        void Reset() override
        {
            Initialize();
            scheduler.CancelAll();
            volunteers.DespawnAll();
            RemoveSacrificeCircle();

            if (!bFirstTime)
                instance->SetBossState(DATA_JEDOGA_SHADOWSEEKER, FAIL);

            instance->SetGuidData(DATA_PL_JEDOGA_TARGET, ObjectGuid::Empty);
            instance->SetData(DATA_JEDOGA_RESET_INITIANDS, 0);
            MoveUp();

            bFirstTime = false;
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            // she does not walk home, Reset() lets her float back to her place above the platform
            if (!_EnterEvadeMode(why))
                return;

            Reset();
            me->SetSpawnHealth();
        }

        void JustEngagedWith(Unit* who) override
        {
            if (!instance || (who->GetTypeId() == TYPEID_UNIT && who->GetEntry() == NPC_JEDOGA_CONTROLLER))
                return;

            Talk(TEXT_AGGRO);
            DoZoneInCombat();
            instance->SetBossState(DATA_JEDOGA_SHADOWSEEKER, IN_PROGRESS);

            // the volunteers come from all sides and form a ring around the platform
            scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
            {
                me->SummonCreatureGroup(SUMMON_GROUP_VOLUNTEERS);
            });
        }

        void JustSummoned(Creature* summon) override
        {
            if (summon->GetEntry() == NPC_TWILIGHT_VOLUNTEER)
                volunteers.Summon(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            volunteers.Despawn(summon);
        }

        void AttackStart(Unit* who) override
        {
            if (!who || (who->GetTypeId() == TYPEID_UNIT && who->GetEntry() == NPC_JEDOGA_CONTROLLER))
                return;

            ScriptedAI::AttackStart(who);
        }

        void KilledUnit(Unit* Victim) override
        {
            if (!Victim || Victim->GetTypeId() != TYPEID_PLAYER)
                return;

            Talk(TEXT_SLAY);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(TEXT_DEATH);
            scheduler.CancelAll();
            volunteers.DespawnAll();
            RemoveSacrificeCircle();
            instance->SetBossState(DATA_JEDOGA_SHADOWSEEKER, DONE);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_VOLUNTEER_KILLED:
                    volunteerWork = false;
                    break;
                case ACTION_VOLUNTEER_ARRIVED:
                    Talk(TEXT_SACRIFICE_2);
                    DoCast(me, SPELL_GIFT_OF_THE_HERALD, false);
                    MoveDown();
                    break;
                case ACTION_VOLUNTEER_DIED:
                    MoveDown();
                    break;
                default:
                    break;
            }
        }

        uint32 GetData(uint32 type) const override
        {
            if (type == DATA_VOLUNTEER_WORK)
                return volunteerWork ? 1 : 0;

            return 0;
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!instance || !who || (who->GetTypeId() == TYPEID_UNIT && who->GetEntry() == NPC_JEDOGA_CONTROLLER))
                return;

            if (!bPreDone && who->GetTypeId() == TYPEID_PLAYER && me->GetDistance(who) < 100.0f)
            {
                Talk(TEXT_PREACHING);
                bPreDone = true;
            }

            if (instance->GetBossState(DATA_JEDOGA_SHADOWSEEKER) != IN_PROGRESS || !bOnGround)
                return;

            if (!me->GetVictim() && me->CanCreatureAttack(who))
            {
                float attackRadius = me->GetAttackDistance(who);
                if (me->IsWithinDistInMap(who, attackRadius) && me->IsWithinLOSInMap(who))
                {
                    if (!me->GetVictim())
                    {
                        who->RemoveAurasByType(SPELL_AURA_MOD_STEALTH);
                        AttackStart(who);
                    }
                    else
                    {
                        who->SetInCombatWith(me);
                        AddThreat(who, 0.0f);
                    }
                }
            }
        }

        void MoveDown()
        {
            if (bLanding || bOnGround)
                return;

            bLanding = true;
            instance->SetData(DATA_JEDOGA_TRIGGER_SWITCH, 0);
            RemoveSacrificeCircle();

            if (me->IsInCombat())
                Descend();
            else
                scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/) { Descend(); });
        }

        void Descend()
        {
            me->RemoveAurasDueToSpell(SPELL_SPHERE_VISUAL);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveLand(POINT_LAND, JedogaPosition[1], DescentVelocity);
        }

        void RemoveSacrificeCircle()
        {
            if (Creature* circle = ObjectAccessor::GetCreature(*me, sacrificeCircleGUID))
                circle->DespawnOrUnsummon();
            sacrificeCircleGUID.Clear();
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != EFFECT_MOTION_TYPE || id != POINT_LAND || !bLanding)
                return;

            bLanding = false;
            bOnGround = true;
            me->SetDisableGravity(false);
            me->SetAnimTier(AnimTier::Ground);
            SetProtected(false);

            if (!me->IsInCombat())
            {
                Unit* target = ObjectAccessor::GetUnit(*me, instance->GetGuidData(DATA_PL_JEDOGA_TARGET));
                if (target && target->IsAlive())
                    AttackStart(target);
                else
                    DoZoneInCombat();
            }

            if (!me->IsInCombat())
                EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
        }

        void MoveUp()
        {
            SetProtected(true);

            me->AttackStop();
            me->RemoveAllAuras();
            me->LoadCreaturesAddon();
            me->SetDisableGravity(true);
            me->GetMotionMaster()->Clear();
            if (me->GetExactDist(&JedogaPosition[0]) > 1.0f)
                me->GetMotionMaster()->MoveTakeoff(POINT_ASCEND, JedogaPosition[0], me->GetSpeed(MOVE_RUN));

            instance->SetData(DATA_JEDOGA_TRIGGER_SWITCH, 1);
            bOnGround = false;
            bLanding = false;
        }

        void SetProtected(bool apply)
        {
            me->ApplySpellImmune(0, IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_NORMAL, apply);
            me->ApplySpellImmune(0, IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_MAGIC, apply);
            if (apply)
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
            else
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        }

        // only once during the encounter since patch 3.3.2
        void Ascend()
        {
            bAscended = true;
            me->InterruptNonMeleeSpells(false);
            MoveUp();

            // the sphere and the beams come back with the sacrifice
            me->RemoveAurasDueToSpell(SPELL_SPHERE_VISUAL);
            instance->SetData(DATA_JEDOGA_TRIGGER_SWITCH, 0);

            scheduler.Schedule(Seconds(6), [this](TaskContext /*context*/)
            {
                Creature* volunteer = volunteers.empty() ? nullptr : ObjectAccessor::GetCreature(*me, Trinity::Containers::SelectRandomContainerElement(volunteers));
                if (!volunteer)
                {
                    MoveDown();
                    return;
                }

                Talk(TEXT_SACRIFICE_1);
                DoCastSelf(SPELL_SPHERE_VISUAL, true);
                instance->SetData(DATA_JEDOGA_TRIGGER_SWITCH, 1);
                if (Creature* circle = me->SummonCreature(WORLD_TRIGGER, JedogaPosition[1], TEMPSUMMON_TIMED_DESPAWN, 30 * IN_MILLISECONDS))
                {
                    sacrificeCircleGUID = circle->GetGUID();
                    circle->CastSpell(circle, SPELL_SACRIFICE_VISUAL, true);
                }
                volunteer->AI()->DoAction(ACTION_VOLUNTEER_CHOSEN);
            });
        }

        void UpdateAI(uint32 diff) override
        {
            if (instance->GetBossState(DATA_JEDOGA_SHADOWSEEKER) != IN_PROGRESS && instance->GetData(DATA_ALL_INITIAND_DEAD))
                MoveDown();

            scheduler.Update(diff);

            if (bOnGround)
            {
                if (!UpdateVictim())
                    return;

                if (!bAscended && HealthBelowPct(50))
                {
                    Ascend();
                    return;
                }

                if (uiCycloneTimer <= diff)
                {
                    DoCast(me, SPELL_CYCLONE_STRIKE, false);
                    uiCycloneTimer = urand(12*IN_MILLISECONDS, 30*IN_MILLISECONDS);
                } else uiCycloneTimer -= diff;

                if (uiBoltTimer <= diff)
                {
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true))
                        me->CastSpell(target, SPELL_LIGHTNING_BOLT, false);

                    uiBoltTimer = urand(15*IN_MILLISECONDS, 30*IN_MILLISECONDS);
                } else uiBoltTimer -= diff;

                if (uiThunderTimer <= diff)
                {
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true))
                        me->CastSpell(target, SPELL_THUNDERSHOCK, false);

                    uiThunderTimer = urand(15*IN_MILLISECONDS, 30*IN_MILLISECONDS);
                } else uiThunderTimer -= diff;

                DoMeleeAttackIfReady();
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetAhnKahetAI<boss_jedoga_shadowseekerAI>(creature);
    }
};

// 30114 - Twilight Initiate
struct npc_jedoga_initiand : public ScriptedAI
{
    npc_jedoga_initiand(Creature* creature) : ScriptedAI(creature) { }

    void JustDied(Unit* killer) override
    {
        if (!killer)
            return;

        // pets and totems count for their owner
        if (Player* player = killer->GetCharmerOrOwnerPlayerOrPlayerItself())
            if (InstanceScript* instance = me->GetInstanceScript())
                instance->SetGuidData(DATA_PL_JEDOGA_TARGET, player->GetGUID());
    }
};

// 30385 - Twilight Volunteer
struct npc_jedoga_twilight_volunteer : public ScriptedAI
{
    npc_jedoga_twilight_volunteer(Creature* creature) : ScriptedAI(creature), _chosen(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _jedogaGUID = summoner->GetGUID();
        SetProtected(true);
        me->SetReactState(REACT_PASSIVE);

        // the floor is even and the navmesh has gaps, so all of them move in a straight line
        float const angle = JedogaPosition[1].GetAngle(me);
        me->GetMotionMaster()->MovePoint(POINT_VOLUNTEER_RING, JedogaPosition[1].GetPositionX() + VolunteerRingRadius * std::cos(angle),
            JedogaPosition[1].GetPositionY() + VolunteerRingRadius * std::sin(angle), JedogaPosition[1].GetPositionZ(), false);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_VOLUNTEER_CHOSEN)
            return;

        _chosen = true;
        Talk(SAY_CHOSEN);
        me->RemoveAurasDueToSpell(SPELL_SPHERE_VISUAL_VOLUNTEER);
        SetProtected(false);
        me->SetWalk(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_VOLUNTEER_SACRIFICE, JedogaPosition[1], false);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_VOLUNTEER_RING)
        {
            me->SetFacingTo(me->GetAngle(&JedogaPosition[1]));
            DoCastSelf(SPELL_SPHERE_VISUAL_VOLUNTEER);
        }
        else if (id == POINT_VOLUNTEER_SACRIFICE)
        {
            _chosen = false;
            NotifyJedoga(ACTION_VOLUNTEER_ARRIVED);
            me->KillSelf();
        }
    }

    void JustDied(Unit* killer) override
    {
        if (!_chosen)
            return;

        // pets and totems count for their owner
        if (killer && killer->GetCharmerOrOwnerPlayerOrPlayerItself())
            NotifyJedoga(ACTION_VOLUNTEER_KILLED);
        NotifyJedoga(ACTION_VOLUNTEER_DIED);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }

private:
    void SetProtected(bool apply)
    {
        if (apply)
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        else
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
    }

    void NotifyJedoga(int32 action)
    {
        if (Creature* jedoga = ObjectAccessor::GetCreature(*me, _jedogaGUID))
            jedoga->AI()->DoAction(action);
    }

    ObjectGuid _jedogaGUID;
    bool _chosen;
};

// ------------------------------------------------------------------------------------------------------------
// Jedogas Aufseher - Entry: 30181
// ------------------------------------------------------------------------------------------------------------
enum AufseherSpell
{
  SPELL_BEAM_VISUAL_JEDOGAS_AUFSEHER_1            = 60342,
  SPELL_BEAM_VISUAL_JEDOGAS_AUFSEHER_2            = 56312
};

class npc_jedogas_aufseher_trigger : public CreatureScript
{
public:
    npc_jedogas_aufseher_trigger() : CreatureScript("npc_jedogas_aufseher_trigger") { }

    struct npc_jedogas_aufseher_triggerAI : public ScriptedAI
    {
        npc_jedogas_aufseher_triggerAI(Creature* creature) : ScriptedAI(creature)
        {
            instance    = creature->GetInstanceScript();
            bRemoved    = false;
            bRemoved2   = false;
            bCast     = false;
            bCast2    = false;

            SetCombatMovement(false);
        }

        InstanceScript* instance;

        bool bRemoved;
        bool bRemoved2;
        bool bCast;
        bool bCast2;

        void Reset() override { }
        void JustEngagedWith(Unit* /*who*/) override { }
        void AttackStart(Unit* /*victim*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }


        void UpdateAI(uint32 /*diff*/) override
        {
            if (!bRemoved && me->GetPositionX() > 440.0f)
            {
                if (instance->GetBossState(DATA_PRINCE_TALDARAM) == DONE)
                {
                    me->InterruptNonMeleeSpells(true);
                    bRemoved = true;
                    return;
                }
                if (!bCast)
                {
                    DoCast(me, SPELL_BEAM_VISUAL_JEDOGAS_AUFSEHER_1, false);
                    bCast = true;
                }
            }
            if (!bRemoved2 && me->GetPositionX() < 440.0f)
            {
                if (!bCast2 && instance->GetData(DATA_JEDOGA_TRIGGER_SWITCH))
                {
                    DoCast(me, SPELL_BEAM_VISUAL_JEDOGAS_AUFSEHER_2, false);
                    bCast2 = true;
                }
                if (bCast2 && !instance->GetData(DATA_JEDOGA_TRIGGER_SWITCH))
                {
                    me->InterruptNonMeleeSpells(true);
                    bCast2 = false;
                }
                if (!bRemoved2 && instance->GetBossState(DATA_JEDOGA_SHADOWSEEKER) == DONE)
                {
                    me->InterruptNonMeleeSpells(true);
                    bRemoved2 = true;
                }
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetAhnKahetAI<npc_jedogas_aufseher_triggerAI>(creature);
    }
};

class achievement_volunteer_work : public AchievementCriteriaScript
{
    public:
        achievement_volunteer_work() : AchievementCriteriaScript("achievement_volunteer_work")
        {
        }

        bool OnCheck(Player* /*player*/, Unit* target) override
        {
            if (!target)
                return false;

            if (Creature* Jedoga = target->ToCreature())
                if (Jedoga->AI()->GetData(DATA_VOLUNTEER_WORK))
                    return true;

            return false;
        }
};
}

void AddSC_boss_jedoga_shadowseeker()
{
    using namespace Ankahet;
    using namespace Ankahet::JedogaShadowseeker;
    new boss_jedoga_shadowseeker();
    RegisterCreatureAIWithFactory(npc_jedoga_initiand, GetAhnKahetAI);
    RegisterCreatureAIWithFactory(npc_jedoga_twilight_volunteer, GetAhnKahetAI);
    new npc_jedogas_aufseher_trigger();
    new achievement_volunteer_work();
}
