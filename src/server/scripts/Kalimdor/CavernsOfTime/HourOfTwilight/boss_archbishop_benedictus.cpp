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

#include "hour_of_twilight.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

#include <array>

namespace HourOfTwilight::ArchbishopBenedictus
{
enum Spells
{
    // Phase 1
    SPELL_RIGHTEOUS_SHEAR           = 103149,
    SPELL_RIGHTEOUS_SHEAR_AURA      = 103151,
    SPELL_PURIFYING_LIGHT           = 103565,
    SPELL_PURIFYING_LIGHT_SUMMON_1  = 103584,
    SPELL_PURIFYING_LIGHT_SUMMON_2  = 103585,
    SPELL_PURIFYING_LIGHT_SUMMON_3  = 103586,
    SPELL_PURIFYING_LIGHT_VISUAL    = 103578,
    SPELL_PURIFYING_BLAST_JUMP      = 103648,
    SPELL_PURIFYING_BLAST           = 103651,
    SPELL_PURIFIED                  = 103654,
    SPELL_WAVE_OF_VIRTUE_1          = 103677,
    SPELL_WAVE_OF_VIRTUE_2          = 103680,
    SPELL_WAVE_OF_VIRTUE_3          = 103681,
    SPELL_WAVE_OF_VIRTUE_AURA       = 103678,
    SPELL_SMITE                     = 104503,

    // Phase 2
    SPELL_TWILIGHT_EPIPHANY         = 103754,
    SPELL_TWILIGHT_EPIPHANY_PHASE   = 103755,
    SPELL_ENGULFING_TWILIGHT        = 103762,
    SPELL_TWILIGHT_SHEAR            = 103362,
    SPELL_TWILIGHT_SHEAR_AURA       = 103363,
    SPELL_CORRUPTING_TWILIGHT       = 103767,
    SPELL_CORRUPTING_TWILIGHT_SUMMON_1 = 103770,
    SPELL_CORRUPTING_TWILIGHT_SUMMON_2 = 103771,
    SPELL_CORRUPTING_TWILIGHT_SUMMON_3 = 103772,
    SPELL_CORRUPTING_TWILIGHT_VISUAL = 103769,
    SPELL_TWILIGHT_BLAST_JUMP       = 103776,
    SPELL_TWILIGHT_BLAST            = 103777,
    SPELL_TWILIGHT                  = 103774,
    SPELL_WAVE_OF_TWILIGHT_1        = 103782,
    SPELL_WAVE_OF_TWILIGHT_2        = 103783,
    SPELL_WAVE_OF_TWILIGHT_3        = 103784,
    SPELL_WAVE_OF_TWILIGHT_AURA     = 103780,
    SPELL_TWILIGHT_BOLT             = 104504,

    // Water Shell
    SPELL_WATER_SHELL               = 103688,
    SPELL_WATER_SHELL_PROTECTION    = 103744,

    // Thrall
    SPELL_LAVA_BURST_BENEDICTUS     = 108442,

    // Achievement "Eclipse", restarts the criteria
    SPELL_ECLIPSE_RESET             = 110260 // Not in DBC
};

enum Events
{
    EVENT_SHEAR = 1,
    EVENT_ORBS,
    EVENT_WAVE,
    EVENT_BOLT,
    EVENT_TWILIGHT_EPIPHANY,
    EVENT_SAY_WAVE_OF_TWILIGHT
};

enum Texts
{
    // 0, 1 and 5 to 7 are part of his dialogue with Thrall
    SAY_WAVE_OF_VIRTUE      = 2,
    SAY_WAVE_OF_TWILIGHT    = 3,
    SAY_DEATH               = 4,
    SAY_ATTACK              = 8,
    SAY_TWILIGHT_EPIPHANY   = 9,
    SAY_SLAY                = 10,
    EMOTE_WAVE_OF_VIRTUE    = 11,
    EMOTE_TWILIGHT_EPIPHANY = 12,
    EMOTE_WAVE_OF_TWILIGHT  = 13
};

enum Misc
{
    POINT_WAVE_END          = 1,
    PHASE_TWILIGHT          = 290   // Phase of Twilight Epiphany
};

constexpr uint8 OrbCount = 3;
constexpr uint8 WaveCount = 3;
constexpr float WaveTravelDistance = 150.0f;
constexpr float WaveSpeed = 12.0f;

struct boss_archbishop_benedictus : public BossAI
{
    boss_archbishop_benedictus(Creature* creature) : BossAI(creature, DATA_ARCHBISHOP_BENEDICTUS), _twilightPhase(false), _summonedOrbs(0) { }

    void Reset() override
    {
        _Reset();
        _twilightPhase = false;
        me->RestoreFaction();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_ENCOUNTER || me->IsEngaged() || me->IsInEvadeMode() || !me->IsAlive())
            return;

        me->SetFaction(FACTION_MONSTER);
        me->SetImmuneToAll(false);
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();
        if (!me->IsEngaged())
        {
            NotifyThrall(ACTION_ENCOUNTER_RESET);
            Reset();
            return;
        }

        Talk(SAY_ATTACK);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);

        // The ten Twilight Sparks have to be killed in the same attempt
        instance->instance->DoOnPlayers([](Player* player)
        {
            player->FailAchievementCriteria(AchievementCriteriaFailEvent::BeSpellTarget, SPELL_ECLIPSE_RESET);
        });

        NotifyThrall(ACTION_ENCOUNTER_STARTED);
        events.ScheduleEvent(EVENT_BOLT, 3s);
        events.ScheduleEvent(EVENT_SHEAR, 6s);
        events.ScheduleEvent(EVENT_ORBS, 11s);
        events.ScheduleEvent(EVENT_WAVE, 30s + 500ms);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        CleanupEncounter();
        NotifyThrall(ACTION_ENCOUNTER_RESET);
        BossAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        CleanupEncounter();
        NotifyThrall(ACTION_ENCOUNTER_DONE);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return target->IsControlledByPlayer() && BossAI::CanAIAttack(target);
    }

    void JustSummoned(Creature* summon) override
    {
        BossAI::JustSummoned(summon);

        switch (summon->GetEntry())
        {
            case NPC_PURIFYING_LIGHT:
            case NPC_CORRUPTING_TWILIGHT:
            {
                // The orbs float above the head of the archbishop
                float angle = me->GetOrientation() + _summonedOrbs * float(M_PI) * 2.0f / OrbCount;
                Position position = me->GetPosition();
                position.m_positionX += std::cos(angle) * 5.0f;
                position.m_positionY += std::sin(angle) * 5.0f;
                position.m_positionZ += 8.0f;
                summon->SetDisableGravity(true);
                summon->GetMotionMaster()->MovePoint(0, position, false, 10.0f);
                ++_summonedOrbs;
                break;
            }
            default:
                break;
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_twilightPhase || !me->IsEngaged() || !me->HealthBelowPctDamaged(60, damage))
            return;

        _twilightPhase = true;
        me->InterruptNonMeleeSpells(false);
        me->RemoveAurasDueToSpell(SPELL_PURIFYING_LIGHT);
        events.Reset();
        events.ScheduleEvent(EVENT_TWILIGHT_EPIPHANY, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        // Twilight Epiphany is the only channeled spell which stops him
        if (me->HasUnitState(UNIT_STATE_CASTING) && !me->HasAura(SPELL_PURIFYING_LIGHT) && !me->HasAura(SPELL_CORRUPTING_TWILIGHT))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHEAR:
                    DoCastAOE(_twilightPhase ? SPELL_TWILIGHT_SHEAR : SPELL_RIGHTEOUS_SHEAR, true);
                    events.Repeat(46s);
                    break;
                case EVENT_ORBS:
                    SummonOrbs();
                    events.Repeat(46s);
                    break;
                case EVENT_WAVE:
                    SummonWave();
                    events.Repeat(46s);
                    break;
                case EVENT_BOLT:
                    // Only used if his victim stays out of reach
                    if (!me->IsWithinMeleeRange(me->GetVictim()) && !me->HasUnitState(UNIT_STATE_CASTING))
                        DoCastVictim(_twilightPhase ? SPELL_TWILIGHT_BOLT : SPELL_SMITE);
                    events.Repeat(3s);
                    break;
                case EVENT_TWILIGHT_EPIPHANY:
                    Talk(EMOTE_TWILIGHT_EPIPHANY);
                    DoCastSelf(SPELL_TWILIGHT_EPIPHANY);
                    NotifyThrall(ACTION_TWILIGHT_EPIPHANY);
                    SetVisibleInTwilight(true);
                    summons.DespawnEntry(NPC_PURIFYING_LIGHT);
                    // In the middle of the cast, when no other event is handled
                    me->m_Events.AddEventAtOffset([this]()
                    {
                        if (me->IsEngaged())
                            Talk(SAY_TWILIGHT_EPIPHANY);
                    }, 2s + 500ms);
                    events.ScheduleEvent(EVENT_BOLT, 8s);
                    events.ScheduleEvent(EVENT_SHEAR, 13s);
                    events.ScheduleEvent(EVENT_ORBS, 19s);
                    events.ScheduleEvent(EVENT_WAVE, 35s);
                    break;
                case EVENT_SAY_WAVE_OF_TWILIGHT:
                    Talk(SAY_WAVE_OF_TWILIGHT);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void NotifyThrall(int32 action)
    {
        if (Creature* thrall = instance->GetCreature(DATA_THRALL_BENEDICTUS))
            if (thrall->IsAIEnabled())
                thrall->AI()->DoAction(action);
    }

    // The epiphany moves the players into the phase of the twilight, everybody who takes part in the encounter has to follow them
    void SetVisibleInTwilight(bool apply)
    {
        for (Creature* creature : { static_cast<Creature*>(me), instance->GetCreature(DATA_THRALL_BENEDICTUS) })
        {
            if (!creature)
                continue;

            if (apply)
                PhasingHandler::AddPhase(creature, PHASE_TWILIGHT, true);
            else
                PhasingHandler::RemovePhase(creature, PHASE_TWILIGHT, true);
        }
    }

    void CleanupEncounter()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_TWILIGHT_EPIPHANY_PHASE);
        SetVisibleInTwilight(false);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_RIGHTEOUS_SHEAR_AURA);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_TWILIGHT_SHEAR_AURA);
        if (Creature* thrall = instance->GetCreature(DATA_THRALL_BENEDICTUS))
            thrall->RemoveAurasDueToSpell(SPELL_ENGULFING_TWILIGHT);
    }

    void SummonOrbs()
    {
        static constexpr std::array<uint32, OrbCount> LightSpells = { SPELL_PURIFYING_LIGHT_SUMMON_1, SPELL_PURIFYING_LIGHT_SUMMON_2, SPELL_PURIFYING_LIGHT_SUMMON_3 };
        static constexpr std::array<uint32, OrbCount> TwilightSpells = { SPELL_CORRUPTING_TWILIGHT_SUMMON_1, SPELL_CORRUPTING_TWILIGHT_SUMMON_2, SPELL_CORRUPTING_TWILIGHT_SUMMON_3 };

        _summonedOrbs = 0;
        for (uint32 spellId : _twilightPhase ? TwilightSpells : LightSpells)
            DoCastSelf(spellId, true);

        DoCastSelf(_twilightPhase ? SPELL_CORRUPTING_TWILIGHT : SPELL_PURIFYING_LIGHT, true);
        if (!_twilightPhase)
            NotifyThrall(ACTION_PURIFYING_LIGHT);
    }

    // The three parts of a wave cover the whole width of the platform. Thrall protects the players against the Wave of Virtue,
    // the Wave of Twilight has a gap as he is imprisoned at that time
    void SummonWave()
    {
        std::vector<uint32> spells;
        if (_twilightPhase)
        {
            spells = { SPELL_WAVE_OF_TWILIGHT_1, SPELL_WAVE_OF_TWILIGHT_2, SPELL_WAVE_OF_TWILIGHT_3 };
            Trinity::Containers::RandomResize(spells, WaveCount - 1);
            Talk(EMOTE_WAVE_OF_TWILIGHT);
            events.ScheduleEvent(EVENT_SAY_WAVE_OF_TWILIGHT, 2s);
        }
        else
        {
            spells = { SPELL_WAVE_OF_VIRTUE_1, SPELL_WAVE_OF_VIRTUE_2, SPELL_WAVE_OF_VIRTUE_3 };
            Talk(EMOTE_WAVE_OF_VIRTUE);
            Talk(SAY_WAVE_OF_VIRTUE);
            NotifyThrall(ACTION_WAVE_OF_VIRTUE);
        }

        for (uint32 spellId : spells)
            DoCastSelf(spellId, true);
    }

    bool _twilightPhase;
    uint8 _summonedOrbs;
};

// Purifying Light and Corrupting Twilight
struct npc_benedictus_orb : public NullCreatureAI
{
    npc_benedictus_orb(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->CastSpell(me, me->GetEntry() == NPC_PURIFYING_LIGHT ? SPELL_PURIFYING_LIGHT_VISUAL : SPELL_CORRUPTING_TWILIGHT_VISUAL, true);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != EVENT_JUMP)
            return;

        me->CastSpell(me->GetPosition(), me->GetEntry() == NPC_PURIFYING_LIGHT ? SPELL_PURIFYING_BLAST : SPELL_TWILIGHT_BLAST, true);
        me->DespawnOrUnsummon(500ms);
    }
};

// Purifying Blast and Twilight Blast, remain on the ground
struct npc_benedictus_blast : public NullCreatureAI
{
    npc_benedictus_blast(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        // The blast is summoned by the orb, the archbishop has to take care of it
        if (InstanceScript* instance = me->GetInstanceScript())
        {
            if (Creature* benedictus = instance->GetCreature(DATA_ARCHBISHOP_BENEDICTUS))
            {
                if (!benedictus->IsEngaged())
                {
                    me->DespawnOrUnsummon();
                    return;
                }

                if (benedictus != summoner && benedictus->IsAIEnabled())
                    benedictus->AI()->JustSummoned(me);
            }
        }

        me->CastSpell(me, me->GetEntry() == NPC_PURIFYING_BLAST ? SPELL_PURIFIED : SPELL_TWILIGHT, true);
    }
};

// Wave of Virtue and Wave of Twilight
struct npc_benedictus_wave : public NullCreatureAI
{
    npc_benedictus_wave(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->CastSpell(me, me->GetEntry() == NPC_WAVE_OF_VIRTUE ? SPELL_WAVE_OF_VIRTUE_AURA : SPELL_WAVE_OF_TWILIGHT_AURA, true);

        Position destination = me->GetPosition();
        destination.m_positionX += std::cos(me->GetOrientation()) * WaveTravelDistance;
        destination.m_positionY += std::sin(me->GetOrientation()) * WaveTravelDistance;
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MovePoint(POINT_WAVE_END, destination, false, WaveSpeed);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_WAVE_END)
            return;

        me->RemoveAllAuras();
        me->DespawnOrUnsummon(500ms);
    }

    // Everybody is hit only once by a wave
    bool HandleHit(Unit const* target)
    {
        return _hitTargets.insert(target->GetGUID()).second;
    }

private:
    GuidSet _hitTargets;
};

struct npc_benedictus_water_shell : public NullCreatureAI
{
    npc_benedictus_water_shell(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            me->SetFaction(summoner->GetFaction());

        me->CastSpell(me, SPELL_WATER_SHELL, true);
        me->DespawnOrUnsummon(16s);
    }
};

// 108436 - Lava Burst (triggered every three seconds by the aura of Thrall)
class spell_benedictus_thrall_lava_burst : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_LAVA_BURST_BENEDICTUS });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* thrall = GetCaster();
        Unit* target = GetHitUnit();
        if (!target->IsInCombat() || !thrall->IsValidAttackTarget(target) || thrall->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CONTROLLED))
            return;

        // He takes care of the orbs of Purifying Light first
        if (thrall->FindNearestCreature(NPC_PURIFYING_LIGHT, 100.0f))
            return;

        thrall->CastSpell(target, SPELL_LAVA_BURST_BENEDICTUS);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_benedictus_thrall_lava_burst::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 103149 - Righteous Shear
// 103362 - Twilight Shear
class spell_benedictus_shear : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RIGHTEOUS_SHEAR_AURA, SPELL_TWILIGHT_SHEAR_AURA });
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), GetSpellInfo()->Id == SPELL_RIGHTEOUS_SHEAR ? SPELL_RIGHTEOUS_SHEAR_AURA : SPELL_TWILIGHT_SHEAR_AURA, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_benedictus_shear::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_benedictus_shear::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 103161 - Righteous Shear
// 103526 - Twilight Shear
class spell_benedictus_shear_damage : public SpellScript
{
    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        SpellInfo const* triggeringSpell = GetTriggeringSpell();
        if (!triggeringSpell)
            return;

        if (Aura const* shear = GetCaster()->GetAura(triggeringSpell->Id))
            SetHitDamage(GetHitDamage() * shear->GetStackAmount());
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_benedictus_shear_damage::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 103600 - Purifying Light
// 103768 - Corrupting Twilight
class spell_benedictus_orbs_target : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_PURIFYING_BLAST_JUMP, SPELL_TWILIGHT_BLAST_JUMP });
    }

    void FilterPlayers(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });
        _players.assign(targets.begin(), targets.end());
    }

    void HandleOrb(SpellEffIndex /*effIndex*/)
    {
        if (_players.empty())
            return;

        // The jump needs a unit as target, a position alone is refused
        Unit* player = Trinity::Containers::SelectRandomContainerElement(_players)->ToUnit();
        GetHitUnit()->CastSpell(player, GetHitUnit()->GetEntry() == NPC_PURIFYING_LIGHT ? SPELL_PURIFYING_BLAST_JUMP : SPELL_TWILIGHT_BLAST_JUMP, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_benedictus_orbs_target::FilterPlayers, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_benedictus_orbs_target::HandleOrb, EFFECT_1, SPELL_EFFECT_DUMMY);
    }

    std::vector<WorldObject*> _players;
};

// 103684 - Wave of Virtue
// 103781 - Wave of Twilight
class spell_benedictus_wave : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* wave = GetCaster()->ToCreature();
        npc_benedictus_wave* waveAI = wave ? CAST_AI(npc_benedictus_wave, wave->AI()) : nullptr;

        // The list of the first effect is used for both effects
        if (!_targetsSelected)
        {
            _targetsSelected = true;
            for (WorldObject* target : targets)
            {
                Unit* unit = target->ToUnit();
                if (!unit || !unit->IsControlledByPlayer() || unit->HasAura(SPELL_WATER_SHELL_PROTECTION))
                    continue;

                if (!waveAI || waveAI->HandleHit(unit))
                    _targets.push_back(target);
            }
        }

        targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_benedictus_wave::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENEMY);
    }

    std::list<WorldObject*> _targets;
    bool _targetsSelected = false;
};
}

void AddSC_boss_archbishop_benedictus()
{
    using namespace HourOfTwilight;
    using namespace HourOfTwilight::ArchbishopBenedictus;
    RegisterHourOfTwilightCreatureAI(boss_archbishop_benedictus);
    RegisterHourOfTwilightCreatureAI(npc_benedictus_orb);
    RegisterHourOfTwilightCreatureAI(npc_benedictus_blast);
    RegisterHourOfTwilightCreatureAI(npc_benedictus_wave);
    RegisterHourOfTwilightCreatureAI(npc_benedictus_water_shell);
    RegisterSpellScript(spell_benedictus_thrall_lava_burst);
    RegisterSpellScript(spell_benedictus_shear);
    RegisterSpellScript(spell_benedictus_shear_damage);
    RegisterSpellScript(spell_benedictus_orbs_target);
    RegisterSpellScript(spell_benedictus_wave);
}
