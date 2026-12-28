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
#include "Creature.h"
#include "CreatureAI.h"
#include "CreatureGroups.h"
#include "DBCStores.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ReputationMgr.h"
#include "ScriptedCreature.h"
#include "ruins_of_ahnqiraj.h"
#include <set>
#include <sstream>
#include <unordered_set>

namespace RuinsOfAhnQiraj
{
enum HiveZaraStinger
{
    SPELL_HIVEZARA_CATALYST         = 25187,
    SPELL_STINGER_CHARGE            = 25190,
    SPELL_STINGER_CHARGE_CATALYST   = 25191,

    EVENT_STINGER_CHARGE            = 1
};

enum RajaxxEvent
{
    RAJAXX_WAVE_COUNT               = 7,
    RAJAXX_WAVE_DURATION            = 180, // seconds
    RAJAXX_FIRST_WAVE_WITH_YELL     = 2,
    SAY_RAJAXX_HIMSELF              = 5,

    FACTION_CENARION_CIRCLE         = 609,
    REPUTATION_PER_SURVIVOR         = 30,

    RAJAXX_HALL_RANGE               = 200
};

// The soldiers of a wave are the formation of their captain
constexpr uint32 RajaxxWaveLeaders[RAJAXX_WAVE_COUNT] =
{
    NPC_CAPTAIN_QEEZ, NPC_CAPTAIN_TUUBID, NPC_CAPTAIN_DRENN, NPC_CAPTAIN_XURREM, NPC_MAJOR_YEGGETH, NPC_MAJOR_PAKKON, NPC_COLONEL_ZERRAN
};

// One point in each grid of Rajaxx' hall
constexpr float RajaxxHallGrids[4][2] = { { -9130.0f, 1602.0f }, { -9130.0f, 1550.0f }, { -9000.0f, 1550.0f }, { -9040.0f, 1650.0f } };
constexpr float AndorovSpawnGrid[2] = { -8570.0f, 1512.0f };
constexpr float OssirianGrid[2] = { -9430.0f, 1920.0f };

class instance_ruins_of_ahnqiraj : public InstanceMapScript
{
    public:
        instance_ruins_of_ahnqiraj() : InstanceMapScript(AQ20ScriptName, 509) { }

        struct instance_ruins_of_ahnqiraj_InstanceMapScript : public InstanceScript
        {
            instance_ruins_of_ahnqiraj_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(NUM_ENCOUNTER);
                _rajaxxEventPhase = RAJAXX_EVENT_NONE;
                _rajaxxEventTimer = 0;
                _rajaxxWave = 0;
                _rajaxxWaveTime = 0;

                // The saved data holds one bit for each soldier in the order of the spawn ids
                for (auto const& pair : sObjectMgr->GetSpawnMetadataForGroup(SPAWN_GROUP_RAJAXX_SOLDIERS))
                    _soldierSpawnIds.insert(pair.second->spawnId);
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                uint64 killedSoldiers = 0;
                uint8 bit = 0;
                for (ObjectGuid::LowType spawnId : _soldierSpawnIds)
                {
                    if (bit < 64 && _killedSoldiers.count(spawnId))
                        killedSoldiers |= UI64LIT(1) << bit;
                    ++bit;
                }

                data << killedSoldiers;
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                // Older saves end here
                uint64 killedSoldiers = 0;
                if (!(data >> killedSoldiers))
                    return;

                uint8 bit = 0;
                for (ObjectGuid::LowType spawnId : _soldierSpawnIds)
                {
                    if (bit < 64 && (killedSoldiers & (UI64LIT(1) << bit)))
                        _killedSoldiers.insert(spawnId);
                    ++bit;
                }
            }

            void Load(char const* data) override
            {
                InstanceScript::Load(data);

                // Nobody is missing when the battle starts again
                if (GetBossState(DATA_RAJAXX) != DONE)
                    instance->SpawnGroupSpawn(SPAWN_GROUP_RAJAXX_SOLDIERS, true);
            }

            void Update(uint32 diff) override
            {
                _rajaxxEventTimer += diff;
                if (_rajaxxEventTimer >= 1000)
                {
                    _rajaxxEventTimer = 0;
                    if (GetBossState(DATA_RAJAXX) != DONE)
                        UpdateRajaxxEvent();
                }
            }

            void OnCreatureCreate(Creature* creature) override
            {
                switch (creature->GetEntry())
                {
                    case NPC_KURINAXX:
                        _kurinaxxGUID = creature->GetGUID();
                        break;
                    case NPC_RAJAXX:
                        _rajaxxGUID = creature->GetGUID();
                        break;
                    case NPC_MOAM:
                        _moamGUID = creature->GetGUID();
                        break;
                    case NPC_BURU:
                        _buruGUID = creature->GetGUID();
                        break;
                    case NPC_AYAMISS:
                        _ayamissGUID = creature->GetGUID();
                        break;
                    case NPC_OSSIRIAN:
                        _ossirianGUID = creature->GetGUID();
                        break;
                    case NPC_ANDOROV:
                        _andorovGUID = creature->GetGUID();
                        [[fallthrough]];
                    case NPC_KALDOREI_ELITE:
                        _andorovGroupGUIDs.insert(creature->GetGUID());
                        creature->setActive(true);
                        break;
                    case NPC_SWARMGUARD_NEEDLER:
                    case NPC_QIRAJI_WARRIOR:
                    case NPC_CAPTAIN_QEEZ:
                    case NPC_CAPTAIN_TUUBID:
                    case NPC_CAPTAIN_DRENN:
                    case NPC_CAPTAIN_XURREM:
                    case NPC_MAJOR_YEGGETH:
                    case NPC_MAJOR_PAKKON:
                    case NPC_COLONEL_ZERRAN:
                        AddRajaxxSoldier(creature);
                        break;
                    case NPC_ANUBISATH_WARRIOR:
                    case NPC_ANUBISATH_SWARMGUARD:
                        // The Anubisath Guardians call helpers as long as the battle lasts
                        if (creature->IsSummon())
                        {
                            creature->SetDisableReputationGain(true);
                            creature->SetLootMode(0);
                        }
                        break;
                }
            }

            void OnCreatureRemove(Creature* creature) override
            {
                _andorovGroupGUIDs.erase(creature->GetGUID());
                _rajaxxSoldiers.erase(creature->GetGUID());
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (_rajaxxSoldiers.count(unit->GetGUID()))
                    _killedSoldiers.insert(unit->ToCreature()->GetSpawnId());
            }

            bool SetBossState(uint32 bossId, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(bossId, state))
                    return false;

                if (state == DONE)
                {
                    if (bossId == DATA_KURINNAXX)
                        instance->LoadGrid(OssirianGrid[0], OssirianGrid[1]); // he yells through the whole instance
                    else if (bossId == DATA_RAJAXX)
                        FinishRajaxxEvent();
                }

                return true;
            }

            void SetData(uint32 type, uint32 data) override
            {
                if (type == DATA_RAJAXX_EVENT && GetBossState(DATA_RAJAXX) != DONE)
                    StartRajaxxEvent(data);
            }

            void SetGuidData(uint32 type, ObjectGuid data) override
            {
                if (type == DATA_PARALYZED)
                    _paralyzedGUID = data;
            }

            ObjectGuid GetGuidData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_KURINNAXX:
                        return _kurinaxxGUID;
                    case DATA_RAJAXX:
                        return _rajaxxGUID;
                    case DATA_MOAM:
                        return _moamGUID;
                    case DATA_BURU:
                        return _buruGUID;
                    case DATA_AYAMISS:
                        return _ayamissGUID;
                    case DATA_OSSIRIAN:
                        return _ossirianGUID;
                    case DATA_PARALYZED:
                        return _paralyzedGUID;
                }

                return ObjectGuid::Empty;
            }

        private:
            void AddRajaxxSoldier(Creature* creature)
            {
                auto itr = sFormationMgr->CreatureGroupMap.find(creature->GetSpawnId());
                if (itr == sFormationMgr->CreatureGroupMap.end())
                    return;

                CreatureData const* leader = sObjectMgr->GetCreatureData(itr->second.LeaderGUID);
                for (uint8 wave = 0; wave < RAJAXX_WAVE_COUNT; ++wave)
                    if (leader && leader->id == RajaxxWaveLeaders[wave])
                        _rajaxxSoldiers[creature->GetGUID()] = wave;

                // A lost battle does not make the soldiers a source of endless reputation and loot
                if (_killedSoldiers.count(creature->GetSpawnId()))
                {
                    creature->SetDisableReputationGain(true);
                    creature->SetLootMode(0);
                }
            }

            bool HasLivingPlayer() const
            {
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        if (player->IsAlive() && !player->IsGameMaster())
                            return true;

                return false;
            }

            std::vector<Creature*> GetLivingSoldiers() const
            {
                std::vector<Creature*> soldiers;
                for (auto const& pair : _rajaxxSoldiers)
                    if (Creature* soldier = instance->GetCreature(pair.first))
                        if (soldier->IsAlive())
                            soldiers.push_back(soldier);

                return soldiers;
            }

            std::vector<Creature*> GetLivingAndorovGroup() const
            {
                std::vector<Creature*> group;
                for (ObjectGuid guid : _andorovGroupGUIDs)
                    if (Creature* member = instance->GetCreature(guid))
                        if (member->IsAlive())
                            group.push_back(member);

                return group;
            }

            void SendIntoBattle(Creature* creature) const
            {
                creature->AI()->DoZoneInCombat();

                for (Creature* member : GetLivingAndorovGroup())
                {
                    // Somebody who has just returned to the entrance does not draw the battle there
                    if (member->GetEntry() == NPC_KALDOREI_ELITE && !member->IsWithinDist(creature, RAJAXX_HALL_RANGE))
                        continue;

                    creature->EngageWithTarget(member);
                    member->EngageWithTarget(creature);
                }
            }

            void StartRajaxxEvent(uint32 phase)
            {
                _rajaxxEventPhase = phase;
                _rajaxxWave = 0;
                _rajaxxWaveTime = 0;

                for (float const (&grid)[2] : RajaxxHallGrids)
                    instance->LoadGrid(grid[0], grid[1]);

                SetBossState(DATA_RAJAXX, IN_PROGRESS);

                // Nobody waits in a part of the hall which is unloaded or not updated
                for (Creature* soldier : GetLivingSoldiers())
                    soldier->setActive(true);
                if (Creature* rajaxx = instance->GetCreature(_rajaxxGUID))
                    rajaxx->setActive(true);

                for (Creature* member : GetLivingAndorovGroup())
                    member->SetImmuneToNPC(false);
            }

            void ResetRajaxxEvent()
            {
                _rajaxxEventPhase = RAJAXX_EVENT_NONE;

                std::vector<Creature*> creatures = GetLivingSoldiers();
                if (Creature* rajaxx = instance->GetCreature(_rajaxxGUID))
                    creatures.push_back(rajaxx);

                for (Creature* creature : creatures)
                    if (creature->IsEngaged())
                        creature->AI()->EnterEvadeMode();

                SetBossState(DATA_RAJAXX, NOT_STARTED);
                instance->SpawnGroupSpawn(SPAWN_GROUP_RAJAXX_SOLDIERS, true);

                for (Creature* member : GetLivingAndorovGroup())
                {
                    member->SetImmuneToNPC(true);
                    member->AI()->DoAction(ACTION_ANDOROV_RETURN);
                }
            }

            void FinishRajaxxEvent()
            {
                _rajaxxEventPhase = RAJAXX_EVENT_NONE;

                std::vector<Creature*> survivors = GetLivingAndorovGroup();
                if (survivors.empty())
                    return;

                if (FactionEntry const* faction = sFactionStore.LookupEntry(FACTION_CENARION_CIRCLE))
                    for (MapReference const& ref : instance->GetPlayers())
                        if (Player* player = ref.GetSource())
                            player->GetReputationMgr().ModifyReputation(faction, int32(survivors.size()) * REPUTATION_PER_SURVIVOR);

                Creature* andorov = instance->GetCreature(_andorovGUID);
                for (Creature* member : survivors)
                {
                    member->SetImmuneToNPC(true);
                    if (andorov && andorov->IsAlive())
                        member->AI()->DoAction(ACTION_ANDOROV_VICTORY);
                    else
                        member->DespawnOrUnsummon(2min);
                }
            }

            void UpdateRajaxxEvent()
            {
                // Andorov comes from the entrance, also when he fell and returns later
                if (GetBossState(DATA_KURINNAXX) == DONE)
                    instance->LoadGrid(AndorovSpawnGrid[0], AndorovSpawnGrid[1]);

                Creature* rajaxx = instance->GetCreature(_rajaxxGUID);
                Creature* andorov = instance->GetCreature(_andorovGUID);
                std::vector<Creature*> soldiers = GetLivingSoldiers();
                auto isEngaged = [](Creature const* creature) { return creature->IsEngaged(); };
                bool const isRajaxxEngaged = rajaxx && rajaxx->IsEngaged();
                bool const areSoldiersEngaged = std::any_of(soldiers.begin(), soldiers.end(), isEngaged);

                if (_rajaxxEventPhase != RAJAXX_EVENT_NONE && (!HasLivingPlayer() || GetBossState(DATA_RAJAXX) != IN_PROGRESS))
                {
                    ResetRajaxxEvent();
                    return;
                }

                if (_rajaxxEventPhase != RAJAXX_EVENT_WAVES)
                {
                    if (isRajaxxEngaged || areSoldiersEngaged)
                    {
                        // Somebody has been attacked without waiting for Andorov
                        StartRajaxxEvent(RAJAXX_EVENT_WAVES);
                        if (andorov && andorov->IsAlive())
                            andorov->AI()->DoAction(ACTION_ANDOROV_FIGHT);

                        for (Creature* soldier : soldiers)
                            if (soldier->IsEngaged())
                                SendIntoBattle(soldier);
                    }
                    else if (_rajaxxEventPhase == RAJAXX_EVENT_NONE)
                    {
                        // Back at their places after a lost battle
                        for (Creature* soldier : soldiers)
                            if (!soldier->IsInEvadeMode())
                                soldier->setActive(false);
                        return;
                    }
                    else if (andorov && andorov->IsAlive())
                        return;

                    _rajaxxEventPhase = RAJAXX_EVENT_WAVES;
                }

                // Nobody stays behind when Rajaxx himself is attacked
                if (isRajaxxEngaged)
                {
                    for (Creature* soldier : soldiers)
                        if (!soldier->IsEngaged())
                            SendIntoBattle(soldier);
                    return;
                }

                if (areSoldiersEngaged && ++_rajaxxWaveTime < RAJAXX_WAVE_DURATION)
                    return;

                for (uint8 wave = 0; wave < RAJAXX_WAVE_COUNT; ++wave)
                {
                    bool isCalled = false;
                    for (Creature* soldier : soldiers)
                    {
                        if (_rajaxxSoldiers[soldier->GetGUID()] == wave && !soldier->IsEngaged())
                        {
                            SendIntoBattle(soldier);
                            isCalled = true;
                        }
                    }

                    if (isCalled)
                    {
                        _rajaxxWaveTime = 0;
                        if (wave > _rajaxxWave)
                        {
                            _rajaxxWave = wave;
                            if (rajaxx && wave >= RAJAXX_FIRST_WAVE_WITH_YELL)
                                rajaxx->AI()->Talk(wave - RAJAXX_FIRST_WAVE_WITH_YELL);
                        }
                        return;
                    }
                }

                if (soldiers.empty() && rajaxx && rajaxx->IsAlive() && !rajaxx->IsInEvadeMode())
                {
                    rajaxx->AI()->Talk(SAY_RAJAXX_HIMSELF);
                    SendIntoBattle(rajaxx);
                }
            }

            uint32 _rajaxxEventPhase;
            uint32 _rajaxxEventTimer;
            uint8 _rajaxxWave;
            uint32 _rajaxxWaveTime;
            std::unordered_map<ObjectGuid, uint8> _rajaxxSoldiers;
            std::unordered_set<ObjectGuid::LowType> _killedSoldiers;
            std::set<ObjectGuid::LowType> _soldierSpawnIds;
            GuidSet _andorovGroupGUIDs;
            ObjectGuid _andorovGUID;

            ObjectGuid _kurinaxxGUID;
            ObjectGuid _rajaxxGUID;
            ObjectGuid _moamGUID;
            ObjectGuid _buruGUID;
            ObjectGuid _ayamissGUID;
            ObjectGuid _ossirianGUID;
            ObjectGuid _paralyzedGUID;
        };

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_ruins_of_ahnqiraj_InstanceMapScript(map);
        }
};

struct npc_hivezara_stinger : public ScriptedAI
{
    npc_hivezara_stinger(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        CastStingerCharge(who);
        _events.ScheduleEvent(EVENT_STINGER_CHARGE, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (_events.ExecuteEvent() == EVENT_STINGER_CHARGE)
        {
            // Players with the catalyst of a Hive'Zara Wasp are charged first
            Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 20.0f, true, true, SPELL_HIVEZARA_CATALYST);
            if (!target)
                target = SelectTarget(SELECT_TARGET_RANDOM, 0, 20.0f, true);

            if (target)
                CastStingerCharge(target);

            _events.Repeat(4500ms, 6500ms);
        }

        DoMeleeAttackIfReady();
    }

private:
    void CastStingerCharge(Unit* target)
    {
        DoCast(target, target->HasAura(SPELL_HIVEZARA_CATALYST) ? SPELL_STINGER_CHARGE_CATALYST : SPELL_STINGER_CHARGE, true);
    }

    EventMap _events;
};
}

void AddSC_instance_ruins_of_ahnqiraj()
{
    using namespace RuinsOfAhnQiraj;
    new instance_ruins_of_ahnqiraj();
    RegisterCreatureAI(npc_hivezara_stinger);
}
