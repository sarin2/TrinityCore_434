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
#include "GameTime.h"
#include "GridDefines.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "PoolMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WaypointManager.h"

/*
 * Aeonaxx: friendly until a player climbs on his back. He then flies round the Temple of Earth and through the north of Deepholm
 * while the player has to kill him, his whelps attack the player. He never strikes back himself. When he loses his rider he is gone,
 * a killed Aeonaxx falls to the ground and the rider gets a parachute.
 * Blood Seeker shares his places and his respawn time. He leaves after a few seconds, also when nobody is there to see him.
 */

namespace Deepholm::Aeonaxx
{
enum Creatures
{
    NPC_AEONAXX                     = 50062,
    NPC_AEONAXX_HOSTILE             = 51236,
    NPC_YOUNG_STONE_DRAKE           = 44038,
    NPC_BLOOD_SEEKER                = 3868
};

enum Spells
{
    // Aeonaxx
    SPELL_SUMMON_AEONAXX_WHELPS     = 94652,
    SPELL_RIDE_VEHICLE              = 94654,
    SPELL_PARACHUTE                 = 45472,

    // Young Stone Drake
    SPELL_WHELP_DAMAGE_REDUCTION    = 94658,
    SPELL_FIREBALL                  = 11985,

    // Blood Seeker
    SPELL_EXPOSE_WEAKNESS           = 7140
};

enum Texts
{
    WHISPER_KILL_AEONAXX            = 0
};

enum MovePoints
{
    POINT_ASCENT                    = 1
};

enum Misc
{
    PATH_FLIGHT                     = NPC_AEONAXX * 10,
    SEAT_BACK                       = 0,
    MAX_WHELPS                      = 20
};

constexpr uint32 CIRCLE_POINTS       = 12;
constexpr uint32 ASCENT_TURNS       = 2;
constexpr float CIRCLE_RADIUS       = 20.f;
constexpr float ASCENT_HEIGHT       = 30.f;
constexpr float FLIGHT_VELOCITY     = 8.f;
constexpr float WHELP_MAX_VELOCITY  = 24.f;
constexpr float WHELP_DISTANCE      = 3.f;
constexpr float COMBAT_RANGE        = 100.f;

// Both creatures rise in small circles above their place and stay there
struct CirclingCreatureAI : public ScriptedAI
{
    CirclingCreatureAI(Creature* creature) : ScriptedAI(creature), _place(creature->GetHomePosition()) { }

    void StartCircling()
    {
        Position const& home = _place;
        std::vector<Position> path;
        float const angle = home.GetOrientation();
        for (uint32 i = 1; i <= CIRCLE_POINTS * ASCENT_TURNS; ++i)
        {
            float const progress = float(i) / (CIRCLE_POINTS * ASCENT_TURNS);
            float const step = angle + float(M_PI) * 2.f * float(i) / CIRCLE_POINTS;
            path.emplace_back(home.GetPositionX() + std::cos(step) * CIRCLE_RADIUS, home.GetPositionY() + std::sin(step) * CIRCLE_RADIUS, home.GetPositionZ() + ASCENT_HEIGHT * progress);
        }

        me->GetMotionMaster()->MoveSmoothPath(POINT_ASCENT, path.data(), path.size(), false, true, FLIGHT_VELOCITY);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != EFFECT_MOTION_TYPE || pointId != POINT_ASCENT || !CanCircle())
            return;

        Position const& home = _place;
        me->GetMotionMaster()->MoveCirclePath(home.GetPositionX(), home.GetPositionY(), home.GetPositionZ() + ASCENT_HEIGHT, CIRCLE_RADIUS, false, CIRCLE_POINTS, FLIGHT_VELOCITY);
    }

    virtual bool CanCircle() const { return me->IsAlive() && !me->IsEngaged(); }

private:
    Position const _place;
};

struct npc_deepholm_aeonaxx : public CirclingCreatureAI
{
    npc_deepholm_aeonaxx(Creature* creature) : CirclingCreatureAI(creature), _summons(creature), _checkTimer(0), _mounted(false), _leaving(false) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK); // no row in npc_spellclick_spells, see OnSpellClick
        StartCircling();
    }

    void AttackStart(Unit* /*victim*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    bool CanCircle() const override { return CirclingCreatureAI::CanCircle() && !_mounted; }

    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !player->IsAlive() || !CanBeMounted(me))
            return;

        // Everybody comes on another flying mount or in flight form, but the spell cannot be cast from there: a click of the usual kind would only bring an error
        if (player->GetShapeshiftForm() == FORM_FLIGHT || player->GetShapeshiftForm() == FORM_FLIGHT_EPIC)
            player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);

        player->CastSpell(me, SPELL_RIDE_VEHICLE, TRIGGERED_IGNORE_CASTER_MOUNTED_OR_ON_VEHICLE);
    }

    // Somebody who has clicked a moment ago is not on his back yet, but his aura is there
    static bool CanBeMounted(Creature const* aeonaxx)
    {
        return aeonaxx->GetEntry() == NPC_AEONAXX && aeonaxx->IsAlive() && aeonaxx->GetVehicleKit() && !aeonaxx->GetVehicleKit()->IsVehicleInUse()
            && !aeonaxx->HasAuraType(SPELL_AURA_CONTROL_VEHICLE);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (apply)
        {
            Player* player = passenger->ToPlayer();
            if (_mounted || seatId != SEAT_BACK || !player)
                return;

            StartFight(player);
        }
        else if (_mounted && passenger->GetGUID() == _riderGUID)
        {
            if (!me->IsAlive())
            {
                if (passenger->IsAlive())
                    passenger->CastSpell(passenger, SPELL_PARACHUTE, true);
            }
            else
                Leave();
        }
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);

        // The whelps pile up until the rider has killed them, nobody bears so many
        if (_summons.size() > MAX_WHELPS)
        {
            summon->DespawnOrUnsummon();
            return;
        }

        if (TempSummon* whelp = summon->ToTempSummon())
            whelp->SetTempSummonType(TEMPSUMMON_DEAD_DESPAWN);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        summon->DespawnOrUnsummon(5s);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        // The fight only ends with the ride. Everything that happens before is caught up in UpdateAI
        if (!_mounted)
            me->GetCombatManager().EndAllCombat();
    }

    void JustDied(Unit* /*killer*/) override
    {
        // This aura does not end with his death
        me->RemoveAurasDueToSpell(SPELL_SUMMON_AEONAXX_WHELPS);
        _summons.DespawnAll();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_mounted || _leaving || !me->IsAlive())
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Player* rider = GetRider();
        if (!rider || !rider->IsAlive())
        {
            Leave();
            return;
        }

        // The rider crosses the borders of other phases on his flight
        if (!me->GetPhaseShift().CanSee(rider->GetPhaseShift()))
            InheritPhases(rider);

        if (!me->IsInCombatWith(rider))
            me->EngageWithTarget(rider);

        // Other players who have attacked him stay behind
        me->GetCombatManager().EndCombatBeyondRange(COMBAT_RANGE);

        // Crowd control stops the flight
        if (me->movespline->Finalized() && !me->HasUnitState(UNIT_STATE_NOT_MOVE))
            StartFlight();
    }

private:
    Player* GetRider() const
    {
        if (Vehicle* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(SEAT_BACK))
                if (passenger->GetGUID() == _riderGUID)
                    return passenger->ToPlayer();

        return nullptr;
    }

    void InheritPhases(Player* rider)
    {
        PhasingHandler::InheritPhaseShift(me, rider);
        me->UpdateObjectVisibility();
        for (ObjectGuid const& guid : _summons)
            if (Creature* whelp = ObjectAccessor::GetCreature(*me, guid))
            {
                PhasingHandler::InheritPhaseShift(whelp, rider);
                whelp->UpdateObjectVisibility();
            }
    }

    void StartFight(Player* rider)
    {
        _mounted = true;
        _riderGUID = rider->GetGUID();
        _checkTimer = 1000;

        Talk(WHISPER_KILL_AEONAXX, rider);

        // His portrait turns from the silver into the golden dragon
        me->UpdateEntry(NPC_AEONAXX_HOSTILE);
        me->SetReactState(REACT_PASSIVE);
        me->SetFaction(FACTION_MONSTER);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->setActive(true);
        InheritPhases(rider);

        me->EngageWithTarget(rider);
        DoCastSelf(SPELL_SUMMON_AEONAXX_WHELPS, true);
        StartFlight();
    }

    void StartFlight()
    {
        WaypointPath const* route = sWaypointMgr->GetPath(PATH_FLIGHT);
        if (!route || route->Nodes.empty())
            return;

        size_t const size = route->Nodes.size();
        size_t first = 0;
        float nearest = std::numeric_limits<float>::max();
        for (size_t i = 0; i < size; ++i)
        {
            float const distance = me->GetExactDist2dSq(route->Nodes[i].X, route->Nodes[i].Y);
            if (distance < nearest)
            {
                nearest = distance;
                first = i;
            }
        }

        // He joins the route at the first point ahead that he reaches without a steep dive or climb
        for (size_t i = 0; i < size; ++i, first = (first + 1) % size)
        {
            WaypointNode const& node = route->Nodes[first];
            float const distance = me->GetExactDist2d(node.X, node.Y);
            if (distance >= 40.f && distance >= std::fabs(node.Z - me->GetPositionZ()) * 1.5f)
                break;
        }

        std::vector<Position> path;
        path.reserve(size + 1);
        path.push_back(me->GetPosition());
        for (size_t i = 0; i < size; ++i)
        {
            WaypointNode const& node = route->Nodes[(first + i) % size];
            path.emplace_back(node.X, node.Y, node.Z);
        }

        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveCyclicPath(path.data(), path.size(), false, true, FLIGHT_VELOCITY);
    }

    void Leave()
    {
        if (_leaving)
            return;

        _leaving = true;
        me->RemoveAurasDueToSpell(SPELL_SUMMON_AEONAXX_WHELPS);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        _summons.DespawnAll();
        me->DespawnOrUnsummon(1s);
    }

    SummonList _summons;
    ObjectGuid _riderGUID;
    uint32 _checkTimer;
    bool _mounted;
    bool _leaving;
};

struct npc_deepholm_young_stone_drake : public ScriptedAI
{
    npc_deepholm_young_stone_drake(Creature* creature) : ScriptedAI(creature), _slotAngle(0.f), _moveTimer(0), _castTimer(1000) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        _aeonaxxGUID = summoner->GetGUID();
        _slotAngle = frand(float(M_PI) * 0.5f, float(M_PI) * 1.5f); // beside and behind him
        DoCastSelf(SPELL_WHELP_DAMAGE_REDUCTION, true);
    }

    void AttackStart(Unit* /*victim*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_aeonaxxGUID.IsEmpty() || !me->IsAlive())
            return;

        Creature* aeonaxx = ObjectAccessor::GetCreature(*me, _aeonaxxGUID);
        Unit* rider = nullptr;
        if (aeonaxx && aeonaxx->IsAlive())
            if (Vehicle* vehicle = aeonaxx->GetVehicleKit())
                rider = vehicle->GetPassenger(SEAT_BACK);

        if (!rider || !rider->IsAlive())
        {
            _aeonaxxGUID.Clear();
            me->DespawnOrUnsummon(1s);
            return;
        }

        if (!me->IsInCombatWith(rider))
            me->EngageWithTarget(rider);

        if (me->HasUnitState(UNIT_STATE_NOT_MOVE | UNIT_STATE_LOST_CONTROL))
        {
            _moveTimer = 0;
            return;
        }

        if (_castTimer <= diff)
        {
            _castTimer = 3700;
            DoCast(rider, SPELL_FIREBALL);
            _moveTimer = 0; // the cast has stopped him
        }
        else
            _castTimer -= diff;

        if (_moveTimer <= diff)
        {
            _moveTimer = 1000;
            FlyBeside(aeonaxx, rider);
        }
        else
            _moveTimer -= diff;
    }

private:
    // He keeps his place beside the rider on the moving drake and casts at the same time
    void FlyBeside(Creature* aeonaxx, Unit* rider)
    {
        Position destination = rider->GetPosition();
        if (!aeonaxx->movespline->Finalized())
        {
            Movement::Location const now = aeonaxx->movespline->ComputePosition();
            Movement::Location const next = aeonaxx->movespline->ComputePosition(1000);
            destination.m_positionX += next.x - now.x;
            destination.m_positionY += next.y - now.y;
            destination.m_positionZ += next.z - now.z;
        }

        float const angle = aeonaxx->GetOrientation() + _slotAngle;
        destination.m_positionX += std::cos(angle) * WHELP_DISTANCE;
        destination.m_positionY += std::sin(angle) * WHELP_DISTANCE;

        float const distance = me->GetExactDist(destination);
        if (distance < 0.5f)
            return;

        Movement::MoveSplineInit init(me);
        init.MoveTo(destination.GetPositionX(), destination.GetPositionY(), destination.GetPositionZ(), false);
        init.SetFly();
        init.SetVelocity(std::min(std::max(distance, 1.f), WHELP_MAX_VELOCITY));
        init.SetFacing(rider);
        me->GetMotionMaster()->LaunchMoveSpline(std::move(init), 0, MOTION_SLOT_ACTIVE, EFFECT_MOTION_TYPE);
    }

    ObjectGuid _aeonaxxGUID;
    float _slotAngle;
    uint32 _moveTimer;
    uint32 _castTimer;
};

struct npc_deepholm_blood_seeker : public CirclingCreatureAI
{
    npc_deepholm_blood_seeker(Creature* creature) : CirclingCreatureAI(creature), _castTimer(0)
    {
        // The common respawn time must not wait until somebody comes near
        me->setActive(true);
    }

    void JustAppeared() override
    {
        // Killed or not, he is only there for a moment
        me->DespawnOrUnsummon(10s);
        StartCircling();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _castTimer = urand(5700, 5900);
    }

    void JustReachedHome() override
    {
        StartCircling();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        if (_castTimer <= diff)
        {
            _castTimer = urand(2000, 12100);
            DoCastVictim(SPELL_EXPOSE_WEAKNESS);
        }
        else
            _castTimer -= diff;

        DoMeleeAttackIfReady();
    }

private:
    uint32 _castTimer;
};

// 94654 - Ride Vehicle
class spell_deepholm_ride_aeonaxx : public SpellScript
{
    SpellCastResult CheckRide()
    {
        Creature* aeonaxx = GetExplTargetUnit() ? GetExplTargetUnit()->ToCreature() : nullptr;
        if (!aeonaxx || !npc_deepholm_aeonaxx::CanBeMounted(aeonaxx))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_deepholm_ride_aeonaxx::CheckRide);
    }
};

/*
 * The pool chooses a new creature although nobody is in Deepholm, but Blood Seeker only appears, and leaves again, when a player comes to his place.
 * He would hold the common respawn time for days. In a grid that is not loaded his few seconds are over at once.
 */
class world_map_deepholm : public WorldMapScript
{
public:
    world_map_deepholm() : WorldMapScript("world_map_deepholm", MAP_DEEPHOLM), _checkTimer(CHECK_INTERVAL) { }

    void OnCreate(Map* /*map*/) override
    {
        _spawnIds.clear();
        for (auto const& [spawnId, data] : sObjectMgr->GetAllCreatureData())
            if (data.id == NPC_BLOOD_SEEKER && data.mapId == MAP_DEEPHOLM)
                _spawnIds.push_back(spawnId);
    }

    void OnUpdate(Map* map, uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = CHECK_INTERVAL;

        for (ObjectGuid::LowType spawnId : _spawnIds)
        {
            if (!map->GetPoolData().IsSpawnedObject<Creature>(spawnId) || map->GetCreatureRespawnTime(spawnId))
                continue;

            CreatureData const* data = sObjectMgr->GetCreatureData(spawnId);
            if (!data || map->IsGridLoaded(data->spawnPoint) || map->GetCreatureBySpawnIdStore().count(spawnId))
                continue;

            map->SaveRespawnTime(SPAWN_TYPE_CREATURE, spawnId, data->id, GameTime::GetGameTime() + data->spawntimesecs, Trinity::ComputeGridCoord(data->spawnPoint.GetPositionX(), data->spawnPoint.GetPositionY()).GetId());
        }
    }

private:
    static constexpr uint32 MAP_DEEPHOLM = 646;
    static constexpr uint32 CHECK_INTERVAL = 30 * IN_MILLISECONDS;

    std::vector<ObjectGuid::LowType> _spawnIds;
    uint32 _checkTimer;
};
}

void AddSC_deepholm_aeonaxx()
{
    using namespace Deepholm::Aeonaxx;
    RegisterCreatureAI(npc_deepholm_aeonaxx);
    RegisterCreatureAI(npc_deepholm_young_stone_drake);
    RegisterCreatureAI(npc_deepholm_blood_seeker);
    RegisterSpellScript(spell_deepholm_ride_aeonaxx);
    new world_map_deepholm();
}
