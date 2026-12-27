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
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Containers.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "TemporarySummon.h"
#include "WorldStateMgr.h"
#include <algorithm>
#include <array>
#include <unordered_map>
#include <vector>

namespace TheScarletEnclave::Chapter3
{
/*
 * The Light of Dawn (12801)
 *
 * One siege for everybody in the phase: any death knight with the quest starts the countdown of five minutes, Darion Mograine leads the
 * army down to Light's Hope Chapel and the battle goes on until one hundred defenders have fallen or ten minutes are over. Then Tirion Fordring
 * comes, the scene with the Lich King follows and Darion takes the quest at the place where he kneels. He and his captains return to the hill
 * a while later, ready for the next siege. The event does not depend on the player who started it.
 */
enum LightOfDawnQuest
{
    QUEST_THE_LIGHT_OF_DAWN                     = 12801,
    GOSSIP_MENU_LIGHT_OF_DAWN                   = 9795,
    GOSSIP_OPTION_LIGHT_OF_DAWN                 = 0,
    NPC_TEXT_LIGHT_OF_DAWN                      = 13485
};

enum LightOfDawnWorldStates
{
    WORLD_STATE_FORCES_OF_THE_LIGHT_REMAINING   = 3590,
    WORLD_STATE_FORCES_OF_THE_SCOURGE_REMAINING = 3591,
    WORLD_STATE_SHOW_FORCES_REMAINING           = 3592,
    WORLD_STATE_SHOW_MINUTES_UNTIL_BATTLE       = 3603,
    WORLD_STATE_MINUTES_UNTIL_BATTLE            = 3604,
    WORLD_STATE_BATTLE_IN_PROGRESS              = 3605
};

enum LightOfDawnTexts
{
    // Highlord Darion Mograine
    SAY_DARION_STAND_READY                      = 0,
    SAY_DARION_SKY_WEEPS                        = 1,
    SAY_DARION_DEATH_MARCH                      = 2,
    SAY_DARION_HEAR_THE_CALL                    = 3,
    SAY_DARION_RISE                             = 4,
    SAY_DARION_CHARGE                           = 5,
    SAY_DARION_BATTLE                           = 8,
    SAY_DARION_STAND_DOWN                       = 26,
    SAY_DARION_SAVE_YOUR_BREATH                 = 30,
    SAY_DARION_FATHER                           = 32,
    SAY_DARION_ARGH                             = 33,
    SAY_DARION_BETRAYED                         = 43,
    SAY_DARION_NOT_TODAY                        = 51,
    SAY_DARION_TIRION                           = 52,
    SAY_DARION_VOW                              = 67,
    EMOTE_DARION_KNEELS                         = 72,
    EMOTE_DARION_COLLAPSES                      = 82,
    SAY_DARION_RALLY                            = 86,
    SAY_DARION_SOON                             = 87,

    // Koltira Deathweaver and Thassarian, the Light drains them
    SAY_CAPTAIN_WEAK                            = 0,

    // Orbaz Bloodbane
    SAY_ORBAZ_TRAP                              = 0,
    EMOTE_ORBAZ_FLEES                           = 71,

    // Defenders
    SAY_KORFAX_ARMIES                           = 6,
    SAY_MAXWELL_STAND_FAST                      = 7,
    SAY_MAXWELL_ATTACK                          = 49,

    // Highlord Tirion Fordring
    SAY_TIRION_CANNOT_WIN                       = 24,
    SAY_TIRION_BRING_THEM                       = 25,
    SAY_TIRION_LEARNED_NOTHING                  = 27,
    SAY_TIRION_BENEATH_THE_CHAPEL               = 28,
    SAY_TIRION_LOST_SOULS                       = 29,
    SAY_TIRION_MONSTER                          = 46,
    SAY_TIRION_ARTHAS                           = 53,
    SAY_TIRION_YOUR_END                         = 55,
    SAY_TIRION_RISE                             = 59,
    SAY_TIRION_TRAGEDY                          = 60,
    SAY_TIRION_VIGILANT                         = 61,
    SAY_TIRION_ANSWER                           = 62,
    SAY_TIRION_PROMISE                          = 63,
    SAY_TIRION_UNION                            = 64,
    SAY_TIRION_ICECROWN                         = 65,
    SAY_TIRION_ARGENT_CRUSADE                   = 66,
    EMOTE_TIRION_GASPS                          = 79,

    // Highlord Alexandros Mograine
    SAY_ALEXANDROS_MY_SON                       = 31,
    SAY_ALEXANDROS_KEPT_ME_AWAY                 = 36,
    SAY_ALEXANDROS_BARELY_OF_AGE                = 38,
    SAY_ALEXANDROS_ASHBRINGER                   = 40,
    SAY_ALEXANDROS_DO_NOT_FORGET                = 41,

    // Darion Mograine, the shade of his youth
    SAY_SHADE_RETURNED                          = 34,
    SAY_SHADE_LONG_TIME                         = 35,
    SAY_SHADE_JOIN_YOU                          = 37,
    SAY_SHADE_ON_MY_FEET                        = 39,
    EMOTE_SHADE_HUGS                            = 75,

    // The Lich King
    SAY_LICH_KING_TOUCHING                      = 42,
    SAY_LICH_KING_MINE_NOW                      = 44,
    SAY_LICH_KING_PATHETIC                      = 45,
    SAY_LICH_KING_YOU_WERE_RIGHT                = 47,
    SAY_LICH_KING_EXPOSED                       = 48,
    SAY_LICH_KING_APOCALYPSE                    = 50,
    SAY_LICH_KING_WHAT_IS_THIS                  = 54,
    SAY_LICH_KING_IMPOSSIBLE                    = 56,
    SAY_LICH_KING_NOT_OVER                      = 57,
    SAY_LICH_KING_HOLY_GROUND                   = 58
};

enum LightOfDawnSpells
{
    // Highlord Darion Mograine
    SPELL_THE_MIGHT_OF_MOGRAINE                 = 53642, // area aura, strengthens the players around him
    SPELL_ANTI_MAGIC_ZONE                       = 52893,
    SPELL_DEATH_STRIKE                          = 53639,
    SPELL_DEATH_EMBRACE                         = 53635,
    SPELL_ICY_TOUCH                             = 49723,
    SPELL_UNHOLY_BLIGHT                         = 53640,
    SPELL_THE_LIGHT_OF_DAWN                     = 53658, // sphere of light around the beaten
    SPELL_MOGRAINE_CHARGE                       = 53679,
    SPELL_ASHBRINGER                            = 53701,
    SPELL_RISE                                  = 33271, // shakes the ground

    // Scene
    SPELL_THE_LIGHT_OF_DAWN_CREDIT              = 53606,
    SPELL_ALEXANDROS_MOGRAINE_SPAWN             = 53667,
    SPELL_SOUL_FEAST_ALEXANDROS                 = 53677,
    SPELL_SOUL_FEAST_TIRION                     = 53685,
    SPELL_APOCALYPSE                            = 53210,
    SPELL_TELEPORT_VISUAL                       = 52233,
    SPELL_LAY_ON_HANDS                          = 53778,
    SPELL_REBIRTH_OF_THE_ASHBRINGER             = 53702,
    SPELL_LIGHT_EXPLOSION                       = 41542,
    SPELL_TIRION_CHARGE                         = 53705,
    SPELL_PERMANENT_FEIGN_DEATH                 = 29266  // on named defenders who fell unconscious
};

enum LightOfDawnCreatures
{
    NPC_HIGHLORD_DARION_MOGRAINE                = 29173,
    NPC_KOLTIRA_DEATHWEAVER                     = 29199,
    NPC_THASSARIAN                              = 29200,
    NPC_ORBAZ_BLOODBANE                         = 29204,

    NPC_RAMPAGING_ABOMINATION                   = 29186,
    NPC_FLESH_BEHEMOTH                          = 29190,
    NPC_WARRIOR_OF_THE_FROZEN_WASTES            = 29206,
    NPC_VOLATILE_GHOUL                          = 29219,

    NPC_DEFENDER_OF_THE_LIGHT                   = 29174,
    NPC_HIGHLORD_TIRION_FORDRING                = 29175,
    NPC_KORFAX_CHAMPION_OF_THE_LIGHT            = 29176,
    NPC_COMMANDER_ELIGOR_DAWNBRINGER            = 29177,
    NPC_LORD_MAXWELL_TYROSUS                    = 29178,
    NPC_LEONID_BARTHALOMEW_THE_REVERED          = 29179,
    NPC_DUKE_NICHOLAS_ZVERENHOFF                = 29180,
    NPC_RAYNE                                   = 29181,
    NPC_RIMBLAT_EARTHSHATTER                    = 29182,

    NPC_THE_LICH_KING                           = 29183,
    NPC_HIGHLORD_ALEXANDROS_MOGRAINE            = 29227,
    NPC_DARION_MOGRAINE                         = 29228,
    NPC_LIGHT_OF_DAWN_CREDIT                    = 29245
};

enum LightOfDawnMisc
{
    GO_LIGHT_OF_DAWN                            = 191330,
    ITEM_ASHBRINGER                             = 13262,

    COUNTDOWN_MINUTES                           = 5,
    TOTAL_DEFENDERS                             = 300,
    TOTAL_SCOURGE                               = 10000,
    DEFENDERS_TO_FALL                           = 100,

    POINT_CHAPEL                                = 1,
    POINT_SCENE                                 = 2
};

enum LightOfDawnEvents
{
    EVENT_COUNTDOWN                             = 1,
    EVENT_GATHER,
    EVENT_KORFAX,
    EVENT_MAXWELL,
    EVENT_BATTLE_BEGINS,
    EVENT_TIRION,
    EVENT_SCENE,
    EVENT_RETURN,

    // Battle
    EVENT_REINFORCEMENTS,
    EVENT_TARGETS,
    EVENT_SPEECH,
    EVENT_WEAKNESS,
    EVENT_TIME_LIMIT,
    EVENT_ANTI_MAGIC_ZONE,
    EVENT_DEATH_STRIKE,
    EVENT_DEATH_EMBRACE,
    EVENT_ICY_TOUCH,
    EVENT_UNHOLY_BLIGHT
};

enum LightOfDawnStage
{
    STAGE_IDLE,
    STAGE_COUNTDOWN,
    STAGE_MARCH,
    STAGE_BATTLE,
    STAGE_SCENE,
    STAGE_FINISHED
};

struct LightOfDawnTroop
{
    uint32 Entry;
    uint32 Count;   // how many stand on the field at the same time
};

// The original battlefield held more of them, the number is a compromise with the load of the map
std::array<LightOfDawnTroop, 4> const ScourgeTroops =
{ {
    { NPC_VOLATILE_GHOUL,               14 },
    { NPC_RAMPAGING_ABOMINATION,        5 },
    { NPC_WARRIOR_OF_THE_FROZEN_WASTES, 4 },
    { NPC_FLESH_BEHEMOTH,               2 }
} };

uint32 const DefenderCount = 18;

std::array<uint32, 7> const NamedDefenders =
{
    NPC_KORFAX_CHAMPION_OF_THE_LIGHT, NPC_LORD_MAXWELL_TYROSUS, NPC_COMMANDER_ELIGOR_DAWNBRINGER, NPC_LEONID_BARTHALOMEW_THE_REVERED,
    NPC_DUKE_NICHOLAS_ZVERENHOFF, NPC_RAYNE, NPC_RIMBLAT_EARTHSHATTER
};

Position const ChapelBattle         = { 2295.0f, -5280.0f, 82.3f, 0.7f };
Position const ScourgeArrival       = { 2332.0f, -5252.0f, 82.0f, 3.9f };
Position const DefenderArrival      = { 2281.3f, -5304.0f, 85.9f, 1.53f };
Position const DarionChapel         = { 2319.24f, -5266.49f, 82.83f, 3.72f };
Position const OrbazFlight          = { 2371.0f, -5211.0f, 85.0f, 0.8f };

Position const TirionArrival        = { 2310.0f, -5292.0f, 82.9f, 3.3f };
Position const TirionChapel         = { 2281.335f, -5300.409f, 85.17f, 1.528f };
Position const TirionWatches        = { 2283.896f, -5287.914f, 83.066f, 1.55f };
Position const TirionStrikes        = { 2281.461f, -5263.014f, 81.164f, 1.8f };
Position const TirionHeals          = { 2262.277f, -5293.477f, 82.167f, 4.0f };
Position const TirionSpeech         = { 2269.511f, -5288.289f, 82.225f, 3.7f };

Position const DarionBeaten         = { 2280.73f, -5286.84f, 82.93f, 4.67f };
Position const DarionFather         = { 2280.81f, -5284.09f, 82.61f, 1.54f };
Position const DarionStrikes        = { 2281.46f, -5263.01f, 81.16f, 1.54f };
Position const DarionKicked         = { 2257.48f, -5296.7f, 82.17f, 0.7f };
Position const DarionThrows         = { 2261.24f, -5294.98f, 82.17f, 0.3f };
Position const DarionVow            = { 2259.34f, -5294.38f, 82.17f, 0.55f };

Position const KoltiraScene[2]      = { { 2289.259f, -5280.355f, 82.112f, 4.6f }, { 2289.02f, -5281.985f, 82.207f, 4.3f } };
Position const ThassarianScene[2]   = { { 2273.289f, -5273.675f, 81.701f, 4.7f }, { 2273.332f, -5275.544f, 81.849f, 5.1f } };

struct LightOfDawnPlace
{
    uint32 Entry;
    Position First;
    Position Second;
};

// The Argent Dawn arranges itself around Tirion
std::array<LightOfDawnPlace, 7> const DefenderPlaces =
{ {
    { NPC_KORFAX_CHAMPION_OF_THE_LIGHT,   { 2273.205f, -5288.848f, 82.617f, 0.3f }, { 2274.739f, -5287.926f, 82.684f, 0.3f } },
    { NPC_LORD_MAXWELL_TYROSUS,           { 2287.028f, -5309.644f, 87.253f, 1.7f }, { 2286.978f, -5308.025f, 86.83f, 1.8f } },
    { NPC_COMMANDER_ELIGOR_DAWNBRINGER,   { 2278.58f, -5316.933f, 88.319f, 1.5f },  { 2278.535f, -5315.479f, 88.08f, 1.5f } },
    { NPC_LEONID_BARTHALOMEW_THE_REVERED, { 2272.5f, -5309.0f, 86.0f, 1.2f },       { 2273.0f, -5307.5f, 86.0f, 1.2f } },
    { NPC_DUKE_NICHOLAS_ZVERENHOFF,       { 2291.5f, -5303.0f, 86.0f, 2.1f },       { 2291.0f, -5301.5f, 86.0f, 2.1f } },
    { NPC_RAYNE,                          { 2269.5f, -5302.5f, 84.5f, 0.9f },       { 2270.0f, -5301.0f, 84.5f, 0.9f } },
    { NPC_RIMBLAT_EARTHSHATTER,           { 2283.5f, -5318.5f, 88.3f, 1.6f },       { 2283.5f, -5317.0f, 88.3f, 1.6f } }
} };

// Four defenders surround the beaten Darion
std::array<Position, 4> const DefenderGuards =
{ {
    { 2275.8f, -5281.0f, 82.3f, 5.7f },
    { 2286.0f, -5279.5f, 82.2f, 4.0f },
    { 2277.0f, -5291.5f, 83.2f, 0.8f },
    { 2286.5f, -5290.5f, 83.3f, 2.5f }
} };

Position const AlexandrosScene[2]   = { { 2281.198f, -5257.397f, 80.224f, 4.66f }, { 2281.156f, -5259.934f, 80.647f, 4.66f } };
Position const ShadeScene[2]        = { { 2281.294f, -5281.895f, 82.445f, 1.35f }, { 2281.093f, -5263.013f, 81.125f, 1.54f } };
Position const LichKingArrival      = { 2281.313f, -5250.282f, 79.322f, 4.69f };
Position const LichKingForward      = { 2281.523f, -5261.058f, 80.877f, 4.69f };
Position const LichKingKicked       = { 2272.709f, -5255.552f, 78.226f, 5.2f };
Position const LichKingLast         = { 2273.972f, -5257.676f, 78.862f, 5.2f };

// 29173 - Highlord Darion Mograine
struct npc_highlord_darion_mograine : public ScriptedAI
{
    npc_highlord_darion_mograine(Creature* creature) : ScriptedAI(creature), _summons(creature), _stage(STAGE_IDLE), _step(0), _minutes(0),
        _fallenDefenders(0), _fallenScourge(0) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();

        _stage = STAGE_IDLE;
        _step = 0;
        _events.Reset();
        _battle.Reset();
        me->SetReactState(REACT_PASSIVE);
        ShowCountdown(false);
        SetWorldState(WORLD_STATE_BATTLE_IN_PROGRESS, 0);
        SetWorldState(WORLD_STATE_SHOW_FORCES_REMAINING, 0);
    }

    // The siege goes its own way, nothing of it may bring him home
    void EnterEvadeMode(EvadeReason why) override
    {
        if (_stage == STAGE_IDLE)
            ScriptedAI::EnterEvadeMode(why);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;
    }

    bool GossipHello(Player* player) override
    {
        if (_stage == STAGE_IDLE)
            return false;

        // the siege is on its way or just over, a new one cannot be started yet
        if (me->IsQuestGiver())
            player->PrepareQuestMenu(me->GetGUID());

        if (_stage == STAGE_COUNTDOWN && player->GetQuestStatus(QUEST_THE_LIGHT_OF_DAWN) == QUEST_STATUS_INCOMPLETE)
            Talk(SAY_DARION_SOON, player);

        SendGossipMenuFor(player, NPC_TEXT_LIGHT_OF_DAWN, me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_LIGHT_OF_DAWN || gossipListId != GOSSIP_OPTION_LIGHT_OF_DAWN)
            return false;

        CloseGossipMenuFor(player);
        if (_stage == STAGE_IDLE && player->GetQuestStatus(QUEST_THE_LIGHT_OF_DAWN) == QUEST_STATUS_INCOMPLETE)
            StartCountdown();
        return true;
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (_stage != STAGE_MARCH && _stage != STAGE_BATTLE)
            return;

        if (summon->GetEntry() == NPC_DEFENDER_OF_THE_LIGHT)
        {
            ++_fallenDefenders;
            SetWorldState(WORLD_STATE_FORCES_OF_THE_LIGHT_REMAINING, TOTAL_DEFENDERS - _fallenDefenders);
            if (_fallenDefenders == DEFENDERS_TO_FALL)
                _battle.RescheduleEvent(EVENT_TIME_LIMIT, 1ms);
        }
        else if (IsScourge(summon->GetEntry()))
        {
            ++_fallenScourge;
            SetWorldState(WORLD_STATE_FORCES_OF_THE_SCOURGE_REMAINING, TOTAL_SCOURGE - _fallenScourge);
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_CHAPEL && _stage == STAGE_MARCH)
            _events.RescheduleEvent(EVENT_BATTLE_BEGINS, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_COUNTDOWN:
                    Countdown();
                    break;
                case EVENT_GATHER:
                    Gather();
                    break;
                case EVENT_KORFAX:
                    TalkOf(NPC_KORFAX_CHAMPION_OF_THE_LIGHT, SAY_KORFAX_ARMIES);
                    break;
                case EVENT_MAXWELL:
                    TalkOf(NPC_LORD_MAXWELL_TYROSUS, SAY_MAXWELL_STAND_FAST);
                    break;
                case EVENT_BATTLE_BEGINS:
                    StartBattle();
                    break;
                case EVENT_TIRION:
                    EndBattle();
                    break;
                case EVENT_SCENE:
                    if (Milliseconds next = PlayScene(_step++); next != 0ms)
                        _events.ScheduleEvent(EVENT_SCENE, next);
                    break;
                case EVENT_RETURN:
                    Return();
                    return;
                default:
                    break;
            }
        }

        if (_stage == STAGE_BATTLE)
            UpdateBattle(diff);
    }

private:
    // ******* Before the battle *******
    void StartCountdown()
    {
        _stage = STAGE_COUNTDOWN;
        _minutes = COUNTDOWN_MINUTES;
        me->setActive(true);
        Talk(SAY_DARION_RALLY);
        ShowCountdown(true);
        _events.ScheduleEvent(EVENT_COUNTDOWN, 1min);
    }

    void Countdown()
    {
        --_minutes;
        if (_minutes)
        {
            ShowCountdown(true);
            if (_minutes == 3)
                Talk(SAY_DARION_STAND_READY);
            else if (_minutes == 2)
                Talk(SAY_DARION_SKY_WEEPS);
            _events.ScheduleEvent(EVENT_COUNTDOWN, 1min);
            return;
        }

        // everybody went away in the meantime
        if (!IsAnyoneHere())
        {
            Return();
            return;
        }

        _stage = STAGE_MARCH;
        _step = 0;
        _fallenDefenders = 0;
        _fallenScourge = 0;
        ShowCountdown(false);
        SetWorldState(WORLD_STATE_BATTLE_IN_PROGRESS, 1);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        Talk(SAY_DARION_DEATH_MARCH);

        for (uint32 entry : { NPC_KOLTIRA_DEATHWEAVER, NPC_THASSARIAN, NPC_ORBAZ_BLOODBANE })
        {
            ObjectGuid& guid = _captains[entry - NPC_KOLTIRA_DEATHWEAVER];
            guid.Clear();
            if (Creature* captain = me->FindNearestCreature(entry, 50.0f))
                guid = captain->GetGUID();
        }

        _events.ScheduleEvent(EVENT_GATHER, 8s);
    }

    void Gather()
    {
        uint32 const step = _step++;
        if (step == 0)
        {
            Talk(SAY_DARION_HEAR_THE_CALL);
            _events.ScheduleEvent(EVENT_GATHER, 10s);
        }
        else if (step == 1)
        {
            Talk(SAY_DARION_RISE);
            _events.ScheduleEvent(EVENT_GATHER, 2s);
        }
        else if (step < 10)
        {
            // the dead rise around him
            DoCastSelf(SPELL_RISE, true);
            for (LightOfDawnTroop const& troop : ScourgeTroops)
                for (uint32 i = 0; i < troop.Count; ++i)
                    if (i % 8 == step - 2)
                        SummonAt(troop.Entry, me->GetPosition(), 20.0f);
            _events.ScheduleEvent(EVENT_GATHER, 500ms);
        }
        else if (step == 10)
        {
            Talk(SAY_DARION_CHARGE);
            _events.ScheduleEvent(EVENT_GATHER, 7s);
        }
        else
            Charge();
    }

    void Charge()
    {
        SetWorldState(WORLD_STATE_BATTLE_IN_PROGRESS, 0);
        SetWorldState(WORLD_STATE_FORCES_OF_THE_LIGHT_REMAINING, TOTAL_DEFENDERS);
        SetWorldState(WORLD_STATE_FORCES_OF_THE_SCOURGE_REMAINING, TOTAL_SCOURGE);
        SetWorldState(WORLD_STATE_SHOW_FORCES_REMAINING, 1);

        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                SendToChapel(summon);

        for (ObjectGuid const& guid : _captains)
            if (Creature* captain = ObjectAccessor::GetCreature(*me, guid))
                SendToChapel(captain);

        // the defenders wait before the chapel
        for (uint32 i = 0; i < DefenderCount; ++i)
            SummonAt(NPC_DEFENDER_OF_THE_LIGHT, ChapelBattle, 14.0f);
        for (uint32 entry : NamedDefenders)
            SummonAt(entry, DefenderArrival, 8.0f);

        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_CHAPEL, DarionChapel);
        _events.ScheduleEvent(EVENT_KORFAX, 6s);
        _events.ScheduleEvent(EVENT_MAXWELL, 12s);
        _events.ScheduleEvent(EVENT_BATTLE_BEGINS, 45s); // when something holds him on the way
    }

    // ******* The battle *******
    void StartBattle()
    {
        if (_stage != STAGE_MARCH)
            return;

        _stage = STAGE_BATTLE;
        _events.Reset();
        if (me->GetExactDist2d(&DarionChapel) > 10.0f)
            me->NearTeleportTo(DarionChapel);

        me->Dismount();
        me->SetHomePosition(ChapelBattle);
        me->SetImmuneToNPC(false);
        me->SetReactState(REACT_AGGRESSIVE);
        DoCastSelf(SPELL_THE_MIGHT_OF_MOGRAINE, true);

        for (ObjectGuid const& guid : _captains)
            if (Creature* captain = ObjectAccessor::GetCreature(*me, guid))
                captain->Dismount();

        _battle.Reset();
        _battle.ScheduleEvent(EVENT_REINFORCEMENTS, 1s);
        _battle.ScheduleEvent(EVENT_TARGETS, 1s);
        _battle.ScheduleEvent(EVENT_SPEECH, 10s);
        _battle.ScheduleEvent(EVENT_WEAKNESS, 1min);
        _battle.ScheduleEvent(EVENT_TIME_LIMIT, 10min);
        _battle.ScheduleEvent(EVENT_ANTI_MAGIC_ZONE, 1s, 6s);
        _battle.ScheduleEvent(EVENT_DEATH_STRIKE, 5s, 10s);
        _battle.ScheduleEvent(EVENT_DEATH_EMBRACE, 5s, 10s);
        _battle.ScheduleEvent(EVENT_ICY_TOUCH, 5s, 10s);
        _battle.ScheduleEvent(EVENT_UNHOLY_BLIGHT, 5s, 10s);
    }

    void UpdateBattle(uint32 diff)
    {
        _battle.Update(diff);

        if (me->GetVictim() && !me->IsValidAttackTarget(me->GetVictim()))
            me->AttackStop();

        while (uint32 eventId = _battle.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_REINFORCEMENTS:
                    SendReinforcements();
                    _battle.ScheduleEvent(EVENT_REINFORCEMENTS, 1s);
                    break;
                case EVENT_TARGETS:
                    AssignTargets();
                    _battle.ScheduleEvent(EVENT_TARGETS, 3s);
                    break;
                case EVENT_SPEECH:
                    Talk(SAY_DARION_BATTLE);
                    _battle.ScheduleEvent(EVENT_SPEECH, 15s, 20s);
                    break;
                case EVENT_WEAKNESS:
                    // the holy ground drains the knights when half of the needed defenders lie dead
                    if (_fallenDefenders >= DEFENDERS_TO_FALL / 2)
                        if (Creature* captain = ObjectAccessor::GetCreature(*me, _captains[urand(0, 1)]))
                            captain->AI()->Talk(SAY_CAPTAIN_WEAK);
                    _battle.ScheduleEvent(EVENT_WEAKNESS, 12s, 20s);
                    break;
                case EVENT_TIME_LIMIT:
                    SummonTirion();
                    break;
                case EVENT_ANTI_MAGIC_ZONE:
                    DoCastSelf(SPELL_ANTI_MAGIC_ZONE);
                    _battle.ScheduleEvent(EVENT_ANTI_MAGIC_ZONE, 25s, 30s);
                    break;
                case EVENT_DEATH_STRIKE:
                    DoCastVictim(SPELL_DEATH_STRIKE);
                    _battle.ScheduleEvent(EVENT_DEATH_STRIKE, 5s, 10s);
                    break;
                case EVENT_DEATH_EMBRACE:
                    if (me->GetVictim())
                        DoCastSelf(SPELL_DEATH_EMBRACE);
                    _battle.ScheduleEvent(EVENT_DEATH_EMBRACE, 5s, 10s);
                    break;
                case EVENT_ICY_TOUCH:
                    DoCastVictim(SPELL_ICY_TOUCH);
                    _battle.ScheduleEvent(EVENT_ICY_TOUCH, 5s, 10s);
                    break;
                case EVENT_UNHOLY_BLIGHT:
                    DoCastSelf(SPELL_UNHOLY_BLIGHT);
                    _battle.ScheduleEvent(EVENT_UNHOLY_BLIGHT, 30s, 60s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

    void SendReinforcements()
    {
        std::unordered_map<uint32, uint32> alive;
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive())
                    ++alive[summon->GetEntry()];

        for (LightOfDawnTroop const& troop : ScourgeTroops)
            if (alive[troop.Entry] < troop.Count)
                SendToChapel(SummonAt(troop.Entry, ScourgeArrival, 8.0f));

        for (uint32 i = alive[NPC_DEFENDER_OF_THE_LIGHT]; i < DefenderCount && i < alive[NPC_DEFENDER_OF_THE_LIGHT] + 2; ++i)
            SendToChapel(SummonAt(NPC_DEFENDER_OF_THE_LIGHT, DefenderArrival, 5.0f));

        // the heroes of both sides see the end of the day
        for (ObjectGuid const& guid : _captains)
            if (Creature* captain = ObjectAccessor::GetCreature(*me, guid))
                if (captain->IsAlive())
                {
                    if (captain->HealthBelowPct(40))
                        captain->SetFullHealth();
                    captain->Dismount(); // the horse of the creature addon comes back with every evade
                }
        if (HealthBelowPct(40))
            me->SetFullHealth();
    }

    void AssignTargets()
    {
        std::vector<Creature*> scourge, defenders;
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive() && !summon->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
                    (IsScourge(summon->GetEntry()) ? scourge : defenders).push_back(summon);

        for (ObjectGuid const& guid : _captains)
            if (Creature* captain = ObjectAccessor::GetCreature(*me, guid))
                if (captain->IsAlive())
                    scourge.push_back(captain);
        scourge.push_back(me);

        auto assign = [](std::vector<Creature*> const& fighters, std::vector<Creature*> const& enemies)
        {
            if (enemies.empty())
                return;

            for (Creature* fighter : fighters)
            {
                Unit* victim = fighter->GetVictim();
                if (victim && victim->IsAlive() && fighter->IsValidAttackTarget(victim))
                    continue;

                // the nearest of three, so that they do not all run to the same enemy
                Creature* target = nullptr;
                for (uint8 i = 0; i < 3; ++i)
                {
                    Creature* enemy = Trinity::Containers::SelectRandomContainerElement(enemies);
                    if (!target || fighter->GetExactDist2d(enemy) < fighter->GetExactDist2d(target))
                        target = enemy;
                }

                if (fighter->IsAIEnabled() && fighter->HasReactState(REACT_AGGRESSIVE))
                    fighter->AI()->AttackStart(target);
            }
        };

        assign(scourge, defenders);
        assign(defenders, scourge);
    }

    void SummonTirion()
    {
        if (GetSummon(NPC_HIGHLORD_TIRION_FORDRING))
            return;

        // The horse of the creature template brings him to the chapel
        if (Creature* tirion = SummonAt(NPC_HIGHLORD_TIRION_FORDRING, TirionArrival, 0.0f))
        {
            tirion->SetFaction(me->GetFaction());
            SetMainHand(tirion, 0);
            tirion->AI()->Talk(SAY_TIRION_CANNOT_WIN);
            tirion->SetWalk(false);
            tirion->GetMotionMaster()->MovePoint(POINT_SCENE, TirionChapel);
        }
        _events.ScheduleEvent(EVENT_TIRION, 6s);
    }

    void EndBattle()
    {
        _stage = STAGE_SCENE;
        _step = 0;
        _battle.Reset();
        SetWorldState(WORLD_STATE_SHOW_FORCES_REMAINING, 0);

        CalmDown(me);
        me->SetImmuneToNPC(true);
        // the players keep the Might of Mograine until the last blow is struck
        DoCastSelf(SPELL_THE_MIGHT_OF_MOGRAINE, true);

        for (ObjectGuid const& guid : _captains)
        {
            Creature* captain = ObjectAccessor::GetCreature(*me, guid);
            if (!captain)
                continue;

            if (!captain->IsAlive())
                captain->Respawn(true);
            CalmDown(captain);
            captain->Dismount();
        }

        // the Light destroys the army, the simple defenders step back
        GuidList const summons(_summons.begin(), _summons.end());
        for (ObjectGuid const& guid : summons)
        {
            Creature* summon = ObjectAccessor::GetCreature(*me, guid);
            if (!summon || summon->GetEntry() == NPC_HIGHLORD_TIRION_FORDRING)
                continue;

            if (IsScourge(summon->GetEntry()))
            {
                if (summon->IsAlive())
                    summon->KillSelf();
            }
            else if (summon->GetEntry() == NPC_DEFENDER_OF_THE_LIGHT)
            {
                CalmDown(summon);
                summon->SetFaction(me->GetFaction());
                summon->DespawnOrUnsummon(1s);
            }
            else
            {
                summon->RemoveAurasDueToSpell(SPELL_PERMANENT_FEIGN_DEATH);
                CalmDown(summon);
                summon->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                summon->SetFaction(me->GetFaction());
                summon->SetFullHealth();
            }
        }

        if (Creature* tirion = GetSummon(NPC_HIGHLORD_TIRION_FORDRING))
            tirion->Dismount();
        if (Creature* orbaz = GetCaptain(NPC_ORBAZ_BLOODBANE))
            orbaz->AI()->Talk(SAY_ORBAZ_TRAP);

        _events.ScheduleEvent(EVENT_SCENE, 3s);
    }

    // ******* The scene *******
    // Plays one step and returns the time until the next one
    Milliseconds PlayScene(uint32 step)
    {
        Creature* tirion = GetSummon(NPC_HIGHLORD_TIRION_FORDRING);
        Creature* alexandros = GetSummon(NPC_HIGHLORD_ALEXANDROS_MOGRAINE);
        Creature* shade = GetSummon(NPC_DARION_MOGRAINE);
        Creature* lichKing = GetSummon(NPC_THE_LICH_KING);
        Creature* koltira = GetCaptain(NPC_KOLTIRA_DEATHWEAVER);
        Creature* thassarian = GetCaptain(NPC_THASSARIAN);

        auto say = [](Creature* speaker, uint8 text)
        {
            if (speaker)
                speaker->AI()->Talk(text);
        };

        auto move = [](Creature* walker, Position const& pos, bool walk)
        {
            if (!walker)
                return;

            walker->SetWalk(walk);
            walker->SetHomePosition(pos);
            walker->GetMotionMaster()->MovePoint(POINT_SCENE, pos);
        };

        switch (step)
        {
            case 0: // The Light pulls the death knights before the chapel
                me->RemoveAurasDueToSpell(SPELL_THE_MIGHT_OF_MOGRAINE);
                if (Creature* orbaz = GetCaptain(NPC_ORBAZ_BLOODBANE))
                {
                    orbaz->AI()->Talk(EMOTE_ORBAZ_FLEES);
                    move(orbaz, OrbazFlight, false);
                    orbaz->DespawnOrUnsummon(10s);
                }
                if (tirion)
                    tirion->SetFacingTo(TirionChapel.GetOrientation());
                say(tirion, SAY_TIRION_BRING_THEM);
                for (Creature* knight : { static_cast<Creature*>(me), koltira, thassarian })
                    if (knight)
                        knight->CastSpell(knight, SPELL_THE_LIGHT_OF_DAWN, true);
                move(me, DarionFather, false);
                move(koltira, KoltiraScene[0], false);
                move(thassarian, ThassarianScene[0], false);
                for (LightOfDawnPlace const& place : DefenderPlaces)
                    move(GetSummon(place.Entry), place.First, false);
                return 7s;
            case 1:
                PlaceAt(me, DarionFather);
                PlaceAt(koltira, KoltiraScene[0]);
                PlaceAt(thassarian, ThassarianScene[0]);
                for (Creature* knight : { koltira, thassarian })
                    if (knight)
                        knight->Dismount();
                for (Position const& guard : DefenderGuards)
                    if (Creature* defender = me->SummonCreature(NPC_DEFENDER_OF_THE_LIGHT, guard, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 60000))
                    {
                        defender->SetFaction(me->GetFaction());
                        defender->SetReactState(REACT_PASSIVE);
                        defender->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                        defender->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY2H);
                    }
                for (LightOfDawnPlace const& place : DefenderPlaces)
                {
                    PlaceAt(GetSummon(place.Entry), place.First);
                    move(GetSummon(place.Entry), place.Second, true);
                }
                move(me, DarionBeaten, true);
                move(koltira, KoltiraScene[1], true);
                move(thassarian, ThassarianScene[1], true);
                return 3s;
            case 2:
                Talk(EMOTE_DARION_KNEELS);
                for (Creature* knight : { static_cast<Creature*>(me), koltira, thassarian })
                    if (knight)
                    {
                        knight->RemoveAurasDueToSpell(SPELL_THE_LIGHT_OF_DAWN);
                        knight->SetStandState(UNIT_STAND_STATE_KNEEL);
                        if (tirion)
                            knight->SetFacingToObject(tirion);
                    }
                for (LightOfDawnPlace const& place : DefenderPlaces)
                    if (Creature* defender = GetSummon(place.Entry))
                        defender->SetFacingTo(place.Second.GetOrientation());
                for (uint32 entry : { NPC_KORFAX_CHAMPION_OF_THE_LIGHT, NPC_LORD_MAXWELL_TYROSUS })
                    if (Creature* defender = GetSummon(entry))
                        defender->SetStandState(UNIT_STAND_STATE_KNEEL);
                return 3s;
            case 3:
                Talk(SAY_DARION_STAND_DOWN);
                return 10s;
            case 4:
                say(tirion, SAY_TIRION_LEARNED_NOTHING);
                return 21s;
            case 5:
                say(tirion, SAY_TIRION_BENEATH_THE_CHAPEL);
                return 13s;
            case 6:
                say(tirion, SAY_TIRION_LOST_SOULS);
                return 13s;
            case 7:
                Talk(SAY_DARION_SAVE_YOUR_BREATH);
                return 7s;
            case 8: // The memory of Alexandros
                alexandros = me->SummonCreature(NPC_HIGHLORD_ALEXANDROS_MOGRAINE, AlexandrosScene[0], TEMPSUMMON_MANUAL_DESPAWN);
                if (alexandros)
                    alexandros->CastSpell(alexandros, SPELL_ALEXANDROS_MOGRAINE_SPAWN, true);
                me->SetStandState(UNIT_STAND_STATE_STAND);
                move(me, DarionFather, true);
                return 4s;
            case 9:
                say(alexandros, SAY_ALEXANDROS_MY_SON);
                move(alexandros, AlexandrosScene[1], true);
                if (alexandros)
                    me->SetFacingToObject(alexandros);
                return 5s;
            case 10:
                Talk(SAY_DARION_FATHER);
                return 5s;
            case 11:
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                Talk(SAY_DARION_ARGH);
                return 5s;
            case 12:
                shade = me->SummonCreature(NPC_DARION_MOGRAINE, ShadeScene[0], TEMPSUMMON_MANUAL_DESPAWN);
                say(shade, SAY_SHADE_RETURNED);
                return 4s;
            case 13:
                move(shade, ShadeScene[1], false);
                return 5s;
            case 14:
                say(shade, EMOTE_SHADE_HUGS);
                return 3s;
            case 15:
                say(shade, SAY_SHADE_LONG_TIME);
                return 6s;
            case 16:
                say(alexandros, SAY_ALEXANDROS_KEPT_ME_AWAY);
                return 8s;
            case 17:
                say(shade, SAY_SHADE_JOIN_YOU);
                move(tirion, TirionWatches, true);
                return 8s;
            case 18:
                say(alexandros, SAY_ALEXANDROS_BARELY_OF_AGE);
                if (tirion)
                    tirion->SetFacingTo(TirionWatches.GetOrientation());
                return 15s;
            case 19:
                say(shade, SAY_SHADE_ON_MY_FEET);
                return 11s;
            case 20:
                say(alexandros, SAY_ALEXANDROS_ASHBRINGER);
                return 5s;
            case 21:
                if (shade)
                    shade->DespawnOrUnsummon();
                return 24s;
            case 22:
                say(alexandros, SAY_ALEXANDROS_DO_NOT_FORGET);
                return 6s;
            case 23: // The Lich King
                lichKing = me->SummonCreature(NPC_THE_LICH_KING, LichKingArrival, TEMPSUMMON_MANUAL_DESPAWN);
                say(lichKing, SAY_LICH_KING_TOUCHING);
                if (lichKing)
                    lichKing->CastSpell(alexandros, SPELL_SOUL_FEAST_ALEXANDROS, false);
                return 3s;
            case 24:
                if (alexandros)
                    alexandros->DespawnOrUnsummon();
                if (lichKing)
                    lichKing->InterruptNonMeleeSpells(false);
                say(lichKing, SAY_LICH_KING_MINE_NOW);
                return 4s;
            case 25:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                Talk(SAY_DARION_BETRAYED);
                move(lichKing, LichKingForward, true);
                return 6s;
            case 26:
                me->SetSpeedRate(MOVE_RUN, 3.0f);
                move(me, DarionStrikes, false);
                return 1200ms;
            case 27:
                me->HandleEmoteCommand(EMOTE_ONESHOT_SPECIALATTACK1H);
                return 1s;
            case 28: // swats him away
                if (lichKing)
                    lichKing->HandleEmoteCommand(EMOTE_ONESHOT_KICK);
                say(lichKing, SAY_LICH_KING_PATHETIC);
                me->SetSpeedRate(MOVE_RUN, me->GetCreatureTemplate()->speed_run);
                me->SetHomePosition(DarionKicked);
                me->GetMotionMaster()->MoveJump(DarionKicked, 25.0f, 12.0f);
                return 2500ms;
            case 29:
                PlaceAt(me, DarionKicked);
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                return 3s;
            case 30:
                if (tirion && lichKing)
                    tirion->SetFacingToObject(lichKing);
                say(tirion, SAY_TIRION_MONSTER);
                return 8s;
            case 31:
                if (tirion && lichKing)
                    lichKing->SetFacingToObject(tirion);
                say(lichKing, SAY_LICH_KING_YOU_WERE_RIGHT);
                return 15s;
            case 32:
                say(lichKing, SAY_LICH_KING_EXPOSED);
                return 17s;
            case 33:
                if (lichKing && tirion)
                    lichKing->CastSpell(tirion, SPELL_SOUL_FEAST_TIRION, false);
                if (tirion)
                    tirion->SetStandState(UNIT_STAND_STATE_KNEEL);
                say(tirion, EMOTE_TIRION_GASPS);
                return 4s;
            case 34:
                say(GetSummon(NPC_LORD_MAXWELL_TYROSUS), SAY_MAXWELL_ATTACK);
                if (lichKing)
                    for (Creature* defender : GetDefenders())
                    {
                        defender->SetStandState(UNIT_STAND_STATE_STAND);
                        defender->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY1H);
                        defender->SetWalk(false);
                        defender->GetMotionMaster()->MovePoint(POINT_SCENE, lichKing->GetNearPosition(4.0f, frand(-1.2f, 1.2f)));
                    }
                return 3s;
            case 35:
                say(lichKing, SAY_LICH_KING_APOCALYPSE);
                if (lichKing)
                {
                    lichKing->InterruptNonMeleeSpells(false);
                    lichKing->CastSpell(lichKing, SPELL_APOCALYPSE, false);
                }
                return 2500ms;
            case 36: // kills the simple defenders, the others are thrown back
                for (Creature* defender : GetDefenders())
                {
                    defender->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
                    if (defender->GetEntry() == NPC_DEFENDER_OF_THE_LIGHT)
                        defender->KillSelf();
                    else
                        defender->SetStandState(UNIT_STAND_STATE_DEAD);
                }
                return 3s;
            case 37:
                Talk(SAY_DARION_NOT_TODAY);
                return 5s;
            case 38:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                Talk(SAY_DARION_TIRION);
                move(me, DarionThrows, true);
                return 2500ms;
            case 39: // throws the blade
                if (tirion)
                    me->SetFacingToObject(tirion);
                SetMainHand(me, 0);
                me->CastSpell(tirion, SPELL_ASHBRINGER, true);
                return 1500ms;
            case 40:
                Talk(EMOTE_DARION_COLLAPSES);
                me->SetStandState(UNIT_STAND_STATE_DEAD);
                if (lichKing)
                    lichKing->InterruptNonMeleeSpells(false);
                if (tirion)
                {
                    tirion->RemoveAurasDueToSpell(SPELL_SOUL_FEAST_TIRION);
                    tirion->SetStandState(UNIT_STAND_STATE_STAND);
                    SetMainHand(tirion, ITEM_ASHBRINGER);
                    tirion->CastSpell(tirion, SPELL_REBIRTH_OF_THE_ASHBRINGER, true);
                }
                return 2s;
            case 41:
                me->SummonGameObject(GO_LIGHT_OF_DAWN, TirionWatches, QuaternionData(), 30);
                if (tirion)
                {
                    tirion->RemoveAurasDueToSpell(SPELL_REBIRTH_OF_THE_ASHBRINGER);
                    tirion->CastSpell(tirion, SPELL_LIGHT_EXPLOSION, true);
                    tirion->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
                }
                return 2500ms;
            case 42:
                say(tirion, SAY_TIRION_ARTHAS);
                return 4s;
            case 43:
                say(lichKing, SAY_LICH_KING_WHAT_IS_THIS);
                return 5s;
            case 44:
                say(tirion, SAY_TIRION_YOUR_END);
                return 1s;
            case 45:
                if (tirion)
                {
                    tirion->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY2H);
                    tirion->SetSpeedRate(MOVE_RUN, 3.0f);
                    move(tirion, TirionStrikes, false);
                }
                return 1200ms;
            case 46: // the blow throws the Lich King back
                if (tirion)
                    tirion->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK2HTIGHT);
                if (lichKing)
                    lichKing->GetMotionMaster()->MoveJump(LichKingKicked, 18.0f, 6.0f);
                return 1500ms;
            case 47:
                say(lichKing, SAY_LICH_KING_IMPOSSIBLE);
                move(lichKing, LichKingLast, true);
                return 3s;
            case 48:
                if (lichKing)
                    lichKing->SetStandState(UNIT_STAND_STATE_KNEEL);
                return 4s;
            case 49:
                if (lichKing)
                {
                    lichKing->SetStandState(UNIT_STAND_STATE_STAND);
                    if (tirion)
                        lichKing->SetFacingToObject(tirion);
                }
                say(lichKing, SAY_LICH_KING_NOT_OVER);
                return 6s;
            case 50:
                say(lichKing, SAY_LICH_KING_HOLY_GROUND);
                return 9s;
            case 51:
                if (lichKing)
                    lichKing->CastSpell(lichKing, SPELL_TELEPORT_VISUAL, false);
                return 1500ms;
            case 52: // Tirion runs to Darion
                if (lichKing)
                    lichKing->DespawnOrUnsummon();
                if (tirion)
                {
                    tirion->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
                    tirion->SetSpeedRate(MOVE_RUN, tirion->GetCreatureTemplate()->speed_run);
                }
                move(tirion, TirionHeals, false);
                for (LightOfDawnPlace const& place : DefenderPlaces)
                    if (Creature* defender = GetSummon(place.Entry))
                    {
                        defender->SetStandState(UNIT_STAND_STATE_STAND);
                        move(defender, place.Second, false);
                    }
                return 6s;
            case 53:
                PlaceAt(tirion, TirionHeals);
                if (tirion)
                {
                    tirion->SetFacingToObject(me);
                    tirion->CastSpell(me, SPELL_LAY_ON_HANDS, true);
                }
                me->SetFullHealth();
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                return 3s;
            case 54:
                say(tirion, SAY_TIRION_RISE);
                for (Creature* defender : GetDefenders())
                    defender->SetFacingToObject(me);
                return 5s;
            case 55:
                move(tirion, TirionSpeech, true);
                return 5500ms;
            case 56:
                if (tirion)
                    tirion->SetFacingToObject(me);
                if (koltira)
                    koltira->SetStandState(UNIT_STAND_STATE_STAND);
                if (thassarian)
                    thassarian->SetStandState(UNIT_STAND_STATE_STAND);
                say(tirion, SAY_TIRION_TRAGEDY);
                return 15s;
            case 57:
                say(tirion, SAY_TIRION_VIGILANT);
                return 7s;
            case 58:
                say(tirion, SAY_TIRION_ANSWER);
                return 10s;
            case 59:
                say(tirion, SAY_TIRION_PROMISE);
                return 11s;
            case 60:
                say(tirion, SAY_TIRION_UNION);
                return 10s;
            case 61:
                say(tirion, SAY_TIRION_ICECROWN);
                return 8s;
            case 62:
                say(tirion, SAY_TIRION_ARGENT_CRUSADE);
                return 8s;
            case 63:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                move(me, DarionVow, true);
                return 2s;
            case 64:
                if (tirion)
                    me->SetFacingToObject(tirion);
                Talk(SAY_DARION_VOW);
                return 10s;
            default:
                Finish();
                return 0ms;
        }
    }

    void Finish()
    {
        _stage = STAGE_FINISHED;
        me->SummonGameObject(GO_LIGHT_OF_DAWN, TirionWatches, QuaternionData(), 180);

        // everybody who came to the finale has done his part, the fallen too
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !player->IsInPhase(me) || !player->IsWithinDist2d(me, 100.0f))
                continue;

            if (player->IsAlive())
                player->CastSpell(player, SPELL_THE_LIGHT_OF_DAWN_CREDIT, true);
            else
                player->KilledMonsterCredit(NPC_LIGHT_OF_DAWN_CREDIT);
        }

        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        _events.ScheduleEvent(EVENT_RETURN, 3min);
    }

    // Everybody goes back to the hill, the next siege can begin
    void Return()
    {
        _summons.DespawnAll();
        for (ObjectGuid const& guid : _captains)
            if (Creature* captain = ObjectAccessor::GetCreature(*me, guid))
                captain->DespawnOrUnsummon(0ms, 3s);

        ShowCountdown(false);
        SetWorldState(WORLD_STATE_BATTLE_IN_PROGRESS, 0);
        SetWorldState(WORLD_STATE_SHOW_FORCES_REMAINING, 0);
        me->DespawnOrUnsummon(0ms, 3s);
    }

    // ******* Helpers *******
    void SetWorldState(int32 worldState, int32 value)
    {
        sWorldStateMgr->SetValue(worldState, value, false, me->GetMap());
    }

    void ShowCountdown(bool show)
    {
        SetWorldState(WORLD_STATE_MINUTES_UNTIL_BATTLE, show ? _minutes : 0);
        SetWorldState(WORLD_STATE_SHOW_MINUTES_UNTIL_BATTLE, show ? 1 : 0);
    }

    bool IsAnyoneHere() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsInPhase(me) && player->GetQuestStatus(QUEST_THE_LIGHT_OF_DAWN) == QUEST_STATUS_INCOMPLETE)
                    return true;
        return false;
    }

    static bool IsScourge(uint32 entry)
    {
        return std::any_of(ScourgeTroops.begin(), ScourgeTroops.end(), [entry](LightOfDawnTroop const& troop) { return troop.Entry == entry; });
    }

    Creature* GetSummon(uint32 entry) const
    {
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == entry)
                return ObjectAccessor::GetCreature(*me, guid);
        return nullptr;
    }

    Creature* GetCaptain(uint32 entry) const
    {
        return ObjectAccessor::GetCreature(*me, _captains[entry - NPC_KOLTIRA_DEATHWEAVER]);
    }

    std::vector<Creature*> GetDefenders() const
    {
        std::vector<Creature*> defenders;
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() >= NPC_DEFENDER_OF_THE_LIGHT && guid.GetEntry() <= NPC_RIMBLAT_EARTHSHATTER && guid.GetEntry() != NPC_HIGHLORD_TIRION_FORDRING)
                if (Creature* defender = ObjectAccessor::GetCreature(*me, guid))
                    if (defender->IsAlive())
                        defenders.push_back(defender);
        return defenders;
    }

    void TalkOf(uint32 entry, uint8 text)
    {
        if (Creature* speaker = GetSummon(entry))
            speaker->AI()->Talk(text);
    }

    Creature* SummonAt(uint32 entry, Position const& center, float radius)
    {
        Position pos = center;
        if (radius > 0.0f)
        {
            pos.m_positionX += frand(-radius, radius);
            pos.m_positionY += frand(-radius, radius);
            pos.m_positionZ += 3.0f;
            me->UpdateGroundPositionZ(pos.m_positionX, pos.m_positionY, pos.m_positionZ);
        }

        Creature* summon = me->SummonCreature(entry, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000);
        if (!summon)
            return nullptr;

        summon->SetWalk(false);
        if (IsScourge(entry))
            summon->SetFaction(FACTION_UNDEAD_SCOURGE_3);
        else if (entry != NPC_HIGHLORD_TIRION_FORDRING)
            summon->SetFaction(FACTION_SCARLET_CRUSADE);
        return summon;
    }

    void SendToChapel(Creature* fighter)
    {
        if (!fighter)
            return;

        Position pos = ChapelBattle;
        pos.m_positionX += frand(-10.0f, 10.0f);
        pos.m_positionY += frand(-10.0f, 10.0f);
        pos.m_positionZ += 3.0f;
        me->UpdateGroundPositionZ(pos.m_positionX, pos.m_positionY, pos.m_positionZ);

        fighter->SetHomePosition(pos);
        fighter->SetWalk(false);
        fighter->GetMotionMaster()->MovePoint(POINT_CHAPEL, pos);
    }

    static void CalmDown(Creature* fighter)
    {
        fighter->SetReactState(REACT_PASSIVE);
        fighter->RemoveAllAuras();
        fighter->InterruptNonMeleeSpells(false);
        fighter->CombatStop(true);
        fighter->GetMotionMaster()->Clear();
    }

    static void SetMainHand(Creature* fighter, uint32 item)
    {
        fighter->SetUInt32Value(UNIT_VIRTUAL_ITEM_SLOT_ID, item);
    }

    // Who was held up on the way stands there now
    static void PlaceAt(Creature* walker, Position const& pos)
    {
        if (walker && walker->GetExactDist2d(&pos) > 3.0f)
            walker->NearTeleportTo(pos);
    }

    EventMap _events;
    EventMap _battle;
    SummonList _summons;
    std::array<ObjectGuid, NPC_ORBAZ_BLOODBANE - NPC_KOLTIRA_DEATHWEAVER + 1> _captains;
    LightOfDawnStage _stage;
    uint32 _step;
    int32 _minutes;
    int32 _fallenDefenders;
    int32 _fallenScourge;
};

// 29175 - Highlord Tirion Fordring
// 29183 - The Lich King
struct npc_the_lich_king_tirion_dawn : public ScriptedAI
{
    npc_the_lich_king_tirion_dawn(Creature* creature) : ScriptedAI(creature) { }

    // They only play their part of the scene
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};
}

void AddSC_the_scarlet_enclave_chapter_5()
{
    using namespace TheScarletEnclave::Chapter3;
    RegisterCreatureAI(npc_highlord_darion_mograine);
    RegisterCreatureAI(npc_the_lich_king_tirion_dawn);
}
