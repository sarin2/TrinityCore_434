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
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "GameObjectData.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "Spell.h"
#include "SpellHistory.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Unit.h"
#include "Vehicle.h"

namespace Uldum
{
enum UldumIntro
{
    // Phase IDs
    PHASE_ENTRANCE_TO_ULDUM             = 298,

    // Spells
    SPELL_SUMMON_CAMERA_BUNNY           = 86792,
    SPELL_PING_ALL_ACTORS_00            = 86843,
    SPELL_SUMMON_ADARRAH                = 86751,
    SPELL_SUMMON_CARAVAN                = 86752,
    SPELL_SUMMON_LADY_HUMPS             = 86753,
    SPELL_SUMMON_PACK_MULE              = 86754,
    SPELL_SUMMON_BUDDS_CAMEL            = 86755,
    SPELL_SUMMON_SAMIRS_CAMEL           = 86756,
    SPELL_SUMMON_MACKS_CAMEL            = 86757,
    SPELL_SUMMON_ADARRAHS_CAMEL         = 86758,
    SPELL_SUMMON_CLONED_IMAGE           = 86782,
    SPELL_SUMMON_BEAM_TARGET_BUNNY      = 86942,
    SPELL_SUMMON_BEAM_TARGET_BUNNY_02   = 86964,
    SPELL_SUMMON_SKARF                  = 87012,
};

// 86748 - Intialize Uldum Intro
class spell_uldum_initialize_uldum_intro : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo(
            {
                SPELL_SUMMON_ADARRAH,
                SPELL_SUMMON_CARAVAN,
                SPELL_SUMMON_LADY_HUMPS,
                SPELL_SUMMON_PACK_MULE,
                SPELL_SUMMON_BUDDS_CAMEL,
                SPELL_SUMMON_SAMIRS_CAMEL,
                SPELL_SUMMON_MACKS_CAMEL,
                SPELL_SUMMON_ADARRAHS_CAMEL,
                SPELL_SUMMON_CLONED_IMAGE,
                SPELL_SUMMON_BEAM_TARGET_BUNNY
            });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        PhasingHandler::AddPhase(target, PHASE_ENTRANCE_TO_ULDUM, true);
        target->CastSpell(target, SPELL_SUMMON_ADARRAH, true);
        target->CastSpell(target, SPELL_SUMMON_CARAVAN, true);
        target->CastSpell(target, SPELL_SUMMON_LADY_HUMPS, true);
        target->CastSpell(target, SPELL_SUMMON_PACK_MULE, true);
        target->CastSpell(target, SPELL_SUMMON_BUDDS_CAMEL, true);
        target->CastSpell(target, SPELL_SUMMON_SAMIRS_CAMEL, true);
        target->CastSpell(target, SPELL_SUMMON_MACKS_CAMEL, true);
        target->CastSpell(target, SPELL_SUMMON_ADARRAHS_CAMEL, true);
        target->CastSpell(target, SPELL_SUMMON_CLONED_IMAGE, true);
        target->CastSpell(target, SPELL_SUMMON_BEAM_TARGET_BUNNY, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_initialize_uldum_intro::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 86848 - Master Ping all Actors
class spell_uldum_master_ping_all_actors : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_PING_ALL_ACTORS_00 });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_PING_ALL_ACTORS_00, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_master_ping_all_actors::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 86960 - Master Summon Beam Target 02
class spell_uldum_master_summon_beam_target_02 : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_BEAM_TARGET_BUNNY_02 });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_SUMMON_BEAM_TARGET_BUNNY_02, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_master_summon_beam_target_02::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 87010 - Master Summon Skarf
class spell_uldum_master_summon_skarf : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_SKARF });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_SUMMON_SKARF, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_master_summon_skarf::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 95747 - Player Summon Camera
class spell_uldum_player_summon_camera : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_CAMERA_BUNNY });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_SUMMON_CAMERA_BUNNY, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_player_summon_camera::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

enum UldumCameraBunny
{
    // Spells
    SPELL_PING_CAMERA_00                        = 86815,
    SPELL_PING_CAMERA_01                        = 86943,
    SPELL_PING_CAMERA_02                        = 86970,
    SPELL_PING_BEAM_TARGET                      = 86944,
    SPELL_INVISIBLE_BEAM                        = 86822,
    SPELL_MASTER_PING_ALL_ACTORS                = 86848,
    SPELL_REVERSE_CAST_RIDE_VEHICLE             = 82721,
    SPELL_REVERSE_CAST_RIDE_SEAT_2              = 82315,
    SPELL_REVERSE_CAST_RIDE_CAMERA_BUNNY_SEAT_3 = 84301,
    SPELL_REVERSE_CAST_RIDE_CAMERA_BUNNY_SEAT_4 = 84318,
    SPELL_FADE_TO_BLACK                         = 88267,
    SPELL_TELEPORT_CAMERA                       = 86952,
    SPELL_MASTER_SUMMON_BEAM_TARGET_02          = 86960,
    SPELL_MASTER_SUMMON_SKARF                   = 87010,

    // Events
    EVENT_MOVE_PATH_1                           = 1,
    EVENT_PING_BEAM_TARGET                      = 2,
    EVENT_FADE_TO_BLACK_1                       = 3,
    EVENT_TELEPORT_CAMERA_1                     = 4,
    EVENT_TARGET_BEAM_BUNNY_2                   = 5,
    EVENT_TARGET_SKARF                          = 6,
    EVENT_TARGET_CLONED_IMAGE                   = 7,
    EVENT_MOVE_ARROUND_CARAVAN                  = 8,

    // Move Points
    POINT_NONE                                  = 0,
    POINT_FOCUS_CLONED_IMAGE                    = 1,
    POINT_SUMMON_AMBUSH                         = 2,

    // Spline Chains
    SPLINE_CHAIN_ID_CAMERA_PATH_1               = 1, // Uldum Camera Bunny 04 - Move behind next to the caravan
    SPLINE_CHAIN_ID_CAMERA_PATH_2               = 2, // Uldum Camera Bunny 04 - Move behind the caravan
    SPLINE_CHAIN_ID_CAMERA_PATH_3               = 3, // Uldum Camera Bunny 04 - Move along the statue
    SPLINE_CHAIN_ID_CAMERA_PATH_4               = 4, // Uldum Camera Bunny 04 - Move behind the caravan
    SPLINE_CHAIN_ID_BEAM_TARGET_PATH_1          = 1, // Beam Target Bunny - Move up
    SPLINE_CHAIN_ID_BEAM_TARGET_2_PATH_1        = 1, // Beam Target Bunny 02 - Move down

    // Ping Counter
    PING_INDEX_PING_ALL_ACTORS                  = 1, // 2nd ping spell - master ping all actors, get caster into the vehicle, schedule movement
    PING_INDEX_PING_BEAM_TARGET                 = 2  // 3rd ping spell - ping beam target in 3.6s
};

Position const TeleportGridPosition1 = { -8958.0f, -1658.0f };

struct npc_uldum_uldum_camera_bunny_04 : public ScriptedAI
{
    npc_uldum_uldum_camera_bunny_04(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
    }

    void Initialize()
    {
        _pingCount = 0;
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        if (!caster || !caster->IsUnit())
            return;

        Unit* unitCaster = caster->ToUnit();

        switch (spell->Id)
        {
            case SPELL_PING_CAMERA_00:
                if (_pingCount == PING_INDEX_PING_ALL_ACTORS)
                {
                    _clonedImageGUID = unitCaster->GetGUID();
                    DoCast(unitCaster, SPELL_INVISIBLE_BEAM);
                    DoCastSelf(SPELL_REVERSE_CAST_RIDE_VEHICLE, true);
                    DoCastSelf(SPELL_MASTER_PING_ALL_ACTORS, true);
                    _events.ScheduleEvent(EVENT_MOVE_PATH_1, 11s);
                }
                else if (_pingCount == PING_INDEX_PING_BEAM_TARGET)
                    _events.ScheduleEvent(EVENT_PING_BEAM_TARGET, 3s + 600ms);

                _pingCount++;
                break;
            case SPELL_PING_CAMERA_01:
                me->CastStop();
                DoCast(unitCaster, SPELL_INVISIBLE_BEAM, true);
                me->GetMotionMaster()->MoveAlongSplineChain(POINT_NONE, SPLINE_CHAIN_ID_CAMERA_PATH_2, true);
                unitCaster->GetMotionMaster()->MoveAlongSplineChain(POINT_NONE, SPLINE_CHAIN_ID_BEAM_TARGET_PATH_1, false);
                _events.ScheduleEvent(EVENT_FADE_TO_BLACK_1, 8s + 500ms);
                break;
            case SPELL_PING_CAMERA_02:
                _beamBunnyGUID = caster->GetGUID();
                _events.ScheduleEvent(EVENT_TARGET_BEAM_BUNNY_2, 1s + 500ms);
                break;
            default:
                break;
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_PING_BEAM_TARGET)
            target->CastSpell(me, SPELL_PING_CAMERA_01, true);
    }

    void MovementInform(uint32 motionType, uint32 pointId) override
    {
        if (motionType != SPLINE_CHAIN_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_FOCUS_CLONED_IMAGE:
                if (Creature* image = ObjectAccessor::GetCreature(*me, _clonedImageGUID))
                {
                    me->CastStop();
                    DoCast(image, SPELL_INVISIBLE_BEAM, true);
                    me->GetMotionMaster()->MoveAlongSplineChain(POINT_SUMMON_AMBUSH, SPLINE_CHAIN_ID_CAMERA_PATH_4, false);
                }
                break;
            case POINT_SUMMON_AMBUSH:
                DoCastSelf(SPELL_MASTER_SUMMON_SKARF, true);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOVE_PATH_1:
                    me->GetMotionMaster()->MoveAlongSplineChain(POINT_NONE, SPLINE_CHAIN_ID_CAMERA_PATH_1, true);
                    break;
                case EVENT_PING_BEAM_TARGET:
                    DoCastAOE(SPELL_PING_BEAM_TARGET, true);
                    break;
                case EVENT_FADE_TO_BLACK_1:
                    // Pre-load grid to avoid getting stuck on the next location
                    me->GetMap()->LoadGrid(TeleportGridPosition1.GetPositionX(), TeleportGridPosition1.GetPositionY());
                    DoCastSelf(SPELL_FADE_TO_BLACK, true);
                    _events.ScheduleEvent(EVENT_TELEPORT_CAMERA_1, 1s);
                    break;
                case EVENT_TELEPORT_CAMERA_1:
                    me->CastStop();
                    DoCastSelf(SPELL_REVERSE_CAST_RIDE_SEAT_2, true);
                    DoCastSelf(SPELL_TELEPORT_CAMERA, true);
                    DoCastSelf(SPELL_MASTER_SUMMON_BEAM_TARGET_02, true);
                    DoCastSelf(SPELL_MASTER_PING_ALL_ACTORS, true);
                    break;
                case EVENT_TARGET_BEAM_BUNNY_2:
                    if (Creature* bunny = ObjectAccessor::GetCreature(*me, _beamBunnyGUID))
                    {
                        DoCastSelf(SPELL_REVERSE_CAST_RIDE_CAMERA_BUNNY_SEAT_3, true);
                        DoCast(bunny, SPELL_INVISIBLE_BEAM, true);
                        me->GetMotionMaster()->MoveAlongSplineChain(POINT_FOCUS_CLONED_IMAGE, SPLINE_CHAIN_ID_CAMERA_PATH_3, false);
                        bunny->GetMotionMaster()->MoveAlongSplineChain(POINT_NONE, SPLINE_CHAIN_ID_BEAM_TARGET_2_PATH_1, false);
                    }
                    break;
                case EVENT_TARGET_CLONED_IMAGE:
                    if (Creature* image = ObjectAccessor::GetCreature(*me, _clonedImageGUID))
                    {
                        me->CastStop();
                        DoCast(image, SPELL_INVISIBLE_BEAM, true);
                    }
                    _events.ScheduleEvent(EVENT_MOVE_ARROUND_CARAVAN, 6s);
                    break;
                case EVENT_MOVE_ARROUND_CARAVAN:
                    DoCastSelf(SPELL_REVERSE_CAST_RIDE_CAMERA_BUNNY_SEAT_3, true);
                    if (Creature* image = ObjectAccessor::GetCreature(*me, _clonedImageGUID))
                    {
                        me->CastStop();
                        DoCast(image, SPELL_INVISIBLE_BEAM, true);
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    uint8 _pingCount;
    ObjectGuid _beamBunnyGUID;
    ObjectGuid _clonedImageGUID;
};

struct npc_uldum_uldum_skarf : public ScriptedAI
{
    npc_uldum_uldum_skarf(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.ScheduleEvent(EVENT_TARGET_SKARF, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TARGET_SKARF:
                    if (TempSummon* summon = me->ToTempSummon())
                    {
                        if (Unit* summoner = summon->GetSummoner())
                        {
                            if (Creature* vehicle = summoner->GetVehicleCreatureBase())
                            {
                                vehicle->CastStop();
                                vehicle->CastSpell(me, SPELL_INVISIBLE_BEAM, true);
                                vehicle->CastSpell(vehicle, SPELL_REVERSE_CAST_RIDE_CAMERA_BUNNY_SEAT_4, true);
                            }
                        }
                    }
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
};

// Gobbles! Quest
enum SummonSchnottz
{
    NPC_SCHNOTTZ                  = 47159,
    SPELL_SUMMON_SCHNOTTZ_00      = 88108,
    SPELL_SUMMON_VEVAH            = 88109,
    SPELL_PHASE_PLAYER            = 88111
};

// 88107 - Gobbles Initialize
class spell_gobbles_initialize : public SpellScript
{
    void HandleScript(SpellEffIndex /*eff*/)
    {
        if (Player* player = GetHitUnit()->ToPlayer())
        {
            // Does not work correctly if done in db
            player->CastSpell(player, SPELL_SUMMON_SCHNOTTZ_00);
            player->CastSpell(player, SPELL_SUMMON_VEVAH);
            player->CastSpell(player, SPELL_PHASE_PLAYER);
        }
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_gobbles_initialize::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 88108 - Summon Schnottz
class spell_summon_schnottz : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        if (Creature * Schnottz = GetCaster()->FindNearestCreature(NPC_SCHNOTTZ, 10.0f, true))
            dest.Relocate(Schnottz->GetPosition());
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_summon_schnottz::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

static constexpr uint32 NPC_VENOMBLOOD_SCORPID = 45859;
static constexpr uint32 NPC_DRAINED_VENOMBLOOD_SCORPID = 47750;

// 88882 - Draining Venom
class spell_uldum_draining_venom : public SpellScript
{
    SpellCastResult CheckCast()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target == GetCaster() || target->GetEntry() != NPC_VENOMBLOOD_SCORPID)
            return SpellCastResult::SPELL_FAILED_BAD_TARGETS;

        if (target->IsAlive())
            return SPELL_FAILED_TARGET_NOT_DEAD;

        return SPELL_CAST_OK;
    }

    void HandleDummyEffect(SpellEffIndex /*effIndex*/)
    {
        if (Creature* creature = GetHitCreature())
            creature->UpdateEntry(NPC_DRAINED_VENOMBLOOD_SCORPID, nullptr, false);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_uldum_draining_venom::CheckCast);
        OnEffectHitTarget.Register(&spell_uldum_draining_venom::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

enum UnderTheChockingSands
{
    SPELL_SAND_BURST            = 85377,
    SPELL_CHOKING_SANDS_VISUAL  = 85704,
    SAY_RESCUED                 = 0
};

// 85372 - Rescue Survivor
class spell_uldum_rescue_survivor : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SAND_BURST, SPELL_CHOKING_SANDS_VISUAL });
    }

    void HandleDummyEffect(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Creature* creature = GetHitCreature();
        if (!creature || !caster)
            return;

        creature->RemoveAurasDueToSpell(SPELL_CHOKING_SANDS_VISUAL);
        creature->CastSpell(nullptr, SPELL_SAND_BURST);
        creature->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (Vehicle* vehicle = creature->GetVehicle())
            if (vehicle->GetBase()->IsCreature())
                vehicle->GetBase()->ToCreature()->DespawnOrUnsummon(5s);

        // All of this here should be a native vehicle functionality. So we have to move this to the vehicle class in the near future.
        {
            creature->ExitVehicle();
            creature->SetDisableGravity(false);
            creature->DespawnOrUnsummon(30s);

            Position dest = creature->GetPosition();
            dest.m_positionZ = creature->GetMapHeight(dest.GetPositionX(), dest.GetPositionY(), creature->GetPositionZ() + 5.f);
            creature->MovePositionToFirstCollision(dest, 1.f, Position::NormalizeOrientation(creature->GetRelativeAngle(caster) + float(M_PI)));

            Movement::MoveSplineInit init(creature);
            init.SetFall();
            init.MoveTo(dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), false);
            init.Launch();
        }

        ObjectGuid casterGuid = caster->GetGUID();
        creature->m_Events.AddEventAtOffset([creature, casterGuid]()
        {
            if (Unit* caster = ObjectAccessor::GetUnit(*creature, casterGuid))
            {
                if (CreatureAI* ai = creature->AI())
                    ai->Talk(SAY_RESCUED, caster);

                if (Player* player = caster->ToPlayer())
                    player->KilledMonsterCredit(creature->GetEntry());
            }
        }, 4s);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_rescue_survivor::HandleDummyEffect, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

enum FuryOfTheSands
{
    SPELL_FURY_OF_THE_SANDS_SUMMON  = 93574
};

enum Akmahat
{
    SPELL_STONE_MANTLE              = 93561,
    SPELL_FURY_OF_THE_SANDS_BOULDER = 93576,
    SPELL_SANDS_OF_TIME             = 93578,
    SPELL_FURY_OF_THE_SANDS         = 94946,
    SPELL_AKMAHAT_SHOCKWAVE         = 94968,

    EVENT_FURY_BOULDERS             = 1,
    EVENT_FURY_OF_THE_SANDS,
    EVENT_AKMAHAT_SHOCKWAVE,
    EVENT_STONE_MANTLE,
    EVENT_SANDS_OF_TIME
};

// 50063 - Akma'hat
struct npc_uldum_akmahat : public ScriptedAI
{
    npc_uldum_akmahat(Creature* creature) : ScriptedAI(creature), _summons(me) { }

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SANDS_OF_TIME, 5s);
        _events.ScheduleEvent(EVENT_FURY_BOULDERS, 8s);
        _events.ScheduleEvent(EVENT_FURY_OF_THE_SANDS, 11s);
        _events.ScheduleEvent(EVENT_AKMAHAT_SHOCKWAVE, 16s);
        _events.ScheduleEvent(EVENT_STONE_MANTLE, 23s);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        _summons.DespawnAll();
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
                case EVENT_FURY_BOULDERS:
                    DoCastSelf(SPELL_FURY_OF_THE_SANDS_BOULDER, true);
                    break;
                case EVENT_FURY_OF_THE_SANDS:
                    if (CastOrRetry(SPELL_FURY_OF_THE_SANDS, eventId))
                    {
                        _events.ScheduleEvent(EVENT_FURY_BOULDERS, 13s);
                        _events.Repeat(16s);
                    }
                    break;
                case EVENT_AKMAHAT_SHOCKWAVE:
                    if (CastOrRetry(SPELL_AKMAHAT_SHOCKWAVE, eventId))
                        _events.Repeat(16s);
                    break;
                case EVENT_STONE_MANTLE:
                    if (CastOrRetry(SPELL_STONE_MANTLE, eventId))
                        _events.Repeat(43s, 46s);
                    break;
                case EVENT_SANDS_OF_TIME:
                    if (CastOrRetry(SPELL_SANDS_OF_TIME, eventId))
                        _events.Repeat(25s);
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
    // Three of his spells share a cooldown of two seconds
    bool CastOrRetry(uint32 spellId, uint32 eventId)
    {
        if (DoCastSelf(spellId) == SPELL_CAST_OK)
            return true;

        _events.ScheduleEvent(eventId, 500ms);
        return false;
    }

    EventMap _events;
    SummonList _summons;
};

// 93576 - Fury of the Sands (Akma'hat)
class spell_uldum_fury_of_the_sands_summon : public SpellScript
{
    static constexpr uint8 RockCount = 10; // estimate

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FURY_OF_THE_SANDS_SUMMON });
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        // Each cast summons one rock at a random position around the caster
        for (uint8 i = 0; i < RockCount; ++i)
            GetHitUnit()->CastSpell(GetHitUnit(), SPELL_FURY_OF_THE_SANDS_SUMMON, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_uldum_fury_of_the_sands_summon::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

enum SweepingAttack
{
    SPELL_SWEEPING_ATTACK_DAMAGE    = 88102,
    SPELL_SWEEPING_ATTACK_DUST      = 88105,

    NPC_TEMPLE_OF_ULDUM_SENSOR      = 47048
};

// The arc that is hit by one tick, relative to the orientation at the end of the cast
struct SweepingAttackSlice
{
    float Orientation;
    float Begin;
    float End;

    bool Contains(WorldObject const* caster, WorldObject const* target) const
    {
        float angle = Position::NormalizeOrientation(caster->GetAngle(target) - Orientation);
        if (angle > float(M_PI))
            angle -= 2.0f * float(M_PI);

        return angle >= Begin && angle < End;
    }
};

// 87680 - Sweeping Attack (Obsidian Colossus)
class spell_uldum_sweeping_attack : public AuraScript
{
    static constexpr float SweepArc = float(M_PI) / 2.0f;
    static constexpr float SweepRange = 60.0f;
    static constexpr uint8 SweepTicks = 10;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SWEEPING_ATTACK_DAMAGE, SPELL_SWEEPING_ATTACK_DUST });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        _orientation = GetTarget()->GetOrientation();
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        uint32 tick = aurEff->GetTickNumber();
        if (!tick || tick > SweepTicks)
            return;

        float const width = SweepArc / SweepTicks;
        SweepingAttackSlice slice{ _orientation, SweepArc / 2.0f - width * tick, SweepArc / 2.0f - width * (tick - 1) };

        Unit* target = GetTarget();
        std::vector<Creature*> sensors;
        target->GetCreatureListWithEntryInGrid(sensors, NPC_TEMPLE_OF_ULDUM_SENSOR, SweepRange);
        for (Creature* sensor : sensors)
            if (slice.Contains(target, sensor))
                target->CastSpell(sensor->GetPosition(), SPELL_SWEEPING_ATTACK_DUST, true);

        target->CastSpell(target, SPELL_SWEEPING_ATTACK_DAMAGE, CastSpellExtraArgs(aurEff).SetCustomArg(slice));
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_uldum_sweeping_attack::HandleApply, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_uldum_sweeping_attack::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }

private:
    float _orientation = 0.0f;
};

// 88102 - Sweeping Attack
class spell_uldum_sweeping_attack_damage : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        SweepingAttackSlice const* slice = std::any_cast<SweepingAttackSlice>(&GetSpell()->m_customArg);
        if (!slice)
            return;

        targets.remove_if([&](WorldObject* target) { return !slice->Contains(GetCaster(), target); });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_uldum_sweeping_attack_damage::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
    }
};

enum DustDevil
{
    SPELL_DEVOUR_RIDE               = 89839
};

// 89838 - Devour (Dust Devil)
class spell_uldum_devour : public SpellScript
{
    // The ride takes 5 seconds, afterwards the victim has the same time to get away (estimate)
    static constexpr Seconds CatchInterval = 10s;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DEVOUR_RIDE });
    }

    bool Load() override
    {
        return GetCaster()->IsVehicle();
    }

    static bool CanBeCaught(Unit const* target)
    {
        return target && !target->GetVehicle() && !target->GetSpellHistory()->HasCooldown(SPELL_DEVOUR_RIDE);
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !CanBeCaught(target->ToUnit()); });
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!CanBeCaught(target) || !GetCaster()->GetVehicleKit()->GetAvailableSeatCount())
            return;

        // Without a seat number the next free seat is used
        target->CastSpell(GetCaster(), SPELL_DEVOUR_RIDE, CastSpellExtraArgs(true).AddSpellBP0(0));
        target->GetSpellHistory()->AddCooldown(SPELL_DEVOUR_RIDE, 0, CatchInterval);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_uldum_devour::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_uldum_devour::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 93269 - Dormus' Rage
class spell_uldum_dormus_rage : public AuraScript
{
    // Dormus is only visible with this aura and escapes when its time is over. The phases are otherwise only updated when the area changes
    void HandlePhases(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PhasingHandler::OnConditionChange(GetTarget());
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_uldum_dormus_rage::HandlePhases, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_uldum_dormus_rage::HandlePhases, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

enum ThePitOfScales
{
    // Quests
    QUEST_THE_PIT_OF_SCALES         = 27738,

    // Creatures
    NPC_CAIMAS_THE_PIT_MASTER       = 46276,
    NPC_GOREBITE                    = 46278,
    NPC_THARTEP                     = 46280,
    NPC_KHAMEN                      = 46281,
    NPC_YOUNG_CROCOLISK             = 46477,
    NPC_TAHET                       = 46496,

    // Objects
    GO_CROC_EGGS                    = 206112,

    // Spells
    SPELL_CROCOLISK_RIDE            = 86577,
    SPELL_TINY_TEETH_CAIMAS         = 86593,
    SPELL_CAIMAS_PERIODIC           = 86595,
    SPELL_TAHET_IMPRISONED          = 101422,

    // Texts
    SAY_TAHET_FREED                 = 0,
    SAY_CAIMAS_SEDATED              = 0,
    SAY_CAIMAS_FEEDING_TIME         = 1,
    SAY_CAIMAS_MERE_LUCK            = 2,
    SAY_CAIMAS_ENOUGH               = 3,
    WHISPER_CAIMAS_LURE             = 4,
    WHISPER_CROCOLISK_JUMP          = 0,

    // Events
    EVENT_CHECK_PLAYERS             = 1,
    EVENT_SUMMON_CAIMAS,
    EVENT_FEEDING_TIME,
    EVENT_GOREBITE,
    EVENT_MERE_LUCK,
    EVENT_SECOND_FEEDING,
    EVENT_ATTACK,
    EVENT_ENOUGH,
    EVENT_CAIMAS_JUMPS,
    EVENT_CAIMAS_ATTACKS,
    EVENT_TAHET_WAKES_UP,
    EVENT_CHAIN_TAHET
};

Position const CaimasLedgePosition      = { -11450.0f, -1160.0f,  4.0f, 4.71f };
Position const CaimasPitPosition        = { -11450.0f, -1185.0f, -2.5f, 4.71f };
Position const GorebitePosition         = { -11450.0f, -1224.0f,  1.5f, 1.57f };
Position const KhamenPosition           = { -11456.0f, -1151.0f,  3.9f, 4.71f };
Position const KhamenPitPosition        = { -11456.0f, -1180.0f, -2.5f, 4.71f };
Position const ThartepPosition          = { -11444.0f, -1151.0f,  3.9f, 4.71f };
Position const ThartepPitPosition       = { -11444.0f, -1180.0f, -2.5f, 4.71f };

constexpr float PitOfScalesRadius       = 100.0f;

// 46496 - Tahet
struct npc_uldum_tahet : public ScriptedAI
{
    npc_uldum_tahet(Creature* creature) : ScriptedAI(creature), _summons(creature), _running(false), _freed(false), _crocolisks(0) { }

    void Reset() override
    {
        ChainTahet();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    bool GossipHello(Player* player) override
    {
        if (_running || player->GetQuestStatus(QUEST_THE_PIT_OF_SCALES) != QUEST_STATUS_INCOMPLETE)
            return false;

        CloseGossipMenuFor(player);

        _running = true;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        me->RemoveAurasDueToSpell(SPELL_TAHET_IMPRISONED);
        me->SetStandState(UNIT_STAND_STATE_DEAD);
        _events.ScheduleEvent(EVENT_SUMMON_CAIMAS, 2s);
        _events.ScheduleEvent(EVENT_CHECK_PLAYERS, 3s);
        return true;
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        HandleDefeated(summon);
    }

    // A hunter can tame Gorebite
    void SummonedCreatureDespawn(Creature* summon) override
    {
        if (_running && !_freed && summon->GetEntry() == NPC_GOREBITE && summon->IsAlive())
            HandleDefeated(summon);

        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    if (!SelectPlayer(me))
                    {
                        ChainTahet();
                        return;
                    }

                    // Who has lost his opponent looks for the next one
                    for (ObjectGuid const& guid : _summons)
                        if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                            if (summon->IsAlive() && summon->HasReactState(REACT_AGGRESSIVE) && !summon->IsInCombat() && !summon->IsInEvadeMode())
                                Attack(summon);

                    _events.Repeat(3s);
                    break;
                case EVENT_SUMMON_CAIMAS:
                    if (Creature* caimas = me->SummonCreature(NPC_CAIMAS_THE_PIT_MASTER, CaimasLedgePosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s))
                    {
                        caimas->SetImmuneToAll(true);
                        caimas->AI()->Talk(SAY_CAIMAS_SEDATED);
                    }
                    _events.ScheduleEvent(EVENT_FEEDING_TIME, 9s);
                    break;
                case EVENT_FEEDING_TIME:
                    CaimasTalks(SAY_CAIMAS_FEEDING_TIME);
                    _events.ScheduleEvent(EVENT_GOREBITE, 5s);
                    break;
                case EVENT_GOREBITE:
                    _crocolisks = 1;
                    if (Creature* gorebite = me->SummonCreature(NPC_GOREBITE, GorebitePosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s))
                        Attack(gorebite);
                    break;
                case EVENT_MERE_LUCK:
                    CaimasTalks(SAY_CAIMAS_MERE_LUCK);
                    _events.ScheduleEvent(EVENT_SECOND_FEEDING, 4s);
                    break;
                case EVENT_SECOND_FEEDING:
                    _crocolisks = 2;
                    if (Creature* khamen = me->SummonCreature(NPC_KHAMEN, KhamenPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s))
                        khamen->GetMotionMaster()->MoveJump(KhamenPitPosition, 18.0f, 10.0f);
                    if (Creature* thartep = me->SummonCreature(NPC_THARTEP, ThartepPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 30s))
                        thartep->GetMotionMaster()->MoveJump(ThartepPitPosition, 18.0f, 10.0f);
                    _events.ScheduleEvent(EVENT_ATTACK, 2s);
                    break;
                case EVENT_ATTACK:
                    for (ObjectGuid const& guid : _summons)
                        if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                            if (summon->GetEntry() != NPC_CAIMAS_THE_PIT_MASTER && summon->IsAlive())
                            {
                                summon->SetHomePosition(summon->GetPosition());
                                Attack(summon);
                            }
                    break;
                case EVENT_ENOUGH:
                    CaimasTalks(SAY_CAIMAS_ENOUGH);
                    _events.ScheduleEvent(EVENT_CAIMAS_JUMPS, 3s);
                    break;
                case EVENT_CAIMAS_JUMPS:
                    if (Creature* caimas = GetCaimas())
                    {
                        // He is rooted while he watches from the ledge
                        caimas->SetSessile(false);
                        caimas->GetMotionMaster()->MoveJump(CaimasPitPosition, 18.0f, 10.0f);
                    }
                    _events.ScheduleEvent(EVENT_CAIMAS_ATTACKS, 2s);
                    break;
                case EVENT_CAIMAS_ATTACKS:
                    if (Creature* caimas = GetCaimas())
                    {
                        caimas->SetHomePosition(CaimasPitPosition);
                        caimas->SetImmuneToAll(false);
                        caimas->CastSpell(caimas, SPELL_CAIMAS_PERIODIC, true);

                        std::list<Player*> players;
                        me->GetPlayerListInGrid(players, PitOfScalesRadius);
                        for (Player* player : players)
                            if (player->GetQuestStatus(QUEST_THE_PIT_OF_SCALES) == QUEST_STATUS_INCOMPLETE)
                                caimas->AI()->Talk(WHISPER_CAIMAS_LURE, player);

                        Attack(caimas);
                    }
                    break;
                case EVENT_TAHET_WAKES_UP:
                {
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    Talk(SAY_TAHET_FREED);

                    std::list<Player*> players;
                    me->GetPlayerListInGrid(players, PitOfScalesRadius);
                    for (Player* player : players)
                        player->KilledMonsterCredit(NPC_TAHET);

                    _events.ScheduleEvent(EVENT_CHAIN_TAHET, 15s);
                    break;
                }
                case EVENT_CHAIN_TAHET:
                    ChainTahet();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // The next player finds Tahet in his chains again
    void ChainTahet()
    {
        _events.Reset();
        _running = false;
        _freed = false;
        _crocolisks = 0;
        _summons.DespawnAll();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP | UNIT_NPC_FLAG_QUESTGIVER);
        DoCastSelf(SPELL_TAHET_IMPRISONED, true);
    }

    void HandleDefeated(Creature* summon)
    {
        switch (summon->GetEntry())
        {
            case NPC_GOREBITE:
                if (_crocolisks == 1)
                {
                    _crocolisks = 0;
                    _events.ScheduleEvent(EVENT_MERE_LUCK, 2s);
                }
                break;
            case NPC_KHAMEN:
            case NPC_THARTEP:
                if (_crocolisks && !--_crocolisks)
                    _events.ScheduleEvent(EVENT_ENOUGH, 2s);
                break;
            case NPC_CAIMAS_THE_PIT_MASTER:
                _freed = true;
                _events.Reset();
                _events.ScheduleEvent(EVENT_TAHET_WAKES_UP, 2s);
                break;
            default:
                break;
        }
    }

    Creature* GetCaimas() const
    {
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == NPC_CAIMAS_THE_PIT_MASTER)
                return ObjectAccessor::GetCreature(*me, guid);

        return nullptr;
    }

    void CaimasTalks(uint8 textId)
    {
        if (Creature* caimas = GetCaimas())
            caimas->AI()->Talk(textId);
    }

    Player* SelectPlayer(WorldObject const* searcher) const
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, PitOfScalesRadius);

        Player* nearest = nullptr;
        for (Player* player : players)
            if (player->IsAlive() && !player->IsGameMaster() && player->GetQuestStatus(QUEST_THE_PIT_OF_SCALES) == QUEST_STATUS_INCOMPLETE)
                if (!nearest || searcher->GetExactDistSq(player) < searcher->GetExactDistSq(nearest))
                    nearest = player;

        return nearest;
    }

    void Attack(Creature* attacker) const
    {
        attacker->SetReactState(REACT_AGGRESSIVE);
        if (Player* player = SelectPlayer(attacker))
            attacker->AI()->AttackStart(player);
    }

    EventMap _events;
    SummonList _summons;
    bool _running;
    bool _freed;
    uint8 _crocolisks;
};

// 46276 - Caimas the Pit Master
// He can carry the young crocolisks. Without an AI of his own he would be a mere vehicle, which never fights
struct npc_uldum_caimas_the_pit_master : public ScriptedAI
{
    npc_uldum_caimas_the_pit_master(Creature* creature) : ScriptedAI(creature) { }
};

// 86595 - Caimas Periodic
class spell_uldum_caimas_periodic : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_TINY_TEETH_CAIMAS });
    }

    // Caimas runs over the eggs, the young crocolisks bite him
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Unit* target = GetTarget();
        if (!target->IsAlive() || !target->IsInCombat() || target->HasAura(SPELL_TINY_TEETH_CAIMAS))
            return;

        std::list<GameObject*> eggs;
        target->GetGameObjectListWithEntryInGrid(eggs, GO_CROC_EGGS, 6.0f);
        for (GameObject* egg : eggs)
        {
            if (!egg->isSpawned())
                continue;

            egg->DespawnOrUnsummon();
            target->CastSpell(target, SPELL_TINY_TEETH_CAIMAS, true);
            break;
        }
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_uldum_caimas_periodic::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 86569 - Tiny Teeth! (player)
// 86593 - Tiny Teeth! (Caimas)
class spell_uldum_tiny_teeth : public AuraScript
{
    static constexpr uint8 YoungCrocolisks = 4;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CROCOLISK_RIDE });
    }

    // The aura makes a vehicle of its target
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (!target->GetVehicleKit())
            return;

        for (uint8 i = 0; i < YoungCrocolisks; ++i)
        {
            TempSummon* crocolisk = target->SummonCreature(NPC_YOUNG_CROCOLISK, target->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 32s);
            if (!crocolisk)
                continue;

            _crocolisks.push_back(crocolisk->GetGUID());
            crocolisk->SetReactState(REACT_PASSIVE);
            crocolisk->SetImmuneToAll(true);
            crocolisk->CastSpell(target, SPELL_CROCOLISK_RIDE, true);
            if (!i && target->IsPlayer())
                crocolisk->AI()->Talk(WHISPER_CROCOLISK_JUMP, target);
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        while (!_crocolisks.empty())
            ShakeOff();
    }

    // Every jump of a player shakes off one of them
    void HandleProc(ProcEventInfo& /*eventInfo*/)
    {
        PreventDefaultAction();
        ShakeOff();
        if (_crocolisks.empty())
            Remove();
    }

    void ShakeOff()
    {
        if (_crocolisks.empty())
            return;

        ObjectGuid const guid = _crocolisks.back();
        _crocolisks.pop_back();
        if (Creature* crocolisk = ObjectAccessor::GetCreature(*GetTarget(), guid))
        {
            GetTarget()->RemoveAurasDueToSpell(SPELL_CROCOLISK_RIDE, guid);
            crocolisk->DespawnOrUnsummon(2s);
        }
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_uldum_tiny_teeth::HandleApply, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove.Register(&spell_uldum_tiny_teeth::HandleRemove, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnProc.Register(&spell_uldum_tiny_teeth::HandleProc);
    }

    std::vector<ObjectGuid> _crocolisks;
};
}

void AddSC_uldum()
{
    using namespace Uldum;
    /*
    RegisterCreatureAI(npc_uldum_uldum_camera_bunny_04);
    RegisterCreatureAI(npc_uldum_uldum_skarf);
    RegisterSpellScript(spell_uldum_initialize_uldum_intro);
    RegisterSpellScript(spell_uldum_master_ping_all_actors);
    RegisterSpellScript(spell_uldum_master_summon_beam_target_02);
    RegisterSpellScript(spell_uldum_master_summon_skarf);
    RegisterSpellScript(spell_uldum_player_summon_camera);
    */
    RegisterSpellScript(spell_gobbles_initialize);
    RegisterSpellScript(spell_summon_schnottz);
    RegisterSpellScript(spell_uldum_draining_venom);
    RegisterSpellScript(spell_uldum_rescue_survivor);
    RegisterCreatureAI(npc_uldum_akmahat);
    RegisterSpellScript(spell_uldum_fury_of_the_sands_summon);
    RegisterSpellScript(spell_uldum_sweeping_attack);
    RegisterSpellScript(spell_uldum_sweeping_attack_damage);
    RegisterSpellScript(spell_uldum_devour);
    RegisterSpellScript(spell_uldum_dormus_rage);
    RegisterCreatureAI(npc_uldum_tahet);
    RegisterCreatureAI(npc_uldum_caimas_the_pit_master);
    RegisterSpellScript(spell_uldum_caimas_periodic);
    RegisterSpellScript(spell_uldum_tiny_teeth);
}
