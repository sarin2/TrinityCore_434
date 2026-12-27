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
#include "forge_of_souls.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace ForgeOfSouls::DevourerOfSouls
{
/*
 * @todo
 * - Fix model id during unleash soul -> seems DB issue 36503 is missing (likewise 36504 is also missing).
 */

enum Yells
{
    SAY_FACE_AGGRO                              = 0,
    SAY_FACE_ANGER_SLAY                         = 1,
    SAY_FACE_SORROW_SLAY                        = 2,
    SAY_FACE_DESIRE_SLAY                        = 3,
    SAY_FACE_DEATH                              = 4,
    EMOTE_MIRRORED_SOUL                         = 5,
    EMOTE_UNLEASH_SOUL                          = 6,
    SAY_FACE_UNLEASH_SOUL                       = 7,
    EMOTE_WAILING_SOUL                          = 8,
    SAY_FACE_WAILING_SOUL                       = 9,

    SAY_JAINA_OUTRO                             = 0,
    SAY_SYLVANAS_OUTRO                          = 0
};

enum Spells
{
    SPELL_PHANTOM_BLAST                         = 68982,
    H_SPELL_PHANTOM_BLAST                       = 70322,
    SPELL_MIRRORED_SOUL_PROC_AURA               = 69023,
    SPELL_MIRRORED_SOUL_DAMAGE                  = 69034,
    SPELL_MIRRORED_SOUL_TARGET_SELECTOR         = 69048,
    SPELL_MIRRORED_SOUL_BUFF                    = 69051,
    SPELL_WELL_OF_SOULS                         = 68820,
    SPELL_UNLEASHED_SOULS                       = 68939,
    SPELL_WAILING_SOULS_STARTING                = 68912,  // Initial spell cast at begining of wailing souls phase
    SPELL_WAILING_SOULS_BEAM                    = 68875,  // the beam visual
    SPELL_WAILING_SOULS                         = 68873,  // the actual spell
    H_SPELL_WAILING_SOULS                       = 70324,
//    68871, 68873, 68875, 68876, 68899, 68912, 70324,
// 68899 trigger 68871

    SPELL_ARCANE_CHANNELING                     = 70634
};

enum Events
{
    EVENT_PHANTOM_BLAST         = 1,
    EVENT_MIRRORED_SOUL         = 2,
    EVENT_WELL_OF_SOULS         = 3,
    EVENT_UNLEASHED_SOULS       = 4,
    EVENT_WAILING_SOULS         = 5,
    EVENT_WAILING_SOULS_TICK    = 6,
    EVENT_FACE_ANGER            = 7,
};

enum Models
{
    DISPLAY_ANGER               = 30148,
    DISPLAY_SORROW              = 30149,
    DISPLAY_DESIRE              = 30150,
};

struct OutroPosition
{
    uint32 entry[2];
    Seconds departure;
    Position spawnPosition;
    Position movePosition;
};

// The soldiers wait at the far end of the hall and run in one group after the other, the mages hold the portal open
OutroPosition const outroPositions[] =
{
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 5s, { 5590.47f, 2427.79f, 705.935f, 0.802851f }, { 5650.0f, 2514.0f, 708.829f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 5s, { 5593.59f, 2428.34f, 705.935f, 0.977384f }, { 5642.0f, 2508.0f, 708.696f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 5s, { 5600.81f, 2429.31f, 705.935f, 0.890118f }, { 5636.0f, 2500.0f, 708.696f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 9s, { 5600.81f, 2421.12f, 705.935f, 0.890118f }, { 5672.0f, 2494.0f, 708.696f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 9s, { 5601.43f, 2426.53f, 705.935f, 0.890118f }, { 5665.0f, 2486.0f, 708.696f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 9s, { 5601.55f, 2418.36f, 705.935f, 1.15192f }, { 5657.0f, 2479.0f, 708.696f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 13s, { 5598, 2429.14f, 705.935f, 1.0472f }, { 5672.0f, 2536.0f, 714.691f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 13s, { 5594.04f, 2424.87f, 705.935f, 1.15192f }, { 5676.0f, 2532.0f, 714.691f } },
    { { NPC_CHAMPION_1_ALLIANCE, NPC_CHAMPION_1_HORDE }, 13s, { 5597.89f, 2421.54f, 705.935f, 0.610865f }, { 5681.0f, 2526.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 9s, { 5598.57f, 2434.62f, 705.935f, 1.13446f }, { 5684.0f, 2508.0f, 708.696f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 9s, { 5585.46f, 2417.99f, 705.935f, 1.06465f }, { 5690.0f, 2512.0f, 708.696f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 13s, { 5605.81f, 2428.42f, 705.935f, 0.820305f }, { 5656.0f, 2520.0f, 708.852f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 17s, { 5591.61f, 2412.66f, 705.935f, 0.925025f }, { 5690.0f, 2527.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 17s, { 5593.9f, 2410.64f, 705.935f, 0.872665f }, { 5692.0f, 2532.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_2_HORDE }, 17s, { 5586.76f, 2416.73f, 705.935f, 0.942478f }, { 5671.0f, 2540.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_3_HORDE }, 5s, { 5592.23f, 2419.14f, 705.935f, 0.855211f }, { 5684.4f, 2542.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_3_HORDE }, 5s, { 5594.61f, 2416.87f, 705.935f, 0.907571f }, { 5689.3f, 2538.0f, 714.691f } },
    { { NPC_CHAMPION_2_ALLIANCE, NPC_CHAMPION_3_HORDE }, 5s, { 5589.77f, 2421.03f, 705.935f, 0.855211f }, { 5678.0f, 2540.5f, 714.691f } },

    { { NPC_KORELN, NPC_LORALEN }, 8s, { 5602.58f, 2435.95f, 705.935f, 0.959931f }, { 5675.6f, 2534.0f, 714.691f } },
    { { NPC_ELANDRA, NPC_KALIRA }, 8s, { 5606.13f, 2433.16f, 705.935f, 0.785398f }, { 5683.3f, 2527.6f, 714.691f } },
    { { NPC_JAINA_PART2, NPC_SYLVANAS_PART2 }, 8s, { 5606.12f, 2436.6f, 705.935f, 0.890118f }, { 5679.3f, 2530.6f, 714.691f } }
};

Position const PortalPos = { 5684.1f, 2536.37f, 716.859f };
Position const LeaderSpeechPos = { 5655.0f, 2498.0f, 708.829f };
Position const CrucibleSummonPos = {5672.294f, 2520.686f, 713.4386f, 0.9599311f};

enum Misc
{
    DATA_THREE_FACED                = 1
};

class boss_devourer_of_souls : public CreatureScript
{
    public:
        boss_devourer_of_souls() : CreatureScript("boss_devourer_of_souls") { }

        struct boss_devourer_of_soulsAI : public BossAI
        {
            boss_devourer_of_soulsAI(Creature* creature) : BossAI(creature, DATA_DEVOURER_OF_SOULS)
            {
                Initialize();
                beamAngle = 0.f;
                beamAngleDiff = 0.f;
                wailingSoulTick = 0;
            }

            void Initialize()
            {
                threeFaced = true;
            }

            void Reset() override
            {
                _Reset();
                wailingSoulTick = 0;
                me->SetControlled(false, UNIT_STATE_ROOT);
                me->SetDisplayId(DISPLAY_ANGER);
                me->SetReactState(REACT_AGGRESSIVE);

                Initialize();
            }

            void JustEngagedWith(Unit* who) override
            {
                BossAI::JustEngagedWith(who);
                Talk(SAY_FACE_AGGRO);

                if (!me->FindNearestCreature(NPC_CRUCIBLE_OF_SOULS, 60)) // Prevent double spawn
                    instance->instance->SummonCreature(NPC_CRUCIBLE_OF_SOULS, CrucibleSummonPos);
                events.ScheduleEvent(EVENT_PHANTOM_BLAST, 5000);
                events.ScheduleEvent(EVENT_MIRRORED_SOUL, 8000);
                events.ScheduleEvent(EVENT_WELL_OF_SOULS, 30000);
                events.ScheduleEvent(EVENT_UNLEASHED_SOULS, 20000);
                events.ScheduleEvent(EVENT_WAILING_SOULS, urand(60000, 70000));
            }

            void KilledUnit(Unit* victim) override
            {
                if (victim->GetTypeId() != TYPEID_PLAYER)
                    return;

                uint8 textId = 0;
                switch (me->GetDisplayId())
                {
                    case DISPLAY_ANGER:
                        textId = SAY_FACE_ANGER_SLAY;
                        break;
                    case DISPLAY_SORROW:
                        textId = SAY_FACE_SORROW_SLAY;
                        break;
                    case DISPLAY_DESIRE:
                        textId = SAY_FACE_DESIRE_SLAY;
                        break;
                    default:
                        break;
                }

                if (textId)
                    Talk(textId);
            }

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();

                Talk(SAY_FACE_DEATH);

                uint8 const teamIndex = instance->GetData(DATA_TEAM_IN_INSTANCE) == ALLIANCE ? 0 : 1;
                for (OutroPosition const& outro : outroPositions)
                {
                    Creature* summon = me->SummonCreature(outro.entry[teamIndex], outro.spawnPosition, TEMPSUMMON_DEAD_DESPAWN);
                    if (!summon)
                        continue;

                    bool const isLeader = summon->GetEntry() == NPC_JAINA_PART2 || summon->GetEntry() == NPC_SYLVANAS_PART2;
                    summon->m_Events.AddEventAtOffset([summon, isLeader, destination = outro.movePosition]()
                    {
                        summon->GetMotionMaster()->MovePoint(0, isLeader ? LeaderSpeechPos : destination);
                    }, outro.departure);

                    if (isLeader)
                    {
                        summon->m_Events.AddEventAtOffset([summon]()
                        {
                            summon->AI()->Talk(summon->GetEntry() == NPC_JAINA_PART2 ? SAY_JAINA_OUTRO : SAY_SYLVANAS_OUTRO);
                        }, 20s);
                        summon->m_Events.AddEventAtOffset([summon, destination = outro.movePosition]()
                        {
                            summon->GetMotionMaster()->MovePoint(0, destination);
                        }, 26s);
                    }
                    else if (outro.entry[1] == NPC_CHAMPION_3_HORDE)
                        summon->m_Events.AddEventAtOffset([summon]()
                        {
                            summon->SetFacingTo(summon->GetAngle(PortalPos));
                            summon->CastSpell(summon, SPELL_ARCANE_CHANNELING, true);
                        }, 28s);
                }
            }

            void SpellHitTarget(WorldObject* /*target*/, SpellInfo const* spell) override
            {
                if (spell->Id == H_SPELL_PHANTOM_BLAST)
                    threeFaced = false;
            }

            uint32 GetData(uint32 type) const override
            {
                if (type == DATA_THREE_FACED)
                    return threeFaced;

                return 0;
            }

            void UpdateAI(uint32 diff) override
            {
                // Return since we have no target
                if (!UpdateVictim())
                    return;

                events.Update(diff);

                // the beam is a channel, the damage has to go on while it lasts
                if (me->HasUnitState(UNIT_STATE_CASTING) && !wailingSoulTick)
                    return;

                while (uint32 eventId = events.ExecuteEvent())
                {
                    switch (eventId)
                    {
                        case EVENT_PHANTOM_BLAST:
                            DoCastVictim(SPELL_PHANTOM_BLAST);
                            events.ScheduleEvent(EVENT_PHANTOM_BLAST, 5000);
                            break;
                        // Mirrored Soul, Well of Souls and Unleashed Souls share a cooldown, one that comes too early is tried again
                        case EVENT_MIRRORED_SOUL:
                            if (DoCastAOE(SPELL_MIRRORED_SOUL_TARGET_SELECTOR) != SPELL_CAST_OK)
                            {
                                events.ScheduleEvent(EVENT_MIRRORED_SOUL, 1000);
                                break;
                            }
                            Talk(EMOTE_MIRRORED_SOUL);
                            events.ScheduleEvent(EVENT_MIRRORED_SOUL, urand(15000, 30000));
                            break;
                        case EVENT_WELL_OF_SOULS:
                        {
                            Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0);
                            events.ScheduleEvent(EVENT_WELL_OF_SOULS, target && DoCast(target, SPELL_WELL_OF_SOULS) == SPELL_CAST_OK ? 20000 : 1000);
                            break;
                        }
                        case EVENT_UNLEASHED_SOULS:
                            if (DoCast(me, SPELL_UNLEASHED_SOULS) != SPELL_CAST_OK)
                            {
                                events.ScheduleEvent(EVENT_UNLEASHED_SOULS, 1000);
                                break;
                            }
                            me->SetDisplayId(DISPLAY_SORROW);
                            Talk(SAY_FACE_UNLEASH_SOUL);
                            Talk(EMOTE_UNLEASH_SOUL);
                            events.ScheduleEvent(EVENT_UNLEASHED_SOULS, 72000); // Wailing Souls delays it by another 18 seconds
                            events.ScheduleEvent(EVENT_FACE_ANGER, 5000);
                            break;
                        case EVENT_FACE_ANGER:
                            me->SetDisplayId(DISPLAY_ANGER);
                            break;

                        case EVENT_WAILING_SOULS:
                            me->SetDisplayId(DISPLAY_DESIRE);
                            Talk(SAY_FACE_WAILING_SOUL);
                            Talk(EMOTE_WAILING_SOUL);
                            me->InterruptNonMeleeSpells(false);
                            me->SetReactState(REACT_PASSIVE);

                            //Remove any target
                            me->SetTarget(ObjectGuid::Empty);

                            me->GetMotionMaster()->Clear();
                            me->SetControlled(true, UNIT_STATE_ROOT);

                            beamAngle = me->GetOrientation();
                            if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0))
                            {
                                beamAngle = me->GetAngle(target);
                                me->SetFacingTo(beamAngle);
                            }

                            beamAngleDiff = float(M_PI)/30.0f; // PI/2 in 15 sec = PI/30 per tick
                            if (RAND(true, false))
                                beamAngleDiff = -beamAngleDiff;

                            // the warning is a channel of its own, it must not wait for the shared cooldown of the other abilities
                            DoCast(me, SPELL_WAILING_SOULS_STARTING, TRIGGERED_IGNORE_SPELL_AND_CATEGORY_CD);

                            wailingSoulTick = 15;
                            events.DelayEvents(18000); // no other events during wailing souls
                            events.ScheduleEvent(EVENT_WAILING_SOULS_TICK, 3000); // first one after 3 secs.
                            break;

                        case EVENT_WAILING_SOULS_TICK:
                            if (wailingSoulTick == 15)
                            {
                                me->InterruptNonMeleeSpells(false);
                                DoCast(me, SPELL_WAILING_SOULS_BEAM); // lasts until it is interrupted
                            }

                            beamAngle += beamAngleDiff;
                            me->ReleaseSpellFocus(nullptr, false); // a creature that focuses on its channel cannot turn
                            me->SetFacingTo(beamAngle);
                            me->StopMoving();

                            DoCast(me, SPELL_WAILING_SOULS, true); // triggered, a normal cast would end the beam

                            if (--wailingSoulTick)
                                events.ScheduleEvent(EVENT_WAILING_SOULS_TICK, 1000);
                            else
                            {
                                me->InterruptNonMeleeSpells(false);
                                me->SetReactState(REACT_AGGRESSIVE);
                                me->SetDisplayId(DISPLAY_ANGER);
                                me->SetControlled(false, UNIT_STATE_ROOT);
                                me->GetMotionMaster()->MoveChase(me->GetVictim());
                                events.ScheduleEvent(EVENT_WAILING_SOULS, urand(60000, 70000));
                            }
                            break;
                    }

                    if (me->HasUnitState(UNIT_STATE_CASTING))
                        return;
                }

                if (!wailingSoulTick)
                    DoMeleeAttackIfReady();
            }

        private:
            bool threeFaced;

            // wailing soul event
            float beamAngle;
            float beamAngleDiff;
            int8 wailingSoulTick;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetForgeOfSoulsAI<boss_devourer_of_soulsAI>(creature);
        }
};

// 69051 - Mirrored Soul
class spell_devourer_of_souls_mirrored_soul : public SpellScriptLoader
{
    public:
        spell_devourer_of_souls_mirrored_soul() : SpellScriptLoader("spell_devourer_of_souls_mirrored_soul") { }

        class spell_devourer_of_souls_mirrored_soul_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_MIRRORED_SOUL_PROC_AURA });
            }

            void HandleScript(SpellEffIndex /*effIndex*/)
            {
                if (Unit* target = GetHitUnit())
                    target->CastSpell(GetCaster(), SPELL_MIRRORED_SOUL_PROC_AURA, true);
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_devourer_of_souls_mirrored_soul_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_devourer_of_souls_mirrored_soul_SpellScript();
        }
};

// 69023 - Mirrored Soul (Proc)
class spell_devourer_of_souls_mirrored_soul_proc : public SpellScriptLoader
{
    public:
        spell_devourer_of_souls_mirrored_soul_proc() : SpellScriptLoader("spell_devourer_of_souls_mirrored_soul_proc") { }

        class spell_devourer_of_souls_mirrored_soul_proc_AuraScript : public AuraScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_MIRRORED_SOUL_DAMAGE });
            }

            bool CheckProc(ProcEventInfo& /*eventInfo*/)
            {
                return GetCaster() && GetCaster()->IsAlive();
            }

            void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
            {
                PreventDefaultAction();
                DamageInfo* damageInfo = eventInfo.GetDamageInfo();
                if (!damageInfo || !damageInfo->GetDamage())
                    return;

                int32 damage = CalculatePct(static_cast<int32>(damageInfo->GetDamage()), 45);
                GetTarget()->CastSpell(GetCaster(), SPELL_MIRRORED_SOUL_DAMAGE, CastSpellExtraArgs(true).AddSpellBP0(damage));
            }

            void Register() override
            {
                DoCheckProc.Register(&spell_devourer_of_souls_mirrored_soul_proc_AuraScript::CheckProc);
                OnEffectProc.Register(&spell_devourer_of_souls_mirrored_soul_proc_AuraScript::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_devourer_of_souls_mirrored_soul_proc_AuraScript();
        }
};

// 69048 - Mirrored Soul (Target Selector)
class spell_devourer_of_souls_mirrored_soul_target_selector : public SpellScriptLoader
{
    public:
        spell_devourer_of_souls_mirrored_soul_target_selector() : SpellScriptLoader("spell_devourer_of_souls_mirrored_soul_target_selector") { }

        class spell_devourer_of_souls_mirrored_soul_target_selector_SpellScript : public SpellScript
        {
            bool Validate(SpellInfo const* /*spellInfo*/) override
            {
                return ValidateSpellInfo({ SPELL_MIRRORED_SOUL_BUFF });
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
                if (Unit* target = GetHitUnit())
                    GetCaster()->CastSpell(target, SPELL_MIRRORED_SOUL_BUFF, false);
            }

            void Register() override
            {
                OnObjectAreaTargetSelect.Register(&spell_devourer_of_souls_mirrored_soul_target_selector_SpellScript::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
                OnEffectHitTarget.Register(&spell_devourer_of_souls_mirrored_soul_target_selector_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_devourer_of_souls_mirrored_soul_target_selector_SpellScript();
        }
};

// 68967 - Unleashed Souls
class spell_devourer_of_souls_unleashed_souls : public SpellScript
{
    // the triggered summon (68979) has no range of its own and always failed away from the caster
    void HandleMissile(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        if (WorldLocation const* dest = GetHitDest())
            if (Unit* caster = GetCaster())
                caster->SummonCreature(NPC_UNLEASHED_SOUL, *dest, TEMPSUMMON_TIMED_DESPAWN, 15 * IN_MILLISECONDS);
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_devourer_of_souls_unleashed_souls::HandleMissile, EFFECT_0, SPELL_EFFECT_TRIGGER_MISSILE);
    }
};

class spell_devourer_of_souls_well_of_souls_periodic_visual_effect : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.RelocateOffset({ 0.0f, 0.0f, 20.0f, 0.0f });
    }

    void Register()
    {
        OnDestinationTargetSelect.Register(&spell_devourer_of_souls_well_of_souls_periodic_visual_effect::SetDest, EFFECT_0, TARGET_DEST_CASTER_RANDOM);
    }
};

class achievement_three_faced : public AchievementCriteriaScript
{
    public:
        achievement_three_faced() : AchievementCriteriaScript("achievement_three_faced") { }

        bool OnCheck(Player* /*player*/, Unit* target) override
        {
            if (!target)
                return false;

            if (Creature* Devourer = target->ToCreature())
                if (Devourer->AI()->GetData(DATA_THREE_FACED))
                    return true;

            return false;
        }
};
}

void AddSC_boss_devourer_of_souls()
{
    using namespace ForgeOfSouls;
    using namespace ForgeOfSouls::DevourerOfSouls;
    new boss_devourer_of_souls();
    new spell_devourer_of_souls_mirrored_soul();
    new spell_devourer_of_souls_mirrored_soul_proc();
    new spell_devourer_of_souls_mirrored_soul_target_selector();
    RegisterSpellScript(spell_devourer_of_souls_unleashed_souls);
    RegisterSpellScript(spell_devourer_of_souls_well_of_souls_periodic_visual_effect);
    new achievement_three_faced();
}
