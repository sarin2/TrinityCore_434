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

/* ScriptData
SDName: Old_Hillsbrad
SD%Complete: 90
SDComment: All friendly NPC's
SDCategory: Caverns of Time, Old Hillsbrad Foothills
EndScriptData */

/* ContentData
npc_erozion
npc_thrall_old_hillsbrad
npc_taretha
EndContentData */

#include "ScriptMgr.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "old_hillsbrad.h"
#include "Player.h"
#include "ScriptedEscortAI.h"
#include "ScriptedGossip.h"
#include "ScriptSystem.h"
#include "TemporarySummon.h"

namespace EscapeFromDurnholdeKeep
{
/*######
## npc_erozion
######*/

enum Erozion
{
    ITEM_ENTRY_BOMBS            = 25853,

    GOSSIP_MENU_EROZION         = 7769,
    GOSSIP_ID_EROZION           = 9778,
    GOSSIP_ID_EROZION_BOMBS     = 9515,

    SAY_ER_EXPLAIN              = 0,
    SAY_ER_MEMORIES             = 1,
    SAY_ER_FATE                 = 2
};

class npc_erozion : public CreatureScript
{
public:
    npc_erozion() : CreatureScript("npc_erozion") { }

    struct npc_erozionAI : public ScriptedAI
    {
        npc_erozionAI(Creature* creature) : ScriptedAI(creature) { }

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);
            if (action == GOSSIP_ACTION_INFO_DEF + 1)
            {
                ItemPosCountVec dest;
                uint8 msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_ENTRY_BOMBS, 1);
                if (msg == EQUIP_ERR_OK)
                {
                    player->StoreNewItem(dest, ITEM_ENTRY_BOMBS, true);
                }
                SendGossipMenuFor(player, GOSSIP_ID_EROZION_BOMBS, me->GetGUID());
            }
            return true;
        }

        bool GossipHello(Player* player) override
        {
            if (me->IsQuestGiver())
                player->PrepareQuestMenu(me->GetGUID());

            InstanceScript* instance = me->GetInstanceScript();
            if (instance->GetData(DATA_BURNED_LODGES) < 5 && !player->HasItemCount(ITEM_ENTRY_BOMBS))
                AddGossipItemFor(player, GOSSIP_MENU_EROZION, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);

            SendGossipMenuFor(player, GOSSIP_ID_EROZION, me->GetGUID());

            return true;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<npc_erozionAI>(creature);
    }
};

/*######
## npc_thrall_old_hillsbrad
######*/

//Thrall texts
enum ThrallOldHillsbrad
{
    SAY_TH_START_EVENT_PART1    = 0,
    SAY_TH_ARMORY               = 1,
    SAY_TH_SKARLOC_MEET         = 2,
    SAY_TH_SKARLOC_TAUNT        = 3,
    SAY_TH_START_EVENT_PART2    = 4,
    SAY_TH_MOUNTS_UP            = 5,
    SAY_TH_CHURCH_END           = 6,
    SAY_TH_MEET_TARETHA         = 7,
    SAY_TH_EPOCH_WONDER         = 8,
    SAY_TH_EPOCH_KILL_TARETHA   = 9,
    SAY_TH_EVENT_COMPLETE       = 10,

    SAY_TH_RANDOM_LOW_HP        = 11,
    SAY_TH_RANDOM_DIE           = 12,
    SAY_TH_RANDOM_AGGRO         = 13,
    SAY_TH_RANDOM_KILL          = 14,
    SAY_TH_LEAVE_COMBAT         = 15,

    EMOTE_TH_CALM_HORSE         = 16,
    EMOTE_TH_STARTLE_HORSE      = 17,
    SAY_TH_BARN_END             = 18,
    SAY_TH_CHURCH               = 19,
    SAY_TH_TARETHA_SAFE         = 20,
    SAY_TH_WHO                  = 21,

    //Taretha texts
    SAY_TA_FREE                 = 0,
    SAY_TA_ESCAPED              = 1,
    SAY_TA_NEVER_MET            = 2,
    SAY_TA_FAREWELL             = 3,

    //Texts of the guards in Tarren Mill
    SAY_BARN_LOOKOUT            = 0,
    SAY_BARN_GUARDSMAN          = 0,
    SAY_CHURCH_LOOKOUT          = 0,
    SAY_INN_LOOKOUT             = 0,

    THRALL_WEAPON_ITEM          = 927,
    THRALL_SHIELD_ITEM          = 2129,
    THRALL_MODEL_UNEQUIPPED     = 17292,
    THRALL_MODEL_EQUIPPED       = 18165,

    //Misc Creature entries
    NPC_RIFLE                   = 17820,
    NPC_WARDEN                  = 17833,
    NPC_VETERAN                 = 17860,
    NPC_WATCHMAN                = 17814,
    NPC_SENTRY                  = 17815,

    NPC_BARN_GUARDSMAN          = 18092,
    NPC_BARN_PROTECTOR          = 18093,
    NPC_BARN_LOOKOUT            = 18094,

    NPC_CHURCH_GUARDSMAN        = 23175,
    NPC_CHURCH_PROTECTOR        = 23179,
    NPC_CHURCH_LOOKOUT          = 23177,

    NPC_INN_GUARDSMAN           = 23176,
    NPC_INN_PROTECTOR           = 23180,
    NPC_INN_LOOKOUT             = 23178,

    SKARLOC_MOUNT               = 18798,
    SKARLOC_MOUNT_MODEL         = 18223,

    //Kill credit for the quest Escape from Durnholde
    NPC_ESCAPE_QUEST_TRIGGER    = 20156,

    GOSSIP_MENU_START           = 7499,
    GOSSIP_MENU_SKARLOC1        = 7830,
    GOSSIP_MENU_SKARLOC2        = 7829,
    GOSSIP_MENU_SKARLOC3        = 7831,
    GOSSIP_MENU_TARREN          = 7840,

    GOSSIP_ID_START             = 9090,                        //Who are you? Just leave me be.
    GOSSIP_ID_SKARLOC1          = 9578,                        //Thank you friends, I owe my freedom to you. Where is Taretha? I hoped to see her
    GOSSIP_ID_SKARLOC2          = 9579,                        //What do you mean by this? Is Taretha in danger?
    GOSSIP_ID_SKARLOC3          = 9580,                        //I will do no such thing. I simply cannot leave Taretha in danger
    GOSSIP_ID_TARREN            = 9597,                        //tarren mill is beyond these trees
    GOSSIP_ID_TARETHA           = 9614                         //I'm glad Taretha is alive. We now must find a way to free her...
};

enum ThrallEvents
{
    EVENT_SKARLOC_ATTACKS       = 1,
    EVENT_BARN_GUARDSMAN,

    // Final scene
    EVENT_THRALL_TARETHA_SAFE,
    EVENT_TARETHA_NEVER_MET,
    EVENT_EROZION_APPEARS,
    EVENT_THRALL_WHO,
    EVENT_EROZION_EXPLAINS,
    EVENT_EROZION_MEMORIES,
    EVENT_EROZION_FATE,
    EVENT_TARETHA_FAREWELL,
    EVENT_THRALL_FAREWELL,
    EVENT_THRALL_LEAVES
};

// Where Thrall waits for the players
enum ThrallStops
{
    STOP_NONE,
    STOP_CELL,
    STOP_SKARLOC,
    STOP_BARN,
    STOP_INN
};

struct ThrallStation
{
    uint32 WaypointId;
    uint32 Stop;
    Position Pos;
};

ThrallStation const ThrallStations[] =
{
    { 0,  STOP_CELL, { 2231.89f, 119.956f, 82.2979f, 4.21682f } },
    { 60, STOP_BARN, { 2486.91f, 626.356f, 58.0761f, 1.52f    } },
    { 95, STOP_INN,  { 2660.57f, 659.173f, 61.937f,  5.69f    } }
};

#define SPEED_RUN               (1.0f)
#define SPEED_MOUNT             (1.6f)

class npc_thrall_old_hillsbrad : public CreatureScript
{
public:
    npc_thrall_old_hillsbrad() : CreatureScript("npc_thrall_old_hillsbrad") { }

    struct npc_thrall_old_hillsbradAI : public EscortAI
    {
        npc_thrall_old_hillsbradAI(Creature* creature) : EscortAI(creature), summons(me)
        {
            instance = creature->GetInstanceScript();
            LowHp = false;
            HadMount = false;
            SkarlocArrives = false;
            LeavesInn = false;
            Stop = STOP_CELL;
            me->setActive(true);
            me->SetFarVisible(true);
        }

        InstanceScript* instance;
        EventMap events;
        SummonList summons;

        bool LowHp;
        bool HadMount;
        bool SkarlocArrives;
        bool LeavesInn;
        uint32 Stop;
        ObjectGuid ErozionGUID;

        void JustAppeared() override
        {
            EscortAI::JustAppeared();

            if (instance->GetBossState(DATA_EPOCH_HUNTER) == DONE)
            {
                Vanish();
                return;
            }

            // Nothing attacks him until he starts
            me->SetImmuneToNPC(true);

            // He stands at the last station which he has reached and goes on from there
            ThrallStation const& station = ThrallStations[instance->GetData(DATA_THRALL_STATION)];
            if (station.Stop == STOP_CELL)
                return;

            Stop = station.Stop;
            // The nodes take over his present pace: he runs on from the barn and walks the first steps in the inn, as without an interruption
            SetRun(Stop != STOP_INN);
            if (WaypointPath const* path = sScriptSystemMgr->GetPath(me->GetEntry()))
            {
                Position previous = station.Pos;
                for (WaypointNode const& node : path->Nodes)
                {
                    if (node.Id <= station.WaypointId)
                        continue;

                    AddWaypoint(node.Id, node.X, node.Y, node.Z, previous.GetAngle(node.X, node.Y), node.Delay);
                    previous.Relocate(node.X, node.Y, node.Z);
                }
            }

            me->SetHomePosition(station.Pos);
            me->NearTeleportTo(station.Pos);
        }

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);
            switch (action)
            {
                case GOSSIP_ACTION_INFO_DEF + 1:
                    CloseGossipMenuFor(player);
                    if (Stop != STOP_CELL)
                        break;

                    Talk(SAY_TH_START_EVENT_PART1);
                    Continue(player);
                    break;

                case GOSSIP_ACTION_INFO_DEF + 2:
                    AddGossipItemFor(player, GOSSIP_MENU_SKARLOC2, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 20);
                    SendGossipMenuFor(player, GOSSIP_ID_SKARLOC2, me->GetGUID());
                    break;

                case GOSSIP_ACTION_INFO_DEF + 20:
                    AddGossipItemFor(player, GOSSIP_MENU_SKARLOC3, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 21);
                    SendGossipMenuFor(player, GOSSIP_ID_SKARLOC3, me->GetGUID());
                    break;

                case GOSSIP_ACTION_INFO_DEF + 21:
                    CloseGossipMenuFor(player);
                    if (Stop != STOP_SKARLOC)
                        break;

                    me->SummonCreature(SKARLOC_MOUNT, 2038.81f, 270.26f, 63.20f, 5.41f, TEMPSUMMON_TIMED_DESPAWN, 12000);
                    Talk(SAY_TH_START_EVENT_PART2);
                    Continue(player);
                    break;

                case GOSSIP_ACTION_INFO_DEF + 3:
                    CloseGossipMenuFor(player);
                    if (Stop != STOP_BARN)
                        break;

                    Continue(player);
                    break;
            }
            return true;
        }

        bool GossipHello(Player* player) override
        {
            if (me->IsQuestGiver())
                player->PrepareQuestMenu(me->GetGUID());

            switch (Stop)
            {
                case STOP_CELL:
                    if (instance->GetData(DATA_BURNED_LODGES) == 5)
                        AddGossipItemFor(player, GOSSIP_MENU_START, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                    SendGossipMenuFor(player, GOSSIP_ID_START, me->GetGUID());
                    break;
                case STOP_SKARLOC:
                    if (instance->GetBossState(DATA_CAPTAIN_SKARLOC) == DONE)
                        AddGossipItemFor(player, GOSSIP_MENU_SKARLOC1, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
                    SendGossipMenuFor(player, GOSSIP_ID_SKARLOC1, me->GetGUID());
                    break;
                case STOP_BARN:
                    AddGossipItemFor(player, GOSSIP_MENU_TARREN, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 3);
                    SendGossipMenuFor(player, GOSSIP_ID_TARREN, me->GetGUID());
                    break;
                case STOP_INN:
                    SendGossipMenuFor(player, GOSSIP_ID_TARETHA, me->GetGUID());
                    break;
                default:
                    break;
            }
            return true;
        }

        void WaypointReached(uint32 waypointId, uint32 /*pathId*/) override
        {
            switch (waypointId)
            {
                case 8:
                    SetRun(false);
                    me->SummonCreature(18764, 2181.87f, 112.46f, 89.45f, 0.26f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    break;
                case 9:
                    Talk(SAY_TH_ARMORY);
                    me->SetUInt32Value(UNIT_VIRTUAL_ITEM_SLOT_ID, THRALL_WEAPON_ITEM);
                    me->SetUInt32Value(UNIT_VIRTUAL_ITEM_SLOT_ID+1, THRALL_SHIELD_ITEM);
                    break;
                case 10:
                    me->SetDisplayId(THRALL_MODEL_EQUIPPED);
                    break;
                case 11:
                    SetRun();
                    break;
                case 15:
                    me->SummonCreature(NPC_RIFLE, 2200.28f, 137.37f, 87.93f, 5.07f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_WARDEN, 2197.44f, 131.83f, 87.93f, 0.78f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2203.62f, 135.40f, 87.93f, 3.70f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2200.75f, 130.13f, 87.93f, 1.48f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    break;
                case 21:
                    me->SummonCreature(NPC_RIFLE, 2135.80f, 154.01f, 67.45f, 4.98f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_WARDEN, 2144.36f, 151.87f, 67.74f, 4.46f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2142.12f, 154.41f, 67.12f, 4.56f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2138.08f, 155.38f, 67.24f, 4.60f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    break;
                case 25:
                    me->SummonCreature(NPC_RIFLE, 2102.98f, 192.17f, 65.24f, 6.02f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_WARDEN, 2108.48f, 198.75f, 65.18f, 5.15f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2106.11f, 197.29f, 65.18f, 5.63f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_VETERAN, 2104.18f, 194.82f, 65.18f, 5.75f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    break;
                case 29:
                    // Captain Skarloc and his two guards come up to Thrall and attack after his speech
                    Talk(SAY_TH_SKARLOC_MEET);
                    SkarlocArrives = true;
                    if (Creature* skarloc = me->SummonCreature(NPC_CAPTAIN_SKARLOC, 2036.48f, 271.22f, 63.43f, 5.27f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000))
                        skarloc->GetMotionMaster()->MovePoint(0, 2063.4f, 231.0f, 64.6f);
                    if (Creature* veteran = me->SummonCreature(NPC_VETERAN, 2039.5f, 273.2f, 63.2f, 5.27f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000))
                        veteran->GetMotionMaster()->MovePoint(0, 2065.9f, 232.7f, 64.6f);
                    if (Creature* warden = me->SummonCreature(NPC_WARDEN, 2033.5f, 269.2f, 63.8f, 5.27f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 30000))
                        warden->GetMotionMaster()->MovePoint(0, 2060.9f, 229.4f, 64.6f);
                    SkarlocArrives = false;
                    events.ScheduleEvent(EVENT_SKARLOC_ATTACKS, 7900ms);
                    break;
                case 30:
                    WaitForPlayers(STOP_SKARLOC);
                    SetRun(false);
                    break;
                case 31:
                    Talk(EMOTE_TH_CALM_HORSE);
                    Talk(SAY_TH_MOUNTS_UP);
                    HadMount = true;
                    DoMount();
                    SetRun();
                    break;
                case 37:
                    //possibly regular patrollers? If so, remove this and let database handle them
                    me->SummonCreature(NPC_WATCHMAN, 2124.26f, 522.16f, 56.87f, 3.99f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_WATCHMAN, 2121.69f, 525.37f, 57.11f, 4.01f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_SENTRY, 2124.65f, 524.55f, 56.63f, 3.98f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    break;
                case 59:
                    me->SummonCreature(SKARLOC_MOUNT, 2488.64f, 625.77f, 58.26f, 4.71f, TEMPSUMMON_TIMED_DESPAWN, 10000);
                    DoUnmount();
                    HadMount = false;
                    SetRun(false);
                    break;
                case 60:
                    me->HandleEmoteCommand(EMOTE_ONESHOT_EXCLAMATION);
                    //make horsie run off
                    Talk(EMOTE_TH_STARTLE_HORSE);
                    WaitForPlayers(STOP_BARN);
                    SetRun();
                    break;
                case 64:
                    SetRun(false);
                    break;
                case 68:
                    me->SummonCreature(NPC_BARN_PROTECTOR, 2500.22f, 692.60f, 55.50f, 2.84f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_BARN_GUARDSMAN, 2500.55f, 693.64f, 55.50f, 3.14f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_BARN_GUARDSMAN, 2500.94f, 695.81f, 55.50f, 3.14f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    if (Creature* lookout = me->SummonCreature(NPC_BARN_LOOKOUT, 2500.13f, 696.55f, 55.51f, 3.38f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000))
                        lookout->AI()->Talk(SAY_BARN_LOOKOUT);
                    events.ScheduleEvent(EVENT_BARN_GUARDSMAN, 3s);
                    break;
                case 71:
                    SetRun();
                    break;
                case 72:
                    Talk(SAY_TH_BARN_END);
                    break;
                case 81:
                    SetRun(false);
                    break;
                case 82:
                    Talk(SAY_TH_CHURCH);
                    break;
                case 83:
                    me->SummonCreature(NPC_CHURCH_PROTECTOR, 2627.33f, 646.82f, 56.03f, 4.28f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_CHURCH_GUARDSMAN, 2625.32f, 649.60f, 56.03f, 4.38f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_CHURCH_GUARDSMAN, 2627.22f, 649.00f, 56.03f, 4.34f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    if (Creature* lookout = me->SummonCreature(NPC_CHURCH_LOOKOUT, 2624.14f, 648.03f, 56.03f, 4.50f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000))
                        lookout->AI()->Talk(SAY_CHURCH_LOOKOUT);
                    break;
                case 84:
                    Talk(SAY_TH_CHURCH_END);
                    SetRun();
                    break;
                case 91:
                    me->SetWalk(true);
                    SetRun(false);
                    break;
                case 93:
                    me->SummonCreature(NPC_INN_PROTECTOR, 2652.71f, 660.31f, 61.93f, 1.67f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_INN_GUARDSMAN, 2657.36f, 662.34f, 61.93f, 2.68f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    me->SummonCreature(NPC_INN_GUARDSMAN, 2656.39f, 659.77f, 61.93f, 2.61f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000);
                    if (Creature* lookout = me->SummonCreature(NPC_INN_LOOKOUT, 2648.96f, 662.59f, 61.93f, 0.79f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 5000))
                        lookout->AI()->Talk(SAY_INN_LOOKOUT);
                    break;
                case 94:
                    if (Creature* taretha = instance->GetCreature(DATA_TARETHA))
                        taretha->AI()->Talk(SAY_TA_ESCAPED, me);
                    break;
                case 95:
                    Talk(SAY_TH_MEET_TARETHA);
                    instance->SetData(DATA_THRALL_STATION, THRALL_STATION_INN);
                    WaitForPlayers(STOP_INN);
                    break;
                case 96:
                    // He stays inside until Epoch Hunter threatens Taretha, which may have happened while he was in a fight
                    Talk(SAY_TH_EPOCH_WONDER);
                    if (!LeavesInn)
                        SetEscortPaused(true);
                    break;
                case 97:
                    Talk(SAY_TH_EPOCH_KILL_TARETHA);
                    SetRun();
                    break;
                case 105:
                    // The fight against the infinite dragonflight. He leaves after the final scene
                    SetEscortPaused(true);
                    break;
                case 108:
                    //last waypoint
                    Vanish();
                    break;
            }
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_LEAVE_INN:
                    LeavesInn = true;
                    SetEscortPaused(false);
                    break;
                case ACTION_RESET_EVENT:
                    if (me->IsAlive())
                    {
                        ResetEvent();
                        me->DespawnOrUnsummon(0s, 1s);
                    }
                    break;
                case ACTION_FINAL_SCENE:
                    // He may not die anymore, the quest depends on this scene
                    me->SetImmuneToNPC(true);
                    me->RemoveAurasByType(SPELL_AURA_PERIODIC_DAMAGE);
                    if (Creature* taretha = instance->GetCreature(DATA_TARETHA))
                        if (EscortAI* tarethaAI = CAST_AI(EscortAI, taretha->AI()))
                        {
                            tarethaAI->Start(false, true, GetEventStarterGUID());
                            tarethaAI->SetDespawnAtEnd(false);
                            tarethaAI->SetDespawnAtFar(false);
                            tarethaAI->SetPauseTimer(500);
                        }

                    events.ScheduleEvent(EVENT_THRALL_TARETHA_SAFE, 12s);
                    events.ScheduleEvent(EVENT_TARETHA_NEVER_MET, 22s);
                    events.ScheduleEvent(EVENT_EROZION_APPEARS, 24s);
                    events.ScheduleEvent(EVENT_THRALL_WHO, 26s);
                    events.ScheduleEvent(EVENT_EROZION_EXPLAINS, 28s);
                    // This moment is an estimate
                    events.ScheduleEvent(EVENT_EROZION_MEMORIES, 40s);
                    events.ScheduleEvent(EVENT_EROZION_FATE, 52s);
                    events.ScheduleEvent(EVENT_TARETHA_FAREWELL, 62s);
                    // The last two moments are estimates
                    events.ScheduleEvent(EVENT_THRALL_FAREWELL, 69s);
                    events.ScheduleEvent(EVENT_THRALL_LEAVES, 73s);
                    break;
                default:
                    break;
            }
        }

        void Reset() override
        {
            LowHp = false;

            if (!HasEscortState(STATE_ESCORT_ESCORTING))
            {
                bool const equipped = instance->GetData(DATA_THRALL_STATION) != THRALL_STATION_CELL;

                DoUnmount();
                HadMount = false;
                me->SetUInt32Value(UNIT_VIRTUAL_ITEM_SLOT_ID, equipped ? THRALL_WEAPON_ITEM : 0);
                me->SetUInt32Value(UNIT_VIRTUAL_ITEM_SLOT_ID+1, equipped ? THRALL_SHIELD_ITEM : 0);
                me->SetDisplayId(equipped ? THRALL_MODEL_EQUIPPED : THRALL_MODEL_UNEQUIPPED);
            }
        }

        void EnterEvadeMode(EvadeReason why) override
        {
            EscortAI::EnterEvadeMode(why);

            if (HasEscortState(STATE_ESCORT_ESCORTING))
            {
                Reset();
                if (HadMount)
                    DoMount();
                Talk(SAY_TH_LEAVE_COMBAT);
            }
        }

        // Starts his way or goes on after a stop
        void Continue(Player* player)
        {
            bool const run = Stop != STOP_INN;
            Stop = STOP_NONE;
            if (HasEscortState(STATE_ESCORT_ESCORTING))
            {
                me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
                SetEscortPaused(false);
                return;
            }

            Start(true, run, player->GetGUID());
            SetDespawnAtEnd(false);
            SetDespawnAtFar(false);
        }

        void WaitForPlayers(uint32 stop)
        {
            Stop = stop;
            SetEscortPaused(true);
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        }

        // His attackers leave, the players can start again from his last station
        void ResetEvent()
        {
            events.Reset();
            instance->SetData(DATA_THRALL_EVENT, FAIL);

            std::vector<ObjectGuid> const attackers(summons.begin(), summons.end());
            summons.clear();
            for (ObjectGuid const& guid : attackers)
                if (Creature* attacker = ObjectAccessor::GetCreature(*me, guid))
                    if (attacker->IsAlive())
                        attacker->DespawnOrUnsummon();

            if (Creature* epochHunter = instance->GetCreature(DATA_EPOCH_HUNTER))
                epochHunter->AI()->DoAction(ACTION_RESET_EVENT);

            // He respawns in his cell, which may belong to another grid
            Position const& spawn = ThrallStations[THRALL_STATION_CELL].Pos;
            me->GetMap()->LoadGrid(spawn.GetPositionX(), spawn.GetPositionY());
        }

        void Vanish()
        {
            Stop = STOP_NONE;
            me->SetUInt32Value(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
            me->SetVisible(false);
            me->setActive(false);
        }

        void DoMount()
        {
            me->Mount(SKARLOC_MOUNT_MODEL);
            me->SetSpeedRate(MOVE_RUN, SPEED_MOUNT);
        }
        void DoUnmount()
        {
            me->Dismount();
            me->SetSpeedRate(MOVE_RUN, SPEED_RUN);
        }
        void JustEngagedWith(Unit* /*who*/) override
        {
            Talk(SAY_TH_RANDOM_AGGRO);
            if (me->IsMounted())
                DoUnmount();
        }

        void JustSummoned(Creature* summoned) override
        {
            switch (summoned->GetEntry())
            {
                case SKARLOC_MOUNT:
                    break;
                case NPC_EROZION:
                    ErozionGUID = summoned->GetGUID();
                    break;
                case NPC_BARN_GUARDSMAN:
                case NPC_BARN_PROTECTOR:
                case NPC_BARN_LOOKOUT:
                    summons.Summon(summoned);
                    break;
                default:
                    // The guards of the church are immune as long as nobody has found them
                    summons.Summon(summoned);
                    summoned->SetImmuneToAll(SkarlocArrives);
                    if (!SkarlocArrives)
                        summoned->AI()->AttackStart(me);
                    break;
            }
        }

        void SummonedCreatureDespawn(Creature* summoned) override
        {
            summons.Despawn(summoned);

            // Captain Skarloc has left without a victory of the players
            if (summoned->GetEntry() == NPC_CAPTAIN_SKARLOC && instance->GetBossState(DATA_CAPTAIN_SKARLOC) != DONE)
                DoAction(ACTION_RESET_EVENT);
        }

        void KilledUnit(Unit* /*victim*/) override
        {
            Talk(SAY_TH_RANDOM_KILL);
        }

        void JustDied(Unit* /*killer*/) override
        {
            Talk(SAY_TH_RANDOM_DIE);
            ResetEvent();
            // The time until he stands at his last station again is an estimate
            me->DespawnOrUnsummon(15s, 1s);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);
            while (uint32 eventId = events.ExecuteEvent())
                ExecuteEvent(eventId);

            EscortAI::UpdateAI(diff);

            if (!UpdateVictim())
                return;

            /// @todo add his abilities'n-crap here
            if (!LowHp && HealthBelowPct(20))
            {
                Talk(SAY_TH_RANDOM_LOW_HP);
                LowHp = true;
            }
        }

        void ExecuteEvent(uint32 eventId)
        {
            switch (eventId)
            {
                case EVENT_SKARLOC_ATTACKS:
                    for (ObjectGuid const& guid : summons)
                        if (Creature* attacker = ObjectAccessor::GetCreature(*me, guid))
                            if (attacker->IsAlive() && attacker->IsImmuneToAll())
                            {
                                attacker->SetImmuneToAll(false);
                                attacker->AI()->AttackStart(me);
                            }
                    break;
                case EVENT_BARN_GUARDSMAN:
                    for (ObjectGuid const& guid : summons)
                        if (guid.GetEntry() == NPC_BARN_GUARDSMAN)
                            if (Creature* guardsman = ObjectAccessor::GetCreature(*me, guid))
                                if (guardsman->IsAlive())
                                {
                                    guardsman->AI()->Talk(SAY_BARN_GUARDSMAN);
                                    break;
                                }
                    break;
                case EVENT_THRALL_TARETHA_SAFE:
                    Talk(SAY_TH_TARETHA_SAFE);
                    break;
                case EVENT_TARETHA_NEVER_MET:
                    if (Creature* taretha = instance->GetCreature(DATA_TARETHA))
                        taretha->AI()->Talk(SAY_TA_NEVER_MET);
                    break;
                case EVENT_EROZION_APPEARS:
                    me->SummonCreature(NPC_EROZION, 2646.47f, 680.416f, 55.38f, 4.16f, TEMPSUMMON_TIMED_DESPAWN, 120000);
                    break;
                case EVENT_THRALL_WHO:
                    Talk(SAY_TH_WHO);
                    //kill credit Creature for quest
                    for (MapReference const& ref : me->GetMap()->GetPlayers())
                        if (Player* player = ref.GetSource())
                            player->KilledMonsterCredit(NPC_ESCAPE_QUEST_TRIGGER);
                    break;
                case EVENT_EROZION_EXPLAINS:
                case EVENT_EROZION_MEMORIES:
                case EVENT_EROZION_FATE:
                    if (Creature* erozion = ObjectAccessor::GetCreature(*me, ErozionGUID))
                        erozion->AI()->Talk(eventId == EVENT_EROZION_EXPLAINS ? SAY_ER_EXPLAIN : (eventId == EVENT_EROZION_MEMORIES ? SAY_ER_MEMORIES : SAY_ER_FATE));
                    break;
                case EVENT_TARETHA_FAREWELL:
                    if (Creature* taretha = instance->GetCreature(DATA_TARETHA))
                        taretha->AI()->Talk(SAY_TA_FAREWELL);
                    break;
                case EVENT_THRALL_FAREWELL:
                    Talk(SAY_TH_EVENT_COMPLETE);
                    break;
                case EVENT_THRALL_LEAVES:
                    SetEscortPaused(false);
                    break;
                default:
                    break;
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<npc_thrall_old_hillsbradAI>(creature);
    }
};

/*######
## npc_taretha
######*/
enum Taretha
{
    GOSSIP_MENU_EPOCH1      = 7849,
    GOSSIP_MENU_EPOCH2      = 7852,

    GOSSIP_ID_EPOCH1        = 9610,                        //Thank you for helping Thrall escape, friends. Now I only hope
    GOSSIP_ID_EPOCH2        = 9613                        //Yes, friends. This man was no wizard of
};

class npc_taretha : public CreatureScript
{
public:
    npc_taretha() : CreatureScript("npc_taretha") { }

    struct npc_tarethaAI : public EscortAI
    {
        npc_tarethaAI(Creature* creature) : EscortAI(creature)
        {
            instance = creature->GetInstanceScript();
        }

        InstanceScript* instance;

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);
            if (action == GOSSIP_ACTION_INFO_DEF + 1)
            {
                AddGossipItemFor(player, GOSSIP_MENU_EPOCH2, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
                SendGossipMenuFor(player, GOSSIP_ID_EPOCH2, me->GetGUID());
            }
            if (action == GOSSIP_ACTION_INFO_DEF + 2)
            {
                CloseGossipMenuFor(player);

                if (Creature* thrall = GetWaitingThrall())
                {
                    me->SummonCreature(NPC_EPOCH_HUNTER, 2639.13f, 698.55f, 65.43f, 4.59f);
                    ENSURE_AI(npc_thrall_old_hillsbrad::npc_thrall_old_hillsbradAI, thrall->AI())->Continue(player);
                }
            }
            return true;
        }

        bool GossipHello(Player* player) override
        {
            if (GetWaitingThrall())
            {
                AddGossipItemFor(player, GOSSIP_MENU_EPOCH1, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                SendGossipMenuFor(player, GOSSIP_ID_EPOCH1, me->GetGUID());
            }
            return true;
        }

        void WaypointReached(uint32 waypointId, uint32 /*pathId*/) override
        {
            switch (waypointId)
            {
                case 6:
                    Talk(SAY_TA_FREE);
                    break;
                case 7:
                    me->HandleEmoteCommand(EMOTE_ONESHOT_CHEER);
                    break;
            }
        }

        void Reset() override { }
        void JustEngagedWith(Unit* /*who*/) override { }

        void UpdateAI(uint32 diff) override
        {
            EscortAI::UpdateAI(diff);
        }

    private:
        // Thrall waits next to her as long as Epoch Hunter has not been called
        Creature* GetWaitingThrall()
        {
            Creature* thrall = instance->GetCreature(DATA_THRALL);
            if (!thrall || !thrall->IsAlive() || ENSURE_AI(npc_thrall_old_hillsbrad::npc_thrall_old_hillsbradAI, thrall->AI())->Stop != STOP_INN)
                return nullptr;

            return thrall;
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetOldHillsbradAI<npc_tarethaAI>(creature);
    }
};
}

/*######
## AddSC
######*/

void AddSC_old_hillsbrad()
{
    using namespace EscapeFromDurnholdeKeep;
    new npc_erozion();
    new npc_thrall_old_hillsbrad();
    new npc_taretha();
}
