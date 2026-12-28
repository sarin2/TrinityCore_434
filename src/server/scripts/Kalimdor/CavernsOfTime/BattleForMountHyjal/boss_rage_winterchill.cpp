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
#include "hyjal_trash.h"
#include "InstanceScript.h"
#include "ObjectAccessor.h"

namespace BattleForMountHyjal::RageWinterchill
{
using namespace BattleForMountHyjal::Trash;

enum Spells
{
    SPELL_FROST_ARMOR           = 31256,
    SPELL_DEATH_AND_DECAY       = 31258,
    SPELL_FROST_NOVA            = 31250,
    SPELL_ICEBOLT               = 31249,
    SPELL_BERSERK               = 26662
};

enum Texts
{
    SAY_ONDEATH                 = 0,
    SAY_ONSLAY                  = 1,
    SAY_DECAY                   = 2,
    SAY_NOVA                    = 3,
    SAY_ONAGGRO                 = 4
};

class boss_rage_winterchill : public CreatureScript
{
public:
    boss_rage_winterchill() : CreatureScript("boss_rage_winterchill") { }

    struct boss_rage_winterchillAI : public hyjal_trashAI
    {
        boss_rage_winterchillAI(Creature* creature) : hyjal_trashAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            damageTaken = 0;
            FrostArmorTimer = 37000;
            DecayTimer = urand(25000, 33000);
            NovaTimer = 15000;
            IceboltTimer = 7000;
            BerserkTimer = 600000;
        }

        uint32 FrostArmorTimer;
        uint32 DecayTimer;
        uint32 NovaTimer;
        uint32 IceboltTimer;
        uint32 BerserkTimer;
        void Reset() override
        {
            Initialize();

            ResetEncounter(DATA_RAGEWINTERCHILLEVENT);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            if (IsEvent)
                instance->SetData(DATA_RAGEWINTERCHILLEVENT, IN_PROGRESS);
            Talk(SAY_ONAGGRO);
        }

        void KilledUnit(Unit* /*victim*/) override
        {
            Talk(SAY_ONSLAY);
        }

        void WaypointReached(uint32 waypointId, uint32 /*pathId*/) override
        {
            if (waypointId == 7)
                AttackLeader();
        }

        void JustDied(Unit* killer) override
        {
            hyjal_trashAI::JustDied(killer);
            if (IsEvent)
                instance->SetData(DATA_RAGEWINTERCHILLEVENT, DONE);
            Talk(SAY_ONDEATH);
        }

        void UpdateAI(uint32 diff) override
        {
            hyjal_trashAI::UpdateAI(diff);

            //Return since we have no target
            if (!UpdateVictim())
                return;

            if (FrostArmorTimer <= diff)
            {
                if (DoCast(me, SPELL_FROST_ARMOR) == SPELL_CAST_OK)
                    FrostArmorTimer = 40000 + rand32() % 20000;
                else
                    FrostArmorTimer = 500;
            } else FrostArmorTimer -= diff;
            if (DecayTimer <= diff)
            {
                if (DoCastVictim(SPELL_DEATH_AND_DECAY) == SPELL_CAST_OK)
                {
                    DecayTimer = urand(33000, 50000);
                    Talk(SAY_DECAY);
                }
                else
                    DecayTimer = 500;
            } else DecayTimer -= diff;
            if (NovaTimer <= diff)
            {
                if (DoCastVictim(SPELL_FROST_NOVA) == SPELL_CAST_OK)
                {
                    NovaTimer = 30000 + rand32() % 15000;
                    Talk(SAY_NOVA);
                }
                else
                    NovaTimer = 500;
            } else NovaTimer -= diff;
            if (IceboltTimer <= diff)
            {
                Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40, true);
                if (target && DoCast(target, SPELL_ICEBOLT) == SPELL_CAST_OK)
                    IceboltTimer = urand(5000, 25000);
                else
                    IceboltTimer = 500;
            } else IceboltTimer -= diff;
            if (BerserkTimer <= diff)
            {
                DoCast(me, SPELL_BERSERK, true);
                BerserkTimer = 600000;
            } else BerserkTimer -= diff;

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetHyjalAI<boss_rage_winterchillAI>(creature);
    }
};
}

void AddSC_boss_rage_winterchill()
{
    using namespace BattleForMountHyjal;
    using namespace BattleForMountHyjal::RageWinterchill;
    new boss_rage_winterchill();
}
