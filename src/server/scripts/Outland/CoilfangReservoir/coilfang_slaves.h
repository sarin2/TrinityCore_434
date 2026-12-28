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

#ifndef COILFANG_SLAVES_H
#define COILFANG_SLAVES_H

#include "Creature.h"
#include "CreatureAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include <unordered_map>

// The slaves of the naga are neutral until their master calls for help. They fight only as long as he lives.
class CoilfangSlaves
{
    public:
        void AddSlave(Creature const* slave)
        {
            _masters.emplace(slave->GetGUID(), ObjectGuid::Empty);
        }

        void RemoveSlave(Creature const* slave)
        {
            _masters.erase(slave->GetGUID());
        }

        void Call(Creature* master)
        {
            Unit* target = master->GetVictim();
            if (!target)
                target = master->GetCombatManager().GetAnyTarget();
            if (!target)
                return;

            for (auto& [slaveGUID, masterGUID] : _masters)
            {
                Creature* slave = masterGUID.IsEmpty() ? master->GetMap()->GetCreature(slaveGUID) : nullptr;
                if (!slave || !slave->IsAlive() || slave->IsInEvadeMode() || slave->GetExactDist(master) > CallDistance)
                    continue;

                masterGUID = master->GetGUID();
                slave->SetFaction(master->GetFaction());
                slave->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
                slave->EngageWithTarget(target);
            }
        }

        // The fight was lost, they go back to work
        void SendBack(Creature const* master)
        {
            for (auto& [slaveGUID, masterGUID] : _masters)
            {
                if (masterGUID != master->GetGUID())
                    continue;

                masterGUID.Clear();
                if (Creature* slave = master->GetMap()->GetCreature(slaveGUID))
                {
                    slave->RestoreFaction();
                    if (slave->IsAlive() && slave->IsEngaged() && slave->IsAIEnabled())
                        slave->AI()->EnterEvadeMode();
                }
            }
        }

        void Free(Creature const* master)
        {
            for (auto itr = _masters.begin(); itr != _masters.end();)
            {
                if (itr->second != master->GetGUID())
                {
                    ++itr;
                    continue;
                }

                Creature* slave = master->GetMap()->GetCreature(itr->first);
                itr = _masters.erase(itr);
                if (!slave || !slave->IsAlive() || !slave->IsAIEnabled())
                    continue;

                if (slave->IsEngaged())
                    slave->AI()->EnterEvadeMode();
                slave->ClearUnitState(UNIT_STATE_EVADE);
                slave->SetReactState(REACT_PASSIVE);
                slave->SetFaction(FACTION_FRIENDLY);
                slave->SetImmuneToAll(true);
                slave->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
                slave->AI()->Talk(SayFreed);

                slave->GetMotionMaster()->Clear();
                slave->GetMotionMaster()->MovePoint(0, slave->GetFirstCollisionPosition(FleeDistance, slave->GetRelativeAngle(master) + float(M_PI) + frand(-0.6f, 0.6f)));
                slave->DespawnOrUnsummon(6s);
            }
        }

    private:
        static constexpr float CallDistance = 20.0f;
        static constexpr float FleeDistance = 30.0f;
        static constexpr uint8 SayFreed = 0;

        std::unordered_map<ObjectGuid /*slave*/, ObjectGuid /*master*/> _masters;
};

#endif // COILFANG_SLAVES_H
