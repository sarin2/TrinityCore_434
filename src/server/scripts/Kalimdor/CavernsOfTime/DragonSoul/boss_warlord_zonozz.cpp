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

#include "dragon_soul.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::WarlordZonozz
{
// Every line is followed by a whisper with its translation
enum Texts
{
    SAY_AGGRO                       = 0,
    SAY_DEATH                       = 2,
    SAY_VOID_OF_THE_UNMAKING        = 4,
    SAY_BLACK_BLOOD                 = 6,
    SAY_DISRUPTING_SHADOWS_1        = 8,
    SAY_DISRUPTING_SHADOWS_2        = 10,
    SAY_DISRUPTING_SHADOWS_3        = 12,
    SAY_SLAY_1                      = 14,
    SAY_SLAY_2                      = 16,
    SAY_SLAY_3                      = 18
};

enum Spells
{
    // Warlord Zon'ozz
    SPELL_FOCUSED_ANGER             = 104543,
    SPELL_PSYCHIC_DRAIN             = 104322,
    SPELL_DISRUPTING_SHADOWS        = 103434,
    SPELL_DISRUPTING_SHADOWS_DISPEL = 103948,
    SPELL_VOID_OF_THE_UNMAKING      = 103571,
    SPELL_VOID_DIFFUSION_BOSS       = 104031,
    SPELL_TANTRUM                   = 103953,
    SPELL_BLACK_BLOOD_OF_GORATH     = 104378,
    SPELL_DARKNESS                  = 109413,
    SPELL_BERSERK                   = 26662,

    // Void of the Unmaking
    SPELL_VOID_DIFFUSION            = 103527,
    SPELL_VOID_DIFFUSION_STACKS     = 106836,
    SPELL_BLACK_BLOOD_ERUPTION      = 108799,

    // Tentacles of Go'rath
    SPELL_BLACK_BLOOD_TENTACLE      = 104377,
    SPELL_SHADOW_GAZE               = 104347,
    SPELL_OOZE_SPIT                 = 109396,
    SPELL_WILD_FLAIL                = 109199,
    SPELL_SLUDGE_SPEW               = 110297
};

enum Events
{
    // Warlord Zon'ozz
    EVENT_FOCUSED_ANGER = 1,
    EVENT_PSYCHIC_DRAIN,
    EVENT_DISRUPTING_SHADOWS,
    EVENT_VOID_OF_THE_UNMAKING,
    EVENT_BLACK_BLOOD_YELL,
    EVENT_BLACK_BLOOD,
    EVENT_BERSERK,

    // Tentacles of Go'rath
    EVENT_SHADOW_GAZE,
    EVENT_OOZE_SPIT,
    EVENT_WILD_FLAIL,
    EVENT_SLUDGE_SPEW
};

enum Data
{
    // The value is the number of bounces of the void
    DATA_HIT_BY_VOID                = 1
};

enum MovePoints
{
    POINT_VOID                      = 1
};

static constexpr float const MawRadius              = 80.f; // the void breaks at the wall
static constexpr float const VoidSpeed              = 7.f;
static constexpr float const VoidContactDistance    = 4.f;
static constexpr uint32 const VoidBounceCooldown    = 5 * IN_MILLISECONDS;
static constexpr uint32 const VoidCheckInterval     = 100;
static constexpr uint32 const PingPongBounces       = 10;
static constexpr float const EyeDistance            = 75.f; // the pools at the wall
static constexpr uint8 const PoolCount              = 8;
static constexpr float const TentacleDistance       = 43.f;

struct boss_warlord_zonozz : public BossAI
{
    boss_warlord_zonozz(Creature* creature) : BossAI(creature, DATA_WARLORD_ZONOZZ) { }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_WARLORD_ZONOZZ) != IN_PROGRESS)
            return;

        TalkWithTranslation(me, SAY_AGGRO, SAY_AGGRO + 1);
        instance->DoUpdateWorldState(WORLD_STATE_ID_PING_PONG_CHAMPION, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        events.ScheduleEvent(EVENT_VOID_OF_THE_UNMAKING, 5s + 500ms);
        events.ScheduleEvent(EVENT_FOCUSED_ANGER, 10s + 500ms);
        events.ScheduleEvent(EVENT_PSYCHIC_DRAIN, 13s);
        events.ScheduleEvent(EVENT_DISRUPTING_SHADOWS, 25s);
        events.ScheduleEvent(EVENT_BERSERK, 6min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        summons.DespawnAll();
        _EnterEvadeMode();
        CleanUp();
        _bloodEvents.Reset();
        instance->SetBossState(DATA_WARLORD_ZONOZZ, FAIL);
        _DespawnAtEvade(10s);
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        TalkWithTranslation(me, SAY_DEATH, SAY_DEATH + 1);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER)
            return;

        uint8 const textId = Trinity::Containers::SelectRandomContainerElement(std::array<uint8, 3>{ SAY_SLAY_1, SAY_SLAY_2, SAY_SLAY_3 });
        TalkWithTranslation(me, textId, textId + 1);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        if (summon->GetEntry() != NPC_VOID_OF_THE_UNMAKING)
            DoZoneInCombat(summon);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_HIT_BY_VOID || !me->IsEngaged())
            return;

        // The bonus damage grows with every bounce of the void
        if (value)
        {
            Aura* aura = me->GetAura(SPELL_VOID_DIFFUSION_BOSS);
            uint32 const stacks = (aura ? aura->GetStackAmount() : 0) + value;
            if (!aura)
                aura = me->AddAura(SPELL_VOID_DIFFUSION_BOSS, me);
            if (aura)
            {
                aura->SetStackAmount(uint8(std::min<uint32>(stacks, std::max<uint32>(1, aura->GetSpellInfo()->StackAmount))));
                aura->RefreshDuration();
            }
        }

        DoCastSelf(SPELL_TANTRUM, true);
        // His other abilities rest until the end of the Black Blood of Go'rath, the next void brings the Psychic Drain back
        events.CancelEvent(EVENT_PSYCHIC_DRAIN);
        events.CancelEvent(EVENT_FOCUSED_ANGER);
        events.CancelEvent(EVENT_DISRUPTING_SHADOWS);
        _bloodEvents.RescheduleEvent(EVENT_BLACK_BLOOD_YELL, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        // The Black Blood of Go'rath rises while he is still channeling his Tantrum
        if (me->IsEngaged())
        {
            _bloodEvents.Update(diff);
            while (uint32 eventId = _bloodEvents.ExecuteEvent())
            {
                if (eventId == EVENT_BLACK_BLOOD_YELL)
                {
                    TalkWithTranslation(me, SAY_BLACK_BLOOD, SAY_BLACK_BLOOD + 1);
                    _bloodEvents.ScheduleEvent(EVENT_BLACK_BLOOD, 1s + 500ms);
                }
                else
                    StartBlackBlood();
            }
        }

        BossAI::UpdateAI(diff);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_FOCUSED_ANGER:
                DoCastSelf(SPELL_FOCUSED_ANGER, true);
                events.Repeat(6s);
                break;
            case EVENT_PSYCHIC_DRAIN:
                // A cone in the direction of the tank
                if (Unit* victim = me->GetVictim())
                    me->CastSpell(victim->GetPosition(), SPELL_PSYCHIC_DRAIN);
                events.Repeat(20s, 25s);
                break;
            case EVENT_DISRUPTING_SHADOWS:
            {
                uint8 const textId = Trinity::Containers::SelectRandomContainerElement(std::array<uint8, 3>{ SAY_DISRUPTING_SHADOWS_1, SAY_DISRUPTING_SHADOWS_2, SAY_DISRUPTING_SHADOWS_3 });
                TalkWithTranslation(me, textId, textId + 1);
                DoCastAOE(SPELL_DISRUPTING_SHADOWS);
                events.Repeat(25s, 30s);
                break;
            }
            case EVENT_VOID_OF_THE_UNMAKING:
                TalkWithTranslation(me, SAY_VOID_OF_THE_UNMAKING, SAY_VOID_OF_THE_UNMAKING + 1);
                DoCastSelf(SPELL_VOID_OF_THE_UNMAKING);
                events.RescheduleEvent(EVENT_PSYCHIC_DRAIN, 8s + 500ms);
                events.Repeat(90s + 300ms);
                break;
            case EVENT_BERSERK:
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

private:
    void CleanUp()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        instance->DoRemoveAurasDueToSpellOnPlayers(SPELL_DISRUPTING_SHADOWS);
    }

    void StartBlackBlood()
    {
        events.RescheduleEvent(EVENT_FOCUSED_ANGER, 36s);
        events.RescheduleEvent(EVENT_DISRUPTING_SHADOWS, 44s + 500ms); // 46 seconds after the yell

        // The next void must not appear before the players had time to recover
        Milliseconds const minDelay = IsHeroic() ? 45s + 300ms : 54s + 300ms;
        if (events.GetTimeUntilEvent(EVENT_VOID_OF_THE_UNMAKING) < uint32(minDelay.count()))
            events.RescheduleEvent(EVENT_VOID_OF_THE_UNMAKING, minDelay);

        DoCastSelf(SPELL_DARKNESS, true);
        if (IsHeroic())
            SummonTentacles();
        else
            DoCastSelf(SPELL_BLACK_BLOOD_OF_GORATH, true);
    }

    void SummonTentacles()
    {
        bool const is25ManRaid = Is25ManRaid();

        // The eyes grow out of the pools, five neighboring ones are enough for ten players
        uint32 const firstPool = urand(0, PoolCount - 1);
        for (uint8 i = 0; i < (is25ManRaid ? PoolCount : 5); ++i)
            SummonTentacle(NPC_EYE_OF_GORATH, float(2 * M_PI) / float(PoolCount) * (float(firstPool + i) + 0.5f), EyeDistance);

        // Two flails stand on both sides of every claw
        float const clawAngle = frand(0.f, float(2 * M_PI));
        float const flailOffset = is25ManRaid ? float(M_PI) / 3.f : float(M_PI) / 2.f;
        for (uint8 i = 0; i < (is25ManRaid ? 2 : 1); ++i)
        {
            float const angle = clawAngle + float(M_PI) * float(i);
            SummonTentacle(NPC_CLAW_OF_GORATH, angle, TentacleDistance);
            SummonTentacle(NPC_FLAIL_OF_GORATH, angle - flailOffset, TentacleDistance);
            SummonTentacle(NPC_FLAIL_OF_GORATH, angle + flailOffset, TentacleDistance);
        }
    }

    void SummonTentacle(uint32 entry, float angle, float distance)
    {
        Position pos = ZonozzCenterPosition;
        pos.m_positionX += std::cos(angle) * distance;
        pos.m_positionY += std::sin(angle) * distance;
        pos.m_positionZ += 5.0f; // the floor rises towards the walls
        me->UpdateAllowedPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
        pos.SetOrientation(pos.GetAngle(&ZonozzCenterPosition));
        DoSummon(entry, pos, 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN);
    }

    EventMap _bloodEvents;
};

// 55334 - Void of the Unmaking
struct npc_zonozz_void_of_the_unmaking : public ScriptedAI
{
    npc_zonozz_void_of_the_unmaking(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()),
        _direction(0.f), _bounces(0), _checkTimer(VoidCheckInterval), _bounceCooldown(0), _expired(false)
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _direction = summoner->GetOrientation();
        Advance();
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_expired)
            return;

        _bounceCooldown -= std::min(_bounceCooldown, diff);
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = VoidCheckInterval;

        Creature* zonozz = _instance->GetCreature(DATA_WARLORD_ZONOZZ);
        if (!zonozz || !zonozz->IsAlive())
        {
            Expire(0s);
            return;
        }

        if (zonozz->IsEngaged() && me->GetExactDist2d(zonozz) <= zonozz->GetCombatReach() + 1.f)
        {
            zonozz->AI()->SetData(DATA_HIT_BY_VOID, _bounces);
            Expire(500ms);
            return;
        }

        if (me->GetExactDist2d(&ZonozzCenterPosition) >= MawRadius)
        {
            DoCastAOE(SPELL_BLACK_BLOOD_ERUPTION, true);
            // The eruption takes 3 seconds
            Expire(4s);
            return;
        }

        if (!_bounceCooldown && HasContactWithPlayer())
        {
            if (++_bounces == PingPongBounces)
                _instance->DoUpdateWorldState(WORLD_STATE_ID_PING_PONG_CHAMPION, 1);
            _bounceCooldown = VoidBounceCooldown;
            DoCastAOE(SPELL_VOID_DIFFUSION, true);
            _direction = Position::NormalizeOrientation(_direction + float(M_PI));
            Advance();
        }
    }

private:
    bool HasContactWithPlayer() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && me->GetExactDist2d(player) <= VoidContactDistance && std::fabs(me->GetPositionZ() - player->GetPositionZ()) < 10.f)
                    return true;

        return false;
    }

    void Advance()
    {
        Position pos = me->GetPosition();
        pos.m_positionX += std::cos(_direction) * MawRadius * 2.f;
        pos.m_positionY += std::sin(_direction) * MawRadius * 2.f;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_VOID, pos, false, VoidSpeed);
    }

    void Expire(Milliseconds delay)
    {
        _expired = true;
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->DespawnOrUnsummon(delay);
    }

    InstanceScript* const _instance;
    float _direction;
    uint32 _bounces;
    uint32 _checkTimer;
    uint32 _bounceCooldown;
    bool _expired;
};

// 55416 - Eye of Go'rath, 55417 - Flail of Go'rath, 55418 - Claw of Go'rath
struct npc_zonozz_tentacle_of_gorath : public ScriptedAI
{
    npc_zonozz_tentacle_of_gorath(Creature* creature) : ScriptedAI(creature)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_BLACK_BLOOD_TENTACLE, true);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        switch (me->GetEntry())
        {
            case NPC_EYE_OF_GORATH:
                _events.ScheduleEvent(EVENT_SHADOW_GAZE, 2s, 4s);
                break;
            case NPC_CLAW_OF_GORATH:
                _events.ScheduleEvent(EVENT_OOZE_SPIT, 3s);
                break;
            case NPC_FLAIL_OF_GORATH:
                _events.ScheduleEvent(EVENT_WILD_FLAIL, 6s, 8s);
                _events.ScheduleEvent(EVENT_SLUDGE_SPEW, 3s);
                break;
            default:
                break;
        }
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->RemoveAurasDueToSpell(SPELL_BLACK_BLOOD_TENTACLE);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHADOW_GAZE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 300.f, true))
                        DoCast(target, SPELL_SHADOW_GAZE);
                    _events.Repeat(5s, 7s);
                    break;
                case EVENT_OOZE_SPIT:
                    if (!IsAttackedInMelee())
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 200.f, true))
                            DoCast(target, SPELL_OOZE_SPIT);
                    _events.Repeat(3s);
                    break;
                case EVENT_WILD_FLAIL:
                    DoCastAOE(SPELL_WILD_FLAIL);
                    _events.Repeat(8s, 10s);
                    break;
                case EVENT_SLUDGE_SPEW:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 200.f, true))
                        DoCast(target, SPELL_SLUDGE_SPEW);
                    _events.Repeat(3s, 5s);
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
    bool IsAttackedInMelee()
    {
        return SelectTarget(SELECT_TARGET_MINDISTANCE, 0, [this](Unit* unit) { return me->IsWithinMeleeRange(unit); }) != nullptr;
    }

    EventMap _events;
};

// 103434, 104599, 104600, 104601 - Disrupting Shadows
class spell_zonozz_disrupting_shadows : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        Trinity::Containers::RandomResize(targets, GetCaster()->GetMap()->Is25ManRaid() ? 8 : 3);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_zonozz_disrupting_shadows::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_zonozz_disrupting_shadows_AuraScript : public AuraScript
{
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The victims are thrown back when somebody dispels the shadows
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByEnemySpell))
            GetTarget()->CastSpell(GetTarget(), SPELL_DISRUPTING_SHADOWS_DISPEL, CastSpellExtraArgs(true).SetOriginalCaster(GetCasterGUID()));
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_zonozz_disrupting_shadows_AuraScript::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DAMAGE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 103948, 108342, 108343, 108344 - Disrupting Shadows
// 108794, 110384, 110383, 110382 - Black Blood Eruption
class spell_zonozz_knock_back : public SpellScript
{
    void HandleKnockBack(SpellEffIndex effIndex)
    {
        // The effect needs a destination, but the spell only hits units
        PreventHitDefaultEffect(effIndex);
        Unit* target = GetHitUnit();
        float const speedZ = float(GetEffectValue()) / 10.f;
        float const speedXY = float(GetSpellInfo()->Effects[effIndex].MiscValue) / 10.f;
        target->KnockbackFrom(ZonozzCenterPosition.GetPositionX(), ZonozzCenterPosition.GetPositionY(), speedXY, speedZ);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_zonozz_knock_back::HandleKnockBack, EFFECT_0, SPELL_EFFECT_KNOCK_BACK_DEST);
    }
};

// 103527, 104605, 108345, 108346 - Void Diffusion
class spell_zonozz_void_diffusion : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        _targetCount = uint32(targets.size());
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        if (_targetCount > 1)
            SetHitDamage(GetHitDamage() / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_zonozz_void_diffusion::CountTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_zonozz_void_diffusion::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    uint32 _targetCount = 0;
};
}

void AddSC_boss_warlord_zonozz()
{
    using namespace DragonSoul;
    using namespace DragonSoul::WarlordZonozz;
    RegisterDragonSoulCreatureAI(boss_warlord_zonozz);
    RegisterDragonSoulCreatureAI(npc_zonozz_void_of_the_unmaking);
    RegisterDragonSoulCreatureAI(npc_zonozz_tentacle_of_gorath);
    RegisterSpellAndAuraScriptPair(spell_zonozz_disrupting_shadows, spell_zonozz_disrupting_shadows_AuraScript);
    RegisterSpellScript(spell_zonozz_knock_back);
    RegisterSpellScript(spell_zonozz_void_diffusion);
}
