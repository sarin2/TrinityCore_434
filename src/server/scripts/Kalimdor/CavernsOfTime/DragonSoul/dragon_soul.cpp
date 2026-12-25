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
#include "AreaTrigger.h"
#include "CellImpl.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "Map.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellScript.h"

namespace DragonSoul
{
void TalkWithTranslation(Creature* speaker, uint8 textGroup, uint8 whisperGroup)
{
    speaker->AI()->Talk(textGroup);
    speaker->GetMap()->DoOnPlayers([speaker, whisperGroup](Player* player)
    {
        if (speaker->IsWithinDist(player, 300.f))
            speaker->AI()->Talk(whisperGroup, player);
    });
}

std::vector<AreaTrigger*> GetAreaTriggersOfSpell(WorldObject const* source, uint32 spellId, float range)
{
    std::vector<AreaTrigger*> areaTriggers;
    std::vector<WorldObject*> objects;
    Trinity::AllWorldObjectsInRange check(source, range);
    Trinity::WorldObjectListSearcher<Trinity::AllWorldObjectsInRange> searcher(source, objects, check, GRID_MAP_TYPE_MASK_AREATRIGGER);
    Cell::VisitGridObjects(source, searcher, range);

    for (WorldObject* object : objects)
        if (AreaTrigger* areaTrigger = object->ToAreaTrigger())
            if (areaTrigger->GetUInt32Value(AREATRIGGER_SPELLID) == spellId)
                areaTriggers.push_back(areaTrigger);

    return areaTriggers;
}

namespace Travel
{
enum Spells
{
    // Travel portals
    SPELL_TELEPORT_VISUAL_ACTIVE        = 108203,
    SPELL_TELEPORT_VISUAL_INACTIVE      = 108227,

    // Player
    SPELL_TELEPORT_WYRMREST_BASE        = 108202,
    SPELL_TELEPORT_WYRMREST_SUMMIT      = 109835,
    SPELL_TELEPORT_SKYFIRE              = 108263,
    SPELL_PARACHUTE                     = 45472
};

enum Texts
{
    // Tyrygosa
    SAY_MORCHOK_DEFEATED_1              = 0,
    SAY_MORCHOK_DEFEATED_2              = 1,
    SAY_MORCHOK_DEFEATED_3              = 2,
    SAY_MORCHOK_DEFEATED_4              = 3,
    SAY_FIRST_GENERAL_DEFEATED          = 4,
    SAY_SECOND_GENERAL_DEFEATED_1       = 5,
    SAY_SECOND_GENERAL_DEFEATED_2       = 6
};

enum Gossips
{
    // Lord Afrasastrasz
    GOSSIP_MENU_LORD_AFRASASTRASZ       = 13411,
    GOSSIP_OPTION_WYRMREST_BASE         = 1,
    GOSSIP_OPTION_WYRMREST_SUMMIT_1     = 2,
    GOSSIP_OPTION_WYRMREST_SUMMIT_2     = 3,
    GOSSIP_OPTION_SKYFIRE               = 4
};

// The players are dropped above the maws and glide down
Position const MawOfGorathJumpPosition  = { -1771.21f, -3039.36f, 155.61f, 3.5514f };
Position const MawOfShumaJumpPosition   = { -1758.8f, -1919.16f, 130.406f, 1.25664f };

// Creatures which bring the raid from one encounter to the next one.
// The spells of the portals are in `npc_spellclick_spells`
struct npc_dragon_soul_travel : public NullCreatureAI
{
    npc_dragon_soul_travel(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        UpdateAvailability();
    }

    void SetData(uint32 type, uint32 /*bossId*/) override
    {
        if (type == DATA_BOSS_STATE_CHANGED)
            UpdateAvailability();
    }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
            return;

        switch (me->GetEntry())
        {
            case NPC_VALEERA:
                Drop(player, MawOfGorathJumpPosition);
                break;
            case NPC_EIENDORMI:
                Drop(player, MawOfShumaJumpPosition);
                break;
            default:
                break;
        }
    }

private:
    void Drop(Player* player, Position const& position)
    {
        player->NearTeleportTo(position);
        // The arenas are more than 300 yards below, the first part is a free fall
        player->m_Events.AddEventAtOffset([player]() { player->CastSpell(player, SPELL_PARACHUTE, true); }, 4s);
    }

    bool IsUnlocked() const
    {
        switch (me->GetEntry())
        {
            case NPC_VALEERA:
            case NPC_EIENDORMI:
                return IsDefeated(DATA_MORCHOK);
            case NPC_NETHESTRASZ:
            case NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY:
                return IsDefeated(DATA_WARLORD_ZONOZZ) && IsDefeated(DATA_YORSAHJ_THE_UNSLEEPING);
            case NPC_TRAVEL_TO_WYRMREST_SUMMIT:
                return IsDefeated(DATA_HAGARA_THE_STORMBINDER);
            case NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE:
                return IsDefeated(DATA_ULTRAXION);
            case NPC_TRAVEL_TO_THE_MAELSTROM:
                return IsDefeated(DATA_SPINE_OF_DEATHWING);
            default:
                return true;
        }
    }

    bool IsDefeated(uint32 bossId) const
    {
        return _instance->GetBossState(bossId) == DONE;
    }

    void UpdateAvailability()
    {
        // Nobody can leave or join a running encounter
        bool const available = IsUnlocked() && !_instance->IsEncounterInProgress();
        if (available)
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        else
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        switch (me->GetEntry())
        {
            case NPC_VALEERA:
            case NPC_EIENDORMI:
            case NPC_NETHESTRASZ:
                break;
            default:
                me->RemoveAurasDueToSpell(available ? SPELL_TELEPORT_VISUAL_INACTIVE : SPELL_TELEPORT_VISUAL_ACTIVE);
                DoCastSelf(available ? SPELL_TELEPORT_VISUAL_ACTIVE : SPELL_TELEPORT_VISUAL_INACTIVE, true);
                break;
        }
    }

    InstanceScript* const _instance;
};

struct npc_dragon_soul_tyrygosa : public NullCreatureAI
{
    npc_dragon_soul_tyrygosa(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void SetData(uint32 type, uint32 bossId) override
    {
        if (type != DATA_BOSS_STATE_CHANGED || _instance->GetBossState(bossId) != DONE)
            return;

        switch (bossId)
        {
            case DATA_MORCHOK:
                _events.ScheduleEvent(SAY_MORCHOK_DEFEATED_1 + 1, 5s);
                _events.ScheduleEvent(SAY_MORCHOK_DEFEATED_2 + 1, 10s);
                _events.ScheduleEvent(SAY_MORCHOK_DEFEATED_3 + 1, 21s);
                _events.ScheduleEvent(SAY_MORCHOK_DEFEATED_4 + 1, 31s);
                break;
            case DATA_WARLORD_ZONOZZ:
            case DATA_YORSAHJ_THE_UNSLEEPING:
                if (_instance->GetBossState(DATA_WARLORD_ZONOZZ) == DONE && _instance->GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) == DONE)
                {
                    _events.ScheduleEvent(SAY_SECOND_GENERAL_DEFEATED_1 + 1, 5s);
                    _events.ScheduleEvent(SAY_SECOND_GENERAL_DEFEATED_2 + 1, 13s);
                }
                else
                    _events.ScheduleEvent(SAY_FIRST_GENERAL_DEFEATED + 1, 5s);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        // The event ids are the text groups increased by one
        while (uint32 eventId = _events.ExecuteEvent())
            Talk(eventId - 1);
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
};

// Brings players who come back after a defeat to the current encounter
struct npc_dragon_soul_lord_afrasastrasz : public ScriptedAI
{
    npc_dragon_soul_lord_afrasastrasz(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_LORD_AFRASASTRASZ)
            return false;

        uint32 spellId = 0;
        switch (gossipListId)
        {
            case GOSSIP_OPTION_WYRMREST_BASE:
                spellId = SPELL_TELEPORT_WYRMREST_BASE;
                break;
            case GOSSIP_OPTION_WYRMREST_SUMMIT_1:
            case GOSSIP_OPTION_WYRMREST_SUMMIT_2:
                spellId = SPELL_TELEPORT_WYRMREST_SUMMIT;
                break;
            case GOSSIP_OPTION_SKYFIRE:
                spellId = SPELL_TELEPORT_SKYFIRE;
                break;
            default:
                return false;
        }

        CloseGossipMenuFor(player);
        if (InstanceScript* instance = me->GetInstanceScript())
            if (!instance->IsEncounterInProgress())
                player->CastSpell(player, spellId, true);

        return true;
    }
};
}

// 107791 - Flood
class spell_dragon_soul_flood : public SpellScript
{
    // The spell is aimed at the target of its own channel, which does not exist before the channel has been started
    void SetTarget(WorldObject*& target)
    {
        if (!target)
            target = GetCaster()->GetVictim();
    }

    void Register() override
    {
        OnObjectTargetSelect.Register(&spell_dragon_soul_flood::SetTarget, EFFECT_0, TARGET_UNIT_CHANNEL_TARGET);
    }
};
}

void AddSC_dragon_soul()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Travel;
    RegisterDragonSoulCreatureAI(npc_dragon_soul_travel);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_tyrygosa);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_lord_afrasastrasz);
    RegisterSpellScript(spell_dragon_soul_flood);
}
