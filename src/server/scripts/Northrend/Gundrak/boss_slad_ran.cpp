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
#include "gundrak.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuras.h"
#include "TemporarySummon.h"

namespace Gundrak::SladRan
{
enum Spells
{
    SPELL_POISON_NOVA                             = 55081,
    SPELL_POWERFULL_BITE                          = 48287,
    SPELL_VENOM_BOLT                              = 54970,
    SPELL_SUMMON_SNAKES                           = 55060, // NYI
    SPELL_SUMMON_CONSTRICTORS                     = 54969  // NYI
};

enum Yells
{
    SAY_AGGRO                                     = 0,
    SAY_SLAY                                      = 1,
    SAY_DEATH                                     = 2,
    SAY_SUMMON_SNAKES                             = 3,
    SAY_SUMMON_CONSTRICTORS                       = 4,
    EMOTE_NOVA                                    = 5,
    EMOTE_ACTIVATE_ALTAR                          = 6
};

enum Creatures
{
    CREATURE_SNAKE                                = 29680,
    CREATURE_CONSTRICTORS                         = 29713
};

enum ConstrictorSpells
{
    SPELL_GRIP_OF_SLAD_RAN                        = 55093,
    SPELL_SNAKE_WRAP                              = 55126, // 55099 -> 55126
    SPELL_VENOMOUS_BITE                           = 54987
};

static Position SpawnLoc[]=
{
    {1783.81f, 646.637f, 133.948f, 3.71755f},
    {1775.03f, 606.586f, 134.165f, 1.43117f},
    {1717.39f, 630.041f, 129.282f, 5.96903f},
    {1765.66f, 646.542f, 134.02f,  5.11381f},
    {1716.76f, 635.159f, 129.282f, 0.191986f}
};

// upper limit for groups that do not kill the snakes
static constexpr uint32 MaxLivingSnakes = 10;

enum Misc
{
    DATA_SNAKES_WHYD_IT_HAVE_TO_BE_SNAKES       = 1,
    ACHIEV_SNAKES_START_EVENT                   = 20573
};

class boss_slad_ran : public CreatureScript
{
public:
    boss_slad_ran() : CreatureScript("boss_slad_ran") { }

    struct boss_slad_ranAI : public BossAI
    {
        boss_slad_ranAI(Creature* creature) : BossAI(creature, DATA_SLAD_RAN)
        {
            Initialize();
        }

        void Initialize()
        {
            uiPoisonNovaTimer = urand(26, 30) * IN_MILLISECONDS;
            uiPowerfullBiteTimer = 3 * IN_MILLISECONDS;
            uiVenomBoltTimer = 15 * IN_MILLISECONDS;
            uiViperTimer = 1 * IN_MILLISECONDS;
            uiConstrictorTimer = 1 * IN_MILLISECONDS;
            uiPhase = 0;
        }

        uint32 uiPoisonNovaTimer;
        uint32 uiPowerfullBiteTimer;
        uint32 uiVenomBoltTimer;
        uint32 uiViperTimer;
        uint32 uiConstrictorTimer;

        uint8 uiPhase;

        GuidSet lWrappedPlayers;

        void Reset() override
        {
            Initialize();
            _Reset();
            lWrappedPlayers.clear();
        }

        void JustEngagedWith(Unit* who) override
        {
            BossAI::JustEngagedWith(who);
            Talk(SAY_AGGRO);
            instance->TriggerGameEvent(ACHIEV_SNAKES_START_EVENT);
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            if (uiPoisonNovaTimer <= diff)
            {
                if (DoCastVictim(SPELL_POISON_NOVA) == SPELL_CAST_OK) // otherwise still casting
                {
                    Talk(EMOTE_NOVA);
                    uiPoisonNovaTimer = urand(20, 30) * IN_MILLISECONDS;
                }
            } else uiPoisonNovaTimer -= diff;

            if (uiPowerfullBiteTimer <= diff)
            {
                DoCastVictim(SPELL_POWERFULL_BITE);
                uiPowerfullBiteTimer = 10*IN_MILLISECONDS;
            } else uiPowerfullBiteTimer -= diff;

            if (uiVenomBoltTimer <= diff)
            {
                DoCastVictim(SPELL_VENOM_BOLT);
                uiVenomBoltTimer = 10*IN_MILLISECONDS;
            } else uiVenomBoltTimer -= diff;

            // single vipers come during the whole rest of the fight, constrictors join them in the second phase
            if (uiPhase >= 1)
            {
                if (uiViperTimer <= diff)
                {
                    SummonSnakes(CREATURE_SNAKE, 1);
                    uiViperTimer = urand(10, 15) * IN_MILLISECONDS;
                } else uiViperTimer -= diff;
            }

            if (uiPhase >= 2)
            {
                if (uiConstrictorTimer <= diff)
                {
                    SummonSnakes(CREATURE_CONSTRICTORS, DUNGEON_MODE(1, 2));
                    uiConstrictorTimer = 5 * IN_MILLISECONDS;
                } else uiConstrictorTimer -= diff;
            }

            if (uiPhase == 0 && HealthBelowPct(90))
            {
                Talk(SAY_SUMMON_SNAKES);
                uiPhase = 1;
            }

            if (uiPhase == 1 && HealthBelowPct(75))
            {
                Talk(SAY_SUMMON_CONSTRICTORS);
                uiPhase = 2;
            }

            DoMeleeAttackIfReady();
        }

        // They crawl out of the holes around the room, each time from other ones
        void SummonSnakes(uint32 entry, uint32 count)
        {
            uint32 living = GetLivingSnakes();
            uint32 first = urand(0, std::size(SpawnLoc) - 1);
            for (uint32 i = 0; i < count && living < MaxLivingSnakes; ++i, ++living)
                me->SummonCreature(entry, SpawnLoc[(first + i) % std::size(SpawnLoc)], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 20 * IN_MILLISECONDS);
        }

        uint32 GetLivingSnakes() const
        {
            uint32 living = 0;
            for (ObjectGuid const& guid : summons)
                if (Creature* snake = ObjectAccessor::GetCreature(*me, guid))
                    if (snake->IsAlive())
                        ++living;

            return living;
        }

        void JustDied(Unit* /*killer*/) override
        {
            _JustDied();
            Talk(SAY_DEATH);
            Talk(EMOTE_ACTIVATE_ALTAR);
        }

        void KilledUnit(Unit* who) override
        {
            if (who->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void JustSummoned(Creature* summon) override
        {
            summon->GetMotionMaster()->MovePoint(0, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
            summons.Summon(summon);
        }

        void SetGUID(ObjectGuid const& guid, int32 id) override
        {
            if (id == DATA_SNAKES_WHYD_IT_HAVE_TO_BE_SNAKES)
                lWrappedPlayers.insert(guid);
        }

        bool WasWrapped(ObjectGuid guid)
        {
            return lWrappedPlayers.count(guid) != 0;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetGundrakAI<boss_slad_ranAI>(creature);
    }
};

class npc_slad_ran_constrictor : public CreatureScript
{
public:
    npc_slad_ran_constrictor() : CreatureScript("npc_slad_ran_constrictor") { }

    struct npc_slad_ran_constrictorAI : public ScriptedAI
    {
        npc_slad_ran_constrictorAI(Creature* creature) : ScriptedAI(creature)
        {
            uiGripOfSladRanTimer = 1 * IN_MILLISECONDS;
        }

        uint32 uiGripOfSladRanTimer;

        void Reset() override
        {
            uiGripOfSladRanTimer = 1*IN_MILLISECONDS;
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (uiGripOfSladRanTimer <= diff)
            {
                Unit* target = me->GetVictim();

                DoCast(target, SPELL_GRIP_OF_SLAD_RAN);
                uiGripOfSladRanTimer = urand(3, 6)*IN_MILLISECONDS;

                Aura* grip = target->GetAura(SPELL_GRIP_OF_SLAD_RAN, me->GetGUID());
                if (grip && grip->GetStackAmount() == 5)
                {
                    target->RemoveAurasDueToSpell(SPELL_GRIP_OF_SLAD_RAN, me->GetGUID());
                    target->CastSpell(target, SPELL_SNAKE_WRAP, true);

                    if (TempSummon* _me = me->ToTempSummon())
                        if (Unit* summoner = _me->GetSummoner())
                            if (Creature* sladran = summoner->ToCreature())
                                sladran->AI()->SetGUID(target->GetGUID(), DATA_SNAKES_WHYD_IT_HAVE_TO_BE_SNAKES);

                    me->DespawnOrUnsummon();
                }
            } else uiGripOfSladRanTimer -= diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetGundrakAI<npc_slad_ran_constrictorAI>(creature);
    }
};

class npc_slad_ran_viper : public CreatureScript
{
public:
    npc_slad_ran_viper() : CreatureScript("npc_slad_ran_viper") { }

    struct npc_slad_ran_viperAI : public ScriptedAI
    {
        npc_slad_ran_viperAI(Creature* creature) : ScriptedAI(creature)
        {
            uiVenomousBiteTimer = 2 * IN_MILLISECONDS;
        }

        uint32 uiVenomousBiteTimer;

        void Reset() override
        {
            uiVenomousBiteTimer = 2*IN_MILLISECONDS;
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (uiVenomousBiteTimer <= diff)
            {
                DoCastVictim(SPELL_VENOMOUS_BITE);
                uiVenomousBiteTimer = 10*IN_MILLISECONDS;
            } else uiVenomousBiteTimer -= diff;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetGundrakAI<npc_slad_ran_viperAI>(creature);
    }
};

// 29742 - Snake Wrap
class npc_slad_ran_snake_wrap : public CreatureScript
{
public:
    npc_slad_ran_snake_wrap() : CreatureScript("npc_slad_ran_snake_wrap") { }

    struct npc_slad_ran_snake_wrapAI : public NullCreatureAI
    {
        npc_slad_ran_snake_wrapAI(Creature* creature) : NullCreatureAI(creature) { }

        // Killing the snakes frees the wrapped player
        void JustDied(Unit* /*killer*/) override
        {
            if (TempSummon* summon = me->ToTempSummon())
                if (Unit* summoner = summon->GetSummoner())
                    summoner->RemoveAurasDueToSpell(SPELL_SNAKE_WRAP);
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetGundrakAI<npc_slad_ran_snake_wrapAI>(creature);
    }
};

class achievement_snakes_whyd_it_have_to_be_snakes : public AchievementCriteriaScript
{
    public:
        achievement_snakes_whyd_it_have_to_be_snakes() : AchievementCriteriaScript("achievement_snakes_whyd_it_have_to_be_snakes") { }

        bool OnCheck(Player* player, Unit* target) override
        {
            if (!target)
                return false;

            if (boss_slad_ran::boss_slad_ranAI* sladRanAI = CAST_AI(boss_slad_ran::boss_slad_ranAI, target->GetAI()))
                return !sladRanAI->WasWrapped(player->GetGUID());
            return false;
        }
};
}

void AddSC_boss_slad_ran()
{
    using namespace Gundrak;
    using namespace Gundrak::SladRan;
    new boss_slad_ran();
    new npc_slad_ran_constrictor();
    new npc_slad_ran_viper();
    new npc_slad_ran_snake_wrap();
    new achievement_snakes_whyd_it_have_to_be_snakes();
}
