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
#include "dragon_soul.h"
#include "GameObject.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MiscPackets.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include <array>
#include <deque>

namespace DragonSoul::SpineOfDeathwing
{
enum Spells
{
    // Deathwing
    SPELL_PLAY_MOVIE_DEATHWING_3        = 104574,
    SPELL_BLOOD_OF_DEATHWING            = 106201,
    SPELL_BLOOD_OF_NELTHARION           = 106213,

    // Corruption
    SPELL_SEARING_PLASMA_TARGETING      = 109379,
    SPELL_SEARING_PLASMA                = 105479,
    SPELL_FIERY_GRIP                    = 105490,

    // Spawner
    SPELL_GRASPING_TENDRILS             = 105563,

    // Corrupted Blood
    SPELL_BURST                         = 105219,
    SPELL_RESIDUE                       = 105223,
    SPELL_ABSORB_BLOOD_SEARCH           = 105241,
    SPELL_ABSORBED_BLOOD                = 105248,

    // Hideous Amalgamation
    SPELL_ABSORB_BLOOD                  = 105244,
    SPELL_SUPERHEATED_NUCLEUS           = 105834,
    SPELL_NUCLEAR_BLAST                 = 105845,
    SPELL_DEGRADATION                   = 106005,
    SPELL_BLOOD_CORRUPTION_DEATH        = 106199,
    SPELL_BLOOD_CORRUPTION_EARTH        = 106200,

    // Burning Tendons
    SPELL_PRY_ARMOR_LEFT                = 105363,
    SPELL_PRY_ARMOR_RIGHT               = 105385,
    SPELL_SEAL_ARMOR_LEFT               = 105847,
    SPELL_SEAL_ARMOR_RIGHT              = 105848,
    SPELL_ARMOR_BREACH_LEFT             = 105366,
    SPELL_ARMOR_BREACH_RIGHT            = 105384,
    SPELL_BURNING_BLOOD                 = 105408,

    // Player
    SPELL_PARACHUTE                     = 45472
};

enum Texts
{
    // Deathwing
    SAY_TAUNT                           = 1,
    SAY_ANNOUNCE_ROLL_LEFT              = 3,
    SAY_ANNOUNCE_ROLL_RIGHT             = 4,
    SAY_ANNOUNCE_ROLLS_LEFT             = 5,
    SAY_ANNOUNCE_ROLLS_RIGHT            = 6,
    SAY_ANNOUNCE_LEVELS_OUT             = 7,
    SAY_ANNOUNCE_BLAST_TOO_FAR          = 8,

    // Hideous Amalgamation
    SAY_ANNOUNCE_NUCLEAR_BLAST          = 0,

    // Sky Captain Swayze
    SAY_SWAYZE_TEAR_UP_THE_PLATES       = 8,
    SAY_SWAYZE_STOP_THE_DESTROYER       = 9
};

enum Events
{
    // Deathwing
    EVENT_TAUNT                         = 1,
    EVENT_SWAYZE_STOP_THE_DESTROYER,
    EVENT_CHECK_PLAYERS,
    EVENT_CHECK_BALANCE,
    EVENT_ROLL,
    EVENT_THROW_OFF,
    EVENT_LEVEL_OUT,
    EVENT_HIDEOUS_AMALGAMATION,
    EVENT_CORRUPTED_BLOOD,
    EVENT_REGROW_CORRUPTION,
    EVENT_EXPOSE_HOLES,

    // Hideous Amalgamation
    EVENT_BLOOD_CORRUPTION,
    EVENT_EXPLODE,

    // Burning Tendons
    EVENT_SEAL_ARMOR,
    EVENT_BURNING_BLOOD
};

enum Actions
{
    ACTION_OPEN_HOLE                    = 1,
    ACTION_CLOSE_HOLE                   = 2,

    // Sent to Deathwing with the guid of the creature
    ACTION_NUCLEAR_BLAST                = 3,
    ACTION_ARMOR_SEALED                 = 4
};

enum MovePoints
{
    POINT_HOLE                          = 1
};

enum class Side : uint8
{
    None,
    Left,
    Right
};

// The head of Deathwing points to positive y, his left side has the lower x
static constexpr float const SpineAxisX             = -13854.f;
static constexpr float const SpineAxisWidth         = 2.f;
static constexpr float const FallHeight             = 235.f;
static constexpr float const MaelstromJumpHeight    = 25.f;
static constexpr float const TornPlateDistance      = 13.5f;    // from the center of a plate to its rear edge
static constexpr float const NuclearBlastReach      = 12.f;
static constexpr uint8 const PlateCount             = 3;

Position const SpineCenterPosition                  = { -13854.f, -13625.f, 268.f };
Position const MaelstromArrivalPosition             = { -12094.6f, 12164.3f, -2.7352f, 5.75959f };
Position const GreaterCacheSummonPosition           = { -12089.f, 12170.f, -2.7f, 4.5f };

struct ArmorPlate
{
    uint32 GameObjectId;
    Position Center;
};

static std::array<ArmorPlate const, PlateCount> const ArmorPlates =
{{
    { GO_DEATHWING_BACK_PLATE_1, { -13855.f, -13636.f, 271.f, 1.570796f } },
    { GO_DEATHWING_BACK_PLATE_2, { -13855.f, -13616.f, 273.5f, 1.570796f } },
    { GO_DEATHWING_BACK_PLATE_3, { -13855.f, -13596.f, 276.f, 1.570796f } }
}};

struct Hole
{
    Position Location;
    uint32 CorruptionId;
    uint8 RequiredPlates;   // Number of torn plates which expose the hole
};

// The holes are a part of the model of the back. Four of them are open, each plate covers two more
static std::array<Hole const, 8> const Holes =
{{
    { { -13868.75f, -13666.5f, 261.8f, 0.f },           NPC_CORRUPTION_1, 0 },
    { { -13841.75f, -13666.25f, 262.2f, 3.141593f },    NPC_CORRUPTION_1, 0 },
    { { -13867.75f, -13654.f, 263.3f, 0.f },            NPC_CORRUPTION_2, 0 },
    { { -13842.5f, -13654.5f, 263.3f, 3.141593f },      NPC_CORRUPTION_3, 0 },
    { { -13868.f, -13638.f, 264.6f, 0.f },              NPC_CORRUPTION_2, 1 },
    { { -13841.f, -13634.f, 265.3f, 3.141593f },        NPC_CORRUPTION_3, 1 },
    { { -13870.25f, -13613.75f, 267.2f, 0.f },          NPC_CORRUPTION_2, 2 },
    { { -13839.5f, -13613.75f, 266.5f, 3.141593f },     NPC_CORRUPTION_3, 2 }
}};

// Deathwing speaks with the head which is a part of the map model
static void SendHeadAnimation(Creature* deathwing, uint8 animation)
{
    static constexpr uint8 const Unknown = 0;
    WorldPackets::Misc::MapObjEvents packet;
    packet.UniqueID = MAP_OBJ_ID_SPINE_OF_DEATHWING_HEAD;
    packet.Events = { 1, Unknown, animation, Unknown, Unknown, Unknown };
    deathwing->GetMap()->SendToPlayers(packet.Write());
}

static constexpr uint8 const HEAD_ANIMATION_TALK    = 60;
static constexpr uint8 const HEAD_ANIMATION_SCREAM  = 213;

static bool IsNearTheBack(Player const* player)
{
    return player->GetExactDist2d(SpineCenterPosition) < 250.f && !player->IsGameMaster();
}

static bool IsAttached(Unit const* unit)
{
    return unit->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_GRASPING_TENDRILS, unit))
        || unit->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_FIERY_GRIP, unit));
}

struct boss_spine_of_deathwing : public BossAI
{
    boss_spine_of_deathwing(Creature* creature) : BossAI(creature, DATA_SPINE_OF_DEATHWING), _isInProgress(false), _tornPlates(0), _rollSide(Side::None), _unbalancedChecks(0), _throws(0), _tendonHealthPct(100.f) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        me->SetDisplayId(me->GetCreatureTemplate()->Models.front().CreatureDisplayID);
        me->setActive(true);
        PrepareBack();
    }

    void JustEngagedWith(Unit* who) override
    {
        if (_isInProgress)
            return;

        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_SPINE_OF_DEATHWING) != IN_PROGRESS)
            return;

        _isInProgress = true;
        _dizzyRolls = 0;
        instance->DoUpdateWorldState(WORLD_STATE_ID_MAYBE_HE_WILL_GET_DIZZY, 0);

        if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
            swayze->AI()->Talk(SAY_SWAYZE_TEAR_UP_THE_PLATES);

        for (HoleState const& hole : _holes)
        {
            if (Creature* corruption = ObjectAccessor::GetCreature(*me, hole.Corruption))
            {
                corruption->SetReactState(REACT_AGGRESSIVE);
                corruption->AI()->DoZoneInCombat();
            }
        }

        events.ScheduleEvent(EVENT_SWAYZE_STOP_THE_DESTROYER, 11s);
        events.ScheduleEvent(EVENT_TAUNT, 32s);
        events.ScheduleEvent(EVENT_CHECK_PLAYERS, 500ms);
        events.ScheduleEvent(EVENT_CHECK_BALANCE, 5s);
        events.ScheduleEvent(EVENT_CORRUPTED_BLOOD, 5s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        _isInProgress = false;
        _EnterEvadeMode();
        summons.DespawnAll();
        RemovePlates();
        _DespawnAtEvade(10s);
    }

    // The armor protects Deathwing, his health only shows the number of torn plates
    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (attacker != me)
            damage = 0;
    }

    void JustDied(Unit* killer) override
    {
        _isInProgress = false;
        BossAI::JustDied(killer);
        SendHeadAnimation(me, HEAD_ANIMATION_SCREAM);
        SummonGreaterCache();

        // Nobody damages Deathwing himself, so his death alone rewards no one
        if (killer == me)
            if (Player* player = me->SelectNearestPlayer(500.f))
                player->RewardPlayerAndGroupAtKill(me, false);

        // The last plate flies away, then the film shows the fall of Deathwing into the Maelstrom
        me->m_Events.AddEventAtOffset([this]()
        {
            me->CastSpell(me, SPELL_PLAY_MOVIE_DEATHWING_3, true);
            instance->UpdateEncounterStateForSpellCast(SPELL_PLAY_MOVIE_DEATHWING_3, me);
            instance->SaveToDB();
            me->GetMap()->DoOnPlayers([](Player* player)
            {
                if (player->GetExactDist2d(SpineCenterPosition) > 250.f)
                    return;

                if (!player->IsAlive())
                {
                    player->NearTeleportTo(MaelstromArrivalPosition);
                    return;
                }

                // Everybody glides down to the first platform
                float const angle = frand(0.f, float(2 * M_PI));
                float const distance = frand(0.f, 5.f);
                player->NearTeleportTo(Position(MaelstromArrivalPosition.GetPositionX() + distance * std::cos(angle), MaelstromArrivalPosition.GetPositionY() + distance * std::sin(angle),
                    MaelstromArrivalPosition.GetPositionZ() + MaelstromJumpHeight, MaelstromArrivalPosition.GetOrientation()));
                player->m_Events.AddEventAtOffset([player]() { player->CastSpell(player, SPELL_PARACHUTE, true); }, 500ms);
            });
        }, 1s);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
        switch (summon->GetEntry())
        {
            case NPC_HIDEOUS_AMALGAMATION:
                instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, summon, 2);
                break;
            case NPC_BURNING_TENDONS_LEFT:
            case NPC_BURNING_TENDONS_RIGHT:
                instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, summon, 1);
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        BossAI::SummonedCreatureDespawn(summon);
        switch (summon->GetEntry())
        {
            case NPC_HIDEOUS_AMALGAMATION:
            case NPC_BURNING_TENDONS_LEFT:
            case NPC_BURNING_TENDONS_RIGHT:
                instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, summon);
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        switch (summon->GetEntry())
        {
            case NPC_CORRUPTION_1:
            case NPC_CORRUPTION_2:
            case NPC_CORRUPTION_3:
                OpenHole(summon->GetGUID());
                summon->DespawnOrUnsummon(3s);
                break;
            case NPC_BURNING_TENDONS_LEFT:
            case NPC_BURNING_TENDONS_RIGHT:
                summon->DespawnOrUnsummon(3s);
                TearPlate();
                break;
            case NPC_HIDEOUS_AMALGAMATION:
                instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, summon);
                break;
            default:
                break;
        }
    }

    void SetGUID(ObjectGuid const& guid, int32 action) override
    {
        Creature* sender = ObjectAccessor::GetCreature(*me, guid);
        if (!sender || !_isInProgress)
            return;

        switch (action)
        {
            case ACTION_NUCLEAR_BLAST:
                PryPlate(sender);
                break;
            case ACTION_ARMOR_SEALED:
                // The damage remains, the next explosion exposes the same tendons
                _tendonHealthPct = sender->GetHealthPct();
                _tendons.Clear();
                sender->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

    // The victims of a passive creature do not matter, Deathwing never leaves the fight on his own
    void UpdateAI(uint32 diff) override
    {
        if (!_isInProgress || !me->IsAlive())
            return;

        events.Update(diff);
        while (uint32 eventId = events.ExecuteEvent())
        {
            ExecuteEvent(eventId);
            if (!_isInProgress)
                return;
        }
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SWAYZE_STOP_THE_DESTROYER:
                if (Creature* swayze = instance->GetCreature(DATA_SKY_CAPTAIN_SWAYZE))
                    swayze->AI()->Talk(SAY_SWAYZE_STOP_THE_DESTROYER);
                break;
            case EVENT_TAUNT:
                Talk(SAY_TAUNT);
                SendHeadAnimation(me, HEAD_ANIMATION_TALK);
                events.Repeat(31s, 38s);
                break;
            case EVENT_CHECK_PLAYERS:
                if (!CheckPlayers())
                {
                    EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                    return;
                }
                events.Repeat(500ms);
                break;
            case EVENT_CHECK_BALANCE:
                CheckBalance();
                events.Repeat(1s);
                break;
            case EVENT_ROLL:
                events.CancelEvent(EVENT_CHECK_BALANCE);
                Talk(_rollSide == Side::Left ? SAY_ANNOUNCE_ROLLS_LEFT : SAY_ANNOUNCE_ROLLS_RIGHT);
                SendHeadAnimation(me, HEAD_ANIMATION_TALK);
                CountDizzyRolls();
                _throws = 0;
                events.ScheduleEvent(EVENT_THROW_OFF, 1ms);
                events.ScheduleEvent(EVENT_LEVEL_OUT, 5s);
                break;
            case EVENT_THROW_OFF:
                ThrowOff();
                if (++_throws < 4)
                    events.Repeat(750ms);
                break;
            case EVENT_LEVEL_OUT:
                LevelOut();
                events.ScheduleEvent(EVENT_CHECK_BALANCE, 5s);
                break;
            case EVENT_HIDEOUS_AMALGAMATION:
                if (_amalgamationHoles.empty())
                    break;

                DoSummon(NPC_HIDEOUS_AMALGAMATION, Holes[_amalgamationHoles.front()].Location, 0, TEMPSUMMON_MANUAL_DESPAWN);
                _amalgamationHoles.pop_front();
                break;
            case EVENT_CORRUPTED_BLOOD:
            {
                std::vector<size_t> openHoles = GetOpenHoles();
                if (!openHoles.empty())
                    DoSummon(NPC_CORRUPTED_BLOOD, Holes[Trinity::Containers::SelectRandomContainerElement(openHoles)].Location, 0, TEMPSUMMON_MANUAL_DESPAWN);
                // The defense becomes stronger with every plate
                events.Repeat(Milliseconds(8000 - 1500 * _tornPlates));
                break;
            }
            case EVENT_REGROW_CORRUPTION:
            {
                // At least one tentacle is left, otherwise no further amalgamation could appear
                std::vector<size_t> openHoles = GetOpenHoles();
                if (openHoles.empty() || openHoles.size() != _holes.size())
                    break;

                GrowCorruption(Trinity::Containers::SelectRandomContainerElement(openHoles));
                break;
            }
            case EVENT_EXPOSE_HOLES:
                ExposeHoles();
                break;
            default:
                break;
        }
    }

private:
    struct HoleState
    {
        ObjectGuid Spawner;
        ObjectGuid Corruption;
        bool IsOpen = false;
    };

    void PrepareBack()
    {
        _isInProgress = false;
        _tornPlates = 0;
        _rollSide = Side::None;
        _unbalancedChecks = 0;
        _tendonHealthPct = 100.f;
        _tendons.Clear();
        _holes.clear();
        _amalgamationHoles.clear();
        me->SetFullHealth();

        RemovePlates();
        for (size_t i = 0; i < ArmorPlates.size(); ++i)
        {
            Position const& center = ArmorPlates[i].Center;
            if (GameObject* plate = me->SummonGameObject(ArmorPlates[i].GameObjectId, center, QuaternionData::fromEulerAnglesZYX(center.GetOrientation(), 0.f, 0.f), 0))
                _plates[i] = plate->GetGUID();
        }

        ExposeHoles();
    }

    void RemovePlates()
    {
        for (ObjectGuid& guid : _plates)
        {
            if (GameObject* plate = me->GetMap()->GetGameObject(guid))
                plate->Delete();
            guid.Clear();
        }
    }

    // Every hole which was hidden by the torn plate gets covered by a new tentacle at once
    void ExposeHoles()
    {
        while (_holes.size() < Holes.size() && Holes[_holes.size()].RequiredPlates <= _tornPlates)
        {
            size_t const index = _holes.size();
            _holes.emplace_back();
            if (Creature* spawner = DoSummon(NPC_SPINE_SPAWNER, Holes[index].Location, 0, TEMPSUMMON_MANUAL_DESPAWN))
                _holes[index].Spawner = spawner->GetGUID();
            GrowCorruption(index);
        }
    }

    void GrowCorruption(size_t index)
    {
        HoleState& hole = _holes[index];
        hole.IsOpen = false;
        if (Creature* spawner = ObjectAccessor::GetCreature(*me, hole.Spawner))
            spawner->AI()->DoAction(ACTION_CLOSE_HOLE);

        if (Creature* corruption = DoSummon(Holes[index].CorruptionId, Holes[index].Location, 0, TEMPSUMMON_MANUAL_DESPAWN))
        {
            hole.Corruption = corruption->GetGUID();
            if (_isInProgress)
            {
                corruption->SetReactState(REACT_AGGRESSIVE);
                corruption->AI()->DoZoneInCombat();
            }
        }
    }

    void OpenHole(ObjectGuid const& corruptionGuid)
    {
        for (size_t i = 0; i < _holes.size(); ++i)
        {
            if (_holes[i].Corruption != corruptionGuid)
                continue;

            _holes[i].Corruption.Clear();
            _holes[i].IsOpen = true;
            if (Creature* spawner = ObjectAccessor::GetCreature(*me, _holes[i].Spawner))
                spawner->AI()->DoAction(ACTION_OPEN_HOLE);

            _amalgamationHoles.push_back(i);
            events.ScheduleEvent(EVENT_HIDEOUS_AMALGAMATION, 4s + 500ms);
        }

        if (GetOpenHoles().size() == _holes.size())
            events.RescheduleEvent(EVENT_REGROW_CORRUPTION, 15s);
    }

    std::vector<size_t> GetOpenHoles() const
    {
        std::vector<size_t> openHoles;
        for (size_t i = 0; i < _holes.size(); ++i)
            if (_holes[i].IsOpen)
                openHoles.push_back(i);
        return openHoles;
    }

    // Only an explosion right behind the next plate lifts it
    void PryPlate(Creature* amalgamation)
    {
        if (!_tendons.IsEmpty() || _tornPlates >= PlateCount)
            return;

        Position const& center = ArmorPlates[_tornPlates].Center;
        float const rearEdge = center.GetPositionY() - TornPlateDistance;
        if (std::abs(rearEdge - amalgamation->GetPositionY()) > NuclearBlastReach)
        {
            Talk(SAY_ANNOUNCE_BLAST_TOO_FAR);
            return;
        }

        bool const isLeft = amalgamation->GetPositionX() < SpineAxisX;
        Position position(SpineAxisX + (isLeft ? -10.f : 10.f), rearEdge, center.GetPositionZ(), 4.712389f);
        position.m_positionZ = me->GetMap()->GetHeight(me->GetPhaseShift(), position.GetPositionX(), position.GetPositionY(), center.GetPositionZ() + 2.f) + 1.f;
        if (Creature* tendons = DoSummon(isLeft ? NPC_BURNING_TENDONS_LEFT : NPC_BURNING_TENDONS_RIGHT, position, 0, TEMPSUMMON_MANUAL_DESPAWN))
        {
            _tendons = tendons->GetGUID();
            tendons->SetHealth(std::max<uint32>(1, tendons->CountPctFromMaxHealth(_tendonHealthPct)));
        }
    }

    void TearPlate()
    {
        if (_tornPlates >= PlateCount)
            return;

        // The tendons have already sent the plate away, the model stays until it is out of sight
        if (GameObject* plate = me->GetMap()->GetGameObject(_plates[_tornPlates]))
            plate->DespawnOrUnsummon(6s);
        _plates[_tornPlates].Clear();
        _tendons.Clear();
        _tendonHealthPct = 100.f;

        if (++_tornPlates == PlateCount)
        {
            me->KillSelf();
            return;
        }

        me->SetHealth(me->CountPctFromMaxHealth(100 - 33 * _tornPlates));
        SendHeadAnimation(me, HEAD_ANIMATION_SCREAM);
        events.ScheduleEvent(EVENT_EXPOSE_HOLES, 3s);
    }

    // Returns false when nobody is left on the back
    bool CheckPlayers()
    {
        bool isAnybodyAlive = false;
        me->GetMap()->DoOnPlayers([&isAnybodyAlive](Player* player)
        {
            if (!player->IsAlive() || !IsNearTheBack(player))
                return;

            if (player->GetPositionZ() < FallHeight)
            {
                // The body never lands, the client only allows to release the spirit when the player is out of bounds
                player->SetFlag(PLAYER_FLAGS, PLAYER_FLAGS_IS_OUT_OF_BOUNDS);
                player->KillSelf();
            }
            else
                isAnybodyAlive = true;
        });
        return isAnybodyAlive;
    }

    // Deathwing rolls when all players are on the same side of his spine
    Side GetOccupiedSide() const
    {
        bool isLeftOccupied = false;
        bool isRightOccupied = false;
        bool isSpineOccupied = false;
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (!player->IsAlive() || !IsNearTheBack(player))
                return;

            float const offset = player->GetPositionX() - SpineAxisX;
            if (std::abs(offset) < SpineAxisWidth)
                isSpineOccupied = true;
            else if (offset < 0.f)
                isLeftOccupied = true;
            else
                isRightOccupied = true;
        });

        if (isSpineOccupied || isLeftOccupied == isRightOccupied)
            return Side::None;
        return isLeftOccupied ? Side::Left : Side::Right;
    }

    void CheckBalance()
    {
        Side const side = GetOccupiedSide();
        if (_rollSide != Side::None)
        {
            // The players reacted in time
            if (side != _rollSide)
            {
                events.CancelEvent(EVENT_ROLL);
                LevelOut();
            }
            return;
        }

        if (side == Side::None)
        {
            _unbalancedChecks = 0;
            return;
        }

        if (++_unbalancedChecks < 2)
            return;

        _rollSide = side;
        Talk(side == Side::Left ? SAY_ANNOUNCE_ROLL_LEFT : SAY_ANNOUNCE_ROLL_RIGHT);
        events.ScheduleEvent(EVENT_ROLL, 5s);
    }

    // Achievement "Maybe He'll Get Dizzy...": left, right, left and right
    void CountDizzyRolls()
    {
        Side const expectedSide = _dizzyRolls % 2 ? Side::Right : Side::Left;
        if (_rollSide == expectedSide)
            ++_dizzyRolls;
        else
            _dizzyRolls = _rollSide == Side::Left ? 1 : 0;

        if (_dizzyRolls == 4)
            instance->DoUpdateWorldState(WORLD_STATE_ID_MAYBE_HE_WILL_GET_DIZZY, 1);
    }

    void LevelOut()
    {
        _rollSide = Side::None;
        _unbalancedChecks = 0;
        Talk(SAY_ANNOUNCE_LEVELS_OUT);
    }

    void ThrowOff()
    {
        float const direction = _rollSide == Side::Left ? -1.f : 1.f;
        me->GetMap()->DoOnPlayers([direction](Player* player)
        {
            if (player->IsAlive() && IsNearTheBack(player) && !IsAttached(player))
                player->KnockbackFrom(player->GetPositionX() - direction * 10.f, player->GetPositionY(), 30.f, 12.f);
        });

        if (_throws)
            return;

        // Everything that is not a part of Deathwing falls as well
        for (ObjectGuid const& guid : SummonList(summons))
        {
            Creature* summon = ObjectAccessor::GetCreature(*me, guid);
            if (!summon || !summon->IsAlive() || (summon->GetEntry() != NPC_CORRUPTED_BLOOD && summon->GetEntry() != NPC_HIDEOUS_AMALGAMATION))
                continue;

            summon->SetReactState(REACT_PASSIVE);
            summon->AttackStop();
            summon->InterruptNonMeleeSpells(false);
            summon->GetMotionMaster()->Clear();
            summon->GetMotionMaster()->MoveJump(Position(summon->GetPositionX() + direction * 60.f, summon->GetPositionY(), summon->GetPositionZ() - 60.f), 30.f, 12.f);
            summon->DespawnOrUnsummon(2500ms);
        }
    }

    // The chest awaits the raid at the Maelstrom
    void SummonGreaterCache()
    {
        uint32 cacheId = 0;
        switch (GetDifficulty())
        {
            case RAID_DIFFICULTY_10MAN_NORMAL:
                cacheId = GO_GREATER_CACHE_10_NORMAL;
                break;
            case RAID_DIFFICULTY_25MAN_NORMAL:
                cacheId = GO_GREATER_CACHE_25_NORMAL;
                break;
            case RAID_DIFFICULTY_10MAN_HEROIC:
                cacheId = GO_GREATER_CACHE_10_HEROIC;
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                cacheId = GO_GREATER_CACHE_25_HEROIC;
                break;
            default:
                return;
        }

        me->GetMap()->LoadGrid(GreaterCacheSummonPosition.GetPositionX(), GreaterCacheSummonPosition.GetPositionY());
        me->SummonGameObject(cacheId, GreaterCacheSummonPosition, QuaternionData::fromEulerAnglesZYX(GreaterCacheSummonPosition.GetOrientation(), 0.f, 0.f), WEEK, GO_SUMMON_TIMED_DESPAWN);
    }

    bool _isInProgress;
    uint8 _tornPlates;
    Side _rollSide;
    uint8 _unbalancedChecks;
    uint8 _throws;
    uint8 _dizzyRolls = 0;
    float _tendonHealthPct;
    ObjectGuid _tendons;
    std::array<ObjectGuid, PlateCount> _plates;
    std::vector<HoleState> _holes;
    std::deque<size_t> _amalgamationHoles;
};

// 53891, 56161, 56162 - Corruption
struct npc_spine_corruption : public ScriptedAI
{
    npc_spine_corruption(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _plasmaCasts(0), _damageDuringGrip(0)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        // The fight starts with the first attack of the raid
        me->SetReactState(REACT_DEFENSIVE);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (Creature* deathwing = _instance->GetCreature(DATA_SPINE_OF_DEATHWING))
            if (_instance->GetBossState(DATA_SPINE_OF_DEATHWING) != IN_PROGRESS)
                deathwing->AI()->DoZoneInCombat();
    }

    // Deathwing decides when the fight is over
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!me->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
            return;

        _damageDuringGrip += damage;
        if (_damageDuringGrip >= me->CountPctFromMaxHealth(20))
            me->InterruptSpell(CURRENT_CHANNELED_SPELL, false, true);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim() || me->HasUnitState(UNIT_STATE_CASTING))
            return;

        // Every cast of Searing Plasma takes eight seconds
        if (_plasmaCasts < (Is25ManRaid() ? 2 : 4))
        {
            ++_plasmaCasts;
            DoCastAOE(SPELL_SEARING_PLASMA_TARGETING);
        }
        else
        {
            _plasmaCasts = 0;
            _damageDuringGrip = 0;
            DoCastAOE(SPELL_FIERY_GRIP);
        }
    }

private:
    InstanceScript* const _instance;
    uint8 _plasmaCasts;
    uint32 _damageDuringGrip;
};

// 53888 - Spawner
struct npc_spine_spawner : public NullCreatureAI
{
    npc_spine_spawner(Creature* creature) : NullCreatureAI(creature), _isOpen(false), _tendrilTimer(0) { }

    void DoAction(int32 action) override
    {
        _isOpen = action == ACTION_OPEN_HOLE;
        _tendrilTimer = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_isOpen)
            return;

        if (_tendrilTimer > diff)
        {
            _tendrilTimer -= diff;
            return;
        }

        _tendrilTimer = 1 * IN_MILLISECONDS;
        me->CastSpell(nullptr, SPELL_GRASPING_TENDRILS, true);
    }

private:
    bool _isOpen;
    uint32 _tendrilTimer;
};

// 53889 - Corrupted Blood
struct npc_spine_corrupted_blood : public ScriptedAI
{
    npc_spine_corrupted_blood(Creature* creature) : ScriptedAI(creature), _isResidue(false), _isAbsorbed(false), _hasReachedHole(false), _residueTime(0) { }

    void JustAppeared() override
    {
        DoZoneInCombat();
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_isResidue)
            damage = 0;
        else if (damage >= me->GetHealth())
        {
            damage = 0;
            BecomeResidue();
        }
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_ABSORB_BLOOD_SEARCH || !_isResidue || _isAbsorbed)
            return;

        Unit* amalgamation = caster->ToUnit();
        if (!amalgamation || !amalgamation->HasAura(SPELL_ABSORB_BLOOD))
            return;

        _isAbsorbed = true;
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        DoCast(amalgamation, SPELL_ABSORBED_BLOOD, true);
        me->DespawnOrUnsummon(1s);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_HOLE)
            _hasReachedHole = true;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_isResidue)
        {
            _residueTime += diff;
            if (_hasReachedHole && !_isAbsorbed && _residueTime >= 5 * IN_MILLISECONDS)
                Regenerate();
            return;
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    // The blood cannot be destroyed, the remains flow back into the nearest hole
    void BecomeResidue()
    {
        _isResidue = true;
        _hasReachedHole = false;
        _residueTime = 0;

        DoCastSelf(SPELL_BURST, true);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->RemoveAllAuras();
        DoCastSelf(SPELL_RESIDUE, true);

        me->SetWalk(true);
        me->SetSpeedRate(MOVE_WALK, 0.6f);
        me->GetMotionMaster()->Clear();
        if (Creature* spawner = me->FindNearestCreature(NPC_SPINE_SPAWNER, 200.f))
            me->GetMotionMaster()->MovePoint(POINT_HOLE, spawner->GetPosition());
    }

    void Regenerate()
    {
        _isResidue = false;
        me->RemoveAurasDueToSpell(SPELL_RESIDUE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetFullHealth();
        me->SetWalk(false);
        me->SetReactState(REACT_AGGRESSIVE);
        DoZoneInCombat();
    }

    bool _isResidue;
    bool _isAbsorbed;
    bool _hasReachedHole;
    uint32 _residueTime;
};

// 53890 - Hideous Amalgamation
struct npc_spine_hideous_amalgamation : public ScriptedAI
{
    npc_spine_hideous_amalgamation(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _isSuperheated(false), _isExploding(false) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_ABSORB_BLOOD, true);
        DoZoneInCombat();
        if (IsHeroic())
            _events.ScheduleEvent(EVENT_BLOOD_CORRUPTION, 4s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (!_isSuperheated || attacker == me)
            return;

        if (_isExploding)
            damage = 0;
        else if (damage >= me->GetHealth())
        {
            damage = me->GetHealth() - 1;
            _isExploding = true;
            _events.Reset();
            Talk(SAY_ANNOUNCE_NUCLEAR_BLAST);
            me->AttackStop();
            me->SetReactState(REACT_PASSIVE);
            me->InterruptNonMeleeSpells(false);
            me->GetMotionMaster()->Clear();
            me->StopMoving();
            DoCastSelf(SPELL_NUCLEAR_BLAST);
        }
    }

    void OnSpellCastFinished(SpellInfo const* spellInfo, SpellFinishReason reason) override
    {
        if (spellInfo->Id != SPELL_NUCLEAR_BLAST || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        if (Creature* deathwing = _instance->GetCreature(DATA_SPINE_OF_DEATHWING))
            deathwing->AI()->SetGUID(me->GetGUID(), ACTION_NUCLEAR_BLAST);
        _events.ScheduleEvent(EVENT_EXPLODE, 100ms);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (IsHeroic())
            DoCastAOE(SPELL_DEGRADATION, true);
        // Degradation flies with 5 yards per second and is lost when its caster disappears
        me->DespawnOrUnsummon(IsHeroic() ? 15s : 5s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BLOOD_CORRUPTION:
                    DoCastAOE(SPELL_BLOOD_CORRUPTION_DEATH, true);
                    break;
                case EVENT_EXPLODE:
                    me->KillSelf();
                    return;
                default:
                    break;
            }
        }

        if (_isExploding)
            return;

        if (!_isSuperheated && me->GetAuraCount(SPELL_ABSORBED_BLOOD) >= 9)
        {
            _isSuperheated = true;
            me->RemoveAurasDueToSpell(SPELL_ABSORB_BLOOD);
            DoCastSelf(SPELL_SUPERHEATED_NUCLEUS, true);
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
    bool _isSuperheated;
    bool _isExploding;
};

// 56341, 56575 - Burning Tendons
struct npc_spine_burning_tendons : public ScriptedAI
{
    npc_spine_burning_tendons(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _isLeft(creature->GetEntry() == NPC_BURNING_TENDONS_LEFT)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetUnkillable(false);
        DoCastSelf(_isLeft ? SPELL_PRY_ARMOR_LEFT : SPELL_PRY_ARMOR_RIGHT, true);
        DoZoneInCombat();
        _events.ScheduleEvent(EVENT_SEAL_ARMOR, 1s);
        _events.ScheduleEvent(EVENT_BURNING_BLOOD, 2s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void OnSpellCastFinished(SpellInfo const* spellInfo, SpellFinishReason reason) override
    {
        if ((spellInfo->Id != SPELL_SEAL_ARMOR_LEFT && spellInfo->Id != SPELL_SEAL_ARMOR_RIGHT) || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        if (Creature* deathwing = _instance->GetCreature(DATA_SPINE_OF_DEATHWING))
            deathwing->AI()->SetGUID(me->GetGUID(), ACTION_ARMOR_SEALED);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The AI of a creature which died in combat is still updated
        _events.Reset();
        DoCastSelf(_isLeft ? SPELL_ARMOR_BREACH_LEFT : SPELL_ARMOR_BREACH_RIGHT, true);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SEAL_ARMOR:
                    DoCastSelf(_isLeft ? SPELL_SEAL_ARMOR_LEFT : SPELL_SEAL_ARMOR_RIGHT);
                    break;
                case EVENT_BURNING_BLOOD:
                    // The damage depends on the wounds of the tendons
                    if (int32 const woundedPct = int32(100.f - me->GetHealthPct()))
                    {
                        SpellInfo const* burningBlood = sSpellMgr->AssertSpellInfo(sSpellMgr->GetSpellIdForDifficulty(SPELL_BURNING_BLOOD, me));
                        me->CastSpell(nullptr, SPELL_BURNING_BLOOD, CastSpellExtraArgs(true).AddSpellMod(SPELLVALUE_BASE_POINT0, burningBlood->Effects[EFFECT_0].CalcValue(me) * woundedPct));
                    }
                    _events.Repeat(2s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
    bool const _isLeft;
};

// 104574, 106085, 106087 - Play Movie - Deathwing 1, 2 and 3
class spell_spine_play_movie : public SpellScript
{
    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            player->SendMovieStart(uint32(GetEffectValue()));
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_spine_play_movie::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 109379 - Searing Plasma
class spell_spine_searing_plasma : public SpellScript
{
    void SelectTarget(std::list<WorldObject*>& targets)
    {
        uint32 const plasmaId = sSpellMgr->GetSpellIdForDifficulty(SPELL_SEARING_PLASMA, GetCaster());
        Trinity::Containers::RandomResize(targets, [plasmaId](WorldObject* target)
        {
            return target->ToUnit() && !target->ToUnit()->HasAura(plasmaId);
        }, 1);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_spine_searing_plasma::SelectTarget, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_spine_searing_plasma::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 105490, 109457, 109458, 109459 - Fiery Grip
class spell_spine_fiery_grip : public SpellScript
{
    void SelectTargets(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, [](WorldObject* target)
        {
            return target->ToUnit() && !target->ToUnit()->HasAura(sSpellMgr->GetSpellIdForDifficulty(SPELL_FIERY_GRIP, target->ToUnit()));
        }, GetCaster()->GetMap()->Is25ManRaid() ? 3 : 1);
        _targets = targets;
    }

    void CopyTargets(std::list<WorldObject*>& targets)
    {
        targets = _targets;
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_spine_fiery_grip::SelectTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_spine_fiery_grip::CopyTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENEMY);
    }

    std::list<WorldObject*> _targets;
};

static bool HasBloodCorruption(WorldObject const* target)
{
    Unit const* unit = target->ToUnit();
    return !unit || unit->HasAura(SPELL_BLOOD_CORRUPTION_DEATH) || unit->HasAura(SPELL_BLOOD_CORRUPTION_EARTH);
}

// 106199 - Blood Corruption: Death
// 106200 - Blood Corruption: Earth
class spell_spine_blood_corruption : public SpellScript
{
    void SelectTarget(std::list<WorldObject*>& targets)
    {
        Trinity::Containers::RandomResize(targets, [](WorldObject* target) { return !HasBloodCorruption(target); }, 1);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_spine_blood_corruption::SelectTarget, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

class spell_spine_blood_corruption_AuraScript : public AuraScript
{
    // The corruption jumps to somebody else and changes between the blood of Deathwing and the one of Neltharion
    void HandleDispel(DispelInfo* /*dispelInfo*/)
    {
        InstanceScript* instance = GetUnitOwner()->GetInstanceScript();
        Creature* deathwing = instance ? instance->GetCreature(DATA_SPINE_OF_DEATHWING) : nullptr;
        if (!deathwing || instance->GetBossState(DATA_SPINE_OF_DEATHWING) != IN_PROGRESS)
            return;

        std::vector<Player*> candidates;
        GetUnitOwner()->GetMap()->DoOnPlayers([this, &candidates](Player* player)
        {
            if (player != GetUnitOwner() && player->IsAlive() && IsNearTheBack(player) && !HasBloodCorruption(player))
                candidates.push_back(player);
        });
        if (candidates.empty())
            return;

        uint32 const otherId = GetId() == SPELL_BLOOD_CORRUPTION_DEATH ? SPELL_BLOOD_CORRUPTION_EARTH : SPELL_BLOOD_CORRUPTION_DEATH;
        if (Aura* aura = deathwing->AddAura(roll_chance_i(50) ? otherId : GetId(), Trinity::Containers::SelectRandomContainerElement(candidates)))
            aura->SetDuration(GetDuration());
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        GetTarget()->CastSpell(GetTarget(), GetId() == SPELL_BLOOD_CORRUPTION_DEATH ? SPELL_BLOOD_OF_DEATHWING : SPELL_BLOOD_OF_NELTHARION, true);
    }

    void Register() override
    {
        AfterDispel.Register(&spell_spine_blood_corruption_AuraScript::HandleDispel);
        AfterEffectRemove.Register(&spell_spine_blood_corruption_AuraScript::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 106201 - Blood of Deathwing
class spell_spine_blood_of_deathwing : public SpellScript
{
    void SelectTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        targets.remove_if([caster](WorldObject* target) { return target == caster || target->GetTypeId() != TYPEID_PLAYER; });
        Trinity::Containers::RandomResize(targets, caster->GetMap()->Is25ManRaid() ? 5 : 2);
        targets.push_back(caster);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_spine_blood_of_deathwing::SelectTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ALLY);
    }
};
}

void AddSC_boss_spine_of_deathwing()
{
    using namespace DragonSoul;
    using namespace DragonSoul::SpineOfDeathwing;

    RegisterDragonSoulCreatureAI(boss_spine_of_deathwing);
    RegisterDragonSoulCreatureAI(npc_spine_corruption);
    RegisterDragonSoulCreatureAI(npc_spine_spawner);
    RegisterDragonSoulCreatureAI(npc_spine_corrupted_blood);
    RegisterDragonSoulCreatureAI(npc_spine_hideous_amalgamation);
    RegisterDragonSoulCreatureAI(npc_spine_burning_tendons);
    RegisterSpellScript(spell_spine_play_movie);
    RegisterSpellScript(spell_spine_searing_plasma);
    RegisterSpellScript(spell_spine_fiery_grip);
    RegisterSpellAndAuraScriptPair(spell_spine_blood_corruption, spell_spine_blood_corruption_AuraScript);
    RegisterSpellScript(spell_spine_blood_of_deathwing);
}
