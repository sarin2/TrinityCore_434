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
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::Gluth
{
enum Spells
{
    SPELL_MORTAL_WOUND          = 130550,
    SPELL_FRENZY                = 130552,
    SPELL_TERRIFYING_ROAR       = 130554,
    SPELL_DECIMATE              = 130560,
    SPELL_DECIMATE_DAMAGE       = 28375,
    SPELL_DEVOUR_ZOMBIE         = 130562,
    SPELL_BERSERK               = 26662
};

enum Texts
{
    EMOTE_SPOTS_ZOMBIE          = 0,
    EMOTE_DECIMATE              = 1,
    EMOTE_FRENZY                = 2,
    EMOTE_DEVOURS_ALL           = 3,
    EMOTE_BERSERK               = 4
};

enum Events
{
    EVENT_MORTAL_WOUND          = 1,
    EVENT_FRENZY,
    EVENT_TERRIFYING_ROAR,
    EVENT_DECIMATE,
    EVENT_DECIMATE_ZOMBIES,
    EVENT_SUMMON_ZOMBIE,
    EVENT_DEVOUR_ZOMBIE,
    EVENT_CHECK_REACH,
    EVENT_BERSERK,

    // Zombie Chow
    EVENT_WALK_TO_GLUTH
};

enum Actions
{
    ACTION_DECIMATED            = 1
};

// The three grates of the room
Position const ZombieGrates[] =
{
    { 3267.9f, -3172.1f, 297.6f, 0.65f },
    { 3253.2f, -3132.3f, 297.6f, 5.9f },
    { 3308.3f, -3185.8f, 297.6f, 1.8f }
};

constexpr float GrateRadius = 7.0f;
constexpr float DevourRange = 10.0f;

struct boss_gluth_heroic : public BossAI
{
    boss_gluth_heroic(Creature* creature) : BossAI(creature, BOSS_GLUTH), _devoured(0) { }

    void Reset() override
    {
        _Reset();
        _devoured = 0;
        _reachCheck.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        events.ScheduleEvent(EVENT_DEVOUR_ZOMBIE, 3s);
        events.ScheduleEvent(EVENT_SUMMON_ZOMBIE, 6s);
        events.ScheduleEvent(EVENT_MORTAL_WOUND, 10s);
        events.ScheduleEvent(EVENT_FRENZY, 10s);
        events.ScheduleEvent(EVENT_TERRIFYING_ROAR, 20s);
        events.ScheduleEvent(EVENT_DECIMATE, 105s);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 330s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The zombies fall with him, their bodies stay for a moment
        SummonList zombies = summons;
        summons.clear();
        for (ObjectGuid const& guid : zombies)
            if (Creature* zombie = ObjectAccessor::GetCreature(*me, guid))
                if (zombie->IsAlive())
                    zombie->KillSelf();

        _JustDied();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim() || !CheckInRoom())
            return;

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MORTAL_WOUND:
                    DoCastVictim(SPELL_MORTAL_WOUND, true);
                    events.Repeat(10s);
                    break;
                case EVENT_FRENZY:
                    Talk(EMOTE_FRENZY);
                    DoCastSelf(SPELL_FRENZY, true);
                    events.Repeat(10s);
                    break;
                case EVENT_TERRIFYING_ROAR:
                    DoCastAOE(SPELL_TERRIFYING_ROAR, true);
                    events.Repeat(20s);
                    break;
                case EVENT_DECIMATE:
                    Talk(EMOTE_DECIMATE);
                    DoCastAOE(SPELL_DECIMATE, true);
                    events.ScheduleEvent(EVENT_DECIMATE_ZOMBIES, 1s);
                    events.Repeat(105s);
                    break;
                case EVENT_DECIMATE_ZOMBIES:
                    summons.DoAction(ACTION_DECIMATED, EntryCheckPredicate(NPC_H_ZOMBIE_CHOW));
                    break;
                case EVENT_SUMMON_ZOMBIE:
                    SummonZombie();
                    events.Repeat(Is25ManRaid() ? 6s : 12s);
                    break;
                case EVENT_DEVOUR_ZOMBIE:
                    DevourZombie();
                    events.Repeat(3s);
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    Talk(EMOTE_BERSERK);
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void SummonZombie()
    {
        Position position = ZombieGrates[urand(0, 2)];
        me->MovePositionToFirstCollision(position, frand(0.0f, GrateRadius), frand(0.0f, float(2 * M_PI)));

        Creature* zombie = me->SummonCreature(NPC_H_ZOMBIE_CHOW, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000);
        if (!zombie)
            return;

        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* unit) { return unit->IsPlayer() && !me->IsWithinMeleeRange(unit); });
        if (!target)
            target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true);

        if (target)
            zombie->AI()->AttackStart(target);
    }

    void DevourZombie()
    {
        Creature* food = nullptr;
        for (ObjectGuid const& guid : summons)
            if (Creature* zombie = ObjectAccessor::GetCreature(*me, guid))
                if (zombie->IsAlive() && me->GetExactDist(zombie) <= DevourRange && (!food || me->GetExactDist(zombie) < me->GetExactDist(food)))
                    food = zombie;

        if (!food)
        {
            _devoured = 0;
            return;
        }

        // One zombie every three seconds: the fourth in a row is the fourth within ten seconds
        Talk(++_devoured == 4 ? EMOTE_DEVOURS_ALL : EMOTE_SPOTS_ZOMBIE);
        me->SetFacingToObject(food);
        DoCast(food, SPELL_DEVOUR_ZOMBIE, true);
    }

    uint32 _devoured;
    ReachCheck _reachCheck;
};

struct npc_zombie_chow_heroic : public ScriptedAI
{
    npc_zombie_chow_heroic(Creature* creature) : ScriptedAI(creature), _claimed(false), _decimated(false) { }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (_claimed || _decimated || !attacker || damage >= me->GetHealth())
            return;

        // The first one who hits a zombie keeps it: nobody else can deal more damage than it has health
        if (Player* player = attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
        {
            _claimed = true;
            AddThreat(player, float(me->GetMaxHealth()));
        }
    }

    void DoAction(int32 action) override
    {
        // One that has appeared after Decimate was not hit by it and hunts the players
        if (action != ACTION_DECIMATED || _decimated || !me->IsAlive() || me->HealthAbovePct(10))
            return;

        _decimated = true;
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetTarget(ObjectGuid::Empty);
        me->GetMotionMaster()->Clear();
        me->SetWalk(true);
        _events.ScheduleEvent(EVENT_WALK_TO_GLUTH, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_decimated)
        {
            if (UpdateVictim())
                DoMeleeAttackIfReady();
            return;
        }

        _events.Update(diff);

        // The path is renewed all the time, because Gluth moves and the zombie may have been stopped or pulled away
        if (_events.ExecuteEvent() == EVENT_WALK_TO_GLUTH)
        {
            if (TempSummon* summon = me->ToTempSummon())
                if (Unit* gluth = summon->GetSummoner())
                    if (me->GetExactDist2d(gluth) > DevourRange / 2 && me->CanFreeMove())
                        me->GetMotionMaster()->MovePoint(0, gluth->GetPosition());

            _events.Repeat(1500ms);
        }
    }

private:
    EventMap _events;
    bool _claimed;
    bool _decimated;
};

// 130560, 130561 - Decimate
class spell_naxx_heroic_decimate : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DECIMATE_DAMAGE });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        int32 const damage = int32(target->GetHealth()) - int32(target->CountPctFromMaxHealth(5));
        if (damage > 0)
            GetCaster()->CastSpell(target, SPELL_DECIMATE_DAMAGE, CastSpellExtraArgs(TRIGGERED_FULL_MASK).AddSpellBP0(damage));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_naxx_heroic_decimate::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};
}

void AddSC_boss_gluth_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Gluth;
    RegisterNaxxramasCreatureAI(boss_gluth_heroic);
    RegisterNaxxramasCreatureAI(npc_zombie_chow_heroic);
    RegisterSpellScript(spell_naxx_heroic_decimate);
}
