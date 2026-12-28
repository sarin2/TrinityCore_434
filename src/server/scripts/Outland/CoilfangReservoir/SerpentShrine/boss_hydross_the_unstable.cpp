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
SDName: Boss_Hydross_The_Unstable
SD%Complete: 90
SDComment: Some details and adjustments left to do, probably nothing major. Spawns may be spawned in different way/location.
SDCategory: Coilfang Resevoir, Serpent Shrine Cavern
EndScriptData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "serpent_shrine.h"
#include "TemporarySummon.h"

namespace SerpentShrine::HydrossTheUnstable
{
enum HydrossTheUnstable
{
    SAY_AGGRO                   = 0,
    SAY_SWITCH_TO_CLEAN         = 1,
    SAY_CLEAN_SLAY              = 2,
    SAY_CLEAN_DEATH             = 3,
    SAY_SWITCH_TO_CORRUPT       = 4,
    SAY_CORRUPT_SLAY            = 5,
    SAY_CORRUPT_DEATH           = 6,

    SWITCH_RADIUS               = 18,

    MODEL_CORRUPT               = 20609,
    MODEL_CLEAN                 = 20162,

    SPELL_WATER_TOMB            = 38235,
    SPELL_MARK_OF_HYDROSS1      = 38215,
    SPELL_MARK_OF_HYDROSS2      = 38216,
    SPELL_MARK_OF_HYDROSS3      = 38217,
    SPELL_MARK_OF_HYDROSS4      = 38218,
    SPELL_MARK_OF_HYDROSS5      = 38231,
    SPELL_MARK_OF_HYDROSS6      = 40584,
    SPELL_MARK_OF_CORRUPTION1   = 38219,
    SPELL_MARK_OF_CORRUPTION2   = 38220,
    SPELL_MARK_OF_CORRUPTION3   = 38221,
    SPELL_MARK_OF_CORRUPTION4   = 38222,
    SPELL_MARK_OF_CORRUPTION5   = 38230,
    SPELL_MARK_OF_CORRUPTION6   = 40583,
    SPELL_VILE_SLUDGE           = 38246,
    SPELL_ENRAGE                = 27680,                   //this spell need verification
    SPELL_SUMMON_WATER_ELEMENT  = 36459,
    SPELL_PURIFY_ELEMENTAL      = 36461,
    SPELL_ELEMENTAL_SPAWNIN     = 25035,
    SPELL_BLUE_BEAM             = 40227,                   //channeled Hydross Beam Helper (not in use yet)

    ENTRY_PURE_SPAWN            = 22035,
    ENTRY_TAINTED_SPAWN         = 22036,
    ENTRY_BEAM_DUMMY            = 21934,
    NPC_TAINTED_ELEMENTAL       = 21253,
    NPC_PURIFIED_ELEMENTAL      = 21260,

    // Way of the elementals past Hydross
    PATH_WATER_ELEMENTAL        = NPC_TAINTED_ELEMENTAL * 100,
    NODE_IN_FRONT_OF_HYDROSS    = 5,
    NODE_END_OF_WAY             = 11
};


#define HYDROSS_X                   -239.439f
#define HYDROSS_Y                   -363.481f

// The four elementals of a form appear around him
static constexpr float SpawnDistance = 13.3f;
static constexpr float SpawnAngles[] = { 5.264f, 2.123f, 3.501f, 0.36f };

// Limit for a raid that never kills them
static constexpr uint8 MaxSpawns = 20;

// Until the fight begins a tainted elemental comes every 13 seconds and is purified by him
static constexpr uint32 PurificationInterval = 13000;
static constexpr uint8 MaxPassingElementals = 10;

class boss_hydross_the_unstable : public CreatureScript
{
public:
    boss_hydross_the_unstable() : CreatureScript("boss_hydross_the_unstable") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetSerpentshrineCavernAI<boss_hydross_the_unstableAI>(creature);
    }

    struct boss_hydross_the_unstableAI : public ScriptedAI
    {
        boss_hydross_the_unstableAI(Creature* creature) : ScriptedAI(creature), Summons(me), PassingElementals(me)
        {
            Purification_Timer = 1000;
            Initialize();
            instance = creature->GetInstanceScript();
        }

        void Initialize()
        {
            beams[0].Clear();
            beams[1].Clear();
            PosCheck_Timer = 2500;
            MarkOfHydross_Timer = 15000;
            MarkOfCorruption_Timer = 15000;
            WaterTomb_Timer = urand(10000, 13000);
            VileSludge_Timer = 7000;
            MarkOfHydross_Count = 0;
            MarkOfCorruption_Count = 0;
            EnrageTimer = 600000;

            CorruptedForm = false;
            beam = false;
        }

        InstanceScript* instance;

        ObjectGuid beams[2];
        uint32 PosCheck_Timer;
        uint32 MarkOfHydross_Timer;
        uint32 MarkOfCorruption_Timer;
        uint32 WaterTomb_Timer;
        uint32 VileSludge_Timer;
        uint32 MarkOfHydross_Count;
        uint32 MarkOfCorruption_Count;
        uint32 EnrageTimer;
        bool CorruptedForm;
        bool beam;
        SummonList Summons;
        SummonList PassingElementals;
        uint32 Purification_Timer;

        void Reset() override
        {
            DeSummonBeams();
            Initialize();

            me->SetMeleeDamageSchool(SPELL_SCHOOL_FROST);
            me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_FROST, true);
            me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_NATURE, false);

            me->SetDisplayId(MODEL_CLEAN);

            instance->SetData(DATA_HYDROSSTHEUNSTABLEEVENT, NOT_STARTED);
            Summons.DespawnAll();
        }

        void SummonBeams()
        {
            Creature* beamer = me->SummonCreature(ENTRY_BEAM_DUMMY, -258.333f, -356.34f, 22.0499f, 5.90835f, TEMPSUMMON_CORPSE_DESPAWN, 0);
            if (beamer)
            {
                beamer->CastSpell(me, SPELL_BLUE_BEAM, true);
                beamer->SetDisplayId(11686);  //invisible
                beamer->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                beams[0] = beamer->GetGUID();
            }
            beamer = me->SummonCreature(ENTRY_BEAM_DUMMY, -219.918f, -371.308f, 22.0042f, 2.73072f, TEMPSUMMON_CORPSE_DESPAWN, 0);
            if (beamer)
            {
                beamer->CastSpell(me, SPELL_BLUE_BEAM, true);
                beamer->SetDisplayId(11686);  //invisible
                beamer->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                beams[1] = beamer->GetGUID();
            }
        }
        void DeSummonBeams()
        {
            for (uint8 i = 0; i < 2; ++i)
            {
                if (Creature* mob = ObjectAccessor::GetCreature(*me, beams[i]))
                    mob->DespawnOrUnsummon();
            }
        }
        void JustEngagedWith(Unit* /*who*/) override
        {
            Talk(SAY_AGGRO);

            instance->SetData(DATA_HYDROSSTHEUNSTABLEEVENT, IN_PROGRESS);
        }

        void KilledUnit(Unit* victim) override
        {
            if (victim->IsPlayer())
                Talk(CorruptedForm ? SAY_CORRUPT_SLAY : SAY_CLEAN_SLAY);
        }

        void SpawnElementals(uint32 entry)
        {
            for (float angle : SpawnAngles)
                if (Summons.size() < MaxSpawns)
                    me->SummonCreature(entry, me->GetFirstCollisionPosition(SpawnDistance, angle - me->GetOrientation()), TEMPSUMMON_CORPSE_DESPAWN);
        }

        void JustSummoned(Creature* summoned) override
        {
            if (summoned->GetEntry() == ENTRY_PURE_SPAWN)
            {
                summoned->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_FROST, true);
                summoned->CastSpell(summoned, SPELL_ELEMENTAL_SPAWNIN, true);
                Summons.Summon(summoned);
            }
            if (summoned->GetEntry() == ENTRY_TAINTED_SPAWN)
            {
                summoned->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_NATURE, true);
                summoned->CastSpell(summoned, SPELL_ELEMENTAL_SPAWNIN, true);
                Summons.Summon(summoned);
            }

            if (summoned->GetEntry() == NPC_TAINTED_ELEMENTAL)
            {
                PassingElementals.Summon(summoned);
                summoned->GetMotionMaster()->MovePath(PATH_WATER_ELEMENTAL, false);
            }

            // they run at the raid at once
            if (summoned->GetEntry() == ENTRY_PURE_SPAWN || summoned->GetEntry() == ENTRY_TAINTED_SPAWN)
            {
                summoned->AI()->DoZoneInCombat();
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                    summoned->AI()->AttackStart(target);
            }
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            Summons.Despawn(summon);
            PassingElementals.Despawn(summon);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(CorruptedForm ? SAY_CORRUPT_DEATH : SAY_CLEAN_DEATH);

            instance->SetData(DATA_HYDROSSTHEUNSTABLEEVENT, DONE);
            Summons.DespawnAll();
        }

        void UpdateAI(uint32 diff) override
        {
            // the beams would be lost on his way home
            if (!beam && !me->IsInEvadeMode())
            {
                SummonBeams();
                beam = true;
            }
            //Return since we have no target
            if (!UpdateVictim())
            {
                if (Purification_Timer <= diff)
                {
                    if (!me->IsInEvadeMode() && PassingElementals.size() < MaxPassingElementals)
                        DoCastSelf(SPELL_SUMMON_WATER_ELEMENT, true);

                    Purification_Timer = PurificationInterval;
                } else Purification_Timer -= diff;

                return;
            }

            // corrupted form
            if (CorruptedForm)
            {
                //MarkOfCorruption_Timer
                if (MarkOfCorruption_Timer <= diff)
                {
                    if (MarkOfCorruption_Count <= 5)
                    {
                        uint32 mark_spell = 0;

                        switch (MarkOfCorruption_Count)
                        {
                            case 0:
                                mark_spell = SPELL_MARK_OF_CORRUPTION1;
                                break;

                            case 1:
                                mark_spell = SPELL_MARK_OF_CORRUPTION2;
                                break;

                            case 2:
                                mark_spell = SPELL_MARK_OF_CORRUPTION3;
                                break;

                            case 3:
                                mark_spell = SPELL_MARK_OF_CORRUPTION4;
                                break;

                            case 4:
                                mark_spell = SPELL_MARK_OF_CORRUPTION5;
                                break;

                            case 5:
                                mark_spell = SPELL_MARK_OF_CORRUPTION6;
                                break;
                        }

                        DoCastVictim(mark_spell);

                        if (MarkOfCorruption_Count < 5)
                            ++MarkOfCorruption_Count;
                    }

                    MarkOfCorruption_Timer = 15000;
                } else MarkOfCorruption_Timer -= diff;

                //VileSludge_Timer
                if (VileSludge_Timer <= diff)
                {
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                        DoCast(target, SPELL_VILE_SLUDGE);

                    VileSludge_Timer = 15000;
                } else VileSludge_Timer -= diff;

                //PosCheck_Timer
                if (PosCheck_Timer <= diff)
                {
                    if (me->IsWithinDist2d(HYDROSS_X, HYDROSS_Y, SWITCH_RADIUS))
                    {
                        // switch to clean form
                        me->SetDisplayId(MODEL_CLEAN);
                        CorruptedForm = false;
                        MarkOfHydross_Count = 0;
                        MarkOfHydross_Timer = 15000;
                        WaterTomb_Timer = urand(10000, 13000);

                        Talk(SAY_SWITCH_TO_CLEAN);
                        ResetThreatList();
                        SummonBeams();

                        // spawn 4 adds
                        SpawnElementals(ENTRY_PURE_SPAWN);

                        me->SetMeleeDamageSchool(SPELL_SCHOOL_FROST);
                        me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_FROST, true);
                        me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_NATURE, false);
                    }

                    PosCheck_Timer = 2500;
                } else PosCheck_Timer -=diff;
            }
            // clean form
            else
            {
                //MarkOfHydross_Timer
                if (MarkOfHydross_Timer <= diff)
                {
                    if (MarkOfHydross_Count <= 5)
                    {
                        uint32 mark_spell = 0;

                        switch (MarkOfHydross_Count)
                        {
                            case 0:
                                mark_spell = SPELL_MARK_OF_HYDROSS1;
                                break;

                            case 1:
                                mark_spell = SPELL_MARK_OF_HYDROSS2;
                                break;

                            case 2:
                                mark_spell = SPELL_MARK_OF_HYDROSS3;
                                break;

                            case 3:
                                mark_spell = SPELL_MARK_OF_HYDROSS4;
                                break;

                            case 4:
                                mark_spell = SPELL_MARK_OF_HYDROSS5;
                                break;

                            case 5:
                                mark_spell = SPELL_MARK_OF_HYDROSS6;
                                break;
                        }

                        DoCastVictim(mark_spell);

                        if (MarkOfHydross_Count < 5)
                            ++MarkOfHydross_Count;
                    }

                    MarkOfHydross_Timer = 15000;
                } else MarkOfHydross_Timer -= diff;

                //WaterTomb_Timer
                if (WaterTomb_Timer <= diff)
                {
                    Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100, true);
                    if (target)
                        DoCast(target, SPELL_WATER_TOMB);

                    WaterTomb_Timer = urand(8500, 12000);
                } else WaterTomb_Timer -= diff;

                //PosCheck_Timer
                if (PosCheck_Timer <= diff)
                {
                    if (!me->IsWithinDist2d(HYDROSS_X, HYDROSS_Y, SWITCH_RADIUS))
                    {
                        // switch to corrupted form
                        me->SetDisplayId(MODEL_CORRUPT);
                        MarkOfCorruption_Count = 0;
                        MarkOfCorruption_Timer = 15000;
                        VileSludge_Timer = 7000;
                        CorruptedForm = true;

                        Talk(SAY_SWITCH_TO_CORRUPT);
                        ResetThreatList();
                        DeSummonBeams();

                        // spawn 4 adds
                        SpawnElementals(ENTRY_TAINTED_SPAWN);

                        me->SetMeleeDamageSchool(SPELL_SCHOOL_NATURE);
                        me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_NATURE, true);
                        me->ApplySpellImmune(0, IMMUNITY_SCHOOL, SPELL_SCHOOL_MASK_FROST, false);
                    }

                    PosCheck_Timer = 2500;
                } else PosCheck_Timer -=diff;
            }

            //EnrageTimer
            if (EnrageTimer <= diff)
            {
                DoCast(me, SPELL_ENRAGE);
                EnrageTimer = 60000;
            } else EnrageTimer -= diff;

            DoMeleeAttackIfReady();
        }
    };
};

// 21253 - Tainted Water Elemental
struct npc_tainted_water_elemental : public ScriptedAI
{
    npc_tainted_water_elemental(Creature* creature) : ScriptedAI(creature) { }

    void WaypointReached(uint32 nodeId, uint32 pathId) override
    {
        if (pathId != PATH_WATER_ELEMENTAL)
            return;

        switch (nodeId)
        {
            case NODE_IN_FRONT_OF_HYDROSS:
                if (TempSummon* summon = me->ToTempSummon())
                    if (Creature* hydross = summon->GetSummonerCreatureBase())
                        if (hydross->IsAlive() && !hydross->IsInCombat())
                            hydross->CastSpell(me, SPELL_PURIFY_ELEMENTAL, true);
                break;
            case NODE_END_OF_WAY:
                me->DespawnOrUnsummon(1s);
                break;
            default:
                break;
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_PURIFY_ELEMENTAL && me->GetEntry() == NPC_TAINTED_ELEMENTAL)
            me->UpdateEntry(NPC_PURIFIED_ELEMENTAL);
    }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(1min);
    }
};
}

void AddSC_boss_hydross_the_unstable()
{
    using namespace SerpentShrine;
    using namespace SerpentShrine::HydrossTheUnstable;
    new boss_hydross_the_unstable();
    RegisterCreatureAIWithFactory(npc_tainted_water_elemental, GetSerpentshrineCavernAI);
}
