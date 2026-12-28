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
SDName: Zulfarrak
SD%Complete: 50
SDComment: Consider it temporary, no instance script made for this instance yet.
SDCategory: Zul'Farrak
EndScriptData */

/* ContentData
npc_sergeant_bly
npc_weegli_blastfuse
EndContentData */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "zulfarrak.h"

namespace Zulfarrak
{
/*######
## npc_sergeant_bly
######*/

enum blySays
{
    SAY_1 = 0,
    SAY_2 = 1
};

enum blySpells
{
    SPELL_SHIELD_BASH          = 11972,
    SPELL_REVENGE              = 12170
};

enum blyGossip
{
    GOSSIP_MENU_BLY             = 941,
    GOSSIP_OPTION_BLY_ROD       = 0,    // Hey Bly!  Bilgewizzle wants his divino-matic rod back!
    GOSSIP_OPTION_BLY_FIGHT     = 1,    // That's it!  I'm tired of helping you out. ...

    QUEST_DIVINO_MATIC_ROD      = 2768
};

class npc_sergeant_bly : public CreatureScript
{
public:
    npc_sergeant_bly() : CreatureScript("npc_sergeant_bly") { }

    struct npc_sergeant_blyAI : public ScriptedAI
    {
        npc_sergeant_blyAI(Creature* creature) : ScriptedAI(creature)
        {
            Initialize();
            instance = creature->GetInstanceScript();
            postGossipStep = 0;
            Text_Timer = 0;
            betrayed = false;
        }

        void Initialize()
        {
            ShieldBash_Timer = 5000;
            Revenge_Timer = 8000;
        }

        InstanceScript* instance;

        uint32 postGossipStep;
        uint32 Text_Timer;
        uint32 ShieldBash_Timer;
        uint32 Revenge_Timer;                                   //this is wrong, spell should never be used unless me->GetVictim() dodge, parry or block attack. Trinity support required.
        bool betrayed;
        ObjectGuid PlayerGUID;

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);
            if (action == GOSSIP_ACTION_INFO_DEF + 1 && !postGossipStep)
            {
                CloseGossipMenuFor(player);
                PlayerGUID = player->GetGUID();
                DoAction(0);
            }
            return true;
        }

        bool GossipHello(Player* player) override
        {
            if (instance->GetData(EVENT_PYRAMID) == PYRAMID_KILLED_ALL_TROLLS)
            {
                if (!postGossipStep)
                {
                    if (player->GetQuestStatus(QUEST_DIVINO_MATIC_ROD) == QUEST_STATUS_INCOMPLETE)
                        AddGossipItemFor(player, GOSSIP_MENU_BLY, GOSSIP_OPTION_BLY_ROD, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                    AddGossipItemFor(player, GOSSIP_MENU_BLY, GOSSIP_OPTION_BLY_FIGHT, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                }
                SendGossipMenuFor(player, 1517, me->GetGUID());
            }
            else
                if (instance->GetData(EVENT_PYRAMID) == PYRAMID_NOT_STARTED)
                    SendGossipMenuFor(player, 1515, me->GetGUID());
                else
                    SendGossipMenuFor(player, 1516, me->GetGUID());
            return true;
        }

        void Reset() override
        {
            Initialize();
        }

        void JustAppeared() override
        {
            postGossipStep = 0;
            betrayed = false;
            ScriptedAI::JustAppeared();
        }

        // The band fights together when it has turned on the players
        void JustEngagedWith(Unit* who) override
        {
            if (!betrayed)
                return;

            for (uint32 entry : { ENTRY_RAVEN, ENTRY_ORO, ENTRY_MURTA })
                if (Creature* crew = ObjectAccessor::GetCreature(*me, instance->GetGuidData(entry)))
                    if (crew->IsAlive() && !crew->IsInCombat())
                        crew->AI()->AttackStart(who);
        }

        void UpdateAI(uint32 diff) override
        {
            if (postGossipStep>0 && postGossipStep<3)
            {
                if (Text_Timer<diff)
                {
                    switch (postGossipStep)
                    {
                        case 1:
                            Talk(SAY_1);
                            Text_Timer = 5000;
                            break;
                        case 2:
                        {
                            Talk(SAY_2);
                            //weegli doesn't fight - he goes & blows up the door
                            if (Creature* pWeegli = ObjectAccessor::GetCreature(*me, instance->GetGuidData(ENTRY_WEEGLI)))
                                pWeegli->AI()->DoAction(0);

                            betrayed = true;
                            me->SetFaction(FACTION_MONSTER);
                            switchFactionIfAlive(ENTRY_RAVEN);
                            switchFactionIfAlive(ENTRY_ORO);
                            switchFactionIfAlive(ENTRY_MURTA);

                            Player* target = ObjectAccessor::GetPlayer(*me, PlayerGUID);
                            if (!target || !target->IsAlive())
                                target = me->SelectNearestPlayer(60.0f);
                            if (target)
                                AttackStart(target);
                            break;
                        }
                    }
                    postGossipStep++;
                }
                else Text_Timer -= diff;
            }

            if (!UpdateVictim())
                return;

            if (ShieldBash_Timer <= diff)
            {
                DoCastVictim(SPELL_SHIELD_BASH);
                ShieldBash_Timer = 15000;
            }
            else
                ShieldBash_Timer -= diff;

            if (Revenge_Timer <= diff)
            {
                DoCastVictim(SPELL_REVENGE);
                Revenge_Timer = 10000;
            }
            else
                Revenge_Timer -= diff;

            DoMeleeAttackIfReady();
        }

        void DoAction(int32 /*param*/) override
        {
            postGossipStep=1;
            Text_Timer = 0;
        }

        void switchFactionIfAlive(uint32 entry)
        {
           if (Creature* crew = ObjectAccessor::GetCreature(*me, instance->GetGuidData(entry)))
               if (crew->IsAlive())
                   crew->SetFaction(FACTION_MONSTER);
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetZulFarrakAI<npc_sergeant_blyAI>(creature);
    }
};

/*######
+## go_troll_cage
+######*/

class go_troll_cage : public GameObjectScript
{
public:
    go_troll_cage() : GameObjectScript("go_troll_cage") { }

    struct go_troll_cageAI : public GameObjectAI
    {
        go_troll_cageAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

        InstanceScript* instance;

        bool GossipHello(Player* /*player*/) override
        {
            // The first cage frees all of them, another one would start the event over again
            if (instance->GetData(EVENT_PYRAMID) != PYRAMID_NOT_STARTED)
                return false;

            // Bly and his band go to the top of the stairs
            instance->SetData(EVENT_PYRAMID, PYRAMID_CAGES_OPEN);
            return false;
        }
    };

    GameObjectAI* GetAI(GameObject* go) const override
    {
        return GetZulFarrakAI<go_troll_cageAI>(go);
    }
};

/*######
## npc_weegli_blastfuse
######*/

enum weegliSpells
{
    SPELL_BOMB                  = 8858,
    SPELL_GOBLIN_LAND_MINE      = 21688,
    SPELL_SHOOT                 = 6660,
    SPELL_WEEGLIS_BARREL        = 10772
};

enum weegliSays
{
    SAY_WEEGLI_OHNO             = 0,
    SAY_WEEGLI_OK_I_GO          = 1,
    SAY_WEEGLI_OUT_OF_HERE      = 2
};

enum weegliGossip
{
    GOSSIP_MENU_WEEGLI          = 940,
    GOSSIP_OPTION_WEEGLI_DOOR   = 0     // Will you blow up that door now?
};

Position const WeegliStairPosition = { 1890.0f, 1263.0f, 41.52f };
Position const WeegliDoorPosition  = { 1858.57f, 1146.35f, 14.745f };

class npc_weegli_blastfuse : public CreatureScript
{
public:
    npc_weegli_blastfuse() : CreatureScript("npc_weegli_blastfuse") { }

    struct npc_weegli_blastfuseAI : public ScriptedAI
    {
        npc_weegli_blastfuseAI(Creature* creature) : ScriptedAI(creature)
        {
            instance = creature->GetInstanceScript();
            destroyingDoor=false;
            Bomb_Timer = 10000;
            LandMine_Timer = 30000;
        }

        uint32 Bomb_Timer;
        uint32 LandMine_Timer;
        bool destroyingDoor;
        InstanceScript* instance;

        bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
        {
            uint32 const action = player->PlayerTalkClass->GetGossipOptionAction(gossipListId);
            ClearGossipMenuFor(player);
            if (action == GOSSIP_ACTION_INFO_DEF + 1)
            {
                CloseGossipMenuFor(player);
                //here we make him run to door, set the charge and run away off to nowhere
                DestroyDoor(SAY_WEEGLI_OK_I_GO);
            }
            return true;
        }

        bool GossipHello(Player* player) override
        {
            if (InstanceScript* instance = me->GetInstanceScript())
            {
                switch (instance->GetData(EVENT_PYRAMID))
                {
                    case PYRAMID_KILLED_ALL_TROLLS:
                        if (!destroyingDoor && instance->GetData(EVENT_END_DOOR) != DONE)
                            AddGossipItemFor(player, GOSSIP_MENU_WEEGLI, GOSSIP_OPTION_WEEGLI_DOOR, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF + 1);
                        SendGossipMenuFor(player, 1514, me->GetGUID());  //if event can proceed to end
                        break;
                    case PYRAMID_NOT_STARTED:
                        SendGossipMenuFor(player, 1511, me->GetGUID());  //if event not started
                        break;
                    default:
                        SendGossipMenuFor(player, 1513, me->GetGUID());  //if event are in progress
                }
                return true;
            }
            return false;
        }

        void Reset() override
        {
            /*instance->SetData(0, NOT_STARTED);*/
        }

        void AttackStart(Unit* victim) override
        {
            AttackStartCaster(victim, 10);//keep back & toss bombs/shoot
        }

        void JustDied(Unit* /*killer*/) override
        {
            /*instance->SetData(0, DONE);*/
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            if (Bomb_Timer < diff)
            {
                DoCastVictim(SPELL_BOMB);
                Bomb_Timer = 10000;
            }
            else
                Bomb_Timer -= diff;

            if (me->isAttackReady() && !me->IsWithinMeleeRange(me->GetVictim()))
            {
                DoCastVictim(SPELL_SHOOT);
                me->SetSheath(SHEATH_STATE_RANGED);
            }
            else
            {
                me->SetSheath(SHEATH_STATE_MELEE);
                DoMeleeAttackIfReady();
            }
        }

        void MovementInform(uint32 type, uint32 /*id*/) override
        {
            // Only his own walks count, not a chase or a knockback
            if (type == POINT_MOTION_TYPE)
                PostReached();
        }

        void JustReachedHome() override
        {
            PostReached();
        }

        void PostReached()
        {
            // The instance script sends him on when a fight has stopped him on the way
            if (instance->GetData(EVENT_PYRAMID) == PYRAMID_CAGES_OPEN)
            {
                if (me->GetExactDist(WeegliStairPosition) > 5.0f)
                    return;

                instance->SetData(EVENT_PYRAMID, PYRAMID_ARRIVED_AT_STAIR);
                Talk(SAY_WEEGLI_OHNO);
            }
            else if (destroyingDoor && me->GetExactDist(WeegliDoorPosition) <= 5.0f)
            {
                instance->SetData(EVENT_END_DOOR, DONE);
                /// @todo leave the area...
                me->DespawnOrUnsummon();
            }
        }

        // Sergeant Bly turns on the players
        void DoAction(int32 /*param*/) override
        {
            if (destroyingDoor)
                return;

            me->SetWalk(false);
            DestroyDoor(SAY_WEEGLI_OUT_OF_HERE);
        }

        void DestroyDoor(uint8 text)
        {
            if (!me->IsAlive() || destroyingDoor)
                return;

            destroyingDoor = true;
            me->SetFaction(FACTION_FRIENDLY);
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
            Talk(text);
            instance->SetData(EVENT_END_DOOR, IN_PROGRESS);
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetZulFarrakAI<npc_weegli_blastfuseAI>(creature);
    }
};

/*######
## go_shallow_grave
######*/

enum ShallowGrave
{
    NPC_ZOMBIE          = 7286,
    NPC_DEAD_HERO       = 7276,
    CHANCE_ZOMBIE       = 65,
    CHANCE_DEAD_HERO    = 10
};

class go_shallow_grave : public GameObjectScript
{
    public:
        go_shallow_grave() : GameObjectScript("go_shallow_grave") { }

        struct go_shallow_graveAI : public GameObjectAI
        {
            go_shallow_graveAI(GameObject* go) : GameObjectAI(go) { }

            bool GossipHello(Player* /*player*/) override
            {
                // randomly summon a zombie or dead hero the first time a grave is used
                if (me->GetUseCount() == 0)
                {
                    uint32 randomchance = urand(0, 100);
                    if (randomchance < CHANCE_ZOMBIE)
                        me->SummonCreature(NPC_ZOMBIE, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30000);
                    else
                        if ((randomchance - CHANCE_ZOMBIE) < CHANCE_DEAD_HERO)
                            me->SummonCreature(NPC_DEAD_HERO, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30000);
                }
                me->AddUse();
                return false;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetZulFarrakAI<go_shallow_graveAI>(go);
        }
};

/*######
## at_zumrah
######*/

enum zumrahConsts
{
    ZUMRAH_ID = 7271,
    ZUMRAH_HOSTILE_FACTION = 37
};

class at_zumrah : public AreaTriggerScript
{
public:
    at_zumrah() : AreaTriggerScript("at_zumrah") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*at*/) override
    {
        Creature* pZumrah = player->FindNearestCreature(ZUMRAH_ID, 30.0f);

        if (!pZumrah)
            return false;

        pZumrah->SetFaction(ZUMRAH_HOSTILE_FACTION);
        return true;
    }

};
}

void AddSC_zulfarrak()
{
    using namespace Zulfarrak;
    new npc_sergeant_bly();
    new npc_weegli_blastfuse();
    new go_shallow_grave();
    new at_zumrah();
    new go_troll_cage();
}
