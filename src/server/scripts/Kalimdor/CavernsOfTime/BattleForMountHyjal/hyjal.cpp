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
SDName: Hyjal
SD%Complete: 80
SDComment:
SDCategory: Caverns of Time, Mount Hyjal
EndScriptData */

/* ContentData
npc_jaina_proudmoore
npc_thrall
npc_tyrande_whisperwind
EndContentData */

#include "ScriptMgr.h"
#include "hyjalAI.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"

namespace BattleForMountHyjal
{
using namespace BattleForMountHyjal::HyjalAI;

enum GossipIds
{
    // Lady Jaina Proudmoore
    GOSSIP_MENU_JAINA           = 7552,
    GOSSIP_OPTION_WINTERCHILL   = 0,
    GOSSIP_OPTION_ANETHERON     = 1,

    TEXT_JAINA_START            = 9168,
    TEXT_JAINA_START_ANSWER     = 9169,
    TEXT_JAINA_FIGHT            = 9170,
    TEXT_JAINA_NEXT             = 9380,
    TEXT_JAINA_NEXT_ANSWER      = 9381,
    TEXT_JAINA_RETREAT          = 9387,

    // Thrall
    GOSSIP_MENU_THRALL          = 7581,
    GOSSIP_OPTION_AZGALOR       = 0,
    GOSSIP_OPTION_KAZROGAL      = 1,

    TEXT_THRALL_START           = 9225,
    TEXT_THRALL_START_ANSWER    = 9228,
    TEXT_THRALL_FIGHT           = 9230,
    TEXT_THRALL_NEXT            = 9396,
    TEXT_THRALL_NEXT_ANSWER     = 9397,
    TEXT_THRALL_RETREAT         = 9398,

    // Both
    GOSSIP_OPTION_RETREAT       = 2,
    TEXT_NOTHING_TO_SAY         = 907,

    // Tyrande Whisperwind
    GOSSIP_MENU_TYRANDE         = 7706,
    GOSSIP_OPTION_TEAR          = 0,

    TEXT_TYRANDE                = 9410,
    TEXT_TYRANDE_TEAR           = 10675
};

#define ITEM_TEAR_OF_GODDESS        24494

#define GOSSIP_ITEM_GM1             "[GM] Toggle Debug Timers"

class npc_jaina_proudmoore : public CreatureScript
{
    public:
        npc_jaina_proudmoore() : CreatureScript("npc_jaina_proudmoore") { }

        struct npc_jaina_proudmooreAI : public hyjalAI
        {
            npc_jaina_proudmooreAI(Creature* creature) : hyjalAI(creature)
            {
                Reset();

                Spells[0].SpellId = SPELL_BLIZZARD;
                Spells[0].Cooldown = urand(15000, 35000);
                Spells[0].TargetType = TARGETTYPE_RANDOM;

                Spells[1].SpellId = SPELL_PYROBLAST;
                Spells[1].Cooldown = urand(5500, 9500);
                Spells[1].TargetType = TARGETTYPE_RANDOM;

                Spells[2].SpellId = SPELL_SUMMON_ELEMENTALS;
                Spells[2].Cooldown = urand(15000, 45000);
                Spells[2].TargetType = TARGETTYPE_SELF;
            }

            // What the raid can ask for at the moment, 0 while the event is running
            uint32 GetNextAction()
            {
                if (EventBegun)
                    return 0;

                if (GetInstanceData(DATA_RAGEWINTERCHILLEVENT) != DONE)
                    return GOSSIP_ACTION_INFO_DEF + 1;

                if (GetInstanceData(DATA_ANETHERONEVENT) != DONE)
                    return GOSSIP_ACTION_INFO_DEF + 2;

                return GOSSIP_ACTION_INFO_DEF + 3;
            }

            bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
            {
                uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
                ClearGossipMenuFor(player);

                // The menu of the player may be older than the last victory
                if (action != GOSSIP_ACTION_INFO_DEF && action != GetNextAction())
                {
                    CloseGossipMenuFor(player);
                    return true;
                }

                switch (action)
                {
                    case GOSSIP_ACTION_INFO_DEF + 1:
                        StartEvent(player);
                        SendGossipMenuFor(player, TEXT_JAINA_START_ANSWER, me->GetGUID());
                        break;
                    case GOSSIP_ACTION_INFO_DEF + 2:
                        FirstBossDead = true;
                        WaveCount = 9;
                        StartEvent(player);
                        SendGossipMenuFor(player, TEXT_JAINA_NEXT_ANSWER, me->GetGUID());
                        break;
                    case GOSSIP_ACTION_INFO_DEF + 3:
                        CloseGossipMenuFor(player);
                        Retreat();
                        break;
                    case GOSSIP_ACTION_INFO_DEF:
                        Debug = !Debug;
                        TC_LOG_DEBUG("scripts", "HyjalAI - Debug mode has been toggled");
                        break;
                }
                return true;
            }

            bool GossipHello(Player* player) override
            {
                uint32 textId = TEXT_JAINA_FIGHT;
                InitGossipMenuFor(player, GOSSIP_MENU_JAINA);
                if (!EventBegun)
                {
                    if (GetInstanceData(DATA_RAGEWINTERCHILLEVENT) != DONE)
                    {
                        textId = TEXT_JAINA_START;
                        AddGossipItemFor(player, GOSSIP_MENU_JAINA, GOSSIP_OPTION_WINTERCHILL, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                    }
                    else if (GetInstanceData(DATA_ANETHERONEVENT) != DONE)
                    {
                        textId = TEXT_JAINA_NEXT;
                        AddGossipItemFor(player, GOSSIP_MENU_JAINA, GOSSIP_OPTION_ANETHERON, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
                    }
                    else
                    {
                        textId = TEXT_JAINA_RETREAT;
                        AddGossipItemFor(player, GOSSIP_MENU_JAINA, GOSSIP_OPTION_RETREAT, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 3);
                    }
                }

                if (player->IsGameMaster())
                    AddGossipItemFor(player, GOSSIP_ICON_TRAINER, GOSSIP_ITEM_GM1, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);

                SendGossipMenuFor(player, textId, me->GetGUID());
                return true;
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHyjalAI<npc_jaina_proudmooreAI>(creature);
        }
};

class npc_thrall : public CreatureScript
{
    public:
        npc_thrall() : CreatureScript("npc_thrall") { }

        struct npc_thrallAI : public hyjalAI
        {
            npc_thrallAI(Creature* creature) : hyjalAI(creature)
            {
                Reset();

                Spells[0].SpellId = SPELL_CHAIN_LIGHTNING;
                Spells[0].Cooldown = urand(3000, 8000);
                Spells[0].TargetType = TARGETTYPE_VICTIM;

                Spells[1].SpellId = SPELL_SUMMON_DIRE_WOLF;
                Spells[1].Cooldown = urand(6000, 41000);
                Spells[1].TargetType = TARGETTYPE_RANDOM;
            }

            // What the raid can ask for at the moment, 0 while the event is running
            uint32 GetNextAction()
            {
                if (EventBegun || GetInstanceData(DATA_ANETHERONEVENT) != DONE)
                    return 0;

                if (GetInstanceData(DATA_KAZROGALEVENT) != DONE)
                    return GOSSIP_ACTION_INFO_DEF + 1;

                if (GetInstanceData(DATA_AZGALOREVENT) != DONE)
                    return GOSSIP_ACTION_INFO_DEF + 2;

                return GOSSIP_ACTION_INFO_DEF + 3;
            }

            bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
            {
                uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
                ClearGossipMenuFor(player);

                // The menu of the player may be older than the last victory
                if (action != GOSSIP_ACTION_INFO_DEF && action != GetNextAction())
                {
                    CloseGossipMenuFor(player);
                    return true;
                }

                DeSpawnVeins(); //despawn the alliance veins
                switch (action)
                {
                    case GOSSIP_ACTION_INFO_DEF + 1:
                        StartEvent(player);
                        SendGossipMenuFor(player, TEXT_THRALL_START_ANSWER, me->GetGUID());
                        break;
                    case GOSSIP_ACTION_INFO_DEF + 2:
                        FirstBossDead = true;
                        WaveCount = 9;
                        StartEvent(player);
                        SendGossipMenuFor(player, TEXT_THRALL_NEXT_ANSWER, me->GetGUID());
                        break;
                    case GOSSIP_ACTION_INFO_DEF + 3:
                        CloseGossipMenuFor(player);
                        Retreat();
                        break;
                    case GOSSIP_ACTION_INFO_DEF:
                        Debug = !Debug;
                        TC_LOG_DEBUG("scripts", "HyjalAI - Debug mode has been toggled");
                        break;
                }
                return true;
            }

            bool GossipHello(Player* player) override
            {
                uint32 textId = TEXT_THRALL_FIGHT;
                InitGossipMenuFor(player, GOSSIP_MENU_THRALL);
                if (!EventBegun)
                {
                    // Only let them start the Horde phases if Anetheron is dead (estimate).
                    if (GetInstanceData(DATA_ANETHERONEVENT) != DONE)
                        textId = TEXT_NOTHING_TO_SAY;
                    else if (GetInstanceData(DATA_KAZROGALEVENT) != DONE)
                    {
                        textId = TEXT_THRALL_START;
                        AddGossipItemFor(player, GOSSIP_MENU_THRALL, GOSSIP_OPTION_KAZROGAL, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                    }
                    else if (GetInstanceData(DATA_AZGALOREVENT) != DONE)
                    {
                        textId = TEXT_THRALL_NEXT;
                        AddGossipItemFor(player, GOSSIP_MENU_THRALL, GOSSIP_OPTION_AZGALOR, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 2);
                    }
                    else
                    {
                        textId = TEXT_THRALL_RETREAT;
                        AddGossipItemFor(player, GOSSIP_MENU_THRALL, GOSSIP_OPTION_RETREAT, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 3);
                    }
                }

                if (player->IsGameMaster())
                    AddGossipItemFor(player, GOSSIP_ICON_TRAINER, GOSSIP_ITEM_GM1, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);

                SendGossipMenuFor(player, textId, me->GetGUID());
                return true;
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHyjalAI<npc_thrallAI>(creature);
        }
};

class npc_tyrande_whisperwind : public CreatureScript
{
    public:
        npc_tyrande_whisperwind() : CreatureScript("npc_tyrande_whisperwind") { }

        struct npc_tyrande_whisperwindAI : public hyjalAI
        {
            npc_tyrande_whisperwindAI(Creature* creature) : hyjalAI(creature)
            {
                Reset();
            }

            bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
            {
                uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
                ClearGossipMenuFor(player);
                if (action == GOSSIP_ACTION_INFO_DEF)
                {
                    ItemPosCountVec dest;
                    uint8 msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_TEAR_OF_GODDESS, 1);
                    if (msg == EQUIP_ERR_OK)
                        if (Item* item = player->StoreNewItem(dest, ITEM_TEAR_OF_GODDESS, true))
                            player->SendNewItem(item, 1, true, false, true);

                    SendGossipMenuFor(player, TEXT_TYRANDE_TEAR, me->GetGUID());
                }
                return true;
            }

            bool GossipHello(Player* player) override
            {
                InitGossipMenuFor(player, GOSSIP_MENU_TYRANDE);

                // Only let them get item if Azgalor is dead.
                if (GetInstanceData(DATA_AZGALOREVENT) == DONE && !player->HasItemCount(ITEM_TEAR_OF_GODDESS))
                    AddGossipItemFor(player, GOSSIP_MENU_TYRANDE, GOSSIP_OPTION_TEAR, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
                SendGossipMenuFor(player, TEXT_TYRANDE, me->GetGUID());
                return true;
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return GetHyjalAI<npc_tyrande_whisperwindAI>(creature);
        }
};
}

void AddSC_hyjal()
{
    using namespace BattleForMountHyjal;
    new npc_jaina_proudmoore();
    new npc_thrall();
    new npc_tyrande_whisperwind();
}
