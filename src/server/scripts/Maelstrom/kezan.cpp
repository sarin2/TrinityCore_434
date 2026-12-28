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
#include "CellImpl.h"
#include "CombatAI.h"
#include "Containers.h"
#include "Creature.h"
#include "GameObject.h"
#include "GridNotifiersImpl.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace Kezan
{
enum Quests
{
    QUEST_ROLLING_WITH_MY_HOMIES    = 14071,
    QUEST_LIFE_OF_THE_PARTY_MALE    = 14113,
    QUEST_LIFE_OF_THE_PARTY_FEMALE  = 14153,
    QUEST_ROBBING_HOODS             = 14121,
    QUEST_THE_GREAT_BANK_HEIST      = 14122,
    QUEST_WALTZ_RIGHT_IN            = 14123,
    QUEST_447                       = 14125,
    QUEST_LIFE_SAVINGS              = 14126,
    QUEST_NECESSARY_ROUGHNESS       = 24502,
    QUEST_FOURTH_AND_GOAL           = 24503,
    QUEST_FOURTH_AND_GOAL_RETRY     = 28414
};

enum Areas
{
    AREA_GALLYWIXS_VILLA            = 4768
};

enum Creatures
{
    NPC_IZZY                        = 34890,
    NPC_ACE                         = 34892,
    NPC_GOBBER                      = 34954,
    NPC_IZZY_PASSENGER              = 34959,
    NPC_ACE_PASSENGER               = 34957,
    NPC_GOBBER_PASSENGER            = 34958,
    NPC_KEZAN_PARTYGOER_CREDIT      = 35175,
    NPC_HIRED_LOOTER                = 35234,
    NPC_BANK_VAULT                  = 35486,
    NPC_STEAMWHEEDLE_SHARK          = 37114,
    NPC_FOURTH_AND_GOAL_TARGET      = 37203,
    NPC_GASBOT                      = 37598,
    NPC_DEATHWING                   = 48572
};

bool IsOnQuest(Player const* player, uint32 questId)
{
    return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

Player* GetDriver(Creature const* vehicle)
{
    if (Vehicle* kit = vehicle->GetVehicleKit())
        if (Unit* driver = kit->GetPassenger(0))
            return driver->ToPlayer();

    return nullptr;
}

/*######
## Rolling with my Homies, Robbing Hoods
######*/

struct Homie
{
    uint32 WaitingEntry;
    uint32 PassengerEntry;
    int8 SeatId;
};

Homie const Homies[] =
{
    { NPC_IZZY,   NPC_IZZY_PASSENGER,   1 },
    { NPC_ACE,    NPC_ACE_PASSENGER,    2 },
    { NPC_GOBBER, NPC_GOBBER_PASSENGER, 3 }
};

enum HotRod
{
    SPELL_STOLEN_LOOT               = 67041,
    ITEM_STOLEN_LOOT                = 47530,
    STOLEN_LOOT_COUNT               = 12
};

// 34840 - Hot Rod
struct npc_kezan_hot_rod : public VehicleAI
{
    npc_kezan_hot_rod(Creature* creature) : VehicleAI(creature), _checkTimer(500) { }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (seatId != 0)
            return;

        if (!apply)
        {
            me->DespawnOrUnsummon(Milliseconds(500));
            return;
        }

        // Friends who were picked up before get on again
        if (Player* player = passenger->ToPlayer())
            if (IsOnQuest(player, QUEST_ROLLING_WITH_MY_HOMIES))
                for (Homie const& homie : Homies)
                    if (player->GetReqKillOrCastCurrentCount(QUEST_ROLLING_WITH_MY_HOMIES, homie.PassengerEntry))
                        AddHomie(homie);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 250;

        Player* player = GetDriver(me);
        if (!player)
            return;

        if (IsOnQuest(player, QUEST_ROLLING_WITH_MY_HOMIES))
        {
            for (Homie const& homie : Homies)
            {
                if (player->GetReqKillOrCastCurrentCount(QUEST_ROLLING_WITH_MY_HOMIES, homie.PassengerEntry))
                    continue;

                if (!me->FindNearestCreature(homie.WaitingEntry, 15.0f))
                    continue;

                AddHomie(homie);
                player->KilledMonsterCredit(homie.PassengerEntry);
            }
        }

        if (IsOnQuest(player, QUEST_ROBBING_HOODS))
        {
            std::vector<Creature*> looters;
            GetCreatureListWithEntryInGrid(looters, me, NPC_HIRED_LOOTER, 5.0f);
            for (Creature* looter : looters)
            {
                if (!looter->IsAlive() || player->GetItemCount(ITEM_STOLEN_LOOT) >= STOLEN_LOOT_COUNT)
                    continue;

                looter->CastSpell(player, SPELL_STOLEN_LOOT, true);
                looter->KillSelf();
            }
        }
    }

private:
    void AddHomie(Homie const& homie)
    {
        if (!me->GetVehicleKit()->HasEmptySeat(homie.SeatId))
            return;

        if (TempSummon* friendly = me->SummonCreature(homie.PassengerEntry, *me, TEMPSUMMON_MANUAL_DESPAWN))
        {
            friendly->SetReactState(REACT_PASSIVE);
            friendly->EnterVehicle(me, homie.SeatId);
        }
    }

    uint32 _checkTimer;
};

// 34957, 34958, 34959 - Ace, Gobber and Izzy as passengers
struct npc_kezan_homie : public PassiveAI
{
    npc_kezan_homie(Creature* creature) : PassiveAI(creature), _checkTimer(2000) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;
        if (!me->GetVehicle())
            me->DespawnOrUnsummon();
    }

private:
    uint32 _checkTimer;
};

/*######
## Life of the Party
######*/

struct PartyWish
{
    uint32 WishAura;
    uint32 AnswerSpell;
    uint8 WishText;
    uint8 ThanksText;
};

PartyWish const PartyWishes[] =
{
    { 75046, 66911, 0, 7 },                                 // dance
    { 75044, 66910, 1, 6 },                                 // bucket
    { 75042, 66909, 2, 5 },                                 // bubbly drink
    { 75048, 66912, 3, 8 },                                 // fireworks
    { 75050, 66913, 4, 9 }                                  // hors d'oeuvres
};

enum Party
{
    SPELL_HAPPY_PARTYGOER           = 66916,
    SPELL_SUMMON_DISCO_BALL         = 66930,
    SPELL_SUMMON_BUCKET             = 66931,
    SPELL_FIREWORKS_BLUE            = 66917,

    SPELL_ANSWER_DANCE              = 66911,
    SPELL_ANSWER_BUCKET             = 66910,
    SPELL_ANSWER_FIREWORKS          = 66912,

    EVENT_NEW_WISH                  = 1,
    EVENT_SPEAK_WISH                = 2
};

// 35175, 35186 - Kezan Partygoer
struct npc_kezan_partygoer : public ScriptedAI
{
    npc_kezan_partygoer(Creature* creature) : ScriptedAI(creature), _wish(nullptr) { }

    void Reset() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_NEW_WISH, Milliseconds(500), Seconds(5));
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        Player* player = caster->ToPlayer();
        if (!player || !_wish || spell->Id != _wish->AnswerSpell)
            return;

        me->RemoveAurasDueToSpell(_wish->WishAura);
        DoCastSelf(SPELL_HAPPY_PARTYGOER, true);
        Talk(_wish->ThanksText, player);
        _wish = nullptr;

        switch (spell->Id)
        {
            case SPELL_ANSWER_DANCE:
                DoCastSelf(SPELL_SUMMON_DISCO_BALL, true);
                me->HandleEmoteCommand(EMOTE_STATE_DANCE);
                break;
            case SPELL_ANSWER_BUCKET:
                DoCastSelf(SPELL_SUMMON_BUCKET, true);
                break;
            case SPELL_ANSWER_FIREWORKS:
                DoCastSelf(SPELL_FIREWORKS_BLUE, true);
                break;
            default:
                break;
        }

        player->KilledMonsterCredit(NPC_KEZAN_PARTYGOER_CREDIT);

        _events.Reset();
        _events.ScheduleEvent(EVENT_NEW_WISH, Seconds(20), Seconds(30));
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_NEW_WISH:
                    me->RemoveAurasDueToSpell(SPELL_HAPPY_PARTYGOER);
                    for (PartyWish const& wish : PartyWishes)
                        me->RemoveAurasDueToSpell(wish.WishAura);

                    me->HandleEmoteCommand(EMOTE_ONESHOT_NONE);
                    _wish = &PartyWishes[urand(0, std::size(PartyWishes) - 1)];
                    DoCastSelf(_wish->WishAura, true);
                    _events.ScheduleEvent(EVENT_SPEAK_WISH, Seconds(2), Seconds(30));
                    break;
                case EVENT_SPEAK_WISH:
                    if (_wish)
                        Talk(_wish->WishText);
                    _events.Repeat(Seconds(30), Seconds(60));
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    PartyWish const* _wish;
};

/*######
## Necessary Roughness, Fourth and Goal
######*/

enum Footbomb
{
    SPELL_SUMMON_BUCCANEER          = 70015,
    SPELL_SUMMON_BUCCANEER_KICKER   = 70075,
    SPELL_THROW_FOOTBOMB            = 69993,
    SPELL_DEATHWING_SOUND           = 69988,
    SPELL_DEATHWING_ATTACK          = 66858,
    SPELL_EARTHQUAKE                = 90615,

    SAY_BUCCANEER_INSTRUCTION       = 0,

    GOSSIP_MENU_COACH               = 10625,

    MAX_SHARKS                      = 5,

    EVENT_INSTRUCTION               = 1,
    EVENT_SHARKS                    = 2,
    EVENT_FACE_GOAL                 = 3,
    EVENT_LEAVE                     = 4,

    EVENT_CHARGE                    = 1,

    POINT_LEAVE                     = 1
};

// The Steamwheedle Sharks come from the western half of Kajaro Field
Position const SharkPositions[] =
{
    { -8305.0f, 1470.0f, 45.2f, 0.0f },
    { -8305.0f, 1480.0f, 44.8f, 0.0f },
    { -8305.0f, 1490.0f, 44.8f, 0.0f },
    { -8300.0f, 1500.0f, 45.0f, 0.0f },
    { -8295.0f, 1460.0f, 44.0f, 0.0f }
};

// 37179 - Bilgewater Buccaneer, throws the footbombs
struct npc_kezan_buccaneer : public VehicleAI
{
    npc_kezan_buccaneer(Creature* creature) : VehicleAI(creature), _summons(creature) { }

    void PassengerBoarded(Unit* /*passenger*/, int8 seatId, bool apply) override
    {
        if (seatId != 0)
            return;

        if (apply)
        {
            _events.ScheduleEvent(EVENT_INSTRUCTION, Seconds(1));
            _events.ScheduleEvent(EVENT_SHARKS, Seconds(2));
        }
        else
        {
            _events.Reset();
            _summons.DespawnAll();
            me->DespawnOrUnsummon(Milliseconds(500));
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _summons.Despawn(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = GetDriver(me);
            if (!player)
                return;

            switch (eventId)
            {
                case EVENT_INSTRUCTION:
                    Talk(SAY_BUCCANEER_INSTRUCTION, player);
                    break;
                case EVENT_SHARKS:
                    if (!IsOnQuest(player, QUEST_NECESSARY_ROUGHNESS))
                    {
                        _events.ScheduleEvent(EVENT_LEAVE, Seconds(2));
                        break;
                    }

                    if (_summons.size() < MAX_SHARKS)
                        me->SummonCreature(NPC_STEAMWHEEDLE_SHARK, Trinity::Containers::SelectRandomContainerElement(SharkPositions), TEMPSUMMON_TIMED_DESPAWN, 2 * MINUTE * IN_MILLISECONDS);
                    _events.Repeat(Seconds(1), Seconds(2));
                    break;
                case EVENT_LEAVE:
                    player->ExitVehicle();
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    SummonList _summons;
};

// 37114 - Steamwheedle Shark
struct npc_kezan_steamwheedle_shark : public PassiveAI
{
    npc_kezan_steamwheedle_shark(Creature* creature) : PassiveAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _shredderGUID = summoner->GetGUID();
        _events.ScheduleEvent(EVENT_CHARGE, Milliseconds(100));
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_THROW_FOOTBOMB || !me->IsAlive())
            return;

        if (Unit* unitCaster = caster->ToUnit())
            if (Player* player = unitCaster->GetCharmerOrOwnerPlayerOrPlayerItself())
                player->KilledMonsterCredit(NPC_STEAMWHEEDLE_SHARK);

        _events.Reset();
        me->KillSelf();
        me->DespawnOrUnsummon(Seconds(3));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset(); // The AI of a corpse is still updated while the creature is engaged
    }

    // The team runs around in front of the shredder
    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_CHARGE)
        {
            if (Creature* shredder = ObjectAccessor::GetCreature(*me, _shredderGUID))
            {
                float angle = shredder->GetAngle(-8305.0f, 1483.0f) + frand(-0.7f, 0.7f);
                me->GetMotionMaster()->MovePoint(0, shredder->GetFirstCollisionPosition(frand(12.0f, 35.0f), angle - shredder->GetOrientation()));
            }

            _events.Repeat(Seconds(3), Seconds(6));
        }
    }

private:
    EventMap _events;
    ObjectGuid _shredderGUID;
};

// 37213 - Bilgewater Buccaneer, kicks the last footbomb
struct npc_kezan_buccaneer_kicker : public VehicleAI
{
    npc_kezan_buccaneer_kicker(Creature* creature) : VehicleAI(creature), _scored(false) { }

    // Its summon spell does not seat the player, unlike the one of the other shredder
    void IsSummonedBy(Unit* summoner) override
    {
        summoner->CastSpell(me, VEHICLE_SPELL_RIDE_HARDCODED, true);
    }

    void PassengerBoarded(Unit* /*passenger*/, int8 seatId, bool apply) override
    {
        if (seatId != 0)
            return;

        if (apply)
        {
            _events.ScheduleEvent(EVENT_FACE_GOAL, Milliseconds(200));
            _events.ScheduleEvent(EVENT_INSTRUCTION, Seconds(1));
        }
        else
        {
            _events.Reset();
            me->DespawnOrUnsummon(Milliseconds(500));
        }
    }

    /* The smokestacks stand behind the goal, 135 yards away. The footbomb flies in an arc which the client works out,
       so it counts when its way leads through the gap, no matter where it comes down behind the goal line. */
    void FootbombKicked(Position const& destination)
    {
        Player* player = GetDriver(me);
        Creature* target = GetGoal();
        if (!player || !target || _scored)
            return;

        float const distance = me->GetExactDist2d(&destination);
        float const offset = std::fabs(std::sin(me->GetAngle(&destination) - me->GetAngle(target))) * me->GetExactDist2d(target);
        if (distance < 60.0f || offset > 12.0f || std::cos(me->GetAngle(&destination) - me->GetAngle(target)) < 0.0f)
            return;

        _scored = true;
        player->KilledMonsterCredit(NPC_FOURTH_AND_GOAL_TARGET);
        player->CastSpell(player, SPELL_EARTHQUAKE, true);
        player->SummonCreature(NPC_DEATHWING, target->GetPositionX() - 60.0f, target->GetPositionY() + 60.0f, target->GetPositionZ() + 60.0f, 0.0f, TEMPSUMMON_TIMED_DESPAWN, 40 * IN_MILLISECONDS);
        _events.ScheduleEvent(EVENT_LEAVE, Seconds(3));
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = GetDriver(me);
            if (!player)
                return;

            switch (eventId)
            {
                case EVENT_FACE_GOAL:
                    if (Creature* target = GetGoal())
                        me->SetFacingToObject(target);
                    break;
                case EVENT_INSTRUCTION:
                    Talk(SAY_BUCCANEER_INSTRUCTION, player);
                    break;
                case EVENT_LEAVE:
                    player->ExitVehicle();
                    break;
                default:
                    break;
            }
        }
    }

private:
    Creature* GetGoal() const
    {
        return me->FindNearestCreature(NPC_FOURTH_AND_GOAL_TARGET, 250.0f);
    }

    EventMap _events;
    bool _scored;
};

// 70051 - Kick Footbomb
class spell_kezan_kick_footbomb : public SpellScript
{
    void HandleAfterCast()
    {
        Creature* caster = GetCaster()->ToCreature();
        WorldLocation const* destination = GetExplTargetDest();
        if (!caster || !destination)
            return;

        if (npc_kezan_buccaneer_kicker* ai = CAST_AI(npc_kezan_buccaneer_kicker, caster->AI()))
            ai->FootbombKicked(*destination);
    }

    void Register() override
    {
        AfterCast.Register(&spell_kezan_kick_footbomb::HandleAfterCast);
    }
};

// 37106 - Coach Crosscheck, sends players back into the shredder. The dialogues are SmartAI, so this is a spell of its option.
// 70062 - Fourth and Goal: Resignal Shredder
class spell_kezan_resignal_shredder : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player || player->GetVehicle())
            return;

        if (IsOnQuest(player, QUEST_NECESSARY_ROUGHNESS))
            player->CastSpell(player, SPELL_SUMMON_BUCCANEER, true);
        else if (IsOnQuest(player, QUEST_FOURTH_AND_GOAL) || IsOnQuest(player, QUEST_FOURTH_AND_GOAL_RETRY))
            player->CastSpell(player, SPELL_SUMMON_BUCCANEER_KICKER, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_kezan_resignal_shredder::HandleHit, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 48572 - Deathwing, flies over Kajaro Field to Mount Kajaro
struct npc_kezan_deathwing : public PassiveAI
{
    npc_kezan_deathwing(Creature* creature) : PassiveAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetDisableGravity(true);
        me->setActive(true);
        DoCastSelf(SPELL_DEATHWING_SOUND, true);

        Position const path[] =
        {
            { -8330.0f, 1500.0f, 130.0f, 0.0f },
            { -8250.0f, 1470.0f, 105.0f, 0.0f },
            { -8170.0f, 1440.0f, 120.0f, 0.0f },
            { -8080.0f, 1480.0f, 160.0f, 0.0f },
            { -8060.0f, 1600.0f, 200.0f, 0.0f },
            { -8200.0f, 1750.0f, 260.0f, 0.0f }
        };
        me->GetMotionMaster()->MoveSmoothPath(POINT_LEAVE, path, std::size(path), false, true, 32.0f);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_LEAVE)
            me->DespawnOrUnsummon();
    }
};

/*######
## The Great Bank Heist
######*/

struct VaultStep
{
    uint32 PromptAura;
    uint32 ToolSpell;
    uint8 PromptText;
};

VaultStep const VaultSteps[] =
{
    { 67499, 67526, 5 },                                    // Amazing G-Ray
    { 67496, 67508, 6 },                                    // Blastcrackers
    { 67497, 67524, 7 },                                    // Ear-O-Scope
    { 67498, 67525, 8 },                                    // Infinifold Lockpick
    { 67495, 67522, 9 }                                     // Kaja'mite Drill
};

enum Vault
{
    SPELL_SUMMON_VAULT              = 67488,
    SPELL_CORRECT                   = 67493,
    SPELL_INCORRECT                 = 67494,
    SPELL_TIME_LIMIT                = 67502,

    ITEM_PERSONAL_RICHES            = 46858,

    SAY_INTRO_1                     = 0,
    SAY_INTRO_2                     = 1,
    SAY_INTRO_3                     = 2,
    SAY_CORRECT                     = 3,
    SAY_INCORRECT                   = 4,

    VAULT_MAX_POWER                 = 100,

    EVENT_INTRO_2                   = 1,
    EVENT_INTRO_3                   = 2,
    EVENT_PROMPT                    = 3,
    EVENT_TIME_OUT                  = 4,
    EVENT_CRACKED                   = 5
};

// 35486 - First Bank of Kezan Vault
struct npc_kezan_bank_vault : public VehicleAI
{
    npc_kezan_bank_vault(Creature* creature) : VehicleAI(creature), _step(nullptr), _lastStep(nullptr)
    {
        // The power shows the progress, it only changes with the answers
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_REGENERATE_POWER);
        me->SetMaxPower(POWER_MANA, VAULT_MAX_POWER);
        me->SetPower(POWER_MANA, 0);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        _events.Reset();
        if (!apply)
        {
            me->DespawnOrUnsummon(Milliseconds(500));
            return;
        }

        me->SetPower(POWER_MANA, 0);
        Talk(SAY_INTRO_1, passenger);
        _events.ScheduleEvent(EVENT_INTRO_2, Seconds(3));
    }

    void ToolUsed(uint32 spellId)
    {
        Player* player = GetDriver(me);
        if (!player || !_step)
            return;

        if (spellId == _step->ToolSpell)
        {
            DoCastSelf(SPELL_CORRECT, true);
            Talk(SAY_CORRECT, player);
            ClearStep();
            if (me->GetPower(POWER_MANA) >= VAULT_MAX_POWER)
                _events.ScheduleEvent(EVENT_CRACKED, Seconds(1));
            else
                _events.ScheduleEvent(EVENT_PROMPT, Milliseconds(1500));
        }
        else
        {
            DoCastSelf(SPELL_INCORRECT, true);
            Talk(SAY_INCORRECT, player);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = GetDriver(me);
            if (!player)
                return;

            switch (eventId)
            {
                case EVENT_INTRO_2:
                    Talk(SAY_INTRO_2, player);
                    _events.ScheduleEvent(EVENT_INTRO_3, Seconds(5));
                    break;
                case EVENT_INTRO_3:
                    Talk(SAY_INTRO_3, player);
                    _events.ScheduleEvent(EVENT_PROMPT, Seconds(5));
                    break;
                case EVENT_PROMPT:
                    do
                        _step = &VaultSteps[urand(0, std::size(VaultSteps) - 1)];
                    while (_step == _lastStep);
                    _lastStep = _step;
                    DoCastSelf(_step->PromptAura, true);
                    DoCast(player, SPELL_TIME_LIMIT, true);
                    Talk(_step->PromptText, player);
                    _events.ScheduleEvent(EVENT_TIME_OUT, Seconds(6));
                    break;
                case EVENT_TIME_OUT:
                    ClearStep();
                    _events.ScheduleEvent(EVENT_PROMPT, Seconds(1));
                    break;
                case EVENT_CRACKED:
                    if (IsOnQuest(player, QUEST_THE_GREAT_BANK_HEIST))
                    {
                        player->KilledMonsterCredit(NPC_BANK_VAULT);
                        if (!player->HasItemCount(ITEM_PERSONAL_RICHES))
                            player->AddItem(ITEM_PERSONAL_RICHES, 1);
                    }
                    player->ExitVehicle();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void ClearStep()
    {
        if (_step)
            me->RemoveAurasDueToSpell(_step->PromptAura);
        me->RemoveAurasDueToSpell(SPELL_TIME_LIMIT);
        _step = nullptr;
        _events.CancelEvent(EVENT_TIME_OUT);
    }

    EventMap _events;
    VaultStep const* _step;
    VaultStep const* _lastStep;
};

// 67508, 67522, 67524, 67525, 67526 - tools of the Goblin All-In-1-Der Belt
class spell_kezan_vault_tool : public SpellScript
{
    // The spells look for the vehicle of the caster, but it is the vault itself which casts them
    void SelectVault(WorldObject*& target)
    {
        if (!target)
            target = GetCaster();
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        if (Creature* vault = GetHitCreature())
            if (npc_kezan_bank_vault* ai = CAST_AI(npc_kezan_bank_vault, vault->AI()))
                ai->ToolUsed(GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnObjectTargetSelect.Register(&spell_kezan_vault_tool::SelectVault, EFFECT_0, TARGET_UNIT_VEHICLE);
        OnEffectHitTarget.Register(&spell_kezan_vault_tool::HandleHit, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 67555 - The Great Bank Heist: Vault Interact
class spell_kezan_vault_interact : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            if (IsOnQuest(player, QUEST_THE_GREAT_BANK_HEIST) && !player->GetVehicle())
                player->CastSpell(player, SPELL_SUMMON_VAULT, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_kezan_vault_interact::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/*######
## Waltz Right In
######*/

enum MookDisguise
{
    SPELL_MOOK_DISGUISE             = 75098,
    SPELL_MOOK_SPRAY                = 76136,
    SPELL_BATTLE_SHOUT              = 32064,
    SPELL_BOAR_CHARGE               = 3385,

    DISPLAY_VILLA_MOOK              = 30262
};

// 75098 - Waltz Right In: Mook Disguise
class spell_kezan_mook_disguise : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->SetDisplayId(DISPLAY_VILLA_MOOK);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RestoreDisplayId();
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_kezan_mook_disguise::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_kezan_mook_disguise::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

struct npc_kezan_villa_guardAI : public ScriptedAI
{
    npc_kezan_villa_guardAI(Creature* creature) : ScriptedAI(creature) { }

    // Whoever fights is recognized, the disguise works again after the fight
    void Uncover(Unit* who)
    {
        Player* player = who ? who->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (!player || !player->HasAura(SPELL_MOOK_DISGUISE))
            return;

        player->RemoveAurasDueToSpell(SPELL_MOOK_DISGUISE);
        _uncovered.insert(player->GetGUID());
    }

    void JustEngagedWith(Unit* who) override
    {
        Uncover(who);
    }

    void DamageTaken(Unit* attacker, uint32& /*damage*/) override
    {
        Uncover(attacker);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        ScriptedAI::EnterEvadeMode(why);
        RestoreDisguises();
    }

    void JustDied(Unit* /*killer*/) override
    {
        RestoreDisguises();
    }

private:
    void RestoreDisguises()
    {
        for (ObjectGuid const& guid : _uncovered)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, guid);
            if (!player || !player->IsAlive() || player->GetAreaId() != AREA_GALLYWIXS_VILLA)
                continue;

            QuestStatus const status = player->GetQuestStatus(QUEST_WALTZ_RIGHT_IN);
            if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
                player->CastSpell(player, SPELL_MOOK_DISGUISE, true);
        }

        _uncovered.clear();
    }

    GuidSet _uncovered;
};

// 35609 - Villa Mook
struct npc_kezan_villa_mook : public npc_kezan_villa_guardAI
{
    npc_kezan_villa_mook(Creature* creature) : npc_kezan_villa_guardAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_MOOK_SPRAY, true);
    }

    bool CanAIAttack(Unit const* who) const override
    {
        return !who->HasAura(SPELL_MOOK_DISGUISE);
    }

    void JustEngagedWith(Unit* who) override
    {
        npc_kezan_villa_guardAI::JustEngagedWith(who);
        DoCastSelf(SPELL_BATTLE_SHOUT);
    }
};

// 35613 - Keensnout Potbelly, smells the player through the disguise
struct npc_kezan_keensnout_potbelly : public npc_kezan_villa_guardAI
{
    npc_kezan_keensnout_potbelly(Creature* creature) : npc_kezan_villa_guardAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        npc_kezan_villa_guardAI::JustEngagedWith(who);
        DoCast(who, SPELL_BOAR_CHARGE);
    }
};

/*######
## Liberate the Kaja'mite
######*/

enum Kajamite
{
    GO_KAJAMITE_DEPOSIT             = 195488,
    GO_KAJAMITE_CHUNK               = 195492
};

// 67682 - Kablooey Bombs
class spell_kezan_kablooey_bombs : public SpellScript
{
    void HandleExplosion(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        WorldLocation const* destination = GetHitDest();
        if (!caster || !destination)
            return;

        std::vector<GameObject*> deposits;
        GetGameObjectListWithEntryInGrid(deposits, caster, GO_KAJAMITE_DEPOSIT, 30.0f);
        for (GameObject* deposit : deposits)
        {
            if (!deposit->isSpawned() || deposit->GetExactDist(destination) > 8.0f)
                continue;

            for (uint8 i = 0; i < 3; ++i)
            {
                Position position = deposit->GetNearPosition(frand(1.0f, 3.0f), frand(0.0f, 2.0f * float(M_PI)));
                caster->SummonGameObject(GO_KAJAMITE_CHUNK, position, QuaternionData::fromEulerAnglesZYX(position.GetOrientation(), 0.0f, 0.0f), 60);
            }

            deposit->SetRespawnTime(30);
            deposit->SetLootState(GO_JUST_DEACTIVATED);
        }
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_kezan_kablooey_bombs::HandleExplosion, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

/*######
## 447
######*/

enum FourFortySeven
{
    SPELL_GASBOT_EMIT_GAS           = 70256,
    SPELL_GASBOT_EXPLOSION          = 70259,

    POINT_GASBOT_INSIDE             = 1
};

Position const GasbotStart = { -8422.5f, 1328.5f, 102.0f, 1.57f };

// 70253 - 447: Gasbot Master AI Cast
class spell_kezan_gasbot_control_panel : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player || !IsOnQuest(player, QUEST_447) || player->GetReqKillOrCastCurrentCount(QUEST_447, NPC_GASBOT))
            return;

        // One gasbot for each player
        std::vector<Creature*> gasbots;
        GetCreatureListWithEntryInGrid(gasbots, player, NPC_GASBOT, 50.0f);
        for (Creature* gasbot : gasbots)
            if (gasbot->IsSummon() && gasbot->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                return;

        player->SummonCreature(NPC_GASBOT, GasbotStart, TEMPSUMMON_TIMED_DESPAWN, MINUTE * IN_MILLISECONDS);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_kezan_gasbot_control_panel::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 37598 - Gasbot, drives into the headquarters and blows it up
struct npc_kezan_gasbot : public PassiveAI
{
    npc_kezan_gasbot(Creature* creature) : PassiveAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetWalk(false);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
        DoCastSelf(SPELL_GASBOT_EMIT_GAS, true);
        me->GetMotionMaster()->MovePoint(POINT_GASBOT_INSIDE, -8423.0f, 1359.0f, 104.7f);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_GASBOT_INSIDE)
            return;

        me->RemoveAurasDueToSpell(SPELL_GASBOT_EMIT_GAS);
        DoCastSelf(SPELL_GASBOT_EXPLOSION, true);
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            player->KilledMonsterCredit(NPC_GASBOT);
        me->DespawnOrUnsummon(Seconds(2));
    }

private:
    ObjectGuid _playerGUID;
};

/*######
## Life Savings
######*/

enum LifeSavings
{
    NPC_SASSYS_HOT_ROD              = 37676,
    NPC_SASSY_DRIVER                = 37680,

    SPELL_SASSYS_DRIVE              = 66724,
    SPELL_LIFE_SAVINGS_TELEPORT     = 74100,

    SEAT_DRIVER                     = 0,
    SEAT_PASSENGER                  = 1,
    EVENT_DRIVE                     = 1,
    EVENT_ARRIVED                   = 2
};

Position const HotRodStart  = { -8424.0f, 1316.0f, 102.4f, 0.0f };
Position const YachtDeck    = { -7855.0f, 1842.0f, 7.49f, 0.8f };

// From the headquarters through the city and over the beach to the pier
Position const HotRodRoute[] =
{
    { -8303.2f, 1397.6f, 73.0f, 0.0f },
    { -8179.5f, 1321.4f, 27.6f, 0.0f },
    { -8110.0f, 1490.0f, 10.1f, 0.0f },
    { -8000.0f, 1700.0f, 3.0f, 0.0f },
    { -7881.0f, 1828.0f, 4.2f, 0.0f }
};

// 70319 - Life Savings: Force Cast Summon Hot Rod
class spell_kezan_summon_sassys_hot_rod : public SpellScript
{
    void HandleHit(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetHitPlayer();
        if (!player || player->GetVehicle())
            return;

        if (TempSummon* hotRod = player->SummonCreature(NPC_SASSYS_HOT_ROD, HotRodStart, TEMPSUMMON_TIMED_DESPAWN, 5 * MINUTE * IN_MILLISECONDS))
            player->CastSpell(hotRod, SPELL_SASSYS_DRIVE, true);
    }

    void Register() override
    {
        OnEffectLaunchTarget.Register(&spell_kezan_summon_sassys_hot_rod::HandleHit, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// 37676 - Hot Rod, Sassy drives the player to the yacht
struct npc_kezan_sassys_hot_rod : public VehicleAI
{
    npc_kezan_sassys_hot_rod(Creature* creature) : VehicleAI(creature), _point(0) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        if (TempSummon* sassy = me->SummonCreature(NPC_SASSY_DRIVER, *me, TEMPSUMMON_TIMED_DESPAWN, 5 * MINUTE * IN_MILLISECONDS))
        {
            _sassyGUID = sassy->GetGUID();
            sassy->EnterVehicle(me, SEAT_DRIVER);
        }
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (seatId != SEAT_PASSENGER || !passenger->ToPlayer())
            return;

        if (apply)
        {
            me->SetReactState(REACT_PASSIVE);
            me->setActive(true);
            _events.ScheduleEvent(EVENT_DRIVE, Seconds(2));
        }
        else
        {
            if (Creature* sassy = ObjectAccessor::GetCreature(*me, _sassyGUID))
                sassy->DespawnOrUnsummon(Seconds(2));
            me->DespawnOrUnsummon(Seconds(2));
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != _point)
            return;

        if (++_point < std::size(HotRodRoute))
            _events.ScheduleEvent(EVENT_DRIVE, Milliseconds(1));
        else
            _events.ScheduleEvent(EVENT_ARRIVED, Milliseconds(500));
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DRIVE:
                    me->GetMotionMaster()->MovePoint(_point, HotRodRoute[_point]);
                    break;
                case EVENT_ARRIVED:
                    // The last yards are a jump from the pier onto the deck
                    if (Unit* player = me->GetVehicleKit()->GetPassenger(SEAT_PASSENGER))
                    {
                        player->ExitVehicle();
                        player->GetMotionMaster()->MoveJump(YachtDeck, 20.0f, 12.0f);
                    }
                    return;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _sassyGUID;
    uint8 _point;
};

// 70389 - Life Savings: Rope Ladder - Cover, 92629 - Life Savings: Last Chance Yacht Boarding Mortar - Cover
class spell_kezan_board_yacht : public SpellScript
{
    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            player->GetMotionMaster()->MoveJump(YachtDeck, 18.0f, 14.0f);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_kezan_board_yacht::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/* Waits until the movie of the wreck is over. The client does not report that here, but it blocks the movement while it plays:
   the player is taken to the Lost Isles with the first movement or after the full length. */
class LifeSavingsTeleportEvent : public BasicEvent
{
public:
    explicit LifeSavingsTeleportEvent(Player* player) : _player(player), _position(player->GetPosition()), _checks(0) { }

    bool Execute(uint64 time, uint32 /*diff*/) override
    {
        if (!_player->IsInWorld() || _player->IsBeingTeleported())
            return true;

        if (++_checks < 70 && _player->GetExactDist(&_position) < 0.5f && std::fabs(_player->GetOrientation() - _position.GetOrientation()) < 0.05f)
        {
            _player->m_Events.AddEvent(this, time + IN_MILLISECONDS);
            return false;
        }

        _player->RemoveAurasDueToSpell(91847);
        _player->CastSpell(_player, SPELL_LIFE_SAVINGS_TELEPORT, true);
        return true;
    }

private:
    Player* _player;
    Position _position;
    uint32 _checks;
};

// 91847 - Life Savings: Quest Complete
class spell_kezan_life_savings_complete : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The aura is saved with the character: who logs out during the movie arrives after the next login
        if (Player* player = GetTarget()->ToPlayer())
            player->m_Events.AddEventAtOffset(new LifeSavingsTeleportEvent(player), Seconds(3));
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_kezan_life_savings_complete::HandleApply, EFFECT_0, SPELL_AURA_SCREEN_EFFECT, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_kezan()
{
    using namespace Kezan;

    RegisterCreatureAI(npc_kezan_hot_rod);
    RegisterCreatureAI(npc_kezan_homie);
    RegisterCreatureAI(npc_kezan_partygoer);
    RegisterCreatureAI(npc_kezan_buccaneer);
    RegisterCreatureAI(npc_kezan_steamwheedle_shark);
    RegisterCreatureAI(npc_kezan_buccaneer_kicker);
    RegisterCreatureAI(npc_kezan_deathwing);
    RegisterCreatureAI(npc_kezan_bank_vault);
    RegisterCreatureAI(npc_kezan_villa_mook);
    RegisterCreatureAI(npc_kezan_keensnout_potbelly);
    RegisterCreatureAI(npc_kezan_gasbot);
    RegisterCreatureAI(npc_kezan_sassys_hot_rod);
    RegisterSpellScript(spell_kezan_kick_footbomb);
    RegisterSpellScript(spell_kezan_resignal_shredder);
    RegisterSpellScript(spell_kezan_vault_tool);
    RegisterSpellScript(spell_kezan_vault_interact);
    RegisterSpellScript(spell_kezan_mook_disguise);
    RegisterSpellScript(spell_kezan_kablooey_bombs);
    RegisterSpellScript(spell_kezan_gasbot_control_panel);
    RegisterSpellScript(spell_kezan_summon_sassys_hot_rod);
    RegisterSpellScript(spell_kezan_board_yacht);
    RegisterSpellScript(spell_kezan_life_savings_complete);
}
