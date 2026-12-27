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
#include "Containers.h"
#include "CreatureTextMgr.h"
#include "GameObject.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedEscortAI.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"

namespace TheScarletEnclave::Chapter2
{
/*######
## npc_koltira_deathweaver
## Quest 12727 "Bloody Breakout"
######*/

enum Koltira
{
    SAY_BREAKOUT_WEAPONS            = 0,
    SAY_BREAKOUT_BARRIER            = 1,
    SAY_BREAKOUT_WAVE_1             = 2,
    SAY_BREAKOUT_WAVE_2             = 3,
    SAY_BREAKOUT_WAVE_3             = 4,
    SAY_BREAKOUT_VALROTH            = 5,
    SAY_BREAKOUT_STAY_INSIDE        = 6,
    SAY_BREAKOUT_VALROTH_DEAD       = 7,
    SAY_BREAKOUT_LEAVE              = 8,
    YELL_BREAKOUT_TAUNT             = 9,
    SAY_BREAKOUT_START              = 10,

    // High Inquisitor Valroth upstairs
    YELL_UPSTAIRS_CHAIN_THEM        = 0,
    YELL_UPSTAIRS_BE_CLEANSED       = 1,
    YELL_UPSTAIRS_PURGE             = 2,

    SPELL_KOLTIRA_TRANSFORM         = 52899,
    SPELL_ANTI_MAGIC_ZONE           = 52894,

    QUEST_BREAKOUT                  = 12727,

    NPC_CRIMSON_ACOLYTE             = 29007,
    NPC_HIGH_INQUISITOR_VALROTH     = 29001,
    NPC_VALROTH_UPSTAIRS            = 29011,

    MODEL_DEATH_KNIGHT_MOUNT        = 25278,

    EVENT_WAVE_1                    = 1,
    EVENT_WAVE_2,
    EVENT_UPSTAIRS_BE_CLEANSED,
    EVENT_WAVE_3,
    EVENT_UPSTAIRS_PURGE,
    EVENT_VALROTH,
    EVENT_STAY_INSIDE,
    EVENT_CHECK_FIGHTERS,
    EVENT_LEAVE,
    EVENT_TAUNT
};

Position const BreakoutAttackersPos = { 1642.329f, -6045.818f, 127.583f, 0.0f };

struct npc_koltira_deathweaver : public EscortAI
{
    npc_koltira_deathweaver(Creature* creature) : EscortAI(creature), _summons(creature), _valrothDead(false), _emptyChecks(0) { }

    void Reset() override
    {
        if (HasEscortState(STATE_ESCORT_ESCORTING))
            return;

        _events.Reset();
        _summons.DespawnAll();
        _players.clear();
        _valrothGUID.Clear();
        _valrothDead = false;
        _emptyChecks = 0;
        me->setActive(false);
        me->SetReactState(REACT_PASSIVE);
        me->LoadEquipment(0, true);
        me->RemoveAurasDueToSpell(SPELL_ANTI_MAGIC_ZONE);
        me->RemoveAurasDueToSpell(SPELL_KOLTIRA_TRANSFORM);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_BREAKOUT)
            return;

        _players.insert(player->GetGUID());

        // others may join the fight as long as he holds the barrier
        if (HasEscortState(STATE_ESCORT_ESCORTING))
            return;

        me->SetStandState(UNIT_STAND_STATE_STAND);
        Talk(SAY_BREAKOUT_START, player);
        SetDespawnAtFar(false);
        Start(false, false, player->GetGUID(), nullptr, true);
        me->SetImmuneToNPC(true); // the crusaders of the house do not hinder him
        me->setActive(true);      // the attempt also ends when all players are far away
        _events.ScheduleEvent(EVENT_CHECK_FIGHTERS, 5s);
    }

    void WaypointReached(uint32 waypointId, uint32 /*pathId*/) override
    {
        switch (waypointId)
        {
            case 0:
                Talk(SAY_BREAKOUT_WEAPONS);
                break;
            case 1:
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                TalkUpstairs(YELL_UPSTAIRS_CHAIN_THEM);
                break;
            case 2:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                DoCastSelf(SPELL_KOLTIRA_TRANSFORM);
                me->LoadEquipment();
                break;
            case 3:
                SetEscortPaused(true);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
                me->SetStandState(UNIT_STAND_STATE_KNEEL);
                Talk(SAY_BREAKOUT_BARRIER);
                DoCastSelf(SPELL_ANTI_MAGIC_ZONE);
                _events.ScheduleEvent(EVENT_WAVE_1, 6s);
                break;
            case 9:
                me->Mount(MODEL_DEATH_KNIGHT_MOUNT);
                break;
            case 10:
                // the base class would let him fall down dead here before the next one appears
                me->DespawnOrUnsummon(500ms, 1s);
                break;
            default:
                break;
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetImmuneToPC(false);
        if (Player* target = SelectFighter())
            summon->AI()->AttackStart(target);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetGUID() != _valrothGUID || _valrothDead)
            return;

        _valrothDead = true;
        _events.Reset();
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        _events.ScheduleEvent(EVENT_LEAVE, 4s);
    }

    void UpdateAI(uint32 diff) override
    {
        EscortAI::UpdateAI(diff);

        if (!HasEscortState(STATE_ESCORT_ESCORTING))
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WAVE_1:
                    Talk(SAY_BREAKOUT_WAVE_1);
                    SummonAcolytes(3);
                    _events.ScheduleEvent(EVENT_WAVE_2, 20s);
                    break;
                case EVENT_WAVE_2:
                    Talk(SAY_BREAKOUT_WAVE_2);
                    SummonAcolytes(3);
                    _events.ScheduleEvent(EVENT_UPSTAIRS_BE_CLEANSED, 10s);
                    break;
                case EVENT_UPSTAIRS_BE_CLEANSED:
                    TalkUpstairs(YELL_UPSTAIRS_BE_CLEANSED);
                    _events.ScheduleEvent(EVENT_WAVE_3, 10s);
                    break;
                case EVENT_WAVE_3:
                    Talk(SAY_BREAKOUT_WAVE_3);
                    SummonAcolytes(4);
                    _events.ScheduleEvent(EVENT_UPSTAIRS_PURGE, 10s);
                    break;
                case EVENT_UPSTAIRS_PURGE:
                    TalkUpstairs(YELL_UPSTAIRS_PURGE);
                    _events.ScheduleEvent(EVENT_VALROTH, 10s);
                    break;
                case EVENT_VALROTH:
                    Talk(SAY_BREAKOUT_VALROTH);
                    if (Creature* valroth = me->SummonCreature(NPC_HIGH_INQUISITOR_VALROTH, BreakoutAttackersPos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 90 * IN_MILLISECONDS))
                        _valrothGUID = valroth->GetGUID();
                    // he comes down the stairs himself
                    if (Creature* upstairs = me->FindNearestCreature(NPC_VALROTH_UPSTAIRS, 100.0f))
                        upstairs->DespawnOrUnsummon(0s, 60s);
                    _events.ScheduleEvent(EVENT_STAY_INSIDE, 12s);
                    break;
                case EVENT_STAY_INSIDE:
                    Talk(SAY_BREAKOUT_STAY_INSIDE);
                    _events.ScheduleEvent(EVENT_STAY_INSIDE, 30s);
                    break;
                case EVENT_CHECK_FIGHTERS:
                    CheckFighters();
                    _events.ScheduleEvent(EVENT_CHECK_FIGHTERS, 2s);
                    break;
                case EVENT_LEAVE:
                    Talk(SAY_BREAKOUT_VALROTH_DEAD);
                    _events.ScheduleEvent(EVENT_TAUNT, 7s);
                    break;
                case EVENT_TAUNT:
                    if (me->HasAura(SPELL_ANTI_MAGIC_ZONE))
                    {
                        Talk(SAY_BREAKOUT_LEAVE);
                        me->RemoveAurasDueToSpell(SPELL_ANTI_MAGIC_ZONE);
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                        me->SetStandState(UNIT_STAND_STATE_STAND);
                        _events.ScheduleEvent(EVENT_TAUNT, 4s);
                    }
                    else
                    {
                        Talk(YELL_BREAKOUT_TAUNT);
                        SetRun(true);
                        SetEscortPaused(false);
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    void TalkUpstairs(uint8 group)
    {
        if (Creature* upstairs = me->FindNearestCreature(NPC_VALROTH_UPSTAIRS, 100.0f))
            upstairs->AI()->Talk(group);
    }

    void SummonAcolytes(uint32 amount)
    {
        for (uint32 i = 0; i < amount; ++i)
            me->SummonCreature(NPC_CRIMSON_ACOLYTE, me->GetRandomPoint(BreakoutAttackersPos, 2.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30 * IN_MILLISECONDS);
    }

    // a living player who took the quest from him and is still close
    Player* SelectFighter() const
    {
        std::vector<Player*> fighters;
        for (ObjectGuid const& guid : _players)
            if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                if (player->IsAlive() && me->IsWithinDistInMap(player, 50.0f))
                    fighters.push_back(player);

        return fighters.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(fighters);
    }

    void CheckFighters()
    {
        if (!SelectFighter())
        {
            // nobody is left: the attempt has failed, the next one can start at once
            if (++_emptyChecks < 5)
                return;

            for (ObjectGuid const& guid : _players)
                if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                    if (player->GetQuestStatus(QUEST_BREAKOUT) == QUEST_STATUS_INCOMPLETE)
                        player->FailQuest(QUEST_BREAKOUT);

            _summons.DespawnAll();
            me->DespawnOrUnsummon(0s, 1s);
            return;
        }

        _emptyChecks = 0;

        // attackers who lost their enemy look for the next one
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive() && !summon->IsInEvadeMode() && !summon->GetVictim())
                    if (Player* target = SelectFighter())
                        summon->AI()->AttackStart(target);
    }

    EventMap _events;
    SummonList _summons;
    GuidSet _players;
    ObjectGuid _valrothGUID;
    bool _valrothDead;
    uint8 _emptyChecks;
};

/*######
## npc_scarlet_courier
## Quest 12754 "Ambush At The Overlook"
######*/

enum ScarletCourier
{
    SAY_COURIER_TREE                = 0,
    SAY_COURIER_NO_TREE             = 1,

    SPELL_MAKESHIFT_COVER           = 53061,

    MODEL_COURIER_MOUNT             = 14338,

    EVENT_COURIER_NOTICE            = 1,
    EVENT_COURIER_APPROACH
};

struct npc_scarlet_courier : public ScriptedAI
{
    npc_scarlet_courier(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
        me->SetWalk(true);
        me->Mount(MODEL_COURIER_MOUNT);
        _events.ScheduleEvent(EVENT_COURIER_NOTICE, 3s);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        me->Dismount();
        me->SetWalk(false);
        Talk(SAY_COURIER_NO_TREE);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // the next tree calls the next courier
        ScriptedAI::EnterEvadeMode(why);
        me->DespawnOrUnsummon(3s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Unit* summoner = ObjectAccessor::GetUnit(*me, _summonerGUID);
            if (!summoner || !summoner->IsAlive() || !me->IsWithinDistInMap(summoner, 100.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }

            switch (eventId)
            {
                case EVENT_COURIER_NOTICE:
                    Talk(SAY_COURIER_TREE);
                    me->GetMotionMaster()->MoveFollow(summoner, 1.0f, 0.0f);
                    _events.ScheduleEvent(EVENT_COURIER_APPROACH, 1s);
                    break;
                case EVENT_COURIER_APPROACH:
                    // he comes to the player, also when that one has left the tree
                    if (me->IsWithinDistInMap(summoner, 5.0f))
                    {
                        summoner->RemoveAurasDueToSpell(SPELL_MAKESHIFT_COVER);
                        me->GetMotionMaster()->Clear();
                        AttackStart(summoner);
                    }
                    else
                        _events.ScheduleEvent(EVENT_COURIER_APPROACH, 500ms);
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    ObjectGuid _summonerGUID;
};

/*######
## npc_high_inquisitor_valroth
######*/

enum Valroth
{
    SAY_VALROTH_AGGRO               = 1,
    SAY_VALROTH_RAND                = 2,
    SAY_VALROTH_DEATH               = 3,

    SPELL_RENEW                     = 38210,
    SPELL_INQUISITOR_PENANCE        = 52922,
    SPELL_VALROTH_SMITE             = 52926,
    SPELL_SUMMON_VALROTH_REMAINS    = 52929,

    EVENT_RENEW                     = 1,
    EVENT_PENANCE,
    EVENT_SMITE
};

struct npc_high_inquisitor_valroth : public ScriptedAI
{
    npc_high_inquisitor_valroth(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_VALROTH_AGGRO);
        _events.ScheduleEvent(EVENT_SMITE, 1s);
        _events.ScheduleEvent(EVENT_PENANCE, 4s, 7s);
        _events.ScheduleEvent(EVENT_RENEW, 5s, 9s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_VALROTH_DEATH);
        // the remains lie where he fell and may be searched by everybody with the quest
        DoCastSelf(SPELL_SUMMON_VALROTH_REMAINS, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (roll_chance_i(15))
                Talk(SAY_VALROTH_RAND);

            switch (eventId)
            {
                case EVENT_RENEW:
                    if (HealthBelowPct(90))
                        DoCastSelf(SPELL_RENEW);
                    _events.ScheduleEvent(EVENT_RENEW, 15s, 20s);
                    break;
                case EVENT_PENANCE:
                    DoCastVictim(SPELL_INQUISITOR_PENANCE);
                    _events.ScheduleEvent(EVENT_PENANCE, 5s, 9s);
                    break;
                case EVENT_SMITE:
                    DoCastVictim(SPELL_VALROTH_SMITE);
                    _events.ScheduleEvent(EVENT_SMITE, 3s, 6s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

/*######
## npc_a_special_surprise
######*/
//used by 29032, 29061, 29065, 29067, 29068, 29070, 29074, 29072, 29073, 29071 but signed for 29032
enum SpecialSurprise
{
    SAY_EXEC_START            = 0,
    SAY_EXEC_PROG             = 1,
    SAY_EXEC_NAME             = 2,
    SAY_EXEC_RECOG            = 3,
    SAY_EXEC_NOREM            = 4,
    SAY_EXEC_THINK            = 5,
    SAY_EXEC_LISTEN           = 6,
    SAY_EXEC_TIME             = 7,
    SAY_EXEC_WAITING          = 8,
    EMOTE_DIES                = 9,

    SAY_PLAGUEFIST            = 0,
    NPC_PLAGUEFIST            = 29053
};

class npc_a_special_surprise : public CreatureScript
{
public:
    npc_a_special_surprise() : CreatureScript("npc_a_special_surprise") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_a_special_surpriseAI(creature);
    }

    struct npc_a_special_surpriseAI : public ScriptedAI
    {
        npc_a_special_surpriseAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
        }

        void Initialize()
        {
            ExecuteSpeech_Timer = 0;
            ExecuteSpeech_Counter = 0;
            PlayerGUID.Clear();
        }

        uint32 ExecuteSpeech_Timer;
        uint32 ExecuteSpeech_Counter;
        ObjectGuid PlayerGUID;

        void Reset() override
        {
            Initialize();

            me->SetImmuneToPC(true);
        }

        bool MeetQuestCondition(Player* player)
        {
            switch (me->GetEntry())
            {
                case 29061:                                     // Ellen Stanbridge
                    if (player->GetQuestStatus(12742) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29072:                                     // Kug Ironjaw
                    if (player->GetQuestStatus(12748) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29067:                                     // Donovan Pulfrost
                    if (player->GetQuestStatus(12744) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29065:                                     // Yazmina Oakenthorn
                    if (player->GetQuestStatus(12743) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29071:                                     // Antoine Brack
                    if (player->GetQuestStatus(12750) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29032:                                     // Malar Bravehorn
                    if (player->GetQuestStatus(12739) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29068:                                     // Goby Blastenheimer
                    if (player->GetQuestStatus(12745) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29073:                                     // Iggy Darktusk
                    if (player->GetQuestStatus(12749) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29074:                                     // Lady Eonys
                    if (player->GetQuestStatus(12747) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
                case 29070:                                     // Valok the Righteous
                    if (player->GetQuestStatus(12746) == QUEST_STATUS_INCOMPLETE)
                        return true;
                    break;
            }

            return false;
        }

        void MoveInLineOfSight(Unit* who) override

        {
            if (PlayerGUID || who->GetTypeId() != TYPEID_PLAYER || !who->IsWithinDist(me, INTERACTION_DISTANCE))
                return;

            if (MeetQuestCondition(who->ToPlayer()))
                PlayerGUID = who->GetGUID();
        }

        void UpdateAI(uint32 diff) override
        {
            if (PlayerGUID && !me->GetVictim() && me->IsAlive())
            {
                if (ExecuteSpeech_Timer <= diff)
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, PlayerGUID);

                    if (!player)
                    {
                        Reset();
                        return;
                    }

                    switch (ExecuteSpeech_Counter)
                    {
                        case 0:
                            Talk(SAY_EXEC_START, player);
                            break;
                        case 1:
                            me->SetStandState(UNIT_STAND_STATE_STAND);
                            break;
                        case 2:
                            Talk(SAY_EXEC_PROG, player);
                            break;
                        case 3:
                            Talk(SAY_EXEC_NAME, player);
                            break;
                        case 4:
                            Talk(SAY_EXEC_RECOG, player);
                            break;
                        case 5:
                            Talk(SAY_EXEC_NOREM, player);
                            break;
                        case 6:
                            Talk(SAY_EXEC_THINK, player);
                            break;
                        case 7:
                            Talk(SAY_EXEC_LISTEN, player);
                            break;
                        case 8:
                            if (Creature* Plaguefist = GetClosestCreatureWithEntry(me, NPC_PLAGUEFIST, 85.0f))
                                Plaguefist->AI()->Talk(SAY_PLAGUEFIST, player);
                            break;
                        case 9:
                            Talk(SAY_EXEC_TIME, player);
                            me->SetStandState(UNIT_STAND_STATE_KNEEL);
                            me->SetImmuneToPC(false);
                            break;
                        case 10:
                            Talk(SAY_EXEC_WAITING, player);
                            break;
                        case 11:
                            Talk(EMOTE_DIES);
                            me->setDeathState(JUST_DIED);
                            me->SetHealth(0);
                            return;
                    }

                    if (ExecuteSpeech_Counter >= 9)
                        ExecuteSpeech_Timer = 15000;
                    else
                        ExecuteSpeech_Timer = 7000;

                    ++ExecuteSpeech_Counter;
                }
                else
                    ExecuteSpeech_Timer -= diff;
            }
        }
    };
};
}

void AddSC_the_scarlet_enclave_chapter_2()
{
    using namespace TheScarletEnclave::Chapter2;
    RegisterCreatureAI(npc_scarlet_courier);
    RegisterCreatureAI(npc_koltira_deathweaver);
    RegisterCreatureAI(npc_high_inquisitor_valroth);
    new npc_a_special_surprise();
}
