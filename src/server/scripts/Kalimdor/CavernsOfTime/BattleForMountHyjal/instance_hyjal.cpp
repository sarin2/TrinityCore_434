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
SDName: Instance_Mount_Hyjal
SD%Complete: 100
SDComment: Instance Data Scripts and functions to acquire mobs and set encounter status for use in various Hyjal Scripts
SDCategory: Caverns of Time, Mount Hyjal
EndScriptData */

#include "ScriptMgr.h"
#include "CreatureAI.h"
#include "EventMap.h"
#include "GameObject.h"
#include "hyjal.h"
#include "InstanceScript.h"
#include "Map.h"

/* Battle of Mount Hyjal encounters:
0 - Rage Winterchill event
1 - Anetheron event
2 - Kaz'rogal event
3 - Azgalor event
4 - Archimonde event
*/

namespace BattleForMountHyjal
{
enum Yells
{
    YELL_ARCHIMONDE_INTRO = 8
};

enum Events
{
    EVENT_ARCHIMONDE_INTRO = 1
};

ObjectData const creatureData[] =
{
    { NPC_CHANNEL_TARGET, DATA_CHANNEL_TARGET },
    { 0,                  0                   } // END
};

class instance_hyjal : public InstanceMapScript
{
public:
    instance_hyjal() : InstanceMapScript(HyjalScriptName, 534) { }

    struct instance_mount_hyjal_InstanceMapScript : public InstanceScript
    {
        instance_mount_hyjal_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            // There are no headers: the saved data starts with the states of the bosses
            SetBossNumber(EncounterCount);
            LoadObjectData(creatureData, nullptr);

            RaidDamage = 0;
            Trash = 0;
            hordeRetreat = 0;
            allianceRetreat = 0;
        }

        void OnGameObjectCreate(GameObject* go) override
        {
            switch (go->GetEntry())
            {
                case GO_HORDE_ENCAMPMENT_PORTAL:
                    HordeGate = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, AreDefeated(BOSS_RAGE_WINTERCHILL, BOSS_ANETHERON), go);
                    break;
                case GO_NIGHT_ELF_VILLAGE_PORTAL:
                    ElfGate = go->GetGUID();
                    HandleGameObject(ObjectGuid::Empty, AreDefeated(BOSS_KAZROGAL, BOSS_AZGALOR), go);
                    break;
            }
        }

        void OnCreatureCreate(Creature* creature) override
        {
            switch (creature->GetEntry())
            {
                case RAGE_WINTERCHILL:
                    RageWinterchill = creature->GetGUID();
                    InitializeBossState(BOSS_RAGE_WINTERCHILL);
                    break;
                case ANETHERON:
                    Anetheron = creature->GetGUID();
                    InitializeBossState(BOSS_ANETHERON);
                    break;
                case KAZROGAL:
                    Kazrogal = creature->GetGUID();
                    InitializeBossState(BOSS_KAZROGAL);
                    break;
                case AZGALOR:
                    Azgalor = creature->GetGUID();
                    InitializeBossState(BOSS_AZGALOR);
                    break;
                case ARCHIMONDE:
                    Archimonde = creature->GetGUID();
                    ShowArchimonde(creature, GetBossState(BOSS_AZGALOR) == DONE);
                    break;
                case JAINA:
                    // She also comes to the Horde base to take its defenders away
                    if (creature->GetSpawnId())
                        JainaProudmoore = creature->GetGUID();
                    break;
                case THRALL:
                    Thrall = creature->GetGUID();
                    break;
                case TYRANDE:
                    TyrandeWhisperwind = creature->GetGUID();
                    break;
            }

            // Nobody returns to an abandoned base
            if (creature->GetSpawnId())
            {
                if ((allianceRetreat && IsCampDefender(creature->GetEntry(), false)) || (hordeRetreat && IsCampDefender(creature->GetEntry(), true)))
                {
                    creature->SetVisible(false);
                    creature->SetFaction(FACTION_FRIENDLY);
                }
            }

            InstanceScript::OnCreatureCreate(creature);
        }

        void OnUnitDeath(Unit* unit) override
        {
            // Archimonde gets the soul of everybody who falls in the battle against him, no matter what killed him
            if (unit->GetTypeId() != TYPEID_PLAYER || GetBossState(BOSS_ARCHIMONDE) != IN_PROGRESS)
                return;

            if (Creature* archimonde = instance->GetCreature(Archimonde))
                archimonde->AI()->SetGUID(unit->GetGUID(), DATA_FALLEN_PLAYER);
        }

        bool SetBossState(uint32 id, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(id, state))
                return false;

            if (state == DONE)
            {
                switch (id)
                {
                    case BOSS_RAGE_WINTERCHILL:
                    case BOSS_ANETHERON:
                        HandleGameObject(HordeGate, AreDefeated(BOSS_RAGE_WINTERCHILL, BOSS_ANETHERON));
                        break;
                    case BOSS_AZGALOR:
                        instance->LoadGrid(5581.49f, -3445.63f);
                        if (Creature* archimonde = instance->GetCreature(Archimonde))
                            ShowArchimonde(archimonde, true);
                        events.ScheduleEvent(EVENT_ARCHIMONDE_INTRO, 9s);
                        [[fallthrough]];
                    case BOSS_KAZROGAL:
                        HandleGameObject(ElfGate, AreDefeated(BOSS_KAZROGAL, BOSS_AZGALOR));
                        break;
                    default:
                        break;
                }
            }

            return true;
        }

        void Update(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_ARCHIMONDE_INTRO:
                        if (Creature* archimonde = instance->GetCreature(Archimonde))
                            archimonde->AI()->Talk(YELL_ARCHIMONDE_INTRO);
                        break;
                    default:
                        break;
                }
            }
        }

        ObjectGuid GetGuidData(uint32 identifier) const override
        {
            switch (identifier)
            {
                case DATA_RAGEWINTERCHILL:    return RageWinterchill;
                case DATA_ANETHERON:          return Anetheron;
                case DATA_KAZROGAL:           return Kazrogal;
                case DATA_AZGALOR:            return Azgalor;
                case DATA_ARCHIMONDE:         return Archimonde;
                case DATA_JAINAPROUDMOORE:    return JainaProudmoore;
                case DATA_THRALL:             return Thrall;
                case DATA_TYRANDEWHISPERWIND: return TyrandeWhisperwind;
            }

            return ObjectGuid::Empty;
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case DATA_RAGEWINTERCHILLEVENT:
                    SetBossState(BOSS_RAGE_WINTERCHILL, EncounterState(data));
                    break;
                case DATA_ANETHERONEVENT:
                    SetBossState(BOSS_ANETHERON, EncounterState(data));
                    break;
                case DATA_KAZROGALEVENT:
                    SetBossState(BOSS_KAZROGAL, EncounterState(data));
                    break;
                case DATA_AZGALOREVENT:
                    SetBossState(BOSS_AZGALOR, EncounterState(data));
                    break;
                case DATA_ARCHIMONDEEVENT:
                    SetBossState(BOSS_ARCHIMONDE, EncounterState(data));
                    break;
                case DATA_RESET_TRASH_COUNT:
                    Trash = 0;
                    break;
                case DATA_TRASH:
                    Trash = data;
                    DoUpdateWorldState(WORLD_STATE_ENEMYCOUNT, Trash);
                    break;
                case DATA_ALLIANCE_RETREAT:
                    allianceRetreat = data;
                    SaveToDB();
                    break;
                case DATA_HORDE_RETREAT:
                    hordeRetreat = data;
                    SaveToDB();
                    break;
                case DATA_RAIDDAMAGE:
                    RaidDamage += data;
                    if (RaidDamage >= MINRAIDDAMAGE)
                        RaidDamage = MINRAIDDAMAGE;
                    break;
                case DATA_RESET_RAIDDAMAGE:
                    RaidDamage = 0;
                    break;
            }
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_RAGEWINTERCHILLEVENT: return GetBossState(BOSS_RAGE_WINTERCHILL);
                case DATA_ANETHERONEVENT:       return GetBossState(BOSS_ANETHERON);
                case DATA_KAZROGALEVENT:        return GetBossState(BOSS_KAZROGAL);
                case DATA_AZGALOREVENT:         return GetBossState(BOSS_AZGALOR);
                case DATA_ARCHIMONDEEVENT:      return GetBossState(BOSS_ARCHIMONDE);
                case DATA_TRASH:                return Trash;
                case DATA_ALLIANCE_RETREAT:     return allianceRetreat;
                case DATA_HORDE_RETREAT:        return hordeRetreat;
                case DATA_RAIDDAMAGE:           return RaidDamage;
            }
            return 0;
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            data >> allianceRetreat >> hordeRetreat >> RaidDamage;
        }

        void WriteSaveDataMore(std::ostringstream& data) override
        {
            data << allianceRetreat << ' ' << hordeRetreat << ' ' << RaidDamage;
        }

    private:
        bool AreDefeated(uint32 firstBoss, uint32 secondBoss) const
        {
            return GetBossState(firstBoss) == DONE && GetBossState(secondBoss) == DONE;
        }

        // An instance without saved data has no boss states yet, and the first one that is set does not count as a change
        void InitializeBossState(uint32 id)
        {
            if (GetBossState(id) == TO_BE_DECIDED)
                SetBossState(id, NOT_STARTED);
        }

        // Archimonde must not attack before he can be seen
        void ShowArchimonde(Creature* archimonde, bool show)
        {
            archimonde->SetVisible(show);
            archimonde->SetReactState(show ? REACT_AGGRESSIVE : REACT_PASSIVE);
        }

        EventMap events;
        ObjectGuid RageWinterchill;
        ObjectGuid Anetheron;
        ObjectGuid Kazrogal;
        ObjectGuid Azgalor;
        ObjectGuid Archimonde;
        ObjectGuid JainaProudmoore;
        ObjectGuid Thrall;
        ObjectGuid TyrandeWhisperwind;
        ObjectGuid HordeGate;
        ObjectGuid ElfGate;
        uint32 Trash;
        uint32 hordeRetreat;
        uint32 allianceRetreat;
        uint32 RaidDamage;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_mount_hyjal_InstanceMapScript(map);
    }
};
}

void AddSC_instance_mount_hyjal()
{
    using namespace BattleForMountHyjal;
    new instance_hyjal();
}
