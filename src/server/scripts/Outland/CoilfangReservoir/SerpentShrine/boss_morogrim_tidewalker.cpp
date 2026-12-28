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
SDName: Boss_Morogrim_Tidewalker
SD%Complete: 90
SDComment: Water globules don't explode properly, remove hacks
SDCategory: Coilfang Resevoir, Serpent Shrine Cavern
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ScriptedCreature.h"
#include "serpent_shrine.h"
#include "SpellHistory.h"
#include "SpellMgr.h"
#include "TemporarySummon.h"

namespace SerpentShrine::MorogrimTidewalker
{
enum Yells
{
    // Yell
    SAY_AGGRO                       = 0,
    SAY_SUMMON                      = 1,
    SAY_SUMMON_BUBL                 = 2,
    SAY_SLAY                        = 3,
    SAY_DEATH                       = 4,
    // Emotes
    EMOTE_WATERY_GRAVE              = 5,
    EMOTE_EARTHQUAKE                = 6,
    EMOTE_WATERY_GLOBULES           = 7
};

enum Spells
{
    SPELL_TIDAL_WAVE                = 37730,
    SPELL_WATERY_GRAVE              = 38049,
    SPELL_EARTHQUAKE                = 37764,
    SPELL_WATERY_GRAVE_EXPLOSION    = 37852,

    SPELL_WATERY_GRAVE_1            = 38023,
    SPELL_WATERY_GRAVE_2            = 38024,
    SPELL_WATERY_GRAVE_3            = 38025,
    SPELL_WATERY_GRAVE_4            = 37850,

    SPELL_SUMMON_WATER_GLOBULE_1    = 37854,
    SPELL_SUMMON_WATER_GLOBULE_2    = 37858,
    SPELL_SUMMON_WATER_GLOBULE_3    = 37860,
    SPELL_SUMMON_WATER_GLOBULE_4    = 37861,

    // Water Globule
    SPELL_GLOBULE_EXPLOSION         = 37871
};

enum Creatures
{
    // Creatures
    NPC_WATER_GLOBULE               = 21913,
    NPC_TIDEWALKER_LURKER           = 21920
};

// at most three waves can be alive at the same time
size_t const MAX_MURLOCS = 36;

// six at each of the two entrances
Position const MurlocPos[12] =
{
      {424.36f, -715.4f,  -7.14f,  0.124f},
      {425.13f, -719.3f,  -7.14f,  0.124f},
      {425.05f, -724.23f, -7.14f,  0.124f},
      {424.91f, -728.68f, -7.14f,  0.124f},
      {424.84f, -732.18f, -7.14f,  0.124f},
      {424.6f,  -735.8f,  -7.14f,  0.124f},
      {321.05f, -734.2f,  -13.15f, 0.124f},
      {321.05f, -729.4f,  -13.15f, 0.124f},
      {321.05f, -724.03f, -13.15f, 0.124f},
      {321.05f, -718.73f, -13.15f, 0.124f},
      {321.05f, -714.24f, -13.15f, 0.124f},
      {321.05f, -709.5f,  -13.15f, 0.124f}
};

//Morogrim Tidewalker AI
class boss_morogrim_tidewalker : public CreatureScript
{
public:
    boss_morogrim_tidewalker() : CreatureScript("boss_morogrim_tidewalker") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSerpentshrineCavernAI<boss_morogrim_tidewalkerAI>(creature);
    }

    struct boss_morogrim_tidewalkerAI : public ScriptedAI
    {
        boss_morogrim_tidewalkerAI(Creature* creature) : ScriptedAI(creature), summons(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            TidalWave_Timer = 10000;
            WateryGrave_Timer = urand(20000, 24000);
            Earthquake_Timer = urand(40000, 42000);
            WateryGlobules_Timer = 0;
            globulespell[0] = SPELL_SUMMON_WATER_GLOBULE_1;
            globulespell[1] = SPELL_SUMMON_WATER_GLOBULE_2;
            globulespell[2] = SPELL_SUMMON_WATER_GLOBULE_3;
            globulespell[3] = SPELL_SUMMON_WATER_GLOBULE_4;

            Phase2 = false;
        }

        InstanceScript* instance;

        uint32 TidalWave_Timer;
        uint32 WateryGrave_Timer;
        uint32 Earthquake_Timer;
        uint32 WateryGlobules_Timer;
        uint32 globulespell[4];

        bool Phase2;

        SummonList summons;

        void Reset() override
        {
            Initialize();
            summons.DespawnAll();

            instance->SetData(DATA_MOROGRIMTIDEWALKEREVENT, NOT_STARTED);
        }

        void StartEvent()
        {
            Talk(SAY_AGGRO);

            instance->SetData(DATA_MOROGRIMTIDEWALKEREVENT, IN_PROGRESS);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->GetTypeId() == TYPEID_PLAYER)
                Talk(SAY_SLAY);
        }

        void JustSummoned(Creature* summon) override
        {
            summons.Summon(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            summons.Despawn(summon);
        }

        void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
        {
            summons.Despawn(summon);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(SAY_DEATH);

            instance->SetData(DATA_MOROGRIMTIDEWALKEREVENT, DONE);
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            StartEvent();
        }

        void ApplyWateryGrave(Unit* player, uint8 i)
        {
            switch (i)
            {
            // the spells only hit enemies of the caster
            case 0: DoCast(player, SPELL_WATERY_GRAVE_1, true); break;
            case 1: DoCast(player, SPELL_WATERY_GRAVE_2, true); break;
            case 2: DoCast(player, SPELL_WATERY_GRAVE_3, true); break;
            case 3: DoCast(player, SPELL_WATERY_GRAVE_4, true); break;
            }
        }

        // Earthquake and Tidal Wave share a cooldown, the later one has to wait
        bool CanCast(uint32 spellId) const
        {
            return !me->HasUnitState(UNIT_STATE_CASTING) && me->GetSpellHistory()->IsReady(sSpellMgr->AssertSpellInfo(spellId));
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            //Earthquake_Timer
            if (Earthquake_Timer > diff)
                Earthquake_Timer -= diff;
            else if (CanCast(SPELL_EARTHQUAKE))
            {
                // the earthquake calls the murlocs at once
                DoCastVictim(SPELL_EARTHQUAKE);
                Talk(EMOTE_EARTHQUAKE);
                Talk(SAY_SUMMON);

                for (Position const& pos : MurlocPos)
                {
                    if (summons.size() >= MAX_MURLOCS)
                        break;

                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        if (Creature* Murloc = me->SummonCreature(NPC_TIDEWALKER_LURKER, pos, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 10000))
                            Murloc->AI()->AttackStart(target);
                }
                Earthquake_Timer = urand(50000, 55000);
            }

            //TidalWave_Timer
            if (TidalWave_Timer > diff)
                TidalWave_Timer -= diff;
            else if (CanCast(SPELL_TIDAL_WAVE))
            {
                DoCastVictim(SPELL_TIDAL_WAVE);
                TidalWave_Timer = 20000;
            }

            if (!Phase2)
            {
                //WateryGrave_Timer
                if (WateryGrave_Timer <= diff)
                {
                    //Teleport 4 players under the waterfalls
                    std::list<Unit*> targets;
                    SelectTargetList(targets, 4, SELECT_TARGET_RANDOM, 1, 50.0f, true);    //target players only
                    uint8 i = 0;
                    for (Unit* target : targets)
                        ApplyWateryGrave(target, i++);

                    Talk(EMOTE_WATERY_GRAVE);
                    WateryGrave_Timer = urand(30000, 45000);
                } else WateryGrave_Timer -= diff;

                //Start Phase2
                if (HealthBelowPct(25))
                    Phase2 = true;
            }
            else
            {
                //WateryGlobules_Timer
                if (WateryGlobules_Timer <= diff)
                {
                    std::list<Unit*> targets;
                    SelectTargetList(targets, 1, SELECT_TARGET_RANDOM, 0, 50.0f, true);
                    if (!targets.empty())
                        for (uint32 spellId : globulespell)  //one unit can't cast more than one spell per update, so a player has to cast for us
                            targets.front()->CastSpell(targets.front(), spellId, true);
                    Talk(EMOTE_WATERY_GLOBULES);
                    Talk(SAY_SUMMON_BUBL);
                    WateryGlobules_Timer = 25000;
                } else WateryGlobules_Timer -= diff;
            }

            DoMeleeAttackIfReady();
        }
    };

};

class npc_water_globule : public CreatureScript
{
public:
    npc_water_globule() : CreatureScript("npc_water_globule") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSerpentshrineCavernAI<npc_water_globuleAI>(creature);
    }

    struct npc_water_globuleAI : public ScriptedAI
    {
        npc_water_globuleAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            Check_Timer = 1000;
        }

        uint32 Check_Timer;

        void Reset() override
        {
            Initialize();

            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetFaction(FACTION_MONSTER);
        }

        void JustEngagedWith(Unit* /*who*/) override { }

        void MoveInLineOfSight(Unit* who) override

        {
            if (!who || me->GetVictim())
                return;

            if (me->CanCreatureAttack(who))
            {
                //no attack radius check - it attacks the first target that moves in his los
                //who->RemoveSpellsCausingAura(SPELL_AURA_MOD_STEALTH);
                AttackStart(who);
            }
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            if (Check_Timer <= diff)
            {
                if (me->IsWithinDistInMap(me->GetVictim(), 5))
                {
                    DoCastVictim(SPELL_GLOBULE_EXPLOSION);

                    //despawn
                    me->DespawnOrUnsummon();
                    return;
                }
                Check_Timer = 500;
            } else Check_Timer -= diff;

            //do NOT deal any melee damage to the target.
        }
    };

};
}

void AddSC_boss_morogrim_tidewalker()
{
    using namespace SerpentShrine;
    using namespace SerpentShrine::MorogrimTidewalker;
    new boss_morogrim_tidewalker();
    new npc_water_globule();
}
