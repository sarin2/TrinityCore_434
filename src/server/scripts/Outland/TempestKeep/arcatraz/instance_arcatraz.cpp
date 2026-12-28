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
#include "arcatraz.h"
#include "Creature.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"

namespace Arcatraz
{
// Mellichar stands in the middle of the prison
Position const PrisonCenter = { 445.803f, -169.007f, 43.6442f };
float constexpr PrisonRadius = 100.0f; // Estimate, it reaches to the last guards before the prison

DoorData const doorData[] =
{
    { GO_CONTAINMENT_CORE_SECURITY_FIELD_ALPHA, DATA_SOCCOTHRATES,  DOOR_TYPE_PASSAGE },
    { GO_CONTAINMENT_CORE_SECURITY_FIELD_BETA,  DATA_DALLIAH,       DOOR_TYPE_PASSAGE },
    { 0,                                        0,                  DOOR_TYPE_ROOM } // END
};

class instance_arcatraz : public InstanceMapScript
{
    public:
        instance_arcatraz() : InstanceMapScript(ArcatrazScriptName, 552) { }

        struct instance_arcatraz_InstanceMapScript : public InstanceScript
        {
            instance_arcatraz_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);

                ConversationState = NOT_STARTED;
                PrisonCheckTimer = 2000;

                memset(StasisPodStates, NOT_STARTED, 5 * sizeof(uint8));
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                switch (creature->GetEntry())
                {
                    case NPC_DALLIAH:
                        DalliahGUID = creature->GetGUID();
                        break;
                    case NPC_SOCCOTHRATES:
                        SoccothratesGUID = creature->GetGUID();
                        break;
                    case NPC_MELLICHAR:
                        MellicharGUID = creature->GetGUID();
                        break;
                    case NPC_MILLHOUSE:
                        MillhouseGUID = creature->GetGUID();
                        PrisonerGUIDs.insert(creature->GetGUID());
                        break;
                    case NPC_BLAZING_TRICKSTER:
                    case NPC_PHASE_HUNTER:
                    case NPC_AKKIRIS_LIGHTNING_WAKER:
                    case NPC_SULFURON_MAGMA_THROWER:
                    case NPC_TWILIGHT_DRAKONAAR:
                    case NPC_BLACKWING_DRAKONAAR:
                        PrisonerGUIDs.insert(creature->GetGUID());
                        // The prisoners come again after a wipe, but each of them pays only once
                        if (KilledPrisoners.count(creature->GetEntry()))
                        {
                            creature->SetLootMode(0);
                            creature->SetDisableReputationGain(true);
                        }
                        break;
                    case NPC_HARBINGER_SKYRISS:
                    case NPC_HARBINGER_SKYRISS_66:
                    case NPC_HARBINGER_SKYRISS_33:
                        PrisonerGUIDs.insert(creature->GetGUID());
                        break;
                    default:
                        break;
                }
            }

            void OnUnitDeath(Unit* unit) override
            {
                switch (unit->GetEntry())
                {
                    case NPC_BLAZING_TRICKSTER:
                    case NPC_PHASE_HUNTER:
                    case NPC_AKKIRIS_LIGHTNING_WAKER:
                    case NPC_SULFURON_MAGMA_THROWER:
                    case NPC_TWILIGHT_DRAKONAAR:
                    case NPC_BLACKWING_DRAKONAAR:
                        KilledPrisoners.insert(unit->GetEntry());
                        break;
                    default:
                        break;
                }
            }

            void OnGameObjectCreate(GameObject* go) override
            {
                InstanceScript::OnGameObjectCreate(go);

                switch (go->GetEntry())
                {
                    case GO_STASIS_POD_ALPHA:
                        StasisPodGUIDs[0] = go->GetGUID();
                        break;
                    case GO_STASIS_POD_BETA:
                        StasisPodGUIDs[1] = go->GetGUID();
                        break;
                    case GO_STASIS_POD_DELTA:
                        StasisPodGUIDs[2] = go->GetGUID();
                        break;
                    case GO_STASIS_POD_GAMMA:
                        StasisPodGUIDs[3] = go->GetGUID();
                        break;
                    case GO_STASIS_POD_OMEGA:
                        StasisPodGUIDs[4] = go->GetGUID();
                        break;
                    case GO_WARDENS_SHIELD:
                        WardensShieldGUID = go->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            void Update(uint32 diff) override
            {
                switch (GetBossState(DATA_HARBINGER_SKYRISS))
                {
                    case FAIL:
                        ResetPrison();
                        break;
                    case IN_PROGRESS:
                        if (PrisonCheckTimer <= diff)
                        {
                            PrisonCheckTimer = 2000;
                            if (!IsAnyoneAliveInPrison())
                                SetBossState(DATA_HARBINGER_SKYRISS, FAIL);
                        }
                        else
                            PrisonCheckTimer -= diff;
                        break;
                    default:
                        break;
                }
            }

            bool IsAnyoneAliveInPrison() const
            {
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        if (player->IsAlive() && !player->IsGameMaster() && player->IsInDist(&PrisonCenter, PrisonRadius))
                            return true;

                return false;
            }

            // Mellichar and his prisoners vanish, a minute later everything can start again
            void ResetPrison()
            {
                for (ObjectGuid const& guid : PrisonerGUIDs)
                    if (Creature* prisoner = instance->GetCreature(guid))
                        prisoner->DespawnOrUnsummon();
                PrisonerGUIDs.clear();

                for (uint32 type = DATA_WARDEN_1; type <= DATA_WARDEN_5; ++type)
                    SetData(type, NOT_STARTED);
                HandleGameObject(WardensShieldGUID, true);

                if (Creature* mellichar = instance->GetCreature(MellicharGUID))
                    mellichar->DespawnOrUnsummon(0, 60s);

                SetBossState(DATA_HARBINGER_SKYRISS, NOT_STARTED);
            }

            void SetData(uint32 type, uint32 data) override
            {
                switch (type)
                {
                    case DATA_WARDEN_1:
                    case DATA_WARDEN_2:
                    case DATA_WARDEN_3:
                    case DATA_WARDEN_4:
                    case DATA_WARDEN_5:
                        if (data == IN_PROGRESS || data == NOT_STARTED)
                            HandleGameObject(StasisPodGUIDs[type - DATA_WARDEN_1], data == IN_PROGRESS);
                        StasisPodStates[type - DATA_WARDEN_1] = uint8(data);
                        break;
                    case DATA_CONVERSATION:
                        ConversationState = uint8(data);
                        break;
                    default:
                        break;
                }
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_WARDEN_1:
                    case DATA_WARDEN_2:
                    case DATA_WARDEN_3:
                    case DATA_WARDEN_4:
                    case DATA_WARDEN_5:
                        return StasisPodStates[type - DATA_WARDEN_1];
                    case DATA_CONVERSATION:
                        return ConversationState;
                    default:
                        break;
                }
                return 0;
            }

            ObjectGuid GetGuidData(uint32 data) const override
            {
                switch (data)
                {
                    case DATA_DALLIAH:
                        return DalliahGUID;
                    case DATA_SOCCOTHRATES:
                        return SoccothratesGUID;
                    case DATA_MELLICHAR:
                        return MellicharGUID;
                    case DATA_WARDENS_SHIELD:
                        return WardensShieldGUID;
                    default:
                        break;
                }
                return ObjectGuid::Empty;
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_HARBINGER_SKYRISS:
                        if (state == DONE)
                        {
                            if (!instance->IsHeroic())
                                break;

                            if (Creature* millhouse = instance->GetCreature(MillhouseGUID))
                                if (millhouse->IsAlive())
                                    DoCastSpellOnPlayers(SPELL_QID_10886);
                        }
                        break;
                    default:
                        break;
                }
                return true;
            }

        protected:
            ObjectGuid DalliahGUID;
            ObjectGuid SoccothratesGUID;
            ObjectGuid StasisPodGUIDs[5];
            ObjectGuid MellicharGUID;
            ObjectGuid WardensShieldGUID;
            ObjectGuid MillhouseGUID;

            GuidSet PrisonerGUIDs;
            std::unordered_set<uint32> KilledPrisoners;

            uint8 ConversationState;
            uint8 StasisPodStates[5];
            uint32 PrisonCheckTimer;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_arcatraz_InstanceMapScript(map);
        }
};
}

void AddSC_instance_arcatraz()
{
    using namespace Arcatraz;
    new instance_arcatraz();
}
