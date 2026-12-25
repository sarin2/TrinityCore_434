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
 * Silverpine Forest: the Sepulcher and the Ruins of Gilneas, quests 27180 to 27438
 */

#include "ScriptMgr.h"
#include "Containers.h"
#include "EventMap.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace SilverpineForestSepulcher
{
enum Quests
{
    QUEST_HONOR_THE_DEAD                    = 27180,
    QUEST_NOWHERE_TO_RUN                    = 27195,
    QUEST_HAIR_OF_THE_DOG                   = 27226,
    QUEST_TO_FORSAKEN_FORWARD_COMMAND       = 27290,
    QUEST_WHAT_TOMORROW_BRINGS              = 27401,
    QUEST_A_MAN_NAMED_GODFREY               = 27406,
    QUEST_RESISTANCE_IS_FUTILE              = 27423,
    QUEST_THE_GREAT_ESCAPE                  = 27438
};

enum SharedSpells
{
    SPELL_PARACHUTE                         = 45472,
    SPELL_GILNEAS_SUMMON_MASTER_AURA        = 84943
};

static bool IsOnQuest(Player const* player, uint32 questId)
{
    return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

/*######
## Quest 27180 Honor the Dead
######*/

enum HonorTheDead
{
    ITEM_FORSAKEN_INSIGNIA                  = 60862
};

// 84379 - Collect Forsaken Insignia
class spell_silverpine_collect_insignia : public SpellScript
{
    // The core only opens the pockets of enemies
    void HandleCollect(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster()->ToPlayer();
        Creature* corpse = GetHitCreature();
        if (!player || !corpse || !player->HasQuestForItem(ITEM_FORSAKEN_INSIGNIA))
            return;

        if (player->AddItem(ITEM_FORSAKEN_INSIGNIA, 1))
            corpse->DespawnOrUnsummon(500ms, 30s);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_silverpine_collect_insignia::HandleCollect, EFFECT_0, SPELL_EFFECT_PICKPOCKET);
    }
};

/*######
## Quest 27195 Nowhere to Run
## The escort belongs to one player, Forteski in front of the mine is only seen by players who do not have the quest
######*/

enum NowhereToRun
{
    NPC_MASTER_FORTESKI                     = 45228,
    NPC_PACKLEADER_IVAR_BLOODFANG           = 45236,
    NPC_FORSAKEN_TROOPER_1                  = 45240,

    SPELL_EXPLOSION                         = 64079,

    SAY_FORTESKI_READY                      = 0,
    SAY_FORTESKI_ONWARD                     = 1,
    SAY_FORTESKI_WHAT_IS_THIS               = 2,
    SAY_FORTESKI_BOMB                       = 3,
    SAY_FORTESKI_LAST_WORDS                 = 4,
    SAY_IVAR_YOUR_DOOM                      = 0,

    POINT_EXPLOSIVES                        = 1,

    ACTION_CANCEL_ESCORT                    = 1,

    EVENT_FORTESKI_ONWARD                   = 1,
    EVENT_FORTESKI_MOVE,
    EVENT_FORTESKI_WHAT_IS_THIS,
    EVENT_IVAR_APPEARS,
    EVENT_FORTESKI_BOMB,
    EVENT_FORTESKI_LAST_WORDS,
    EVENT_EXPLOSION,
    EVENT_CHECK_PLAYER,

    TROOPER_COUNT                           = 4,
    MAX_SECONDS_AWAY                        = 15
};

// The explosives are the bomb wagons and the dynamite which stand there already
static Position const ExplosivesPosition = { 403.0f, 1013.0f, 109.0f, 4.7f };
static Position const IvarPosition = { 409.5f, 1006.0f, 107.9f, 2.4f };

struct npc_silverpine_master_forteski : public ScriptedAI
{
    npc_silverpine_master_forteski(Creature* creature) : ScriptedAI(creature), _summons(creature), _secondsAway(0), _finished(false) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();

        // He is a vehicle in the client data, his free seat would hide the quests behind a spell click
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_NOWHERE_TO_RUN)
            player->SummonCreature(NPC_MASTER_FORTESKI, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 300000, 0, player->GetGUID());
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();

        // an escort which the player left behind does not end by itself while nobody is near it
        std::vector<Creature*> others;
        me->GetCreatureListWithEntryInGrid(others, NPC_MASTER_FORTESKI, 200.0f);
        for (Creature* other : others)
            if (other != me && other->IsAlive() && other->IsAIEnabled())
                if (TempSummon* summon = other->ToTempSummon())
                    if (summon->GetSummonerGUID() == _playerGUID)
                        other->AI()->DoAction(ACTION_CANCEL_ESCORT);

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);

        for (uint8 i = 0; i < TROOPER_COUNT; ++i)
            if (Creature* trooper = player->SummonCreature(NPC_FORSAKEN_TROOPER_1 + i, me->GetNearPosition(3.0f + i / 2 * 2.0f, i % 2 ? 2.4f : -2.4f), TEMPSUMMON_TIMED_DESPAWN, 300000, 0, _playerGUID))
            {
                trooper->SetReactState(REACT_PASSIVE);
                trooper->SetImmuneToAll(true);
                trooper->GetMotionMaster()->MoveFollow(me, 3.0f + i / 2 * 2.0f, i % 2 ? 2.4f : -2.4f);
                _summons.Summon(trooper);
            }

        me->SetFacingToObject(player);
        Talk(SAY_FORTESKI_READY, player);
        _events.ScheduleEvent(EVENT_FORTESKI_ONWARD, 4s);
        _events.ScheduleEvent(EVENT_FORTESKI_MOVE, 6s);
        _events.ScheduleEvent(EVENT_CHECK_PLAYER, 1s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_EXPLOSIVES)
            _events.ScheduleEvent(EVENT_FORTESKI_WHAT_IS_THIS, 1s);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_CANCEL_ESCORT)
            CancelEscort();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);

            switch (eventId)
            {
                case EVENT_CHECK_PLAYER:
                    if (!CheckPlayer(player))
                        return;
                    _events.Repeat(1s);
                    break;
                case EVENT_FORTESKI_ONWARD:
                    Talk(SAY_FORTESKI_ONWARD, player);
                    break;
                case EVENT_FORTESKI_MOVE:
                    me->GetMotionMaster()->MovePoint(POINT_EXPLOSIVES, ExplosivesPosition);
                    break;
                case EVENT_FORTESKI_WHAT_IS_THIS:
                    Talk(SAY_FORTESKI_WHAT_IS_THIS, player);
                    _events.ScheduleEvent(EVENT_IVAR_APPEARS, 3s);
                    break;
                case EVENT_IVAR_APPEARS:
                    if (player)
                        if (Creature* ivar = player->SummonCreature(NPC_PACKLEADER_IVAR_BLOODFANG, IvarPosition, TEMPSUMMON_TIMED_DESPAWN, 9000, 0, _playerGUID))
                        {
                            ivar->SetReactState(REACT_PASSIVE);
                            ivar->AI()->Talk(SAY_IVAR_YOUR_DOOM, player);
                            _summons.Summon(ivar);
                        }
                    _events.ScheduleEvent(EVENT_FORTESKI_BOMB, 3s);
                    break;
                case EVENT_FORTESKI_BOMB:
                    Talk(SAY_FORTESKI_BOMB, player);
                    _events.ScheduleEvent(EVENT_FORTESKI_LAST_WORDS, 3s);
                    break;
                case EVENT_FORTESKI_LAST_WORDS:
                    Talk(SAY_FORTESKI_LAST_WORDS, player);
                    if (player)
                        player->AreaExploredOrEventHappens(QUEST_NOWHERE_TO_RUN);
                    _finished = true;
                    _events.ScheduleEvent(EVENT_EXPLOSION, 5s);
                    break;
                case EVENT_EXPLOSION:
                    me->CastSpell(me, SPELL_EXPLOSION, true);
                    for (ObjectGuid const& guid : _summons)
                        if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                        {
                            if (summon->GetEntry() == NPC_PACKLEADER_IVAR_BLOODFANG)
                                summon->DespawnOrUnsummon();
                            else
                            {
                                summon->CastSpell(summon, SPELL_EXPLOSION, true);
                                summon->KillSelf();
                                summon->DespawnOrUnsummon(20s);
                            }
                        }
                    me->KillSelf();
                    me->DespawnOrUnsummon(20s);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // False if the event is over. A player who left Forteski alone or died fails and can ask him again after the quest was abandoned
    bool CheckPlayer(Player* player)
    {
        if (_finished)
            return true;

        if (player && IsOnQuest(player, QUEST_NOWHERE_TO_RUN))
        {
            if (player->IsAlive() && me->IsWithinDist(player, 60.0f))
            {
                _secondsAway = 0;
                return true;
            }

            if (player->IsAlive() && ++_secondsAway < MAX_SECONDS_AWAY)
                return true;

            player->FailQuest(QUEST_NOWHERE_TO_RUN);
        }

        CancelEscort();
        return false;
    }

    void CancelEscort()
    {
        _events.Reset();
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _playerGUID;
    uint8 _secondsAway;
    bool _finished;
};

/*######
## Quest 27226 Hair of the Dog
######*/

enum HairOfTheDog
{
    NPC_ORC_SEA_DOG                         = 45196,

    SPELL_MORTALLY_WOUNDED                  = 84511,

    SAY_SEA_DOG_ROUSED                      = 0
};

// 84514 - Volatile Ale
class spell_silverpine_volatile_ale : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_ORC_SEA_DOG || !target->HasAura(SPELL_MORTALLY_WOUNDED))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_silverpine_volatile_ale::CheckTarget);
    }
};

class spell_silverpine_volatile_ale_AuraScript : public AuraScript
{
    void HandleRouse(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Unit* caster = GetCaster();
        Creature* seaDog = GetTarget()->ToCreature();
        if (!caster || !caster->IsPlayer() || !seaDog || !seaDog->HasAura(SPELL_MORTALLY_WOUNDED))
            return;

        caster->ToPlayer()->KilledMonsterCredit(NPC_ORC_SEA_DOG, seaDog->GetGUID());

        seaDog->RemoveAurasDueToSpell(SPELL_MORTALLY_WOUNDED);
        seaDog->SetFacingToObject(caster);
        if (seaDog->IsAIEnabled())
            seaDog->AI()->Talk(SAY_SEA_DOG_ROUSED, caster);
        seaDog->DespawnOrUnsummon(6s, 45s);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_silverpine_volatile_ale_AuraScript::HandleRouse, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

/*######
## Quest 27232 The Waters Run Red...
## The worgen swim through Lordamere Lake to the cannons, players who are not on the quest do not see them
######*/

enum TheWatersRunRed
{
    POINT_WATER                             = 1,
    POINT_SHORE,
    POINT_INLAND,

    EVENT_SWIM                              = 1,
    EVENT_JUMP,
    EVENT_ATTACK
};

static Position const WaterPositions[] =
{
    { 711.0f, 923.0f, 32.9f }, { 721.0f, 931.0f, 32.9f }, { 731.0f, 936.0f, 32.9f }
};

static Position const ShorePositions[] =
{
    { 722.0f, 951.0f, 34.8f }, { 726.0f, 951.0f, 34.8f }, { 730.0f, 953.0f, 34.8f }
};

struct npc_silverpine_hillsbrad_worgen_swimmer : public ScriptedAI
{
    npc_silverpine_hillsbrad_worgen_swimmer(Creature* creature) : ScriptedAI(creature), _path(0), _ashore(false) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();

        _ashore = false;
        _path = urand(0, std::size(WaterPositions) - 1);
        me->SetReactState(REACT_PASSIVE);
        _events.Reset();
        _events.ScheduleEvent(EVENT_SWIM, 500ms, 4s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        if (pointId == POINT_WATER)
            _events.ScheduleEvent(EVENT_JUMP, 1ms);
        else if (pointId == POINT_SHORE)
            _events.ScheduleEvent(EVENT_ATTACK, 500ms);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // makes room for the next one
        _events.Reset();
        me->DespawnOrUnsummon(5s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->DespawnOrUnsummon(1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SWIM:
                    me->GetMotionMaster()->MovePoint(POINT_WATER, WaterPositions[_path]);
                    break;
                case EVENT_JUMP:
                    me->GetMotionMaster()->MoveJump(ShorePositions[_path], 12.0f, 10.0f, POINT_SHORE);
                    break;
                case EVENT_ATTACK:
                {
                    _ashore = true;
                    me->SetReactState(REACT_AGGRESSIVE);
                    Player* player = me->SelectNearestPlayer(20.0f);
                    if (player && !player->GetVehicle() && me->IsValidAttackTarget(player))
                        AttackStart(player);
                    else
                        me->DespawnOrUnsummon(3s);
                    break;
                }
                default:
                    break;
            }
        }

        if (_ashore && UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    uint32 _path;
    bool _ashore;
};

struct npc_silverpine_horde_cannon : public ScriptedAI
{
    npc_silverpine_horde_cannon(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    // The gunner charms the cannon, the script stays in charge
    void OnCharmed(bool /*isNew*/) override { }

    // The worgen are in a story phase, the cannonballs have to reach them
    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
            PhasingHandler::InheritPhaseShift(me, passenger);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

/*######
## Quest 27290 To Forsaken Forward Command
## Quest 27438 The Great Escape
######*/

enum ValkyrFlights
{
    NPC_COMMANDER_BELMONT_FAREWELL          = 45557,

    SAY_ARTHURA_WHAT_ABOUT_YOU              = 0,
    SAY_ARTHURA_FAREWELL                    = 1,
    SAY_ARTHURA_HANG_ON                     = 2,
    SAY_BELMONT_LOST_OUR_SCENT              = 0,
    SAY_BELMONT_BACK_BEFORE_YOU             = 1,
    SAY_BELMONT_MOVE_OUT                    = 2,

    POINT_FLIGHT_END                        = 1,

    EVENT_TAKE_OFF                          = 1,
    EVENT_ARTHURA_WHAT_ABOUT_YOU,
    EVENT_BELMONT_LOST_OUR_SCENT,
    EVENT_BELMONT_BACK_BEFORE_YOU,
    EVENT_BELMONT_MOVE_OUT,
    EVENT_ARTHURA_FAREWELL,
    EVENT_ARTHURA_HANG_ON
};

// From the Sepulcher over the forest and the Greymane Wall
static Position const ForwardCommandPath[] =
{
    { 505.0f, 1574.0f, 134.0f }, { 480.0f, 1580.0f, 155.0f }, { 420.0f, 1600.0f, 185.0f }, { 300.0f, 1620.0f, 225.0f }, { 170.0f, 1612.0f, 240.0f }, { 20.0f, 1600.0f, 248.0f },
    { -120.0f, 1585.0f, 228.0f }, { -250.0f, 1580.0f, 190.0f }, { -450.0f, 1590.0f, 175.0f }, { -650.0f, 1615.0f, 180.0f }, { -790.0f, 1628.0f, 180.0f }, { -850.0f, 1633.0f, 130.0f },
    { -895.0f, 1636.0f, 88.0f }, { -920.0f, 1637.0f, 69.5f }
};

// From Tempest's Reach along the coast road, over the Forward Command and the Greymane Wall
static Position const GreatEscapePath[] =
{
    { -2121.0f, 932.0f, 6.0f }, { -2126.0f, 922.0f, 25.0f }, { -2118.0f, 912.0f, 55.0f }, { -2100.0f, 925.0f, 85.0f }, { -2050.0f, 960.0f, 115.0f }, { -1950.0f, 1000.0f, 135.0f },
    { -1750.0f, 1100.0f, 120.0f }, { -1550.0f, 1230.0f, 95.0f }, { -1400.0f, 1340.0f, 100.0f }, { -1250.0f, 1455.0f, 88.0f }, { -1100.0f, 1560.0f, 88.0f }, { -1000.0f, 1615.0f, 100.0f },
    { -930.0f, 1632.0f, 120.0f }, { -870.0f, 1632.0f, 155.0f }, { -800.0f, 1628.0f, 190.0f }, { -740.0f, 1605.0f, 180.0f }, { -650.0f, 1530.0f, 130.0f }, { -450.0f, 1400.0f, 95.0f },
    { -300.0f, 1320.0f, 72.0f }, { -210.0f, 1285.0f, 53.0f }, { -183.0f, 1276.0f, 47.0f }
};

static Position const ForwardCommandLanding = { -920.0f, 1637.0f, 68.5f, 3.6f };
static Position const ForsakenFrontLanding = { -183.0f, 1276.0f, 46.3f, 1.8f };

struct npc_silverpine_arthura_flight : public ScriptedAI
{
    npc_silverpine_arthura_flight(Creature* creature) : ScriptedAI(creature), _arrived(false) { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (!apply)
        {
            _events.Reset();
            if (!_arrived)
                player->CastSpell(player, SPELL_PARACHUTE, true);
            me->DespawnOrUnsummon(3s);
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        ScheduleDeparture();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_FLIGHT_END)
            return;

        _arrived = true;
        Arrive(ObjectAccessor::GetPlayer(*me, _playerGUID));
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
            HandleFlightEvent(eventId, ObjectAccessor::GetPlayer(*me, _playerGUID));
    }

protected:
    virtual void ScheduleDeparture() = 0;
    virtual void HandleFlightEvent(uint32 eventId, Player* player) = 0;
    virtual void Arrive(Player* player) = 0;

    EventMap _events;
    ObjectGuid _playerGUID;
    bool _arrived;
};

struct npc_silverpine_arthura_to_gilneas : public npc_silverpine_arthura_flight
{
    npc_silverpine_arthura_to_gilneas(Creature* creature) : npc_silverpine_arthura_flight(creature) { }

    void ScheduleDeparture() override
    {
        _events.ScheduleEvent(EVENT_TAKE_OFF, 2s);
    }

    void HandleFlightEvent(uint32 eventId, Player* /*player*/) override
    {
        if (eventId == EVENT_TAKE_OFF)
            me->GetMotionMaster()->MoveSmoothPath(POINT_FLIGHT_END, ForwardCommandPath, std::size(ForwardCommandPath), false, true, 30.0f);
    }

    void Arrive(Player* player) override
    {
        if (player)
            player->ExitVehicle(&ForwardCommandLanding);
    }
};

struct npc_silverpine_arthura_great_escape : public npc_silverpine_arthura_flight
{
    npc_silverpine_arthura_great_escape(Creature* creature) : npc_silverpine_arthura_flight(creature) { }

    void ScheduleDeparture() override
    {
        _events.ScheduleEvent(EVENT_ARTHURA_WHAT_ABOUT_YOU, 2s);
    }

    void HandleFlightEvent(uint32 eventId, Player* player) override
    {
        switch (eventId)
        {
            case EVENT_ARTHURA_WHAT_ABOUT_YOU:
                Talk(SAY_ARTHURA_WHAT_ABOUT_YOU, player);
                _events.ScheduleEvent(EVENT_BELMONT_LOST_OUR_SCENT, 3s);
                break;
            case EVENT_BELMONT_LOST_OUR_SCENT:
                BelmontTalk(SAY_BELMONT_LOST_OUR_SCENT, player);
                _events.ScheduleEvent(EVENT_BELMONT_BACK_BEFORE_YOU, 5s);
                break;
            case EVENT_BELMONT_BACK_BEFORE_YOU:
                BelmontTalk(SAY_BELMONT_BACK_BEFORE_YOU, player);
                _events.ScheduleEvent(EVENT_BELMONT_MOVE_OUT, 5s);
                break;
            case EVENT_BELMONT_MOVE_OUT:
                BelmontTalk(SAY_BELMONT_MOVE_OUT, player);
                _events.ScheduleEvent(EVENT_ARTHURA_FAREWELL, 3s);
                break;
            case EVENT_ARTHURA_FAREWELL:
                Talk(SAY_ARTHURA_FAREWELL, player);
                _events.ScheduleEvent(EVENT_TAKE_OFF, 2s);
                break;
            case EVENT_TAKE_OFF:
                me->GetMotionMaster()->MoveSmoothPath(POINT_FLIGHT_END, GreatEscapePath, std::size(GreatEscapePath), false, true, 32.0f);
                if (Creature* belmont = GetBelmont())
                    belmont->DespawnOrUnsummon(5s);
                _events.ScheduleEvent(EVENT_ARTHURA_HANG_ON, 5s);
                break;
            case EVENT_ARTHURA_HANG_ON:
                Talk(SAY_ARTHURA_HANG_ON, player);
                break;
            default:
                break;
        }
    }

    void Arrive(Player* player) override
    {
        if (!player)
            return;

        // spell 85091 gives this credit to the owner of the caster, but a ride has no owner in the core
        player->AreaExploredOrEventHappens(QUEST_THE_GREAT_ESCAPE);
        player->ExitVehicle(&ForsakenFrontLanding);
    }

private:
    Creature* GetBelmont() const
    {
        std::vector<Creature*> belmonts;
        me->GetCreatureListWithEntryInGrid(belmonts, NPC_COMMANDER_BELMONT_FAREWELL, 30.0f);
        for (Creature* belmont : belmonts)
            if (TempSummon* summon = belmont->ToTempSummon())
                if (summon->GetSummonerGUID() == _playerGUID)
                    return belmont;

        return nullptr;
    }

    void BelmontTalk(uint8 textId, Player* player)
    {
        if (Creature* belmont = GetBelmont())
            belmont->AI()->Talk(textId, player);
    }
};

// A player who left the game on the back of Arthura or during the escort appears again where he was
class player_silverpine_forest_sepulcher : public PlayerScript
{
public:
    player_silverpine_forest_sepulcher() : PlayerScript("player_silverpine_forest_sepulcher") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        if (player->GetMapId() != 0 || player->GetVehicle())
            return;

        if (IsOnQuest(player, QUEST_NOWHERE_TO_RUN))
            player->FailQuest(QUEST_NOWHERE_TO_RUN);

        // the companions of the last session are gone
        if (player->HasAura(SPELL_GILNEAS_SUMMON_MASTER_AURA))
        {
            player->RemoveAurasDueToSpell(SPELL_GILNEAS_SUMMON_MASTER_AURA);
            if (IsOnQuest(player, QUEST_A_MAN_NAMED_GODFREY))
                player->CastSpell(player, SPELL_GILNEAS_SUMMON_MASTER_AURA, true);
        }

        if (IsOnQuest(player, QUEST_THE_GREAT_ESCAPE))
        {
            player->NearTeleportTo(ForsakenFrontLanding);
            player->AreaExploredOrEventHappens(QUEST_THE_GREAT_ESCAPE);
        }
        else if (player->GetQuestStatus(QUEST_TO_FORSAKEN_FORWARD_COMMAND) == QUEST_STATUS_COMPLETE)
        {
            float ground = player->GetMap()->GetHeight(player->GetPhaseShift(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), true, 300.0f);
            if (player->GetPositionZ() - ground > 15.0f)
                player->NearTeleportTo(ForwardCommandLanding);
        }
    }
};

/*######
## Quest 27401 What Tomorrow Brings
######*/

enum WhatTomorrowBrings
{
    NPC_GILNEAS_CAMERA_TARGET               = 45430
};

// 84936 - Summon Gilneas Camera
class spell_silverpine_gilneas_telescope : public SpellScript
{
    // The camera and the ships in the harbor are not shown, a look through the telescope is enough
    void HandleScout(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        if (Player* player = GetHitPlayer())
            if (IsOnQuest(player, QUEST_WHAT_TOMORROW_BRINGS))
                player->KilledMonsterCredit(NPC_GILNEAS_CAMERA_TARGET);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_silverpine_gilneas_telescope::HandleScout, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

/*######
## Quest 27406 A Man Named Godfrey
## Quest 27423 Resistance is Futile
######*/

enum AManNamedGodfrey
{
    NPC_ARTHURA_COMPANION                   = 45473,
    NPC_BELMONT_COMPANION                   = 45474,

    SPELL_SUMMON_ARTHURA                    = 84941,
    SPELL_SUMMON_BELMONT                    = 84944,

    SAY_ARTHURA_ON_THE_WAY                  = 0,
    SAY_BELMONT_ON_THE_WAY                  = 20,
    EMOTE_BELMONT_WOLFSBANE_OIL             = 21
};

struct npc_silverpine_gilneas_companion : public ScriptedAI
{
    npc_silverpine_gilneas_companion(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner->IsPlayer())
            return;

        // other players see their own companions only
        _playerGUID = summoner->GetGUID();
        me->SetPrivateObjectOwner(_playerGUID);
        me->SetReactState(REACT_DEFENSIVE);
        if (me->GetEntry() == NPC_ARTHURA_COMPANION)
        {
            me->SetReactState(REACT_PASSIVE);
            me->SetCanFly(true);
            me->SetDisableGravity(true);
        }
        else
            Talk(EMOTE_BELMONT_WOLFSBANE_OIL);

        FollowPlayer();
    }

    void OwnerAttackedBy(Unit* attacker) override
    {
        AssistPlayer(attacker);
    }

    void OwnerAttacked(Unit* target) override
    {
        AssistPlayer(target);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_playerGUID.IsEmpty())
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        me->CombatStop(true);
        me->SetFullHealth();
        FollowPlayer();
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void AssistPlayer(Unit* enemy)
    {
        if (!_playerGUID.IsEmpty() && me->GetEntry() == NPC_BELMONT_COMPANION && enemy && !me->GetVictim() && me->IsValidAttackTarget(enemy))
            AttackStart(enemy);
    }

    void FollowPlayer()
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            me->GetMotionMaster()->MoveFollow(player, me->GetEntry() == NPC_BELMONT_COMPANION ? 2.0f : 4.0f, me->GetEntry() == NPC_BELMONT_COMPANION ? 1.2f : -1.8f);
    }

    ObjectGuid _playerGUID;
};

// 84943 - Gilneas Summon Master Aura
class spell_silverpine_gilneas_companions : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // the player script takes care of an aura that is loaded with the character
        Unit* player = GetTarget();
        if (!player->IsInWorld())
            return;

        DespawnCompanions(player);
        player->CastSpell(player, SPELL_SUMMON_BELMONT, true);
        player->CastSpell(player, SPELL_SUMMON_ARTHURA, true);
    }

    // One of them says something every minute
    void HandleDialog(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        Unit* player = GetTarget();
        std::vector<Unit*> companions = GetCompanions(player);

        // killed or left behind
        bool complete = companions.size() == 2;
        for (Unit* companion : companions)
            if (!companion->IsAlive() || !companion->IsWithinDist(player, 60.0f))
                complete = false;

        if (!complete)
        {
            if (!player->IsAlive() || player->IsInCombat())
                return;

            DespawnCompanions(player);
            player->CastSpell(player, SPELL_SUMMON_BELMONT, true);
            player->CastSpell(player, SPELL_SUMMON_ARTHURA, true);
            companions = GetCompanions(player);
        }

        bool arthura = roll_chance_i(50);
        for (Unit* companion : companions)
            if (companion->GetEntry() == uint32(arthura ? NPC_ARTHURA_COMPANION : NPC_BELMONT_COMPANION) && !companion->IsInCombat())
                companion->ToCreature()->AI()->Talk(arthura ? SAY_ARTHURA_ON_THE_WAY : SAY_BELMONT_ON_THE_WAY, player);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        DespawnCompanions(GetTarget());
        GetTarget()->RemoveAurasDueToSpell(SPELL_SUMMON_BELMONT);
        GetTarget()->RemoveAurasDueToSpell(SPELL_SUMMON_ARTHURA);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_silverpine_gilneas_companions::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_silverpine_gilneas_companions::HandleDialog, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove.Register(&spell_silverpine_gilneas_companions::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

private:
    static std::vector<Unit*> GetCompanions(Unit const* player)
    {
        std::vector<Unit*> companions;
        for (Unit* controlled : player->m_Controlled)
            if (controlled->GetEntry() == NPC_BELMONT_COMPANION || controlled->GetEntry() == NPC_ARTHURA_COMPANION)
                companions.push_back(controlled);

        return companions;
    }

    static void DespawnCompanions(Unit const* player)
    {
        for (Unit* companion : GetCompanions(player))
            companion->ToCreature()->DespawnOrUnsummon();
    }
};

// 6257, 6258, 6259 - the road from Emberstone Village to Tempest's Reach
class at_silverpine_gilneas_resistance : public AreaTriggerScript
{
public:
    at_silverpine_gilneas_resistance() : AreaTriggerScript("at_silverpine_gilneas_resistance") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
    {
        if (!player->IsAlive() || !IsOnQuest(player, QUEST_A_MAN_NAMED_GODFREY) || player->GetQuestStatus(QUEST_RESISTANCE_IS_FUTILE) != QUEST_STATUS_NONE)
            return false;

        // The Forsaken communication device plays the message of Lorna Crowley, the quest is accepted automatically
        Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_RESISTANCE_IS_FUTILE);
        if (quest && player->CanTakeQuest(quest, false) && player->CanAddQuest(quest, true))
        {
            player->AddQuestAndCheckCompletion(quest, nullptr);
            player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, player->GetGUID(), true, true);
        }

        return false;
    }
};
}

void AddSC_silverpine_forest_sepulcher()
{
    using namespace SilverpineForestSepulcher;

    RegisterSpellScript(spell_silverpine_collect_insignia);
    RegisterCreatureAI(npc_silverpine_master_forteski);
    RegisterSpellAndAuraScriptPairWithArgs(spell_silverpine_volatile_ale, spell_silverpine_volatile_ale_AuraScript, "spell_silverpine_volatile_ale");
    RegisterCreatureAI(npc_silverpine_hillsbrad_worgen_swimmer);
    RegisterCreatureAI(npc_silverpine_horde_cannon);
    RegisterCreatureAI(npc_silverpine_arthura_to_gilneas);
    RegisterCreatureAI(npc_silverpine_arthura_great_escape);
    new player_silverpine_forest_sepulcher();
    RegisterSpellScript(spell_silverpine_gilneas_telescope);
    RegisterCreatureAI(npc_silverpine_gilneas_companion);
    RegisterSpellScript(spell_silverpine_gilneas_companions);
    new at_silverpine_gilneas_resistance();
}
