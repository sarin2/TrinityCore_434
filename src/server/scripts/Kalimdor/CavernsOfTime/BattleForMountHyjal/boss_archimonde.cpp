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
SDName: Boss_Archimonde
SD%Complete: 90
SDComment: Doomfires not completely offlike due to core limitations for random moving.
SDCategory: Caverns of Time, Mount Hyjal
EndScriptData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "hyjal.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"

namespace BattleForMountHyjal::Archimonde
{
enum Texts
{
    SAY_AGGRO       = 1,
    SAY_DOOMFIRE    = 2,
    SAY_AIR_BURST   = 3,
    SAY_SLAY        = 4,
    SAY_ENRAGE      = 5,
    SAY_DEATH       = 6,
    SAY_SOUL_CHARGE = 7,
    // YELL_ARCHIMONDE_INTRO = 8
};

enum Spells
{
    SPELL_DENOUEMENT_WISP            = 32124,
    SPELL_ANCIENT_SPARK              = 39349,
    SPELL_PROTECTION_OF_ELUNE        = 38528,

    SPELL_DRAIN_WORLD_TREE           = 39140,
    SPELL_DRAIN_WORLD_TREE_TRIGGERED = 39141,

    SPELL_FINGER_OF_DEATH            = 31984,
    SPELL_HAND_OF_DEATH              = 35354,
    SPELL_AIR_BURST                  = 32014,
    SPELL_GRIP_OF_THE_LEGION         = 31972,
    SPELL_DOOMFIRE_STRIKE            = 31903, // summons two creatures
    SPELL_DOOMFIRE_SPAWN             = 32074,
    SPELL_DOOMFIRE                   = 31945,
    SPELL_SOUL_CHARGE_YELLOW         = 32045,
    SPELL_SOUL_CHARGE_GREEN          = 32051,
    SPELL_SOUL_CHARGE_RED            = 32052,
    SPELL_UNLEASH_SOUL_YELLOW        = 32054,
    SPELL_UNLEASH_SOUL_GREEN         = 32057,
    SPELL_UNLEASH_SOUL_RED           = 32053,
    SPELL_FEAR                       = 31970
};

enum Events
{
    EVENT_HAND_OF_DEATH = 1,        // Raid wiper
    EVENT_UNLEASH_SOUL_CHARGE,
    EVENT_FINGER_OF_DEATH,
    EVENT_GRIP_OF_THE_LEGION,
    EVENT_FEAR,
    EVENT_AIR_BURST,
    EVENT_DOOMFIRE,
    EVENT_DISTANCE_CHECK,           // This checks if he's too close to the World Tree (75 yards from a point on the tree), if true then he will enrage
    EVENT_PROTECTION_OF_ELUNE,
    EVENT_SUMMON_WHISP
};

enum Summons
{
    NPC_DOOMFIRE               = 18095,
    NPC_DOOMFIRE_SPIRIT        = 18104,
    NPC_ANCIENT_WISP           = 17946
};

enum Actions
{
    ACTION_ENRAGE,
    ACTION_CHANNEL_WORLD_TREE
};

class npc_ancient_wisp : public CreatureScript
{
public:
    npc_ancient_wisp() : CreatureScript("npc_ancient_wisp") { }

    struct npc_ancient_wispAI : public ScriptedAI
    {
        npc_ancient_wispAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            CheckTimer = 1000;
            ArchimondeGUID.Clear();
        }

        InstanceScript* instance;
        ObjectGuid ArchimondeGUID;
        uint32 CheckTimer;

        void Reset() override
        {
            Initialize();

            ArchimondeGUID = instance->GetGuidData(DATA_ARCHIMONDE);

            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        }

        void JustEngagedWith(Unit* /*who*/) override { }

        void DamageTaken(Unit* done_by, uint32 &damage) override
        {
            if (done_by != me)
                damage = 0;
        }

        // The wisps give their lives for the blow
        void SpellHitTarget(WorldObject* /*target*/, SpellInfo const* spell) override
        {
            if (spell->Id == SPELL_ANCIENT_SPARK)
                me->KillSelf();
        }

        void UpdateAI(uint32 diff) override
        {
            if (!me->IsAlive() || me->HasUnitState(UNIT_STATE_CASTING))
                return;

            if (CheckTimer <= diff)
            {
                if (Unit* Archimonde = ObjectAccessor::GetUnit(*me, ArchimondeGUID))
                {
                    if (Archimonde->HealthBelowPct(2) || !Archimonde->IsAlive())
                        DoCast(me, SPELL_DENOUEMENT_WISP);
                    else
                        DoCast(Archimonde, SPELL_ANCIENT_SPARK);
                }
                CheckTimer = 1000;
            } else CheckTimer -= diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetHyjalAI<npc_ancient_wispAI>(creature);
    }
};

/* This script is merely a placeholder for the Doomfire that triggers Doomfire spell. It will
   MoveChase the Doomfire Spirit always, until despawn (AttackStart is called upon it's spawn) */
class npc_doomfire : public CreatureScript
{
public:
    npc_doomfire() : CreatureScript("npc_doomfire") { }

    struct npc_doomfireAI : public ScriptedAI
    {
        npc_doomfireAI(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override { }

        void MoveInLineOfSight(Unit* /*who*/) override { }

        void JustEngagedWith(Unit* /*who*/) override { }

        void DamageTaken(Unit* /*done_by*/, uint32 &damage) override
        {
            damage = 0;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetHyjalAI<npc_doomfireAI>(creature);
    }
};

/* This is the script for the Doomfire Spirit Mob. This mob simply follow players or
   travels in random directions if target cannot be found. */
class npc_doomfire_targetting : public CreatureScript
{
public:
    npc_doomfire_targetting() : CreatureScript("npc_doomfire_targetting") { }

    struct npc_doomfire_targettingAI : public ScriptedAI
    {
        npc_doomfire_targettingAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            TargetGUID.Clear();
            ChangeTargetTimer = 5000;
        }

        ObjectGuid TargetGUID;
        uint32 ChangeTargetTimer;

        void Reset() override
        {
            Initialize();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            //will update once TargetGUID is 0. In case noone actually moves(not likely) and this is 0
            //when UpdateAI needs it, it will be forced to select randomPoint
            if (!TargetGUID && who->GetTypeId() == TYPEID_PLAYER)
                TargetGUID = who->GetGUID();
        }

        void JustEngagedWith(Unit* /*who*/) override { }

        void DamageTaken(Unit* /*done_by*/, uint32 &damage) override
        {
            damage = 0;
        }

        void UpdateAI(uint32 diff) override
        {
            if (ChangeTargetTimer <= diff)
            {
                if (Unit* temp = ObjectAccessor::GetUnit(*me, TargetGUID))
                {
                    me->GetMotionMaster()->MoveFollow(temp, 0.0f, 0.0f);
                    TargetGUID.Clear();
                }
                else
                {
                    Position pos = me->GetRandomNearPosition(40);
                    me->GetMotionMaster()->MovePoint(0, pos.m_positionX, pos.m_positionY, pos.m_positionZ);
                }

                ChangeTargetTimer = 5000;
            } else ChangeTargetTimer -= diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetHyjalAI<npc_doomfire_targettingAI>(creature);
    }
};

/* Finally, Archimonde's script. His script isn't extremely complex, most are simply spells on timers.
   The only complicated aspect of the battle is Finger of Death and Doomfire, with Doomfire being the
   hardest bit to code. Finger of Death is simply a distance check - if no one is in melee range, then
   select a random target and cast the spell on them. However, if someone IS in melee range, and this
   is NOT the main tank (creature's victim), then we aggro that player and they become the new victim.
   For Doomfire, he summons a mob (Doomfire Spirit) for the Doomfire mob to follow. It's spirit will
   randomly select it's target to follow and then we create the random movement making it unpredictable. */

class boss_archimonde : public CreatureScript
{
public:
    boss_archimonde() : CreatureScript("boss_archimonde") { }

    struct boss_archimondeAI : public BossAI
    {
        boss_archimondeAI(Creature* creature) : BossAI(creature, BOSS_ARCHIMONDE)
        {
            Initialize();
        }

        void Initialize()
        {
            DoomfireSpiritGUID.Clear();

            WispCount = 0;                                      // When ~30 wisps are summoned, Archimonde dies

            Enraged = false;
            HasProtected = false;
        }

        void InitializeAI() override
        {
            BossAI::InitializeAI();
            DoAction(ACTION_CHANNEL_WORLD_TREE);
        }

        void Reset() override
        {
            if (HasProtected)
                me->SetReactState(REACT_AGGRESSIVE);

            Initialize();
            _Reset();
            me->RemoveAllAuras();                              // Reset Soul Charge auras.
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            if (instance->GetBossState(BOSS_ARCHIMONDE) == IN_PROGRESS)
                instance->SetBossState(BOSS_ARCHIMONDE, FAIL);

            BossAI::EnterEvadeMode(why);
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            me->InterruptNonMeleeSpells(true);                 // He lets go of the World Tree
            Talk(SAY_AGGRO);
            events.ScheduleEvent(EVENT_FEAR, urand(35000, 50000));
            events.ScheduleEvent(EVENT_AIR_BURST, urand(11000, 25000));
            events.ScheduleEvent(EVENT_GRIP_OF_THE_LEGION, 6000);
            events.ScheduleEvent(EVENT_DOOMFIRE, 10000);
            events.ScheduleEvent(EVENT_FINGER_OF_DEATH, 15000);
            events.ScheduleEvent(EVENT_HAND_OF_DEATH, 600000);
            events.ScheduleEvent(EVENT_DISTANCE_CHECK, 30000);
        }

        void ExecuteEvent(uint32 eventId) override
        {
            switch (eventId)
            {
                case EVENT_HAND_OF_DEATH:
                    if (!Enraged)
                        DoAction(ACTION_ENRAGE);
                    DoCastAOE(SPELL_HAND_OF_DEATH);
                    events.ScheduleEvent(EVENT_HAND_OF_DEATH, 2000);
                    break;
                case EVENT_UNLEASH_SOUL_CHARGE:
                {
                    // Only the charges he really holds can be unleashed
                    std::vector<uint32> charges;
                    for (uint32 spellId : { SPELL_SOUL_CHARGE_RED, SPELL_SOUL_CHARGE_YELLOW, SPELL_SOUL_CHARGE_GREEN })
                        if (me->HasAura(spellId))
                            charges.push_back(spellId);

                    if (charges.empty())
                        break;

                    uint32 const chargeSpell = Trinity::Containers::SelectRandomContainerElement(charges);
                    uint32 unleashSpell = SPELL_UNLEASH_SOUL_GREEN;
                    if (chargeSpell == SPELL_SOUL_CHARGE_RED)
                        unleashSpell = SPELL_UNLEASH_SOUL_RED;
                    else if (chargeSpell == SPELL_SOUL_CHARGE_YELLOW)
                        unleashSpell = SPELL_UNLEASH_SOUL_YELLOW;

                    // The three spells share a cooldown, the souls of several players come one after the other
                    if (DoCastVictim(unleashSpell) == SPELL_CAST_OK)
                        me->RemoveAuraFromStack(chargeSpell);
                    else
                        events.ScheduleEvent(EVENT_UNLEASH_SOUL_CHARGE, 1000);
                    break;
                }
                case EVENT_FINGER_OF_DEATH:
                    if (!SelectTarget(SELECT_TARGET_RANDOM, 0, 5.0f)) // Checks if there are no targets in melee range
                    {
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                            DoCast(target, SPELL_FINGER_OF_DEATH);
                        events.ScheduleEvent(EVENT_FINGER_OF_DEATH, 1000);
                    }
                    else
                        events.ScheduleEvent(EVENT_FINGER_OF_DEATH, 5000);
                    break;
                case EVENT_GRIP_OF_THE_LEGION:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        DoCast(target, SPELL_GRIP_OF_THE_LEGION);
                    events.ScheduleEvent(EVENT_GRIP_OF_THE_LEGION, urand(3000, 20000));
                    break;
                case EVENT_AIR_BURST:
                    // Shares a cooldown with his Fear, whatever comes too early is made up for
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1)) //not on tank
                    {
                        if (DoCast(target, SPELL_AIR_BURST) != SPELL_CAST_OK)
                        {
                            events.ScheduleEvent(EVENT_AIR_BURST, 1000);
                            break;
                        }
                        Talk(SAY_AIR_BURST);
                    }
                    events.ScheduleEvent(EVENT_AIR_BURST, urand(12000, 40000));
                    break;
                case EVENT_FEAR:
                    if (DoCastAOE(SPELL_FEAR) == SPELL_CAST_OK)
                        events.ScheduleEvent(EVENT_FEAR, urand(38000, 55000));
                    else
                        events.ScheduleEvent(EVENT_FEAR, 1000);
                    break;
                case EVENT_DOOMFIRE:
                    if (roll_chance_i(40))
                        Talk(SAY_DOOMFIRE);
                    DoCastAOE(SPELL_DOOMFIRE_STRIKE);
                    events.ScheduleEvent(EVENT_DOOMFIRE, 10000);
                    break;
                case EVENT_DISTANCE_CHECK:
                    if (Creature* channelTrigger = instance->GetCreature(DATA_CHANNEL_TARGET))
                    {
                        if (!Enraged && me->IsWithinDistInMap(channelTrigger, 75.0f))
                        {
                            // too close to the World Tree, he wipes out the raid
                            events.RescheduleEvent(EVENT_HAND_OF_DEATH, 1000);
                        }
                    }
                    events.ScheduleEvent(EVENT_DISTANCE_CHECK, 5000);
                    break;
                case EVENT_PROTECTION_OF_ELUNE:
                    // All members of raid must get this buff
                    DoCastAOE(SPELL_PROTECTION_OF_ELUNE, true);
                    break;
                case EVENT_SUMMON_WHISP:
                    if (WispCount >= 30)
                    {
                        me->KillSelf();
                        break;
                    }
                    ++WispCount;
                    me->SummonCreature(NPC_ANCIENT_WISP, me->GetRandomNearPosition(20.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 3000);
                    events.ScheduleEvent(EVENT_SUMMON_WHISP, 750);
                    break;
                default:
                    break;
            }
        }

        void DamageTaken(Unit* /*attacker*/, uint32 &damage) override
        {
            if (!HasProtected && !me->HealthBelowPctDamaged(10, damage))
                return;

            // His health stops at 10 %, the last blow belongs to the wisps
            uint32 const healthLeft = me->CountPctFromMaxHealth(10);
            damage = me->GetHealth() > healthLeft ? me->GetHealth() - healthLeft : 0;

            // He has lost: he only stands there until the wisps have killed him
            if (!HasProtected)
            {
                HasProtected = true;
                events.Reset();
                me->InterruptNonMeleeSpells(true);
                me->SetReactState(REACT_PASSIVE);
                me->AttackStop();
                me->GetMotionMaster()->Clear(false);
                me->GetMotionMaster()->MoveIdle();
                Talk(SAY_DEATH);
                events.ScheduleEvent(EVENT_PROTECTION_OF_ELUNE, 1000);
                events.ScheduleEvent(EVENT_SUMMON_WHISP, 3000);
            }
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            if (id != DATA_FALLEN_PLAYER || HasProtected)
                return;

            Player* player = ObjectAccessor::GetPlayer(*me, guid);
            if (!player)
                return;

            switch (player->getClass())
            {
                case CLASS_PRIEST:
                case CLASS_MAGE:
                case CLASS_WARLOCK:
                    player->CastSpell(me, SPELL_SOUL_CHARGE_RED, true);
                    break;
                case CLASS_WARRIOR:
                case CLASS_ROGUE:
                case CLASS_PALADIN:
                    player->CastSpell(me, SPELL_SOUL_CHARGE_YELLOW, true);
                    break;
                case CLASS_DRUID:
                case CLASS_SHAMAN:
                case CLASS_HUNTER:
                    player->CastSpell(me, SPELL_SOUL_CHARGE_GREEN, true);
                    break;
                default:
                    break;
            }
        }

        void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
        {
            switch (spell->Id)
            {
                case SPELL_SOUL_CHARGE_RED:
                case SPELL_SOUL_CHARGE_YELLOW:
                case SPELL_SOUL_CHARGE_GREEN:
                    if (me->IsEngaged() && !HasProtected)
                        events.ScheduleEvent(EVENT_UNLEASH_SOUL_CHARGE, urand(3000, 7000));
                    break;
                default:
                    break;
            }
        }

        void JustReachedHome() override
        {
            _JustReachedHome();
            DoAction(ACTION_CHANNEL_WORLD_TREE);
        }

        void JustDied(Unit* /*killer*/) override
        {
            _JustDied();
        }

        void JustSummoned(Creature* summoned) override
        {
            summons.Summon(summoned);

            switch (summoned->GetEntry())
            {
                case NPC_ANCIENT_WISP:
                    summoned->AI()->AttackStart(me);
                    break;
                case NPC_DOOMFIRE_SPIRIT:
                    DoomfireSpiritGUID = summoned->GetGUID();
                    break;
                case NPC_DOOMFIRE:
                    summoned->CastSpell(summoned, SPELL_DOOMFIRE_SPAWN, false);
                    summoned->CastSpell(summoned, SPELL_DOOMFIRE, me->GetGUID());

                    if (Unit* DoomfireSpirit = ObjectAccessor::GetUnit(*me, DoomfireSpiritGUID))
                    {
                        summoned->GetMotionMaster()->MoveFollow(DoomfireSpirit, 0.0f, 0.0f);
                        DoomfireSpiritGUID.Clear();
                    }
                    break;
                default:
                    break;
            }
        }

        void DoAction(int32 actionId) override
        {
            switch (actionId)
            {
                case ACTION_ENRAGE:
                    me->GetMotionMaster()->Clear(false);
                    me->GetMotionMaster()->MoveIdle();
                    Enraged = true;
                    Talk(SAY_ENRAGE);
                    break;
                case ACTION_CHANNEL_WORLD_TREE:
                    DoCastAOE(SPELL_DRAIN_WORLD_TREE, true);
                    break;
                default:
                    break;
            }
        }

    private:
        ObjectGuid DoomfireSpiritGUID;
        uint8 WispCount;
        bool Enraged;
        bool HasProtected;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetHyjalAI<boss_archimondeAI>(creature);
    }
};

// 32045 - Soul Charge
// 32051 - Soul Charge
// 32052 - Soul Charge
class spell_archimonde_soul_charge : public SpellScriptLoader
{
    public:
        spell_archimonde_soul_charge() : SpellScriptLoader("spell_archimonde_soul_charge") { }

        class spell_archimonde_soul_charge_AuraScript : public AuraScript
        {
            // Every other spell would use up all souls at once, only the unleashing itself takes them away
            bool CheckProc(ProcEventInfo& /*eventInfo*/)
            {
                return false;
            }

            void Register() override
            {
                DoCheckProc.Register(&spell_archimonde_soul_charge_AuraScript::CheckProc);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_archimonde_soul_charge_AuraScript();
        }
};

// 31944 - Doomfire
class spell_archimonde_doomfire : public SpellScriptLoader
{
    public:
        spell_archimonde_doomfire() : SpellScriptLoader("spell_archimonde_doomfire") { }

        class spell_archimonde_doomfire_AuraScript : public AuraScript
        {
            // The triggered spell is empty: the burn itself does the damage, every tick a little less until it goes out
            void HandlePeriodic(AuraEffect const* aurEff)
            {
                PreventDefaultAction();

                Unit* target = GetTarget();
                Unit* caster = GetCaster();
                if (!caster || !target->IsAlive() || !aurEff->GetTotalTicks())
                    return;

                if (target->IsImmunedToDamage(GetSpellInfo()))
                {
                    caster->SendSpellDamageImmune(target, GetId());
                    return;
                }

                int32 const damage = aurEff->GetAmount() * int32(aurEff->GetRemainingTicks() + 1) / int32(aurEff->GetTotalTicks());
                SpellNonMeleeDamage damageInfo(caster, target, GetId(), GetSpellInfo()->GetSchoolMask());
                caster->CalculateSpellDamageTaken(&damageInfo, damage, GetSpellInfo());
                Unit::DealDamageMods(target, damageInfo.damage, &damageInfo.absorb);
                caster->SendSpellNonMeleeDamageLog(&damageInfo);
                caster->DealSpellDamage(&damageInfo, true);
            }

            void Register() override
            {
                OnEffectPeriodic.Register(&spell_archimonde_doomfire_AuraScript::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_archimonde_doomfire_AuraScript();
        }
};

// 39142 - Drain World Tree Dummy
class spell_archimonde_drain_world_tree_dummy : public SpellScriptLoader
{
    public:
        spell_archimonde_drain_world_tree_dummy() : SpellScriptLoader("spell_archimonde_drain_world_tree_dummy") { }

        class spell_archimonde_drain_world_tree_dummy_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_DRAIN_WORLD_TREE_TRIGGERED });
            }

            void HandleScript(SpellEffIndex /*effIndex*/)
            {
                if (Unit* target = GetHitUnit())
                    target->CastSpell(GetCaster(), SPELL_DRAIN_WORLD_TREE_TRIGGERED, true);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_archimonde_drain_world_tree_dummy_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_archimonde_drain_world_tree_dummy_SpellScript();
        }
};
}

void AddSC_boss_archimonde()
{
    using namespace BattleForMountHyjal;
    using namespace BattleForMountHyjal::Archimonde;
    new boss_archimonde();
    new npc_doomfire();
    new npc_doomfire_targetting();
    new npc_ancient_wisp();
    new spell_archimonde_soul_charge();
    new spell_archimonde_doomfire();
    new spell_archimonde_drain_world_tree_dummy();
}
