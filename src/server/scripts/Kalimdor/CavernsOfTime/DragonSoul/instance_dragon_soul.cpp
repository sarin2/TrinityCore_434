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

#include "AreaBoundary.h"
#include "CreatureAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "dragon_soul.h"

namespace DragonSoul
{
ObjectData const creatureData[] =
{
    { BOSS_MORCHOK,                         DATA_MORCHOK                            },
    { NPC_KOHCROM,                          DATA_KOHCROM                            },
    { BOSS_WARLORD_ZONOZZ,                  DATA_WARLORD_ZONOZZ                     },
    { BOSS_YORSAHJ_THE_UNSLEEPING,          DATA_YORSAHJ_THE_UNSLEEPING             },
    { BOSS_HAGARA_THE_STORMBINDER,          DATA_HAGARA_THE_STORMBINDER             },
    { BOSS_ULTRAXION,                       DATA_ULTRAXION                          },
    { NPC_THRALL_WYRMREST_SUMMIT,           DATA_THRALL_WYRMREST_SUMMIT             },
    { NPC_ALEXSTRASZA_WYRMREST_SUMMIT,      DATA_ALEXSTRASZA_WYRMREST_SUMMIT        },
    { NPC_YSERA_WYRMREST_SUMMIT,            DATA_YSERA_WYRMREST_SUMMIT              },
    { NPC_NOZDORMU_WYRMREST_SUMMIT,         DATA_NOZDORMU_WYRMREST_SUMMIT           },
    { NPC_KALECGOS_WYRMREST_SUMMIT,         DATA_KALECGOS_WYRMREST_SUMMIT           },
    { BOSS_WARMASTER_BLACKHORN,             DATA_WARMASTER_BLACKHORN                },
    { NPC_GORIONA,                          DATA_GORIONA                            },
    { NPC_THE_SKYFIRE,                      DATA_SKYFIRE                            },
    { NPC_SKY_CAPTAIN_SWAYZE,               DATA_SKY_CAPTAIN_SWAYZE                 },
    { BOSS_SPINE_OF_DEATHWING,              DATA_SPINE_OF_DEATHWING                 },
    { NPC_DEATHWING_WYRMREST,               DATA_DEATHWING_WYRMREST                 },
    { BOSS_MADNESS_OF_DEATHWING,            DATA_MADNESS_OF_DEATHWING               },
    { NPC_DEATHWING_MADNESS_OF_DEATHWING,   DATA_DEATHWING_MADNESS_OF_DEATHWING     },
    { NPC_THRALL_MADNESS_OF_DEATHWING,      DATA_THRALL_MADNESS_OF_DEATHWING        },
    { NPC_YSERA_MADNESS_OF_DEATHWING,       DATA_YSERA_MADNESS_OF_DEATHWING         },
    { NPC_ALEXSTRASZA_MADNESS_OF_DEATHWING, DATA_ALEXSTRASZA_MADNESS_OF_DEATHWING   },
    { NPC_NOZDORMU_MADNESS_OF_DEATHWING,    DATA_NOZDORMU_MADNESS_OF_DEATHWING      },
    { NPC_KALECGOS_MADNESS_OF_DEATHWING,    DATA_KALECGOS_MADNESS_OF_DEATHWING      },
    { NPC_TAIL_TENTACLE,                    DATA_TAIL_TENTACLE_MADNESS_OF_DEATHWING },
    { 0,                                    0                                       } // END
};

ObjectData const gameobjectData[] =
{
    { 0, 0 } // END
};

DoorData const doorData[] =
{
    { 0, 0, DOOR_TYPE_ROOM } // END
};

BossBoundaryData const boundaries =
{
    { DATA_MORCHOK,                 new CircleBoundary(Position(-1981.03f, -2409.3f), 130.0) },
    { DATA_WARLORD_ZONOZZ,          new CircleBoundary(ZonozzCenterPosition, 100.0)          },
    { DATA_YORSAHJ_THE_UNSLEEPING,  new CircleBoundary(YorsahjCenterPosition, 100.0)         },
    { DATA_HAGARA_THE_STORMBINDER,  new CircleBoundary(HagaraCenterPosition, 60.0)           }
};

class instance_dragon_soul : public InstanceMapScript
{
public:
    instance_dragon_soul() : InstanceMapScript(DSScriptName, 967) { }

    struct instance_dragon_soul_InstanceMapScript : public InstanceScript
    {
        instance_dragon_soul_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadBossBoundaries(boundaries);
            LoadDoorData(doorData);
            LoadObjectData(creatureData, gameobjectData);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_YSERA_MADNESS_OF_DEATHWING:
                case NPC_ALEXSTRASZA_MADNESS_OF_DEATHWING:
                case NPC_NOZDORMU_MADNESS_OF_DEATHWING:
                case NPC_KALECGOS_MADNESS_OF_DEATHWING:
                    creature->setActive(true); // Ugly as fuck but the boss area is just too big...
                    break;
                case NPC_VALEERA:
                case NPC_EIENDORMI:
                case NPC_NETHESTRASZ:
                case NPC_TYRYGOSA:
                case NPC_THRALL_WYRMREST_SUMMIT:
                case NPC_SKY_CAPTAIN_SWAYZE:
                case NPC_TRAVEL_TO_WYRMREST_TEMPLE:
                case NPC_TRAVEL_TO_THE_EYE_OF_ETERNITY:
                case NPC_TRAVEL_TO_THE_DECK_OF_THE_SKYFIRE:
                case NPC_TRAVEL_TO_WYRMREST_SUMMIT:
                case NPC_TRAVEL_TO_THE_MAELSTROM:
                case NPC_TRAVEL_TO_WYRMREST_BASE:
                    _progressObservers.insert(creature->GetGUID());
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _progressObservers.erase(creature->GetGUID());
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            // The loading of a saved instance does not get past this point
            if (!InstanceScript::SetBossState(type, state))
                return false;

            for (ObjectGuid const& guid : _progressObservers)
                if (Creature* observer = instance->GetCreature(guid))
                    if (observer->IsAIEnabled())
                        observer->AI()->SetData(DATA_BOSS_STATE_CHANGED, type);

            return true;
        }

        bool CheckRequiredBosses(uint32 bossId, Player const* player = nullptr) const override
        {
            if (_SkipCheckRequiredBosses(player))
                return true;

            switch (bossId)
            {
                case DATA_WARLORD_ZONOZZ:
                case DATA_YORSAHJ_THE_UNSLEEPING:
                    return GetBossState(DATA_MORCHOK) == DONE;
                case DATA_HAGARA_THE_STORMBINDER:
                    return GetBossState(DATA_WARLORD_ZONOZZ) == DONE && GetBossState(DATA_YORSAHJ_THE_UNSLEEPING) == DONE;
                case DATA_ULTRAXION:
                    return GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE;
                case DATA_WARMASTER_BLACKHORN:
                    return GetBossState(DATA_ULTRAXION) == DONE;
                case DATA_SPINE_OF_DEATHWING:
                    return GetBossState(DATA_WARMASTER_BLACKHORN) == DONE;
                case DATA_MADNESS_OF_DEATHWING:
                    return GetBossState(DATA_SPINE_OF_DEATHWING) == DONE;
                default:
                    return true;
            }
        }

        void OnPlayerEnter(Player* player) override
        {
            if (GetBossState(DATA_MADNESS_OF_DEATHWING) == DONE)
                player->CastSpell(player, SPELL_CALM_MAELSTROM_SKYBOX);
        }

    private:
        GuidSet _progressObservers;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_dragon_soul_InstanceMapScript(map);
    }
};

// Criteria 18672 - Stood in the Fire: since patch 4.3.0 the achievement is granted for a death in one of the two battles against Deathwing
class achievement_stood_in_the_fire : public AchievementCriteriaScript
{
public:
    achievement_stood_in_the_fire() : AchievementCriteriaScript("achievement_stood_in_the_fire") { }

    bool OnCheck(Player* source, Unit* /*target*/) override
    {
        if (!source || source->GetMapId() != 967)
            return false;

        InstanceScript* instance = source->GetInstanceScript();
        return instance && (instance->GetBossState(DATA_SPINE_OF_DEATHWING) == IN_PROGRESS || instance->GetBossState(DATA_MADNESS_OF_DEATHWING) == IN_PROGRESS);
    }
};
}

void AddSC_instance_dragon_soul()
{
    using namespace DragonSoul;
    new instance_dragon_soul();
    new achievement_stood_in_the_fire();
}
