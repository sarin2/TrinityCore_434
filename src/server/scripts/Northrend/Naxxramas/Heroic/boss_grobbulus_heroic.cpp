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
#include "InstanceScript.h"
#include "naxxramas_heroic.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::Grobbulus
{
enum Spells
{
    // Grobbulus
    SPELL_POISON_CLOUD              = 130524,
    SPELL_MUTATING_INJECTION        = 130530,
    SPELL_MUTAGEN_EXPLOSION         = 130532,
    SPELL_MUTAGEN_EXPLOSION_WEAK    = 130534,
    SPELL_SLIME_SPRAY               = 130536,
    SPELL_SLIME_STREAM              = 130538,
    SPELL_BERSERK                   = 26662,

    // Poison Cloud
    SPELL_POISON                    = 130526
};

enum Events
{
    EVENT_POISON_CLOUD              = 1,
    EVENT_MUTATING_INJECTION,
    EVENT_SLIME_SPRAY,
    EVENT_SLIME_SPRAY_CAST,
    EVENT_SLIME_STREAM,
    EVENT_BERSERK
};

enum Texts
{
    EMOTE_SLIME_SPRAY               = 0,
    EMOTE_MUTATING_INJECTION        = 1
};

struct boss_grobbulus_heroic : public BossAI
{
    boss_grobbulus_heroic(Creature* creature) : BossAI(creature, BOSS_GROBBULUS) { }

    void Reset() override
    {
        _Reset();
        RemoveInjections();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        events.ScheduleEvent(EVENT_POISON_CLOUD, 15s);
        events.ScheduleEvent(EVENT_MUTATING_INJECTION, 12s);
        events.ScheduleEvent(EVENT_SLIME_SPRAY, 25s);
        events.ScheduleEvent(EVENT_BERSERK, 12min);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        RemoveInjections();
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (!target->IsPlayer() || spell->Id != sSpellMgr->GetSpellIdForDifficulty(SPELL_SLIME_SPRAY, me))
            return;

        if (Creature* slime = me->SummonCreature(NPC_H_FALLOUT_SLIME, *target, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5000))
            slime->AI()->AttackStart(target->ToUnit());
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        // The stream only starts when his target stays out of reach, also behind a pillar
        if (me->IsWithinMeleeRange(me->GetVictim()) && me->IsWithinLOSInMap(me->GetVictim()))
            events.RescheduleEvent(EVENT_SLIME_STREAM, 5s);

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_POISON_CLOUD:
                    DoCastSelf(SPELL_POISON_CLOUD, true);
                    events.Repeat(15s);
                    break;
                case EVENT_MUTATING_INJECTION:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit) { return unit->IsPlayer() && unit != me->GetVictim() && !unit->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_MUTATING_INJECTION, me)); }))
                    {
                        DoCast(target, SPELL_MUTATING_INJECTION, true);
                        Talk(EMOTE_MUTATING_INJECTION, target);
                    }

                    if (HealthBelowPct(30))
                        events.Repeat(Is25ManRaid() ? randtime(3s, 7s) : randtime(7s, 10s));
                    else
                        events.Repeat(Is25ManRaid() ? randtime(7s, 13s) : randtime(12s, 16s));
                    break;
                case EVENT_SLIME_SPRAY:
                    Talk(EMOTE_SLIME_SPRAY);
                    if (Unit* victim = me->GetVictim())
                        me->SetOrientationTowards(victim);
                    events.ScheduleEvent(EVENT_SLIME_SPRAY_CAST, 500ms);
                    events.Repeat(30s, 35s);
                    break;
                case EVENT_SLIME_SPRAY_CAST:
                    DoCastAOE(SPELL_SLIME_SPRAY, true);
                    break;
                case EVENT_SLIME_STREAM:
                    DoCastAOE(SPELL_SLIME_STREAM, true);
                    events.Repeat(1500ms);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void RemoveInjections()
    {
        instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_MUTATING_INJECTION, me));
    }
};

struct npc_grobbulus_poison_cloud_heroic : public ScriptedAI
{
    npc_grobbulus_poison_cloud_heroic(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        DoCastSelf(SPELL_POISON, true);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 130526, 130527 - Poison
class spell_naxx_heroic_grobbulus_poison : public AuraScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_0].TriggerSpell });
    }

    // The cloud grows evenly from 2 to 20 yards within a minute. The radius of the damage spell is its final size
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        float const size = 0.1f + 0.9f * std::min(aurEff->GetTickNumber() / 60.0f, 1.0f);
        GetTarget()->CastSpell(nullptr, GetSpellInfo()->Effects[aurEff->GetEffIndex()].TriggerSpell, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_RADIUS_MOD, int32(size * 10000)));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_naxx_heroic_grobbulus_poison::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 130530, 130531 - Mutating Injection
class spell_naxx_heroic_mutating_injection : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MUTAGEN_EXPLOSION, SPELL_MUTAGEN_EXPLOSION_WEAK, SPELL_POISON_CLOUD });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        bool const expired = GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired);
        if (!expired && !GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByEnemySpell))
            return;

        Unit* caster = GetCaster();
        if (!caster || !caster->IsAlive())
            return;

        caster->CastSpell(GetTarget(), expired ? SPELL_MUTAGEN_EXPLOSION : SPELL_MUTAGEN_EXPLOSION_WEAK, true);
        caster->CastSpell(GetTarget(), SPELL_POISON_CLOUD, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_naxx_heroic_mutating_injection::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_boss_grobbulus_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Grobbulus;
    RegisterNaxxramasCreatureAI(boss_grobbulus_heroic);
    RegisterNaxxramasCreatureAI(npc_grobbulus_poison_cloud_heroic);
    RegisterSpellScript(spell_naxx_heroic_grobbulus_poison);
    RegisterSpellScript(spell_naxx_heroic_mutating_injection);
}
