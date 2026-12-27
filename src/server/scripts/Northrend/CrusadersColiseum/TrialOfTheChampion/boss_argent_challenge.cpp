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
SDName: Argent Challenge Encounter.
SD%Complete: 50 %
SDComment: AI for Argent Soldiers are not implemented. AI from bosses need more improvements.
SDCategory: Trial of the Champion
EndScriptData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "trial_of_the_champion.h"

namespace TrialOfTheChampion::ArgentChallenge
{
enum Texts
{
    // Eadric the Pure
    SAY_EADRIC_INTRO                = 0,
    SAY_EADRIC_AGGRO                = 1,
    EMOTE_EADRIC_RADIANCE           = 2,
    EMOTE_EADRIC_HAMMER_RIGHTEOUS   = 3,
    SAY_EADRIC_HAMMER_RIGHTEOUS     = 4,
    SAY_EADRIC_SLAY                 = 5,
    SAY_EADRIC_DEFEATED             = 6,

    // Argent Confessor Paletress
    SAY_PALETRESS_INTRO_1           = 0,
    SAY_PALETRESS_INTRO_2           = 1,
    SAY_PALETRESS_AGGRO             = 2,
    SAY_PALETRESS_MEMORY            = 3,
    SAY_PALETRESS_MEMORY_DIES       = 4,
    SAY_PALETRESS_SLAY              = 5,
    SAY_PALETRESS_DEFEATED          = 6,

    // Memories
    EMOTE_WAKING_NIGHTMARE          = 0
};

enum Spells
{
    // Eadric the Pure
    SPELL_EADRIC_ACHIEVEMENT    = 68197,
    SPELL_HAMMER_JUSTICE        = 66863,
    SPELL_HAMMER_RIGHTEOUS      = 66867,
    SPELL_RADIANCE              = 66935,
    SPELL_VENGEANCE             = 66865,

    // Paletress
    SPELL_SMITE                 = 66536,
    SPELL_SMITE_H               = 67674,
    SPELL_HOLY_FIRE             = 66538,
    SPELL_HOLY_FIRE_H           = 67676,
    SPELL_RENEW                 = 66537,
    SPELL_RENEW_H               = 67675,
    SPELL_HOLY_NOVA             = 66546,
    SPELL_SHIELD                = 66515,
    SPELL_CONFESS               = 66680,
    SPELL_SUMMON_MEMORY         = 66545,

    // Memory of X (Summon)
    SPELL_MEMORY_ALGALON        = 66715,
    SPELL_MEMORY_ARCHIMONDE     = 66704,
    SPELL_MEMORY_CHROMAGGUS     = 66697,
    SPELL_MEMORY_CYANIGOSA      = 66709,
    SPELL_MEMORY_DELRISSA       = 66706,
    SPELL_MEMORY_ECK            = 66710,
    SPELL_MEMORY_ENTROPIUS      = 66707,
    SPELL_MEMORY_GRUUL          = 66702,
    SPELL_MEMORY_HAKKAR         = 66698,
    SPELL_MEMORY_HEIGAN         = 66712,
    SPELL_MEMORY_HEROD          = 66694,
    SPELL_MEMORY_HOGGER         = 66543,
    SPELL_MEMORY_IGNIS          = 66713,
    SPELL_MEMORY_ILLIDAN        = 66705,
    SPELL_MEMORY_INGVAR         = 66708,
    SPELL_MEMORY_KALITHRESH     = 66700,
    SPELL_MEMORY_LUCIFRON       = 66695,
    SPELL_MEMORY_MALCHEZAAR     = 66701,
    SPELL_MEMORY_MUTANUS        = 66692,
    SPELL_MEMORY_ONYXIA         = 66711,
    SPELL_MEMORY_THUNDERAAN     = 66696,
    SPELL_MEMORY_VANCLEEF       = 66691,
    SPELL_MEMORY_VASHJ          = 66703,
    SPELL_MEMORY_VEKNILASH      = 66699,
    SPELL_MEMORY_VEZAX          = 66714,

    // Memory
    SPELL_OLD_WOUNDS            = 66620,
    SPELL_OLD_WOUNDS_H          = 67679,
    SPELL_SHADOWS_PAST          = 66619,
    SPELL_SHADOWS_PAST_H        = 67678,
    SPELL_WAKING_NIGHTMARE      = 66552,
    SPELL_WAKING_NIGHTMARE_H    = 67677,

    // Argent Lightwielder
    SPELL_CLEAVE                = 15284,
    SPELL_UNBALANCING_STRIKE    = 67237,
    SPELL_BLAZING_LIGHT         = 67247,

    // Argent Monk
    SPELL_FLURRY                = 67233,
    SPELL_PUMMEL                = 67235,
    SPELL_DIVINE_SHIELD         = 67251,
    SPELL_FINAL_MEDITATION      = 67255,

    // Argent Priestess
    SPELL_HOLY_SMITE            = 36176,
    SPELL_SHADOW_WORD_PAIN      = 34941,
    SPELL_FOUNTAIN_OF_LIGHT     = 67194,
    SPELL_MIND_CONTROL          = 67229,

    // Spell scripts
    SPELL_HAMMER_JUSTICE_STUN       = 66940,
    SPELL_HAMMER_RIGHTEOUS_CATCH    = 66904,
    SPELL_HAMMER_RIGHTEOUS_RETURN   = 66905,
    SPELL_REFLECTIVE_SHIELD_DAMAGE  = 33619
};

enum Events
{
    EVENT_DEFEATED = 1,
    EVENT_LEAVE,

    // Eadric the Pure
    EVENT_VENGEANCE,
    EVENT_RADIANCE,
    EVENT_HAMMER_OF_JUSTICE,
    EVENT_HAMMER_OF_THE_RIGHTEOUS,

    // Argent Confessor Paletress
    EVENT_SMITE,
    EVENT_HOLY_FIRE,
    EVENT_SUMMON_MEMORY,
    EVENT_RENEW,

    // Argent soldiers
    EVENT_SOLDIER_ABILITY_1,
    EVENT_SOLDIER_ABILITY_2,
    EVENT_SOLDIER_ABILITY_3,
    EVENT_SOLDIER_ABILITY_4
};

enum ArgentChallengeData
{
    DATA_DEFEATED = 1
};

uint8 constexpr MEMORY_HEALTH_PCT = 25;
uint8 constexpr REFLECTIVE_SHIELD_PCT = 25;

class OrientationCheck
{
    public:
        explicit OrientationCheck(Unit* _caster) : caster(_caster) { }
        bool operator()(WorldObject* object)
        {
            return !object->isInFront(caster, 2.5f) || !object->IsWithinDist(caster, 40.0f);
        }

    private:
        Unit* caster;
};

class spell_eadric_radiance : public SpellScriptLoader
{
    public:
        spell_eadric_radiance() : SpellScriptLoader("spell_eadric_radiance") { }
        class spell_eadric_radiance_SpellScript : public SpellScript
        {
            void FilterTargets(std::list<WorldObject*>& unitList)
            {
                unitList.remove_if(OrientationCheck(GetCaster()));
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_eadric_radiance_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
                OnObjectAreaTargetSelect.Register(&spell_eadric_radiance_SpellScript::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_eadric_radiance_SpellScript();
        }
};

// The two champions of the Argent Crusade surrender instead of dying
struct ArgentChampionAI : public ScriptedAI
{
    ArgentChampionAI(Creature* creature, uint8 defeatedText) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _fighting(false), _defeated(false), _defeatedText(defeatedText) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_FIGHT || _fighting)
            return;

        _fighting = true;
        me->SetFaction(FACTION_MONSTER);
        EngagePlayers(me);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_ARENA)
            me->SetFacingTo(ArenaCenter.GetOrientation());
    }

    void JustReachedHome() override
    {
        if (_fighting && !_defeated)
            EngagePlayers(me);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_fighting || _defeated)
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        damage = 0;
        _defeated = true;
        _events.Reset();
        _events.ScheduleEvent(EVENT_DEFEATED, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_defeated && !UpdateVictim())
            return;

        _events.Update(diff);

        if (!_defeated && me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DEFEATED:
                    me->InterruptNonMeleeSpells(true);
                    me->RemoveAllAuras();
                    me->SetReactState(REACT_PASSIVE);
                    me->CombatStop(true);
                    me->SetImmuneToAll(true);
                    me->SetFaction(FACTION_FRIENDLY);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveIdle();
                    Talk(_defeatedText);
                    OnDefeated();
                    if (Creature* announcer = _instance->GetCreature(DATA_ANNOUNCER))
                        announcer->AI()->DoAction(ACTION_ARGENT_CHAMPION_DEFEATED);
                    _events.ScheduleEvent(EVENT_LEAVE, 5s);
                    return;
                case EVENT_LEAVE:
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(POINT_GATE, GatePosition);
                    me->DespawnOrUnsummon(15s);
                    return;
                default:
                    ExecuteAbility(eventId);
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void ExecuteAbility(uint32 eventId) = 0;
    virtual void OnDefeated() { }

    InstanceScript* _instance;
    EventMap _events;
    bool _fighting;
    bool _defeated;

private:
    uint8 _defeatedText;
};

struct boss_eadric : public ArgentChampionAI
{
    boss_eadric(Creature* creature) : ArgentChampionAI(creature, SAY_EADRIC_DEFEATED) { }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_DEFEATED ? uint32(_defeated) : 0;
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_INTRO && !_fighting)
            Talk(SAY_EADRIC_INTRO);

        ArgentChampionAI::DoAction(action);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_EADRIC_AGGRO);
        _events.ScheduleEvent(EVENT_VENGEANCE, 2s);
        _events.ScheduleEvent(EVENT_RADIANCE, 16s);
        _events.ScheduleEvent(EVENT_HAMMER_OF_JUSTICE, 25s);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_EADRIC_SLAY);
    }

protected:
    void ExecuteAbility(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_VENGEANCE:
                DoCastSelf(SPELL_VENGEANCE);
                _events.Repeat(10s);
                break;
            case EVENT_RADIANCE:
                // Radiance and Hammer of Justice share a cooldown, the later one is tried again
                if (DoCastAOE(SPELL_RADIANCE) == SPELL_CAST_OK)
                {
                    Talk(EMOTE_EADRIC_RADIANCE);
                    _events.Repeat(24s);
                }
                else
                    _events.Repeat(1s);
                break;
            case EVENT_HAMMER_OF_JUSTICE:
            {
                Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 55.f, true);
                if (target && DoCast(target, SPELL_HAMMER_JUSTICE) == SPELL_CAST_OK)
                {
                    _hammerTargetGUID = target->GetGUID();
                    _events.Repeat(30s, 35s);
                    _events.ScheduleEvent(EVENT_HAMMER_OF_THE_RIGHTEOUS, 500ms);
                }
                else
                    _events.Repeat(1s);
                break;
            }
            case EVENT_HAMMER_OF_THE_RIGHTEOUS:
                if (Unit* target = ObjectAccessor::GetUnit(*me, _hammerTargetGUID))
                {
                    Talk(EMOTE_EADRIC_HAMMER_RIGHTEOUS, target);
                    Talk(SAY_EADRIC_HAMMER_RIGHTEOUS);
                    DoCast(target, SPELL_HAMMER_RIGHTEOUS);
                }
                break;
            default:
                break;
        }
    }

private:
    ObjectGuid _hammerTargetGUID;
};

struct boss_paletress : public ArgentChampionAI
{
    boss_paletress(Creature* creature) : ArgentChampionAI(creature, SAY_PALETRESS_DEFEATED), _memorySummoned(false) { }

    void DoAction(int32 action) override
    {
        if (action == ACTION_INTRO && !_fighting)
        {
            Talk(SAY_PALETRESS_INTRO_1);
            me->m_Events.AddEventAtOffset([this]()
            {
                if (!_fighting)
                    Talk(SAY_PALETRESS_INTRO_2);
            }, 8s);
        }
        else if (action == ACTION_START_FIGHT)
            Talk(SAY_PALETRESS_AGGRO);

        ArgentChampionAI::DoAction(action);
    }

    void Reset() override
    {
        ArgentChampionAI::Reset();
        _memorySummoned = false;
        DespawnMemory();
        _instance->SetData(DATA_SUPPRESSED_MEMORY, 0);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SMITE, 2s);
        _events.ScheduleEvent(EVENT_HOLY_FIRE, 9s, 12s);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_PALETRESS_SLAY);
    }

    void JustSummoned(Creature* summon) override
    {
        _memoryGUID = summon->GetGUID();
        DoZoneInCombat(summon);
    }

    // Called by the memory when it dies
    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_SUPPRESSED_MEMORY)
            return;

        _instance->SetData(DATA_SUPPRESSED_MEMORY, value);

        me->RemoveAurasDueToSpell(SPELL_SHIELD);
        _events.CancelEvent(EVENT_RENEW);
        Talk(SAY_PALETRESS_MEMORY_DIES);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        ArgentChampionAI::DamageTaken(attacker, damage);

        if (_fighting && !_defeated && !_memorySummoned && me->HealthBelowPctDamaged(MEMORY_HEALTH_PCT, damage))
        {
            _memorySummoned = true;
            _events.ScheduleEvent(EVENT_SUMMON_MEMORY, 1ms);
        }
    }

protected:
    void OnDefeated() override
    {
        DespawnMemory();
    }

    void ExecuteAbility(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SMITE:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true))
                    DoCast(target, SPELL_SMITE);
                _events.Repeat(5s, 7s);
                break;
            case EVENT_HOLY_FIRE:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true))
                    DoCast(target, SPELL_HOLY_FIRE);
                _events.Repeat(9s, 12s);
                break;
            case EVENT_SUMMON_MEMORY:
                Talk(SAY_PALETRESS_MEMORY);
                DoCastAOE(SPELL_HOLY_NOVA, true);
                DoCastSelf(SPELL_SHIELD, true);
                DoCastAOE(SPELL_SUMMON_MEMORY, true);
                DoCastSelf(SPELL_CONFESS);
                _events.ScheduleEvent(EVENT_RENEW, 6s, 9s);
                break;
            case EVENT_RENEW:
            {
                Creature* memory = ObjectAccessor::GetCreature(*me, _memoryGUID);
                DoCast(memory && memory->IsAlive() && roll_chance_i(50) ? memory : me, SPELL_RENEW);
                _events.Repeat(15s, 17s);
                break;
            }
            default:
                break;
        }
    }

private:
    void DespawnMemory()
    {
        if (Creature* memory = ObjectAccessor::GetCreature(*me, _memoryGUID))
            memory->DespawnOrUnsummon();
        _memoryGUID.Clear();
    }

    ObjectGuid _memoryGUID;
    bool _memorySummoned;
};

class npc_memory : public CreatureScript
{
public:
    npc_memory() : CreatureScript("npc_memory") { }

    struct npc_memoryAI : public ScriptedAI
    {
        npc_memoryAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            uiOldWoundsTimer = 12000;
            uiShadowPastTimer = 5000;
            uiWakingNightmare = 7000;
        }

        uint32 uiOldWoundsTimer;
        uint32 uiShadowPastTimer;
        uint32 uiWakingNightmare;

        void Reset() override
        {
            Initialize();
            // the memories are passive by default
            me->SetReactState(REACT_AGGRESSIVE);
        }

        void UpdateAI(uint32 uiDiff) override
        {
            if (!UpdateVictim())
                return;

            if (uiOldWoundsTimer <= uiDiff)
            {
                // melee range only, somebody who runs away in fear cannot be hit
                Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 5.0f, true);
                uiOldWoundsTimer = target && DoCast(target, SPELL_OLD_WOUNDS) == SPELL_CAST_OK ? 12000 : 1000;
            }else uiOldWoundsTimer -= uiDiff;

            if (uiWakingNightmare <= uiDiff)
            {
                if (DoCast(me, SPELL_WAKING_NIGHTMARE) == SPELL_CAST_OK)
                    Talk(EMOTE_WAKING_NIGHTMARE);
                uiWakingNightmare = 7000;
            }else uiWakingNightmare -= uiDiff;

            if (uiShadowPastTimer <= uiDiff)
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 1))
                {
                    if (target->IsAlive())
                        DoCast(target, SPELL_SHADOWS_PAST);
                }
                uiShadowPastTimer = 5000;
            }else uiShadowPastTimer -= uiDiff;

            DoMeleeAttackIfReady();
        }

        void JustDied(Unit* /*killer*/) override
        {
            if (TempSummon* summ = me->ToTempSummon())
                if (Unit* summoner = summ->GetSummoner())
                    if (summoner->IsAlive())
                        summoner->GetAI()->SetData(DATA_SUPPRESSED_MEMORY, me->GetEntry());
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetTrialOfTheChampionAI<npc_memoryAI>(creature);
    }
};

struct npc_argent_soldier : public ScriptedAI
{
    npc_argent_soldier(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _shielded(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void Reset() override
    {
        _events.Reset();
        _shielded = false;
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_ARENA)
            me->SetFacingTo(me->GetHomePosition().GetOrientation());
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_START_FIGHT)
            return;

        me->SetImmuneToAll(false);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SOLDIER_ABILITY_1, 2s, 5s);
        _events.ScheduleEvent(EVENT_SOLDIER_ABILITY_2, 6s, 9s);
        _events.ScheduleEvent(EVENT_SOLDIER_ABILITY_3, 12s, 15s);
        _events.ScheduleEvent(EVENT_SOLDIER_ABILITY_4, 18s, 22s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->GetEntry() != NPC_ARGENT_MONK || _shielded || damage < me->GetHealth())
            return;

        damage = 0;
        _shielded = true;
        DoCastSelf(SPELL_DIVINE_SHIELD, true);
        DoCastSelf(SPELL_FINAL_MEDITATION, true);
    }

    void JustDied(Unit* killer) override
    {
        CheerForWinner(me, killer);

        if (Creature* announcer = _instance->GetCreature(DATA_ANNOUNCER))
            announcer->AI()->DoAction(ACTION_ARGENT_SOLDIER_DIED);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (me->GetEntry())
            {
                case NPC_ARGENT_LIGHTWIELDER:
                    ExecuteLightwielderAbility(eventId);
                    break;
                case NPC_ARGENT_MONK:
                    ExecuteMonkAbility(eventId);
                    break;
                case NPC_ARGENT_PRIESTESS:
                    ExecutePriestessAbility(eventId);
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
    void ExecuteLightwielderAbility(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_SOLDIER_ABILITY_1:
                DoCastVictim(SPELL_CLEAVE);
                _events.Repeat(5s, 7s);
                break;
            case EVENT_SOLDIER_ABILITY_2:
                DoCastVictim(SPELL_UNBALANCING_STRIKE);
                _events.Repeat(10s, 14s);
                break;
            case EVENT_SOLDIER_ABILITY_3:
                if (Unit* target = DoSelectLowestHpFriendly(40.f))
                    DoCast(target, SPELL_BLAZING_LIGHT);
                _events.Repeat(12s, 15s);
                break;
            default:
                break;
        }
    }

    void ExecuteMonkAbility(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_SOLDIER_ABILITY_1:
                DoCastSelf(SPELL_FLURRY);
                _events.Repeat(15s, 20s);
                break;
            case EVENT_SOLDIER_ABILITY_2:
                DoCastVictim(SPELL_PUMMEL);
                _events.Repeat(8s, 11s);
                break;
            default:
                break;
        }
    }

    void ExecutePriestessAbility(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_SOLDIER_ABILITY_1:
                DoCastVictim(SPELL_HOLY_SMITE);
                _events.Repeat(4s, 5s);
                break;
            case EVENT_SOLDIER_ABILITY_2:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.f, true, true, -int32(SPELL_SHADOW_WORD_PAIN)))
                    DoCast(target, SPELL_SHADOW_WORD_PAIN);
                _events.Repeat(8s, 12s);
                break;
            case EVENT_SOLDIER_ABILITY_3:
                DoCastSelf(SPELL_FOUNTAIN_OF_LIGHT);
                _events.Repeat(45s);
                break;
            case EVENT_SOLDIER_ABILITY_4:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.f, true, false))
                    DoCast(target, SPELL_MIND_CONTROL);
                _events.Repeat(22s, 26s);
                break;
            default:
                break;
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _shielded;
};

// 66867 - Hammer of the Righteous (damage: 66903, 67680)
class spell_eadric_hammer_of_the_righteous : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_HAMMER_JUSTICE_STUN, SPELL_HAMMER_RIGHTEOUS_CATCH });
    }

    void HandleCatch()
    {
        // Players that are no longer stunned catch the hammer and can throw it back
        Unit* target = GetHitUnit();
        if (!target || target->HasAura(SPELL_HAMMER_JUSTICE_STUN))
            return;

        SetHitDamage(0);
        // the spell accepts only enemies of its caster, a player cannot cast it on himself
        GetCaster()->CastSpell(target, SPELL_HAMMER_RIGHTEOUS_CATCH, true);
    }

    void Register() override
    {
        OnHit.Register(&spell_eadric_hammer_of_the_righteous::HandleCatch);
    }
};

// 66905 - Hammer of the Righteous (thrown back by a player)
class spell_eadric_hammer_of_the_righteous_return : public SpellScript
{
public:
    spell_eadric_hammer_of_the_righteous_return() : _wasDefeated(false) { }

private:
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_EADRIC_ACHIEVEMENT });
    }

    bool IsDefeated() const
    {
        Creature* eadric = GetHitCreature();
        return eadric && eadric->IsAIEnabled() && eadric->AI()->GetData(DATA_DEFEATED);
    }

    void HandleBeforeHit()
    {
        _wasDefeated = IsDefeated();
    }

    void HandleAfterHit()
    {
        // The Faceroller: defeated by his own hammer
        if (!_wasDefeated && IsDefeated())
            GetHitCreature()->CastSpell(nullptr, SPELL_EADRIC_ACHIEVEMENT, true);
    }

    void Register() override
    {
        BeforeHit.Register(&spell_eadric_hammer_of_the_righteous_return::HandleBeforeHit);
        AfterHit.Register(&spell_eadric_hammer_of_the_righteous_return::HandleAfterHit);
    }

    bool _wasDefeated;
};

// 66515 - Reflective Shield
class spell_paletress_reflective_shield : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_REFLECTIVE_SHIELD_DAMAGE });
    }

    void HandleReflect(AuraEffect* /*aurEff*/, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* attacker = dmgInfo.GetAttacker();
        if (!attacker || attacker == GetTarget())
            return;

        int32 const damage = CalculatePct(int32(absorbAmount), REFLECTIVE_SHIELD_PCT);
        GetTarget()->CastSpell(attacker, SPELL_REFLECTIVE_SHIELD_DAMAGE, CastSpellExtraArgs(true).AddSpellBP0(damage));
    }

    void Register() override
    {
        AfterEffectAbsorb.Register(&spell_paletress_reflective_shield::HandleReflect, EFFECT_0);
    }
};

uint32 const memorySpellId[25] =
{
    SPELL_MEMORY_ALGALON,
    SPELL_MEMORY_ARCHIMONDE,
    SPELL_MEMORY_CHROMAGGUS,
    SPELL_MEMORY_CYANIGOSA,
    SPELL_MEMORY_DELRISSA,
    SPELL_MEMORY_ECK,
    SPELL_MEMORY_ENTROPIUS,
    SPELL_MEMORY_GRUUL,
    SPELL_MEMORY_HAKKAR,
    SPELL_MEMORY_HEIGAN,
    SPELL_MEMORY_HEROD,
    SPELL_MEMORY_HOGGER,
    SPELL_MEMORY_IGNIS,
    SPELL_MEMORY_ILLIDAN,
    SPELL_MEMORY_INGVAR,
    SPELL_MEMORY_KALITHRESH,
    SPELL_MEMORY_LUCIFRON,
    SPELL_MEMORY_MALCHEZAAR,
    SPELL_MEMORY_MUTANUS,
    SPELL_MEMORY_ONYXIA,
    SPELL_MEMORY_THUNDERAAN,
    SPELL_MEMORY_VANCLEEF,
    SPELL_MEMORY_VASHJ,
    SPELL_MEMORY_VEKNILASH,
    SPELL_MEMORY_VEZAX
};

// 66545 - Summon Memory
class spell_paletress_summon_memory : public SpellScriptLoader
{
    public:
        spell_paletress_summon_memory() : SpellScriptLoader("spell_paletress_summon_memory") { }

        class spell_paletress_summon_memory_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo(memorySpellId);
            }

            void FilterTargets(std::list<WorldObject*>& targets)
            {
                if (targets.empty())
                    return;

                WorldObject* target = Trinity::Containers::SelectRandomContainerElement(targets);
                targets.clear();
                targets.push_back(target);
            }

            void HandleScript(SpellEffIndex /*effIndex*/)
            {
                GetHitUnit()->CastSpell(GetHitUnit(), memorySpellId[urand(0, 24)], GetCaster()->GetGUID());
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_paletress_summon_memory_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
                OnEffectHitTarget.Register(&spell_paletress_summon_memory_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_paletress_summon_memory_SpellScript();
        }
};
}

void AddSC_boss_argent_challenge()
{
    using namespace TrialOfTheChampion;
    using namespace TrialOfTheChampion::ArgentChallenge;
    RegisterTrialOfTheChampionCreatureAI(boss_eadric);
    new spell_eadric_radiance();
    RegisterTrialOfTheChampionCreatureAI(boss_paletress);
    new npc_memory();
    RegisterTrialOfTheChampionCreatureAI(npc_argent_soldier);
    RegisterSpellScript(spell_eadric_hammer_of_the_righteous);
    RegisterSpellScript(spell_eadric_hammer_of_the_righteous_return);
    RegisterSpellScript(spell_paletress_reflective_shield);
    new spell_paletress_summon_memory();
}
