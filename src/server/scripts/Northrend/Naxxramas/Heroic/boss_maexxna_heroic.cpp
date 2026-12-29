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
#include "Containers.h"
#include "GridNotifiers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::Maexxna
{
enum Spells
{
    // Maexxna
    SPELL_WEB_SPRAY                 = 130042,
    SPELL_POISON_SHOCK              = 130044,
    SPELL_NECROTIC_POISON           = 130046,
    SPELL_ENRAGE                    = 130048,
    SPELL_BERSERK                   = 26662,

    // Wrapped player
    SPELL_WEB_WRAP                  = 130040
};

enum Texts
{
    EMOTE_SPIDERS                   = 0,
    EMOTE_WEB_WRAP                  = 1,
    EMOTE_WEB_SPRAY                 = 2,
    EMOTE_ENRAGE                    = 3
};

enum Events
{
    EVENT_WEB_WRAP                  = 1,
    EVENT_SPIDERLINGS,
    EVENT_WEB_SPRAY,
    EVENT_POISON_SHOCK,
    EVENT_NECROTIC_POISON,
    EVENT_CHECK_REACH,
    EVENT_BERSERK
};

// Points high on the wall, only ranged attacks reach a cocoon
Position const WrapPositions[] =
{
    { 3562.4f, -3890.4f, 314.3f, 3.1f },
    { 3560.8f, -3878.1f, 316.2f, 3.4f },
    { 3555.0f, -3863.2f, 314.5f, 3.6f },
    { 3549.0f, -3855.1f, 311.6f, 3.8f },
    { 3538.3f, -3844.7f, 314.2f, 4.1f },
    { 3526.4f, -3838.7f, 317.1f, 4.3f },
    { 3507.8f, -3832.7f, 319.0f, 4.6f },
    { 3493.4f, -3834.1f, 318.7f, 4.8f }
};

constexpr float WrapFlightSpeed = 20.0f;
constexpr float SpiderlingDistance = 22.0f;     // of both groups, on her left and on her right side
constexpr float SpiderlingSpread = 3.0f;
constexpr float SpiderlingStartThreat = 100.0f;

// The whole fight follows a clock of 40 seconds which starts with the pull and with every Web Spray
constexpr Milliseconds SprayInterval = 40s;
constexpr Milliseconds PoisonFreeTimeBeforeSpray = 4s;

uint32 GetVariant(uint32 spellId, Unit const* unit)
{
    return sSpellMgr->GetSpellIdForDifficulty(spellId, unit);
}

struct boss_maexxna_heroic : public BossAI
{
    boss_maexxna_heroic(Creature* creature) : BossAI(creature, BOSS_MAEXXNA), _enraged(false) { }

    void Reset() override
    {
        _Reset();
        _enraged = false;
        _reachCheck.Reset();
        ReleaseWrappedPlayers();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        events.ScheduleEvent(EVENT_WEB_WRAP, randtime(18s, 20s));
        events.ScheduleEvent(EVENT_SPIDERLINGS, 30s);
        events.ScheduleEvent(EVENT_WEB_SPRAY, SprayInterval);
        events.ScheduleEvent(EVENT_POISON_SHOCK, randtime(9s, 11s));
        events.ScheduleEvent(EVENT_NECROTIC_POISON, randtime(12s, 15s));
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 9min);
    }

    // Nobody can be reached in a cocoon
    bool CanAIAttack(Unit const* who) const override
    {
        return BossAI::CanAIAttack(who) && !who->HasAura(GetVariant(SPELL_WEB_WRAP, me));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        ReleaseWrappedPlayers();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (!_enraged && HealthBelowPct(30))
        {
            _enraged = true;
            DoCastSelf(SPELL_ENRAGE, true);
            Talk(EMOTE_ENRAGE);
        }

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WEB_WRAP:
                    WrapPlayers();
                    break;
                case EVENT_SPIDERLINGS:
                    SummonSpiderlings();
                    break;
                case EVENT_WEB_SPRAY:
                    Talk(EMOTE_WEB_SPRAY);
                    DoCastAOE(SPELL_WEB_SPRAY, true);
                    events.Repeat(SprayInterval);
                    events.RescheduleEvent(EVENT_WEB_WRAP, 19s);
                    events.RescheduleEvent(EVENT_SPIDERLINGS, 30s);
                    // Both would kill a victim who cannot be healed
                    events.RescheduleEvent(EVENT_POISON_SHOCK, randtime(9s, 11s));
                    events.RescheduleEvent(EVENT_NECROTIC_POISON, randtime(12s, 15s));
                    break;
                case EVENT_POISON_SHOCK:
                    DoCastAOE(SPELL_POISON_SHOCK);
                    events.Repeat(randtime(9s, 11s));
                    break;
                case EVENT_NECROTIC_POISON:
                    // The healers need the last seconds before a Web Spray to prepare her victim
                    if (Milliseconds(events.GetTimeUntilEvent(EVENT_WEB_SPRAY)) >= PoisonFreeTimeBeforeSpray)
                        DoCastVictim(SPELL_NECROTIC_POISON);
                    events.Repeat(randtime(12s, 15s));
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void ReleaseWrappedPlayers()
    {
        instance->DoRemoveAurasDueToSpellOnPlayers(GetVariant(SPELL_WEB_WRAP, me));
    }

    void WrapPlayers()
    {
        std::list<Unit*> targets;
        SelectTargetList(targets, Is25ManRaid() ? 2 : 1, SELECT_TARGET_RANDOM, 0, [this](Unit const* target)
        {
            return target->GetTypeId() == TYPEID_PLAYER && target != me->GetVictim();
        });

        if (targets.empty())
            return;

        Talk(EMOTE_WEB_WRAP);

        std::vector<Position> positions(std::begin(WrapPositions), std::end(WrapPositions));
        Trinity::Containers::RandomShuffle(positions);

        for (Unit* target : targets)
        {
            Position const& position = positions.back();
            if (Creature* cocoon = me->SummonCreature(NPC_H_WEB_WRAP, position, TEMPSUMMON_MANUAL_DESPAWN))
            {
                cocoon->AI()->SetGUID(target->GetGUID());
                target->GetMotionMaster()->MoveJump(position, WrapFlightSpeed, WrapFlightSpeed);
            }
            positions.pop_back();
        }
    }

    void SummonSpiderlings()
    {
        Talk(EMOTE_SPIDERS);

        uint32 const count = Is25ManRaid() ? urand(8, 10) : urand(4, 5);
        Position const sides[] =
        {
            me->GetFirstCollisionPosition(SpiderlingDistance, float(M_PI_2)),
            me->GetFirstCollisionPosition(SpiderlingDistance, -float(M_PI_2))
        };

        for (uint32 i = 0; i < count; ++i)
        {
            Position position = sides[i % std::size(sides)];
            me->MovePositionToFirstCollision(position, frand(0.0f, SpiderlingSpread), frand(0.0f, 2.0f * float(M_PI)));
            if (Creature* spiderling = me->SummonCreature(NPC_H_SPIDERLING, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5s))
            {
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                {
                    AddThreat(target, SpiderlingStartThreat, spiderling);
                    spiderling->AI()->AttackStart(target);
                }
            }
        }
    }

    bool _enraged;
    ReachCheck _reachCheck;
};

// Holds a player on the wall until it is destroyed
struct npc_web_wrap_heroic : public NullCreatureAI
{
    npc_web_wrap_heroic(Creature* creature) : NullCreatureAI(creature) { }

    void InitializeAI() override
    {
        me->SetVisible(false);
        me->SetDisableGravity(true);
    }

    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        _victimGUID = guid;

        Unit* victim = ObjectAccessor::GetUnit(*me, _victimGUID);
        if (!victim)
            return;

        // The web closes when the player hits the wall
        _scheduler.Schedule(Milliseconds(uint32(me->GetExactDist(victim) / WrapFlightSpeed * float(IN_MILLISECONDS)) + 1), [this](TaskContext /*context*/)
        {
            CloseWeb();
        });
    }

    void JustDied(Unit* /*killer*/) override
    {
        _scheduler.CancelAll();
        if (Unit* victim = ObjectAccessor::GetUnit(*me, _victimGUID))
            victim->RemoveAurasDueToSpell(GetVariant(SPELL_WEB_WRAP, me));

        me->DespawnOrUnsummon(5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    bool IsHoldingVictim() const
    {
        Unit* victim = ObjectAccessor::GetUnit(*me, _victimGUID);
        return victim && victim->IsAlive() && victim->HasAura(GetVariant(SPELL_WEB_WRAP, me));
    }

    void CloseWeb()
    {
        Unit* victim = ObjectAccessor::GetUnit(*me, _victimGUID);
        if (victim && victim->IsAlive())
            victim->CastSpell(victim, GetVariant(SPELL_WEB_WRAP, me), me->GetGUID());

        if (!IsHoldingVictim())
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->SetVisible(true);

        // Disappears with the aura, whether the time is over or the player has died
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            if (IsHoldingVictim())
                context.Repeat();
            else
                me->DespawnOrUnsummon();
        });
    }

    ObjectGuid _victimGUID;
    TaskScheduler _scheduler;
};

struct npc_maexxna_spiderling_heroic : public ScriptedAI
{
    npc_maexxna_spiderling_heroic(Creature* creature) : ScriptedAI(creature) { }

    // Nobody can be reached in a cocoon
    bool CanAIAttack(Unit const* who) const override
    {
        return !who->HasAura(GetVariant(SPELL_WEB_WRAP, me));
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// 130042, 130043 - Web Spray
class spell_maexxna_heroic_web_spray : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // The players in the cocoons are stunned already
        targets.remove_if(Trinity::UnitAuraCheck(true, GetVariant(SPELL_WEB_WRAP, GetCaster())));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_maexxna_heroic_web_spray::FilterTargets, EFFECT_ALL, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};
}

void AddSC_boss_maexxna_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Maexxna;
    RegisterNaxxramasCreatureAI(boss_maexxna_heroic);
    RegisterNaxxramasCreatureAI(npc_web_wrap_heroic);
    RegisterNaxxramasCreatureAI(npc_maexxna_spiderling_heroic);
    RegisterSpellScript(spell_maexxna_heroic_web_spray);
}
