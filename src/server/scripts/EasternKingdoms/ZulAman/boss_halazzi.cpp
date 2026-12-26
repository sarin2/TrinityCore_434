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
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PassiveAI.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "zulaman.h"

namespace ZulAman::Halazzi
{
enum Texts
{
    SAY_AGGRO                   = 0,
    SAY_SLAY                    = 1,
    SAY_FRENZY                  = 2,
    SAY_SPLIT                   = 3,
    SAY_MERGE                   = 4,
    SAY_DEATH                   = 5
};

enum Spells
{
    // Halazzi, lynx avatar
    SPELL_FRENZY                    = 43139,
    SPELL_REFRESHING_WATER_TOTEM    = 97499,
    SPELL_TRANSFORM_TO_LYNX         = 43271,
    SPELL_BERSERK                   = 45078,

    // Halazzi the Worshipper
    SPELL_TRANSFORM_SPLIT           = 43142,
    SPELL_TRANSFORM_TO_TROLL        = 43573,
    SPELL_LIGHTNING_TOTEM           = 43302,
    SPELL_EARTH_SHOCK               = 43305,
    SPELL_FLAME_SHOCK               = 43303,

    // Spirit of the Lynx
    SPELL_SHRED_ARMOR               = 43243,
    SPELL_LYNX_FLURRY               = 43290,

    // Refreshing Water Totem
    SPELL_REFRESHING_STREAM         = 97502
};

enum Events
{
    // Halazzi
    EVENT_FRENZY = 1,
    EVENT_WATER_TOTEM,
    EVENT_LIGHTNING_TOTEM,
    EVENT_SHOCK,
    EVENT_FINISH_MERGE,
    EVENT_BERSERK,

    // Spirit of the Lynx
    EVENT_SHRED_ARMOR,
    EVENT_LYNX_FLURRY,
    EVENT_FIXATE
};

enum Phases
{
    PHASE_LYNX  = 1,
    PHASE_SPLIT = 2,
    PHASE_MERGE = 3
};

enum Creatures
{
    NPC_SPIRIT_OF_THE_LYNX      = 24143,
    NPC_HALAZZI_WORSHIPPER      = 24144,
    NPC_LIGHTNING_TOTEM         = 24224,
    NPC_REFRESHING_WATER_TOTEM  = 52755
};

enum Actions
{
    ACTION_MERGE = 1
};

uint8 constexpr MAX_SPLITS = 2;
uint8 const SplitHealthPct[MAX_SPLITS] = { 60, 30 };
uint8 constexpr MERGE_HEALTH_PCT = 20;
float constexpr FIXATE_THREAT = 1000000.f;

struct boss_halazzi : public BossAI
{
    boss_halazzi(Creature* creature) : BossAI(creature, DATA_HALAZZI), _splitCount(0), _transformed(false) { }

    void Reset() override
    {
        _Reset();
        _splitCount = 0;
        _transformed = false;
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_AGGRO);
        instance->DoUpdateWorldState(WORLD_STATE_ID_TUNNEL_VISION, 0);
        instance->TriggerGameEvent(GAME_EVENT_TUNNEL_VISION);
        ScheduleLynxPhase();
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
        RestoreLynxHealth(100);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        summons.DespawnAll();
        BossAI::EnterEvadeMode(why);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);

        if (summon->GetEntry() == NPC_SPIRIT_OF_THE_LYNX)
        {
            _lynxGUID = summon->GetGUID();
            instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, summon);
        }

        DoZoneInCombat(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetEntry() == NPC_LIGHTNING_TOTEM || summon->GetEntry() == NPC_REFRESHING_WATER_TOTEM)
            instance->DoUpdateWorldState(WORLD_STATE_ID_TUNNEL_VISION, 1);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (events.IsInPhase(PHASE_LYNX))
        {
            if (_splitCount < MAX_SPLITS && me->HealthBelowPctDamaged(SplitHealthPct[_splitCount], damage))
            {
                damage = 0;
                StartSplit();
            }
        }
        else
        {
            // Neither of the two can die while they are separated
            if (damage >= me->GetHealth())
                damage = me->GetHealth() - 1;

            if (_transformed && events.IsInPhase(PHASE_SPLIT) && me->HealthBelowPctDamaged(MERGE_HEALTH_PCT, damage))
                StartMerge();
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_TRANSFORM_TO_TROLL || !events.IsInPhase(PHASE_SPLIT) || _transformed)
            return;

        _transformed = true;
        _lynxMaxHealth = me->GetMaxHealth();

        // The transformation keeps the creature entry, so the health of the troll form has to be taken from its own template
        CreatureTemplate const* lynxTemplate = me->GetCreatureTemplate();
        if (CreatureTemplate const* trollTemplate = sObjectMgr->GetCreatureTemplate(NPC_HALAZZI_WORSHIPPER))
            if (lynxTemplate->ModHealth > 0.f)
                me->SetMaxHealth(std::max<uint32>(1, uint32(_lynxMaxHealth * (trollTemplate->ModHealth / lynxTemplate->ModHealth))));

        me->SetFullHealth();
        me->SetReactState(REACT_AGGRESSIVE);
        DoSummon(NPC_SPIRIT_OF_THE_LYNX, me, 5.f, 0, TEMPSUMMON_MANUAL_DESPAWN);
        events.ScheduleEvent(EVENT_SHOCK, 10s, 12s, 0, PHASE_SPLIT);
        events.ScheduleEvent(EVENT_LIGHTNING_TOTEM, 13s, 0, PHASE_SPLIT);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_MERGE && events.IsInPhase(PHASE_SPLIT) && _transformed)
            StartMerge();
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
                case EVENT_FRENZY:
                    Talk(SAY_FRENZY);
                    DoCastSelf(SPELL_FRENZY);
                    events.Repeat(15s, 20s);
                    break;
                case EVENT_WATER_TOTEM:
                    DoCastSelf(SPELL_REFRESHING_WATER_TOTEM);
                    if (_splitCount < MAX_SPLITS)
                        events.Repeat(16s, 17s);
                    else
                        events.Repeat(12s, 16s);
                    break;
                case EVENT_LIGHTNING_TOTEM:
                    DoCastSelf(SPELL_LIGHTNING_TOTEM);
                    if (events.IsInPhase(PHASE_SPLIT))
                        events.Repeat(16s, 17s);
                    else
                        events.Repeat(12s, 16s);
                    break;
                case EVENT_SHOCK:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 30.f, true))
                        DoCast(target, target->HasUnitState(UNIT_STATE_CASTING) ? SPELL_EARTH_SHOCK : SPELL_FLAME_SHOCK);
                    events.Repeat(11s, 13s);
                    break;
                case EVENT_FINISH_MERGE:
                    FinishMerge();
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

        if (!events.IsInPhase(PHASE_MERGE))
            DoMeleeAttackIfReady();
    }

private:
    void ScheduleLynxPhase()
    {
        events.SetPhase(PHASE_LYNX);
        events.ScheduleEvent(EVENT_FRENZY, 11s, 0, PHASE_LYNX);
        events.ScheduleEvent(EVENT_WATER_TOTEM, 8s, 0, PHASE_LYNX);

        // Both totems are used after the last merge
        if (_splitCount >= MAX_SPLITS)
            events.ScheduleEvent(EVENT_LIGHTNING_TOTEM, 13s, 0, PHASE_LYNX);
    }

    void StartSplit()
    {
        ++_splitCount;
        _transformed = false;
        events.SetPhase(PHASE_SPLIT);
        me->InterruptNonMeleeSpells(true);
        Talk(SAY_SPLIT);
        DoCastSelf(SPELL_TRANSFORM_SPLIT, true);
    }

    void StartMerge()
    {
        events.SetPhase(PHASE_MERGE);
        Talk(SAY_MERGE);
        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);

        if (Creature* lynx = ObjectAccessor::GetCreature(*me, _lynxGUID))
            lynx->AI()->DoAction(ACTION_MERGE);

        events.ScheduleEvent(EVENT_FINISH_MERGE, 3s, 0, PHASE_MERGE);
    }

    void FinishMerge()
    {
        if (Creature* lynx = ObjectAccessor::GetCreature(*me, _lynxGUID))
            instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, lynx);

        summons.DespawnEntry(NPC_SPIRIT_OF_THE_LYNX);
        me->RemoveAurasDueToSpell(SPELL_TRANSFORM_TO_TROLL);
        DoCastSelf(SPELL_TRANSFORM_TO_LYNX, true);
        RestoreLynxHealth(SplitHealthPct[_splitCount - 1]);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetReactState(REACT_AGGRESSIVE);
        if (Unit* victim = me->SelectVictim())
            AttackStart(victim);
        ScheduleLynxPhase();
    }

    void RestoreLynxHealth(uint8 healthPct)
    {
        if (!_transformed)
            return;

        _transformed = false;
        me->SetMaxHealth(_lynxMaxHealth);
        me->SetHealth(std::max<uint32>(1, me->CountPctFromMaxHealth(healthPct)));
    }

    uint8 _splitCount;
    bool _transformed;
    uint32 _lynxMaxHealth = 0;
    ObjectGuid _lynxGUID;
};

struct npc_halazzi_spirit_of_the_lynx : public ScriptedAI
{
    npc_halazzi_spirit_of_the_lynx(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _merging(false) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SHRED_ARMOR, 4s);
        _events.ScheduleEvent(EVENT_LYNX_FLURRY, 12s);
        _events.ScheduleEvent(EVENT_FIXATE, 8s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;

        if (!_merging && me->HealthBelowPctDamaged(MERGE_HEALTH_PCT, damage))
            if (Creature* halazzi = _instance->GetCreature(DATA_HALAZZI))
                halazzi->AI()->DoAction(ACTION_MERGE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_MERGE || _merging)
            return;

        _merging = true;
        _events.Reset();
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        if (Creature* halazzi = _instance->GetCreature(DATA_HALAZZI))
            me->GetMotionMaster()->MovePoint(0, halazzi->GetPosition());
    }

    void UpdateAI(uint32 diff) override
    {
        if (_merging || !UpdateVictim())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHRED_ARMOR:
                    DoCastVictim(SPELL_SHRED_ARMOR);
                    _events.Repeat(4s);
                    break;
                case EVENT_LYNX_FLURRY:
                    DoCastSelf(SPELL_LYNX_FLURRY);
                    _events.Repeat(15s, 20s);
                    break;
                case EVENT_FIXATE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 50.f, true))
                    {
                        ResetThreatList();
                        AddThreat(target, FIXATE_THREAT);
                        AttackStart(target);
                    }
                    _events.Repeat(10s, 12s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    InstanceScript* _instance;
    EventMap _events;
    bool _merging;
};

struct npc_halazzi_refreshing_water_totem : public PassiveAI
{
    npc_halazzi_refreshing_water_totem(Creature* creature) : PassiveAI(creature) { }

    void JustAppeared() override
    {
        me->SetControlled(true, UNIT_STATE_ROOT);
        DoCastSelf(SPELL_REFRESHING_STREAM, true);
    }
};
}

void AddSC_boss_halazzi()
{
    using namespace ZulAman;
    using namespace ZulAman::Halazzi;
    RegisterZulAamanCreatureAI(boss_halazzi);
    RegisterZulAamanCreatureAI(npc_halazzi_spirit_of_the_lynx);
    RegisterZulAamanCreatureAI(npc_halazzi_refreshing_water_totem);
}
