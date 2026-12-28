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
This placeholder for the instance is needed for dungeon finding to be able
to give credit after the boss defined in lastEncounterDungeon is killed.
Without it, the party doing random dungeon won't get satchel of spoils and
gets instead the deserter debuff.
*/

#include "ScriptMgr.h"
#include "Creature.h"
#include "InstanceScript.h"
#include "MotionMaster.h"
#include "Player.h"
#include "the_underbog.h"

namespace TheUnderbog
{
ObjectData const creatureData[] =
{
    { NPC_GHAZAN,   DATA_GHAZAN },
    { 0,            0           } // END
};

class instance_the_underbog : public InstanceMapScript
{
public:
    instance_the_underbog() : InstanceMapScript(TheUndebogScriptName, 546) { }

    InstanceScript* GetInstanceScript(InstanceMap* map) const override
    {
        return new instance_the_underbog_InstanceMapScript(map);
    }

    struct instance_the_underbog_InstanceMapScript : public InstanceScript
    {
        instance_the_underbog_InstanceMapScript(InstanceMap* map) : InstanceScript(map)
        {
            LoadObjectData(creatureData, nullptr);
        }

        void OnCreatureCreate(Creature* creature) override
        {
            InstanceScript::OnCreatureCreate(creature);

            // Ghaz'an swims in the water until the players are near. The path is not part of his addon data because he must not return to it after he has left it
            if (creature->GetEntry() == NPC_GHAZAN)
            {
                creature->LoadPath(PATH_GHAZAN_WATER);
                creature->SetDefaultMovementType(WAYPOINT_MOTION_TYPE);
                creature->GetMotionMaster()->Initialize();
            }
        }
    };
};

Position const GhazanPlatformPos = { 252.492f, -460.927f, 81.3728f, 3.54346f };

// 4303 - Near the end of the walkway. Ghaz'an leaves the water and climbs up to his platform
class at_underbog_ghazan : public AreaTriggerScript
{
public:
    at_underbog_ghazan() : AreaTriggerScript("at_underbog_ghazan") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
    {
        InstanceScript* instance = player->GetInstanceScript();
        if (!instance || player->IsGameMaster())
            return true;

        // He has a waypoint path as long as he is in the water
        Creature* ghazan = instance->GetCreature(DATA_GHAZAN);
        if (!ghazan || !ghazan->IsAlive() || ghazan->IsInCombat() || ghazan->IsInEvadeMode() || !ghazan->GetWaypointPath())
            return true;

        ghazan->LoadPath(0);
        ghazan->SetDefaultMovementType(IDLE_MOTION_TYPE);
        ghazan->SetHomePosition(GhazanPlatformPos);
        ghazan->GetMotionMaster()->Initialize();
        ghazan->GetMotionMaster()->MovePoint(POINT_GHAZAN_PLATFORM, GhazanPlatformPos);
        return true;
    }
};
}

void AddSC_instance_the_underbog()
{
    using namespace TheUnderbog;
    new instance_the_underbog();
    new at_underbog_ghazan();
}
