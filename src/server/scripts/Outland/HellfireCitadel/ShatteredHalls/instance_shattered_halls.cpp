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
SDName: Instance_Shattered_Halls
SD%Complete: 50
SDComment: instance not complete
SDCategory: Hellfire Citadel, Shattered Halls
EndScriptData */

#include "ScriptMgr.h"
#include "Containers.h"
#include "EventMap.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "shattered_halls.h"
#include "SpellAuras.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <limits>

namespace ShatteredHalls
{
DoorData const doorData[] =
{
    { GO_GRAND_WARLOCK_CHAMBER_DOOR_1, DATA_NETHEKURSE, DOOR_TYPE_PASSAGE },
    { GO_GRAND_WARLOCK_CHAMBER_DOOR_2, DATA_NETHEKURSE, DOOR_TYPE_PASSAGE },
    { 0,                               0,               DOOR_TYPE_ROOM }
};

enum GauntletTexts
{
    SAY_FORM_RANKS = 0,
    SAY_READY      = 1,
    SAY_AIM        = 2,
    SAY_FIRE       = 3
};

enum GauntletEvents
{
    EVENT_CHECK_GAUNTLET = 1,
    EVENT_FORM_RANKS,
    EVENT_READY,
    EVENT_AIM,
    EVENT_FIRE,
    EVENT_FLAME_ARROW,
    EVENT_RUNNER
};

uint8 const MaxRunners = 3;
// They come until the last fight begins, only as many as one passage takes give loot, experience and reputation (estimate)
uint32 const MaxRewardedRunners = 10;
Position const RunnerStart = { 527.0f, 312.0f, 1.92f, 3.14159f };
Position const RunnerEnd   = { 296.0f, 312.0f, 1.92f, 3.14159f };

class instance_shattered_halls : public InstanceMapScript
{
    public:
        instance_shattered_halls() : InstanceMapScript(SHScriptName, 540) { }

        InstanceScript* GetInstanceScript(InstanceMap* map) const override
        {
            return new instance_shattered_halls_InstanceMapScript(map);
        }

        struct instance_shattered_halls_InstanceMapScript : public InstanceScript
        {
            instance_shattered_halls_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
            {
                SetHeaders(DataHeader);
                SetBossNumber(EncounterCount);
                LoadDoorData(doorData);
                executionTimer = 0;
                executed = 0;
                _team = 0;
                gauntletAlarm = false;
                runnerCount = 0;
                gauntletEvents.ScheduleEvent(EVENT_CHECK_GAUNTLET, 1s);
            }

            void OnPlayerEnter(Player* player) override
            {
                Aura* ex = nullptr;

                if (!_team)
                    _team = player->GetTeam();

                player->CastSpell(player, SPELL_REMOVE_KARGATH_EXECUTIONER, true);

                if (!executionTimer || executionerGUID.IsEmpty())
                    return;

                switch (executed)
                {
                    case 0:
                        ex = player->AddAura(SPELL_KARGATH_EXECUTIONER_1, player);
                        break;
                    case 1:
                        ex = player->AddAura(SPELL_KARGATH_EXECUTIONER_2, player);
                        break;
                    case 2:
                        ex = player->AddAura(SPELL_KARGATH_EXECUTIONER_3, player);
                        break;
                    default:
                        break;
                }

                if (ex)
                    ex->SetDuration(executionTimer);
            }

            void OnCreatureCreate(Creature* creature) override
            {
                if (!_team)
                {
                    Map::PlayerList const& players = instance->GetPlayers();
                    if (!players.isEmpty())
                        if (Player* player = players.begin()->GetSource())
                            _team = player->GetTeam();
                }

                switch (creature->GetEntry())
                {
                    case NPC_GRAND_WARLOCK_NETHEKURSE:
                        nethekurseGUID = creature->GetGUID();
                        break;
                    case NPC_KARGATH_BLADEFIST:
                        kargathGUID = creature->GetGUID();
                        break;
                    case NPC_SHATTERED_HAND_BLOOD_GUARD:
                    case NPC_BLOOD_GUARD_PORUNG:
                        gauntletGuardGUID = creature->GetGUID();
                        break;
                    case NPC_SHATTERED_HAND_ARCHER:
                        archerGUIDs.insert(creature->GetGUID());
                        break;
                    case NPC_SHATTERED_HAND_SCOUT:
                        scoutGUID = creature->GetGUID();
                        break;
                    case NPC_RANDY_WHIZZLESPROCKET:
                        if (_team == HORDE)
                            creature->UpdateEntry(NPC_DRISELLA);
                        break;
                    case NPC_SHATTERED_EXECUTIONER:
                        executionTimer = 55 * MINUTE * IN_MILLISECONDS;
                        DoCastSpellOnPlayers(SPELL_KARGATH_EXECUTIONER_1);
                        executionerGUID = creature->GetGUID();
                        SaveToDB();
                        break;
                    case NPC_CAPTAIN_ALINA:
                    case NPC_CAPTAIN_BONESHATTER:
                        victimsGUID[0] = creature->GetGUID();
                        break;
                    case NPC_ALLIANCE_VICTIM_1:
                    case NPC_HORDE_VICTIM_1:
                        victimsGUID[1] = creature->GetGUID();
                        break;
                    case NPC_ALLIANCE_VICTIM_2:
                    case NPC_HORDE_VICTIM_2:
                        victimsGUID[2] = creature->GetGUID();
                        break;
                }
            }

            bool SetBossState(uint32 type, EncounterState state) override
            {
                if (!InstanceScript::SetBossState(type, state))
                    return false;

                switch (type)
                {
                    case DATA_SHATTERED_EXECUTIONER:
                        if (state == DONE)
                        {
                            DoCastSpellOnPlayers(SPELL_REMOVE_KARGATH_EXECUTIONER);
                            executionTimer = 0;
                            SaveToDB();
                        }
                        break;
                    case DATA_KARGATH:
                        if (Creature* executioner = instance->GetCreature(executionerGUID))
                            executioner->AI()->Reset(); // trigger removal of IMMUNE_TO_PC flag
                        break;
                    case DATA_OMROGG:
                        break;
                }
                return true;
            }

            ObjectGuid GetGuidData(uint32 data) const override
            {
                switch (data)
                {
                    case NPC_GRAND_WARLOCK_NETHEKURSE:
                        return nethekurseGUID;
                    case NPC_KARGATH_BLADEFIST:
                        return kargathGUID;
                    case NPC_SHATTERED_EXECUTIONER:
                        return executionerGUID;
                    case DATA_FIRST_PRISONER:
                    case DATA_SECOND_PRISONER:
                    case DATA_THIRD_PRISONER:
                        return victimsGUID[data - DATA_FIRST_PRISONER];
                    default:
                        return ObjectGuid::Empty;
                }
            }

            void WriteSaveDataMore(std::ostringstream& data) override
            {
                if (!instance->IsHeroic())
                    return;

                data << uint32(executed) << ' '
                    << executionTimer << ' ';
            }

            void ReadSaveDataMore(std::istringstream& data) override
            {
                if (!instance->IsHeroic())
                    return;

                uint32 readbuff;
                data >> readbuff;
                executed = uint8(readbuff);
                data >> readbuff;

                if (executed > VictimCount)
                {
                    executed = VictimCount;
                    executionTimer = 0;
                    return;
                }

                if (!readbuff)
                    return;

                Creature* executioner = nullptr;

                instance->LoadGrid(Executioner.GetPositionX(), Executioner.GetPositionY());
                if (Creature* kargath = instance->GetCreature(kargathGUID))
                    if (executionerGUID.IsEmpty())
                        executioner = kargath->SummonCreature(NPC_SHATTERED_EXECUTIONER, Executioner);

                if (executioner)
                    for (uint8 i = executed; i < VictimCount; ++i)
                        executioner->SummonCreature(executionerVictims[i](GetData(DATA_TEAM_IN_INSTANCE)), executionerVictims[i].GetPos());

                executionTimer = readbuff;
            }

            uint32 GetData(uint32 type) const override
            {
                switch (type)
                {
                    case DATA_PRISONERS_EXECUTED:
                        return executed;
                    case DATA_TEAM_IN_INSTANCE:
                        return _team;
                    default:
                        return 0;
                }
            }

            void OnUnitDeath(Unit* unit) override
            {
                if (unit->GetTypeId() != TYPEID_UNIT)
                    return;

                switch (unit->GetEntry())
                {
                    case NPC_SHATTERED_HAND_SAVAGE:
                    case NPC_SHATTERED_HAND_BRAWLER:
                    case NPC_SHADOWMOON_ACOLYTE:
                    case NPC_SHATTERED_HAND_REAVER:
                    case NPC_SHATTERED_HAND_SHARPSHOOTER:
                    case NPC_SHATTERED_HAND_HEATHEN:
                    case NPC_SHADOWMOON_DARKCASTER:
                    {
                        std::vector<Creature*> legionnaires;
                        unit->GetCreatureListWithEntryInGrid(legionnaires, NPC_SHATTERED_HAND_LEGIONNAIRE, 40.0f);
                        for (Creature* legionnaire : legionnaires)
                            if (legionnaire->IsAlive() && legionnaire->IsEngaged() && legionnaire->IsAIEnabled())
                                legionnaire->AI()->DoAction(ACTION_COMPANION_DIED);
                        break;
                    }
                    default:
                        break;
                }
            }

            void SetData(uint32 type, uint32 /*data*/) override
            {
                if (type != DATA_GAUNTLET_ALARM || gauntletAlarm)
                    return;

                gauntletAlarm = true;
                gauntletEvents.ScheduleEvent(EVENT_FORM_RANKS, 17s);
            }

            bool IsPlayerInGauntlet() const
            {
                for (MapReference const& ref : instance->GetPlayers())
                    if (Player* player = ref.GetSource())
                        if (player->IsAlive() && !player->IsGameMaster() && player->GetPositionX() > 290.0f && player->GetPositionX() < 512.0f
                            && player->GetPositionY() > 300.0f && player->GetPositionY() < 332.0f)
                            return true;

                return false;
            }

            std::vector<Creature*> GetArchers() const
            {
                std::vector<Creature*> archers;
                for (ObjectGuid const& guid : archerGUIDs)
                    if (Creature* archer = instance->GetCreature(guid))
                        if (archer->IsAlive())
                            archers.push_back(archer);

                return archers;
            }

            // The last fight of the gauntlet stops the arrows and the runners
            bool IsGauntletFought(Creature* guard) const
            {
                if (guard->IsEngaged())
                    return true;

                for (Creature* archer : GetArchers())
                    if (archer->IsEngaged())
                        return true;

                return false;
            }

            void UpdateRunners(bool despawnAll)
            {
                for (auto itr = runnerGUIDs.begin(); itr != runnerGUIDs.end();)
                {
                    Creature* runner = instance->GetCreature(*itr);
                    if (runner && runner->IsAlive())
                    {
                        if (runner->IsEngaged() || (!despawnAll && !runner->IsInEvadeMode() && runner->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE))
                        {
                            ++itr;
                            continue;
                        }
                        runner->DespawnOrUnsummon();
                    }
                    itr = runnerGUIDs.erase(itr);
                }
            }

            void UpdateGauntlet(uint32 diff)
            {
                gauntletEvents.Update(diff);

                while (uint32 eventId = gauntletEvents.ExecuteEvent())
                {
                    Creature* guard = instance->GetCreature(gauntletGuardGUID);
                    bool guardAlive = guard && guard->IsAlive();
                    bool playerInGauntlet = IsPlayerInGauntlet();

                    switch (eventId)
                    {
                        case EVENT_CHECK_GAUNTLET:
                            UpdateRunners(!guardAlive || !playerInGauntlet);

                            // The alarm was already raised before the instance was loaded again
                            if (guardAlive && !gauntletAlarm && playerInGauntlet && !instance->GetCreature(scoutGUID))
                            {
                                gauntletAlarm = true;
                                gauntletEvents.ScheduleEvent(EVENT_FIRE, 1s);
                            }
                            gauntletEvents.Repeat(1s);
                            break;
                        case EVENT_FORM_RANKS:
                            GauntletTalk(guard, SAY_FORM_RANKS);
                            gauntletEvents.ScheduleEvent(EVENT_READY, 4s);
                            break;
                        case EVENT_READY:
                            GauntletTalk(guard, SAY_READY);
                            gauntletEvents.ScheduleEvent(EVENT_AIM, 2s);
                            break;
                        case EVENT_AIM:
                            GauntletTalk(guard, SAY_AIM);
                            gauntletEvents.ScheduleEvent(EVENT_FIRE, 1s);
                            break;
                        case EVENT_FIRE:
                            GauntletTalk(guard, SAY_FIRE);
                            gauntletEvents.ScheduleEvent(EVENT_FLAME_ARROW, 1s);
                            gauntletEvents.ScheduleEvent(EVENT_RUNNER, 1s);
                            break;
                        case EVENT_FLAME_ARROW:
                            if (guardAlive && playerInGauntlet && !IsGauntletFought(guard))
                            {
                                std::vector<Creature*> archers = GetArchers();
                                Trinity::Containers::EraseIf(archers, [](Creature* archer) { return archer->IsNonMeleeSpellCast(false); });
                                if (!archers.empty())
                                {
                                    Creature* archer = Trinity::Containers::SelectRandomContainerElement(archers);
                                    archer->setActive(true);
                                    archer->CastSpell(archer, SPELL_SHOOT_FLAME_ARROW);
                                }
                            }
                            gauntletEvents.Repeat(2s);
                            break;
                        case EVENT_RUNNER:
                            if (guardAlive && playerInGauntlet && !IsGauntletFought(guard) && runnerGUIDs.size() < MaxRunners)
                            {
                                if (TempSummon* runner = instance->SummonCreature(NPC_SHATTERED_HAND_ZEALOT, RunnerStart))
                                {
                                    if (++runnerCount > MaxRewardedRunners)
                                        runner->m_PlayerDamageReq = std::numeric_limits<uint32>::max();
                                    runner->setActive(true);
                                    runner->GetMotionMaster()->MovePoint(0, RunnerEnd);
                                    runnerGUIDs.insert(runner->GetGUID());
                                }
                            }
                            gauntletEvents.Repeat(23s);
                            break;
                        default:
                            break;
                    }
                }
            }

            void GauntletTalk(Creature* guard, uint8 text)
            {
                if (guard && guard->IsAlive() && !guard->IsEngaged() && guard->IsAIEnabled())
                    guard->AI()->Talk(text);
            }

            void Update(uint32 diff) override
            {
                UpdateGauntlet(diff);

                if (!executionTimer)
                    return;

                if (executionTimer <= diff)
                {
                    DoCastSpellOnPlayers(SPELL_REMOVE_KARGATH_EXECUTIONER);
                    switch (++executed)
                    {
                        case 1:
                            DoCastSpellOnPlayers(SPELL_KARGATH_EXECUTIONER_2);
                            executionTimer = 10 * MINUTE * IN_MILLISECONDS;
                            break;
                        case 2:
                            DoCastSpellOnPlayers(SPELL_KARGATH_EXECUTIONER_3);
                            executionTimer = 15 * MINUTE * IN_MILLISECONDS;
                            break;
                        default:
                            executionTimer = 0;
                            break;
                    }

                    if (Creature* executioner = instance->GetCreature(executionerGUID))
                        executioner->AI()->SetData(DATA_PRISONERS_EXECUTED, executed);

                    SaveToDB();
                }
                else
                    executionTimer -= diff;
            }

        private:
            ObjectGuid nethekurseGUID;
            ObjectGuid kargathGUID;
            ObjectGuid executionerGUID;
            ObjectGuid victimsGUID[3];
            ObjectGuid gauntletGuardGUID;
            ObjectGuid scoutGUID;
            GuidSet archerGUIDs;
            GuidSet runnerGUIDs;
            EventMap gauntletEvents;
            bool gauntletAlarm;
            uint32 runnerCount;

            uint8 executed;
            uint32 executionTimer;
            uint32 _team;
        };
};
}

void AddSC_instance_shattered_halls()
{
    using namespace ShatteredHalls;
    new instance_shattered_halls();
}
