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
SDName: Boss_Baron_Rivendare
SD%Complete: 70
SDComment: aura applied/defined in database
SDCategory: Stratholme
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "stratholme.h"

namespace Stratholme::BaronRivendare
{
enum Says
{
    SAY_BARON_RUN_START         = 0,
    SAY_BARON_RUN_BOSS_KILL     = 1,
    SAY_BARON_RUN_FAIL          = 2,
    SAY_EVENT_RAMSTEIN          = 3,
    SAY_EVENT_BARON             = 4
};

enum Spells
{
    SPELL_SHADOWBOLT            = 17393,
    SPELL_CLEAVE                = 15284,
    SPELL_MORTALSTRIKE          = 15708,

    SPELL_UNHOLY_AURA           = 17467,  // creature_template_addon
    SPELL_RAISEDEAD             = 17473,  // triggers death pact (17471) after 12 seconds
    SPELL_DEATH_PACT            = 17471,
    SPELL_DEATH_PACT_EFFECT     = 17472,

    SPELL_RAISE_DEAD1           = 17475,
    SPELL_RAISE_DEAD2           = 17476,
    SPELL_RAISE_DEAD3           = 17477,
    SPELL_RAISE_DEAD4           = 17478,
    SPELL_RAISE_DEAD5           = 17479,
    SPELL_RAISE_DEAD6           = 17480,
};

uint32 const RaiseDeadSpells[] =
{
    SPELL_RAISE_DEAD1,
    SPELL_RAISE_DEAD2,
    SPELL_RAISE_DEAD3,
    SPELL_RAISE_DEAD4,
    SPELL_RAISE_DEAD5,
    SPELL_RAISE_DEAD6
};

class boss_baron_rivendare : public CreatureScript
{
public:
    boss_baron_rivendare() : CreatureScript("boss_baron_rivendare") { }

    struct boss_baron_rivendareAI : public ScriptedAI
    {
        boss_baron_rivendareAI(Creature* creature) : ScriptedAI(creature), summons(creature)
        {
            Initialize();
            instance = me->GetInstanceScript();
        }

        void Initialize()
        {
            ShadowBolt_Timer = 5000;
            Cleave_Timer = 8000;
            MortalStrike_Timer = 12000;
            RaiseDead_Timer = 34000;
        }

        InstanceScript* instance;
        SummonList summons;

        uint32 ShadowBolt_Timer;
        uint32 Cleave_Timer;
        uint32 MortalStrike_Timer;
        uint32 RaiseDead_Timer;

        void Reset() override
        {
            Initialize();
            summons.DespawnAll();
            if (instance->GetData(TYPE_RAMSTEIN) == DONE)
                instance->SetData(TYPE_BARON, NOT_STARTED);
        }

        void AttackStart(Unit* who) override
        {
            //can't use entercombat(), boss' dmg aura sets near players in combat, before entering the room's door
            if (instance->GetData(TYPE_BARON) == NOT_STARTED)
                instance->SetData(TYPE_BARON, IN_PROGRESS);
            ScriptedAI::AttackStart(who);
        }

        void JustSummoned(Creature* summoned) override
        {
            summons.Summon(summoned);
            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                summoned->AI()->AttackStart(target);
        }

        void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
        {
            // Skeletons that are still alive sacrifice themselves to heal the Baron
            if (spell->Id == SPELL_DEATH_PACT)
                if (Creature* skeleton = target->ToCreature())
                    skeleton->CastSpell(skeleton, SPELL_DEATH_PACT_EFFECT, true);
        }

        void JustDied(Unit* /*killer*/) override
        {
            instance->SetData(TYPE_BARON, DONE);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            //ShadowBolt
            if (ShadowBolt_Timer <= diff)
            {
                if (SelectTarget(SELECT_TARGET_RANDOM, 0))
                    DoCastVictim(SPELL_SHADOWBOLT);

                ShadowBolt_Timer = 10000;
            } else ShadowBolt_Timer -= diff;

            //Cleave
            if (Cleave_Timer <= diff)
            {
                DoCastVictim(SPELL_CLEAVE);
                //13 seconds until we should cast this again
                Cleave_Timer = 7000 + (rand32() % 10000);
            } else Cleave_Timer -= diff;

            //MortalStrike
            if (MortalStrike_Timer <= diff)
            {
                DoCastVictim(SPELL_MORTALSTRIKE);
                MortalStrike_Timer = 10000 + (rand32() % 15000);
            } else MortalStrike_Timer -= diff;

            //RaiseDead
            if (RaiseDead_Timer <= diff)
            {
                DoCast(me, SPELL_RAISEDEAD, true);
                for (uint32 spellId : RaiseDeadSpells)
                    DoCast(me, spellId, true);

                //34 seconds until we should cast this again
                RaiseDead_Timer = 40000;
            } else RaiseDead_Timer -= diff;

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetStratholmeAI<boss_baron_rivendareAI>(creature);
    }
};
}

void AddSC_boss_baron_rivendare()
{
    using namespace Stratholme;
    using namespace Stratholme::BaronRivendare;
    new boss_baron_rivendare();
}
