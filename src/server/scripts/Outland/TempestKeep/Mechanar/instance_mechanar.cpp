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
#include "CreatureAI.h"
#include "GossipDef.h"
#include "InstanceScript.h"
#include "Map.h"
#include "mechanar.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "QuestDef.h"
#include "TemporarySummon.h"
#include <algorithm>
#include <sstream>

namespace Mechanar
{
static DoorData const doorData[] =
{
    { GO_DOOR_MOARG_1,          DATA_GATEWATCHER_IRON_HAND,     DOOR_TYPE_PASSAGE },
    { GO_DOOR_MOARG_2,          DATA_GATEWATCHER_GYROKILL,      DOOR_TYPE_PASSAGE },
    { GO_DOOR_NETHERMANCER,     DATA_NETHERMANCER_SEPRETHREA,   DOOR_TYPE_ROOM    },
    { 0,                        0,                              DOOR_TYPE_ROOM    }
};

struct GauntletMember
{
    uint8 Wave;
    uint32 Entry;
    Position Pos;
};

// Six waves wait on the way from the hall of Sepethrea to Pathaleon. The places are measured in films, the distances inside a wave are estimates
GauntletMember const GauntletMembers[] =
{
    { 0, NPC_SUNSEEKER_ASTROMAGE,     { 246.0f, -18.0f, 26.3f, 0.0f } },
    { 0, NPC_SUNSEEKER_ASTROMAGE,     { 246.0f, -26.0f, 26.3f, 0.0f } },
    { 0, NPC_BLOODWARDER_PHYSICIAN,   { 246.0f, -22.0f, 26.3f, 0.0f } },
    { 0, NPC_BLOODWARDER_CENTURION,   { 250.0f, -22.0f, 26.3f, 0.0f } },
    { 1, NPC_TEMPEST_FORGE_DESTROYER, { 237.0f, -22.0f, 26.3f, 0.0f } },
    { 2, NPC_SUNSEEKER_ENGINEER,      { 206.0f, -18.0f, 24.9f, 0.0f } },
    { 2, NPC_SUNSEEKER_ENGINEER,      { 206.0f, -26.0f, 24.9f, 0.0f } },
    { 2, NPC_BLOODWARDER_PHYSICIAN,   { 205.0f, -22.0f, 24.9f, 0.0f } },
    { 3, NPC_SUNSEEKER_ASTROMAGE,     { 134.0f,  36.0f, 24.9f, 4.71f } },
    { 3, NPC_BLOODWARDER_PHYSICIAN,   { 138.0f,  38.0f, 24.9f, 4.71f } },
    { 3, NPC_SUNSEEKER_ENGINEER,      { 142.0f,  36.0f, 24.9f, 4.71f } },
    { 4, NPC_TEMPEST_FORGE_DESTROYER, { 138.0f,  60.0f, 24.9f, 4.71f } },
    { 5, NPC_SUNSEEKER_ASTROMAGE,     { 135.0f,  88.0f, 26.4f, 4.71f } },
    { 5, NPC_BLOODWARDER_PHYSICIAN,   { 141.0f,  88.0f, 26.4f, 4.71f } },
    { 5, NPC_SUNSEEKER_ENGINEER,      { 135.0f,  84.0f, 25.9f, 4.71f } },
    { 5, NPC_SUNSEEKER_NETHERBINDER,  { 141.0f,  84.0f, 25.9f, 4.71f } }
};

uint8 constexpr GauntletSize = uint8(std::size(GauntletMembers));
uint8 constexpr GauntletWaveAtTurn = 3; // the first wave behind the turn of the bridge

class instance_mechanar : public InstanceMapScript
{
    public:
        instance_mechanar(): InstanceMapScript(MechanarScriptName, 554) { }

        struct instance_mechanar_InstanceMapScript : public InstanceScript
        {
            instance_mechanar_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);
            }

            void OnCreatureRemove(Creature* creature) override
            {
                InstanceScript::OnCreatureRemove(creature);
                GauntletGUIDs.erase(creature->GetGUID());
            }

            void OnUnitDeath(Unit* unit) override
            {
                auto itr = GauntletGUIDs.find(unit->GetGUID());
                if (itr == GauntletGUIDs.end())
                    return;

                // Nobody of them comes twice, also not after a wipe or a restart
                GauntletKilled |= 1 << itr->second;
                GauntletGUIDs.erase(itr);
                SaveToDB();

                if (GauntletGUIDs.empty())
                {
                    WaveFinished = true;
                    GauntletTimer = urand(1000, 3000);
                }
            }

            void Update(uint32 diff) override
            {
                if (GetBossState(DATA_PATHALEON_THE_CALCULATOR) == DONE || GetBossState(DATA_PATHALEON_THE_CALCULATOR) == IN_PROGRESS)
                    return;

                if (GauntletTimer > diff)
                {
                    GauntletTimer -= diff;
                    return;
                }
                GauntletTimer = 1000;

                std::vector<Player*> const players = GetLivingPlayersUpstairs();
                if (!GauntletGUIDs.empty())
                {
                    if (players.empty())
                        DespawnWave();
                    return;
                }

                uint8 member = 0;
                while (member < GauntletSize && GauntletKilled & (1 << member))
                    ++member;

                if (member == GauntletSize || GetBossState(DATA_NETHERMANCER_SEPRETHREA) == IN_PROGRESS)
                    return;

                // The next wave comes on its own as long as somebody is there, but the fourth one waits until the group walks on
                uint8 const wave = GauntletMembers[member].Wave;
                bool const comesAlone = WaveFinished && wave != GauntletWaveAtTurn;
                WaveFinished = false;
                if (std::any_of(players.begin(), players.end(), [wave, comesAlone](Player const* player)
                {
                    float const x = player->GetPositionX();
                    float const y = player->GetPositionY();
                    if (comesAlone || (x < 150.0f && y > 5.0f))
                        return true;
                    return wave < GauntletWaveAtTurn && x < 265.0f && (y < 0.0f || x < 180.0f);
                }))
                    SummonWave(wave, players);
            }

            std::vector<Player*> GetLivingPlayersUpstairs() const
            {
                std::vector<Player*> players;
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        if (player->IsAlive() && !player->IsGameMaster() && player->GetPositionZ() > 20.0f)
                            players.push_back(player);

                return players;
            }

            void SummonWave(uint8 wave, std::vector<Player*> const& players)
            {
                for (uint8 i = 0; i < GauntletSize; ++i)
                {
                    if (GauntletMembers[i].Wave != wave || GauntletKilled & (1 << i))
                        continue;

                    Creature* summon = instance->SummonCreature(GauntletMembers[i].Entry, GauntletMembers[i].Pos);
                    if (!summon)
                        continue;

                    GauntletGUIDs[summon->GetGUID()] = i;
                    summon->CastSpell(summon, SPELL_TELEPORT_VISUAL, true);

                    // Who waits far behind stays out of the fight, but a group that has run past cannot leave a whole wave behind
                    bool const isAnyoneNear = std::any_of(players.begin(), players.end(), [summon](Player const* player) { return summon->IsWithinDistInMap(player, 100.0f); });
                    for (Player* player : players)
                        if (!isAnyoneNear || summon->IsWithinDistInMap(player, 100.0f))
                            summon->EngageWithTarget(player);
                }
            }

            void DespawnWave()
            {
                std::unordered_map<ObjectGuid, uint8> const guids = std::move(GauntletGUIDs);
                GauntletGUIDs.clear();
                for (auto const& pair : guids)
                    if (Creature* creature = instance->GetCreature(pair.first))
                        creature->DespawnOrUnsummon();
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                data << GauntletKilled;
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                uint32 killed = 0;
                if (data >> killed)
                    GauntletKilled = killed;
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                if (state == DONE)
                {
                    switch (type)
                    {
                        case DATA_GATEWATCHER_GYROKILL:
                        case DATA_GATEWATCHER_IRON_HAND:
                            OfferQuest(QUEST_LOST_TREASURE);
                            break;
                        case DATA_MECHANOLORD_CAPACITUS:
                            OfferQuest(QUEST_THE_CALCULATOR);
                            break;
                        default:
                            break;
                    }
                }

                return true;
            }

            void OfferQuest(uint32 questId) const
            {
                Quest const* quest = sObjectMgr->GetQuestTemplate(questId);
                if (!quest)
                    return;

                for (MapReference const& ref : instance->GetPlayers())
                {
                    Player* player = ref.GetSource();
                    if (!player || !player->CanTakeQuest(quest, false) || !player->CanAddQuest(quest, false))
                        continue;

                    player->AddQuestAndCheckCompletion(quest, nullptr);
                    player->SetPopupQuestId(0);
                    player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, player->GetGUID(), true, true);
                }
            }

        protected:
            std::unordered_map<ObjectGuid, uint8> GauntletGUIDs;
            uint32 GauntletKilled = 0;
            uint32 GauntletTimer = 1000;
            bool WaveFinished = false;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_mechanar_InstanceMapScript(map);
        }
};
}

void AddSC_instance_mechanar()
{
    using namespace Mechanar;
    new instance_mechanar();
}
