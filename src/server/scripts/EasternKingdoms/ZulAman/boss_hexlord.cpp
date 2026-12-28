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
#include "Containers.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "zulaman.h"

namespace ZulAman::HexlordMalacrass
{
enum Texts
{
    SAY_AGGRO                       = 0,
    SAY_SLAY                        = 1,
    SAY_SPIRIT_BOLTS                = 2,
    SAY_SIPHON_SOUL                 = 3,
    SAY_ADD_DIED                    = 4,
    SAY_DEATH                       = 5
};

enum Spells
{
    SPELL_SPIRIT_BOLTS              = 43383,
    SPELL_DRAIN_POWER               = 44131,
    SPELL_SIPHON_SOUL               = 43501,
    SPELL_BERSERK                   = 45078,

    // Death Knight
    SPELL_PLAGUE_STRIKE             = 61600,
    SPELL_DEATH_AND_DECAY           = 61603,
    SPELL_BLOOD_WORM                = 97628,

    // Druid
    SPELL_TYPHOON                   = 97637,
    SPELL_MOONFIRE                  = 43545,
    SPELL_LIFEBLOOM                 = 43421,

    // Hunter
    SPELL_EXPLOSIVE_TRAP            = 43444,
    SPELL_FREEZING_TRAP             = 43447,
    SPELL_SNAKE_TRAP                = 43449,

    // Mage
    SPELL_FROST_NOVA                = 43426,
    SPELL_FROSTBOLT                 = 43428,
    SPELL_ICE_LANCE                 = 43427,

    // Paladin
    SPELL_AVENGING_WRATH            = 43430,
    SPELL_CONSECRATION              = 43429,
    SPELL_HOLY_LIGHT                = 43451,

    // Priest
    SPELL_FLASH_HEAL                = 43431,
    SPELL_PSYCHIC_SCREAM            = 43432,
    SPELL_SHADOW_WORD_PAIN          = 97642,

    // Rogue
    SPELL_SMOKE_BOMB                = 97643,
    SPELL_WOUND_POISON              = 43461,
    SPELL_SLICE_AND_DICE            = 43547,

    // Shaman
    SPELL_CHAIN_LIGHTNING           = 43435,
    SPELL_FIRE_NOVA_TOTEM           = 43436,
    SPELL_HEALING_WAVE              = 43548,

    // Warlock
    SPELL_BANE_OF_DOOM              = 43439,
    SPELL_UNSTABLE_AFFLICTION       = 43522,
    SPELL_RAIN_OF_FIRE              = 43440,

    // Warrior
    SPELL_MORTAL_STRIKE             = 43441,
    SPELL_SPELL_REFLECTION          = 43443,
    SPELL_HEROIC_LEAP               = 97521,

    // Alyson Antille
    SPELL_ARCANE_TORRENT            = 33390,
    SPELL_ALYSON_FLASH_HEAL         = 43575,
    SPELL_EMPOWERED_SMITE           = 97510,

    // Slither
    SPELL_VENOM_SPIT                = 43579,

    // Gazakroth
    SPELL_FIREBOLT                  = 43584,

    // Darkheart
    SPELL_PSYCHIC_WAIL              = 43590,
    SPELL_SOUL_WAIL                 = 97511,

    // Fire Nova Totem
    SPELL_FIRE_NOVA                 = 43464,

    // Blood Worm
    SPELL_BLOOD_WORM_HEAL           = 97630
};

enum Events
{
    // Hex Lord Malacrass
    EVENT_SPIRIT_BOLTS = 1,
    EVENT_SIPHON_SOUL,
    EVENT_DRAIN_POWER,
    EVENT_STOLEN_ABILITY_1,
    EVENT_STOLEN_ABILITY_2,
    EVENT_STOLEN_ABILITY_3,
    EVENT_BERSERK,

    // Minions
    EVENT_PRIMARY_ABILITY,
    EVENT_SECONDARY_ABILITY,
    EVENT_TERTIARY_ABILITY,

    // Fire Nova Totem
    EVENT_FIRE_NOVA
};

enum EventGroups
{
    EVENT_GROUP_STOLEN_ABILITIES = 1
};

enum Creatures
{
    NPC_SIPHON_SOUL_TRIGGER         = 22515
};

uint8 constexpr DRAIN_POWER_HEALTH_PCT = 80;
uint8 constexpr MAX_STOLEN_ABILITIES = 3;
float constexpr BLOOD_WORM_CONTACT_RANGE = 3.f;

enum class AbilityTarget : uint8
{
    Self,
    Victim,
    RandomPlayer
};

struct StolenAbility
{
    uint32 SpellId;
    AbilityTarget Target;
    Seconds Cooldown;
};

struct StolenAbilitySet
{
    uint8 Class;
    StolenAbility Abilities[MAX_STOLEN_ABILITIES];
};

StolenAbilitySet const StolenAbilities[] =
{
    { CLASS_WARRIOR,      { { SPELL_MORTAL_STRIKE,    AbilityTarget::Victim,       6s  }, { SPELL_SPELL_REFLECTION,  AbilityTarget::Self,         12s }, { SPELL_HEROIC_LEAP,         AbilityTarget::RandomPlayer, 45s } } },
    { CLASS_PALADIN,      { { SPELL_CONSECRATION,     AbilityTarget::Self,         12s }, { SPELL_AVENGING_WRATH,    AbilityTarget::Self,         30s }, { SPELL_HOLY_LIGHT,          AbilityTarget::Self,         10s } } },
    { CLASS_HUNTER,       { { SPELL_EXPLOSIVE_TRAP,   AbilityTarget::Self,         12s }, { SPELL_FREEZING_TRAP,     AbilityTarget::Self,         14s }, { SPELL_SNAKE_TRAP,          AbilityTarget::Self,         16s } } },
    { CLASS_ROGUE,        { { SPELL_WOUND_POISON,     AbilityTarget::Victim,       3s  }, { SPELL_SLICE_AND_DICE,    AbilityTarget::Self,         30s }, { SPELL_SMOKE_BOMB,          AbilityTarget::RandomPlayer, 14s } } },
    { CLASS_PRIEST,       { { SPELL_FLASH_HEAL,       AbilityTarget::Self,         10s }, { SPELL_PSYCHIC_SCREAM,    AbilityTarget::Self,         14s }, { SPELL_SHADOW_WORD_PAIN,    AbilityTarget::RandomPlayer, 6s  } } },
    { CLASS_DEATH_KNIGHT, { { SPELL_PLAGUE_STRIKE,    AbilityTarget::Victim,       6s  }, { SPELL_DEATH_AND_DECAY,   AbilityTarget::RandomPlayer, 12s }, { SPELL_BLOOD_WORM,          AbilityTarget::Self,         15s } } },
    { CLASS_SHAMAN,       { { SPELL_CHAIN_LIGHTNING,  AbilityTarget::RandomPlayer, 7s  }, { SPELL_FIRE_NOVA_TOTEM,   AbilityTarget::Self,         14s }, { SPELL_HEALING_WAVE,        AbilityTarget::Self,         10s } } },
    { CLASS_MAGE,         { { SPELL_FROSTBOLT,        AbilityTarget::RandomPlayer, 5s  }, { SPELL_FROST_NOVA,        AbilityTarget::Self,         14s }, { SPELL_ICE_LANCE,           AbilityTarget::RandomPlayer, 6s  } } },
    { CLASS_WARLOCK,      { { SPELL_BANE_OF_DOOM,     AbilityTarget::RandomPlayer, 30s }, { SPELL_UNSTABLE_AFFLICTION, AbilityTarget::RandomPlayer, 8s }, { SPELL_RAIN_OF_FIRE,       AbilityTarget::RandomPlayer, 12s } } },
    { CLASS_DRUID,        { { SPELL_MOONFIRE,         AbilityTarget::RandomPlayer, 6s  }, { SPELL_TYPHOON,           AbilityTarget::Victim,       12s }, { SPELL_LIFEBLOOM,           AbilityTarget::Self,         12s } } }
};

struct boss_hexlord_malacrass : public BossAI
{
    boss_hexlord_malacrass(Creature* creature) : BossAI(creature, DATA_HEXLORD_MALACRASS), _stolenAbilities(nullptr) { }

    void Reset() override
    {
        _Reset();
        _stolenAbilities = nullptr;
        _drainingPower = false;
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);

        for (Creature* minion : GetMinions())
            if (minion->IsAlive())
                DoZoneInCombat(minion);

        events.ScheduleEvent(EVENT_SPIRIT_BOLTS, 15s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        Talk(SAY_DEATH);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        BossAI::EnterEvadeMode(why);

        for (Creature* minion : GetMinions())
            if (!minion->IsAlive())
                minion->Respawn();
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_MALACRASS_MINION_DIED && me->IsEngaged())
            Talk(SAY_ADD_DIED);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_drainingPower && me->HealthBelowPctDamaged(DRAIN_POWER_HEALTH_PCT, damage))
        {
            _drainingPower = true;
            events.ScheduleEvent(EVENT_DRAIN_POWER, 1s);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SPIRIT_BOLTS:
                    events.CancelEventGroup(EVENT_GROUP_STOLEN_ABILITIES);
                    _stolenAbilities = nullptr;
                    Talk(SAY_SPIRIT_BOLTS);
                    DoCastSelf(SPELL_SPIRIT_BOLTS);
                    events.ScheduleEvent(EVENT_SIPHON_SOUL, 6s);
                    events.Repeat(36s);
                    break;
                case EVENT_SIPHON_SOUL:
                    SiphonSoul();
                    break;
                case EVENT_DRAIN_POWER:
                    DoCastSelf(SPELL_DRAIN_POWER, true);
                    events.Repeat(30s);
                    break;
                case EVENT_STOLEN_ABILITY_1:
                case EVENT_STOLEN_ABILITY_2:
                case EVENT_STOLEN_ABILITY_3:
                    UseStolenAbility(eventId);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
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
    std::vector<Creature*> GetMinions() const
    {
        std::vector<Creature*> minions;
        for (uint32 entry : MalacrassMinions)
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, entry, 100.f);
            minions.insert(minions.end(), creatures.begin(), creatures.end());
        }

        return minions;
    }

    void SiphonSoul()
    {
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true);
        if (!target)
            return;

        Talk(SAY_SIPHON_SOUL);

        // The spell is channeled for 30 seconds. A trigger channels it so that Malacrass can use the stolen abilities meanwhile.
        if (Creature* trigger = DoSummon(NPC_SIPHON_SOUL_TRIGGER, me->GetPosition(), 30000, TEMPSUMMON_TIMED_DESPAWN))
        {
            trigger->SetReactState(REACT_PASSIVE);
            trigger->GetMotionMaster()->MoveFollow(me, 0.f, 0.f);
            trigger->CastSpell(target, SPELL_SIPHON_SOUL, true);
        }

        for (StolenAbilitySet const& abilities : StolenAbilities)
        {
            if (abilities.Class != target->getClass())
                continue;

            _stolenAbilities = &abilities;
            events.ScheduleEvent(EVENT_STOLEN_ABILITY_1, 2s, EVENT_GROUP_STOLEN_ABILITIES);
            events.ScheduleEvent(EVENT_STOLEN_ABILITY_2, 5s, EVENT_GROUP_STOLEN_ABILITIES);
            events.ScheduleEvent(EVENT_STOLEN_ABILITY_3, 8s, EVENT_GROUP_STOLEN_ABILITIES);
            break;
        }
    }

    void UseStolenAbility(uint32 eventId)
    {
        if (!_stolenAbilities)
            return;

        StolenAbility const& ability = _stolenAbilities->Abilities[eventId - EVENT_STOLEN_ABILITY_1];
        SpellCastResult result = SPELL_CAST_OK;
        switch (ability.Target)
        {
            case AbilityTarget::Self:
                result = DoCastSelf(ability.SpellId);
                break;
            case AbilityTarget::Victim:
                result = DoCastVictim(ability.SpellId);
                break;
            case AbilityTarget::RandomPlayer:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 40.f, true))
                    result = DoCast(target, ability.SpellId);
                break;
            default:
                break;
        }

        // Some abilities share a cooldown, Avenging Wrath was always refused after Consecration
        events.ScheduleEvent(eventId, result == SPELL_FAILED_NOT_READY ? 1s : ability.Cooldown, EVENT_GROUP_STOLEN_ABILITIES);
    }

    StolenAbilitySet const* _stolenAbilities;
    bool _drainingPower = false;
};

struct npc_hexlord_malacrass_minion : public ScriptedAI
{
    npc_hexlord_malacrass_minion(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (Creature* malacrass = _instance->GetCreature(DATA_HEXLORD_MALACRASS))
            if (malacrass->IsAlive() && !malacrass->IsEngaged())
                DoZoneInCombat(malacrass);

        _events.ScheduleEvent(EVENT_PRIMARY_ABILITY, 2s, 4s);
        _events.ScheduleEvent(EVENT_SECONDARY_ABILITY, 8s, 12s);
        _events.ScheduleEvent(EVENT_TERTIARY_ABILITY, 15s, 20s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Creature* malacrass = _instance->GetCreature(DATA_HEXLORD_MALACRASS))
            if (malacrass->IsAIEnabled())
                malacrass->AI()->DoAction(ACTION_MALACRASS_MINION_DIED);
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
                case NPC_ALYSON_ANTILLE:
                    HandleAlyson(eventId);
                    break;
                case NPC_SLITHER:
                    HandleRangedAttack(eventId, SPELL_VENOM_SPIT, 6s);
                    break;
                case NPC_GAZAKROTH:
                    HandleRangedAttack(eventId, SPELL_FIREBOLT, 2s);
                    break;
                case NPC_DARKHEART:
                    HandleDarkheart(eventId);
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
    void HandleAlyson(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_PRIMARY_ABILITY:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
                    DoCast(target, SPELL_EMPOWERED_SMITE);
                _events.Repeat(4s, 6s);
                break;
            case EVENT_SECONDARY_ABILITY:
            {
                Unit* healTarget = me->IsFullHealth() ? nullptr : me;
                if (Creature* malacrass = _instance->GetCreature(DATA_HEXLORD_MALACRASS))
                    if (malacrass->IsAlive() && !malacrass->IsFullHealth() && malacrass->GetHealthPct() < me->GetHealthPct())
                        healTarget = malacrass;

                if (healTarget)
                    DoCast(healTarget, SPELL_ALYSON_FLASH_HEAL);
                _events.Repeat(8s, 12s);
                break;
            }
            case EVENT_TERTIARY_ABILITY:
                DoCastSelf(SPELL_ARCANE_TORRENT);
                _events.Repeat(15s, 20s);
                break;
            default:
                break;
        }
    }

    void HandleDarkheart(uint32 eventId)
    {
        switch (eventId)
        {
            case EVENT_PRIMARY_ABILITY:
                DoCastSelf(SPELL_SOUL_WAIL);
                _events.Repeat(6s, 8s);
                break;
            case EVENT_SECONDARY_ABILITY:
                DoCastSelf(SPELL_PSYCHIC_WAIL);
                _events.Repeat(14s, 18s);
                break;
            default:
                break;
        }
    }

    void HandleRangedAttack(uint32 eventId, uint32 spellId, Milliseconds cooldown)
    {
        if (eventId != EVENT_PRIMARY_ABILITY)
            return;

        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.f, true))
            DoCast(target, spellId);
        _events.Repeat(cooldown);
    }

    InstanceScript* _instance;
    EventMap _events;
};

struct npc_hexlord_malacrass_fire_nova_totem : public ScriptedAI
{
    npc_hexlord_malacrass_fire_nova_totem(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        // The totem explodes unless it gets destroyed in time
        _events.ScheduleEvent(EVENT_FIRE_NOVA, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_FIRE_NOVA)
            {
                DoCastSelf(SPELL_FIRE_NOVA);
                me->DespawnOrUnsummon(1s);
            }
        }
    }

private:
    EventMap _events;
};

// The worms crawl back to Malacrass and heal him when they reach him
struct npc_hexlord_malacrass_blood_worm : public ScriptedAI
{
    npc_hexlord_malacrass_blood_worm(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _checkTimer(500), _consumed(false)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        if (Creature* malacrass = _instance->GetCreature(DATA_HEXLORD_MALACRASS))
            me->GetMotionMaster()->MoveFollow(malacrass, 0.f, 0.f);
        me->DespawnOrUnsummon(1min);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _consumed = true; // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        if (_consumed)
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 500;

        Creature* malacrass = _instance->GetCreature(DATA_HEXLORD_MALACRASS);
        if (!malacrass || !malacrass->IsAlive() || !malacrass->IsEngaged())
        {
            _consumed = true;
            me->DespawnOrUnsummon();
        }
        else if (me->IsWithinDist(malacrass, BLOOD_WORM_CONTACT_RANGE))
        {
            _consumed = true;
            DoCastSelf(SPELL_BLOOD_WORM_HEAL, true);
            me->DespawnOrUnsummon(1s);
        }
    }

private:
    InstanceScript* _instance;
    uint32 _checkTimer;
    bool _consumed;
};

// 97628 - Blood Worm
class spell_hexlord_malacrass_blood_worm : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (!targets.empty())
            Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hexlord_malacrass_blood_worm::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_hex_lord_malacrass()
{
    using namespace ZulAman;
    using namespace ZulAman::HexlordMalacrass;
    RegisterZulAamanCreatureAI(boss_hexlord_malacrass);
    RegisterZulAamanCreatureAI(npc_hexlord_malacrass_minion);
    RegisterZulAamanCreatureAI(npc_hexlord_malacrass_fire_nova_totem);
    RegisterZulAamanCreatureAI(npc_hexlord_malacrass_blood_worm);
    RegisterSpellScript(spell_hexlord_malacrass_blood_worm);
}
