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
#include "CombatManager.h"
#include "Containers.h"
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "TemporarySummon.h"
#include "trial_of_the_champion.h"
#include <cmath>

namespace TrialOfTheChampion
{
enum AnnouncerTexts
{
    // Jaeren Sunsworn and Arelas Brightstar
    SAY_ANNOUNCE_EADRIC             = 0,
    SAY_ANNOUNCE_PALETRESS          = 1,
    SAY_PRESENT_CONTENDERS          = 2,
    SAY_BLACK_KNIGHT_RAFTERS        = 8,

    // Highlord Tirion Fordring
    SAY_TIRION_WELCOME              = 50,
    SAY_TIRION_GRAND_CHAMPIONS      = 51,
    SAY_TIRION_BEGIN                = 52,
    SAY_TIRION_ARGENT_CHALLENGE     = 53,
    SAY_TIRION_ARGENT_BEGIN         = 54,
    SAY_TIRION_WELL_DONE            = 55,
    SAY_TIRION_WHAT_IS_THIS         = 56,
    SAY_TIRION_OUTRO_1              = 57,
    SAY_TIRION_OUTRO_2              = 58,

    // King Varian Wrynn and Thrall
    SAY_VARIAN_OUTRO                = 53,
    SAY_THRALL_OUTRO                = 1,

    // Spectators
    EMOTE_SPECTATORS_CHEER          = 0
};

enum AnnouncerEvents
{
    // Grand Champions
    EVENT_TIRION_WELCOME = 1,
    EVENT_TIRION_GRAND_CHAMPIONS,
    EVENT_PRESENT_CONTENDERS,
    EVENT_SUMMON_GRAND_CHAMPION,
    EVENT_BEGIN_JOUST,
    EVENT_GATHER_GRAND_CHAMPIONS,
    EVENT_BEGIN_GROUND_FIGHT,
    EVENT_FINISH_GRAND_CHAMPIONS,

    // Argent Challenge
    EVENT_TIRION_ARGENT_CHALLENGE,
    EVENT_BEGIN_ARGENT_CHALLENGE,
    EVENT_ARGENT_CHAMPION_INTRO,
    EVENT_TIRION_ARGENT_BEGIN,

    // The Black Knight
    EVENT_RAFTERS,
    EVENT_SUMMON_BLACK_KNIGHT,
    EVENT_TIRION_WHAT_IS_THIS,
    EVENT_OUTRO_1,
    EVENT_OUTRO_2,
    EVENT_OUTRO_3,

    EVENT_NEXT_CHALLENGE
};

enum AnnouncerGossip
{
    GOSSIP_MENU_ANNOUNCER           = 10614,
    GOSSIP_OPTION_READY             = 0,
    GOSSIP_OPTION_NEXT_CHALLENGE    = 1,
    GOSSIP_OPTION_SKIP_PAGEANTRY    = 3
};

uint8 constexpr MAX_GRAND_CHAMPIONS = 3;
uint8 constexpr LESSER_CHAMPIONS_PER_GROUP = 3;
uint8 constexpr MAX_ARGENT_SOLDIER_GROUPS = 3;
uint8 constexpr MAX_ARGENT_SOLDIERS = 9;

Position const AnnouncerCenterPosition  = { 748.309f, 619.487f, 411.171f, 4.712389f };
Position const AnnouncerSidePosition    = { 735.81f,  661.92f,  412.39f,  4.714f    };
Position const GryphonSpawnPosition     = { 769.834f, 651.915f, 447.035f, 0.f       };

Position const GrandChampionPositions[MAX_GRAND_CHAMPIONS] =
{
    { 778.44f, 601.64f, 411.79f, 2.63f },
    { 763.55f, 590.52f, 411.71f, 2.11f },
    { 775.67f, 641.91f, 411.91f, 3.81f }
};

struct ArgentSoldierPosition
{
    uint32 Entry;
    Position Pos;
};

ArgentSoldierPosition const ArgentSoldierPositions[MAX_ARGENT_SOLDIERS] =
{
    { NPC_ARGENT_LIGHTWIELDER,  { 712.14f, 628.42f, 411.88f, 5.81f } },
    { NPC_ARGENT_MONK,          { 713.12f, 632.97f, 411.90f, 5.81f } },
    { NPC_ARGENT_PRIESTESS,     { 715.06f, 637.07f, 411.91f, 5.81f } },
    { NPC_ARGENT_LIGHTWIELDER,  { 742.44f, 650.29f, 411.79f, 4.60f } },
    { NPC_ARGENT_MONK,          { 746.73f, 650.24f, 411.56f, 4.60f } },
    { NPC_ARGENT_PRIESTESS,     { 750.72f, 650.20f, 411.77f, 4.60f } },
    { NPC_ARGENT_LIGHTWIELDER,  { 783.33f, 615.29f, 411.84f, 2.79f } },
    { NPC_ARGENT_MONK,          { 781.32f, 610.54f, 411.82f, 2.79f } },
    { NPC_ARGENT_PRIESTESS,     { 779.77f, 607.03f, 411.81f, 2.79f } }
};

void EngagePlayers(Creature* creature)
{
    creature->SetImmuneToAll(false);
    creature->SetReactState(REACT_AGGRESSIVE);

    for (MapReference const& ref : creature->GetMap()->GetPlayers())
    {
        Player* player = ref.GetSource();
        if (!player || !player->IsAlive() || player->IsGameMaster())
            continue;

        if (CombatManager::CanBeginCombat(creature, player))
            creature->EngageWithTarget(player);

        if (Unit* mount = player->GetVehicleBase())
            if (CombatManager::CanBeginCombat(creature, mount))
                creature->EngageWithTarget(mount);
    }
}

void CheerFor(Creature* source, uint32 spectatorEntry, Unit* target)
{
    if (Creature* spectator = source->FindNearestCreature(spectatorEntry, 200.f))
        sCreatureTextMgr->SendChat(spectator, EMOTE_SPECTATORS_CHEER, target, CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_MAP);
}

uint32 GetSpectatorEntry(Player const* player)
{
    switch (player->getRace())
    {
        case RACE_HUMAN:
            return NPC_SPECTATORS_HUMAN;
        case RACE_ORC:
            return NPC_SPECTATORS_ORC;
        case RACE_TROLL:
            return NPC_SPECTATORS_TROLL;
        case RACE_TAUREN:
            return NPC_SPECTATORS_TAUREN;
        case RACE_BLOODELF:
            return NPC_SPECTATORS_BLOOD_ELF;
        case RACE_UNDEAD_PLAYER:
            return NPC_SPECTATORS_UNDEAD;
        case RACE_DWARF:
            return NPC_SPECTATORS_DWARF;
        case RACE_DRAENEI:
            return NPC_SPECTATORS_DRAENEI;
        case RACE_NIGHTELF:
            return NPC_SPECTATORS_NIGHT_ELF;
        case RACE_GNOME:
            return NPC_SPECTATORS_GNOME;
        default:
            return player->GetTeam() == ALLIANCE ? NPC_SPECTATORS_ALLIANCE : NPC_SPECTATORS_HORDE;
    }
}

void CheerForWinner(Creature* loser, Unit* winner)
{
    Player* player = winner ? winner->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
    if (player && roll_chance_i(50))
        CheerFor(loser, GetSpectatorEntry(player), player);
}

struct npc_announcer_toc5 : public ScriptedAI
{
    npc_announcer_toc5(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _summons(creature),
        _summonedChampions(0), _defeatedLesserChampions(0), _unhorsedChampions(0), _defeatedChampions(0), _defeatedSoldiers(0), _skipPageantry(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        UpdateGossipFlag();
    }

    // The announcer does not take part in the fights
    void AttackStart(Unit* /*target*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    bool GossipHello(Player* player) override
    {
        if (_instance->GetBossState(DATA_GRAND_CHAMPIONS) != DONE)
        {
            AddGossipItemFor(player, GOSSIP_MENU_ANNOUNCER, GOSSIP_OPTION_READY, GOSSIP_SENDER_MAIN, uint32(GOSSIP_ACTION_INFO_DEF) + GOSSIP_OPTION_READY);
            AddGossipItemFor(player, GOSSIP_MENU_ANNOUNCER, GOSSIP_OPTION_SKIP_PAGEANTRY, GOSSIP_SENDER_MAIN, uint32(GOSSIP_ACTION_INFO_DEF) + GOSSIP_OPTION_SKIP_PAGEANTRY);
        }
        else
            AddGossipItemFor(player, GOSSIP_MENU_ANNOUNCER, GOSSIP_OPTION_NEXT_CHALLENGE, GOSSIP_SENDER_MAIN, uint32(GOSSIP_ACTION_INFO_DEF) + GOSSIP_OPTION_NEXT_CHALLENGE);

        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_ANNOUNCER, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
    {
        uint32 const action = GetGossipActionFor(player, gossipListId);
        ClearGossipMenuFor(player);
        CloseGossipMenuFor(player);

        if (me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
        {
            _skipPageantry = action == uint32(GOSSIP_ACTION_INFO_DEF) + GOSSIP_OPTION_SKIP_PAGEANTRY;
            StartNextChallenge();
        }

        return true;
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_RESET_EVENT:
                ResetEvent();
                break;
            case ACTION_LESSER_CHAMPION_DIED:
                ++_defeatedLesserChampions;
                if (_defeatedLesserChampions == MAX_GRAND_CHAMPIONS * LESSER_CHAMPIONS_PER_GROUP)
                    DoActionForChampions(ACTION_START_JOUST);
                else if (_defeatedLesserChampions % LESSER_CHAMPIONS_PER_GROUP == 0)
                    StartLesserChampions(_defeatedLesserChampions / LESSER_CHAMPIONS_PER_GROUP);
                break;
            case ACTION_CHAMPION_UNHORSED:
                // All of them have to be unhorsed at the same time
                if (++_unhorsedChampions == MAX_GRAND_CHAMPIONS)
                {
                    DoActionForChampions(ACTION_STAY_DOWN);
                    _events.ScheduleEvent(EVENT_GATHER_GRAND_CHAMPIONS, 3s);
                }
                break;
            case ACTION_CHAMPION_MOUNTED:
                --_unhorsedChampions;
                break;
            case ACTION_CHAMPION_PULLED:
                DoActionForChampions(ACTION_ENGAGE);
                break;
            case ACTION_CHAMPION_DEFEATED:
                if (++_defeatedChampions == MAX_GRAND_CHAMPIONS)
                {
                    _events.ScheduleEvent(EVENT_FINISH_GRAND_CHAMPIONS, 3s);
                    _events.ScheduleEvent(EVENT_TIRION_ARGENT_CHALLENGE, 5s);
                }
                break;
            case ACTION_ARGENT_SOLDIER_DIED:
                if (++_defeatedSoldiers == MAX_ARGENT_SOLDIERS)
                    if (Creature* champion = ObjectAccessor::GetCreature(*me, _argentChampionGUID))
                        champion->AI()->DoAction(ACTION_START_FIGHT);
                break;
            case ACTION_ARGENT_CHAMPION_DEFEATED:
                _instance->SetBossState(DATA_ARGENT_CHALLENGE, DONE);
                _events.CancelEvent(EVENT_TIRION_ARGENT_BEGIN);
                _events.ScheduleEvent(EVENT_NEXT_CHALLENGE, 10s);
                break;
            case ACTION_ANNOUNCER_KILLED:
                me->SetStandState(UNIT_STAND_STATE_DEAD);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                _events.ScheduleEvent(EVENT_TIRION_WHAT_IS_THIS, 2s);
                break;
            case ACTION_BLACK_KNIGHT_DEFEATED:
                _events.ScheduleEvent(EVENT_OUTRO_1, 5s);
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
                case EVENT_TIRION_WELCOME:
                    TirionTalk(SAY_TIRION_WELCOME);
                    _events.ScheduleEvent(EVENT_TIRION_GRAND_CHAMPIONS, 8s);
                    break;
                case EVENT_TIRION_GRAND_CHAMPIONS:
                    TirionTalk(SAY_TIRION_GRAND_CHAMPIONS);
                    _events.ScheduleEvent(EVENT_PRESENT_CONTENDERS, 10s);
                    break;
                case EVENT_PRESENT_CONTENDERS:
                    Talk(SAY_PRESENT_CONTENDERS);
                    SetGateOpen(true);
                    _events.ScheduleEvent(EVENT_SUMMON_GRAND_CHAMPION, 5s);
                    break;
                case EVENT_SUMMON_GRAND_CHAMPION:
                    SummonGrandChampion();
                    if (_summonedChampions < MAX_GRAND_CHAMPIONS)
                        _events.ScheduleEvent(EVENT_SUMMON_GRAND_CHAMPION, _skipPageantry ? 2500ms : 9s);
                    else
                        _events.ScheduleEvent(EVENT_BEGIN_JOUST, _skipPageantry ? 5s : 12s);
                    break;
                case EVENT_BEGIN_JOUST:
                    SetGateOpen(false);
                    TirionTalk(SAY_TIRION_BEGIN);
                    StartLesserChampions(0);
                    break;
                case EVENT_GATHER_GRAND_CHAMPIONS:
                    _instance->SetData(DATA_ARENA_MOUNTS, 0);
                    DoActionForChampions(ACTION_GATHER);
                    _events.ScheduleEvent(EVENT_BEGIN_GROUND_FIGHT, 15s);
                    break;
                case EVENT_BEGIN_GROUND_FIGHT:
                    DoActionForChampions(ACTION_START_FIGHT);
                    break;
                case EVENT_FINISH_GRAND_CHAMPIONS:
                    _instance->SetBossState(DATA_GRAND_CHAMPIONS, DONE);
                    SetGateOpen(true);
                    DoActionForChampions(ACTION_LEAVE);
                    _events.ScheduleEvent(EVENT_NEXT_CHALLENGE, 10s);
                    break;
                case EVENT_TIRION_ARGENT_CHALLENGE:
                    TirionTalk(SAY_TIRION_ARGENT_CHALLENGE);
                    break;
                case EVENT_ARGENT_CHAMPION_INTRO:
                    if (Creature* champion = ObjectAccessor::GetCreature(*me, _argentChampionGUID))
                        champion->AI()->DoAction(ACTION_INTRO);
                    break;
                case EVENT_TIRION_ARGENT_BEGIN:
                    TirionTalk(SAY_TIRION_ARGENT_BEGIN);
                    break;
                case EVENT_BEGIN_ARGENT_CHALLENGE:
                    SetGateOpen(false);
                    for (uint32 entry : { NPC_ARGENT_LIGHTWIELDER, NPC_ARGENT_MONK, NPC_ARGENT_PRIESTESS })
                        _summons.DoAction(ACTION_START_FIGHT, EntryCheckPredicate(entry));
                    break;
                case EVENT_RAFTERS:
                    Talk(SAY_BLACK_KNIGHT_RAFTERS);
                    _events.ScheduleEvent(EVENT_SUMMON_BLACK_KNIGHT, 4s);
                    break;
                case EVENT_SUMMON_BLACK_KNIGHT:
                    me->SummonCreature(NPC_BLACK_KNIGHTS_GRYPHON, GryphonSpawnPosition);
                    break;
                case EVENT_TIRION_WHAT_IS_THIS:
                    TirionTalk(SAY_TIRION_WHAT_IS_THIS);
                    break;
                case EVENT_OUTRO_1:
                    TirionTalk(SAY_TIRION_OUTRO_1);
                    _events.ScheduleEvent(EVENT_OUTRO_2, 8s);
                    break;
                case EVENT_OUTRO_2:
                    TirionTalk(SAY_TIRION_OUTRO_2);
                    _events.ScheduleEvent(EVENT_OUTRO_3, 8s);
                    break;
                case EVENT_OUTRO_3:
                {
                    bool const isAlliance = _instance->GetData(DATA_TEAM_IN_INSTANCE) == ALLIANCE;
                    if (Creature* leader = _instance->GetCreature(isAlliance ? DATA_VARIAN : DATA_THRALL))
                        leader->AI()->Talk(isAlliance ? SAY_VARIAN_OUTRO : SAY_THRALL_OUTRO);
                    break;
                }
                case EVENT_NEXT_CHALLENGE:
                    SetGateOpen(false);
                    ReturnToCenter();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void UpdateGossipFlag()
    {
        if (_instance->GetBossState(DATA_BLACK_KNIGHT) != DONE)
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        else
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    void TirionTalk(uint8 textGroup)
    {
        if (Creature* tirion = _instance->GetCreature(DATA_TIRION))
            if (tirion->IsAIEnabled())
                tirion->AI()->Talk(textGroup);
    }

    void SetGateOpen(bool open)
    {
        if (GameObject* gate = _instance->GetGameObject(DATA_MAIN_GATE))
            gate->SetGoState(open ? GO_STATE_ACTIVE : GO_STATE_READY);
    }

    void ReturnToCenter()
    {
        me->GetMotionMaster()->MovePoint(0, AnnouncerCenterPosition);
        UpdateGossipFlag();
    }

    void StartNextChallenge()
    {
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);

        if (_instance->GetBossState(DATA_GRAND_CHAMPIONS) != DONE)
        {
            _instance->SetBossState(DATA_GRAND_CHAMPIONS, IN_PROGRESS);
            me->GetMotionMaster()->MovePoint(0, AnnouncerSidePosition);
            SelectGrandChampions();
            if (_skipPageantry)
            {
                TirionTalk(SAY_TIRION_GRAND_CHAMPIONS);
                SetGateOpen(true);
                _events.ScheduleEvent(EVENT_SUMMON_GRAND_CHAMPION, 2s);
            }
            else
                _events.ScheduleEvent(EVENT_TIRION_WELCOME, 2s);
        }
        else if (_instance->GetBossState(DATA_ARGENT_CHALLENGE) != DONE)
        {
            _instance->SetBossState(DATA_ARGENT_CHALLENGE, IN_PROGRESS);
            me->GetMotionMaster()->MovePoint(0, AnnouncerSidePosition);
            Talk(_instance->GetData(DATA_ARGENT_CHAMPION) == NPC_EADRIC ? SAY_ANNOUNCE_EADRIC : SAY_ANNOUNCE_PALETRESS);
            SetGateOpen(true);
            SummonArgentChampion();
            _events.ScheduleEvent(EVENT_BEGIN_ARGENT_CHALLENGE, 6s);
            _events.ScheduleEvent(EVENT_ARGENT_CHAMPION_INTRO, 12s);
            _events.ScheduleEvent(EVENT_TIRION_ARGENT_BEGIN, 33s);
        }
        else if (!_instance->GetCreature(DATA_BLACK_KNIGHT))
        {
            TirionTalk(SAY_TIRION_WELL_DONE);
            _events.ScheduleEvent(EVENT_RAFTERS, 7s);
        }
    }

    void ResetEvent()
    {
        _events.Reset();
        _summons.DespawnAll();
        _summonedChampions = 0;
        _defeatedLesserChampions = 0;
        _unhorsedChampions = 0;
        _defeatedChampions = 0;
        _defeatedSoldiers = 0;

        for (uint32 encounter : { DATA_GRAND_CHAMPIONS, DATA_ARGENT_CHALLENGE })
            if (_instance->GetBossState(encounter) == IN_PROGRESS)
                _instance->SetBossState(encounter, NOT_STARTED);

        if (_instance->GetBossState(DATA_GRAND_CHAMPIONS) != DONE)
            _instance->SetData(DATA_ARENA_MOUNTS, 1);

        SetGateOpen(false);
        ReturnToCenter();
    }

    void SelectGrandChampions()
    {
        // The champions of the opposing faction are the contenders
        GrandChampionInfo const* champions = _instance->GetData(DATA_TEAM_IN_INSTANCE) == ALLIANCE ? HordeChampions : AllianceChampions;
        _grandChampions.assign(champions, champions + GRAND_CHAMPIONS_PER_FACTION);
        Trinity::Containers::RandomShuffle(_grandChampions);
        _grandChampions.resize(MAX_GRAND_CHAMPIONS);
    }

    void SummonGrandChampion()
    {
        uint8 const index = _summonedChampions++;
        GrandChampionInfo const& info = _grandChampions[index];
        Position const& position = GrandChampionPositions[index];

        if (!_skipPageantry)
            Talk(info.AnnouncementTextGroup);

        if (Creature* champion = me->SummonCreature(info.Entry, GatePosition, TEMPSUMMON_MANUAL_DESPAWN))
        {
            _championGUIDs[index] = champion->GetGUID();
            champion->SetHomePosition(position);
            champion->GetMotionMaster()->MovePoint(POINT_ARENA, position);
            CheerFor(me, info.SpectatorEntry, champion);
        }

        // The lesser champions line up behind the grand champion
        float const angle = std::atan2(position.GetPositionY() - ArenaCenter.GetPositionY(), position.GetPositionX() - ArenaCenter.GetPositionX());
        for (uint8 i = 0; i < LESSER_CHAMPIONS_PER_GROUP; ++i)
        {
            Position lesserPosition = position;
            float const offsetAngle = angle + (float(i) - 1.f) * 0.9f;
            lesserPosition.m_positionX += 5.f * std::cos(offsetAngle);
            lesserPosition.m_positionY += 5.f * std::sin(offsetAngle);

            if (Creature* lesserChampion = me->SummonCreature(info.LesserChampionEntry, GatePosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5000))
            {
                _lesserChampionGUIDs[index][i] = lesserChampion->GetGUID();
                lesserChampion->SetHomePosition(lesserPosition);
                lesserChampion->GetMotionMaster()->MovePoint(POINT_ARENA, lesserPosition);
            }
        }
    }

    void StartLesserChampions(uint8 group)
    {
        for (ObjectGuid const& guid : _lesserChampionGUIDs[group])
            if (Creature* lesserChampion = ObjectAccessor::GetCreature(*me, guid))
                lesserChampion->AI()->DoAction(ACTION_START_JOUST);
    }

    void DoActionForChampions(int32 action)
    {
        for (uint8 i = 0; i < MAX_GRAND_CHAMPIONS; ++i)
        {
            Creature* champion = ObjectAccessor::GetCreature(*me, _championGUIDs[i]);
            if (!champion)
                continue;

            if (action == ACTION_GATHER)
            {
                Position gatherPosition = GatePosition;
                gatherPosition.m_positionX += (float(i) - 1.f) * 6.f;
                champion->SetHomePosition(gatherPosition);
            }

            champion->AI()->DoAction(action);
        }
    }

    void SummonArgentChampion()
    {
        if (Creature* champion = me->SummonCreature(_instance->GetData(DATA_ARGENT_CHAMPION), GatePosition, TEMPSUMMON_MANUAL_DESPAWN))
        {
            _argentChampionGUID = champion->GetGUID();
            champion->SetHomePosition(ArenaCenter);
            champion->SetWalk(true);
            champion->GetMotionMaster()->MovePoint(POINT_ARENA, ArenaCenter);
            CheerFor(me, NPC_SPECTATORS_ALLIANCE, champion);
            CheerFor(me, NPC_SPECTATORS_HORDE, champion);
        }

        for (ArgentSoldierPosition const& soldierPosition : ArgentSoldierPositions)
        {
            if (Creature* soldier = me->SummonCreature(soldierPosition.Entry, GatePosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
            {
                soldier->SetHomePosition(soldierPosition.Pos);
                soldier->GetMotionMaster()->MovePoint(POINT_ARENA, soldierPosition.Pos);
            }
        }
    }

    InstanceScript* _instance;
    EventMap _events;
    SummonList _summons;
    std::vector<GrandChampionInfo> _grandChampions;
    ObjectGuid _championGUIDs[MAX_GRAND_CHAMPIONS];
    ObjectGuid _lesserChampionGUIDs[MAX_GRAND_CHAMPIONS][LESSER_CHAMPIONS_PER_GROUP];
    ObjectGuid _argentChampionGUID;
    uint8 _summonedChampions;
    uint8 _defeatedLesserChampions;
    uint8 _unhorsedChampions;
    uint8 _defeatedChampions;
    uint8 _defeatedSoldiers;
    bool _skipPageantry;
};
}

void AddSC_trial_of_the_champion()
{
    using namespace TrialOfTheChampion;
    RegisterTrialOfTheChampionCreatureAI(npc_announcer_toc5);
}
