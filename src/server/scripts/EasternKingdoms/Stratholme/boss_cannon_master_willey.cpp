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
SDName: boss_cannon_master_willey
SD%Complete: 100
SDComment:
SDCategory: Stratholme
EndScriptData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"

namespace Stratholme::CannonMasterWlley
{
uint32 const NPC_CRIMSON_RIFLEMAN = 11054;
uint32 const RiflemanDuration = 240000;
uint32 const MaxRiflemen = 9;

Position const RiflemanPos[] =
{
    { 3553.851807f, -2945.885986f, 125.001015f, 0.592007f }, // front, left
    { 3559.206299f, -2952.929932f, 125.001015f, 0.592007f }, // front, right
    { 3552.417480f, -2948.667236f, 125.001015f, 0.592007f }, // mid, left
    { 3555.651855f, -2953.519043f, 125.001015f, 0.592007f }, // mid, right
    { 3547.927246f, -2950.977295f, 125.001015f, 0.592007f }, // back, left
    { 3553.094697f, -2952.123291f, 125.001015f, 0.592007f }, // back, mid
    { 3552.727539f, -2957.776123f, 125.001015f, 0.592007f }, // back, right
    { 3547.156250f, -2953.162354f, 125.001015f, 0.592007f }, // behind, left
    { 3550.202148f, -2957.437744f, 125.001015f, 0.592007f }  // behind, right
};

enum Spells
{
    SPELL_KNOCKAWAY                 = 10101,
    SPELL_PUMMEL                    = 15615,
    SPELL_SHOOT                     = 16496
    //SPELL_SUMMONCRIMSONRIFLEMAN     = 17279
};

class boss_cannon_master_willey : public CreatureScript
{
public:
    boss_cannon_master_willey() : CreatureScript("boss_cannon_master_willey") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new boss_cannon_master_willeyAI(creature);
    }

    struct boss_cannon_master_willeyAI : public ScriptedAI
    {
        boss_cannon_master_willeyAI(Creature* creature) : ScriptedAI(creature), summons(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            Shoot_Timer = 1000;
            Pummel_Timer = 7000;
            KnockAway_Timer = 8700;
            SummonRifleman_Timer = 6400;
        }

        void SummonRifleman(uint8 index)
        {
            me->SummonCreature(NPC_CRIMSON_RIFLEMAN, RiflemanPos[index], TEMPSUMMON_TIMED_DESPAWN, RiflemanDuration);
        }

        SummonList summons;

        uint32 KnockAway_Timer;
        uint32 Pummel_Timer;
        uint32 Shoot_Timer;
        uint32 SummonRifleman_Timer;

        void Reset() override
        {
            Initialize();
            summons.DespawnAll();
        }

        void JustSummoned(Creature* summoned) override
        {
            summons.Summon(summoned);
            if (Unit* victim = me->GetVictim())
                summoned->AI()->AttackStart(victim);
        }

        void SummonedCreatureDies(Creature* summoned, Unit* /*killer*/) override
        {
            summons.Despawn(summoned);
        }

        void JustDied(Unit* /*killer*/) override
        {
            for (uint8 index : { 0, 1, 2, 3, 4, 6, 8 })
                SummonRifleman(index);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            //Pummel
            if (Pummel_Timer <= diff)
            {
                //Cast
                if (rand32() % 100 < 90) //90% chance to cast
                {
                    DoCastVictim(SPELL_PUMMEL);
                }
                //12 seconds until we should cast this again
                Pummel_Timer = 12000;
            } else Pummel_Timer -= diff;

            //KnockAway
            if (KnockAway_Timer <= diff)
            {
                DoCastVictim(SPELL_KNOCKAWAY);
                KnockAway_Timer = 12200;
            } else KnockAway_Timer -= diff;

            //Shoot
            if (Shoot_Timer <= diff)
            {
                // Not at arm's length
                if (!me->IsWithinMeleeRange(me->GetVictim()))
                    DoCastVictim(SPELL_SHOOT);
                //1 seconds until we should cast this again
                Shoot_Timer = 1000;
            } else Shoot_Timer -= diff;

            //SummonRifleman
            if (SummonRifleman_Timer <= diff)
            {
                if (summons.size() < MaxRiflemen)
                    SummonRifleman(urand(0, std::size(RiflemanPos) - 1));
                SummonRifleman_Timer = 6100;
            } else SummonRifleman_Timer -= diff;

            DoMeleeAttackIfReady();
        }
    };

};
}

void AddSC_boss_cannon_master_willey()
{
    using namespace Stratholme;
    using namespace Stratholme::CannonMasterWlley;
    new boss_cannon_master_willey();
}
