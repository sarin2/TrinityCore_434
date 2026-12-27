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
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "shattered_halls.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <limits>

namespace ShatteredHalls
{
class at_nethekurse_exit : public AreaTriggerScript
{
    public:
        at_nethekurse_exit() : AreaTriggerScript("at_nethekurse_exit") { };

        bool OnTrigger(Player* player, AreaTriggerEntry const*) override
        {
            if (InstanceScript* is = player->GetInstanceScript())
            {
                if (is->instance->IsHeroic())
                {
                    Creature* executioner = nullptr;

                    is->instance->LoadGrid(Executioner.GetPositionX(), Executioner.GetPositionY());
                    if (Creature* kargath = ObjectAccessor::GetCreature(*player, is->GetGuidData(NPC_KARGATH_BLADEFIST)))
                    {
                        if (is->GetGuidData(NPC_SHATTERED_EXECUTIONER).IsEmpty())
                        {
                            executioner = kargath->SummonCreature(NPC_SHATTERED_EXECUTIONER, Executioner);
                            kargath->AI()->DoAction(ACTION_EXECUTIONER_TAUNT);
                        }
                    }

                    if (executioner)
                        for (uint8 i = 0; i < VictimCount; ++i)
                            executioner->SummonCreature(executionerVictims[i](is->GetData(DATA_TEAM_IN_INSTANCE)), executionerVictims[i].GetPos());
                }
            }

            return false;
        }
};

enum Spells
{
    SPELL_CLEAVE = 15284
};

class boss_shattered_executioner : public CreatureScript
{
    public:
        boss_shattered_executioner() : CreatureScript("boss_shattered_executioner") { }

        struct boss_shattered_executionerAI : public BossAI
        {
            boss_shattered_executionerAI(Creature* creature) : BossAI(creature, DATA_SHATTERED_EXECUTIONER)
            {
                Initialize();
            };

            void Initialize()
            {
                cleaveTimer = 500;
            }

            void Reset() override
            {
                _Reset();

                // _Reset() resets the loot mode, so we add them again, if any
                uint32 prisonersExecuted = instance->GetData(DATA_PRISONERS_EXECUTED);
                if (prisonersExecuted == 0)
                    me->AddLootMode(LOOT_MODE_HARD_MODE_3);
                if (prisonersExecuted <= 1)
                    me->AddLootMode(LOOT_MODE_HARD_MODE_2);
                if (prisonersExecuted <= 2)
                    me->AddLootMode(LOOT_MODE_HARD_MODE_1);

                if (instance->GetBossState(DATA_KARGATH) == DONE)
                    me->SetImmuneToPC(false);
                else
                    me->SetImmuneToPC(true);

                Initialize();
            }

            void JustSummoned(Creature*) override { } // avoid despawn of prisoners on death/reset

            void JustDied(Unit* /*killer*/) override
            {
                _JustDied();

                if (instance->GetData(DATA_PRISONERS_EXECUTED) > 0)
                    return;

                Map::PlayerList const& players = instance->instance->GetPlayers();
                for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                {
                    Player* pl = itr->GetSource();
                    uint32 qId = pl->GetTeam() == ALLIANCE ? QUEST_IMPRISONED_A : QUEST_IMPRISONED_H;
                    if (pl->GetQuestStatus(qId) == QUEST_STATUS_INCOMPLETE)
                        pl->CompleteQuest(qId);
                }
            }

            void SetData(uint32 type, uint32 data) override
            {
                if (type == DATA_PRISONERS_EXECUTED && data <= 3)
                {
                    if (Creature* victim = ObjectAccessor::GetCreature(*me, instance->GetGuidData(DATA_FIRST_PRISONER + data - 1)))
                        Unit::Kill(me, victim);

                    if (data == 1)
                    {
                        Map::PlayerList const& players = instance->instance->GetPlayers();
                        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                        {
                            Player* pl = itr->GetSource();
                            uint32 qId = pl->GetTeam() == ALLIANCE ? QUEST_IMPRISONED_A : QUEST_IMPRISONED_H;
                            if (pl->GetQuestStatus(qId) == QUEST_STATUS_INCOMPLETE)
                                pl->FailQuest(qId);
                        }
                    }

                    switch (data)
                    {
                        case 3:
                            me->RemoveLootMode(LOOT_MODE_HARD_MODE_1);
                            [[fallthrough]];
                        case 2:
                            me->RemoveLootMode(LOOT_MODE_HARD_MODE_2);
                            [[fallthrough]];
                        case 1:
                            me->RemoveLootMode(LOOT_MODE_HARD_MODE_3);
                            break;
                        default:
                            break;
                    }
                }
            }

            void UpdateAI(uint32 diff) override
            {
                if (!UpdateVictim())
                    return;

                if (cleaveTimer <= diff)
                {
                    DoCast(SPELL_CLEAVE);
                    cleaveTimer = urand(5000, 7000);
                }
                else
                    cleaveTimer -= diff;

                DoMeleeAttackIfReady();
            }
        private:
            uint32 cleaveTimer;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetShatteredHallsAI<boss_shattered_executionerAI>(creature);
        }
};

enum ShatteredHandScout
{
    SAY_ALARM      = 0,

    POINT_ARCHERS  = 1
};

Position const ScoutEnd = { 510.0f, 312.5f, 1.92f, 0.0f };

// 17693 - Shattered Hand Scout
struct npc_shattered_hand_scout : public ScriptedAI
{
    npc_shattered_hand_scout(Creature* creature) : ScriptedAI(creature), Alarm(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        ScriptedAI::InitializeAI();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        Player* player = who->ToPlayer();
        if (Alarm || !player || player->IsGameMaster() || !player->IsAlive() || !me->IsWithinDistInMap(player, 40.0f) || !me->IsWithinLOSInMap(player))
            return;

        RaiseAlarm(player);
    }

    void JustEngagedWith(Unit* who) override
    {
        if (!Alarm)
            RaiseAlarm(who);
    }

    void RaiseAlarm(Unit* target)
    {
        Alarm = true;
        Talk(SAY_ALARM);

        std::vector<Creature*> zealots;
        me->GetCreatureListWithEntryInGrid(zealots, NPC_SHATTERED_HAND_ZEALOT, 30.0f);
        for (Creature* zealot : zealots)
            if (zealot->IsAlive() && zealot->IsAIEnabled())
                zealot->AI()->AttackStart(target);

        if (InstanceScript* instance = me->GetInstanceScript())
            instance->SetData(DATA_GAUNTLET_ALARM, 1);

        me->setActive(true);
        me->GetMotionMaster()->MovePoint(POINT_ARCHERS, ScoutEnd);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_ARCHERS)
            me->DespawnOrUnsummon(1s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // He does not return to his post after the alarm
        if (Alarm)
            me->DespawnOrUnsummon();
        else
            ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool Alarm;
};

enum ShatteredHandLegionnaire
{
    SAY_PLAYERS_SEEN         = 0,
    SAY_COMPANION_DIED       = 1,
    EMOTE_COMPANION_DIED     = 2,

    SPELL_PUMMEL             = 15615,
    SPELL_AURA_OF_DISCIPLINE = 30472,
    SPELL_ENRAGE             = 30485,

    EVENT_PUMMEL             = 1,
    EVENT_REPLACEMENT
};

struct ReplacementPlace
{
    ObjectGuid::LowType SpawnId;
    Position Place;
};

// Only the packs behind the entrance and behind Porung get replacements
ReplacementPlace const ReplacementPlaces[] =
{
    { 57693,  { 45.0f, 2.9f, -13.19f, 3.1f } },
    { 415042, { 519.0f, 250.0f, 1.94f, 1.57f } }
};

uint8 const MaxReplacements = 5;

// 16700 - Shattered Hand Legionnaire
struct npc_shattered_hand_legionnaire : public ScriptedAI
{
    npc_shattered_hand_legionnaire(Creature* creature) : ScriptedAI(creature), Summons(creature), Place(nullptr), Replacements(0), RewardedReplacements(0), PlayersSeen(false), Enraged(false), EmoteDone(false)
    {
        for (ReplacementPlace const& place : ReplacementPlaces)
            if (place.SpawnId == creature->GetSpawnId())
                Place = &place.Place;
    }

    void Reset() override
    {
        Events.Reset();
        Summons.DespawnAll();
        Replacements = 0;
        Enraged = false;
        EmoteDone = false;
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!PlayersSeen && !me->IsEngaged())
            if (Player* player = who->ToPlayer())
                if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDistInMap(player, 40.0f) && me->IsWithinLOSInMap(player))
                {
                    PlayersSeen = true;
                    Talk(SAY_PLAYERS_SEEN);
                }

        ScriptedAI::MoveInLineOfSight(who);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        DoCastSelf(SPELL_AURA_OF_DISCIPLINE);
        Events.ScheduleEvent(EVENT_PUMMEL, 5s);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_COMPANION_DIED)
            return;

        if (Place)
        {
            Talk(SAY_COMPANION_DIED);
            if (Replacements < MaxReplacements)
            {
                ++Replacements;
                Events.ScheduleEvent(EVENT_REPLACEMENT, 1s);
            }
        }
        else if (!EmoteDone)
        {
            EmoteDone = true;
            Talk(EMOTE_COMPANION_DIED);
        }
    }

    void JustSummoned(Creature* summon) override
    {
        Summons.Summon(summon);
        // No loot, experience and reputation for more of them after a reset
        if (++RewardedReplacements > MaxReplacements)
            summon->m_PlayerDamageReq = std::numeric_limits<uint32>::max();
        if (Unit* victim = me->GetVictim())
            summon->AI()->AttackStart(victim);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        Events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (!Enraged && HealthBelowPct(30))
        {
            Enraged = true;
            DoCastSelf(SPELL_ENRAGE);
        }

        while (uint32 eventId = Events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_PUMMEL:
                    DoCastVictim(SPELL_PUMMEL);
                    Events.Repeat(9s);
                    break;
                case EVENT_REPLACEMENT:
                    me->SummonCreature(NPC_SHATTERED_HAND_SAVAGE, *Place, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 120000);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap Events;
    SummonList Summons;
    Position const* Place;
    uint8 Replacements;
    uint32 RewardedReplacements;
    bool PlayersSeen;
    bool Enraged;
    bool EmoteDone;
};

// 30952 - Shoot Flame Arrow
class spell_shattered_halls_shoot_flame_arrow : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BLAZE });
    }

    // One of the places close to the players
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !target->SelectNearestPlayer(30.0f); });
        if (targets.size() > 1)
        {
            WorldObject* target = Trinity::Containers::SelectRandomContainerElement(targets);
            targets.clear();
            targets.push_back(target);
        }
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_BLAZE, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_shattered_halls_shoot_flame_arrow::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_shattered_halls_shoot_flame_arrow::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

class spell_kargath_executioner : public SpellScriptLoader
{
    public:
        spell_kargath_executioner() : SpellScriptLoader("spell_kargath_executioner") { }

        class spell_kargath_executioner_AuraScript : public AuraScript
        {
            bool AreaCheck(Unit* target)
            {
                if (target->GetMap()->GetId() != 540)
                    return false;

                return true;
            }

            bool Load() override
            {
                return GetCaster()->GetTypeId() == TYPEID_PLAYER;
            }

            void Register() override
            {
                DoCheckAreaTarget.Register(&spell_kargath_executioner_AuraScript::AreaCheck);
            }
        };

        AuraScript* GetAuraScript() const override
        {
            return new spell_kargath_executioner_AuraScript();
        }
};

class spell_remove_kargath_executioner : public SpellScriptLoader
{
    public:
        spell_remove_kargath_executioner() : SpellScriptLoader("spell_remove_kargath_executioner") { }

        class spell_remove_kargath_executioner_SpellScript : public SpellScript
        {
            void HandleScript(SpellEffIndex /*effIndex*/)
            {
                Unit* target = GetCaster();

                target->RemoveAurasDueToSpell(SPELL_KARGATH_EXECUTIONER_1);
                target->RemoveAurasDueToSpell(SPELL_KARGATH_EXECUTIONER_2);
                target->RemoveAurasDueToSpell(SPELL_KARGATH_EXECUTIONER_3);
            }

            bool Load() override
            {
                return GetCaster()->GetTypeId() == TYPEID_PLAYER;
            }

            void Register() override
            {
                OnEffectHitTarget.Register(&spell_remove_kargath_executioner_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_remove_kargath_executioner_SpellScript();
        }
};
}

void AddSC_shattered_halls()
{
    using namespace ShatteredHalls;
    new at_nethekurse_exit();
    new boss_shattered_executioner();
    RegisterCreatureAIWithFactory(npc_shattered_hand_scout, GetShatteredHallsAI);
    RegisterCreatureAIWithFactory(npc_shattered_hand_legionnaire, GetShatteredHallsAI);
    RegisterSpellScript(spell_shattered_halls_shoot_flame_arrow);
    new spell_kargath_executioner();
    new spell_remove_kargath_executioner();
}
