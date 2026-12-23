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


#include "end_time.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"

namespace EndTime::EchoOfBaine
{
enum Spells
{
    // Echo of Baine
    SPELL_PULVERIZE             = 101626,
    SPELL_PULVERIZE_DAMAGE      = 101627,
    SPELL_THROW_TOTEM           = 101615,
    SPELL_MOLTEN_AXE            = 101836,

    // Players
    SPELL_MOLTEN_FISTS_PERIODIC = 101865,
    SPELL_MOLTEN_FISTS          = 101866,
    SPELL_THROW_TOTEM_BACK      = 101603,
    SPELL_THROW_TOTEM_BACK_STUN = 101602
};

enum Events
{
    EVENT_PULVERIZE = 1,
    EVENT_THROW_TOTEM
};

enum Texts
{
    SAY_INTRO       = 0,
    SAY_AGGRO       = 1,
    SAY_PULVERIZE   = 2,
    SAY_SLAY        = 3,
    SAY_DEATH       = 4
};

constexpr float PlatformSearchRange = 12.0f;

struct boss_echo_of_baine : public BossAI
{
    boss_echo_of_baine(Creature* creature) : BossAI(creature, DATA_ECHO_OF_BAINE), _introDone(false) { }

    void Reset() override
    {
        _Reset();
        RebuildPlatforms();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!_introDone && who->IsPlayer() && me->IsWithinDistInMap(who, 65.0f))
        {
            _introDone = true;
            Talk(SAY_INTRO);
        }

        BossAI::MoveInLineOfSight(who);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        _introDone = true;
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        instance->DoCastSpellOnPlayers(SPELL_MOLTEN_FISTS_PERIODIC);
        events.ScheduleEvent(EVENT_THROW_TOTEM, 10s);
        events.ScheduleEvent(EVENT_PULVERIZE, 30s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        CleanupEncounter();
        summons.DespawnAll();
        RebuildPlatforms();
        _DespawnAtEvade();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        CleanupEncounter();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != EVENT_JUMP)
            return;

        me->CastSpell(me->GetPosition(), SPELL_PULVERIZE_DAMAGE, true);
        if (GameObject* platform = GetIntactPlatformNear(me))
        {
            platform->SetDestructibleState(GO_DESTRUCTIBLE_DESTROYED, me, true);
            me->GetMotionMaster()->MoveFall();
        }

        me->SetReactState(REACT_AGGRESSIVE);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_PULVERIZE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.0f, true))
                    {
                        // Baine lands in the middle of the platform the target is standing on
                        if (GameObject* platform = GetIntactPlatformNear(target))
                            if (Creature* island = platform->FindNearestCreature(NPC_ROCK_ISLAND, 10.0f))
                                target = island;

                        Talk(SAY_PULVERIZE);
                        me->SetReactState(REACT_PASSIVE);
                        me->AttackStop();
                        me->CastSpell(target, SPELL_PULVERIZE);
                        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != EFFECT_MOTION_TYPE)
                            me->SetReactState(REACT_AGGRESSIVE);
                    }
                    events.Repeat(40s);
                    break;
                case EVENT_THROW_TOTEM:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 100.0f, true))
                        DoCast(target, SPELL_THROW_TOTEM);
                    events.Repeat(25s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void CleanupEncounter()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_MOLTEN_FISTS_PERIODIC);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_MOLTEN_FISTS);
    }

    GameObject* GetIntactPlatformNear(WorldObject const* target) const
    {
        GameObject* nearest = nullptr;
        float nearestDistance = PlatformSearchRange;
        for (uint32 entry : { GO_BAINE_PLATFORM_1, GO_BAINE_PLATFORM_2, GO_BAINE_PLATFORM_3, GO_BAINE_PLATFORM_4 })
        {
            GameObject* platform = target->FindNearestGameObject(entry, 25.0f);
            if (!platform || platform->GetDestructibleState() == GO_DESTRUCTIBLE_DESTROYED)
                continue;

            float distance = target->GetExactDist2d(platform);
            if (distance > nearestDistance)
                continue;

            nearest = platform;
            nearestDistance = distance;
        }

        return nearest;
    }

    void RebuildPlatforms()
    {
        for (uint32 entry : { GO_BAINE_PLATFORM_1, GO_BAINE_PLATFORM_2, GO_BAINE_PLATFORM_3, GO_BAINE_PLATFORM_4 })
            if (GameObject* platform = me->FindNearestGameObject(entry, 150.0f))
                if (platform->GetDestructibleState() != GO_DESTRUCTIBLE_INTACT)
                    platform->SetDestructibleState(GO_DESTRUCTIBLE_INTACT, me, true);
    }

    bool _introDone;
};

struct npc_echo_of_baine_totem : public NullCreatureAI
{
    npc_echo_of_baine_totem(Creature* creature) : NullCreatureAI(creature), _used(false) { }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        if (!result || _used)
            return;

        InstanceScript* instance = me->GetInstanceScript();
        if (!instance)
            return;

        Creature* baine = instance->GetCreature(DATA_ECHO_OF_BAINE);
        if (!baine || !baine->IsAlive() || !baine->IsEngaged())
            return;

        _used = true;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        clicker->CastSpell(baine->GetPosition(), SPELL_THROW_TOTEM_BACK, true);
        me->DespawnOrUnsummon(500);
    }

private:
    bool _used;
};

// 101834 - Molten Axe
// 101865 - Molten Fists
class spell_echo_of_baine_molten_weapon : public AuraScript
{
public:
    spell_echo_of_baine_molten_weapon(uint32 buffSpellId) : _buffSpellId(buffSpellId) { }

private:
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ _buffSpellId });
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Unit* target = GetTarget();
        if (target->IsAlive() && target->IsInCombat() && target->IsInWater())
            target->CastSpell(target, _buffSpellId, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_echo_of_baine_molten_weapon::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
    }

    uint32 _buffSpellId;
};

// 101603 - Throw Totem
class spell_echo_of_baine_throw_totem_back : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_THROW_TOTEM_BACK_STUN });
    }

    // Baine may have moved while the totem was in the air. The totem always hits him.
    void HandleMissileImpact(SpellEffIndex effIndex)
    {
        InstanceScript* instance = GetCaster()->GetInstanceScript();
        if (!instance)
            return;

        if (Creature* baine = instance->GetCreature(DATA_ECHO_OF_BAINE))
        {
            PreventHitDefaultEffect(effIndex);
            GetCaster()->CastSpell(baine->GetPosition(), SPELL_THROW_TOTEM_BACK_STUN, true);
        }
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_echo_of_baine_throw_totem_back::HandleMissileImpact, EFFECT_0, SPELL_EFFECT_TRIGGER_MISSILE);
    }
};
}

void AddSC_boss_echo_of_baine()
{
    using namespace EndTime;
    using namespace EndTime::EchoOfBaine;
    RegisterEndTimeCreatureAI(boss_echo_of_baine);
    RegisterEndTimeCreatureAI(npc_echo_of_baine_totem);
    RegisterSpellScriptWithArgs(spell_echo_of_baine_molten_weapon, "spell_echo_of_baine_molten_axe", SPELL_MOLTEN_AXE);
    RegisterSpellScriptWithArgs(spell_echo_of_baine_molten_weapon, "spell_echo_of_baine_molten_fists", SPELL_MOLTEN_FISTS);
    RegisterSpellScript(spell_echo_of_baine_throw_totem_back);
}
