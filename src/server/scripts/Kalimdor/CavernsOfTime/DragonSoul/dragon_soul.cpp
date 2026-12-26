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
#include "SpellHistory.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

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
    SPELL_RIDE_DRAKE                    = 108582,
    SPELL_PARACHUTE                     = 45472
};

enum Events
{
    // Drakes
    EVENT_TAKE_OFF                      = 1,
    EVENT_CHECK_RIDER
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
Position const WyrmrestSummitPosition   = { -1804.57f, -2395.07f, 341.355f, 0.0836013f };

// The way of the drakes and their speed
std::vector<Position> const MawOfGorathPath =
{
    { -1783.55f, -2419.44f, 48.72f },
    { -1775.13f, -2509.06f, 72.18f },
    { -1733.91f, -2912.01f, 134.36f },
    { -1723.39f, -3015.83f, 153.99f },
    { -1766.11f, -3034.31f, 153.99f }
};

std::vector<Position> const MawOfShumaPath =
{
    { -1783.55f, -2366.56f, 50.00f },
    { -1793.00f, -2330.00f, 58.00f },
    { -1793.00f, -2280.00f, 70.00f },
    { -1785.00f, -2150.00f, 110.00f },
    { -1772.00f, -2000.00f, 150.00f },
    { -1758.80f, -1919.20f, 155.00f }
};

std::vector<Position> const WyrmrestSummitPath =
{
    { -1783.55f, -2419.44f, 48.72f },
    { -1775.13f, -2509.06f, 72.18f },
    { -1669.33f, -2509.67f, 105.00f },
    { -1611.67f, -2408.25f, 150.00f },
    { -1642.65f, -2292.62f, 195.00f },
    { -1740.71f, -2223.96f, 240.00f },
    { -1859.96f, -2234.40f, 285.00f },
    { -1928.89f, -2310.50f, 325.00f },
    { -1896.00f, -2393.00f, 360.00f },
    { -1804.57f, -2395.07f, 362.00f }
};

static constexpr float const DreamWardenSpeed   = 66.f;
static constexpr float const TimeWardenSpeed    = 28.f;
static constexpr float const LifeWardenSpeed    = 40.f;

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
        if (type == DATA_BOSS_STATE_CHANGED || type == DATA_SUMMIT_SPEECH || type == DATA_SKYFIRE_DOCKED)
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
                Ride(player, NPC_DREAM_WARDEN, MawOfGorathPath.front());
                break;
            case NPC_EIENDORMI:
                Ride(player, NPC_TIME_WARDEN, MawOfShumaPath.front());
                break;
            case NPC_NETHESTRASZ:
                Ride(player, NPC_LIFE_WARDEN, WyrmrestSummitPath.front());
                break;
            default:
                break;
        }
    }

private:
    // Every player has an own drake
    void Ride(Player* player, uint32 drakeEntry, Position const& position)
    {
        if (player->GetVehicle() || !player->IsAlive() || player->GetSpellHistory()->HasCooldown(SPELL_RIDE_DRAKE))
            return;

        // The player boards a moment later, a second click must not call another drake
        player->GetSpellHistory()->AddCooldown(SPELL_RIDE_DRAKE, 0, 5s);
        player->Dismount();
        if (Creature* drake = me->SummonCreature(drakeEntry, position, TEMPSUMMON_TIMED_DESPAWN, 45 * IN_MILLISECONDS))
            if (drake->IsAIEnabled())
                drake->AI()->SetGUID(player->GetGUID());
    }

    bool IsUnlocked() const
    {
        switch (me->GetEntry())
        {
            case NPC_VALEERA:
            case NPC_EIENDORMI:
                return IsDefeated(DATA_MORCHOK);
            case NPC_NETHESTRASZ:
                return IsDefeated(DATA_WARLORD_ZONOZZ) && IsDefeated(DATA_YORSAHJ_THE_UNSLEEPING);
            case NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY:
                return IsDefeated(DATA_HAGARA_THE_STORMBINDER) || _instance->GetData(DATA_SUMMIT_SPEECH) == DONE;
            case NPC_TRAVEL_TO_WYRMREST_SUMMIT:
                return IsDefeated(DATA_HAGARA_THE_STORMBINDER);
            case NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE:
                return _instance->GetData(DATA_SKYFIRE_DOCKED) != 0;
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

// 57473 - Life Warden, 57474 - Time Warden, 57475 - Dream Warden
// Carries one player to the next encounter. A player who is not on its back at the end of the way gets there as well
struct npc_dragon_soul_drake : public NullCreatureAI
{
    npc_dragon_soul_drake(Creature* creature) : NullCreatureAI(creature), _boarded(false), _arrived(false) { }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _riderGUID = guid;
        me->SetDisableGravity(true);
        if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
            player->CastSpell(me, SPELL_RIDE_DRAKE, true);
        _events.ScheduleEvent(EVENT_CHECK_RIDER, 3s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _riderGUID)
            return;

        if (apply)
        {
            _boarded = true;
            _events.CancelEvent(EVENT_CHECK_RIDER);
            _events.ScheduleEvent(EVENT_TAKE_OFF, 1s);
        }
        else
            Arrive(passenger->ToPlayer());
    }

    void MovementInform(uint32 type, uint32 /*id*/) override
    {
        if (type != EFFECT_MOTION_TYPE || _arrived || !_boarded)
            return;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID))
            player->ExitVehicle();
        me->DespawnOrUnsummon(1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_TAKE_OFF)
            {
                switch (me->GetEntry())
                {
                    case NPC_DREAM_WARDEN:
                        Fly(MawOfGorathPath, DreamWardenSpeed);
                        break;
                    case NPC_TIME_WARDEN:
                        Fly(MawOfShumaPath, TimeWardenSpeed);
                        break;
                    default:
                        Fly(WyrmrestSummitPath, LifeWardenSpeed);
                        break;
                }
            }
            else
            {
                // The rider could not mount
                Arrive(ObjectAccessor::GetPlayer(*me, _riderGUID));
                me->DespawnOrUnsummon();
            }
        }
    }

private:
    void Fly(std::vector<Position> const& path, float speed)
    {
        me->GetMotionMaster()->MoveSmoothPath(0, path.data(), path.size(), false, true, speed);
    }

    void Arrive(Player* player)
    {
        if (!player || _arrived)
            return;

        _arrived = true;
        uint32 const entry = me->GetEntry();
        // The player leaves the seat first
        player->m_Events.AddEventAtOffset([player, entry]()
        {
            if (player->GetMapId() != 967 || !player->IsAlive())
                return;

            if (entry == NPC_LIFE_WARDEN)
            {
                player->NearTeleportTo(WyrmrestSummitPosition);
                return;
            }

            player->NearTeleportTo(entry == NPC_DREAM_WARDEN ? MawOfGorathJumpPosition : MawOfShumaJumpPosition);
            // The arenas are more than 300 yards below, the first part is a free fall
            player->m_Events.AddEventAtOffset([player]() { player->CastSpell(player, SPELL_PARACHUTE, true); }, 4s);
        }, 100ms);
    }

    EventMap _events;
    ObjectGuid _riderGUID;
    bool _boarded;
    bool _arrived;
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
    RegisterDragonSoulCreatureAI(npc_dragon_soul_drake);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_tyrygosa);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_lord_afrasastrasz);
    RegisterSpellScript(spell_dragon_soul_flood);
}
