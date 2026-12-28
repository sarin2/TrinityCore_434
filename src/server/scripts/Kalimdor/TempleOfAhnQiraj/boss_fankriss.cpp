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
SDName: Boss_Fankriss
SD%Complete: 100
SDComment: sound not implemented
SDCategory: Temple of Ahn'Qiraj
EndScriptData */

#include "ScriptMgr.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellMgr.h"
#include "temple_of_ahnqiraj.h"
#include "TemporarySummon.h"

namespace TempleOfAhnqiraj::Fankriss
{
#define SOUND_SENTENCE_YOU 8588
#define SOUND_SERVE_TO     8589
#define SOUND_LAWS         8590
#define SOUND_TRESPASS     8591
#define SOUND_WILL_BE      8592

enum Spells
{
    SPELL_MORTAL_WOUND      = 25646,

    // One of each for the three tunnels, all with fixed places
    SPELL_SUMMON_WORM_1     = 518,
    SPELL_SUMMON_WORM_2     = 25831,
    SPELL_SUMMON_WORM_3     = 25832,
    SPELL_ENTANGLE_1        = 720,
    SPELL_ENTANGLE_2        = 731,
    SPELL_ENTANGLE_3        = 1121
};

enum Creatures
{
    NPC_SPAWN_OF_FANKRISS   = 15630,
    NPC_VEKNISS_HATCHLING   = 15962
};

uint32 const SummonWormSpells[3] = { SPELL_SUMMON_WORM_1, SPELL_SUMMON_WORM_2, SPELL_SUMMON_WORM_3 };
uint32 const EntangleSpells[3] = { SPELL_ENTANGLE_1, SPELL_ENTANGLE_2, SPELL_ENTANGLE_3 };
float const HatchlingOffsets[4][2] = { { -3.0f, -3.0f }, { -3.0f, 3.0f }, { -5.0f, -5.0f }, { -5.0f, 5.0f } };
uint32 const MaxHatchlings = 30;

class boss_fankriss : public CreatureScript
{
public:
    boss_fankriss() : CreatureScript("boss_fankriss") { }

    struct boss_fankrissAI : public BossAI
    {
        boss_fankrissAI(Creature* creature) : BossAI(creature, DATA_FRANKRIS)
        {
            Initialize();
        }

        void Initialize()
        {
            MortalWound_Timer = urand(10000, 15000);
            SpawnHatchlings_Timer = urand(6000, 12000);
            SpawnSpawns_Timer = urand(15000, 45000);
        }

        uint32 MortalWound_Timer;
        uint32 SpawnHatchlings_Timer;
        uint32 SpawnSpawns_Timer;

        void Reset() override
        {
            Initialize();
            _Reset();
        }

        void JustSummoned(Creature* summon) override
        {
            BossAI::JustSummoned(summon);

            if (summon->GetEntry() == NPC_SPAWN_OF_FANKRISS)
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                    summon->AI()->AttackStart(target);
        }

        // Up to three players are drawn into the tunnels, one into each of them, where four hatchlings wait for everybody
        void SummonHatchlings()
        {
            uint32 hatchlings = 0;
            for (ObjectGuid const& guid : summons)
                if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                    if (summon->GetEntry() == NPC_VEKNISS_HATCHLING && summon->IsAlive())
                        ++hatchlings;

            std::list<Unit*> targets;
            SelectTargetList(targets, 3, SELECT_TARGET_RANDOM, 0, 0.0f, true);

            uint8 tunnel = urand(0, 2);
            for (Unit* target : targets)
            {
                uint32 const spellId = EntangleSpells[tunnel];
                tunnel = (tunnel + 1) % 3;

                DoCast(target, spellId, true);
                if (GetThreat(target))
                    ModifyThreatByPercent(target, -100);

                SpellTargetPosition const* place = sSpellMgr->GetSpellTargetPosition(spellId, EFFECT_0);
                if (!place)
                    continue;

                for (uint8 i = 0; i < 4 && hatchlings < MaxHatchlings; ++i, ++hatchlings)
                {
                    float const x = place->target_X + HatchlingOffsets[i][0];
                    float const y = place->target_Y + HatchlingOffsets[i][1];
                    float z = place->target_Z;
                    me->UpdateGroundPositionZ(x, y, z);
                    if (Creature* hatchling = me->SummonCreature(NPC_VEKNISS_HATCHLING, x, y, z, 0.0f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 15000))
                        hatchling->AI()->AttackStart(target);
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            //Return since we have no target
            if (!UpdateVictim())
                return;

            //MortalWound_Timer
            if (MortalWound_Timer <= diff)
            {
                DoCastVictim(SPELL_MORTAL_WOUND);
                MortalWound_Timer = urand(10000, 20000);
            } else MortalWound_Timer -= diff;

            //Summon 1-3 Spawns of Fankriss at random time.
            if (SpawnSpawns_Timer <= diff)
            {
                for (uint8 i = urand(1, 3); i > 0; --i)
                    DoCastSelf(SummonWormSpells[urand(0, 2)], true);
                SpawnSpawns_Timer = urand(30000, 60000);
            } else SpawnSpawns_Timer -= diff;

            // Not at the end of the battle, so that nobody has to come back for the loot
            if (HealthAbovePct(3))
            {
                if (SpawnHatchlings_Timer <= diff)
                {
                    SummonHatchlings();
                    SpawnHatchlings_Timer = urand(45000, 60000);
                } else SpawnHatchlings_Timer -= diff;
            }

            DoMeleeAttackIfReady();
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetAQ40AI<boss_fankrissAI>(creature);
    }
};
}

void AddSC_boss_fankriss()
{
    using namespace TempleOfAhnqiraj;
    using namespace TempleOfAhnqiraj::Fankriss;
    new boss_fankriss();
}
