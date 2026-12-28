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

/*
 * Parts of the quest line of the legendary staff "Dragonwrath, Tarecgosa's Rest" which take place in the Firelands
 * - Delegation: The focuses, the portal at the Circle of Thorns and Volcanus at the Anvil of Conflagration
 * - Heart of Flame: The Heart of Ragnaros
 */

#include "firelands.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace Firelands::Legendary
{
enum Items
{
    ITEM_BRANCH_OF_NORDRASSIL               = 69646,
    ITEM_HEART_OF_FLAME                     = 69848,
    ITEM_CHARGED_RHYOLITE_FOCUS             = 71008,
    ITEM_CHARGED_EMBERSTONE_FOCUS           = 71015,
    ITEM_CHARGED_PYRESHELL_FOCUS            = 71016,
    ITEM_CHARGED_CHITINOUS_FOCUS            = 71017
};

enum Spells
{
    // Focuses
    SPELL_TRANSFORM_CHARGED_RHYOLITE        = 100477,
    SPELL_TRANSFORM_CHARGED_EMBERSTONE      = 100496,
    SPELL_TRANSFORM_CHARGED_PYRESHELL       = 100497,
    SPELL_TRANSFORM_CHARGED_CHITINOUS       = 100498,

    // Harbinger of Flame
    SPELL_BRANCH_OF_NORDRASSIL_BOSS         = 100255,

    // Tormented Protector
    SPELL_SMOULDERING_ROOTS                 = 100146,
    SPELL_BURNING_STOMP                     = 100156,

    // Burning Treant
    SPELL_FLAME_TORMENT                     = 100247,

    // Branch of Nordrassil
    SPELL_BLESSED_DEFENDER                  = 100274,
    SPELL_BLESSED_DEFENDER_PROTECTION       = 100275,
    SPELL_BLESSED_DEFENDER_GROWTH           = 100298,
    SPELL_BLESSED_DEFENDER_TRANSFORM        = 100325,
    SPELL_BRANCH_OF_NORDRASSIL_VICTORY      = 100326,
    SPELL_CREATE_BRANCH_OF_NORDRASSIL       = 100327,

    // Volcanus
    SPELL_FIRE_IT_UP                        = 100093,
    SPELL_FLAMEWAKE                         = 100191,
    SPELL_RAGING_FLAMES                     = 100192,
    SPELL_MOLTEN_FIXATION                   = 100324,

    // Heart of Ragnaros
    SPELL_CREATE_HEART_OF_FLAME             = 101125,

    SPELL_FADE_TO_BLACK                     = 100139
};

enum Misc
{
    NPC_GENERIC_RAID_BUNNY                  = 53154,
    NPC_ESSENCE_CREDIT                      = 54198,
    REQUIRED_ESSENCES                       = 250,
    CHARGED_FOCUS_DURATION                  = 5 // minutes
};

float const ClickDistance                   = 15.0f;
float const ArenaRadius                     = 130.0f;
float const ArenaMinZ                       = 225.0f;

Position const ArenaCenter                  = { 455.0f, 500.0f, 243.9f, 0.0f };
Position const AnvilArrivalPosition         = { 480.0f, 480.0f, 246.1f, 2.3f };
Position const CircleOfThornsReturnPosition = { 184.0f, 289.0f, 86.1f, 0.56f };
Position const VolcanusSpawnPosition        = { 450.0f, 492.0f, 243.4f, 5.6f };
Position const ProtectorSpawnPosition       = { 440.0f, 520.0f, 243.5f, 5.3f };

Position const HarbingerSpawnPositions[] =
{
    { 440.0f, 486.0f, 243.3f, 0.60f },
    { 447.0f, 524.0f, 243.8f, 5.30f },
    { 478.0f, 512.0f, 243.3f, 3.60f },
    { 425.0f, 505.0f, 243.3f, 0.00f },
    { 465.0f, 480.0f, 245.7f, 1.90f }
};

bool IsOnDelegation(Player const* player)
{
    return player->GetQuestStatus(QUEST_DELEGATION) == QUEST_STATUS_INCOMPLETE;
}

uint32 GetHeartOfFlameQuest(Player const* player)
{
    for (uint32 questId : { QUEST_HEART_OF_FLAME_ALLIANCE, QUEST_HEART_OF_FLAME_HORDE })
        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
            return questId;
    return 0;
}

bool CanObtainHeartOfFlame(Player const* player)
{
    uint32 const questId = GetHeartOfFlameQuest(player);
    return questId && player->GetReqKillOrCastCurrentCount(questId, NPC_ESSENCE_CREDIT) >= REQUIRED_ESSENCES
        && !player->HasItemCount(ITEM_HEART_OF_FLAME, 1, true);
}

struct FocusInfo
{
    uint32 Entry;
    uint32 BossData;
    // The focus has to be close to the creature which charges it. 0 stands for the boss
    uint32 Charger;
    float Distance;
    uint32 TransformSpell;
    uint32 ChargedItem;
};

FocusInfo const Focuses[] =
{
    { NPC_DULL_CHITINOUS_FOCUS,  DATA_BETHTILAC,     0,                    100.0f, SPELL_TRANSFORM_CHARGED_CHITINOUS,  ITEM_CHARGED_CHITINOUS_FOCUS  },
    { NPC_DULL_RHYOLITE_FOCUS,   DATA_LORD_RHYOLITH, 0,                    100.0f, SPELL_TRANSFORM_CHARGED_RHYOLITE,   ITEM_CHARGED_RHYOLITE_FOCUS   },
    { NPC_DULL_PYRESHELL_FOCUS,  DATA_ALYSRAZOR,     0,                    150.0f, SPELL_TRANSFORM_CHARGED_PYRESHELL,  ITEM_CHARGED_PYRESHELL_FOCUS  },
    { NPC_DULL_EMBERSTONE_FOCUS, DATA_SHANNOX,       NPC_SPEAR_OF_SHANNOX, 50.0f,  SPELL_TRANSFORM_CHARGED_EMBERSTONE, ITEM_CHARGED_EMBERSTONE_FOCUS }
};

// 53951, 53963, 53968, 53970 - Dull Focus
// Dropped on the ground by a player and charged by a powerful attack of one of the bosses
struct npc_firelands_dull_focus : public NullCreatureAI
{
    npc_firelands_dull_focus(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _info(nullptr), _charged(false)
    {
        for (FocusInfo const& info : Focuses)
            if (info.Entry == creature->GetEntry())
                _info = &info;
    }

    void JustAppeared() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_CHARGE_FOCUS || _charged || !_info)
            return;

        Creature* charger = _info->Charger ? me->FindNearestCreature(_info->Charger, _info->Distance) : _instance->GetCreature(_info->BossData);
        if (!charger || !me->IsWithinDist(charger, _info->Distance))
            return;

        _charged = true;
        DoCastSelf(_info->TransformSpell, true);

        // Leave enough time to finish the fight
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
        me->DespawnOrUnsummon(Minutes(CHARGED_FOCUS_DURATION));
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !_charged || !player->IsWithinDist(me, ClickDistance) || !player->IsAlive())
            return;

        // The focus belongs to the player who has dropped it
        TempSummon* summon = me->ToTempSummon();
        if (!summon || summon->GetSummonerGUID() != player->GetGUID() || !player->AddItem(_info->ChargedItem, 1))
            return;

        _charged = false;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->DespawnOrUnsummon(1ms);
    }

private:
    InstanceScript* _instance;
    FocusInfo const* _info;
    bool _charged;
};

// 54247 - Circle of Thorns Portal
// 54250 - Anvil of Conflagration Portal
struct npc_firelands_circle_of_thorns_portal : public NullCreatureAI
{
    npc_firelands_circle_of_thorns_portal(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SummonGameObject(GO_CIRCLE_OF_THORNS_PORTAL, me->GetPosition(), QuaternionData::fromEulerAnglesZYX(me->GetOrientation(), 0.0f, 0.0f), 0);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !player->IsAlive() || player->IsInCombat() || !player->IsWithinDist(me, ClickDistance))
            return;

        // Nobody is able to join the fight against Volcanus later on
        bool const isExit = me->GetEntry() == NPC_ANVIL_OF_CONFLAGRATION_PORTAL;
        if (!isExit && _instance->GetData(DATA_VOLCANUS_EVENT) == IN_PROGRESS)
            return;

        player->CastSpell(player, SPELL_FADE_TO_BLACK, true);
        player->NearTeleportTo(isExit ? CircleOfThornsReturnPosition : AnvilArrivalPosition);
    }

private:
    InstanceScript* _instance;
};

// 53796 - Branch of Nordrassil. Controls the event
struct npc_firelands_branch_of_nordrassil : public ScriptedAI
{
    npc_firelands_branch_of_nordrassil(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _summons(creature),
        _slainHarbingers(0), _inProgress(false)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
    }

    void JustAppeared() override
    {
        ResetEvent();
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*target*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (_inProgress || !player || !player->IsAlive() || !player->IsWithinDist(me, ClickDistance))
            return;

        if (_instance->GetData(DATA_VOLCANUS_EVENT) == DONE || !IsOnDelegation(player) || player->HasItemCount(ITEM_BRANCH_OF_NORDRASSIL, 1, true))
            return;

        _inProgress = true;
        _defenderGUID = player->GetGUID();
        _instance->SetData(DATA_VOLCANUS_EVENT, IN_PROGRESS);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        DoCastSelf(SPELL_BRANCH_OF_NORDRASSIL_BOSS);

        _scheduler.Schedule(4s, [this](TaskContext /*context*/)
        {
            for (uint8 i = 0; i < GetHarbingerCount(); ++i)
                me->SummonCreature(NPC_HARBINGER_OF_FLAME, HarbingerSpawnPositions[i], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30 * IN_MILLISECONDS);
        }).Schedule(1s, [this](TaskContext context)
        {
            CheckPlayers();
            if (_inProgress)
                context.Repeat(1s);
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        if (summon->GetEntry() != NPC_GENERIC_RAID_BUNNY && summon->GetEntry() != NPC_BURNING_TREANT)
            _engageGUIDs.insert(summon->GetGUID());
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
        _engageGUIDs.erase(summon->GetGUID());
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _engageGUIDs.erase(summon->GetGUID());
        if (!_inProgress)
            return;

        switch (summon->GetEntry())
        {
            case NPC_HARBINGER_OF_FLAME:
                if (++_slainHarbingers == GetHarbingerCount())
                {
                    _scheduler.Schedule(8s, [this](TaskContext /*context*/)
                    {
                        me->SummonCreature(NPC_TORMENTED_PROTECTOR, ProtectorSpawnPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30 * IN_MILLISECONDS);
                    });
                }
                break;
            case NPC_TORMENTED_PROTECTOR:
                _summons.DespawnEntry(NPC_BURNING_TREANT);
                _scheduler.Schedule(2s, [this](TaskContext /*context*/)
                {
                    SelectDefender();
                    DoCastSelf(SPELL_BLESSED_DEFENDER);
                }).Schedule(14s, [this](TaskContext /*context*/)
                {
                    me->SummonCreature(NPC_VOLCANUS, VolcanusSpawnPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, MINUTE * IN_MILLISECONDS);
                });
                break;
            case NPC_VOLCANUS:
                _inProgress = false;
                _scheduler.CancelAll();
                _summons.DespawnEntry(NPC_GENERIC_RAID_BUNNY);
                _instance->SetData(DATA_VOLCANUS_EVENT, DONE);
                RemoveDefenderAuras();
                RemoveBranchObject();
                DoCastSelf(SPELL_BRANCH_OF_NORDRASSIL_VICTORY); // summons the branch which can be taken by the players
                break;
            default:
                break;
        }
    }

    ObjectGuid GetGUID(int32 /*id*/) const override
    {
        return _defenderGUID;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    uint8 GetHarbingerCount() const
    {
        return me->GetMap()->Is25ManRaid() ? 5 : 3;
    }

    static bool IsInArena(Player const* player)
    {
        return player->GetExactDist2d(ArenaCenter) <= ArenaRadius && player->GetPositionZ() >= ArenaMinZ;
    }

    // The quest is meant for a single player but the other players of the raid may take over
    void SelectDefender()
    {
        Player* defender = nullptr;
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (!player->IsAlive() || !IsInArena(player))
                return;

            if (!defender || player->GetGUID() == _defenderGUID || (defender->GetGUID() != _defenderGUID && IsOnDelegation(player)))
                defender = player;
        });

        if (defender)
            _defenderGUID = defender->GetGUID();
    }

    void CheckPlayers()
    {
        bool playersAlive = false;
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (player->IsAlive() && !player->IsGameMaster() && IsInArena(player))
                playersAlive = true;
        });

        if (!playersAlive)
        {
            ResetEvent();
            return;
        }

        for (ObjectGuid const& guid : _engageGUIDs)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive() && !summon->IsEngaged() && !summon->IsInEvadeMode())
                    DoZoneInCombat(summon);
    }

    void ResetEvent()
    {
        _inProgress = false;
        _slainHarbingers = 0;
        _scheduler.CancelAll();
        _summons.DespawnAll();
        _engageGUIDs.clear();
        me->InterruptNonMeleeSpells(true);
        me->RemoveAllAuras();
        RemoveDefenderAuras();
        RemoveBranchObject();
        if (GameObject* branch = me->SummonGameObject(GO_BRANCH_OF_NORDRASSIL, me->GetPosition(), QuaternionData(), 0))
        {
            branch->SetFlag(GAMEOBJECT_FLAGS, GO_FLAG_NOT_SELECTABLE);
            _branchGUID = branch->GetGUID();
        }
        _instance->SetData(DATA_VOLCANUS_EVENT, NOT_STARTED);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void RemoveDefenderAuras() const
    {
        for (uint32 spellId : { SPELL_BLESSED_DEFENDER, SPELL_BLESSED_DEFENDER_PROTECTION, SPELL_BLESSED_DEFENDER_GROWTH, SPELL_BLESSED_DEFENDER_TRANSFORM })
            _instance->DoRemoveAurasDueToSpellOnPlayers(spellId);
    }

    void RemoveBranchObject()
    {
        if (GameObject* branch = ObjectAccessor::GetGameObject(*me, _branchGUID))
            branch->Delete();
        _branchGUID.Clear();
    }

    InstanceScript* _instance;
    SummonList _summons;
    TaskScheduler _scheduler;
    GuidSet _engageGUIDs;
    ObjectGuid _defenderGUID;
    ObjectGuid _branchGUID;
    uint8 _slainHarbingers;
    bool _inProgress;
};

// 209100 - Branch of Nordrassil
struct go_firelands_branch_of_nordrassil : public GameObjectAI
{
    go_firelands_branch_of_nordrassil(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        if (IsOnDelegation(player) && !player->HasItemCount(ITEM_BRANCH_OF_NORDRASSIL, 1, true))
            player->CastSpell(player, SPELL_CREATE_BRANCH_OF_NORDRASSIL, true);
        return true;
    }
};

// All creatures of the event are summoned by the branch which also cleans them up
Creature* GetEventController(Creature* creature)
{
    TempSummon* summon = creature->ToTempSummon();
    return summon ? summon->GetSummonerCreatureBase() : nullptr;
}

// 53825 - Tormented Protector
struct npc_firelands_tormented_protector : public ScriptedAI
{
    npc_firelands_tormented_protector(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_SMOULDERING_ROOTS, 15s);
        _events.ScheduleEvent(EVENT_SUMMON_TREANT, 8s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        _events.Reset();
        ScriptedAI::EnterEvadeMode(why);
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
                case EVENT_SMOULDERING_ROOTS:
                    // Everyone who is not held by the roots is thrown off the plateau by the following stomp
                    DoCastAOE(SPELL_SMOULDERING_ROOTS);
                    _events.ScheduleEvent(EVENT_BURNING_STOMP, 1ms);
                    _events.Repeat(35s);
                    break;
                case EVENT_BURNING_STOMP:
                    DoCastAOE(SPELL_BURNING_STOMP);
                    break;
                case EVENT_SUMMON_TREANT:
                    if (Creature* branch = GetEventController(me))
                        branch->SummonCreature(NPC_BURNING_TREANT, ArenaCenter, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5 * IN_MILLISECONDS);
                    _events.Repeat(me->GetMap()->Is25ManRaid() ? 10s : 15s);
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
    enum Events
    {
        EVENT_SMOULDERING_ROOTS = 1,
        EVENT_BURNING_STOMP,
        EVENT_SUMMON_TREANT
    };

    EventMap _events;
};

// 53832 - Burning Treant. Follows a random player and burns everyone nearby
struct npc_firelands_burning_treant : public ScriptedAI
{
    npc_firelands_burning_treant(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(true);
    }

    void JustAppeared() override
    {
        DoZoneInCombat();
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            DoCastAOE(SPELL_FLAME_TORMENT, true);
            context.Repeat(2s);
        }).Schedule(500ms, [this](TaskContext context)
        {
            Unit* target = ObjectAccessor::GetUnit(*me, _targetGUID);
            if (!target || !target->IsAlive())
            {
                target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true);
                if (target)
                {
                    _targetGUID = target->GetGUID();
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f);
                }
            }
            context.Repeat(1s);
        });
    }

    void AttackStart(Unit* /*target*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll(); // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _targetGUID;
};

// 53833 - Volcanus
struct npc_firelands_volcanus : public ScriptedAI
{
    npc_firelands_volcanus(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        DoZoneInCombat();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_MOLTEN_FIXATION, 1s);
        _events.ScheduleEvent(EVENT_FLAMEWAKE, 6s);
        _events.ScheduleEvent(EVENT_FIRE_PILLAR, 10s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        _events.Reset();
        ScriptedAI::EnterEvadeMode(why);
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
                case EVENT_MOLTEN_FIXATION:
                    // Volcanus hates the defender of Nordrassil
                    DoCastAOE(SPELL_MOLTEN_FIXATION, true);
                    _events.Repeat(20s);
                    break;
                case EVENT_FLAMEWAKE:
                    // The flames become more powerful with every cast
                    DoCastAOE(SPELL_FLAMEWAKE);
                    DoCastSelf(SPELL_FIRE_IT_UP, true);
                    _events.Repeat(6s);
                    break;
                case EVENT_FIRE_PILLAR:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                        SummonFirePillar(target);
                    _events.Repeat(me->GetMap()->Is25ManRaid() ? 8s : 12s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    // The pillars slowly follow their target
    void SummonFirePillar(Unit* target)
    {
        Creature* branch = GetEventController(me);
        if (!branch)
            return;

        Creature* pillar = branch->SummonCreature(NPC_GENERIC_RAID_BUNNY, target->GetRandomNearPosition(12.0f), TEMPSUMMON_TIMED_DESPAWN, 40 * IN_MILLISECONDS);
        if (!pillar)
            return;

        pillar->SetFaction(FACTION_MONSTER);
        pillar->SetReactState(REACT_PASSIVE);
        pillar->SetWalk(true);
        pillar->CastSpell(pillar, SPELL_RAGING_FLAMES);
        pillar->m_Events.AddEventAtOffset([pillar, targetGUID = target->GetGUID()]()
        {
            if (Unit* target = ObjectAccessor::GetUnit(*pillar, targetGUID))
                pillar->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f);
        }, 3500ms);
    }

    enum Events
    {
        EVENT_MOLTEN_FIXATION = 1,
        EVENT_FLAMEWAKE,
        EVENT_FIRE_PILLAR
    };

    EventMap _events;
};

// 54293 - Heart of Ragnaros
struct npc_firelands_heart_of_ragnaros : public NullCreatureAI
{
    npc_firelands_heart_of_ragnaros(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (player && player->IsAlive() && player->IsWithinDist(me, ClickDistance) && CanObtainHeartOfFlame(player))
            player->CastSpell(player, SPELL_CREATE_HEART_OF_FLAME, true);
    }
};

// 100274 - Blessed Defender of Nordrassil
class spell_firelands_blessed_defender : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* caster = GetCaster()->ToCreature();
        ObjectGuid const defenderGUID = caster && caster->IsAIEnabled() ? caster->AI()->GetGUID() : ObjectGuid::Empty;
        targets.remove_if([defenderGUID](WorldObject const* target) { return target->GetGUID() != defenderGUID; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_firelands_blessed_defender::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 100324 - Burning Gaze
class spell_firelands_molten_fixation : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer() || !target->ToPlayer()->HasAura(SPELL_BLESSED_DEFENDER); });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_firelands_molten_fixation::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 101253 - Heart of Ragnaros
class spell_firelands_heart_of_ragnaros : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer() || !CanObtainHeartOfFlame(target->ToPlayer()); });

        // A single heart is enough, all players on the quest are able to use it
        if (targets.size() > 1)
            targets.resize(1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_firelands_heart_of_ragnaros::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 101126 - Heart of Ragnaros
class spell_firelands_summon_heart_of_ragnaros : public SpellScript
{
    // Ragnaros is defeated within the lava, the heart has to be placed on the platform in front of him
    void SetDestination(SpellDestination& destination)
    {
        static Position const HeartPosition = { 1044.0f, -68.0f, 55.5f, 3.1415927f };
        destination.Relocate(HeartPosition);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_firelands_summon_heart_of_ragnaros::SetDestination, EFFECT_0, TARGET_DEST_CASTER);
    }
};
}

void AddSC_firelands_legendary()
{
    using namespace Firelands;
    using namespace Firelands::Legendary;
    RegisterFirelandsCreatureAI(npc_firelands_dull_focus);
    RegisterFirelandsCreatureAI(npc_firelands_circle_of_thorns_portal);
    RegisterFirelandsCreatureAI(npc_firelands_branch_of_nordrassil);
    RegisterFirelandsCreatureAI(npc_firelands_tormented_protector);
    RegisterFirelandsCreatureAI(npc_firelands_burning_treant);
    RegisterFirelandsCreatureAI(npc_firelands_volcanus);
    RegisterFirelandsCreatureAI(npc_firelands_heart_of_ragnaros);
    RegisterGameObjectAI(go_firelands_branch_of_nordrassil);
    RegisterSpellScript(spell_firelands_blessed_defender);
    RegisterSpellScript(spell_firelands_molten_fixation);
    RegisterSpellScript(spell_firelands_heart_of_ragnaros);
    RegisterSpellScript(spell_firelands_summon_heart_of_ragnaros);
}
