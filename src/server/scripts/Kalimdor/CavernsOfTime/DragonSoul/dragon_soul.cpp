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
#include "GameTime.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "PassiveAI.h"
#include "PathGenerator.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellHistory.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "WorldSession.h"

namespace DragonSoul
{
void TalkWithTranslation(Creature* speaker, uint8 textGroup, uint8 whisperGroup, bool wholeMap /*= false*/)
{
    speaker->AI()->Talk(textGroup);
    speaker->GetMap()->DoOnPlayers([speaker, whisperGroup, wholeMap](Player* player)
    {
        if (wholeMap || speaker->IsWithinDist(player, 300.f))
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

SiegeColumn GetSiegeColumn(float positionY)
{
    if (positionY > -2375.f)
        return SIEGE_COLUMN_WEST;

    return positionY < -2435.f ? SIEGE_COLUMN_EAST : SIEGE_COLUMN_MIDDLE;
}

namespace Travel
{
enum Spells
{
    // Travel portals
    SPELL_TELEPORT_VISUAL               = 108203,

    // Rings of light under the drakes in the temple
    SPELL_CLICK_ME_VALEERA              = 95514,
    SPELL_CLICK_ME_EIENDORMI            = 110469,
    SPELL_CLICK_ME_NETHESTRASZ          = 110468,

    // Player
    SPELL_RIDE_DRAKE                    = 108582
};

enum Events
{
    // Drakes
    EVENT_MOUNT_RIDER                   = 1,
    EVENT_CHECK_RIDER,
    EVENT_TAKE_OFF
};

Position const WyrmrestSummitPosition   = { -1804.57f, -2395.07f, 341.355f, 0.0836013f };

// The parachutes carry the players from the middle of the arenas to a free place at the edge
Position const MawOfGorathLandingPosition   = { -1751.f, -1864.f, -224.f };
Position const MawOfShumaLandingPosition    = { -1820.f, -3057.f, -180.5f };

// The way of the drakes from their place in the temple and their speed. Two of them drop their rider above the maws
std::vector<Position> const MawOfGorathPath =
{
    { -1783.00f, -2362.00f, 47.40f },
    { -1785.50f, -2354.00f, 51.50f },
    { -1791.50f, -2334.00f, 58.00f },
    { -1793.00f, -2277.00f, 72.00f },
    { -1784.00f, -2190.00f, 92.00f },
    { -1774.00f, -2062.00f, 118.00f },
    { -1764.00f, -1962.00f, 134.00f },
    { -1758.80f, -1919.16f, 130.41f }
};

std::vector<Position> const MawOfShumaPath =
{
    { -1787.00f, -2426.00f, 47.40f },
    { -1785.50f, -2434.00f, 51.50f },
    { -1781.00f, -2452.00f, 58.00f },
    { -1778.00f, -2523.00f, 74.00f },
    { -1775.00f, -2604.00f, 88.00f },
    { -1774.00f, -2727.00f, 107.00f },
    { -1772.00f, -2868.00f, 130.00f },
    { -1767.50f, -3000.00f, 152.00f },
    { -1771.21f, -3039.36f, 155.61f }
};

std::vector<Position> const WyrmrestSummitPath =
{
    { -1754.00f, -2395.00f, 47.40f },
    { -1746.00f, -2393.30f, 51.50f },
    { -1727.30f, -2387.50f, 58.00f },
    { -1690.00f, -2386.00f, 65.00f },
    { -1668.60f, -2363.00f, 78.00f },
    { -1676.00f, -2320.00f, 91.00f },
    { -1710.60f, -2299.00f, 104.00f },
    { -1751.00f, -2288.00f, 117.00f },
    { -1790.00f, -2288.00f, 130.00f },
    { -1832.00f, -2296.50f, 143.00f },
    { -1871.00f, -2320.00f, 156.00f },
    { -1893.00f, -2352.00f, 169.00f },
    { -1900.00f, -2396.00f, 182.00f },
    { -1904.00f, -2443.00f, 195.00f },
    { -1891.60f, -2485.00f, 208.00f },
    { -1858.00f, -2512.00f, 221.00f },
    { -1819.00f, -2530.00f, 234.00f },
    { -1777.00f, -2524.00f, 247.00f },
    { -1738.00f, -2498.00f, 260.00f },
    { -1719.00f, -2460.00f, 273.00f },
    { -1712.00f, -2414.00f, 286.00f },
    { -1712.00f, -2366.00f, 299.00f },
    { -1711.00f, -2320.00f, 312.00f },
    { -1731.00f, -2282.00f, 325.00f },
    { -1766.00f, -2276.00f, 338.00f },
    { -1800.00f, -2289.00f, 351.00f },
    { -1815.00f, -2312.00f, 356.00f },
    { -1812.00f, -2340.00f, 353.00f },
    { -1800.30f, -2363.00f, 345.00f }
};

static constexpr float const DreamWardenSpeed   = 43.f;
static constexpr float const TimeWardenSpeed    = 42.f;
static constexpr float const LifeWardenSpeed    = 44.f;

static constexpr float const FreeFallSpeed      = 60.148f;
static constexpr float const ParachuteFallSpeed = 7.f;
static constexpr float const ParachuteHeight    = 50.f;
static constexpr float const ArenaRadius        = 150.f;

// Creatures which bring the raid from one encounter to the next one.
// The spells of the portals are in `npc_spellclick_spells`
struct npc_dragon_soul_travel : public NullCreatureAI
{
    npc_dragon_soul_travel(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void InitializeAI() override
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
                Ride(player, NPC_DREAM_WARDEN, MawOfGorathPath);
                break;
            case NPC_EIENDORMI:
                Ride(player, NPC_TIME_WARDEN, MawOfShumaPath);
                break;
            case NPC_NETHESTRASZ:
                Ride(player, NPC_LIFE_WARDEN, WyrmrestSummitPath);
                break;
            // The creatures of the temple are not visible in the phase of the calm Maelstrom
            case NPC_TRAVEL_TO_THE_MAELSTROM:
                if (IsDefeated(DATA_MADNESS_OF_DEATHWING))
                    player->CastSpell(player, SPELL_CALM_MAELSTROM_SKYBOX, true);
                break;
            case NPC_TRAVEL_TO_WYRMREST_BASE:
            case NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE:
                player->RemoveAurasDueToSpell(SPELL_CALM_MAELSTROM_SKYBOX);
                break;
            default:
                break;
        }
    }

private:
    // Every player has an own drake, which appears in the place of the one in the temple
    void Ride(Player* player, uint32 drakeEntry, std::vector<Position> const& path)
    {
        if (player->GetVehicle() || !player->IsAlive() || player->GetSpellHistory()->HasCooldown(SPELL_RIDE_DRAKE))
            return;

        // The player boards a moment later, a second click must not call another drake
        player->GetSpellHistory()->AddCooldown(SPELL_RIDE_DRAKE, 0, 5s);
        player->Dismount();
        Position position = me->GetPosition();
        position.SetOrientation(position.GetAngle(&path[1]));
        if (Creature* drake = me->SummonCreature(drakeEntry, position, TEMPSUMMON_TIMED_DESPAWN, 45 * IN_MILLISECONDS))
            if (drake->IsAIEnabled())
                drake->AI()->SetGUID(player->GetGUID());
    }

    bool IsUnlocked() const
    {
        switch (me->GetEntry())
        {
            case NPC_VALEERA:
                return IsDefeated(DATA_MORCHOK) && !IsDefeated(DATA_WARLORD_ZONOZZ);
            case NPC_EIENDORMI:
                return IsDefeated(DATA_MORCHOK) && !IsDefeated(DATA_YORSAHJ_THE_UNSLEEPING);
            case NPC_NETHESTRASZ:
                return IsDefeated(DATA_WARLORD_ZONOZZ) && IsDefeated(DATA_YORSAHJ_THE_UNSLEEPING);
            case NPC_TRAVEL_TO_WYRMREST_TEMPLE:
                // One in the arena of each general
                return IsDefeated(me->GetExactDist2d(&ZonozzCenterPosition) < me->GetExactDist2d(&YorsahjCenterPosition) ? DATA_WARLORD_ZONOZZ : DATA_YORSAHJ_THE_UNSLEEPING);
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
        bool const unlocked = IsUnlocked();
        // Nobody can leave or join a running encounter
        bool const available = unlocked && !_instance->IsEncounterInProgress();
        if (available)
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        else
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        switch (me->GetEntry())
        {
            case NPC_VALEERA:
                UpdateVisual(SPELL_CLICK_ME_VALEERA, available);
                break;
            case NPC_EIENDORMI:
                UpdateVisual(SPELL_CLICK_ME_EIENDORMI, available);
                break;
            case NPC_NETHESTRASZ:
                UpdateVisibility(unlocked);
                UpdateVisual(SPELL_CLICK_ME_NETHESTRASZ, available);
                break;
            default:
                UpdateVisibility(unlocked);
                UpdateVisual(SPELL_TELEPORT_VISUAL, unlocked);
                break;
        }
    }

    void UpdateVisibility(bool visible)
    {
        if (me->IsVisible() != visible)
            me->SetVisible(visible);
    }

    void UpdateVisual(uint32 spellId, bool apply)
    {
        if (!apply)
            me->RemoveAurasDueToSpell(spellId);
        else if (!me->HasAura(spellId))
            DoCastSelf(spellId, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellMod(SPELLVALUE_DURATION, -1));
    }

    InstanceScript* const _instance;
};

// The arenas are more than 300 yards below, the first part of the way is a free fall
void OpenParachute(Player* player, Position const& landing, Milliseconds fallTime)
{
    player->m_Events.AddEventAtOffset([player, landing, fallTime]()
    {
        // The client has not answered yet, the player is still in the old place
        if (player->IsBeingTeleportedNear())
        {
            OpenParachute(player, landing, fallTime);
            return;
        }

        // Somebody may have been called away
        if (player->GetMapId() != DragonSoulMapId || !player->IsAlive() || player->GetExactDist2d(&landing) > ArenaRadius)
            return;

        // The client reports the position only twice a second, and the parachute needs some time to reach it as well
        float const ground = player->GetMap()->GetHeight(player->GetPhaseShift(), *player, true, 400.f);
        int32 const delay = std::clamp<int32>(GameTime::GetGameTimeMS() - player->m_movementInfo.time + player->GetSession()->GetLatency() / 2, 0, 2 * IN_MILLISECONDS);
        float const height = player->GetPositionZ() - ground - FreeFallSpeed * delay / float(IN_MILLISECONDS);
        if (height > ParachuteHeight && fallTime < (player->IsFalling() ? 7s : 4s))
        {
            // Somebody who reaches the ground before the parachute reaches him is not hurt
            if (ground > INVALID_HEIGHT)
                player->SetFallInformation(0, ground);
            OpenParachute(player, landing, fallTime + 100ms);
            return;
        }

        player->CastSpell(player, SPELL_PARACHUTE, true);
        float const glideTime = std::max(height, ParachuteHeight / 2) / ParachuteFallSpeed;
        player->KnockbackFrom(2 * player->GetPositionX() - landing.GetPositionX(), 2 * player->GetPositionY() - landing.GetPositionY(), player->GetExactDist2d(&landing) / glideTime, 0.f);
    }, 100ms);
}

// 57473 - Life Warden, 57474 - Time Warden, 57475 - Dream Warden
// Carries one player to the next encounter. A player who is not on its back at the end of the way gets there as well
struct npc_dragon_soul_drake : public NullCreatureAI
{
    npc_dragon_soul_drake(Creature* creature) : NullCreatureAI(creature), _boarded(false), _arrived(false), _landed(false) { }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _riderGUID = guid;
        _events.ScheduleEvent(EVENT_MOUNT_RIDER, 500ms);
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

        _landed = me->GetEntry() == NPC_LIFE_WARDEN;
        if (Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID))
            player->ExitVehicle();

        // The Life Warden flies over the platform
        if (_landed)
            me->GetMotionMaster()->MovePoint(0, me->GetPositionWithOffset({ 20.f, 0.f, 17.f }), false, 15.f);
        me->DespawnOrUnsummon(2s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOUNT_RIDER:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID))
                        player->CastSpell(me, SPELL_RIDE_DRAKE, true);
                    break;
                case EVENT_CHECK_RIDER:
                    // The rider could not mount
                    Arrive(ObjectAccessor::GetPlayer(*me, _riderGUID));
                    me->DespawnOrUnsummon();
                    break;
                case EVENT_TAKE_OFF:
                    me->SetDisableGravity(true);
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
                    break;
                default:
                    break;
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
        // The rider gets down on the summit, where the drake touches the ground
        if (_landed)
            return;

        // The player leaves the seat first
        player->m_Events.AddEventAtOffset([player, entry = me->GetEntry(), exitPosition = me->GetPosition()]()
        {
            // A player who follows a summon leaves the drake as well
            if (player->GetMapId() != DragonSoulMapId || !player->IsAlive() || player->IsBeingTeleported() || player->GetExactDist(&exitPosition) > 50.f)
                return;

            if (entry == NPC_LIFE_WARDEN)
            {
                player->NearTeleportTo(WyrmrestSummitPosition);
                return;
            }

            Position dropPosition = entry == NPC_DREAM_WARDEN ? MawOfGorathPath.back() : MawOfShumaPath.back();
            dropPosition.SetOrientation(player->GetOrientation());
            player->NearTeleportTo(dropPosition);
            OpenParachute(player, entry == NPC_DREAM_WARDEN ? MawOfGorathLandingPosition : MawOfShumaLandingPosition, 100ms);
        }, 100ms);
    }

    EventMap _events;
    ObjectGuid _riderGUID;
    bool _boarded;
    bool _arrived;
    bool _landed;
};
}

namespace Siege
{
enum Spells
{
    // Lord Afrasastrasz
    SPELL_TELEPORT_WYRMREST_BASE        = 108202,
    SPELL_TELEPORT_WYRMREST_SUMMIT      = 109835,
    SPELL_TELEPORT_SKYFIRE              = 108263,

    // Crimson Lifebinder
    SPELL_LIFEBINDER_RESURRECTION       = 109655,

    // Faceless Destroyer, Faceless Corruptor
    SPELL_RESET_FACELESS                = 109016,
    SPELL_SHADOW_BOLT                   = 96516
};

enum Events
{
    // Tyrygosa
    EVENT_REVIVE                        = 1,

    // Crimson Lifebinder
    EVENT_NEXT_STOP,
    EVENT_RESURRECT,

    // Servants of the Old Gods
    EVENT_LOOK_FOR_SOLDIERS,
    EVENT_SHADOW_BOLT,
    EVENT_RETURN_TO_MAW
};

enum Data
{
    // Side of a servant of the Old Gods in front of his opponent
    DATA_STANDS_ON_THE_RIGHT            = 1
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

// Middle of the twelve defenders of every column at the entrance
Position const ColumnSpawnPositions[SIEGE_COLUMN_COUNT] =
{
    { -2306.37f, -2419.67f, 83.89f, 6.14356f },
    { -2293.77f, -2365.62f, 83.47f, 6.14356f },
    { -2312.48f, -2445.82f, 82.09f, 6.14356f }
};

struct SiegeNode
{
    Position Center;    // The orientation is used at the places where the column stops
    SiegeStage Stage;
};

std::vector<SiegeNode> const ColumnRoutes[SIEGE_COLUMN_COUNT] =
{
    {
        { { -2266.00f, -2400.00f, 82.00f, 0.00f }, SIEGE_STAGE_FIRST_GROUP  },
        { { -2222.00f, -2398.00f, 84.80f, 0.00f }, SIEGE_STAGE_FIRST_GROUP  },
        { { -2180.00f, -2396.00f, 82.50f, 0.00f }, SIEGE_STAGE_SECOND_GROUP },
        { { -2152.00f, -2406.00f, 80.50f, 0.00f }, SIEGE_STAGE_SECOND_GROUP },
        { { -2094.00f, -2411.00f, 72.80f, 0.00f }, SIEGE_STAGE_MORCHOK      },
        { { -1981.00f, -2411.00f, 69.05f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1905.00f, -2403.00f, 52.20f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1878.00f, -2403.00f, 52.24f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1848.00f, -2397.00f, 52.23f, 0.00f }, SIEGE_STAGE_TEMPLE       }
    },
    {
        { { -2207.00f, -2349.00f, 80.20f, 0.00f }, SIEGE_STAGE_FIRST_GROUP  },
        { { -2152.00f, -2360.00f, 82.00f, 0.00f }, SIEGE_STAGE_SECOND_GROUP },
        { { -2130.00f, -2361.00f, 82.00f, 0.00f }, SIEGE_STAGE_MORCHOK      },
        { { -2078.00f, -2340.00f, 76.50f, 0.00f }, SIEGE_STAGE_MORCHOK      },
        { { -2030.00f, -2344.00f, 69.10f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1981.00f, -2350.00f, 65.44f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1935.00f, -2318.00f, 58.80f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1870.00f, -2300.00f, 52.20f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1800.00f, -2296.00f, 52.25f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1796.00f, -2318.00f, 52.25f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1791.70f, -2331.50f, 52.30f, 1.57f }, SIEGE_STAGE_TEMPLE       }
    },
    {
        { { -2222.00f, -2470.00f, 81.00f, 0.00f }, SIEGE_STAGE_FIRST_GROUP  },
        { { -2164.00f, -2489.00f, 76.20f, 0.00f }, SIEGE_STAGE_SECOND_GROUP },
        { { -2108.00f, -2515.00f, 78.80f, 0.00f }, SIEGE_STAGE_MORCHOK      },
        { { -2040.00f, -2490.00f, 70.00f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1981.00f, -2472.00f, 64.60f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1866.00f, -2490.00f, 51.50f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1784.00f, -2499.00f, 52.25f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1779.50f, -2478.00f, 52.28f, 0.00f }, SIEGE_STAGE_TEMPLE       },
        { { -1780.70f, -2455.50f, 52.29f, 4.71f }, SIEGE_STAGE_TEMPLE       }
    }
};

struct SiegeOfficer
{
    ObjectGuid::LowType SpawnId;
    float Forward;                  // Place in the marching column
    float Left;
    Position TemplePosition;
};

SiegeOfficer const SiegeOfficers[] =
{
    { 370566,  9.0f,  0.0f, { -1792.6f, -2395.2f, 45.60f, 0.263f } }, // Lord Afrasastrasz
    { 370567,  5.5f, -4.0f, { -1790.4f, -2390.6f, 45.60f, 5.655f } }, // Crimson Lifebinders
    { 370549,  7.0f, -7.9f, { -1789.9f, -2400.6f, 45.60f, 1.110f } },
    { 370653,  6.6f, -0.2f, { -1791.7f, -2323.3f, 52.25f, 1.570f } }, // Wyrmrest Captains
    { 370582,  7.3f, -0.7f, { -1780.7f, -2463.7f, 52.25f, 4.710f } },
    { 370654, 11.0f, -3.8f, { -1802.0f, -2324.5f, 52.25f, 1.570f } }, // Wyrmrest Protectors
    { 370595, 11.0f,  3.8f, { -1771.5f, -2461.5f, 52.25f, 4.710f } }
};

static constexpr float const RoadColumnDistance = 20.f; // The outer columns stand behind the middle one if they have to use the road
static constexpr float const RoadColumnOffset   = 8.f;
static constexpr float const PathStepLength     = 4.f;
static constexpr float const MaxLegLength       = 380.f; // The client gets the points as offsets to the middle of the path, which are limited to 256 yards

// The army of the Wyrmrest Accord follows the raid to Morchok and occupies the gates of the temple after his death. It fights only against the servants of the Old Gods
struct npc_dragon_soul_siege_army : public NullCreatureAI
{
    npc_dragon_soul_siege_army(Creature* creature) : NullCreatureAI(creature), _stage(SIEGE_STAGE_ENTRANCE), _marching(false)
    {
        Position spawn;
        creature->GetRespawnPosition(spawn.m_positionX, spawn.m_positionY, spawn.m_positionZ);
        _column = GetSiegeColumn(spawn.GetPositionY());

        auto officer = std::find_if(std::begin(SiegeOfficers), std::end(SiegeOfficers), [creature](SiegeOfficer const& officer) { return officer.SpawnId == creature->GetSpawnId(); });
        if (officer != std::end(SiegeOfficers))
        {
            _forward = officer->Forward;
            _left = officer->Left;
            _templePosition = officer->TemplePosition;
        }
        else
        {
            Position const& center = ColumnSpawnPositions[_column];
            float const distance = center.GetExactDist2d(&spawn);
            float const angle = center.GetAngle(&spawn) - center.GetOrientation();
            _forward = distance * std::cos(angle);
            _left = distance * std::sin(angle);
        }
    }

    void JustAppeared() override
    {
        // The soldiers in front of the gates
        if (me->IsSummon())
            me->SetImmuneToNPC(false);
    }

    // Everybody keeps his place
    void AttackStart(Unit* target) override
    {
        if (!_marching && me->IsWithinMeleeRange(target))
            me->Attack(target, true);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_SIEGE_STAGE + uint32(_column))
            return;

        if (value == SIEGE_STAGE_TEMPLE_ARRIVED)
        {
            SetRoute(SIEGE_STAGE_TEMPLE, me->GetPosition());
            me->NearTeleportTo(_route.back());
            HoldPosition(_route.back());
            _route.clear();
        }
        else
        {
            bool const waitForOfficers = _stage == SIEGE_STAGE_ENTRANCE && (me->GetEntry() == NPC_WYRMREST_DEFENDER_1 || me->GetEntry() == NPC_WYRMREST_DEFENDER_2);
            SetRoute(SiegeStage(value), GetColumnCenter());
            me->setActive(true);
            if (!waitForOfficers)
                MoveOn();
            else
                me->m_Events.AddEventAtOffset([this]()
                {
                    if (!_marching)
                        MoveOn();
                }, 1500ms);
        }
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!_marching)
        {
            if (me->GetVictim())
                DoMeleeAttackIfReady();
            return;
        }

        if (!me->movespline->Finalized())
        {
            if (!_route.empty() && me->movespline->timeRemaining() < 400)
                MoveOn();
            return;
        }

        // Somebody has stopped the creature by talking to it
        if (me->GetExactDist2d(&_legEnd) > 1.f)
            SetRoute(_stage, me->GetPosition());

        if (!_route.empty())
            MoveOn();
        else
        {
            _marching = false;
            me->setActive(false);
            HoldPosition(me->GetPosition());
        }
    }

private:
    void HoldPosition(Position const& position)
    {
        me->SetHomePosition(position);
        if (_stage == SIEGE_STAGE_TEMPLE && _column != SIEGE_COLUMN_MIDDLE)
            me->SetImmuneToNPC(false);
    }

    // All members have to choose the same way
    Position GetColumnCenter() const
    {
        std::list<Creature*> soldiers;
        for (uint32 entry : { NPC_WYRMREST_DEFENDER_1, NPC_WYRMREST_DEFENDER_2 })
            me->GetCreatureListWithEntryInGrid(soldiers, entry, 100.f);

        float x = 0.f;
        float y = 0.f;
        uint32 count = 0;
        for (Creature const* soldier : soldiers)
        {
            Position spawn;
            soldier->GetRespawnPosition(spawn.m_positionX, spawn.m_positionY, spawn.m_positionZ);
            if (GetSiegeColumn(spawn.GetPositionY()) != _column)
                continue;

            x += soldier->GetPositionX();
            y += soldier->GetPositionY();
            ++count;
        }

        return count ? Position(x / count, y / count) : me->GetPosition();
    }

    // Collects the places of this creature at all nodes which are ahead
    void SetRoute(SiegeStage stage, Position const& start)
    {
        bool const onRoad = stage == SIEGE_STAGE_MORCHOK_ROAD;
        std::vector<SiegeNode> const& nodes = ColumnRoutes[onRoad ? SIEGE_COLUMN_MIDDLE : _column];
        std::vector<Position> centers;
        for (SiegeNode const& node : nodes)
        {
            // The officers go to their own places instead of the last node
            if (node.Stage > stage || (_templePosition && &node == &nodes.back()))
                break;

            // All ways lead north, a column which comes from another way does not turn off sharply
            float const distance = node.Center.GetPositionX() - start.GetPositionX();
            bool const isAhead = distance > 1.f && distance > std::fabs(node.Center.GetPositionY() - start.GetPositionY());
            if (!centers.empty() || isAhead || &node == &nodes.back())
                centers.push_back(node.Center);
        }

        _route.clear();
        for (std::size_t i = 0; i < centers.size(); ++i)
        {
            bool const stop = i + 1 == centers.size();
            float const orientation = stop ? centers[i].GetOrientation() : (i ? centers[i - 1] : me->GetPosition()).GetAngle(&centers[i + 1]);
            float forward = stop ? _forward : 0.f;
            float left = _left;
            if (onRoad)
            {
                forward -= stop ? RoadColumnDistance : 0.f;
                left += _column == SIEGE_COLUMN_WEST ? RoadColumnOffset : -RoadColumnOffset;
            }

            if (stop && stage == SIEGE_STAGE_TEMPLE)
            {
                if (_templePosition)
                    forward = 0.f;
                else if (_column != SIEGE_COLUMN_MIDDLE)
                {
                    // The outer columns turn round at their gates, nobody changes his place for that
                    forward = -forward;
                    left = -left;
                }
            }

            float const x = centers[i].GetPositionX() + forward * std::cos(orientation) - left * std::sin(orientation);
            float const y = centers[i].GetPositionY() + forward * std::sin(orientation) + left * std::cos(orientation);
            float z = centers[i].GetPositionZ() + 5.f;
            me->UpdateGroundPositionZ(x, y, z);
            _route.emplace_back(x, y, z, orientation);
        }

        if (stage == SIEGE_STAGE_TEMPLE && _templePosition)
            _route.push_back(*_templePosition);

        _stage = stage;
    }

    void MoveOn()
    {
        if (_route.empty())
            return;

        Movement::PointsArray path = { G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()) };
        float length = 0.f;
        std::size_t nodes = 0;
        for (; nodes < _route.size(); ++nodes)
        {
            Position const start(path.back().x, path.back().y, path.back().z);
            length += start.GetExactDist2d(&_route[nodes]);
            if (nodes && length > MaxLegLength)
                break;

            AppendPath(path, start, _route[nodes]);
        }

        _legEnd.Relocate(path.back().x, path.back().y, path.back().z, _route[nodes - 1].GetOrientation());
        _route.erase(_route.begin(), _route.begin() + nodes);
        _marching = true;
        if (path.size() < 2)
            return;

        Movement::MoveSplineInit init(me);
        init.MovebyPath(path);
        init.SetWalk(false);
        if (_route.empty())
            init.SetFacing(_legEnd.GetOrientation());
        init.Launch();
    }

    // The soldiers keep their formation on a straight line, the navigation mesh leads them around obstacles
    void AppendPath(Movement::PointsArray& path, Position const& start, Position const& destination)
    {
        PathGenerator straightLine(me);
        straightLine.SetUseRaycast(true);
        straightLine.CalculatePath(start, destination);
        if (straightLine.GetPathType() == PATHFIND_NORMAL)
        {
            uint32 const steps = uint32(std::ceil(start.GetExactDist2d(&destination) / PathStepLength));
            for (uint32 i = 1; i <= steps; ++i)
            {
                float const x = start.GetPositionX() + (destination.GetPositionX() - start.GetPositionX()) * i / steps;
                float const y = start.GetPositionY() + (destination.GetPositionY() - start.GetPositionY()) * i / steps;
                float z = path.back().z + 3.f;
                me->UpdateGroundPositionZ(x, y, z);
                path.emplace_back(x, y, z);
            }
            return;
        }

        PathGenerator generator(me);
        generator.CalculatePath(start, destination);
        for (G3D::Vector3 const& point : generator.GetPath())
            if ((point - path.back()).length() > 0.5f)
                path.push_back(point);
    }

    SiegeColumn _column;
    SiegeStage _stage;
    float _forward;
    float _left;
    Optional<Position> _templePosition;
    std::vector<Position> _route;
    Position _legEnd;
    bool _marching;
};

// Ways from the maws of the two generals to the gates
std::vector<Position> const GateAttackRoutes[SIEGE_COLUMN_COUNT] =
{
    { },
    { { -1797.0f, -2070.0f, 44.0f }, { -1791.7f, -2315.0f, 52.3f } },
    { { -1799.0f, -2850.0f, 59.7f }, { -1770.0f, -2730.0f, 59.8f }, { -1780.7f, -2472.0f, 52.3f } }
};

static constexpr float const GateAttackWidth        = 5.f;
static constexpr float const WaveRadius             = 8.f;
static constexpr float const SoldierSearchRadius    = 20.f;
static constexpr float const PairAngle              = 0.5f;
static constexpr float const EnemyDistance          = 2.f;
static constexpr int32 const EnemyMinHealthPct      = 20;
static constexpr int32 const SoldierMinHealthPct    = 50;

// The servants of the Old Gods attack until the general in their maw is defeated. Those who appear at the maw march to the gate, the others
// fight in the valley. Nobody wins this battle: a faceless one who has lost too much health disappears and begins again at the maw
struct npc_dragon_soul_siege_faceless : public ScriptedAI
{
    npc_dragon_soul_siege_faceless(Creature* creature) : ScriptedAI(creature), _column(GetSiegeColumn(creature->GetPositionY())), _offset(0.f), _attacksGate(false), _isRight(false), _defeated(false)
    {
        // The way to the gate begins far away from the players in the hall
        creature->setActive(true);
    }

    void JustAppeared() override
    {
        // He looks for his opponents himself, the raid must not be drawn into this battle
        me->SetReactState(REACT_PASSIVE);
        if (!GateAttackRoutes[_column].empty())
        {
            Position const& maw = GateAttackRoutes[_column].front();
            _offset = std::clamp(me->GetPositionX() - maw.GetPositionX(), -GateAttackWidth, GateAttackWidth);
            _attacksGate = me->GetExactDist2d(&maw) < WaveRadius;
        }
        // The tentacles cannot walk to another soldier
        ScheduleEvents(me->GetEntry() == NPC_RUIN_TENTACLE ? 1ms : 500ms);
    }

    void AttackStart(Unit* target) override
    {
        if (!target->IsCreature() || !me->Attack(target, true))
            return;

        me->setActive(false);
        if (me->GetEntry() == NPC_RUIN_TENTACLE || (!me->isMoving() && me->IsWithinMeleeRange(target)))
            return;

        // The soldiers never leave their places. The two enemies of a captain stand side by side, a protector has a pillar to his left
        Position const& soldier = target->ToCreature()->GetHomePosition();
        for (Unit* attacker : target->getAttackers())
            if (attacker != me && attacker->IsCreature() && attacker->IsAIEnabled())
                _isRight = !attacker->ToCreature()->AI()->GetData(DATA_STANDS_ON_THE_RIGHT);
        float angle = soldier.GetOrientation() + (_isRight ? -PairAngle : PairAngle);
        if (target->GetEntry() == NPC_WYRMREST_PROTECTOR)
            angle = soldier.GetOrientation() - PairAngle / 2;
        float const distance = target->GetCombatReach() + EnemyDistance;
        me->GetMotionMaster()->MovePoint(0, soldier.GetPositionX() + distance * std::cos(angle), soldier.GetPositionY() + distance * std::sin(angle), soldier.GetPositionZ());
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_STANDS_ON_THE_RIGHT && _isRight;
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (victim->HealthBelowPctDamaged(SoldierMinHealthPct, damage))
            damage = 0;
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->HealthBelowPctDamaged(EnemyMinHealthPct, damage))
        {
            damage = 0;
            _defeated = me->GetEntry() != NPC_RUIN_TENTACLE;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_defeated)
        {
            _defeated = false;
            me->setActive(true);
            me->CombatStop(true);
            me->GetMotionMaster()->Clear();
            DoCastSelf(SPELL_RESET_FACELESS);
            _events.Reset();
            _events.ScheduleEvent(EVENT_RETURN_TO_MAW, 2s);
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LOOK_FOR_SOLDIERS:
                    LookForSoldiers();
                    _events.Repeat(1s);
                    break;
                case EVENT_SHADOW_BOLT:
                    if (me->GetVictim())
                        DoCastVictim(SPELL_SHADOW_BOLT);
                    _events.Repeat(3400ms, 4700ms);
                    break;
                case EVENT_RETURN_TO_MAW:
                    if (!GateAttackRoutes[_column].empty())
                    {
                        Position maw = GateAttackRoutes[_column].front();
                        maw.m_positionX += _offset;
                        me->NearTeleportTo(maw);
                        me->SetHomePosition(maw);
                    }
                    ScheduleEvents(1500ms);
                    break;
                default:
                    break;
            }
        }

        if (me->GetVictim())
            DoMeleeAttackIfReady();
    }

private:
    void ScheduleEvents(Milliseconds delay)
    {
        _events.ScheduleEvent(EVENT_LOOK_FOR_SOLDIERS, delay);
        if (me->GetEntry() == NPC_FACELESS_CORRUPTOR)
            _events.ScheduleEvent(EVENT_SHADOW_BOLT, 3s, 5s);
    }

    void LookForSoldiers()
    {
        std::list<Creature*> soldiers;
        for (uint32 entry : { NPC_WYRMREST_DEFENDER_1, NPC_WYRMREST_DEFENDER_2, NPC_WYRMREST_CAPTAIN, NPC_WYRMREST_PROTECTOR })
            me->GetCreatureListWithEntryInGrid(soldiers, entry, SoldierSearchRadius);
        soldiers.remove_if([](Creature const* soldier) { return soldier->IsImmuneToNPC(); });

        if (Unit* victim = me->GetVictim())
        {
            // Everybody beside him joins the fight
            if (me->IsWithinMeleeRange(victim))
                for (Creature* soldier : soldiers)
                    if (!soldier->GetVictim())
                        soldier->AI()->AttackStart(me);
            return;
        }

        soldiers.sort(Trinity::ObjectDistanceOrderPred(me));
        auto opponent = std::find_if(soldiers.begin(), soldiers.end(), [this](Creature const* soldier)
        {
            // In the valley every enemy has his own soldiers
            if (!_attacksGate)
                return soldier->IsSummon() && !soldier->GetVictim() && soldier->getAttackers().empty();

            // The officers stand in front of the others at the gate
            std::size_t const maxAttackers = soldier->GetEntry() == NPC_WYRMREST_CAPTAIN ? 2 : (soldier->GetEntry() == NPC_WYRMREST_PROTECTOR ? 1 : 0);
            return !soldier->IsSummon() && soldier->getAttackers().size() < maxAttackers;
        });

        if (opponent != soldiers.end())
            AttackStart(*opponent);
        else if (me->GetEntry() != NPC_RUIN_TENTACLE && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
            MarchToGate();
    }

    void MarchToGate()
    {
        float const distance = std::fabs(me->GetPositionY() - SummitCenterPosition.GetPositionY());
        for (Position node : GateAttackRoutes[_column])
        {
            if (std::fabs(node.GetPositionY() - SummitCenterPosition.GetPositionY()) > distance - 5.f)
                continue;

            node.m_positionX += _offset;
            me->GetMotionMaster()->MovePoint(0, node);
            return;
        }
    }

    EventMap _events;
    SiegeColumn _column;
    float _offset;      // Distance to the middle of the way
    bool _attacksGate;
    bool _isRight;
    bool _defeated;
};

// Brings players who come back after a defeat to the current encounter
struct npc_dragon_soul_lord_afrasastrasz : public npc_dragon_soul_siege_army
{
    npc_dragon_soul_lord_afrasastrasz(Creature* creature) : npc_dragon_soul_siege_army(creature) { }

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

struct LifebinderStop
{
    uint32 Entry;
    Position StopPosition;
};

LifebinderStop const LifebinderStops[] =
{
    { NPC_DALORMI,    { -1806.6f, -2371.4f, 47.29f }           },
    { NPC_TYRYGOSA,   { -1788.5f, -2389.4f, 45.66f }           },
    { NPC_LETHECUS,   { -1770.2f, -2369.4f, 47.28f }           },
    { NPC_DEMESTRASZ, { -1770.8f, -2383.4f, 45.65f }           },
    { NPC_FERITHOS,   { -1764.4f, -2410.9f, 46.80f }           },
    { NPC_TRIZORMU,   { -1811.4f, -2417.3f, 47.29f, 0.761f }   }
};

// Goes from one victim to the next in the temple and brings them back to life. Tyrygosa has to stand 45 seconds after the defeat of Morchok
struct npc_dragon_soul_vendor_healer : public NullCreatureAI
{
    npc_dragon_soul_vendor_healer(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _stop(0) { }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_BOSS_STATE_CHANGED && value == DATA_MORCHOK && _instance->GetBossState(DATA_MORCHOK) == DONE)
        {
            me->setActive(true);
            _events.ScheduleEvent(EVENT_NEXT_STOP, 24s);
        }
        else if (type == DATA_SIEGE_STAGE && value == SIEGE_STAGE_TEMPLE_ARRIVED)
        {
            for (; _stop < std::size(LifebinderStops); ++_stop)
                if (Creature* victim = GetVictimOfStop())
                    victim->SetStandState(UNIT_STAND_STATE_STAND);
            me->NearTeleportTo(std::rbegin(LifebinderStops)->StopPosition);
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == _stop)
            _events.ScheduleEvent(EVENT_RESURRECT, 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_NEXT_STOP:
                    if (_stop < std::size(LifebinderStops))
                    {
                        me->SetWalk(true);
                        me->GetMotionMaster()->MovePoint(_stop, LifebinderStops[_stop].StopPosition);
                    }
                    else
                    {
                        me->SetFacingTo(std::rbegin(LifebinderStops)->StopPosition.GetOrientation());
                        me->setActive(false);
                    }
                    break;
                case EVENT_RESURRECT:
                    if (Creature* victim = GetVictimOfStop())
                        me->SetFacingToObject(victim);
                    DoCastSelf(SPELL_LIFEBINDER_RESURRECTION);
                    ++_stop;
                    _events.ScheduleEvent(EVENT_NEXT_STOP, 4s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    Creature* GetVictimOfStop() const
    {
        return me->FindNearestCreature(LifebinderStops[_stop].Entry, 100.f);
    }

    InstanceScript* const _instance;
    EventMap _events;
    std::size_t _stop;
};

// 109655 - Lifebinder Resurrection
class spell_dragon_soul_lifebinder_resurrection : public SpellScript
{
    void HandleDummyEffect(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->SetStandState(UNIT_STAND_STATE_STAND);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_dragon_soul_lifebinder_resurrection::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

struct npc_dragon_soul_tyrygosa : public NullCreatureAI
{
    npc_dragon_soul_tyrygosa(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _pause(0) { }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_SIEGE_STAGE && value == SIEGE_STAGE_TEMPLE_ARRIVED)
            Revive();

        if (type != DATA_BOSS_STATE_CHANGED || _instance->GetBossState(value) != DONE)
            return;

        switch (value)
        {
            case DATA_MORCHOK:
                me->setActive(true);
                _lines = { SAY_MORCHOK_DEFEATED_1, SAY_MORCHOK_DEFEATED_2, SAY_MORCHOK_DEFEATED_3, SAY_MORCHOK_DEFEATED_4 };
                // The Lifebinder resurrects her earlier
                _events.ScheduleEvent(EVENT_REVIVE, 1min);
                break;
            case DATA_WARLORD_ZONOZZ:
            case DATA_YORSAHJ_THE_UNSLEEPING:
                Revive();
                // Nobody needs the older advice any longer
                if (_instance->GetBossState(DATA_WARLORD_ZONOZZ) == DONE && _instance->GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) == DONE)
                    _lines = { SAY_SECOND_GENERAL_DEFEATED_1, SAY_SECOND_GENERAL_DEFEATED_2 };
                else
                    _lines = { SAY_FIRST_GENERAL_DEFEATED };
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_REVIVE)
            Revive();

        _pause -= std::min(_pause, diff);
        if (_pause || _lines.empty() || me->GetStandState() != UNIT_STAND_STATE_STAND || !HasListener())
            return;

        Talk(_lines.front());
        _pause = _lines.front() == SAY_MORCHOK_DEFEATED_1 ? 5000 : (_lines.front() == SAY_SECOND_GENERAL_DEFEATED_1 ? 8000 : 11500);
        _lines.erase(_lines.begin());
    }

private:
    void Revive()
    {
        _events.Reset();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->setActive(false);
    }

    // She waits with her advice until somebody comes to the temple
    bool HasListener() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->GetExactDist2d(me) < 45.f && std::fabs(player->GetPositionZ() - me->GetPositionZ()) < 20.f)
                    return true;

        return false;
    }

    InstanceScript* const _instance;
    EventMap _events;
    std::vector<uint8> _lines;
    uint32 _pause;
};
}

namespace AirBattle
{
enum Spells
{
    // Gunships
    SPELL_ARTILLERY_HORDE               = 110254,
    SPELL_ARTILLERY_ALLIANCE            = 110255
};

enum Events
{
    // Twilight dragons
    EVENT_LOOK_FOR_OPPONENT             = 1,
    EVENT_FLY_ROUND,
    EVENT_CALL_ARTILLERY,

    // Gunships
    EVENT_SHOT_FINISHED
};

uint32 const Guardians[] =
{
    55911, // Champion of Life
    55912, // Champion of Magic
    55913, // Champion of Time
    55914, // Champion of the Emerald Dream
    56139, // Life Warden
    56140, // Dream Warden
    56141, // Arcane Warden
    56142  // Time Warden
};

static constexpr float const OpponentSearchRadius   = 350.f;
static constexpr float const CannonSearchRadius     = 400.f;
static constexpr float const ApproachSpeed          = 25.f;
static constexpr float const RoundSpeed             = 15.f;
static constexpr float const RoundWidth             = 8.f;
static constexpr float const MaxClimb               = 6.f;
// The guardians wait between the columns of the terraces, there is no space for the fight
static constexpr float const TempleDistance         = 20.f;
static constexpr float const TerraceHeight          = 5.f;

// The guardians of the temple fight in the air as long as the raid is here, nobody wins
struct npc_dragon_soul_temple_guardian : public NullCreatureAI
{
    npc_dragon_soul_temple_guardian(Creature* creature) : NullCreatureAI(creature) { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (me->GetVictim())
            DoMeleeAttackIfReady();
    }
};

// Every twilight dragon looks for a guardian without an opponent, meets him outside of the temple and circles with him
struct npc_dragon_soul_temple_attacker : public npc_dragon_soul_temple_guardian
{
    npc_dragon_soul_temple_attacker(Creature* creature) : npc_dragon_soul_temple_guardian(creature), _radius(0.f), _angle(0.f) { }

    void JustAppeared() override
    {
        // Many of them come from far away
        me->setActive(true);
        _events.ScheduleEvent(EVENT_LOOK_FOR_OPPONENT, 1s, 4s);
    }

    void MovementInform(uint32 type, uint32 /*pointId*/) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        me->setActive(false);
        if (Unit* opponent = me->GetVictim())
            opponent->Attack(me, true);

        _events.ScheduleEvent(EVENT_FLY_ROUND, 1ms);
        _events.ScheduleEvent(EVENT_CALL_ARTILLERY, 10s, 3min);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LOOK_FOR_OPPONENT:
                    if (!LookForOpponent())
                    {
                        me->setActive(false);
                        _events.Repeat(10s);
                    }
                    break;
                case EVENT_FLY_ROUND:
                    // All fights end when nobody has been near the temple for some minutes
                    if (!me->GetVictim())
                    {
                        _events.Reset();
                        _events.ScheduleEvent(EVENT_LOOK_FOR_OPPONENT, 1s);
                        break;
                    }

                    FlyRound();
                    _events.Repeat(5s, 10s);
                    break;
                case EVENT_CALL_ARTILLERY:
                    CallArtillery();
                    _events.Repeat(2min, 4min);
                    break;
                default:
                    break;
            }
        }

        npc_dragon_soul_temple_guardian::UpdateAI(diff);
    }

private:
    bool LookForOpponent()
    {
        std::list<Creature*> guardians;
        for (uint32 entry : Guardians)
            me->GetCreatureListWithEntryInGrid(guardians, entry, OpponentSearchRadius);
        guardians.remove_if([](Creature const* guardian) { return guardian->GetVehicle() || !guardian->getAttackers().empty(); });
        guardians.sort(Trinity::ObjectDistanceOrderPred(me));

        for (Creature* guardian : guardians)
        {
            _radius = (me->GetCombatReach() + guardian->GetCombatReach()) / 2;
            _center = guardian->GetHomePosition();
            _angle = SummitCenterPosition.GetAngle(&_center);
            _center = GetPlace(_angle, _radius + TempleDistance, TerraceHeight);
            Position const place = GetPlace(_angle, _radius, 0.f);
            if (!me->IsWithinLOS(place.GetPositionX(), place.GetPositionY(), place.GetPositionZ()))
                continue;

            me->Attack(guardian, true);
            me->GetMotionMaster()->MovePoint(0, place, false, ApproachSpeed);
            return true;
        }

        return false;
    }

    Position GetPlace(float angle, float distance, float height) const
    {
        return { _center.GetPositionX() + distance * std::cos(angle), _center.GetPositionY() + distance * std::sin(angle), _center.GetPositionZ() + height };
    }

    void FlyRound()
    {
        Unit* opponent = me->GetVictim();
        float const turn = frand(float(M_PI) / 2, float(M_PI) * 3 / 2) * (roll_chance_i(50) ? 1.f : -1.f);
        float const climb = frand(0.f, MaxClimb);
        FlyArc(me, _angle, turn, climb);
        FlyArc(opponent, _angle + float(M_PI), turn, MaxClimb - climb);
        _angle = Position::NormalizeOrientation(_angle + turn);
    }

    // They move apart and meet again on the other side
    void FlyArc(Unit* dragon, float angle, float turn, float climb) const
    {
        Movement::MoveSplineInit init(dragon);
        init.Path().emplace_back(dragon->GetPositionX(), dragon->GetPositionY(), dragon->GetPositionZ());
        for (uint8 i = 1; i <= 8; ++i)
        {
            float const progress = i / 8.f;
            float const bulge = std::sin(progress * float(M_PI));
            Position const place = GetPlace(angle + turn * progress, _radius + RoundWidth * bulge, climb * bulge);
            init.Path().emplace_back(place.GetPositionX(), place.GetPositionY(), place.GetPositionZ());
        }
        init.SetFly();
        init.SetSmooth();
        init.SetUncompressed();
        init.SetVelocity(RoundSpeed);
        init.SetFacing(Position::NormalizeOrientation(angle + turn + float(M_PI)));
        dragon->GetMotionMaster()->LaunchMoveSpline(std::move(init));
    }

    void CallArtillery()
    {
        std::list<Creature*> cannons;
        me->GetCreatureListWithEntryInGrid(cannons, NPC_GUNSHIP_CANNON, CannonSearchRadius);
        cannons.remove_if([this](Creature const* cannon) { return !cannon->HasInArc(float(M_PI), me); });
        if (!cannons.empty())
            Trinity::Containers::SelectRandomContainerElement(cannons)->AI()->SetGUID(me->GetGUID());
    }

    EventMap _events;
    Position _center;
    float _radius;
    float _angle;
};

struct npc_dragon_soul_gunship_cannon : public NullCreatureAI
{
    npc_dragon_soul_gunship_cannon(Creature* creature) : NullCreatureAI(creature) { }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        // The missile needs some seconds and nobody is near the ship
        me->setActive(true);
        me->CastSpell(me, me->GetPositionX() < SummitCenterPosition.GetPositionX() ? SPELL_ARTILLERY_HORDE : SPELL_ARTILLERY_ALLIANCE, CastSpellExtraArgs(true).SetCustomArg(guid));
        _events.RescheduleEvent(EVENT_SHOT_FINISHED, 12s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_SHOT_FINISHED)
            me->setActive(false);
    }

private:
    EventMap _events;
};
}

// 110254, 110255 - Fire Gunship Cannon
class spell_dragon_soul_fire_gunship_cannon : public SpellScript
{
    void SetTarget(WorldObject*& target)
    {
        if (ObjectGuid const* guid = std::any_cast<ObjectGuid>(&GetSpell()->m_customArg))
            if (Creature* dragon = ObjectAccessor::GetCreature(*GetCaster(), *guid))
                target = dragon;
    }

    void Register() override
    {
        OnObjectTargetSelect.Register(&spell_dragon_soul_fire_gunship_cannon::SetTarget, EFFECT_ALL, TARGET_DEST_NEARBY_ENTRY);
    }
};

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
    using namespace DragonSoul::Siege;
    using namespace DragonSoul::Travel;
    using namespace DragonSoul::AirBattle;
    RegisterDragonSoulCreatureAI(npc_dragon_soul_travel);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_drake);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_siege_army);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_siege_faceless);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_vendor_healer);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_tyrygosa);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_lord_afrasastrasz);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_temple_guardian);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_temple_attacker);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_gunship_cannon);
    RegisterSpellScript(spell_dragon_soul_fire_gunship_cannon);
    RegisterSpellScript(spell_dragon_soul_flood);
    RegisterSpellScript(spell_dragon_soul_lifebinder_resurrection);
}
