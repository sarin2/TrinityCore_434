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
 * Silverpine Forest: Forsaken High Command, Forsaken Rear Guard and Fenris Isle, up to the ride to the Sepulcher.
 * Spawns, phases and texts are in the database. Timers, walking paths, the flight path of the bat and the route of
 * the ride are estimates, no recording of the original exists here.
 */

#include "ScriptMgr.h"
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraDefines.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <array>

namespace SilverpineForestHighCommand
{
enum SharedData
{
    QUEST_THE_WARCHIEF_COMETH               = 26965,
    QUEST_ITERATING_UPON_SUCCESS            = 26998,
    QUEST_WAITING_TO_EXSANGUINATE           = 27045,
    QUEST_STEEL_THUNDER                     = 27069,
    QUEST_LOST_IN_THE_DARKNESS              = 27093,
    QUEST_RISE_FORSAKEN                     = 27097,
    QUEST_LORDAERON                         = 27098,
    QUEST_NO_ESCAPE                         = 27099,

    SPELL_SUMMON_DEATHSTALKER_YORICK        = 83751,
    SPELL_SUMMON_ORC_SEA_PUP                = 83839,
    SPELL_SUMMON_AGATHA                     = 83982,
    SPELL_SUMMON_FORSAKEN_WARHORSE          = 84164
};

static bool HasActiveQuest(Player const* player, uint32 questId)
{
    return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

static Creature* FindSummonOf(Player const* player, uint32 entry, float range)
{
    std::vector<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && (creature->GetOwnerOrCreatorGUID() == player->GetGUID() || creature->GetPrivateObjectOwner() == player->GetGUID()))
            return creature;

    return nullptr;
}

// Keeps a summoned companion with its player, the summon ends with the quest or with the aura of the summoning spell
struct CompanionAI : public ScriptedAI
{
    CompanionAI(Creature* creature, uint32 summonSpellId) : ScriptedAI(creature), _summonSpellId(summonSpellId), _checkTimer(1000), _secondsBehind(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();
        // a companion left behind by a fast rider has to catch up on its own
        me->setActive(true);
        Follow(player);
        CompanionArrived(player);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        if (_checkTimer <= diff)
        {
            _checkTimer = 1000;
            Player* player = GetPlayer();
            if (!player || !IsNeeded(player))
            {
                Leave(player);
                return;
            }

            // cannot keep up or finds no way
            _secondsBehind = me->IsWithinDist(player, 20.0f) ? 0 : _secondsBehind + 1;
            if (_secondsBehind > 4 || !me->IsWithinDist(player, 60.0f))
            {
                _secondsBehind = 0;
                me->CombatStop(true);
                me->NearTeleportTo(player->GetPosition());
                Follow(player);
            }

            CompanionCheck(player);
        }
        else
            _checkTimer -= diff;

        CompanionUpdate(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (Player* player = GetPlayer())
            if (_summonSpellId)
                player->RemoveAurasDueToSpell(_summonSpellId);
    }

protected:
    virtual void CompanionArrived(Player* /*player*/) { }
    virtual void CompanionCheck(Player* /*player*/) { }
    virtual void CompanionUpdate(uint32 /*diff*/) { }
    virtual bool IsNeeded(Player const* player) const = 0;

    Player* GetPlayer() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

    virtual void Follow(Player* player)
    {
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(player, 2.0f, float(M_PI) * 0.75f);
    }

    void Leave(Player* player)
    {
        if (player && _summonSpellId)
            player->RemoveAurasDueToSpell(_summonSpellId);

        me->DespawnOrUnsummon();
    }

    uint32 const _summonSpellId;
    uint32 _checkTimer;
    uint32 _secondsBehind;
    ObjectGuid _playerGUID;
};

/*######
## Quest 26965 The Warchief Cometh
## The visitors are in a phase that only players with the quest are in, so the High Command stays quiet for everybody else
######*/

enum WarchiefCometh
{
    NPC_LADY_SYLVANAS_WINDRUNNER            = 44365,
    NPC_FALLEN_HUMAN_MALE                   = 44592,
    NPC_FALLEN_HUMAN_FEMALE                 = 44593,
    NPC_FORSAKEN_TROOPER_MALE               = 44596,
    NPC_FORSAKEN_TROOPER_FEMALE             = 44606,
    NPC_AGATHA_HIGH_COMMAND                 = 44608,
    NPC_GARROSH_HELLSCREAM                  = 44629,
    NPC_PORTAL_FROM_ORGRIMMAR               = 44630,
    NPC_HELLSCREAMS_ELITE                   = 44636,
    NPC_HIGH_WARLORD_CROMUSH                = 44640,

    SPELL_FALLEN_HUMAN_DEAD                 = 80636,
    SPELL_RAISE_FORSAKEN_DEMONSTRATION      = 83173,

    PHASE_WARCHIEF_VISIT                    = 180,

    EVENT_WARCHIEF_LOOK_FOR_PLAYERS         = 1,
    EVENT_WARCHIEF_LINE,
    EVENT_WARCHIEF_ARRIVES,
    EVENT_WARCHIEF_RAISE,
    EVENT_WARCHIEF_FALLEN_STAND_UP,
    EVENT_WARCHIEF_LEAVES,
    EVENT_WARCHIEF_CLEAN_UP
};

struct WarchiefLine
{
    Milliseconds Time;
    uint32 Speaker;
    uint8 GroupId;
};

static std::array<WarchiefLine, 21> const WarchiefLines =
{ {
    {   1s, NPC_LADY_SYLVANAS_WINDRUNNER, 0 }, {   7s, NPC_LADY_SYLVANAS_WINDRUNNER, 1 }, {  14s, NPC_GARROSH_HELLSCREAM, 0 },
    {  23s, NPC_LADY_SYLVANAS_WINDRUNNER, 2 }, {  27s, NPC_GARROSH_HELLSCREAM, 1 },       {  32s, NPC_LADY_SYLVANAS_WINDRUNNER, 3 },
    {  46s, NPC_LADY_SYLVANAS_WINDRUNNER, 4 }, {  51s, NPC_GARROSH_HELLSCREAM, 2 },       {  54s, NPC_LADY_SYLVANAS_WINDRUNNER, 5 },
    {  60s, NPC_LADY_SYLVANAS_WINDRUNNER, 6 }, {  65s, NPC_LADY_SYLVANAS_WINDRUNNER, 7 }, {  73s, NPC_LADY_SYLVANAS_WINDRUNNER, 8 },
    {  82s, NPC_HIGH_WARLORD_CROMUSH, 0 },     {  86s, NPC_GARROSH_HELLSCREAM, 3 },       {  95s, NPC_LADY_SYLVANAS_WINDRUNNER, 9 },
    { 103s, NPC_GARROSH_HELLSCREAM, 4 },       { 108s, NPC_GARROSH_HELLSCREAM, 5 },       { 113s, NPC_LADY_SYLVANAS_WINDRUNNER, 10 },
    { 119s, NPC_GARROSH_HELLSCREAM, 6 },       { 122s, NPC_GARROSH_HELLSCREAM, 7 },       { 131s, NPC_GARROSH_HELLSCREAM, 8 }
} };

static Position const WarchiefPortalPosition = { 1336.0f, 1058.0f, 53.0f, 6.0f };
static Position const WarchiefMeetingPosition = { 1366.0f, 1046.0f, 53.2f, 5.96f };

struct npc_silverpine_grand_executor_mortuus : public ScriptedAI
{
    npc_silverpine_grand_executor_mortuus(Creature* creature) : ScriptedAI(creature), _summons(creature), _running(false), _nextLine(0) { }

    void JustAppeared() override
    {
        ResetScene();
    }

    void QuestAccept(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_THE_WARCHIEF_COMETH && !_running)
            StartScene();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        PhasingHandler::ResetPhaseShift(summon);
        PhasingHandler::AddPhase(summon, PHASE_WARCHIEF_VISIT, true);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WARCHIEF_LOOK_FOR_PLAYERS:
                    // starts again for everybody who missed the end, stops when nobody is left
                    if (HasAudience(_running ? 100.0f : 40.0f) != _running)
                    {
                        if (_running)
                            ResetScene();
                        else
                            StartScene();
                        return;
                    }
                    _events.Repeat(3s);
                    break;
                case EVENT_WARCHIEF_LINE:
                {
                    WarchiefLine const& line = WarchiefLines[_nextLine];
                    if (Creature* speaker = GetActor(line.Speaker))
                        speaker->AI()->Talk(line.GroupId);
                    if (++_nextLine < WarchiefLines.size())
                        _events.ScheduleEvent(EVENT_WARCHIEF_LINE, WarchiefLines[_nextLine].Time - line.Time);
                    break;
                }
                case EVENT_WARCHIEF_ARRIVES:
                    SummonVisitors();
                    break;
                case EVENT_WARCHIEF_RAISE:
                    if (Creature* agatha = me->FindNearestCreature(NPC_AGATHA_HIGH_COMMAND, 60.0f))
                        agatha->CastSpell(agatha, SPELL_RAISE_FORSAKEN_DEMONSTRATION, true);
                    break;
                case EVENT_WARCHIEF_FALLEN_STAND_UP:
                    RaiseFallen();
                    break;
                case EVENT_WARCHIEF_LEAVES:
                    FinishScene();
                    break;
                case EVENT_WARCHIEF_CLEAN_UP:
                    ResetScene();
                    return;
                default:
                    break;
            }
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void ResetScene()
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_WARCHIEF_LOOK_FOR_PLAYERS, 3s);
        _summons.DespawnAll();
        if (_running)
            LayDownFallen();
        _running = false;
        _nextLine = 0;
    }

    void StartScene()
    {
        _events.Reset();
        _running = true;
        _nextLine = 0;
        _events.ScheduleEvent(EVENT_WARCHIEF_LOOK_FOR_PLAYERS, 3s);
        _events.ScheduleEvent(EVENT_WARCHIEF_LINE, WarchiefLines[0].Time);
        _events.ScheduleEvent(EVENT_WARCHIEF_ARRIVES, 5s);
        _events.ScheduleEvent(EVENT_WARCHIEF_RAISE, 76s);
        _events.ScheduleEvent(EVENT_WARCHIEF_FALLEN_STAND_UP, 79s);
        _events.ScheduleEvent(EVENT_WARCHIEF_LEAVES, 140s);
    }

    bool HasAudience(float range) const
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, range);
        return std::any_of(players.begin(), players.end(), [](Player const* player) { return HasActiveQuest(player, QUEST_THE_WARCHIEF_COMETH); });
    }

    Creature* GetActor(uint32 entry)
    {
        // Sylvanas is in a phase of her own, but everybody who watches the scene sees her
        if (entry == NPC_LADY_SYLVANAS_WINDRUNNER)
        {
            std::vector<Player*> players;
            me->GetPlayerListInGrid(players, 100.0f);
            for (Player const* player : players)
                if (HasActiveQuest(player, QUEST_THE_WARCHIEF_COMETH))
                    if (Creature* sylvanas = player->FindNearestCreature(entry, 120.0f))
                        return sylvanas;

            return nullptr;
        }

        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == entry)
                return ObjectAccessor::GetCreature(*me, guid);

        return nullptr;
    }

    void SummonVisitors()
    {
        me->SummonCreature(NPC_PORTAL_FROM_ORGRIMMAR, WarchiefPortalPosition, TEMPSUMMON_TIMED_DESPAWN, 12000);

        // Garrosh, the High Warlord on his right hand, two guards behind them
        SummonVisitor(NPC_GARROSH_HELLSCREAM, 0.0f, 0.0f);
        SummonVisitor(NPC_HIGH_WARLORD_CROMUSH, -1.5f, -3.0f);
        SummonVisitor(NPC_HELLSCREAMS_ELITE, -4.0f, 2.0f);
        SummonVisitor(NPC_HELLSCREAMS_ELITE, -4.5f, -1.5f);
    }

    void SummonVisitor(uint32 entry, float ahead, float left)
    {
        if (Creature* visitor = me->SummonCreature(entry, WarchiefPortalPosition, TEMPSUMMON_TIMED_DESPAWN, 180000))
        {
            float o = WarchiefMeetingPosition.GetOrientation();
            float x = WarchiefMeetingPosition.GetPositionX() + ahead * std::cos(o) - left * std::sin(o);
            float y = WarchiefMeetingPosition.GetPositionY() + ahead * std::sin(o) + left * std::cos(o);
            visitor->SetWalk(true);
            visitor->GetMotionMaster()->MovePoint(0, x, y, WarchiefMeetingPosition.GetPositionZ());
        }
    }

    std::vector<Creature*> GetFallen() const
    {
        std::vector<Creature*> fallen;
        me->GetCreatureListWithEntryInGrid(fallen, NPC_FALLEN_HUMAN_MALE, 40.0f);
        me->GetCreatureListWithEntryInGrid(fallen, NPC_FALLEN_HUMAN_FEMALE, 40.0f);
        return fallen;
    }

    void RaiseFallen()
    {
        for (Creature* fallen : GetFallen())
        {
            CreatureTemplate const* trooper = sObjectMgr->GetCreatureTemplate(fallen->GetEntry() == NPC_FALLEN_HUMAN_MALE ? NPC_FORSAKEN_TROOPER_MALE : NPC_FORSAKEN_TROOPER_FEMALE);
            if (!trooper)
                continue;

            fallen->RemoveAurasDueToSpell(SPELL_FALLEN_HUMAN_DEAD);
            if (CreatureModel const* model = ObjectMgr::ChooseDisplayId(trooper))
                fallen->SetDisplayId(model->CreatureDisplayID);
            fallen->SetFacingTo(fallen->GetAngle(WarchiefMeetingPosition));
        }
    }

    void LayDownFallen()
    {
        for (Creature* fallen : GetFallen())
            if (!fallen->HasAura(SPELL_FALLEN_HUMAN_DEAD))
                fallen->DespawnOrUnsummon(0ms, 5s);
    }

    void FinishScene()
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);
        for (Player* player : players)
            if (HasActiveQuest(player, QUEST_THE_WARCHIEF_COMETH))
                player->KilledMonsterCredit(NPC_GARROSH_HELLSCREAM);

        // the High Warlord stays behind, his spawn at the High Command takes over
        for (ObjectGuid const& guid : _summons)
            if (Creature* visitor = ObjectAccessor::GetCreature(*me, guid))
            {
                if (visitor->GetEntry() == NPC_HIGH_WARLORD_CROMUSH)
                    visitor->DespawnOrUnsummon(1ms);
                else
                    visitor->GetMotionMaster()->MovePoint(0, WarchiefPortalPosition);
            }

        me->SummonCreature(NPC_PORTAL_FROM_ORGRIMMAR, WarchiefPortalPosition, TEMPSUMMON_TIMED_DESPAWN, 14000);
        _events.Reset();
        _events.ScheduleEvent(EVENT_WARCHIEF_CLEAN_UP, 14s);
    }

    EventMap _events;
    SummonList _summons;
    bool _running;
    uint32 _nextLine;
};

/*######
## Quest 26998 Iterating Upon Success
## The bat flies on its own, the rider only drops the concoction
######*/

enum ForsakenBat
{
    SPELL_BAT_GO_HOME                       = 83594,

    POINT_BAT_ISLES                         = 1,
    POINT_BAT_ROUND,
    POINT_BAT_HOME,

    EVENT_BAT_CHECK_QUEST                   = 1,
    EVENT_BAT_GO_HOME
};

static Position const BatOutPath[] =
{
    { 1423.0f, 1018.0f, 56.0f }, { 1408.0f, 975.0f, 76.0f }, { 1390.0f, 900.0f, 92.0f }, { 1350.0f, 760.0f, 95.0f }, { 1305.0f, 620.0f, 86.0f },
    { 1255.0f, 500.0f, 72.0f }, { 1205.0f, 400.0f, 63.0f }
};

static Position const BatRoundPath[] =
{
    { 1205.0f, 400.0f, 63.0f }, { 1170.0f, 350.0f, 60.0f }, { 1115.0f, 300.0f, 60.0f }, { 1070.0f, 260.0f, 61.0f }, { 1010.0f, 180.0f, 63.0f },
    { 950.0f, 160.0f, 62.0f }, { 880.0f, 105.0f, 60.0f }, { 830.0f, 85.0f, 60.0f }, { 790.0f, 150.0f, 60.0f }, { 745.0f, 205.0f, 60.0f },
    { 740.0f, 275.0f, 60.0f }, { 800.0f, 235.0f, 61.0f }, { 880.0f, 185.0f, 60.0f }, { 960.0f, 200.0f, 62.0f }, { 1045.0f, 240.0f, 62.0f },
    { 1090.0f, 310.0f, 60.0f }, { 1150.0f, 370.0f, 60.0f }, { 1205.0f, 400.0f, 63.0f }
};

static Position const BatHomePath[] =
{
    { 1205.0f, 400.0f, 63.0f }, { 1255.0f, 500.0f, 75.0f }, { 1305.0f, 620.0f, 88.0f }, { 1350.0f, 760.0f, 95.0f }, { 1385.0f, 900.0f, 90.0f },
    { 1405.0f, 975.0f, 74.0f }, { 1418.0f, 1020.0f, 54.5f }
};

struct npc_silverpine_forsaken_bat : public ScriptedAI
{
    npc_silverpine_forsaken_bat(Creature* creature) : ScriptedAI(creature), _leaving(false) { }

    // the rider charms the vehicle, the script stays in charge
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        _events.Reset();
        if (!apply)
        {
            me->DespawnOrUnsummon(2s);
            return;
        }

        _playerGUID = player->GetGUID();
        player->SetClientControl(me, false);
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MoveSmoothPath(POINT_BAT_ISLES, BatOutPath, std::size(BatOutPath), false, true, 26.0f);
        _events.ScheduleEvent(EVENT_BAT_CHECK_QUEST, 5s);
        // the summon lasts five minutes
        _events.ScheduleEvent(EVENT_BAT_GO_HOME, 225s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        if (pointId == POINT_BAT_HOME)
        {
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                player->ExitVehicle();
            me->DespawnOrUnsummon(1s);
        }
        else if (!_leaving)
            me->GetMotionMaster()->MoveSmoothPath(POINT_BAT_ROUND, BatRoundPath, std::size(BatRoundPath), false, true, 17.0f);
    }

    // the spell comes from the rider, its target is the vehicle
    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_BAT_GO_HOME)
            _events.ScheduleEvent(EVENT_BAT_GO_HOME, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BAT_CHECK_QUEST:
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
                    if (!player || !HasActiveQuest(player, QUEST_ITERATING_UPON_SUCCESS))
                        _events.ScheduleEvent(EVENT_BAT_GO_HOME, 3s);
                    else
                        _events.Repeat(2s);
                    break;
                }
                case EVENT_BAT_GO_HOME:
                    if (_leaving)
                        break;
                    _leaving = true;
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveSmoothPath(POINT_BAT_HOME, BatHomePath, std::size(BatHomePath), false, true, 28.0f);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _leaving;
};

/*######
## Quest 27045 Waiting to Exsanguinate
######*/

enum WaitingToExsanguinate
{
    NPC_DEATHSTALKER_RANE_YORICK            = 44882,
    NPC_LORD_DARIUS_CROWLEY                 = 44883,
    NPC_PACKLEADER_IVAR_BLOODFANG           = 44884,

    SPELL_SUMMON_ARMOIRE                    = 83756,
    SPELL_STEALTH                           = 1784,

    SAY_YORICK_NO_TIME                      = 0,
    SAY_YORICK_THIS_WAY                     = 1,
    SAY_YORICK_HIDE                         = 2,
    SAY_YORICK_LAST_WORDS                   = 3,

    POINT_YORICK_UPSTAIRS                   = 1,

    EVENT_YORICK_NO_TIME                    = 1,
    EVENT_YORICK_LEAD,
    EVENT_YORICK_WAIT_FOR_PLAYER,
    EVENT_YORICK_HIDE,
    EVENT_YORICK_ARMOIRE,

    EVENT_COTTAGE_ARRIVAL                   = 1,
    EVENT_COTTAGE_LINE,
    EVENT_COTTAGE_FIND_YORICK,
    EVENT_COTTAGE_KILL_YORICK,
    EVENT_COTTAGE_LEAVE,
    EVENT_COTTAGE_FINISH
};

static Position const YorickUpstairsPosition = { 1311.0f, 1208.0f, 58.5f, 3.2f };
static Position const YorickHidingPosition = { 1314.0f, 1207.0f, 58.5f, 3.0f };
static Position const CrowleyArrivalPosition = { 1300.36f, 1206.64f, 58.49f, 0.0f };   // spell 83752
static Position const BloodfangArrivalPosition = { 1297.2f, 1210.54f, 58.47f, 0.0f };  // spell 83753
static Position const CrowleyTalkPosition = { 1306.0f, 1206.0f, 58.5f, 2.2f };
static Position const BloodfangTalkPosition = { 1304.0f, 1209.0f, 58.5f, 5.3f };

struct npc_silverpine_deathstalker_rane_yorick : public ScriptedAI
{
    npc_silverpine_deathstalker_rane_yorick(Creature* creature) : ScriptedAI(creature), _seconds(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetFacingToObject(summoner);
        _events.ScheduleEvent(EVENT_YORICK_NO_TIME, 1s);
        _events.ScheduleEvent(EVENT_YORICK_LEAD, 5s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_YORICK_UPSTAIRS)
            _events.ScheduleEvent(EVENT_YORICK_WAIT_FOR_PLAYER, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || !HasActiveQuest(player, QUEST_WAITING_TO_EXSANGUINATE))
            {
                me->DespawnOrUnsummon();
                return;
            }

            switch (eventId)
            {
                case EVENT_YORICK_NO_TIME:
                    Talk(SAY_YORICK_NO_TIME, player);
                    break;
                case EVENT_YORICK_LEAD:
                    Talk(SAY_YORICK_THIS_WAY, player);
                    me->GetMotionMaster()->MovePoint(POINT_YORICK_UPSTAIRS, YorickUpstairsPosition);
                    break;
                case EVENT_YORICK_WAIT_FOR_PLAYER:
                    // two minutes for the way upstairs, the outhouse starts it again
                    if (me->IsWithinDist3d(player, 12.0f) && std::abs(me->GetPositionZ() - player->GetPositionZ()) < 3.0f)
                    {
                        Talk(SAY_YORICK_HIDE, player);
                        _events.ScheduleEvent(EVENT_YORICK_HIDE, 2s);
                        _events.ScheduleEvent(EVENT_YORICK_ARMOIRE, 3s);
                    }
                    else if (++_seconds > 120)
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }
                    else
                        _events.Repeat(1s);
                    break;
                case EVENT_YORICK_HIDE:
                    me->GetMotionMaster()->MovePoint(0, YorickHidingPosition);
                    DoCastSelf(SPELL_STEALTH, true);
                    break;
                case EVENT_YORICK_ARMOIRE:
                    player->CastSpell(player, SPELL_SUMMON_ARMOIRE, true);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _seconds;
};

struct CottageLine
{
    uint32 Speaker;
    uint8 GroupId;
    Milliseconds Pause;
};

static std::array<CottageLine, 16> const CottageLines =
{ {
    { NPC_LORD_DARIUS_CROWLEY, 0, 5s },         // Have you given any more thought to my proposal, Ivar?
    { NPC_PACKLEADER_IVAR_BLOODFANG, 0, 6s },
    { NPC_LORD_DARIUS_CROWLEY, 1, 7s },
    { NPC_LORD_DARIUS_CROWLEY, 2, 7s },
    { NPC_PACKLEADER_IVAR_BLOODFANG, 1, 4s },
    { NPC_LORD_DARIUS_CROWLEY, 3, 2s },         // But...
    { NPC_PACKLEADER_IVAR_BLOODFANG, 2, 9s },
    { NPC_LORD_DARIUS_CROWLEY, 4, 4s },
    { NPC_PACKLEADER_IVAR_BLOODFANG, 3, 5s },
    { NPC_PACKLEADER_IVAR_BLOODFANG, 4, 3s },   // sniffs at the air
    { NPC_PACKLEADER_IVAR_BLOODFANG, 5, 8s },
    { NPC_PACKLEADER_IVAR_BLOODFANG, 6, 3s },   // Treacherous little pup!
    { NPC_PACKLEADER_IVAR_BLOODFANG, 7, 4s },
    { NPC_DEATHSTALKER_RANE_YORICK, SAY_YORICK_LAST_WORDS, 5s },
    { NPC_PACKLEADER_IVAR_BLOODFANG, 8, 4s },   // I was hoping you'd say that...
    { NPC_PACKLEADER_IVAR_BLOODFANG, 9, 7s }
} };

static constexpr uint32 COTTAGE_LINE_FOUND = 11;
static constexpr uint32 COTTAGE_LINE_KILL = 14;

struct npc_silverpine_cottage_armoire : public ScriptedAI
{
    npc_silverpine_cottage_armoire(Creature* creature) : ScriptedAI(creature), _summons(creature), _nextLine(0), _finished(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetFacingTo(3.2f);
    }

    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _playerGUID = player->GetGUID();
            _events.Reset();
            _events.ScheduleEvent(EVENT_COTTAGE_ARRIVAL, 3s);
        }
        else
            EndScene(player);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
        summon->SetWalk(true);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_COTTAGE_ARRIVAL:
                    if (Creature* crowley = me->SummonCreature(NPC_LORD_DARIUS_CROWLEY, CrowleyArrivalPosition, TEMPSUMMON_TIMED_DESPAWN, 180000, 0, _playerGUID))
                        crowley->GetMotionMaster()->MovePoint(0, CrowleyTalkPosition);
                    if (Creature* bloodfang = me->SummonCreature(NPC_PACKLEADER_IVAR_BLOODFANG, BloodfangArrivalPosition, TEMPSUMMON_TIMED_DESPAWN, 180000, 0, _playerGUID))
                        bloodfang->GetMotionMaster()->MovePoint(0, BloodfangTalkPosition);
                    _events.ScheduleEvent(EVENT_COTTAGE_LINE, 4s);
                    break;
                case EVENT_COTTAGE_LINE:
                {
                    CottageLine const& line = CottageLines[_nextLine];
                    if (Creature* speaker = GetActor(line.Speaker))
                        speaker->AI()->Talk(line.GroupId);

                    if (_nextLine == COTTAGE_LINE_FOUND)
                        _events.ScheduleEvent(EVENT_COTTAGE_FIND_YORICK, 1ms);
                    else if (_nextLine == COTTAGE_LINE_KILL)
                        _events.ScheduleEvent(EVENT_COTTAGE_KILL_YORICK, 2s);

                    if (++_nextLine < CottageLines.size())
                        _events.ScheduleEvent(EVENT_COTTAGE_LINE, line.Pause);
                    else
                        _events.ScheduleEvent(EVENT_COTTAGE_LEAVE, line.Pause);
                    break;
                }
                case EVENT_COTTAGE_FIND_YORICK:
                    if (Creature* yorick = GetActor(NPC_DEATHSTALKER_RANE_YORICK))
                    {
                        yorick->RemoveAurasDueToSpell(SPELL_STEALTH);
                        if (Creature* bloodfang = GetActor(NPC_PACKLEADER_IVAR_BLOODFANG))
                        {
                            bloodfang->SetWalk(false);
                            bloodfang->GetMotionMaster()->MovePoint(0, yorick->GetNearPosition(1.5f, float(M_PI)));
                            yorick->SetFacingToObject(bloodfang);
                        }
                    }
                    break;
                case EVENT_COTTAGE_KILL_YORICK:
                    if (Creature* yorick = GetActor(NPC_DEATHSTALKER_RANE_YORICK))
                    {
                        if (Creature* bloodfang = GetActor(NPC_PACKLEADER_IVAR_BLOODFANG))
                        {
                            bloodfang->SetFacingToObject(yorick);
                            bloodfang->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_UNARMED);
                        }
                        yorick->KillSelf(false);
                    }
                    break;
                case EVENT_COTTAGE_LEAVE:
                    for (ObjectGuid const& guid : _summons)
                        if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                        {
                            actor->SetWalk(true);
                            actor->GetMotionMaster()->MovePoint(0, BloodfangArrivalPosition);
                        }
                    _events.ScheduleEvent(EVENT_COTTAGE_FINISH, 4s);
                    break;
                case EVENT_COTTAGE_FINISH:
                    _finished = true;
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    {
                        player->KilledMonsterCredit(NPC_DEATHSTALKER_RANE_YORICK);
                        player->ExitVehicle();
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    Creature* GetActor(uint32 entry)
    {
        if (entry == NPC_DEATHSTALKER_RANE_YORICK)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            return player ? FindSummonOf(player, entry, 40.0f) : nullptr;
        }

        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == entry)
                return ObjectAccessor::GetCreature(*me, guid);

        return nullptr;
    }

    // who leaves the armoire too early has to ask at the outhouse again
    void EndScene(Player* player)
    {
        _events.Reset();
        _summons.DespawnAll();
        player->RemoveAurasDueToSpell(SPELL_SUMMON_DEATHSTALKER_YORICK);

        std::vector<Creature*> yoricks;
        me->GetCreatureListWithEntryInGrid(yoricks, NPC_DEATHSTALKER_RANE_YORICK, 40.0f);
        for (Creature* yorick : yoricks)
            if (yorick->GetPrivateObjectOwner() == player->GetGUID() || yorick->GetOwnerOrCreatorGUID() == player->GetGUID())
                yorick->DespawnOrUnsummon(_finished ? 20s : 1ms);

        me->DespawnOrUnsummon(1s);
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _playerGUID;
    uint32 _nextLine;
    bool _finished;
};

/*######
## Quest 27069 Steel Thunder
######*/

enum SteelThunder
{
    NPC_ORC_SEA_PUP                         = 44914,
    NPC_ORC_CRATE                           = 44915,

    SAY_PUP_START                           = 0,
    SAY_PUP_CRATE                           = 1,

    ACTION_PUP_TAKE_CRATE                   = 1
};

struct npc_silverpine_orc_sea_pup : public CompanionAI
{
    npc_silverpine_orc_sea_pup(Creature* creature) : CompanionAI(creature, SPELL_SUMMON_ORC_SEA_PUP) { }

    void DoAction(int32 action) override
    {
        if (action != ACTION_PUP_TAKE_CRATE)
            return;

        Talk(SAY_PUP_CRATE);
        me->HandleEmoteCommand(EMOTE_ONESHOT_KNEEL);
        if (Player* player = GetPlayer())
            player->KilledMonsterCredit(NPC_ORC_CRATE);
    }

protected:
    void CompanionArrived(Player* player) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        Talk(SAY_PUP_START, player);
    }

    bool IsNeeded(Player const* player) const override
    {
        QuestStatus const status = player->GetQuestStatus(QUEST_STEEL_THUNDER);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }
};

struct go_silverpine_sea_dog_crate : public GameObjectAI
{
    go_silverpine_sea_dog_crate(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        if (!HasActiveQuest(player, QUEST_STEEL_THUNDER))
            return true;

        // only the pup carries crates, Admiral Hatchet lends another one
        if (Creature* pup = FindSummonOf(player, NPC_ORC_SEA_PUP, 60.0f))
        {
            pup->AI()->DoAction(ACTION_PUP_TAKE_CRATE);
            me->DespawnOrUnsummon(0ms, 60s);
        }
        return true;
    }
};

/*######
## Quest 27088 It's Only Poisonous if You Ingest It
######*/

enum MutantBushChicken
{
    NPC_FOREST_ETTIN                        = 44367,

    SPELL_CHICKEN_EXPLOSION                 = 83903,

    EVENT_CHICKEN_RUN                       = 1,
    EVENT_CHICKEN_EXPLODE
};

struct npc_silverpine_mutant_bush_chicken : public ScriptedAI
{
    npc_silverpine_mutant_bush_chicken(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_CHICKEN_RUN, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* ettin = me->FindNearestCreature(NPC_FOREST_ETTIN, 60.0f);
            if (!ettin)
            {
                me->DespawnOrUnsummon(3s);
                return;
            }

            switch (eventId)
            {
                case EVENT_CHICKEN_RUN:
                    if (me->IsWithinDist(ettin, 3.0f))
                    {
                        // the ettin grabs the chicken and eats it
                        me->GetMotionMaster()->Clear();
                        me->EnterVehicle(ettin, 0);
                        _events.ScheduleEvent(EVENT_CHICKEN_EXPLODE, 2s);
                    }
                    else
                    {
                        me->GetMotionMaster()->MoveFollow(ettin, 0.5f, 0.0f);
                        _events.Repeat(500ms);
                    }
                    break;
                case EVENT_CHICKEN_EXPLODE:
                    me->CastSpell(ettin, SPELL_CHICKEN_EXPLOSION, true);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
};

// 83903 - Bush Chicken Explosion!
class spell_silverpine_bush_chicken_explosion : public SpellScript
{
    // the area has no radius in the client data, only the ettin that ate the chicken is hit
    void SelectEttin(std::list<WorldObject*>& targets)
    {
        targets.clear();
        if (Creature* ettin = GetCaster()->FindNearestCreature(NPC_FOREST_ETTIN, 10.0f))
            targets.push_back(ettin);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_silverpine_bush_chicken_explosion::SelectEttin, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_silverpine_bush_chicken_explosion::SelectEttin, EFFECT_2, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

/*######
## Quest 27093 Lost in the Darkness
######*/

enum LostInTheDarkness
{
    NPC_ORC_SEA_DOG                         = 44942,

    SPELL_FREE_WEBBED_VICTIM                = 83927,

    SAY_SEA_DOG_FREED                       = 0
};

struct npc_silverpine_webbed_victim : public ScriptedAI
{
    npc_silverpine_webbed_victim(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetControlled(true, UNIT_STATE_ROOT);
    }

    void JustDied(Unit* killer) override
    {
        Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!player || !HasActiveQuest(player, QUEST_LOST_IN_THE_DARKNESS))
            return;

        player->CastSpell(me, SPELL_FREE_WEBBED_VICTIM, true);
        player->KilledMonsterCredit(NPC_ORC_SEA_DOG);
        me->DespawnOrUnsummon(3s);
    }

    void AttackStart(Unit* /*target*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

struct npc_silverpine_orc_sea_dog : public CompanionAI
{
    npc_silverpine_orc_sea_dog(Creature* creature) : CompanionAI(creature, 0) { }

protected:
    void CompanionArrived(Player* player) override
    {
        Talk(SAY_SEA_DOG_FREED, player);
    }

    bool IsNeeded(Player const* player) const override
    {
        QuestStatus const status = player->GetQuestStatus(QUEST_LOST_IN_THE_DARKNESS);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }
};

/*######
## Quests 27097 Rise, Forsaken and 27099 No Escape
######*/

enum AgathaCompanion
{
    NPC_HILLSBRAD_REFUGEE_MALE              = 44954,
    NPC_HILLSBRAD_REFUGEE_FEMALE            = 44966,
    NPC_AGATHA                              = 44951,
    NPC_RAISED_TROOPER_MALE                 = 44958, // four entries each
    NPC_RAISED_TROOPER_FEMALE               = 44962,
    NPC_CROWLEY_FENRIS                      = 44989,
    NPC_BLOODFANG_FENRIS                    = 44990,
    NPC_PHIN_ODELIC                         = 44993,
    NPC_BARTOLO_GINSETTI                    = 44994,
    NPC_LOREMASTER_DIBBS                    = 44995,
    NPC_MAGISTRATE_HENRY_MALEB              = 44996,
    NPC_CARETAKER_SMITHERS                  = 44997,
    NPC_SOPHIA_ZOWSKI                       = 45002,

    SPELL_RISE_FORSAKEN              = 83993,

    SAY_AGATHA_RAISE                        = 0,
    SAY_AGATHA_IDLE                         = 1,
    SAY_AGATHA_RUN                          = 2,
    SAY_AGATHA_RUN_NOW                      = 3,
    SAY_RAISED_TROOPER                      = 0,

    EVENT_FENRIS_LINE                       = 1,
    EVENT_FENRIS_TRANSFORM,
    EVENT_FENRIS_END
};

struct FenrisActor
{
    uint32 Entry;
    uint32 WorgenBloodSpell;
    Position Pos;
};

// spells 84054 to 84061 and 84094 to 84099
static std::array<FenrisActor, 8> const FenrisActors =
{ {
    { NPC_BLOODFANG_FENRIS,       0,     {  994.53f, 687.74f, 74.90f, 0.05f } },
    { NPC_CROWLEY_FENRIS,         0,     {  994.56f, 691.19f, 74.90f, 6.25f } },
    { NPC_PHIN_ODELIC,            84094, { 1002.52f, 693.03f, 76.19f, 3.4f } },
    { NPC_BARTOLO_GINSETTI,       84095, { 1002.76f, 687.20f, 76.19f, 3.0f } },
    { NPC_LOREMASTER_DIBBS,       84096, { 1002.80f, 684.26f, 76.19f, 2.7f } },
    { NPC_MAGISTRATE_HENRY_MALEB, 84097, { 1000.67f, 689.76f, 76.19f, 3.1f } },
    { NPC_CARETAKER_SMITHERS,     84098, { 1002.70f, 695.78f, 76.19f, 3.7f } },
    { NPC_SOPHIA_ZOWSKI,          84099, { 1004.53f, 688.62f, 76.19f, 3.1f } }
} };

struct FenrisLine
{
    uint32 Speaker;
    uint8 GroupId;
    Milliseconds Pause;
};

static std::array<FenrisLine, 10> const FenrisLines =
{ {
    { NPC_CROWLEY_FENRIS, 0, 5s },
    { NPC_CROWLEY_FENRIS, 1, 3s },
    { NPC_CROWLEY_FENRIS, 2, 3s },
    { NPC_CROWLEY_FENRIS, 3, 7s },
    { NPC_BLOODFANG_FENRIS, 0, 7s },
    { NPC_CROWLEY_FENRIS, 4, 6s },
    { NPC_MAGISTRATE_HENRY_MALEB, 0, 9s },
    { NPC_MAGISTRATE_HENRY_MALEB, 1, 5s },
    { NPC_AGATHA, SAY_AGATHA_RUN, 2s },
    { NPC_AGATHA, SAY_AGATHA_RUN_NOW, 2s }
} };

static constexpr uint32 FENRIS_LINE_VENGEANCE = 7;
static Position const FenrisCommandRoomPosition = { 998.5f, 689.0f, 75.5f };

struct npc_silverpine_agatha : public CompanionAI
{
    npc_silverpine_agatha(Creature* creature) : CompanionAI(creature, SPELL_SUMMON_AGATHA), _actors(creature), _troopers(creature),
        _nextLine(0), _idleTimer(60000), _sceneRunning(false), _sceneDone(false) { }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetPrivateObjectOwner().IsEmpty())
        {
            _troopers.Summon(summon);
            return;
        }

        _actors.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _actors.Despawn(summon);
        _troopers.Despawn(summon);
    }

protected:
    void CompanionArrived(Player* /*player*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->SetDisableGravity(true);
    }

    bool IsNeeded(Player const* player) const override
    {
        return player->HasAura(SPELL_SUMMON_AGATHA);
    }

    void CompanionCheck(Player* player) override
    {
        if (HasActiveQuest(player, QUEST_RISE_FORSAKEN))
            RaiseFallen(player);

        bool const inRoom = player->IsAlive() && player->GetExactDist2d(FenrisCommandRoomPosition) < (_sceneRunning ? 40.0f : 9.0f)
            && std::abs(player->GetPositionZ() - FenrisCommandRoomPosition.GetPositionZ()) < 5.0f;

        if (_sceneRunning && !inRoom)
            StopScene();
        else if (!_sceneRunning && !_sceneDone && inRoom && HasActiveQuest(player, QUEST_NO_ESCAPE))
            StartScene();
    }

    void CompanionUpdate(uint32 diff) override
    {
        if (!_sceneRunning)
        {
            if (_idleTimer <= diff)
            {
                _idleTimer = urand(60000, 90000);
                Talk(SAY_AGATHA_IDLE, GetPlayer());
            }
            else
                _idleTimer -= diff;
        }

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FENRIS_LINE:
                {
                    FenrisLine const& line = FenrisLines[_nextLine];
                    if (Creature* speaker = line.Speaker == NPC_AGATHA ? me : GetActor(line.Speaker))
                        speaker->AI()->Talk(line.GroupId, GetPlayer());
                    if (_nextLine == FENRIS_LINE_VENGEANCE)
                        _events.ScheduleEvent(EVENT_FENRIS_TRANSFORM, 2s);
                    if (++_nextLine < FenrisLines.size())
                        _events.ScheduleEvent(EVENT_FENRIS_LINE, line.Pause);
                    else
                        _events.ScheduleEvent(EVENT_FENRIS_END, line.Pause);
                    break;
                }
                case EVENT_FENRIS_TRANSFORM:
                    for (FenrisActor const& actor : FenrisActors)
                        if (actor.WorgenBloodSpell)
                            if (Creature* human = GetActor(actor.Entry))
                                human->CastSpell(human, actor.WorgenBloodSpell, true);
                    break;
                case EVENT_FENRIS_END:
                    _sceneRunning = false;
                    _sceneDone = true;
                    for (ObjectGuid const& guid : _actors)
                        if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                            actor->DespawnOrUnsummon(4s);
                    if (Player* player = GetPlayer())
                        player->KilledMonsterCredit(NPC_AGATHA);
                    return;
                default:
                    break;
            }
        }
    }

private:
    void RaiseFallen(Player* player)
    {
        std::vector<Creature*> refugees;
        player->GetCreatureListWithEntryInGrid(refugees, NPC_HILLSBRAD_REFUGEE_MALE, 45.0f);
        player->GetCreatureListWithEntryInGrid(refugees, NPC_HILLSBRAD_REFUGEE_FEMALE, 45.0f);
        for (Creature* refugee : refugees)
        {
            if (refugee->IsAlive())
            {
                _raised.erase(refugee->GetGUID());
                continue;
            }

            // what the raised soldiers kill counts for the player as well
            if (!refugee->isTappedBy(player) && (refugee->hasLootRecipient() || !HasTrooperNear(refugee)))
                continue;

            if (!_raised.insert(refugee->GetGUID()).second)
                continue;

            if (roll_chance_i(40))
                Talk(SAY_AGATHA_RAISE, player);
            // triggers the quest credit as well
            me->CastSpell(refugee, SPELL_RISE_FORSAKEN, true);

            // the forces of the queen grow, the new soldier leaves after a while
            uint32 trooperEntry = (refugee->GetEntry() == NPC_HILLSBRAD_REFUGEE_MALE ? NPC_RAISED_TROOPER_MALE : NPC_RAISED_TROOPER_FEMALE) + urand(0, 3);
            if (Creature* trooper = me->SummonCreature(trooperEntry, refugee->GetPosition(), TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 20000))
                trooper->AI()->Talk(SAY_RAISED_TROOPER);
            refugee->DespawnOrUnsummon(4s);
        }
    }

    bool HasTrooperNear(Creature const* refugee) const
    {
        return std::any_of(_troopers.begin(), _troopers.end(), [&](ObjectGuid const& guid)
        {
            Creature const* trooper = ObjectAccessor::GetCreature(*me, guid);
            return trooper && trooper->IsWithinDist(refugee, 10.0f);
        });
    }

    void StartScene()
    {
        _sceneRunning = true;
        _nextLine = 0;
        _events.Reset();
        for (FenrisActor const& actor : FenrisActors)
            me->SummonCreature(actor.Entry, actor.Pos, TEMPSUMMON_TIMED_DESPAWN, 120000, 0, _playerGUID);
        _events.ScheduleEvent(EVENT_FENRIS_LINE, 1s);
    }

    void StopScene()
    {
        _sceneRunning = false;
        _events.Reset();
        _actors.DespawnAll();
    }

    Creature* GetActor(uint32 entry)
    {
        for (ObjectGuid const& guid : _actors)
            if (guid.GetEntry() == entry)
                return ObjectAccessor::GetCreature(*me, guid);

        return nullptr;
    }

    EventMap _events;
    SummonList _actors;
    SummonList _troopers;
    GuidSet _raised;
    uint32 _nextLine;
    uint32 _idleTimer;
    bool _sceneRunning;
    bool _sceneDone;
};

/*######
## Quest 27098 Lordaeron
######*/

enum LordaeronRide
{
    NPC_FORSAKEN_WARHORSE_PLAYER            = 45041,
    NPC_LADY_SYLVANAS_RIDE                  = 45051,
    NPC_AGATHA_RIDE                         = 45054,
    NPC_DASCHLA_RIDE                        = 45055,
    NPC_ARTHURA_RIDE                        = 45056,
    NPC_FORSAKEN_WARHORSE_SYLVANAS          = 45057,

    LORDAERON_LINES                         = 22,

    POINT_LORDAERON_END                     = 1,

    EVENT_LORDAERON_MOUNT                   = 1,
    EVENT_LORDAERON_START,
    EVENT_LORDAERON_FOLLOW,
    EVENT_LORDAERON_LINE
};

static constexpr float LORDAERON_RIDE_SPEED = 8.0f;

static Position const LordaeronRidePath[] =
{
    { 1371.5f, 1048.3f, 53.3f }, { 1358.7f, 1058.0f, 53.1f }, { 1346.0f, 1067.6f, 52.9f }, { 1339.6f, 1072.5f, 53.8f },
    { 1339.4f, 1080.5f, 54.1f }, { 1336.4f, 1087.8f, 52.6f }, { 1330.2f, 1098.1f, 48.6f }, { 1326.1f, 1104.9f, 47.7f },
    { 1316.9f, 1112.7f, 48.4f }, { 1304.8f, 1123.2f, 50.9f }, { 1292.8f, 1133.7f, 51.6f }, { 1283.8f, 1141.6f, 51.4f },
    { 1271.7f, 1152.2f, 52.0f }, { 1262.7f, 1160.1f, 52.7f }, { 1250.7f, 1170.6f, 52.4f }, { 1240.0f, 1180.0f, 52.4f },
    { 1237.0f, 1184.3f, 52.5f }, { 1216.4f, 1196.6f, 52.5f }, { 1195.8f, 1208.9f, 52.0f }, { 1183.8f, 1209.9f, 50.8f },
    { 1167.9f, 1211.4f, 47.6f }, { 1155.9f, 1212.4f, 46.2f }, { 1140.0f, 1213.9f, 46.0f }, { 1128.1f, 1214.9f, 46.4f },
    { 1105.0f, 1217.0f, 46.5f }, { 1090.2f, 1223.0f, 46.4f }, { 1079.1f, 1227.6f, 46.4f }, { 1064.2f, 1233.6f, 46.3f },
    { 1053.1f, 1238.1f, 46.0f }, { 1045.7f, 1241.1f, 47.3f }, { 1028.4f, 1251.0f, 47.4f }, { 1011.0f, 1261.0f, 47.5f },
    { 999.1f, 1261.1f, 48.5f }, { 984.7f, 1268.0f, 46.9f }, { 970.3f, 1275.0f, 46.5f }, { 959.5f, 1280.2f, 46.6f },
    { 944.3f, 1285.3f, 46.4f }, { 929.2f, 1290.3f, 45.6f }, { 917.8f, 1294.1f, 46.2f }, { 906.4f, 1297.9f, 46.6f },
    { 898.0f, 1298.8f, 46.5f }, { 878.2f, 1301.0f, 48.2f }, { 874.2f, 1301.4f, 49.3f }, { 862.8f, 1305.1f, 50.6f },
    { 859.0f, 1306.4f, 50.0f }, { 851.4f, 1308.9f, 45.4f }, { 844.7f, 1312.9f, 37.6f }, { 841.9f, 1320.4f, 37.7f },
    { 829.2f, 1327.9f, 52.7f }, { 821.6f, 1330.5f, 56.2f }, { 810.2f, 1334.2f, 59.8f }, { 798.8f, 1338.0f, 63.2f },
    { 783.6f, 1343.1f, 64.9f }, { 775.7f, 1342.3f, 66.2f }, { 762.1f, 1333.9f, 71.2f }, { 751.9f, 1327.6f, 72.1f },
    { 745.1f, 1323.4f, 74.2f }, { 738.3f, 1319.2f, 71.8f }, { 730.0f, 1310.5f, 73.3f }, { 720.0f, 1300.0f, 71.9f },
    { 708.0f, 1301.0f, 72.8f }, { 692.1f, 1301.3f, 75.5f }, { 672.1f, 1301.3f, 80.8f }, { 656.1f, 1300.9f, 83.9f },
    { 644.2f, 1299.4f, 85.3f }, { 626.8f, 1313.1f, 84.4f }, { 617.5f, 1335.2f, 85.8f }, { 609.7f, 1353.6f, 87.0f },
    { 601.9f, 1372.0f, 88.8f }, { 595.6f, 1386.8f, 90.6f }, { 588.3f, 1403.6f, 93.5f }, { 581.4f, 1418.0f, 96.4f },
    { 572.7f, 1436.1f, 100.6f }, { 565.5f, 1450.4f, 104.4f }, { 558.3f, 1464.7f, 108.7f }, { 551.2f, 1479.0f, 113.6f },
    { 540.7f, 1500.5f, 122.5f }, { 530.4f, 1519.2f, 128.1f }, { 523.1f, 1528.8f, 129.9f }, { 515.8f, 1538.3f, 130.9f },
    { 506.0f, 1556.0f, 129.4f },
};

struct npc_silverpine_sylvanas_high_command : public ScriptedAI
{
    npc_silverpine_sylvanas_high_command(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_LORDAERON)
            StartRide(player);
    }

    // starts the ride again for players who lost their horse on the way
    bool GossipHello(Player* player) override
    {
        if (!HasActiveQuest(player, QUEST_LORDAERON))
            return false;

        CloseGossipMenuFor(player);
        StartRide(player);
        return true;
    }

private:
    static void StartRide(Player* player)
    {
        if (player->GetVehicle() || !player->IsAlive() || FindSummonOf(player, NPC_FORSAKEN_WARHORSE_PLAYER, 100.0f))
            return;

        player->RemoveAurasDueToSpell(SPELL_SUMMON_FORSAKEN_WARHORSE);
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->CastSpell(player, SPELL_SUMMON_FORSAKEN_WARHORSE, true);
        PhasingHandler::OnConditionChange(player);
    }
};

// The horse of the player directs the ride. Sylvanas, her horse and the val'kyr are visible to this player only.
struct npc_silverpine_forsaken_warhorse : public ScriptedAI
{
    npc_silverpine_forsaken_warhorse(Creature* creature) : ScriptedAI(creature), _summons(creature), _nextLine(0), _finished(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        _events.ScheduleEvent(EVENT_LORDAERON_MOUNT, 500ms);
    }

    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
            _events.ScheduleEvent(EVENT_LORDAERON_START, 1s);
        else
            EndRide(passenger->ToPlayer());
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_LORDAERON_END)
            return;

        _finished = true;
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            player->KilledMonsterCredit(NPC_LADY_SYLVANAS_RIDE);
            player->ExitVehicle();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LORDAERON_MOUNT:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        if (!player->GetVehicle())
                            player->CastSpell(me, VEHICLE_SPELL_RIDE_HARDCODED, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellBP0(1));
                    break;
                case EVENT_LORDAERON_START:
                    SummonCompany();
                    _events.ScheduleEvent(EVENT_LORDAERON_FOLLOW, 800ms);
                    _events.ScheduleEvent(EVENT_LORDAERON_LINE, 3s);
                    break;
                case EVENT_LORDAERON_FOLLOW:
                    Ride(me);
                    break;
                case EVENT_LORDAERON_LINE:
                    for (ObjectGuid const& guid : _summons)
                        if (guid.GetEntry() == NPC_LADY_SYLVANAS_RIDE)
                            if (Creature* sylvanas = ObjectAccessor::GetCreature(*me, guid))
                                sylvanas->AI()->Talk(_nextLine, ObjectAccessor::GetPlayer(*me, _playerGUID));
                    if (++_nextLine < LORDAERON_LINES)
                        _events.Repeat(6300ms);
                    break;
                default:
                    break;
            }
        }
    }

private:
    // The route is too long for a packed path, the client gets every point in full. The val'kyr fly beside the road.
    static void Ride(Creature* rider, float sideOffset = 0.0f)
    {
        std::size_t const last = std::size(LordaeronRidePath) - 1;
        Movement::PointsArray path;
        path.reserve(last + 1);
        for (std::size_t i = 0; i <= last; ++i)
        {
            Position const& position = LordaeronRidePath[i];
            float const side = LordaeronRidePath[i > 0 ? i - 1 : 0].GetAngle(LordaeronRidePath[i < last ? i + 1 : last]) + float(M_PI_2);
            path.emplace_back(position.GetPositionX() + std::cos(side) * sideOffset, position.GetPositionY() + std::sin(side) * sideOffset,
                position.GetPositionZ() + (sideOffset ? 2.5f : 0.0f));
        }

        Movement::MoveSplineInit init(rider);
        init.MovebyPath(path);
        if (sideOffset)
            init.SetFly();
        init.SetSmooth();
        init.SetUncompressed();
        init.SetVelocity(LORDAERON_RIDE_SPEED);
        rider->GetMotionMaster()->LaunchMoveSpline(std::move(init), POINT_LORDAERON_END);
    }

    void SummonCompany()
    {
        Creature* horse = me->SummonCreature(NPC_FORSAKEN_WARHORSE_SYLVANAS, LordaeronRidePath[0], TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID);
        if (!horse)
            return;

        if (Creature* sylvanas = me->SummonCreature(NPC_LADY_SYLVANAS_RIDE, LordaeronRidePath[0], TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
            sylvanas->EnterVehicle(horse, 0);

        for (auto const& [entry, sideOffset] : { std::make_pair(NPC_AGATHA_RIDE, 7.0f), std::make_pair(NPC_DASCHLA_RIDE, -7.0f), std::make_pair(NPC_ARTHURA_RIDE, 13.0f) })
        {
            if (Creature* valkyr = me->SummonCreature(entry, me->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
            {
                valkyr->SetCanFly(true);
                valkyr->SetDisableGravity(true);
                Ride(valkyr, sideOffset);
            }
        }

        Ride(horse);
    }

    void EndRide(Player* player)
    {
        _events.Reset();
        _summons.DespawnAll();
        if (player)
        {
            player->RemoveAurasDueToSpell(SPELL_SUMMON_FORSAKEN_WARHORSE);
            PhasingHandler::OnConditionChange(player);
        }
        me->DespawnOrUnsummon(_finished ? 2s : 1ms);
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _playerGUID;
    uint8 _nextLine;
    bool _finished;
};

// Companions do not survive a logout, but the auras of their summoning spells are saved with the character
class player_silverpine_companions : public PlayerScript
{
public:
    player_silverpine_companions() : PlayerScript("player_silverpine_companions") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        player->RemoveAurasDueToSpell(SPELL_SUMMON_DEATHSTALKER_YORICK);
        player->RemoveAurasDueToSpell(SPELL_SUMMON_ORC_SEA_PUP);

        if (player->HasAura(SPELL_SUMMON_FORSAKEN_WARHORSE))
        {
            player->RemoveAurasDueToSpell(SPELL_SUMMON_FORSAKEN_WARHORSE);
            PhasingHandler::OnConditionChange(player);
        }

        if (player->HasAura(SPELL_SUMMON_AGATHA))
        {
            // spell_area calls her again
            player->RemoveAurasDueToSpell(SPELL_SUMMON_AGATHA);
            player->UpdateZoneDependentAuras(player->GetZoneId());
            player->UpdateAreaDependentAuras(player->GetAreaId());
        }
    }
};
}

void AddSC_silverpine_forest_high_command()
{
    using namespace SilverpineForestHighCommand;
    RegisterCreatureAI(npc_silverpine_grand_executor_mortuus);
    RegisterCreatureAI(npc_silverpine_forsaken_bat);
    RegisterCreatureAI(npc_silverpine_deathstalker_rane_yorick);
    RegisterCreatureAI(npc_silverpine_cottage_armoire);
    RegisterCreatureAI(npc_silverpine_orc_sea_pup);
    RegisterGameObjectAI(go_silverpine_sea_dog_crate);
    RegisterCreatureAI(npc_silverpine_mutant_bush_chicken);
    RegisterSpellScript(spell_silverpine_bush_chicken_explosion);
    RegisterCreatureAI(npc_silverpine_webbed_victim);
    RegisterCreatureAI(npc_silverpine_orc_sea_dog);
    RegisterCreatureAI(npc_silverpine_agatha);
    RegisterCreatureAI(npc_silverpine_sylvanas_high_command);
    RegisterCreatureAI(npc_silverpine_forsaken_warhorse);
    new player_silverpine_companions();
}
