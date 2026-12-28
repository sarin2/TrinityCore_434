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
#include "SpellAuraEffects.h"
#include "GameObjectData.h"
#include "GameObject.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "PassiveAI.h"
#include "Spell.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "Player.h"
#include "SpellScript.h"
#include "Vehicle.h"

namespace MountHyjal
{
enum CommonDefines
{
    // Move Points
    POINT_NONE = 0
};

enum AsHyjalBurns
{
    // Texts
    SAY_BURNT_PLAIN                 = 0,
    SAY_APPROACH_FIRELANDS          = 1,
    SAY_RAGNAROS_SUMMONED           = 2,

    // Events
    EVENT_ARONUS_FLY_TO_PORTAL      = 1,
    EVENT_ARONUS_INTRO_TELEPORT,
    EVENT_ARONUS_FLY_AFTER_TELEPORT,
    EVENT_ARONUS_FLY_OVER_PLAIN,
    EVENT_ARONUS_FLY_TO_FIRELANDS,
    EVENT_ARONUS_SUMMON_RAGNAROS,
    EVENT_ARONUS_FLY_TO_NORDRASSIL,
    EVENT_ARONUS_EJECT_PASSENGERS,

    // Spells
    SPELL_HYJAL_INTRO_PORT          = 73519,
    SPELL_PLAY_HYJAL_INTRO_FLIGHT_A = 94508,
    SPELL_PLAY_HYJAL_INTRO_FLIGHT_B = 94509,
    SPELL_PLAY_HYJAL_INTRO_FLIGHT_C = 94510,
    SPELL_PLAY_HYJAL_INTRO_FLIGHT_D = 94511,
    SPELL_FLAME_BREATH              = 92815,
    SPELL_FORCECAST_SUMMON_RAGNAROS = 74437,
    SPELL_DANS_EJECT_ALL_PASSENGERS = 51254,

    // Creature
    NPC_DEATHWING                   = 39867
};

Position const AronusPath1[] =
{
    { 7791.06f,  -2445.54f,  489.6467f },
    { 7772.387f, -2466.134f, 500.5336f },
    { 7747.4f,   -2509.035f, 500.9175f }
};

Position const AronusPath2[] =
{
    { 4692.0f,   -3190.0f,   1100.0f   },
    { 4631.768f, -3206.595f, 1066.634f },
    { 4608.449f, -3278.08f,  1066.634f }
};

Position const AronusPath3[] =
{
    { 4608.449f, -3278.08f,  1066.634f },
    { 4674.389f, -3213.078f, 1105.225f },
    { 4595.177f, -3160.993f, 1105.225f },
    { 4444.997f, -3120.368f, 1105.225f }
};

Position const AronusPath4[] =
{
    { 4444.997f, -3120.368f, 1105.225f },
    { 4356.268f, -3140.339f, 1079.978f },
    { 4210.395f, -3086.316f, 1075.616f },
    { 4159.675f, -3025.274f, 1042.256f },
    { 4112.436f, -3039.601f, 1015.922f },
    { 4065.911f, -3053.733f, 997.0886f }
};

Position const AronusPath5[] =
{
    { 4065.911f, -3053.733f, 997.0886f },
    { 4212.104f, -3126.182f, 1087.835f },
    { 4482.061f, -3015.623f, 1187.483f },
    { 4882.237f, -3406.547f, 1771.693f },
    { 5114.466f, -3483.545f, 1755.137f },
    { 5211.074f, -3609.153f, 1755.137f },
    { 5512.352f, -3793.356f, 1689.859f },
    { 5546.801f, -3691.3f,   1626.61f  },
    { 5536.043f, -3629.82f,  1570.572f }
};

Position const AronusPath6[] =
{
    { 5536.043f, -3629.82f,  1570.572f },
    { 5534.813f, -3629.128f, 1611.423f },
    { 5520.546f, -3606.208f, 1634.757f }
};

struct npc_mh_aronus : public PassiveAI
{
    npc_mh_aronus(Creature* creature) : PassiveAI(creature) { }

    void PassengerBoarded(Unit* /*passenger*/, int8 /*seatId*/, bool apply) override
    {
        if (!apply)
            return;

        _events.ScheduleEvent(EVENT_ARONUS_FLY_TO_PORTAL, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ARONUS_FLY_TO_PORTAL:
                    // Preload grid to avoid waypoint issues after teleport
                    me->GetMap()->LoadGrid(AronusPath2[0].GetPositionX(), AronusPath2[0].GetPositionY());

                    DoCastSelf(SPELL_PLAY_HYJAL_INTRO_FLIGHT_A);
                    _events.ScheduleEvent(EVENT_ARONUS_INTRO_TELEPORT, MoveByPathAndGetTravelTime(AronusPath1, 3, 7.0f));
                    break;
                case EVENT_ARONUS_INTRO_TELEPORT:
                    DoCastSelf(SPELL_HYJAL_INTRO_PORT);
                    _events.ScheduleEvent(EVENT_ARONUS_FLY_AFTER_TELEPORT, 1s + 500ms);
                    break;
                case EVENT_ARONUS_FLY_AFTER_TELEPORT:
                    _events.ScheduleEvent(EVENT_ARONUS_FLY_OVER_PLAIN, MoveByPathAndGetTravelTime(AronusPath2, 3, 14.0f));
                    break;
                case EVENT_ARONUS_FLY_OVER_PLAIN:
                    Talk(SAY_BURNT_PLAIN);
                    DoCastSelf(SPELL_PLAY_HYJAL_INTRO_FLIGHT_B);
                    _events.ScheduleEvent(EVENT_ARONUS_FLY_TO_FIRELANDS, MoveByPathAndGetTravelTime(AronusPath3, 4, 14.0f));
                    break;
                case EVENT_ARONUS_FLY_TO_FIRELANDS:
                    Talk(SAY_APPROACH_FIRELANDS);
                    DoCastSelf(SPELL_PLAY_HYJAL_INTRO_FLIGHT_C);
                    _events.ScheduleEvent(EVENT_ARONUS_SUMMON_RAGNAROS, MoveByPathAndGetTravelTime(AronusPath4, 6, 21.0f));
                    break;
                case EVENT_ARONUS_SUMMON_RAGNAROS:
                    if (Creature* deathwing = me->FindNearestCreature(NPC_DEATHWING, 200.0f, true))
                        deathwing->CastSpell(deathwing, SPELL_FLAME_BREATH);

                    DoCastSelf(SPELL_FORCECAST_SUMMON_RAGNAROS);
                    _events.ScheduleEvent(EVENT_ARONUS_FLY_TO_NORDRASSIL, 7s);
                    break;
                case EVENT_ARONUS_FLY_TO_NORDRASSIL:
                    Talk(SAY_RAGNAROS_SUMMONED);
                    _events.ScheduleEvent(EVENT_ARONUS_EJECT_PASSENGERS, MoveByPathAndGetTravelTime(AronusPath5, 9, 42.0f));
                    break;
                case EVENT_ARONUS_EJECT_PASSENGERS:
                    DoCastSelf(SPELL_PLAY_HYJAL_INTRO_FLIGHT_D);
                    DoCastSelf(SPELL_DANS_EJECT_ALL_PASSENGERS, true);
                    me->DespawnOrUnsummon(MoveByPathAndGetTravelTime(AronusPath6, 3, 21.0f));
                    break;
                default:
                    break;
            }
        }
    }
private:
    EventMap _events;

    int32 MoveByPathAndGetTravelTime(Position const* pathPoints, size_t pathSize, float velocity)
    {
        Movement::MoveSplineInit init(me);
        Movement::PointsArray path;
        path.reserve(pathSize);
        std::transform(pathPoints, pathPoints + pathSize, std::back_inserter(path), [](Position const& point)
        {
            return G3D::Vector3(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());
        });

        init.SetFly();
        init.SetUncompressed();
        init.MovebyPath(path);
        init.SetSmooth();
        init.SetWalk(false);
        init.SetVelocity(velocity);
        return init.Launch();
    }
};

enum IncitingTheElements
{
    // Texts
    SAY_FEED_BERRIES                    = 0,
    SAY_FIGHT_INFILTRATOR               = 1,
    SAY_INFILTRATOR_SPOTTED             = 0,

    // Events
    EVENT_FIND_INFILTRATOR              = 1,
    EVENT_SUMMON_INFILTRATOR,
    EVENT_INFILTRATOR_ATTACK,
    EVENT_INFILTRATOR_TALK_SPOTTED,
    EVENT_INFILTRATOR_SHADOWSTEP,
    EVENT_INFILTRATOR_BACKSTAB,

    // Move Points
    POINT_SUMMON_INFILTRATOR            = 1,

    // Spells
    SPELL_FEED_BERRIES                  = 74513,
    SPELL_FORCECAST_SPOT_INFILTRATOR    = 74515,
    SPELL_STEALTH                       = 30991,
    SPELL_SHADOWSTEP                    = 80576,
    SPELL_BACKSTAB                      = 37685
};

struct npc_mh_faerie_dragon : public ScriptedAI
{
    npc_mh_faerie_dragon(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
    }

    void Initialize()
    {
        _eventInProgress = false;
        me->GetMotionMaster()->MoveRandom(7.0f);
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        if (!caster)
            return;

        if (spell->Id == SPELL_FEED_BERRIES && !_eventInProgress)
        {
            me->GetMotionMaster()->InitDefault();
            me->StopMoving();
            Talk(SAY_FEED_BERRIES, caster);
            _events.ScheduleEvent(EVENT_FIND_INFILTRATOR, 2s + 500ms);
            _actorGUID = caster->GetGUID();
            _eventInProgress = true;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FIND_INFILTRATOR:
                {
                    Position pos = me->GetPosition();
                    me->SetWalk(true);
                    me->MovePosition(pos, 30.0f, frand(0.0f, float(M_PI * 2)));
                    me->GetMotionMaster()->MovePoint(POINT_SUMMON_INFILTRATOR, pos);
                    break;
                }
                default:
                    break;
            }
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        if (id == POINT_SUMMON_INFILTRATOR)
        {
            if (Player* player = ObjectAccessor::FindPlayer(_actorGUID))
            {
                Talk(SAY_FIGHT_INFILTRATOR, player);
                DoCast(player, SPELL_FORCECAST_SPOT_INFILTRATOR);
            }
            me->DespawnOrUnsummon(3s);
        }
    }
private:
    EventMap _events;
    ObjectGuid _actorGUID;
    bool _eventInProgress;
};

struct npc_mh_twilight_inciter : public ScriptedAI
{
    npc_mh_twilight_inciter(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
    }

    void Initialize()
    {
        _spotted = false;
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    void Reset() override
    {
        _events.Reset();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_INFILTRATOR_SHADOWSTEP, 25s);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        DoCastSelf(SPELL_STEALTH);
        me->SetFacingToObject(summoner);
        _events.ScheduleEvent(EVENT_INFILTRATOR_TALK_SPOTTED, 1s + 500ms);
        _events.ScheduleEvent(EVENT_INFILTRATOR_ATTACK, 5s + 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim() && _spotted)
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_INFILTRATOR_ATTACK:
                    _spotted = true;
                    me->SetReactState(REACT_AGGRESSIVE);
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                    if (TempSummon* summon = me->ToTempSummon())
                        if (Unit* target = summon->GetSummoner())
                            AttackStart(target);
                    break;
                case EVENT_INFILTRATOR_TALK_SPOTTED:
                    if (TempSummon* summon = me->ToTempSummon())
                        if (Unit* target = summon->GetSummoner())
                            Talk(SAY_INFILTRATOR_SPOTTED, target);
                    break;
                case EVENT_INFILTRATOR_SHADOWSTEP:
                    DoCastVictim(SPELL_SHADOWSTEP);
                    _events.ScheduleEvent(EVENT_INFILTRATOR_BACKSTAB, 1s);
                    _events.Repeat(30s);
                    break;
                case EVENT_INFILTRATOR_BACKSTAB:
                    DoCastVictim(SPELL_BACKSTAB);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }
private:
    EventMap _events;
    bool _spotted;
};

enum FlamesFromAbove
{
    // Events
    EVENT_SUMMON_EMERALD_FLAMES             = 1,

    // Spells
    SPELL_EMERALD_FRAMEWEAVER_DRAKE_BREATH  = 76205,

    // Gameobjects
    GO_EMERALD_FLAME                        = 203065
};

Position const EmeraldFlameweaverSummonPos = { 5725.01f, -3305.924f, 1625.708f };

Position const EmeraldFlameweaverPath1[] =
{
    { 5708.011f, -3301.326f, 1620.673f },
    { 5725.01f,  -3305.924f, 1625.791f },
    { 5742.01f,  -3310.521f, 1630.909f },
    { 5753.374f, -3295.726f, 1614.876f },
    { 5753.374f, -3295.726f, 1614.876f }
};

Position const EmeraldFlameweaverPath2[] =
{
    { 5753.374f, -3295.726f, 1614.876f },
    { 5761.196f, -3287.415f, 1611.663f },
    { 5766.298f, -3290.731f, 1616.272f },
    { 5768.874f, -3298.884f, 1620.067f },
    { 5772.097f, -3310.894f, 1623.15f  },
    { 5758.483f, -3328.623f, 1639.484f }
};

Position const EmeraldFlamesPositions[] =
{
    { 5767.491f, -3286.856f, 1604.598f },
    { 5772.15f,  -3282.38f,  1604.77f  },
    { 5785.219f, -3292.889f, 1605.573f },
    { 5779.661f, -3303.783f, 1604.636f },
    { 5751.01f,  -3293.18f,  1604.63f  },
    { 5772.796f, -3307.984f, 1604.598f },
    { 5762.307f, -3285.71f,  1607.487f },
    { 5781.79f,  -3303.74f,  1607.733f },
    { 5772.169f, -3288.177f, 1610.019f },
    { 5759.41f,  -3285.17f,  1604.83f  },
    { 5763.712f, -3281.502f, 1605.107f }
};

QuaternionData const emeraldFlameRotation = QuaternionData();

struct npc_mh_emerald_flameweaver : public PassiveAI
{
    npc_mh_emerald_flameweaver(Creature* creature) : PassiveAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->GetMotionMaster()->MoveSmoothPath(POINT_NONE, EmeraldFlameweaverPath1, 5, false, true);
        _events.ScheduleEvent(EVENT_SUMMON_EMERALD_FLAMES, 5s + 500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SUMMON_EMERALD_FLAMES:
                    for (uint8 i = 0; i < 10; i++)
                        if (GameObject* flame = me->SummonGameObject(GO_EMERALD_FLAME, EmeraldFlamesPositions[i], emeraldFlameRotation, 0, GO_SUMMON_TIMED_DESPAWN))
                            flame->DespawnOrUnsummon(20s);

                    DoCastAOE(SPELL_EMERALD_FRAMEWEAVER_DRAKE_BREATH);

                    if (TempSummon* summon = me->ToTempSummon())
                        if (Unit* target = summon->GetSummoner())
                            if (Player* player = target->ToPlayer())
                                player->KilledMonsterCredit(me->GetEntry());

                    me->GetMotionMaster()->MoveSmoothPath(POINT_NONE, EmeraldFlameweaverPath2, 6, false, true);
                    me->DespawnOrUnsummon(9s);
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

enum RagingFirestorm
{
    NPC_GROVE_WARDEN    = 39941,
    NPC_LAINA_NIGHTSKY  = 39927,
    SPELL_SUMMON_TREES  = 74565,
    SPELL_GOUT_OF_FLAME = 80549,

    EVENT_GOUT_OF_FLAME = 1
};

Position const GroveWardenSummonPositions[] =
{
    { 5041.51f, -1730.29f, 1323.29f, 1.6057f },
    { 5031.45f, -1734.11f, 1322.15f, 1.6057f },
    { 5033.78f, -1732.86f, 1322.35f, 1.6057f },
    { 5034.65f, -1729.32f, 1322.3f,  1.6057f },
    { 5042.12f, -1734.71f, 1323.35f, 1.6057f },
    { 5033.48f, -1737.55f, 1322.51f, 1.6057f }
};

Position const GroveWardenWaypointPosition1 = { 5026.774f, -1657.001f, 1326.92f };
Position const GroveWardenWaypointPosition2 = { 5028.423f, -1645.738f, 1327.722f };

struct npc_mh_raging_firestorm : public ScriptedAI
{
    npc_mh_raging_firestorm(Creature* creature) : ScriptedAI(creature)
    {
        Initialize();
    }

    void Initialize()
    {
        _allowWardenCombat = me->GetExactDist2d(GroveWardenWaypointPosition1) < 140.0f;
    }

    void AttackStart(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_UNIT && victim->GetEntry() == NPC_GROVE_WARDEN && victim->GetExactDist2d(me) > me->GetCombatReach())
            return;

        ScriptedAI::AttackStart(victim);
    }

    void Reset() override
    {
        _events.Reset();
        if (_allowWardenCombat)
            SummonGroveWarden();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_GOUT_OF_FLAME, 8s, 10s);
    }

    void UpdateAI(uint32 diff) override
    {
        UpdateVictim();

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GOUT_OF_FLAME:
                    DoCastVictim(SPELL_GOUT_OF_FLAME);
                    _events.Repeat(21s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }
private:
    EventMap _events;

    bool _allowWardenCombat;
    void SummonGroveWarden()
    {
        uint8 spawnIndex = urand(0, 5);
        if (Creature* warden = DoSummon(NPC_GROVE_WARDEN, GroveWardenSummonPositions[spawnIndex], 20000))
        {
            warden->DespawnOrUnsummon(3min);
            warden->SetDisplayFromModel(0);
            Position waypointPos = GroveWardenWaypointPosition1;
            Position homePos = me->GetHomePosition();
            if (me->GetExactDist2d(GroveWardenWaypointPosition1) < me->GetExactDist2d(GroveWardenWaypointPosition2))
                waypointPos = GroveWardenWaypointPosition2;

            if (Creature* laina = warden->FindNearestCreature(NPC_LAINA_NIGHTSKY, 20.0f, true))
                warden->CastSpell(laina, SPELL_SUMMON_TREES);

            warden->m_Events.AddEventAtOffset([warden, waypointPos, homePos]()
            {
                Movement::MoveSplineInit init(warden);
                init.MoveTo(waypointPos.GetPositionX(), waypointPos.GetPositionY(), waypointPos.GetPositionZ());
                if (int32 travelTime = init.Launch())
                    warden->m_Events.AddEventAtOffset([warden, homePos]()
                {
                    warden->GetMotionMaster()->MovePoint(POINT_NONE, homePos);
                }, Milliseconds(travelTime));
            }, 2s + 500ms);
        }
    }
};

enum ThroughTheDream
{
    QUEST_THROUGH_THE_DREAM         = 25325,
    SPELL_CUE_FANDRAL_TO_DESPAWN    = 77828
};

struct npc_mh_arch_druid_fandral_staghelm : public PassiveAI
{
    npc_mh_arch_druid_fandral_staghelm(Creature* creature) : PassiveAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            me->FollowTarget(summoner);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_CUE_FANDRAL_TO_DESPAWN)
            me->DespawnOrUnsummon();
    }
};

/*######
## Sethria (quest 25776 - Sethria's Demise)
######*/

enum Sethria
{
    // Texts
    SAY_SETHRIA_TRANSFORM           = 0,
    SAY_SETHRIA_DEATH               = 1,
    SAY_DRUID_ON_THE_WAY            = 0,

    // Spells
    SPELL_SETHRIA_TWILIGHT_BOLT     = 78129,
    SPELL_SETHRIA_TWILIGHT_FISSURE  = 78160,
    SPELL_SETHRIA_TWILIGHT_BREATH   = 78143,
    SPELL_SETHRIA_DRAGON_TRANSFORM  = 77355,
    SPELL_SIGNAL_ROCKET             = 77346,

    // Events
    EVENT_SETHRIA_TWILIGHT_BOLT     = 1,
    EVENT_SETHRIA_TWILIGHT_FISSURE,
    EVENT_SETHRIA_TWILIGHT_BREATH,
    EVENT_SETHRIA_TRANSFORM,
    EVENT_SETHRIA_DRUIDS_ATTACK,

    // Move Points
    POINT_DRUID_ARRIVED             = 1,

    // Creatures
    NPC_SETHRIA                     = 41255,
    NPC_SETHRIA_DRAGON              = 41261,
    NPC_DRUID_OF_THE_TALON          = 41287,
    NPC_TWILIGHT_FISSURE            = 41942
};

uint32 constexpr SethriaDruidCount = 4;
float constexpr SethriaDruidFlightSpeed = 20.0f;

// The druids arrive from the shrine in the north, pass over the ledge and turn behind it
Position const SethriaDruidPath[] =
{
    { 3540.0f, -2470.0f, 1045.0f },
    { 3430.0f, -2436.0f, 1006.0f },
    { 3366.0f, -2424.0f, 1000.0f },
    { 3338.0f, -2448.0f, 994.0f  },
    { 3356.0f, -2478.0f, 988.0f  },
    { 3396.0f, -2458.0f, 978.0f  },
    { 3412.0f, -2446.0f, 974.0f  }
};

struct npc_mh_sethria : public ScriptedAI
{
    npc_mh_sethria(Creature* creature) : ScriptedAI(creature), _summons(creature), _druidsCalled(false), _transforming(false) { }

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
        _druidsCalled = false;
        _transforming = false;

        if (me->GetEntry() != NPC_SETHRIA)
        {
            me->RemoveAurasDueToSpell(SPELL_SETHRIA_DRAGON_TRANSFORM);
            me->UpdateEntry(NPC_SETHRIA, me->GetCreatureData());
        }
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SETHRIA_TWILIGHT_BOLT, 1s);
        _events.ScheduleEvent(EVENT_SETHRIA_TWILIGHT_FISSURE, 6s, 8s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_transforming && me->HealthBelowPctDamaged(66, damage))
        {
            _transforming = true;
            _events.CancelEvent(EVENT_SETHRIA_TWILIGHT_BOLT);
            _events.ScheduleEvent(EVENT_SETHRIA_TRANSFORM, 1ms);
        }
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_SIGNAL_ROCKET || _druidsCalled || !me->IsEngaged() || me->GetEntry() != NPC_SETHRIA_DRAGON)
            return;

        _druidsCalled = true;

        for (uint32 i = 0; i < SethriaDruidCount; ++i)
        {
            // Every druid flies beside the others and keeps this place on the whole way
            float const offsetX = i % 2 ? 4.0f : -4.0f;
            float const offsetY = i / 2 ? 4.0f : -4.0f;

            std::vector<Position> path(std::begin(SethriaDruidPath), std::end(SethriaDruidPath));
            for (Position& point : path)
                point.RelocateOffset({ offsetX, offsetY });

            Creature* druid = me->SummonCreature(NPC_DRUID_OF_THE_TALON, path.front(), TEMPSUMMON_MANUAL_DESPAWN);
            if (!druid)
                continue;

            // They start out of sight, where nothing moves by itself
            druid->setActive(true);
            druid->SetReactState(REACT_PASSIVE);
            druid->SetDisableGravity(true);
            if (!i && druid->IsAIEnabled())
                druid->AI()->Talk(SAY_DRUID_ON_THE_WAY, caster);

            druid->GetMotionMaster()->MoveSmoothPath(POINT_DRUID_ARRIVED, path.data(), path.size(), false, true, SethriaDruidFlightSpeed);
        }

        _events.ScheduleEvent(EVENT_SETHRIA_DRUIDS_ATTACK, 17s);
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
        Talk(SAY_SETHRIA_DEATH);
        _events.Reset();

        _summons.DespawnEntry(NPC_TWILIGHT_FISSURE);
        for (ObjectGuid const& guid : _summons)
            if (Creature* druid = ObjectAccessor::GetCreature(*me, guid))
                druid->DespawnOrUnsummon(8s);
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
                case EVENT_SETHRIA_TWILIGHT_BOLT:
                    DoCastVictim(SPELL_SETHRIA_TWILIGHT_BOLT);
                    _events.Repeat(4s, 6s);
                    break;
                case EVENT_SETHRIA_TWILIGHT_FISSURE:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.0f, true))
                        DoCast(target, SPELL_SETHRIA_TWILIGHT_FISSURE);
                    _events.Repeat(11s, 14s);
                    break;
                case EVENT_SETHRIA_TWILIGHT_BREATH:
                    DoCastVictim(SPELL_SETHRIA_TWILIGHT_BREATH);
                    _events.Repeat(9s, 12s);
                    break;
                case EVENT_SETHRIA_TRANSFORM:
                    TransformIntoDragon();
                    break;
                case EVENT_SETHRIA_DRUIDS_ATTACK:
                    for (ObjectGuid const& guid : _summons)
                    {
                        Creature* druid = ObjectAccessor::GetCreature(*me, guid);
                        if (!druid || druid->GetEntry() != NPC_DRUID_OF_THE_TALON || !druid->IsAIEnabled())
                            continue;

                        druid->SetReactState(REACT_AGGRESSIVE);
                        druid->AI()->AttackStart(me);
                    }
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
    void TransformIntoDragon()
    {
        // The dragon has more health and mana, the share that is left stays the same
        float const healthPct = me->GetHealthPct();
        float const manaPct = 100.0f * me->GetPower(POWER_MANA) / std::max<int32>(1, me->GetMaxPower(POWER_MANA));

        me->UpdateEntry(NPC_SETHRIA_DRAGON, me->GetCreatureData());
        me->SetHealth(std::max<uint32>(1, uint32(me->GetMaxHealth() * healthPct / 100.0f)));
        me->SetPower(POWER_MANA, int32(me->GetMaxPower(POWER_MANA) * manaPct / 100.0f));

        Talk(SAY_SETHRIA_TRANSFORM);
        DoCastSelf(SPELL_SETHRIA_DRAGON_TRANSFORM, true);
        _events.ScheduleEvent(EVENT_SETHRIA_TWILIGHT_BREATH, 4s, 6s);
    }

    EventMap _events;
    SummonList _summons;
    bool _druidsCalled;
    bool _transforming;
};

/*######
## Twilight Fissure (summoned by Sethria and by the Twilight Encroachers of Loch Modan)
######*/

enum TwilightFissure
{
    SPELL_VOID_BLAST                = 78162
};

struct npc_mh_twilight_fissure : public ScriptedAI
{
    npc_mh_twilight_fissure(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(false);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        // The damage of the explosion depends on the level of whoever opened the fissure
        me->SetLevel(summoner->getLevel());

        _scheduler.Schedule(5s, [this](TaskContext /*context*/)
        {
            DoCastSelf(SPELL_VOID_BLAST, true);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

/*######
## Azralon the Gatekeeper and Goldrinn (quest 25555 - The Gatekeeper)
######*/

enum TheGatekeeper
{
    // Texts
    SAY_AZRALON_HALF_HEALTH         = 0,
    SAY_GOLDRINN_ARRIVES            = 0,
    SAY_GOLDRINN_VICTORY            = 1,

    // Spells
    SPELL_AZRALON_EVIL_CLEAVE       = 80606,
    SPELL_AZRALON_FIRE_NOVA         = 11969,
    SPELL_HORN_OF_CENARIUS          = 76421,

    // Events
    EVENT_AZRALON_EVIL_CLEAVE       = 1,
    EVENT_AZRALON_FIRE_NOVA,
    EVENT_AZRALON_CALL_GOLDRINN,

    EVENT_GOLDRINN_VICTORY          = 1,
    EVENT_GOLDRINN_LEAVE,

    // Actions
    ACTION_AZRALON_DEFEATED         = 1,

    // Move Points
    POINT_GOLDRINN_ARRIVE           = 1,
    POINT_GOLDRINN_LEAVE            = 2,

    // Creatures
    NPC_NORDRASSIL_DRUID            = 40956,
    NPC_GOLDRINN                    = 40955
};

struct npc_mh_azralon : public ScriptedAI
{
    npc_mh_azralon(Creature* creature) : ScriptedAI(creature), _summons(creature), _hornBlown(false), _goldrinnCalled(false) { }

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
        _hornBlown = false;
        _goldrinnCalled = false;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_AZRALON_EVIL_CLEAVE, 5s, 8s);
        _events.ScheduleEvent(EVENT_AZRALON_FIRE_NOVA, 9s, 12s);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_HORN_OF_CENARIUS || _hornBlown || me->IsInEvadeMode())
            return;

        _hornBlown = true;

        // Everybody who is close enough to hear the horn comes from the side of the entrance
        for (uint32 i = urand(3, 8); i > 0; --i)
        {
            Position const pos = me->GetFirstCollisionPosition(frand(24.0f, 34.0f), Position::NormalizeOrientation(me->GetHomePosition().GetOrientation() - me->GetOrientation() + frand(-0.7f, 0.7f)));
            if (Creature* druid = me->SummonCreature(NPC_NORDRASSIL_DRUID, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                if (druid->IsAIEnabled())
                    druid->AI()->AttackStart(me);
        }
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

        for (ObjectGuid const& guid : _summons)
        {
            Creature* summon = ObjectAccessor::GetCreature(*me, guid);
            if (!summon || !summon->IsAlive())
                continue;

            if (summon->GetEntry() == NPC_GOLDRINN && summon->IsAIEnabled())
                summon->AI()->DoAction(ACTION_AZRALON_DEFEATED);
            else
                summon->DespawnOrUnsummon(10s);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        if (_hornBlown && !_goldrinnCalled && me->HealthBelowPct(51))
        {
            _goldrinnCalled = true;
            Talk(SAY_AZRALON_HALF_HEALTH);
            _events.ScheduleEvent(EVENT_AZRALON_CALL_GOLDRINN, 3s);
        }

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_AZRALON_EVIL_CLEAVE:
                    DoCastVictim(SPELL_AZRALON_EVIL_CLEAVE);
                    _events.Repeat(12s, 15s);
                    break;
                case EVENT_AZRALON_FIRE_NOVA:
                    DoCastSelf(SPELL_AZRALON_FIRE_NOVA);
                    _events.Repeat(14s, 18s);
                    break;
                case EVENT_AZRALON_CALL_GOLDRINN:
                    if (Creature* goldrinn = me->SummonCreature(NPC_GOLDRINN, me->GetFirstCollisionPosition(35.0f, Position::NormalizeOrientation(me->GetHomePosition().GetOrientation() - me->GetOrientation())), TEMPSUMMON_MANUAL_DESPAWN))
                        goldrinn->GetMotionMaster()->MoveJump(me->GetNearPosition(6.0f, me->GetRelativeAngle(goldrinn)), 24.0f, 12.0f, POINT_GOLDRINN_ARRIVE);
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
    EventMap _events;
    SummonList _summons;
    bool _hornBlown;
    bool _goldrinnCalled;
};

struct npc_mh_goldrinn : public ScriptedAI
{
    npc_mh_goldrinn(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        if (id == POINT_GOLDRINN_LEAVE)
            me->DespawnOrUnsummon();
        else if (id == POINT_GOLDRINN_ARRIVE)
        {
            Talk(SAY_GOLDRINN_ARRIVES);
            me->SetHomePosition(me->GetPosition());
            me->SetReactState(REACT_AGGRESSIVE);
            if (Creature* azralon = GetAzralon())
                AttackStart(azralon);
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_AZRALON_DEFEATED)
            return;

        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_GOLDRINN_VICTORY, 3s);
        _events.ScheduleEvent(EVENT_GOLDRINN_LEAVE, 8s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GOLDRINN_VICTORY:
                    Talk(SAY_GOLDRINN_VICTORY);
                    break;
                case EVENT_GOLDRINN_LEAVE:
                    me->GetMotionMaster()->MoveJump(me->GetFirstCollisionPosition(60.0f, 0.0f), 30.0f, 25.0f, POINT_GOLDRINN_LEAVE);
                    break;
                default:
                    break;
            }
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    Creature* GetAzralon() const
    {
        if (TempSummon* summon = me->ToTempSummon())
            if (Unit* summoner = summon->GetSummoner())
                return summoner->ToCreature();
        return nullptr;
    }

    EventMap _events;
};

/*######
## The Emerald Drake (quest 25608 - Slash and Burn)
######*/

enum SlashAndBurn
{
    QUEST_SLASH_AND_BURN            = 25608,

    NPC_TWILIGHT_STORMWAKER         = 40573,

    SPELL_EMERALD_DRAKE_FLIGHT      = 75639,
    SPELL_AERIAL_SWIPE_EFFECT       = 75669,
    SPELL_EMERALD_DRAKE_PARACHUTE   = 45472
};

struct npc_mh_emerald_drake : public ScriptedAI
{
    npc_mh_emerald_drake(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _secondsAlone(0) { }

    static constexpr uint32 MAX_SECONDS_ALONE = 10;
    static constexpr float SAFE_HEIGHT = 5.0f;
    // The enemies stand up to 1200 yards away
    static constexpr float MAX_DISTANCE = 1500.0f;

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->setActive(true);
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // The AI has to go on while the player flies the drake
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _secondsAlone = 0;
            DoCastSelf(SPELL_EMERALD_DRAKE_FLIGHT, true);
            return;
        }

        if (player->IsAlive() && player->GetPositionZ() > player->GetFloorZ() + SAFE_HEIGHT)
            player->CastSpell(player, SPELL_EMERALD_DRAKE_PARACHUTE, true);

        me->DespawnOrUnsummon(2s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Player* player = nullptr;
        if (Vehicle* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
                player = passenger->ToPlayer();

        if (!player)
        {
            if (++_secondsAlone >= MAX_SECONDS_ALONE)
                me->DespawnOrUnsummon();
            return;
        }

        // The drake serves the attack on the Gates of Sothann only
        QuestStatus status = player->GetQuestStatus(QUEST_SLASH_AND_BURN);
        if ((status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE) || me->GetExactDist(me->GetHomePosition()) > MAX_DISTANCE)
            player->ExitVehicle();
    }

private:
    uint32 _checkTimer;
    uint32 _secondsAlone;
};

class spell_mh_summon_emerald_flameweaver : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.Relocate(EmeraldFlameweaverSummonPos);
    }

    void Register()
    {
        OnDestinationTargetSelect.Register(&spell_mh_summon_emerald_flameweaver::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

Position const RagnarosSummonPos = { 4039.558f, -3061.701f, 972.6672f, 0.104719f };

class spell_mh_ragnaros : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        dest.Relocate(RagnarosSummonPos);
    }

    void Register()
    {
        OnDestinationTargetSelect.Register(&spell_mh_ragnaros::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

// 75668 - Aerial Swipe
class spell_mh_aerial_swipe : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_AERIAL_SWIPE_EFFECT });
    }

    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_TWILIGHT_STORMWAKER || !target->IsAlive())
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    // The drake strikes in flight, it does not have to sit down on the drake of the enemy
    void HandleSwipe(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        caster->CastSpell(target, SPELL_AERIAL_SWIPE_EFFECT, true);
        Unit::DealDamage(caster, target, target->GetHealth());
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_mh_aerial_swipe::CheckTarget);
        OnEffectHitTarget.Register(&spell_mh_aerial_swipe::HandleSwipe, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

class spell_mh_flamebreaker : public AuraScript
{
    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Unit* caster = GetTarget();
        if (Unit* target = ObjectAccessor::GetCreature(*caster, caster->GetChannelObjectGuid()))
            caster->CastSpell(target, GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_mh_flamebreaker::HandleTick, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

class spell_mh_weakening : public AuraScript
{
    void HandleTick(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (Unit* caster = GetCaster())
            GetTarget()->CastSpell(caster, GetSpellInfo()->Effects[EFFECT_0].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_mh_weakening::HandleTick, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

enum BaronGeddonInferno
{
    SPELL_INFERNO_TRIGGERED = 74817
};

class spell_mh_inferno : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_INFERNO_TRIGGERED });
    }

    void HandleTick(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        Unit* caster = GetTarget();
        uint8 ticks = aurEff->GetTickNumber();
        int32 basePoints = GetSpellInfo()->Effects[EFFECT_0].BasePoints;
        int32 bp = CalculatePct(basePoints, 50);
        bp += CalculatePct(bp, 10) * ticks;
        bp = std::min(bp, basePoints);

        caster->CastSpell(caster, SPELL_INFERNO_TRIGGERED, CastSpellExtraArgs(true).AddSpellBP0(bp));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_mh_inferno::HandleTick, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

class spell_mh_fandral_creator_aura : public AuraScript
{
    void HandleAuraRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* caster = GetCaster())
            if (Creature* fandral = caster->ToCreature())
                fandral->DespawnOrUnsummon();
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_mh_fandral_creator_aura::HandleAuraRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

class at_mh_hyjal_barrow_dens : public AreaTriggerScript
{
    public:
        at_mh_hyjal_barrow_dens() : AreaTriggerScript("at_mh_hyjal_barrow_dens") { }

        bool OnTrigger(Player* player, AreaTriggerEntry const* /*areaTrigger*/) override
        {
            if (player->GetQuestStatus(QUEST_THROUGH_THE_DREAM) == QUEST_STATUS_INCOMPLETE)
                player->CompleteQuest(QUEST_THROUGH_THE_DREAM);
            return true;
        }
};

enum HellsShells
{
    NPC_NEMESIS                     = 40340,

    SPELL_NEMESIS_ROAR              = 75580,

    FACTION_NEMESIS_DISTRACTED      = 35,

    EVENT_NEMESIS_ROAR              = 1,
    EVENT_NEMESIS_GET_ANGRY,

    POINT_NEMESIS_BAIT              = 1
};

// 40340 - Nemesis
struct npc_mh_nemesis : public ScriptedAI
{
    npc_mh_nemesis(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        SetDistracted(false);
    }

    void JustDied(Unit* /*killer*/) override
    {
        SetDistracted(false);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_baitGUID)
            ScriptedAI::EnterEvadeMode(why);
    }

    // The bait: he turns to it and lets the players come close, but not for long
    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        Creature* bait = ObjectAccessor::GetCreature(*me, guid);
        if (!bait || !me->IsAlive() || me->IsInEvadeMode() || _baitGUID)
            return;

        _baitGUID = guid;
        SetDistracted(true);

        // Not on along his way after he has reached it
        me->PauseMovement(12 * IN_MILLISECONDS, MOTION_SLOT_IDLE);
        float const angle = bait->GetAngle(me);
        me->GetMotionMaster()->MovePoint(POINT_NEMESIS_BAIT, bait->GetPositionX() + 4.0f * std::cos(angle), bait->GetPositionY() + 4.0f * std::sin(angle), bait->GetPositionZ());
        _events.ScheduleEvent(EVENT_NEMESIS_ROAR, 7s);
        _events.ScheduleEvent(EVENT_NEMESIS_GET_ANGRY, 11s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_NEMESIS_BAIT)
            if (Creature* bait = ObjectAccessor::GetCreature(*me, _baitGUID))
                me->SetFacingToObject(bait);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_NEMESIS_ROAR:
                    DoCastSelf(SPELL_NEMESIS_ROAR);
                    break;
                case EVENT_NEMESIS_GET_ANGRY:
                {
                    Player* player = nullptr;
                    if (Creature* bait = ObjectAccessor::GetCreature(*me, _baitGUID))
                    {
                        if (TempSummon* summon = bait->ToTempSummon())
                            if (Unit* summoner = summon->GetSummoner())
                                player = summoner->ToPlayer();
                        bait->DespawnOrUnsummon();
                    }

                    SetDistracted(false);
                    if (player && me->IsWithinDistInMap(player, 40.0f) && me->IsValidAttackTarget(player))
                        AttackStart(player);
                    break;
                }
                default:
                    break;
            }
        }

        if (_baitGUID || !UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void SetDistracted(bool distracted)
    {
        if (distracted)
        {
            me->SetReactState(REACT_PASSIVE);
            me->CombatStop(true);
            me->SetFaction(FACTION_NEMESIS_DISTRACTED);
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        }
        else
        {
            _events.Reset();
            _baitGUID.Clear();
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            me->SetFaction(me->GetCreatureTemplate()->faction);
            me->SetReactState(REACT_AGGRESSIVE);
        }
    }

    EventMap _events;
    ObjectGuid _baitGUID;
};

// 40500 - Heap of Core Hound Innards
struct npc_mh_heap_of_core_hound_innards : public NullCreatureAI
{
    npc_mh_heap_of_core_hound_innards(Creature* creature) : NullCreatureAI(creature), _checkTimer(500), _found(false) { }

    void UpdateAI(uint32 diff) override
    {
        if (_found)
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        if (Creature* nemesis = me->FindNearestCreature(NPC_NEMESIS, 30.0f))
        {
            _found = true;
            nemesis->AI()->SetGUID(me->GetGUID(), 0);
        }
    }

private:
    uint32 _checkTimer;
    bool _found;
};
}

void AddSC_mount_hyjal()
{
    using namespace MountHyjal;
    RegisterCreatureAI(npc_mh_aronus);
    RegisterCreatureAI(npc_mh_faerie_dragon);
    RegisterCreatureAI(npc_mh_twilight_inciter);
    RegisterCreatureAI(npc_mh_emerald_flameweaver);
    RegisterCreatureAI(npc_mh_raging_firestorm);
    RegisterCreatureAI(npc_mh_arch_druid_fandral_staghelm);
    RegisterCreatureAI(npc_mh_sethria);
    RegisterCreatureAI(npc_mh_twilight_fissure);
    RegisterCreatureAI(npc_mh_azralon);
    RegisterCreatureAI(npc_mh_goldrinn);
    RegisterCreatureAI(npc_mh_emerald_drake);
    RegisterSpellScript(spell_mh_summon_emerald_flameweaver);
    RegisterSpellScript(spell_mh_ragnaros);
    RegisterSpellScript(spell_mh_aerial_swipe);
    RegisterSpellScript(spell_mh_flamebreaker);
    RegisterSpellScript(spell_mh_weakening);
    RegisterSpellScript(spell_mh_inferno);
    RegisterSpellScript(spell_mh_fandral_creator_aura);
    new at_mh_hyjal_barrow_dens();
    RegisterCreatureAI(npc_mh_nemesis);
    RegisterCreatureAI(npc_mh_heap_of_core_hound_innards);
}
