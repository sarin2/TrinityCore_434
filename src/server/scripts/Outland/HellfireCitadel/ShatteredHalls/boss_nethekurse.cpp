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
SDName: Boss_Grand_Warlock_Nethekurse
SD%Complete: 95
SDComment: He does not kill the last convert himself when the group is too slow.
SDCategory: Hellfire Citadel, Shattered Halls
EndScriptData */

/* ContentData
boss_grand_warlock_nethekurse
npc_fel_orc_convert
npc_lesser_shadow_fissure
EndContentData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "shattered_halls.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include <set>

namespace ShatteredHalls::Nethekurse
{
enum Says
{
    SAY_INTRO          = 0,
    SAY_PEON_ATTACKED  = 1,
    SAY_PEON_DIES      = 2,
    SAY_TORMENT_FISSURE = 3,
    SAY_AGGRO          = 4,
    SAY_SLAY           = 5,
    SAY_DIE            = 6,
    SAY_TORMENT_COIL   = 7,
    SAY_TORMENT_SEAR   = 8,

    // Fel Orc Convert
    SAY_PEON_FEARED    = 0,
    SAY_PEON_AGGRO     = 1,
    SAY_PEON_SEARED    = 2
};

enum Spells
{
    SPELL_DEATH_COIL           = 30500, // 30741 heroic
    SPELL_DARK_SPIN            = 30502,
    SPELL_DARK_SPIN_SHADOWBOLT = 30505,
    SPELL_SHADOW_FISSURE       = 30496, // Summon the ShadowFissure NPC
    SPELL_SHADOW_CLEAVE        = 30495,
    H_SPELL_SHADOW_SLAM        = 35953,
    SPELL_HEMORRHAGE           = 30478,
    SPELL_CONSUMPTION          = 30497,
    SPELL_TEMPORARY_VISUAL     = 39312, // this is wrong, a temporary solution. spell consumption already has the purple visual, but doesn't display as it should

    SPELL_SHADOW_SEAR          = 30735 // cast on entry 17083 which then makes sound 1343
    // 30948 cast on self by 17687
};

enum SetData
{
    SETDATA_PEON_AGGRO         = 1,
    SETDATA_PEON_DEATH         = 2, // the value is the spawn id
    SETDATA_PEON_EVADE         = 3
};

uint32 const PeonCount = 4;
float const PeonDistance = 45.0f;

enum Events
{
    // Fel Orc Convert
    EVENT_HEMORRHAGE           = 1
};

// ########################################################
// Grand Warlock Nethekurse
// ########################################################

class boss_grand_warlock_nethekurse : public CreatureScript
{
    public:
        boss_grand_warlock_nethekurse() : CreatureScript("boss_grand_warlock_nethekurse") { }

        struct boss_grand_warlock_nethekurseAI : public BossAI
        {
            boss_grand_warlock_nethekurseAI(Creature* creature) : BossAI(creature, DATA_NETHEKURSE)
            {
                Initialize();
            }

            void Initialize()
            {
                IsMainEvent = false;
                SpinOnce = false;
                Phase = false;

                PeonEngagedCount = 0;

                Torment_Timer = 1000;
                Cry_Timer = 0;
                Cry_Group = 0;
                Attack_Timer = 0;
                DeathCoil_Timer = urand(20000, 24000);
                ShadowFissure_Timer = 8000;
                Cleave_Timer = 5000;
            }

            void Reset() override
            {
                _Reset();
                Initialize();

                for (ObjectGuid::LowType spawnId : KilledPeons)
                    me->GetMap()->Respawn(SPAWN_TYPE_CREATURE, spawnId);
                KilledPeons.clear();
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();
                Talk(SAY_DIE);
            }

            void SetData(uint32 data, uint32 value) override
            {
                switch (data)
                {
                    case SETDATA_PEON_AGGRO:
                        if (IsMainEvent)
                            return;

                        me->InterruptNonMeleeSpells(false);
                        Talk(SAY_PEON_ATTACKED);
                        ++PeonEngagedCount;
                        break;
                    case SETDATA_PEON_EVADE:
                        if (PeonEngagedCount > KilledPeons.size())
                            --PeonEngagedCount;
                        break;
                    case SETDATA_PEON_DEATH:
                        KilledPeons.insert(value);
                        if (IsMainEvent)
                            return;

                        Talk(SAY_PEON_DIES);

                        if (KilledPeons.size() == PeonCount)
                        {
                            IsMainEvent = true;
                            Attack_Timer = urand(4000, 5000);
                        }
                        break;
                    default:
                        break;
                }
            }

            std::vector<Creature*> GetPeons()
            {
                std::vector<Creature*> peons;
                me->GetCreatureListWithEntryInGrid(peons, NPC_FEL_ORC_CONVERT, PeonDistance);
                Trinity::Containers::EraseIf(peons, [](Creature const* peon) { return !peon->IsAlive(); });
                return peons;
            }

            // The tormented one cries out when the horror or the channel ends
            void LetPeonCry(uint32 diff)
            {
                if (!Cry_Timer)
                    return;

                if (Cry_Timer > diff)
                {
                    Cry_Timer -= diff;
                    return;
                }

                Cry_Timer = 0;
                if (Creature* peon = ObjectAccessor::GetCreature(*me, CryingPeonGUID))
                    if (peon->IsAlive() && !peon->IsEngaged() && peon->IsAIEnabled())
                        peon->AI()->Talk(Cry_Group);
            }

            void TormentPeons(uint32 diff)
            {
                LetPeonCry(diff);

                if (Torment_Timer > diff)
                {
                    Torment_Timer -= diff;
                    return;
                }

                Torment_Timer = 1000;

                Player* player = me->SelectNearestPlayer(60.0f);
                if (!player || !me->IsWithinLOSInMap(player))
                    return;

                std::vector<Creature*> peons = GetPeons();
                if (peons.empty())
                {
                    IsMainEvent = true;
                    return;
                }

                me->InterruptNonMeleeSpells(false);

                Creature* peon = Trinity::Containers::SelectRandomContainerElement(peons);
                Torment_Timer = urand(3000, 8000);
                CryingPeonGUID = peon->GetGUID();
                switch (urand(0, 2))
                {
                    case 0:
                        Talk(SAY_TORMENT_FISSURE);
                        // The spell only accepts enemies
                        DoCast(peon, SPELL_SHADOW_FISSURE, TRIGGERED_IGNORE_TARGET_CHECK);
                        break;
                    case 1:
                        Talk(SAY_TORMENT_COIL);
                        DoCast(peon, SPELL_DEATH_COIL);
                        Cry_Timer = 3000;
                        Cry_Group = SAY_PEON_FEARED;
                        break;
                    default:
                        Talk(SAY_TORMENT_SEAR);
                        DoCast(SPELL_SHADOW_SEAR);
                        Torment_Timer = urand(12000, 15000);
                        Cry_Timer = 12000;
                        Cry_Group = SAY_PEON_SEARED;
                        break;
                }
            }

            void AttackStart(Unit* who) override
            {
                if (me->Attack(who, true))
                {
                    if (Phase)
                        DoStartNoMovement(who);
                    else
                        DoStartMovement(who);
                }
            }

            void MoveInLineOfSight(Unit* who) override
            {
                if (IsMainEvent)
                    ScriptedAI::MoveInLineOfSight(who);
            }

            void JustEngagedWith(Unit* who) override
            {
                std::vector<Creature*> peons;
                if (!IsMainEvent)
                    peons = GetPeons();

                IsMainEvent = true;
                Attack_Timer = 0;
                me->InterruptNonMeleeSpells(false);
                BossAI::JustEngagedWith(who);

                Talk(peons.empty() ? SAY_AGGRO : SAY_INTRO);
                for (Creature* peon : peons)
                    if (peon->IsAIEnabled() && !peon->IsEngaged())
                        peon->AI()->AttackStart(who);
            }

            void JustSummoned(Creature* summoned) override
            {
                summons.Summon(summoned);

                summoned->SetFaction(FACTION_MONSTER_2);
                summoned->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                summoned->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);

                //triggered spell of consumption does not properly show it's SpellVisual, wrong spellid?
                summoned->CastSpell(summoned, SPELL_TEMPORARY_VISUAL, true);
                summoned->CastSpell(summoned, SPELL_CONSUMPTION, CastSpellExtraArgs(false).SetOriginalCaster(me->GetGUID()));
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() == TYPEID_PLAYER)
                    Talk(SAY_SLAY);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                {
                    if (!IsMainEvent)
                    {
                        if (!PeonEngagedCount)
                            TormentPeons(diff);
                    }
                    else if (Attack_Timer)
                    {
                        if (Attack_Timer <= diff)
                        {
                            Attack_Timer = 0;
                            if (Player* player = me->SelectNearestPlayer(100.0f))
                                AttackStart(player);
                        }
                        else
                            Attack_Timer -= diff;
                    }
                    return;
                }

                if (Phase)
                {
                    if (!SpinOnce)
                    {
                        DoCastVictim(SPELL_DARK_SPIN);
                        SpinOnce = true;
                    }

                    if (Cleave_Timer <= diff)
                    {
                        // Triggered: it is a next swing ability, but he does not swing during the channel of Dark Spin
                        DoCastVictim(SPELL_SHADOW_CLEAVE, true);
                        Cleave_Timer = 6000 + rand32() % 2500;
                    }
                    else
                        Cleave_Timer -= diff;
                }
                else
                {
                    if (ShadowFissure_Timer <= diff)
                    {
                        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0);
                        if (target && DoCast(target, SPELL_SHADOW_FISSURE) == SPELL_CAST_OK)
                            ShadowFissure_Timer = urand(8400, 9000);
                        else
                            ShadowFissure_Timer = 1000;
                    }
                    else
                        ShadowFissure_Timer -= diff;

                    if (DeathCoil_Timer <= diff)
                    {
                        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.0f);
                        if (target && DoCast(target, SPELL_DEATH_COIL) == SPELL_CAST_OK)
                            DeathCoil_Timer = urand(10000, 12000);
                        else
                            DeathCoil_Timer = 1000;
                    }
                    else
                        DeathCoil_Timer -= diff;

                    if (!HealthAbovePct(25))
                    {
                        Phase = true;

                        // Any movement breaks the channel of Dark Spin
                        me->GetMotionMaster()->Clear();
                        me->GetMotionMaster()->MoveIdle();
                        me->StopMoving();
                        return;
                    }

                    DoMeleeAttackIfReady();
                }
            }

            private:
                std::set<ObjectGuid::LowType> KilledPeons;
                uint32 PeonEngagedCount;
                uint32 Torment_Timer;
                uint32 Cry_Timer;
                uint8 Cry_Group;
                ObjectGuid CryingPeonGUID;
                uint32 Attack_Timer;
                uint32 DeathCoil_Timer;
                uint32 ShadowFissure_Timer;
                uint32 Cleave_Timer;
                bool IsMainEvent;
                bool SpinOnce;
                bool Phase;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetShatteredHallsAI<boss_grand_warlock_nethekurseAI>(creature);
        }
};

// ########################################################
// Fel Orc Convert
// ########################################################

class npc_fel_orc_convert : public CreatureScript
{
    public:
        npc_fel_orc_convert() : CreatureScript("npc_fel_orc_convert") { }

        struct npc_fel_orc_convertAI : public ScriptedAI
        {
            npc_fel_orc_convertAI(Creature* creature) : ScriptedAI(creature)
            {
                instance = creature->GetInstanceScript();
            }

            void Reset() override
            {
                me->SetNoCallAssistance(true);              //we don't want any assistance (WE R HEROZ!)
            }

            void MoveInLineOfSight(Unit* /*who*/) override { }

            void InformNethekurse(uint32 data, uint32 value = 0)
            {
                if (Creature* Kurse = ObjectAccessor::GetCreature(*me, instance->GetGuidData(NPC_GRAND_WARLOCK_NETHEKURSE)))
                    if (Kurse->IsAIEnabled() && Kurse->GetHomePosition().IsInDist(me->GetHomePosition(), PeonDistance))
                        Kurse->AI()->SetData(data, value);
            }

            void JustEngagedWith(Unit* /*who*/) override
            {
                events.ScheduleEvent(EVENT_HEMORRHAGE, 3000);
                Talk(SAY_PEON_AGGRO);
                InformNethekurse(SETDATA_PEON_AGGRO);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                if (me->IsEngaged())
                    InformNethekurse(SETDATA_PEON_EVADE);
                ScriptedAI::EnterEvadeMode(why);
            }

            // The torments of Nethekurse are only a scene
            void DamageTaken(Unit* attacker, uint32& damage) override
            {
                if (attacker && attacker->GetEntry() == NPC_GRAND_WARLOCK_NETHEKURSE)
                    damage = 0;
            }

            void JustDied(Unit* /*killer*/) override
            {
                InformNethekurse(SETDATA_PEON_DEATH, me->GetSpawnId());
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                {
                    // Back to his place after the fear of a Death Coil
                    if (!me->IsEngaged() && me->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE && me->GetExactDist2d(me->GetHomePosition()) > 1.0f)
                        me->GetMotionMaster()->MoveTargetedHome();
                    return;
                }

                events.Update(diff);

                if (events.ExecuteEvent() == EVENT_HEMORRHAGE)
                {
                    DoCastVictim(SPELL_HEMORRHAGE);
                    events.ScheduleEvent(EVENT_HEMORRHAGE, 15000);
                }

                DoMeleeAttackIfReady();
            }

            private:
                InstanceScript* instance;
                EventMap events;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetShatteredHallsAI<npc_fel_orc_convertAI>(creature);
        }
};

// ########################################################
// Lesser Shadow Fissure
// ########################################################

class npc_lesser_shadow_fissure : public CreatureScript
{
    public:
        npc_lesser_shadow_fissure() : CreatureScript("npc_lesser_shadow_fissure") { }

        struct npc_lesser_shadow_fissureAI : public ScriptedAI
        {
            npc_lesser_shadow_fissureAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override { }
            void MoveInLineOfSight(Unit* /*who*/) override { }
            void AttackStart(Unit* /*who*/) override { }
            void JustEngagedWith(Unit* /*who*/) override { }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetShatteredHallsAI<npc_lesser_shadow_fissureAI>(creature);
        }
};

// 30502 - Dark Spin
class spell_nethekurse_dark_spin : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DARK_SPIN_SHADOWBOLT });
    }

    // The shadow bolts need an enemy, by default they would be fired at the caster
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Creature* nethekurse = GetTarget()->ToCreature();
        if (!nethekurse || !nethekurse->IsAIEnabled())
            return;

        if (Unit* target = nethekurse->AI()->SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
            nethekurse->CastSpell(target, SPELL_DARK_SPIN_SHADOWBOLT, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_nethekurse_dark_spin::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};
}

void AddSC_boss_grand_warlock_nethekurse()
{
    using namespace ShatteredHalls;
    using namespace ShatteredHalls::Nethekurse;
    new boss_grand_warlock_nethekurse();
    new npc_fel_orc_convert();
    new npc_lesser_shadow_fissure();
    RegisterSpellScript(spell_nethekurse_dark_spin);
}
