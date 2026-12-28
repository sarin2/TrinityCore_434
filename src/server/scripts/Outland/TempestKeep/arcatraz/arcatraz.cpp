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
SDName: Arcatraz
SD%Complete: 60
SDComment: Warden Mellichar, event controller for Skyriss event. Millhouse Manastorm. @todo make better combatAI for Millhouse.
SDCategory: Tempest Keep, The Arcatraz
EndScriptData */

/* ContentData
npc_millhouse_manastorm
npc_warden_mellichar
npc_zerekethvoidzone
EndContentData */

#include "ScriptMgr.h"
#include "arcatraz.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Arcatraz
{
/*#####
# npc_millhouse_manastorm
#####*/

enum MillhouseSays
{
    SAY_INTRO_1                = 0,
    SAY_INTRO_2                = 1,
    SAY_WATER                  = 2,
    SAY_BUFFS                  = 3,
    SAY_DRINK                  = 4,
    SAY_READY                  = 5,
    SAY_KILL                   = 6,
    SAY_PYRO                   = 7,
    SAY_ICEBLOCK               = 8,
    SAY_LOWHP                  = 9,
    SAY_DEATH                  = 10,
    SAY_COMPLETE               = 11,
};

enum MillhouseSpells
{
    SPELL_CONJURE_WATER        = 36879,
    SPELL_ARCANE_INTELLECT     = 36880,
    SPELL_ICE_ARMOR            = 36881,
    SPELL_ARCANE_MISSILES      = 33833,
    SPELL_CONE_OF_COLD         = 12611,
    SPELL_FIRE_BLAST           = 13341,
    SPELL_FIREBALL             = 14034,
    SPELL_FROSTBOLT            = 15497,
    SPELL_PYROBLAST            = 33975,
};

class npc_millhouse_manastorm : public CreatureScript
{
    public:
        npc_millhouse_manastorm() : CreatureScript("npc_millhouse_manastorm") { }

        struct npc_millhouse_manastormAI : public ScriptedAI
        {
            npc_millhouse_manastormAI(Creature* creature) : ScriptedAI(creature), Init(false)
            {
                Initialize();
                instance = creature->GetInstanceScript();
            }

            void Initialize()
            {
                EventProgress_Timer = 2000;
                LowHp = false;
                Phase = 1;

                Pyroblast_Timer = 1000;
                Fireball_Timer = 2500;
                Help_Timer = 1000;
            }

            InstanceScript* instance;

            uint32 EventProgress_Timer;
            uint32 Phase;
            bool Init;
            bool LowHp;

            uint32 Pyroblast_Timer;
            uint32 Fireball_Timer;
            uint32 Help_Timer;

            void Reset() override
            {
                Initialize();

                if (instance->GetData(DATA_WARDEN_2) == DONE)
                {
                    Init = true;
                    me->SetImmuneToNPC(false);
                }

                if (instance->GetBossState(DATA_HARBINGER_SKYRISS) == DONE)
                    Talk(SAY_COMPLETE);
            }

            void AttackStart(Unit* who) override
            {
                if (me->Attack(who, true))
                {
                    AddThreat(who, 0.0f);
                    me->SetInCombatWith(who);
                    who->SetInCombatWith(me);
                    me->GetMotionMaster()->MoveChase(who, 25.0f);
                }
            }

            void KilledUnit(Unit* who) override
            {
                if (who->GetTypeId() == TYPEID_PLAYER)
                    Talk(SAY_KILL);
            }

            void JustDied(Unit* /*killer*/) override
            {
                Talk(SAY_DEATH);

                /*for questId 10886 (heroic mode only)
                if (instance->GetBossState(DATA_HARBINGER_SKYRISS) != DONE)
                ->FailQuest();*/
            }

            // As soon as he is ready he fights against every prisoner who is free
            void HelpPlayers()
            {
                for (uint32 entry : { NPC_AKKIRIS_LIGHTNING_WAKER, NPC_SULFURON_MAGMA_THROWER, NPC_TWILIGHT_DRAKONAAR, NPC_BLACKWING_DRAKONAAR, NPC_HARBINGER_SKYRISS })
                    if (Creature* prisoner = me->FindNearestCreature(entry, 80.0f))
                        if (prisoner->IsEngaged())
                            return AttackStart(prisoner);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!me->IsAlive())
                    return;

                if (!Init)
                {
                    if (EventProgress_Timer <= diff)
                    {
                        if (Phase < 8)
                        {
                            switch (Phase)
                            {
                            case 1:
                                Talk(SAY_INTRO_1);
                                EventProgress_Timer = 18000;
                                break;
                            case 2:
                                Talk(SAY_INTRO_2);
                                EventProgress_Timer = 18000;
                                break;
                            case 3:
                                Talk(SAY_WATER);
                                DoCast(me, SPELL_CONJURE_WATER);
                                EventProgress_Timer = 7000;
                                break;
                            case 4:
                                Talk(SAY_BUFFS);
                                DoCast(me, SPELL_ICE_ARMOR);
                                EventProgress_Timer = 7000;
                                break;
                            case 5:
                                Talk(SAY_DRINK);
                                DoCast(me, SPELL_ARCANE_INTELLECT);
                                EventProgress_Timer = 7000;
                                break;
                            case 6:
                                Talk(SAY_READY);
                                EventProgress_Timer = 6000;
                                break;
                            case 7:
                                instance->SetData(DATA_WARDEN_2, DONE);
                                Init = true;
                                me->SetImmuneToNPC(false);
                                break;
                            }
                            ++Phase;
                        }
                    }
                    else
                        EventProgress_Timer -= diff;
                }
                else if (!me->IsEngaged())
                {
                    if (Help_Timer <= diff)
                    {
                        Help_Timer = 1000;
                        HelpPlayers();
                    }
                    else
                        Help_Timer -= diff;
                }

                if (!UpdateVictim())
                    return;
                if (!LowHp && HealthBelowPct(20))
                {
                    Talk(SAY_LOWHP);
                    LowHp = true;
                }

                if (Pyroblast_Timer <= diff)
                {
                    if (me->IsNonMeleeSpellCast(false))
                        return;

                    Talk(SAY_PYRO);

                    DoCastVictim(SPELL_PYROBLAST);
                    Pyroblast_Timer = 40000;
                }
                else
                    Pyroblast_Timer -=diff;

                if (Fireball_Timer <= diff)
                {
                    DoCastVictim(SPELL_FIREBALL);
                    Fireball_Timer = 4000;
                }
                else
                    Fireball_Timer -=diff;

                DoMeleeAttackIfReady();
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetArcatrazAI<npc_millhouse_manastormAI>(creature);
        }
};
/*#####
# npc_warden_mellichar
#####*/

enum WardenSays
{
    YELL_INTRO1         = 0,
    YELL_INTRO2         = 1,
    YELL_RELEASE1       = 2,
    YELL_RELEASE2A      = 3,
    YELL_RELEASE2B      = 4,
    YELL_RELEASE3       = 5,
    YELL_RELEASE4       = 6,
    YELL_WELCOME        = 7,
};

enum WardenSpells
{
    //TARGET_SCRIPT
    SPELL_TARGET_ALPHA  = 36856,
    SPELL_TARGET_BETA   = 36854,
    SPELL_TARGET_DELTA  = 36857,
    SPELL_TARGET_GAMMA  = 36858,
    SPELL_TARGET_OMEGA  = 36852,
    SPELL_BUBBLE_VISUAL = 36849,
};

enum WardenEvents
{
    EVENT_INTRO_2       = 1,
    EVENT_OPEN_ALPHA,
    EVENT_PRISONER_1,
    EVENT_FIRST_DEAD,
    EVENT_OPEN_BETA,
    EVENT_PRISONER_2,
    EVENT_OPEN_DELTA,
    EVENT_PRISONER_3,
    EVENT_THIRD_DEAD,
    EVENT_PRISONER_4,
    EVENT_FOURTH_DEAD,
    EVENT_PRISONER_5,
    EVENT_WELCOME
};

Position const PrisonerPositions[] =
{
    { 478.326f, -148.505f, 42.56f, 3.19f }, // Alpha
    { 413.292f, -148.378f, 42.56f, 6.27f }, // Beta
    { 420.179f, -174.396f, 42.58f, 0.02f }, // Delta
    { 471.795f, -174.58f,  42.58f, 3.06f }, // Gamma
    { 445.763f, -191.639f, 44.64f, 1.60f }  // Omega
};

class npc_warden_mellichar : public CreatureScript
{
    public:
        npc_warden_mellichar() : CreatureScript("npc_warden_mellichar") { }

        struct npc_warden_mellicharAI : public ScriptedAI
        {
            npc_warden_mellicharAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = creature->GetInstanceScript();
            }

            void Reset() override
            {
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                // His body stays until the end of the scene, the instance needs it after a wipe
                me->SetCorpseDelay(HOUR);
            }

            void JustAppeared() override
            {
                if (instance->GetBossState(DATA_HARBINGER_SKYRISS) == DONE)
                {
                    me->DespawnOrUnsummon();
                    return;
                }

                DoCast(me, SPELL_TARGET_OMEGA);
            }

            void AttackStart(Unit* /*who*/) override { }

            void MoveInLineOfSight(Unit* who) override
            {
                if (who->GetTypeId() != TYPEID_PLAYER || !me->CanCreatureAttack(who))
                    return;

                if (!me->CanFly() && me->GetDistanceZ(who) > CREATURE_Z_ATTACK_RANGE)
                    return;

                float attackRadius = me->GetAttackDistance(who) / 10;
                if (me->IsWithinDistInMap(who, attackRadius) && me->IsWithinLOSInMap(who))
                    JustEngagedWith(who);
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                if (instance->GetBossState(DATA_HARBINGER_SKYRISS) != NOT_STARTED)
                    return;

                instance->SetBossState(DATA_HARBINGER_SKYRISS, IN_PROGRESS);
                instance->HandleGameObject(instance->GetGuidData(DATA_WARDENS_SHIELD), false);

                Talk(YELL_INTRO1);
                DoCast(me, SPELL_BUBBLE_VISUAL);
                events.ScheduleEvent(EVENT_INTRO_2, 22s);
                events.ScheduleEvent(EVENT_OPEN_ALPHA, 32s);
                events.ScheduleEvent(EVENT_PRISONER_1, 39s);
            }

            void JustDied(Unit* /*killer*/) override
            {
                events.Reset();
                // He only comes back when the scene fails, but then also in an instance that was saved after his death
                me->GetMap()->RemoveRespawnTime(SPAWN_TYPE_CREATURE, me->GetSpawnId(), nullptr, true);
            }

            void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
            {
                switch (summon->GetEntry())
                {
                    case NPC_BLAZING_TRICKSTER:
                    case NPC_PHASE_HUNTER:
                        events.ScheduleEvent(EVENT_FIRST_DEAD, 1s);
                        events.ScheduleEvent(EVENT_OPEN_BETA, 7s);
                        events.ScheduleEvent(EVENT_PRISONER_2, 15s);
                        events.ScheduleEvent(EVENT_OPEN_DELTA, 26s);
                        events.ScheduleEvent(EVENT_PRISONER_3, 43s);
                        break;
                    case NPC_AKKIRIS_LIGHTNING_WAKER:
                    case NPC_SULFURON_MAGMA_THROWER:
                        events.ScheduleEvent(EVENT_THIRD_DEAD, 1s);
                        events.ScheduleEvent(EVENT_PRISONER_4, 15s);
                        break;
                    case NPC_TWILIGHT_DRAKONAAR:
                    case NPC_BLACKWING_DRAKONAAR:
                        events.ScheduleEvent(EVENT_FOURTH_DEAD, 1s);
                        events.ScheduleEvent(EVENT_PRISONER_5, 9s);
                        break;
                    default:
                        break;
                }
            }

            void OpenCell(uint32 cell, uint32 beamSpell)
            {
                me->InterruptNonMeleeSpells(true);
                me->RemoveAurasByType(SPELL_AURA_DUMMY);
                if (beamSpell)
                    DoCast(me, beamSpell);
                instance->SetData(cell, IN_PROGRESS);
            }

            void SummonPrisoner(uint32 cell, uint32 entry)
            {
                Creature* prisoner = me->SummonCreature(entry, PrisonerPositions[cell - DATA_WARDEN_1], TEMPSUMMON_DEAD_DESPAWN);
                if (!prisoner || entry == NPC_HARBINGER_SKYRISS)
                    return;

                DoCast(me, SPELL_TARGET_OMEGA);
                if (entry != NPC_MILLHOUSE)
                    DoZoneInCombat(prisoner);
            }

            void UpdateAI(uint32 diff) override
            {
                events.Update(diff);

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_INTRO_2:
                            Talk(YELL_INTRO2);
                            break;
                        case EVENT_OPEN_ALPHA:
                            OpenCell(DATA_WARDEN_1, SPELL_TARGET_ALPHA);
                            break;
                        case EVENT_PRISONER_1:
                            SummonPrisoner(DATA_WARDEN_1, RAND(NPC_BLAZING_TRICKSTER, NPC_PHASE_HUNTER));
                            break;
                        case EVENT_FIRST_DEAD:
                            Talk(YELL_RELEASE1);
                            break;
                        case EVENT_OPEN_BETA:
                            Talk(YELL_RELEASE2A);
                            OpenCell(DATA_WARDEN_2, SPELL_TARGET_BETA);
                            break;
                        case EVENT_PRISONER_2:
                            SummonPrisoner(DATA_WARDEN_2, NPC_MILLHOUSE);
                            break;
                        case EVENT_OPEN_DELTA:
                            Talk(YELL_RELEASE2B);
                            OpenCell(DATA_WARDEN_3, SPELL_TARGET_DELTA);
                            break;
                        case EVENT_PRISONER_3:
                            SummonPrisoner(DATA_WARDEN_3, RAND(NPC_AKKIRIS_LIGHTNING_WAKER, NPC_SULFURON_MAGMA_THROWER));
                            break;
                        case EVENT_THIRD_DEAD:
                            Talk(YELL_RELEASE3);
                            OpenCell(DATA_WARDEN_4, SPELL_TARGET_GAMMA);
                            break;
                        case EVENT_PRISONER_4:
                            SummonPrisoner(DATA_WARDEN_4, RAND(NPC_TWILIGHT_DRAKONAAR, NPC_BLACKWING_DRAKONAAR));
                            break;
                        case EVENT_FOURTH_DEAD:
                            Talk(YELL_RELEASE4);
                            OpenCell(DATA_WARDEN_5, 0);
                            break;
                        case EVENT_PRISONER_5:
                            SummonPrisoner(DATA_WARDEN_5, NPC_HARBINGER_SKYRISS);
                            events.ScheduleEvent(EVENT_WELCOME, 28s);
                            break;
                        case EVENT_WELCOME:
                            Talk(YELL_WELCOME);
                            break;
                        default:
                            break;
                    }
                }
            }

        private:
            InstanceScript* instance;
            EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetArcatrazAI<npc_warden_mellicharAI>(creature);
        }
};

/*#####
# npc_zerekethvoidzone (this script probably not needed in future -> `creature_template_addon`.`auras`='36120 0')
#####*/

enum ZerekethSpell
{
    SPELL_VOID_ZONE_DAMAGE = 36120,
};

class npc_zerekethvoidzone : public CreatureScript
{
    public:

        npc_zerekethvoidzone() : CreatureScript("npc_zerekethvoidzone")
        {
        }
        struct npc_zerekethvoidzoneAI : public ScriptedAI
        {
            npc_zerekethvoidzoneAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override
            {
                me->SetUInt32Value(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
                me->SetFaction(FACTION_MONSTER_2);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);

                DoCast(me, SPELL_VOID_ZONE_DAMAGE);
            }

            void JustEngagedWith(Unit* /*who*/) override { }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetArcatrazAI<npc_zerekethvoidzoneAI>(creature);
        }
};

// 36891, 38849 - Overpower
class spell_arcatraz_overpower : public AuraScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_2].TriggerSpell });
    }

    // "Attacks nearby enemies at random and knocks them back", by default the caster would attack himself
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Creature* caster = GetTarget()->ToCreature();
        if (!caster || !caster->IsAIEnabled())
            return;

        if (Unit* target = caster->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 8.0f))
            caster->CastSpell(target, aurEff->GetSpellInfo()->Effects[EFFECT_2].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_arcatraz_overpower::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};
}

void AddSC_arcatraz()
{
    using namespace Arcatraz;
    new npc_millhouse_manastorm();
    new npc_warden_mellichar();
    new npc_zerekethvoidzone();
    RegisterSpellScript(spell_arcatraz_overpower);
}
