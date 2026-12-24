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
 * The Lost Isles, first part: from the arrival at the Shipwreck Shore (quest 14239)
 * to the Town-In-A-Box at the Landing Site (quest 14245)
 *
 * All actors of an event belong to the player who started it, so that several
 * players can do the same quest at the same time.
 */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GossipDef.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace LostIsles::Chapter1
{
enum Quests
{
    QUEST_GOBLIN_ESCAPE_PODS            = 14001,
    QUEST_GOBLIN_ESCAPE_PODS_2          = 14474,
    QUEST_MINER_TROUBLES                = 14021,
    QUEST_CAPTURING_THE_UNKNOWN         = 14031,
    QUEST_WEED_WHACKER                  = 14236,
    QUEST_INFRARED_INFRADEAD            = 14238,
    QUEST_DONT_GO_INTO_THE_LIGHT        = 14239,
    QUEST_TO_THE_CLIFFS                 = 14240,
    QUEST_PRECIOUS_CARGO                = 14242,
    QUEST_WARCHIEFS_REVENGE             = 14243,
    QUEST_UP_UP_AND_AWAY                = 14244,
    QUEST_MEET_ME_UP_TOP                = 14326
};

enum Creatures
{
    NPC_GOBLIN_SURVIVOR                 = 34748,
    NPC_TRADE_PRINCE_POD                = 35649,
    NPC_CREDIT_MONKEY                   = 35760,
    NPC_SMART_MINING_MONKEY             = 35812,
    NPC_POISON_SPITTER                  = 35896,
    NPC_FREEZYA                         = 35897,
    NPC_FRIGHTENED_MINER                = 35813,
    NPC_ORE_CART                        = 35814,
    NPC_CREDIT_MINER                    = 35816,
    NPC_ORC_SCOUT_GUARDIAN              = 36100,
    NPC_THRALL_CAPTIVE                  = 36145,
    NPC_THRALL_DECK                     = 36161,
    NPC_ALLIANCE_SAILOR                 = 36176,
    NPC_SLING_ROCKET_GALLYWIX           = 36514,
    NPC_DOC_ZAPNOZZLE                   = 36608
};

enum GameObjects
{
    GO_ARCANE_CAGE                      = 195704
};

enum Spells
{
    // Don't Go Into the Light!
    SPELL_NEARLY_DEAD                   = 69010,
    SPELL_JUMPER_CABLES                 = 69022,

    // Monkey Business
    SPELL_NITRO_POTASSIUM_BANANAS       = 67917,
    SPELL_BANANA_EXPLOSION              = 67919,

    // Miner Troubles
    SPELL_ORE_CART_CHAIN                = 68122,

    // Capturing the Unknown
    SPELL_KTC_SNAPFLASH_VISUAL          = 68281,

    // Weed Whacker
    SPELL_WEED_WHACKER                  = 68212,
    SPELL_SUMMON_ORC_HUNTER_1           = 68286,

    // Infrared = Infradead
    SPELL_SI7_ASSASSIN_STEALTH          = 68322,
    SPELL_INFRARED_HEAT_FOCALS          = 69303,
    SPELL_VENOM                         = 68207,
    SPELL_FROSTBOLT                     = 68209,
    SPELL_ORC_SCOUT                     = 68338,

    // To the Cliffs
    SPELL_SUMMON_BASTIA                 = 68973,

    // Precious Cargo
    SPELL_SUMMON_GYROCHOPPA             = 68386,
    SPELL_GYROCHOPPA_EXPLOSION          = 69081,

    // Warchief's Revenge
    SPELL_SUMMON_CYCLONE                = 68408,
    SPELL_TO_WILD_OVERLOOK              = 68409,
    SPELL_ROPE_LADDER_A                 = 68488,
    SPELL_ROPE_LADDER_B                 = 68489,
    SPELL_ROPE_LADDER_A_WRAPPER         = 68838,
    SPELL_PARACHUTE                     = 70988,

    // Up, Up & Away!
    SPELL_SUMMON_ROCKET_PLAYER          = 68806,
    SPELL_ROCKET_CREDIT_AND_EXPLOSION   = 68813,
    SPELL_SUMMON_ROCKET_GALLYWIX        = 68817
};

enum Texts
{
    // Doc Zapnozzle
    SAY_DOC_GIZMO                       = 0,
    SAY_DOC_WHO_THAT_IS                 = 1,
    SAY_DOC_STAY_BACK                   = 2,
    SAY_DOC_CLEAR                       = 3,
    SAY_DOC_COME_ON                     = 4,
    SAY_DOC_RIGHT_CHOICE                = 5,
    SAY_DOC_LEAVE                       = 6,

    // Geargrinder Gizmo
    SAY_GIZMO_PODS                      = 0,
    SAY_GIZMO_SORRY                     = 1,

    // Goblin Survivor
    MAX_SURVIVOR_TEXTS                  = 7,

    // Foreman Dampwick
    SAY_DAMPWICK_MINER                  = 0,
    SAY_DAMPWICK_CLAIM                  = 1,

    // Frightened Miner
    SAY_MINER_START                     = 0,
    SAY_MINER_PAINTINGS                 = 1,
    SAY_MINER_ALL_THE_WORK              = 2,
    SAY_MINER_ACCOUNTANT                = 3,
    SAY_MINER_END                       = 4,
    SAY_MINER_ATTACKED                  = 5,
    SAY_MINER_MINING                    = 6,
    SAY_MINER_NEXT                      = 7,

    // Orc Scouts
    SAY_SCOUT_FAREWELL_1                = 0,
    SAY_SCOUT_FAREWELL_2                = 1,
    SAY_SCOUT_GOGGLES                   = 0,

    // Kilag Gorefang
    SAY_KILAG_GOGGLES                   = 0,
    SAY_KILAG_BASTIA                    = 1,

    // Gyrochoppa
    SAY_GYROCHOPPA_CARGO                = 0,

    // Thrall
    SAY_THRALL_THANKS                   = 0,
    SAY_THRALL_UP_TOP                   = 1,
    MAX_THRALL_YELLS                    = 6,

    // Sassy Hardwrench and Trade Prince Gallywix
    SAY_GALLYWIX_1                      = 0,
    SAY_GALLYWIX_2                      = 1,
    SAY_GALLYWIX_3                      = 2
};

enum Menus
{
    GOSSIP_MENU_DAMPWICK                = 10677,
    GOSSIP_MENU_KILAG                   = 10708,
    GOSSIP_MENU_THRALL                  = 10724,
    GOSSIP_MENU_ROCKET_SLING            = 10808
};

enum Points
{
    POINT_WAY_END                       = 1,
    POINT_LAP_END                       = 2
};

enum Actions
{
    ACTION_THRALL_YELL                  = 1,
    ACTION_MINER_LEAVE                  = 2
};

namespace
{
bool HasQuestInLog(Player const* player, uint32 questId)
{
    QuestStatus const status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

Player* GetSummonerPlayer(Creature const* creature)
{
    if (TempSummon const* summon = creature->ToTempSummon())
        return ObjectAccessor::GetPlayer(*creature, summon->GetSummonerGUID());

    return nullptr;
}

// The first point of a way is always the current position
template <size_t Size>
void MoveAlong(Creature* creature, uint32 pointId, Position const (&way)[Size], size_t first, bool fly, float velocity)
{
    std::vector<Position> points;
    points.reserve(Size + 1);
    points.push_back(creature->GetPosition());
    points.insert(points.end(), way + first, way + Size);
    creature->GetMotionMaster()->MoveSmoothPath(pointId, points.data(), points.size(), false, fly, velocity);
}
}

/*######
## Quest 14239: Don't Go Into the Light!
######*/

// The one Gizmo who sits beside the arrival point, set in `creature`.`ScriptName`
struct npc_lost_isles_geargrinder_gizmo : public ScriptedAI
{
    npc_lost_isles_geargrinder_gizmo(Creature* creature) : ScriptedAI(creature)
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext context)
        {
            LookForArrivals();
            context.Repeat();
        });
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_GOBLIN_ESCAPE_PODS || quest->GetQuestId() == QUEST_GOBLIN_ESCAPE_PODS_2)
            Talk(SAY_GIZMO_PODS, player);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void LookForArrivals()
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 20.0f);
        for (Player* player : players)
        {
            if (player->getRace() != RACE_GOBLIN || player->IsGameMaster() || player->IsBeingTeleported()
                || player->IsQuestRewarded(QUEST_DONT_GO_INTO_THE_LIGHT)
                || player->GetQuestStatus(QUEST_GOBLIN_ESCAPE_PODS) != QUEST_STATUS_NONE
                || player->GetQuestStatus(QUEST_GOBLIN_ESCAPE_PODS_2) != QUEST_STATUS_NONE)
                continue;

            auto itr = _doctors.find(player->GetGUID());
            if (itr != _doctors.end() && ObjectAccessor::GetCreature(*me, itr->second))
                continue;

            // Only the first time: who got up and went away without the doctor is not knocked out again
            if (itr == _doctors.end())
                player->CastSpell(player, SPELL_NEARLY_DEAD, true);

            if (Creature* doctor = player->SummonCreature(NPC_DOC_ZAPNOZZLE, player->GetNearPosition(7.0f, float(M_PI) / 2.0f), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID()))
                _doctors[player->GetGUID()] = doctor->GetGUID();
        }
    }

    TaskScheduler _scheduler;
    std::unordered_map<ObjectGuid, ObjectGuid> _doctors;
};

struct npc_lost_isles_doc_zapnozzle : public ScriptedAI
{
    npc_lost_isles_doc_zapnozzle(Creature* creature) : ScriptedAI(creature), _windows(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        me->GetMotionMaster()->MovePoint(0, player->GetNearPosition(2.0f, float(M_PI) / 2.0f));

        _scheduler.Schedule(Seconds(5), [this](TaskContext context)
        {
            Player* player = GetSummonerPlayer(me);
            if (!player || !me->IsWithinDist(player, 80.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }
            context.Repeat();
        });

        // The player came back later, he is already on his feet
        if (!player->HasAura(SPELL_NEARLY_DEAD))
            return;

        Say(Seconds(2), SAY_DOC_GIZMO);
        Say(Seconds(7), SAY_DOC_WHO_THAT_IS);
        _scheduler.Schedule(Seconds(12), [this](TaskContext /*context*/)
        {
            if (Creature* gizmo = me->FindNearestCreature(36600, 20.0f))
                if (gizmo->IsAIEnabled())
                    gizmo->AI()->Talk(SAY_GIZMO_SORRY, GetSummonerPlayer(me));
        });
        Say(Seconds(16), SAY_DOC_STAY_BACK);
        _scheduler.Schedule(Seconds(20), [this](TaskContext /*context*/)
        {
            if (Player* player = GetSummonerPlayer(me))
            {
                me->SetFacingToObject(player);
                DoCast(player, SPELL_JUMPER_CABLES);
            }
        });
        Say(Seconds(23), SAY_DOC_CLEAR);
        Say(Seconds(26), SAY_DOC_COME_ON);
        _scheduler.Schedule(Seconds(28), [this](TaskContext context)
        {
            Player* player = GetSummonerPlayer(me);
            Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_DONT_GO_INTO_THE_LIGHT);
            if (!player || !quest || player->IsQuestRewarded(QUEST_DONT_GO_INTO_THE_LIGHT))
                return;

            // A player who closes the window again and again can stand up and speak with the doctor
            if (++_windows > 3)
            {
                player->RemoveAurasDueToSpell(SPELL_NEARLY_DEAD);
                return;
            }

            player->PlayerTalkClass->SendQuestGiverOfferReward(quest, me->GetGUID(), true);
            context.Repeat(Seconds(20));
        });
    }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_DONT_GO_INTO_THE_LIGHT)
            return;

        // The reward spell 69013 does not find the player as long as he is invisible
        player->RemoveAurasDueToSpell(SPELL_NEARLY_DEAD);

        _scheduler.CancelAll();
        Talk(SAY_DOC_RIGHT_CHOICE, player);
        Say(Seconds(6), SAY_DOC_LEAVE);
        _scheduler.Schedule(Seconds(9), [this](TaskContext /*context*/)
        {
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
            me->GetMotionMaster()->MovePoint(0, 597.0f, 3135.0f, 2.0f);
            me->DespawnOrUnsummon(Seconds(12));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void Say(Seconds delay, uint8 text)
    {
        _scheduler.Schedule(delay, [this, text](TaskContext /*context*/)
        {
            if (Player* player = GetSummonerPlayer(me))
                Talk(text, player);
        });
    }

    TaskScheduler _scheduler;
    uint8 _windows;
};

/*######
## Quest 14001 and 14474: Goblin Escape Pods
######*/

// 195188 - Goblin Escape Pod
struct go_lost_isles_escape_pod : public GameObjectAI
{
    go_lost_isles_escape_pod(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        uint32 questId = 0;
        if (player->GetQuestStatus(QUEST_GOBLIN_ESCAPE_PODS) == QUEST_STATUS_INCOMPLETE)
            questId = QUEST_GOBLIN_ESCAPE_PODS;
        else if (player->GetQuestStatus(QUEST_GOBLIN_ESCAPE_PODS_2) == QUEST_STATUS_INCOMPLETE)
            questId = QUEST_GOBLIN_ESCAPE_PODS_2;

        // Another player has just opened it
        if (!questId || me->getLootState() != GO_READY)
            return true;

        // One of the pods holds the trade prince
        uint32 const entry = player->GetReqKillOrCastCurrentCount(questId, NPC_GOBLIN_SURVIVOR) == TRADE_PRINCE_POD ? NPC_TRADE_PRINCE_POD : NPC_GOBLIN_SURVIVOR;

        // The pods float, the survivor must not appear at the ground of the sea
        Position pos = me->GetPosition();
        pos.m_positionX += 2.0f * std::cos(me->GetAngle(player));
        pos.m_positionY += 2.0f * std::sin(me->GetAngle(player));

        me->UseDoorOrButton(3000, false, player);
        player->SummonCreature(entry, pos, TEMPSUMMON_TIMED_DESPAWN, 15000, 0, player->GetGUID());
        player->KilledMonsterCredit(NPC_GOBLIN_SURVIVOR);
        me->DespawnOrUnsummon(Seconds(2));
        return true;
    }

private:
    static constexpr uint16 TRADE_PRINCE_POD = 3;
};

// 34748 - Goblin Survivor, 35649 - Trade Prince Gallywix
struct npc_lost_isles_goblin_survivor : public ScriptedAI
{
    npc_lost_isles_goblin_survivor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        me->SetFacingToObject(summoner);
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            if (Player* player = GetSummonerPlayer(me))
                Talk(me->GetEntry() == NPC_GOBLIN_SURVIVOR ? urand(0, MAX_SURVIVOR_TEXTS - 1) : 0, player);
        }).Schedule(Seconds(6), [this](TaskContext /*context*/)
        {
            // To the others at the shore
            me->GetMotionMaster()->MovePoint(0, 600.0f, 3130.0f, 3.0f);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

/*######
## Quest 14019: Monkey Business
######*/

// 34699 - Bomb-Throwing Monkey
struct npc_lost_isles_bomb_throwing_monkey : public ScriptedAI
{
    npc_lost_isles_bomb_throwing_monkey(Creature* creature) : ScriptedAI(creature), _isFed(false) { }

    void Reset() override
    {
        if (!_isFed)
            return;

        _isFed = false;
        _scheduler.CancelAll();
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_NITRO_POTASSIUM_BANANAS || _isFed || !me->IsAlive() || caster->GetTypeId() != TYPEID_PLAYER)
            return;

        _isFed = true;
        ObjectGuid const playerGuid = caster->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        me->HandleEmoteCommand(EMOTE_ONESHOT_EAT);
        DoCastSelf(SPELL_BANANA_EXPLOSION);

        // The explosion has a cast time of 1.5 seconds
        _scheduler.Schedule(Milliseconds(1800), [this, playerGuid](TaskContext /*context*/)
        {
            if (Player* player = ObjectAccessor::GetPlayer(*me, playerGuid))
                player->KilledMonsterCredit(NPC_CREDIT_MONKEY);

            me->DespawnOrUnsummon(Seconds(3));
        });
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_isFed)
            ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        if (!_isFed)
            ScriptedAI::UpdateAI(diff);
    }

private:
    TaskScheduler _scheduler;
    bool _isFed;
};

/*######
## Quest 14021: Miner Troubles
######*/

Position const MinerStartPosition = { 499.0f, 2974.0f, 7.6f, 5.8f };

// One way for every ore deposit
std::vector<Position> const MinerWays[] =
{
    {
        { 505.4f, 2972.9f, 7.5f },
        { 512.7f, 2969.7f, 8.0f },
        { 519.8f, 2966.0f, 8.3f },
        { 526.5f, 2961.6f, 6.9f },
        { 533.2f, 2957.2f, 6.3f },
        { 539.9f, 2952.9f, 4.7f },
        { 546.6f, 2948.5f, 2.4f },
        { 553.3f, 2944.1f, 1.3f },
        { 560.1f, 2940.0f, 0.1f },
        { 566.5f, 2944.7f, -0.3f },
        { 572.5f, 2950.1f, -0.6f },
        { 578.4f, 2955.4f, -1.5f },
        { 584.4f, 2960.7f, -2.3f },
        { 587.5f, 2963.5f, -2.4f }
    },
    {
        { 592.0f, 2956.9f, -3.8f },
        { 590.8f, 2949.1f, -5.6f },
        { 588.3f, 2941.5f, -6.6f },
        { 585.8f, 2933.9f, -7.0f },
        { 583.3f, 2926.2f, -6.6f },
        { 580.8f, 2918.6f, -6.7f },
        { 577.5f, 2908.5f, -7.0f }
    },
    {
        { 577.2f, 2900.5f, -7.0f },
        { 576.9f, 2892.5f, -7.5f },
        { 582.9f, 2887.3f, -7.0f },
        { 590.0f, 2885.9f, -7.1f },
        { 599.7f, 2887.5f, -6.3f }
    },
    {
        { 597.1f, 2884.1f, -6.4f },
        { 599.7f, 2876.6f, -6.0f },
        { 602.3f, 2869.0f, -6.2f },
        { 605.0f, 2861.5f, -6.7f },
        { 606.0f, 2858.5f, -6.9f }
    },
    {
        { 609.6f, 2865.6f, -6.2f },
        { 613.3f, 2872.8f, -5.2f },
        { 616.9f, 2879.9f, -5.0f },
        { 620.5f, 2887.0f, -4.5f },
        { 624.1f, 2894.2f, -3.8f },
        { 627.8f, 2901.3f, -3.3f },
        { 631.4f, 2908.4f, -2.2f },
        { 635.4f, 2915.4f, -1.4f },
        { 639.6f, 2922.1f, -0.7f },
        { 644.7f, 2928.2f, -0.1f },
        { 650.5f, 2933.7f, 0.5f },
        { 656.3f, 2939.2f, 0.8f },
        { 662.1f, 2944.7f, 0.1f },
        { 666.0f, 2948.0f, -0.1f }
    }
};

Position const MinerOre[] =
{
    { 588.8f, 2966.7f, -2.4f },
    { 577.8f, 2904.3f, -7.0f },
    { 601.3f, 2889.7f, -6.3f },
    { 607.7f, 2855.5f, -7.2f },
    { 668.5f, 2949.9f,  0.0f }
};

// 35813 - Frightened Miner
struct npc_lost_isles_frightened_miner : public ScriptedAI
{
    npc_lost_isles_frightened_miner(Creature* creature) : ScriptedAI(creature), _summons(creature), _stop(0), _alone(0), _canComplain(true)
    {
        // "I'm here to mine, you're here to fight!"
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        me->SetFaction(summoner->GetFaction());

        // He does not defend himself and has to survive until his guard has turned to the next monkey
        me->SetMaxHealth(me->GetMaxHealth() * 3);
        me->SetFullHealth();

        if (Creature* cart = me->SummonCreature(NPC_ORE_CART, me->GetNearPosition(3.0f, float(M_PI))))
        {
            cart->SetReactState(REACT_PASSIVE);
            cart->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
            cart->CastSpell(me, SPELL_ORE_CART_CHAIN, true);
            cart->GetMotionMaster()->MoveFollow(me, 2.0f, float(M_PI));
        }

        _scheduler.Schedule(Seconds(2), [this](TaskContext context)
        {
            Player* player = GetSummonerPlayer(me);
            if (!player || !HasQuestInLog(player, QUEST_MINER_TROUBLES))
            {
                Leave();
                return;
            }

            // Without his guard he gives up after a while, foreman Dampwick has other miners
            _alone = me->IsWithinDist(player, 100.0f) ? 0 : _alone + 1;
            if (_alone > 20)
                Leave();
            else
                context.Repeat();
        }).Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            Talk(SAY_MINER_START, GetSummonerPlayer(me));
        }).Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            Walk();
        });
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_MINER_LEAVE)
            Leave();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void DamageTaken(Unit* attacker, uint32& /*damage*/) override
    {
        if (!attacker || !_canComplain)
            return;

        _canComplain = false;
        Talk(SAY_MINER_ATTACKED, GetSummonerPlayer(me));
        _scheduler.Schedule(Seconds(20), [this](TaskContext /*context*/)
        {
            _canComplain = true;
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_WAY_END || !me->IsAlive())
            return;

        me->SetFacingTo(me->GetAngle(&MinerOre[_stop]));
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_WORK_MINING);

        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            switch (_stop)
            {
                case 1:
                    Talk(SAY_MINER_PAINTINGS, GetSummonerPlayer(me));
                    break;
                case 2:
                    Talk(SAY_MINER_ALL_THE_WORK, GetSummonerPlayer(me));
                    break;
                case 3:
                    Talk(SAY_MINER_ACCOUNTANT, GetSummonerPlayer(me));
                    break;
                default:
                    Talk(SAY_MINER_MINING, GetSummonerPlayer(me));
                    break;
            }
        }).Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            // The first and the last deposit are quiet
            if (_stop == 0 || _stop + 1 == std::size(MinerOre))
                return;

            if (Creature* monkey = me->SummonCreature(NPC_SMART_MINING_MONKEY, me->GetNearPosition(9.0f, frand(1.5f, 4.7f)), TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 60000))
                if (monkey->IsAIEnabled())
                    monkey->AI()->AttackStart(me);
        }).Schedule(Seconds(12), [this](TaskContext /*context*/)
        {
            me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
            if (_stop + 1 < std::size(MinerOre))
            {
                Talk(SAY_MINER_NEXT, GetSummonerPlayer(me));
                ++_stop;
                Walk();
                return;
            }

            if (Player* player = GetSummonerPlayer(me))
            {
                Talk(SAY_MINER_END, player);
                player->KilledMonsterCredit(NPC_CREDIT_MINER);
            }
            _scheduler.CancelAll();
            _scheduler.Schedule(Seconds(4), [this](TaskContext /*context*/)
            {
                Leave();
            });
        });
    }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll();
        _summons.DespawnEntry(NPC_ORE_CART);
        me->DespawnOrUnsummon(Seconds(10));
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void Walk()
    {
        std::vector<Position> points;
        points.push_back(me->GetPosition());
        points.insert(points.end(), MinerWays[_stop].begin(), MinerWays[_stop].end());
        me->GetMotionMaster()->MoveSmoothPath(POINT_WAY_END, points.data(), points.size(), false, false, 4.5f);
    }

    void Leave()
    {
        _scheduler.CancelAll();
        _summons.DespawnEntry(NPC_ORE_CART);
        me->DespawnOrUnsummon(Milliseconds(500));
    }

    TaskScheduler _scheduler;
    SummonList _summons;
    uint32 _stop;
    uint32 _alone;
    bool _canComplain;
};

// 35769 - Foreman Dampwick
struct npc_lost_isles_foreman_dampwick : public ScriptedAI
{
    npc_lost_isles_foreman_dampwick(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_MINER_TROUBLES:
                Talk(SAY_DAMPWICK_MINER, player);
                SendMiner(player);
                break;
            case QUEST_CAPTURING_THE_UNKNOWN:
                Talk(SAY_DAMPWICK_CLAIM, player);
                break;
            default:
                break;
        }
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId == GOSSIP_MENU_DAMPWICK && gossipListId == 0 && player->GetQuestStatus(QUEST_MINER_TROUBLES) == QUEST_STATUS_INCOMPLETE)
            SendMiner(player);

        // The option leads to another text
        return false;
    }

private:
    void SendMiner(Player* player)
    {
        ObjectGuid& minerGuid = _miners[player->GetGUID()];
        if (Creature* miner = ObjectAccessor::GetCreature(*me, minerGuid))
            if (miner->IsAIEnabled())
                miner->AI()->DoAction(ACTION_MINER_LEAVE);

        if (Creature* miner = player->SummonCreature(NPC_FRIGHTENED_MINER, MinerStartPosition))
            minerGuid = miner->GetGUID();
    }

    std::unordered_map<ObjectGuid, ObjectGuid> _miners;
};

/*######
## Quest 14031: Capturing the Unknown
######*/

struct CavePainting
{
    uint32 CreditId;
    uint32 DetectionSpellId;
};

CavePainting const CavePaintings[] =
{
    { 37872, 70661 },
    { 37895, 70678 },
    { 37896, 70680 },
    { 37897, 70681 }
};

// 68280 - KTC Snapflash
class spell_lost_isles_ktc_snapflash : public SpellScript
{
    CavePainting const* FindPainting(Creature*& bunny)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_CAPTURING_THE_UNKNOWN) != QUEST_STATUS_INCOMPLETE)
            return nullptr;

        for (CavePainting const& painting : CavePaintings)
            if (!player->GetReqKillOrCastCurrentCount(QUEST_CAPTURING_THE_UNKNOWN, painting.CreditId))
                if ((bunny = player->FindNearestCreature(painting.CreditId, 12.0f)))
                    return &painting;

        return nullptr;
    }

    SpellCastResult CheckPainting()
    {
        Creature* bunny = nullptr;
        return FindPainting(bunny) ? SPELL_CAST_OK : SPELL_FAILED_NOT_HERE;
    }

    void HandleAfterCast()
    {
        Creature* bunny = nullptr;
        CavePainting const* painting = FindPainting(bunny);
        if (!painting)
            return;

        Player* player = GetCaster()->ToPlayer();
        player->CastSpell(bunny, SPELL_KTC_SNAPFLASH_VISUAL, true);
        player->KilledMonsterCredit(painting->CreditId);
        player->RemoveAurasDueToSpell(painting->DetectionSpellId);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_lost_isles_ktc_snapflash::CheckPainting);
        AfterCast.Register(&spell_lost_isles_ktc_snapflash::HandleAfterCast);
    }
};

/*######
## Quest 14236: Weed Whacker
######*/

// 68211 - Weed Whacker
class spell_lost_isles_weed_whacker : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (target->HasAura(SPELL_WEED_WHACKER))
            target->RemoveAurasDueToSpell(SPELL_WEED_WHACKER);
        else
            target->CastSpell(target, SPELL_WEED_WHACKER, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_lost_isles_weed_whacker::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 68212 - Weed Whacker
class spell_lost_isles_weed_whacker_aura : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        // The quest was turned in or abandoned
        Player* player = GetTarget()->ToPlayer();
        if (player && !HasQuestInLog(player, QUEST_WEED_WHACKER))
            Remove();
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_lost_isles_weed_whacker_aura::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 35896 - Poison Spitter, 35897 - Freezya, 35995 - Strangle Vine
// Hundreds of plants grow in the vale. They are rooted and only notice somebody who comes close,
// otherwise all of them would run after a player with 150 health.
struct npc_lost_isles_deadly_plant : public ScriptedAI
{
    npc_lost_isles_deadly_plant(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    bool CanAIAttack(Unit const* who) const override
    {
        return me->IsWithinDist(who, 8.0f);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (me->IsWithinDist(who, 8.0f))
            ScriptedAI::MoveInLineOfSight(who);
    }

    void Reset() override
    {
        _scheduler.CancelAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // Nobody could run through the vale if every plant had a free hit
        me->setAttackTimer(BASE_ATTACK, 2000);

        uint32 const spellId = me->GetEntry() == NPC_POISON_SPITTER ? SPELL_VENOM : me->GetEntry() == NPC_FREEZYA ? SPELL_FROSTBOLT : 0;
        if (!spellId)
            return;

        _scheduler.Schedule(Seconds(3), Seconds(8), [this, spellId](TaskContext context)
        {
            DoCastVictim(spellId);
            context.Repeat(Seconds(10), Seconds(15));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
};

// 35918 - Orc Scout, both are summoned with the reward of the quest
struct npc_lost_isles_orc_scout_farewell : public ScriptedAI
{
    npc_lost_isles_orc_scout_farewell(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        bool const isFirst = me->GetUInt32Value(UNIT_CREATED_BY_SPELL) == SPELL_SUMMON_ORC_HUNTER_1;
        me->SetFacingToObject(summoner);
        _scheduler.Schedule(Seconds(isFirst ? 2 : 6), [this, isFirst](TaskContext /*context*/)
        {
            Talk(isFirst ? SAY_SCOUT_FAREWELL_1 : SAY_SCOUT_FAREWELL_2, GetSummonerPlayer(me));
        }).Schedule(Seconds(9), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, WayIntoTheVale, 0, false, 8.0f);
            me->DespawnOrUnsummon(Seconds(8));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    static inline Position const WayIntoTheVale[] =
    {
        { 605.6f, 2791.2f, 88.1f },
        { 609.2f, 2798.3f, 87.5f },
        { 612.7f, 2805.5f, 90.8f },
        { 616.3f, 2812.6f, 91.5f },
        { 619.9f, 2819.8f, 91.4f },
        { 623.5f, 2826.9f, 93.9f },
        { 625.0f, 2830.0f, 90.0f }
    };

    TaskScheduler _scheduler;
};

/*######
## Quest 14238: Infrared = Infradead
######*/

// 36092 - SI:7 Assassin
struct npc_lost_isles_si7_assassin : public ScriptedAI
{
    npc_lost_isles_si7_assassin(Creature* creature) : ScriptedAI(creature) { }

    // The aura comes back with the addon auras when the assassin evades or respawns
    void JustEngagedWith(Unit* /*who*/) override
    {
        me->RemoveAurasDueToSpell(SPELL_SI7_ASSASSIN_STEALTH);
    }
};

// 36100 - Orc Scout, fights beside the player
struct npc_lost_isles_orc_scout : public ScriptedAI
{
    npc_lost_isles_orc_scout(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_DEFENSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        Follow();
        _scheduler.Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            Talk(SAY_SCOUT_GOGGLES, GetSummonerPlayer(me));
        }).Schedule(Seconds(3), [this](TaskContext context)
        {
            Player* player = GetSummonerPlayer(me);
            if (!player || !HasQuestInLog(player, QUEST_INFRARED_INFRADEAD) || !me->IsWithinDist(player, 150.0f))
            {
                if (player)
                    player->RemoveAurasDueToSpell(SPELL_ORC_SCOUT);
                me->DespawnOrUnsummon();
                return;
            }
            context.Repeat();
        });
    }

    void OwnerAttacked(Unit* target) override
    {
        Assist(target);
    }

    void OwnerAttackedBy(Unit* attacker) override
    {
        Assist(attacker);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_EnterEvadeMode(why))
            Follow();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        ScriptedAI::UpdateAI(diff);
    }

private:
    void Assist(Unit* target)
    {
        if (target && !me->GetVictim() && me->IsValidAttackTarget(target))
            AttackStart(target);
    }

    void Follow()
    {
        if (Player* player = GetSummonerPlayer(me))
            me->GetMotionMaster()->MoveFollow(player, 2.0f, float(M_PI) / 2.0f);
    }

    TaskScheduler _scheduler;
};

// 68345 - Infrared = Infradead: Quest Complete
class spell_lost_isles_infrared_infradead_complete : public SpellScript
{
    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->RemoveAurasDueToSpell(SPELL_INFRARED_HEAT_FOCALS);
        GetHitUnit()->RemoveAurasDueToSpell(SPELL_ORC_SCOUT);
        GetHitUnit()->RemoveAllMinionsByEntry(NPC_ORC_SCOUT_GUARDIAN);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_lost_isles_infrared_infradead_complete::HandleScriptEffect, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 35917 - Kilag Gorefang
struct npc_lost_isles_kilag_gorefang : public ScriptedAI
{
    npc_lost_isles_kilag_gorefang(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_INFRARED_INFRADEAD)
            Talk(SAY_KILAG_GOGGLES, player);
        else if (quest->GetQuestId() == QUEST_TO_THE_CLIFFS)
            Talk(SAY_KILAG_BASTIA, player);
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_KILAG)
            return false;

        if (gossipListId == 0 && HasQuestInLog(player, QUEST_INFRARED_INFRADEAD))
        {
            player->RemoveAurasDueToSpell(SPELL_ORC_SCOUT);
            player->RemoveAllMinionsByEntry(NPC_ORC_SCOUT_GUARDIAN);
            player->CastSpell(player, SPELL_ORC_SCOUT, true);

            // The option leads to another text
            return false;
        }

        if (gossipListId == 1 && HasQuestInLog(player, QUEST_TO_THE_CLIFFS))
        {
            CloseGossipMenuFor(player);
            player->CastSpell(player, SPELL_SUMMON_BASTIA, true);
            return true;
        }

        return false;
    }
};

/*######
## Vehicles which carry one player along a fixed way
######*/

struct npc_lost_isles_ride : public ScriptedAI
{
    npc_lost_isles_ride(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    // The way belongs to the script, also if the seat gives the control to the passenger
    void OnCharmed(bool /*isNew*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_NPC);

        // Nobody could take a seat
        _scheduler.Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            if (!GetRider())
                me->DespawnOrUnsummon();
        });
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player)
            return;

        if (apply)
        {
            _riderGuid = player->GetGUID();
            RideStarted(player);
        }
        else
        {
            _riderGuid.Clear();
            _scheduler.CancelAll();
            RideFinished(player);
            me->DespawnOrUnsummon(Seconds(2));
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

protected:
    virtual void RideStarted(Player* player) = 0;
    virtual void RideFinished(Player* /*player*/) { }

    Player* GetRider() const
    {
        return _riderGuid.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _riderGuid);
    }

    void TakeOff()
    {
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    // A passenger who loses his seat in the air gets a parachute
    void ProtectFromFall(Player* player)
    {
        if (player->IsAlive() && me->GetPositionZ() > player->GetMap()->GetHeight(me->GetPhaseShift(), *me) + 8.0f)
            player->CastSpell(player, SPELL_PARACHUTE, true);
    }

    TaskScheduler _scheduler;

private:
    ObjectGuid _riderGuid;
};

/*######
## Quest 14240: To the Cliffs
######*/

Position const BastiaWay[] =
{
    { 870.9f, 2828.0f, 106.3f },
    { 871.5f, 2836.0f, 103.9f },
    { 872.6f, 2843.9f, 102.9f },
    { 873.7f, 2851.8f, 102.1f },
    { 874.8f, 2859.7f, 101.3f },
    { 878.4f, 2866.9f, 101.1f },
    { 882.1f, 2874.0f, 100.6f },
    { 885.7f, 2881.1f, 101.0f },
    { 889.3f, 2888.2f, 101.2f },
    { 893.0f, 2895.4f, 101.6f },
    { 896.6f, 2902.5f, 101.8f },
    { 900.2f, 2909.7f, 101.6f },
    { 903.7f, 2916.8f, 101.6f },
    { 907.3f, 2924.0f, 102.3f },
    { 910.9f, 2931.1f, 103.5f },
    { 914.5f, 2938.3f, 104.8f },
    { 918.1f, 2945.4f, 106.6f },
    { 922.9f, 2951.8f, 107.8f },
    { 927.8f, 2958.1f, 108.7f },
    { 932.7f, 2964.5f, 109.9f },
    { 937.6f, 2970.8f, 110.0f },
    { 942.4f, 2977.1f, 110.6f },
    { 947.3f, 2983.5f, 111.3f },
    { 952.2f, 2989.8f, 111.5f },
    { 957.1f, 2996.2f, 111.5f },
    { 960.0f, 3000.0f, 111.0f },
    { 965.3f, 3006.0f, 110.1f },
    { 970.7f, 3011.9f, 111.4f },
    { 976.0f, 3017.9f, 112.6f },
    { 981.4f, 3023.8f, 113.1f },
    { 986.7f, 3029.8f, 113.7f },
    { 992.1f, 3035.7f, 114.0f },
    { 997.4f, 3041.7f, 114.2f },
    { 1002.7f, 3047.6f, 116.1f },
    { 1008.1f, 3053.6f, 116.7f },
    { 1011.6f, 3060.5f, 123.6f },
    { 1014.0f, 3068.0f, 131.9f },
    { 1018.5f, 3074.6f, 133.1f },
    { 1022.9f, 3081.3f, 133.4f },
    { 1027.4f, 3087.9f, 132.4f },
    { 1031.8f, 3094.6f, 130.1f },
    { 1036.3f, 3101.2f, 129.2f },
    { 1040.8f, 3107.9f, 127.6f },
    { 1045.2f, 3114.5f, 125.7f },
    { 1046.5f, 3122.4f, 125.2f },
    { 1047.8f, 3130.3f, 125.3f },
    { 1049.0f, 3138.2f, 124.4f },
    { 1050.3f, 3146.1f, 124.3f },
    { 1051.6f, 3154.0f, 123.5f },
    { 1052.8f, 3161.9f, 122.0f },
    { 1054.1f, 3169.8f, 119.7f },
    { 1055.4f, 3177.7f, 118.0f },
    { 1056.6f, 3185.6f, 116.2f },
    { 1057.9f, 3193.5f, 114.3f },
    { 1059.2f, 3201.4f, 111.8f },
    { 1060.5f, 3209.3f, 107.4f },
    { 1061.7f, 3217.2f, 101.6f },
    { 1064.9f, 3224.2f, 95.9f },
    { 1070.0f, 3230.4f, 89.7f },
    { 1075.0f, 3236.6f, 83.4f },
    { 1077.0f, 3239.0f, 81.4f }
};

// 36585 - Bastia
struct npc_lost_isles_bastia_cliffs : public npc_lost_isles_ride
{
    npc_lost_isles_bastia_cliffs(Creature* creature) : npc_lost_isles_ride(creature) { }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_WAY_END)
            return;

        if (Player* player = GetRider())
            player->ExitVehicle();
    }

protected:
    void RideStarted(Player* /*player*/) override
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, BastiaWay, 0, false, 18.0f);
        });
    }
};

/*######
## Quest 14242: Precious Cargo
######*/

Position const GyrochoppaWay[] =
{
    { 849.0f, 3345.0f, 22.0f },
    { 856.0f, 3400.0f, 42.0f },
    { 875.0f, 3500.0f, 52.0f },
    { 915.0f, 3640.0f, 50.0f },
    { 955.0f, 3760.0f, 40.0f },
    { 979.0f, 3822.0f, 26.0f },
    { 985.0f, 3831.0f, 10.5f }
};

Position const VengeanceWakeDeck = { 985.0f, 3831.0f, 9.5f, 1.4f };

// 36143 - Gyrochoppa
struct npc_lost_isles_gyrochoppa : public npc_lost_isles_ride
{
    npc_lost_isles_gyrochoppa(Creature* creature) : npc_lost_isles_ride(creature) { }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_WAY_END)
            return;

        if (Player* player = GetRider())
        {
            Talk(SAY_GYROCHOPPA_CARGO, player);
            me->CastSpell(player, SPELL_GYROCHOPPA_EXPLOSION, true);
            player->ExitVehicle(&VengeanceWakeDeck);
        }
    }

protected:
    void RideStarted(Player* /*player*/) override
    {
        TakeOff();
        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, GyrochoppaWay, 0, true, 22.0f);
        });
    }

    void RideFinished(Player* player) override
    {
        ProtectFromFall(player);
    }
};

// 36127 - Gyrochoppa, the quest giver at the beach
struct npc_lost_isles_gyrochoppa_beach : public ScriptedAI
{
    npc_lost_isles_gyrochoppa_beach(Creature* creature) : ScriptedAI(creature) { }

    // Who fell out or logged out on the way can fly again
    bool GossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_PRECIOUS_CARGO) != QUEST_STATUS_INCOMPLETE || player->GetVehicle())
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_SUMMON_GYROCHOPPA, true);
        return true;
    }
};

// 36145 - Thrall, in the cage below deck
struct npc_lost_isles_thrall_captive : public ScriptedAI
{
    npc_lost_isles_thrall_captive(Creature* creature) : ScriptedAI(creature)
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext context)
        {
            std::vector<Player*> players;
            me->GetPlayerListInGrid(players, 12.0f);
            for (Player* player : players)
                if (player->GetQuestStatus(QUEST_PRECIOUS_CARGO) == QUEST_STATUS_INCOMPLETE && std::abs(player->GetPositionZ() - me->GetPositionZ()) < 4.0f)
                    player->KilledMonsterCredit(NPC_THRALL_CAPTIVE);

            context.Repeat();
        });
    }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_PRECIOUS_CARGO)
            return;

        if (GameObject* cage = me->FindNearestGameObject(GO_ARCANE_CAGE, 10.0f))
            cage->UseDoorOrButton(15000, false, player);

        Talk(SAY_THRALL_THANKS, player);
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_MEET_ME_UP_TOP)
            Talk(SAY_THRALL_UP_TOP, player);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 68838 - Warchief's Revenge: Rope Ladder A - Wrapper
// 68840 - Warchief's Revenge: Rope Ladder B - Wrapper
class spell_lost_isles_rope_ladder : public SpellScript
{
    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        // The place on the deck is the target position of the spell
        Unit* target = GetHitUnit();
        target->CastSpell(target, GetSpellInfo()->Id == SPELL_ROPE_LADDER_A_WRAPPER ? SPELL_ROPE_LADDER_A : SPELL_ROPE_LADDER_B, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_lost_isles_rope_ladder::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/*######
## Quest 14243: Warchief's Revenge
######*/

// Around the ships of the Alliance
Position const CycloneLap[] =
{
    { 1025.0f, 3792.0f, 42.0f },
    { 1060.0f, 3800.0f, 44.0f },
    { 1075.0f, 3830.0f, 44.0f },
    { 1050.0f, 3862.0f, 42.0f },
    { 1010.0f, 3885.0f, 40.0f },
    {  970.0f, 3900.0f, 38.0f },
    {  925.0f, 3900.0f, 38.0f },
    {  905.0f, 3870.0f, 38.0f },
    {  918.0f, 3835.0f, 38.0f },
    {  950.0f, 3795.0f, 40.0f },
    {  985.0f, 3780.0f, 42.0f }
};

// Over the sea, the mountains between the ships and the Wild Overlook are too high
Position const CycloneWayToOverlook[] =
{
    { 1000.0f, 3770.0f,  60.0f },
    { 1080.0f, 3600.0f,  85.0f },
    { 1170.0f, 3350.0f, 120.0f },
    { 1190.0f, 3050.0f, 155.0f },
    { 1120.0f, 2850.0f, 155.0f },
    {  980.0f, 2768.0f, 142.0f },
    {  884.0f, 2764.0f, 124.0f }
};

Position const WildOverlook = { 880.0f, 2764.0f, 119.0f, 3.1f };

// 36178 - Cyclone of the Elements
struct npc_lost_isles_cyclone_of_the_elements : public npc_lost_isles_ride
{
    npc_lost_isles_cyclone_of_the_elements(Creature* creature) : npc_lost_isles_ride(creature), _isLeaving(false) { }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        // The lap also reports its end when the flight to the overlook replaces it
        if (pointId == POINT_LAP_END && !_isLeaving)
        {
            // A movement cannot be started while the old one is being finished
            _scheduler.Schedule(Milliseconds(1), [this](TaskContext /*context*/)
            {
                if (!_isLeaving)
                    MoveAlong(me, POINT_LAP_END, CycloneLap, 0, true, 13.0f);
            });
        }
        else if (pointId == POINT_WAY_END)
            if (Player* player = GetRider())
                player->ExitVehicle(&WildOverlook);
    }

protected:
    void RideStarted(Player* player) override
    {
        TakeOff();

        if (player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) == QUEST_STATUS_INCOMPLETE)
            MoveAlong(me, POINT_LAP_END, CycloneLap, 0, true, 13.0f);

        _scheduler.Schedule(Seconds(1), [this](TaskContext context)
        {
            Player* player = GetRider();
            if (!player)
                return;

            switch (player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE))
            {
                case QUEST_STATUS_INCOMPLETE:
                    context.Repeat();
                    break;
                case QUEST_STATUS_COMPLETE:
                    _isLeaving = true;
                    _scheduler.CancelAll();
                    player->CastSpell(player, SPELL_TO_WILD_OVERLOOK, true);
                    MoveAlong(me, POINT_WAY_END, CycloneWayToOverlook, 0, true, 50.0f);
                    break;
                default:
                    // The quest was abandoned
                    player->ExitVehicle();
                    break;
            }
        }).Schedule(Seconds(4), [this](TaskContext context)
        {
            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_DECK, 200.0f))
                if (thrall->IsAIEnabled())
                    thrall->AI()->DoAction(ACTION_THRALL_YELL);

            context.Repeat(Seconds(12));
        });
    }

    void RideFinished(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_TO_WILD_OVERLOOK);
        ProtectFromFall(player);
    }

private:
    bool _isLeaving;
};

// 36161 - Thrall
struct npc_lost_isles_thrall_deck : public ScriptedAI
{
    npc_lost_isles_thrall_deck(Creature* creature) : ScriptedAI(creature), _canYell(true) { }

    // Every cyclone in the air asks for it
    void DoAction(int32 action) override
    {
        if (action != ACTION_THRALL_YELL || !_canYell)
            return;

        _canYell = false;
        Talk(urand(0, MAX_THRALL_YELLS - 1));
        _scheduler.Schedule(Seconds(12), [this](TaskContext /*context*/)
        {
            _canYell = true;
        });
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_THRALL || gossipListId != 0 || !HasQuestInLog(player, QUEST_WARCHIEFS_REVENGE))
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_SUMMON_CYCLONE, true);
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        ScriptedAI::UpdateAI(diff);
    }

private:
    TaskScheduler _scheduler;
    bool _canYell;
};

// 68445 - Lightning Strike
class spell_lost_isles_lightning_strike : public SpellScript
{
    // The sailors are immune to players and creatures, so the damage does not reach them
    void HandleAfterCast()
    {
        WorldLocation const* dest = GetExplTargetDest();
        Unit* caster = GetCaster();
        Player* player = caster->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!dest || !player)
            return;

        std::vector<Creature*> sailors;
        caster->GetCreatureListWithEntryInGrid(sailors, NPC_ALLIANCE_SAILOR, 120.0f);
        for (Creature* sailor : sailors)
        {
            if (!sailor->IsAlive() || !sailor->IsInPhase(caster) || sailor->GetExactDist(dest) > 8.0f)
                continue;

            sailor->KillSelf();
            player->KilledMonsterCredit(NPC_ALLIANCE_SAILOR);
        }
    }

    void Register() override
    {
        AfterCast.Register(&spell_lost_isles_lightning_strike::HandleAfterCast);
    }
};

/*######
## Quest 14244: Up, Up & Away!
######*/

Position const GallywixWayToSling[] =
{
    { 863.6f, 2748.5f, 120.6f },
    { 871.2f, 2745.9f, 122.2f },
    { 877.0f, 2744.0f, 122.9f }
};

// 36513 - Trade Prince Gallywix
struct npc_lost_isles_gallywix_sling : public ScriptedAI
{
    npc_lost_isles_gallywix_sling(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        me->setActive(true);
        me->SetFacingToObject(summoner);
        _scheduler.Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            Talk(SAY_GALLYWIX_1, GetSummonerPlayer(me));
        }).Schedule(Seconds(9), [this](TaskContext /*context*/)
        {
            Talk(SAY_GALLYWIX_2, GetSummonerPlayer(me));
        }).Schedule(Seconds(18), [this](TaskContext /*context*/)
        {
            Talk(SAY_GALLYWIX_3, GetSummonerPlayer(me));
        }).Schedule(Seconds(20), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, GallywixWayToSling, 0, false, 8.0f);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == EFFECT_MOTION_TYPE && pointId == POINT_WAY_END)
            DoCastSelf(SPELL_SUMMON_ROCKET_GALLYWIX);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() == NPC_SLING_ROCKET_GALLYWIX)
        {
            me->EnterVehicle(summon, 0);
            me->DespawnOrUnsummon(Seconds(8));
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 36514 - Sling Rocket, carries Gallywix out of sight
struct npc_lost_isles_sling_rocket_gallywix : public ScriptedAI
{
    npc_lost_isles_sling_rocket_gallywix(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // It flies further than the map updates its creatures around the player
        me->setActive(true);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        _scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, WayOverTheSea, 0, true, 45.0f);
            me->DespawnOrUnsummon(Milliseconds(6500));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    static inline Position const WayOverTheSea[] =
    {
        { 884.0f, 2705.0f, 150.0f },
        { 860.0f, 2600.0f, 190.0f },
        { 780.0f, 2440.0f, 210.0f }
    };

    TaskScheduler _scheduler;
};

// 196439 - Rocket Sling
struct go_lost_isles_rocket_sling : public GameObjectAI
{
    go_lost_isles_rocket_sling(GameObject* go) : GameObjectAI(go) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_ROCKET_SLING || gossipListId != 0 || !HasQuestInLog(player, QUEST_UP_UP_AND_AWAY))
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_SUMMON_ROCKET_PLAYER, true);
        return true;
    }
};

Position const SlingRocketWay[] =
{
    { 884.0f, 2705.0f, 150.0f },
    { 896.0f, 2620.0f, 185.0f },
    { 914.0f, 2520.0f, 175.0f },
    { 930.0f, 2435.0f, 105.0f },
    { 941.0f, 2383.0f,  10.0f }
};

Position const LandingSite = { 941.0f, 2381.0f, 5.6f, 4.7f };

// 36505 - Sling Rocket, carries the player to the landing site
struct npc_lost_isles_sling_rocket : public npc_lost_isles_ride
{
    npc_lost_isles_sling_rocket(Creature* creature) : npc_lost_isles_ride(creature) { }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_WAY_END)
            return;

        if (Player* player = GetRider())
        {
            me->CastSpell(player, SPELL_ROCKET_CREDIT_AND_EXPLOSION, true);
            player->ExitVehicle(&LandingSite);
        }
    }

protected:
    void RideStarted(Player* /*player*/) override
    {
        TakeOff();
        _scheduler.Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            MoveAlong(me, POINT_WAY_END, SlingRocketWay, 0, true, 45.0f);
        });
    }

    void RideFinished(Player* player) override
    {
        ProtectFromFall(player);
    }
};

/*######
## Quest 14245: It's a Town-In-A-Box
######*/

// 71091 - It's A Town-In-A-Box: Plunger - Effect 2
class spell_lost_isles_town_in_a_box_plunger : public SpellScript
{
    // The spell for the next phase never ends, `phase_area` sets the phase instead
    void PreventPhase(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunchTarget.Register(&spell_lost_isles_town_in_a_box_plunger::PreventPhase, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};
}

void AddSC_lost_isles_chapter_1()
{
    using namespace LostIsles::Chapter1;

    RegisterCreatureAI(npc_lost_isles_geargrinder_gizmo);
    RegisterCreatureAI(npc_lost_isles_doc_zapnozzle);

    RegisterGameObjectAI(go_lost_isles_escape_pod);
    RegisterCreatureAI(npc_lost_isles_goblin_survivor);

    RegisterCreatureAI(npc_lost_isles_bomb_throwing_monkey);

    RegisterCreatureAI(npc_lost_isles_frightened_miner);
    RegisterCreatureAI(npc_lost_isles_foreman_dampwick);
    RegisterSpellScript(spell_lost_isles_ktc_snapflash);

    RegisterSpellScript(spell_lost_isles_weed_whacker);
    RegisterSpellScript(spell_lost_isles_weed_whacker_aura);
    RegisterCreatureAI(npc_lost_isles_deadly_plant);
    RegisterCreatureAI(npc_lost_isles_orc_scout_farewell);

    RegisterCreatureAI(npc_lost_isles_si7_assassin);
    RegisterCreatureAI(npc_lost_isles_orc_scout);
    RegisterSpellScript(spell_lost_isles_infrared_infradead_complete);
    RegisterCreatureAI(npc_lost_isles_kilag_gorefang);

    RegisterCreatureAI(npc_lost_isles_bastia_cliffs);

    RegisterCreatureAI(npc_lost_isles_gyrochoppa);
    RegisterCreatureAI(npc_lost_isles_gyrochoppa_beach);
    RegisterCreatureAI(npc_lost_isles_thrall_captive);
    RegisterSpellScript(spell_lost_isles_rope_ladder);

    RegisterCreatureAI(npc_lost_isles_cyclone_of_the_elements);
    RegisterCreatureAI(npc_lost_isles_thrall_deck);
    RegisterSpellScript(spell_lost_isles_lightning_strike);

    RegisterCreatureAI(npc_lost_isles_gallywix_sling);
    RegisterCreatureAI(npc_lost_isles_sling_rocket_gallywix);
    RegisterGameObjectAI(go_lost_isles_rocket_sling);
    RegisterCreatureAI(npc_lost_isles_sling_rocket);

    RegisterSpellScript(spell_lost_isles_town_in_a_box_plunger);
}
