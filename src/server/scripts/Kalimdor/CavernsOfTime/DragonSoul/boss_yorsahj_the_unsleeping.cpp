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

#include "dragon_soul.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::Yorsahj
{
enum Texts
{
    // Every line is followed by a whisper with its translation
    SAY_AGGRO                   = 0,
    SAY_DEATH                   = 2,
    SAY_SUMMON_GLOBULES         = 4,
    SAY_DEEP_CORRUPTION         = 6,
    SAY_SLAY_1                  = 10,
    SAY_SLAY_2                  = 12,
    SAY_SLAY_3                  = 14,

    // Emotes which name the colors, the heroic version follows the normal one
    SAY_ANNOUNCE_COLORS         = 16
};

enum Spells
{
    // Yor'sahj the Unsleeping
    SPELL_VOID_BOLT             = 104849,
    SPELL_VOID_BOLT_AREA        = 105416,
    SPELL_FUSED                 = 105904,
    SPELL_DIGESTIVE_ACID        = 105573,
    SPELL_SEARING_BLOOD         = 105033,
    SPELL_MANA_VOID             = 105034,
    SPELL_DEEP_CORRUPTION       = 105171,
    SPELL_BERSERK               = 26662,

    // Powers of the globules
    SPELL_SHADOWED_BLOOD        = 104896,
    SPELL_BLACK_BLOOD           = 104894,
    SPELL_COBALT_BLOOD          = 105027,
    SPELL_CRIMSON_BLOOD         = 104897,
    SPELL_GLOWING_BLOOD         = 104901,
    SPELL_ACIDIC_BLOOD          = 104898,

    // Globules
    SPELL_FUSING_VAPORS         = 103968,

    // Mana Void
    SPELL_MANA_VOID_LEECH       = 105530,
    SPELL_MANA_DIFFUSION        = 105539,

    // Forgotten One
    SPELL_PSYCHIC_SLICE         = 105671,

    // Player
    SPELL_DEEP_CORRUPTION_STACK = 103628,
    SPELL_DEEP_CORRUPTION_BURST = 105173
};

enum Events
{
    // Yor'sahj the Unsleeping
    EVENT_VOID_BOLT = 1,
    EVENT_SUMMON_GLOBULES,
    EVENT_DEEP_CORRUPTION,
    EVENT_SEARING_BLOOD,
    EVENT_DIGESTIVE_ACID,
    EVENT_MANA_VOID,
    EVENT_FORGOTTEN_ONES,
    EVENT_BERSERK,

    // Forgotten One
    EVENT_PSYCHIC_SLICE
};

enum Data
{
    // The value is the entry of the globule
    DATA_GLOBULE_ABSORBED       = 1
};

enum MovePoints
{
    POINT_YORSAHJ               = 1
};

enum Globules : uint8
{
    GLOBULE_SHADOWED    = 0,
    GLOBULE_GLOWING,
    GLOBULE_COBALT,
    GLOBULE_DARK,
    GLOBULE_CRIMSON,
    GLOBULE_ACIDIC,

    MAX_GLOBULES
};

struct GlobuleInfo
{
    uint32 Entry;
    uint32 PowerSpellId;
    float SummonAngle;
};

// The order equals the enum Globules
static GlobuleInfo const GlobuleData[MAX_GLOBULES] =
{
    { NPC_SHADOWED_GLOBULE, SPELL_SHADOWED_BLOOD, 5.89f },
    { NPC_GLOWING_GLOBULE,  SPELL_GLOWING_BLOOD,  2.75f },
    { NPC_COBALT_GLOBULE,   SPELL_COBALT_BLOOD,   5.13f },
    { NPC_DARK_GLOBULE,     SPELL_BLACK_BLOOD,    4.32f },
    { NPC_CRIMSON_GLOBULE,  SPELL_CRIMSON_BLOOD,  0.37f },
    { NPC_ACIDIC_GLOBULE,   SPELL_ACIDIC_BLOOD,   1.17f }
};

// Achievement "Taste the Rainbow!"
struct ColorPair
{
    uint32 WorldStateId;
    uint32 FirstEntry;
    uint32 SecondEntry;
};

static ColorPair const ColorPairs[] =
{
    { WORLD_STATE_ID_BLACK_AND_YELLOW,  NPC_DARK_GLOBULE,     NPC_GLOWING_GLOBULE },
    { WORLD_STATE_ID_RED_AND_GREEN,     NPC_CRIMSON_GLOBULE,  NPC_ACIDIC_GLOBULE  },
    { WORLD_STATE_ID_BLACK_AND_BLUE,    NPC_DARK_GLOBULE,     NPC_COBALT_GLOBULE  },
    { WORLD_STATE_ID_PURPLE_AND_YELLOW, NPC_SHADOWED_GLOBULE, NPC_GLOWING_GLOBULE }
};

// The last color only appears in heroic difficulty. The order equals the order of the emotes
static constexpr std::array<std::array<Globules, 4>, 6> const ColorCombinations =
{{
    {{ GLOBULE_SHADOWED, GLOBULE_ACIDIC,  GLOBULE_COBALT,  GLOBULE_DARK     }},
    {{ GLOBULE_ACIDIC,   GLOBULE_CRIMSON, GLOBULE_DARK,    GLOBULE_COBALT   }},
    {{ GLOBULE_ACIDIC,   GLOBULE_GLOWING, GLOBULE_CRIMSON, GLOBULE_DARK     }},
    {{ GLOBULE_SHADOWED, GLOBULE_COBALT,  GLOBULE_GLOWING, GLOBULE_ACIDIC   }},
    {{ GLOBULE_COBALT,   GLOBULE_DARK,    GLOBULE_GLOWING, GLOBULE_SHADOWED }},
    {{ GLOBULE_SHADOWED, GLOBULE_CRIMSON, GLOBULE_DARK,    GLOBULE_GLOWING  }}
}};

static constexpr float const GlobuleDistance        = 75.f; // the pools at the wall
static constexpr float const GlobuleTravelTime      = 28.f; // seconds
static constexpr uint32 const GlobuleActivationTime = 7 * IN_MILLISECONDS;
static constexpr float const ForgottenOneDistance   = 40.f;

struct boss_yorsahj_the_unsleeping : public BossAI
{
    boss_yorsahj_the_unsleeping(Creature* creature) : BossAI(creature, DATA_YORSAHJ_THE_UNSLEEPING), _lastCombination(ColorCombinations.size()) { }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) != IN_PROGRESS)
            return;

        TalkWithTranslation(me, SAY_AGGRO, SAY_AGGRO + 1);
        _absorbedGlobules.clear();
        for (ColorPair const& pair : ColorPairs)
            instance->DoUpdateWorldState(pair.WorldStateId, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        events.ScheduleEvent(EVENT_VOID_BOLT, 6s);
        events.ScheduleEvent(EVENT_SUMMON_GLOBULES, 22s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        summons.DespawnAll();
        _EnterEvadeMode();
        CleanUp();
        instance->SetBossState(DATA_YORSAHJ_THE_UNSLEEPING, FAIL);
        _DespawnAtEvade(10s);
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        TalkWithTranslation(me, SAY_DEATH, SAY_DEATH + 1);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER)
            return;

        uint8 const textId = Trinity::Containers::SelectRandomContainerElement(std::array<uint8, 3>{ SAY_SLAY_1, SAY_SLAY_2, SAY_SLAY_3 });
        TalkWithTranslation(me, textId, textId + 1);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_MANA_VOID:
            case NPC_FORGOTTEN_ONE:
                // They must not call the globules that patrol along the wall
                summon->SetNoCallAssistance(true);
                DoZoneInCombat(summon);
                break;
            default:
                break;
        }
    }

    // A globule died, the remaining ones can no longer be damaged
    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        BossAI::SummonedCreatureDies(summon, killer);
        if (IsGlobule(summon->GetEntry()))
            DoCastAOE(SPELL_FUSED, true);
    }

    // A globule reached the boss
    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_GLOBULE_ABSORBED || !me->IsEngaged())
            return;

        for (GlobuleInfo const& globule : GlobuleData)
            if (globule.Entry == value)
                DoCastSelf(globule.PowerSpellId, true);

        _absorbedGlobules.insert(value);
        for (ColorPair const& pair : ColorPairs)
            if (_absorbedGlobules.count(pair.FirstEntry) && _absorbedGlobules.count(pair.SecondEntry))
                instance->DoUpdateWorldState(pair.WorldStateId, 1);

        // Glowing Blood changes the frequency of the other powers, so they start after all the globules have arrived
        switch (value)
        {
            case NPC_SHADOWED_GLOBULE:
                events.RescheduleEvent(EVENT_DEEP_CORRUPTION, 5s);
                break;
            case NPC_CRIMSON_GLOBULE:
                events.RescheduleEvent(EVENT_SEARING_BLOOD, 3s);
                break;
            case NPC_ACIDIC_GLOBULE:
                events.RescheduleEvent(EVENT_DIGESTIVE_ACID, 3s);
                break;
            case NPC_COBALT_GLOBULE:
                events.RescheduleEvent(EVENT_MANA_VOID, 3s);
                break;
            case NPC_DARK_GLOBULE:
                events.RescheduleEvent(EVENT_FORGOTTEN_ONES, 3s);
                break;
            default:
                break;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_VOID_BOLT:
                DoCastVictim(SPELL_VOID_BOLT);
                if (me->HasAura(SPELL_GLOWING_BLOOD))
                    DoCastAOE(SPELL_VOID_BOLT_AREA, true);
                events.Repeat(GetCooldown(6s, 3s));
                break;
            case EVENT_SUMMON_GLOBULES:
                SummonGlobules();
                // The boss does not use his bolt while the globules are on their way
                events.RescheduleEvent(EVENT_VOID_BOLT, 42s);
                events.Repeat(IsHeroic() ? 75s : 90s);
                break;
            case EVENT_DEEP_CORRUPTION:
                if (!me->HasAura(SPELL_SHADOWED_BLOOD))
                    break;
                TalkWithTranslation(me, SAY_DEEP_CORRUPTION, SAY_DEEP_CORRUPTION + 1);
                DoCastAOE(SPELL_DEEP_CORRUPTION);
                events.Repeat(GetCooldown(25s, 12s + 500ms));
                break;
            case EVENT_SEARING_BLOOD:
                if (!me->HasAura(SPELL_CRIMSON_BLOOD))
                    break;
                DoCastAOE(SPELL_SEARING_BLOOD);
                events.Repeat(GetCooldown(6s, 3s + 500ms));
                break;
            case EVENT_DIGESTIVE_ACID:
                if (!me->HasAura(SPELL_ACIDIC_BLOOD))
                    break;
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 200.f, true))
                    DoCast(target, SPELL_DIGESTIVE_ACID, true);
                events.Repeat(GetCooldown(8s + 300ms, 3s + 500ms));
                break;
            case EVENT_MANA_VOID:
            {
                if (!me->HasAura(SPELL_COBALT_BLOOD))
                    break;
                // Appears close to somebody who has mana to lose
                Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [](Unit* unit)
                {
                    return unit->GetTypeId() == TYPEID_PLAYER && unit->GetPowerType() == POWER_MANA;
                });
                me->CastSpell(target ? target->GetPosition() : me->GetPosition(), SPELL_MANA_VOID, true);
                if (me->HasAura(SPELL_GLOWING_BLOOD))
                    events.Repeat(30s);
                break;
            }
            case EVENT_FORGOTTEN_ONES:
                if (!me->HasAura(SPELL_BLACK_BLOOD))
                    break;
                SummonForgottenOnes();
                if (me->HasAura(SPELL_GLOWING_BLOOD))
                    events.Repeat(30s);
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

private:
    static bool IsGlobule(uint32 entry)
    {
        return std::any_of(std::begin(GlobuleData), std::end(GlobuleData), [entry](GlobuleInfo const& globule) { return globule.Entry == entry; });
    }

    // Glowing Blood halves the cooldowns
    Milliseconds GetCooldown(Milliseconds normal, Milliseconds glowing) const
    {
        return me->HasAura(SPELL_GLOWING_BLOOD) ? glowing : normal;
    }

    void CleanUp()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_DEEP_CORRUPTION);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_DEEP_CORRUPTION_STACK);
    }

    // Returns a position on the floor which faces the center of the arena
    Position GetArenaPosition(float angle, float distance) const
    {
        Position pos = YorsahjCenterPosition;
        pos.m_positionX += std::cos(angle) * distance;
        pos.m_positionY += std::sin(angle) * distance;
        pos.m_positionZ += 5.0f; // the floor rises towards the walls
        me->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
        pos.SetOrientation(pos.GetAngle(&YorsahjCenterPosition));
        return pos;
    }

    void SummonGlobules()
    {
        _absorbedGlobules.clear();

        // The same combination does not appear twice in a row
        uint32 combination = urand(0, ColorCombinations.size() - 1);
        if (combination == _lastCombination)
            combination = (combination + urand(1, ColorCombinations.size() - 1)) % ColorCombinations.size();
        _lastCombination = combination;

        TalkWithTranslation(me, SAY_SUMMON_GLOBULES, SAY_SUMMON_GLOBULES + 1);
        Talk(uint8(SAY_ANNOUNCE_COLORS + combination * 2 + (IsHeroic() ? 1 : 0)));

        uint8 const count = IsHeroic() ? 4 : 3;
        for (uint8 i = 0; i < count; ++i)
        {
            GlobuleInfo const& globule = GlobuleData[ColorCombinations[combination][i]];
            DoSummon(globule.Entry, GetArenaPosition(globule.SummonAngle, GlobuleDistance), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
        }
    }

    void SummonForgottenOnes()
    {
        uint8 const count = Is25ManRaid() ? 12 : 5;
        float const startAngle = frand(0.f, float(2 * M_PI));
        for (uint8 i = 0; i < count; ++i)
        {
            float const angle = startAngle + float(2 * M_PI) / float(count) * float(i);
            DoSummon(NPC_FORGOTTEN_ONE, GetArenaPosition(angle, ForgottenOneDistance), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
        }
    }

    uint32 _lastCombination;
    std::set<uint32> _absorbedGlobules; // Entries of the current wave
};

// 55862, 55863, 55864, 55865, 55866, 55867 - Globules of the Maw of Shu'ma
struct npc_yorsahj_globule : public ScriptedAI
{
    npc_yorsahj_globule(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _speed(0.f), _activationTimer(GlobuleActivationTime), _moveTimer(0), _active(false), _absorbed(false)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(3s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->HealthBelowPctDamaged(50, damage) && !me->HasAura(SPELL_FUSING_VAPORS) && !me->HasAura(SPELL_FUSED))
            DoCastSelf(SPELL_FUSING_VAPORS, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_absorbed || !me->IsAlive())
            return;

        if (!_active)
        {
            if (_activationTimer > diff)
            {
                _activationTimer -= diff;
                return;
            }

            _active = true;
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        }

        if (_moveTimer > diff)
        {
            _moveTimer -= diff;
            return;
        }
        _moveTimer = 500;

        Creature* yorsahj = _instance->GetCreature(DATA_YORSAHJ_THE_UNSLEEPING);
        if (!yorsahj || !yorsahj->IsAlive())
            return;

        // All of them reach the boss at the same time
        float const absorbDistance = yorsahj->GetCombatReach() + 2.f;
        if (!_speed)
            _speed = std::max(1.f, (me->GetExactDist2d(yorsahj) - absorbDistance) / GlobuleTravelTime);

        if (me->GetExactDist2d(yorsahj) <= absorbDistance)
        {
            _absorbed = true;
            yorsahj->AI()->SetData(DATA_GLOBULE_ABSORBED, me->GetEntry());
            me->DespawnOrUnsummon();
            return;
        }

        // Follow the boss when the tank moves him
        if (!me->isMoving() || _destination.GetExactDist2d(yorsahj) > 2.f)
        {
            _destination = yorsahj->GetPosition();
            me->GetMotionMaster()->MovePoint(POINT_YORSAHJ, _destination, false, _speed);
        }
    }

private:
    InstanceScript* const _instance;
    Position _destination;
    float _speed;
    uint32 _activationTimer;
    uint32 _moveTimer;
    bool _active;
    bool _absorbed;
};

// 56231 - Mana Void
struct npc_yorsahj_mana_void : public ScriptedAI
{
    npc_yorsahj_mana_void(Creature* creature) : ScriptedAI(creature), _storedMana(0)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        me->SetUnkillable(false);

        // The void takes all the mana, the amount is shared by the players who are close when it breaks
        me->GetMap()->DoOnPlayers([this](Player* player)
        {
            if (player->IsAlive() && player->GetPowerType() == POWER_MANA && me->IsWithinDist(player, 200.f))
                _storedMana += player->GetPower(POWER_MANA);
        });
        DoCastAOE(SPELL_MANA_VOID_LEECH, true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        uint32 receivers = 0;
        me->GetMap()->DoOnPlayers([this, &receivers](Player* player)
        {
            if (player->IsAlive() && player->GetPowerType() == POWER_MANA && me->IsWithinDist(player, 30.f))
                ++receivers;
        });

        if (receivers && _storedMana)
            DoCastAOE(SPELL_MANA_DIFFUSION, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, int32(_storedMana / receivers)));

        me->DespawnOrUnsummon(3s);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    uint64 _storedMana;
};

// 56265 - Forgotten One
struct npc_yorsahj_forgotten_one : public ScriptedAI
{
    npc_yorsahj_forgotten_one(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // Hunts a random player
        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 200.f, true))
        {
            AddThreat(target, 1000000.f);
            AttackStart(target);
        }
        _events.ScheduleEvent(EVENT_PSYCHIC_SLICE, 4s, 6s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_PSYCHIC_SLICE)
            {
                DoCastVictim(SPELL_PSYCHIC_SLICE);
                _events.Repeat(6s, 8s);
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// 105033, 108356, 108357, 108358 - Searing Blood
class spell_yorsahj_searing_blood : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (_targets.empty())
        {
            targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
            Trinity::Containers::RandomResize(targets, GetCaster()->GetMap()->Is25ManRaid() ? 8 : 3);
            _targets = targets;
        }
        else
            targets = _targets;
    }

    void ScaleDamage(SpellEffIndex /*effIndex*/)
    {
        // Hurts more the further the target is away from the boss
        SetHitDamage(int32(float(GetHitDamage()) * (1.f + GetCaster()->GetExactDist2d(GetHitUnit()) / 20.f)));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_yorsahj_searing_blood::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_yorsahj_searing_blood::ScaleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    std::list<WorldObject*> _targets;
};

// 105171 - Deep Corruption
class spell_yorsahj_deep_corruption : public AuraScript
{
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        // Only heals and absorbs count, not every helpful spell
        if (HealInfo* healInfo = eventInfo.GetHealInfo())
            if (healInfo->GetHeal())
                return true;

        SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
        return spellInfo && spellInfo->HasAura(SPELL_AURA_SCHOOL_ABSORB);
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_yorsahj_deep_corruption::CheckProc);
    }
};

// 103628 - Deep Corruption
class spell_yorsahj_deep_corruption_stack : public AuraScript
{
    void AfterApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        // Bursts with the fifth stack
        if (GetStackAmount() < GetSpellInfo()->Effects[EFFECT_1].CalcValue())
            return;

        GetTarget()->CastSpell(GetTarget(), SPELL_DEEP_CORRUPTION_BURST, aurEff);
        Remove();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_yorsahj_deep_corruption_stack::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
    }
};
}

void AddSC_boss_yorsahj_the_unsleeping()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Yorsahj;
    RegisterDragonSoulCreatureAI(boss_yorsahj_the_unsleeping);
    RegisterDragonSoulCreatureAI(npc_yorsahj_globule);
    RegisterDragonSoulCreatureAI(npc_yorsahj_mana_void);
    RegisterDragonSoulCreatureAI(npc_yorsahj_forgotten_one);
    RegisterSpellScript(spell_yorsahj_searing_blood);
    RegisterSpellScript(spell_yorsahj_deep_corruption);
    RegisterSpellScript(spell_yorsahj_deep_corruption_stack);
}
