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

    // Illidan Stormrage (The Well of Eternity)
    SPELL_WATERS_OF_ETERNITY            = 103952,
    SPELL_GIFT_OF_SARGERAS              = 104998,
    SPELL_GIFT_OF_SARGERAS_ALLIES       = 105009,
    SPELL_SHADOW_LANCE                  = 104394,
    SPELL_IMMOLATION_AURA               = 104379,
    SPELL_DEMON_RUSH                    = 104205,
    SPELL_DEMONIC_SIGHT                 = 104746,

    // Tyrande Whisperwind
    SPELL_LUNAR_SHOT                    = 104214,
    SPELL_LUNAR_SHOT_DEVASTATOR         = 104313,
    SPELL_BLESSING_OF_ELUNE             = 103917,
    SPELL_HAND_OF_ELUNE                 = 105072,
    SPELL_WRATH_OF_ELUNE                = 105075,

    // Dreadlord Debilitator
    SPELL_DEBILITATING_FLAY             = 104678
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
    SAY_COURTYARD_INTERRUPT         = 12,
    SAY_COURTYARD_STRENGTH          = 13,
    SAY_COURTYARD_HUNT_OVER         = 14,
    SAY_COURTYARD_FAREWELL          = 15,
    SAY_COURTYARD_PLAYERS_LOST      = 16,

    // Illidan Stormrage (The Well of Eternity)
    SAY_ILLIDAN_INTRO_1             = 0,
    SAY_ILLIDAN_INTRO_2             = 1,
    SAY_ILLIDAN_INTRO_3             = 2,
    SAY_ILLIDAN_ATTACK              = 3,
    SAY_ILLIDAN_WATERS_1            = 4,
    SAY_ILLIDAN_WATERS_2            = 5,
    SAY_ILLIDAN_WATERS_3            = 6,
    SAY_ILLIDAN_START               = 7,
    SAY_ILLIDAN_VAROTHEN_DIED       = 8,
    SAY_ILLIDAN_BLADE_EMBEDDED      = 9,
    SAY_ILLIDAN_GIFT_1              = 10,
    SAY_ILLIDAN_GIFT_2              = 11,
    SAY_ILLIDAN_OUTRO_1             = 12,
    SAY_ILLIDAN_OUTRO_2             = 13,
    SAY_ILLIDAN_OUTRO_3             = 14,

    // Tyrande Whisperwind
    SAY_TYRANDE_INTRO_1             = 0,
    SAY_TYRANDE_INTRO_2             = 1,
    SAY_TYRANDE_WATERS              = 2,
    SAY_TYRANDE_START               = 3,
    SAY_TYRANDE_DEBILITATED         = 4,
    SAY_TYRANDE_BLESSING            = 5,
    SAY_TYRANDE_WRATH               = 6,
    SAY_TYRANDE_GIFT                = 7,
    SAY_TYRANDE_HAND                = 9,
    SAY_TYRANDE_OUTRO_1             = 10,
    SAY_TYRANDE_OUTRO_2             = 11,
    SAY_TYRANDE_OUTRO_3             = 12,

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
    EVENT_FAREWELL,
    EVENT_LEAVE,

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
    EVENT_WATERS_END,
    EVENT_START_ENCOUNTER,
    EVENT_SHADOW_LANCE,
    EVENT_IMMOLATION_AURA,
    EVENT_DEMON_RUSH,
    EVENT_OUTRO_1,
    EVENT_OUTRO_2,
    EVENT_OUTRO_3,
    EVENT_OUTRO_4,
    EVENT_OUTRO_5,
    EVENT_OUTRO_6,
    EVENT_OUTRO_7,
    EVENT_OUTRO_8,

    // Tyrande Whisperwind
    EVENT_LUNAR_SHOT,
    EVENT_HAND_OF_ELUNE,
    EVENT_EXHAUSTED
};

enum MovePoints
{
    POINT_ESCORT = 1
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
    Demon,      // the demon at the given position has to be defeated
    Portal      // the given portal has to be closed
};

struct EscortStep
{
    Position Destination;
    EscortGoal Goal;
    uint32 PortalIndex;
    Position DemonPosition;
    bool IsDescent = false;     // straight down the steep side of a platform, there is no path to follow
};

std::array<EscortStep, 21> const CourtyardEscortSteps =
{{
    { { 3192.0f, -4896.0f, 194.4f }, EscortGoal::None,   0, { } },
    { { 3214.0f, -4900.0f, 194.4f }, EscortGoal::None,   0, { } },
    { { 3248.0f, -4900.0f, 181.1f }, EscortGoal::Demon,  0, { 3257.8f, -4867.4f, 183.4f } },
    { { 3275.0f, -4912.0f, 181.1f }, EscortGoal::None,   0, { } },
    { { 3284.0f, -4965.0f, 181.1f }, EscortGoal::Portal, 0, { } },
    { { 3318.0f, -4937.0f, 181.1f }, EscortGoal::Demon,  0, { 3330.6f, -4916.1f, 184.5f } },
    { { 3340.0f, -4905.0f, 181.1f }, EscortGoal::Demon,  0, { 3358.8f, -4897.4f, 183.4f } },
    { { 3422.0f, -4887.0f, 181.1f }, EscortGoal::Portal, 1, { } },
    { { 3391.0f, -4835.0f, 181.1f }, EscortGoal::None,   0, { } },
    { { 3392.0f, -4821.0f, 181.0f }, EscortGoal::None,   0, { } },
    { { 3405.0f, -4795.0f, 194.2f }, EscortGoal::None,   0, { } },
    { { 3414.0f, -4780.0f, 194.1f }, EscortGoal::None,   0, { } },
    { { 3428.0f, -4786.0f, 189.7f }, EscortGoal::None,   0, { } },
    { { 3436.0f, -4799.0f, 189.7f }, EscortGoal::None,   0, { } },
    { { 3446.0f, -4820.0f, 189.7f }, EscortGoal::None,   0, { } },
    { { 3451.0f, -4832.0f, 194.2f }, EscortGoal::None,   0, { } },
    { { 3461.0f, -4857.0f, 194.1f }, EscortGoal::Portal, 2, { } },
    { { 3440.0f, -4862.0f, 181.1f }, EscortGoal::None,   0, { }, true },
    { { 3400.0f, -4845.0f, 181.1f }, EscortGoal::None,   0, { } },
    { { 3360.0f, -4828.0f, 181.1f }, EscortGoal::Demon,  0, { 3343.9f, -4811.9f, 185.2f } },
    { { 3345.0f, -4866.0f, 181.1f }, EscortGoal::None,   0, { } }
}};

// Leads the players through the courtyard and helps them to defeat Peroth'arn
struct npc_well_of_eternity_illidan_courtyard : public ScriptedAI
{
    npc_well_of_eternity_illidan_courtyard(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()),
        _step(0), _escortActive(false), _arrived(false), _greeted(false), _crystalTextDone(false), _escortDone(false) { }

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
                if (_instance->GetData(DATA_PORTALS_CLOSED) >= PortalCount)
                    Talk(SAY_COURTYARD_ALL_PORTALS);
                else
                    Talk(SAY_COURTYARD_PORTAL_CLOSED);
                break;
            case ACTION_INTERRUPT_DRAIN_ESSENCE:
                Talk(SAY_COURTYARD_INTERRUPT);
                break;
            case ACTION_ENCOUNTER_DONE:
                _escortActive = false;
                _escortDone = true;
                _events.Reset();
                StopFighting();
                me->GetMotionMaster()->Clear();
                Talk(SAY_COURTYARD_HUNT_OVER);
                _events.ScheduleEvent(EVENT_FAREWELL, 6s);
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
                case EscortGoal::Demon:
                    Talk(SAY_COURTYARD_DEMON);
                    break;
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
                    MoveToNextStep();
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
        me->RestoreFaction();
        me->SetFullHealth();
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
            case EscortGoal::Demon:
                return !HasAliveCreatureNear(NPC_GUARDIAN_DEMON, step.DemonPosition, 5.0f);
            case EscortGoal::Portal:
                return _instance->GetData(DATA_PORTAL_1_CLOSED + step.PortalIndex) != 0;
            default:
                return true;
        }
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
            if (!me->isMoving() && !IsEventScheduled(_events, EVENT_SHADOWCLOAK))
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

        if (_step + 1u >= CourtyardEscortSteps.size())
            return;

        // Never leave the players behind
        if (!IsAnyPlayerWithin(me, 50.0f))
            return;

        if (CourtyardEscortSteps[_step].Goal != EscortGoal::None)
            Talk(SAY_COURTYARD_FOLLOW);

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

constexpr float DoomguardSearchDistance = 40.0f;

struct npc_well_of_eternity_illidan : public ScriptedAI
{
    enum class State : uint8
    {
        Waiting,        // for players
        Intro,
        Escort,
        Ready,          // in front of Mannoroth
        Encounter,
        Done
    };

    npc_well_of_eternity_illidan(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _state(State::Waiting), _step(0), _watersUsed(false) { }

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
            case ACTION_VAROTHEN_DIED:
                Talk(SAY_ILLIDAN_VAROTHEN_DIED);
                break;
            case ACTION_BLADE_EMBEDDED:
                Talk(SAY_ILLIDAN_BLADE_EMBEDDED);
                break;
            case ACTION_FINAL_PHASE:
                Talk(SAY_ILLIDAN_GIFT_1);
                DoCastSelf(SPELL_GIFT_OF_SARGERAS);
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
                _events.ScheduleEvent(EVENT_OUTRO_1, 5s);
                break;
            default:
                break;
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_GIFT_OF_SARGERAS || _state != State::Encounter)
            return;

        Talk(SAY_ILLIDAN_GIFT_2);
        DoCastAOE(SPELL_GIFT_OF_SARGERAS_ALLIES, true);
        TalkAs(DATA_TYRANDE, SAY_TYRANDE_GIFT);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        LimitDamageToAlly(me, damage);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        StopFighting();
        if (_state == State::Escort)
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
                    Talk(SAY_ILLIDAN_INTRO_1);
                    _events.ScheduleEvent(EVENT_INTRO_2, 4s);
                    break;
                case EVENT_INTRO_2:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_INTRO_1);
                    _events.ScheduleEvent(EVENT_INTRO_3, 7s);
                    break;
                case EVENT_INTRO_3:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_4, 5s);
                    break;
                case EVENT_INTRO_4:
                    Talk(SAY_ILLIDAN_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_5, 4s);
                    break;
                case EVENT_INTRO_5:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_INTRO_2);
                    _events.ScheduleEvent(EVENT_INTRO_6, 5s);
                    break;
                case EVENT_INTRO_6:
                    Talk(SAY_ILLIDAN_INTRO_3);
                    _state = State::Escort;
                    if (Creature* tyrande = _instance->GetCreature(DATA_TYRANDE))
                        tyrande->GetMotionMaster()->MoveFollow(me, 6.0f, float(M_PI));
                    MoveToNextPoint();
                    break;
                case EVENT_WATERS_1:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_WATERS);
                    _events.ScheduleEvent(EVENT_WATERS_2, 4s);
                    break;
                case EVENT_WATERS_2:
                    Talk(SAY_ILLIDAN_WATERS_2);
                    DoCastSelf(SPELL_WATERS_OF_ETERNITY, true);
                    _events.ScheduleEvent(EVENT_WATERS_3, 4s);
                    break;
                case EVENT_WATERS_3:
                    Talk(SAY_ILLIDAN_WATERS_3);
                    break;
                case EVENT_WATERS_END:
                    me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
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
                case EVENT_OUTRO_1:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_2, 3s);
                    break;
                case EVENT_OUTRO_2:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_3, 4s);
                    break;
                case EVENT_OUTRO_3:
                    TalkAs(DATA_TYRANDE, SAY_TYRANDE_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_4, 3s);
                    break;
                case EVENT_OUTRO_4:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_5, 4s);
                    break;
                case EVENT_OUTRO_5:
                    Talk(SAY_ILLIDAN_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_6, 11s);
                    break;
                case EVENT_OUTRO_6:
                    TalkAs(DATA_MALFURION, SAY_MALFURION_OUTRO_3);
                    _events.ScheduleEvent(EVENT_OUTRO_7, 7s);
                    break;
                case EVENT_OUTRO_7:
                    Talk(SAY_ILLIDAN_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_8, 7s);
                    break;
                case EVENT_OUTRO_8:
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

    void StopFighting()
    {
        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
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

    Creature* SelectDoomguard() const
    {
        std::vector<Creature*> doomguards;
        me->GetCreatureListWithEntryInGrid(doomguards, NPC_DOOMGUARD_ANNIHILATOR, DoomguardSearchDistance);

        Creature* nearest = nullptr;
        for (Creature* doomguard : doomguards)
            if (doomguard->IsAlive() && !doomguard->IsInEvadeMode() && (!nearest || me->GetDistanceOrder(doomguard, nearest)))
                nearest = doomguard;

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
                TalkAs(DATA_TYRANDE, SAY_TYRANDE_INTRO_1);
                _events.ScheduleEvent(EVENT_INTRO_1, 6s);
                break;
            case State::Escort:
            {
                if (me->IsInCombat())
                {
                    if (me->GetVictim())
                        break;

                    // An enemy whom he does not fight against must not hold him up
                    StopFighting();
                }

                if (Creature* doomguard = SelectDoomguard())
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

                if (_step + 1u >= WellEscortPath.size())
                {
                    _state = State::Ready;
                    break;
                }

                if (!IsAnyPlayerWithin(me, 60.0f))
                    break;

                ++_step;
                MoveToNextPoint();

                if (!_watersUsed && _step == 5)
                {
                    _watersUsed = true;
                    Talk(SAY_ILLIDAN_WATERS_1);
                    _events.ScheduleEvent(EVENT_WATERS_1, 3s);
                }
                break;
            }
            case State::Ready:
                if (IsEventScheduled(_events, EVENT_START_ENCOUNTER) || !IsAnyPlayerWithin(me, 30.0f))
                    break;
                if (me->GetExactDist2d(WellEscortPath.back()) > 3.0f)
                {
                    if (!me->isMoving())
                        MoveToNextPoint();
                    break;
                }
                me->setActive(false);
                _events.ScheduleEvent(EVENT_START_ENCOUNTER, 5s);
                break;
            default:
                break;
        }
    }

    void StartEncounter()
    {
        Creature* mannoroth = _instance->GetCreature(DATA_MANNOROTH);
        Creature* varothen = _instance->GetCreature(DATA_VAROTHEN);
        if (!mannoroth || !mannoroth->IsAlive() || mannoroth->IsInEvadeMode() || !varothen || !varothen->IsAlive() || varothen->IsInEvadeMode() || !IsAnyPlayerWithin(me, 60.0f))
            return;

        _state = State::Encounter;
        _events.Reset();
        me->RemoveAurasDueToSpell(SPELL_WATERS_OF_ETERNITY);
        Talk(SAY_ILLIDAN_START);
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
    bool _watersUsed;
};

struct npc_well_of_eternity_tyrande : public ScriptedAI
{
    npc_well_of_eternity_tyrande(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _encounterActive(false), _finalPhase(false), _debilitated(false) { }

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
                _finalPhase = false;
                _debilitated = false;
                Talk(SAY_TYRANDE_START);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveIdle();
                me->GetMotionMaster()->MovePoint(0, TyrandeEncounterPosition);
                break;
            case ACTION_VAROTHEN_DIED:
                // The demons approach over land now, she empowers everyone at her side
                Talk(SAY_TYRANDE_BLESSING);
                DoCastSelf(SPELL_BLESSING_OF_ELUNE);
                _events.ScheduleEvent(EVENT_HAND_OF_ELUNE, 40s);
                break;
            case ACTION_FINAL_PHASE:
                _finalPhase = true;
                _events.CancelEvent(EVENT_HAND_OF_ELUNE);
                Talk(SAY_TYRANDE_WRATH);
                DoCastAOE(SPELL_WRATH_OF_ELUNE, true);
                _events.ScheduleEvent(EVENT_EXHAUSTED, 3s);
                break;
            case ACTION_ENCOUNTER_RESET:
            case ACTION_ENCOUNTER_DONE:
                _encounterActive = false;
                _finalPhase = false;
                _events.CancelEvent(EVENT_HAND_OF_ELUNE);
                _events.CancelEvent(EVENT_EXHAUSTED);
                me->InterruptNonMeleeSpells(true);
                me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                me->RemoveAurasDueToSpell(SPELL_HAND_OF_ELUNE);
                me->RemoveAurasDueToSpell(SPELL_DEBILITATING_FLAY);
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->CombatStop(true);
                me->SetFullHealth();
                break;
            default:
                break;
        }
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
                case EVENT_HAND_OF_ELUNE:
                    Talk(SAY_TYRANDE_HAND);
                    me->RemoveAurasDueToSpell(SPELL_BLESSING_OF_ELUNE);
                    DoCastSelf(SPELL_HAND_OF_ELUNE);
                    break;
                case EVENT_EXHAUSTED:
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
        if (_finalPhase)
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
            }
            return;
        }

        _debilitated = false;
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
    bool _finalPhase;
    bool _debilitated;
};

struct npc_well_of_eternity_malfurion : public ScriptedAI
{
    npc_well_of_eternity_malfurion(Creature* creature) : ScriptedAI(creature) { }

    void DoAction(int32 action) override
    {
        // He closes the portal as soon as Mannoroth is not able to maintain it any longer
        if (action == ACTION_FINAL_PHASE)
            me->NearTeleportTo(MalfurionOutroPosition);
        else if (action == ACTION_ENCOUNTER_RESET)
            me->NearTeleportTo(me->GetHomePosition());
    }

    void UpdateAI(uint32 /*diff*/) override { }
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
}

void AddSC_well_of_eternity()
{
    using namespace WellOfEternity;
    RegisterGameObjectAI(go_well_of_eternity_time_transit_device);
    RegisterGameObjectAI(go_well_of_eternity_portal_energy_focus);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_illidan_courtyard);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_illidan);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_tyrande);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_malfurion);
    RegisterWellOfEternityCreatureAI(npc_well_of_eternity_chromie);
    RegisterSpellScript(spell_well_of_eternity_shadowcloak);
    RegisterSpellScript(spell_well_of_eternity_shadowwalk);
}
