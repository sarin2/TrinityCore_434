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
#include "Creature.h"
#include "MotionMaster.h"
#include "PathGenerator.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "the_underbog.h"

namespace TheUnderbog::Hungarfen
{
enum Spells
{
    SPELL_FOUL_SPORES           = 31673,
    SPELL_ACID_GEYSER           = 38739,

    SPELL_SPORE_CLOUD           = 34168,
    SPELL_PUTRID_MUSHROOM       = 31690,
    SPELL_GROW                  = 31698
};

enum HungarfenCreatures
{
    NPC_UNDERBOG_MUSHROOM       = 17990
};

enum HungarfenEvents
{
    EVENT_MUSHROOM              = 1,
    EVENT_MUSHROOM_BURST,
    EVENT_ACID_GEYSER
};

enum HungarfenMisc
{
    MODEL_INVISIBLE             = 11686,

    MUSHROOMS_PER_BURST         = 6,
    MAX_MUSHROOMS               = 20    // growing mushrooms and clouds together
};

class boss_hungarfen : public CreatureScript
{
public:
    boss_hungarfen() : CreatureScript("boss_hungarfen") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetTheUnderbogAI<boss_hungarfenAI>(creature);
    }

    struct boss_hungarfenAI : public ScriptedAI
    {
        boss_hungarfenAI(Creature* creature) : ScriptedAI(creature), _summons(creature), _foulSpores(false), _burstMushrooms(0) { }

        void Reset() override
        {
            _events.Reset();
            _summons.DespawnAll();
            _foulSpores = false;
            _burstMushrooms = 0;
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            _events.ScheduleEvent(EVENT_MUSHROOM, 2s, 3s);
            _events.ScheduleEvent(EVENT_ACID_GEYSER, 10s);

            // In heroic mode bursts of mushrooms come in addition to the normal rate. The rhythm of the bursts is an estimate
            if (IsHeroic())
                _events.ScheduleEvent(EVENT_MUSHROOM_BURST, 9s, 11s);
        }

        void JustSummoned(Creature* summon) override
        {
            _summons.Summon(summon);
        }

        void SummonedCreatureDespawn(Creature* summon) override
        {
            _summons.Despawn(summon);
        }

        void JustDied(Unit* /*killer*/) override
        {
            _summons.DespawnAll();
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (!_foulSpores && !HealthAbovePct(20))
            {
                DoCast(me, SPELL_FOUL_SPORES);
                _foulSpores = true;
            }

            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_MUSHROOM:
                        SummonMushroom();
                        _events.Repeat(10s);
                        break;
                    case EVENT_MUSHROOM_BURST:
                        SummonMushroom();
                        if (++_burstMushrooms < MUSHROOMS_PER_BURST)
                            _events.Repeat(1500ms, 2s);
                        else
                        {
                            _burstMushrooms = 0;
                            _events.Repeat(30s, 40s);
                        }
                        break;
                    case EVENT_ACID_GEYSER:
                        if (me->HasUnitState(UNIT_STATE_CASTING))
                        {
                            _events.Repeat(1s);
                            break;
                        }

                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                            DoCast(target, SPELL_ACID_GEYSER);
                        _events.Repeat(10s, 17500ms);
                        break;
                    default:
                        break;
                }
            }

            DoMeleeAttackIfReady();
        }

    private:
        void SummonMushroom()
        {
            if (_summons.size() >= MAX_MUSHROOMS)
                return;

            Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0);
            Position pos = target ? target->GetPosition() : me->GetPosition();
            pos.m_positionX += frand(0.0f, 7.0f);
            pos.m_positionY += frand(0.0f, 7.0f);
            me->SummonCreature(NPC_UNDERBOG_MUSHROOM, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), frand(0.0f, 2.0f * float(M_PI)), TEMPSUMMON_TIMED_DESPAWN, 41 * IN_MILLISECONDS);
        }

        EventMap _events;
        SummonList _summons;
        bool _foulSpores;
        uint8 _burstMushrooms;
    };
};

class npc_underbog_mushroom : public CreatureScript
{
public:
    npc_underbog_mushroom() : CreatureScript("npc_underbog_mushroom") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetTheUnderbogAI<npc_underbog_mushroomAI>(creature);
    }

    struct npc_underbog_mushroomAI : public ScriptedAI
    {
        npc_underbog_mushroomAI(Creature* creature) : ScriptedAI(creature), _growTimer(0), _explosionTimer(20 * IN_MILLISECONDS) { }

        void Reset() override
        {
            DoCast(me, SPELL_PUTRID_MUSHROOM, true);
        }

        void MoveInLineOfSight(Unit* /*who*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterEvadeMode(EvadeReason /*why*/) override { }

        void JustDied(Unit* /*killer*/) override
        {
            _explosionTimer = 0; // The AI of a corpse is still updated while the creature is engaged
        }

        // Grows for 20 seconds, then it bursts into a cloud which stays for another 20 seconds
        void UpdateAI(uint32 diff) override
        {
            if (!_explosionTimer)
                return;

            if (_explosionTimer <= diff)
            {
                _explosionTimer = 0;
                DoCast(me, SPELL_SPORE_CLOUD, true);
                me->RemoveAurasDueToSpell(SPELL_GROW);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                me->SetDisplayId(MODEL_INVISIBLE);
                return;
            }

            _explosionTimer -= diff;

            if (_growTimer <= diff)
            {
                DoCast(me, SPELL_GROW);
                _growTimer = 3 * IN_MILLISECONDS;
            }
            else
                _growTimer -= diff;
        }

    private:
        uint32 _growTimer;
        uint32 _explosionTimer;
    };
};

// 34168 - Spore Cloud
class spell_hungarfen_spore_cloud : public AuraScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_0].TriggerSpell });
    }

    // The poison is an area spell of its caster. Cast by every unit in the cloud it hit the players several times, and also Hungarfen and the other mushrooms
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Unit* caster = GetCaster())
            if (GetTarget()->GetCharmerOrOwnerPlayerOrPlayerItself())
                caster->AddAura(aurEff->GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, GetTarget());
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_hungarfen_spore_cloud::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

enum UnderbogShambler
{
    SPELL_SNEEZE    = 31428
};

// 31427 - Allergies (Underbog Shambler)
class spell_underbog_allergies : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SNEEZE });
    }

    // "Causes sneezing and periodically stuns". The client data has no interval, 10 to 30 seconds is an estimate.
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = irand(10 * IN_MILLISECONDS, 30 * IN_MILLISECONDS);
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        GetTarget()->CastSpell(GetTarget(), SPELL_SNEEZE, aurEff);
    }

    void Register() override
    {
        DoEffectCalcPeriodic.Register(&spell_underbog_allergies::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic.Register(&spell_underbog_allergies::HandlePeriodic, EFFECT_0, SPELL_AURA_DUMMY);
    }
};

enum SwamplordMuselek
{
    POINT_MUSELEK_SHOOT = 1
};

// 31946 - Throw Freezing Trap (Swamplord Musel'ek)
class spell_muselek_throw_freezing_trap : public SpellScript
{
    // He runs away from an enemy next to him and shoots until he is reached again (SmartAI). The distance is an estimate.
    void HandleRunAway()
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster)
            return;

        Unit* victim = caster->GetVictim();
        if (!victim || !caster->IsWithinDistInMap(victim, 5.0f))
            return;

        // Prefer the direction away from the enemy, the walls near his place often leave only another one
        float const away = victim->GetRelativeAngle(caster);
        for (uint8 i = 0; i < 12; ++i)
        {
            float const offset = float(M_PI) / 6.0f * float((i + 1) / 2) * (i % 2 ? 1.0f : -1.0f);
            Position const pos = victim->GetFirstCollisionPosition(17.0f, away + offset);
            if (victim->GetExactDist(pos) < 12.0f || !victim->IsWithinLOS(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ() + 2.0f))
                continue;

            PathGenerator path(caster);
            if (!path.CalculatePath(pos) || (path.GetPathType() & ~PATHFIND_FARFROMPOLY_START) != PATHFIND_NORMAL)
                continue;

            caster->GetMotionMaster()->MovePoint(POINT_MUSELEK_SHOOT, pos);
            break;
        }
    }

    void Register() override
    {
        AfterCast.Register(&spell_muselek_throw_freezing_trap::HandleRunAway);
    }
};
}

void AddSC_boss_hungarfen()
{
    using namespace TheUnderbog;
    using namespace TheUnderbog::Hungarfen;
    new boss_hungarfen();
    new npc_underbog_mushroom();
    RegisterSpellScript(spell_hungarfen_spore_cloud);
    RegisterSpellScript(spell_underbog_allergies);
    RegisterSpellScript(spell_muselek_throw_freezing_trap);
}
