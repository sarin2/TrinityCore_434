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
    SPELL_COLOR_COMBINATION_1   = 105420,
    SPELL_COLOR_COMBINATION_2   = 105435,
    SPELL_COLOR_COMBINATION_3   = 105436,
    SPELL_COLOR_COMBINATION_4   = 105437,
    SPELL_COLOR_COMBINATION_5   = 105439,
    SPELL_COLOR_COMBINATION_6   = 105440,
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
    SPELL_TRANSFUSION           = 103969,

    // Maw of Shu'ma, a beam of light in the color of the pit
    SPELL_COLOR_KEY_BLUE        = 105473,
    SPELL_COLOR_KEY_RED         = 105474,
    SPELL_COLOR_KEY_GREEN       = 105475,
    SPELL_COLOR_KEY_YELLOW      = 105476,
    SPELL_COLOR_KEY_PURPLE      = 105477,
    SPELL_COLOR_KEY_BLACK       = 105478,

    // Mana Void
    SPELL_MANA_VOID_LEECH       = 105530,
    SPELL_MANA_DIFFUSION        = 105539,

    // Forgotten One
    SPELL_PSYCHIC_SLICE         = 105671,

    // Dark Globule on the way to Yor'sahj
    SPELL_BLACK_BLOOD_TRASH     = 110746,
    SPELL_PSYCHIC_SLICE_TRASH   = 108922,

    // Player
    SPELL_DEEP_CORRUPTION_STACK = 103628,
    SPELL_DEEP_CORRUPTION_BURST = 105173
};

// The blood which gushes out of the pits
enum SpellVisuals
{
    SPELL_VISUAL_FOUNTAIN_GREEN     = 22155,
    SPELL_VISUAL_FOUNTAIN_BLACK     = 22159,
    SPELL_VISUAL_FOUNTAIN_PURPLE    = 22160,
    SPELL_VISUAL_FOUNTAIN_RED       = 22161,
    SPELL_VISUAL_FOUNTAIN_YELLOW    = 22162,
    SPELL_VISUAL_FOUNTAIN_BLUE      = 22163
};

enum Events
{
    // Yor'sahj the Unsleeping
    EVENT_VOID_BOLT = 1,
    EVENT_RETURN_TO_CENTER,
    EVENT_CALL_GLOBULES,
    EVENT_OPEN_PITS,
    EVENT_SUMMON_GLOBULES,
    EVENT_DEEP_CORRUPTION,
    EVENT_SEARING_BLOOD,
    EVENT_DIGESTIVE_ACID,
    EVENT_MANA_VOID,
    EVENT_FORGOTTEN_ONES,
    EVENT_BERSERK,

    // Globules
    EVENT_CRAWL,

    // Forgotten One and Dark Globule on the way to Yor'sahj
    EVENT_PSYCHIC_SLICE,
    EVENT_SPAWN_FORGOTTEN_ONES
};

enum EventGroups
{
    // Everything that he does not use while the globules are on their way
    EVENT_GROUP_ATTACKS         = 1
};

enum Data
{
    // The value is the entry of the globule
    DATA_GLOBULE_ABSORBED       = 1
};

enum MovePoints
{
    POINT_YORSAHJ               = 1,
    POINT_CENTER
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
    uint32 ColorKeySpellId;
    uint32 FountainVisualId;
    float PitAngle;
    float PitDistance;
};

// The order equals the enum Globules
static GlobuleInfo const GlobuleData[MAX_GLOBULES] =
{
    { NPC_SHADOWED_GLOBULE, SPELL_SHADOWED_BLOOD, SPELL_COLOR_KEY_PURPLE, SPELL_VISUAL_FOUNTAIN_PURPLE, 5.878f, 112.2f },
    { NPC_GLOWING_GLOBULE,  SPELL_GLOWING_BLOOD,  SPELL_COLOR_KEY_YELLOW, SPELL_VISUAL_FOUNTAIN_YELLOW, 2.740f, 110.0f },
    { NPC_COBALT_GLOBULE,   SPELL_COBALT_BLOOD,   SPELL_COLOR_KEY_BLUE,   SPELL_VISUAL_FOUNTAIN_BLUE,   5.121f, 112.0f },
    { NPC_DARK_GLOBULE,     SPELL_BLACK_BLOOD,    SPELL_COLOR_KEY_BLACK,  SPELL_VISUAL_FOUNTAIN_BLACK,  4.320f, 111.3f },
    { NPC_CRIMSON_GLOBULE,  SPELL_CRIMSON_BLOOD,  SPELL_COLOR_KEY_RED,    SPELL_VISUAL_FOUNTAIN_RED,    0.393f, 112.0f },
    { NPC_ACIDIC_GLOBULE,   SPELL_ACIDIC_BLOOD,   SPELL_COLOR_KEY_GREEN,  SPELL_VISUAL_FOUNTAIN_GREEN,  1.161f, 111.3f }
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

struct ColorCombination
{
    uint32 SpellId;
    std::array<Globules, 4> Colors;
};

// The last color only appears in heroic difficulty. The order equals the order of the emotes
static constexpr std::array<ColorCombination, 6> const ColorCombinations =
{{
    { SPELL_COLOR_COMBINATION_1, {{ GLOBULE_SHADOWED, GLOBULE_ACIDIC,  GLOBULE_COBALT,  GLOBULE_DARK     }} },
    { SPELL_COLOR_COMBINATION_2, {{ GLOBULE_ACIDIC,   GLOBULE_CRIMSON, GLOBULE_DARK,    GLOBULE_COBALT   }} },
    { SPELL_COLOR_COMBINATION_3, {{ GLOBULE_ACIDIC,   GLOBULE_GLOWING, GLOBULE_CRIMSON, GLOBULE_DARK     }} },
    { SPELL_COLOR_COMBINATION_4, {{ GLOBULE_SHADOWED, GLOBULE_COBALT,  GLOBULE_GLOWING, GLOBULE_ACIDIC   }} },
    { SPELL_COLOR_COMBINATION_5, {{ GLOBULE_COBALT,   GLOBULE_DARK,    GLOBULE_GLOWING, GLOBULE_SHADOWED }} },
    { SPELL_COLOR_COMBINATION_6, {{ GLOBULE_SHADOWED, GLOBULE_CRIMSON, GLOBULE_DARK,    GLOBULE_GLOWING  }} }
}};

static constexpr float const FountainDuration       = 10.f; // seconds
static constexpr float const AbsorbDistance         = 5.f;
static constexpr float const ForgottenOneDistance   = 40.f;
static constexpr float const ManaVoidRange          = 30.f;
static constexpr float const TrashSummonDistance    = 6.f;

struct boss_yorsahj_the_unsleeping : public BossAI
{
    boss_yorsahj_the_unsleeping(Creature* creature) : BossAI(creature, DATA_YORSAHJ_THE_UNSLEEPING), _combination(ColorCombinations.size()) { }

    void Reset() override
    {
        BossAI::Reset();
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) != IN_PROGRESS)
            return;

        // The shallow pool in the center must not slow him down
        me->SetSpeed(MOVE_SWIM, me->GetSpeed(MOVE_RUN));
        TalkWithTranslation(me, SAY_AGGRO, SAY_AGGRO + 1);
        for (ColorPair const& pair : ColorPairs)
            instance->DoUpdateWorldState(pair.WorldStateId, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        events.ScheduleEvent(EVENT_VOID_BOLT, 6s, EVENT_GROUP_ATTACKS);
        events.ScheduleEvent(EVENT_RETURN_TO_CENTER, 20s + 700ms);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        _globules.clear();
        summons.DespawnAll();
        _EnterEvadeMode();
        CleanUp();
        me->SetReactState(REACT_AGGRESSIVE);
        instance->SetBossState(DATA_YORSAHJ_THE_UNSLEEPING, FAIL);
        _DespawnAtEvade(10s);
    }

    void JustDied(Unit* killer) override
    {
        _globules.clear();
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
            case NPC_MAW_OF_SHUMA:
                summon->SetReactState(REACT_PASSIVE);
                break;
            default:
                break;
        }
    }

    // A globule died, the remaining ones can no longer be damaged
    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        BossAI::SummonedCreatureDies(summon, killer);
        if (_globules.count(summon->GetEntry()))
            DoCastAOE(SPELL_FUSED, true);
        RemoveGlobule(summon->GetEntry());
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

        RemoveGlobule(value);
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
            case EVENT_RETURN_TO_CENTER:
                if (!_globules.empty())
                {
                    events.Repeat(1s); // the last wave has not arrived yet
                    break;
                }
                PrepareCall();
                events.ScheduleEvent(EVENT_CALL_GLOBULES, 1s + 300ms);
                events.Repeat(IsHeroic() ? 75s : 90s);
                break;
            case EVENT_CALL_GLOBULES:
                if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE)
                {
                    events.Repeat(100ms); // still on his way to the center
                    break;
                }
                // He sways like in a fight until the last globule is gone
                me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY_UNARMED);
                DoCastSelf(ColorCombinations[_combination].SpellId);
                Talk(uint8(SAY_ANNOUNCE_COLORS + _combination * 2 + (IsHeroic() ? 1 : 0)));
                TalkWithTranslation(me, SAY_SUMMON_GLOBULES, SAY_SUMMON_GLOBULES + 1);
                events.ScheduleEvent(EVENT_OPEN_PITS, 1s);
                events.ScheduleEvent(EVENT_SUMMON_GLOBULES, 8s);
                break;
            case EVENT_OPEN_PITS:
                OpenPits();
                break;
            case EVENT_SUMMON_GLOBULES:
                ForEachColor([this](GlobuleInfo const& globule)
                {
                    if (!DoSummon(globule.Entry, GetArenaPosition(globule.PitAngle, globule.PitDistance), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN))
                        RemoveGlobule(globule.Entry);
                });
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
                Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit)
                {
                    return unit->GetTypeId() == TYPEID_PLAYER && unit->GetPowerType() == POWER_MANA && me->GetExactDist(unit) < ManaVoidRange;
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
    // Glowing Blood halves the cooldowns
    Milliseconds GetCooldown(Milliseconds normal, Milliseconds glowing) const
    {
        return me->HasAura(SPELL_GLOWING_BLOOD) ? glowing : normal;
    }

    void CleanUp()
    {
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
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
        pos.m_positionZ += 15.0f; // the floor rises towards the walls
        me->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
        pos.SetOrientation(pos.GetAngle(&YorsahjCenterPosition));
        return pos;
    }

    template<class Action>
    void ForEachColor(Action action)
    {
        for (uint8 i = 0; i < (IsHeroic() ? 4 : 3); ++i)
            action(GlobuleData[ColorCombinations[_combination].Colors[i]]);
    }

    // He runs to the center of the maw and stays there until the last globule is gone, even his former powers rest
    void PrepareCall()
    {
        // The same combination does not appear twice in a row
        uint32 const lastCombination = _combination;
        _combination = urand(0, ColorCombinations.size() - 1);
        if (_combination == lastCombination)
            _combination = (_combination + urand(1, ColorCombinations.size() - 1)) % ColorCombinations.size();

        events.CancelEventGroup(EVENT_GROUP_ATTACKS);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->MovePoint(POINT_CENTER, YorsahjCenterPosition);

        _absorbedGlobules.clear();
        ForEachColor([this](GlobuleInfo const& globule)
        {
            // The bolts of his call fly to these creatures
            Creature* pit = DoSummon(NPC_MAW_OF_SHUMA, GetArenaPosition(globule.PitAngle, globule.PitDistance), 40 * IN_MILLISECONDS, TEMPSUMMON_TIMED_DESPAWN);
            _globules[globule.Entry] = pit ? pit->GetGUID() : ObjectGuid::Empty;
        });
    }

    void OpenPits()
    {
        ForEachColor([this](GlobuleInfo const& globule)
        {
            if (Creature* pit = ObjectAccessor::GetCreature(*me, _globules[globule.Entry]))
            {
                pit->CastSpell(pit, globule.ColorKeySpellId, true);
                pit->SendPlaySpellVisual(globule.FountainVisualId, pit, pit->GetPosition(), FountainDuration, 0, 0, true);
            }
        });
    }

    // The fight goes on as soon as the last globule of the wave has been absorbed or killed
    void RemoveGlobule(uint32 entry)
    {
        if (!_globules.erase(entry) || !_globules.empty())
            return;

        // He stays in the center when the next call is already due
        if (events.GetTimeUntilEvent(EVENT_RETURN_TO_CENTER) <= 1 * IN_MILLISECONDS)
        {
            events.RescheduleEvent(EVENT_RETURN_TO_CENTER, 1ms);
            return;
        }

        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
        me->SetReactState(REACT_AGGRESSIVE);
        events.RescheduleEvent(EVENT_VOID_BOLT, 6s + 500ms, EVENT_GROUP_ATTACKS);
        for (uint32 absorbed : _absorbedGlobules)
        {
            switch (absorbed)
            {
                case NPC_SHADOWED_GLOBULE:
                    events.RescheduleEvent(EVENT_DEEP_CORRUPTION, 5s, EVENT_GROUP_ATTACKS);
                    break;
                case NPC_CRIMSON_GLOBULE:
                    events.RescheduleEvent(EVENT_SEARING_BLOOD, 3s, EVENT_GROUP_ATTACKS);
                    break;
                case NPC_ACIDIC_GLOBULE:
                    events.RescheduleEvent(EVENT_DIGESTIVE_ACID, 3s, EVENT_GROUP_ATTACKS);
                    break;
                case NPC_COBALT_GLOBULE:
                    events.RescheduleEvent(EVENT_MANA_VOID, 3s, EVENT_GROUP_ATTACKS);
                    break;
                case NPC_DARK_GLOBULE:
                    events.RescheduleEvent(EVENT_FORGOTTEN_ONES, 3s, EVENT_GROUP_ATTACKS);
                    break;
                default:
                    break;
            }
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

    uint32 _combination;
    std::map<uint32, ObjectGuid> _globules; // Entries of the current wave which are not yet gone, with their pits
    std::set<uint32> _absorbedGlobules;     // Entries of the current wave
};

// 55862, 55863, 55864, 55865, 55866, 55867 - Globules of the Maw of Shu'ma
struct npc_yorsahj_globule : public ScriptedAI
{
    npc_yorsahj_globule(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _absorbed(false)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 2);
        _events.ScheduleEvent(EVENT_CRAWL, 6s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->DespawnOrUnsummon(3s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_absorbed)
            damage = 0;
        else if (me->HealthBelowPctDamaged(50, damage) && !me->HasAura(SPELL_FUSING_VAPORS) && !me->HasAura(SPELL_FUSED))
            DoCastSelf(SPELL_FUSING_VAPORS, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_absorbed || !me->IsAlive())
            return;

        _events.Update(diff);
        if (_events.ExecuteEvent() != EVENT_CRAWL)
            return;

        _events.Repeat(200ms);
        Creature* yorsahj = _instance->GetCreature(DATA_YORSAHJ_THE_UNSLEEPING);
        if (!yorsahj || !yorsahj->IsAlive())
            return;

        if (me->GetExactDist2d(yorsahj) <= AbsorbDistance)
        {
            _absorbed = true;
            _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->GetMotionMaster()->Clear();
            me->StopMoving();
            me->RemoveAllAuras();
            // Turns it into an invisible creature
            DoCast(yorsahj, SPELL_TRANSFUSION, true);
            yorsahj->AI()->SetData(DATA_GLOBULE_ABSORBED, me->GetEntry());
            me->DespawnOrUnsummon(3s);
        }
        else if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
            me->GetMotionMaster()->MovePoint(POINT_YORSAHJ, yorsahj->GetPosition());
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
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
    npc_yorsahj_forgotten_one(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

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

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        // The boss takes care of his own ones, those of the Dark Globule vanish after the defeat of the raid
        if (_instance->GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) != IN_PROGRESS)
            me->DespawnOrUnsummon();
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
    InstanceScript* const _instance;
    EventMap _events;
};

// 57382 - Dark Globule
// Moves around Yor'sahj before the fight and calls the Forgotten Ones like his Black Blood of Shu'ma
struct npc_yorsahj_dark_globule : public ScriptedAI
{
    npc_yorsahj_dark_globule(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
        me->RemoveAurasDueToSpell(SPELL_BLACK_BLOOD_TRASH);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        DoCastSelf(SPELL_BLACK_BLOOD_TRASH, true);
        _events.ScheduleEvent(EVENT_SPAWN_FORGOTTEN_ONES, 3s);
        _events.ScheduleEvent(EVENT_PSYCHIC_SLICE, 5s, 7s);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetNoCallAssistance(true);

        // The first one becomes the prey
        std::vector<Unit*> enemies;
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
            enemies.push_back(ref->GetVictim());
        Trinity::Containers::RandomShuffle(enemies);
        for (Unit* enemy : enemies)
            summon->EngageWithTarget(enemy);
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
            switch (eventId)
            {
                case EVENT_SPAWN_FORGOTTEN_ONES:
                {
                    uint8 const count = me->GetMap()->Is25ManRaid() ? 4 : 2;
                    for (uint8 i = 0; i < count; ++i)
                        me->SummonCreature(NPC_FORGOTTEN_ONE, me->GetFirstCollisionPosition(TrashSummonDistance, float(2 * M_PI) / float(count) * float(i) + float(M_PI) / 4.f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30 * IN_MILLISECONDS);
                    _events.Repeat(20s);
                    break;
                }
                case EVENT_PSYCHIC_SLICE:
                    DoCastVictim(SPELL_PSYCHIC_SLICE_TRASH);
                    _events.Repeat(8s, 10s);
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
    EventMap _events;
    SummonList _summons;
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
    RegisterDragonSoulCreatureAI(npc_yorsahj_dark_globule);
    RegisterSpellScript(spell_yorsahj_searing_blood);
    RegisterSpellScript(spell_yorsahj_deep_corruption);
    RegisterSpellScript(spell_yorsahj_deep_corruption_stack);
}
