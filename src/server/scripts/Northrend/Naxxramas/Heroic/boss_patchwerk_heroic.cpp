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
#include "InstanceScript.h"
#include "naxxramas_heroic.h"
#include "ScriptedCreature.h"

namespace Naxxramas::Heroic::Patchwerk
{
enum Spells
{
    SPELL_HATEFUL_STRIKE    = 130520,
    SPELL_SLIME_BOLT        = 130522,
    SPELL_FRENZY            = 28131,
    SPELL_BERSERK           = 26662
};

enum Texts
{
    SAY_AGGRO               = 0,
    SAY_SLAY                = 1,
    SAY_DEATH               = 2,
    EMOTE_BERSERK           = 3,
    EMOTE_FRENZY            = 4
};

enum Events
{
    EVENT_HATEFUL_STRIKE    = 1,
    EVENT_BERSERK,
    EVENT_SLIME_BOLT,
    EVENT_CHECK_REACH
};

// Threat of a strike: five times its damage, so the players who take the strikes keep their places behind the tank
constexpr float HatefulStrikeThreat10 = 1075000.0f;
constexpr float HatefulStrikeThreat25 = 1800000.0f;

struct boss_patchwerk_heroic : public BossAI
{
    boss_patchwerk_heroic(Creature* creature) : BossAI(creature, BOSS_PATCHWERK), _frenzy(false), _unreachable(0) { }

    void Reset() override
    {
        _Reset();
        _frenzy = false;
        _unreachable = 0;
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        events.ScheduleEvent(EVENT_HATEFUL_STRIKE, 1s);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 7min);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER && roll_chance_i(20))
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_frenzy || damage >= me->GetHealth() || !me->HealthBelowPctDamaged(5, damage))
            return;

        _frenzy = true;
        DoCastSelf(SPELL_FRENZY, true);
        Talk(EMOTE_FRENZY);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_HATEFUL_STRIKE:
                    DoHatefulStrike();
                    events.Repeat(Is25ManRaid() ? 1200ms : 1500ms);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    Talk(EMOTE_BERSERK);
                    events.ScheduleEvent(EVENT_SLIME_BOLT, 30s);
                    break;
                case EVENT_SLIME_BOLT:
                    DoCastAOE(SPELL_SLIME_BOLT, true);
                    events.Repeat(5s);
                    break;
                case EVENT_CHECK_REACH:
                    // Nobody may lead him around the hall: a victim that stays out of reach is fetched.
                    // Right to his own place, a point in front of a wall can be outside of the hall
                    if (!me->GetVictim() || (me->IsWithinMeleeRange(me->GetVictim()) && me->IsWithinLOSInMap(me->GetVictim())))
                        _unreachable = 0;
                    else if (++_unreachable >= 5)
                    {
                        _unreachable = 0;
                        me->GetVictim()->NearTeleportTo(me->GetPosition());
                    }
                    events.Repeat(1s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    // The strike hits the healthiest of the players who follow the tank in the threat list (two players with 10, three with 25 players)
    void DoHatefulStrike()
    {
        Unit* victim = me->GetVictim();
        Unit* target = nullptr;
        uint8 candidates = Is25ManRaid() ? 3 : 2;

        for (ThreatReference const* ref : me->GetThreatManager().GetSortedThreatList())
        {
            Unit* unit = ref->GetVictim();
            if (unit == victim || unit->GetTypeId() != TYPEID_PLAYER || !ref->IsAvailable() || !me->IsWithinMeleeRange(unit))
                continue;

            if (!target || unit->GetHealth() > target->GetHealth())
                target = unit;

            if (!--candidates)
                break;
        }

        if (!target)
            target = victim;

        float const threat = Is25ManRaid() ? HatefulStrikeThreat25 : HatefulStrikeThreat10;
        AddThreat(victim, threat);
        if (target != victim)
            AddThreat(target, threat);

        DoCast(target, SPELL_HATEFUL_STRIKE, true);
    }

    bool _frenzy;
    uint8 _unreachable;
};
}

void AddSC_boss_patchwerk_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Patchwerk;
    RegisterNaxxramasCreatureAI(boss_patchwerk_heroic);
}
