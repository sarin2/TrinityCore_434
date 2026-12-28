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
#include "EventProcessor.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Group.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Transport.h"
#include "Vehicle.h"

namespace Vashjir::AbyssalDepths
{
enum Quests
{
    QUEST_PUT_IT_ON_A               = 25987,
    QUEST_PUT_IT_ON_H               = 25988,
    QUEST_INTO_THE_TOTEM            = 26072,
    QUEST_FUEL_OLOGY_101            = 26106,
    QUEST_THE_PERFECT_FUEL          = 26126,
    QUEST_DEFENDING_THE_RIFT_A      = 26193,
    QUEST_DEFENDING_THE_RIFT_H      = 26194,
    QUEST_FULL_CIRCLE_A             = 26219,
    QUEST_FULL_CIRCLE_H             = 26221,
    QUEST_NIGHTMARE_DEPTHS          = 26065
};

static bool IsOnQuest(Player const* player, uint32 questA, uint32 questH)
{
    return player->GetQuestStatus(questA) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(questH) == QUEST_STATUS_INCOMPLETE;
}

// ---------------------------------------------------------------------------
// Full Circle: the submarines between the ships and the caves
// ---------------------------------------------------------------------------
enum CaveSubmarine
{
    GO_PINCER_X2                    = 203620,

    NPC_CAPTAIN_TAYLOR_SHIP         = 42411,
    NPC_LEGIONNAIRE_NAZGRIM_SHIP    = 42410,
    NPC_CREDIT_SUBMARINE_BOARDED    = 42486,
    NPC_CREDIT_CAVE_REACHED         = 42487,

    SAY_SUBMARINE_DOCKED            = 1,

    SPELL_TELEPORT_DARKBREAK_COVE   = 79239,
    SPELL_TELEPORT_TENEBROUS_CAVERN = 79241,

    EVENT_PINCER_X2_AT_SHIP         = 25144,
    EVENT_PINCER_X2_AT_CAVE         = 25145,
    EVENT_THE_VERNE_AT_SHIP         = 25233,
    EVENT_THE_VERNE_AT_CAVE         = 25237
};

struct go_vashjir_cave_submarine : public GameObjectAI
{
    go_vashjir_cave_submarine(GameObject* go) : GameObjectAI(go), _checkTimer(1000) { }

    void EventInform(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_PINCER_X2_AT_SHIP:
            case EVENT_THE_VERNE_AT_SHIP:
                if (Creature* officer = me->FindNearestCreature(eventId == EVENT_PINCER_X2_AT_SHIP ? NPC_CAPTAIN_TAYLOR_SHIP : NPC_LEGIONNAIRE_NAZGRIM_SHIP, 150.0f))
                    if (officer->IsAIEnabled())
                        officer->AI()->Talk(SAY_SUBMARINE_DOCKED);
                break;
            case EVENT_PINCER_X2_AT_CAVE:
            case EVENT_THE_VERNE_AT_CAVE:
                for (Player* player : GetPlayersOnBoard())
                {
                    CreditFor(player, NPC_CREDIT_CAVE_REACHED);
                    player->CastSpell(player, eventId == EVENT_PINCER_X2_AT_CAVE ? SPELL_TELEPORT_DARKBREAK_COVE : SPELL_TELEPORT_TENEBROUS_CAVERN, true);
                }
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;
        for (Player* player : GetPlayersOnBoard())
            CreditFor(player, NPC_CREDIT_SUBMARINE_BOARDED);
    }

private:
    std::vector<Player*> GetPlayersOnBoard() const
    {
        std::vector<Player*> players;
        if (Transport* transport = me->ToTransport())
            for (WorldObject* passenger : transport->GetPassengers())
                if (Player* player = passenger->ToPlayer())
                    players.push_back(player);
        return players;
    }

    void CreditFor(Player* player, uint32 credit) const
    {
        uint32 const questId = me->GetEntry() == GO_PINCER_X2 ? QUEST_FULL_CIRCLE_A : QUEST_FULL_CIRCLE_H;
        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE && !player->GetReqKillOrCastCurrentCount(questId, credit))
            player->KilledMonsterCredit(credit);
    }

    uint32 _checkTimer;
};

// ---------------------------------------------------------------------------
// Put It On, Fuel-ology 101 / The Perfect Fuel: Engineer Hexascrub and Fiasco Sizzlegrin
// ---------------------------------------------------------------------------
enum SubmarineEngineer
{
    NPC_MERCILESS_ONE_IN_CONTROL    = 41814,

    SAY_PUT_IT_ON                   = 0,

    SPELL_MERCILESS_ONE             = 78004, // only the screen effect is used, the player keeps the control

    GOSSIP_OPTION_MERCILESS_ONE     = 0,

    ITEM_BILLOWING_FUEL_SAMPLE      = 56827,
    ITEM_ATOMIC_FUEL_SAMPLE         = 56828,
    ITEM_ANEMIC_FUEL_SAMPLE         = 56829,
    ITEM_SMOKY_FUEL_SAMPLE          = 56831,
    ITEM_QUICK_BURNING_FUEL_SAMPLE  = 56832,
    ITEM_PROMISING_FUEL_SAMPLE      = 56833
};

struct FuelSample
{
    uint32 GossipOption;
    uint32 Item;
    uint8 Text;
};

static constexpr FuelSample FuelSamples[] =
{
    { 1, ITEM_BILLOWING_FUEL_SAMPLE,     1 },
    { 2, ITEM_ATOMIC_FUEL_SAMPLE,        2 },
    { 3, ITEM_ANEMIC_FUEL_SAMPLE,        3 },
    { 5, ITEM_SMOKY_FUEL_SAMPLE,         4 },
    { 6, ITEM_QUICK_BURNING_FUEL_SAMPLE, 5 },
    { 7, ITEM_PROMISING_FUEL_SAMPLE,     6 }
};

struct npc_vashjir_submarine_engineer : public ScriptedAI
{
    npc_vashjir_submarine_engineer(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_PUT_IT_ON_A || quest->GetQuestId() == QUEST_PUT_IT_ON_H)
            PutOnMercilessOne(player);
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
    {
        if (gossipListId == GOSSIP_OPTION_MERCILESS_ONE)
        {
            CloseGossipMenuFor(player);
            if (IsOnQuest(player, QUEST_PUT_IT_ON_A, QUEST_PUT_IT_ON_H))
                PutOnMercilessOne(player);
            return true;
        }

        for (FuelSample const& sample : FuelSamples)
        {
            if (sample.GossipOption != gossipListId)
                continue;

            CloseGossipMenuFor(player);
            if (!IsOnQuest(player, QUEST_FUEL_OLOGY_101, QUEST_THE_PERFECT_FUEL) || !player->HasItemCount(sample.Item))
                return true;

            player->DestroyItemCount(sample.Item, 1, true);
            Talk(sample.Text, player);
            if (sample.Item == ITEM_PROMISING_FUEL_SAMPLE)
                player->AreaExploredOrEventHappens(player->GetQuestStatus(QUEST_FUEL_OLOGY_101) == QUEST_STATUS_INCOMPLETE ? QUEST_FUEL_OLOGY_101 : QUEST_THE_PERFECT_FUEL);
            return true;
        }

        return false;
    }

private:
    void PutOnMercilessOne(Player* player)
    {
        // It is still on the head
        if (player->HasAura(SPELL_MERCILESS_ONE))
            return;

        Talk(SAY_PUT_IT_ON, player);
        player->SummonCreature(NPC_MERCILESS_ONE_IN_CONTROL, player->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 30s, 0, player->GetGUID());
    }
};

struct npc_vashjir_merciless_one_put_on : public ScriptedAI
{
    npc_vashjir_merciless_one_put_on(Creature* creature) : ScriptedAI(creature), _step(0), _timer(1500) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->GetMotionMaster()->MoveFollow(player, 0.2f, 0.0f);
        if (SpellInfo const* spellInfo = sSpellMgr->GetSpellInfo(SPELL_MERCILESS_ONE))
            if (Aura* aura = me->AddAura(spellInfo, 1 << EFFECT_2, player))
                aura->SetDuration(20 * IN_MILLISECONDS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsAlive() || !player->IsWithinDist(me, 60.0f) || !IsOnQuest(player, QUEST_PUT_IT_ON_A, QUEST_PUT_IT_ON_H))
        {
            TakeOff(player);
            return;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 3500;
        if (_step < 4)
        {
            Talk(_step, player);
            ++_step;
            return;
        }

        player->AreaExploredOrEventHappens(player->GetQuestStatus(QUEST_PUT_IT_ON_A) == QUEST_STATUS_INCOMPLETE ? QUEST_PUT_IT_ON_A : QUEST_PUT_IT_ON_H);
        TakeOff(player);
    }

private:
    void TakeOff(Player* player)
    {
        if (player)
            player->RemoveAurasDueToSpell(SPELL_MERCILESS_ONE);
        _playerGUID.Clear();
        me->DespawnOrUnsummon();
    }

    ObjectGuid _playerGUID;
    uint8 _step;
    uint32 _timer;
};

enum FuelSamplingStation
{
    GOSSIP_MENU_STATION             = 11586,
    GOSSIP_MENU_FIRST_SAMPLE        = 11593,
    GOSSIP_MENU_SECOND_SAMPLE       = 11588,
    GOSSIP_MENU_THIRD_SAMPLE        = 11589,
    GOSSIP_MENU_FOURTH_SAMPLE       = 11590,
    GOSSIP_MENU_FIFTH_SAMPLE        = 11591,
    GOSSIP_MENU_MIX                 = 11592,

    NPC_TEXT_STATION_IDLE           = 16180,
    NPC_TEXT_STATION_START          = 16188,
    NPC_TEXT_MIX                    = 16187,
    NPC_TEXT_RESULT_ALLIANCE        = 16189,
    NPC_TEXT_RESULT_HORDE           = 16190,

    OPTION_START_OVER               = 3,
    OPTION_MIX                      = 0,
    OPTION_MIX_START_OVER           = 2,

    MAX_OIL_SAMPLES                 = 5
};

struct SampleMenu
{
    uint32 MenuId;
    uint32 TextId;
};

static constexpr SampleMenu SampleMenus[MAX_OIL_SAMPLES] =
{
    { GOSSIP_MENU_FIRST_SAMPLE,  16182 },
    { GOSSIP_MENU_SECOND_SAMPLE, 16183 },
    { GOSSIP_MENU_THIRD_SAMPLE,  16184 },
    { GOSSIP_MENU_FOURTH_SAMPLE, 16185 },
    { GOSSIP_MENU_FIFTH_SAMPLE,  16186 }
};

// The samples that were put in are kept in the action of the gossip options: terrapin * 100 + remora * 10 + hammerhead
struct go_vashjir_fuel_sampling_station : public GameObjectAI
{
    go_vashjir_fuel_sampling_station(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        InitGossipMenuFor(player, GOSSIP_MENU_STATION);
        if (IsOnQuest(player, QUEST_FUEL_OLOGY_101, QUEST_THE_PERFECT_FUEL))
        {
            AddGossipItemFor(player, GOSSIP_MENU_STATION, 0, GOSSIP_SENDER_MAIN, 0);
            SendGossipMenuFor(player, NPC_TEXT_STATION_START, me->GetGUID());
        }
        else
            SendGossipMenuFor(player, NPC_TEXT_STATION_IDLE, me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        uint32 const samples = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
        ClearGossipMenuFor(player);
        if (!IsOnQuest(player, QUEST_FUEL_OLOGY_101, QUEST_THE_PERFECT_FUEL))
        {
            CloseGossipMenuFor(player);
            return true;
        }

        if (menuId == GOSSIP_MENU_MIX && gossipListId != OPTION_MIX_START_OVER)
            MixSamples(player, samples);
        else
            SendSampleMenu(player, samples);
        return true;
    }

private:
    void SendSampleMenu(Player* player, uint32 samples)
    {
        uint32 const count = samples / 100 + samples / 10 % 10 + samples % 10;
        if (count >= MAX_OIL_SAMPLES)
        {
            InitGossipMenuFor(player, GOSSIP_MENU_MIX);
            AddGossipItemFor(player, GOSSIP_MENU_MIX, OPTION_MIX, GOSSIP_SENDER_MAIN, samples);
            AddGossipItemFor(player, GOSSIP_MENU_MIX, OPTION_MIX_START_OVER, GOSSIP_SENDER_MAIN, 0);
            SendGossipMenuFor(player, NPC_TEXT_MIX, me->GetGUID());
            return;
        }

        SampleMenu const& menu = SampleMenus[count];
        InitGossipMenuFor(player, menu.MenuId);
        AddGossipItemFor(player, menu.MenuId, 0, GOSSIP_SENDER_MAIN, samples + 100);
        AddGossipItemFor(player, menu.MenuId, 1, GOSSIP_SENDER_MAIN, samples + 10);
        AddGossipItemFor(player, menu.MenuId, 2, GOSSIP_SENDER_MAIN, samples + 1);
        if (count)
            AddGossipItemFor(player, menu.MenuId, OPTION_START_OVER, GOSSIP_SENDER_MAIN, 0);
        SendGossipMenuFor(player, menu.TextId, me->GetGUID());
    }

    // Only the promising sample is known (three parts hammerhead and two parts remora), the other recipes are an estimate
    static uint32 GetResult(uint32 terrapin, uint32 remora, uint32 hammerhead)
    {
        if (hammerhead == 3 && remora == 2)
            return ITEM_PROMISING_FUEL_SAMPLE;
        if (terrapin >= 3)
            return ITEM_BILLOWING_FUEL_SAMPLE;
        if (remora >= 4)
            return ITEM_ATOMIC_FUEL_SAMPLE;
        if (terrapin)
            return remora ? ITEM_SMOKY_FUEL_SAMPLE : ITEM_ANEMIC_FUEL_SAMPLE;
        return remora == 3 ? ITEM_QUICK_BURNING_FUEL_SAMPLE : ITEM_ANEMIC_FUEL_SAMPLE;
    }

    void MixSamples(Player* player, uint32 samples)
    {
        // Only one mixture at a time
        for (FuelSample const& sample : FuelSamples)
            if (uint32 count = player->GetItemCount(sample.Item))
                player->DestroyItemCount(sample.Item, count, true);

        player->AddItem(GetResult(samples / 100, samples / 10 % 10, samples % 10), 1);
        SendGossipMenuFor(player, player->GetTeam() == ALLIANCE ? NPC_TEXT_RESULT_ALLIANCE : NPC_TEXT_RESULT_HORDE, me->GetGUID());
    }
};

enum OilExtrusion
{
    NPC_SEABRUSH_TERRAPIN           = 42108,
    NPC_SCOURGUT_REMORA             = 42112,
    NPC_SPINESCALE_HAMMERHEAD       = 42113,

    ITEM_TERRAPIN_OIL               = 56818,
    ITEM_REMORA_OIL                 = 56819,
    ITEM_HAMMERHEAD_OIL             = 56820
};

// 78547 - Oil Extrusion Pump: works once on every dead animal
class spell_vashjir_oil_extrusion : public SpellScript
{
    static uint32 GetOil(uint32 entry)
    {
        switch (entry)
        {
            case NPC_SEABRUSH_TERRAPIN:     return ITEM_TERRAPIN_OIL;
            case NPC_SCOURGUT_REMORA:       return ITEM_REMORA_OIL;
            case NPC_SPINESCALE_HAMMERHEAD: return ITEM_HAMMERHEAD_OIL;
            default:                        return 0;
        }
    }

    SpellCastResult CheckTarget()
    {
        Creature* target = GetExplTargetUnit() ? GetExplTargetUnit()->ToCreature() : nullptr;
        if (!target || !GetOil(target->GetEntry()) || target->HasFlag(UNIT_DYNAMIC_FLAGS, UNIT_DYNFLAG_SPECIALINFO))
            return SPELL_FAILED_BAD_TARGETS;

        return target->IsAlive() ? SPELL_FAILED_TARGET_NOT_DEAD : SPELL_CAST_OK;
    }

    // Not a hit handler: a dead animal cannot resist the pump
    void HandleAfterCast()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* target = GetExplTargetUnit() ? GetExplTargetUnit()->ToCreature() : nullptr;
        if (!player || !target || target->IsAlive() || target->HasFlag(UNIT_DYNAMIC_FLAGS, UNIT_DYNFLAG_SPECIALINFO))
            return;

        // The flag is reset when the animal respawns
        if (uint32 oil = GetOil(target->GetEntry()))
            if (player->AddItem(oil, 1))
                target->SetFlag(UNIT_DYNAMIC_FLAGS, UNIT_DYNFLAG_SPECIALINFO);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_vashjir_oil_extrusion::CheckTarget);
        AfterCast.Register(&spell_vashjir_oil_extrusion::HandleAfterCast);
    }
};

// ---------------------------------------------------------------------------
// The Brothers Digsong 2 / Here Fishie Fishie 2: the Eel-Splosive Device
// ---------------------------------------------------------------------------
enum EggSplosive
{
    NPC_EGG_SPLOSIVE_BUNNY_A        = 42007,
    NPC_DEVIOUS_GREAT_EEL           = 41927,
    GO_EEL_SPLOSIVE_DEVICE          = 203445,

    SPELL_EEL_LURE_A                = 78278,
    SPELL_EEL_LURE_H                = 78511,
    SPELL_EEL_EXPLOSION_A           = 78279,
    SPELL_EEL_EXPLOSION_H           = 78516,
    SPELL_EEL_CREDIT_A              = 78282,
    SPELL_EEL_CREDIT_H              = 78513
};

struct npc_vashjir_egg_splosive_bunny : public NullCreatureAI
{
    npc_vashjir_egg_splosive_bunny(Creature* creature) : NullCreatureAI(creature), _checkTimer(1500), _waitTime(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_summonerGUID.IsEmpty())
            return;

        _waitTime += diff;
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 500;

        bool const alliance = me->GetEntry() == NPC_EGG_SPLOSIVE_BUNNY_A;
        Player* player = ObjectAccessor::GetPlayer(*me, _summonerGUID);
        if (!player || !player->IsAlive() || _waitTime > 30 * IN_MILLISECONDS)
        {
            if (Creature* eel = ObjectAccessor::GetCreature(*me, _eelGUID))
                if (eel->IsAlive() && !eel->IsInCombat())
                    eel->GetMotionMaster()->MoveTargetedHome();
            RemoveDevice();
            return;
        }

        if (_eelGUID.IsEmpty())
        {
            if (Creature* eel = me->FindNearestCreature(NPC_DEVIOUS_GREAT_EEL, 120.0f))
            {
                _eelGUID = eel->GetGUID();
                me->CastSpell(eel, alliance ? SPELL_EEL_LURE_A : SPELL_EEL_LURE_H, true);
                if (!eel->IsInCombat())
                    eel->GetMotionMaster()->MovePoint(0, me->GetPosition(), false);
            }
            return;
        }

        Creature* eel = ObjectAccessor::GetCreature(*me, _eelGUID);
        if (!eel || !eel->IsAlive())
        {
            _eelGUID.Clear();
            return;
        }

        // An eel that already fights comes with the player
        if (!eel->IsWithinDist(me, 10.0f))
            return;

        eel->CastSpell(eel, alliance ? SPELL_EEL_EXPLOSION_A : SPELL_EEL_EXPLOSION_H, true);
        player->CastSpell(player, alliance ? SPELL_EEL_CREDIT_A : SPELL_EEL_CREDIT_H, true);
        // The eel hurts itself, but it is the device of the player. Without this the kill would not count for the quest
        eel->LowerPlayerDamageReq(eel->GetMaxHealth());
        if (eel->IsAlive() && eel->IsAIEnabled())
            eel->AI()->AttackStart(player);
        RemoveDevice();
    }

private:
    void RemoveDevice()
    {
        _summonerGUID.Clear();
        if (GameObject* device = me->FindNearestGameObject(GO_EEL_SPLOSIVE_DEVICE, 10.0f))
            device->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    ObjectGuid _summonerGUID;
    ObjectGuid _eelGUID;
    uint32 _checkTimer;
    uint32 _waitTime;
};

// ---------------------------------------------------------------------------
// Nightmare Depths: Wil'hai and Valoren's Shrinkage Totem
// ---------------------------------------------------------------------------
enum NightmareDepths
{
    NPC_TENTACLE_HORROR             = 41641,
    NPC_WILHAI                      = 41642,
    NPC_SHRUNKEN_TENTACLE_HORROR    = 42395,

    SPELL_SHRINKAGE                 = 79129,
    SPELL_SHADOW_BOLT               = 78331
};

struct npc_vashjir_shrinkage_totem : public NullCreatureAI
{
    npc_vashjir_shrinkage_totem(Creature* creature) : NullCreatureAI(creature), _checkTimer(1000) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 2000;

        std::vector<Creature*> horrors;
        me->GetCreatureListWithEntryInGrid(horrors, NPC_TENTACLE_HORROR, 55.0f);
        horrors.erase(std::remove_if(horrors.begin(), horrors.end(), [](Creature const* horror) { return !horror->IsAlive(); }), horrors.end());
        if (horrors.empty())
            return;

        DoCastSelf(SPELL_SHRINKAGE, true);
        for (Creature* horror : horrors)
            horror->UpdateEntry(NPC_SHRUNKEN_TENTACLE_HORROR);
    }

private:
    uint32 _checkTimer;
};

struct npc_vashjir_tentacle_horror : public ScriptedAI
{
    npc_vashjir_tentacle_horror(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(1, 3s, 6s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Wil'hai is beaten when all of its tentacles are dead
        std::vector<Creature*> horrors;
        me->GetCreatureListWithEntryInGrid(horrors, NPC_TENTACLE_HORROR, 200.0f);
        me->GetCreatureListWithEntryInGrid(horrors, NPC_SHRUNKEN_TENTACLE_HORROR, 200.0f);
        for (Creature const* horror : horrors)
            if (horror != me && horror->IsAlive())
                return;

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 200.0f);
        for (Player* player : players)
            if (player->GetQuestStatus(QUEST_NIGHTMARE_DEPTHS) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_WILHAI);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_events.ExecuteEvent())
        {
            DoCastVictim(SPELL_SHADOW_BOLT);
            _events.Repeat(12s, 19s);
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

// ---------------------------------------------------------------------------
// Unplug L'ghorek: the Stonespeaker's Luring Totem
// ---------------------------------------------------------------------------
enum LuringTotem
{
    NPC_ICKTHYS_THE_UNFATHOMABLE    = 41648
};

struct go_vashjir_luring_totem : public GameObjectAI
{
    go_vashjir_luring_totem(GameObject* go) : GameObjectAI(go) { }

    void OnLootStateChanged(uint32 state, Unit* unit) override
    {
        if (state != GO_ACTIVATED || !unit)
            return;

        if (Creature* ickthys = me->FindNearestCreature(NPC_ICKTHYS_THE_UNFATHOMABLE, 150.0f))
            if (!ickthys->IsInCombat() && ickthys->IsAIEnabled())
                ickthys->AI()->AttackStart(unit);
    }
};

// ---------------------------------------------------------------------------
// Twilight Extermination / All that Rises: the Possessed Torrent
// ---------------------------------------------------------------------------
enum PossessedTorrent
{
    NPC_BOUND_TORRENT               = 47969,
    NPC_POSSESSED_TORRENT           = 42325,

    NPC_HALLAZEAL_THE_ASCENDED      = 41659,
    NPC_ASCENDED_ZEALOT             = 42361,

    SPELL_LEAVING_LGHOREK           = 78956,

    AREA_LGHOREK                    = 4971,
    AREA_CEREBRILLUM                = 5507,

    TORRENT_CHECK_INTERVAL          = 2 * IN_MILLISECONDS
};

// 78952 - Summon Possessed Torrent
class spell_vashjir_summon_possessed_torrent : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        // The possessed torrent takes the place of the bound one
        if (Creature* torrent = GetHitCreature())
            if (torrent->GetEntry() == NPC_BOUND_TORRENT)
                torrent->DespawnOrUnsummon(0ms, 60s);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_summon_possessed_torrent::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// Runs as long as the player leads the torrent. It cannot be done with the periodic effect of 78955: the spell is bound
// to the area, so the core takes the aura from the player just when he leaves L'ghorek (and leaves it on the torrent).
class PossessedTorrentEvent : public BasicEvent
{
public:
    PossessedTorrentEvent(Player* player, ObjectGuid torrentGUID) : _player(player), _torrentGUID(torrentGUID), _isWarned(false) { }

    bool Execute(uint64 execTime, uint32 /*diff*/) override
    {
        Unit* torrent = _player->GetVehicleBase();
        if (!torrent || torrent->GetGUID() != _torrentGUID)
        {
            _player->RemoveAurasDueToSpell(SPELL_LEAVING_LGHOREK);
            return true;
        }

        if (_player->GetAreaId() == AREA_LGHOREK || _player->GetAreaId() == AREA_CEREBRILLUM)
        {
            _isWarned = false;
            _player->RemoveAurasDueToSpell(SPELL_LEAVING_LGHOREK);
            torrent->RemoveAurasDueToSpell(SPELL_LEAVING_LGHOREK);
            if (!torrent->IsInCombat())
                torrent->ModifyHealth(torrent->CountPctFromMaxHealth(10));
        }
        else if (!_isWarned)
        {
            _isWarned = true;
            torrent->CastSpell(_player, SPELL_LEAVING_LGHOREK, true); // from the vehicle to its passenger
        }
        else if (!_player->HasAura(SPELL_LEAVING_LGHOREK))
        {
            // The time of the warning is over
            _player->ExitVehicle();
            return true;
        }

        _player->m_Events.AddEvent(this, execTime + TORRENT_CHECK_INTERVAL);
        return false;
    }

private:
    Player* _player;
    ObjectGuid _torrentGUID;
    bool _isWarned;
};

// 78955 - Torrent
class spell_vashjir_torrent : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The player takes the seat a moment later, the first check comes after that
        if (GetTarget()->GetEntry() == NPC_POSSESSED_TORRENT)
            if (Unit* caster = GetCaster())
                if (Player* player = caster->ToPlayer())
                    player->m_Events.AddEvent(new PossessedTorrentEvent(player, GetTarget()->GetGUID()), player->m_Events.CalculateTime(TORRENT_CHECK_INTERVAL));
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Creature* torrent = GetTarget()->ToCreature())
            if (torrent->GetEntry() == NPC_POSSESSED_TORRENT)
                torrent->DespawnOrUnsummon(1s);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_vashjir_torrent::HandleApply, EFFECT_0, SPELL_AURA_CONTROL_VEHICLE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_vashjir_torrent::HandleRemove, EFFECT_0, SPELL_AURA_CONTROL_VEHICLE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 79222 - Water Blast
// 79223 - Mass Concussion
// The core stops after the nearby target (TARGET_DEST_NEARBY_ENTRY) and does not look for the enemies around it
// (TARGET_UNIT_DEST_AREA_ENEMY), so both spells would hit nobody. Does nothing when the core has selected them.
class spell_vashjir_torrent_area_attack : public SpellScript
{
    void CheckSelection(std::list<WorldObject*>& /*targets*/)
    {
        _isSelectedByCore = true;
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        WorldLocation const* dest = GetHitDest();
        if (_isSelectedByCore || !dest)
            return;

        std::vector<Creature*> targets;
        caster->GetCreatureListWithEntryInGrid(targets, NPC_HALLAZEAL_THE_ASCENDED, 100.0f);
        caster->GetCreatureListWithEntryInGrid(targets, NPC_ASCENDED_ZEALOT, 100.0f);
        SpellEffectInfo const& effect = GetSpellInfo()->Effects[EFFECT_0];
        float const radius = effect.CalcRadius(caster, SpellTargetIndex::TargetB);
        for (Creature* target : targets)
        {
            if (!target->IsAlive() || !target->IsWithinDist3d(dest, radius) || !caster->IsValidAttackTarget(target))
                continue;

            if (effect.Effect != SPELL_EFFECT_SCHOOL_DAMAGE)
            {
                target->InterruptNonMeleeSpells(false);
                continue;
            }

            SpellNonMeleeDamage damageInfo(caster, target, GetSpellInfo()->Id, GetSpellInfo()->GetSchoolMask());
            caster->CalculateSpellDamageTaken(&damageInfo, GetEffectValue(), GetSpellInfo());
            Unit::DealDamageMods(target, damageInfo.damage, &damageInfo.absorb);
            caster->SendSpellNonMeleeDamageLog(&damageInfo);
            caster->DealSpellDamage(&damageInfo, true);
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_vashjir_torrent_area_attack::CheckSelection, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHit.Register(&spell_vashjir_torrent_area_attack::HandleHit, EFFECT_0, SPELL_EFFECT_ANY);
    }

    bool _isSelectedByCore = false;
};

// ---------------------------------------------------------------------------
// Defending the Rift
// The complete battle of the original is not known, this is a short version of it: three waves of naga, two faceless
// ones, then the kraken. The order of the lines comes from their numbers, the places and numbers are an estimate.
// ---------------------------------------------------------------------------
enum DefendingTheRift
{
    NPC_DEFENDING_THE_RIFT_CREDIT   = 42565, // invisible, leads the battle too
    NPC_CAPTAIN_TAYLOR_RIFT         = 50259,
    NPC_LEGIONNAIRE_NAZGRIM_RIFT    = 50261,
    NPC_ERUNAK_STONESPEAKER_RIFT    = 44518,
    NPC_REVENANT_OF_NEPTULON        = 42822,
    NPC_AZSHIR_WARRIOR              = 42818,
    NPC_AZSHIR_DEPTHSEEKER          = 42819,
    NPC_FACELESS_SHADOWEAVER        = 42820,
    NPC_FACELESS_MAULER             = 42821,
    NPC_LADY_NAZJAR                 = 44524,
    NPC_OZUMAT                      = 44538,

    SAY_OFFICER_SPOTTED             = 0,
    SAY_OFFICER_MORE_NAGA           = 1,
    SAY_OFFICER_FACELESS            = 2,
    SAY_OFFICER_BEHIND_YOU          = 3,
    SAY_OFFICER_ERUNAK              = 4,
    SAY_ERUNAK_NAGA                 = 0,
    SAY_ERUNAK_MINIONS              = 1,
    SAY_ERUNAK_CAUGHT               = 2,
    SAY_NAZJAR_FOOLS                = 0,
    SAY_NAZJAR_DESTROY              = 1,
    SAY_NAZJAR_KRAKEN               = 2,
    SAY_NAZJAR_REALM                = 3,

    SPELL_CHAIN_LIGHTNING           = 79086,

    ACTION_STOP_BATTLE              = 1,

    GOSSIP_MENU_ERUNAK              = 11625
};

static constexpr uint32 RiftAttackers[] = { NPC_AZSHIR_WARRIOR, NPC_AZSHIR_DEPTHSEEKER, NPC_FACELESS_SHADOWEAVER, NPC_FACELESS_MAULER };

Position const RiftPlayerPosition = { -5884.0f, 5424.0f, -1220.5f, 6.1f };
Position const RiftControllerPosition = { -5874.0f, 5420.0f, -1220.5f, 6.1f };
Position const RiftDefenderPositions[] =
{
    { -5872.0f, 5418.0f, -1222.0f, 6.1f }, // Taylor / Nazgrim
    { -5877.0f, 5429.0f, -1222.0f, 6.1f }, // Erunak
    { -5871.0f, 5408.0f, -1222.0f, 6.1f }, // Revenants
    { -5869.0f, 5434.0f, -1222.0f, 6.1f }
};
Position const RiftAttackerPositions[] =
{
    { -5838.0f, 5398.0f, -1212.0f, 2.9f },
    { -5836.0f, 5412.0f, -1212.0f, 3.0f },
    { -5838.0f, 5426.0f, -1212.0f, 3.2f },
    { -5842.0f, 5440.0f, -1212.0f, 3.4f }
};
Position const RiftNazjarPosition = { -5822.0f, 5416.0f, -1200.0f, 3.1f };
Position const RiftOzumatPosition = { -5770.0f, 5414.0f, -1215.0f, 3.1f };

struct npc_vashjir_erunak_rift : public ScriptedAI
{
    npc_vashjir_erunak_rift(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_ERUNAK || gossipListId != 0)
            return false;

        CloseGossipMenuFor(player);
        if (IsOnQuest(player, QUEST_DEFENDING_THE_RIFT_A, QUEST_DEFENDING_THE_RIFT_H) && player->IsAlive() && !player->IsInCombat())
        {
            player->SummonCreature(NPC_DEFENDING_THE_RIFT_CREDIT, RiftControllerPosition, TEMPSUMMON_TIMED_DESPAWN, 10min, 0, player->GetGUID());
            player->TeleportTo(player->GetMapId(), RiftPlayerPosition.GetPositionX(), RiftPlayerPosition.GetPositionY(), RiftPlayerPosition.GetPositionZ(), RiftPlayerPosition.GetOrientation());
        }
        return true;
    }
};

struct npc_vashjir_rift_controller : public NullCreatureAI
{
    npc_vashjir_rift_controller(Creature* creature) : NullCreatureAI(creature), _summons(creature), _step(0), _timer(1000), _waitTime(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();

        // Without this the battle would stand still, and stay, when the player goes away
        me->setActive(true);

        // The battle begins from the start: remove the one the player has left
        std::vector<Creature*> controllers;
        me->GetCreatureListWithEntryInGrid(controllers, me->GetEntry(), 50.0f);
        for (Creature* controller : controllers)
            if (controller != me && controller->GetPrivateObjectOwner() == _playerGUID && controller->IsAIEnabled())
                controller->AI()->DoAction(ACTION_STOP_BATTLE);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_STOP_BATTLE)
            Stop();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        _waitTime += diff;
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 1000;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        bool const isHere = player && player->IsAlive() && player->IsWithinDist(me, 120.0f);
        if (!_step && player && !isHere && _waitTime < 30 * IN_MILLISECONDS)
            return; // the player is still on the way

        if (!isHere)
        {
            Stop();
            return;
        }

        // A wave has to be beaten before the battle goes on
        if (HasLivingAttackers())
            return;

        NextStep(player);
    }

private:
    void NextStep(Player* player)
    {
        switch (_step++)
        {
            case 0:
                _officerGUID = SummonDefender(player, player->GetTeam() == ALLIANCE ? NPC_CAPTAIN_TAYLOR_RIFT : NPC_LEGIONNAIRE_NAZGRIM_RIFT, 0);
                _erunakGUID = SummonDefender(player, NPC_ERUNAK_STONESPEAKER_RIFT, 1);
                SummonDefender(player, NPC_REVENANT_OF_NEPTULON, 2);
                SummonDefender(player, NPC_REVENANT_OF_NEPTULON, 3);
                _timer = 3000;
                break;
            case 1:
                TalkBy(_officerGUID, SAY_OFFICER_SPOTTED);
                SummonWave(player, { NPC_AZSHIR_WARRIOR, NPC_AZSHIR_WARRIOR });
                break;
            case 2:
                TalkBy(_erunakGUID, SAY_ERUNAK_NAGA);
                _timer = 4000;
                break;
            case 3:
                TalkBy(_officerGUID, SAY_OFFICER_MORE_NAGA);
                SummonWave(player, { NPC_AZSHIR_WARRIOR, NPC_AZSHIR_DEPTHSEEKER, NPC_AZSHIR_WARRIOR });
                break;
            case 4:
                _timer = 3000;
                break;
            case 5:
                TalkBy(_officerGUID, SAY_OFFICER_FACELESS);
                SummonWave(player, { NPC_FACELESS_MAULER, NPC_FACELESS_SHADOWEAVER });
                break;
            case 6:
                TalkBy(_erunakGUID, SAY_ERUNAK_MINIONS);
                _timer = 5000;
                break;
            case 7:
                if (Creature* nazjar = me->SummonCreature(NPC_LADY_NAZJAR, RiftNazjarPosition, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
                {
                    nazjar->SetReactState(REACT_PASSIVE);
                    _nazjarGUID = nazjar->GetGUID();
                }
                TalkBy(_nazjarGUID, SAY_NAZJAR_FOOLS);
                _timer = 4000;
                break;
            case 8:
                TalkBy(_nazjarGUID, SAY_NAZJAR_DESTROY);
                SummonWave(player, { NPC_AZSHIR_WARRIOR, NPC_AZSHIR_DEPTHSEEKER });
                break;
            case 9:
                TalkBy(_nazjarGUID, SAY_NAZJAR_KRAKEN);
                if (Creature* ozumat = me->SummonCreature(NPC_OZUMAT, RiftOzumatPosition, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
                    ozumat->SetReactState(REACT_PASSIVE);
                _timer = 4000;
                break;
            case 10:
                TalkBy(_officerGUID, SAY_OFFICER_BEHIND_YOU);
                _timer = 3000;
                break;
            case 11:
                TalkBy(_erunakGUID, SAY_ERUNAK_CAUGHT);
                _timer = 2000;
                break;
            case 12:
                if (Creature* erunak = ObjectAccessor::GetCreature(*me, _erunakGUID))
                    erunak->DespawnOrUnsummon();
                TalkBy(_officerGUID, SAY_OFFICER_ERUNAK);
                _timer = 3000;
                break;
            case 13:
                TalkBy(_nazjarGUID, SAY_NAZJAR_REALM);
                _timer = 6000;
                break;
            default:
                CreditPlayers(player);
                Stop();
                break;
        }
    }

    ObjectGuid SummonDefender(Player const* player, uint32 entry, uint8 position)
    {
        if (Creature* defender = me->SummonCreature(entry, RiftDefenderPositions[position], TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGUID))
        {
            defender->SetFaction(player->GetFaction());
            defender->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            defender->SetReactState(REACT_AGGRESSIVE);
            return defender->GetGUID();
        }
        return ObjectGuid::Empty;
    }

    void SummonWave(Player* player, std::initializer_list<uint32> entries)
    {
        uint8 position = 0;
        for (uint32 entry : entries)
            if (Creature* attacker = me->SummonCreature(entry, RiftAttackerPositions[position++], TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s, 0, _playerGUID))
                if (attacker->IsAIEnabled())
                    attacker->AI()->AttackStart(player);
    }

    bool HasLivingAttackers() const
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature const* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive() && std::find(std::begin(RiftAttackers), std::end(RiftAttackers), summon->GetEntry()) != std::end(RiftAttackers))
                    return true;
        return false;
    }

    void TalkBy(ObjectGuid const& guid, uint8 text)
    {
        if (Creature* speaker = ObjectAccessor::GetCreature(*me, guid))
            if (speaker->IsAIEnabled())
                speaker->AI()->Talk(text);
    }

    void CreditPlayers(Player* player)
    {
        CreditFor(player);
        if (Group* group = player->GetGroup())
            for (GroupReference* ref = group->GetFirstMember(); ref != nullptr; ref = ref->next())
                if (Player* member = ref->GetSource())
                    if (member != player && member->IsInMap(player) && member->IsWithinDist(me, 120.0f))
                        CreditFor(member);
    }

    static void CreditFor(Player* player)
    {
        if (IsOnQuest(player, QUEST_DEFENDING_THE_RIFT_A, QUEST_DEFENDING_THE_RIFT_H))
            player->KilledMonsterCredit(NPC_DEFENDING_THE_RIFT_CREDIT);
    }

    void Stop()
    {
        _playerGUID.Clear();
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    SummonList _summons;
    ObjectGuid _playerGUID;
    ObjectGuid _officerGUID;
    ObjectGuid _erunakGUID;
    ObjectGuid _nazjarGUID;
    uint8 _step;
    uint32 _timer;
    uint32 _waitTime;
};

// The allies of the player: they help, but they cannot die
struct npc_vashjir_rift_defender : public ScriptedAI
{
    npc_vashjir_rift_defender(Creature* creature) : ScriptedAI(creature), _checkTimer(1000) { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsPrivateObject() && !me->GetVictim())
        {
            if (_checkTimer > diff)
                _checkTimer -= diff;
            else
            {
                _checkTimer = 1000;
                AttackNearestAttacker();
            }
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void AttackNearestAttacker()
    {
        std::vector<Creature*> attackers;
        for (uint32 entry : RiftAttackers)
            me->GetCreatureListWithEntryInGrid(attackers, entry, 60.0f);

        Creature* nearest = nullptr;
        for (Creature* attacker : attackers)
            if (attacker->IsAlive() && attacker->GetPrivateObjectOwner() == me->GetPrivateObjectOwner())
                if (!nearest || me->GetDistance(attacker) < me->GetDistance(nearest))
                    nearest = attacker;

        if (nearest)
            AttackStart(nearest);
    }

    uint32 _checkTimer;
};

struct npc_vashjir_rift_attacker : public ScriptedAI
{
    npc_vashjir_rift_attacker(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (me->GetEntry() == NPC_AZSHIR_DEPTHSEEKER)
            _events.ScheduleEvent(1, 2s, 5s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // The naga of the battle do not go back, they look for the next enemy
        if (me->IsPrivateObject())
            if (Player* player = ObjectAccessor::GetPlayer(*me, me->GetPrivateObjectOwner()))
                if (player->IsAlive() && player->IsWithinDist(me, 120.0f))
                {
                    AttackStart(player);
                    return;
                }

        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_events.ExecuteEvent())
        {
            DoCastVictim(SPELL_CHAIN_LIGHTNING);
            _events.Repeat(8s, 12s);
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

enum Mobus
{
    SPELL_MOBUS_ENRAGE              = 8599,
    SPELL_MOBUS_ALGAE               = 93491,
    SPELL_MOBUS_RAM                 = 93492,
    SPELL_MOBUS_WAKE                = 93494,

    EVENT_MOBUS_ALGAE               = 1,
    EVENT_MOBUS_RAM,
    EVENT_MOBUS_WAKE
};

// 50009 - Mobus
struct npc_vashjir_mobus : public ScriptedAI
{
    npc_vashjir_mobus(Creature* creature) : ScriptedAI(creature), _enraged(false) { }

    void Reset() override
    {
        _events.Reset();
        _enraged = false;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_MOBUS_RAM, 10s);
        _events.ScheduleEvent(EVENT_MOBUS_ALGAE, 10s);
        _events.ScheduleEvent(EVENT_MOBUS_WAKE, 30s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_enraged || !me->HealthBelowPctDamaged(40, damage) || damage >= me->GetHealth())
            return;

        _enraged = true;
        DoCastSelf(SPELL_MOBUS_ENRAGE, true);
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
            switch (eventId)
            {
                case EVENT_MOBUS_ALGAE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 80.0f, true))
                        DoCast(target, SPELL_MOBUS_ALGAE);
                    _events.Repeat(12s);
                    break;
                case EVENT_MOBUS_RAM:
                    // The minimum range of the spell counts only for a unit target, the cone goes to the front of the caster
                    DoCastSelf(SPELL_MOBUS_RAM);
                    break;
                case EVENT_MOBUS_WAKE:
                    // The wake pushes everybody away, he follows it with a ram
                    DoCastSelf(SPELL_MOBUS_WAKE);
                    _events.RescheduleEvent(EVENT_MOBUS_RAM, 16s);
                    _events.Repeat(47s, 60s);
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
    bool _enraged;
};
}

void AddSC_vashjir_abyssal_depths()
{
    using namespace Vashjir::AbyssalDepths;

    RegisterGameObjectAI(go_vashjir_cave_submarine);
    RegisterCreatureAI(npc_vashjir_submarine_engineer);
    RegisterCreatureAI(npc_vashjir_merciless_one_put_on);
    RegisterGameObjectAI(go_vashjir_fuel_sampling_station);
    RegisterSpellScript(spell_vashjir_oil_extrusion);
    RegisterCreatureAI(npc_vashjir_egg_splosive_bunny);
    RegisterCreatureAI(npc_vashjir_shrinkage_totem);
    RegisterCreatureAI(npc_vashjir_tentacle_horror);
    RegisterGameObjectAI(go_vashjir_luring_totem);
    RegisterSpellScript(spell_vashjir_summon_possessed_torrent);
    RegisterSpellScript(spell_vashjir_torrent);
    RegisterSpellScript(spell_vashjir_torrent_area_attack);
    RegisterCreatureAI(npc_vashjir_erunak_rift);
    RegisterCreatureAI(npc_vashjir_rift_controller);
    RegisterCreatureAI(npc_vashjir_rift_defender);
    RegisterCreatureAI(npc_vashjir_rift_attacker);
    RegisterCreatureAI(npc_vashjir_mobus);
}
