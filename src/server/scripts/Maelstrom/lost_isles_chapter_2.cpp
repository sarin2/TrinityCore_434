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
 * The Lost Isles, second half: from the Town-In-A-Box to the departure for Orgrimmar.
 *
 * The scenes belong to one player each: the actors and vehicles are summoned for him, go away with him,
 * and every scene can be started again when the player left it or failed.
 */

#include "ScriptMgr.h"
#include "CombatAI.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace LostIsles::Chapter2
{
enum Quests
{
    QUEST_CLUSTER_CLUCK                     = 24671,
    QUEST_TRADING_UP                        = 24741,
    QUEST_THE_BIGGEST_EGG_EVER              = 24744,
    QUEST_A_GOBLIN_IN_SHARKS_CLOTHING       = 24817,
    QUEST_INVASION_IMMINENT                 = 24856,
    QUEST_BILGEWATER_CARTEL_REPRESENT       = 24858,
    QUEST_NAGA_HIDE                         = 24859,
    QUEST_IRRESISTIBLE_POOL_PONY            = 24864,
    QUEST_SURRENDER_OR_ELSE                 = 24868,
    QUEST_GET_BACK_TO_TOWN                  = 24897,
    QUEST_TOWN_IN_A_BOX_UNDER_ATTACK        = 24901,
    QUEST_OOMLOT_VILLAGE                    = 24924,
    QUEST_FREE_THE_CAPTIVES                 = 24925,
    QUEST_SEND_A_MESSAGE                    = 24929,
    QUEST_OOMLOT_DEALT_WITH                 = 24937,
    QUEST_UP_THE_VOLCANO                    = 24940,
    QUEST_ZOMBIES_VS_ROCKET_BOOTS           = 24942,
    QUEST_THREE_LITTLE_PYGMIES              = 24945,
    QUEST_ROCKIN_POWDER                     = 24946,
    QUEST_ROCKET_BOOT_BOOST                 = 24952,
    QUEST_CHILDREN_OF_A_TURTLE_GOD          = 24954,
    QUEST_VOLCANOTH                         = 24958,
    QUEST_OLD_FRIENDS                       = 25023,
    QUEST_MINE_DISPOSAL                     = 25058,
    QUEST_THE_PRIDE_OF_KEZAN                = 25066,
    QUEST_THE_HEADS_OF_THE_SI7              = 25093,
    QUEST_THE_WARCHIEF_WANTS_YOU            = 25098,
    QUEST_LETS_RIDE                         = 25100,
    QUEST_THE_GALLYWIX_LABOR_MINE           = 25109,
    QUEST_KAJACOLA_GIVES_YOU_IDEAS          = 25110,
    QUEST_MORALE_BOOST                      = 25122,
    QUEST_THROW_IT_ON_THE_GROUND            = 25123,
    QUEST_LIGHT_AT_THE_END_OF_THE_TUNNEL    = 25125,
    QUEST_WILD_MINE_CART_RIDE               = 25184,
    QUEST_SHREDDER_SHUTDOWN                 = 25200,
    QUEST_THE_ULTIMATE_FOOTBOMB_UNIFORM     = 25201,
    QUEST_THE_FASTEST_WAY_TO_HIS_HEART      = 25202,
    QUEST_WHAT_KIND_OF_NAME_IS_CHIP         = 25203,
    QUEST_RELEASE_THE_VALVES                = 25204,
    QUEST_GOOD_BYE_SWEET_OIL                = 25207,
    QUEST_THE_SLAVE_PITS                    = 25213,
    QUEST_ESCAPE_VELOCITY                   = 25214,
    QUEST_SHE_LOVES_ME_NOT                  = 25243,
    QUEST_WHAT_KIND_OF_NAME_IS_CANDY        = 25244,
    QUEST_FINAL_CONFRONTATION               = 25251,
    QUEST_VICTORY                           = 25265,
    QUEST_WARCHIEFS_EMISSARY                = 25266,
    QUEST_MESSAGE_FOR_GARROSH               = 25267,
    QUEST_HOBART_NEEDS_YOU                  = 27139
};

enum CartelMembers
{
    NPC_FOREMAN_DAMPWICK                    = 36471,
    NPC_HOBART_GRAPPLEHAMMER                = 38120,
    NPC_BAMM_MEGABOMB                       = 38122,
    NPC_ASSISTANT_GREELY                    = 38124,
    NPC_BRETT_COINS_MCQUID                  = 38381,
    NPC_SASSY_HARDWRENCH                    = 38387,
    NPC_MEGS_DREADSHREDDER                  = 38432,
    NPC_ACE                                 = 38441,
    NPC_SLINKY_SHARPSHIV                    = 38517,
    NPC_IZZY                                = 38647,
    NPC_COACH_CROSSCHECK                    = 38738,
    NPC_GOBBER                              = 38746,
    NPC_THRALL_LOOKOUT                      = 38935,
    NPC_AGGRA                               = 39065,
    NPC_KILAG_GOREFANG                      = 39066,
    NPC_PERSONAL_GREELY                     = 39199
};

bool IsWorkingOn(Player const* player, uint32 questId)
{
    return player && player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
}

Player* GetPlayerOf(Unit* unit)
{
    return unit ? unit->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
}

// Long ways in one smooth movement, the path has to follow the ground when the creature does not fly
void MoveAlong(Unit* unit, uint32 pointId, Position const* path, size_t size, float speed, bool fly)
{
    Movement::PointsArray points;
    points.reserve(size);
    for (size_t i = 0; i < size; ++i)
        points.emplace_back(path[i].GetPositionX(), path[i].GetPositionY(), path[i].GetPositionZ());

    Movement::MoveSplineInit init(unit);
    init.MovebyPath(points);
    init.SetSmooth();
    init.SetUncompressed();
    init.SetVelocity(speed);
    if (fly)
        init.SetFly();

    unit->GetMotionMaster()->LaunchMoveSpline(std::move(init), pointId, MOTION_SLOT_ACTIVE, POINT_MOTION_TYPE);
}

// Creatures which are summoned for one player and have nothing to do without him
struct PlayerBoundAI : public ScriptedAI
{
    PlayerBoundAI(Creature* creature, float maxDistance = 150.0f) : ScriptedAI(creature), _maxDistance(maxDistance), _checkTimer(1000) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = GetPlayerOf(summoner))
        {
            _playerGUID = player->GetGUID();
            BoundTo(player);
        }
        else
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Player* player = GetBoundPlayer();
        if (!player || !player->IsWithinDist(me, _maxDistance) || !IsNeededBy(player))
            me->DespawnOrUnsummon();
    }

    Player* GetBoundPlayer() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

protected:
    virtual void BoundTo(Player* /*player*/) { }
    virtual bool IsNeededBy(Player* /*player*/) { return true; }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;

private:
    float _maxDistance;
    uint32 _checkTimer;
};

// Vehicles which are summoned for one player. They go away when he has left them, or when he never entered them.
struct PlayerVehicleAI : public VehicleAI
{
    PlayerVehicleAI(Creature* creature) : VehicleAI(creature), _emptyTime(0) { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _playerGUID = player->GetGUID();
            _emptyTime = 0;
            PlayerEntered(player);
        }
        else
        {
            _playerGUID.Clear();
            _scheduler.CancelAll();
            PlayerLeft(player);
            me->DespawnOrUnsummon(Seconds(1));
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (_playerGUID.IsEmpty())
        {
            _emptyTime += diff;
            if (_emptyTime >= 10 * IN_MILLISECONDS)
            {
                _emptyTime = 0;
                me->DespawnOrUnsummon();
            }
        }
    }

    Player* GetDriver() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

protected:
    virtual void PlayerEntered(Player* /*player*/) { }
    virtual void PlayerLeft(Player* /*player*/) { }

    // Sends the player back when he takes the vehicle away from its place
    void WatchArea(std::function<bool()> isInside, uint8 warningText)
    {
        _scheduler.Schedule(Seconds(2), [this, isInside, warningText](TaskContext context)
        {
            if (isInside())
                _outsideTime = 0;
            else if (++_outsideTime == 1)
                Talk(warningText, GetDriver());
            else if (_outsideTime > 6)
            {
                if (Player* player = GetDriver())
                    player->ExitVehicle();
                return;
            }

            context.Repeat(Seconds(2));
        });
    }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;

private:
    uint32 _emptyTime;
    uint32 _outsideTime = 0;
};

// ######################################################
// Lines of the quest givers
// ######################################################

struct QuestGiverLine
{
    uint32 Creature;
    uint32 Quest;
    uint8 Text;
};

QuestGiverLine const QuestAcceptLines[] =
{
    { NPC_FOREMAN_DAMPWICK,     QUEST_HOBART_NEEDS_YOU,                 0 },
    { NPC_FOREMAN_DAMPWICK,     QUEST_THREE_LITTLE_PYGMIES,             1 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_CLUSTER_CLUCK,                    0 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_THE_BIGGEST_EGG_EVER,             2 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_INVASION_IMMINENT,                5 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_CHILDREN_OF_A_TURTLE_GOD,         6 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_VOLCANOTH,                        7 },
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_ESCAPE_VELOCITY,                  8 },
    { NPC_BAMM_MEGABOMB,        QUEST_TRADING_UP,                       1 },
    { NPC_ASSISTANT_GREELY,     QUEST_A_GOBLIN_IN_SHARKS_CLOTHING,      3 },
    { NPC_ASSISTANT_GREELY,     QUEST_ROCKIN_POWDER,                    4 },
    { NPC_ASSISTANT_GREELY,     QUEST_SHREDDER_SHUTDOWN,                6 },
    { NPC_ASSISTANT_GREELY,     QUEST_RELEASE_THE_VALVES,               7 },
    { NPC_ASSISTANT_GREELY,     QUEST_THE_SLAVE_PITS,                   8 },
    { NPC_BRETT_COINS_MCQUID,   QUEST_NAGA_HIDE,                        0 },
    { NPC_MEGS_DREADSHREDDER,   QUEST_BILGEWATER_CARTEL_REPRESENT,      0 },
    { NPC_MEGS_DREADSHREDDER,   QUEST_IRRESISTIBLE_POOL_PONY,           1 },
    { NPC_MEGS_DREADSHREDDER,   QUEST_GET_BACK_TO_TOWN,                 2 },
    { NPC_SASSY_HARDWRENCH,     QUEST_TOWN_IN_A_BOX_UNDER_ATTACK,       0 },
    { NPC_SASSY_HARDWRENCH,     QUEST_OOMLOT_VILLAGE,                   1 },
    { NPC_SASSY_HARDWRENCH,     QUEST_UP_THE_VOLCANO,                   2 },
    { NPC_SASSY_HARDWRENCH,     QUEST_MINE_DISPOSAL,                    3 },
    { NPC_SASSY_HARDWRENCH,     QUEST_THE_PRIDE_OF_KEZAN,               4 },
    { NPC_SASSY_HARDWRENCH,     QUEST_THE_WARCHIEF_WANTS_YOU,           5 },
    { NPC_SASSY_HARDWRENCH,     QUEST_SHE_LOVES_ME_NOT,                 6 },
    { NPC_SASSY_HARDWRENCH,     QUEST_FINAL_CONFRONTATION,              7 },
    { NPC_IZZY,                 QUEST_FREE_THE_CAPTIVES,                0 },
    { NPC_IZZY,                 QUEST_OOMLOT_DEALT_WITH,                1 },
    { NPC_ACE,                  QUEST_WHAT_KIND_OF_NAME_IS_CHIP,        0 },
    { NPC_COACH_CROSSCHECK,     QUEST_ZOMBIES_VS_ROCKET_BOOTS,          0 },
    { NPC_COACH_CROSSCHECK,     QUEST_ROCKET_BOOT_BOOST,                1 },
    { NPC_COACH_CROSSCHECK,     QUEST_THE_ULTIMATE_FOOTBOMB_UNIFORM,    2 },
    { NPC_SLINKY_SHARPSHIV,     QUEST_THE_GALLYWIX_LABOR_MINE,          0 },
    { NPC_AGGRA,                QUEST_THE_HEADS_OF_THE_SI7,             0 },
    { NPC_KILAG_GOREFANG,       QUEST_LETS_RIDE,                        0 }
};

QuestGiverLine const QuestRewardLines[] =
{
    { NPC_HOBART_GRAPPLEHAMMER, QUEST_CLUSTER_CLUCK,                    1 },
    { NPC_AGGRA,                QUEST_THE_HEADS_OF_THE_SI7,             1 }
};

// Some of them hand out a quest item or a vehicle when the player asks for it
struct RequestOption
{
    uint32 Creature;
    uint32 Quest;
    bool UntilRewarded;
    uint32 Item;
    uint32 GossipMenu;
    uint32 Spell;
    uint32 Vehicle;     // summoned here, for the spells which would look for the place of the vehicle within a range of zero yards
};

RequestOption const RequestOptions[] =
{
    { NPC_COACH_CROSSCHECK,     QUEST_ZOMBIES_VS_ROCKET_BOOTS,          false,  52013,  11081,  72948,  0     },
    { NPC_SASSY_HARDWRENCH,     QUEST_THE_PRIDE_OF_KEZAN,               false,  0,      11146,  73430,  0     },
    { NPC_SASSY_HARDWRENCH,     QUEST_WARCHIEFS_EMISSARY,               true,   0,      11244,  74924,  0     },
    { NPC_KILAG_GOREFANG,       QUEST_LETS_RIDE,                        true,   0,      11166,  73531,  39152 },
    { NPC_ASSISTANT_GREELY,     QUEST_THE_SLAVE_PITS,                   true,   0,      11198,  89174,  47956 }
};

enum CartelMemberSpells
{
    SPELL_SMOOTH_POWDER_ROCKET_BOOTS        = 74028     // from the slave pits to the docks
};

struct npc_lost_isles_cartel_member : public ScriptedAI
{
    npc_lost_isles_cartel_member(Creature* creature) : ScriptedAI(creature) { }

    RequestOption const* GetRequestOf(Player* player) const
    {
        if (player->GetVehicle())
            return nullptr;

        for (RequestOption const& option : RequestOptions)
        {
            if (option.Creature != me->GetEntry() || (option.Item && player->HasItemCount(option.Item, 1, true)))
                continue;

            if (option.UntilRewarded ? player->IsActiveQuest(option.Quest) : IsWorkingOn(player, option.Quest))
                return &option;
        }

        return nullptr;
    }

    void Fulfill(Player* player, RequestOption const& option)
    {
        if (!option.Vehicle)
            player->CastSpell(player, option.Spell, true);
        else if (Creature* vehicle = player->SummonCreature(option.Vehicle, player->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN))
            player->CastSpell(vehicle, option.Spell, true);
    }

    bool GossipHello(Player* player) override
    {
        RequestOption const* option = GetRequestOf(player);
        if (!option)
            return false;

        if (me->IsQuestGiver())
            player->PrepareQuestMenu(me->GetGUID());

        AddGossipItemFor(player, option->GossipMenu, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(option->GossipMenu, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
    {
        if (player->PlayerTalkClass->GetGossipOptionAction(gossipListId) != GOSSIP_ACTION_INFO_DEF)
            return false;

        CloseGossipMenuFor(player);
        if (RequestOption const* option = GetRequestOf(player))
            Fulfill(player, *option);

        return true;
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        for (QuestGiverLine const& line : QuestAcceptLines)
            if (line.Creature == me->GetEntry() && line.Quest == quest->GetQuestId())
                Talk(line.Text, player);

        // The rides without a condition start at once
        if (quest->GetQuestId() == QUEST_LETS_RIDE || quest->GetQuestId() == QUEST_THE_SLAVE_PITS)
            if (RequestOption const* option = GetRequestOf(player))
                Fulfill(player, *option);

        if (quest->GetQuestId() == QUEST_VICTORY)
        {
            player->ExitVehicle();
            player->m_Events.AddEventAtOffset([player]()
            {
                if (player->IsInWorld() && player->IsAlive() && !player->GetVehicle() && player->IsActiveQuest(QUEST_VICTORY))
                    player->CastSpell(player, SPELL_SMOOTH_POWDER_ROCKET_BOOTS, true);
            }, Seconds(2));
        }
    }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        for (QuestGiverLine const& line : QuestRewardLines)
            if (line.Creature == me->GetEntry() && line.Quest == quest->GetQuestId())
                Talk(line.Text, player);

        // The uniform is not needed any more
        if (quest->GetQuestId() == QUEST_FINAL_CONFRONTATION)
            player->ExitVehicle();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

protected:
    TaskScheduler _scheduler;
};

// ######################################################
// Cluster Cluck, Trading Up, The Biggest Egg Ever
// ######################################################

enum EggQuests
{
    NPC_WILD_CLUCKER                        = 38111,
    NPC_CLUSTER_CLUCK_CREDIT                = 38117,
    NPC_SPINY_RAPTOR                        = 38187,
    NPC_WILD_CLUCKER_EGG                    = 38195,

    GO_RAPTOR_EGG                           = 201974,
    GO_THE_BIGGEST_EGG_EVER                 = 201977,
    GO_THE_BIGGEST_EGG_EVER_IN_TOWN         = 202104,

    SPELL_REMOTE_CONTROL_FIREWORKS_VISUAL   = 74177,
    SPELL_WILD_CLUCKER_EGG_VISUAL           = 71355,

    SAY_HOBART_LOAD_THE_EGG                 = 3,
    SAY_HOBART_SHUT_IT_DOWN                 = 4,
    SAY_GREELY_THIS_THING_IS_HUGE           = 1,
    SAY_GREELY_THERE_IT_GOES                = 2
};

Position const BiggestEggInTown = { 905.585f, 2340.52f, 5.5758f, 4.03171f };

// 71170 - Remote Control Fireworks
class spell_lost_isles_remote_control_fireworks : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_WILD_CLUCKER || !target->IsAlive() || target->HasAura(SPELL_REMOTE_CONTROL_FIREWORKS_VISUAL))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* clucker = GetHitCreature();
        if (!player || !clucker)
            return;

        player->KilledMonsterCredit(NPC_CLUSTER_CLUCK_CREDIT);

        // Hobart steers the clucker away
        clucker->CastSpell(clucker, SPELL_REMOTE_CONTROL_FIREWORKS_VISUAL, true);
        clucker->SetReactState(REACT_PASSIVE);
        clucker->GetMotionMaster()->Clear();
        clucker->GetMotionMaster()->MoveTakeoff(0, { clucker->GetPositionX() + 5.0f, clucker->GetPositionY() + 5.0f, clucker->GetPositionZ() + 30.0f }, 10.0f);
        clucker->DespawnOrUnsummon(Seconds(4));
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_remote_control_fireworks::CheckTarget);
        OnEffectHitTarget.Register(&spell_lost_isles_remote_control_fireworks::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 38195 - Wild Clucker Egg, a raptor takes the bait and leaves its own egg behind
struct npc_lost_isles_wild_clucker_egg : public PlayerBoundAI
{
    npc_lost_isles_wild_clucker_egg(Creature* creature) : PlayerBoundAI(creature) { }

    void BoundTo(Player* player) override
    {
        DoCastSelf(SPELL_WILD_CLUCKER_EGG_VISUAL, true);

        Position start = me->GetNearPosition(18.0f, frand(0.0f, float(2 * M_PI)));
        if (Creature* raptor = me->SummonCreature(NPC_SPINY_RAPTOR, start, TEMPSUMMON_TIMED_DESPAWN, Seconds(12), 0, player->GetGUID()))
        {
            _raptorGUID = raptor->GetGUID();
            raptor->SetReactState(REACT_PASSIVE);
            raptor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            raptor->GetMotionMaster()->MovePoint(0, me->GetPosition());
        }

        _scheduler.Schedule(Seconds(4), [this, start](TaskContext /*context*/)
        {
            me->SummonGameObject(GO_RAPTOR_EGG, me->GetPosition(), QuaternionData::fromEulerAnglesZYX(me->GetOrientation(), 0.0f, 0.0f), 60, GO_SUMMON_TIMED_DESPAWN);

            if (Creature* raptor = ObjectAccessor::GetCreature(*me, _raptorGUID))
                raptor->GetMotionMaster()->MovePoint(1, start);

            me->DespawnOrUnsummon(Seconds(1));
        });
    }

private:
    ObjectGuid _raptorGUID;
};

// 38224 - Mechachicken
struct npc_lost_isles_mechachicken : public ScriptedAI
{
    npc_lost_isles_mechachicken(Creature* creature) : ScriptedAI(creature) { }

    void JustDied(Unit* /*killer*/) override
    {
        me->SummonGameObject(GO_THE_BIGGEST_EGG_EVER, me->GetPosition(), QuaternionData::fromEulerAnglesZYX(me->GetOrientation(), 0.0f, 0.0f), 120, GO_SUMMON_TIMED_DESPAWN);
    }
};

// 38120 - Hobart Grapplehammer
struct npc_lost_isles_hobart_grapplehammer : public npc_lost_isles_cartel_member
{
    npc_lost_isles_hobart_grapplehammer(Creature* creature) : npc_lost_isles_cartel_member(creature), _eggInTown(false) { }

    void QuestReward(Player* player, Quest const* quest, uint32 opt) override
    {
        npc_lost_isles_cartel_member::QuestReward(player, quest, opt);

        if (quest->GetQuestId() != QUEST_THE_BIGGEST_EGG_EVER || _eggInTown)
            return;

        _eggInTown = true;
        me->SummonGameObject(GO_THE_BIGGEST_EGG_EVER_IN_TOWN, BiggestEggInTown, QuaternionData::fromEulerAnglesZYX(BiggestEggInTown.GetOrientation(), 0.0f, 0.0f), 17);

        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            Talk(SAY_HOBART_LOAD_THE_EGG);
        }).Schedule(Seconds(6), [this](TaskContext /*context*/)
        {
            GreelySays(SAY_GREELY_THIS_THING_IS_HUGE);
        }).Schedule(Seconds(12), [this](TaskContext /*context*/)
        {
            GreelySays(SAY_GREELY_THERE_IT_GOES);
        }).Schedule(Seconds(18), [this](TaskContext /*context*/)
        {
            Talk(SAY_HOBART_SHUT_IT_DOWN);
            _eggInTown = false;
        });
    }

private:
    void GreelySays(uint8 text)
    {
        if (Creature* greely = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 40.0f))
            greely->AI()->Talk(text);
    }

    bool _eggInTown;
};

// ######################################################
// A Goblin in Shark's Clothing
// ######################################################

enum Mechashark
{
    SAY_MECHASHARK_RETURN                   = 0,
    SAY_MECHASHARK_REPAIR                   = 1
};

Position const DireStrait = { 880.0f, 2560.0f, 0.0f };

// 38318 - Mechashark X-Steam
struct npc_lost_isles_mechashark : public PlayerVehicleAI
{
    npc_lost_isles_mechashark(Creature* creature) : PlayerVehicleAI(creature), _repairHint(false) { }

    void PlayerEntered(Player* /*player*/) override
    {
        WatchArea([this]() { return me->IsWithinDist2d(&DireStrait, 260.0f); }, SAY_MECHASHARK_RETURN);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_repairHint && me->HealthBelowPctDamaged(50, damage))
        {
            _repairHint = true;
            Talk(SAY_MECHASHARK_REPAIR, GetDriver());
        }
        else if (_repairHint && !me->HealthBelowPctDamaged(80, damage))
            _repairHint = false;
    }

private:
    bool _repairHint;
};

// ######################################################
// Bilgewater Cartel Represent
// ######################################################

enum BilgewaterCartelRepresent
{
    GO_NAGA_BANNER                          = 202133
};

// 71857 - Bilgewater Cartel Banner, takes the place of the naga banner
class spell_lost_isles_bilgewater_cartel_banner : public SpellScript
{
    void HandleBanner(SpellEffIndex /*effIndex*/)
    {
        if (GameObject* banner = GetCaster()->FindNearestGameObject(GO_NAGA_BANNER, 20.0f))
            banner->DespawnOrUnsummon(Milliseconds(500), Seconds(60));
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_lost_isles_bilgewater_cartel_banner::HandleBanner, EFFECT_0, SPELL_EFFECT_TRANS_DOOR);
    }
};

// ######################################################
// Irresistible Pool Pony
// ######################################################

enum PoolPony
{
    NPC_NAGA_HATCHLING_CREDIT               = 38413,

    SPELL_IRRESISTIBLE_POOL_PONY            = 71914,
    SPELL_SUMMON_NAGA_HATCHLING_1           = 71919,
    SPELL_SUMMON_NAGA_HATCHLING_2           = 71918,
    SPELL_SUMMON_NAGA_HATCHLING_3           = 83115,
    SPELL_SUMMON_NAGA_HATCHLING_4           = 83116
};

uint32 const HatchlingSpells[] = { SPELL_SUMMON_NAGA_HATCHLING_1, SPELL_SUMMON_NAGA_HATCHLING_2, SPELL_SUMMON_NAGA_HATCHLING_3, SPELL_SUMMON_NAGA_HATCHLING_4 };

// 38412, 44578, 44579, 44580 - Naga Hatchling in the spawning pool
struct npc_lost_isles_naga_hatchling : public ScriptedAI
{
    npc_lost_isles_naga_hatchling(Creature* creature) : ScriptedAI(creature), _checkTimer(1000) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 12.0f);
        for (Player* player : players)
        {
            if (!IsWorkingOn(player, QUEST_IRRESISTIBLE_POOL_PONY) || !player->HasAura(SPELL_IRRESISTIBLE_POOL_PONY))
                continue;

            // The hatchling leaves the pool and follows the pony from now on
            player->CastSpell(player, Trinity::Containers::SelectRandomContainerElement(HatchlingSpells), true);
            player->KilledMonsterCredit(NPC_NAGA_HATCHLING_CREDIT);
            me->DespawnOrUnsummon();
            break;
        }
    }

private:
    uint32 _checkTimer;
};

// 44588, 44589, 44590, 44591 - Naga Hatchling which follows the pool pony
struct npc_lost_isles_naga_hatchling_follower : public PlayerBoundAI
{
    npc_lost_isles_naga_hatchling_follower(Creature* creature) : PlayerBoundAI(creature) { }

    void BoundTo(Player* player) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(player, frand(2.0f, 6.0f), frand(0.0f, float(2 * M_PI)));
    }

    bool IsNeededBy(Player* player) override
    {
        QuestStatus status = player->GetQuestStatus(QUEST_IRRESISTIBLE_POOL_PONY);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }
};

// ######################################################
// Surrender or Else!
// ######################################################

enum SurrenderOrElse
{
    NPC_FACELESS_OF_THE_DEEP                = 38448,
    NPC_ACE_WITH_HATCHLINGS                 = 38455,
    NPC_LEASHED_NAGA_HATCHLING              = 38457,

    SPELL_FACELESS_FREEZE                   = 72126,
    SPELL_FACELESS_BEAM                     = 72076,

    SAY_ACE_SHORT_LEASH                     = 0,
    SAY_ACE_THREATEN_NAGA                   = 1,
    SAY_ACE_READY                           = 2,
    SAY_ACE_NOT_GOOD                        = 3,

    SAY_FACELESS_WHO_DARES                  = 0,
    SAY_FACELESS_LITTLE_GOBLINS             = 1,
    SAY_FACELESS_PREPARE                    = 2,
    SAY_FACELESS_YOU_WILL_DIE               = 3,

    ACTION_ACE_FLEE                         = 1,

    POINT_ACE_STEP                          = 1,
    POINT_ACE_FLEE                          = 2
};

Position const AceStart = { 676.0f, 2024.0f, 49.3f, 4.0f };

Position const AcePath[] =
{
    { 660.0f, 1990.0f, 38.8f },
    { 645.0f, 1970.0f, 33.7f },
    { 630.0f, 1945.0f, 18.0f },
    { 612.0f, 1925.0f, 11.9f },
    { 595.0f, 1905.0f, 10.3f },
    { 570.0f, 1895.0f,  7.1f },
    { 540.0f, 1885.0f,  6.8f },
    { 515.0f, 1878.0f,  3.0f },
    { 465.0f, 1890.0f,  0.9f },
    { 440.0f, 1920.0f, -0.6f },
    { 400.0f, 1945.0f, -0.3f },
    { 335.0f, 1925.0f, -0.4f },
    { 270.0f, 1935.0f, -0.4f },
    { 225.0f, 1945.0f, -0.1f },
    { 185.0f, 1941.0f,  3.0f },
    { 160.0f, 1939.0f,  5.0f }
};

// 38455 - Ace leads the player and the leashed hatchlings to the leader of the naga
struct npc_lost_isles_ace_with_hatchlings : public PlayerBoundAI
{
    npc_lost_isles_ace_with_hatchlings(Creature* creature) : PlayerBoundAI(creature, 250.0f), _hatchlings(creature), _step(0), _fled(false) { }

    void BoundTo(Player* player) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetWalk(false);

        for (uint8 i = 0; i < 12; ++i)
            if (Creature* hatchling = me->SummonCreature(NPC_LEASHED_NAGA_HATCHLING, me->GetNearPosition(frand(1.5f, 4.0f), frand(0.0f, float(2 * M_PI))), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID()))
            {
                hatchling->SetReactState(REACT_PASSIVE);
                hatchling->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                hatchling->GetMotionMaster()->MoveFollow(me, frand(1.5f, 4.0f), float(M_PI) + frand(-1.2f, 1.2f));
            }

        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            Talk(SAY_ACE_SHORT_LEASH, GetBoundPlayer());
        }).Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            NextStep();
        });
    }

    bool IsNeededBy(Player* player) override
    {
        return IsWorkingOn(player, QUEST_SURRENDER_OR_ELSE);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_ACE_STEP)
        {
            ++_step;
            _scheduler.Schedule(Milliseconds(1), [this](TaskContext context)
            {
                if (_fled)
                    return;

                // Ace does not go on alone
                Player* player = GetBoundPlayer();
                Position const& ruins = AcePath[std::size(AcePath) - 1];
                if (player && !me->IsWithinDist(player, 35.0f) && player->GetExactDist2d(ruins) > me->GetExactDist2d(ruins))
                {
                    context.Repeat(Seconds(1));
                    return;
                }

                NextStep();
            });
        }
        else if (id == POINT_ACE_FLEE)
            me->DespawnOrUnsummon();
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_ACE_FLEE || _fled)
            return;

        _fled = true;
        Talk(SAY_ACE_NOT_GOOD, GetBoundPlayer());
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_ACE_FLEE, AcePath[std::size(AcePath) - 3]);
    }

    void JustSummoned(Creature* summon) override { _hatchlings.Summon(summon); }
    void SummonedCreatureDespawn(Creature* summon) override { _hatchlings.Despawn(summon); }

private:
    void NextStep()
    {
        if (_step >= std::size(AcePath))
        {
            Talk(SAY_ACE_READY, GetBoundPlayer());
            return;
        }

        if (_step && !(_step % 4))
            Talk(SAY_ACE_THREATEN_NAGA);

        me->GetMotionMaster()->MovePoint(POINT_ACE_STEP, AcePath[_step], true);
    }

    SummonList _hatchlings;
    uint8 _step;
    bool _fled;
};

// 38432 - Megs Dreadshredder
struct npc_lost_isles_megs_dreadshredder : public npc_lost_isles_cartel_member
{
    npc_lost_isles_megs_dreadshredder(Creature* creature) : npc_lost_isles_cartel_member(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        npc_lost_isles_cartel_member::QuestAccept(player, quest);

        if (quest->GetQuestId() == QUEST_SURRENDER_OR_ELSE)
            player->SummonCreature(NPC_ACE_WITH_HATCHLINGS, AceStart, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
    }
};

// 38448 - Faceless of the Deep, sleeps until somebody asks for the surrender of the naga
struct npc_lost_isles_faceless_of_the_deep : public ScriptedAI
{
    npc_lost_isles_faceless_of_the_deep(Creature* creature) : ScriptedAI(creature), _awake(false), _checkTimer(1000) { }

    void Reset() override
    {
        _awake = false;
        _scheduler.CancelAll();
        _playerGUID.Clear();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        DoCastSelf(SPELL_FACELESS_FREEZE, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!_awake)
        {
            if (_checkTimer > diff)
                _checkTimer -= diff;
            else
            {
                _checkTimer = 1000;
                LookForGoblins();
            }
            return;
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void LookForGoblins()
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 35.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || player->IsGameMaster() || !IsWorkingOn(player, QUEST_SURRENDER_OR_ELSE))
                continue;

            _awake = true;
            _playerGUID = player->GetGUID();
            me->RemoveAurasDueToSpell(SPELL_FACELESS_FREEZE);
            me->SetFacingToObject(player);
            Talk(SAY_FACELESS_WHO_DARES);

            _scheduler.Schedule(Seconds(4), [this](TaskContext /*context*/)
            {
                Talk(SAY_FACELESS_LITTLE_GOBLINS);
            }).Schedule(Seconds(9), [this](TaskContext /*context*/)
            {
                Talk(SAY_FACELESS_PREPARE);
            }).Schedule(Seconds(13), [this](TaskContext /*context*/)
            {
                std::vector<Creature*> hatchlings;
                me->GetCreatureListWithEntryInGrid(hatchlings, NPC_LEASHED_NAGA_HATCHLING, 60.0f);
                for (Creature* hatchling : hatchlings)
                    if (hatchling->GetPrivateObjectOwner() == _playerGUID)
                    {
                        me->CastSpell(hatchling->GetPosition(), SPELL_FACELESS_BEAM, true);
                        hatchling->DespawnOrUnsummon(Seconds(1));
                    }

                std::vector<Creature*> aces;
                me->GetCreatureListWithEntryInGrid(aces, NPC_ACE_WITH_HATCHLINGS, 100.0f);
                for (Creature* ace : aces)
                    if (ace->GetPrivateObjectOwner() == _playerGUID)
                        ace->AI()->DoAction(ACTION_ACE_FLEE);
            }).Schedule(Seconds(16), [this](TaskContext /*context*/)
            {
                Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
                if (!player || !player->IsAlive() || !me->IsWithinDist(player, 80.0f))
                {
                    Reset();
                    return;
                }

                Talk(SAY_FACELESS_YOU_WILL_DIE, player);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                me->SetReactState(REACT_AGGRESSIVE);
                me->EngageWithTarget(player);
                AttackStart(player);
            });
            return;
        }
    }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
    bool _awake;
    uint32 _checkTimer;
};

// ######################################################
// Town-In-A-Box: Under Attack, Oomlot Village
// ######################################################

enum OomlotAttack
{
    NPC_OOMLOT_WARRIOR                      = 38531,
    NPC_OOMLOT_WARRIOR_CREDIT               = 38536,

    SPELL_CAPTIVE_WHIRLWIND                 = 72522,
    SPELL_SUMMON_OOMLOT_SHAMAN              = 72243,

    SAY_YNGWIE_AGGRO                        = 0,
    SAY_YNGWIE_HURT                         = 1,

    POINT_IN_TOWN                           = 1
};

// The front of the town, and the end of the slope over which the pygmies come
Position const TownFront = { 912.0f, 2322.0f, 5.8f };
Position const TownSlope = { 909.0f, 2266.0f, 16.0f };

// The helmet from Megs lets the player pass as one of them until he has reached Izzy
bool IsTakenForPygmy(Player const* player)
{
    return player->IsActiveQuest(QUEST_GET_BACK_TO_TOWN)
        || (player->IsActiveQuest(QUEST_TOWN_IN_A_BOX_UNDER_ATTACK) && !IsWorkingOn(player, QUEST_TOWN_IN_A_BOX_UNDER_ATTACK))
        || (player->GetQuestRewardStatus(QUEST_TOWN_IN_A_BOX_UNDER_ATTACK) && !player->GetQuestRewardStatus(QUEST_OOMLOT_VILLAGE));
}

// 38574, 38575 - Oomlot Shaman, Oomlot Tribesman
struct npc_lost_isles_oomlot_pygmy : public ScriptedAI
{
    npc_lost_isles_oomlot_pygmy(Creature* creature) : ScriptedAI(creature) { }

    void MoveInLineOfSight(Unit* who) override
    {
        Player const* player = who->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (player && IsTakenForPygmy(player))
            return;

        ScriptedAI::MoveInLineOfSight(who);
    }
};

// 38531 - Oomlot Warrior, the ones below the hill storm the town
struct npc_lost_isles_oomlot_warrior : public npc_lost_isles_oomlot_pygmy
{
    npc_lost_isles_oomlot_warrior(Creature* creature) : npc_lost_isles_oomlot_pygmy(creature), _isAttacker(false) { }

    void JustAppeared() override
    {
        _isAttacker = me->GetHomePosition().GetExactDist2d(&TownFront) < 110.0f;
        if (!_isAttacker)
            return;

        me->SetReactState(REACT_PASSIVE);
        _scheduler.CancelAll();
        _scheduler.Schedule(Seconds(1), Seconds(12), [this](TaskContext /*context*/)
        {
            Position goal = TownFront;
            goal.m_positionX += frand(-14.0f, 18.0f);
            goal.m_positionY += frand(-14.0f, -3.0f);
            goal.m_positionZ += 1.0f;

            me->UpdateGroundPositionZ(goal.m_positionX, goal.m_positionY, goal.m_positionZ);
            me->SetWalk(false);
            me->GetMotionMaster()->MovePoint(POINT_IN_TOWN, goal);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_IN_TOWN)
            return;

        // Those who get through fight at the cannons until they are shot or driven away
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY1H);
        me->SetReactState(REACT_AGGRESSIVE);
        _scheduler.Schedule(Seconds(2), Seconds(4), [this](TaskContext context)
        {
            if (!me->IsInCombat())
                me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);

            if (context.GetRepeatCounter() < 8 || me->IsInCombat())
                context.Repeat(Seconds(2), Seconds(4));
            else
                me->DespawnOrUnsummon();
        });
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_isAttacker)
            me->DespawnOrUnsummon();
        else
            npc_lost_isles_oomlot_pygmy::EnterEvadeMode(why);
    }

    void JustDied(Unit* killer) override
    {
        if (Player* player = GetPlayerOf(killer))
            player->KilledMonsterCredit(NPC_OOMLOT_WARRIOR_CREDIT);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    bool _isAttacker;
};

// 38643 - Goblin Captive, held by the whirlwind of the shaman in front of him
struct npc_lost_isles_goblin_captive : public ScriptedAI
{
    npc_lost_isles_goblin_captive(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_CAPTIVE_WHIRLWIND, true);
        DoCastSelf(SPELL_SUMMON_OOMLOT_SHAMAN, true);
    }

    void JustSummoned(Creature* shaman) override
    {
        shaman->SetFacingToObject(me);
        shaman->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_SPELL_CHANNEL_OMNI);
    }

    void SummonedCreatureDies(Creature* /*shaman*/, Unit* /*killer*/) override
    {
        me->RemoveAurasDueToSpell(SPELL_CAPTIVE_WHIRLWIND);

        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            Talk(urand(0, 3));
        }).Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MoveRandom(20.0f);
            me->DespawnOrUnsummon(Seconds(4));
        });
    }

    void SummonedCreatureDespawn(Creature* shaman) override
    {
        // The shaman is gone without a fight, the next captive brings another one
        if (shaman->IsAlive())
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 38696 - Yngwie
struct npc_lost_isles_yngwie : public npc_lost_isles_oomlot_pygmy
{
    npc_lost_isles_yngwie(Creature* creature) : npc_lost_isles_oomlot_pygmy(creature), _isHurt(false) { }

    void Reset() override
    {
        _isHurt = false;
    }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_YNGWIE_AGGRO, who);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_isHurt && me->HealthBelowPctDamaged(40, damage))
        {
            _isHurt = true;
            Talk(SAY_YNGWIE_HURT);
        }
    }

private:
    bool _isHurt;
};

// ######################################################
// Up the Volcano
// ######################################################

enum Volcano
{
    NPC_GOBLIN_ZOMBIE                       = 38753,
    NPC_GOBLIN_ZOMBIE_CREDIT                = 38807,
    NPC_GAAHL                               = 38808,
    NPC_MALMO                               = 38809,
    NPC_TELOCH                              = 38810,
    NPC_VOLCANOTH                           = 38855,
    NPC_VOLCANOTH_CREDIT                    = 38868,

    ITEM_SUPER_BOOSTER_ROCKET_BOOTS         = 52013,

    SPELL_SUMMON_ROCKET_BOOTS               = 72889,
    SPELL_ROCKET_BOOTS_FORCE_FLAMES         = 72897,
    SPELL_ROCKET_BOOTS_FLAMES               = 72885,
    SPELL_NEW_ROCKET_BOOTS                  = 72948,
    SPELL_SUMMON_ZOMBIE_NORD                = 72936,
    SPELL_SUMMON_ZOMBIE_SOR                 = 72937,
    SPELL_SUMMON_ZOMBIE_OST                 = 72938,
    SPELL_VOLCANOTH_BREATH                  = 73016,
    SPELL_VOLCANOTH_QUAKE                   = 72993,
    SPELL_VOLCANOTH_DEATH_EXPLOSION         = 73194,

    EMOTE_VOLCANOTH_BREATH                  = 0
};

Position const LostPeak = { 1440.0f, 1780.0f, 290.0f };

// 72891 - Super Booster Rocket Boots
class spell_lost_isles_super_booster_rocket_boots : public SpellScript
{
    SpellCastResult CheckPlace()
    {
        Unit* caster = GetCaster();
        if (caster->GetVehicle())
            return SPELL_FAILED_NOT_ON_TRANSPORT;

        if (!IsWorkingOn(caster->ToPlayer(), QUEST_ZOMBIES_VS_ROCKET_BOOTS) || caster->GetExactDist2d(&LostPeak) > 650.0f)
            return SPELL_FAILED_INCORRECT_AREA;

        return SPELL_CAST_OK;
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetCaster(), SPELL_SUMMON_ROCKET_BOOTS, true);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_super_booster_rocket_boots::CheckPlace);
        OnEffectHitTarget.Register(&spell_lost_isles_super_booster_rocket_boots::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 38802 - Super Booster Rocket Boots
struct npc_lost_isles_super_booster_rocket_boots : public PlayerVehicleAI
{
    npc_lost_isles_super_booster_rocket_boots(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* player) override
    {
        player->CastSpell(player, SPELL_ROCKET_BOOTS_FLAMES, true);

        // The boots run dry when the work is done or the player leaves the villages
        _scheduler.Schedule(Seconds(2), [this](TaskContext context)
        {
            Player* driver = GetDriver();
            if (driver && (!IsWorkingOn(driver, QUEST_ZOMBIES_VS_ROCKET_BOOTS) || me->GetExactDist2d(&LostPeak) > 650.0f))
                driver->ExitVehicle();
            else
                context.Repeat(Seconds(2));
        });
    }

    void PlayerLeft(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_ROCKET_BOOTS_FLAMES);
    }
};

// 38753 - Goblin Zombie
struct npc_lost_isles_goblin_zombie : public ScriptedAI
{
    npc_lost_isles_goblin_zombie(Creature* creature) : ScriptedAI(creature) { }

    void JustDied(Unit* killer) override
    {
        if (Player* player = GetPlayerOf(killer))
            player->KilledMonsterCredit(NPC_GOBLIN_ZOMBIE_CREDIT);
    }
};

// 38808 - Gaahl, 38809 - Malmo, 38810 - Teloch
struct npc_lost_isles_oostan_witch_doctor : public ScriptedAI
{
    npc_lost_isles_oostan_witch_doctor(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _summons.DespawnAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _scheduler.Schedule(Seconds(3), [this](TaskContext context)
        {
            switch (me->GetEntry())
            {
                case NPC_GAAHL:
                    DoCastSelf(SPELL_SUMMON_ZOMBIE_NORD);
                    break;
                case NPC_MALMO:
                    DoCastSelf(SPELL_SUMMON_ZOMBIE_SOR);
                    break;
                default:
                    DoCastSelf(SPELL_SUMMON_ZOMBIE_OST);
                    break;
            }

            if (context.GetRepeatCounter() < 2)
                context.Repeat(Seconds(12));
        });
    }

    void JustSummoned(Creature* zombie) override
    {
        _summons.Summon(zombie);
        if (Unit* victim = me->GetVictim())
            zombie->AI()->AttackStart(victim);
    }

    void SummonedCreatureDespawn(Creature* zombie) override
    {
        _summons.Despawn(zombie);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll();
        _summons.DespawnAll();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    SummonList _summons;
};

// 73066 - Bootzooka
class spell_lost_isles_bootzooka : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_VOLCANOTH)
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_bootzooka::CheckTarget);
    }
};

// 38855 - Volcanoth
struct npc_lost_isles_volcanoth : public ScriptedAI
{
    npc_lost_isles_volcanoth(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        me->SetControlled(false, UNIT_STATE_ROOT);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _scheduler.Schedule(Seconds(8), [this](TaskContext context)
        {
            // He stands still for a moment, that is the time to step aside
            Talk(EMOTE_VOLCANOTH_BREATH);
            me->SetControlled(true, UNIT_STATE_ROOT);
            _breathDirection = me->GetOrientation();
            DoCastSelf(SPELL_VOLCANOTH_BREATH, true);

            _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
            {
                me->SetFacingTo(_breathDirection);
                me->SetOrientation(_breathDirection);

                std::vector<Unit*> targets;
                for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
                    if (ref->GetVictim()->IsWithinDist(me, 45.0f) && me->HasInArc(float(M_PI) / 3.0f, ref->GetVictim()))
                        targets.push_back(ref->GetVictim());

                for (Unit* target : targets)
                    Unit::DealDamage(me, target, target->CountPctFromMaxHealth(25), 0, DIRECT_DAMAGE, SPELL_SCHOOL_MASK_FIRE);
            }).Schedule(Seconds(3), [this](TaskContext /*context*/)
            {
                me->SetControlled(false, UNIT_STATE_ROOT);
            });

            context.Repeat(Seconds(14));
        }).Schedule(Seconds(14), [this](TaskContext context)
        {
            DoCastSelf(SPELL_VOLCANOTH_QUAKE, true);
            context.Repeat(Seconds(14));
        });
    }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll();
        DoCastSelf(SPELL_VOLCANOTH_DEATH_EXPLOSION, true);

        // Everybody who fights here did his part
        me->GetMap()->DoOnPlayers([this](Player* player)
        {
            if (player->IsWithinDist(me, 100.0f) && player->IsInPhase(me))
                player->KilledMonsterCredit(NPC_VOLCANOTH_CREDIT);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    float _breathDirection = 0.0f;
};

// ######################################################
// Old Friends
// ######################################################

enum OldFriends
{
    NPC_FLYING_BOMBER_IN_LAIR               = 38929,
    NPC_SASSY_IN_LAIR                       = 38928,

    SPELL_SUMMON_FLYING_BOMBER              = 73105,
    SPELL_BOMBER_ON_FIRE                    = 73191,
    SPELL_BOMBER_SPEED                      = 73203,
    SPELL_ARRIVAL_AT_LOOKOUT                = 73135,
    SPELL_PARACHUTE                         = 73429,

    SAY_SASSY_COME_ON                       = 0,    // Sassy in the lair

    SAY_SASSY_HANG_ON                       = 0,    // Sassy in the flying bomber
    SAY_SASSY_BEHIND_YOU                    = 1,
    SAY_SASSY_ON_FIRE                       = 2,
    SAY_SASSY_YEEHAA                        = 3,
    SAY_SASSY_COMING_UP                     = 4,
    SAY_SASSY_WHERE_IS_EVERYONE             = 5,
    SAY_SASSY_BACK_SEAT                     = 6,
    SAY_SASSY_WE_ARE_TOAST                  = 7,

    POINT_LOOKOUT                           = 1
};

float constexpr BomberSpeed = 30.0f;

// Out of the lair through the old lava tube, over Oomlot Village and the town to the Warchief's Lookout
Position const BomberPath[] =
{
    { 1163.9f, 1093.6f, 124.8f },
    { 1122.0f, 1147.0f, 138.0f },
    { 1085.0f, 1172.0f, 138.0f },
    { 1050.0f, 1180.0f, 134.0f },
    { 1022.0f, 1203.0f, 126.0f },
    { 1004.0f, 1232.0f, 114.0f },
    { 992.0f, 1270.0f, 104.0f },
    { 993.0f, 1310.0f, 93.0f },
    { 1005.0f, 1350.0f, 85.0f },
    { 1024.0f, 1385.0f, 82.0f },
    { 1033.0f, 1425.0f, 86.0f },
    { 1034.0f, 1465.0f, 97.0f },
    { 1033.0f, 1500.0f, 105.0f },
    { 1011.0f, 1507.0f, 113.0f },
    { 992.0f, 1529.0f, 121.0f },
    { 965.0f, 1547.0f, 134.0f },
    { 938.0f, 1564.0f, 146.0f },
    { 911.0f, 1581.0f, 157.0f },
    { 893.0f, 1604.0f, 172.0f },
    { 885.0f, 1645.0f, 195.0f },
    { 878.0f, 1690.0f, 200.0f },
    { 870.0f, 1740.0f, 188.0f },
    { 860.0f, 1800.0f, 170.0f },
    { 846.0f, 1885.0f, 160.0f },
    { 832.0f, 1970.0f, 138.0f },
    { 822.0f, 2043.0f, 118.0f },
    { 855.0f, 2115.0f, 102.0f },
    { 905.0f, 2200.0f, 74.0f },
    { 922.0f, 2261.0f, 44.0f },
    { 928.0f, 2325.0f, 27.0f },
    { 950.0f, 2385.0f, 25.0f },
    { 1013.0f, 2370.0f, 30.0f },
    { 1122.0f, 2290.0f, 44.0f },
    { 1225.0f, 2215.0f, 88.0f },
    { 1290.0f, 2283.0f, 82.0f },
    { 1366.0f, 2402.0f, 82.0f },
    { 1440.0f, 2521.0f, 102.0f },
    { 1480.0f, 2585.0f, 128.0f },
    { 1545.0f, 2675.0f, 116.0f },
    { 1578.0f, 2716.0f, 89.0f }
};

struct BomberLine
{
    uint8 PathNode;
    uint8 Text;
    uint32 Spell;
};

BomberLine const BomberLines[] =
{
    { 1,    SAY_SASSY_HANG_ON,              0                       },
    { 7,    SAY_SASSY_BEHIND_YOU,           0                       },
    { 12,   SAY_SASSY_ON_FIRE,              SPELL_BOMBER_ON_FIRE    },
    { 18,   SAY_SASSY_YEEHAA,               0                       },
    { 25,   SAY_SASSY_COMING_UP,            0                       },
    { 29,   SAY_SASSY_WHERE_IS_EVERYONE,    0                       },
    { 31,   SAY_SASSY_BACK_SEAT,            0                       },
    { 34,   SAY_SASSY_WE_ARE_TOAST,         0                       }
};

// 38928 - Sassy Hardwrench in Volcanoth's Lair
struct npc_lost_isles_sassy_in_lair : public ScriptedAI
{
    npc_lost_isles_sassy_in_lair(Creature* creature) : ScriptedAI(creature)
    {
        _scheduler.Schedule(Seconds(3), [this](TaskContext context)
        {
            Player* player = me->SelectNearestPlayer(90.0f);
            if (player && player->GetQuestStatus(QUEST_VOLCANOTH) == QUEST_STATUS_COMPLETE)
            {
                Talk(SAY_SASSY_COME_ON, player);
                context.Repeat(Seconds(25));
            }
            else
                context.Repeat(Seconds(3));
        });
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_OLD_FRIENDS)
            player->CastSpell(player, SPELL_SUMMON_FLYING_BOMBER, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 38918 - Flying Bomber, takes one player to the Warchief's Lookout
struct npc_lost_isles_flying_bomber : public PlayerVehicleAI
{
    npc_lost_isles_flying_bomber(Creature* creature) : PlayerVehicleAI(creature), _hasArrived(false) { }

    void PlayerEntered(Player* player) override
    {
        player->SetClientControl(me, false);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_LOOKOUT, BomberPath, std::size(BomberPath), BomberSpeed, true);

            // The lines belong to places on the way
            float distance = 0.0f;
            uint8 node = 0;
            for (BomberLine const& line : BomberLines)
            {
                for (; node < line.PathNode; ++node)
                    distance += BomberPath[node].GetExactDist(&BomberPath[node + 1]);

                _scheduler.Schedule(Milliseconds(uint32(distance / BomberSpeed * 1000.0f)), [this, line](TaskContext /*context*/)
                {
                    Player* player = GetDriver();
                    if (!player)
                        return;

                    if (Unit* sassy = me->GetVehicleKit() ? me->GetVehicleKit()->GetPassenger(0) : nullptr)
                        if (sassy->GetTypeId() == TYPEID_UNIT)
                            sassy->ToCreature()->AI()->Talk(line.Text, player);

                    if (line.Spell)
                        DoCastSelf(line.Spell, true);
                });
            }
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        // The id of a finished chase is the guid of its target, not a point
        if (type == CHASE_MOTION_TYPE)
            return;

        if (pointId != POINT_LOOKOUT)
            return;

        _hasArrived = true;
        if (Player* player = GetDriver())
        {
            player->ExitVehicle();
            me->CastSpell(player, SPELL_ARRIVAL_AT_LOOKOUT, true);
        }
    }

    void PlayerLeft(Player* player) override
    {
        if (!_hasArrived && player->IsAlive())
            player->CastSpell(player, SPELL_PARACHUTE, true);
    }

private:
    bool _hasArrived;
};

// ######################################################
// At the Warchief's Lookout
// ######################################################

enum WarchiefsLookout
{
    NPC_GNOMEREGAN_STEALTH_FIGHTER          = 39039,

    GO_LAND_MINE                            = 202472,

    SPELL_PRIDE_OF_KEZAN_FLIGHT_SPEED       = 73446,
    SPELL_PRIDE_OF_KEZAN_WARNING            = 73428,
    SPELL_STEALTH_FIGHTER_BURNING           = 73481,

    POINT_SKY_FALLS                         = 1
};

Position const TranquilCoastSky = { 1760.0f, 2950.0f, 120.0f };

// 73425 - Mine Disposal, the Goblin Way: Satchel of Grenades - Effect
class spell_lost_isles_satchel_of_grenades : public SpellScript
{
    void HandleMine(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster()->ToPlayer();
        GameObject* mine = GetHitGObj();
        if (!player || !mine || mine->GetEntry() != GO_LAND_MINE || mine->getLootState() != GO_READY)
            return;

        player->KillCreditGO(GO_LAND_MINE);
        mine->SetLootState(GO_ACTIVATED);
        mine->SetGoState(GO_STATE_ACTIVE);
        mine->DespawnOrUnsummon(Seconds(1), Seconds(60));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_lost_isles_satchel_of_grenades::HandleMine, EFFECT_0, SPELL_EFFECT_ACTIVATE_OBJECT);
    }
};

// 39074 - Pride of Kezan
struct npc_lost_isles_pride_of_kezan : public PlayerVehicleAI
{
    npc_lost_isles_pride_of_kezan(Creature* creature) : PlayerVehicleAI(creature), _secondsOutside(0) { }

    void PlayerEntered(Player* /*player*/) override
    {
        me->SetCanFly(true);
        DoCastSelf(SPELL_PRIDE_OF_KEZAN_FLIGHT_SPEED, true);

        _scheduler.Schedule(Seconds(3), [this](TaskContext context)
        {
            if (me->GetExactDist2d(&TranquilCoastSky) < 550.0f)
            {
                _secondsOutside = 0;
                me->RemoveAurasDueToSpell(SPELL_PRIDE_OF_KEZAN_WARNING);
            }
            else if (_secondsOutside == 0)
            {
                _secondsOutside = 3;
                DoCastSelf(SPELL_PRIDE_OF_KEZAN_WARNING, true);
            }
            else if ((_secondsOutside += 3) > 15)
            {
                if (Player* player = GetDriver())
                    player->ExitVehicle();
                return;
            }

            context.Repeat(Seconds(3));
        });
    }

    void PlayerLeft(Player* player) override
    {
        if (player->IsAlive())
            player->CastSpell(player, SPELL_PARACHUTE, true);
    }

private:
    uint32 _secondsOutside;
};

// 39039 - Gnomeregan Stealth Fighter, circles above the coast
struct npc_lost_isles_stealth_fighter : public VehicleAI
{
    npc_lost_isles_stealth_fighter(Creature* creature) : VehicleAI(creature) { }

    void JustAppeared() override
    {
        VehicleAI::JustAppeared();

        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _scheduler.CancelAll();
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            Position const& home = me->GetHomePosition();
            float radius = frand(35.0f, 60.0f);
            me->GetMotionMaster()->MoveCirclePath(home.GetPositionX(), home.GetPositionY(), home.GetPositionZ() + frand(-8.0f, 12.0f), radius, roll_chance_i(50), 12, frand(14.0f, 20.0f));
        });
    }

    void AttackStart(Unit* /*who*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll();
        DoCastSelf(SPELL_STEALTH_FIGHTER_BURNING, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// ######################################################
// Let's Ride
// ######################################################

float constexpr BastiaSpeed = 18.0f;

// From the Tranquil Coast over the ramp and through the jungle to Sky Falls, the points lie on the ground
Position const BastiaPath[] =
{
    { 1713.0f, 2857.0f, 16.0f },
    { 1726.9f, 2865.0f, 11.0f },
    { 1751.1f, 2879.0f, 9.7f },
    { 1754.6f, 2881.0f, 10.2f },
    { 1761.5f, 2885.0f, 16.8f },
    { 1768.4f, 2889.0f, 19.4f },
    { 1768.0f, 2881.1f, 24.4f },
    { 1767.7f, 2873.1f, 24.1f },
    { 1767.3f, 2865.1f, 31.6f },
    { 1767.1f, 2861.1f, 32.7f },
    { 1766.2f, 2853.1f, 39.2f },
    { 1762.4f, 2821.4f, 47.0f },
    { 1758.3f, 2787.5f, 61.1f },
    { 1763.3f, 2772.3f, 65.5f },
    { 1767.0f, 2760.9f, 66.0f },
    { 1771.8f, 2754.5f, 63.6f },
    { 1788.5f, 2732.0f, 64.5f },
    { 1800.0f, 2716.7f, 69.3f },
    { 1800.0f, 2712.5f, 70.2f },
    { 1812.5f, 2700.0f, 71.6f },
    { 1812.5f, 2695.8f, 72.3f },
    { 1858.3f, 2650.0f, 79.3f },
    { 1866.7f, 2591.7f, 86.3f },
    { 1879.2f, 2579.2f, 87.0f },
    { 1887.5f, 2562.5f, 88.4f },
    { 1887.5f, 2554.2f, 89.4f },
    { 1891.7f, 2550.0f, 89.4f },
    { 1891.7f, 2504.2f, 93.0f },
    { 1891.7f, 2450.0f, 100.1f },
    { 1904.2f, 2437.5f, 101.2f },
    { 1908.3f, 2429.2f, 101.9f },
    { 1908.3f, 2420.8f, 102.6f },
    { 1916.7f, 2412.5f, 103.1f },
    { 1916.7f, 2379.2f, 104.7f },
    { 1933.3f, 2362.5f, 104.6f },
    { 1933.3f, 2333.3f, 105.7f },
    { 1937.5f, 2329.2f, 105.6f },
    { 1937.5f, 2308.3f, 105.7f },
    { 1937.5f, 2200.0f, 119.5f },
    { 1937.5f, 2108.3f, 142.8f },
    { 1937.5f, 2087.5f, 150.9f },
    { 1945.8f, 2079.2f, 154.8f },
    { 1945.8f, 2075.0f, 156.9f },
    { 1941.7f, 2070.8f, 160.1f },
    { 1941.7f, 2062.5f, 164.0f },
    { 1937.5f, 2062.5f, 166.6f },
    { 1916.7f, 2041.7f, 181.3f },
    { 1912.5f, 2041.7f, 183.4f },
    { 1882.4f, 2011.6f, 204.5f },
    { 1858.3f, 1987.5f, 219.2f },
    { 1854.2f, 1983.3f, 221.2f },
    { 1841.7f, 1970.8f, 221.2f },
    { 1833.3f, 1970.8f, 220.8f },
    { 1825.0f, 1962.5f, 220.7f }
};

// 39152 - Bastia, takes one player to Sky Falls
struct npc_lost_isles_bastia : public PlayerVehicleAI
{
    npc_lost_isles_bastia(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* /*player*/) override
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_SKY_FALLS, BastiaPath, std::size(BastiaPath), BastiaSpeed, false);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_SKY_FALLS)
            if (Player* player = GetDriver())
                player->ExitVehicle();
    }
};

// ######################################################
// The Gallywix Labor Mine
// ######################################################

enum GallywixLaborMine
{
    NPC_GOBLIN_SURVIVOR                     = 38409,
    NPC_KEZAN_CITIZEN                       = 38745,
    NPC_BLASTSHADOW                         = 39194,
    NPC_DELICIA_WHIPSNAPS                   = 39195,
    NPC_FREED_ACE                           = 39198,
    NPC_FREED_IZZY                          = 39200,
    NPC_FREED_GOBBER                        = 39201,
    NPC_SOULSTONE_CREDIT                    = 39276,
    NPC_MINE_CART_RIDE_CREDIT               = 39335,

    SPELL_COWERING                          = 73617,
    SPELL_FREE_ACE                          = 73602,
    SPELL_FREE_IZZY                         = 73613,
    SPELL_FREE_GOBBER                       = 73614,
    SPELL_GREELY_IS_WITH_PLAYER             = 73616,
    SPELL_SUMMON_GREELY_AGAIN               = 73648,
    SPELL_SUMMON_SOULSTONE_CHEST            = 73703,
    SPELL_BLASTSHADOW_DESTROYED             = 73723,
    SPELL_MINE_CART_RIDE                    = 73759,

    SAY_GREELY_IDEA                         = 0,
    SAY_GREELY_MORALE_BOOST                 = 1,
    SAY_GREELY_THROW_IT                     = 2,
    SAY_GREELY_NORTHERN_TUNNEL              = 3,

    SAY_SURVIVOR_FIRST_IDEA                 = 5,
    SAY_SURVIVOR_LAST_IDEA                  = 12,
    SAY_CITIZEN_FIRST_IDEA                  = 1,
    SAY_CITIZEN_LAST_IDEA                   = 3,

    SAY_BLASTSHADOW_AGGRO                   = 0,
    SAY_DELICIA_AGGRO                       = 0,
    SAY_DELICIA_GONE                        = 1,

    POINT_LUMBER_YARD                       = 1
};

// From Kaja'Cola Gives You IDEAS! (TM) until the player leaves the mine with the cart
bool IsInLaborMine(Player* player)
{
    return player->GetQuestRewardStatus(QUEST_KAJACOLA_GIVES_YOU_IDEAS) && !player->GetQuestRewardStatus(QUEST_LIGHT_AT_THE_END_OF_THE_TUNNEL);
}

// Friends who follow one player through the mine
struct LaborMineCompanionAI : public PlayerBoundAI
{
    LaborMineCompanionAI(Creature* creature) : PlayerBoundAI(creature, 5000.0f) { }

    void BoundTo(Player* player) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->GetMotionMaster()->MoveFollow(player, 2.5f, GetFollowAngle());
    }

    bool IsNeededBy(Player* player) override
    {
        if (!IsInLaborMine(player) || !me->IsInPhase(player))
            return false;

        // He jumped down somewhere
        if (!me->IsWithinDist(player, 60.0f))
            me->NearTeleportTo(player->GetPosition());

        return true;
    }

private:
    float GetFollowAngle() const
    {
        switch (me->GetEntry())
        {
            case NPC_PERSONAL_GREELY:
                return float(M_PI) / 2.0f;
            case NPC_FREED_ACE:
                return float(M_PI) * 0.8f;
            case NPC_FREED_IZZY:
                return float(M_PI);
            default:
                return float(M_PI) * 1.2f;
        }
    }
};

// 39198 - Ace, 39200 - Izzy, 39201 - Gobber
struct npc_lost_isles_freed_friend : public LaborMineCompanionAI
{
    npc_lost_isles_freed_friend(Creature* creature) : LaborMineCompanionAI(creature) { }

    void BoundTo(Player* player) override
    {
        LaborMineCompanionAI::BoundTo(player);

        // They have ideas again
        if (me->GetEntry() == NPC_FREED_ACE)
            Talk(0, player);
        else if (me->GetEntry() == NPC_FREED_IZZY)
            Talk(uint8(urand(0, 1)), player);
    }
};

// 39199 - Assistant Greely, gives the quests of the mine to the player who woke her up
struct npc_lost_isles_personal_greely : public LaborMineCompanionAI
{
    npc_lost_isles_personal_greely(Creature* creature) : LaborMineCompanionAI(creature) { }

    void BoundTo(Player* player) override
    {
        LaborMineCompanionAI::BoundTo(player);
        Talk(SAY_GREELY_IDEA, player);
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_MORALE_BOOST:
                Talk(SAY_GREELY_MORALE_BOOST, player);
                break;
            case QUEST_THROW_IT_ON_THE_GROUND:
                Talk(SAY_GREELY_THROW_IT, player);
                break;
            case QUEST_LIGHT_AT_THE_END_OF_THE_TUNNEL:
                Talk(SAY_GREELY_NORTHERN_TUNNEL, player);
                break;
            default:
                break;
        }
    }
};

// 73616 - Kaja'Cola Gives You IDEAS! (TM): Assistant Greely is there. The aura comes back with a login, but not her.
class spell_lost_isles_greely_is_with_player : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (target->GetTypeId() != TYPEID_PLAYER)
            return;

        // The aura can be there before the player is on the map
        target->m_Events.AddEventAtOffset([player = target->ToPlayer()]()
        {
            if (!player->IsInWorld() || !player->HasAura(SPELL_GREELY_IS_WITH_PLAYER) || !IsInLaborMine(player))
                return;

            std::list<Creature*> greelys;
            player->GetCreatureListWithEntryInGrid(greelys, NPC_PERSONAL_GREELY, 150.0f);
            for (Creature* greely : greelys)
                if (greely->IsSummon() && greely->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                    return;

            player->CastSpell(player, SPELL_SUMMON_GREELY_AGAIN, true);
        }, Seconds(2));
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_lost_isles_greely_is_with_player::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 73583 - Kaja'Cola Zero-One
class spell_lost_isles_kajacola_zero_one : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || !target->HasAura(SPELL_COWERING))
            return SPELL_FAILED_BAD_TARGETS;

        switch (target->GetEntry())
        {
            case NPC_ACE:
            case NPC_IZZY:
            case NPC_GOBBER:
            case NPC_GOBLIN_SURVIVOR:
            case NPC_KEZAN_CITIZEN:
                return SPELL_CAST_OK;
            default:
                return SPELL_FAILED_BAD_TARGETS;
        }
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* goblin = GetHitCreature();
        if (!player || !goblin || !goblin->HasAura(SPELL_COWERING))
            return;

        // The three friends stay there for the other players, this one does not see them any more
        switch (goblin->GetEntry())
        {
            case NPC_ACE:
                SetFree(player, goblin, SPELL_FREE_ACE);
                break;
            case NPC_IZZY:
                SetFree(player, goblin, SPELL_FREE_IZZY);
                break;
            case NPC_GOBBER:
                SetFree(player, goblin, SPELL_FREE_GOBBER);
                break;
            default:
                player->KilledMonsterCredit(NPC_GOBLIN_SURVIVOR);
                if (goblin->GetEntry() == NPC_KEZAN_CITIZEN)
                    goblin->AI()->Talk(uint8(urand(SAY_CITIZEN_FIRST_IDEA, SAY_CITIZEN_LAST_IDEA)));
                else
                    goblin->AI()->Talk(uint8(urand(SAY_SURVIVOR_FIRST_IDEA, SAY_SURVIVOR_LAST_IDEA)));

                goblin->RemoveAurasDueToSpell(SPELL_COWERING);
                goblin->SetWalk(false);
                goblin->GetMotionMaster()->MoveRandom(25.0f);
                goblin->DespawnOrUnsummon(Seconds(6));
                break;
        }
    }

    void SetFree(Player* player, Creature* captive, uint32 spell)
    {
        player->KilledMonsterCredit(captive->GetEntry());
        captive->CastSpell(player, spell, true);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_kajacola_zero_one::CheckTarget);
        OnEffectHitTarget.Register(&spell_lost_isles_kajacola_zero_one::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 39194 - Blastshadow the Brutemaster
struct npc_lost_isles_blastshadow : public ScriptedAI
{
    npc_lost_isles_blastshadow(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_BLASTSHADOW_AGGRO, who);
        if (Creature* delicia = me->FindNearestCreature(NPC_DELICIA_WHIPSNAPS, 30.0f))
            if (!delicia->IsInCombat())
                delicia->AI()->AttackStart(who);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The demon has to go back, and the soulstone lies on the ground
        if (Creature* delicia = me->FindNearestCreature(NPC_DELICIA_WHIPSNAPS, 60.0f))
        {
            delicia->AI()->Talk(SAY_DELICIA_GONE);
            delicia->DespawnOrUnsummon(Seconds(1));
        }

        DoCastSelf(SPELL_SUMMON_SOULSTONE_CHEST, true);
    }
};

// 39195 - Delicia Whipsnaps
struct npc_lost_isles_delicia_whipsnaps : public ScriptedAI
{
    npc_lost_isles_delicia_whipsnaps(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_DELICIA_AGGRO, who);
        if (Creature* blastshadow = me->FindNearestCreature(NPC_BLASTSHADOW, 30.0f))
            if (!blastshadow->IsInCombat())
                blastshadow->AI()->AttackStart(who);
    }
};

// 73702 - Blastshadow's Soulstone, breaks at the corpse of its owner
class spell_lost_isles_blastshadows_soulstone : public SpellScript
{
    SpellCastResult CheckCorpse()
    {
        if (GetCaster()->FindNearestCreature(NPC_BLASTSHADOW, 15.0f, false))
            return SPELL_CAST_OK;

        return GetCaster()->FindNearestCreature(NPC_BLASTSHADOW, 15.0f) ? SPELL_FAILED_TARGET_NOT_DEAD : SPELL_FAILED_BAD_TARGETS;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        player->KilledMonsterCredit(NPC_SOULSTONE_CREDIT);
        if (Creature* blastshadow = player->FindNearestCreature(NPC_BLASTSHADOW, 20.0f, false))
            blastshadow->CastSpell(blastshadow, SPELL_BLASTSHADOW_DESTROYED, true);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_blastshadows_soulstone::CheckCorpse);
        OnEffectHitTarget.Register(&spell_lost_isles_blastshadows_soulstone::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// ######################################################
// Wild Mine Cart Ride
// ######################################################

float constexpr MineCartSpeed = 22.0f;

// Down the slope of the volcano to the Bilgewater Lumber Yard
Position const MineCartPath[] =
{
    { 2058.6f, 1842.0f, 140.0f },
    { 2091.7f, 1841.7f, 136.1f },
    { 2095.8f, 1837.5f, 134.7f },
    { 2120.8f, 1837.5f, 127.9f },
    { 2125.0f, 1837.5f, 126.6f },
    { 2137.5f, 1825.0f, 117.1f },
    { 2154.2f, 1825.0f, 110.4f },
    { 2170.8f, 1841.7f, 101.1f },
    { 2183.3f, 1841.7f, 97.5f },
    { 2195.8f, 1854.2f, 89.8f },
    { 2241.7f, 1854.2f, 72.7f },
    { 2245.8f, 1858.3f, 70.5f },
    { 2308.3f, 1858.3f, 44.0f },
    { 2333.3f, 1879.2f, 34.7f },
    { 2337.5f, 1879.2f, 33.7f },
    { 2362.5f, 1904.2f, 26.4f },
    { 2370.8f, 1912.5f, 22.6f }
};

// 39341 - Mine Cart in front of the tunnel
struct npc_lost_isles_mine_cart : public ScriptedAI
{
    npc_lost_isles_mine_cart(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_WILD_MINE_CART_RIDE)
            me->CastSpell(player, SPELL_MINE_CART_RIDE, true);
    }

    bool GossipHello(Player* player) override
    {
        if (!IsWorkingOn(player, QUEST_WILD_MINE_CART_RIDE) || player->GetVehicle())
            return false;

        CloseGossipMenuFor(player);
        me->CastSpell(player, SPELL_MINE_CART_RIDE, true);
        return true;
    }
};

// 39329 - Mine Cart, takes one player down
struct npc_lost_isles_wild_mine_cart : public PlayerVehicleAI
{
    npc_lost_isles_wild_mine_cart(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* /*player*/) override
    {
        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_LUMBER_YARD, MineCartPath, std::size(MineCartPath), MineCartSpeed, false);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_LUMBER_YARD)
            return;

        if (Player* player = GetDriver())
        {
            player->ExitVehicle();
            player->KilledMonsterCredit(NPC_MINE_CART_RIDE_CREDIT);
        }
    }
};

// ######################################################
// Bilgewater Lumber Yard and KTC Oil Platform
// ######################################################

enum LumberYard
{
    NPC_BUNNY                               = 23837,
    NPC_BUNNY_BIG                           = 33765,
    NPC_BUNNY_GIGANTIC                      = 39375,
    NPC_CHIP_ENDALE                         = 39363,
    NPC_CANDY_CANE                          = 39426,
    NPC_EXPLOSION_CONTROLLER                = 39383,

    SPELL_OIL_EXPLOSION_1                   = 73904,
    SPELL_OIL_EXPLOSION_2                   = 73890,
    SPELL_OIL_EXPLOSION_3                   = 73891,
    SPELL_OIL_CAMERA_SHAKE                  = 73905,

    SAY_CHIP_AGGRO                          = 0,
    SAY_CANDY_SWEETIE                       = 0,
    SAY_CANDY_CABIN_BOYS                    = 1
};

// 39363 - Chip Endale
struct npc_lost_isles_chip_endale : public ScriptedAI
{
    npc_lost_isles_chip_endale(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_CHIP_AGGRO, who);
    }
};

// 39426 - Candy Cane, does not say the same to him and to her
struct npc_lost_isles_candy_cane : public ScriptedAI
{
    npc_lost_isles_candy_cane(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        if (Player* player = GetPlayerOf(who))
            Talk(player->getGender() == GENDER_FEMALE ? SAY_CANDY_CABIN_BOYS : SAY_CANDY_SWEETIE, player);
    }
};

// 205061 - Big Red Button
struct go_lost_isles_big_red_button : public GameObjectAI
{
    go_lost_isles_big_red_button(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        if (!IsWorkingOn(player, QUEST_GOOD_BYE_SWEET_OIL))
            return true;

        player->SummonCreature(NPC_EXPLOSION_CONTROLLER, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 12 * IN_MILLISECONDS, 0, player->GetGUID());
        return false;
    }
};

// 39383 - Good-bye, Sweet Oil Explosion Controller Bunny
struct npc_lost_isles_oil_explosion_controller : public PlayerBoundAI
{
    npc_lost_isles_oil_explosion_controller(Creature* creature) : PlayerBoundAI(creature) { }

    void BoundTo(Player* player) override
    {
        me->SetReactState(REACT_PASSIVE);

        for (uint32 entry : { NPC_BUNNY, NPC_BUNNY_BIG, NPC_BUNNY_GIGANTIC })
        {
            std::list<Creature*> bunnies;
            player->GetCreatureListWithEntryInGrid(bunnies, entry, 90.0f);
            for (Creature* bunny : bunnies)
                _bunnies.push_back(bunny->GetGUID());
        }

        _scheduler.Schedule(Milliseconds(1500), [this](TaskContext context)
        {
            if (!_bunnies.empty())
                if (Creature* bunny = ObjectAccessor::GetCreature(*me, _bunnies[urand(0, _bunnies.size() - 1)]))
                    bunny->CastSpell(bunny, RAND(SPELL_OIL_EXPLOSION_1, SPELL_OIL_EXPLOSION_2), true);

            if (context.GetRepeatCounter() % 4 == 0)
                DoCastSelf(SPELL_OIL_CAMERA_SHAKE, true);

            context.Repeat(Milliseconds(400));
        }).Schedule(Seconds(9), [this](TaskContext /*context*/)
        {
            // The last one, the platform burns from now on
            DoCastSelf(SPELL_OIL_EXPLOSION_3, true);
            DoCastSelf(SPELL_OIL_CAMERA_SHAKE, true);
        });
    }

private:
    std::vector<ObjectGuid> _bunnies;
};

// ######################################################
// The Slave Pits
// ######################################################

enum SlavePits
{
    NPC_CAPTURED_GOBLIN                     = 39456,

    SPELL_ESCAPE_VELOCITY_INTERACT          = 73947,
    SPELL_ESCAPE_VELOCITY_ROCKETS           = 73948,

    SAY_CAPTURED_TELL_MY_HUSBAND            = 0,
    SAY_CAPTURED_MOMMY                      = 1,
    SAY_CAPTURED_COUNTDOWN                  = 2,
    SAY_CAPTURED_TELL_MY_WIFE               = 3,
    SAY_CAPTURED_BOTTOM_OF_THE_CAGE         = 4,
    SAY_CAPTURED_OPEN_THE_DOOR              = 5,

    POINT_ORBIT                             = 1
};

Position const FootbombUniformWorkshop = { 2124.0f, 2404.0f, 45.0f, 3.18f };

// 47956 - Footbomb Uniform, the player brings it to Hobart
struct npc_lost_isles_unfinished_uniform : public PlayerVehicleAI
{
    npc_lost_isles_unfinished_uniform(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* /*player*/) override
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext context)
        {
            if (me->IsWithinDist3d(&FootbombUniformWorkshop, 15.0f))
            {
                if (Player* player = GetDriver())
                    player->ExitVehicle();
                return;
            }

            context.Repeat(Seconds(1));
        });
    }
};

// 39456 - Captured Goblin
struct npc_lost_isles_captured_goblin : public ScriptedAI
{
    npc_lost_isles_captured_goblin(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        Player* player = caster->ToPlayer();
        if (!player || spellInfo->Id != SPELL_ESCAPE_VELOCITY_INTERACT || !me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
            return;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        player->KilledMonsterCredit(NPC_CAPTURED_GOBLIN);

        Talk(RAND(me->getGender() == GENDER_FEMALE ? SAY_CAPTURED_TELL_MY_HUSBAND : SAY_CAPTURED_TELL_MY_WIFE,
            SAY_CAPTURED_MOMMY, SAY_CAPTURED_COUNTDOWN, SAY_CAPTURED_BOTTOM_OF_THE_CAGE, SAY_CAPTURED_OPEN_THE_DOOR), player);
        DoCastSelf(SPELL_ESCAPE_VELOCITY_ROCKETS, true);

        _scheduler.Schedule(Milliseconds(1500), [this](TaskContext /*context*/)
        {
            Position orbit = me->GetPosition();
            orbit.m_positionZ += 150.0f;

            Movement::MoveSplineInit init(me);
            init.MoveTo(orbit.GetPositionX(), orbit.GetPositionY(), orbit.GetPositionZ(), false);
            init.SetFly();
            init.SetVelocity(28.0f);
            me->GetMotionMaster()->LaunchMoveSpline(std::move(init), POINT_ORBIT, MOTION_SLOT_ACTIVE, POINT_MOTION_TYPE);
            me->DespawnOrUnsummon(Seconds(5));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// ######################################################
// Final Confrontation
// ######################################################

enum FinalConfrontation
{
    NPC_TRADE_PRINCE_GALLYWIX               = 39582,
    NPC_THRALL_DOCKS                        = 39594,
    NPC_ULTIMATE_FOOTBOMB_UNIFORM           = 39598,

    SPELL_TOXIC_ASSETS                      = 74000,
    SPELL_DOWNSIZE                          = 74003,
    SPELL_YOURE_FIRED                       = 74004,
    SPELL_CASH_FLOW                         = 74005,
    SPELL_LEAVING_AREA                      = 74007,

    SAY_GALLYWIX_MONEY                      = 0,
    SAY_GALLYWIX_BIG_G                      = 1,
    SAY_GALLYWIX_CASH_FLOW                  = 2,
    SAY_GALLYWIX_TRAITOR                    = 3,
    SAY_GALLYWIX_TOXIC_1                    = 4,
    SAY_GALLYWIX_DOWNSIZE_1                 = 5,
    SAY_GALLYWIX_TOXIC_2                    = 6,
    SAY_GALLYWIX_DOWNSIZE_2                 = 7,
    SAY_GALLYWIX_UNCLE                      = 8,
    SAY_GALLYWIX_BEATEN                     = 9,
    SAY_GALLYWIX_YOUR_GOBLIN                = 10,
    SAY_GALLYWIX_FOR_THE_HORDE              = 11,

    EMOTE_THRALL_GRUNTS                     = 0,
    SAY_THRALL_TRADE_PRINCE                 = 1,
    SAY_THRALL_REPRESENTATIVE               = 2,
    SAY_THRALL_AZSHARA                      = 3,

    SAY_UNIFORM_LEAVING_AREA                = 0,

    FACTION_FRIENDLY_TO_ALL                 = 35
};

float constexpr ConfrontationRange = 100.0f;

// 39582 - Trade Prince Gallywix. He fights against Thrall all the time, only the players in their uniforms can beat him.
struct npc_lost_isles_trade_prince_gallywix : public ScriptedAI
{
    npc_lost_isles_trade_prince_gallywix(Creature* creature) : ScriptedAI(creature), _isBeaten(false), _hasGreeted(false), _quietTime(0) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _isBeaten = false;
        _hasGreeted = false;
        me->SetReactState(REACT_AGGRESSIVE);

        _scheduler.Schedule(Seconds(2), [this](TaskContext context)
        {
            // The duel with Thrall goes on without a player
            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_DOCKS, 40.0f))
            {
                if (!thrall->GetVictim())
                    thrall->AI()->AttackStart(me);

                if (!me->GetVictim())
                    AttackStart(thrall);
            }

            // The player has given up, the next one starts from the beginning
            if (_hasGreeted && ++_quietTime > 10)
            {
                _hasGreeted = false;
                me->SetFullHealth();
            }

            context.Repeat(Seconds(2));
        }).Schedule(Seconds(5), [this](TaskContext context)
        {
            DoCastVictim(SPELL_CASH_FLOW);
            if (_hasGreeted)
                Talk(RAND(SAY_GALLYWIX_MONEY, SAY_GALLYWIX_CASH_FLOW));
            context.Repeat(Seconds(12), Seconds(16));
        }).Schedule(Seconds(9), [this](TaskContext context)
        {
            if (_hasGreeted)
            {
                Talk(RAND(SAY_GALLYWIX_DOWNSIZE_1, SAY_GALLYWIX_DOWNSIZE_2));
                DoCastVictim(SPELL_DOWNSIZE);
            }
            context.Repeat(Seconds(25), Seconds(30));
        }).Schedule(Seconds(14), [this](TaskContext context)
        {
            if (_hasGreeted)
            {
                Talk(RAND(SAY_GALLYWIX_TOXIC_1, SAY_GALLYWIX_TOXIC_2));
                DoCastSelf(SPELL_TOXIC_ASSETS);
            }
            context.Repeat(Seconds(20), Seconds(25));
        }).Schedule(Seconds(20), [this](TaskContext context)
        {
            if (_hasGreeted)
            {
                Talk(SAY_GALLYWIX_BIG_G);
                DoCastVictim(SPELL_YOURE_FIRED);
            }
            context.Repeat(Seconds(18), Seconds(24));
        });
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        Player* player = GetPlayerOf(attacker);
        if (_isBeaten || !player)
        {
            damage = 0;
            return;
        }

        _quietTime = 0;
        if (!_hasGreeted)
        {
            _hasGreeted = true;
            Talk(SAY_GALLYWIX_TRAITOR, player);
        }

        if (damage >= me->GetHealth() || me->HealthBelowPctDamaged(5, damage))
        {
            damage = 0;
            GiveUp();
        }
    }

    // The players stay with their quest when he wins, so there is nothing to do for him
    void KilledUnit(Unit* /*victim*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (_isBeaten || !UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    void GiveUp()
    {
        _isBeaten = true;
        _scheduler.CancelAll();

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, ConfrontationRange);
        for (Player* player : players)
            if (IsWorkingOn(player, QUEST_FINAL_CONFRONTATION))
                player->KilledMonsterCredit(NPC_TRADE_PRINCE_GALLYWIX);

        SetFight(me, false);
        if (Creature* thrall = GetThrall())
            SetFight(thrall, false);

        Talk(SAY_GALLYWIX_UNCLE);
        Say(Seconds(5), me, SAY_GALLYWIX_BEATEN);
        Say(Seconds(12), GetThrall(), EMOTE_THRALL_GRUNTS);
        Say(Seconds(16), me, SAY_GALLYWIX_YOUR_GOBLIN);
        Say(Seconds(21), GetThrall(), SAY_THRALL_TRADE_PRINCE);
        Say(Seconds(27), GetThrall(), SAY_THRALL_REPRESENTATIVE);
        Say(Seconds(34), GetThrall(), SAY_THRALL_AZSHARA);
        Say(Seconds(41), me, SAY_GALLYWIX_FOR_THE_HORDE);

        // The next one can come
        _scheduler.Schedule(Seconds(48), [this](TaskContext /*context*/)
        {
            if (Creature* thrall = GetThrall())
                SetFight(thrall, true);

            SetFight(me, true);
            me->SetFullHealth();
            Reset();
        });
    }

    Creature* GetThrall() const { return me->FindNearestCreature(NPC_THRALL_DOCKS, 60.0f); }

    void Say(Milliseconds delay, Creature* speaker, uint8 text)
    {
        if (!speaker)
            return;

        _scheduler.Schedule(delay, [this, guid = speaker->GetGUID(), text](TaskContext /*context*/)
        {
            if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                creature->AI()->Talk(text);
        });
    }

    void SetFight(Creature* creature, bool apply)
    {
        if (apply)
        {
            creature->RestoreFaction();
            creature->SetReactState(REACT_AGGRESSIVE);
        }
        else
        {
            creature->SetReactState(REACT_PASSIVE);
            creature->InterruptNonMeleeSpells(false);
            creature->CombatStop(true);
            creature->SetFaction(FACTION_FRIENDLY_TO_ALL);
            creature->GetMotionMaster()->Clear();
            creature->GetMotionMaster()->MoveIdle();
        }
    }

    TaskScheduler _scheduler;
    bool _isBeaten;
    bool _hasGreeted;
    uint32 _quietTime;
};

// 39594 - Thrall, does not beat Gallywix without a player
struct npc_lost_isles_thrall_docks : public ScriptedAI
{
    npc_lost_isles_thrall_docks(Creature* creature) : ScriptedAI(creature) { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (who->GetEntry() == NPC_TRADE_PRINCE_GALLYWIX)
            ScriptedAI::MoveInLineOfSight(who);
    }
};

// 39598 - Ultimate Footbomb Uniform
struct npc_lost_isles_ultimate_uniform : public PlayerVehicleAI
{
    npc_lost_isles_ultimate_uniform(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* /*player*/) override
    {
        // From the workshop to the slave pits and to the docks
        WatchArea([this]()
        {
            bool isInside = me->GetDistance2d(2281.0f, 2422.0f) < 290.0f;
            if (!isInside && !me->HasAura(SPELL_LEAVING_AREA))
                DoCastSelf(SPELL_LEAVING_AREA, true);

            return isInside;
        }, SAY_UNIFORM_LEAVING_AREA);
    }

    // It has to hold out until Gallywix is beaten, also with a driver who does not know the skills yet
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage /= 2;
    }
};

// ######################################################
// Message for Garrosh
// ######################################################

enum MessageForGarrosh
{
    SPELL_SUMMON_BATTLEWORG                 = 74031,

    POINT_GROMMASH_HOLD                     = 1
};

float constexpr BattleworgSpeed = 18.0f;

// From the dock in Bladefist Bay through the gate of Orgrimmar to Grommash Hold
Position const BattleworgPath[] =
{
    { 1460.4f, -5013.2f, 11.8f },
    { 1444.4f, -5012.0f, 12.6f },
    { 1440.6f, -5005.0f, 11.8f },
    { 1427.5f, -4909.9f, 11.7f },
    { 1413.4f, -4876.7f, 11.7f },
    { 1400.9f, -4847.3f, 15.9f },
    { 1394.7f, -4832.5f, 19.7f },
    { 1391.6f, -4825.2f, 23.6f },
    { 1387.0f, -4814.1f, 26.6f },
    { 1383.0f, -4811.0f, 27.7f },
    { 1380.0f, -4787.2f, 25.5f },
    { 1373.4f, -4735.6f, 28.4f },
    { 1368.4f, -4695.9f, 28.7f },
    { 1363.7f, -4664.3f, 27.1f },
    { 1355.4f, -4625.2f, 25.4f },
    { 1354.5f, -4621.2f, 26.6f },
    { 1350.0f, -4600.0f, 28.4f },
    { 1336.5f, -4566.7f, 31.2f },
    { 1330.9f, -4551.7f, 29.5f },
    { 1328.1f, -4544.2f, 27.3f },
    { 1336.2f, -4460.6f, 25.9f },
    { 1334.0f, -4404.6f, 27.7f },
    { 1342.5f, -4396.2f, 28.9f },
    { 1345.3f, -4393.3f, 27.4f },
    { 1346.8f, -4389.6f, 26.4f },
    { 1352.0f, -4376.0f, 26.3f },
    { 1423.8f, -4370.9f, 25.5f },
    { 1430.2f, -4398.2f, 25.8f },
    { 1444.4f, -4417.6f, 25.5f },
    { 1472.1f, -4413.6f, 25.5f },
    { 1483.9f, -4411.3f, 25.5f },
    { 1491.7f, -4409.6f, 24.3f },
    { 1506.2f, -4403.1f, 24.0f },
    { 1540.5f, -4392.2f, 18.1f },
    { 1564.3f, -4389.3f, 16.7f },
    { 1580.2f, -4387.6f, 17.4f },
    { 1591.2f, -4382.7f, 19.3f },
    { 1595.0f, -4381.0f, 20.2f },
    { 1598.8f, -4379.7f, 20.7f },
    { 1606.3f, -4377.0f, 22.0f },
    { 1610.1f, -4375.7f, 24.3f },
    { 1621.8f, -4373.3f, 24.8f },
    { 1627.5f, -4367.7f, 24.8f },
    { 1633.8f, -4362.8f, 27.0f },
    { 1662.0f, -4346.0f, 26.5f }
};

// 39609 - Kor'kron Loyalist
struct npc_lost_isles_korkron_loyalist : public ScriptedAI
{
    npc_lost_isles_korkron_loyalist(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_MESSAGE_FOR_GARROSH)
            player->CastSpell(player, SPELL_SUMMON_BATTLEWORG, true);
    }

    bool GossipHello(Player* player) override
    {
        if (!player->IsActiveQuest(QUEST_MESSAGE_FOR_GARROSH) || player->GetVehicle())
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_SUMMON_BATTLEWORG, true);
        return true;
    }
};

// 39611 - Battleworg, takes one player to Garrosh
struct npc_lost_isles_battleworg : public PlayerVehicleAI
{
    npc_lost_isles_battleworg(Creature* creature) : PlayerVehicleAI(creature) { }

    void PlayerEntered(Player* /*player*/) override
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_GROMMASH_HOLD, BattleworgPath, std::size(BattleworgPath), BattleworgSpeed, false);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_GROMMASH_HOLD)
            if (Player* player = GetDriver())
                player->ExitVehicle();
    }
};
}

void AddSC_lost_isles_chapter_2()
{
    using namespace LostIsles::Chapter2;
    RegisterCreatureAI(npc_lost_isles_cartel_member);
    RegisterCreatureAI(npc_lost_isles_wild_clucker_egg);
    RegisterCreatureAI(npc_lost_isles_mechachicken);
    RegisterCreatureAI(npc_lost_isles_hobart_grapplehammer);
    RegisterCreatureAI(npc_lost_isles_mechashark);
    RegisterCreatureAI(npc_lost_isles_naga_hatchling);
    RegisterCreatureAI(npc_lost_isles_naga_hatchling_follower);
    RegisterCreatureAI(npc_lost_isles_ace_with_hatchlings);
    RegisterCreatureAI(npc_lost_isles_megs_dreadshredder);
    RegisterCreatureAI(npc_lost_isles_faceless_of_the_deep);
    RegisterCreatureAI(npc_lost_isles_oomlot_pygmy);
    RegisterCreatureAI(npc_lost_isles_oomlot_warrior);
    RegisterCreatureAI(npc_lost_isles_goblin_captive);
    RegisterCreatureAI(npc_lost_isles_yngwie);
    RegisterCreatureAI(npc_lost_isles_super_booster_rocket_boots);
    RegisterCreatureAI(npc_lost_isles_goblin_zombie);
    RegisterCreatureAI(npc_lost_isles_oostan_witch_doctor);
    RegisterCreatureAI(npc_lost_isles_volcanoth);
    RegisterCreatureAI(npc_lost_isles_sassy_in_lair);
    RegisterCreatureAI(npc_lost_isles_flying_bomber);
    RegisterCreatureAI(npc_lost_isles_pride_of_kezan);
    RegisterCreatureAI(npc_lost_isles_stealth_fighter);
    RegisterCreatureAI(npc_lost_isles_bastia);
    RegisterCreatureAI(npc_lost_isles_freed_friend);
    RegisterCreatureAI(npc_lost_isles_personal_greely);
    RegisterCreatureAI(npc_lost_isles_blastshadow);
    RegisterCreatureAI(npc_lost_isles_delicia_whipsnaps);
    RegisterCreatureAI(npc_lost_isles_mine_cart);
    RegisterCreatureAI(npc_lost_isles_wild_mine_cart);
    RegisterCreatureAI(npc_lost_isles_chip_endale);
    RegisterCreatureAI(npc_lost_isles_candy_cane);
    RegisterCreatureAI(npc_lost_isles_oil_explosion_controller);
    RegisterCreatureAI(npc_lost_isles_unfinished_uniform);
    RegisterCreatureAI(npc_lost_isles_captured_goblin);
    RegisterCreatureAI(npc_lost_isles_trade_prince_gallywix);
    RegisterCreatureAI(npc_lost_isles_thrall_docks);
    RegisterCreatureAI(npc_lost_isles_ultimate_uniform);
    RegisterCreatureAI(npc_lost_isles_korkron_loyalist);
    RegisterCreatureAI(npc_lost_isles_battleworg);
    RegisterGameObjectAI(go_lost_isles_big_red_button);
    RegisterSpellScript(spell_lost_isles_remote_control_fireworks);
    RegisterSpellScript(spell_lost_isles_bilgewater_cartel_banner);
    RegisterSpellScript(spell_lost_isles_super_booster_rocket_boots);
    RegisterSpellScript(spell_lost_isles_bootzooka);
    RegisterSpellScript(spell_lost_isles_satchel_of_grenades);
    RegisterSpellScript(spell_lost_isles_greely_is_with_player);
    RegisterSpellScript(spell_lost_isles_kajacola_zero_one);
    RegisterSpellScript(spell_lost_isles_blastshadows_soulstone);
}
