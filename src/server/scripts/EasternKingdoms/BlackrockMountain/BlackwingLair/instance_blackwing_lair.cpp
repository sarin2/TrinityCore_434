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
#include "blackwing_lair.h"
#include "Containers.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"

namespace BlackwingLair
{
DoorData const doorData[] =
{
    { GO_RAZORGORE_ENTRANCE,     DATA_RAZORGORE_THE_UNTAMED,  DOOR_TYPE_ROOM },
    { GO_RAZORGORE_EXIT,         DATA_RAZORGORE_THE_UNTAMED,  DOOR_TYPE_PASSAGE },
    { GO_VAELASTRASZ_EXIT,       DATA_VAELASTRAZ_THE_CORRUPT, DOOR_TYPE_PASSAGE },
    { GO_BROODLORD_EXIT,         DATA_BROODLORD_LASHLAYER,    DOOR_TYPE_PASSAGE },
    { GO_CHROMAGGUS_ENTRANCE,    DATA_CHROMAGGUS,             DOOR_TYPE_ROOM },
    { GO_CHROMAGGUS_EXIT,        DATA_CHROMAGGUS,             DOOR_TYPE_PASSAGE },
    { GO_NEFARIAN_ENTRANCE,      DATA_NEFARIAN,               DOOR_TYPE_ROOM },
    { 0,                         0,                           DOOR_TYPE_ROOM } // END
};

ObjectData const creatureData[] =
{
    { NPC_RAZORGORE,       DATA_RAZORGORE_THE_UNTAMED  },
    { NPC_VAELASTRAZ,      DATA_VAELASTRAZ_THE_CORRUPT },
    { NPC_BROODLORD,       DATA_BROODLORD_LASHLAYER    },
    { NPC_FIREMAW,         DATA_FIREMAW                },
    { NPC_EBONROC,         DATA_EBONROC                },
    { NPC_FLAMEGOR,        DATA_FLAMEGOR               },
    { NPC_CHROMAGGUS,      DATA_CHROMAGGUS             },
    { NPC_NEFARIAN,        DATA_NEFARIAN               },
    { NPC_VICTOR_NEFARIUS, DATA_LORD_VICTOR_NEFARIUS   },
    { 0,                   0                           } // END
};

ObjectData const gameObjectData[] =
{
    { GO_CHROMAGGUS_CAGE,  DATA_CHROMAGGUS_CAGE        },
    { GO_CHROMAGGUS_LEVER, DATA_CHROMAGGUS_LEVER       },
    { 0,                   0                           } // END
};

uint8 const EggTotal = 30;

// Incinerate, Time Lapse, Corrosive Acid, Ignite Flesh and Frost Burn
uint32 const ChromaggusBreaths[] = { 23308, 23310, 23313, 23315, 23187 };

// Red, Green, Blue, Bronze and Black Drakonid
uint32 const DrakonidColors[] = { 14264, 14262, 14261, 14263, 14265 };

class instance_blackwing_lair : public InstanceMapScript
{
public:
    instance_blackwing_lair() : InstanceMapScript(BRLScriptName, 469) { }

    struct instance_blackwing_lair_InstanceMapScript : public InstanceScript
    {
        instance_blackwing_lair_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameObjectData);

            // Razorgore
            EggCount = 0;
            EggEvent = 0;

            // Vaelastrasz
            VaelastraszIntroDone = false;

            // The breaths of Chromaggus and the colors of the drakonids stay the same for the whole instance
            ChooseTwo(ChromaggusBreaths, Breaths);
            ChooseTwo(DrakonidColors, NefarianColors);

            // Nefarian
            NefariusAway = false;
        }

        static void ChooseTwo(uint32 const (&source)[5], std::array<uint32, 2>& chosen)
        {
            uint32 const first = urand(0, 4);
            chosen = { source[first], source[(first + urand(1, 4)) % 5] };
        }

        uint32 GetCreatureEntry(ObjectGuid::LowType spawnId, CreatureData const* data) override
        {
            // Lord Victor Nefarius does not return after his defeat
            if (data->id == NPC_VICTOR_NEFARIUS && GetBossState(DATA_NEFARIAN) == DONE)
                return 0;
            return InstanceScript::GetCreatureEntry(spawnId, data);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            // the Victor who mocks the raid at Vaelastrasz is not the one on the throne
            if (creature->GetEntry() == NPC_VICTOR_NEFARIUS && creature->IsSummon())
                return;

            InstanceScript::OnCreatureCreate(creature);
        }

        uint32 GetGameObjectEntry(ObjectGuid::LowType /*spawnId*/, uint32 entry) override
        {
            if (entry == GO_BLACK_DRAGON_EGG && GetBossState(DATA_RAZORGORE_THE_UNTAMED) == DONE)
                return 0;
            return entry;
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            InstanceScript::OnGameObjectCreate(go);

            switch (go->GetEntry())
            {
                case GO_BLACK_DRAGON_EGG:
                    EggList.push_back(go->GetGUID());
                    break;
                case GO_CHROMAGGUS_CAGE:
                    if (GetBossState(DATA_CHROMAGGUS) == DONE)
                        go->SetGoState(GO_STATE_ACTIVE);
                    break;
                default:
                    break;
            }
        }

        void OnGameObjectRemove(GameObject* go) override
        {
            InstanceScript::OnGameObjectRemove(go);

            if (go->GetEntry() == GO_BLACK_DRAGON_EGG)
                EggList.remove(go->GetGUID());
        }

        bool CheckRequiredBosses(uint32 bossId, Player const* player /*= nullptr*/) const override
        {
            if (_SkipCheckRequiredBosses(player))
                return true;

            switch (bossId)
            {
                case DATA_BROODLORD_LASHLAYER:
                    if (GetBossState(DATA_VAELASTRAZ_THE_CORRUPT) != DONE)
                        return false;
                    break;
                case DATA_FIREMAW:
                case DATA_EBONROC:
                case DATA_FLAMEGOR:
                    if (GetBossState(DATA_BROODLORD_LASHLAYER) != DONE)
                        return false;
                    break;
                case DATA_CHROMAGGUS:
                    if (GetBossState(DATA_FIREMAW) != DONE
                        || GetBossState(DATA_EBONROC) != DONE
                        || GetBossState(DATA_FLAMEGOR) != DONE)
                        return false;
                    break;
                default:
                    break;
            }

            return true;
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            switch (type)
            {
                case DATA_RAZORGORE_THE_UNTAMED:
                    if (state == DONE)
                    {
                        for (GuidList::const_iterator itr = EggList.begin(); itr != EggList.end(); ++itr)
                            if (GameObject* egg = instance->GetGameObject(*itr))
                                egg->SetLootState(GO_JUST_DEACTIVATED);
                    }
                    break;
                case DATA_CHROMAGGUS:
                    // the cage is opened by the lever and shut again when he is back in it
                    if (state == IN_PROGRESS || state == DONE)
                        if (GameObject* cage = GetGameObject(DATA_CHROMAGGUS_CAGE))
                            cage->SetGoState(GO_STATE_ACTIVE);
                    break;
                case DATA_NEFARIAN:
                    switch (state)
                    {
                        case NOT_STARTED:
                            if (Creature* nefarian = GetCreature(DATA_NEFARIAN))
                                nefarian->DespawnOrUnsummon();
                            break;
                        case FAIL:
                            NefariusAway = true;
                            _events.ScheduleEvent(EVENT_RESPAWN_NEFARIUS, 15 * IN_MILLISECONDS * MINUTE);
                            SetBossState(DATA_NEFARIAN, NOT_STARTED);
                            if (Creature* nefarius = GetCreature(DATA_LORD_VICTOR_NEFARIUS))
                                nefarius->AI()->Reset();
                            break;
                        case DONE:
                            if (Creature* nefarius = GetCreature(DATA_LORD_VICTOR_NEFARIUS))
                                nefarius->AI()->DoAction(ACTION_NEFARIAN_DEAD);
                            break;
                        default:
                            break;
                    }
                    break;
            }
            return true;
        }

        void SetData(uint32 type, uint32 data) override
        {
            if (type == DATA_VAELASTRASZ_INTRO)
                VaelastraszIntroDone = data != 0;
            else if (type == DATA_EGG_EVENT)
            {
                switch (data)
                {
                    case IN_PROGRESS:
                        EggEvent = data;
                        EggCount = 0;
                        break;
                    case NOT_STARTED:
                        EggEvent = data;
                        EggCount = 0;
                        _events.CancelEvent(EVENT_RAZOR_PHASE_TWO);
                        // the last egg needs a moment until it is gone
                        _events.RescheduleEvent(EVENT_RAZOR_ROOM_RESET, 3 * IN_MILLISECONDS);
                        break;
                    case SPECIAL:
                        if (EggEvent != IN_PROGRESS)
                            break;

                        if (++EggCount >= EggTotal)
                        {
                            EggEvent = DONE;
                            _events.ScheduleEvent(EVENT_RAZOR_PHASE_TWO, 1 * IN_MILLISECONDS);
                        }
                        else if (Creature* razor = GetCreature(DATA_RAZORGORE_THE_UNTAMED))
                            razor->AI()->DoAction(ACTION_EGG_DESTROYED);
                        break;
                }
            }
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_EGG_EVENT:
                    return EggEvent;
                case DATA_VAELASTRASZ_INTRO:
                    return VaelastraszIntroDone;
                case DATA_NEFARIUS_AWAY:
                    return NefariusAway;
                case DATA_NEFARIAN_COLOR_1:
                case DATA_NEFARIAN_COLOR_2:
                    return NefarianColors[type - DATA_NEFARIAN_COLOR_1];
                case DATA_CHROMAGGUS_BREATH_1:
                case DATA_CHROMAGGUS_BREATH_2:
                    return Breaths[type - DATA_CHROMAGGUS_BREATH_1];
                default:
                    return 0;
            }
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << Breaths[0] << ' ' << Breaths[1] << ' ' << NefarianColors[0] << ' ' << NefarianColors[1] << ' ';
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // older saves end with the states of the bosses
            std::array<uint32, 2> breaths, colors;
            if (data >> breaths[0] >> breaths[1] >> colors[0] >> colors[1])
            {
                Breaths = breaths;
                NefarianColors = colors;
            }
        }

        // Brings back all eggs, Grethok and his guards
        void ResetRazorgoreRoom()
        {
            std::vector<RespawnInfo const*> respawns;
            instance->GetRespawnInfo(respawns, SpawnObjectTypeMask(SPAWN_TYPEMASK_CREATURE | SPAWN_TYPEMASK_GAMEOBJECT));
            for (RespawnInfo const* info : respawns)
            {
                if (info->type == SPAWN_TYPE_CREATURE && (info->entry == NPC_GRETHOK || info->entry == NPC_BLACKWING_GUARDSMAN))
                {
                    std::vector<Creature*> corpses;
                    for (auto const& pair : Trinity::Containers::MapEqualRange(instance->GetCreatureBySpawnIdStore(), info->spawnId))
                        corpses.push_back(pair.second);
                    for (Creature* corpse : corpses)
                        corpse->RemoveCorpse(false);
                }
                else if (info->type != SPAWN_TYPE_GAMEOBJECT || info->entry != GO_BLACK_DRAGON_EGG)
                    continue;

                instance->Respawn(info->type, info->spawnId);
            }
        }

        void Update(uint32 diff) override
        {
            if (_events.Empty())
                return;

            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_RAZOR_ROOM_RESET:
                        if (GetBossState(DATA_RAZORGORE_THE_UNTAMED) == DONE)
                            break;
                        // Grethok and his guards come back when Razorgore is home again, otherwise they would fight without him
                        if (Creature* razor = GetCreature(DATA_RAZORGORE_THE_UNTAMED))
                        {
                            if (razor->IsInEvadeMode())
                            {
                                _events.ScheduleEvent(EVENT_RAZOR_ROOM_RESET, 1 * IN_MILLISECONDS);
                                break;
                            }
                        }
                        ResetRazorgoreRoom();
                        break;
                    case EVENT_RAZOR_PHASE_TWO:
                        if (Creature* razor = GetCreature(DATA_RAZORGORE_THE_UNTAMED))
                            razor->AI()->DoAction(ACTION_PHASE_TWO);
                        break;
                    case EVENT_RESPAWN_NEFARIUS:
                        NefariusAway = false;
                        if (Creature* nefarius = GetCreature(DATA_LORD_VICTOR_NEFARIUS))
                            nefarius->AI()->Reset();
                        break;
                }
            }
        }

    protected:
        // Misc
        EventMap _events;

        // Razorgore
        uint8 EggCount;
        uint32 EggEvent;
        GuidList EggList;

        // Vaelastrasz
        bool VaelastraszIntroDone;

        // Chromaggus
        std::array<uint32, 2> Breaths;

        // Nefarian
        bool NefariusAway;
        std::array<uint32, 2> NefarianColors;
    };

    void OnPlayerLeave(InstanceMap* /*map*/, Player* player) override
    {
        for (uint32 affliction : { SPELL_BROODAF_BLUE, SPELL_BROODAF_BLACK, SPELL_BROODAF_RED, SPELL_BROODAF_GREEN, SPELL_BROODAF_BRONZE })
            player->RemoveAurasDueToSpell(affliction);
    }

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_blackwing_lair_InstanceMapScript(map);
    }
};
}

void AddSC_instance_blackwing_lair()
{
    using namespace BlackwingLair;
    new instance_blackwing_lair();
}
