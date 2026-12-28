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

/*
Name: Instance_The_Black_Morass
%Complete: 95
Comment: Quest support: 9836, 10297.
Category: Caverns of Time, The Black Morass
*/

#include "ScriptMgr.h"
#include "EventMap.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"
#include "the_black_morass.h"
#include <limits>
#include <vector>

namespace TheBlackMorass
{
ObjectData const creatureData[] =
{
    { NPC_MEDIVH,   DATA_MEDIVH },
    { 0,            0           } // END
};

constexpr uint32 PortalCount = 18;

Position const PortalLocations[] =
{
    { -2041.06f, 7042.08f, 29.99f, 1.30f },
    { -1968.18f, 7042.11f, 21.93f, 2.12f },
    { -1885.82f, 7107.36f, 22.32f, 3.07f },
    { -1928.11f, 7175.95f, 22.11f, 3.44f }
};

enum EventIds
{
    EVENT_NEXT_PORTAL = 1,
    EVENT_OPEN_PORTAL,
    EVENT_RESET
};

class instance_the_black_morass : public InstanceMapScript
{
public:
    instance_the_black_morass() : InstanceMapScript(TBMScriptName, 269) { }

    struct instance_the_black_morass_InstanceMapScript : public InstanceScript
    {
        instance_the_black_morass_InstanceMapScript(InstanceMap* map) : InstanceScript(map),
            _eventState(NOT_STARTED), _portalCount(0), _shieldPercent(100), _portalLocation(0)
        {
            SetHeaders(DataHeader);
            SetBossNumber(EncounterCount);
            LoadObjectData(creatureData, nullptr);
        }

        bool IsEncounterInProgress() const override
        {
            return _eventState == IN_PROGRESS;
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            switch (creature->GetEntry())
            {
                case NPC_TIME_RIFT:
                case NPC_RIFT_KEEPER:
                case NPC_RIFT_LORD:
                case NPC_CRONO_LORD_DEJA:
                case NPC_TEMPORUS:
                case NPC_AEONUS:
                case NPC_INFINITE_CHRONO_LORD:
                case NPC_INFINITE_TIMEREAVER:
                case NPC_INFINITE_ASSASIN:
                case NPC_INFINITE_WHELP:
                case NPC_INFINITE_CRONOMANCER:
                case NPC_INFINITE_EXECUTIONER:
                case NPC_INFINITE_VANQUISHER:
                    _eventCreatures.insert(creature->GetGUID());
                    break;
                default:
                    break;
            }
        }

        void OnCreatureRemove(Creature* creature) override
        {
            InstanceScript::OnCreatureRemove(creature);
            _eventCreatures.erase(creature->GetGUID());
            _portalGuards.erase(creature->GetGUID());
        }

        void OnUnitDeath(Unit* unit) override
        {
            if (_eventState != IN_PROGRESS)
                return;

            if (unit->GetEntry() == NPC_MEDIVH)
            {
                // Everything is gone some seconds after his death, he is back after five minutes
                _eventState = FAIL;
                _events.Reset();
                _events.ScheduleEvent(EVENT_RESET, 15s);
                return;
            }

            if (!_portalGuards.erase(unit->GetGUID()))
                return;

            // The bosses give a rest, any other guard brings the next portal as soon as no portal is left
            if (IsBossPortal(_portalCount))
            {
                if (unit->GetEntry() != NPC_RIFT_KEEPER && unit->GetEntry() != NPC_RIFT_LORD)
                    _events.RescheduleEvent(EVENT_NEXT_PORTAL, 120s);
            }
            else if (_portalGuards.empty() && !IsPortalOpening() && _events.GetTimeUntilEvent(EVENT_NEXT_PORTAL) > 4000)
                _events.RescheduleEvent(EVENT_NEXT_PORTAL, 4s);
        }

        bool SetBossState(uint32 type, EncounterState state) override
        {
            if (!InstanceScript::SetBossState(type, state))
                return false;

            if (type == DATA_AEONUS && state == DONE)
                FinishEvent();

            return true;
        }

        void SetData(uint32 type, uint32 data) override
        {
            switch (type)
            {
                case DATA_EVENT:
                    if (data != IN_PROGRESS || GetData(DATA_EVENT) != NOT_STARTED)
                        break;

                    _eventState = IN_PROGRESS;
                    UpdateWorldStates();
                    // The first portal opens 15 seconds after the start, an estimate
                    _events.ScheduleEvent(EVENT_NEXT_PORTAL, 3s);
                    break;
                case DATA_SHIELD:
                    if (_eventState != IN_PROGRESS || !_shieldPercent)
                        break;

                    --_shieldPercent;
                    DoUpdateWorldState(WORLD_STATE_BM_SHIELD, _shieldPercent);
                    break;
                default:
                    break;
            }
        }

        uint32 GetData(uint32 type) const override
        {
            switch (type)
            {
                case DATA_EVENT:
                    return GetBossState(DATA_AEONUS) == DONE ? DONE : _eventState;
                case DATA_PORTAL_COUNT:
                    return _portalCount;
                case DATA_SHIELD:
                    return _shieldPercent;
                default:
                    break;
            }
            return 0;
        }

        void Update(uint32 diff) override
        {
            if (_eventState != IN_PROGRESS && _eventState != FAIL)
                return;

            if (_eventState == IN_PROGRESS && instance->GetPlayers().isEmpty())
            {
                ResetEvent();
                return;
            }

            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_NEXT_PORTAL:
                        ++_portalCount;
                        DoUpdateWorldState(WORLD_STATE_BM_RIFT, _portalCount);
                        _events.ScheduleEvent(EVENT_OPEN_PORTAL, 12s);
                        if (!IsBossPortal(_portalCount))
                            _events.ScheduleEvent(EVENT_NEXT_PORTAL, 120s);
                        break;
                    case EVENT_OPEN_PORTAL:
                        OpenPortal();
                        break;
                    case EVENT_RESET:
                        ResetEvent();
                        break;
                    default:
                        break;
                }
            }
        }

        void ReadSaveDataMore(std::istringstream& data) override
        {
            // Older saves contain nothing but the header
            if (data.fail())
                for (uint32 bossId = 0; bossId < EncounterCount; ++bossId)
                    SetBossState(bossId, NOT_STARTED);
        }

    private:
        static bool IsBossPortal(uint32 portal)
        {
            return portal && !(portal % 6);
        }

        bool IsPortalOpening() const
        {
            return _events.GetTimeUntilEvent(EVENT_OPEN_PORTAL) != std::numeric_limits<uint32>::max();
        }

        void UpdateWorldStates()
        {
            DoUpdateWorldState(WORLD_STATE_BM, _eventState == IN_PROGRESS ? 1 : 0);
            DoUpdateWorldState(WORLD_STATE_BM_SHIELD, _shieldPercent);
            DoUpdateWorldState(WORLD_STATE_BM_RIFT, _portalCount);
        }

        // A boss that has been killed in this instance is replaced by a creature without loot
        uint32 GetPortalGuard() const
        {
            switch (_portalCount)
            {
                case 6:
                    return GetBossState(DATA_CHRONO_LORD_DEJA) == DONE ? NPC_INFINITE_CHRONO_LORD : NPC_CRONO_LORD_DEJA;
                case 12:
                    return GetBossState(DATA_TEMPORUS) == DONE ? NPC_INFINITE_TIMEREAVER : NPC_TEMPORUS;
                case PortalCount:
                    return NPC_AEONUS;
                default:
                    return RAND(NPC_RIFT_KEEPER, NPC_RIFT_LORD);
            }
        }

        void OpenPortal()
        {
            Creature* medivh = GetCreature(DATA_MEDIVH);
            if (!medivh || !medivh->IsAlive())
                return;

            uint8 location = urand(0, 2);
            if (location >= _portalLocation)
                ++location;
            _portalLocation = location;

            Creature* rift = medivh->SummonCreature(NPC_TIME_RIFT, PortalLocations[location], TEMPSUMMON_CORPSE_DESPAWN);
            if (!rift)
                return;

            rift->setActive(true);
            rift->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);

            Position pos = rift->GetRandomNearPosition(10.0f);
            // The first rift is not at ground level
            pos.m_positionZ = std::max(instance->GetHeight(rift->GetPhaseShift(), pos.GetPositionX(), pos.GetPositionY(), MAX_HEIGHT), instance->GetWaterLevel(rift->GetPhaseShift(), pos.GetPositionX(), pos.GetPositionY()));

            Creature* guard = rift->SummonCreature(GetPortalGuard(), pos, TEMPSUMMON_DEAD_DESPAWN);
            if (!guard)
                return;

            guard->setActive(true);
            _portalGuards.insert(guard->GetGUID());

            // The rift of Aeonus closes at once, he goes to Medivh
            if (guard->GetEntry() == NPC_AEONUS)
                SendToMedivh(guard, medivh);
            else
                rift->AI()->SetGUID(guard->GetGUID());
        }

        void DespawnEventCreatures()
        {
            std::vector<ObjectGuid> const creatures(_eventCreatures.begin(), _eventCreatures.end());
            for (ObjectGuid const& guid : creatures)
                if (Creature* creature = instance->GetCreature(guid))
                    if (creature->IsAlive())
                        creature->DespawnOrUnsummon();
        }

        void ResetEvent()
        {
            _eventState = NOT_STARTED;
            _portalCount = 0;
            _shieldPercent = 100;
            _events.Reset();
            UpdateWorldStates();
            DespawnEventCreatures();

            if (Creature* medivh = GetCreature(DATA_MEDIVH))
                if (medivh->IsAlive())
                    medivh->AI()->DoAction(ACTION_RESET_EVENT);
        }

        void FinishEvent()
        {
            _eventState = DONE;
            _events.Reset();
            DespawnEventCreatures();

            for (MapReference const& ref : instance->GetPlayers())
                if (Player* player = ref.GetSource())
                    for (uint32 questId : { QUEST_OPENING_PORTAL, QUEST_MASTER_TOUCH })
                        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                            player->AreaExploredOrEventHappens(questId);

            Creature* medivh = GetCreature(DATA_MEDIVH);
            if (medivh && medivh->IsAlive())
                medivh->AI()->DoAction(ACTION_FINISH_EVENT);
            else
                DoUpdateWorldState(WORLD_STATE_BM, 0);
        }

        EventMap _events;
        uint32 _eventState;
        uint32 _portalCount;
        uint32 _shieldPercent;
        uint8 _portalLocation;
        GuidSet _eventCreatures;
        GuidSet _portalGuards;
    };

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_the_black_morass_InstanceMapScript(map);
    }
};
}

void AddSC_instance_the_black_morass()
{
    using namespace TheBlackMorass;
    new instance_the_black_morass();
}
