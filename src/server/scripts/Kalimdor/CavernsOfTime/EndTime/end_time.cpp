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

#include "end_time.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"

#include <array>

namespace EndTime
{
enum Events
{
    // Nozdormu
    EVENT_TALK_ENCOUNTER_INTRO = 1,
    EVENT_TALK_ENCOUNTER_OUTRO_1,
    EVENT_TALK_ENCOUNTER_OUTRO_2,
    EVENT_TALK_ENCOUNTER_OUTRO_3,
    EVENT_TALK_ENCOUNTER_OUTRO_4
};

enum Actions
{
    // Nozdormu
    ACTION_ENCOUNTER_INTRO = 1,
    ACTION_ENCOUNTER_OUTRO = 2
};

enum Texts
{
    // Nozdormu
    SAY_ENCOUNTER_INTRO             = 0,
    SAY_ENCOUNTER_OUTRO_1           = 1,
    SAY_ENCOUNTER_OUTRO_2           = 2,
    SAY_ENCOUNTER_OUTRO_3           = 3,
    SAY_ENCOUNTER_OUTRO_4           = 4,
    SAY_OBSIDIAN_DRAGONSHRINE_INTRO = 5,

    // Nozdormu (guide)
    SAY_FIRST_SHRINE_INTRO          = 0,
    SAY_SECOND_SHRINE_INTRO         = 1
};

enum NozdormuSpells
{
    SPELL_TELEPORT_TO_WELL_OF_ETERNITY = 110135
};

enum GossipMenuIds
{
    GOSSIP_MENU_ID_NOZDORMU                 = 13360,
    GOSSIP_MENU_OPTION_ID_WELL_OF_ETERNITY  = 0
};

enum DragonshrineAreaIds
{
    AREA_ID_RUBY_DRAGONSHRINE       = 5790,
    AREA_ID_OBSIDIAN_DRAGONSHRINE   = 5792,
    AREA_ID_AZURE_DRAGONSHRINE      = 5793,
    AREA_ID_EMERALD_DRAGONSHRINE    = 5794,
    AREA_ID_BRONZE_DRAGONSHRINE     = 5795,
    AREA_ID_ENTRYWAY_OF_TIME        = 5796
};

constexpr float NozdormuIntroDistance = 30.0f;

Position const NozdormuEncounterTeleportPosition    = { 4033.37f, -294.457f, 181.613f, 5.8119464f };
Position const NozdormuDefeatTeleportPosition       = { 4138.48f, -429.436f, 122.259f, 5.8119464f };

struct npc_end_time_nozdormu : public NullCreatureAI
{
    npc_end_time_nozdormu(Creature* creature) : NullCreatureAI(creature),  _instance(nullptr), _introDone(false), _shrineIntroDone(false) { }

    void InitializeAI() override
    {
        _instance = me->GetInstanceScript();
    }

    bool GossipHello(Player* player) override
    {
        if (!_instance)
            return true;

        if (_instance->GetBossState(DATA_MUROZOND) == DONE)
            AddGossipItemFor(player, GOSSIP_MENU_ID_NOZDORMU, GOSSIP_MENU_OPTION_ID_WELL_OF_ETERNITY, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);

        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_ID_NOZDORMU, me), me->GetGUID());

        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (_instance && _instance->GetBossState(DATA_MUROZOND) == DONE)
            player->CastSpell(player, SPELL_TELEPORT_TO_WELL_OF_ETERNITY, true);

        return true;
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_shrineIntroDone || !who->IsPlayer() || me->GetAreaId() != AREA_ID_OBSIDIAN_DRAGONSHRINE || !me->IsWithinDistInMap(who, NozdormuIntroDistance))
            return;

        _shrineIntroDone = true;
        Talk(SAY_OBSIDIAN_DRAGONSHRINE_INTRO);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_INTRO:
                if (!_introDone)
                {
                    _events.ScheduleEvent(EVENT_TALK_ENCOUNTER_INTRO, 8s + 400ms);
                    _introDone = true;
                }
                break;
            case ACTION_ENCOUNTER_OUTRO:
                me->setActive(true);
                me->NearTeleportTo(NozdormuDefeatTeleportPosition);
                _events.ScheduleEvent(EVENT_TALK_ENCOUNTER_OUTRO_1, 8s + 700ms);
                me->setActive(false);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TALK_ENCOUNTER_INTRO:
                    Talk(SAY_ENCOUNTER_INTRO);
                    me->setActive(true);
                    me->NearTeleportTo(NozdormuEncounterTeleportPosition);
                    me->setActive(false);
                    break;
                case EVENT_TALK_ENCOUNTER_OUTRO_1:
                    Talk(SAY_ENCOUNTER_OUTRO_1);
                    _events.ScheduleEvent(EVENT_TALK_ENCOUNTER_OUTRO_2, 17s);
                    break;
                case EVENT_TALK_ENCOUNTER_OUTRO_2:
                    Talk(SAY_ENCOUNTER_OUTRO_2);
                    _events.ScheduleEvent(EVENT_TALK_ENCOUNTER_OUTRO_3, 17s);
                    break;
                case EVENT_TALK_ENCOUNTER_OUTRO_3:
                    Talk(SAY_ENCOUNTER_OUTRO_3);
                    _events.ScheduleEvent(EVENT_TALK_ENCOUNTER_OUTRO_4, 14s);
                    break;
                case EVENT_TALK_ENCOUNTER_OUTRO_4:
                    Talk(SAY_ENCOUNTER_OUTRO_4);
                    me->SetFacingTo(3.1765f);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    InstanceScript* _instance;
    bool _introDone;
    bool _shrineIntroDone;
};

// Nozdormu explains each of the dragonshrines when players arrive there for the first time
struct npc_end_time_nozdormu_guide : public NullCreatureAI
{
    npc_end_time_nozdormu_guide(Creature* creature) : NullCreatureAI(creature), _introDone(false) { }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_introDone || !who->IsPlayer() || !me->IsWithinDistInMap(who, NozdormuIntroDistance))
            return;

        _introDone = true;
        switch (me->GetAreaId())
        {
            case AREA_ID_RUBY_DRAGONSHRINE:
            case AREA_ID_EMERALD_DRAGONSHRINE:
                Talk(SAY_SECOND_SHRINE_INTRO);
                break;
            default:
                Talk(SAY_FIRST_SHRINE_INTRO);
                break;
        }
    }

private:
    bool _introDone;
};

enum TimeTransitDeviceSpells
{
    SPELL_TELEPORT_TO_ENTRANCE              = 102564,
    SPELL_TELEPORT_TO_BLUE_DRAGONSHRINE     = 102126,
    SPELL_TELEPORT_TO_RUBY_DRAGONSHRINE     = 102579,
    SPELL_TELEPORT_TO_OBSIDIAN_DRAGONSHRINE = 103868,
    SPELL_TELEPORT_TO_EMERALD_DRAGONSHRINE  = 104761,
    SPELL_TELEPORT_TO_BRONZE_DRAGONSHRINE   = 104764
};

enum TimeTransitGossipMenuIds
{
    GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION = 13321
};

enum TimeTransitGossipIndexes
{
    GOSSIP_INDEX_TELEPORT_TO_ENTRYWAY_OF_TIME       = 0,
    GOSSIP_INDEX_TELEPORT_TO_BRONZE_DRAGONSHRINE    = 9
};

struct TransitDestination
{
    uint32 BossId;
    uint32 AreaId;
    uint32 GossipIndexFirstEcho;
    uint32 GossipIndexSecondEcho;
    uint32 TeleportSpellId;
};

static constexpr std::array<TransitDestination, 4> EchoDestinations =
{{
    { DATA_ECHO_OF_SYLVANAS,    AREA_ID_RUBY_DRAGONSHRINE,      1, 5, SPELL_TELEPORT_TO_RUBY_DRAGONSHRINE       },
    { DATA_ECHO_OF_TYRANDE,     AREA_ID_EMERALD_DRAGONSHRINE,   2, 6, SPELL_TELEPORT_TO_EMERALD_DRAGONSHRINE    },
    { DATA_ECHO_OF_JAINA,       AREA_ID_AZURE_DRAGONSHRINE,     3, 7, SPELL_TELEPORT_TO_BLUE_DRAGONSHRINE       },
    { DATA_ECHO_OF_BAINE,       AREA_ID_OBSIDIAN_DRAGONSHRINE,  4, 8, SPELL_TELEPORT_TO_OBSIDIAN_DRAGONSHRINE   }
}};

struct go_end_time_time_transit_device : public GameObjectAI
{
    go_end_time_time_transit_device(GameObject* gameObject) : GameObjectAI(gameObject), _instance(nullptr) { }

    void InitializeAI() override
    {
        _instance = me->GetInstanceScript();
    }

    bool GossipHello(Player* player) override
    {
        if (!_instance)
            return false;

        // The second echo can be reached after the first one has been defeated, Murozond after both of them
        uint32 firstEcho = _instance->GetData(DATA_FIRST_ECHO);
        uint32 secondEcho = _instance->GetData(DATA_SECOND_ECHO);
        bool firstEchoDefeated = _instance->GetBossState(firstEcho) == DONE;
        bool secondEchoDefeated = _instance->GetBossState(secondEcho) == DONE;
        uint32 areaId = me->GetAreaId();

        if (areaId != AREA_ID_ENTRYWAY_OF_TIME)
            AddDestination(player, GOSSIP_INDEX_TELEPORT_TO_ENTRYWAY_OF_TIME, SPELL_TELEPORT_TO_ENTRANCE);

        if (TransitDestination const* destination = GetDestination(firstEcho))
            if (areaId != destination->AreaId)
                AddDestination(player, destination->GossipIndexFirstEcho, destination->TeleportSpellId);

        if (firstEchoDefeated)
            if (TransitDestination const* destination = GetDestination(secondEcho))
                if (areaId != destination->AreaId)
                    AddDestination(player, destination->GossipIndexSecondEcho, destination->TeleportSpellId);

        if (firstEchoDefeated && secondEchoDefeated && areaId != AREA_ID_BRONZE_DRAGONSHRINE)
            AddDestination(player, GOSSIP_INDEX_TELEPORT_TO_BRONZE_DRAGONSHRINE, SPELL_TELEPORT_TO_BRONZE_DRAGONSHRINE);

        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION, me), me->GetGUID());

        return true;
    }

    bool GossipSelect(Player* player, uint32 /*gossipMenuId*/, uint32 action) override
    {
        uint32 teleportSpellId = player->PlayerTalkClass->GetGossipOptionAction(action) - GOSSIP_ACTION_INFO_DEF;
        CloseGossipMenuFor(player);
        player->CastSpell(player, teleportSpellId);

        return true;
    }

private:
    static TransitDestination const* GetDestination(uint32 bossId)
    {
        for (TransitDestination const& destination : EchoDestinations)
            if (destination.BossId == bossId)
                return &destination;

        return nullptr;
    }

    static void AddDestination(Player* player, uint32 gossipIndex, uint32 teleportSpellId)
    {
        AddGossipItemFor(player, GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION, gossipIndex, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + teleportSpellId);
    }

    InstanceScript* _instance;
};

struct go_end_time_fragment_of_jainas_staff : public GameObjectAI
{
    go_end_time_fragment_of_jainas_staff(GameObject* gameObject) : GameObjectAI(gameObject), _instance(nullptr) { }

    void InitializeAI() override
    {
        _instance = me->GetInstanceScript();
    }

    bool GossipHello(Player* /*player*/) override
    {
        if (!_instance)
            return false;

        _instance->SetData(DATA_COLLECTED_FRAGMENT_OF_JAINAS_STAFF, 0);
        me->DespawnOrUnsummon();

        return true;
    }

private:
    InstanceScript* _instance;
};

enum UndyingFlameSpells
{
    SPELL_SCORCH = 102057
};

// 102056 - Scorch (Undying Flame)
class spell_end_time_scorch : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SCORCH });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_SCORCH, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_end_time_scorch::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_end_time()
{
    using namespace EndTime;
    RegisterEndTimeCreatureAI(npc_end_time_nozdormu);
    RegisterEndTimeCreatureAI(npc_end_time_nozdormu_guide);
    RegisterGameObjectAI(go_end_time_time_transit_device);
    RegisterGameObjectAI(go_end_time_fragment_of_jainas_staff);
    RegisterSpellScript(spell_end_time_scorch);
}
