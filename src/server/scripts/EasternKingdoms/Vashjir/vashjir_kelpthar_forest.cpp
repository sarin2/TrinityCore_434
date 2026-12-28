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
 * Vashj'ir: Kelp'thar Forest, and the quests of Damplight Cavern, Silver Tide Hollow and
 * the Ruins of Thelserai Temple that follow it. Phases, spawns and texts are in the database.
 * Wave sizes, timers and movement paths are estimates, no recording of the original exists here.
 */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <array>
#include <unordered_map>

namespace Vashjir::KelptharForest
{
static bool HasActiveQuest(Player const* player, uint32 questId)
{
    return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

static bool HasObjectiveCredit(Player const* player, uint32 questId, uint32 creditEntry)
{
    return player->GetReqKillOrCastCurrentCount(questId, creditEntry) > 0;
}

/*######
## Quests 25558 All or Nothing (Alliance) and 25949 Blood and Thunder! (Horde)
## The commanders are spawned in a phase that only players with the active quest are in
######*/

enum ShipDefense
{
    NPC_CAPTAIN_TAYLOR_BATTLE           = 40737,
    NPC_LEGIONNAIRE_NAZGRIM_BATTLE      = 41769,
    NPC_STORMWIND_SEAL_BATTLE           = 40738,
    NPC_HELLSCREAMS_VANGUARD_BATTLE     = 41771,
    NPC_ZINJATAR_RAIDER_1               = 40759,
    NPC_ZINJATAR_RAIDER_2               = 40782,
    NPC_ERUNAK_SHALLOWS_END             = 40105,
    NPC_ALL_OR_NOTHING_CREDIT           = 40714,
    NPC_BLOOD_AND_THUNDER_CREDIT        = 41759,

    QUEST_ALL_OR_NOTHING                = 25558,
    QUEST_BLOOD_AND_THUNDER             = 25949,

    SPELL_ERUNAK_RESCUE_TELEPORT        = 77377, // Shallow's End

    SAY_COMMANDER_START                 = 0,
    SAY_COMMANDER_BATTLE                = 1,
    SAY_COMMANDER_DEFEAT                = 2,

    SAY_SOLDIER_TAKEN                   = 0,
    SAY_RAIDER_ATTACK                   = 0,
    SAY_ERUNAK_ESCAPED                  = 0,

    EVENT_CHECK_PLAYERS                 = 1,
    EVENT_SPAWN_WAVE,
    EVENT_BATTLE_SHOUT,

    SECONDS_UNTIL_DEFEAT                = 78,
    SECONDS_UNTIL_RESCUE                = 85,
    MAX_ATTACKERS                       = 9
};

struct ShipDefenseData
{
    uint32 QuestId;
    uint32 CreditEntry;
    uint32 SoldierEntry;
    std::array<Position, 5> SoldierPositions;
    std::array<Position, 4> AttackerPositions;
};

static ShipDefenseData const BrinyCutterDefense =
{
    QUEST_ALL_OR_NOTHING, NPC_ALL_OR_NOTHING_CREDIT, NPC_STORMWIND_SEAL_BATTLE,
    { { { -4488.0f, 3818.0f, -103.5f, 3.6f }, { -4480.0f, 3826.0f, -101.5f, 2.6f }, { -4490.0f, 3826.0f, -102.2f, 3.1f },
        { -4482.0f, 3815.0f, -103.5f, 4.2f }, { -4493.0f, 3821.0f, -103.0f, 3.3f } } },
    { { { -4530.0f, 3830.0f, -104.0f, 6.0f }, { -4500.0f, 3780.0f, -106.0f, 1.2f }, { -4520.0f, 3800.0f, -106.0f, 0.6f }, { -4510.0f, 3850.0f, -97.0f, 5.4f } } }
};

static ShipDefenseData const ImmortalCoilDefense =
{
    QUEST_BLOOD_AND_THUNDER, NPC_BLOOD_AND_THUNDER_CREDIT, NPC_HELLSCREAMS_VANGUARD_BATTLE,
    { { { -4588.0f, 3960.0f, -91.3f, 5.5f }, { -4596.0f, 3960.0f, -92.2f, 4.7f }, { -4586.0f, 3968.0f, -90.5f, 0.2f },
        { -4600.0f, 3967.0f, -91.3f, 3.8f }, { -4590.0f, 3956.0f, -91.8f, 5.0f } } },
    { { { -4560.0f, 3980.0f, -88.0f, 3.6f }, { -4580.0f, 3930.0f, -92.0f, 1.8f }, { -4620.0f, 3940.0f, -94.0f, 0.7f }, { -4560.0f, 3960.0f, -88.0f, 3.1f } } }
};

struct npc_vashjir_ship_defense_commander : public ScriptedAI
{
    npc_vashjir_ship_defense_commander(Creature* creature) : ScriptedAI(creature), _soldiers(creature), _attackers(creature), _active(false),
        _data(creature->GetEntry() == NPC_CAPTAIN_TAYLOR_BATTLE ? BrinyCutterDefense : ImmortalCoilDefense) { }

    void JustAppeared() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() == _data.SoldierEntry)
        {
            _soldiers.Summon(summon);
            return;
        }

        _attackers.Summon(summon);

        std::vector<Unit*> targets = { me };
        for (ObjectGuid const& guid : _soldiers)
            if (Creature* soldier = ObjectAccessor::GetCreature(*me, guid))
                if (soldier->IsAlive())
                    targets.push_back(soldier);

        for (auto const& itr : _battleSeconds)
            if (Player* player = ObjectAccessor::GetPlayer(*me, itr.first))
                if (player->IsAlive())
                    targets.push_back(player);

        summon->AI()->AttackStart(Trinity::Containers::SelectRandomContainerElement(targets));
        if (roll_chance_i(25))
            summon->AI()->Talk(SAY_RAIDER_ATTACK);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (summon->GetEntry() == _data.SoldierEntry)
            summon->AI()->Talk(SAY_SOLDIER_TAKEN);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _soldiers.Despawn(summon);
        _attackers.Despawn(summon);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // the commander is captured at the end, he never dies here
        if (me->HealthBelowPctDamaged(30, damage))
            damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    CheckPlayers();
                    _events.Repeat(1s);
                    break;
                case EVENT_SPAWN_WAVE:
                    for (uint8 i = 0; i < 3 && _attackers.size() < MAX_ATTACKERS; ++i)
                        me->SummonCreature(RAND(NPC_ZINJATAR_RAIDER_1, NPC_ZINJATAR_RAIDER_2), Trinity::Containers::SelectRandomContainerElement(_data.AttackerPositions),
                            TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 60000);
                    _events.Repeat(12s);
                    break;
                case EVENT_BATTLE_SHOUT:
                    Talk(SAY_COMMANDER_BATTLE);
                    _events.Repeat(20s, 25s);
                    break;
                default:
                    break;
            }
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void CheckPlayers()
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 100.0f);
        players.erase(std::remove_if(players.begin(), players.end(), [this](Player* player)
        {
            return !HasActiveQuest(player, _data.QuestId) || !me->IsInPhase(player);
        }), players.end());

        // who leaves starts over
        for (auto itr = _battleSeconds.begin(); itr != _battleSeconds.end();)
        {
            if (std::none_of(players.begin(), players.end(), [&](Player* player) { return player->GetGUID() == itr->first; }))
                itr = _battleSeconds.erase(itr);
            else
                ++itr;
        }

        if (players.empty())
        {
            if (_active)
            {
                _active = false;
                _events.CancelEvent(EVENT_SPAWN_WAVE);
                _events.CancelEvent(EVENT_BATTLE_SHOUT);
                _attackers.DespawnAll();
                _soldiers.DespawnAll();
                EnterEvadeMode();
            }
            return;
        }

        if (!_active)
        {
            _active = true;
            for (Position const& position : _data.SoldierPositions)
                me->SummonCreature(_data.SoldierEntry, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5000);

            Talk(SAY_COMMANDER_START);
            _events.RescheduleEvent(EVENT_SPAWN_WAVE, 4s);
            _events.RescheduleEvent(EVENT_BATTLE_SHOUT, 20s);
        }

        for (Player* player : players)
        {
            if (!player->IsAlive())
                continue;

            uint32 seconds = ++_battleSeconds[player->GetGUID()];
            if (seconds == SECONDS_UNTIL_DEFEAT)
                Talk(SAY_COMMANDER_DEFEAT, player);
            else if (seconds >= SECONDS_UNTIL_RESCUE)
            {
                _battleSeconds.erase(player->GetGUID());
                RescuePlayer(player);
            }
        }
    }

    void RescuePlayer(Player* player)
    {
        player->CombatStop();
        player->KilledMonsterCredit(_data.CreditEntry);
        player->CastSpell(player, SPELL_ERUNAK_RESCUE_TELEPORT, true);
        player->m_Events.AddEventAtOffset([player]()
        {
            if (Creature* erunak = player->FindNearestCreature(NPC_ERUNAK_SHALLOWS_END, 50.0f))
                erunak->AI()->Talk(SAY_ERUNAK_ESCAPED, player);
        }, 3s);
    }

    EventMap _events;
    SummonList _soldiers;
    SummonList _attackers;
    bool _active;
    ShipDefenseData const& _data;
    std::unordered_map<ObjectGuid, uint32> _battleSeconds;
};

/*######
## Quest 25371 The Abyssal Ride
######*/

enum AbyssalRide
{
    NPC_ABYSSAL_LURE                    = 39942,
    NPC_ABYSSAL_SEAHORSE                = 39996,

    SPELL_LEAN_LEFT                     = 87217,
    SPELL_HOLD_TIGHT                    = 86332,
    SPELL_LEAN_RIGHT                    = 87219,

    SAY_SEAHORSE_GRAB                   = 0,
    SAY_SEAHORSE_HOLD                   = 1,
    SAY_SEAHORSE_RIGHT                  = 2,
    SAY_SEAHORSE_LEFT                   = 3,
    SAY_SEAHORSE_PRAISE                 = 4,
    SAY_SEAHORSE_MISTAKE                = 5,
    SAY_SEAHORSE_TAMED                  = 6,
    SAY_SEAHORSE_THROWN_OFF             = 7,

    POINT_SEAHORSE_LURE                 = 1,
    POINT_SEAHORSE_BUCK                 = 2,
    POINT_SEAHORSE_HOME                 = 3,

    EVENT_SEAHORSE_PROMPT               = 1,
    EVENT_SEAHORSE_PROMPT_MISSED,
    EVENT_SEAHORSE_LEAVE,
    EVENT_SEAHORSE_DISMOUNT,

    SEAHORSE_SUCCESSES_NEEDED           = 5,
    SEAHORSE_MISTAKES_ALLOWED           = 3
};

static Position const SeahorseAbyssPosition = { -4935.0f, 3835.0f, -195.0f, 5.5f };
static Position const SeahorseLurePosition = { -4899.0f, 3805.0f, -147.0f, 5.6f };
static std::array<Position, 6> const SeahorseBuckPositions =
{ {
    { -4912.0f, 3800.0f, -141.0f }, { -4918.0f, 3812.0f, -148.0f }, { -4910.0f, 3823.0f, -140.0f },
    { -4898.0f, 3820.0f, -146.0f }, { -4893.0f, 3809.0f, -139.0f }, { -4904.0f, 3806.0f, -150.0f }
} };

struct npc_vashjir_abyssal_seahorse : public ScriptedAI
{
    npc_vashjir_abyssal_seahorse(Creature* creature) : ScriptedAI(creature), _expectedSpell(0), _successes(0), _mistakes(0), _buckIndex(0), _finished(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        // a second pull at the rope replaces the seahorse that nobody rides
        std::vector<Creature*> others;
        me->GetCreatureListWithEntryInGrid(others, NPC_ABYSSAL_SEAHORSE, 150.0f);
        for (Creature* other : others)
            if (other != me && other->GetPrivateObjectOwner() == player->GetGUID())
                other->DespawnOrUnsummon();

        _playerGUID = player->GetGUID();
        me->SetPrivateObjectOwner(_playerGUID);
        me->SetReactState(REACT_PASSIVE);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->NearTeleportTo(SeahorseAbyssPosition);
        me->GetMotionMaster()->MovePoint(POINT_SEAHORSE_LURE, SeahorseLurePosition, false, 14.0f);
        _events.ScheduleEvent(EVENT_SEAHORSE_LEAVE, 90s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (pointId == POINT_SEAHORSE_LURE)
        {
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                Talk(SAY_SEAHORSE_GRAB, player);
        }
        else if (pointId == POINT_SEAHORSE_BUCK && !_finished)
            Buck();
        else if (pointId == POINT_SEAHORSE_HOME)
            me->DespawnOrUnsummon();
    }

    // the rider charms the vehicle, the script stays in charge
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            // the seahorse fights the rider, the rider only leans
            player->SetClientControl(me, false);
            _events.Reset();
            _events.ScheduleEvent(EVENT_SEAHORSE_PROMPT, 2s);
            Buck();
        }
        else
        {
            _events.Reset();
            _finished = true;
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            if (Creature* lure = me->FindNearestCreature(NPC_ABYSSAL_LURE, 60.0f))
                if (lure->GetOwnerOrCreatorGUID() == _playerGUID)
                    lure->DespawnOrUnsummon();
            me->GetMotionMaster()->MovePoint(POINT_SEAHORSE_HOME, SeahorseAbyssPosition, false, 14.0f);
        }
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason != SPELL_FINISHED_SUCCESSFUL_CAST || !_expectedSpell || _finished)
            return;

        if (spell->Id == SPELL_LEAN_LEFT || spell->Id == SPELL_HOLD_TIGHT || spell->Id == SPELL_LEAN_RIGHT)
            Answer(spell->Id == _expectedSpell);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SEAHORSE_PROMPT:
                {
                    static std::array<std::pair<uint32, uint8>, 3> const prompts =
                        { { { SPELL_HOLD_TIGHT, SAY_SEAHORSE_HOLD }, { SPELL_LEAN_RIGHT, SAY_SEAHORSE_RIGHT }, { SPELL_LEAN_LEFT, SAY_SEAHORSE_LEFT } } };
                    auto const& prompt = Trinity::Containers::SelectRandomContainerElement(prompts);
                    _expectedSpell = prompt.first;
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        Talk(prompt.second, player);
                    _events.ScheduleEvent(EVENT_SEAHORSE_PROMPT_MISSED, 4s);
                    break;
                }
                case EVENT_SEAHORSE_PROMPT_MISSED:
                    Answer(false);
                    break;
                case EVENT_SEAHORSE_DISMOUNT:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        player->ExitVehicle();
                    break;
                case EVENT_SEAHORSE_LEAVE:
                    me->DespawnOrUnsummon();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Buck()
    {
        me->GetMotionMaster()->MovePoint(POINT_SEAHORSE_BUCK, SeahorseBuckPositions[_buckIndex], false, 12.0f);
        _buckIndex = (_buckIndex + 1) % SeahorseBuckPositions.size();
    }

    void Answer(bool correct)
    {
        _expectedSpell = 0;
        _events.CancelEvent(EVENT_SEAHORSE_PROMPT_MISSED);

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player)
            return;

        if (correct && ++_successes >= SEAHORSE_SUCCESSES_NEEDED)
        {
            _finished = true;
            Talk(SAY_SEAHORSE_TAMED, player);
            player->KilledMonsterCredit(NPC_ABYSSAL_SEAHORSE);
            _events.ScheduleEvent(EVENT_SEAHORSE_DISMOUNT, 2s);
            me->GetMotionMaster()->MovePoint(0, SeahorseLurePosition, false, 12.0f);
        }
        else if (!correct && ++_mistakes >= SEAHORSE_MISTAKES_ALLOWED)
        {
            _finished = true;
            Talk(SAY_SEAHORSE_THROWN_OFF, player);
            _events.ScheduleEvent(EVENT_SEAHORSE_DISMOUNT, 1ms);
        }
        else
        {
            Talk(correct ? SAY_SEAHORSE_PRAISE : SAY_SEAHORSE_MISTAKE, player);
            _events.ScheduleEvent(EVENT_SEAHORSE_PROMPT, 2s);
        }
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _expectedSpell;
    uint8 _successes;
    uint8 _mistakes;
    uint8 _buckIndex;
    bool _finished;
};

/*######
## Quest 25587 Gimme Shelter!
######*/

enum GimmeShelter
{
    NPC_SMUGGLERS_SCAR_SCOUTED          = 46316,
    NPC_ADARRAH_SIGNALED                = 46312,
    QUEST_GIMME_SHELTER                 = 25587,
    AREA_SMUGGLERS_SCAR                 = 5057,
    SAY_LEAVE_TO_SIGNAL                 = 0
};

struct npc_vashjir_smugglers_scar_bunny : public ScriptedAI
{
    npc_vashjir_smugglers_scar_bunny(Creature* creature) : ScriptedAI(creature), _timer(1000) { }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 1000;

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 150.0f);
        for (Player* player : players)
        {
            if (!HasActiveQuest(player, QUEST_GIMME_SHELTER))
                continue;

            if (!HasObjectiveCredit(player, QUEST_GIMME_SHELTER, NPC_SMUGGLERS_SCAR_SCOUTED))
            {
                if (player->GetDistance(me) < 15.0f)
                {
                    player->KilledMonsterCredit(NPC_SMUGGLERS_SCAR_SCOUTED);
                    Talk(SAY_LEAVE_TO_SIGNAL, player);
                }
            }
            else if (player->GetAreaId() != AREA_SMUGGLERS_SCAR)
                player->KilledMonsterCredit(NPC_ADARRAH_SIGNALED);
        }
    }

private:
    uint32 _timer;
};

/*######
## Quests 25657 Dah, Nunt... Dah, Nunt... and 25670 DUN-dun-DUN-dun-DUN-dun
######*/

enum Gnaws
{
    NPC_GNAWS_HUNGRY                    = 41057,
    NPC_GNAWS_ANGRY                     = 41098,

    SPELL_BAIT_EXPLOSION                = 76731,
    SPELL_FIRE_HARPOON_GUN              = 76859,
    SPELL_HARPOON_AURA                  = 76867, // the gun can only be fired with it

    SAY_GNAWS_IN_POSITION               = 0,

    POINT_GNAWS_BAIT                    = 1,
    POINT_GNAWS_CIRCLE                  = 2,

    EVENT_GNAWS_ARRIVE                  = 1,
    EVENT_GNAWS_BITE,
    EVENT_GNAWS_CATCH_PLAYER,
    EVENT_GNAWS_CHECK_GUN,
    EVENT_GNAWS_GIVE_UP
};

static Position const GnawsArrivalPosition = { -4996.15f, 3393.52f, -86.4914f, 0.6f };
static Position const HarpoonGunPosition = { -4931.47f, 3436.55f, -106.0f, 0.0f };
static std::array<Position, 6> const GnawsCirclePositions =
{ {
    { -4951.0f, 3442.0f, -103.0f }, { -4931.47f, 3436.55f, -106.0f }, { -4911.0f, 3431.0f, -103.0f },
    { -4914.0f, 3453.0f, -100.0f }, { -4931.47f, 3436.55f, -106.0f }, { -4946.0f, 3418.0f, -103.0f }
} };

// 41051 - summoned next to the player by the Booby-Trapped Bait
struct npc_vashjir_booby_trapped_bait : public ScriptedAI
{
    npc_vashjir_booby_trapped_bait(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner->IsPlayer())
            return;

        _playerGUID = summoner->GetGUID();
        _events.ScheduleEvent(EVENT_GNAWS_ARRIVE, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GNAWS_ARRIVE:
                    if (Creature* gnaws = me->SummonCreature(NPC_GNAWS_HUNGRY, GnawsArrivalPosition, TEMPSUMMON_TIMED_DESPAWN, 30000, 0, _playerGUID))
                    {
                        _gnawsGUID = gnaws->GetGUID();
                        gnaws->SetReactState(REACT_PASSIVE);
                        gnaws->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                        gnaws->GetMotionMaster()->MovePoint(POINT_GNAWS_BAIT, me->GetPosition(), false, 16.0f);
                        _events.ScheduleEvent(EVENT_GNAWS_BITE, 1s);
                    }
                    break;
                case EVENT_GNAWS_BITE:
                {
                    Creature* gnaws = ObjectAccessor::GetCreature(*me, _gnawsGUID);
                    if (!gnaws)
                        break;

                    if (gnaws->GetDistance(me) > 5.0f)
                    {
                        _events.Repeat(500ms);
                        break;
                    }

                    me->CastSpell(me, SPELL_BAIT_EXPLOSION, true);
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        player->KilledMonsterCredit(NPC_GNAWS_HUNGRY);
                    gnaws->GetMotionMaster()->MovePoint(0, GnawsArrivalPosition, false, 20.0f);
                    gnaws->DespawnOrUnsummon(4s);
                    me->DespawnOrUnsummon(1s);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _gnawsGUID;
};

// 41093 - summoned by Budd's Chain, the player is the bait
struct npc_vashjir_player_bait : public ScriptedAI
{
    npc_vashjir_player_bait(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner->IsPlayer())
            return;

        std::vector<Creature*> sharks;
        me->GetCreatureListWithEntryInGrid(sharks, NPC_GNAWS_ANGRY, 150.0f);
        for (Creature* shark : sharks)
            if (shark->GetPrivateObjectOwner() == summoner->GetGUID())
                return;

        if (Creature* gnaws = me->SummonCreature(NPC_GNAWS_ANGRY, GnawsArrivalPosition, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, 90000, 0, summoner->GetGUID()))
            gnaws->AI()->SetGUID(summoner->GetGUID());
    }
};

struct npc_vashjir_gnaws : public ScriptedAI
{
    npc_vashjir_gnaws(Creature* creature) : ScriptedAI(creature), _circleIndex(0), _inPosition(false)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _playerGUID = guid;
        _events.ScheduleEvent(EVENT_GNAWS_CATCH_PLAYER, 500ms);
        _events.ScheduleEvent(EVENT_GNAWS_GIVE_UP, 80s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_GNAWS_CIRCLE)
            Circle();
    }

    // the rider charms the vehicle, the script stays in charge
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player || !me->IsAlive())
            return;

        if (apply)
        {
            player->SetClientControl(me, false);
            _events.CancelEvent(EVENT_GNAWS_CATCH_PLAYER);
            _events.ScheduleEvent(EVENT_GNAWS_CHECK_GUN, 250ms);
            Circle();
        }
        else
            SwimAway();
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_FIRE_HARPOON_GUN || reason != SPELL_FINISHED_SUCCESSFUL_CAST || !_inPosition || !me->IsAlive())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player)
            return;

        _events.Reset();
        player->KilledMonsterCredit(NPC_GNAWS_ANGRY);
        me->m_Events.AddEventAtOffset([this]()
        {
            me->KillSelf(); // releases the player
        }, 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            switch (eventId)
            {
                case EVENT_GNAWS_CATCH_PLAYER:
                    if (!player || !player->IsAlive())
                    {
                        SwimAway();
                        break;
                    }

                    if (me->GetDistance(player) > 5.0f)
                        me->GetMotionMaster()->MovePoint(0, player->GetPosition(), false, 16.0f);
                    else if (!player->GetVehicle())
                        player->EnterVehicle(me, 0);
                    _events.Repeat(500ms);
                    break;
                case EVENT_GNAWS_CHECK_GUN:
                {
                    bool inPosition = me->GetExactDist2d(HarpoonGunPosition) < 11.0f;
                    if (inPosition && !_inPosition && player)
                        Talk(SAY_GNAWS_IN_POSITION, player);
                    _inPosition = inPosition;
                    if (inPosition)
                        me->AddAura(SPELL_HARPOON_AURA, me);
                    _events.Repeat(250ms);
                    break;
                }
                case EVENT_GNAWS_GIVE_UP:
                    if (player && player->GetVehicleBase() == me)
                        player->ExitVehicle();
                    else
                        SwimAway();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Circle()
    {
        me->GetMotionMaster()->MovePoint(POINT_GNAWS_CIRCLE, GnawsCirclePositions[_circleIndex], false, 9.0f);
        _circleIndex = (_circleIndex + 1) % GnawsCirclePositions.size();
    }

    void SwimAway()
    {
        _events.Reset();
        _inPosition = false;
        me->GetMotionMaster()->MovePoint(0, GnawsArrivalPosition, false, 20.0f);
        me->DespawnOrUnsummon(4s);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint8 _circleIndex;
    bool _inPosition;
};

/*######
## Quest 25794 Undersea Sanctuary
######*/

enum UnderseaSanctuary
{
    SPELL_SCRYING_ORB_CREDIT            = 86598
};

// 86382 - Scrying Orb
class spell_vashjir_erunaks_scrying_orb : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SCRYING_ORB_CREDIT });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // the vision has no duration of its own
        SetDuration(8 * IN_MILLISECONDS);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            GetTarget()->CastSpell(GetTarget(), SPELL_SCRYING_ORB_CREDIT, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_vashjir_erunaks_scrying_orb::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_vashjir_erunaks_scrying_orb::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

/*######
## Quest 25887 Wake of Destruction
######*/

enum WakeOfDestruction
{
    NPC_DOMINATED_GREAT_SHARK           = 42013,
    QUEST_WAKE_OF_DESTRUCTION           = 25887,
    SPELL_RETURN_TO_SAFETY              = 78297,
    SPELL_RETURN_AURA                   = 78308  // the return can only be used with it
};

static Position const DeepmistGrottoPosition = { -5131.0f, 3283.0f, -117.8f, 3.4f };

// 78288 - Dominate Great Shark
class spell_vashjir_dominate_great_shark : public SpellScript
{
    void HandleDominate(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* shark = GetHitCreature();
        if (!player || !shark || !shark->IsAlive() || player->GetVehicle())
            return;

        if (Creature* dominated = player->SummonCreature(NPC_DOMINATED_GREAT_SHARK, shark->GetPosition(), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 300000))
        {
            shark->DespawnOrUnsummon();
            player->EnterVehicle(dominated, 0);
        }
    }

    // the effect summons the shark at the channel target, but the spell is not channeled
    void PreventSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_dominate_great_shark::HandleDominate, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
        OnEffectHit.Register(&spell_vashjir_dominate_great_shark::PreventSummon, EFFECT_1, SPELL_EFFECT_SUMMON);
    }
};

// 78296 - Eat Naga
class spell_vashjir_eat_naga : public SpellScript
{
    void HandleEat(SpellEffIndex /*effIndex*/)
    {
        Unit* shark = GetCaster();
        Unit* naga = GetHitUnit();
        if (!naga->IsAlive())
            return;

        if (Vehicle* vehicle = shark->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
                if (Player* player = passenger->ToPlayer())
                {
                    player->KilledMonsterCredit(NPC_DOMINATED_GREAT_SHARK);
                    if (player->GetQuestStatus(QUEST_WAKE_OF_DESTRUCTION) == QUEST_STATUS_COMPLETE)
                        shark->AddAura(SPELL_RETURN_AURA, shark);
                }

        Unit::Kill(shark, naga);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_eat_naga::HandleEat, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

struct npc_vashjir_dominated_great_shark : public ScriptedAI
{
    npc_vashjir_dominated_great_shark(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    // the rider charms the vehicle, the script stays in charge
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* /*passenger*/, int8 /*seatId*/, bool apply) override
    {
        if (!apply)
            me->DespawnOrUnsummon(2s);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_RETURN_TO_SAFETY || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        if (Vehicle* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
            {
                passenger->ExitVehicle();
                passenger->NearTeleportTo(DeepmistGrottoPosition);
            }
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

/*######
## Quest 25164 Backed Into a Corner
######*/

enum BackedIntoACorner
{
    NPC_FATHOM_LORD_ZINJATAR            = 40161,
    NPC_ZINJATAR_FATHOM_STALKER_1       = 40162,
    NPC_ZINJATAR_FATHOM_STALKER_2       = 40372,
    NPC_CAVE_DEFENSE_CREDIT             = 40163,
    NPC_TOSHE_CHAOSRENDER               = 39877,

    QUEST_BACKED_INTO_A_CORNER          = 25164,

    SPELL_CAVE_PHASE_NAGA_ATTACK        = 74848,

    SAY_FATHOM_LORD_ENTERS              = 0,
    SAY_TOSHE_NOT_HERE                  = 0,

    EVENT_CAVE_CHECK_PLAYERS            = 1,
    EVENT_CAVE_NEXT_WAVE,

    CAVE_WAVES                          = 3
};

static std::array<Position, 3> const CaveAttackerPositions =
    { { { -5145.0f, 3980.0f, -24.0f, 3.2f }, { -5140.0f, 3972.0f, -24.0f, 3.2f }, { -5138.0f, 3978.0f, -24.0f, 3.2f } } };
static std::array<Position, 3> const CaveDefensePositions =
    { { { -5166.0f, 3981.0f, -14.3f, 3.2f }, { -5170.0f, 3967.0f, -14.0f, 3.2f }, { -5172.0f, 3976.0f, -14.3f, 3.2f } } };
static Position const FathomLordPosition = { -5159.0f, 3976.0f, -14.6f, 3.2f };

// 40163 - controls the attack on the camp of the Earthen Ring
struct npc_vashjir_cave_defense_controller : public ScriptedAI
{
    npc_vashjir_cave_defense_controller(Creature* creature) : ScriptedAI(creature), _summons(creature), _wave(0) { }

    void JustAppeared() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_CAVE_CHECK_PLAYERS, 1s);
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
        _summons.Despawn(summon);
        if (_summons.empty() && _wave && summon->GetEntry() != NPC_FATHOM_LORD_ZINJATAR)
            _events.RescheduleEvent(EVENT_CAVE_NEXT_WAVE, 3s);
    }

    // the Fathom-Lord gives up
    void DoAction(int32 /*action*/) override
    {
        for (Player* player : GetDefenders())
        {
            player->KilledMonsterCredit(NPC_CAVE_DEFENSE_CREDIT);
            player->KilledMonsterCredit(NPC_FATHOM_LORD_ZINJATAR);
            player->RemoveAurasDueToSpell(SPELL_CAVE_PHASE_NAGA_ATTACK);
        }

        if (Creature* toshe = me->FindNearestCreature(NPC_TOSHE_CHAOSRENDER, 60.0f))
            toshe->AI()->Talk(SAY_TOSHE_NOT_HERE);

        _wave = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CAVE_CHECK_PLAYERS:
                {
                    std::vector<Player*> defenders = GetDefenders();
                    if (defenders.empty() && _wave)
                    {
                        _wave = 0;
                        _events.CancelEvent(EVENT_CAVE_NEXT_WAVE);
                        _summons.DespawnAll();
                    }
                    else if (!defenders.empty() && !_wave && _summons.empty())
                    {
                        // who has already repelled the attack only faces the Fathom-Lord
                        bool repelled = std::all_of(defenders.begin(), defenders.end(), [](Player* player)
                        {
                            return HasObjectiveCredit(player, QUEST_BACKED_INTO_A_CORNER, NPC_CAVE_DEFENSE_CREDIT);
                        });
                        _wave = repelled ? CAVE_WAVES + 1 : 1;
                        _events.RescheduleEvent(EVENT_CAVE_NEXT_WAVE, 4s);
                    }
                    _events.Repeat(1s);
                    break;
                }
                case EVENT_CAVE_NEXT_WAVE:
                    if (_wave <= CAVE_WAVES)
                    {
                        for (uint8 i = 0; i < CaveAttackerPositions.size(); ++i)
                            if (Creature* naga = me->SummonCreature(i ? NPC_ZINJATAR_FATHOM_STALKER_1 : NPC_ZINJATAR_FATHOM_STALKER_2, CaveAttackerPositions[i],
                                TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                            {
                                naga->SetHomePosition(CaveDefensePositions[i]);
                                naga->GetMotionMaster()->MovePoint(0, CaveDefensePositions[i], false);
                            }
                    }
                    else
                    {
                        for (Player* player : GetDefenders())
                            player->KilledMonsterCredit(NPC_CAVE_DEFENSE_CREDIT);

                        if (Creature* fathomLord = me->SummonCreature(NPC_FATHOM_LORD_ZINJATAR, CaveAttackerPositions[0], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                        {
                            fathomLord->SetHomePosition(FathomLordPosition);
                            fathomLord->GetMotionMaster()->MovePoint(0, FathomLordPosition, false);
                            fathomLord->AI()->Talk(SAY_FATHOM_LORD_ENTERS);
                        }
                    }
                    ++_wave;
                    break;
                default:
                    break;
            }
        }
    }

private:
    std::vector<Player*> GetDefenders() const
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);
        players.erase(std::remove_if(players.begin(), players.end(), [](Player* player)
        {
            return !HasActiveQuest(player, QUEST_BACKED_INTO_A_CORNER);
        }), players.end());
        return players;
    }

    EventMap _events;
    SummonList _summons;
    uint32 _wave;
};

struct npc_vashjir_fathom_lord_cave : public ScriptedAI
{
    npc_vashjir_fathom_lord_cave(Creature* creature) : ScriptedAI(creature), _defeated(false) { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_defeated)
        {
            damage = 0;
            return;
        }

        if (!me->HealthBelowPctDamaged(35, damage))
            return;

        // he is not killed here, players meet him again at the Ruins of Thelserai Temple
        damage = 0;
        _defeated = true;
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetReactState(REACT_PASSIVE);
        me->m_Events.AddEventAtOffset([this]()
        {
            me->CombatStop(true);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MovePoint(0, CaveAttackerPositions[1], false, 12.0f);
            if (TempSummon* summon = me->ToTempSummon())
                if (Unit* controller = summon->GetSummoner())
                    if (Creature* creature = controller->ToCreature())
                        creature->AI()->DoAction(0);
            me->DespawnOrUnsummon(3s);
        }, 1ms);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_defeated)
            ScriptedAI::EnterEvadeMode(why);
    }

private:
    bool _defeated;
};

/*######
## Quest 25215 A Distracting Scent
######*/

enum DistractingScent
{
    SPELL_DRAG_DEAD_NAGA                = 74901,
    EVENT_CHECK_DRAG                    = 1
};

// open water over Glimmerdeep Gorge
static Position const GlimmerdeepGorgePosition = { -6195.0f, 4212.0f, -400.0f, 0.0f };

struct npc_vashjir_dead_zinjatar_raider : public ScriptedAI
{
    npc_vashjir_dead_zinjatar_raider(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        _events.Reset();
        _playerGUID.Clear();
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_DRAG_DEAD_NAGA || !caster->IsPlayer() || !_playerGUID.IsEmpty())
            return;

        _playerGUID = caster->GetGUID();
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        _events.ScheduleEvent(EVENT_CHECK_DRAG, 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_CHECK_DRAG)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsAlive() || me->GetDistance(player) > 60.0f || !me->HasAura(SPELL_DRAG_DEAD_NAGA))
        {
            me->DespawnOrUnsummon(0s, 5s);
            return;
        }

        if (me->GetExactDist2d(GlimmerdeepGorgePosition) < 30.0f)
        {
            player->KilledMonsterCredit(me->GetEntry());
            me->RemoveAurasDueToSpell(SPELL_DRAG_DEAD_NAGA);
            me->GetMotionMaster()->MovePoint(0, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() - 40.0f, false, 5.0f);
            me->DespawnOrUnsummon(8s);
            return;
        }

        // pulled through the water in a straight line, a path along the ground would end at the cliff
        if (me->GetDistance(player) > 4.0f)
            me->GetMotionMaster()->MovePoint(0, player->GetPosition(), false, std::max(7.0f, me->GetDistance(player)));
        else
            me->StopMoving();

        _events.Repeat(500ms);
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
};

/*######
## Quests 25218 Undersea Inflation and 25217 Totem Modification
######*/

enum SambinoQuests
{
    NPC_SAMBINOS_AIR_BALLOON            = 40399,
    NPC_SAMBINOS_MODIFIED_TOTEM         = 40233,

    SPELL_SUMMON_SPIKETOOTH_EEL         = 75003,
    SPELL_SUMMON_GREEN_SAND_CRAB        = 74997,

    EVENT_TOTEM_ATTRACT_WILDLIFE        = 1,
    EVENT_TOTEM_SAMPLE_TAKEN
};

// 75346 - Inflate Air Balloon
class spell_vashjir_inflate_air_balloon : public SpellScript
{
    void HandleAfterCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
            player->KilledMonsterCredit(NPC_SAMBINOS_AIR_BALLOON);
    }

    void Register() override
    {
        AfterCast.Register(&spell_vashjir_inflate_air_balloon::HandleAfterCast);
    }
};

struct npc_vashjir_sambinos_modified_totem : public ScriptedAI
{
    npc_vashjir_sambinos_modified_totem(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(false);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        _events.ScheduleEvent(EVENT_TOTEM_ATTRACT_WILDLIFE, 3s);
        _events.ScheduleEvent(EVENT_TOTEM_SAMPLE_TAKEN, 20s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset(); // The AI of a corpse is still updated while the creature is engaged
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TOTEM_ATTRACT_WILDLIFE:
                    me->CastSpell(me, RAND(SPELL_SUMMON_SPIKETOOTH_EEL, SPELL_SUMMON_GREEN_SAND_CRAB), true);
                    _events.Repeat(5s);
                    break;
                case EVENT_TOTEM_SAMPLE_TAKEN:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        player->KilledMonsterCredit(NPC_SAMBINOS_MODIFIED_TOTEM);
                    me->DespawnOrUnsummon(3s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
};

/*######
## Quest 25441 Vortex
######*/

enum Vortex
{
    NPC_TOSHES_VORTEX                   = 40277,
    NPC_SWARMING_SERPENT                = 40280,
    SPELL_TOSHES_VORTEX                 = 75104,
    VORTEX_PULLS                        = 20
};

struct npc_vashjir_toshes_vortex : public ScriptedAI
{
    npc_vashjir_toshes_vortex(Creature* creature) : ScriptedAI(creature), _timer(1000), _pulls(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->CastSpell(me, SPELL_TOSHES_VORTEX, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 1000;

        if (++_pulls > VORTEX_PULLS)
        {
            me->DespawnOrUnsummon();
            return;
        }

        std::vector<Creature*> serpents;
        me->GetCreatureListWithEntryInGrid(serpents, NPC_SWARMING_SERPENT, 15.0f);
        for (Creature* serpent : serpents)
        {
            if (!serpent->IsAlive() || !_trapped.insert(serpent->GetGUID()).second)
                continue;

            serpent->CombatStop(true);
            serpent->SetReactState(REACT_PASSIVE);
            serpent->GetMotionMaster()->MovePoint(0, me->GetPosition(), false, 14.0f);
            serpent->DespawnOrUnsummon(2s, 30s);
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                player->KilledMonsterCredit(NPC_TOSHES_VORTEX);
        }
    }

private:
    uint32 _timer;
    uint32 _pulls;
    ObjectGuid _playerGUID;
    GuidSet _trapped;
};
}

void AddSC_vashjir_kelpthar_forest()
{
    using namespace Vashjir::KelptharForest;
    RegisterCreatureAI(npc_vashjir_ship_defense_commander);
    RegisterCreatureAI(npc_vashjir_abyssal_seahorse);
    RegisterCreatureAI(npc_vashjir_smugglers_scar_bunny);
    RegisterCreatureAI(npc_vashjir_booby_trapped_bait);
    RegisterCreatureAI(npc_vashjir_player_bait);
    RegisterCreatureAI(npc_vashjir_gnaws);
    RegisterSpellScript(spell_vashjir_erunaks_scrying_orb);
    RegisterSpellScript(spell_vashjir_dominate_great_shark);
    RegisterSpellScript(spell_vashjir_eat_naga);
    RegisterCreatureAI(npc_vashjir_dominated_great_shark);
    RegisterCreatureAI(npc_vashjir_cave_defense_controller);
    RegisterCreatureAI(npc_vashjir_fathom_lord_cave);
    RegisterCreatureAI(npc_vashjir_dead_zinjatar_raider);
    RegisterSpellScript(spell_vashjir_inflate_air_balloon);
    RegisterCreatureAI(npc_vashjir_sambinos_modified_totem);
    RegisterCreatureAI(npc_vashjir_toshes_vortex);
}
