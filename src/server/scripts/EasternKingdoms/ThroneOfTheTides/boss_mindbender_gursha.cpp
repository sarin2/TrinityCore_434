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
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "throne_of_the_tides.h"
#include "Vehicle.h"

namespace ThroneOfTheTides::MindbenderGursha
{
enum Texts
{
    // Mindbender Ghur'sha
    SAY_LEAVE_ERUNAK                = 0,
    SAY_MIND_FOG                    = 1,
    SAY_ENSLAVE                     = 2,
    SAY_SLAY                        = 3,
    SAY_DEATH                       = 4,

    // Erunak Stonespeaker
    SAY_ERUNAK_FREED                = 0,
    SAY_ERUNAK_REST                 = 1
};

enum Spells
{
    // Erunak Stonespeaker
    SPELL_EMBER_STRIKE              = 76165,
    SPELL_MAGMA_SPLASH              = 76170,
    SPELL_LAVA_BOLT                 = 76171,
    SPELL_EARTH_SHARDS              = 84931,

    // Earth Shards
    SPELL_EARTH_SHARDS_PERIODIC     = 84935,

    // Mindbender Ghur'sha
    SPELL_RIDE_VEHICLE              = 46598,
    SPELL_ABSORB_MAGIC              = 76307,
    SPELL_ABSORB_MAGIC_HEAL         = 76308,
    SPELL_SUMMON_MIND_FOG           = 76234,
    SPELL_UNRELENTING_AGONY         = 76339,
    SPELL_ENSLAVE                   = 76207,
    SPELL_ENSLAVE_HEROIC            = 91413,
    SPELL_ENSLAVE_BUFF              = 76213,
    SPELL_PLAYER_VEHICLE            = 76206,

    // Mind Fog
    SPELL_MIND_FOG                  = 76230
};

enum Events
{
    // Erunak Stonespeaker
    EVENT_MOUNT_GURSHA              = 1,
    EVENT_EMBER_STRIKE,
    EVENT_MAGMA_SPLASH,
    EVENT_LAVA_BOLT,
    EVENT_EARTH_SHARDS,
    EVENT_FREED,
    EVENT_REST,

    // Mindbender Ghur'sha
    EVENT_ABSORB_MAGIC,
    EVENT_MIND_FOG,
    EVENT_UNRELENTING_AGONY,
    EVENT_ENSLAVE
};

enum Actions
{
    ACTION_LEAVE_ERUNAK             = 1,
    ACTION_GURSHA_EVADED,
    ACTION_GURSHA_DIED
};

uint8 constexpr HOST_RELEASE_HEALTH_PCT = 50;

// Controlled by Ghur'sha until half of the health is lost
struct npc_tott_erunak_stonespeaker : public ScriptedAI
{
    npc_tott_erunak_stonespeaker(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _freed(false) { }

    void JustAppeared() override
    {
        if (_instance->GetBossState(DATA_MINDBENDER_GURSHA) == DONE)
        {
            _freed = true;
            SetFriendly();
        }
        else
            _events.ScheduleEvent(EVENT_MOUNT_GURSHA, 1s);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _instance->SetBossState(DATA_MINDBENDER_GURSHA, IN_PROGRESS);
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        _events.ScheduleEvent(EVENT_MAGMA_SPLASH, 4s, 5s);
        _events.ScheduleEvent(EVENT_EMBER_STRIKE, 5s, 7s);
        _events.ScheduleEvent(EVENT_EARTH_SHARDS, 6s, 8s);
        _events.ScheduleEvent(EVENT_LAVA_BOLT, 9s, 11s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_freed)
            return;

        _events.Reset();
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        _instance->SetBossState(DATA_MINDBENDER_GURSHA, FAIL);
        _events.ScheduleEvent(EVENT_MOUNT_GURSHA, 1s);
        ScriptedAI::EnterEvadeMode(why);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_GURSHA_EVADED:
                _freed = false;
                me->SetStandState(UNIT_STAND_STATE_STAND);
                me->SetFaction(me->GetCreatureTemplate()->faction);
                me->SetImmuneToAll(false);
                me->SetReactState(REACT_AGGRESSIVE);
                EnterEvadeMode(EVADE_REASON_OTHER);
                break;
            case ACTION_GURSHA_DIED:
                me->SetStandState(UNIT_STAND_STATE_STAND);
                _events.CancelEvent(EVENT_FREED);
                _events.ScheduleEvent(EVENT_REST, 3s + 500ms);
                break;
            default:
                break;
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_freed)
        {
            damage = 0;
            return;
        }

        if (!me->HealthBelowPctDamaged(HOST_RELEASE_HEALTH_PCT, damage))
            return;

        _freed = true;
        damage = 0;
        _events.Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_freed && me->IsInCombat())
        {
            ReleaseGursha();
            return;
        }

        if (!UpdateVictim())
        {
            _events.Update(diff);
            while (uint32 eventId = _events.ExecuteEvent())
            {
                if (eventId == EVENT_MOUNT_GURSHA)
                    MountGursha();
                else if (eventId == EVENT_FREED)
                    Talk(SAY_ERUNAK_FREED);
                else if (eventId == EVENT_REST)
                {
                    Talk(SAY_ERUNAK_REST);
                    me->SetStandState(UNIT_STAND_STATE_SIT);
                }
            }
            return;
        }

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOUNT_GURSHA:
                    MountGursha();
                    break;
                case EVENT_EMBER_STRIKE:
                    DoCastVictim(SPELL_EMBER_STRIKE);
                    _events.Repeat(10s, 12s);
                    break;
                case EVENT_MAGMA_SPLASH:
                    if (DoCastVictim(SPELL_MAGMA_SPLASH) == SPELL_FAILED_NOT_READY) // shares a cooldown with Lava Bolt and Earth Shards
                        _events.Repeat(500ms);
                    else
                        _events.Repeat(12s, 14s);
                    break;
                case EVENT_LAVA_BOLT:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.f, true))
                        if (DoCast(target, SPELL_LAVA_BOLT) == SPELL_FAILED_NOT_READY)
                        {
                            _events.Repeat(500ms);
                            break;
                        }
                    _events.Repeat(11s, 13s);
                    break;
                case EVENT_EARTH_SHARDS:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.f, true))
                        if (DoCast(target, SPELL_EARTH_SHARDS) == SPELL_FAILED_NOT_READY)
                        {
                            _events.Repeat(500ms);
                            break;
                        }
                    _events.Repeat(12s, 14s);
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
    void SetFriendly()
    {
        me->SetFaction(FACTION_FRIENDLY);
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
    }

    void MountGursha()
    {
        Vehicle const* vehicle = me->GetVehicleKit();
        if (_freed || !vehicle || vehicle->GetPassenger(0))
            return;

        if (Creature* gursha = me->SummonCreature(BOSS_MINDBENDER_GURSHA, me->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 600000))
            gursha->CastSpell(me, SPELL_RIDE_VEHICLE, true);
    }

    void ReleaseGursha()
    {
        // Keep the players in combat until Ghur'sha takes over
        if (Vehicle const* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
                if (Creature* gursha = passenger->ToCreature())
                    gursha->AI()->DoAction(ACTION_LEAVE_ERUNAK);

        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->InterruptNonMeleeSpells(true);
        me->RemoveAllAuras();
        SetFriendly();
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetStandState(UNIT_STAND_STATE_KNEEL);
        _events.RescheduleEvent(EVENT_FREED, 9s);
    }

    InstanceScript* _instance;
    EventMap _events;
    bool _freed;
};

struct boss_mindbender_gursha : public BossAI
{
    boss_mindbender_gursha(Creature* creature) : BossAI(creature, DATA_MINDBENDER_GURSHA), _released(false) { }

    void Reset() override
    {
        // The state of the encounter is controlled by Erunak
        events.Reset();
        summons.DespawnAll();
    }

    void JustAppeared() override
    {
        SetRiding(true);
    }

    void JustEngagedWith(Unit* /*who*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!_released)
            return;

        _released = false;
        ReleaseHost();
        events.Reset();
        summons.DespawnAll();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->DespawnOrUnsummon();

        if (Creature* erunak = instance->GetCreature(DATA_ERUNAK_STONESPEAKER))
            erunak->AI()->DoAction(ACTION_GURSHA_EVADED);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_LEAVE_ERUNAK || _released)
            return;

        _released = true;
        me->ExitVehicle();
        SetRiding(false);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me);
        Talk(SAY_LEAVE_ERUNAK);
        DoZoneInCombat();
        events.ScheduleEvent(EVENT_ENSLAVE, 8s, 12s);
        events.ScheduleEvent(EVENT_MIND_FOG, 28s, 33s);
        events.ScheduleEvent(EVENT_ABSORB_MAGIC, 33s, 35s);
        events.ScheduleEvent(EVENT_UNRELENTING_AGONY, 37s, 40s);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_DEATH);
        ReleaseHost();
        _JustDied();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);

        if (Creature* erunak = instance->GetCreature(DATA_ERUNAK_STONESPEAKER))
            erunak->AI()->DoAction(ACTION_GURSHA_DIED);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // Ghur'sha is protected by the host
        if (!_released || !_hostGUID.IsEmpty())
            damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_released)
            return;

        if (!UpdateVictim())
            return;

        events.Update(diff);

        // No own attacks while a player is controlled, the host attacks the victim of Ghur'sha
        if (!_hostGUID.IsEmpty())
        {
            if (_checkHostTimer > Milliseconds(diff))
                _checkHostTimer -= Milliseconds(diff);
            else
            {
                _checkHostTimer = 500ms;
                CheckHost();
            }
            return;
        }

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ABSORB_MAGIC:
                    DoCastSelf(SPELL_ABSORB_MAGIC);
                    events.Repeat(15s, 17s);
                    break;
                case EVENT_MIND_FOG:
                    Talk(SAY_MIND_FOG);
                    DoCastSelf(SPELL_SUMMON_MIND_FOG);
                    events.Repeat(25s, 28s);
                    break;
                case EVENT_UNRELENTING_AGONY:
                    DoCastSelf(SPELL_UNRELENTING_AGONY);
                    events.Repeat(20s, 22s);
                    break;
                case EVENT_ENSLAVE:
                    events.Repeat(90s);
                    EnslavePlayer(ObjectGuid::Empty);
                    return;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void SetRiding(bool riding)
    {
        if (riding)
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        else
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);

        me->SetReactState(riding ? REACT_PASSIVE : REACT_AGGRESSIVE);
    }

    void EnslavePlayer(ObjectGuid excludedGUID)
    {
        // Somebody has to be left to free the host
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && !player->IsCharmed() && player->IsWithinDist(me, 60.f) && me->IsValidAttackTarget(player))
                    players.push_back(player);

        if (players.size() < 2)
            return;

        Trinity::Containers::EraseIf(players, [this, excludedGUID](Player const* player)
        {
            return player == me->GetVictim() || player->GetGUID() == excludedGUID || player->GetVehicle();
        });

        if (players.empty())
            return;

        Player* host = Trinity::Containers::SelectRandomContainerElement(players);
        Talk(SAY_ENSLAVE, host);
        _hostGUID = host->GetGUID();
        _enslaveTime = 0ms;
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        SetCombatMovement(false);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        host->CastSpell(host, SPELL_PLAYER_VEHICLE, true);
        host->CastSpell(host, SPELL_ENSLAVE_BUFF, true);
        DoCast(host, SPELL_ENSLAVE, true);
        _checkHostTimer = 500ms;
    }

    void CheckHost()
    {
        Player* host = ObjectAccessor::GetPlayer(*me, _hostGUID);
        bool const enslaved = host && host->IsAlive() && (host->HasAura(SPELL_ENSLAVE) || host->HasAura(SPELL_ENSLAVE_HEROIC));
        if (enslaved && !host->HealthBelowPct(HOST_RELEASE_HEALTH_PCT))
        {
            _enslaveTime += 500ms;

            // Heroic: a host who is not freed in time dies and another player is chosen
            if (IsHeroic() && _enslaveTime >= 29500ms)
            {
                ObjectGuid const hostGUID = _hostGUID;
                ReleaseHost();
                Unit::Kill(me, host);
                EnslavePlayer(hostGUID);
                return;
            }
            return;
        }

        ReleaseHost();
        DoZoneInCombat();
    }

    void ReleaseHost()
    {
        if (_hostGUID.IsEmpty())
            return;

        if (Player* host = ObjectAccessor::GetPlayer(*me, _hostGUID))
        {
            host->RemoveAurasDueToSpell(SPELL_ENSLAVE);
            host->RemoveAurasDueToSpell(SPELL_ENSLAVE_HEROIC);
            host->RemoveAurasDueToSpell(SPELL_ENSLAVE_BUFF);
            host->RemoveAurasDueToSpell(SPELL_PLAYER_VEHICLE);
        }

        _hostGUID.Clear();
        me->ExitVehicle();
        SetRiding(false);

        // The next victim is chased again
        SetCombatMovement(true);
        me->AttackStop();
    }

    ObjectGuid _hostGUID;
    Milliseconds _enslaveTime = 0ms;
    Milliseconds _checkHostTimer = 0ms;
    bool _released;
};

struct npc_tott_mind_fog : public ScriptedAI
{
    npc_tott_mind_fog(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_MIND_FOG, true);
        me->DespawnOrUnsummon(20s);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

struct npc_tott_earth_shards : public ScriptedAI
{
    npc_tott_earth_shards(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_EARTH_SHARDS_PERIODIC, true);
        me->DespawnOrUnsummon(10s);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 76307, 91492 - Absorb Magic
class spell_gursha_absorb_magic : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ABSORB_MAGIC_HEAL });
    }

    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& canBeRecalculated)
    {
        // Unlimited
        amount = -1;
        canBeRecalculated = false;
    }

    void HandleAbsorb(AuraEffect* /*aurEff*/, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        absorbAmount = dmgInfo.GetDamage();
        GetTarget()->CastSpell(GetTarget(), SPELL_ABSORB_MAGIC_HEAL, CastSpellExtraArgs(true).AddSpellBP0(int32(absorbAmount) * 3));
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_gursha_absorb_magic::CalculateAmount, EFFECT_0, SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb.Register(&spell_gursha_absorb_magic::HandleAbsorb, EFFECT_0);
    }
};
}

void AddSC_boss_mindbender_gursha()
{
    using namespace ThroneOfTheTides;
    using namespace ThroneOfTheTides::MindbenderGursha;
    RegisterThroneOfTheTidesCreatureAI(npc_tott_erunak_stonespeaker);
    RegisterThroneOfTheTidesCreatureAI(boss_mindbender_gursha);
    RegisterThroneOfTheTidesCreatureAI(npc_tott_mind_fog);
    RegisterThroneOfTheTidesCreatureAI(npc_tott_earth_shards);
    RegisterSpellScript(spell_gursha_absorb_magic);
}
