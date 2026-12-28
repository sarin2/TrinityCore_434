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
#include "blackrock_depths.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Log.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"

namespace BlackrockDepths
{
#define TIMER_TOMBOFTHESEVEN    30000
#define TIMER_TOMB_NEXT         2000
#define MAX_ENCOUNTER           6

enum Creatures
{
    NPC_GRIMSTONE           = 10096,
    NPC_ROCKNOT             = 9503,
    NPC_EMPEROR             = 9019,
    NPC_PHALANX             = 9502,
    NPC_ANGERREL            = 9035,
    NPC_DOPEREL             = 9040,
    NPC_HATEREL             = 9034,
    NPC_VILEREL             = 9036,
    NPC_SEETHREL            = 9038,
    NPC_GLOOMREL            = 9037,
    NPC_DOOMREL             = 9039,
    NPC_MAGMUS              = 9938,
    NPC_MOIRA               = 8929,
    NPC_COREN               = 23872
};

enum Texts
{
    SAY_MAGMUS_DOORS_OPEN   = 0
};

enum GameObjects
{
    GO_ARENA1               = 161525,
    GO_ARENA2               = 161522,
    GO_ARENA3               = 161524,
    GO_ARENA4               = 161523,
    GO_SHADOW_LOCK          = 161460,
    GO_SHADOW_MECHANISM     = 161461,
    GO_SHADOW_GIANT_DOOR    = 157923,
    GO_SHADOW_DUMMY         = 161516,
    GO_BAR_KEG_SHOT         = 170607,
    GO_BAR_KEG_TRAP         = 171941,
    GO_BAR_DOOR             = 170571,
    GO_TOMB_ENTER           = 170576,
    GO_TOMB_EXIT            = 170577,
    GO_LYCEUM               = 170558,
    GO_SF_N                 = 174745, // Shadowforge Brazier North
    GO_SF_S                 = 174744, // Shadowforge Brazier South
    GO_GOLEM_ROOM_N         = 170573, // Magmus door North
    GO_GOLEM_ROOM_S         = 170574, // Magmus door Soutsh
    GO_THRONE_ROOM          = 170575, // Throne door
    GO_SPECTRAL_CHALICE     = 164869,
    GO_CHEST_SEVEN          = 169243
};

enum Misc
{
    SPAWN_GROUP_TOMB_OF_SEVEN   = 679,
    ENCOUNTER_BIT_MAGMUS        = 17    // DungeonEncounter.dbc
};

Position const RingOfLawCenter = { 596.43f, -188.50f, -54.03f };
Position const RingOfLawPens[] =        // behind the gates of the animals and of the boss
{
    { 608.0f, -236.0f, -53.9f },
    { 644.3f, -176.0f, -53.7f }
};
Position const TombOfSevenCenter = { 1250.0f, -245.0f, -82.0f };

class instance_blackrock_depths : public InstanceMapScript
{
public:
    instance_blackrock_depths() : InstanceMapScript(BRDScriptName, 230) { }

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_blackrock_depths_InstanceMapScript(map);
    }

    struct instance_blackrock_depths_InstanceMapScript : public InstanceScript
    {
        instance_blackrock_depths_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            memset(&encounter, 0, sizeof(encounter));

            BarAleCount = 0;
            GhostKillCount = 0;
            TombTimer = TIMER_TOMBOFTHESEVEN;
            TombEventCounter = 0;
            TombBossDeadMask = 0;
            WipeCheckTimer = 2000;
            memset(&GolemDoorUsed, 0, sizeof(GolemDoorUsed));
        }

        uint32 encounter[MAX_ENCOUNTER];

        ObjectGuid GrimstoneGUID;
        ObjectGuid EmperorGUID;
        ObjectGuid PhalanxGUID;
        ObjectGuid MagmusGUID;
        ObjectGuid MoiraGUID;
        ObjectGuid CorenGUID;

        ObjectGuid GoArena1GUID;
        ObjectGuid GoArena2GUID;
        ObjectGuid GoArena3GUID;
        ObjectGuid GoArena4GUID;
        ObjectGuid GoShadowLockGUID;
        ObjectGuid GoShadowMechGUID;
        ObjectGuid GoShadowGiantGUID;
        ObjectGuid GoShadowDummyGUID;
        ObjectGuid GoBarKegGUID;
        ObjectGuid GoBarKegTrapGUID;
        ObjectGuid GoBarDoorGUID;
        ObjectGuid GoTombEnterGUID;
        ObjectGuid GoTombExitGUID;
        ObjectGuid GoLyceumGUID;
        ObjectGuid GoSFSGUID;
        ObjectGuid GoSFNGUID;
        ObjectGuid GoGolemNGUID;
        ObjectGuid GoGolemSGUID;
        ObjectGuid GoThroneGUID;
        ObjectGuid GoChestGUID;
        ObjectGuid GoSpectralChaliceGUID;

        uint32 BarAleCount;
        uint32 GhostKillCount;
        ObjectGuid TombBossGUIDs[7];
        ObjectGuid TombEventStarterGUID;
        uint32 TombTimer;
        uint32 TombEventCounter;
        uint32 TombBossDeadMask;
        uint32 WipeCheckTimer;
        bool GolemDoorUsed[2];

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case NPC_EMPEROR: EmperorGUID = creature->GetGUID(); break;
                case NPC_PHALANX:
                    PhalanxGUID = creature->GetGUID();
                    if (encounter[2] == DONE)
                        creature->SetFaction(FACTION_MONSTER);
                    break;
                case NPC_ROCKNOT:
                    // he was unloaded on his way to the keg, his ale has to be ordered again
                    if (encounter[2] == IN_PROGRESS)
                    {
                        encounter[2] = NOT_STARTED;
                        BarAleCount = 0;
                    }
                    break;
                case NPC_GRIMSTONE: GrimstoneGUID = creature->GetGUID(); break;
                case NPC_MOIRA: MoiraGUID = creature->GetGUID(); break;
                case NPC_COREN: CorenGUID = creature->GetGUID(); break;
                case NPC_ANGERREL: TombBossGUIDs[0] = creature->GetGUID(); break;
                case NPC_SEETHREL: TombBossGUIDs[1] = creature->GetGUID(); break;
                case NPC_DOPEREL: TombBossGUIDs[2] = creature->GetGUID(); break;
                case NPC_GLOOMREL: TombBossGUIDs[3] = creature->GetGUID(); break;
                case NPC_VILEREL: TombBossGUIDs[4] = creature->GetGUID(); break;
                case NPC_HATEREL: TombBossGUIDs[5] = creature->GetGUID(); break;
                case NPC_DOOMREL: TombBossGUIDs[6] = creature->GetGUID(); break;
                case NPC_MAGMUS:
                    MagmusGUID = creature->GetGUID();
                    if (!creature->IsAlive())
                        HandleGameObject(GetGuidData(DATA_THRONE_DOOR), true); // if Magmus is dead open door to last boss
                    else if (encounter[5] == IN_PROGRESS)
                        SetData(TYPE_IRON_HALL, NOT_STARTED);
                    break;
            }
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case GO_ARENA1: GoArena1GUID = go->GetGUID(); break;
                case GO_ARENA2: GoArena2GUID = go->GetGUID(); break;
                case GO_ARENA3:
                    GoArena3GUID = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, encounter[0] == DONE, go);
                    break;
                case GO_ARENA4:
                    GoArena4GUID = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, encounter[0] != IN_PROGRESS, go);
                    break;
                case GO_SHADOW_LOCK: GoShadowLockGUID = go->GetGUID(); break;
                case GO_SHADOW_MECHANISM: GoShadowMechGUID = go->GetGUID(); break;
                case GO_SHADOW_GIANT_DOOR: GoShadowGiantGUID = go->GetGUID(); break;
                case GO_SHADOW_DUMMY: GoShadowDummyGUID = go->GetGUID(); break;
                case GO_BAR_KEG_SHOT:
                    GoBarKegGUID = go->GetGUID();
                    if (encounter[2] == DONE)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_BAR_KEG_TRAP: GoBarKegTrapGUID = go->GetGUID(); break;
                case GO_BAR_DOOR:
                    GoBarDoorGUID = go->GetGUID();
                    if (encounter[2] == DONE)
                        go->SetGoState(GO_STATE_ACTIVE_ALTERNATIVE);
                    break;
                case GO_TOMB_ENTER: GoTombEnterGUID = go->GetGUID(); break;
                case GO_TOMB_EXIT:
                    GoTombExitGUID = go->GetGUID();
                    if (GhostKillCount >= 7)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    else
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_LYCEUM: GoLyceumGUID = go->GetGUID(); break;
                case GO_SF_S: GoSFSGUID = go->GetGUID(); break;
                case GO_SF_N: GoSFNGUID = go->GetGUID(); break;
                case GO_GOLEM_ROOM_N:
                    GoGolemNGUID = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, IsGolemDoorOpen(0), go);
                    break;
                case GO_GOLEM_ROOM_S:
                    GoGolemSGUID = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, IsGolemDoorOpen(1), go);
                    break;
                case GO_THRONE_ROOM:
                    GoThroneGUID = go->GetGUID();
                    // his credit counts too, the death of Magmus is missing in older saves
                    if (encounter[5] == DONE || (GetCompletedEncounterMask() & (1 << ENCOUNTER_BIT_MAGMUS)))
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_CHEST_SEVEN: GoChestGUID = go->GetGUID(); break;
                case GO_SPECTRAL_CHALICE: GoSpectralChaliceGUID = go->GetGUID(); break;
            }
        }

        void SetGuidData(uint32 type, ObjectGuid data) override
        {
            TC_LOG_DEBUG("scripts", "Instance Blackrock Depths: SetGuidData update (Type: %u Data %s)", type, data.ToString().c_str());

            switch (type)
            {
            case DATA_EVENSTARTER:
                TombEventStarterGUID = data;
                if (!TombEventStarterGUID)
                    TombOfSevenReset();//reset
                else
                    TombOfSevenStart();//start
                break;
            }
        }

        void SetData(uint32 type, uint32 data) override
        {
            TC_LOG_DEBUG("scripts", "Instance Blackrock Depths: SetData update (Type: %u Data %u)", type, data);

            switch (type)
            {
                case TYPE_RING_OF_LAW:
                    encounter[0] = data;
                    HandleGameObject(GoArena1GUID, false);                  // animals
                    HandleGameObject(GoArena2GUID, false);                  // boss
                    HandleGameObject(GoArena3GUID, data == DONE);           // exit
                    HandleGameObject(GoArena4GUID, data != IN_PROGRESS);    // entrance
                    break;
                case TYPE_VAULT:
                    encounter[1] = data;
                    break;
                case TYPE_BAR:
                    if (data == SPECIAL)
                        ++BarAleCount;
                    else
                        encounter[2] = data;
                    break;
                case TYPE_TOMB_OF_SEVEN:
                    encounter[3] = data;
                    break;
                case TYPE_LYCEUM:
                    encounter[4] = data;
                    UpdateGolemDoors();
                    if (data == DONE)
                        if (Creature* magmus = instance->GetCreature(MagmusGUID))
                            if (magmus->IsAlive())
                                magmus->AI()->Talk(SAY_MAGMUS_DOORS_OPEN);
                    break;
                case TYPE_IRON_HALL:
                    if (encounter[5] == DONE)
                        return;
                    encounter[5] = data;
                    // the hall is closed as long as Magmus fights
                    UpdateGolemDoors();
                    if (data == DONE)
                        HandleGameObject(GoThroneGUID, true);
                    break;
                case DATA_GOLEM_DOOR_N:
                    GolemDoorUsed[0] = true;
                    UpdateGolemDoors();
                    break;
                case DATA_GOLEM_DOOR_S:
                    GolemDoorUsed[1] = true;
                    UpdateGolemDoors();
                    break;
                case DATA_GHOSTKILL:
                    // the dead ghosts are counted in OnUnitDeath
                    break;
            }

            if (data == DONE || GhostKillCount >= 7 || type == TYPE_LYCEUM)
            {
                OUT_SAVE_INST_DATA;
                SaveToDB();
                OUT_SAVE_INST_DATA_COMPLETE;
            }
        }

        bool IsGolemDoorOpen(uint8 door) const
        {
            return encounter[5] != IN_PROGRESS && (encounter[4] == DONE || GolemDoorUsed[door]);
        }

        void UpdateGolemDoors()
        {
            HandleGameObject(GoGolemNGUID, IsGolemDoorOpen(0));
            HandleGameObject(GoGolemSGUID, IsGolemDoorOpen(1));
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case TYPE_RING_OF_LAW:
                    return encounter[0];
                case TYPE_VAULT:
                    return encounter[1];
                case TYPE_BAR:
                    if (encounter[2] == IN_PROGRESS && BarAleCount == 3)
                        return SPECIAL;
                    else
                        return encounter[2];
                case TYPE_TOMB_OF_SEVEN:
                    return encounter[3];
                case TYPE_LYCEUM:
                    return encounter[4];
                case TYPE_IRON_HALL:
                    return encounter[5];
                case DATA_GHOSTKILL:
                    return GhostKillCount;
                case DATA_GOLEM_DOOR_N:
                    return GolemDoorUsed[0] ? DONE : NOT_STARTED;
                case DATA_GOLEM_DOOR_S:
                    return GolemDoorUsed[1] ? DONE : NOT_STARTED;
            }
            return 0;
        }

        ObjectGuid GetGuidData(uint32 data) const override
        {
            switch (data)
            {
                case DATA_EMPEROR:
                    return EmperorGUID;
                case DATA_PHALANX:
                    return PhalanxGUID;
                case DATA_MOIRA:
                    return MoiraGUID;
                case DATA_COREN:
                    return CorenGUID;
                case DATA_ARENA1:
                    return GoArena1GUID;
                case DATA_ARENA2:
                    return GoArena2GUID;
                case DATA_ARENA3:
                    return GoArena3GUID;
                case DATA_ARENA4:
                    return GoArena4GUID;
                case DATA_GO_BAR_KEG:
                    return GoBarKegGUID;
                case DATA_GO_BAR_KEG_TRAP:
                    return GoBarKegTrapGUID;
                case DATA_GO_BAR_DOOR:
                    return GoBarDoorGUID;
                case DATA_EVENSTARTER:
                    return TombEventStarterGUID;
                case DATA_SF_BRAZIER_N:
                    return GoSFNGUID;
                case DATA_SF_BRAZIER_S:
                    return GoSFSGUID;
                case DATA_THRONE_DOOR:
                    return GoThroneGUID;
                case DATA_GOLEM_DOOR_N:
                    return GoGolemNGUID;
                case DATA_GOLEM_DOOR_S:
                    return GoGolemSGUID;
                case DATA_GO_CHALICE:
                    return GoSpectralChaliceGUID;
            }
            return ObjectGuid::Empty;
        }

        std::string GetSaveData() override
        {
            std::ostringstream saveStream;
            saveStream << encounter[0] << ' ' << encounter[1] << ' ' << encounter[2] << ' '
                << encounter[3] << ' ' << encounter[4] << ' ' << encounter[5] << ' ' << GhostKillCount;
            return saveStream.str();
        }

        void Load(char const* in) override
        {
            if (!in)
            {
                OUT_LOAD_INST_DATA_FAIL;
                return;
            }

            OUT_LOAD_INST_DATA(in);

            std::istringstream loadStream(in);
            loadStream >> encounter[0] >> encounter[1] >> encounter[2] >> encounter[3]
            >> encounter[4] >> encounter[5] >> GhostKillCount;

            // the first brazier of the Lyceum stays lit
            for (uint8 i = 0; i < MAX_ENCOUNTER; ++i)
                if (encounter[i] == IN_PROGRESS && i != 4)
                    encounter[i] = NOT_STARTED;
            if (GhostKillCount > 0 && GhostKillCount < 7)
                GhostKillCount = 0;//reset tomb of seven event
            if (GhostKillCount >= 7)
            {
                GhostKillCount = 7;
                encounter[3] = DONE;
            }

            OUT_LOAD_INST_DATA_COMPLETE;
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (encounter[3] == DONE || unit->GetTypeId() != TYPEID_UNIT)
                return;

            for (uint8 i = 0; i < 7; ++i)
            {
                if (TombBossGUIDs[i] != unit->GetGUID())
                    continue;

                TombBossDeadMask |= 1 << i;
                GhostKillCount = CountDeadTombBosses();
                // the next one follows at once when the last one who came is dead
                if (i == TombEventCounter)
                    TombTimer = std::min<uint32>(TombTimer, TIMER_TOMB_NEXT);
            }
        }

        uint32 CountDeadTombBosses() const
        {
            uint32 count = 0;
            for (uint8 i = 0; i < 7; ++i)
                if (TombBossDeadMask & (1 << i))
                    ++count;
            return count;
        }

        bool HasAlivePlayerNear(Position const& center, float distance) const
        {
            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsAlive() && player->IsWithinDist3d(&center, distance))
                        return true;

            return false;
        }

        bool HasAlivePlayerInRing() const
        {
            if (HasAlivePlayerNear(RingOfLawCenter, 45.0f))
                return true;

            for (Position const& pen : RingOfLawPens)
                if (HasAlivePlayerNear(pen, 15.0f))
                    return true;

            return false;
        }

        // Nobody is left in the ring: it can be tried again
        void CheckRingOfLaw()
        {
            Creature* grimstone = instance->GetCreature(GrimstoneGUID);
            if (grimstone && HasAlivePlayerInRing())
                return;

            if (grimstone)
                grimstone->AI()->DoAction(ACTION_RING_OF_LAW_FAILED);
            SetData(TYPE_RING_OF_LAW, NOT_STARTED);
        }

        void TombOfSevenEvent()
        {
            if (GhostKillCount < 7 && TombBossGUIDs[TombEventCounter])
            {
                if (Creature* boss = instance->GetCreature(TombBossGUIDs[TombEventCounter]))
                {
                    boss->SetFaction(FACTION_DARK_IRON_DWARVES);
                    boss->SetImmuneToPC(false);
                    if (Unit* target = boss->SelectNearestTarget(500))
                        boss->AI()->AttackStart(target);
                }
            }
        }

        // One of the Seven died in an unfinished try and the instance was loaded again
        bool IsTombBossMissing() const
        {
            for (ObjectGuid const& guid : TombBossGUIDs)
            {
                Creature* boss = instance->GetCreature(guid);
                if (!boss || !boss->IsAlive())
                    return true;
            }

            return false;
        }

        void TombOfSevenReset()
        {
            HandleGameObject(GoTombExitGUID, false);//event reseted, close exit door
            HandleGameObject(GoTombEnterGUID, true);//event reseted, open entrance door
            for (ObjectGuid const& guid : TombBossGUIDs)
            {
                Creature* boss = instance->GetCreature(guid);
                if (!boss || !boss->IsAlive())
                    continue;

                boss->SetFaction(FACTION_FRIENDLY);
                boss->SetImmuneToPC(true);
                if (boss->GetEntry() == NPC_DOOMREL)
                    boss->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
            }
            // the dead come back, also when their bodies are gone already
            instance->SpawnGroupSpawn(SPAWN_GROUP_TOMB_OF_SEVEN, true);
            TombBossDeadMask = 0;
            GhostKillCount = 0;
            TombEventStarterGUID.Clear();
            TombEventCounter = 0;
            TombTimer = TIMER_TOMBOFTHESEVEN;
            SetData(TYPE_TOMB_OF_SEVEN, NOT_STARTED);
        }

        void TombOfSevenStart()
        {
            HandleGameObject(GoTombExitGUID, false);//event started, close exit door
            HandleGameObject(GoTombEnterGUID, false);//event started, close entrance door
            SetData(TYPE_TOMB_OF_SEVEN, IN_PROGRESS);
            TombOfSevenEvent();
        }

        void TombOfSevenEnd()
        {
            DoRespawnGameObject(GoChestGUID, DAY);
            HandleGameObject(GoTombExitGUID, true);//event done, open exit door
            HandleGameObject(GoTombEnterGUID, true);//event done, open entrance door
            TombEventStarterGUID.Clear();
            SetData(TYPE_TOMB_OF_SEVEN, DONE);
        }

        void Update(uint32 diff) override
        {
            if (WipeCheckTimer <= diff)
            {
                WipeCheckTimer = 2000;
                if (encounter[0] == IN_PROGRESS)
                    CheckRingOfLaw();
                if (TombEventStarterGUID)
                {
                    if (GhostKillCount < 7 && !HasAlivePlayerNear(TombOfSevenCenter, 70.0f))
                        TombOfSevenReset();
                }
                else if (encounter[3] != DONE && HasAlivePlayerNear(TombOfSevenCenter, 100.0f) && IsTombBossMissing())
                    TombOfSevenReset();
            } else WipeCheckTimer -= diff;

            if (TombEventStarterGUID && GhostKillCount < 7)
            {
                if (TombTimer <= diff)
                {
                    TombTimer = TIMER_TOMBOFTHESEVEN;
                    if (TombEventCounter < 6)
                    {
                        ++TombEventCounter;
                        TombOfSevenEvent();
                    }
                } else TombTimer -= diff;
            }
            if (GhostKillCount >= 7 && TombEventStarterGUID)
                TombOfSevenEnd();
        }
    };
};
}

void AddSC_instance_blackrock_depths()
{
    using namespace BlackrockDepths;
    new instance_blackrock_depths();
}
