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
SDName: Boss_Brutallus
SD%Complete: 80
SDComment: Find a way to start the intro, best code for the intro
EndScriptData */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Log.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "sunwell_plateau.h"

namespace SunwellPlateau::Brutallus
{
enum Quotes
{
    YELL_INTRO                          = 0,
    YELL_INTRO_BREAK_ICE                = 1,
    YELL_INTRO_CHARGE                   = 2,
    YELL_INTRO_KILL_MADRIGOSA           = 3,
    YELL_INTRO_TAUNT                    = 4,

    YELL_AGGRO                          = 5,
    YELL_KILL                           = 6,
    YELL_LOVE                           = 7,
    YELL_BERSERK                        = 8,
    YELL_DEATH                          = 9,

    YELL_MADR_ICE_BARRIER               = 0,
    YELL_MADR_INTRO                     = 1,
    YELL_MADR_ICE_BLOCK                 = 2,
    YELL_MADR_TRAP                      = 3,
    YELL_MADR_DEATH                     = 4
};

enum Spells
{
    SPELL_METEOR_SLASH                  = 45150,
    SPELL_BURN                          = 46394,
    SPELL_STOMP                         = 45185,
    SPELL_BERSERK                       = 26662,
    SPELL_DUAL_WIELD                    = 42459,

    SPELL_INTRO_FROST_BLAST             = 45203,
    SPELL_INTRO_FROSTBOLT               = 44843,
    SPELL_INTRO_ENCAPSULATE             = 44883
};

enum Misc
{
    ACTION_START_INTRO                  = 1
};

class boss_brutallus : public CreatureScript
{
public:
    boss_brutallus() : CreatureScript("boss_brutallus") { }

    struct boss_brutallusAI : public ScriptedAI
    {
        boss_brutallusAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
            Intro = true;
        }

        void Initialize()
        {
            SlashTimer = 11000;
            StompTimer = 30000;
            BurnTimer = 20000;
            BerserkTimer = 360000;

            IntroPhase = 0;
            IntroPhaseTimer = 0;
            IntroFrostBoltTimer = 0;
            IntroFrostBolts = false;

            IsIntro = false;
            Enraged = false;
        }

        InstanceScript* instance;

        uint32 SlashTimer;
        uint32 BurnTimer;
        uint32 StompTimer;
        uint32 BerserkTimer;

        uint32 IntroPhase;
        uint32 IntroPhaseTimer;
        uint32 IntroFrostBoltTimer;

        bool IntroFrostBolts;
        bool Intro;
        bool IsIntro;
        bool Enraged;

        void Reset() override
        {
            Initialize();

            DoCast(me, SPELL_DUAL_WIELD, true);

            instance->SetBossState(DATA_BRUTALLUS, NOT_STARTED);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            // Madrigosa's spells engage him during the intro, he evades at the end of it
            if (IsIntro)
                return;

            Talk(YELL_AGGRO);
            DoCastSelf(SPELL_DUAL_WIELD, true); // lost when he evades after the intro

            instance->SetBossState(DATA_BRUTALLUS, IN_PROGRESS);
        }

        void DamageTaken(Unit* /*attacker*/, uint32& damage) override
        {
            if (IsIntro && damage >= me->GetHealth())
                damage = me->GetHealth() - 1;
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(YELL_KILL);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(YELL_DEATH);

            instance->SetBossState(DATA_BRUTALLUS, DONE);
            me->SummonCreature(NPC_DEATH_CLOUD, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN); // brings Felmyst
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            if (!Intro)
                ScriptedAI::EnterEvadeMode(why);
        }

        void StartIntro()
        {
            if (!Intro || IsIntro)
                return;

            instance->SetBossState(DATA_BRUTALLUS, SPECIAL);

            if (Creature* Madrigosa = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_MADRIGOSA)))
            {
                Madrigosa->Respawn();
                Madrigosa->setActive(true);
                Madrigosa->SetFarVisible(true);
                IsIntro = true;
                Madrigosa->SetMaxHealth(me->GetMaxHealth());
                Madrigosa->SetHealth(me->GetMaxHealth());
                // Madrigosa has to be able to hit him with her spells
                me->SetImmuneToPC(true);
                Madrigosa->SetImmuneToNPC(false);
                me->Attack(Madrigosa, true);
                Madrigosa->Attack(me, true);
            }
            else
            {
                // Madrigosa not found, end intro
                TC_LOG_ERROR("scripts", "Madrigosa was not found");
                EndIntro();
            }
        }

        void SetIceBarrier(bool open)
        {
            if (GameObject* barrier = instance->GetGameObject(DATA_ICE_BARRIER))
                barrier->SetGoState(open ? GO_STATE_ACTIVE : GO_STATE_READY);
        }

        void EndIntro()
        {
            SetIceBarrier(true);
            me->SetImmuneToPC(false);
            Intro = false;
            IsIntro = false;
        }

        void AttackStart(Unit* who) override
        {
            if (!who || Intro || IsIntro)
                return;
            ScriptedAI::AttackStart(who);
        }

        void DoIntro()
        {
            Creature* Madrigosa = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_MADRIGOSA));
            if (!Madrigosa)
            {
                // Never leave him immune behind the closed barrier
                EndIntro();
                return;
            }

            switch (IntroPhase)
            {
                case 0:
                    SetIceBarrier(false);
                    Madrigosa->SetStandState(UNIT_STAND_STATE_STAND);
                    Fly(Madrigosa, 14.0f);
                    Madrigosa->AI()->Talk(YELL_MADR_ICE_BARRIER);
                    IntroPhaseTimer = 10800;
                    break;
                case 1:
                    me->SetOrientationTowards(Madrigosa);
                    Madrigosa->SetOrientationTowards(me);
                    Madrigosa->AI()->Talk(YELL_MADR_INTRO, me);
                    IntroPhaseTimer = 4200;
                    break;
                case 2:
                    Talk(YELL_INTRO, Madrigosa);
                    IntroFrostBolts = true;
                    IntroFrostBoltTimer = 2000;
                    IntroPhaseTimer = 17000;
                    break;
                case 3:
                    Madrigosa->AI()->Talk(YELL_MADR_ICE_BLOCK, me);
                    IntroPhaseTimer = 4000;
                    break;
                case 4:
                    IntroFrostBolts = false;
                    me->AttackStop();
                    Madrigosa->AttackStop();
                    Madrigosa->CastSpell(me, SPELL_INTRO_FROST_BLAST, true);
                    Fly(Madrigosa, 8.0f);
                    IntroPhaseTimer = 12000;
                    break;
                case 5:
                    me->RemoveAurasDueToSpell(SPELL_INTRO_FROST_BLAST);
                    Talk(YELL_INTRO_BREAK_ICE);
                    IntroFrostBolts = true;
                    IntroFrostBoltTimer = 2000;
                    IntroPhaseTimer = 8000;
                    break;
                case 6:
                    IntroFrostBolts = false;
                    Madrigosa->CastSpell(me, SPELL_INTRO_ENCAPSULATE, false);
                    Fly(me, 12.0f);
                    IntroPhaseTimer = 1000;
                    break;
                case 7:
                    Madrigosa->AI()->Talk(YELL_MADR_TRAP, me);
                    IntroPhaseTimer = 9000;
                    break;
                case 8:
                    Talk(YELL_INTRO_CHARGE);
                    IntroPhaseTimer = 2000;
                    break;
                case 9:
                    Madrigosa->InterruptNonMeleeSpells(false);
                    me->RemoveAurasDueToSpell(SPELL_INTRO_ENCAPSULATE);
                    Fall(me);
                    Fall(Madrigosa);
                    IntroPhaseTimer = 2500;
                    break;
                case 10:
                {
                    Position pos = Madrigosa->GetNearPosition(8.0f, Madrigosa->GetRelativeAngle(me));
                    me->GetMotionMaster()->MoveCharge(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), 70.0f);
                    IntroPhaseTimer = 1500;
                    break;
                }
                case 11:
                    Madrigosa->AI()->Talk(YELL_MADR_DEATH);
                    Unit::Kill(me, Madrigosa);
                    me->SetFullHealth();
                    me->AttackStop();
                    IntroPhaseTimer = 7500;
                    break;
                case 12:
                    Talk(YELL_INTRO_KILL_MADRIGOSA);
                    me->SetFacingTo(0.14f);
                    IntroPhaseTimer = 7500;
                    break;
                case 13:
                    Talk(YELL_INTRO_TAUNT);
                    IntroPhaseTimer = 1000;
                    break;
                case 14:
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
                    IntroPhaseTimer = 1300;
                    break;
                case 15:
                    SetIceBarrier(true); // his roar shatters it
                    IntroPhaseTimer = 2000;
                    break;
                case 16:
                    EndIntro();
                    break;
            }
            ++IntroPhase;
        }

        void Fly(Creature* who, float height)
        {
            who->SetDisableGravity(true);
            Position pos = who->GetPosition();
            pos.m_positionZ += height;
            who->GetMotionMaster()->MoveTakeoff(0, pos);
        }

        void Fall(Creature* who)
        {
            who->GetMotionMaster()->Clear();
            who->SetDisableGravity(false);
            who->GetMotionMaster()->MoveFall();
        }

        void DoAction(int32 action) override
        {
            if (action == ACTION_START_INTRO && me->IsAlive())
                StartIntro();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!me->IsValidAttackTarget(who))
                return;

            if (Intro && !IsIntro)
                StartIntro();

            if (!Intro)
                ScriptedAI::MoveInLineOfSight(who);
        }

        void UpdateAI(uint32 diff) override
        {
            if (IsIntro)
            {
                if (IntroPhaseTimer <= diff)
                    DoIntro();
                else IntroPhaseTimer -= diff;

                if (IntroFrostBolts)
                {
                    if (IntroFrostBoltTimer <= diff)
                    {
                        if (Creature* Madrigosa = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_MADRIGOSA)))
                        {
                            Madrigosa->CastSpell(me, SPELL_INTRO_FROSTBOLT, true);
                            IntroFrostBoltTimer = 3000;
                        }
                    }
                    else
                        IntroFrostBoltTimer -= diff;
                }

                if (!UpdateVictim())
                    return;

                DoMeleeAttackIfReady();
            }

            if (!UpdateVictim() || IsIntro)
                return;

            if (SlashTimer <= diff)
            {
                DoCastVictim(SPELL_METEOR_SLASH);
                SlashTimer = 11000;
            } else SlashTimer -= diff;

            if (StompTimer <= diff)
            {
                // shares its category cooldown with Meteor Slash
                if (DoCastVictim(SPELL_STOMP) == SPELL_CAST_OK)
                {
                    Talk(YELL_LOVE);
                    StompTimer = 30000;
                }
                else
                    StompTimer = 1000;
            } else StompTimer -= diff;

            if (BurnTimer <= diff)
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true, true, -SPELL_BURN))
                    target->CastSpell(target, SPELL_BURN, true);
                BurnTimer = 20000;
            } else BurnTimer -= diff;

            if (BerserkTimer < diff && !Enraged)
            {
                Talk(YELL_BERSERK);
                DoCast(me, SPELL_BERSERK);
                Enraged = true;
            } else BerserkTimer -= diff;

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSunwellPlateauAI<boss_brutallusAI>(creature);
    }
};

// 45151 - Burn
class spell_brutallus_burn_spread : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BURN });
    }

    void HandleScript(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Player* target = GetHitPlayer();
        if (target && target != GetCaster() && !target->HasAura(SPELL_BURN))
            target->CastSpell(target, SPELL_BURN, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_brutallus_burn_spread::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 45185 - Stomp
class spell_brutallus_stomp : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BURN });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->RemoveAurasDueToSpell(SPELL_BURN);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_brutallus_stomp::HandleScript, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 4853
class at_sunwell_madrigosa : public AreaTriggerScript
{
public:
    at_sunwell_madrigosa() : AreaTriggerScript("at_sunwell_madrigosa") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
    {
        if (player->IsGameMaster())
            return true;

        if (InstanceScript* instance = player->GetInstanceScript())
            if (Creature* brutallus = instance->GetCreature(DATA_BRUTALLUS))
                if (brutallus->IsAIEnabled())
                    brutallus->AI()->DoAction(ACTION_START_INTRO);

        return true;
    }
};
}

void AddSC_boss_brutallus()
{
    using namespace SunwellPlateau;
    using namespace SunwellPlateau::Brutallus;
    new boss_brutallus();
    RegisterSpellScript(spell_brutallus_burn_spread);
    RegisterSpellScript(spell_brutallus_stomp);
    new at_sunwell_madrigosa();
}
