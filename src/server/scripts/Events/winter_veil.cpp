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
#include "MotionMaster.h"
#include "SpellInfo.h"
#include "SpellScript.h"

namespace WinterVeil
{
/*######
## Crashin' Thrashin' Racer
######*/

enum CrashinThrashinRacer
{
    NPC_CRASHIN_THRASHIN_RACER          = 27664,
    NPC_BLUE_CRASHIN_THRASHIN_RACER     = 40281,

    SPELL_RACER_SLAM_HIT                = 49302,
    SPELL_RACER_DEATH_FLIP              = 49337,
    SPELL_RACER_KILL_COUNTER            = 49444
};

// The Racer Slam Bunny stands 20 yards in front of the racer
constexpr float RacerSlamDistance       = 20.0f;
constexpr float RacerSlamAngle          = float(M_PI) / 3.0f;
constexpr float RacerCrashDistance      = 3.0f;

// 49297 - Racer Slam
class spell_winter_veil_racer_slam : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_RACER_SLAM_HIT, SPELL_RACER_DEATH_FLIP, SPELL_RACER_KILL_COUNTER });
    }

    // A racer of somebody else that has not crashed a moment ago
    static bool IsTarget(Creature const* racer, Creature const* target)
    {
        return target != racer && target->IsAlive() && target->GetCharmerOrOwnerGUID() != racer->GetCharmerOrOwnerGUID() && !target->HasAura(SPELL_RACER_DEATH_FLIP);
    }

    static std::vector<Creature*> GetRacers(Creature const* racer, float range)
    {
        std::vector<Creature*> racers;
        for (uint32 entry : { NPC_CRASHIN_THRASHIN_RACER, NPC_BLUE_CRASHIN_THRASHIN_RACER })
        {
            std::vector<Creature*> found;
            racer->GetCreatureListWithEntryInGrid(found, entry, range);
            for (Creature* target : found)
                if (IsTarget(racer, target))
                    racers.push_back(target);
        }
        return racers;
    }

    void HandleAfterCast()
    {
        Creature* racer = GetCaster()->ToCreature();
        if (!racer)
            return;

        Position dest = racer->GetNearPosition(RacerSlamDistance, 0.0f);
        float distance = RacerSlamDistance;
        for (Creature* target : GetRacers(racer, RacerSlamDistance))
        {
            if (!racer->HasInArc(RacerSlamAngle, target) || racer->GetExactDist2d(target) >= distance)
                continue;

            distance = racer->GetExactDist2d(target);
            dest = target->GetPosition();
        }

        racer->CastSpell(dest, SPELL_RACER_SLAM_HIT, true);

        // Look for the crash when the racer has arrived
        Milliseconds const travelTime(uint32(distance / SPEED_CHARGE * float(IN_MILLISECONDS)) + 100);
        racer->m_Events.AddEventAtOffset([racer]()
        {
            for (Creature* target : GetRacers(racer, RacerCrashDistance))
            {
                target->CastSpell(target, SPELL_RACER_DEATH_FLIP, true);
                racer->CastSpell(racer, SPELL_RACER_KILL_COUNTER, true);
            }
        }, travelTime);
    }

    void Register() override
    {
        AfterCast.Register(&spell_winter_veil_racer_slam::HandleAfterCast);
    }
};
}

void AddSC_event_winter_veil()
{
    using namespace WinterVeil;
    RegisterSpellScript(spell_winter_veil_racer_slam);
}
