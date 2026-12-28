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
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "SharedDefines.h"
#include "TemporarySummon.h"
#include "zulfarrak.h"
#include <algorithm>
#include <sstream>
#include <unordered_map>

namespace Zulfarrak
{
enum Misc
{
    // Creatures
    NPC_GAHZRILLA       = 7273,

    // Paths
    PATH_ADDS           = 81553
};

int const pyramidSpawnTotal = 54;
/* list of wave spawns: 0 = wave ID, 1 = creature id, 2 = x, 3 = y
no z coordinat b/c they're all the same */
float pyramidSpawns [pyramidSpawnTotal][4] = {
    {1, 7789, 1894.64f, 1206.29f},
    {1, 7787, 1890.08f, 1218.68f},
    {1, 8876, 1883.76f, 1222.3f},
    {1, 7789, 1874.18f, 1221.24f},
    {1, 7787, 1892.28f, 1225.49f},
    {1, 7788, 1889.94f, 1212.21f},
    {1, 7787, 1879.02f, 1223.06f},
    {1, 7789, 1874.45f, 1204.44f},
    {1, 8876, 1898.23f, 1217.97f},
    {1, 7787, 1882.07f, 1225.7f},
    {1, 8877, 1896.46f, 1205.62f},
    {1, 7787, 1886.97f, 1225.86f},
    {1, 7787, 1894.72f, 1221.91f},
    {1, 7787, 1883.5f, 1218.25f},
    {1, 7787, 1886.93f, 1221.4f},
    {1, 8876, 1889.82f, 1222.51f},
    {1, 7788, 1893.07f, 1215.26f},
    {1, 7788, 1878.57f, 1214.16f},
    {1, 7788, 1883.74f, 1212.35f},
    {1, 8877, 1877, 1207.27f},
    {1, 8877, 1873.63f, 1204.65f},
    {1, 8876, 1877.4f, 1216.41f},
    {1, 8877, 1899.63f, 1202.52f},
    {2, 7789, 1902.83f, 1223.41f},
    {2, 8876, 1889.82f, 1222.51f},
    {2, 7787, 1883.5f, 1218.25f},
    {2, 7788, 1883.74f, 1212.35f},
    {2, 8877, 1877, 1207.27f},
    {2, 7787, 1890.08f, 1218.68f},
    {2, 7789, 1894.64f, 1206.29f},
    {2, 8876, 1877.4f, 1216.41f},
    {2, 7787, 1892.28f, 1225.49f},
    {2, 7788, 1893.07f, 1215.26f},
    {2, 8877, 1896.46f, 1205.62f},
    {2, 7789, 1874.45f, 1204.44f},
    {2, 7789, 1874.18f, 1221.24f},
    {2, 7787, 1879.02f, 1223.06f},
    {2, 8876, 1898.23f, 1217.97f},
    {2, 7787, 1882.07f, 1225.7f},
    {2, 8877, 1873.63f, 1204.65f},
    {2, 7787, 1886.97f, 1225.86f},
    {2, 7788, 1878.57f, 1214.16f},
    {2, 7787, 1894.72f, 1221.91f},
    {2, 7787, 1886.93f, 1221.4f},
    {2, 8876, 1883.76f, 1222.3f},
    {2, 7788, 1889.94f, 1212.21f},
    {2, 8877, 1899.63f, 1202.52f},
    {3, 7788, 1878.57f, 1214.16f},
    {3, 7787, 1894.72f, 1221.91f},
    {3, 7787, 1886.93f, 1221.4f},
    {3, 8876, 1883.76f, 1222.3f},
    {3, 7788, 1889.94f, 1212.21f},
    {3, 7275, 1889.23f, 1207.72f},
    {3, 7796, 1879.77f, 1207.96f}
};

// Sergeant Bly and his band
enum Crew
{
    CREW_BLY,
    CREW_RAVEN,
    CREW_ORO,
    CREW_WEEGLI,
    CREW_MURTA,
    CREW_MAX
};

uint32 const CrewEntries[CREW_MAX] = { ENTRY_BLY, ENTRY_RAVEN, ENTRY_ORO, ENTRY_WEEGLI, ENTRY_MURTA };

// Where they stand during the first two waves
Position const CrewPostsTop[CREW_MAX] =
{
    { 1884.99f, 1263.0f,  41.52f, 0.0f },
    { 1882.5f,  1263.0f,  41.52f, 0.0f },
    { 1886.47f, 1270.68f, 41.68f, 0.0f },
    { 1890.0f,  1263.0f,  41.52f, 0.0f },
    { 1891.19f, 1272.03f, 41.60f, 0.0f }
};

// Weegli steps back when he has announced the trolls
Position const WeegliPostTop = { 1882.69f, 1272.28f, 41.87f, 0.0f };
// ... and leaves after the battle
Position const WeegliPostDoor = { 1858.57f, 1146.35f, 14.745f, 3.85f };

// ... during the third wave
Position const CrewPostsBottom[CREW_MAX] =
{
    { 1887.92f, 1228.179f, 9.98f,  4.78f },
    { 1883.68f, 1227.95f,  9.543f, 4.78f },
    { 1897.23f, 1228.34f,  9.43f,  4.78f },
    { 1878.02f, 1227.65f,  9.485f, 4.78f },
    { 1891.57f, 1228.68f,  9.69f,  4.78f }
};

// ... and when all trolls are dead
Position const CrewPostsEnd[CREW_MAX] =
{
    { 1883.82f, 1200.83f, 8.87f, 1.32f },
    { 1874.11f, 1206.17f, 8.87f, 1.32f },
    { 1894.50f, 1204.40f, 8.87f, 1.32f },
    { 1877.52f, 1199.63f, 8.87f, 1.32f },
    { 1891.83f, 1201.45f, 8.87f, 1.32f }
};

class instance_zulfarrak : public InstanceMapScript
{
public:
    instance_zulfarrak() : InstanceMapScript(ZFScriptName, 209) { }

    struct instance_zulfarrak_InstanceMapScript : public InstanceScript
    {
        instance_zulfarrak_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            GahzRillaKilled = false;
            EndDoorOpen = false;
            BattleLost = false;
            PyramidPhase = PYRAMID_NOT_STARTED;
            major_wave_Timer = 0;
            minor_wave_Timer = 0;
            addGroupSize = 0;
            waypoint = 0;
            crewCheckTimer = 2000;
            DeadTrolls = 0;
        }

        bool GahzRillaKilled;
        bool EndDoorOpen;
        bool BattleLost;
        ObjectGuid GahzRillaGUID;
        ObjectGuid ZumrahGUID;
        ObjectGuid BlyGUID;
        ObjectGuid WeegliGUID;
        ObjectGuid OroGUID;
        ObjectGuid RavenGUID;
        ObjectGuid MurtaGUID;
        ObjectGuid EndDoorGUID;
        GuidSet CageGUIDs;
        GuidSet CrewToPlace;
        std::unordered_map<ObjectGuid, uint8> WaveTrolls; // index in pyramidSpawns
        uint64 DeadTrolls; // one bit for each row of pyramidSpawns: a troll which was killed does not come again when the battle has to be repeated
        Position CrewPosts[CREW_MAX];
        uint32 PyramidPhase;
        uint32 major_wave_Timer;
        uint32 minor_wave_Timer;
        uint32 addGroupSize;
        uint32 waypoint;
        uint32 crewCheckTimer;

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case ENTRY_ZUM_RAH:
                    ZumrahGUID = creature->GetGUID();
                    break;
                case ENTRY_BLY:
                    BlyGUID = creature->GetGUID();
                    creature->SetReactState(REACT_PASSIVE); // starts out passive (in a cage)
                    break;
                case ENTRY_RAVEN:
                    RavenGUID = creature->GetGUID();
                    creature->SetReactState(REACT_PASSIVE);// starts out passive (in a cage)
                    break;
                case ENTRY_ORO:
                    OroGUID = creature->GetGUID();
                    creature->SetReactState(REACT_PASSIVE);// starts out passive (in a cage)
                    break;
                case ENTRY_WEEGLI:
                    WeegliGUID = creature->GetGUID();
                    creature->SetReactState(REACT_PASSIVE);// starts out passive (in a cage)
                    break;
                case ENTRY_MURTA:
                    MurtaGUID = creature->GetGUID();
                    creature->SetReactState(REACT_PASSIVE);// starts out passive (in a cage)
                    break;
                case NPC_GAHZRILLA:
                    // The gong calls him again only if he is gone without a kill
                    if (GahzRillaKilled || !GahzRillaGUID.IsEmpty())
                        creature->DespawnOrUnsummon();
                    else
                        GahzRillaGUID = creature->GetGUID();
                    break;
            }

            // The battle is over: they do not go back into their cages after a restart or when the grid was unloaded
            if (IsCrewMember(creature) && PyramidPhase == PYRAMID_KILLED_ALL_TROLLS)
                CrewToPlace.insert(creature->GetGUID());
        }

        void OnCreatureRemove(Creature* creature) override
        {
            if (creature->GetGUID() == GahzRillaGUID)
                GahzRillaGUID.Clear();

            // Nobody of them leaves the battle alive, unless the grid is unloaded
            if (creature->IsAlive() && PyramidPhase != PYRAMID_NOT_STARTED && PyramidPhase != PYRAMID_KILLED_ALL_TROLLS)
                if (IsCrewMember(creature) || std::find(addsAtBase.begin(), addsAtBase.end(), creature->GetGUID()) != addsAtBase.end()
                    || std::find(movedadds.begin(), movedadds.end(), creature->GetGUID()) != movedadds.end())
                    BattleLost = true;
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (unit->GetEntry() == NPC_GAHZRILLA && unit->GetGUID() == GahzRillaGUID)
            {
                GahzRillaKilled = true;
                SaveToDB();
            }

            auto troll = WaveTrolls.find(unit->GetGUID());
            if (troll != WaveTrolls.end())
            {
                DeadTrolls |= uint64(1) << troll->second;
                SaveToDB();
            }
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case GO_END_DOOR:
                    EndDoorGUID = go->GetGUID();
                    if (EndDoorOpen)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_TROLL_CAGE_1:
                case GO_TROLL_CAGE_2:
                case GO_TROLL_CAGE_3:
                case GO_TROLL_CAGE_4:
                case GO_TROLL_CAGE_5:
                    CageGUIDs.insert(go->GetGUID());
                    if (PyramidPhase == PYRAMID_KILLED_ALL_TROLLS)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
            }
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            // The battle itself starts again after a restart
            data << uint32(PyramidPhase == PYRAMID_KILLED_ALL_TROLLS ? PYRAMID_KILLED_ALL_TROLLS : PYRAMID_NOT_STARTED) << ' '
                << uint32(EndDoorOpen) << ' ' << uint32(GahzRillaKilled) << ' ' << DeadTrolls;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            uint32 phase = 0, door = 0, gahzRilla = 0;
            data >> phase >> door >> gahzRilla;
            if (!(data >> DeadTrolls))
                DeadTrolls = 0;
            PyramidPhase = phase == PYRAMID_KILLED_ALL_TROLLS ? PYRAMID_KILLED_ALL_TROLLS : PYRAMID_NOT_STARTED;
            EndDoorOpen = door != 0;
            GahzRillaKilled = gahzRilla != 0;
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case EVENT_PYRAMID:
                    return PyramidPhase;
                case EVENT_END_DOOR:
                    return EndDoorOpen ? DONE : NOT_STARTED;
            }
            return 0;
        }

        ObjectGuid GetGuidData(uint32 data) const override
        {
            switch (data)
            {
                case ENTRY_ZUM_RAH:
                    return ZumrahGUID;
                case ENTRY_BLY:
                    return BlyGUID;
                case ENTRY_RAVEN:
                    return RavenGUID;
                case ENTRY_ORO:
                    return OroGUID;
                case ENTRY_WEEGLI:
                    return WeegliGUID;
                case ENTRY_MURTA:
                    return MurtaGUID;
                case GO_END_DOOR:
                    return EndDoorGUID;
            }
            return ObjectGuid::Empty;
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case EVENT_PYRAMID:
                    PyramidPhase=data;
                    if (data == PYRAMID_CAGES_OPEN)
                        OrderCrew(CrewPostsTop);
                    else if (data == PYRAMID_KILLED_ALL_TROLLS)
                    {
                        OrderCrew(CrewPostsEnd);
                        SaveToDB();
                    }
                    break;
                case EVENT_END_DOOR:
                    if (data == IN_PROGRESS)
                    {
                        CrewPosts[CREW_WEEGLI] = WeegliPostDoor;
                        if (Creature* weegli = GetCrewMember(CREW_WEEGLI))
                        {
                            weegli->SetHomePosition(WeegliPostDoor);
                            weegli->GetMotionMaster()->MovePoint(1, WeegliPostDoor);
                        }
                    }
                    else if (data == DONE && !EndDoorOpen)
                    {
                        EndDoorOpen = true;
                        DoUseDoorOrButton(EndDoorGUID);
                        SaveToDB();
                    }
                    break;
            };
        }

        virtual void Update(uint32 diff) override
        {
            // Nothing goes on while the group is away
            if (!instance->HavePlayers())
                return;

            if (BattleLost)
                ResetBattle();

            if (!CrewToPlace.empty())
            {
                for (uint8 i = 0; i < CREW_MAX; ++i)
                {
                    Creature* npc = GetCrewMember(Crew(i));
                    if (npc && CrewToPlace.count(npc->GetGUID()))
                    {
                        CrewPosts[i] = CrewPostsEnd[i];
                        PrepareCrewMember(npc, CrewPosts[i]);
                        npc->NearTeleportTo(CrewPosts[i]);
                    }
                }
                CrewToPlace.clear();
            }

            if (PyramidPhase != PYRAMID_NOT_STARTED)
            {
                if (crewCheckTimer <= diff)
                {
                    // A fight on the way ends the walk and they would stay there for ever
                    SendCrewToPosts();
                    CheckEndDoor();
                    // Without Weegli nobody announces the trolls
                    if (PyramidPhase == PYRAMID_CAGES_OPEN && !GetCrewMember(CREW_WEEGLI) && IsCrewAtPost())
                        SetData(EVENT_PYRAMID, PYRAMID_ARRIVED_AT_STAIR);
                    crewCheckTimer = 2000;
                }
                else
                    crewCheckTimer -= diff;
            }

            switch (PyramidPhase)
            {
                case PYRAMID_NOT_STARTED:
                case PYRAMID_KILLED_ALL_TROLLS:
                case PYRAMID_CAGES_OPEN:
                    break;
                case PYRAMID_ARRIVED_AT_STAIR:
                    CrewPosts[CREW_WEEGLI] = WeegliPostTop;
                    SpawnPyramidWave(1);
                    SetData(EVENT_PYRAMID, PYRAMID_WAVE_1);
                    major_wave_Timer=120000;
                    minor_wave_Timer=0;
                    addGroupSize=2;
                    break;
                case PYRAMID_WAVE_1:
                    if (IsWaveAllDead())
                    {
                        SetData(EVENT_PYRAMID, PYRAMID_PRE_WAVE_2);
                        major_wave_Timer = 10000; //give players a few seconds before wave 2 starts to rebuff
                    }
                    else
                        if (minor_wave_Timer<diff)
                        {
                            SendAddsUpStairs(addGroupSize++);
                            minor_wave_Timer=10000;
                        }
                        else
                            minor_wave_Timer -= diff;
                    break;
                case PYRAMID_PRE_WAVE_2:
                    if (major_wave_Timer<diff)
                    {
                        // beginning 2nd wave!
                        SpawnPyramidWave(2);
                        SetData(EVENT_PYRAMID, PYRAMID_WAVE_2);
                        minor_wave_Timer = 0;
                        addGroupSize=2;
                    }
                    else
                        major_wave_Timer -= diff;
                    break;
                case PYRAMID_WAVE_2:
                    if (IsWaveAllDead())
                    {
                        SpawnPyramidWave(3);
                        SetData(EVENT_PYRAMID, PYRAMID_PRE_WAVE_3);
                        major_wave_Timer = 5000; //give NPCs time to return to their home spots
                    }
                    else
                        if (minor_wave_Timer<diff)
                        {
                            SendAddsUpStairs(addGroupSize++);
                            minor_wave_Timer=10000;
                        }
                        else
                            minor_wave_Timer -= diff;
                    break;
                case PYRAMID_PRE_WAVE_3:
                    if (major_wave_Timer<diff)
                    {
                        // move NPCs to bottom of stair
                        OrderCrew(CrewPostsBottom);
                        SetData(EVENT_PYRAMID, PYRAMID_WAVE_3);
                    }
                    else
                        major_wave_Timer -= diff;
                    break;
                case PYRAMID_WAVE_3:
                    if (IsWaveAllDead())
                        SetData(EVENT_PYRAMID, PYRAMID_KILLED_ALL_TROLLS); // moves the NPCs to their final positions
                    break;
            };
        }

        GuidList addsAtBase, movedadds;

        bool IsCrewMember(Creature const* creature) const
        {
            return std::find(std::begin(CrewEntries), std::end(CrewEntries), creature->GetEntry()) != std::end(CrewEntries);
        }

        // Only a living member
        Creature* GetCrewMember(Crew member) const
        {
            Creature* npc = instance->GetCreature(GetGuidData(CrewEntries[member]));
            return npc && npc->IsAlive() ? npc : nullptr;
        }

        void PrepareCrewMember(Creature* npc, Position const& post) const
        {
            npc->SetReactState(REACT_AGGRESSIVE);
            npc->SetFaction(FACTION_ESCORTEE_N_NEUTRAL_ACTIVE);
            npc->SetWalk(true);
            npc->SetHomePosition(post);
        }

        void OrderCrew(Position const (&posts)[CREW_MAX])
        {
            for (uint8 i = 0; i < CREW_MAX; ++i)
            {
                CrewPosts[i] = posts[i];
                if (Creature* npc = GetCrewMember(Crew(i)))
                {
                    PrepareCrewMember(npc, posts[i]);
                    if (!npc->IsInCombat() && !npc->IsInEvadeMode())
                        npc->GetMotionMaster()->MovePoint(1, posts[i]);
                }
            }
        }

        // Sends every member on who stands around away from his post. A fight on the way ends the walk and makes that place his home
        void SendCrewToPosts() const
        {
            for (uint8 i = 0; i < CREW_MAX; ++i)
            {
                Creature* npc = GetCrewMember(Crew(i));
                if (!npc || npc->IsInCombat() || npc->IsInEvadeMode() || !npc->IsStopped() || npc->GetExactDist(CrewPosts[i]) < 2.0f)
                    continue;

                npc->SetHomePosition(CrewPosts[i]);
                npc->GetMotionMaster()->MovePoint(1, CrewPosts[i]);
            }
        }

        // True as well when nobody of them is alive
        bool IsCrewAtPost() const
        {
            for (uint8 i = 0; i < CREW_MAX; ++i)
                if (Creature* npc = GetCrewMember(Crew(i)))
                    if (npc->IsInCombat() || npc->GetExactDist(CrewPosts[i]) > 2.0f)
                        return false;

            return true;
        }

        // Players can open the gate themselves when Weegli has not survived the battle
        void CheckEndDoor()
        {
            if (PyramidPhase != PYRAMID_KILLED_ALL_TROLLS || EndDoorOpen)
                return;

            GameObject* door = instance->GetGameObject(EndDoorGUID);
            if (!door)
                return;

            if (door->GetGoState() == GO_STATE_ACTIVE)
            {
                EndDoorOpen = true;
                door->SetFaction(FACTION_MONSTER); // nobody closes it again
                SaveToDB();
            }
            else
                door->SetFaction(GetCrewMember(CREW_WEEGLI) ? FACTION_MONSTER : 0);
        }

        // The group was away so long that the grid was unloaded: everybody who lives is in his cage again
        void ResetBattle()
        {
            BattleLost = false;
            if (PyramidPhase == PYRAMID_NOT_STARTED || PyramidPhase == PYRAMID_KILLED_ALL_TROLLS)
                return;

            SetData(EVENT_PYRAMID, PYRAMID_NOT_STARTED);

            for (GuidList* adds : { &addsAtBase, &movedadds })
            {
                for (ObjectGuid const& guid : *adds)
                    if (Creature* add = instance->GetCreature(guid))
                        add->DespawnOrUnsummon();
                adds->clear();
            }
            WaveTrolls.clear();

            for (uint8 i = 0; i < CREW_MAX; ++i)
                if (Creature* npc = GetCrewMember(Crew(i)))
                    if (npc->HasReactState(REACT_AGGRESSIVE))
                        npc->DespawnOrUnsummon(0, 2s);

            for (ObjectGuid const& guid : CageGUIDs)
                if (GameObject* cage = instance->GetGameObject(guid))
                    if (cage->GetGoState() == GO_STATE_ACTIVE)
                        cage->ResetDoorOrButton();
        }

        void SpawnPyramidWave(uint32 wave)
        {
            for (int i = 0; i < pyramidSpawnTotal; i++)
            {
                if (pyramidSpawns[i][0] == (float)wave && !(DeadTrolls & (uint64(1) << i)))
                {
                    Position pos = {pyramidSpawns[i][2], pyramidSpawns[i][3], 8.87f, 0};
                    TempSummon* ts = instance->SummonCreature(uint32(pyramidSpawns[i][1]), pos);
                    ts->GetMotionMaster()->MoveRandom(10);
                    addsAtBase.push_back(ts->GetGUID());
                    WaveTrolls[ts->GetGUID()] = i;
                }
            }
        }

        bool IsWaveAllDead()
        {
            for (GuidList::iterator itr = addsAtBase.begin(); itr != addsAtBase.end(); ++itr)
            {
                if (Creature* add = instance->GetCreature((*itr)))
                {
                    if (add->IsAlive())
                        return false;
                }
            }
            for (GuidList::iterator itr = movedadds.begin(); itr != movedadds.end(); ++itr)
            {
                if (Creature* add = instance->GetCreature(((*itr))))
                {
                    if (add->IsAlive())
                        return false;
                }
            }
            return true;
        }

        void SendAddsUpStairs(uint32 count)
        {
            //pop a add from list, send him up the stairs...
            for (uint32 addCount = 0; addCount<count && !addsAtBase.empty(); addCount++)
            {
                if (Creature* add = instance->GetCreature(*addsAtBase.begin()))
                {
                    add->GetMotionMaster()->MovePath(PATH_ADDS, false);
                    movedadds.push_back(add->GetGUID());
                }
                addsAtBase.erase(addsAtBase.begin());
            }
        }
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_zulfarrak_InstanceMapScript(map);
    }
};
}

void AddSC_instance_zulfarrak()
{
    using namespace Zulfarrak;
    new instance_zulfarrak();
}
