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
Name: Boss_Vazruden_the_Herald
%Complete: 90
Comment:
Category: Hellfire Citadel, Hellfire Ramparts
EndScriptData */

#include "ScriptMgr.h"
#include "hellfire_ramparts.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"
#include <set>

namespace HellfireRamparts::VazrudenTheHerald
{
enum Says
{
    SAY_INTRO                     = 0,

    SAY_WIPE                      = 0,
    SAY_AGGRO                     = 1,
    SAY_KILL                      = 2,
    SAY_DIE                       = 3,

    EMOTE                         = 0
};

enum Spells
{
    SPELL_FIREBALL                = 34653,
    SPELL_FIREBALL_H              = 36920,
    SPELL_CONE_OF_FIRE            = 30926,
    SPELL_SUMMON_LIQUID_FIRE      = 23971,
    SPELL_SUMMON_LIQUID_FIRE_H    = 30928,
    SPELL_BELLOWING_ROAR          = 39427,
    SPELL_REVENGE                 = 19130,
    SPELL_REVENGE_H               = 40392,
    SPELL_SHIELD_SLAM             = 15655,
    SPELL_VAZRUDENS_MARK          = 30689,
    SPELL_VAZRUDENS_MARK_TAUNT    = 30690,
    SPELL_KIDNEY_SHOT             = 30621,
    SPELL_FIRE_NOVA_VISUAL        = 19823
};

const float VazrudenMiddle[3] = { -1406.5f, 1746.5f, 81.2f };

const float VazrudenRing[2][3] =
{
    { -1430.0f, 1705.0f, 112.0f },
    { -1377.0f, 1760.0f, 112.0f }
};

enum NazanPhases
{
    PHASE_FLIGHT,
    PHASE_LANDING,
    PHASE_GROUND
};

enum Misc
{
    PATH_VAZRUDEN_HERALD          = 2026930
};

class boss_nazan : public CreatureScript
{
    public:
        boss_nazan() : CreatureScript("boss_nazan") { }

        struct boss_nazanAI : public BossAI
        {
            boss_nazanAI(Creature* creature) : BossAI(creature, DATA_NAZAN)
            {
                Initialize();
                phase = PHASE_FLIGHT;
                waypoint = 0;
                Land_Timer = 0;
                ConeOfFire_Timer = 0;
            }

            void Initialize()
            {
                Fireball_Timer = 4000;
                BellowingRoar_Timer = 35000;
                Turn_Timer = 0;
            }

            void Reset() override
            {
                Initialize();
                _Reset();
            }

            void JustEngagedWith(Unit* /*who*/) override { }

            void AttackStart(Unit* who) override
            {
                // Vazruden's Mark changes his victim also during the flight. He must stay in the air and only shoot at the new one.
                if (phase != PHASE_GROUND)
                {
                    if (who)
                        me->Attack(who, true);
                }
                else
                    BossAI::AttackStart(who);
            }

            void JustSummoned(Creature* summoned) override
            {
                if (summoned && summoned->GetEntry() == NPC_LIQUID_FIRE)
                {
                    summoned->SetLevel(me->getLevel());
                    summoned->SetFaction(me->GetFaction());
                    summoned->CastSpell(summoned, DUNGEON_MODE(SPELL_SUMMON_LIQUID_FIRE, SPELL_SUMMON_LIQUID_FIRE_H), true);
                    summoned->CastSpell(summoned, SPELL_FIRE_NOVA_VISUAL, true);
                }
            }

            void SpellHitTarget(WorldObject* target, SpellInfo const* entry) override
            {
                // In heroic mode the cast is replaced by its heroic version
                if (target && (entry->Id == SPELL_FIREBALL || entry->Id == SPELL_FIREBALL_H))
                    me->SummonCreature(NPC_LIQUID_FIRE, target->GetPositionX(), target->GetPositionY(), target->GetPositionZ(), target->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, 30000);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                // The roar has one timer for the whole fight, the landing does not change it
                if (IsHeroic())
                {
                    if (BellowingRoar_Timer > diff)
                        BellowingRoar_Timer -= diff;
                    else if (phase != PHASE_LANDING)
                        BellowingRoar_Timer = DoCast(me, SPELL_BELLOWING_ROAR) == SPELL_CAST_OK ? 45000 : 1000;
                }

                if (phase == PHASE_LANDING)
                {
                    if (Land_Timer <= diff)
                    {
                        phase = PHASE_GROUND;
                        ConeOfFire_Timer = 12000;
                        me->SetDisableGravity(false);
                        me->SetWalk(true);
                        me->GetMotionMaster()->Clear();
                        DoStartMovement(me->GetVictim());
                    }
                    else
                        Land_Timer -= diff;
                    return;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;

                if (Fireball_Timer <= diff)
                {
                    // The player with Vazruden's Mark taunts Nazan
                    if (Unit* victim = me->HasAura(SPELL_VAZRUDENS_MARK_TAUNT) ? me->GetVictim() : SelectTarget(SELECT_TARGET_RANDOM, 0))
                        DoCast(victim, SPELL_FIREBALL, true);
                    Fireball_Timer = urand(4000, 7000);
                }
                else
                    Fireball_Timer -= diff;

                if (phase == PHASE_FLIGHT)
                {
                    Creature* vazruden = instance->GetCreature(DATA_VAZRUDEN);
                    if (!vazruden || !vazruden->IsAlive() || vazruden->HealthBelowPct(40) || me->HealthBelowPct(20))
                    {
                        Land(vazruden);
                        return;
                    }

                    if (Turn_Timer <= diff)
                    {
                        me->GetMotionMaster()->MovePoint(0, VazrudenRing[waypoint][0], VazrudenRing[waypoint][1], VazrudenRing[waypoint][2]);
                        waypoint = (waypoint + 1) % 2;
                        Turn_Timer = 10000;
                    }
                    else
                        Turn_Timer -= diff;
                }
                else // land fight
                {
                    if (ConeOfFire_Timer <= diff)
                    {
                        // Bellowing Roar blocks the category of this spell for 8 seconds, so the first cone after the landing was lost in heroic mode
                        if (DoCastVictim(SPELL_CONE_OF_FIRE) == SPELL_CAST_OK)
                        {
                            ConeOfFire_Timer = 12000;
                            Fireball_Timer = 4000;
                        }
                        else
                            ConeOfFire_Timer = 1000;
                    }
                    else
                        ConeOfFire_Timer -= diff;

                    DoMeleeAttackIfReady();
                }
            }

            private:
                // He forgets his threat and starts with somebody who does not stand next to Vazruden, so the tank has to pick him up
                void Land(Creature* vazruden)
                {
                    phase = PHASE_LANDING;
                    Talk(EMOTE);

                    ResetThreatList();
                    Unit* victim = SelectTarget(SELECT_TARGET_RANDOM, 0, [vazruden](Unit* target)
                    {
                        return target->GetTypeId() == TYPEID_PLAYER && (!vazruden || !vazruden->IsWithinMeleeRange(target));
                    });
                    if (!victim)
                        victim = SelectTarget(SELECT_TARGET_RANDOM, 0);

                    Position ground = me->GetPosition();
                    if (victim)
                    {
                        AddThreat(victim, 1.0f);
                        AttackStart(victim);
                        ground = victim->GetPosition();
                    }
                    else
                        ground.m_positionZ = VazrudenMiddle[2];

                    Land_Timer = 6500;
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveLand(0, ground, me->GetExactDist(&ground) / (Land_Timer / 1000.0f));
                }

                uint32 Fireball_Timer;
                uint32 ConeOfFire_Timer;
                uint32 BellowingRoar_Timer;
                uint32 Land_Timer;
                uint32 Turn_Timer;
                uint8 waypoint;
                uint8 phase;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHellfireRampartsAI<boss_nazanAI>(creature);
        }
};

class boss_vazruden : public CreatureScript
{
    public:
        boss_vazruden() : CreatureScript("boss_vazruden") { }

        struct boss_vazrudenAI : public BossAI
        {
            boss_vazrudenAI(Creature* creature) : BossAI(creature, DATA_VAZRUDEN)
            {
                Initialize();
            }

            void Initialize()
            {
                Revenge_Timer = 4000;
                ShieldSlam_Timer = 12000;
                Mark_Timer = 15000;
                UnsummonCheck = 2000;
            }

            void Reset() override
            {
                Initialize();
                _Reset();
            }

            void JustEngagedWith(Unit* who) override
            {
                Talk(SAY_AGGRO);
                BossAI::JustEngagedWith(who);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                if (me->IsAlive() && !me->IsInEvadeMode())
                    Talk(SAY_WIPE);

                BossAI::EnterEvadeMode(why);
            }

            void KilledUnit(Unit* who) override
            {
                if (who && who->GetEntry() != NPC_VAZRUDEN)
                    Talk(SAY_KILL);
            }

            void JustDied(Unit* killer) override
            {
                if (killer && killer != me)
                    Talk(SAY_DIE);
                _JustDied();
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                {
                    if (UnsummonCheck < diff && me->IsAlive())
                        me->DisappearAndDie();
                    else
                        UnsummonCheck -= diff;
                    return;
                }

                if (Revenge_Timer <= diff)
                {
                    if (Unit* victim = me->GetVictim())
                        DoCast(victim, DUNGEON_MODE(SPELL_REVENGE, SPELL_REVENGE_H));
                    Revenge_Timer = 5000;
                }
                else
                    Revenge_Timer -= diff;

                // The intervals of the next two spells are estimates
                if (ShieldSlam_Timer <= diff)
                {
                    DoCastVictim(SPELL_SHIELD_SLAM);
                    ShieldSlam_Timer = urand(12000, 18000);
                }
                else
                    ShieldSlam_Timer -= diff;

                if (Mark_Timer <= diff)
                {
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                        DoCast(target, SPELL_VAZRUDENS_MARK);
                    Mark_Timer = urand(15000, 20000);
                }
                else
                    Mark_Timer -= diff;

                DoMeleeAttackIfReady();
            }

            private:
                uint32 Revenge_Timer;
                uint32 ShieldSlam_Timer;
                uint32 Mark_Timer;
                uint32 UnsummonCheck;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHellfireRampartsAI<boss_vazrudenAI>(creature);
        }
};

class boss_vazruden_the_herald : public CreatureScript
{
    public:
        boss_vazruden_the_herald() : CreatureScript("boss_vazruden_the_herald") { }

        struct boss_vazruden_the_heraldAI : public ScriptedAI
        {
            boss_vazruden_the_heraldAI(Creature* creature) : ScriptedAI(creature), instance(creature->GetInstanceScript())
            {
                Initialize();
                summoned = false;
                sentryDown = false;
                sentryRespawn = 0;
            }

            void Initialize()
            {
                phase = 0;
                waypoint = 0;
                check = 0;
            }

            void Reset() override
            {
                Initialize();
                UnsummonAdds();
            }

            void UnsummonAdds()
            {
                if (summoned)
                {
                    Creature* Nazan = ObjectAccessor::GetCreature(*me, NazanGUID);
                    if (!Nazan)
                        Nazan = me->FindNearestCreature(NPC_NAZAN, 5000);
                    if (Nazan)
                    {
                        Nazan->DisappearAndDie();
                        NazanGUID.Clear();
                    }

                    Creature* Vazruden = ObjectAccessor::GetCreature(*me, VazrudenGUID);
                    if (!Vazruden)
                        Vazruden = me->FindNearestCreature(NPC_VAZRUDEN, 5000);
                    if (Vazruden)
                    {
                        Vazruden->DisappearAndDie();
                        VazrudenGUID.Clear();
                    }
                    summoned = false;
                    instance->SetBossState(DATA_VAZRUDEN, NOT_STARTED);
                    instance->SetBossState(DATA_NAZAN, NOT_STARTED);
                    me->ClearUnitState(UNIT_STATE_ROOT);
                    me->SetVisible(true);
                }
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                if (!_EnterEvadeMode(why))
                    return;

                Reset();

                // He circles around the platform again and the guards come back
                Position pos;
                me->GetRespawnPosition(pos.m_positionX, pos.m_positionY, pos.m_positionZ);
                me->GetMotionMaster()->Clear();
                me->NearTeleportTo(pos);
                me->GetMotionMaster()->MovePath(PATH_VAZRUDEN_HERALD, true);
                sentryRespawn = 32000;
            }

            void SummonAdds()
            {
                if (!summoned)
                {
                    if (Creature* Vazruden = me->SummonCreature(NPC_VAZRUDEN, VazrudenMiddle[0], VazrudenMiddle[1], VazrudenMiddle[2], 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 6000000))
                        VazrudenGUID = Vazruden->GetGUID();
                    if (Creature* Nazan = me->SummonCreature(NPC_NAZAN, VazrudenMiddle[0], VazrudenMiddle[1], VazrudenMiddle[2], 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 6000000))
                        NazanGUID = Nazan->GetGUID();
                    summoned = true;
                    me->SetVisible(false);
                    me->AddUnitState(UNIT_STATE_ROOT);
                }
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                if (phase == 0)
                {
                    phase = 1;
                    check = 0;
                    Talk(SAY_INTRO);
                }
            }

            void JustSummoned(Creature* summon) override
            {
                if (!summon)
                    return;
                Unit* victim = me->GetVictim();
                if (summon->GetEntry() == NPC_NAZAN)
                {
                    summon->SetDisableGravity(true);
                    summon->SetSpeedRate(MOVE_FLIGHT, 2.5f);
                    if (victim)
                    {
                        summon->AI()->AttackStart(victim);
                        summon->AI()->DoZoneInCombat();
                    }
                }
                else
                    if (victim)
                        summon->AI()->AttackStart(victim);
            }

            void SentryDownBy(Creature* sentry, Unit* killer)
            {
                deadSentries.insert(sentry->GetSpawnId());

                if (sentryDown)
                {
                    AttackStartNoMove(killer);
                    sentryDown = false;
                }
                else
                    sentryDown = true;
            }

            void UpdateAI(uint32 diff) override
            {
                // The fight is won, he would keep his attacker in combat
                if (instance->GetBossState(DATA_NAZAN) == DONE)
                {
                    me->DespawnOrUnsummon();
                    return;
                }

                switch (phase)
                {
                case 0: // circle around the platform
                    if (sentryRespawn)
                    {
                        if (sentryRespawn <= diff)
                        {
                            sentryRespawn = 0;
                            sentryDown = false;
                            for (ObjectGuid::LowType spawnId : deadSentries)
                                me->GetMap()->Respawn(SPAWN_TYPE_CREATURE, spawnId);
                            deadSentries.clear();
                        }
                        else
                            sentryRespawn -= diff;
                    }
                    break;
                case 1: // go to the middle and begin the fight
                    if (check <= diff)
                    {
                        if (!me->IsWithinDist3d(VazrudenMiddle[0], VazrudenMiddle[1], VazrudenMiddle[2], 5))
                        {
                            me->GetMotionMaster()->Clear();
                            me->GetMotionMaster()->MovePoint(0, VazrudenMiddle[0], VazrudenMiddle[1], VazrudenMiddle[2]);
                            check = 1000;
                        }
                        else
                        {
                            SummonAdds();
                            phase = 2;
                            return;
                        }
                    }
                    else
                        check -= diff;
                    break;
                default: // adds do the job now, phase 3: the group is beaten and they are about to leave
                    if (check <= diff)
                    {
                        Creature* Nazan = ObjectAccessor::GetCreature(*me, NazanGUID);
                        Creature* Vazruden = ObjectAccessor::GetCreature(*me, VazrudenGUID);
                        check = 500;
                        if ((Nazan && Nazan->GetVictim()) || (Vazruden && Vazruden->GetVictim()))
                            phase = 2;
                        else if (phase == 3)
                            EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        else if ((Nazan && Nazan->IsAlive()) || (Vazruden && Vazruden->IsAlive()))
                        {
                            phase = 3;
                            check = 2000;
                        }
                    }
                    else
                        check -= diff;
                    break;
                }
            }

            private:
                InstanceScript* instance;
                uint32 phase;
                uint32 waypoint;
                uint32 check;
                uint32 sentryRespawn;
                bool sentryDown;
                std::set<ObjectGuid::LowType> deadSentries;
                ObjectGuid NazanGUID;
                ObjectGuid VazrudenGUID;
                bool summoned;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHellfireRampartsAI<boss_vazruden_the_heraldAI>(creature);
        }
};

class npc_hellfire_sentry : public CreatureScript
{
    public:
        npc_hellfire_sentry() : CreatureScript("npc_hellfire_sentry") { }

        struct npc_hellfire_sentryAI : public ScriptedAI
        {
            npc_hellfire_sentryAI(Creature* creature) : ScriptedAI(creature)
            {
                Initialize();
            }

            void Initialize()
            {
                KidneyShot_Timer = urand(3000, 7000);
            }

            void Reset() override
            {
                Initialize();
            }

            void JustEngagedWith(Unit* /*who*/) override { }

            void JustDied(Unit* killer) override
            {
                if (!killer)
                    return;

                if (Creature* herald = me->FindNearestCreature(NPC_VAZRUDEN_HERALD, 150))
                    ENSURE_AI(boss_vazruden_the_herald::boss_vazruden_the_heraldAI, herald->AI())->SentryDownBy(me, killer);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                if (KidneyShot_Timer <= diff)
                {
                    if (Unit* victim = me->GetVictim())
                        DoCast(victim, SPELL_KIDNEY_SHOT);
                    KidneyShot_Timer = 20000;
                }
                else
                    KidneyShot_Timer -= diff;

                DoMeleeAttackIfReady();
            }

            private:
                uint32 KidneyShot_Timer;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHellfireRampartsAI<npc_hellfire_sentryAI>(creature);
        }
};
}

void AddSC_boss_vazruden_the_herald()
{
    using namespace HellfireRamparts;
    using namespace HellfireRamparts::VazrudenTheHerald;
    new boss_vazruden_the_herald();
    new boss_vazruden();
    new boss_nazan();
    new npc_hellfire_sentry();
}
