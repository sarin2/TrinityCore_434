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
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::Ultraxion
{
enum Texts
{
    // Ultraxion
    SAY_INTRO_1                         = 0,
    SAY_INTRO_2                         = 1,
    SAY_AGGRO                           = 2,
    SAY_SLAY                            = 3,
    SAY_UNSTABLE                        = 4,
    SAY_TWILIGHT_ERUPTION               = 5,
    SAY_DEATH                           = 6,
    SAY_ANNOUNCE_HEROIC_WILL            = 7,
    SAY_ANNOUNCE_HOUR_OF_TWILIGHT       = 8,
    SAY_ANNOUNCE_MORE_UNSTABLE          = 9,
    SAY_ANNOUNCE_MAXIMUM_INSTABILITY    = 10,
    SAY_ANNOUNCE_TWILIGHT_ERUPTION      = 11,
    SAY_ANNOUNCE_SHIELD_DESTROYED       = 12,
    SAY_HOUR_OF_TWILIGHT                = 13,
    SAY_ANNOUNCE_TWILIGHT_REALM         = 14,

    // Thrall
    SAY_THRALL_LAST_DEFENDER            = 1,
    SAY_THRALL_ANNOUNCE_LAST_DEFENDER   = 2,

    // Alexstrasza, Ysera, Kalecgos and Nozdormu
    SAY_ASPECT_SUPPORT                  = 0,
    SAY_ASPECT_ANNOUNCE_SUPPORT         = 1,

    // Alexstrasza and Ysera
    SAY_ALEXSTRASZA_BRING_THEM_DOWN     = 5,
    SAY_YSERA_ULTRAXION_ARRIVES         = 2,

    // Deathwing
    SAY_DEATHWING_GOOD_TO_SEE_YOU       = 0,
    SAY_DEATHWING_PITIFUL_WHELPS        = 1,
    SAY_DEATHWING_EXPERIMENTS           = 2,
    SAY_DEATHWING_ULTIMATE_CREATION     = 3,
    SAY_DEATHWING_HOUR_OF_TWILIGHT      = 4
};

enum Spells
{
    // Ultraxion
    SPELL_INTRO_VISUAL                  = 109395,
    SPELL_INTRO_LIGHTNING_1             = 109397,
    SPELL_INTRO_LIGHTNING_2             = 109402,
    SPELL_INTRO_LIGHTNING_3             = 109403,
    SPELL_LIGHTNING_VISUAL              = 109405,
    SPELL_UNSTABLE_MONSTROSITY_1        = 106372,
    SPELL_UNSTABLE_MONSTROSITY_2        = 106376,
    SPELL_UNSTABLE_MONSTROSITY_3        = 106377,
    SPELL_UNSTABLE_MONSTROSITY_4        = 106378,
    SPELL_UNSTABLE_MONSTROSITY_5        = 106379,
    SPELL_UNSTABLE_MONSTROSITY_6        = 106380,
    SPELL_TWILIGHT_INSTABILITY          = 106375,
    SPELL_TWILIGHT_SHIFT_AREA           = 106369,
    SPELL_HEROIC_WILL_BUTTON            = 105554,
    SPELL_HOUR_OF_TWILIGHT              = 106371,
    SPELL_TWILIGHT_BURST                = 106415,
    SPELL_TWILIGHT_ERUPTION             = 106388,

    // Players
    SPELL_TWILIGHT_SHIFT                = 106368,
    SPELL_HEROIC_WILL                   = 106108,
    SPELL_HEROIC_WILL_ROOT              = 106175,
    SPELL_LOOMING_DARKNESS              = 106498,
    SPELL_FADING_LIGHT_TANK             = 105925,
    SPELL_FADING_LIGHT                  = 109075,
    SPELL_FADING_LIGHT_KILL             = 105926,
    SPELL_FADED_INTO_TWILIGHT           = 105927,

    // Thrall
    SPELL_LAST_DEFENDER_SCALE           = 106182,
    SPELL_LAST_DEFENDER_WARRIOR         = 106080,
    SPELL_LAST_DEFENDER_DRUID           = 106224,
    SPELL_LAST_DEFENDER_PALADIN         = 106226,
    SPELL_LAST_DEFENDER_DEATH_KNIGHT    = 106227,

    // Alexstrasza
    SPELL_GIFT_OF_LIFE_SUMMON           = 106042,
    SPELL_GIFT_OF_LIFE_CRYSTAL_1        = 106044,
    SPELL_GIFT_OF_LIFE_CRYSTAL_2        = 109340,
    SPELL_GIFT_OF_LIFE                  = 105896,

    // Ysera
    SPELL_ESSENCE_OF_DREAMS_SUMMON      = 106049,
    SPELL_ESSENCE_OF_DREAMS_CRYSTAL_1   = 106047,
    SPELL_ESSENCE_OF_DREAMS_CRYSTAL_2   = 109342,
    SPELL_ESSENCE_OF_DREAMS             = 105900,
    SPELL_ESSENCE_OF_DREAMS_HEAL        = 105996,

    // Kalecgos
    SPELL_SOURCE_OF_MAGIC_SUMMON        = 106050,
    SPELL_SOURCE_OF_MAGIC_CRYSTAL_1     = 106048,
    SPELL_SOURCE_OF_MAGIC_CRYSTAL_2     = 109346,
    SPELL_SOURCE_OF_MAGIC               = 105903,

    // Nozdormu
    SPELL_TIMELOOP                      = 105984,
    SPELL_TIMELOOP_HEAL                 = 105992,

    // Thrall and the Aspects, the beams into the Dragon Soul
    SPELL_WARDING_OF_TIME               = 108160,
    SPELL_WARDING_OF_EARTH              = 108161,
    SPELL_WARDING_OF_MAGIC              = 108162,
    SPELL_WARDING_OF_LIFE               = 108163,
    SPELL_WARDING_OF_DREAMS             = 108164,

    // Twilight Assaulter
    SPELL_TWILIGHT_FLAMES               = 105572,
    SPELL_TWILIGHT_BREATH               = 105858,
    SPELL_TWILIGHT_ESCAPE               = 109904,
    SPELL_TWILIGHT_SPAWN                = 109906
};

enum Events
{
    // Introduction
    EVENT_INTRO_1 = 1,
    EVENT_INTRO_APPEAR,
    EVENT_INTRO_TWILIGHT_SHIFT,
    EVENT_INTRO_LIGHTNING_1,
    EVENT_INTRO_2,
    EVENT_INTRO_LIGHTNING_2,
    EVENT_INTRO_LIGHTNING_3,
    EVENT_INTRO_ROAR,
    EVENT_INTRO_FINISHED,

    // Fight
    EVENT_CHECK_PLAYERS,
    EVENT_HOUR_OF_TWILIGHT,
    EVENT_MORE_UNSTABLE,
    EVENT_TWILIGHT_BURST,
    EVENT_TWILIGHT_ERUPTION,
    EVENT_THRALL,
    EVENT_LAST_DEFENDER,
    EVENT_ALEXSTRASZA,
    EVENT_GIFT_OF_LIFE,
    EVENT_YSERA,
    EVENT_ESSENCE_OF_DREAMS,
    EVENT_KALECGOS,
    EVENT_SOURCE_OF_MAGIC,
    EVENT_NOZDORMU,
    EVENT_TIMELOOP
};

enum TwilightAssaultEvents
{
    // Thrall
    EVENT_ASSAULTERS_ARRIVE = 1,
    EVENT_BRING_THEM_DOWN,
    EVENT_BEGIN_RITUAL,
    EVENT_SEND_ASSAULTER,
    EVENT_CHECK_DEFENDERS,
    EVENT_ASSAULT_ENDS,
    EVENT_CALL_ULTRAXION,
    EVENT_END_RITUAL,

    // Deathwing
    EVENT_DEATHWING_GOOD_TO_SEE_YOU,
    EVENT_DEATHWING_PITIFUL_WHELPS,
    EVENT_DEATHWING_EXPERIMENTS,
    EVENT_DEATHWING_ULTIMATE_CREATION,
    EVENT_DEATHWING_HOUR_OF_TWILIGHT,
    EVENT_DEATHWING_LEAVE,
    EVENT_DEATHWING_PATROL,
    EVENT_DEATHWING_BREATHE_FIRE,
    EVENT_DEATHWING_FLY_ON,

    // Twilight Assaulter
    EVENT_LAND,
    EVENT_TWILIGHT_BREATH
};

enum Actions
{
    // The Hour of Twilight did not hit enough players
    ACTION_SHIELD_DESTROYED = 1
};

enum Data
{
    // SetGUID, the player who has been hit
    DATA_HIT_BY_HOUR_OF_TWILIGHT = 1,

    // GetData, milliseconds until Deathwing begins to speak
    DATA_SPEECH_DELAY
};

enum MovePoints
{
    POINT_WYRMREST_SUMMIT = 1
};

enum TwilightAssaultActions
{
    ACTION_FLY_IN_CIRCLES = 1,
    ACTION_ATTACK_SUMMIT,
    ACTION_ESCAPE,
    ACTION_RETURN_TO_SUMMIT
};

enum TwilightAssaultMovePoints
{
    // Deathwing
    POINT_DEATHWING_STOP = 1,
    POINT_DEATHWING_SUMMIT,
    POINT_DEATHWING_GONE,

    // Twilight Assaulter
    POINT_FLAMES,
    POINT_LANDED
};

enum Gossips
{
    GOSSIP_MENU_THRALL              = 13322,
    GOSSIP_OPTION_BEGIN_RITUAL      = 0,
    GOSSIP_OPTION_CONTINUE_RITUAL   = 1,

    GOSSIP_MENU_KALECGOS            = 13373,
    GOSSIP_OPTION_FOCUSING_IRIS     = 0
};

static constexpr std::array<uint32, 6> const UnstableMonstrositySpells =
{
    SPELL_UNSTABLE_MONSTROSITY_1,
    SPELL_UNSTABLE_MONSTROSITY_2,
    SPELL_UNSTABLE_MONSTROSITY_3,
    SPELL_UNSTABLE_MONSTROSITY_4,
    SPELL_UNSTABLE_MONSTROSITY_5,
    SPELL_UNSTABLE_MONSTROSITY_6
};

static constexpr std::array<uint32, 3> const AspectGifts = { SPELL_GIFT_OF_LIFE, SPELL_ESSENCE_OF_DREAMS, SPELL_SOURCE_OF_MAGIC };

Position const UltraxionSummonPosition      = { -1564.f, -2369.f, 250.083f, 3.28122f };
Position const UltraxionFightPosition       = { -1699.47f, -2388.03f, 355.77f, 3.12264f };
Position const LesserCacheSummonPosition    = { -1753.f, -2373.f, 340.84f, 4.f };

// The crystals appear behind the raid which faces Ultraxion
Position const GiftOfLifePosition           = { -1788.9f, -2375.1f, 341.44f };
Position const EssenceOfDreamsPosition      = { -1785.2f, -2411.1f, 341.44f };
Position const SourceOfMagicPosition        = { -1773.3f, -2393.5f, 341.44f };

struct DeathwingStop
{
    Position Place;
    Milliseconds Duration; // He passes places without a duration
};

// He flies around in the north of the temple while the Aspects speak to the raid and in the west of it afterwards
static DeathwingStop const DeathwingRoute[] =
{
    { { -1345.f, -2200.f, 340.f, 4.9f }, 0ms           },
    { { -1370.f, -2315.f, 372.f, 3.4f }, 8s            },
    { { -1458.f, -2392.f, 393.f, 3.2f }, 8s + 500ms    },
    { { -1492.f, -2250.f, 391.f, 1.9f }, 0ms           },
    { { -1640.f, -2255.f, 385.f, 3.6f }, 4s            },
    { { -1845.f, -2155.f, 389.f, 2.9f }, 5s            },
    { { -1800.f, -2160.f, 376.f, 5.5f }, 0ms           },
    { { -1705.f, -2190.f, 387.f, 4.36f }, 5s           }
};
static constexpr size_t const DeathwingPatrolStart      = 5;
static constexpr Milliseconds const DeathwingFireTime   = 2s + 500ms; // before he flies on

// He hovers in the north of the platform while he talks and leaves to the west. The approach keeps him away from the raid and from the drakes
Position const DeathwingSummitPosition      = { -1655.f, -2385.f, 359.5f, 3.14159f };
Position const DeathwingSummitApproach      = { -1650.f, -2230.f, 372.f, 5.2f };
static constexpr float const DeathwingApproachDistance = 40.f; // he does not need the approach when he is closer to it
Position const DeathwingLeavePath[]         =
{
    { -1650.f, -2200.f, 362.f, 1.5708f },
    { -1680.f, -1850.f, 380.f, 1.5708f }
};
static constexpr Milliseconds const DeathwingSpeechLead = 2s; // before he reaches the platform
static constexpr float const DeathwingFlightSpeed   = 28.f;
static constexpr float const DeathwingReturnSpeed   = 32.f;
static constexpr float const DeathwingTurnRadius    = 25.f;
static constexpr float const DeathwingFlightStep    = 10.f;

// Attack of the twilight drakes
static constexpr uint8 const AssaulterCount         = 15;
static constexpr uint8 const MaxAttackingAssaulters = 3;
static constexpr uint8 const LastAssaulters         = 2; // Deathwing comes back at this time
Position const FirstAssaulterPosition       = { -1539.f, -2271.f, 362.f, 3.6f };
Position const LastAssaulterPosition        = { -1535.f, -2400.f, 345.f, 3.11f };
static constexpr float const AssaulterTurnRadius     = 20.f;
static constexpr float const AssaulterFlightStep     = 8.f;
static constexpr float const AssaulterFlightSpeed    = 30.f;
static constexpr float const FlamesStartDistance    = 40.f;
static constexpr float const FlamesEndDistance      = 15.f;
static constexpr float const FlamesFlightHeight     = 12.f;
static constexpr float const FlamesSpeed            = 5.f;
static constexpr std::array<uint32, 4> const AssaulterEntries = { NPC_TWILIGHT_ASSAULTER_1, NPC_TWILIGHT_ASSAULTER_2, NPC_TWILIGHT_ASSAULTER_3, NPC_TWILIGHT_ASSAULTER_4 };

static constexpr std::pair<uint32, uint32> const RitualSpells[] =
{
    { DATA_THRALL_WYRMREST_SUMMIT,      SPELL_WARDING_OF_EARTH  },
    { DATA_ALEXSTRASZA_WYRMREST_SUMMIT, SPELL_WARDING_OF_LIFE   },
    { DATA_YSERA_WYRMREST_SUMMIT,       SPELL_WARDING_OF_DREAMS },
    { DATA_NOZDORMU_WYRMREST_SUMMIT,    SPELL_WARDING_OF_TIME   },
    { DATA_KALECGOS_WYRMREST_SUMMIT,    SPELL_WARDING_OF_MAGIC  }
};

// The Dragon Soul rises when the Aspects begin their ritual
static constexpr float const DragonSoulRitualHeight = 3.7f;
static constexpr float const DragonSoulRitualSpeed  = 0.4f;

// Players who take part in the fight are on the summit, the base of the temple is 300 yards below
static constexpr float const SummitRange    = 150.f;
static constexpr float const FlightSpeed    = 20.f;

static constexpr uint32 const InvisibleDisplayId = 11686;

static bool IsInTwilightRealm(WorldObject* target)
{
    Player* player = target->ToPlayer();
    return player && player->HasAura(SPELL_TWILIGHT_SHIFT);
}

static bool IsHealer(Player const* player)
{
    switch (player->GetPrimaryTalentTree(player->GetActiveSpec()))
    {
        case TALENT_TREE_PALADIN_HOLY:
        case TALENT_TREE_PRIEST_DISCIPLINE:
        case TALENT_TREE_PRIEST_HOLY:
        case TALENT_TREE_SHAMAN_RESTORATION:
        case TALENT_TREE_DRUID_RESTORATION:
            return true;
        default:
            return false;
    }
}

// Returns the point which is reached by a turn to the new orientation, side is 1 for a turn to the left and -1 for a turn to the right
static Position GetTurnPoint(Position const& start, float side, float radius, float orientation)
{
    return { start.GetPositionX() + side * radius * (std::sin(orientation) - std::sin(start.GetOrientation())),
        start.GetPositionY() + side * radius * (std::cos(start.GetOrientation()) - std::cos(orientation)), start.GetPositionZ(), orientation };
}

// Adds the shortest way with two turns and a straight line in between, so that a large flying creature never turns on the spot
static void AddFlight(std::vector<Position>& path, Position const& from, Position const& to, float radius, float step)
{
    Position const start(from.GetPositionX() + step * std::cos(from.GetOrientation()), from.GetPositionY() + step * std::sin(from.GetOrientation()), from.GetPositionZ(), from.GetOrientation());
    Position const end(to.GetPositionX() - step * std::cos(to.GetOrientation()), to.GetPositionY() - step * std::sin(to.GetOrientation()), to.GetPositionZ(), to.GetOrientation());

    auto getTurn = [](float side, float orientation, float newOrientation)
    {
        float const turn = Position::NormalizeOrientation(side * (newOrientation - orientation));
        return turn > float(2 * M_PI) - 0.01f ? 0.f : turn;
    };

    float length = std::numeric_limits<float>::max();
    float startSide = 0.f, endSide = 0.f, startLength = 0.f, straightLength = 0.f, orientation = 0.f;
    for (float side : { 1.f, -1.f })
    {
        for (float otherSide : { 1.f, -1.f })
        {
            // The line touches the circles of both turns
            float const x = end.GetPositionX() - otherSide * radius * std::sin(end.GetOrientation()) - start.GetPositionX() + side * radius * std::sin(start.GetOrientation());
            float const y = end.GetPositionY() + otherSide * radius * std::cos(end.GetOrientation()) - start.GetPositionY() - side * radius * std::cos(start.GetOrientation());
            float const distance = std::hypot(x, y);
            float const offset = (side - otherSide) * radius;
            if (distance <= std::fabs(offset))
                continue;

            float const direction = std::atan2(y, x) + std::asin(offset / distance);
            float const firstTurn = radius * getTurn(side, start.GetOrientation(), direction);
            float const straight = std::sqrt(distance * distance - offset * offset);
            float const total = firstTurn + straight + radius * getTurn(otherSide, direction, end.GetOrientation());
            if (total >= length)
                continue;

            length = total;
            startSide = side;
            endSide = otherSide;
            startLength = firstTurn;
            straightLength = straight;
            orientation = direction;
        }
    }

    if (startSide != 0.f)
    {
        Position const straightStart = GetTurnPoint(start, startSide, radius, orientation);
        uint32 const steps = std::max(1, int32(std::ceil(length / step)));
        for (uint32 i = 0; i <= steps; ++i)
        {
            float const covered = length * i / steps;
            Position position;
            if (covered < startLength)
                position = GetTurnPoint(start, startSide, radius, start.GetOrientation() + startSide * covered / radius);
            else if (covered < startLength + straightLength)
                position.Relocate(straightStart.GetPositionX() + (covered - startLength) * std::cos(orientation), straightStart.GetPositionY() + (covered - startLength) * std::sin(orientation));
            else
                position = GetTurnPoint(end, endSide, radius, end.GetOrientation() - endSide * (length - covered) / radius);

            position.m_positionZ = from.GetPositionZ() + (to.GetPositionZ() - from.GetPositionZ()) * i / steps;
            path.push_back(position);
        }
    }

    path.push_back(to);
}

// Returns the version of Last Defender of Azeroth which fits the player, zero for everybody who is not a tank
static uint32 GetLastDefenderSpell(Player const* player)
{
    switch (player->GetPrimaryTalentTree(player->GetActiveSpec()))
    {
        case TALENT_TREE_WARRIOR_PROTECTION:
            return SPELL_LAST_DEFENDER_WARRIOR;
        case TALENT_TREE_PALADIN_PROTECTION:
            return SPELL_LAST_DEFENDER_PALADIN;
        case TALENT_TREE_DEATH_KNIGHT_BLOOD:
            return SPELL_LAST_DEFENDER_DEATH_KNIGHT;
        case TALENT_TREE_DRUID_FERAL_COMBAT:
            return player->GetShapeshiftForm() == FORM_BEAR ? SPELL_LAST_DEFENDER_DRUID : 0;
        default:
            return 0;
    }
}

struct boss_ultraxion : public BossAI
{
    boss_ultraxion(Creature* creature) : BossAI(creature, DATA_ULTRAXION), _instability(0)
    {
        SetCombatMovement(false);
    }

    void InitializeAI() override
    {
        BossAI::InitializeAI();

        // He is far away from the raid when he is summoned
        me->setActive(true);

        // His voice is heard before he can be seen, players must know him already at this time
        me->SetDisplayId(InvisibleDisplayId);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        me->SetSessile(false);
        me->SetDisableGravity(true);
    }

    void JustAppeared() override
    {
        // He comes with every attempt and can be attacked when he has reached the temple
        _introEvents.ScheduleEvent(EVENT_INTRO_1, 6s);
        _introEvents.ScheduleEvent(EVENT_INTRO_APPEAR, 9s);
        _introEvents.ScheduleEvent(EVENT_INTRO_TWILIGHT_SHIFT, 12s + 700ms);
        _introEvents.ScheduleEvent(EVENT_INTRO_LIGHTNING_1, 13s);
        _introEvents.ScheduleEvent(EVENT_INTRO_2, 17s + 900ms);
        _introEvents.ScheduleEvent(EVENT_INTRO_LIGHTNING_2, 19s);
        _introEvents.ScheduleEvent(EVENT_INTRO_LIGHTNING_3, 23s);
        _introEvents.ScheduleEvent(EVENT_INTRO_LIGHTNING_3, 27s);
        _introEvents.ScheduleEvent(EVENT_INTRO_ROAR, 28s + 800ms);
        _introEvents.ScheduleEvent(EVENT_INTRO_FINISHED, 35s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_WYRMREST_SUMMIT)
            return;

        me->SetSessile(true);
        me->SetFacingTo(UltraxionFightPosition.GetOrientation());
        me->SetHomePosition(UltraxionFightPosition);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_ULTRAXION) != IN_PROGRESS)
            return;

        Talk(SAY_AGGRO);
        Talk(SAY_ANNOUNCE_HEROIC_WILL);
        _hourOfTwilightHits.clear();
        instance->DoUpdateWorldState(WORLD_STATE_ID_MINUTES_TO_MIDNIGHT, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        DoZoneInCombat();

        _instability = 0;
        DoCastSelf(UnstableMonstrositySpells[_instability], true);
        DoCastAOE(SPELL_TWILIGHT_SHIFT_AREA, true);
        DoCastAOE(SPELL_HEROIC_WILL_BUTTON, true);

        events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
        events.ScheduleEvent(EVENT_TWILIGHT_BURST, 5s);
        events.ScheduleEvent(EVENT_THRALL, 6s);
        events.ScheduleEvent(EVENT_HOUR_OF_TWILIGHT, 45s + 500ms);
        events.ScheduleEvent(EVENT_MORE_UNSTABLE, 1min);
        events.ScheduleEvent(EVENT_ALEXSTRASZA, 76s);
        events.ScheduleEvent(EVENT_YSERA, 151s);
        events.ScheduleEvent(EVENT_KALECGOS, 211s);
        events.ScheduleEvent(EVENT_NOZDORMU, 286s);
        events.ScheduleEvent(EVENT_TWILIGHT_ERUPTION, 6min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        CleanUp();
        summons.DespawnAll();
        _EnterEvadeMode();
        instance->SetBossState(DATA_ULTRAXION, FAIL);
        me->DespawnOrUnsummon();
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        Talk(SAY_DEATH);

        // He drops out of sight, rooted creatures do not fall
        me->SetSessile(false);
        me->GetMotionMaster()->MoveFall();
        me->DespawnOrUnsummon(10s);

        SummonCache();
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_HIT_BY_HOUR_OF_TWILIGHT && ++_hourOfTwilightHits[guid] >= 2)
            instance->DoUpdateWorldState(WORLD_STATE_ID_MINUTES_TO_MIDNIGHT, 1);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_SHIELD_DESTROYED || !me->IsEngaged())
            return;

        Talk(SAY_ANNOUNCE_SHIELD_DESTROYED);
        events.RescheduleEvent(EVENT_TWILIGHT_ERUPTION, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_introEvents.Empty())
        {
            _introEvents.Update(diff);
            while (uint32 eventId = _introEvents.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_INTRO_1:
                        Talk(SAY_INTRO_1);
                        break;
                    case EVENT_INTRO_APPEAR:
                        me->RestoreDisplayId();
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                        break;
                    case EVENT_INTRO_TWILIGHT_SHIFT:
                        Talk(SAY_ANNOUNCE_TWILIGHT_REALM);
                        DoCastAOE(SPELL_TWILIGHT_SHIFT_AREA, true);
                        break;
                    case EVENT_INTRO_LIGHTNING_1:
                        DoCastSelf(SPELL_INTRO_LIGHTNING_1, true);
                        break;
                    case EVENT_INTRO_2:
                        Talk(SAY_INTRO_2);
                        DoCastAOE(SPELL_HEROIC_WILL_BUTTON, true);
                        me->GetMotionMaster()->MovePoint(POINT_WYRMREST_SUMMIT, UltraxionFightPosition, false, FlightSpeed);
                        break;
                    case EVENT_INTRO_LIGHTNING_2:
                        DoCastSelf(SPELL_INTRO_LIGHTNING_2, true);
                        break;
                    case EVENT_INTRO_LIGHTNING_3:
                        DoCastSelf(SPELL_INTRO_LIGHTNING_3, true);
                        break;
                    case EVENT_INTRO_ROAR:
                        DoCastSelf(SPELL_INTRO_VISUAL);
                        break;
                    case EVENT_INTRO_FINISHED:
                        // He waits for the first attack of the raid
                        DoCastAOE(SPELL_TWILIGHT_SHIFT_AREA, true);
                        me->SetImmuneToAll(false);
                        me->SetReactState(REACT_DEFENSIVE);
                        break;
                    default:
                        break;
                }
            }
        }

        BossAI::UpdateAI(diff);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CHECK_PLAYERS:
                // Heroic Will ended or the player has been resurrected
                DoOnPlayers([this](Player* player)
                {
                    if (!player->HasAura(SPELL_TWILIGHT_SHIFT) && !player->HasAura(SPELL_HEROIC_WILL))
                        player->CastSpell(player, SPELL_TWILIGHT_SHIFT, true);
                    // Players who have joined the fight late
                    if (!player->HasAura(SPELL_HEROIC_WILL_BUTTON))
                        me->AddAura(SPELL_HEROIC_WILL_BUTTON, player);
                });
                events.Repeat(500ms);
                break;
            case EVENT_HOUR_OF_TWILIGHT:
                Talk(SAY_HOUR_OF_TWILIGHT);
                Talk(SAY_ANNOUNCE_HOUR_OF_TWILIGHT);
                DoCastSelf(SPELL_HOUR_OF_TWILIGHT);
                events.Repeat(45s + 500ms);
                break;
            case EVENT_MORE_UNSTABLE:
                me->RemoveAurasDueToSpell(UnstableMonstrositySpells[_instability]);
                ++_instability;
                DoCastSelf(UnstableMonstrositySpells[_instability], true);
                Talk(SAY_UNSTABLE);
                if (_instability + 1u < UnstableMonstrositySpells.size())
                {
                    Talk(SAY_ANNOUNCE_MORE_UNSTABLE);
                    events.Repeat(1min);
                }
                else
                    Talk(SAY_ANNOUNCE_MAXIMUM_INSTABILITY);
                break;
            case EVENT_TWILIGHT_BURST:
            {
                bool inReach = false;
                DoOnPlayers([&](Player* player) { inReach = inReach || me->IsWithinMeleeRange(player); });
                if (!inReach)
                    DoCastAOE(SPELL_TWILIGHT_BURST);
                events.Repeat(2s);
                break;
            }
            case EVENT_TWILIGHT_ERUPTION:
                Talk(SAY_TWILIGHT_ERUPTION);
                Talk(SAY_ANNOUNCE_TWILIGHT_ERUPTION);
                me->InterruptNonMeleeSpells(true);
                DoCastAOE(SPELL_TWILIGHT_ERUPTION);
                events.Repeat(10s);
                break;
            case EVENT_THRALL:
                if (Creature* thrall = instance->GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
                    thrall->AI()->Talk(SAY_THRALL_LAST_DEFENDER);
                events.ScheduleEvent(EVENT_LAST_DEFENDER, 3s);
                break;
            case EVENT_LAST_DEFENDER:
                if (Creature* thrall = instance->GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
                {
                    thrall->AI()->Talk(SAY_THRALL_ANNOUNCE_LAST_DEFENDER);
                    DoOnPlayers([thrall](Player* player)
                    {
                        if (uint32 spellId = GetLastDefenderSpell(player))
                        {
                            thrall->AddAura(spellId, player);
                            thrall->AddAura(SPELL_LAST_DEFENDER_SCALE, player);
                        }
                    });
                }
                break;
            case EVENT_ALEXSTRASZA:
                CallAspect(DATA_ALEXSTRASZA_WYRMREST_SUMMIT, EVENT_GIFT_OF_LIFE);
                break;
            case EVENT_GIFT_OF_LIFE:
                ReceiveGift(DATA_ALEXSTRASZA_WYRMREST_SUMMIT, SPELL_GIFT_OF_LIFE_SUMMON);
                break;
            case EVENT_YSERA:
                CallAspect(DATA_YSERA_WYRMREST_SUMMIT, EVENT_ESSENCE_OF_DREAMS);
                break;
            case EVENT_ESSENCE_OF_DREAMS:
                ReceiveGift(DATA_YSERA_WYRMREST_SUMMIT, SPELL_ESSENCE_OF_DREAMS_SUMMON);
                break;
            case EVENT_KALECGOS:
                CallAspect(DATA_KALECGOS_WYRMREST_SUMMIT, EVENT_SOURCE_OF_MAGIC);
                break;
            case EVENT_SOURCE_OF_MAGIC:
                ReceiveGift(DATA_KALECGOS_WYRMREST_SUMMIT, SPELL_SOURCE_OF_MAGIC_SUMMON);
                break;
            case EVENT_NOZDORMU:
                CallAspect(DATA_NOZDORMU_WYRMREST_SUMMIT, EVENT_TIMELOOP);
                break;
            case EVENT_TIMELOOP:
                ReceiveGift(DATA_NOZDORMU_WYRMREST_SUMMIT, SPELL_TIMELOOP);
                break;
            default:
                break;
        }
    }

private:
    template<class T>
    void DoOnPlayers(T&& worker) const
    {
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDist(player, SummitRange))
                worker(player);
        });
    }

    void CallAspect(uint32 aspectData, uint32 giftEvent)
    {
        if (Creature* aspect = instance->GetCreature(aspectData))
            aspect->AI()->Talk(SAY_ASPECT_SUPPORT);
        events.ScheduleEvent(giftEvent, 3s);
    }

    void ReceiveGift(uint32 aspectData, uint32 spellId)
    {
        if (Creature* aspect = instance->GetCreature(aspectData))
        {
            aspect->AI()->Talk(SAY_ASPECT_ANNOUNCE_SUPPORT);
            aspect->CastSpell(aspect, spellId, true);
        }
    }

    void CleanUp()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        for (uint32 spellId : { SPELL_TWILIGHT_SHIFT, SPELL_HEROIC_WILL, SPELL_HEROIC_WILL_ROOT, SPELL_HEROIC_WILL_BUTTON, SPELL_LOOMING_DARKNESS, SPELL_FADING_LIGHT_TANK, SPELL_FADING_LIGHT, SPELL_FADED_INTO_TWILIGHT,
            SPELL_LAST_DEFENDER_SCALE, SPELL_LAST_DEFENDER_WARRIOR, SPELL_LAST_DEFENDER_DRUID, SPELL_LAST_DEFENDER_PALADIN, SPELL_LAST_DEFENDER_DEATH_KNIGHT,
            SPELL_GIFT_OF_LIFE, SPELL_ESSENCE_OF_DREAMS, SPELL_SOURCE_OF_MAGIC, SPELL_TIMELOOP })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(spellId, me));

        std::list<GameObject*> gifts;
        for (uint32 entry : { GO_GIFT_OF_LIFE, GO_ESSENCE_OF_DREAMS, GO_SOURCE_OF_MAGIC })
            me->GetGameObjectListWithEntryInGrid(gifts, entry, SummitRange);
        for (GameObject* gift : gifts)
            gift->Delete();
    }

    // His remains are out of reach, the reward appears on the summit
    void SummonCache()
    {
        uint32 cacheId = 0;
        switch (me->GetMap()->GetDifficulty())
        {
            case RAID_DIFFICULTY_10MAN_NORMAL:
                cacheId = GO_LESSER_CACHE_10_NORMAL;
                break;
            case RAID_DIFFICULTY_25MAN_NORMAL:
                cacheId = GO_LESSER_CACHE_25_NORMAL;
                break;
            case RAID_DIFFICULTY_10MAN_HEROIC:
                cacheId = GO_LESSER_CACHE_10_HEROIC;
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                cacheId = GO_LESSER_CACHE_25_HEROIC;
                break;
            default:
                return;
        }

        me->SummonGameObject(cacheId, LesserCacheSummonPosition, QuaternionData::fromEulerAnglesZYX(LesserCacheSummonPosition.GetOrientation(), 0.f, 0.f), WEEK, GO_SUMMON_TIMED_DESPAWN);
    }

    EventMap _introEvents;
    uint8 _instability;
    std::map<ObjectGuid, uint32> _hourOfTwilightHits;
};

// 56667 - Thrall
struct npc_dragon_soul_thrall_summit : public ScriptedAI
{
    npc_dragon_soul_thrall_summit(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _assaulters(creature), _isBusy(false) { }

    void JustAppeared() override
    {
        UpdateAvailability();
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type != DATA_BOSS_STATE_CHANGED && type != DATA_RITUAL_SPEECH)
            return;

        if (type == DATA_BOSS_STATE_CHANGED && value == DATA_ULTRAXION)
        {
            switch (_instance->GetBossState(DATA_ULTRAXION))
            {
                case FAIL:
                    SetRitualActive(false);
                    break;
                case DONE:
                    _events.ScheduleEvent(EVENT_END_RITUAL, 23s);
                    break;
                default:
                    break;
            }
        }

        UpdateAvailability();
    }

    bool GossipHello(Player* player) override
    {
        InitGossipMenuFor(player, GOSSIP_MENU_THRALL);
        if (CanStartEvent())
            AddGossipItemFor(player, GOSSIP_MENU_THRALL, _instance->GetData(DATA_TWILIGHT_ASSAULT) == DONE ? GOSSIP_OPTION_CONTINUE_RITUAL : GOSSIP_OPTION_BEGIN_RITUAL, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_THRALL, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (!CanStartEvent())
            return true;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        if (_instance->GetData(DATA_TWILIGHT_ASSAULT) == DONE)
        {
            // The drakes have already been defeated in an earlier attempt
            SetRitualActive(true);
            CallUltraxion();
            return true;
        }

        _isBusy = true;
        _instance->SetData(DATA_TWILIGHT_ASSAULT, IN_PROGRESS);
        _events.ScheduleEvent(EVENT_ASSAULTERS_ARRIVE, 1s);
        _events.ScheduleEvent(EVENT_CHECK_DEFENDERS, 5s);
        Milliseconds const speechDelay = GetSpeechDelay();
        _events.ScheduleEvent(EVENT_BRING_THEM_DOWN, speechDelay + 27s + 500ms);
        _events.ScheduleEvent(EVENT_BEGIN_RITUAL, speechDelay + 33s);
        _events.ScheduleEvent(EVENT_SEND_ASSAULTER, speechDelay + 36s);
        // Drakes which are still alive at this time flee
        _events.ScheduleEvent(EVENT_ASSAULT_ENDS, speechDelay + 253s);
        return true;
    }

    void JustSummoned(Creature* summon) override
    {
        _assaulters.Summon(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _assaulters.Despawn(summon);
        _attackers.erase(summon->GetGUID());
        if (!_isBusy)
            return;

        if (_assaulters.empty())
            FinishAssault();
        else if (_assaulters.size() == LastAssaulters)
            if (Creature* deathwing = _instance->GetCreature(DATA_DEATHWING_WYRMREST))
                deathwing->AI()->DoAction(ACTION_RETURN_TO_SUMMIT);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ASSAULTERS_ARRIVE:
                    // They attack in this order. The first and the last one wait behind Deathwing, the others leave the north of the platform to him
                    SummonAssaulter(FirstAssaulterPosition, false);
                    for (uint8 i = 0; i < AssaulterCount - 2; ++i)
                    {
                        bool const isCircling = i % 3 == 0;
                        float const angle = float(M_PI) * (0.22f + 1.56f * i / (AssaulterCount - 3));
                        float const distance = frand(80.f, 95.f);
                        SummonAssaulter({ SummitCenterPosition.GetPositionX() + distance * std::cos(angle), SummitCenterPosition.GetPositionY() + distance * std::sin(angle),
                            SummitCenterPosition.GetPositionZ() + frand(10.f, 40.f), angle + float(isCircling ? M_PI_2 : M_PI) }, isCircling);
                    }
                    SummonAssaulter(LastAssaulterPosition, false);
                    break;
                case EVENT_BRING_THEM_DOWN:
                    if (Creature* alexstrasza = _instance->GetCreature(DATA_ALEXSTRASZA_WYRMREST_SUMMIT))
                        alexstrasza->AI()->Talk(SAY_ALEXSTRASZA_BRING_THEM_DOWN);
                    break;
                case EVENT_BEGIN_RITUAL:
                    SetRitualActive(true);
                    break;
                case EVENT_SEND_ASSAULTER:
                    _events.Repeat(SendAssaulter() ? 8s : 1s);
                    break;
                case EVENT_CHECK_DEFENDERS:
                    if (HasDefenders())
                        _events.Repeat(2s);
                    else
                        FailAssault();
                    break;
                case EVENT_ASSAULT_ENDS:
                    DismissAssaulters();
                    FinishAssault();
                    break;
                case EVENT_CALL_ULTRAXION:
                    _isBusy = false;
                    CallUltraxion();
                    break;
                case EVENT_END_RITUAL:
                    SetRitualActive(false);
                    break;
                default:
                    break;
            }
        }
    }

private:
    bool CanStartEvent() const
    {
        return !_isBusy && _instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE && _instance->GetData(DATA_RITUAL_SPEECH) == DONE && _instance->GetBossState(DATA_ULTRAXION) != DONE
            && !_instance->GetCreature(DATA_ULTRAXION) && !_instance->IsEncounterInProgress();
    }

    void UpdateAvailability()
    {
        if (!_isBusy && _instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE && _instance->GetData(DATA_RITUAL_SPEECH) == DONE
            && _instance->GetBossState(DATA_ULTRAXION) != DONE && _instance->GetBossState(DATA_ULTRAXION) != IN_PROGRESS)
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        else
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    void CallUltraxion()
    {
        if (Creature* ysera = _instance->GetCreature(DATA_YSERA_WYRMREST_SUMMIT))
            ysera->AI()->Talk(SAY_YSERA_ULTRAXION_ARRIVES);
        me->GetMap()->SummonCreature(BOSS_ULTRAXION, UltraxionSummonPosition);
    }

    // Deathwing is on his way to the platform, the event goes on with his words
    Milliseconds GetSpeechDelay() const
    {
        Creature* deathwing = _instance->GetCreature(DATA_DEATHWING_WYRMREST);
        return Milliseconds(deathwing ? deathwing->AI()->GetData(DATA_SPEECH_DELAY) : 0);
    }

    void SummonAssaulter(Position const& position, bool isCircling)
    {
        if (Creature* assaulter = me->SummonCreature(Trinity::Containers::SelectRandomContainerElement(AssaulterEntries), position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10s))
            if (isCircling)
                assaulter->AI()->DoAction(ACTION_FLY_IN_CIRCLES);
    }

    // Returns false when there are enough drakes on the platform
    bool SendAssaulter()
    {
        if (_attackers.size() >= MaxAttackingAssaulters)
            return false;

        for (ObjectGuid const& guid : _assaulters)
        {
            if (_attackers.count(guid))
                continue;

            if (Creature* assaulter = ObjectAccessor::GetCreature(*me, guid))
            {
                _attackers.insert(guid);
                assaulter->AI()->DoAction(ACTION_ATTACK_SUMMIT);
                return true;
            }
        }
        return false;
    }

    bool HasDefenders() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDist(player, SummitRange))
                    return true;

        return false;
    }

    void DismissAssaulters()
    {
        for (ObjectGuid const& guid : _assaulters)
            if (Creature* assaulter = ObjectAccessor::GetCreature(*me, guid))
                assaulter->AI()->DoAction(ACTION_ESCAPE);
        _assaulters.clear();
        _attackers.clear();
    }

    void FinishAssault()
    {
        _events.Reset();
        _instance->SetData(DATA_TWILIGHT_ASSAULT, DONE);
        _events.ScheduleEvent(EVENT_CALL_ULTRAXION, GetSpeechDelay() + 39s + 500ms);
    }

    void FailAssault()
    {
        _events.Reset();
        _isBusy = false;
        SetRitualActive(false);
        DismissAssaulters();
        _instance->SetData(DATA_TWILIGHT_ASSAULT, NOT_STARTED);
        UpdateAvailability();
    }

    void SetRitualActive(bool active)
    {
        for (std::pair<uint32, uint32> const& ritual : RitualSpells)
        {
            Creature* creature = _instance->GetCreature(ritual.first);
            if (!creature)
                continue;

            if (active)
                creature->CastSpell(creature, ritual.second);
            else
            {
                creature->InterruptNonMeleeSpells(true);
                creature->RemoveAurasDueToSpell(ritual.second);
            }
        }

        if (Creature* dragonSoul = _instance->GetCreature(DATA_THE_DRAGON_SOUL))
            MoveDragonSoul(dragonSoul, dragonSoul->GetHomePosition().GetPositionZ() + (active ? DragonSoulRitualHeight : 0.f));
    }

    static void MoveDragonSoul(Creature* dragonSoul, float height)
    {
        if (G3D::fuzzyEq(dragonSoul->GetPositionZ(), height))
            return;

        Movement::MoveSplineInit init(dragonSoul);
        init.MoveTo(dragonSoul->GetPositionX(), dragonSoul->GetPositionY(), height, false);
        init.SetFly();
        init.SetOrientationFixed(true);
        init.SetVelocity(DragonSoulRitualSpeed);
        dragonSoul->GetMotionMaster()->LaunchMoveSpline(std::move(init));
    }

    InstanceScript* const _instance;
    EventMap _events;
    SummonList _assaulters;
    GuidSet _attackers;
    bool _isBusy;
};

// 56664 - Kalecgos
struct npc_dragon_soul_kalecgos_summit : public ScriptedAI
{
    npc_dragon_soul_kalecgos_summit(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    bool GossipHello(Player* player) override
    {
        InitGossipMenuFor(player, GOSSIP_MENU_KALECGOS);
        if (CanBeginRitual())
            AddGossipItemFor(player, GOSSIP_MENU_KALECGOS, GOSSIP_OPTION_FOCUSING_IRIS, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_KALECGOS, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (CanBeginRitual())
            _instance->SetData(DATA_RITUAL_SPEECH, IN_PROGRESS);
        return true;
    }

private:
    bool CanBeginRitual() const
    {
        return _instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE && _instance->GetBossState(DATA_ULTRAXION) != DONE && _instance->GetData(DATA_RITUAL_SPEECH) == NOT_STARTED;
    }

    InstanceScript* const _instance;
};

// 55971 - Deathwing
struct npc_dragon_soul_deathwing_summit : public ScriptedAI
{
    npc_dragon_soul_deathwing_summit(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _speechDelay(0ms), _nextStop(0), _isAtSummit(false)
    {
        me->SetReactState(REACT_PASSIVE);
        me->setActive(true);
    }

    void JustAppeared() override
    {
        if (_instance->GetData(DATA_TWILIGHT_ASSAULT) == DONE)
            me->SetVisible(false);
        else if (_instance->GetData(DATA_RITUAL_SPEECH) == DONE)
            Patrol(DeathwingPatrolStart);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_RITUAL_SPEECH && value == IN_PROGRESS)
            Patrol(0);
        else if (type == DATA_TWILIGHT_ASSAULT)
        {
            switch (value)
            {
                case IN_PROGRESS:
                    FlyToSummit();
                    _speechDelay = GetSpeechDelay(9s);
                    _events.ScheduleEvent(EVENT_DEATHWING_GOOD_TO_SEE_YOU, _speechDelay);
                    _events.ScheduleEvent(EVENT_DEATHWING_PITIFUL_WHELPS, _speechDelay + 11s);
                    _events.ScheduleEvent(EVENT_DEATHWING_PATROL, _speechDelay + 78s);
                    break;
                case DONE:
                    _events.Reset();
                    FlyToSummit();
                    _speechDelay = GetSpeechDelay(4s);
                    _events.ScheduleEvent(EVENT_DEATHWING_EXPERIMENTS, _speechDelay);
                    _events.ScheduleEvent(EVENT_DEATHWING_ULTIMATE_CREATION, _speechDelay + 13s + 500ms);
                    _events.ScheduleEvent(EVENT_DEATHWING_HOUR_OF_TWILIGHT, _speechDelay + 27s);
                    _events.ScheduleEvent(EVENT_DEATHWING_LEAVE, _speechDelay + 39s + 500ms);
                    break;
                default:
                    if (_isAtSummit)
                        Patrol(DeathwingPatrolStart);
                    break;
            }
        }
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_SPEECH_DELAY ? _speechDelay.count() : 0;
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_RETURN_TO_SUMMIT)
            FlyToSummit();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        // Flights which are replaced by another one report their end as well
        if (type != EFFECT_MOTION_TYPE || !me->movespline->Finalized())
            return;

        if (id == POINT_DEATHWING_STOP)
        {
            Milliseconds const duration = DeathwingRoute[_nextStop].Duration;
            _events.ScheduleEvent(EVENT_DEATHWING_BREATHE_FIRE, duration - DeathwingFireTime);
            _events.ScheduleEvent(EVENT_DEATHWING_FLY_ON, duration);
            if (++_nextStop == std::size(DeathwingRoute))
                _nextStop = DeathwingPatrolStart;
        }
        else if (id == POINT_DEATHWING_GONE)
            me->SetVisible(false);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DEATHWING_GOOD_TO_SEE_YOU:
                    Talk(SAY_DEATHWING_GOOD_TO_SEE_YOU);
                    break;
                case EVENT_DEATHWING_PITIFUL_WHELPS:
                    Talk(SAY_DEATHWING_PITIFUL_WHELPS);
                    break;
                case EVENT_DEATHWING_EXPERIMENTS:
                    Talk(SAY_DEATHWING_EXPERIMENTS);
                    break;
                case EVENT_DEATHWING_ULTIMATE_CREATION:
                    Talk(SAY_DEATHWING_ULTIMATE_CREATION);
                    break;
                case EVENT_DEATHWING_HOUR_OF_TWILIGHT:
                    Talk(SAY_DEATHWING_HOUR_OF_TWILIGHT);
                    break;
                case EVENT_DEATHWING_LEAVE:
                    Fly(POINT_DEATHWING_GONE, { std::begin(DeathwingLeavePath), std::end(DeathwingLeavePath) });
                    break;
                case EVENT_DEATHWING_PATROL:
                    Patrol(DeathwingPatrolStart);
                    break;
                case EVENT_DEATHWING_BREATHE_FIRE:
                    me->HandleEmoteCommand(EMOTE_ONESHOT_FLY_DRAGON_SPIT);
                    break;
                case EVENT_DEATHWING_FLY_ON:
                    FlyToNextStop();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Fly(uint32 pointId, std::vector<Position> const& places, float speed = DeathwingFlightSpeed)
    {
        std::vector<Position> path = { me->GetPosition() };
        Position start = me->GetPosition();
        for (Position const& place : places)
        {
            AddFlight(path, start, place, DeathwingTurnRadius, DeathwingFlightStep);
            start = place;
        }

        me->GetMotionMaster()->MoveSmoothPath(pointId, path.data(), path.size(), false, true, speed);
    }

    void FlyToNextStop()
    {
        std::vector<Position> places;
        for (; DeathwingRoute[_nextStop].Duration == 0ms; ++_nextStop)
            places.push_back(DeathwingRoute[_nextStop].Place);
        places.push_back(DeathwingRoute[_nextStop].Place);
        Fly(POINT_DEATHWING_STOP, places);
    }

    void Patrol(uint8 firstStop)
    {
        _events.Reset();
        _isAtSummit = false;
        _nextStop = firstStop;
        FlyToNextStop();
    }

    void FlyToSummit()
    {
        for (uint32 eventId : { EVENT_DEATHWING_PATROL, EVENT_DEATHWING_BREATHE_FIRE, EVENT_DEATHWING_FLY_ON })
            _events.CancelEvent(eventId);
        if (_isAtSummit)
            return;

        _isAtSummit = true;
        std::vector<Position> places = { DeathwingSummitPosition };
        if (me->GetExactDist2d(&DeathwingSummitApproach) > DeathwingApproachDistance)
            places.insert(places.begin(), DeathwingSummitApproach);
        Fly(POINT_DEATHWING_SUMMIT, places, DeathwingReturnSpeed);
    }

    Milliseconds GetSpeechDelay(Milliseconds minDelay) const
    {
        Milliseconds const arrival(me->movespline->Finalized() ? 0 : me->movespline->timeRemaining());
        return std::max(arrival - DeathwingSpeechLead, minDelay);
    }

    InstanceScript* const _instance;
    EventMap _events;
    Milliseconds _speechDelay;
    uint8 _nextStop;
    bool _isAtSummit;
};

// 56249, 56250, 56251, 56252 - Twilight Assaulter
struct npc_dragon_soul_twilight_assaulter : public ScriptedAI
{
    npc_dragon_soul_twilight_assaulter(Creature* creature) : ScriptedAI(creature), _hasLanded(false)
    {
        // Some of them wait far away from the raid
        me->setActive(true);
    }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        DoCastSelf(SPELL_TWILIGHT_SPAWN, true);
    }

    void JustDied(Unit* /*killer*/) override
    {
        RemoveFlames();
    }

    // Thrall sends him away when the raid is dead
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_FLY_IN_CIRCLES:
                FlyInCircles();
                break;
            case ACTION_ATTACK_SUMMIT:
            {
                // He crosses the open side of the platform on his way to the Dragon Soul
                float const side = me->GetPositionY() < SummitCenterPosition.GetPositionY() ? -1.f : 1.f;
                float const angle = side * frand(0.f, float(M_PI) / 3);
                _flamesStart = GetSummitPosition(angle, FlamesStartDistance);
                _flamesEnd = GetSummitPosition(angle, FlamesEndDistance);
                Position position = _flamesStart;
                position.m_positionZ += FlamesFlightHeight;
                position.SetOrientation(angle + float(M_PI));
                std::vector<Position> path = { me->GetPosition() };
                AddFlight(path, me->GetPosition(), position, AssaulterTurnRadius, AssaulterFlightStep);
                me->GetMotionMaster()->MoveSmoothPath(POINT_FLAMES, path.data(), path.size(), false, true, AssaulterFlightSpeed);
                break;
            }
            case ACTION_ESCAPE:
                RemoveFlames();
                _events.Reset();
                _hasLanded = false;
                me->SetReactState(REACT_PASSIVE);
                me->AttackStop();
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC);
                DoCastSelf(SPELL_TWILIGHT_ESCAPE, true);
                me->DespawnOrUnsummon(2s);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || !me->movespline->Finalized() || !me->IsAlive())
            return;

        switch (id)
        {
            case POINT_FLAMES:
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC);
                if (Creature* flames = me->SummonCreature(NPC_TWILIGHT_ASSAULTER_FLAMES, _flamesStart, TEMPSUMMON_TIMED_DESPAWN, 15s))
                {
                    _flames = flames->GetGUID();
                    flames->SetDisableGravity(true);
                    flames->GetMotionMaster()->MovePoint(0, _flamesEnd, false, FlamesSpeed);
                }
                // He stays in the air while the flames run to the Dragon Soul
                DoCastSelf(SPELL_TWILIGHT_FLAMES);
                _events.ScheduleEvent(EVENT_LAND, 5s + 500ms);
                break;
            case POINT_LANDED:
                me->SetDisableGravity(false);
                me->SetReactState(REACT_AGGRESSIVE);
                _hasLanded = true;
                _events.ScheduleEvent(EVENT_TWILIGHT_BREATH, 5s, 10s);
                break;
            default:
                break;
        }
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spell) override
    {
        // A taunt brings him down
        if (_flames.IsEmpty() || !(spell->HasAura(SPELL_AURA_MOD_TAUNT) || spell->HasEffect(SPELL_EFFECT_ATTACK_ME)))
            return;

        Position position = me->GetPosition();
        position.m_positionZ = _flamesEnd.GetPositionZ();
        if (caster->GetExactDist2d(&position) > 5.f)
            position = caster->GetNearPosition(5.f, caster->GetRelativeAngle(me));
        Land(position);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_hasLanded)
        {
            _events.Update(diff);
            if (_events.ExecuteEvent() == EVENT_LAND)
                Land(_flamesEnd);
            return;
        }

        if (!UpdateVictim())
        {
            if (Player* player = me->SelectNearestPlayer(100.f))
                AttackStart(player);
            return;
        }

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_TWILIGHT_BREATH)
            {
                DoCastVictim(SPELL_TWILIGHT_BREATH);
                _events.Repeat(12s, 18s);
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void FlyInCircles()
    {
        // The circle lies on the side which is turned away from the platform
        float const side = std::sin(me->GetAngle(&SummitCenterPosition) - me->GetOrientation()) > 0.f ? -1.f : 1.f;
        Movement::MoveSplineInit init(me);
        for (uint8 i = 0; i <= 12; ++i)
        {
            Position const point = GetTurnPoint(me->GetPosition(), side, AssaulterTurnRadius, me->GetOrientation() + side * i * float(M_PI) / 6);
            init.Path().emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());
        }
        init.SetFly();
        init.SetSmooth();
        init.SetUncompressed();
        init.SetCyclic();
        init.SetVelocity(frand(12.f, 18.f));
        me->GetMotionMaster()->LaunchMoveSpline(std::move(init), 0, MOTION_SLOT_ACTIVE, CYCLIC_SPLINE_MOTION_TYPE);
    }

    static Position GetSummitPosition(float angle, float distance)
    {
        return { SummitCenterPosition.GetPositionX() + distance * std::cos(angle), SummitCenterPosition.GetPositionY() + distance * std::sin(angle), SummitCenterPosition.GetPositionZ() };
    }

    void Land(Position const& position)
    {
        RemoveFlames();
        _events.Reset();
        me->GetMotionMaster()->MoveLand(POINT_LANDED, position, 12.f);
    }

    void RemoveFlames()
    {
        me->InterruptNonMeleeSpells(true);
        if (Creature* flames = ObjectAccessor::GetCreature(*me, _flames))
            flames->DespawnOrUnsummon();
        _flames.Clear();
    }

    EventMap _events;
    Position _flamesStart;
    Position _flamesEnd;
    ObjectGuid _flames;
    bool _hasLanded;
};

// 209873 - Gift of Life, 209874 - Essence of Dreams, 209875 - Source of Magic
struct go_ultraxion_aspect_gift : public GameObjectAI
{
    go_ultraxion_aspect_gift(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        // Only healers can use the gifts and nobody can hold two of them
        if (!IsHealer(player))
            return true;

        return std::any_of(AspectGifts.begin(), AspectGifts.end(), [player](uint32 spellId) { return player->HasAura(spellId); });
    }
};

// 105580 - Twilight Flames
class spell_ultraxion_twilight_flames : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // Every drake burns only the ground below himself
        ObjectGuid const casterGuid = GetCaster()->GetGUID();
        targets.remove_if([casterGuid](WorldObject* target)
        {
            Unit* unit = target->ToUnit();
            return !unit || !unit->IsSummon() || unit->ToTempSummon()->GetSummonerGUID() != casterGuid;
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_flames::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_flames::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 109399, 109407, 109408 - Ultraxion Intro Cosmetic Lightning
class spell_ultraxion_intro_lightning : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, uint32(GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster())));
    }

    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_LIGHTNING_VISUAL, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_intro_lightning::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_ultraxion_intro_lightning::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 106042, 109349, 109350, 109351, 106044 and 109345, 109340 - Gift of Life
// 106049, 109356, 109357, 109358, 106047 and 109344, 109342 - Essence of Dreams
// 106050, 109353, 109354, 109355, 106048 and 109347, 109346 - Source of Magic
class spell_ultraxion_aspect_gift : public SpellScript
{
    void SetDestination(SpellDestination& destination)
    {
        // The missile and the crystal which it leaves behind have the same place
        uint32 const triggerSpell = GetSpellInfo()->Effects[EFFECT_0].TriggerSpell;
        uint32 const crystalSpell = triggerSpell ? triggerSpell : GetSpellInfo()->Id;
        switch (crystalSpell)
        {
            case SPELL_GIFT_OF_LIFE_CRYSTAL_1:
            case SPELL_GIFT_OF_LIFE_CRYSTAL_2:
                destination.Relocate(GiftOfLifePosition);
                break;
            case SPELL_ESSENCE_OF_DREAMS_CRYSTAL_1:
            case SPELL_ESSENCE_OF_DREAMS_CRYSTAL_2:
                destination.Relocate(EssenceOfDreamsPosition);
                break;
            case SPELL_SOURCE_OF_MAGIC_CRYSTAL_1:
            case SPELL_SOURCE_OF_MAGIC_CRYSTAL_2:
                destination.Relocate(SourceOfMagicPosition);
                break;
            default:
                return;
        }

        // 25 players receive two of them side by side
        if (crystalSpell == SPELL_GIFT_OF_LIFE_CRYSTAL_2 || crystalSpell == SPELL_ESSENCE_OF_DREAMS_CRYSTAL_2 || crystalSpell == SPELL_SOURCE_OF_MAGIC_CRYSTAL_2)
            destination.RelocateOffset({ 0.f, -5.f, 0.f, 0.f });
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_ultraxion_aspect_gift::SetDestination, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

// 109176 - Twilight Instability
class spell_ultraxion_twilight_instability_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        if (targets.empty())
            return;

        Unit* victim = GetCaster()->GetVictim();
        if (victim && std::find(targets.begin(), targets.end(), victim) != targets.end())
        {
            targets.clear();
            targets.push_back(victim);
        }
        else
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_TWILIGHT_INSTABILITY, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_instability_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_ultraxion_twilight_instability_targeting::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 106375, 109182, 109183, 109184 - Twilight Instability
class spell_ultraxion_twilight_instability : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        _targetCount = targets.size();
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        if (_targetCount)
            SetHitDamage(GetHitDamage() / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_instability::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_ultraxion_twilight_instability::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    size_t _targetCount = 0;
};

// 106371, 109415, 109416, 109417 - Hour of Twilight
class spell_ultraxion_hour_of_twilight : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Unit* victim = GetTarget()->GetVictim())
            GetTarget()->CastSpell(victim, GetSpellInfo()->Effects[EFFECT_2].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_ultraxion_hour_of_twilight::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 103327 - Hour of Twilight
class spell_ultraxion_hour_of_twilight_damage : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        _targetCount = targets.size();
    }

    void FilterDoomedTargets(std::list<WorldObject*>& targets)
    {
        // Looming Darkness kills everybody who has been hit before
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target) || !target->ToPlayer()->HasAura(SPELL_LOOMING_DARKNESS); });
    }

    void CheckShield()
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster)
            return;

        // The Aspects get hit when there are not enough players in the Twilight Realm
        size_t requiredTargets = 1;
        switch (caster->GetMap()->GetDifficulty())
        {
            case RAID_DIFFICULTY_25MAN_NORMAL:
                requiredTargets = 3;
                break;
            case RAID_DIFFICULTY_10MAN_HEROIC:
                requiredTargets = 2;
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                requiredTargets = 5;
                break;
            default:
                break;
        }

        if (_targetCount < requiredTargets)
            caster->AI()->DoAction(ACTION_SHIELD_DESTROYED);
    }

    void CountHits()
    {
        if (Player* player = GetHitPlayer())
            if (Creature* caster = GetCaster()->ToCreature())
                caster->AI()->SetGUID(player->GetGUID(), DATA_HIT_BY_HOUR_OF_TWILIGHT);
    }

    void ApplyLoomingDarkness()
    {
        if (GetCaster()->GetMap()->IsHeroic())
            if (Unit* target = GetHitUnit())
                target->CastSpell(target, SPELL_LOOMING_DARKNESS, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterDoomedTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterTargets, EFFECT_2, TARGET_UNIT_SRC_AREA_ENTRY);
        AfterCast.Register(&spell_ultraxion_hour_of_twilight_damage::CheckShield);
        AfterHit.Register(&spell_ultraxion_hour_of_twilight_damage::CountHits);
        AfterHit.Register(&spell_ultraxion_hour_of_twilight_damage::ApplyLoomingDarkness);
    }

    size_t _targetCount = 0;
};

// 105925, 110068, 110069, 110070 - Fading Light
// 109075, 110078, 110079, 110080 - Fading Light
class spell_ultraxion_fading_light_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // The current target gets the effect through a spell of its own
        Unit* victim = GetCaster()->GetVictim();
        targets.remove_if([victim](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER || target == victim; });

        Map* map = GetCaster()->GetMap();
        Trinity::Containers::RandomResize(targets, map->Is25ManRaid() ? (map->IsHeroic() ? 6 : 3) : (map->IsHeroic() ? 2 : 1));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_fading_light_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

class spell_ultraxion_fading_light : public AuraScript
{
    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        int32 const duration = irand(5, 10) * IN_MILLISECONDS;
        SetMaxDuration(duration);
        SetDuration(duration);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        Unit* target = GetTarget();
        target->CastSpell(target, IsInTwilightRealm(target) ? SPELL_FADING_LIGHT_KILL : SPELL_FADED_INTO_TWILIGHT, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_ultraxion_fading_light::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_ultraxion_fading_light::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 105900 - Essence of Dreams
class spell_ultraxion_essence_of_dreams : public AuraScript
{
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo* healInfo = eventInfo.GetHealInfo();
        return healInfo && healInfo->GetHeal() && healInfo->GetSpellInfo() && healInfo->GetSpellInfo()->Id != SPELL_ESSENCE_OF_DREAMS_HEAL;
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        _healing += eventInfo.GetHealInfo()->GetHeal();
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        if (!_healing)
            return;

        int32 const healing = int32(std::min<uint64>(_healing, std::numeric_limits<int32>::max()));
        _healing = 0;
        GetTarget()->CastSpell(GetTarget(), SPELL_ESSENCE_OF_DREAMS_HEAL, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_BASE_POINT0, healing));
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_ultraxion_essence_of_dreams::CheckProc);
        OnEffectProc.Register(&spell_ultraxion_essence_of_dreams::HandleProc, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
        OnEffectPeriodic.Register(&spell_ultraxion_essence_of_dreams::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }

    uint64 _healing = 0;
};

// 105996 - Essence of Dreams
class spell_ultraxion_essence_of_dreams_heal : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        _targetCount = targets.size();
    }

    void SplitHeal(SpellEffIndex /*effIndex*/)
    {
        // The healing has been increased by all the modifiers already
        if (_targetCount)
            SetHitHeal(GetSpellValue()->EffectBasePoints[EFFECT_0] / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_essence_of_dreams_heal::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_ultraxion_essence_of_dreams_heal::SplitHeal, EFFECT_0, SPELL_EFFECT_HEAL);
    }

    size_t _targetCount = 0;
};

// 105984 - Timeloop
class spell_ultraxion_timeloop : public AuraScript
{
    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        // Unlimited, only a deadly attack uses it up
        amount = -1;
    }

    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* target = GetTarget();
        if (dmgInfo.GetDamage() < target->GetHealth())
        {
            absorbAmount = 0;
            return;
        }

        absorbAmount = dmgInfo.GetDamage();
        target->CastSpell(target, SPELL_TIMELOOP_HEAL, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_BASE_POINT0, int32(target->GetMaxHealth())));
        Remove();
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_ultraxion_timeloop::CalculateAmount, EFFECT_1, SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb.Register(&spell_ultraxion_timeloop::Absorb, EFFECT_1);
    }
};
}

void AddSC_boss_ultraxion()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Ultraxion;
    RegisterDragonSoulCreatureAI(boss_ultraxion);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_thrall_summit);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_kalecgos_summit);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_deathwing_summit);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_twilight_assaulter);
    RegisterGameObjectAI(go_ultraxion_aspect_gift);
    RegisterSpellScript(spell_ultraxion_twilight_flames);
    RegisterSpellScript(spell_ultraxion_intro_lightning);
    RegisterSpellScript(spell_ultraxion_aspect_gift);
    RegisterSpellScript(spell_ultraxion_twilight_instability_targeting);
    RegisterSpellScript(spell_ultraxion_twilight_instability);
    RegisterSpellScript(spell_ultraxion_hour_of_twilight);
    RegisterSpellScript(spell_ultraxion_hour_of_twilight_damage);
    RegisterSpellScript(spell_ultraxion_fading_light_targeting);
    RegisterSpellScript(spell_ultraxion_fading_light);
    RegisterSpellScript(spell_ultraxion_essence_of_dreams);
    RegisterSpellScript(spell_ultraxion_essence_of_dreams_heal);
    RegisterSpellScript(spell_ultraxion_timeloop);
}
