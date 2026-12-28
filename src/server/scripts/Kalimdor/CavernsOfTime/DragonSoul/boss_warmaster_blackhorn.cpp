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
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace DragonSoul::WarmasterBlackhorn
{
enum Texts
{
    // Warmaster Blackhorn
    SAY_INTRO                       = 0,
    SAY_DRAGONRIDERS                = 1,
    SAY_PHASE_2                     = 2,
    SAY_TWILIGHT_ONSLAUGHT          = 3,
    SAY_SHOCKWAVE                   = 4,
    SAY_SLAY                        = 5,
    SAY_BERSERK                     = 6,
    SAY_DEATH                       = 7,
    SAY_ANNOUNCE_SIPHON_VITALITY    = 8,

    // Goriona
    SAY_ANNOUNCE_RETREAT            = 0,
    SAY_ANNOUNCE_BROADSIDE          = 1,
    SAY_ANNOUNCE_TWILIGHT_ONSLAUGHT = 2,

    // Twilight Assault Drake
    SAY_ANNOUNCE_TWILIGHT_BARRAGE   = 0,
    SAY_ANNOUNCE_BREAK_FREE         = 1,

    // Twilight Infiltrator
    SAY_ANNOUNCE_SAPPER             = 0,

    // The Skyfire
    SAY_ANNOUNCE_DECK_FIRE          = 0,

    // Sky Captain Swayze
    SAY_SWAYZE_START_EVENT          = 0,
    SAY_SWAYZE_BATTLE_STATIONS      = 1,
    SAY_SWAYZE_ARMORED_DRAKE        = 2,
    SAY_SWAYZE_SAPPER               = 3,
    SAY_SWAYZE_HEAVY_DAMAGE         = 4,
    SAY_SWAYZE_ABANDON_SHIP         = 5,
    SAY_SWAYZE_ENGINES_DAMAGED      = 6
};

enum Spells
{
    // Warmaster Blackhorn
    SPELL_VENGEANCE                 = 108045,
    SPELL_DEVASTATE                 = 108042,
    SPELL_DISRUPTING_ROAR           = 108044,
    SPELL_SHOCKWAVE                 = 108046,
    SPELL_SIPHON_VITALITY           = 110312,
    SPELL_BERSERK                   = 26662,

    // Goriona
    SPELL_TWILIGHT_ONSLAUGHT        = 107588,
    SPELL_TWILIGHT_ONSLAUGHT_SHIP   = 107589,
    SPELL_TWILIGHT_EXPLOSION        = 107583,
    SPELL_BROADSIDE                 = 110153,
    SPELL_BROADSIDE_DAMAGE          = 110157,
    SPELL_TWILIGHT_FLAMES           = 108050,
    SPELL_TWILIGHT_BREATH           = 110212,
    SPELL_CONSUMING_SHROUD          = 110214,
    SPELL_CONSUMING_SHROUD_DAMAGE   = 110215,

    // Onslaught Target
    SPELL_TWILIGHT_ONSLAUGHT_MARKER = 107927,

    // Engine Stalker
    SPELL_ENGINE_FIRE               = 107799,

    // Twilight Assault Drake
    SPELL_TWILIGHT_BARRAGE          = 107286,
    SPELL_TWILIGHT_BARRAGE_SHIP     = 107501,

    // Twilight Elite Slayer and Twilight Elite Dreadblade
    SPELL_BLADE_RUSH                = 107594,
    SPELL_BRUTAL_STRIKE             = 107567,
    SPELL_DEGENERATION              = 107558,

    // Twilight Sapper
    SPELL_SMOKE_BOMB                = 107752,
    SPELL_DETONATE                  = 107518,

    // The Skyfire
    SPELL_ARTILLERY_BARRAGE         = 108040,
    SPELL_MASSIVE_EXPLOSION         = 108132,

    // Skyfire Harpoon Gun
    SPELL_HARPOON                   = 108038,
    SPELL_RELOADING                 = 108039,

    // Twilight Flames
    SPELL_TWILIGHT_FLAMES_AURA      = 108053,

    // Deck Fire Controller
    SPELL_DECK_FIRE_VISUAL          = 109470,
    SPELL_DECK_FIRE                 = 110095,

    // Players
    SPELL_PARACHUTE                 = 45472,
    SPELL_PLAY_MOVIE_DEATHWING_2    = 106085,
    SPELL_TELEPORT_DEATHWINGS_BACK  = 106054,
    SPELL_TELEPORT_SKYFIRE          = 108263,
    SPELL_TELEPORT_MAELSTROM        = 108449
};

enum Events
{
    // Warmaster Blackhorn
    EVENT_ENGAGE = 1,
    EVENT_ENGINES_DAMAGED,
    EVENT_CALL_DRAGONRIDERS,
    EVENT_BATTLE_STATIONS,
    EVENT_FIRE_HARPOONS,
    EVENT_TWILIGHT_ONSLAUGHT,
    EVENT_TWILIGHT_SAPPER,
    EVENT_BROADSIDE,
    EVENT_MASSIVE_EXPLOSION,
    EVENT_FLY_OVER_DECK,
    EVENT_LAND_ON_DECK,
    EVENT_ATTACK,
    EVENT_DEVASTATE,
    EVENT_DISRUPTING_ROAR,
    EVENT_SHOCKWAVE,
    EVENT_BERSERK,

    // Goriona
    EVENT_BOMB_STARBOARD_ENGINES,
    EVENT_BOMB_PORT_ENGINES,
    EVENT_PATROL,
    EVENT_TWILIGHT_FLAMES,
    EVENT_TWILIGHT_BREATH,
    EVENT_CONSUMING_SHROUD,

    // Twilight Assault Drake
    EVENT_TWILIGHT_BARRAGE,

    // Skyfire Harpoon Gun
    EVENT_RELEASE_HARPOON,
    EVENT_HARPOON,

    // Twilight Elite Slayer and Twilight Elite Dreadblade
    EVENT_LANDED,
    EVENT_BLADE_RUSH,
    EVENT_MELEE_ATTACK,

    // Twilight Sapper
    EVENT_RUN_TO_BRIDGE,
    EVENT_CHECK_BRIDGE,

    // Deck Fire Controller
    EVENT_BURN,
    EVENT_SPREAD
};

enum Actions
{
    // Warmaster Blackhorn
    ACTION_SKYFIRE_DESTROYED = 1,

    // Goriona
    ACTION_TWILIGHT_ONSLAUGHT,
    ACTION_BROADSIDE,
    ACTION_FLY_OVER_DECK,
    ACTION_PHASE_TWO,

    // Skyfire Harpoon Gun
    ACTION_FIRE_HARPOON,

    // Warmaster Blackhorn, Twilight Elite Slayer, Twilight Elite Dreadblade and Twilight Sapper
    ACTION_JUMP_TO_DECK,

    // The Skyfire
    ACTION_START_DECK_FIRE
};

enum MovePoints
{
    POINT_DROP_PASSENGER = 1,
    POINT_HOVER,
    POINT_HARPOONED,
    POINT_RETREAT,
    POINT_BRIDGE,
    POINT_DECK
};

enum Gossips
{
    GOSSIP_MENU_SWAYZE_BEFORE_FIGHT = 13341,
    GOSSIP_MENU_SWAYZE_AFTER_FIGHT  = 13252,
    GOSSIP_OPTION_ALLIANCE          = 0,
    GOSSIP_OPTION_HORDE             = 1
};

enum Seats
{
    SEAT_RIDER = 0
};

// The deck of the ship is a rectangle, the bow points to the south and the bridge is in the north
Position const DeckCenterPosition           = { 13437.f, -12133.f, 151.2f, 3.141593f };
Position const BridgePosition               = { 13469.f, -12133.f, 150.9f };
static constexpr float const DeckHalfLength = 26.f;
static constexpr float const DeckHalfWidth  = 15.f;

// Goriona dives from the clouds ahead of the ship, passes the bow and stays beside its port side
Position const GorionaSummonPosition        = { 12996.f, -12084.f, 368.f, 0.f };
Position const GorionaPatrolPosition        = { 13390.f, -12203.f, 180.f };
Position const GorionaDropPosition          = { 13420.f, -12133.f, 165.f };
Position const GorionaLandingPosition       = { 13422.f, -12142.f, 151.2f, 0.f };
Position const GorionaRetreatPosition       = { 13330.f, -12300.f, 260.f };
Position const InfiltratorSummonPosition    = { 13310.f, -12133.f, 195.f, 0.f };
Position const InfiltratorDropPosition      = { 13408.f, -12133.f, 163.f, 0.f };
Position const InfiltratorRetreatPosition   = { 13460.f, -12020.f, 230.f };
Position const SapperDropPosition           = { 13408.f, -12133.f, 151.f, 0.f };
Position const BlackhornLandingPosition     = { 13420.f, -12133.f, 151.f, 0.f };

// She reaches the bow when Blackhorn starts the battle
static std::array<Position const, 6> const GorionaAttackPath =
{{
    { 13130.f, -12088.f, 304.f },
    { 13250.f, -12092.f, 250.f },
    { 13330.f, -12096.f, 212.f },
    { 13372.f, -12110.f, 194.f },
    { 13376.f, -12150.f, 191.f },
    { 13400.f, -12188.f, 178.f }
}};

// The way of Goriona after Blackhorn left her back, once around the bow
static std::array<Position const, 5> const GorionaPhaseTwoPath =
{{
    { 13432.f, -12102.f, 172.f },
    { 13408.f, -12080.f, 180.f },
    { 13378.f, -12098.f, 182.f },
    { 13384.f, -12142.f, 180.f },
    { 13437.f, -12172.f, 165.f }
}};

// The engines are a part of the model of the ship
static std::array<Position const, 4> const EnginePositions =
{{
    { 13396.4f, -12099.8f, 143.7f },
    { 13484.8f, -12094.6f, 141.f },
    { 13393.7f, -12162.2f, 143.7f },
    { 13481.3f, -12175.1f, 141.f }
}};

static constexpr uint8 const DragonriderWaves   = 3;
static constexpr uint8 const MaxDeckFires       = 10;
static constexpr float const DeckFireRadius     = 6.f;
static constexpr float const DrakeSpeed         = 28.f;
static constexpr float const GorionaDiveSpeed   = 40.f;
static constexpr float const GorionaPatrolSpeed = 10.f;
static constexpr float const PatrolRadius       = 18.f;

static Position GetRandomDeckPosition()
{
    return Position(DeckCenterPosition.GetPositionX() + frand(-DeckHalfLength, DeckHalfLength), DeckCenterPosition.GetPositionY() + frand(-DeckHalfWidth, DeckHalfWidth), DeckCenterPosition.GetPositionZ());
}

static bool IsOnDeck(Position const& position)
{
    return std::abs(position.GetPositionX() - DeckCenterPosition.GetPositionX()) < DeckHalfLength + 8.f
        && std::abs(position.GetPositionY() - DeckCenterPosition.GetPositionY()) < DeckHalfWidth + 6.f;
}

struct boss_warmaster_blackhorn : public BossAI
{
    boss_warmaster_blackhorn(Creature* creature) : BossAI(creature, DATA_WARMASTER_BLACKHORN), _waves(0), _drakesAlive(0), _onDeck(false), _siphonedVitality(false), _skyfireDestroyed(false) { }

    void JustAppeared() override
    {
        // Sky Captain Swayze starts every attempt, Blackhorn comes along on the back of Goriona
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        me->SetUnkillable(false);
        me->setActive(true);
        for (Position const& position : EnginePositions)
            DoSummon(NPC_ENGINE_STALKER, position, 0, TEMPSUMMON_MANUAL_DESPAWN);
        if (Creature* goriona = DoSummon(NPC_GORIONA, GorionaSummonPosition, 0, TEMPSUMMON_MANUAL_DESPAWN))
        {
            // She starts far away from all players
            goriona->setActive(true);
            me->EnterVehicle(goriona, SEAT_RIDER);
        }
        _introEvents.ScheduleEvent(EVENT_ENGAGE, 11s + 500ms);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_WARMASTER_BLACKHORN) != IN_PROGRESS)
            return;

        Talk(SAY_INTRO);
        instance->DoUpdateWorldState(WORLD_STATE_ID_DECK_DEFENDER, 0);
        if (Creature* skyfire = instance->GetCreature(DATA_SKYFIRE))
        {
            skyfire->SetFullHealth();
            instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, skyfire, 1);
        }

        events.ScheduleEvent(EVENT_ENGINES_DAMAGED, 7s);
        events.ScheduleEvent(EVENT_CALL_DRAGONRIDERS, 13s);
        events.ScheduleEvent(EVENT_BATTLE_STATIONS, 20s + 500ms);
        events.ScheduleEvent(EVENT_TWILIGHT_ONSLAUGHT, 40s);
        events.ScheduleEvent(EVENT_TWILIGHT_SAPPER, 58s);
        if (IsHeroic())
            events.ScheduleEvent(EVENT_BROADSIDE, 53s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        CleanUp();
        _EnterEvadeMode();
        summons.DespawnAll();
        instance->SetBossState(DATA_WARMASTER_BLACKHORN, FAIL);
        me->DespawnOrUnsummon();
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        Talk(SAY_DEATH);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_TWILIGHT_ASSAULT_DRAKE_1:
            case NPC_TWILIGHT_ASSAULT_DRAKE_2:
                ++_drakesAlive;
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        switch (summon->GetEntry())
        {
            case NPC_TWILIGHT_ASSAULT_DRAKE_1:
            case NPC_TWILIGHT_ASSAULT_DRAKE_2:
                if (_drakesAlive)
                    --_drakesAlive;
                if (!_drakesAlive && _waves == DragonriderWaves && !_onDeck && !_skyfireDestroyed)
                    StartPhaseTwo();
                break;
            default:
                break;
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!IsHeroic() || !_onDeck || _siphonedVitality || !me->HealthBelowPctDamaged(20, damage))
            return;

        _siphonedVitality = true;
        Creature* goriona = instance->GetCreature(DATA_GORIONA);
        if (!goriona || !goriona->IsAlive())
            return;

        Talk(SAY_ANNOUNCE_SIPHON_VITALITY);
        DoCast(goriona, SPELL_SIPHON_VITALITY, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, int32(goriona->CountPctFromCurHealth(20))));
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_SKYFIRE_DESTROYED:
                if (_skyfireDestroyed || !me->IsEngaged())
                    break;

                _skyfireDestroyed = true;
                if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                    swayze->AI()->Talk(SAY_SWAYZE_ABANDON_SHIP);
                events.Reset();
                events.ScheduleEvent(EVENT_MASSIVE_EXPLOSION, 3s);
                break;
            case ACTION_START_DECK_FIRE:
                if (me->IsEngaged())
                    StartDeckFire(GetRandomDeckPosition());
                break;
            case ACTION_JUMP_TO_DECK:
                if (_skyfireDestroyed || !me->IsEngaged())
                    break;

                // He drops from the back of Goriona while she is above the deck
                me->ExitVehicle(&BlackhornLandingPosition);
                me->SetHomePosition(DeckCenterPosition);
                if (Creature* goriona = instance->GetCreature(DATA_GORIONA))
                    goriona->AI()->DoAction(ACTION_PHASE_TWO);
                events.ScheduleEvent(EVENT_LAND_ON_DECK, 1s + 200ms);
                events.ScheduleEvent(EVENT_ATTACK, 3s);
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_introEvents.Empty())
        {
            _introEvents.Update(diff);
            if (_introEvents.ExecuteEvent() == EVENT_ENGAGE)
            {
                DoZoneInCombat();
                if (!me->IsEngaged())
                {
                    EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                    return;
                }
            }
        }

        BossAI::UpdateAI(diff);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_ENGINES_DAMAGED:
                if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                    swayze->AI()->Talk(SAY_SWAYZE_ENGINES_DAMAGED);
                break;
            case EVENT_BATTLE_STATIONS:
                if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                    swayze->AI()->Talk(SAY_SWAYZE_BATTLE_STATIONS);
                break;
            case EVENT_CALL_DRAGONRIDERS:
                if (!_waves)
                    Talk(SAY_DRAGONRIDERS);

                CallDragonrider(NPC_TWILIGHT_ASSAULT_DRAKE_1, NPC_TWILIGHT_ELITE_SLAYER, true);
                CallDragonrider(NPC_TWILIGHT_ASSAULT_DRAKE_2, NPC_TWILIGHT_ELITE_DREADBLADE, false);
                // The guns are not ready yet when the first drakes arrive
                events.ScheduleEvent(EVENT_FIRE_HARPOONS, _waves ? 12s : 21s);
                if (++_waves < DragonriderWaves)
                    events.Repeat(61s);
                break;
            case EVENT_FIRE_HARPOONS:
            {
                std::list<Creature*> guns;
                me->GetCreatureListWithEntryInGrid(guns, NPC_SKYFIRE_HARPOON_GUN, 200.f);
                for (Creature* gun : guns)
                    gun->AI()->DoAction(ACTION_FIRE_HARPOON);
                break;
            }
            case EVENT_TWILIGHT_ONSLAUGHT:
                if (Creature* goriona = instance->GetCreature(DATA_GORIONA))
                {
                    Talk(SAY_TWILIGHT_ONSLAUGHT);
                    goriona->AI()->Talk(SAY_ANNOUNCE_TWILIGHT_ONSLAUGHT);
                    // The impact is visible on the deck from the beginning of the cast
                    if (Creature* target = DoSummon(NPC_ONSLAUGHT_TARGET, GetRandomDeckPosition(), 15000, TEMPSUMMON_TIMED_DESPAWN))
                        target->CastSpell(target, SPELL_TWILIGHT_ONSLAUGHT_MARKER, true);
                    goriona->AI()->DoAction(ACTION_TWILIGHT_ONSLAUGHT);
                }
                events.Repeat(35s);
                break;
            case EVENT_TWILIGHT_SAPPER:
                if (Creature* infiltrator = DoSummon(NPC_TWILIGHT_INFILTRATOR, InfiltratorSummonPosition, 30000, TEMPSUMMON_TIMED_DESPAWN))
                    if (Creature* sapper = DoSummon(NPC_TWILIGHT_SAPPER, InfiltratorSummonPosition, 0, TEMPSUMMON_MANUAL_DESPAWN))
                        sapper->EnterVehicle(infiltrator, SEAT_RIDER);
                events.Repeat(40s);
                break;
            case EVENT_BROADSIDE:
                if (Creature* goriona = instance->GetCreature(DATA_GORIONA))
                {
                    // Both attacks have a cast time
                    if (goriona->HasUnitState(UNIT_STATE_CASTING))
                    {
                        events.Repeat(1s);
                        break;
                    }
                    goriona->AI()->Talk(SAY_ANNOUNCE_BROADSIDE);
                    goriona->AI()->DoAction(ACTION_BROADSIDE);
                }
                events.Repeat(70s);
                break;
            case EVENT_MASSIVE_EXPLOSION:
                DoCastSelf(SPELL_MASSIVE_EXPLOSION, true);
                events.Repeat(3s);
                break;
            case EVENT_FLY_OVER_DECK:
                events.CancelEvent(EVENT_TWILIGHT_SAPPER);
                if (Creature* goriona = instance->GetCreature(DATA_GORIONA))
                    goriona->AI()->DoAction(ACTION_FLY_OVER_DECK);
                break;
            case EVENT_LAND_ON_DECK:
                Talk(SAY_PHASE_2);
                break;
            case EVENT_ATTACK:
                _onDeck = true;
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
                me->SetReactState(REACT_AGGRESSIVE);
                DoCastSelf(SPELL_VENGEANCE, true);
                DoZoneInCombat();
                instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 2);
                events.ScheduleEvent(EVENT_DEVASTATE, 8s + 500ms);
                events.ScheduleEvent(EVENT_DISRUPTING_ROAR, 12s);
                events.ScheduleEvent(EVENT_SHOCKWAVE, 15s, 18s);
                events.ScheduleEvent(EVENT_BERSERK, 4min);
                break;
            case EVENT_DEVASTATE:
                DoCastVictim(SPELL_DEVASTATE);
                events.Repeat(8s + 500ms);
                break;
            case EVENT_DISRUPTING_ROAR:
                DoCastAOE(SPELL_DISRUPTING_ROAR);
                events.Repeat(18s + 500ms, 24s);
                break;
            case EVENT_SHOCKWAVE:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 45.f, true))
                {
                    Talk(SAY_SHOCKWAVE);
                    me->SetFacingToObject(target);
                    DoCast(target, SPELL_SHOCKWAVE);
                }
                events.Repeat(23s, 25s);
                break;
            case EVENT_BERSERK:
                Talk(SAY_BERSERK);
                DoCastSelf(SPELL_BERSERK, true);
                break;
            default:
                break;
        }
    }

    // Starts a new fire on the deck, fires which are close to it have to be counted because the fire spreads
    void StartDeckFire(Position const& position)
    {
        uint8 fires = 0;
        for (ObjectGuid const& guid : summons)
            if (guid.GetEntry() == NPC_DECK_FIRE_CONTROLLER)
                ++fires;

        if (fires < MaxDeckFires && IsOnDeck(position))
            DoSummon(NPC_DECK_FIRE_CONTROLLER, position, 25000, TEMPSUMMON_TIMED_DESPAWN);
    }

private:
    // The drakes come side by side from behind the ship
    void CallDragonrider(uint32 drakeEntry, uint32 riderEntry, bool starboard)
    {
        Position const position(DeckCenterPosition.GetPositionX() + 140.f, DeckCenterPosition.GetPositionY() + (starboard ? 22.f : -22.f), 205.f, 3.141593f);
        if (Creature* drake = DoSummon(drakeEntry, position, 0, TEMPSUMMON_CORPSE_TIMED_DESPAWN))
            if (Creature* rider = DoSummon(riderEntry, position, 0, TEMPSUMMON_MANUAL_DESPAWN))
                rider->EnterVehicle(drake, SEAT_RIDER);
    }

    void StartPhaseTwo()
    {
        events.CancelEvent(EVENT_TWILIGHT_ONSLAUGHT);
        events.CancelEvent(EVENT_BROADSIDE);
        events.ScheduleEvent(EVENT_FLY_OVER_DECK, 6s + 500ms);

        if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
            swayze->AI()->Talk(SAY_SWAYZE_ARMORED_DRAKE);
        if (Creature* skyfire = instance->GetCreature(DATA_SKYFIRE))
            skyfire->CastSpell(skyfire, SPELL_ARTILLERY_BARRAGE, true);
    }

    void CleanUp()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        if (Creature* skyfire = instance->GetCreature(DATA_SKYFIRE))
        {
            instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, skyfire);
            skyfire->RemoveAurasDueToSpell(SPELL_ARTILLERY_BARRAGE);
            skyfire->SetFullHealth();
        }
    }

    EventMap _introEvents;
    uint8 _waves;
    uint8 _drakesAlive;
    bool _onDeck;
    bool _siphonedVitality;
    bool _skyfireDestroyed;
};

// Flies along a smooth path and turns to the given orientation at the end
static void FlyAlongPath(Creature* creature, uint32 pointId, std::vector<Position> const& path, float speed, float orientation)
{
    Movement::PointsArray points;
    points.reserve(path.size());
    for (Position const& position : path)
        points.emplace_back(position.GetPositionX(), position.GetPositionY(), position.GetPositionZ());

    Movement::MoveSplineInit init(creature);
    init.MovebyPath(points);
    init.SetFly();
    init.SetSmooth();
    init.SetUncompressed();
    init.SetVelocity(speed);
    init.SetFacing(orientation);
    creature->GetMotionMaster()->LaunchMoveSpline(std::move(init), pointId);
}

// 56781 - Goriona
struct npc_blackhorn_goriona : public ScriptedAI
{
    npc_blackhorn_goriona(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _phaseTwo(false), _landed(false), _retreating(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        me->SetUnkillable(false);
        me->setActive(true);

        // The first bombs hit the ship right after the battle cry of Blackhorn
        std::vector<Position> path = { me->GetPosition() };
        path.insert(path.end(), GorionaAttackPath.begin(), GorionaAttackPath.end());
        FlyAlongPath(me, POINT_HOVER, path, GorionaDiveSpeed, path.back().GetAngle(DeckCenterPosition));
        _events.ScheduleEvent(EVENT_BOMB_STARBOARD_ENGINES, 10s + 500ms);
        _events.ScheduleEvent(EVENT_BOMB_PORT_ENGINES, 16s);
        _events.ScheduleEvent(EVENT_PATROL, 20s);
    }

    // She is a part of Blackhorn's encounter
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_TWILIGHT_ONSLAUGHT:
                AttackShip(SPELL_TWILIGHT_ONSLAUGHT);
                break;
            case ACTION_BROADSIDE:
                AttackShip(SPELL_BROADSIDE);
                break;
            case ACTION_FLY_OVER_DECK:
                _events.Reset();
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_DROP_PASSENGER, GorionaDropPosition, false, DrakeSpeed);
                break;
            case ACTION_PHASE_TWO:
            {
                _phaseTwo = true;
                _events.Reset();
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);

                std::vector<Position> path = { me->GetPosition() };
                path.insert(path.end(), GorionaPhaseTwoPath.begin(), GorionaPhaseTwoPath.end());
                FlyAlongPath(me, POINT_HOVER, path, DrakeSpeed, 1.570796f);

                DoZoneInCombat();
                _instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 3);
                _events.ScheduleEvent(EVENT_TWILIGHT_FLAMES, 12s);
                if (IsHeroic())
                    _events.ScheduleEvent(EVENT_CONSUMING_SHROUD, 45s);
                break;
            }
            default:
                break;
        }
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_retreating || !_phaseTwo)
        {
            damage = 0;
            return;
        }

        if (me->HealthBelowPctDamaged(20, damage))
        {
            damage = 0;
            Retreat();
        }
        else if (IsHeroic() && !_landed && me->HealthBelowPctDamaged(90, damage))
        {
            _landed = true;
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveLand(POINT_DECK, GorionaLandingPosition);
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        // The id of a finished chase is the guid of its target, not a point
        if (type == CHASE_MOTION_TYPE)
            return;

        if (_retreating)
            return;

        switch (id)
        {
            case POINT_DROP_PASSENGER:
                if (Creature* blackhorn = _instance->GetCreature(DATA_WARMASTER_BLACKHORN))
                    blackhorn->AI()->DoAction(ACTION_JUMP_TO_DECK);
                break;
            case POINT_DECK:
                me->SetDisableGravity(false);
                me->SetHomePosition(GorionaLandingPosition);
                me->SetReactState(REACT_AGGRESSIVE);
                DoZoneInCombat();
                _events.CancelEvent(EVENT_TWILIGHT_FLAMES);
                _events.ScheduleEvent(EVENT_TWILIGHT_BREATH, 12s);
                break;
            default:
                break;
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        // A part of the remaining health is torn off the ship
        if (spell->Id != SPELL_BROADSIDE)
            return;

        Unit* skyfire = target->ToUnit();
        if (!skyfire || skyfire->GetEntry() != NPC_THE_SKYFIRE)
            return;

        DoCastAOE(SPELL_BROADSIDE_DAMAGE, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, int32(skyfire->CountPctFromCurHealth(spell->Effects[EFFECT_0].CalcValue()))));
    }

    void UpdateAI(uint32 diff) override
    {
        if (_retreating)
            return;

        if (_landed && !me->HasReactState(REACT_PASSIVE))
            if (Unit* victim = me->SelectVictim())
                AttackStart(victim);

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BOMB_STARBOARD_ENGINES:
                    BombEngines(true);
                    break;
                case EVENT_BOMB_PORT_ENGINES:
                    BombEngines(false);
                    break;
                case EVENT_PATROL:
                    me->GetMotionMaster()->MoveCirclePath(GorionaPatrolPosition.GetPositionX(), GorionaPatrolPosition.GetPositionY(), GorionaPatrolPosition.GetPositionZ(), PatrolRadius, true, 12, GorionaPatrolSpeed);
                    break;
                case EVENT_TWILIGHT_FLAMES:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 200.f, true))
                        DoCast(target, SPELL_TWILIGHT_FLAMES);
                    _events.Repeat(8s);
                    break;
                case EVENT_TWILIGHT_BREATH:
                    DoCastAOE(SPELL_TWILIGHT_BREATH);
                    _events.Repeat(20s + 500ms);
                    break;
                case EVENT_CONSUMING_SHROUD:
                    DoCastAOE(SPELL_CONSUMING_SHROUD);
                    _events.Repeat(30s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (_landed && !me->HasReactState(REACT_PASSIVE))
            DoMeleeAttackIfReady();
    }

private:
    void BombEngines(bool starboard)
    {
        std::list<Creature*> engines;
        me->GetCreatureListWithEntryInGrid(engines, NPC_ENGINE_STALKER, 300.f);
        for (Creature* engine : engines)
            if ((engine->GetPositionY() > DeckCenterPosition.GetPositionY()) == starboard)
                DoCast(me, SPELL_TWILIGHT_EXPLOSION, CastSpellExtraArgs(true).SetCustomArg(engine->GetGUID()));
    }

    // She stops and turns to the ship for every attack
    void AttackShip(uint32 spellId)
    {
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->SetFacingTo(me->GetAngle(DeckCenterPosition));
        DoCast(me, spellId);
        _events.RescheduleEvent(EVENT_PATROL, 5s);
    }

    void Retreat()
    {
        _retreating = true;
        _events.Reset();
        Talk(SAY_ANNOUNCE_RETREAT);
        _instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        if (Creature* skyfire = _instance->GetCreature(DATA_SKYFIRE))
            skyfire->RemoveAurasDueToSpell(SPELL_ARTILLERY_BARRAGE);

        me->InterruptNonMeleeSpells(true);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        me->CombatStop(true);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_RETREAT, GorionaRetreatPosition, false, DrakeSpeed);
        me->DespawnOrUnsummon(6s);
    }

    InstanceScript* const _instance;
    EventMap _events;
    bool _phaseTwo;
    bool _landed;
    bool _retreating;
};

// 56587, 56855 - Twilight Assault Drake
struct npc_blackhorn_twilight_assault_drake : public ScriptedAI
{
    npc_blackhorn_twilight_assault_drake(Creature* creature) : ScriptedAI(creature), _side(creature->GetPositionY() > DeckCenterPosition.GetPositionY() ? 1.f : -1.f), _announced(false), _harpooned(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->setActive(true);
        me->GetMotionMaster()->MovePoint(POINT_DROP_PASSENGER, GetPosition(5.f, 164.f), false, DrakeSpeed);
    }

    // The drakes are part of Blackhorn's encounter
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        _harpooned = false;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE && type != EFFECT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_DROP_PASSENGER:
                if (Vehicle* vehicle = me->GetVehicleKit())
                    if (Unit* rider = vehicle->GetPassenger(SEAT_RIDER))
                        if (Creature* creature = rider->ToCreature())
                            creature->AI()->DoAction(ACTION_JUMP_TO_DECK);
                // The drake flies on over the bow and turns around beside the ship
                me->m_Events.AddEventAtOffset([this]()
                {
                    if (!me->IsAlive())
                        return;

                    float const x = DeckCenterPosition.GetPositionX();
                    float const y = DeckCenterPosition.GetPositionY();
                    FlyAlongPath(me, POINT_HOVER, { me->GetPosition(), Position(x - 32.f, y + 16.f * _side, 169.f), Position(x - 38.f, y + 52.f * _side, 167.f), GetPosition(75.f, 158.f) }, DrakeSpeed, GetHoverOrientation());
                }, 200ms);
                break;
            case POINT_HOVER:
                me->SetFacingTo(GetHoverOrientation());
                _events.RescheduleEvent(EVENT_TWILIGHT_BARRAGE, 2s, 5s);
                break;
            default:
                break;
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_HARPOON || !me->IsAlive())
            return;

        _harpooned = true;
        me->GetMotionMaster()->MovePoint(POINT_HARPOONED, GetPosition(38.f, 154.f), false, DrakeSpeed);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_harpooned && !me->HasAura(SPELL_HARPOON))
        {
            _harpooned = false;
            MoveToHoverPosition();
        }

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TWILIGHT_BARRAGE:
                    if (!_announced)
                    {
                        _announced = true;
                        Talk(SAY_ANNOUNCE_TWILIGHT_BARRAGE);
                    }
                    me->CastSpell(GetRandomDeckPosition(), SPELL_TWILIGHT_BARRAGE);
                    _events.Repeat(8s, 12s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    // The drakes look at the ship
    float GetHoverOrientation() const { return _side > 0.f ? 4.712389f : 1.570796f; }

    Position GetPosition(float distance, float height) const
    {
        return Position(DeckCenterPosition.GetPositionX() + 12.f * _side, DeckCenterPosition.GetPositionY() + distance * _side, height);
    }

    void MoveToHoverPosition()
    {
        if (me->IsAlive())
            me->GetMotionMaster()->MovePoint(POINT_HOVER, GetPosition(75.f, 158.f), false, DrakeSpeed);
    }

    EventMap _events;
    float const _side;
    bool _announced;
    bool _harpooned;
};

// 56848 - Twilight Elite Slayer, 56854 - Twilight Elite Dreadblade
struct npc_blackhorn_twilight_elite : public ScriptedAI
{
    npc_blackhorn_twilight_elite(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_JUMP_TO_DECK)
            return;

        Position const position(me->GetPositionX(), me->GetPositionY(), DeckCenterPosition.GetPositionZ(), me->GetOrientation());
        me->ExitVehicle(&position);
        me->SetHomePosition(position);
        _events.ScheduleEvent(EVENT_LANDED, 1s + 500ms);
    }

    // The encounter ends when Blackhorn leaves the fight
    void EnterEvadeMode(EvadeReason why) override
    {
        if (Creature* blackhorn = _instance->GetCreature(DATA_WARMASTER_BLACKHORN))
            if (blackhorn->IsAlive() && blackhorn->IsEngaged() && !blackhorn->IsInEvadeMode())
                return;

        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (!me->HasReactState(REACT_PASSIVE) && !UpdateVictim())
            return;

        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_CHARGING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LANDED:
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
                    me->SetReactState(REACT_AGGRESSIVE);
                    DoZoneInCombat();
                    _events.ScheduleEvent(EVENT_BLADE_RUSH, 10s, 15s);
                    _events.ScheduleEvent(EVENT_MELEE_ATTACK, 5s, 8s);
                    break;
                case EVENT_BLADE_RUSH:
                {
                    // Prefers players who are far away
                    Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit* target)
                    {
                        return target->GetTypeId() == TYPEID_PLAYER && !me->IsWithinDist(target, 10.f) && IsOnDeck(*target);
                    });
                    if (!target)
                        target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.f, true);
                    if (target)
                    {
                        _bladeRushDestination = target->GetPosition();
                        me->CastSpell(_bladeRushDestination, SPELL_BLADE_RUSH);
                    }
                    _events.Repeat(IsHeroic() ? 15s + 500ms : 20s, IsHeroic() ? 20s : 25s);
                    break;
                }
                case EVENT_MELEE_ATTACK:
                    if (me->GetVictim() && me->IsWithinMeleeRange(me->GetVictim()))
                    {
                        DoCastVictim(me->GetEntry() == NPC_TWILIGHT_ELITE_SLAYER ? SPELL_BRUTAL_STRIKE : SPELL_DEGENERATION);
                        _events.Repeat(8s + 500ms, 9s + 500ms);
                    }
                    else
                        _events.Repeat(1s);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!me->HasReactState(REACT_PASSIVE))
            DoMeleeAttackIfReady();
    }

    Position const& GetBladeRushDestination() const { return _bladeRushDestination; }

private:
    InstanceScript* const _instance;
    EventMap _events;
    Position _bladeRushDestination;
};

// 56922 - Twilight Infiltrator
struct npc_blackhorn_twilight_infiltrator : public NullCreatureAI
{
    npc_blackhorn_twilight_infiltrator(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->setActive(true);
        me->GetMotionMaster()->MovePoint(POINT_DROP_PASSENGER, InfiltratorDropPosition, false, DrakeSpeed);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_DROP_PASSENGER:
                Talk(SAY_ANNOUNCE_SAPPER);
                if (Vehicle* vehicle = me->GetVehicleKit())
                    if (Unit* sapper = vehicle->GetPassenger(SEAT_RIDER))
                        if (Creature* creature = sapper->ToCreature())
                            creature->AI()->DoAction(ACTION_JUMP_TO_DECK);
                me->m_Events.AddEventAtOffset([this]() { me->GetMotionMaster()->MovePoint(POINT_RETREAT, InfiltratorRetreatPosition, false, DrakeSpeed); }, 500ms);
                break;
            case POINT_RETREAT:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }
};

// 56923 - Twilight Sapper
struct npc_blackhorn_twilight_sapper : public ScriptedAI
{
    npc_blackhorn_twilight_sapper(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_JUMP_TO_DECK)
            return;

        me->ExitVehicle(&SapperDropPosition);
        _events.ScheduleEvent(EVENT_RUN_TO_BRIDGE, 1s + 500ms);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // The AI of a creature which died in combat is still updated
    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->GetMotionMaster()->Clear();
        me->StopMoving();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_RUN_TO_BRIDGE:
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
                    DoCastSelf(SPELL_SMOKE_BOMB, true);
                    me->GetMotionMaster()->MovePoint(POINT_BRIDGE, BridgePosition);
                    _events.ScheduleEvent(EVENT_CHECK_BRIDGE, 1s);
                    break;
                case EVENT_CHECK_BRIDGE:
                    if (me->GetExactDist2d(BridgePosition) < 4.f)
                    {
                        if (Creature* swayze = _instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                            swayze->AI()->Talk(SAY_SWAYZE_SAPPER);
                        DoCastAOE(SPELL_DETONATE);
                        break;
                    }

                    // He has been stopped or pushed away
                    if (!me->isMoving() && !me->HasUnitState(UNIT_STATE_NOT_MOVE))
                        me->GetMotionMaster()->MovePoint(POINT_BRIDGE, BridgePosition);
                    _events.Repeat(500ms);
                    break;
                default:
                    break;
            }
        }
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
};

// 56681 - Skyfire Harpoon Gun
struct npc_blackhorn_skyfire_harpoon_gun : public NullCreatureAI
{
    npc_blackhorn_skyfire_harpoon_gun(Creature* creature) : NullCreatureAI(creature) { }

    void DoAction(int32 action) override
    {
        // The gun is busy with a drake or it is being reloaded
        if (action == ACTION_FIRE_HARPOON && _events.Empty())
            _events.ScheduleEvent(EVENT_HARPOON, 1ms);
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_HARPOON)
            return;

        _drakeGUID = target->GetGUID();
        _events.RescheduleEvent(EVENT_RELEASE_HARPOON, me->GetMap()->IsHeroic() ? 20s : 25s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        // The rope is free again when the drake died
        if (!_drakeGUID.IsEmpty())
        {
            Creature* drake = ObjectAccessor::GetCreature(*me, _drakeGUID);
            if (!drake || !drake->IsAlive())
            {
                _drakeGUID.Clear();
                Reload();
            }
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_HARPOON:
                    // The gun can not reach the drakes on the other side of the ship
                    for (uint32 entry : { NPC_TWILIGHT_ASSAULT_DRAKE_1, NPC_TWILIGHT_ASSAULT_DRAKE_2 })
                    {
                        if (Creature* drake = me->FindNearestCreature(entry, 80.f))
                        {
                            if (!drake->HasAura(SPELL_HARPOON) && (drake->GetPositionY() > DeckCenterPosition.GetPositionY()) == (me->GetPositionY() > DeckCenterPosition.GetPositionY()))
                            {
                                me->SetFacingToObject(drake);
                                DoCast(drake, SPELL_HARPOON);
                                // In case that the harpoon misses
                                _events.ScheduleEvent(EVENT_HARPOON, 5s);
                                break;
                            }
                        }
                    }
                    break;
                case EVENT_RELEASE_HARPOON:
                    if (Creature* drake = ObjectAccessor::GetCreature(*me, _drakeGUID))
                    {
                        drake->RemoveAurasDueToSpell(SPELL_HARPOON, me->GetGUID());
                        drake->AI()->Talk(SAY_ANNOUNCE_BREAK_FREE);
                    }
                    _drakeGUID.Clear();
                    Reload();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void Reload()
    {
        _events.Reset();
        DoCastSelf(SPELL_RELOADING);
        _events.ScheduleEvent(EVENT_HARPOON, 11s);
    }

    EventMap _events;
    ObjectGuid _drakeGUID;
};

// 56598 - The Skyfire
struct npc_blackhorn_the_skyfire : public NullCreatureAI
{
    npc_blackhorn_the_skyfire(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()), _heavilyDamaged(false) { }

    void JustAppeared() override
    {
        me->setRegeneratingHealth(false);
        me->setActive(true);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_TWILIGHT_BARRAGE_SHIP)
            _instance->DoUpdateWorldState(WORLD_STATE_ID_DECK_DEFENDER, 1);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        Creature* blackhorn = _instance->GetCreature(DATA_WARMASTER_BLACKHORN);
        if (!blackhorn || _instance->GetBossState(DATA_WARMASTER_BLACKHORN) != IN_PROGRESS)
        {
            damage = 0;
            return;
        }

        if (damage >= me->GetHealth())
        {
            damage = me->GetHealth() - 1;
            blackhorn->AI()->DoAction(ACTION_SKYFIRE_DESTROYED);
            return;
        }

        if (me->HealthAbovePct(30))
            _heavilyDamaged = false;
        if (!_heavilyDamaged && me->HealthBelowPctDamaged(30, damage))
        {
            _heavilyDamaged = true;
            if (Creature* swayze = _instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                swayze->AI()->Talk(SAY_SWAYZE_HEAVY_DAMAGE);
        }

        // Structural damage sets the deck on fire
        if (me->GetMap()->IsHeroic() && damage > me->CountPctFromMaxHealth(2))
        {
            Talk(SAY_ANNOUNCE_DECK_FIRE);
            blackhorn->AI()->DoAction(ACTION_START_DECK_FIRE);
        }
    }

private:
    InstanceScript* const _instance;
    bool _heavilyDamaged;
};

// 57190 - Engine Stalker
struct npc_blackhorn_engine_stalker : public NullCreatureAI
{
    npc_blackhorn_engine_stalker(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->SetDisableGravity(true);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_TWILIGHT_EXPLOSION)
            DoCastSelf(SPELL_ENGINE_FIRE, true);
    }
};

// 57268 - Twilight Flames
struct npc_blackhorn_twilight_flames : public NullCreatureAI
{
    npc_blackhorn_twilight_flames(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        DoCastSelf(SPELL_TWILIGHT_FLAMES_AURA, true);
        me->DespawnOrUnsummon(30s);
    }
};

// 57920 - Deck Fire Controller
struct npc_blackhorn_deck_fire : public NullCreatureAI
{
    npc_blackhorn_deck_fire(Creature* creature) : NullCreatureAI(creature), _instance(creature->GetInstanceScript()) { }

    void JustAppeared() override
    {
        me->CastSpell(me->GetPosition(), SPELL_DECK_FIRE_VISUAL, true);
        _events.ScheduleEvent(EVENT_BURN, 1s);
        _events.ScheduleEvent(EVENT_SPREAD, 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* blackhorn = _instance->GetCreature(DATA_WARMASTER_BLACKHORN);
            if (!blackhorn)
                return;

            switch (eventId)
            {
                case EVENT_BURN:
                    me->GetMap()->DoOnPlayers([this, blackhorn](Player* player)
                    {
                        if (player->IsAlive() && !player->IsGameMaster() && me->GetExactDist2d(player) < DeckFireRadius)
                            blackhorn->CastSpell(player, SPELL_DECK_FIRE, true);
                    });
                    _events.Repeat(1s);
                    break;
                case EVENT_SPREAD:
                {
                    float const angle = frand(0.f, 2.f * float(M_PI));
                    Position const position(me->GetPositionX() + DeckFireRadius * std::cos(angle), me->GetPositionY() + DeckFireRadius * std::sin(angle), me->GetPositionZ());
                    if (boss_warmaster_blackhorn* blackhornAI = CAST_AI(boss_warmaster_blackhorn, blackhorn->AI()))
                        blackhornAI->StartDeckFire(position);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
};

// 55870 - Sky Captain Swayze
struct npc_dragon_soul_sky_captain_swayze : public ScriptedAI
{
    npc_dragon_soul_sky_captain_swayze(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    bool GossipHello(Player* player) override
    {
        uint32 const menuId = _instance->GetBossState(DATA_WARMASTER_BLACKHORN) == DONE ? GOSSIP_MENU_SWAYZE_AFTER_FIGHT : GOSSIP_MENU_SWAYZE_BEFORE_FIGHT;
        InitGossipMenuFor(player, menuId);
        if (CanStartEvent() || CanLeaveShip())
            AddGossipItemFor(player, menuId, player->GetTeam() == ALLIANCE ? GOSSIP_OPTION_ALLIANCE : GOSSIP_OPTION_HORDE, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(menuId, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (CanStartEvent())
        {
            Talk(SAY_SWAYZE_START_EVENT);
            if (Creature* blackhorn = me->GetMap()->SummonCreature(BOSS_WARMASTER_BLACKHORN, GorionaSummonPosition))
                blackhorn->setActive(true); // He starts far away from all players
        }
        else if (CanLeaveShip() && _instance->GetBossState(DATA_SPINE_OF_DEATHWING) == DONE)
        {
            // Deathwing has fallen into the Maelstrom, nothing is left on his back
            player->CastSpell(player, SPELL_TELEPORT_MAELSTROM, true);
            if (_instance->GetBossState(DATA_MADNESS_OF_DEATHWING) == DONE)
                player->CastSpell(player, SPELL_CALM_MAELSTROM_SKYBOX, true);
        }
        else if (CanLeaveShip())
        {
            // The whole raid jumps onto the back of Deathwing
            me->GetMap()->DoOnPlayers([this](Player* target)
            {
                if (!target->IsAlive() || !me->IsWithinDist(target, 150.f))
                    return;

                target->CastSpell(target, SPELL_TELEPORT_DEATHWINGS_BACK, true);
                target->m_Events.AddEventAtOffset([target]() { target->CastSpell(target, SPELL_PARACHUTE, true); }, 500ms);
            });
            DoCastAOE(SPELL_PLAY_MOVIE_DEATHWING_2, true);
        }
        return true;
    }

private:
    bool CanStartEvent() const
    {
        return _instance->GetBossState(DATA_ULTRAXION) == DONE && _instance->GetBossState(DATA_WARMASTER_BLACKHORN) != DONE
            && !_instance->GetCreature(DATA_WARMASTER_BLACKHORN) && !_instance->IsEncounterInProgress();
    }

    bool CanLeaveShip() const
    {
        return _instance->GetBossState(DATA_WARMASTER_BLACKHORN) == DONE && !_instance->IsEncounterInProgress();
    }

    InstanceScript* const _instance;
};

// 55870 - Sky Captain Swayze, on the ship beside Wyrmrest Temple
struct npc_dragon_soul_sky_captain_swayze_docked : public ScriptedAI
{
    npc_dragon_soul_sky_captain_swayze_docked(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()) { }

    bool GossipHello(Player* player) override
    {
        InitGossipMenuFor(player, GOSSIP_MENU_SWAYZE_BEFORE_FIGHT);
        if (CanDepart())
            AddGossipItemFor(player, GOSSIP_MENU_SWAYZE_BEFORE_FIGHT, player->GetTeam() == ALLIANCE ? GOSSIP_OPTION_ALLIANCE : GOSSIP_OPTION_HORDE, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_SWAYZE_BEFORE_FIGHT, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (CanDepart())
            player->CastSpell(player, SPELL_TELEPORT_SKYFIRE, true);
        return true;
    }

private:
    bool CanDepart() const
    {
        return _instance->GetBossState(DATA_WARMASTER_BLACKHORN) != IN_PROGRESS;
    }

    InstanceScript* const _instance;
};

// 106401, 108862, 109226, 109227 - Twilight Onslaught
// 107439, 109203, 109204, 109205 - Twilight Barrage
class spell_blackhorn_split_damage : public SpellScript
{
public:
    spell_blackhorn_split_damage(uint32 shipSpellId, bool shipIsAlwaysHit) : _shipSpellId(shipSpellId), _shipIsAlwaysHit(shipIsAlwaysHit) { }

private:
    void CountTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        _targetCount = targets.size();
    }

    int32 GetDamageShare(int32 damage) const
    {
        size_t const shares = _targetCount + (_shipIsAlwaysHit ? 1 : 0);
        return shares ? damage / int32(shares) : damage;
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        SetHitDamage(GetDamageShare(GetHitDamage()));
    }

    void DamageShip()
    {
        if (_targetCount && !_shipIsAlwaysHit)
            return;

        Unit* caster = GetCaster();
        int32 const damage = GetDamageShare(GetSpellInfo()->Effects[EFFECT_0].CalcValue(caster));
        caster->CastSpell(nullptr, _shipSpellId, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, damage));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_blackhorn_split_damage::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_blackhorn_split_damage::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        AfterCast.Register(&spell_blackhorn_split_damage::DamageShip);
    }

    uint32 const _shipSpellId;
    bool const _shipIsAlwaysHit;
    size_t _targetCount = 0;
};

// 107583 - Twilight Explosion
class spell_blackhorn_twilight_explosion : public SpellScript
{
    // Every engine has its own missile
    void SelectEngine(WorldObject*& target)
    {
        if (ObjectGuid const* guid = std::any_cast<ObjectGuid>(&GetSpell()->m_customArg))
            target = ObjectAccessor::GetCreature(*GetCaster(), *guid);
    }

    void Register() override
    {
        OnObjectTargetSelect.Register(&spell_blackhorn_twilight_explosion::SelectEngine, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// 107595, 109013, 109014, 109015 - Blade Rush
class spell_blackhorn_blade_rush : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Creature* caster = GetCaster()->ToCreature();
        npc_blackhorn_twilight_elite const* casterAI = caster ? CAST_AI(npc_blackhorn_twilight_elite, caster->AI()) : nullptr;
        if (!casterAI)
        {
            targets.clear();
            return;
        }

        // Everybody between the caster and the destination gets hit
        Position const& destination = casterAI->GetBladeRushDestination();
        targets.remove_if([caster, &destination](WorldObject* target)
        {
            return target->GetExactDist2d(destination) > 4.f && target->GetExactDist2d(caster) > 4.f && !target->IsInBetween(caster->GetPosition(), destination, 4.f);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_blackhorn_blade_rush::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 108045 - Vengeance
class spell_blackhorn_vengeance : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        if (AuraEffect* damageBonus = GetEffect(EFFECT_0))
            damageBonus->ChangeAmount(100 - int32(GetTarget()->GetHealthPct()));
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_blackhorn_vengeance::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// 110214, 110598 - Consuming Shroud
class spell_blackhorn_consuming_shroud : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER; });
        Trinity::Containers::RandomResize(targets, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_blackhorn_consuming_shroud::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_blackhorn_consuming_shroud_AuraScript : public AuraScript
{
    void CalculatePeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 1 * IN_MILLISECONDS;
    }

    void AfterApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        _remainingEnergy = aurEff->GetAmount();
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        // The absorbed healing hits the allies of the target
        ReleaseEnergy(_remainingEnergy - aurEff->GetAmount());
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The remaining energy is released when the target dies
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByDeath | AuraRemoveFlags::ByEnemySpell))
            ReleaseEnergy(_remainingEnergy);
    }

    void ReleaseEnergy(int32 energy)
    {
        if (energy <= 0)
            return;

        _remainingEnergy -= energy;
        GetTarget()->CastSpell(nullptr, SPELL_CONSUMING_SHROUD_DAMAGE, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, energy));
    }

    void Register() override
    {
        DoEffectCalcPeriodic.Register(&spell_blackhorn_consuming_shroud_AuraScript::CalculatePeriodic, EFFECT_0, SPELL_AURA_SCHOOL_HEAL_ABSORB);
        AfterEffectApply.Register(&spell_blackhorn_consuming_shroud_AuraScript::AfterApply, EFFECT_0, SPELL_AURA_SCHOOL_HEAL_ABSORB, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_blackhorn_consuming_shroud_AuraScript::HandlePeriodic, EFFECT_0, SPELL_AURA_SCHOOL_HEAL_ABSORB);
        AfterEffectRemove.Register(&spell_blackhorn_consuming_shroud_AuraScript::AfterRemove, EFFECT_0, SPELL_AURA_SCHOOL_HEAL_ABSORB, AURA_EFFECT_HANDLE_REAL);
    }

    int32 _remainingEnergy = 0;
};
}

// 106054 - Single-Target Teleport - to Deathwing's Back
class spell_blackhorn_teleport_deathwings_back : public SpellScript
{
    // The random point is searched on a path which starts at the caster. Deathwing is far away from
    // the ship, so everybody would stay on the deck
    void SelectDestination(SpellDestination& dest)
    {
        SpellTargetPosition const* center = sSpellMgr->GetSpellTargetPosition(GetSpellInfo()->Id, EFFECT_0);
        if (!center)
            return;

        float const angle = frand(0.f, float(2 * M_PI));
        float const distance = frand(0.f, GetSpellInfo()->Effects[EFFECT_1].CalcRadius(nullptr, SpellTargetIndex::TargetB));
        dest = SpellDestination(center->target_X + std::cos(angle) * distance, center->target_Y + std::sin(angle) * distance, center->target_Z, center->target_Orientation, center->target_mapId);
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_blackhorn_teleport_deathwings_back::SelectDestination, EFFECT_1, TARGET_DEST_DEST_RANDOM);
    }
};

void AddSC_boss_warmaster_blackhorn()
{
    using namespace DragonSoul;
    using namespace DragonSoul::WarmasterBlackhorn;
    RegisterDragonSoulCreatureAI(boss_warmaster_blackhorn);
    RegisterDragonSoulCreatureAI(npc_blackhorn_goriona);
    RegisterDragonSoulCreatureAI(npc_blackhorn_twilight_assault_drake);
    RegisterDragonSoulCreatureAI(npc_blackhorn_twilight_elite);
    RegisterDragonSoulCreatureAI(npc_blackhorn_twilight_infiltrator);
    RegisterDragonSoulCreatureAI(npc_blackhorn_twilight_sapper);
    RegisterDragonSoulCreatureAI(npc_blackhorn_skyfire_harpoon_gun);
    RegisterDragonSoulCreatureAI(npc_blackhorn_the_skyfire);
    RegisterDragonSoulCreatureAI(npc_blackhorn_engine_stalker);
    RegisterDragonSoulCreatureAI(npc_blackhorn_twilight_flames);
    RegisterDragonSoulCreatureAI(npc_blackhorn_deck_fire);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_sky_captain_swayze);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_sky_captain_swayze_docked);
    RegisterSpellScriptWithArgs(spell_blackhorn_split_damage, "spell_blackhorn_twilight_onslaught", uint32(SPELL_TWILIGHT_ONSLAUGHT_SHIP), true);
    RegisterSpellScriptWithArgs(spell_blackhorn_split_damage, "spell_blackhorn_twilight_barrage", uint32(SPELL_TWILIGHT_BARRAGE_SHIP), false);
    RegisterSpellScript(spell_blackhorn_twilight_explosion);
    RegisterSpellScript(spell_blackhorn_blade_rush);
    RegisterSpellScript(spell_blackhorn_vengeance);
    RegisterSpellAndAuraScriptPair(spell_blackhorn_consuming_shroud, spell_blackhorn_consuming_shroud_AuraScript);
    RegisterSpellScript(spell_blackhorn_teleport_deathwings_back);
}
