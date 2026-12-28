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
SDName: Sunken_Temple
SD%Complete: 100
SDComment: Area Trigger + Puzzle event support
SDCategory: Sunken Temple
EndScriptData */

/* ContentData
at_malfurion_Stormrage_trigger
EndContentData */

#include "ScriptMgr.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "sunken_temple.h"

namespace SunkenTemple
{
/*#####
# at_malfurion_Stormrage_trigger
#####*/

enum MalfurionMisc
{
    NPC_MALFURION_STORMRAGE           = 15362,
    QUEST_ERANIKUS_TYRANT_OF_DREAMS   = 8733,
    QUEST_THE_CHARGE_OF_DRAGONFLIGHTS = 8555,
};

class at_malfurion_stormrage : public AreaTriggerScript
{
    public:
        at_malfurion_stormrage() : AreaTriggerScript("at_malfurion_stormrage") { }

        bool OnTrigger(Player* player, AreaTriggerEntry const* /*at*/) override
        {
            if (player->GetInstanceScript() && !player->FindNearestCreature(NPC_MALFURION_STORMRAGE, 15.0f) &&
                player->GetQuestStatus(QUEST_THE_CHARGE_OF_DRAGONFLIGHTS) == QUEST_STATUS_REWARDED && player->GetQuestStatus(QUEST_ERANIKUS_TYRANT_OF_DREAMS) != QUEST_STATUS_REWARDED)
                player->SummonCreature(NPC_MALFURION_STORMRAGE, player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), -1.52f, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 100000);
            return false;
        }
};

/*#####
# go_atalai_statue
#####*/

class go_atalai_statue : public GameObjectScript
{
    public:
        go_atalai_statue() : GameObjectScript("go_atalai_statue") { }

        struct go_atalai_statueAI : public GameObjectAI
        {
            go_atalai_statueAI(GameObject* go) : GameObjectAI(go), instance(go->GetInstanceScript()) { }

            InstanceScript* instance;

            bool GossipHello(Player* /*player*/) override
            {
                instance->SetData(EVENT_STATE, me->GetEntry());
                return false;
            }
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetSunkenTempleAI<go_atalai_statueAI>(go);
        }
};

/*#####
# go_shrine_of_the_soulflayer
#####*/

enum ShrineMisc
{
    ITEM_EGG_OF_HAKKAR                = 10465,
    SPELL_AWAKEN_THE_SOULFLAYER       = 12346
};

// a player who carries the Egg of Hakkar calls the Avatar with a click on the shrine
class go_shrine_of_the_soulflayer : public GameObjectScript
{
    public:
        go_shrine_of_the_soulflayer() : GameObjectScript("go_shrine_of_the_soulflayer") { }

        struct go_shrine_of_the_soulflayerAI : public GameObjectAI
        {
            go_shrine_of_the_soulflayerAI(GameObject* go) : GameObjectAI(go), _instance(go->GetInstanceScript()) { }

            void OnLootStateChanged(uint32 state, Unit* unit) override
            {
                Player* player = unit ? unit->ToPlayer() : nullptr;
                if (state != GO_ACTIVATED || !player || !player->HasItemCount(ITEM_EGG_OF_HAKKAR))
                    return;

                if (_instance->GetData(DATA_AVATAR) == NOT_STARTED)
                    player->CastSpell(player, SPELL_AWAKEN_THE_SOULFLAYER, true);
            }

        private:
            InstanceScript* _instance;
        };

        GameObjectAI* GetAI(GameObject* go) const override
        {
            return GetSunkenTempleAI<go_shrine_of_the_soulflayerAI>(go);
        }
};

// 12346 - Awaken the Soulflayer (Egg of Hakkar, Yeh'kinya's Scroll and the shrine)
// Only one Avatar at a time and none after his death, the items can be used without limit
class spell_awaken_the_soulflayer : public SpellScript
{
    SpellCastResult CheckAvatar()
    {
        InstanceScript* instance = GetCaster()->GetInstanceScript();
        if (GetCaster()->GetMapId() == 109 && instance && instance->GetData(DATA_AVATAR) != NOT_STARTED)
            return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_awaken_the_soulflayer::CheckAvatar);
    }
};
}

void AddSC_sunken_temple()
{
    using namespace SunkenTemple;
    new at_malfurion_stormrage();
    new go_atalai_statue();
    new go_shrine_of_the_soulflayer();
    RegisterSpellScript(spell_awaken_the_soulflayer);
}
