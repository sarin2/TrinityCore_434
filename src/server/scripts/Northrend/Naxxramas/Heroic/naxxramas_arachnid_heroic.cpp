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
#include "naxxramas_heroic.h"
#include "ScriptedCreature.h"

namespace Naxxramas::Heroic::ArachnidQuarter
{
enum Spells
{
    // Venom Stalker
    SPELL_POISON_CHARGE             = 130064    // leaves a poison on everybody near the target
};

enum Events
{
    // Venom Stalker
    EVENT_POISON_CHARGE             = 1
};

constexpr float PackRadius = 12.0f;             // the packs stand at least 13 yards apart from each other
constexpr float ChargeMinimumDistance = 8.0f;
constexpr float ChargeMaximumDistance = 40.0f;

// The other creatures of the wing use SmartAI
struct npc_venom_stalker_heroic : public ScriptedAI
{
    npc_venom_stalker_heroic(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        me->CallForHelp(PackRadius);
        DoCast(who, SPELL_POISON_CHARGE);
        _events.ScheduleEvent(EVENT_POISON_CHARGE, randtime(15s, 20s));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CHARGING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_POISON_CHARGE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit)
                    {
                        return unit->GetTypeId() == TYPEID_PLAYER && !me->IsWithinCombatRange(unit, ChargeMinimumDistance) && me->IsWithinCombatRange(unit, ChargeMaximumDistance) && me->IsWithinLOSInMap(unit);
                    }))
                    {
                        DoCast(target, SPELL_POISON_CHARGE);
                        _events.Repeat(randtime(15s, 20s));
                    }
                    else
                        _events.Repeat(2s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};
}

void AddSC_naxxramas_arachnid_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::ArachnidQuarter;
    RegisterNaxxramasCreatureAI(npc_venom_stalker_heroic);
}
