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

#include "well_of_eternity.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

#include <algorithm>
#include <array>
#include <limits>

namespace WellOfEternity
{
enum Spells
{
    // Time Transit Device
    SPELL_TELEPORT_TO_GARDEN_ENTRANCE   = 110135,
    SPELL_TELEPORT_TO_AZSHARAS_PALACE   = 107690,
    SPELL_TELEPORT_TO_WELL_OF_ETERNITY  = 107691,

    // Chromie
    SPELL_TELEPORT_TO_HOUR_OF_TWILIGHT  = 110136,

    // Illidan Stormrage (Courtyard)
    SPELL_ILLIDAN_SHADOWWALK            = 103020,
    SPELL_SHADOW_AMBUSH                 = 103018,
    SPELL_ABSORB_FEL_ENERGY             = 105543,
    SPELL_REGENERATION                  = 105547,

    // Illidan Stormrage (The Well of Eternity)
    SPELL_WATERS_OF_ETERNITY            = 103952,
    SPELL_GIFT_OF_SARGERAS              = 104998,
    SPELL_GIFT_OF_SARGERAS_ALLIES       = 105009,
    SPELL_SHADOW_LANCE                  = 104394,
    SPELL_IMMOLATION_AURA               = 104379,
    SPELL_DEMON_RUSH                    = 104205,
    SPELL_DEMONIC_SIGHT                 = 104746,
    SPELL_SHADOW_BARRIER                = 104400,

    // The Dragon Soul
    SPELL_GOOD_DRAGON_SOUL_BEAM         = 107618,
    SPELL_BAD_DRAGON_SOUL_BEAM          = 107668,

    // Abyssal Doombringer
    SPELL_ABYSSAL_FLAMES                = 103992,

    // Highguard Elite
    SPELL_DISPLACEMENT                  = 103763,

    // Tyrande Whisperwind
    SPELL_LUNAR_SHOT                    = 104214,
    SPELL_LUNAR_SHOT_DEVASTATOR         = 104313,
    SPELL_BLESSING_OF_ELUNE             = 103917,
    SPELL_HAND_OF_ELUNE                 = 105072,
    SPELL_WRATH_OF_ELUNE                = 105075,

    // Dreadlord Debilitator
    SPELL_DEBILITATING_FLAY             = 104678
};

enum SpellVisuals
{
    SPELL_VISUAL_DRAGON_SOUL_EXPLOSION  = 22475
};

enum GossipMenus
{
    GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION  = 13406,
    GOSSIP_OPTION_GARDEN_ENTRANCE           = 0,
    GOSSIP_OPTION_AZSHARAS_PALACE           = 5,
    GOSSIP_OPTION_THE_WELL_OF_ETERNITY      = 7
};

enum Texts
{
    // Illidan Stormrage (Courtyard)
    SAY_COURTYARD_GREETING          = 0,
    SAY_COURTYARD_START             = 1,
    SAY_COURTYARD_SHADOWCLOAK       = 2,
    SAY_COURTYARD_DEMON             = 3,
    SAY_COURTYARD_FOLLOW            = 4,
    SAY_COURTYARD_ATTACK            = 5,
    SAY_COURTYARD_CRYSTAL           = 6,
    SAY_COURTYARD_ENERGY_FOCUS      = 7,
    SAY_COURTYARD_PORTAL_CLOSED     = 8,
    SAY_COURTYARD_LAST_PORTAL       = 9,
    SAY_COURTYARD_ALL_PORTALS       = 10,
    SAY_COURTYARD_WAITING           = 11,
    SAY_COURTYARD_PEROTHARN         = 12,
    SAY_COURTYARD_STRENGTH          = 13,
    SAY_COURTYARD_HUNT_OVER         = 14,
    SAY_COURTYARD_FAREWELL          = 15,
    SAY_COURTYARD_PLAYERS_LOST      = 16,
    SAY_COURTYARD_COME              = 17,
    SAY_COURTYARD_BARRIER           = 18,
    SAY_COURTYARD_BARRIER_FADES     = 19,
    SAY_COURTYARD_FIRST_PORTAL      = 20,
    SAY_COURTYARD_SECOND_PORTAL     = 21,
    SAY_COURTYARD_PATH_CLEAR        = 22,
    SAY_COURTYARD_HUNT_STARTED      = 23,
    SAY_COURTYARD_INTERRUPT         = 24,

    // Bronze Drake
    SAY_DRAKE_ARRIVAL_1             = 0,
    SAY_DRAKE_ARRIVAL_2             = 1,
    SAY_DRAKE_FLIGHT_1              = 2,
    SAY_DRAKE_FLIGHT_2              = 3,
    SAY_DRAKE_FLIGHT_3              = 4,
    SAY_DRAKE_FLIGHT_4              = 5,

    // The Dragon Soul
    EMOTE_DRAGON_SOUL_CLEANSING     = 0,

    // Alexstrasza, Ysera, Neltharion and An Unknown Evil
    SAY_ALEXSTRASZA_CLEANSE         = 0,
    SAY_ALEXSTRASZA_DOOMED          = 1,
    SAY_ALEXSTRASZA_TEARING         = 2,
    SAY_YSERA_TOO_POWERFUL          = 0,
    SAY_YSERA_LOST                  = 1,
    SAY_NELTHARION_CREATION         = 0,
    SAY_NELTHARION_MINE             = 1,
    SAY_NELTHARION_DENIED           = 2,
    SAY_UNKNOWN_EVIL_NO             = 0,
    SAY_UNKNOWN_EVIL_AWAY           = 1,

    // Guardian Demon
    SAY_GUARDIAN_CRYSTAL_DESTROYED  = 0,
    SAY_GUARDIAN_PORTAL_CLOSING     = 1,

    // Illidan Stormrage (The Well of Eternity)
    SAY_ILLIDAN_INTRO_1             = 0,
    SAY_ILLIDAN_INTRO_2             = 1,
    SAY_ILLIDAN_INTRO_3             = 2,
    SAY_ILLIDAN_ATTACK              = 3,
    SAY_ILLIDAN_WATERS_1            = 4,
    SAY_ILLIDAN_WATERS_2            = 5,
    SAY_ILLIDAN_WATERS_3            = 6,
    SAY_ILLIDAN_START               = 7,
    SAY_ILLIDAN_CONNECTED_TO_WELL   = 8,
    SAY_ILLIDAN_BLADE_EMBEDDED      = 9,
    SAY_ILLIDAN_GIFT_1              = 10,
    SAY_ILLIDAN_GIFT_2              = 11,
    SAY_ILLIDAN_OUTRO_1             = 12,
    SAY_ILLIDAN_OUTRO_2             = 13,
    SAY_ILLIDAN_OUTRO_3             = 14,
    SAY_ILLIDAN_GIANT               = 15,
    SAY_ILLIDAN_GIFT_3              = 16,
    EMOTE_ILLIDAN_WATERS            = 17,
    SAY_ILLIDAN_DISPLACEMENT        = 18,
    SAY_ILLIDAN_ARTIFACT            = 19,

    // Chromie
    SAY_CHROMIE_ARRIVAL             = 0,
    SAY_CHROMIE_CACHE               = 1,
    EMOTE_CHROMIE_LINK_BROKEN       = 2,

    // Nozdormu
    SAY_NOZDORMU_DRAGON_SOUL_SAFE   = 4,

    // Mannoroth
    SAY_MANNOROTH_HIGHGUARD         = 0,

    // Captain Varo'then
    SAY_VAROTHEN_HIGHGUARD          = 0,

    // Tyrande Whisperwind
    SAY_TYRANDE_INTRO_1             = 0,
    SAY_TYRANDE_INTRO_2             = 1,
    SAY_TYRANDE_WATERS              = 2,
    SAY_TYRANDE_START               = 3,
    SAY_TYRANDE_DEBILITATED         = 4,
    SAY_TYRANDE_RECOVERED           = 5,
    SAY_TYRANDE_OUT_OF_ARROWS       = 6,
    SAY_TYRANDE_GIFT_1              = 7,
    SAY_TYRANDE_PORTAL_COLLAPSE     = 8,
    SAY_TYRANDE_TOO_MANY            = 9,
    SAY_TYRANDE_OUTRO_1             = 10,
    SAY_TYRANDE_OUTRO_2             = 11,
    SAY_TYRANDE_OUTRO_3             = 12,
    SAY_TYRANDE_GIFT_2              = 13,
    EMOTE_TYRANDE_BLESSING          = 14,
    EMOTE_TYRANDE_OVERWHELMED       = 15,
    EMOTE_TYRANDE_RECOVERED         = 16,
    EMOTE_TYRANDE_HAND              = 17,
    EMOTE_TYRANDE_COLLAPSES         = 18,
    SAY_TYRANDE_DISPLACEMENT        = 19,

    // Malfurion Stormrage
    SAY_MALFURION_INTRO_1           = 0,
    SAY_MALFURION_INTRO_2           = 1,
    SAY_MALFURION_OUTRO_1           = 2,
    SAY_MALFURION_OUTRO_2           = 3,
    SAY_MALFURION_OUTRO_3           = 4,
    SAY_MALFURION_OUTRO_4           = 5
};

enum Events
{
    // Illidan Stormrage (Courtyard)
    EVENT_CHECK = 1,
    EVENT_SHADOWCLOAK,
    EVENT_WAITING_TEXT,
    EVENT_ENERGY_FOCUS_TEXT,
    EVENT_COME,
    EVENT_STAIRS_TEXT,
    EVENT_BARRIER,
    EVENT_BARRIER_HOLDS,
    EVENT_BARRIER_FADES,
    EVENT_BARRIER_ENDS,
    EVENT_LEAVE_PORTAL,
    EVENT_PORTAL_TEXT,
    EVENT_PORTAL_CLOSING,
    EVENT_PATH_CLEAR,
    EVENT_TOO_EASY,
    EVENT_PEROTHARN_TEXT,
    EVENT_HUNT_STARTED,
    EVENT_STRENGTH_RETURNS,
    EVENT_HUNT_OVER,
    EVENT_FAREWELL,
    EVENT_LEAVE,

    // Bronze Drake
    EVENT_DRAKE_ARRIVAL_1,
    EVENT_DRAKE_ARRIVAL_2,
    EVENT_DRAKE_TAKE_OFF,
    EVENT_DRAKE_LAND,

    // The Dragon Soul
    EVENT_SOUL_DARKNESS,
    EVENT_SOUL_ASPECTS,
    EVENT_SOUL_CLEANSE,
    EVENT_SOUL_GOOD_BEAM,
    EVENT_SOUL_REACTION,
    EVENT_SOUL_TOO_POWERFUL,
    EVENT_SOUL_NELTHARION,
    EVENT_SOUL_CREATION,
    EVENT_SOUL_DOOMED,
    EVENT_SOUL_MINE,
    EVENT_SOUL_LOST,
    EVENT_SOUL_TEARING,
    EVENT_SOUL_NO,
    EVENT_SOUL_DENIED,
    EVENT_SOUL_AWAY,
    EVENT_SOUL_PROTECTED,
    EVENT_SOUL_LEAVE,
    EVENT_SOUL_DONE,

    // The Well of Eternity
    EVENT_INTRO_1,
    EVENT_INTRO_2,
    EVENT_INTRO_3,
    EVENT_INTRO_4,
    EVENT_INTRO_5,
    EVENT_INTRO_6,
    EVENT_INTRO_7,
    EVENT_WATERS_1,
    EVENT_WATERS_2,
    EVENT_WATERS_3,
    EVENT_WATERS_4,
    EVENT_WATERS_5,
    EVENT_WATERS_6,
    EVENT_WATERS_END,
    EVENT_HIGHGUARD_1,
    EVENT_HIGHGUARD_2,
    EVENT_HIGHGUARD_3,
    EVENT_HIGHGUARD_4,
    EVENT_HIGHGUARD_5,
    EVENT_START_ENCOUNTER,
    EVENT_SHADOW_LANCE,
    EVENT_IMMOLATION_AURA,
    EVENT_DEMON_RUSH,
    EVENT_BLADE_EMBEDDED,
    EVENT_CONNECTED_TO_WELL,
    EVENT_GIFT_1,
    EVENT_GIFT_2,
    EVENT_GIFT_3,
    EVENT_GIFT_4,
    EVENT_GIFT_5,
    EVENT_PORTAL_COLLAPSE_1,
    EVENT_PORTAL_COLLAPSE_2,
    EVENT_PORTAL_COLLAPSE_3,
    EVENT_PORTAL_COLLAPSE_4,
    EVENT_PORTAL_COLLAPSE_5,
    EVENT_DRAGON_SOUL_SAFE,
    EVENT_OUTRO_1,
    EVENT_OUTRO_2,
    EVENT_OUTRO_3,
    EVENT_OUTRO_4,
    EVENT_OUTRO_5,
    EVENT_OUTRO_6,
    EVENT_OUTRO_7,
    EVENT_OUTRO_8,
    EVENT_OUTRO_9,
    EVENT_OUTRO_10,

    // Tyrande Whisperwind
    EVENT_LUNAR_SHOT,
    EVENT_START_TEXT,
    EVENT_OVERWHELMED,
    EVENT_RECOVERED,
    EVENT_HAND_OF_ELUNE,
    EVENT_EXHAUSTED,

    // Abyssal Doombringer
    EVENT_ABYSSAL_FLAMES
};

enum MovePoints
{
    POINT_ESCORT = 1,
    POINT_LAND = 100,
    POINT_PORTAL = 101,
    POINT_TERRACE = 102,
    POINT_DRAGON_SOUL = 103,
    POINT_WELL = 104
};

// Hostile towards demons and friendly towards players
constexpr uint32 FACTION_ILLIDAN_FIGHTING = FACTION_ESCORTEE_N_NEUTRAL_ACTIVE;

bool IsAnyPlayerWithin(WorldObject const* source, float distance)
{
    for (MapReference const& ref : source->GetMap()->GetPlayers())
        if (Player* player = ref.GetSource())
            if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(source, distance))
                return true;

    return false;
}

bool IsEventScheduled(EventMap const& events, uint32 eventId)
{
    return events.GetTimeUntilEvent(eventId) != std::numeric_limits<uint32>::max();
}

// The allies of the players cannot be defeated
void LimitDamageToAlly(Unit const* ally, uint32& damage)
{
    if (damage >= ally->GetHealth())
        damage = ally->GetHealth() > 1 ? ally->GetHealth() - 1 : 0;
}

struct go_well_of_eternity_time_transit_device : public GameObjectAI
{
    go_well_of_eternity_time_transit_device(GameObject* gameObject) : GameObjectAI(gameObject), _instance(gameObject->GetInstanceScript()) { }

    bool GossipHello(Player* player) override
    {
        if (!_instance)
            return false;

        if (me->GetEntry() != GO_TIME_TRANSIT_DEVICE_ENTRANCE)
            AddDestination(player, GOSSIP_OPTION_GARDEN_ENTRANCE, SPELL_TELEPORT_TO_GARDEN_ENTRANCE);

        if (me->GetEntry() != GO_TIME_TRANSIT_DEVICE_GARDEN && _instance->GetBossState(BOSS_PEROTHARN) == DONE)
            AddDestination(player, GOSSIP_OPTION_AZSHARAS_PALACE, SPELL_TELEPORT_TO_AZSHARAS_PALACE);

        if (me->GetEntry() != GO_TIME_TRANSIT_DEVICE_WELL && _instance->GetBossState(BOSS_QUEEN_AZSHARA) == DONE)
            AddDestination(player, GOSSIP_OPTION_THE_WELL_OF_ETERNITY, SPELL_TELEPORT_TO_WELL_OF_ETERNITY);

        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*gossipMenuId*/, uint32 gossipListId) override
    {
        uint32 teleportSpellId = player->PlayerTalkClass->GetGossipOptionAction(gossipListId) - GOSSIP_ACTION_INFO_DEF;
        CloseGossipMenuFor(player);
        player->CastSpell(player, teleportSpellId);
        return true;
    }

private:
    static void AddDestination(Player* player, uint32 gossipOption, uint32 teleportSpellId)
    {
        AddGossipItemFor(player, GOSSIP_MENU_ID_SELECT_YOUR_DESTINATION, gossipOption, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + teleportSpellId);
    }

    InstanceScript* _instance;
};

struct go_well_of_eternity_portal_energy_focus : public GameObjectAI
{
    go_well_of_eternity_portal_energy_focus(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipHello(Player* /*player*/) override
    {
        InstanceScript* instance = me->GetInstanceScript();
        if (!instance || me->HasFlag(GAMEOBJECT_FLAGS, GO_FLAG_LOCKED))
            return true;

        switch (me->GetEntry())
        {
            case GO_PORTAL_ENERGY_FOCUS_1:
                instance->SetData(DATA_PORTALS_CLOSED, 0);
                break;
            case GO_PORTAL_ENERGY_FOCUS_2:
                instance->SetData(DATA_PORTALS_CLOSED, 1);
                break;
            case GO_PORTAL_ENERGY_FOCUS_3:
                instance->SetData(DATA_PORTALS_CLOSED, 2);
                break;
            default:
                break;
        }

        return false;
    }
};

enum class EscortGoal : uint8
{
    None,
    Barrier,    // the marching demons have to be stopped
    Portal      // the given portal has to be closed
};

struct EscortStep
{
    Position Destination;
    EscortGoal Goal;
    uint32 PortalIndex;
    bool IsDescent = false;     // straight down the steep side of a platform, there is no path to follow
};

std::array<EscortStep, 21> const CourtyardEscortSteps =
{{
    { { 3192.0f, -4896.0f, 194.4f }, EscortGoal::None,    0 },
    { { 3214.0f, -4900.0f, 194.4f }, EscortGoal::None,    0 },
    { { 3248.0f, -4900.0f, 181.1f }, EscortGoal::None,    0 },
    { { 3275.0f, -4912.0f, 181.1f }, EscortGoal::Barrier, 0 },
    { { 3284.0f, -4965.0f, 181.1f }, EscortGoal::Portal,  0 },
    { { 3340.0f, -4992.0f, 181.1f }, EscortGoal::None,    0 },  // below the stairs of the palace
    { { 3405.0f, -4972.0f, 181.1f }, EscortGoal::None,    0 },
    { { 3422.0f, -4887.0f, 181.1f }, EscortGoal::Portal,  1 },
    { { 3391.0f, -4835.0f, 181.1f }, EscortGoal::None,    0 },
    { { 3392.0f, -4821.0f, 181.0f }, EscortGoal::None,    0 },
    { { 3405.0f, -4795.0f, 194.2f }, EscortGoal::None,    0 },
    { { 3414.0f, -4780.0f, 194.1f }, EscortGoal::None,    0 },
    { { 3428.0f, -4786.0f, 189.7f }, EscortGoal::None,    0 },
    { { 3436.0f, -4799.0f, 189.7f }, EscortGoal::None,    0 },
    { { 3446.0f, -4820.0f, 189.7f }, EscortGoal::None,    0 },
    { { 3451.0f, -4832.0f, 194.2f }, EscortGoal::None,    0 },
    { { 3461.0f, -4857.0f, 194.1f }, EscortGoal::Portal,  2 },
    { { 3440.0f, -4862.0f, 181.1f }, EscortGoal::None,    0, true },
    { { 3400.0f, -4845.0f, 181.1f }, EscortGoal::None,    0 },
    { { 3360.0f, -4828.0f, 181.1f }, EscortGoal::None,    0 },
    { { 3345.0f, -4866.0f, 181.1f }, EscortGoal::None,    0 }
}};

constexpr float BarrierDistance = 45.0f;

// Leads the players through the courtyard and helps them to defeat Peroth'arn
struct npc_well_of_eternity_illidan_courtyard : public ScriptedAI
{
    npc_well_of_eternity_illidan_courtyard(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()),
        _step(0), _escortActive(false), _arrived(false), _greeted(false), _crystalTextDone(false), _escortDone(false),
        _barrierStarted(false), _barrierDone(false), _leavingPortal(false) { }

    void InitializeAI() override
    {
        if (_instance->GetBossState(BOSS_PEROTHARN) == DONE)
        {
            me->DespawnOrUnsummon(1ms, 7 * 24h);
            return;
        }

        me->SetReactState(REACT_PASSIVE);
        DoCastSelf(SPELL_ILLIDAN_SHADOWWALK, true);
        _events.ScheduleEvent(EVENT_CHECK, 1s);
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (_escortActive || _escortDone)
            return true;

        _escortActive = true;
        me->setActive(true);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        _instance->SetData(DATA_ILLIDAN_ESCORT_STARTED, 1);
        Talk(SAY_COURTYARD_START);
        _events.ScheduleEvent(EVENT_SHADOWCLOAK, 4s);
        return true;
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_PORTAL_CLOSED:
                _events.CancelEvent(EVENT_ENERGY_FOCUS_TEXT);
                _leavingPortal = true;
                GuardianDemonTalk(SAY_GUARDIAN_CRYSTAL_DESTROYED);
                _events.ScheduleEvent(EVENT_LEAVE_PORTAL, 2500ms);
                if (_instance->GetData(DATA_PORTALS_CLOSED) >= PortalCount)
                {
                    _events.ScheduleEvent(EVENT_PORTAL_TEXT, 7s);
                    _events.ScheduleEvent(EVENT_PORTAL_CLOSING, 11s);
                    _events.ScheduleEvent(EVENT_PATH_CLEAR, 21500ms);
                    _events.ScheduleEvent(EVENT_TOO_EASY, 30s);
                }
                else
                {
                    _events.ScheduleEvent(EVENT_PORTAL_TEXT, 6500ms);
                    _events.ScheduleEvent(EVENT_PORTAL_CLOSING, 8s);
                }
                break;
            case ACTION_ENCOUNTER_STARTED:
                _events.ScheduleEvent(EVENT_PEROTHARN_TEXT, 5s);
                break;
            case ACTION_INTERRUPT_DRAIN_ESSENCE:
                Talk(SAY_COURTYARD_INTERRUPT);
                // Stuns Peroth'arn until he vanishes
                if (Creature* perotharn = _instance->GetCreature(BOSS_PEROTHARN))
                    DoCast(perotharn, SPELL_ABSORB_FEL_ENERGY, true);
                break;
            case ACTION_HUNT_STARTED:
                _events.ScheduleEvent(EVENT_HUNT_STARTED, 1500ms);
                break;
            case ACTION_HUNT_ENDED:
                _events.CancelEvent(EVENT_HUNT_STARTED);
                _events.ScheduleEvent(EVENT_STRENGTH_RETURNS, 1500ms);
                break;
            case ACTION_ENCOUNTER_RESET:
                // Peroth'arn is gone, hide in the shadows again until the next attempt
                _events.CancelEvent(EVENT_PEROTHARN_TEXT);
                _events.CancelEvent(EVENT_HUNT_STARTED);
                _events.CancelEvent(EVENT_STRENGTH_RETURNS);
                StopFighting();
                break;
            case ACTION_ENCOUNTER_DONE:
                _escortActive = false;
                _escortDone = true;
                _events.Reset();
                StopFighting();
                me->GetMotionMaster()->Clear();
                _events.ScheduleEvent(EVENT_HUNT_OVER, 5500ms);
                break;
            default:
                break;
        }
    }

    void AttackStart(Unit* target) override
    {
        if (!target || _escortDone)
            return;

        me->RemoveAurasDueToSpell(SPELL_ILLIDAN_SHADOWWALK);
        me->SetFaction(FACTION_ILLIDAN_FIGHTING);
        me->SetReactState(REACT_AGGRESSIVE);
        ScriptedAI::AttackStart(target);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        StopFighting();
        if (_escortActive && !_arrived)
            MoveToNextStep();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        LimitDamageToAlly(me, damage);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != uint32(POINT_ESCORT + _step) || _arrived)
            return;

        _arrived = true;
        _crystalTextDone = false;
        if (!IsGoalAchieved())
        {
            switch (CourtyardEscortSteps[_step].Goal)
            {
                case EscortGoal::Barrier:
                    if (!_barrierStarted)
                    {
                        _barrierStarted = true;
                        Talk(SAY_COURTYARD_BARRIER);
                        _events.ScheduleEvent(EVENT_BARRIER, 4s);
                        _events.ScheduleEvent(EVENT_BARRIER_FADES, 11500ms);
                    }
                    return;
                case EscortGoal::Portal:
                    if (_instance->GetData(DATA_PORTALS_CLOSED) + 1 == PortalCount)
                        Talk(SAY_COURTYARD_LAST_PORTAL);
                    break;
                default:
                    break;
            }

            _events.RescheduleEvent(EVENT_WAITING_TEXT, 15s, 20s);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK:
                    CheckEscort();
                    _events.Repeat(1s);
                    break;
                case EVENT_SHADOWCLOAK:
                    Talk(SAY_COURTYARD_SHADOWCLOAK);
                    _events.ScheduleEvent(EVENT_COME, 3s);
                    break;
                case EVENT_COME:
                    Talk(SAY_COURTYARD_COME);
                    _events.ScheduleEvent(EVENT_STAIRS_TEXT, 5s);
                    MoveToNextStep();
                    break;
                case EVENT_STAIRS_TEXT:
                    Talk(SAY_COURTYARD_DEMON);
                    break;
                case EVENT_BARRIER:
                    DoCastSelf(SPELL_SHADOW_BARRIER);
                    HoldDemons(true);
                    _events.ScheduleEvent(EVENT_BARRIER_HOLDS, 500ms);
                    break;
                case EVENT_BARRIER_HOLDS:
                    HoldDemons(true);
                    _events.Repeat(500ms);
                    break;
                case EVENT_BARRIER_FADES:
                    Talk(SAY_COURTYARD_BARRIER_FADES);
                    _barrierDone = true;
                    _events.ScheduleEvent(EVENT_BARRIER_ENDS, 1500ms);
                    break;
                case EVENT_BARRIER_ENDS:
                    _events.CancelEvent(EVENT_BARRIER_HOLDS);
                    HoldDemons(false);
                    break;
                case EVENT_LEAVE_PORTAL:
                    Talk(SAY_COURTYARD_FOLLOW);
                    _leavingPortal = false;
                    break;
                case EVENT_PORTAL_TEXT:
                    switch (_instance->GetData(DATA_PORTALS_CLOSED))
                    {
                        case 1:
                            Talk(SAY_COURTYARD_FIRST_PORTAL);
                            break;
                        case 2:
                            Talk(SAY_COURTYARD_SECOND_PORTAL);
                            break;
                        default:
                            Talk(SAY_COURTYARD_ALL_PORTALS);
                            break;
                    }
                    break;
                case EVENT_PORTAL_CLOSING:
                    GuardianDemonTalk(SAY_GUARDIAN_PORTAL_CLOSING);
                    break;
                case EVENT_PATH_CLEAR:
                    Talk(SAY_COURTYARD_PATH_CLEAR);
                    break;
                case EVENT_TOO_EASY:
                    Talk(SAY_COURTYARD_PORTAL_CLOSED);
                    break;
                case EVENT_PEROTHARN_TEXT:
                    Talk(SAY_COURTYARD_PEROTHARN);
                    break;
                case EVENT_HUNT_STARTED:
                    // The absorbed magic has exhausted him, he meditates until Peroth'arn comes back
                    Talk(SAY_COURTYARD_HUNT_STARTED);
                    DoCastSelf(SPELL_REGENERATION, true);
                    break;
                case EVENT_STRENGTH_RETURNS:
                    me->RemoveAurasDueToSpell(SPELL_REGENERATION);
                    Talk(SAY_COURTYARD_STRENGTH);
                    break;
                case EVENT_WAITING_TEXT:
                    if (_arrived && !me->IsInCombat() && !IsGoalAchieved())
                    {
                        Talk(SAY_COURTYARD_WAITING);
                        _events.Repeat(20s, 30s);
                    }
                    break;
                case EVENT_ENERGY_FOCUS_TEXT:
                    if (!IsGoalAchieved())
                    {
                        Talk(SAY_COURTYARD_ENERGY_FOCUS);
                        _events.Repeat(25s);
                    }
                    break;
                case EVENT_HUNT_OVER:
                    Talk(SAY_COURTYARD_HUNT_OVER);
                    _events.ScheduleEvent(EVENT_FAREWELL, 13s);
                    break;
                case EVENT_FAREWELL:
                    Talk(SAY_COURTYARD_FAREWELL);
                    _events.ScheduleEvent(EVENT_LEAVE, 6s);
                    break;
                case EVENT_LEAVE:
                    me->DespawnOrUnsummon(0ms, 7 * 24h);
                    return;
                default:
                    break;
            }
        }

        if (!me->IsEngaged() || !UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void StopFighting()
    {
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        EngagementOver();
        me->RestoreFaction();
        me->SetFullHealth();
        me->RemoveAurasDueToSpell(SPELL_REGENERATION);
        DoCastSelf(SPELL_ILLIDAN_SHADOWWALK, true);
    }

    void MoveToNextStep()
    {
        _arrived = false;
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_ESCORT + _step, CourtyardEscortSteps[_step].Destination, !CourtyardEscortSteps[_step].IsDescent);
    }

    bool HasAliveCreatureNear(uint32 entry, Position const& position, float distance) const
    {
        std::vector<Creature*> creatures;
        me->GetCreatureListWithEntryInGrid(creatures, entry, 100.0f);
        return std::any_of(creatures.begin(), creatures.end(), [&](Creature const* creature)
        {
            return creature->IsAlive() && creature->GetHomePosition().GetExactDist2d(position) < distance;
        });
    }

    bool IsGoalAchieved() const
    {
        EscortStep const& step = CourtyardEscortSteps[_step];
        switch (step.Goal)
        {
            case EscortGoal::Barrier:
                // Nothing marches to the first portal any more after it has been closed
                return _barrierDone || _instance->GetData(DATA_PORTAL_1_CLOSED) != 0;
            case EscortGoal::Portal:
                return _instance->GetData(DATA_PORTAL_1_CLOSED + step.PortalIndex) != 0;
            default:
                return true;
        }
    }

    void HoldDemons(bool hold)
    {
        std::vector<Creature*> demons;
        me->GetCreatureListWithEntryInGrid(demons, NPC_MARCHING_LEGION_DEMON, hold ? BarrierDistance : 150.0f);
        for (Creature* demon : demons)
            if (demon->IsSummon() && demon->IsAIEnabled())
                demon->AI()->DoAction(hold ? ACTION_HOLD_DEMON : ACTION_RELEASE_DEMON);
    }

    void GuardianDemonTalk(uint8 textId)
    {
        if (Creature* guardian = me->FindNearestCreature(NPC_GUARDIAN_DEMON, 200.0f))
            if (guardian->IsAIEnabled())
                guardian->AI()->Talk(textId);
    }

    // Illidan leaves the first strike to the players
    Unit* SelectEnemyOfPlayers() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsAlive() || !player->IsInCombat() || !player->IsWithinDistInMap(me, 45.0f))
                continue;

            for (Unit* attacker : player->getAttackers())
                if (attacker->IsCreature() && attacker->IsAlive() && attacker->IsWithinDistInMap(me, 45.0f))
                    return attacker;
        }

        return nullptr;
    }

    void CheckEscort()
    {
        if (!_escortActive)
        {
            if (!_greeted && !_escortDone && IsAnyPlayerWithin(me, 25.0f))
            {
                _greeted = true;
                Talk(SAY_COURTYARD_GREETING);
            }
            return;
        }

        // Peroth'arn takes care of the stealth of the players during his encounter
        if (_instance->GetBossState(BOSS_PEROTHARN) != IN_PROGRESS)
            for (MapReference const& ref : me->GetMap()->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsAlive() && !player->HasAura(SPELL_SHADOWCLOAK) && player->IsWithinDistInMap(me, 60.0f))
                        player->CastSpell(player, SPELL_SHADOWCLOAK, true);

        if (me->IsInCombat())
        {
            if (me->GetVictim() || _instance->GetBossState(BOSS_PEROTHARN) == IN_PROGRESS)
                return;

            // An enemy whom he does not fight against must not hold him up
            StopFighting();
        }

        if (Unit* enemy = SelectEnemyOfPlayers())
        {
            Talk(SAY_COURTYARD_ATTACK);
            AttackStart(enemy);
            return;
        }

        if (!_arrived)
        {
            // Continue after a fight or if the movement has been interrupted
            if (!me->isMoving() && !IsEventScheduled(_events, EVENT_SHADOWCLOAK) && !IsEventScheduled(_events, EVENT_COME))
                MoveToNextStep();
            return;
        }

        if (!IsGoalAchieved())
        {
            EscortStep const& step = CourtyardEscortSteps[_step];
            if (step.Goal == EscortGoal::Portal && !_crystalTextDone
                && !HasAliveCreatureNear(NPC_CORRUPTED_ARCANIST, step.Destination, 40.0f)
                && !HasAliveCreatureNear(NPC_DREADLORD_DEFENDER, step.Destination, 40.0f))
            {
                _crystalTextDone = true;
                _events.CancelEvent(EVENT_WAITING_TEXT);
                Talk(SAY_COURTYARD_CRYSTAL);
                _events.ScheduleEvent(EVENT_ENERGY_FOCUS_TEXT, 7s);
            }
            return;
        }

        if (_leavingPortal || _step + 1u >= CourtyardEscortSteps.size())
            return;

        // Never leave the players behind
        if (!IsAnyPlayerWithin(me, 50.0f))
            return;

        ++_step;
        MoveToNextStep();
    }

    InstanceScript* _instance;
    EventMap _events;
    uint8 _step;
    bool _escortActive;
    bool _arrived;
    bool _greeted;
    bool _crystalTextDone;
    bool _escortDone;
    bool _barrierStarted;
    bool _barrierDone;
    bool _leavingPortal;
};

// The way of the marching demons from the palace to the middle of the courtyard and from there to the portals
std::array<Position, 6> const MarchPathCourtyard =
{{
    { 3447.0f, -5066.0f, 213.65f },
    { 3412.0f, -5010.0f, 197.0f },
    { 3392.0f, -4979.0f, 197.0f },
    { 3372.0f, -4948.0f, 181.1f },
    { 3354.0f, -4921.0f, 181.1f },
    { 3337.0f, -4896.0f, 181.1f }
}};

std::array<std::array<Position, 3>, PortalCount> const MarchPathPortals =
{{
    {{ { 3306.0f, -4911.0f, 181.1f }, { 3275.0f, -4930.0f, 181.1f }, { 3257.2f, -4941.8f, 181.1f } }},
    {{ { 3367.0f, -4871.0f, 181.1f }, { 3396.0f, -4852.0f, 181.1f }, { 3414.2f, -4843.0f, 181.2f } }},
    {{ { 3315.0f, -4858.0f, 181.1f }, { 3298.0f, -4833.0f, 181.1f }, { 3287.8f, -4817.8f, 181.2f } }}
}};

constexpr float MarchPointDistance  = 6.0f;
constexpr float MarchLaneWidth      = 2.5f;

// Leaves the palace and vanishes in one of the portals, the static ones only guard the palace
struct npc_well_of_eternity_marching_demon : public ScriptedAI
{
    npc_well_of_eternity_marching_demon(Creature* creature) : ScriptedAI(creature), _held(false) { }

    void InitializeAI() override
    {
        if (me->IsSummon())
        {
            me->SetReactState(REACT_PASSIVE);
            me->SetImmuneToAll(true);
            me->setActive(true);
        }
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_HOLD_DEMON:
                if (_held || _path.empty() || GetNextPoint() >= _barrierPoint)
                    break;
                _held = true;
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveIdle();
                me->StopMoving();
                break;
            case ACTION_RELEASE_DEMON:
                if (!_held)
                    break;
                _held = false;
                March();
                break;
            case ACTION_MARCH_TO_PORTAL_1:
            case ACTION_MARCH_TO_PORTAL_2:
            case ACTION_MARCH_TO_PORTAL_3:
                BuildPath(action - ACTION_MARCH_TO_PORTAL_1);
                March();
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_PORTAL)
            me->DespawnOrUnsummon(1ms);
    }

private:
    void BuildPath(uint32 portalIndex)
    {
        float laneX = frand(-MarchLaneWidth, MarchLaneWidth);
        float laneY = frand(-MarchLaneWidth, MarchLaneWidth);
        Position previous = me->GetPosition();
        auto addWay = [&](Position const& next, bool inLane)
        {
            Position destination(next.GetPositionX() + (inLane ? laneX : 0.0f), next.GetPositionY() + (inLane ? laneY : 0.0f), next.GetPositionZ());
            uint32 count = std::max<uint32>(1, uint32(previous.GetExactDist(destination) / MarchPointDistance));
            for (uint32 i = 1; i <= count; ++i)
            {
                float part = float(i) / float(count);
                float x = previous.GetPositionX() + (destination.GetPositionX() - previous.GetPositionX()) * part;
                float y = previous.GetPositionY() + (destination.GetPositionY() - previous.GetPositionY()) * part;
                float z = previous.GetPositionZ() + (destination.GetPositionZ() - previous.GetPositionZ()) * part;
                me->UpdateAllowedPositionZ(x, y, z);
                _path.emplace_back(x, y, z);
            }
            previous = destination;
        };

        _path.clear();
        for (Position const& position : MarchPathCourtyard)
            addWay(position, true);
        for (std::size_t i = 0; i < MarchPathPortals[portalIndex].size(); ++i)
        {
            addWay(MarchPathPortals[portalIndex][i], i + 1 < MarchPathPortals[portalIndex].size());
            // Only the way to the first portal crosses the barrier
            if (!i)
                _barrierPoint = portalIndex ? 0 : _path.size() - 1;
        }
    }

    std::size_t GetNextPoint() const
    {
        std::size_t nearestPoint = 0;
        for (std::size_t i = 1; i < _path.size(); ++i)
            if (me->GetExactDist2d(_path[i]) < me->GetExactDist2d(_path[nearestPoint]))
                nearestPoint = i;

        return std::min(nearestPoint + 1, _path.size() - 1);
    }

    void March()
    {
        if (_path.empty())
            return;

        std::size_t nextPoint = GetNextPoint();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothPath(POINT_PORTAL, &_path[nextPoint], _path.size() - nextPoint, true);
    }

    std::vector<Position> _path;
    std::size_t _barrierPoint = 0;
    bool _held;
};

std::array<Position, 7> const WellEscortPath =
{{
    { 3160.0f, -5566.0f, 17.5f },
    { 3190.0f, -5590.0f, 16.0f },
    { 3208.0f, -5622.0f, 15.5f },
    { 3190.0f, -5650.0f, 18.5f },
    { 3190.0f, -5680.0f, 18.7f },
    { 3245.0f, -5690.0f, 17.0f },
    { 3300.0f, -5704.0f, 15.6f }
}};

Position const TyrandeEncounterPosition     = { 3308.0f, -5696.0f, 14.3f, 0.6f };
Position const MalfurionOutroPosition       = { 3312.0f, -5708.0f, 15.0f, 5.8f };

// The riders of the Highguard come from the side of the Well
std::array<Position, 3> const HighguardSpawnPositions =
{{
    { 3392.0f, -5632.0f, 48.0f, 3.5f },
    { 3402.0f, -5640.0f, 44.0f, 3.5f },
    { 3410.0f, -5650.0f, 48.0f, 3.5f }
}};

std::array<Position, 3> const HighguardLandPositions =
{{
    { 3264.0f, -5682.0f, 18.0f, 3.5f },
    { 3270.0f, -5692.0f, 18.0f, 3.5f },
    { 3272.0f, -5702.0f, 18.0f, 3.5f }
}};

Position const NozdormuPosition = { 3447.45f, -5418.63f, 99.3f };

constexpr float DoomguardSearchDistance = 40.0f;
constexpr uint8 GiantEscortStep = 5;

struct npc_well_of_eternity_illidan : public ScriptedAI
{
    enum class State : uint8
    {
        Waiting,        // for players
        Intro,
        Escort,
        Giant,          // the Abyssal Doombringer
        Highguard,      // the riders of Captain Varo'then
        Ready,          // in front of Mannoroth
        Encounter,
        Done
    };

    npc_well_of_eternity_illidan(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _state(State::Waiting), _step(0), _giantDefeated(false), _announced(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        if (_instance->GetBossState(BOSS_MANNOROTH_AND_VAROTHEN) == DONE)
            _state = State::Done;
        else
            _events.ScheduleEvent(EVENT_CHECK, 1s);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_WATERS_OF_ETERNITY:
                DoCastSelf(SPELL_WATERS_OF_ETERNITY, true);
                _events.RescheduleEvent(EVENT_WATERS_END, 20s);
                break;
            case ACTION_BLADE_EMBEDDED:
                _events.ScheduleEvent(EVENT_BLADE_EMBEDDED, 3s);
                break;
            case ACTION_NETHER_PORTAL:
                _events.ScheduleEvent(EVENT_CONNECTED_TO_WELL, 2s + 500ms);
                break;
            case ACTION_FINAL_PHASE:
                // The cast takes 30 seconds and ends with the transformation
                me->InterruptNonMeleeSpells(false);
                DoCastSelf(SPELL_GIFT_OF_SARGERAS);
                _events.ScheduleEvent(EVENT_GIFT_1, 4s + 500ms);
                break;
            case ACTION_ENCOUNTER_RESET:
                if (_state != State::Encounter)
                    break;
                _state = State::Ready;
                _events.Reset();
                StopFighting();
                me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
                me->RemoveAurasDueToSpell(SPELL_GIFT_OF_SARGERAS);
                me->RemoveAurasDueToSpell(SPELL_DEMONIC_SIGHT);
                _instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_GIFT_OF_SARGERAS_ALLIES);
                MoveToNextPoint();
                _events.ScheduleEvent(EVENT_CHECK, 10s);
                break;
            case ACTION_ENCOUNTER_DONE:
                _state = State::Done;
                _events.Reset();
                StopFighting();
                me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
                me->RemoveAurasDueToSpell(SPELL_DEMONIC_SIGHT);
                _events.ScheduleEvent(EVENT_PORTAL_COLLAPSE_1, 500ms);
                break;
            default:
                break;
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason == SPELL_FINISHED_SUCCESSFUL_CAST && spell->Id == SPELL_WATERS_OF_ETERNITY && _state == State::Giant)
            Talk(EMOTE_ILLIDAN_WATERS);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_GIFT_OF_SARGERAS || _state != State::Encounter)
            return;

        Talk(SAY_ILLIDAN_GIFT_3);
        DoCastAOE(SPELL_GIFT_OF_SARGERAS_ALLIES, true);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        LimitDamageToAlly(me, damage);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        StopFighting();
        if (_state == State::Escort || _state == State::Highguard)
            MoveToNextPoint();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK:
                    Check();
                    _events.Repeat(1s);
                    break;
                case EVENT_INTRO_1:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_INTRO_1);
                    _events.ScheduleEvent(EVENT_INTRO_2, 6s);
                    break;
                case EVENT_INTRO_2:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_3, 4s + 500ms);
                    break;
                case EVENT_INTRO_3:
                    Talk(SAY_ILLIDAN_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_4, 4s + 500ms);
                    break;
                case EVENT_INTRO_4:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_INTRO_1);
                    _events.ScheduleEvent(EVENT_INTRO_5, 7s);
                    break;
                case EVENT_INTRO_5:
                    Talk(SAY_ILLIDAN_INTRO_3);
                    _events.ScheduleEvent(EVENT_INTRO_6, 4s);
                    break;
                case EVENT_INTRO_6:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_7, 3s);
                    break;
                case EVENT_INTRO_7:
                    _state = State::Escort;
                    if (Creature* tyrande = _instance->GetCreature(DATA_TYRANDE))
                    {
                        tyrande->CastSpell(tyrande, SPELL_BLESSING_OF_ELUNE);
                        tyrande->GetMotionMaster()->MoveFollow(me, 6.0f, float(M_PI));
                    }
                    break;
                case EVENT_WATERS_1:
                    Talk(SAY_ILLIDAN_WATERS_1);
                    _events.ScheduleEvent(EVENT_WATERS_2, 5s);
                    break;
                case EVENT_WATERS_2:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_WATERS);
                    _events.ScheduleEvent(EVENT_WATERS_3, 6s + 500ms);
                    break;
                case EVENT_WATERS_3:
                    Talk(SAY_ILLIDAN_WATERS_2);
                    _events.ScheduleEvent(EVENT_WATERS_4, 2s + 500ms);
                    break;
                case EVENT_WATERS_4:
                    DoCastSelf(SPELL_WATERS_OF_ETERNITY);
                    _events.ScheduleEvent(EVENT_WATERS_5, 6s);
                    break;
                case EVENT_WATERS_5:
                    Talk(SAY_ILLIDAN_WATERS_3);
                    _events.ScheduleEvent(EVENT_WATERS_6, 2s);
                    break;
                case EVENT_WATERS_6:
                    if (Creature* giant = GetGiant())
                    {
                        giant->SetImmuneToPC(false);
                        Fight(giant);
                        giant->AI()->AttackStart(me);
                    }
                    break;
                case EVENT_WATERS_END:
                    me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
                    break;
                case EVENT_HIGHGUARD_1:
                    TalkAs(DATA_MANNOROTH, SAY_MANNOROTH_HIGHGUARD);
                    _events.ScheduleEvent(EVENT_HIGHGUARD_2, 1s);
                    break;
                case EVENT_HIGHGUARD_2:
                    TalkAs(DATA_VAROTHEN, SAY_VAROTHEN_HIGHGUARD);
                    SummonHighguard();
                    _events.ScheduleEvent(EVENT_HIGHGUARD_3, 11s);
                    break;
                case EVENT_HIGHGUARD_3:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_DISPLACEMENT);
                    _events.ScheduleEvent(EVENT_HIGHGUARD_4, 5s);
                    break;
                case EVENT_HIGHGUARD_4:
                    Talk(SAY_ILLIDAN_DISPLACEMENT);
                    break;
                case EVENT_HIGHGUARD_5:
                    Talk(SAY_ILLIDAN_START);
                    _announced = true;
                    break;
                case EVENT_START_ENCOUNTER:
                    StartEncounter();
                    break;
                case EVENT_SHADOW_LANCE:
                    if (CanUseAbility(eventId))
                    {
                        DoCastVictim(SPELL_SHADOW_LANCE);
                        _events.Repeat(9s, 12s);
                    }
                    break;
                case EVENT_IMMOLATION_AURA:
                    if (CanUseAbility(eventId))
                    {
                        DoCastSelf(SPELL_IMMOLATION_AURA);
                        _events.Repeat(20s, 25s);
                    }
                    break;
                case EVENT_DEMON_RUSH:
                    if (CanUseAbility(eventId))
                    {
                        DoCastVictim(SPELL_DEMON_RUSH);
                        _events.Repeat(15s, 20s);
                    }
                    break;
                case EVENT_BLADE_EMBEDDED:
                    Talk(SAY_ILLIDAN_BLADE_EMBEDDED);
                    break;
                case EVENT_CONNECTED_TO_WELL:
                    Talk(SAY_ILLIDAN_CONNECTED_TO_WELL);
                    break;
                case EVENT_GIFT_1:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_TOO_MANY);
                    _events.ScheduleEvent(EVENT_GIFT_2, 5s);
                    break;
                case EVENT_GIFT_2:
                    Talk(SAY_ILLIDAN_GIFT_1);
                    _events.ScheduleEvent(EVENT_GIFT_3, 8s);
                    break;
                case EVENT_GIFT_3:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_GIFT_1);
                    _events.ScheduleEvent(EVENT_GIFT_4, 2s);
                    break;
                case EVENT_GIFT_4:
                    Talk(SAY_ILLIDAN_GIFT_2);
                    _events.ScheduleEvent(EVENT_GIFT_5, 8s + 500ms);
                    break;
                case EVENT_GIFT_5:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_GIFT_2);
                    break;
                case EVENT_PORTAL_COLLAPSE_1:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_PORTAL_COLLAPSE);
                    _events.ScheduleEvent(EVENT_PORTAL_COLLAPSE_2, 21s + 500ms);
                    break;
                case EVENT_PORTAL_COLLAPSE_2:
                    TalkAsChromie(SAY_CHROMIE_ARRIVAL);
                    _events.ScheduleEvent(EVENT_PORTAL_COLLAPSE_3, 12s + 500ms);
                    break;
                case EVENT_PORTAL_COLLAPSE_3:
                    TalkAsChromie(EMOTE_CHROMIE_LINK_BROKEN);
                    _events.ScheduleEvent(EVENT_PORTAL_COLLAPSE_4, 1s);
                    break;
                case EVENT_PORTAL_COLLAPSE_4:
                    TalkAsChromie(SAY_CHROMIE_CACHE);
                    _events.ScheduleEvent(EVENT_PORTAL_COLLAPSE_5, 4s);
                    break;
                case EVENT_PORTAL_COLLAPSE_5:
                    Talk(SAY_ILLIDAN_ARTIFACT);
                    _events.ScheduleEvent(EVENT_DRAGON_SOUL_SAFE, 14s);
                    break;
                case EVENT_DRAGON_SOUL_SAFE:
                    if (Creature* nozdormu = GetNozdormu())
                        if (nozdormu->IsAIEnabled())
                            nozdormu->AI()->Talk(SAY_NOZDORMU_DRAGON_SOUL_SAFE);
                    _events.ScheduleEvent(EVENT_OUTRO_1, 12s);
                    break;
                case EVENT_OUTRO_1:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_2, 2s + 500ms);
                    break;
                case EVENT_OUTRO_2:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_3, 4s);
                    break;
                case EVENT_OUTRO_3:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_4, 11s);
                    break;
                case EVENT_OUTRO_4:
                    Talk(SAY_ILLIDAN_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_5, 5s);
                    break;
                case EVENT_OUTRO_5:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_6, 6s);
                    break;
                case EVENT_OUTRO_6:
                    Talk(SAY_ILLIDAN_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_7, 31s + 500ms);
                    break;
                case EVENT_OUTRO_7:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_3);
                    _events.ScheduleEvent(EVENT_OUTRO_8, 9s + 500ms);
                    break;
                case EVENT_OUTRO_8:
                    Talk(SAY_ILLIDAN_OUTRO_3);
                    _events.ScheduleEvent(EVENT_OUTRO_9, 11s);
                    break;
                case EVENT_OUTRO_9:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_4);
                    _events.ScheduleEvent(EVENT_OUTRO_10, 8s);
                    break;
                case EVENT_OUTRO_10:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_OUTRO_3);
                    break;
                default:
                    break;
            }
        }

        if (!me->IsEngaged() || !UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    void TalkAs(uint32 dataType, uint8 groupId)
    {
        if (Creature* creature = _instance->GetCreature(dataType))
            if (creature->IsAIEnabled())
                creature->AI()->Talk(groupId);
    }

    void TalkAsChromie(uint8 groupId)
    {
        if (Creature* chromie = me->FindNearestCreature(NPC_CHROMIE, 200.0f))
            if (chromie->IsAIEnabled())
                chromie->AI()->Talk(groupId);
    }

    // He watches from high above, far away from the players
    Creature* GetNozdormu() const
    {
        me->GetMap()->LoadGrid(NozdormuPosition.GetPositionX(), NozdormuPosition.GetPositionY());
        return me->FindNearestCreature(NPC_NOZDORMU_WELL, 500.0f);
    }

    Creature* GetGiant() const
    {
        return me->FindNearestCreature(NPC_ABYSSAL_DOOMBRINGER, 60.0f);
    }

    void SummonHighguard()
    {
        for (std::size_t i = 0; i < HighguardSpawnPositions.size(); ++i)
        {
            Creature* shadowbat = me->SummonCreature(NPC_SHADOWBAT_OF_THE_HIGHGUARD, HighguardSpawnPositions[i], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60s);
            if (!shadowbat)
                continue;

            if (Creature* rider = me->SummonCreature(NPC_HIGHGUARD_ELITE, HighguardSpawnPositions[i], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60s))
                rider->EnterVehicle(shadowbat, 0);

            shadowbat->SetReactState(REACT_PASSIVE);
            shadowbat->SetHomePosition(HighguardLandPositions[i]);
            shadowbat->GetMotionMaster()->MovePoint(POINT_LAND, HighguardLandPositions[i], false);
        }
    }

    void StopFighting()
    {
        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        EngagementOver();
        me->RestoreFaction();
        me->SetFullHealth();
    }

    void MoveToNextPoint()
    {
        me->SetWalk(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_ESCORT + _step, WellEscortPath[_step]);
    }

    // His abilities wait while he casts something else, above all the long cast of Gift of Sargeras
    bool CanUseAbility(uint32 eventId)
    {
        if (_state != State::Encounter)
            return false;

        if (me->GetVictim() && !me->HasUnitState(UNIT_STATE_CASTING))
            return true;

        _events.RescheduleEvent(eventId, 1s);
        return false;
    }

    void Fight(Unit* target)
    {
        me->SetFaction(FACTION_ILLIDAN_FIGHTING);
        me->SetReactState(REACT_AGGRESSIVE);
        AttackStart(target);
    }

    Creature* SelectEnemy(std::initializer_list<uint32> entries, float distance) const
    {
        Creature* nearest = nullptr;
        for (uint32 entry : entries)
        {
            std::vector<Creature*> enemies;
            me->GetCreatureListWithEntryInGrid(enemies, entry, distance);
            for (Creature* enemy : enemies)
                if (enemy->IsAlive() && !enemy->IsInEvadeMode() && (!nearest || me->GetDistanceOrder(enemy, nearest)))
                    nearest = enemy;
        }

        return nearest;
    }

    void Check()
    {
        switch (_state)
        {
            case State::Waiting:
                if (!IsAnyPlayerWithin(me, 30.0f))
                    break;
                _state = State::Intro;
                me->setActive(true);
                if (Creature* tyrande = _instance->GetCreature(DATA_TYRANDE))
                    tyrande->setActive(true);
                Talk(SAY_ILLIDAN_INTRO_1);
                _events.ScheduleEvent(EVENT_INTRO_1, 5s);
                break;
            case State::Escort:
                if (IsBusyFighting())
                    break;

                if (Creature* doomguard = SelectEnemy({ NPC_DOOMGUARD_ANNIHILATOR }, DoomguardSearchDistance))
                {
                    if (IsAnyPlayerWithin(me, 60.0f))
                    {
                        if (roll_chance_i(35))
                            Talk(SAY_ILLIDAN_ATTACK);
                        Fight(doomguard);
                    }
                    break;
                }

                if (me->GetExactDist2d(WellEscortPath[_step]) > 3.0f)
                {
                    if (!me->isMoving())
                        MoveToNextPoint();
                    break;
                }

                if (_step == GiantEscortStep && !_giantDefeated)
                {
                    if (Creature* giant = GetGiant())
                    {
                        if (!IsAnyPlayerWithin(me, 40.0f))
                            break;

                        _state = State::Giant;
                        me->SetFacingToObject(giant);
                        Talk(SAY_ILLIDAN_GIANT);
                        _events.ScheduleEvent(EVENT_WATERS_1, 3s + 500ms);
                        break;
                    }

                    _giantDefeated = true;
                }

                if (_step + 1u >= WellEscortPath.size())
                {
                    _state = State::Ready;
                    break;
                }

                if (!IsAnyPlayerWithin(me, 60.0f))
                    break;

                ++_step;
                MoveToNextPoint();
                break;
            case State::Giant:
                if (GetGiant())
                {
                    // He has lost his enemy or has not been able to fight him to the end
                    if (!me->GetVictim() && !IsEventScheduled(_events, EVENT_WATERS_6) && _events.Empty())
                        _events.ScheduleEvent(EVENT_WATERS_6, 1ms);
                    break;
                }

                StopFighting();
                _giantDefeated = true;
                _state = State::Highguard;
                _events.RescheduleEvent(EVENT_WATERS_END, 10s);
                _events.ScheduleEvent(EVENT_HIGHGUARD_1, 5s);
                break;
            case State::Highguard:
                if (IsBusyFighting() || IsEventScheduled(_events, EVENT_HIGHGUARD_1) || IsEventScheduled(_events, EVENT_HIGHGUARD_2))
                    break;

                if (Creature* enemy = SelectEnemy({ NPC_HIGHGUARD_ELITE, NPC_SHADOWBAT_OF_THE_HIGHGUARD }, 300.0f))
                {
                    if (!enemy->IsImmuneToPC() && IsAnyPlayerWithin(me, 60.0f))
                        Fight(enemy);
                    break;
                }

                _events.CancelEvent(EVENT_HIGHGUARD_3);
                _events.CancelEvent(EVENT_HIGHGUARD_4);
                _events.ScheduleEvent(EVENT_HIGHGUARD_5, 2s);
                _state = State::Escort;
                break;
            case State::Ready:
                if (IsEventScheduled(_events, EVENT_START_ENCOUNTER) || !IsAnyPlayerWithin(me, 30.0f) || !CanStartEncounter())
                    break;
                if (me->GetExactDist2d(WellEscortPath.back()) > 3.0f)
                {
                    if (!me->isMoving())
                        MoveToNextPoint();
                    break;
                }
                me->setActive(false);
                // He says it after the last Highguard Elite, only another attempt has to be announced here
                if (!_announced)
                    Talk(SAY_ILLIDAN_START);
                _announced = false;
                _events.ScheduleEvent(EVENT_START_ENCOUNTER, 6s);
                break;
            default:
                break;
        }
    }

    bool IsBusyFighting()
    {
        if (!me->IsInCombat())
            return false;

        if (me->GetVictim())
            return true;

        // An enemy whom he does not fight against must not hold him up
        StopFighting();
        return false;
    }

    bool CanStartEncounter() const
    {
        for (uint32 type : { DATA_MANNOROTH, DATA_VAROTHEN })
        {
            Creature* boss = _instance->GetCreature(type);
            if (!boss || !boss->IsAlive() || boss->IsInEvadeMode())
                return false;
        }

        return true;
    }

    void StartEncounter()
    {
        if (!CanStartEncounter() || !IsAnyPlayerWithin(me, 60.0f))
            return;

        Creature* mannoroth = _instance->GetCreature(DATA_MANNOROTH);
        Creature* varothen = _instance->GetCreature(DATA_VAROTHEN);
        _state = State::Encounter;
        _events.Reset();
        me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
        Fight(mannoroth);
        // The timers of his abilities are not known
        DoCastSelf(SPELL_DEMONIC_SIGHT, true);
        _events.ScheduleEvent(EVENT_SHADOW_LANCE, 5s);
        _events.ScheduleEvent(EVENT_IMMOLATION_AURA, 9s);
        _events.ScheduleEvent(EVENT_DEMON_RUSH, 14s);
        mannoroth->AI()->DoAction(ACTION_ENCOUNTER_STARTED);
        varothen->AI()->DoAction(ACTION_ENCOUNTER_STARTED);
        if (Creature* tyrande = _instance->GetCreature(DATA_TYRANDE))
            tyrande->AI()->DoAction(ACTION_ENCOUNTER_STARTED);
    }

    InstanceScript* _instance;
    EventMap _events;
    State _state;
    uint8 _step;
    bool _giantDefeated;
    bool _announced;
};

struct npc_well_of_eternity_tyrande : public ScriptedAI
{
    npc_well_of_eternity_tyrande(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _encounterActive(false), _outOfArrows(false), _debilitated(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_LUNAR_SHOT, 1s);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_ENCOUNTER_STARTED:
                _encounterActive = true;
                _outOfArrows = false;
                _debilitated = false;
                me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                _events.ScheduleEvent(EVENT_START_TEXT, 19s);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveIdle();
                me->GetMotionMaster()->MovePoint(0, TyrandeEncounterPosition);
                break;
            case ACTION_NETHER_PORTAL:
                _events.ScheduleEvent(EVENT_HAND_OF_ELUNE, 13s);
                break;
            case ACTION_FINAL_PHASE:
                _outOfArrows = true;
                _events.CancelEvent(EVENT_HAND_OF_ELUNE);
                _events.ScheduleEvent(EVENT_EXHAUSTED, 7s + 500ms);
                break;
            case ACTION_ENCOUNTER_RESET:
            case ACTION_ENCOUNTER_DONE:
                _encounterActive = false;
                _outOfArrows = false;
                _events.Reset();
                _events.ScheduleEvent(EVENT_LUNAR_SHOT, 1s);
                me->InterruptNonMeleeSpells(true);
                me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                me->RemoveAurasDueToSpell(SPELL_HAND_OF_ELUNE);
                me->RemoveAurasDueToSpell(SPELL_DEBILITATING_FLAY);
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->CombatStop(true);
                me->SetFullHealth();
                // Every demon is destroyed as soon as the portal collapses
                if (action == ACTION_ENCOUNTER_DONE)
                    DoCastAOE(SPELL_WRATH_OF_ELUNE, true);
                break;
            default:
                break;
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        if (spell->Id == SPELL_HAND_OF_ELUNE)
            Talk(EMOTE_TYRANDE_HAND);
        else if (spell->Id == SPELL_BLESSING_OF_ELUNE && !_encounterActive)
            Talk(EMOTE_TYRANDE_BLESSING);
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        LimitDamageToAlly(me, damage);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LUNAR_SHOT:
                    LunarShot();
                    _events.Repeat(2500ms);
                    break;
                case EVENT_START_TEXT:
                    Talk(SAY_TYRANDE_START);
                    break;
                case EVENT_OVERWHELMED:
                    Talk(EMOTE_TYRANDE_OVERWHELMED);
                    DoCastSelf(SPELL_BLESSING_OF_ELUNE, true);
                    break;
                case EVENT_RECOVERED:
                    Talk(SAY_TYRANDE_RECOVERED);
                    break;
                case EVENT_HAND_OF_ELUNE:
                    _outOfArrows = true;
                    Talk(SAY_TYRANDE_OUT_OF_ARROWS);
                    me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                    DoCastSelf(SPELL_HAND_OF_ELUNE);
                    break;
                case EVENT_EXHAUSTED:
                    Talk(EMOTE_TYRANDE_COLLAPSES);
                    me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                    me->RemoveAurasDueToSpell(SPELL_HAND_OF_ELUNE);
                    me->SetStandState(UNIT_STAND_STATE_KNEEL);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }
    }

private:
    Creature* SelectDemon(uint32 entry, float distance) const
    {
        Creature* demon = me->FindNearestCreature(entry, distance);
        return demon && demon->IsWithinLOSInMap(me) ? demon : nullptr;
    }

    void LunarShot()
    {
        if (_outOfArrows)
            return;

        if (!_encounterActive)
        {
            // Supports Illidan on the way to Mannoroth
            if (Creature* illidan = _instance->GetCreature(DATA_ILLIDAN_WELL))
                if (Unit* victim = illidan->GetVictim())
                    if (victim->GetEntry() == NPC_DOOMGUARD_ANNIHILATOR)
                        DoCast(victim, SPELL_LUNAR_SHOT);
            return;
        }

        // The dreadlords prevent her from fighting off the demons
        if (me->HasAura(SPELL_DEBILITATING_FLAY))
        {
            if (!_debilitated)
            {
                _debilitated = true;
                Talk(SAY_TYRANDE_DEBILITATED);
                _events.ScheduleEvent(EVENT_OVERWHELMED, 1s + 500ms);
            }
            return;
        }

        if (_debilitated)
        {
            _debilitated = false;
            _events.CancelEvent(EVENT_OVERWHELMED);
            me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
            Talk(EMOTE_TYRANDE_RECOVERED);
            _events.ScheduleEvent(EVENT_RECOVERED, 2s);
        }

        if (Creature* devastator = SelectDemon(NPC_DOOMGUARD_DEVASTATOR, 200.0f))
        {
            DoCast(devastator, SPELL_LUNAR_SHOT_DEVASTATOR);
            return;
        }

        for (uint32 entry : { NPC_FELHOUND, NPC_FELGUARD, NPC_DOOMGUARD_DEVASTATOR_PHASE_2, NPC_INFERNAL })
        {
            if (Creature* demon = SelectDemon(entry, 100.0f))
            {
                DoCast(demon, SPELL_LUNAR_SHOT);
                return;
            }
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _encounterActive;
    bool _outOfArrows;
    bool _debilitated;
};

struct npc_well_of_eternity_malfurion : public ScriptedAI
{
    npc_well_of_eternity_malfurion(Creature* creature) : ScriptedAI(creature) { }

    void DoAction(int32 action) override
    {
        // He closes the portal as soon as Mannoroth is not able to maintain it any longer
        if (action == ACTION_ENCOUNTER_DONE)
            me->NearTeleportTo(MalfurionOutroPosition);
        else if (action == ACTION_ENCOUNTER_RESET)
            me->NearTeleportTo(me->GetHomePosition());
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// Everybody who fights without the Waters of Eternity suffers from his flames
struct npc_well_of_eternity_abyssal_doombringer : public ScriptedAI
{
    npc_well_of_eternity_abyssal_doombringer(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_ABYSSAL_FLAMES, 3s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_ABYSSAL_FLAMES)
        {
            DoCastAOE(SPELL_ABYSSAL_FLAMES, true);
            _events.Repeat(2400ms);
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

struct npc_well_of_eternity_highguard_shadowbat : public ScriptedAI
{
    npc_well_of_eternity_highguard_shadowbat(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeedRate(MOVE_FLIGHT, 4.0f);
        me->SetSpeedRate(MOVE_RUN, 4.0f);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_LAND)
            return;

        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->SetSpeedRate(MOVE_RUN, me->GetCreatureTemplate()->speed_run);
        if (Vehicle* vehicle = me->GetVehicleKit())
        {
            if (Unit* passenger = vehicle->GetPassenger(0))
            {
                passenger->ExitVehicle();
                if (Creature* rider = passenger->ToCreature())
                {
                    rider->SetHomePosition(me->GetPosition());
                    rider->CastSpell(rider, SPELL_DISPLACEMENT, true);
                    StartFight(rider);
                }
            }
        }

        StartFight(me);
    }

private:
    static void StartFight(Creature* creature)
    {
        creature->SetReactState(REACT_AGGRESSIVE);
        creature->SetImmuneToPC(false);
        if (creature->IsAIEnabled())
            creature->AI()->DoZoneInCombat();
    }
};

// Edge of the terrace of Azshara
std::array<Position, 5> const DrakeTerracePositions =
{{
    { 3444.4f, -5290.4f, 233.0f, 1.28f },
    { 3459.5f, -5292.6f, 233.0f, 1.57f },
    { 3474.7f, -5290.4f, 233.0f, 1.86f },
    { 3430.5f, -5284.0f, 233.0f, 0.99f },
    { 3488.6f, -5283.9f, 233.0f, 2.15f }
}};

// Opposite of the Dragon Soul
std::array<Position, 5> const DrakeHoverPositions =
{{
    { 3428.0f, -5434.0f, 211.0f, 4.54f },
    { 3440.0f, -5438.0f, 215.0f, 4.23f },
    { 3416.0f, -5434.0f, 207.0f, 4.84f },
    { 3451.0f, -5444.0f, 208.0f, 3.93f },
    { 3405.0f, -5438.0f, 214.0f, 5.13f }
}};

std::array<Position, 5> const DrakeWellPositions =
{{
    { 3094.0f, -5565.0f, 20.5f, 0.0f },
    { 3100.0f, -5557.0f, 20.5f, 0.0f },
    { 3088.0f, -5558.0f, 20.5f, 0.0f },
    { 3100.0f, -5573.0f, 20.5f, 0.0f },
    { 3087.0f, -5572.0f, 20.5f, 0.0f }
}};

Position const DrakeWellPathPosition    = { 3190.0f, -5530.0f, 80.0f };
Position const DrakeLeavePosition       = { 2990.0f, -5480.0f, 120.0f };

constexpr float DrakeSpeed = 25.0f;

// Carries a player from the terrace of Azshara past the Dragon Soul to the Well
struct npc_well_of_eternity_bronze_drake : public ScriptedAI
{
    npc_well_of_eternity_bronze_drake(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _index(0), _boarded(false), _sceneOver(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->setActive(true);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_BRONZE_DRAKES)
            return;

        _index = value % DrakeTerracePositions.size();
        me->GetMotionMaster()->MovePoint(POINT_TERRACE, DrakeTerracePositions[_index], false, DrakeSpeed);
        if (_index == 0)
            _events.ScheduleEvent(EVENT_DRAKE_ARRIVAL_1, 6s);
        else if (_index == 1)
            _events.ScheduleEvent(EVENT_DRAKE_ARRIVAL_2, 10s);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_FLY_TO_THE_WELL)
            return;

        _sceneOver = true;
        if (_boarded)
            FlyToTheWell();
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!apply || !passenger->IsPlayer() || _boarded)
            return;

        _boarded = true;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        _events.ScheduleEvent(EVENT_DRAKE_TAKE_OFF, 1s);
        if (Creature* dragonSoul = _instance->GetCreature(DATA_DRAGON_SOUL))
            if (dragonSoul->IsAIEnabled())
                dragonSoul->AI()->DoAction(ACTION_DRAGON_SOUL_SCENE);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_TERRACE:
                me->SetFacingTo(DrakeTerracePositions[_index].GetOrientation());
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                break;
            case POINT_DRAGON_SOUL:
                me->SetFacingTo(DrakeHoverPositions[_index].GetOrientation());
                break;
            case POINT_WELL:
                _events.ScheduleEvent(EVENT_DRAKE_LAND, 500ms);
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
                case EVENT_DRAKE_ARRIVAL_1:
                    Talk(SAY_DRAKE_ARRIVAL_1);
                    break;
                case EVENT_DRAKE_ARRIVAL_2:
                    Talk(SAY_DRAKE_ARRIVAL_2);
                    break;
                case EVENT_DRAKE_TAKE_OFF:
                    if (_sceneOver)
                        FlyToTheWell();
                    else
                        me->GetMotionMaster()->MovePoint(POINT_DRAGON_SOUL, DrakeHoverPositions[_index], false, DrakeSpeed);
                    break;
                case EVENT_DRAKE_LAND:
                    if (Vehicle* vehicle = me->GetVehicleKit())
                        vehicle->RemoveAllPassengers();
                    me->GetMotionMaster()->MovePoint(0, DrakeLeavePosition, false, DrakeSpeed);
                    me->DespawnOrUnsummon(6s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    void FlyToTheWell()
    {
        std::array<Position, 2> const path = {{ DrakeWellPathPosition, DrakeWellPositions[_index] }};
        _events.CancelEvent(EVENT_DRAKE_TAKE_OFF);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveSmoothPath(POINT_WELL, path.data(), path.size(), false, true, DrakeSpeed);
    }

    InstanceScript* _instance;
    EventMap _events;
    uint32 _index;
    bool _boarded;
    bool _sceneOver;
};

struct DragonSoulActor
{
    uint32 Entry;
    Position SpawnPosition;
    Position HoverPosition;
};

DragonSoulActor const AlexstraszaActor  = { NPC_ALEXSTRASZA,    { 3310.0f, -5560.0f, 250.0f, 0.65f }, { 3398.0f, -5488.0f, 213.0f, 0.55f } };
DragonSoulActor const YseraActor        = { NPC_YSERA,          { 3290.0f, -5480.0f, 250.0f, 0.0f  }, { 3393.0f, -5462.0f, 212.0f, 5.86f } };
DragonSoulActor const NeltharionActor   = { NPC_NELTHARION,     { 3570.0f, -5560.0f, 260.0f, 2.62f }, { 3453.0f, -5484.0f, 213.0f, 2.84f } };

// The Aspects try to cleanse the Dragon Soul while the players pass on their drakes
struct npc_well_of_eternity_dragon_soul : public ScriptedAI
{
    npc_well_of_eternity_dragon_soul(Creature* creature) : ScriptedAI(creature), _summons(creature), _started(false) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_DRAGON_SOUL_SCENE || _started)
            return;

        _started = true;
        me->setActive(true);
        _events.ScheduleEvent(EVENT_SOUL_DARKNESS, 5s);
        _events.ScheduleEvent(EVENT_SOUL_ASPECTS, 11s);
        _events.ScheduleEvent(EVENT_SOUL_CLEANSE, 19s);
        _events.ScheduleEvent(EVENT_SOUL_GOOD_BEAM, 24s);
        _events.ScheduleEvent(EVENT_SOUL_REACTION, 29s);
        _events.ScheduleEvent(EVENT_SOUL_TOO_POWERFUL, 35s);
        _events.ScheduleEvent(EVENT_SOUL_NELTHARION, 36s);
        _events.ScheduleEvent(EVENT_SOUL_CREATION, 42s);
        _events.ScheduleEvent(EVENT_SOUL_DOOMED, 51s);
        _events.ScheduleEvent(EVENT_SOUL_MINE, 60s);
        _events.ScheduleEvent(EVENT_SOUL_LOST, 65s);
        _events.ScheduleEvent(EVENT_SOUL_TEARING, 72s);
        _events.ScheduleEvent(EVENT_SOUL_NO, 77s);
        _events.ScheduleEvent(EVENT_SOUL_DENIED, 88s);
        _events.ScheduleEvent(EVENT_SOUL_AWAY, 94s);
        _events.ScheduleEvent(EVENT_SOUL_PROTECTED, 98s);
        _events.ScheduleEvent(EVENT_SOUL_LEAVE, 101s);
        _events.ScheduleEvent(EVENT_SOUL_DONE, 125s);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
        summon->SetCanFly(true);
        summon->SetDisableGravity(true);
        summon->setActive(true);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SOUL_DARKNESS:
                    DrakeTalk(SAY_DRAKE_FLIGHT_1);
                    SummonActor(AlexstraszaActor);
                    SummonActor(YseraActor);
                    break;
                case EVENT_SOUL_ASPECTS:
                    DrakeTalk(SAY_DRAKE_FLIGHT_2);
                    break;
                case EVENT_SOUL_CLEANSE:
                    ActorTalk(NPC_ALEXSTRASZA, SAY_ALEXSTRASZA_CLEANSE);
                    break;
                case EVENT_SOUL_GOOD_BEAM:
                    CastBeam(NPC_ALEXSTRASZA, SPELL_GOOD_DRAGON_SOUL_BEAM);
                    CastBeam(NPC_YSERA, SPELL_GOOD_DRAGON_SOUL_BEAM);
                    break;
                case EVENT_SOUL_REACTION:
                    Talk(EMOTE_DRAGON_SOUL_CLEANSING);
                    break;
                case EVENT_SOUL_TOO_POWERFUL:
                    ActorTalk(NPC_YSERA, SAY_YSERA_TOO_POWERFUL);
                    break;
                case EVENT_SOUL_NELTHARION:
                    SummonActor(NeltharionActor);
                    break;
                case EVENT_SOUL_CREATION:
                    StopBeam(NPC_ALEXSTRASZA);
                    StopBeam(NPC_YSERA);
                    ActorTalk(NPC_NELTHARION, SAY_NELTHARION_CREATION);
                    CastBeam(NPC_NELTHARION, SPELL_BAD_DRAGON_SOUL_BEAM);
                    break;
                case EVENT_SOUL_DOOMED:
                    ActorTalk(NPC_ALEXSTRASZA, SAY_ALEXSTRASZA_DOOMED);
                    break;
                case EVENT_SOUL_MINE:
                    ActorTalk(NPC_NELTHARION, SAY_NELTHARION_MINE);
                    break;
                case EVENT_SOUL_LOST:
                    ActorTalk(NPC_YSERA, SAY_YSERA_LOST);
                    break;
                case EVENT_SOUL_TEARING:
                    ActorTalk(NPC_ALEXSTRASZA, SAY_ALEXSTRASZA_TEARING);
                    break;
                case EVENT_SOUL_NO:
                    ActorTalk(NPC_AN_UNKNOWN_EVIL, SAY_UNKNOWN_EVIL_NO);
                    break;
                case EVENT_SOUL_DENIED:
                    ActorTalk(NPC_NELTHARION, SAY_NELTHARION_DENIED);
                    break;
                case EVENT_SOUL_AWAY:
                    ActorTalk(NPC_AN_UNKNOWN_EVIL, SAY_UNKNOWN_EVIL_AWAY);
                    me->SendPlaySpellVisual(SPELL_VISUAL_DRAGON_SOUL_EXPLOSION);
                    break;
                case EVENT_SOUL_PROTECTED:
                    DrakeTalk(SAY_DRAKE_FLIGHT_3);
                    DoDrakeAction(ACTION_FLY_TO_THE_WELL);
                    break;
                case EVENT_SOUL_LEAVE:
                    DrakeTalk(SAY_DRAKE_FLIGHT_4);
                    break;
                case EVENT_SOUL_DONE:
                    _summons.DespawnAll();
                    me->setActive(false);
                    break;
                default:
                    break;
            }
        }
    }

private:
    std::vector<Creature*> GetDrakes() const
    {
        std::vector<Creature*> drakes;
        me->GetCreatureListWithEntryInGrid(drakes, NPC_BRONZE_DRAKE, 300.0f);
        return drakes;
    }

    void DoDrakeAction(int32 action)
    {
        for (Creature* drake : GetDrakes())
            if (drake->IsAIEnabled())
                drake->AI()->DoAction(action);
    }

    // The drakes with passengers speak for the others
    void DrakeTalk(uint8 textId)
    {
        for (Creature* drake : GetDrakes())
        {
            Vehicle const* vehicle = drake->GetVehicleKit();
            if (drake->IsAIEnabled() && vehicle && vehicle->GetPassenger(0))
            {
                drake->AI()->Talk(textId);
                return;
            }
        }
    }

    void SummonActor(DragonSoulActor const& actor)
    {
        if (Creature* dragon = me->SummonCreature(actor.Entry, actor.SpawnPosition, TEMPSUMMON_TIMED_DESPAWN, 3min))
            dragon->GetMotionMaster()->MovePoint(POINT_DRAGON_SOUL, actor.HoverPosition, false, DrakeSpeed);
    }

    Creature* GetActor(uint32 entry) const
    {
        return me->FindNearestCreature(entry, 400.0f);
    }

    void ActorTalk(uint32 entry, uint8 textId)
    {
        if (Creature* actor = GetActor(entry))
            if (actor->IsAIEnabled())
                actor->AI()->Talk(textId);
    }

    void CastBeam(uint32 entry, uint32 spellId)
    {
        if (Creature* actor = GetActor(entry))
        {
            actor->SetFacingToObject(me);
            actor->CastSpell(me, spellId, true);
        }
    }

    void StopBeam(uint32 entry)
    {
        if (Creature* actor = GetActor(entry))
            actor->InterruptNonMeleeSpells(true);
    }

    EventMap _events;
    SummonList _summons;
    bool _started;
};

struct npc_well_of_eternity_chromie : public ScriptedAI
{
    npc_well_of_eternity_chromie(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_TELEPORT_TO_HOUR_OF_TWILIGHT);
        return true;
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 103004 - Shadowcloak
class spell_well_of_eternity_shadowcloak : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHADOWWALK, SPELL_SHADOW_AMBUSH });
    }

    void UpdateShadowwalk()
    {
        Unit* target = GetTarget();
        InstanceScript* instance = target->GetInstanceScript();
        if (!instance || instance->GetBossState(BOSS_PEROTHARN) == IN_PROGRESS)
            return;

        if (!target->IsInCombat())
        {
            if (target->IsAlive() && !target->HasAura(SPELL_SHADOWWALK))
                target->CastSpell(target, SPELL_SHADOWWALK, true);
        }
        else if (target->HasAura(SPELL_SHADOWWALK))
        {
            target->RemoveAurasDueToSpell(SPELL_SHADOWWALK);
            target->CastSpell(target, SPELL_SHADOW_AMBUSH, true);
        }
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        UpdateShadowwalk();
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        UpdateShadowwalk();
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_well_of_eternity_shadowcloak::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectProc.Register(&spell_well_of_eternity_shadowcloak::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 102994 - Shadowwalk
class spell_well_of_eternity_shadowwalk : public AuraScript
{
    void HandleVehicle(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The vehicle has no accessories, it would only turn the player into a mount for others
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectApply.Register(&spell_well_of_eternity_shadowwalk::HandleVehicle, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove.Register(&spell_well_of_eternity_shadowwalk::HandleVehicle, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
    }
};

// 110121 - Disperse Demons (Missile)
class spell_well_of_eternity_disperse_demons : public SpellScript
{
    void HandleLaunch(SpellEffIndex effIndex)
    {
        // The triggered spell only exists on the server, the demons are stopped by the script of Illidan
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_well_of_eternity_disperse_demons::HandleLaunch, EFFECT_0, SPELL_EFFECT_TRIGGER_MISSILE);
    }
};
}

void AddSC_well_of_eternity()
{
    using namespace WellOfEternity;
    RegisterGameObjectAI(go_well_of_eternity_time_transit_device);
    RegisterGameObjectAI(go_well_of_eternity_portal_energy_focus);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_illidan_courtyard);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_marching_demon);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_illidan);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_tyrande);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_malfurion);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_abyssal_doombringer);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_highguard_shadowbat);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_bronze_drake);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_dragon_soul);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_chromie);
    RegisterSpellScript(spell_well_of_eternity_shadowcloak);
    RegisterSpellScript(spell_well_of_eternity_shadowwalk);
    RegisterSpellScript(spell_well_of_eternity_disperse_demons);
}
