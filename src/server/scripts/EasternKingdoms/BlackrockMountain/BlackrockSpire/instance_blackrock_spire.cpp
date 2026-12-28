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
#include "blackrock_spire.h"
#include "CellImpl.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"

namespace BlackrockSpire
{
//uint32 const DragonspireRunes[7] = { GO_HALL_RUNE_1, GO_HALL_RUNE_2, GO_HALL_RUNE_3, GO_HALL_RUNE_4, GO_HALL_RUNE_5, GO_HALL_RUNE_6, GO_HALL_RUNE_7 };

uint32 const DragonspireMobs[3] = { NPC_BLACKHAND_DREADWEAVER, NPC_BLACKHAND_SUMMONER, NPC_BLACKHAND_VETERAN };

enum EventIds
{
    EVENT_DARGONSPIRE_ROOM_STORE           = 1,
    EVENT_DARGONSPIRE_ROOM_CHECK           = 2,
    EVENT_UROK_DOOMHOWL_SPAWNS_1           = 3,
    EVENT_UROK_DOOMHOWL_SPAWNS_2           = 4,
    EVENT_UROK_DOOMHOWL_SPAWNS_3           = 5,
    EVENT_UROK_DOOMHOWL_SPAWNS_4           = 6,
    EVENT_UROK_DOOMHOWL_SPAWNS_5           = 7,
    EVENT_UROK_DOOMHOWL_SPAWN_IN           = 8,
    EVENT_CHECK_WIPE                       = 9,
    EVENT_ROOKERY_WAVE                     = 10,
    EVENT_ROOKERY_CHECK                    = 11
};

enum RookeryTexts
{
    SAY_HATCHER_INTRUDERS                  = 0,
    SAY_SOLAKAR_SPAWN                      = 0
};

Position const StadiumCenter = { 155.0f, -420.0f, 110.5f };
float const StadiumEntranceX = 109.0f;
Position const RookeryCenter = { 88.0f, -297.0f, 91.5f };
Position const RookerySpawnLoc[2] =
{
    { 119.0f, -257.4f, 91.56f, 3.14159f },
    { 119.0f, -260.6f, 91.56f, 3.14159f }
};
uint8 const MAX_ROOKERY_WAVES = 5;

class instance_blackrock_spire : public InstanceMapScript
{
public:
    instance_blackrock_spire() : InstanceMapScript(BRSScriptName, 229) { }

    struct instance_blackrock_spireMapScript : public InstanceScript
    {
        instance_blackrock_spireMapScript(InstanceMap* map) : InstanceScript(map)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            Events.ScheduleEvent(EVENT_CHECK_WIPE, 2000);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case NPC_HIGHLORD_OMOKK:
                    HighlordOmokk = creature->GetGUID();
                    break;
                case NPC_SHADOW_HUNTER_VOSHGAJIN:
                    ShadowHunterVoshgajin = creature->GetGUID();
                    break;
                case NPC_WARMASTER_VOONE:
                    WarMasterVoone = creature->GetGUID();
                    break;
                case NPC_MOTHER_SMOLDERWEB:
                    MotherSmolderweb = creature->GetGUID();
                    break;
                case NPC_UROK_DOOMHOWL:
                    UrokDoomhowl = creature->GetGUID();
                    break;
                case NPC_QUARTERMASTER_ZIGRIS:
                    QuartermasterZigris = creature->GetGUID();
                    break;
                case NPC_GIZRUL_THE_SLAVENER:
                    GizrultheSlavener = creature->GetGUID();
                    break;
                case NPC_HALYCON:
                    Halycon = creature->GetGUID();
                    break;
                case NPC_OVERLORD_WYRMTHALAK:
                    OverlordWyrmthalak = creature->GetGUID();
                    break;
                case NPC_PYROGAURD_EMBERSEER:
                    PyroguardEmberseer = creature->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        creature->DespawnOrUnsummon(0, 24h * 7);
                    break;
                case NPC_WARCHIEF_REND_BLACKHAND:
                    WarchiefRendBlackhand = creature->GetGUID();
                    if (GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE)
                        creature->DespawnOrUnsummon(0, 24h * 7);
                    break;
                case NPC_GYTH:
                    Gyth = creature->GetGUID();
                    break;
                case NPC_THE_BEAST:
                    TheBeast = creature->GetGUID();
                    break;
                case NPC_GENERAL_DRAKKISATH:
                    GeneralDrakkisath = creature->GetGUID();
                    break;
                case NPC_LORD_VICTOR_NEFARIUS:
                    LordVictorNefarius = creature->GetGUID();
                    if (GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE)
                        creature->DespawnOrUnsummon(0, 24h * 7);
                    break;
                case NPC_SCARSHIELD_INFILTRATOR:
                    ScarshieldInfiltrator = creature->GetGUID();
                    break;
                case NPC_ROOKERY_WHELP:
                    if (GetBossState(DATA_SOLAKAR_FLAMEWREATH) == IN_PROGRESS)
                        RookeryWhelps.push_back(creature->GetGUID());
                    break;
             }
         }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case GO_WHELP_SPAWNER:
                    go->CastSpell(nullptr, SPELL_SUMMON_ROOKERY_WHELP);
                    break;
                case GO_EMBERSEER_IN:
                    go_emberseerin = go->GetGUID();
                    if (GetBossState(DATA_DRAGONSPIRE_ROOM) == DONE)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_DOORS:
                    go_doors = go->GetGUID();
                    if (GetBossState(DATA_DRAGONSPIRE_ROOM) == DONE)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_EMBERSEER_OUT:
                    go_emberseerout = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                case GO_HALL_RUNE_1:
                    go_roomrunes[0] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_1) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_2:
                    go_roomrunes[1] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_2) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_3:
                    go_roomrunes[2] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_3) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_4:
                    go_roomrunes[3] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_4) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_5:
                    go_roomrunes[4] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_5) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_6:
                    go_roomrunes[5] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_6) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_HALL_RUNE_7:
                    go_roomrunes[6] = go->GetGUID();
                    if (GetBossState(DATA_HALL_RUNE_7) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_1:
                    go_emberseerrunes[0] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_2:
                    go_emberseerrunes[1] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_3:
                    go_emberseerrunes[2] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_4:
                    go_emberseerrunes[3] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_5:
                    go_emberseerrunes[4] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_6:
                    go_emberseerrunes[5] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_EMBERSEER_RUNE_7:
                    go_emberseerrunes[6] = go->GetGUID();
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == DONE)
                        HandleGameObject(ObjectGuid::Empty, false, go);
                    break;
                case GO_PORTCULLIS_ACTIVE:
                    go_portcullis_active = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, IsStadiumEntranceOpen(), go);
                    break;
                case GO_PORTCULLIS_TOBOSSROOMS:
                    go_portcullis_tobossrooms = go->GetGUID();
                    if (GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE)
                        HandleGameObject(ObjectGuid::Empty, true, go);
                    break;
                default:
                    break;
            }
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            switch (type)
            {
                case DATA_HIGHLORD_OMOKK:
                case DATA_SHADOW_HUNTER_VOSHGAJIN:
                case DATA_WARMASTER_VOONE:
                case DATA_MOTHER_SMOLDERWEB:
                case DATA_UROK_DOOMHOWL:
                case DATA_QUARTERMASTER_ZIGRIS:
                case DATA_GIZRUL_THE_SLAVENER:
                case DATA_HALYCON:
                case DATA_OVERLORD_WYRMTHALAK:
                case DATA_PYROGAURD_EMBERSEER:
                case DATA_THE_BEAST:
                case DATA_GENERAL_DRAKKISATH:
                case DATA_DRAGONSPIRE_ROOM:
                    break;
                case DATA_WARCHIEF_REND_BLACKHAND:
                case DATA_GYTH:
                    HandleGameObject(go_portcullis_active, IsStadiumEntranceOpen());
                    HandleGameObject(go_portcullis_tobossrooms, GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE);
                    break;
                default:
                    break;
            }

             return true;
        }

        // The way into the arena is closed as long as there is a fight
        bool IsStadiumEntranceOpen() const
        {
            return GetBossState(DATA_GYTH) != IN_PROGRESS && GetBossState(DATA_WARCHIEF_REND_BLACKHAND) != IN_PROGRESS;
        }

        void StartStadium()
        {
            if (GetBossState(DATA_GYTH) == IN_PROGRESS || GetBossState(DATA_GYTH) == DONE || GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE)
                return;

            Creature* victor = instance->GetCreature(LordVictorNefarius);
            if (!victor || !SetBossState(DATA_GYTH, IN_PROGRESS))
                return;

            victor->AI()->DoAction(ACTION_START_STADIUM);
        }

        // Nobody is left in the arena: Rend and Nefarius wait for the next challengers
        void StadiumFailed()
        {
            SetBossState(DATA_GYTH, FAIL);
            // Rend is dead already: Gyth stays in the arena for the next try
            if (GetBossState(DATA_WARCHIEF_REND_BLACKHAND) == DONE)
            {
                SetBossState(DATA_GYTH, NOT_STARTED);
                return;
            }

            if (Creature* victor = instance->GetCreature(LordVictorNefarius))
                victor->AI()->DoAction(ACTION_STADIUM_FAILED);
            if (Creature* rend = instance->GetCreature(WarchiefRendBlackhand))
                rend->AI()->DoAction(ACTION_STADIUM_FAILED);
            SetBossState(DATA_GYTH, NOT_STARTED);
        }

        // Father Flame was opened
        void StartRookery()
        {
            if (GetBossState(DATA_SOLAKAR_FLAMEWREATH) == IN_PROGRESS || GetBossState(DATA_SOLAKAR_FLAMEWREATH) == DONE)
                return;

            SetBossState(DATA_SOLAKAR_FLAMEWREATH, IN_PROGRESS);
            RookeryDefenders.clear();
            RookeryWhelps.clear();
            RookeryWave = 0;
            Events.ScheduleEvent(EVENT_ROOKERY_WAVE, 3000);
            Events.ScheduleEvent(EVENT_ROOKERY_CHECK, 5000);
        }

        void SendRookeryWave()
        {
            if (RookeryWave == MAX_ROOKERY_WAVES)
            {
                if (Creature* solakar = SummonRookeryDefender(NPC_SOLAKAR_FLAMEWREATH, 0))
                    solakar->AI()->Talk(SAY_SOLAKAR_SPAWN);
                return;
            }

            SummonRookeryDefender(NPC_ROOKERY_GUARDIAN, 0);
            if (Creature* hatcher = SummonRookeryDefender(NPC_ROOKERY_HATCHER, 1))
                if (!RookeryWave)
                    hatcher->AI()->Talk(SAY_HATCHER_INTRUDERS);

            ++RookeryWave;
            Events.ScheduleEvent(EVENT_ROOKERY_WAVE, 30000);
        }

        Creature* SummonRookeryDefender(uint32 entry, uint8 position)
        {
            Creature* defender = instance->SummonCreature(entry, RookerySpawnLoc[position]);
            if (!defender)
                return nullptr;

            RookeryDefenders.push_back(defender->GetGUID());
            if (Player* player = defender->SelectNearestPlayer(150.0f))
                defender->AI()->AttackStart(player);
            return defender;
        }

        uint32 CountRookeryDefenders() const
        {
            return std::count_if(RookeryDefenders.begin(), RookeryDefenders.end(), [this](ObjectGuid const& guid)
            {
                Creature* defender = instance->GetCreature(guid);
                return defender && defender->IsAlive();
            });
        }

        // Nobody stands idle while there are intruders
        void UpdateRookeryDefenders()
        {
            for (ObjectGuid const& guid : RookeryDefenders)
            {
                Creature* defender = instance->GetCreature(guid);
                if (!defender || !defender->IsAlive() || defender->IsInCombat() || defender->IsInEvadeMode())
                    continue;

                if (Player* player = defender->SelectNearestPlayer(150.0f))
                    defender->AI()->AttackStart(player);
            }
        }

        // Nobody is left in the rookery: Father Flame can be opened again
        void RookeryFailed()
        {
            Events.CancelEvent(EVENT_ROOKERY_WAVE);
            Events.CancelEvent(EVENT_ROOKERY_CHECK);
            for (GuidVector* list : { &RookeryDefenders, &RookeryWhelps })
            {
                for (ObjectGuid const& guid : *list)
                    if (Creature* defender = instance->GetCreature(guid))
                        if (defender->IsAlive())
                            defender->DespawnOrUnsummon();
                list->clear();
            }
            SetBossState(DATA_SOLAKAR_FLAMEWREATH, FAIL);
            SetBossState(DATA_SOLAKAR_FLAMEWREATH, NOT_STARTED);
        }

        bool HasAlivePlayerNear(Position const& center, float distance, float minX = 0.0f) const
        {
            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    if (player->IsAlive() && player->GetPositionX() > minX && player->IsWithinDist3d(&center, distance))
                        return true;

            return false;
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (unit->GetTypeId() == TYPEID_PLAYER && GetBossState(DATA_GYTH) == IN_PROGRESS)
                if (Creature* victor = instance->GetCreature(LordVictorNefarius))
                    victor->AI()->DoAction(ACTION_PLAYER_DIED);

            if (unit->GetEntry() == NPC_SOLAKAR_FLAMEWREATH)
                SetBossState(DATA_SOLAKAR_FLAMEWREATH, DONE);
        }

        void ProcessEvent(WorldObject* /*obj*/, uint32 eventId, WorldObject* /*invoker*/) override
        {
            switch (eventId)
            {
                case EVENT_PYROGUARD_EMBERSEER:
                    if (GetBossState(DATA_PYROGAURD_EMBERSEER) == NOT_STARTED)
                    {
                        if (Creature* Emberseer = instance->GetCreature(PyroguardEmberseer))
                            Emberseer->AI()->SetData(1, 1);
                    }
                    break;
                case EVENT_UROK_DOOMHOWL:
                    if (GetBossState(NPC_UROK_DOOMHOWL) == NOT_STARTED)
                    {

                    }
                    break;
                default:
                    break;
            }
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case AREATRIGGER:
                    if (data == AREATRIGGER_DRAGONSPIRE_HALL)
                    {
                        if (GetBossState(DATA_DRAGONSPIRE_ROOM) != DONE)
                            Events.ScheduleEvent(EVENT_DARGONSPIRE_ROOM_STORE, 1000);
                    }
                    else if (data == AREATRIGGER_BLACKROCK_STADIUM)
                        StartStadium();
                    break;
                case DATA_SOLAKAR_FLAMEWREATH:
                    if (data == IN_PROGRESS)
                        StartRookery();
                    break;
                default:
                    break;
            }
        }

        ObjectGuid GetGuidData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_HIGHLORD_OMOKK:
                    return HighlordOmokk;
                case DATA_SHADOW_HUNTER_VOSHGAJIN:
                    return ShadowHunterVoshgajin;
                case DATA_WARMASTER_VOONE:
                    return WarMasterVoone;
                case DATA_MOTHER_SMOLDERWEB:
                    return MotherSmolderweb;
                case DATA_UROK_DOOMHOWL:
                    return UrokDoomhowl;
                case DATA_QUARTERMASTER_ZIGRIS:
                    return QuartermasterZigris;
                case DATA_GIZRUL_THE_SLAVENER:
                    return GizrultheSlavener;
                case DATA_HALYCON:
                    return Halycon;
                case DATA_OVERLORD_WYRMTHALAK:
                    return OverlordWyrmthalak;
                case DATA_PYROGAURD_EMBERSEER:
                    return PyroguardEmberseer;
                case DATA_WARCHIEF_REND_BLACKHAND:
                    return WarchiefRendBlackhand;
                case DATA_GYTH:
                    return Gyth;
                case DATA_THE_BEAST:
                    return TheBeast;
                case DATA_GENERAL_DRAKKISATH:
                    return GeneralDrakkisath;
                case DATA_SCARSHIELD_INFILTRATOR:
                    return ScarshieldInfiltrator;
                case GO_EMBERSEER_IN:
                    return go_emberseerin;
                case GO_DOORS:
                    return go_doors;
                case GO_EMBERSEER_OUT:
                    return go_emberseerout;
                case GO_HALL_RUNE_1:
                    return go_roomrunes[0];
                case GO_HALL_RUNE_2:
                    return go_roomrunes[1];
                case GO_HALL_RUNE_3:
                    return go_roomrunes[2];
                case GO_HALL_RUNE_4:
                    return go_roomrunes[3];
                case GO_HALL_RUNE_5:
                    return go_roomrunes[4];
                case GO_HALL_RUNE_6:
                    return go_roomrunes[5];
                case GO_HALL_RUNE_7:
                    return go_roomrunes[6];
                case GO_EMBERSEER_RUNE_1:
                    return go_emberseerrunes[0];
                case GO_EMBERSEER_RUNE_2:
                    return go_emberseerrunes[1];
                case GO_EMBERSEER_RUNE_3:
                    return go_emberseerrunes[2];
                case GO_EMBERSEER_RUNE_4:
                    return go_emberseerrunes[3];
                case GO_EMBERSEER_RUNE_5:
                    return go_emberseerrunes[4];
                case GO_EMBERSEER_RUNE_6:
                    return go_emberseerrunes[5];
                case GO_EMBERSEER_RUNE_7:
                    return go_emberseerrunes[6];
                case GO_PORTCULLIS_ACTIVE:
                    return go_portcullis_active;
                case GO_PORTCULLIS_TOBOSSROOMS:
                    return go_portcullis_tobossrooms;
                default:
                    break;
            }
            return ObjectGuid::Empty;
        }

        void Update(uint32 diff) override
        {
            Events.Update(diff);

            while (uint32 eventId = Events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_CHECK_WIPE:
                        if (GetBossState(DATA_GYTH) == IN_PROGRESS && !HasAlivePlayerNear(StadiumCenter, 70.0f, StadiumEntranceX))
                            StadiumFailed();
                        if (GetBossState(DATA_SOLAKAR_FLAMEWREATH) == IN_PROGRESS && !HasAlivePlayerNear(RookeryCenter, 75.0f))
                            RookeryFailed();
                        Events.ScheduleEvent(EVENT_CHECK_WIPE, 2000);
                        break;
                    case EVENT_ROOKERY_WAVE:
                        // the next ones have to wait if the rookery is full
                        if (CountRookeryDefenders() >= 6)
                            Events.ScheduleEvent(EVENT_ROOKERY_WAVE, 5000);
                        else
                            SendRookeryWave();
                        break;
                    case EVENT_ROOKERY_CHECK:
                        if (GetBossState(DATA_SOLAKAR_FLAMEWREATH) != IN_PROGRESS)
                            break;
                        UpdateRookeryDefenders();
                        Events.ScheduleEvent(EVENT_ROOKERY_CHECK, 3000);
                        break;
                    case EVENT_DARGONSPIRE_ROOM_STORE:
                        Dragonspireroomstore();
                        Events.ScheduleEvent(EVENT_DARGONSPIRE_ROOM_CHECK, 3000);
                        break;
                    case EVENT_DARGONSPIRE_ROOM_CHECK:
                        Dragonspireroomcheck();
                        if ((GetBossState(DATA_DRAGONSPIRE_ROOM) != DONE))
                            Events.ScheduleEvent(EVENT_DARGONSPIRE_ROOM_CHECK, 3000);
                        break;
                    default:
                         break;
                }
            }
        }

        void Dragonspireroomstore()
        {
            for (uint8 i = 0; i < 7; ++i)
            {
                // Refresh the creature list
                runecreaturelist[i].clear();

                if (GameObject* rune = instance->GetGameObject(go_roomrunes[i]))
                {
                    for (uint8 j = 0; j < 3; ++j)
                    {
                        std::list<Creature*> creatureList;
                        GetCreatureListWithEntryInGrid(creatureList, rune, DragonspireMobs[j], 15.0f);
                        for (std::list<Creature*>::iterator itr = creatureList.begin(); itr != creatureList.end(); ++itr)
                        {
                            if (Creature* creature = *itr)
                                runecreaturelist[i].push_back(creature->GetGUID());
                        }
                    }
                }
            }
        }

        void Dragonspireroomcheck()
        {
            Creature* mob = nullptr;
            GameObject* rune = nullptr;

            for (uint8 i = 0; i < 7; ++i)
            {
                bool _mobAlive = false;
                rune = instance->GetGameObject(go_roomrunes[i]);
                if (!rune)
                    continue;

                if (rune->GetGoState() == GO_STATE_ACTIVE)
                {
                    for (ObjectGuid const& guid : runecreaturelist[i])
                    {
                        mob = instance->GetCreature(guid);
                        if (mob && mob->IsAlive())
                            _mobAlive = true;
                    }
                }

                if (!_mobAlive && rune->GetGoState() == GO_STATE_ACTIVE)
                {
                    HandleGameObject(ObjectGuid::Empty, false, rune);

                    switch (rune->GetEntry())
                    {
                        case GO_HALL_RUNE_1:
                            SetBossState(DATA_HALL_RUNE_1, DONE);
                            break;
                        case GO_HALL_RUNE_2:
                            SetBossState(DATA_HALL_RUNE_2, DONE);
                            break;
                        case GO_HALL_RUNE_3:
                            SetBossState(DATA_HALL_RUNE_3, DONE);
                            break;
                        case GO_HALL_RUNE_4:
                            SetBossState(DATA_HALL_RUNE_4, DONE);
                            break;
                        case GO_HALL_RUNE_5:
                            SetBossState(DATA_HALL_RUNE_5, DONE);
                            break;
                        case GO_HALL_RUNE_6:
                            SetBossState(DATA_HALL_RUNE_6, DONE);
                            break;
                        case GO_HALL_RUNE_7:
                            SetBossState(DATA_HALL_RUNE_7, DONE);
                            break;
                        default:
                            break;
                    }
                }
            }

            if (GetBossState(DATA_HALL_RUNE_1) == DONE && GetBossState(DATA_HALL_RUNE_2) == DONE && GetBossState(DATA_HALL_RUNE_3) == DONE &&
                GetBossState(DATA_HALL_RUNE_4) == DONE && GetBossState(DATA_HALL_RUNE_5) == DONE && GetBossState(DATA_HALL_RUNE_6) == DONE &&
                GetBossState(DATA_HALL_RUNE_7) == DONE)
            {
                SetBossState(DATA_DRAGONSPIRE_ROOM, DONE);
                if (GameObject* door1 = instance->GetGameObject(go_emberseerin))
                    HandleGameObject(ObjectGuid::Empty, true, door1);
                if (GameObject* door2 = instance->GetGameObject(go_doors))
                    HandleGameObject(ObjectGuid::Empty, true, door2);
            }
        }

        protected:
            EventMap Events;
            ObjectGuid HighlordOmokk;
            ObjectGuid ShadowHunterVoshgajin;
            ObjectGuid WarMasterVoone;
            ObjectGuid MotherSmolderweb;
            ObjectGuid UrokDoomhowl;
            ObjectGuid QuartermasterZigris;
            ObjectGuid GizrultheSlavener;
            ObjectGuid Halycon;
            ObjectGuid OverlordWyrmthalak;
            ObjectGuid PyroguardEmberseer;
            ObjectGuid WarchiefRendBlackhand;
            ObjectGuid Gyth;
            ObjectGuid LordVictorNefarius;
            ObjectGuid TheBeast;
            ObjectGuid GeneralDrakkisath;
            ObjectGuid ScarshieldInfiltrator;
            GuidVector RookeryDefenders;
            GuidVector RookeryWhelps;
            uint8 RookeryWave = 0;
            ObjectGuid go_emberseerin;
            ObjectGuid go_doors;
            ObjectGuid go_emberseerout;
            ObjectGuid go_blackrockaltar;
            ObjectGuid go_roomrunes[7];
            ObjectGuid go_emberseerrunes[7];
            GuidVector runecreaturelist[7];
            ObjectGuid go_portcullis_active;
            ObjectGuid go_portcullis_tobossrooms;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_blackrock_spireMapScript(map);
    }
};

/*#####
# at_dragonspire_hall
#####*/

class at_dragonspire_hall : public AreaTriggerScript
{
public:
    at_dragonspire_hall() : AreaTriggerScript("at_dragonspire_hall") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*at*/) override
    {
        if (player && player->IsAlive())
        {
            if (InstanceScript* instance = player->GetInstanceScript())
            {
                instance->SetData(AREATRIGGER, AREATRIGGER_DRAGONSPIRE_HALL);
                return true;
            }
        }

        return false;
    }
};

/*#####
# at_blackrock_stadium
#####*/

class at_blackrock_stadium : public AreaTriggerScript
{
public:
    at_blackrock_stadium() : AreaTriggerScript("at_blackrock_stadium") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*at*/) override
    {
        if (player && player->IsAlive())
        {
            InstanceScript* instance = player->GetInstanceScript();
            if (!instance)
                return false;

            instance->SetData(AREATRIGGER, AREATRIGGER_BLACKROCK_STADIUM);
            return true;
        }

        return false;
    }
};

// 175245 - Father Flame
class go_father_flame : public GameObjectScript
{
public:
    go_father_flame() : GameObjectScript("go_father_flame") { }

    struct go_father_flameAI : public GameObjectAI
    {
        go_father_flameAI(GameObject* go) : GameObjectAI(go) { }

        bool GossipHello(Player* /*player*/) override
        {
            if (InstanceScript* instance = me->GetInstanceScript())
                instance->SetData(DATA_SOLAKAR_FLAMEWREATH, IN_PROGRESS);
            return false;
        }
    };

    GameObjectAI* GetAI(GameObject* go) const override
    {
        return GetBlackrockSpireAI<go_father_flameAI>(go);
    }
};

enum RookeryHatcher
{
    SPELL_SUNDER_ARMOR                     = 15572,
    SPELL_STRIKE                           = 15580,
    SPELL_HATCH_ROOKERY_EGG                = 15746,

    EVENT_SUNDER_ARMOR                     = 1,
    EVENT_STRIKE                           = 2,
    EVENT_SEARCH_EGG                       = 3,
    EVENT_RETURN_TO_FIGHT                  = 4,

    POINT_EGG                              = 1,
    MAX_ROOKERY_WHELPS                     = 10
};

// 10683 - Rookery Hatcher
class npc_rookery_hatcher : public CreatureScript
{
public:
    npc_rookery_hatcher() : CreatureScript("npc_rookery_hatcher") { }

    struct npc_rookery_hatcherAI : public ScriptedAI
    {
        npc_rookery_hatcherAI(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override
        {
            _events.Reset();
        }

        void JustEngagedWith(Unit* /*who*/) override
        {
            _events.ScheduleEvent(EVENT_SUNDER_ARMOR, urand(10000, 12000));
            _events.ScheduleEvent(EVENT_STRIKE, urand(5000, 7000));
            _events.ScheduleEvent(EVENT_SEARCH_EGG, urand(5000, 8000));
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != POINT_MOTION_TYPE || id != POINT_EGG)
                return;

            DoCastSelf(SPELL_HATCH_ROOKERY_EGG);
            _events.RescheduleEvent(EVENT_RETURN_TO_FIGHT, 1500);
        }

        // He runs from egg to egg, but the room must not overflow with whelps
        void SearchEgg()
        {
            std::list<Creature*> whelps;
            GetCreatureListWithEntryInGrid(whelps, me, NPC_ROOKERY_WHELP, 80.0f);
            if (whelps.size() >= MAX_ROOKERY_WHELPS)
                return;

            std::list<GameObject*> eggs;
            GetGameObjectListWithEntryInGrid(eggs, me, GO_ROOKERY_EGG, 30.0f);
            eggs.remove_if([](GameObject* egg) { return !egg->isSpawned() || egg->getLootState() != GO_READY; });
            if (eggs.empty())
                return;

            eggs.sort(Trinity::ObjectDistanceOrderPred(me));
            me->GetMotionMaster()->MovePoint(POINT_EGG, eggs.front()->GetPosition());
            _events.ScheduleEvent(EVENT_RETURN_TO_FIGHT, 10000);
        }

        void UpdateAI(uint32 diff) override
        {
            if (!UpdateVictim())
                return;

            _events.Update(diff);

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SUNDER_ARMOR:
                        DoCastVictim(SPELL_SUNDER_ARMOR);
                        _events.ScheduleEvent(EVENT_SUNDER_ARMOR, urand(10000, 15000));
                        break;
                    case EVENT_STRIKE:
                        DoCastVictim(SPELL_STRIKE);
                        _events.ScheduleEvent(EVENT_STRIKE, urand(4000, 6000));
                        break;
                    case EVENT_SEARCH_EGG:
                        SearchEgg();
                        _events.ScheduleEvent(EVENT_SEARCH_EGG, 12000);
                        break;
                    case EVENT_RETURN_TO_FIGHT:
                        me->GetMotionMaster()->MoveChase(me->GetVictim());
                        break;
                    default:
                        break;
                }

                if (me->HasUnitState(UNIT_STATE_CASTING))
                    return;
            }

            DoMeleeAttackIfReady();
        }

    private:
        EventMap _events;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return GetBlackrockSpireAI<npc_rookery_hatcherAI>(creature);
    }
};

class at_nearby_scarshield_infiltrator : public AreaTriggerScript
{
public:
    at_nearby_scarshield_infiltrator() : AreaTriggerScript("at_nearby_scarshield_infiltrator") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*at*/) override
    {
        if (player->IsAlive())
            if (InstanceScript* instance = player->GetInstanceScript())
                if (Creature* infiltrator = ObjectAccessor::GetCreature(*player, instance->GetGuidData(DATA_SCARSHIELD_INFILTRATOR)))
                {
                    if (player->getLevel() >= 57)
                        infiltrator->AI()->SetData(1, 1);
                    else if (infiltrator->GetEntry() == NPC_SCARSHIELD_INFILTRATOR)
                        infiltrator->AI()->Talk(0, player);

                    return true;
                }

        return false;
    }
};
}

void AddSC_instance_blackrock_spire()
{
    using namespace BlackrockSpire;
    new instance_blackrock_spire();
    new at_dragonspire_hall();
    new at_blackrock_stadium();
    new at_nearby_scarshield_infiltrator();
    new go_father_flame();
    new npc_rookery_hatcher();
}
