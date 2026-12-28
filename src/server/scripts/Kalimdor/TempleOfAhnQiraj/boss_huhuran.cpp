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
SDName: Boss_Huhuran
SD%Complete: 100
SDComment:
SDCategory: Temple of Ahn'Qiraj
EndScriptData */

#include "temple_of_ahnqiraj.h"
#include "ScriptMgr.h"
#include "ScriptedCreature.h"

namespace TempleOfAhnqiraj::Huhuran
{
enum Huhuran
{
    EMOTE_FRENZY_KILL           = 0,
    EMOTE_BERSERK               = 1,

    SPELL_FRENZY                = 26051, // triggers the poison bolts (26052)
    SPELL_BERSERK               = 26068, // same
    SPELL_NOXIOUSPOISON         = 26053,
    SPELL_WYVERNSTING           = 26180,
    SPELL_ACIDSPIT              = 26050
};

class boss_huhuran : public CreatureScript
{
public:
    boss_huhuran() : CreatureScript("boss_huhuran") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new boss_huhuranAI(creature);
    }

    struct boss_huhuranAI : public BossAI
    {
        boss_huhuranAI(Creature* creature) : BossAI(creature, DATA_HUHURAN)
        {
            Initialize();
        }

        void Initialize()
        {
            Frenzy_Timer = urand(12000, 20000);
            Wyvern_Timer = urand(18000, 28000);
            Spit_Timer = 8000;
            NoxiousPoison_Timer = urand(10000, 20000);
            Berserk_Timer = 300000;

            Berserk = false;
        }

        uint32 Frenzy_Timer;
        uint32 Wyvern_Timer;
        uint32 Spit_Timer;
        uint32 NoxiousPoison_Timer;
        uint32 Berserk_Timer;

        bool Berserk;

        void Reset() override
        {
            Initialize();
            _Reset();
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            //Frenzy_Timer
            if (Frenzy_Timer <= diff)
            {
                if (!Berserk)
                {
                    DoCast(me, SPELL_FRENZY);
                    Talk(EMOTE_FRENZY_KILL);
                }
                Frenzy_Timer = urand(12000, 25000);
            } else Frenzy_Timer -= diff;

            // Wyvern Timer
            if (Wyvern_Timer <= diff)
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    DoCast(target, SPELL_WYVERNSTING);
                Wyvern_Timer = urand(26000, 45000);
            } else Wyvern_Timer -= diff;

            //Spit Timer
            if (Spit_Timer <= diff)
            {
                DoCastVictim(SPELL_ACIDSPIT);
                Spit_Timer = urand(2000, 4000);
            } else Spit_Timer -= diff;

            //NoxiousPoison_Timer
            if (NoxiousPoison_Timer <= diff)
            {
                DoCastVictim(SPELL_NOXIOUSPOISON);
                NoxiousPoison_Timer = urand(12000, 24000);
            } else NoxiousPoison_Timer -= diff;

            Berserk_Timer = Berserk_Timer > diff ? Berserk_Timer - diff : 0;

            if (!Berserk && (HealthBelowPct(31) || !Berserk_Timer))
            {
                me->InterruptNonMeleeSpells(false);
                Talk(EMOTE_BERSERK);
                DoCast(me, SPELL_BERSERK);
                Berserk = true;
            }

            DoMeleeAttackIfReady();
        }
    };

};
}

void AddSC_boss_huhuran()
{
    using namespace TempleOfAhnqiraj;
    using namespace TempleOfAhnqiraj::Huhuran;
    new boss_huhuran();
}
