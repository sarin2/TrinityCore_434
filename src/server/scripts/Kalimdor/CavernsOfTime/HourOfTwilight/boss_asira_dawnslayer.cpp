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

#include "hour_of_twilight.h"
#include "Containers.h"
#include "DynamicObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"

namespace HourOfTwilight::AsiraDawnslayer
{
enum Spells
{
    SPELL_MARK_OF_SILENCE               = 102726,
    SPELL_THROW_KNIFE                   = 103597,
    SPELL_SILENCED                      = 103587,
    SPELL_CHOKING_SMOKE_BOMB            = 103558,
    SPELL_CHOKING_SMOKE_BOMB_DAMAGE     = 103790,
    SPELL_BLADE_BARRIER                 = 103419,
    SPELL_LESSER_BLADE_BARRIER          = 103562
};

enum Events
{
    EVENT_CHECK_PLAYERS = 1,
    EVENT_MOUNT_DRAKE,
    EVENT_INTRO,
    EVENT_LEAP_DOWN,
    EVENT_LANDED,
    EVENT_MARK_OF_SILENCE,
    EVENT_CHOKING_SMOKE_BOMB,
    EVENT_BLADE_BARRIER
};

enum Texts
{
    SAY_INTRO_1         = 0,
    SAY_INTRO_2         = 1,
    SAY_AGGRO           = 2,
    SAY_SMOKE_BOMB      = 3,
    SAY_SLAY            = 6,
    SAY_DEATH           = 7,
    SAY_WIPE            = 8
};

// She leaps from a ledge onto the drake which was sent for Thrall, the fight takes place in the canyon below
Position const CanyonLandingPosition = { 4254.0f, 558.0f, -6.3f, 5.6f };

struct boss_asira_dawnslayer : public BossAI
{
    boss_asira_dawnslayer(Creature* creature) : BossAI(creature, DATA_ASIRA_DAWNSLAYER), _introStarted(false), _bladeBarrierCast(false) { }

    void Reset() override
    {
        _Reset();
        _bladeBarrierCast = false;
        if (!_introStarted)
        {
            me->SetImmuneToAll(true);
            events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
        }
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_START_ENCOUNTER)
            StartIntro();
    }

    void JustEngagedWith(Unit* who) override
    {
        events.Reset();
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        NotifyThrall(ACTION_ENCOUNTER_STARTED);
        events.ScheduleEvent(EVENT_MARK_OF_SILENCE, 500ms);
        events.ScheduleEvent(EVENT_CHOKING_SMOKE_BOMB, 11s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        Talk(SAY_WIPE);
        CleanupEncounter();
        NotifyThrall(ACTION_ENCOUNTER_RESET);
        BossAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        CleanupEncounter();
        NotifyThrall(ACTION_ENCOUNTER_DONE);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return target->IsControlledByPlayer() && BossAI::CanAIAttack(target);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_bladeBarrierCast || !me->IsEngaged() || !me->HealthBelowPctDamaged(30, damage))
            return;

        _bladeBarrierCast = true;
        events.ScheduleEvent(EVENT_BLADE_BARRIER, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsEngaged() && !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    // Usually Thrall calls her, but she does not ignore players who come close to her ledge without him
                    if (!IsThrallNearby(60.0f) && IsPlayerNearby(30.0f))
                        StartIntro();
                    else
                        events.Repeat(1s);
                    break;
                case EVENT_MOUNT_DRAKE:
                    if (Creature* lifeWarden = GetLifeWarden())
                        me->EnterVehicle(lifeWarden);
                    events.ScheduleEvent(EVENT_INTRO, 1s + 500ms);
                    break;
                case EVENT_INTRO:
                    Talk(SAY_INTRO_1);
                    events.ScheduleEvent(EVENT_LEAP_DOWN, 4s);
                    break;
                case EVENT_LEAP_DOWN:
                    me->SetHomePosition(CanyonLandingPosition);
                    me->ExitVehicle();
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveJump(CanyonLandingPosition, 20.0f, 14.0f);
                    if (Creature* lifeWarden = GetLifeWarden())
                        lifeWarden->AI()->DoAction(ACTION_LIFE_WARDEN_FALL);
                    events.ScheduleEvent(EVENT_LANDED, 6s);
                    break;
                case EVENT_LANDED:
                    Talk(SAY_INTRO_2);
                    me->SetImmuneToAll(false);
                    break;
                case EVENT_MARK_OF_SILENCE:
                    DoCastAOE(SPELL_MARK_OF_SILENCE);
                    events.Repeat(8s + 500ms);
                    break;
                case EVENT_CHOKING_SMOKE_BOMB:
                    Talk(SAY_SMOKE_BOMB);
                    DoCastSelf(SPELL_CHOKING_SMOKE_BOMB);
                    events.Repeat(23s, 24s + 500ms);
                    break;
                case EVENT_BLADE_BARRIER:
                    DoCastSelf(SPELL_BLADE_BARRIER);
                    events.Repeat(25s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (me->IsEngaged())
            DoMeleeAttackIfReady();
    }

private:
    void StartIntro()
    {
        if (_introStarted)
            return;

        _introStarted = true;
        events.CancelEvent(EVENT_CHECK_PLAYERS);
        if (Creature* lifeWarden = GetLifeWarden())
            lifeWarden->AI()->DoAction(ACTION_LIFE_WARDEN_ARRIVE);
        events.ScheduleEvent(EVENT_MOUNT_DRAKE, 5s + 500ms);
    }

    Creature* GetLifeWarden() const
    {
        return me->FindNearestCreature(NPC_LIFE_WARDEN_SLAIN, 200.0f);
    }

    bool IsPlayerNearby(float distance) const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, distance))
                    return true;

        return false;
    }

    bool IsThrallNearby(float distance) const
    {
        Creature* thrall = instance->GetCreature(DATA_THRALL_CANYON);
        return thrall && me->IsWithinDistInMap(thrall, distance);
    }

    void CleanupEncounter()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_MARK_OF_SILENCE);
        me->RemoveAurasDueToSpell(SPELL_CHOKING_SMOKE_BOMB);
        me->RemoveDynObject(SPELL_CHOKING_SMOKE_BOMB);
    }

    void NotifyThrall(int32 action)
    {
        if (Creature* thrall = instance->GetCreature(DATA_THRALL_CANYON))
            if (thrall->IsAIEnabled())
                thrall->AI()->DoAction(action);
    }

    bool _introStarted;
    bool _bladeBarrierCast;
};

// 102726 - Mark of Silence
class spell_asira_dawnslayer_mark_of_silence : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Only spellcasters are marked
        targets.remove_if([](WorldObject const* target)
        {
            Unit const* unit = target->ToUnit();
            return !unit || !unit->IsPlayer() || unit->GetPowerType() != POWER_MANA;
        });

        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_asira_dawnslayer_mark_of_silence::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_asira_dawnslayer_mark_of_silence_AuraScript : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_THROW_KNIFE });
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();

        Unit* asira = GetCaster();
        if (!asira || !asira->IsAlive())
            return;

        asira->SetFacingToObject(GetTarget());
        asira->CastSpell(GetTarget(), SPELL_THROW_KNIFE, true);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_asira_dawnslayer_mark_of_silence_AuraScript::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 103597 - Throw Knife
class spell_asira_dawnslayer_throw_knife : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_MARK_OF_SILENCE, SPELL_SILENCED });
    }

    // The knife hits the first player on its way
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });
        if (targets.size() <= 1)
            return;

        targets.sort(Trinity::ObjectDistanceOrderPred(caster));
        targets.resize(1);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        if (GetHitUnit()->HasAura(SPELL_MARK_OF_SILENCE))
            GetCaster()->CastSpell(GetHitUnit(), SPELL_SILENCED, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_asira_dawnslayer_throw_knife::FilterTargets, EFFECT_1, TARGET_UNIT_CONE_ENEMY_24);
        OnEffectHitTarget.Register(&spell_asira_dawnslayer_throw_knife::HandleHit, EFFECT_1, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 103558 - Choking Smoke Bomb
class spell_asira_dawnslayer_choking_smoke_bomb : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CHOKING_SMOKE_BOMB_DAMAGE });
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        if (DynamicObject const* smoke = GetTarget()->GetDynObject(GetId()))
            GetTarget()->CastSpell(smoke->GetPosition(), SPELL_CHOKING_SMOKE_BOMB_DAMAGE, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_asira_dawnslayer_choking_smoke_bomb::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 103419 - Blade Barrier
// 103562 - Lesser Blade Barrier
class spell_asira_dawnslayer_blade_barrier : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_BLADE_BARRIER, SPELL_LESSER_BLADE_BARRIER });
    }

    void HandleAbsorb(AuraEffect* aurEff, DamageInfo& damageInfo, uint32& absorbAmount)
    {
        PreventDefaultAction();
        absorbAmount = 0;

        // Weak attacks only deal a single point of damage, a strong one breaks the barrier
        if (damageInfo.GetDamage() < uint32(aurEff->GetAmount()))
        {
            if (damageInfo.GetDamage() > 1)
                damageInfo.AbsorbDamage(damageInfo.GetDamage() - 1);
        }
        else
            Remove(AuraRemoveFlags::ByEnemySpell);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetId() == SPELL_BLADE_BARRIER && GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByEnemySpell))
            GetTarget()->CastSpell(GetTarget(), SPELL_LESSER_BLADE_BARRIER, true);
    }

    void Register() override
    {
        OnEffectAbsorb.Register(&spell_asira_dawnslayer_blade_barrier::HandleAbsorb, EFFECT_0);
        AfterEffectRemove.Register(&spell_asira_dawnslayer_blade_barrier::HandleRemove, EFFECT_0, SPELL_AURA_SCHOOL_ABSORB, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_boss_asira_dawnslayer()
{
    using namespace HourOfTwilight;
    using namespace HourOfTwilight::AsiraDawnslayer;
    RegisterHourOfTwilightCreatureAI(boss_asira_dawnslayer);
    RegisterSpellAndAuraScriptPair(spell_asira_dawnslayer_mark_of_silence, spell_asira_dawnslayer_mark_of_silence_AuraScript);
    RegisterSpellScript(spell_asira_dawnslayer_throw_knife);
    RegisterSpellScript(spell_asira_dawnslayer_choking_smoke_bomb);
    RegisterSpellScript(spell_asira_dawnslayer_blade_barrier);
}
