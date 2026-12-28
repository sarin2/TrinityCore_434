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
#include "AreaBoundary.h"
#include "Creature.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "Player.h"
#include "sunwell_plateau.h"

/* Sunwell Plateau:
0 - Kalecgos and Sathrovarr
1 - Brutallus
2 - Felmyst
3 - Eredar Twins (Alythess and Sacrolash)
4 - M'uru
5 - Kil'Jaeden
*/

namespace SunwellPlateau
{
DoorData const doorData[] =
{
    { GO_FIRE_BARRIER,     DATA_FELMYST,  DOOR_TYPE_PASSAGE },
    { GO_MURUS_GATE_1,     DATA_MURU,     DOOR_TYPE_ROOM },
    { GO_MURUS_GATE_2,     DATA_MURU,     DOOR_TYPE_PASSAGE },
    { GO_BOSS_COLLISION_1, DATA_KALECGOS, DOOR_TYPE_ROOM },
    { GO_BOSS_COLLISION_2, DATA_KALECGOS, DOOR_TYPE_ROOM },
    { GO_FORCE_FIELD,      DATA_KALECGOS, DOOR_TYPE_ROOM },
    { 0,                   0,             DOOR_TYPE_ROOM } // END
};

ObjectData const creatureData[] =
{
    { NPC_KALECGOS,                DATA_KALECGOS_DRAGON      },
    { NPC_KALEC,                   DATA_KALECGOS_HUMAN       },
    { NPC_SATHROVARR,              DATA_SATHROVARR           },
    { NPC_BRUTALLUS,               DATA_BRUTALLUS            },
    { NPC_MADRIGOSA,               DATA_MADRIGOSA            },
    { NPC_FELMYST,                 DATA_FELMYST              },
    { NPC_GRAND_WARLOCK_ALYTHESS,  DATA_ALYTHESS             },
    { NPC_LADY_SACROLASH,          DATA_SACROLASH            },
    { NPC_MURU,                    DATA_MURU                 },
    { NPC_KILJAEDEN,               DATA_KILJAEDEN            },
    { NPC_KILJAEDEN_CONTROLLER,    DATA_KILJAEDEN_CONTROLLER },
    { NPC_ANVEENA,                 DATA_ANVEENA              },
    { NPC_KALECGOS_KJ,             DATA_KALECGOS_KJ          },
    { NPC_DEATH_CLOUD,             DATA_DEATH_CLOUD          },
    { NPC_GAUNTLET_IMP_TRIGGER,    DATA_GAUNTLET_IMP_TRIGGER },
    { 0,                           0                         } // END
};

ObjectData const gameobjectData[] =
{
    { GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_1, DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_1 },
    { GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_2, DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_2 },
    { GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_3, DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_3 },
    { GO_ORB_OF_THE_BLUE_DRAGONFLIGHT_4, DATA_ORB_OF_THE_BLUE_DRAGONFLIGHT_4 },
    { GO_ICE_BARRIER,                    DATA_ICE_BARRIER                    },
    { 0,                                 0                                   } // END
};

BossBoundaryData const boundaries =
{
    { DATA_KALECGOS, new BoundaryUnionBoundary(new CircleBoundary(Position(1704.9f, 928.4f), 34.0), new RectangleBoundary(1689.2f, 1713.3f, 762.2f, 1074.8f)) }
};

class instance_sunwell_plateau : public InstanceMapScript
{
    public:
        instance_sunwell_plateau() : InstanceMapScript(SunwellPlateauScriptName, 580) { }

        struct instance_sunwell_plateau_InstanceMapScript : public InstanceScript
        {
            instance_sunwell_plateau_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);
                LoadObjectData(creatureData, gameobjectData);

                SpectralPlayers             = 0;
                SpectralRealmTimer          = 5000;
                LoadBossBoundaries(boundaries);
            }

            Player const* GetPlayerInMap() const
            {
                Map::PlayerList const& players = instance->GetPlayers();
                if (!players.isEmpty())
                {
                    for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                    {
                        Player* player = itr->GetSource();
                        if (player && !player->HasAura(45839))
                            return player;
                    }
                }
                else
                    TC_LOG_DEBUG("scripts", "Instance Sunwell Plateau: GetPlayerInMap, but PlayerList is empty!");

                return nullptr;
            }

            void OnPlayerEnter(Player* /*player*/) override
            {
                // Brutallus' death brings Felmyst, she has no spawn of her own and is missing after a restart
                if (GetBossState(DATA_BRUTALLUS) == DONE && GetBossState(DATA_FELMYST) != DONE && !GetCreature(DATA_FELMYST) && !GetCreature(DATA_DEATH_CLOUD))
                    instance->SummonCreature(NPC_FELMYST, FelmystFlightStart);
            }

            void SetData(uint32 type, uint32 /*data*/) override
            {
                if (type != DATA_GAUNTLET)
                    return;

                // The raid is still at the foot of the ramp, the top may not be loaded yet
                instance->LoadGrid(GauntletTop.GetPositionX(), GauntletTop.GetPositionY());
                if (Creature* trigger = GetCreature(DATA_GAUNTLET_IMP_TRIGGER))
                    trigger->AI()->DoAction(ACTION_START_GAUNTLET);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                InstanceScript::OnCreatureCreate(creature);

                switch (creature->GetEntry())
                {
                    case NPC_KALECGOS:
                        KalecgosDragonGUID = creature->GetGUID();
                        break;
                    case NPC_KALEC:
                        KalecgosHumanGUID = creature->GetGUID();
                        break;
                    case NPC_SATHROVARR:
                        SathrovarrGUID = creature->GetGUID();
                        break;
                    case NPC_BRUTALLUS:
                        BrutallusGUID = creature->GetGUID();
                        break;
                    case NPC_MADRIGOSA:
                        MadrigosaGUID = creature->GetGUID();
                        break;
                    case NPC_FELMYST:
                        FelmystGUID = creature->GetGUID();
                        break;
                    case NPC_GRAND_WARLOCK_ALYTHESS:
                        AlythessGUID = creature->GetGUID();
                        break;
                    case NPC_LADY_SACROLASH:
                        SacrolashGUID = creature->GetGUID();
                        break;
                    case NPC_MURU:
                        MuruGUID = creature->GetGUID();
                        break;
                    case NPC_KILJAEDEN:
                        KilJaedenGUID = creature->GetGUID();
                        break;
                    case NPC_KILJAEDEN_CONTROLLER:
                        KilJaedenControllerGUID = creature->GetGUID();
                        break;
                    case NPC_ANVEENA:
                        AnveenaGUID = creature->GetGUID();
                        break;
                    case NPC_KALECGOS_KJ:
                        KalecgosKjGUID = creature->GetGUID();
                        break;
                    default:
                        break;
                }
            }

            ObjectGuid GetGuidData(uint32 id) const override
            {
                switch (id)
                {
                    case DATA_KALECGOS_DRAGON:
                        return KalecgosDragonGUID;
                    case DATA_KALECGOS_HUMAN:
                        return KalecgosHumanGUID;
                    case DATA_SATHROVARR:
                        return SathrovarrGUID;
                    case DATA_BRUTALLUS:
                        return BrutallusGUID;
                    case DATA_MADRIGOSA:
                        return MadrigosaGUID;
                    case DATA_FELMYST:
                        return FelmystGUID;
                    case DATA_ALYTHESS:
                        return AlythessGUID;
                    case DATA_SACROLASH:
                        return SacrolashGUID;
                    case DATA_MURU:
                        return MuruGUID;
                    case DATA_KILJAEDEN:
                        return KilJaedenGUID;
                    case DATA_KILJAEDEN_CONTROLLER:
                        return KilJaedenControllerGUID;
                    case DATA_ANVEENA:
                        return AnveenaGUID;
                    case DATA_KALECGOS_KJ:
                        return KalecgosKjGUID;
                    case DATA_PLAYER_GUID:
                    {
                        Player const* target = GetPlayerInMap();
                        return target ? target->GetGUID() : ObjectGuid::Empty;
                    }
                    default:
                        break;
                }
                return ObjectGuid::Empty;
            }

        protected:
            ObjectGuid KalecgosDragonGUID;
            ObjectGuid KalecgosHumanGUID;
            ObjectGuid SathrovarrGUID;
            ObjectGuid BrutallusGUID;
            ObjectGuid MadrigosaGUID;
            ObjectGuid FelmystGUID;
            ObjectGuid AlythessGUID;
            ObjectGuid SacrolashGUID;
            ObjectGuid MuruGUID;
            ObjectGuid KilJaedenGUID;
            ObjectGuid KilJaedenControllerGUID;
            ObjectGuid AnveenaGUID;
            ObjectGuid KalecgosKjGUID;
            uint32 SpectralPlayers;

            uint32 SpectralRealmTimer;
            GuidVector SpectralRealmList;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_sunwell_plateau_InstanceMapScript(map);
        }
};
}

void AddSC_instance_sunwell_plateau()
{
    using namespace SunwellPlateau;
    new instance_sunwell_plateau();
}
