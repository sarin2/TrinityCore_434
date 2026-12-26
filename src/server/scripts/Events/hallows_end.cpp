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
#include "GameObject.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace HallowsEnd
{
/*######
## Bombing run - quests 29054 and 29374
######*/

enum BombingRun
{
    QUEST_STINK_BOMBS_AWAY_ALLIANCE     = 29054,
    QUEST_STINK_BOMBS_AWAY_HORDE        = 29374,

    NPC_HAGS_BROOM                      = 51710,
    NPC_CRONES_BROOM                    = 53761,

    // The bombs and the way back need the aura of these spells on the broom
    SPELL_TELEPORT_TO_UNDERCITY         = 96005,
    SPELL_TELEPORT_TO_STORMWIND         = 100028,
    SPELL_RETURN_TO_STORMWIND           = 96017,
    SPELL_RETURN_TO_UNDERCITY           = 100030,

    DATA_START_BOMBING_RUN              = 1,

    MAP_EASTERN_KINGDOMS                = 0,

    // The hag or crone sits on the first seat
    SEAT_PLAYER                         = 1
};

constexpr float BroomVelocity           = 14.0f;
constexpr uint32 AscendTime             = 7 * IN_MILLISECONDS;

// Over the canals of the Undercity and over the streets of Stormwind. The flight paths of the original are not known, the
// height keeps the ground in the range of the bombs (40 yards).
Position const UndercityCenter          = { 1595.0f, 240.0f, -46.0f, 0.0f };
constexpr float UndercityCanalRadius    = 157.0f;
constexpr uint8 UndercityLaps           = 3;
constexpr uint8 StormwindLaps           = 2;

Position const StormwindPath[] =
{
    { -8830.0f, 630.0f, 125.0f }, { -8800.0f, 560.0f, 125.0f }, { -8760.0f, 480.0f, 125.0f }, { -8720.0f, 420.0f, 125.0f },
    { -8650.0f, 420.0f, 128.0f }, { -8590.0f, 480.0f, 130.0f }, { -8530.0f, 520.0f, 128.0f }, { -8440.0f, 570.0f, 125.0f },
    { -8380.0f, 620.0f, 125.0f }, { -8400.0f, 700.0f, 125.0f }, { -8470.0f, 780.0f, 130.0f }, { -8540.0f, 850.0f, 132.0f },
    { -8620.0f, 880.0f, 130.0f }, { -8700.0f, 880.0f, 125.0f }, { -8800.0f, 850.0f, 125.0f }, { -8900.0f, 830.0f, 128.0f },
    { -8960.0f, 800.0f, 130.0f }, { -8950.0f, 740.0f, 125.0f }, { -8890.0f, 680.0f, 125.0f }
};

// Next to Gertrude Fenlow and Crina Fenlow
Position const AllianceHome             = { -9104.0f, 419.0f, 93.8f, 2.2f };
Position const HordeHome                = { 1816.0f, 223.0f, 59.8f, 0.8f };

std::vector<Position> GetBombingPath(uint32 broomEntry)
{
    if (broomEntry != NPC_HAGS_BROOM)
        return std::vector<Position>(std::begin(StormwindPath), std::end(StormwindPath));

    std::vector<Position> path;
    for (uint8 i = 0; i < 24; ++i)
    {
        float const angle = float(M_PI) * 2.0f * i / 24.0f;
        path.emplace_back(UndercityCenter.GetPositionX() + UndercityCanalRadius * std::cos(angle), UndercityCenter.GetPositionY() + UndercityCanalRadius * std::sin(angle), UndercityCenter.GetPositionZ());
    }
    return path;
}

// Puts the player on a new broom as soon as he has arrived in the hostile city
class MountBroomEvent : public BasicEvent
{
public:
    MountBroomEvent(Player* player, uint32 broomEntry) : _player(player), _broomEntry(broomEntry) { }

    bool Execute(uint64 /*time*/, uint32 /*diff*/) override
    {
        if (!_player->IsInWorld() || _player->IsBeingTeleported())
        {
            _player->m_Events.AddEvent(this, _player->m_Events.CalculateTime(200), false);
            return false;
        }

        Position const start = GetBombingPath(_broomEntry).front();
        if (!_player->IsAlive() || _player->GetVehicle() || _player->GetMapId() != MAP_EASTERN_KINGDOMS || _player->GetExactDist2d(start) > 50.0f)
            return true;

        if (Creature* broom = _player->SummonCreature(_broomEntry, start, TEMPSUMMON_TIMED_DESPAWN, 10min))
        {
            broom->AI()->SetData(DATA_START_BOMBING_RUN, 1);
            _player->EnterVehicle(broom, SEAT_PLAYER);
        }
        return true;
    }

private:
    Player* _player;
    uint32 _broomEntry;
};

// Hag's Broom and Crone's Broom. The player controls the seat, the AI has to survive the charm.
struct npc_hallows_end_broom : public NullCreatureAI
{
    npc_hallows_end_broom(Creature* creature) : NullCreatureAI(creature), _phase(Phase::Waiting), _timer(0), _laps(0)
    {
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void SetData(uint32 type, uint32 /*value*/) override
    {
        if (type != DATA_START_BOMBING_RUN)
            return;

        _phase = Phase::Bombing;
        // Only the aura, the player has arrived already
        me->AddAura(me->GetEntry() == NPC_HAGS_BROOM ? SPELL_TELEPORT_TO_UNDERCITY : SPELL_TELEPORT_TO_STORMWIND, me);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _playerGUID = player->GetGUID();
            if (_phase == Phase::Waiting)
            {
                _phase = Phase::Ascending;
                _timer = AscendTime;
                Position up = me->GetPosition();
                up.m_positionZ += 30.0f;
                Position const path[] = { me->GetPosition(), up };
                me->GetMotionMaster()->MoveSmoothPath(0, path, std::size(path), false, true, 5.0f);
            }
            else if (_phase == Phase::Bombing)
                player->SetImmuneToNPC(true);
            return;
        }

        player->SetImmuneToNPC(false);

        // He jumped off
        if (_phase == Phase::Bombing)
        {
            _phase = Phase::Done;
            BringHome(player);
            me->DespawnOrUnsummon(1ms);
        }
        else if (_phase == Phase::Ascending)
        {
            _phase = Phase::Done;
            me->DespawnOrUnsummon(1ms);
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (_phase == Phase::Bombing && (spellInfo->Id == SPELL_RETURN_TO_STORMWIND || spellInfo->Id == SPELL_RETURN_TO_UNDERCITY))
            _phase = Phase::Returning;
    }

    void UpdateAI(uint32 diff) override
    {
        switch (_phase)
        {
            case Phase::Ascending:
                if (_timer > diff)
                {
                    _timer -= diff;
                    return;
                }

                _phase = Phase::Done;
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                {
                    player->ExitVehicle();
                    Position const start = GetBombingPath(me->GetEntry()).front();
                    if (player->TeleportTo(MAP_EASTERN_KINGDOMS, start.GetPositionX(), start.GetPositionY(), start.GetPositionZ(), start.GetOrientation()))
                        player->m_Events.AddEvent(new MountBroomEvent(player, me->GetEntry()), player->m_Events.CalculateTime(200));
                }
                me->DespawnOrUnsummon(1ms);
                break;
            case Phase::Bombing:
                // The spline of a new lap needs a moment to start
                if (_timer > diff)
                {
                    _timer -= diff;
                    return;
                }

                _timer = 0;
                if (_playerGUID.IsEmpty() || !me->movespline->Finalized())
                    return;

                if (_laps >= (me->GetEntry() == NPC_HAGS_BROOM ? UndercityLaps : StormwindLaps))
                {
                    _phase = Phase::Returning;
                    return;
                }

                ++_laps;
                _timer = 1 * IN_MILLISECONDS;
                StartLap();
                break;
            case Phase::Returning:
                _phase = Phase::Done;
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                {
                    player->ExitVehicle();
                    BringHome(player);
                }
                me->DespawnOrUnsummon(1ms);
                break;
            default:
                break;
        }
    }

private:
    enum class Phase : uint8
    {
        Waiting,
        Ascending,
        Bombing,
        Returning,
        Done
    };

    void StartLap()
    {
        std::vector<Position> path = GetBombingPath(me->GetEntry());
        // The spline begins at the place of the broom and ends at the first point of the lap
        path.push_back(path.front());
        path.front() = me->GetPosition();
        me->GetMotionMaster()->MoveSmoothPath(0, path.data(), path.size(), false, true, BroomVelocity);
    }

    void BringHome(Player* player)
    {
        Position const& home = me->GetEntry() == NPC_HAGS_BROOM ? AllianceHome : HordeHome;
        Position const from = me->GetPosition();
        // Not inside of the vehicle code. Players who are on their way to somewhere else already are left alone
        player->m_Events.AddEventAtOffset([player, home, from]()
        {
            if (player->IsAlive() && !player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == MAP_EASTERN_KINGDOMS && player->GetExactDist2d(from) < 100.0f)
                player->TeleportTo(MAP_EASTERN_KINGDOMS, home.GetPositionX(), home.GetPositionY(), home.GetPositionZ(), home.GetOrientation());
        }, 50ms);
    }

    Phase _phase;
    uint32 _timer;
    uint8 _laps;
    ObjectGuid _playerGUID;
};

// Who has left the game in the middle of the flight comes back in the air above the hostile city
class player_hallows_end_bombing_run : public PlayerScript
{
public:
    player_hallows_end_bombing_run() : PlayerScript("player_hallows_end_bombing_run") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        if (player->GetMapId() != MAP_EASTERN_KINGDOMS || !player->IsAlive() || player->IsMounted() || !IsOnBombingRun(player))
            return;

        uint32 const broomEntry = player->GetTeam() == ALLIANCE ? NPC_HAGS_BROOM : NPC_CRONES_BROOM;
        for (Position const& point : GetBombingPath(broomEntry))
        {
            if (player->GetExactDist2d(point) > 60.0f || std::fabs(player->GetPositionZ() - point.GetPositionZ()) > 15.0f)
                continue;

            Position const& home = broomEntry == NPC_HAGS_BROOM ? AllianceHome : HordeHome;
            player->TeleportTo(MAP_EASTERN_KINGDOMS, home.GetPositionX(), home.GetPositionY(), home.GetPositionZ(), home.GetOrientation());
            return;
        }
    }

private:
    static bool IsOnBombingRun(Player const* player)
    {
        for (uint32 questId : { QUEST_STINK_BOMBS_AWAY_ALLIANCE, QUEST_STINK_BOMBS_AWAY_HORDE })
            if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(questId) == QUEST_STATUS_COMPLETE)
                return true;

        return false;
    }
};

/*######
## Clean up the stink bombs - quests 29144 and 29375
######*/

enum StinkBombs
{
    GO_STINK_BOMB_CLOUD                 = 208200,

    SPELL_CLEAN_UP_CREDIT               = 97157
};

// 101414 - Clean Up Stink Bomb
class spell_hallows_end_clean_up_stink_bomb : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_CLEAN_UP_CREDIT });
    }

    void HandleDummy(SpellEffIndex effIndex)
    {
        WorldLocation const* dest = GetExplTargetDest();
        if (!dest)
            return;

        Unit* caster = GetCaster();
        float const radius = GetSpellInfo()->Effects[effIndex].CalcRadius(caster) + 1.0f;
        std::vector<GameObject*> clouds;
        caster->GetGameObjectListWithEntryInGrid(clouds, GO_STINK_BOMB_CLOUD, 30.0f);
        for (GameObject* cloud : clouds)
        {
            if (!cloud->isSpawned() || cloud->GetExactDist2d(*dest) > radius)
                continue;

            caster->CastSpell(caster, SPELL_CLEAN_UP_CREDIT, true);
            cloud->DespawnOrUnsummon();
        }
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_hallows_end_clean_up_stink_bomb::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

/*######
## Wickerman - quests 29075, 29371, 29376 and 29377
######*/

enum Wickerman
{
    GO_WICKERMAN                        = 180433,

    SPELL_THROW_TORCH                   = 95958,
    SPELL_WICKERMAN_QUEST_CREDIT        = 96355,
    SPELL_GRIM_VISAGE                   = 24705,
    SPELL_DOUSING_AGENT_QUEST_CREDIT    = 99930
};

constexpr float WickermanRange          = 45.0f;

// 95960 - Force Cast Throw Torch
class spell_hallows_end_force_throw_torch : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_THROW_TORCH });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_THROW_TORCH, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_hallows_end_force_throw_torch::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 95958 - Throw Torch
class spell_hallows_end_throw_torch : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_WICKERMAN_QUEST_CREDIT });
    }

    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        if (caster->FindNearestGameObject(GO_WICKERMAN, WickermanRange))
            caster->CastSpell(caster, SPELL_WICKERMAN_QUEST_CREDIT, true);
    }

    void Register() override
    {
        AfterCast.Register(&spell_hallows_end_throw_torch::HandleAfterCast);
    }
};

// 96025 - Force Cast Grim Visage
class spell_hallows_end_force_grim_visage : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_GRIM_VISAGE });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetHitUnit(), SPELL_GRIM_VISAGE, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_hallows_end_force_grim_visage::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 95964, 96022 - Dousing Agent
class spell_hallows_end_dousing_agent : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_DOUSING_AGENT_QUEST_CREDIT });
    }

    SpellCastResult CheckCast()
    {
        return GetCaster()->FindNearestGameObject(GO_WICKERMAN, WickermanRange) ? SPELL_CAST_OK : SPELL_FAILED_OUT_OF_RANGE;
    }

    void HandleAfterCast()
    {
        GetCaster()->CastSpell(GetCaster(), SPELL_DOUSING_AGENT_QUEST_CREDIT, true);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_hallows_end_dousing_agent::CheckCast);
        AfterCast.Register(&spell_hallows_end_dousing_agent::HandleAfterCast);
    }
};
/*######
## Village fires - quests 11131, 11219, 12135 and 12139, training quests 11360, 11361, 11439, 11440, 11449 and 11450
######*/

enum VillageFires
{
    QUEST_LET_THE_FIRES_COME_A          = 12135,
    QUEST_LET_THE_FIRES_COME_H          = 12139,

    NPC_FIRE                            = 23537,
    NPC_SHADE_OF_THE_HORSEMAN           = 23543,

    SPELL_FIRE_EFFECT                   = 42074,
    SPELL_SPREAD_FIRE                   = 42079,
    SPELL_START_FIRE                    = 42132,
    SPELL_QUEST_CREDIT                  = 42242,
    SPELL_WATER_SPLASH                  = 42348,
    SPELL_GIVE_BUCKET                   = 42349,
    SPELL_HORSEMAN_CLEAVE               = 42587,
    SPELL_SUMMON_LARGE_JACK_O_LANTERN   = 44231,
    SPELL_HORSEMAN_MOUNT                = 48025,

    DATA_VILLAGE_FIRE                   = 1,
    ACTION_STOP_SPREADING               = 1,

    SAY_SHADE_ARRIVES                   = 0,
    SAY_SHADE_HALFWAY                   = 1,
    SAY_SHADE_TIME_IS_SHORT             = 2,
    SAY_SHADE_FIRES_WIN                 = 3,
    SAY_SHADE_FIRES_OUT                 = 4,
    SAY_SHADE_DEATH                     = 5,

    EVENT_SHADE_ARRIVES                 = 1,
    EVENT_SHADE_THROW_FIRE,
    EVENT_SHADE_CHECK_FIRES,
    EVENT_SHADE_HALFWAY,
    EVENT_SHADE_TIME_IS_SHORT,
    EVENT_SHADE_TIME_IS_UP,
    EVENT_SHADE_LEAVE,
    EVENT_SHADE_CLEAVE,

    POINT_SHADE_LANDED                  = 1
};

struct Village
{
    uint32 MapId;
    uint32 PathId;
    Position ShadeSpawn;
    Position ShadeLanding;
};

Village const Villages[] =
{
    {   0, 235431, { -9494.40f,     48.53f,  70.50f, 0.50f }, { -9445.10f,     63.27f,  58.16f, 0.0f } }, // Goldshire
    {   0, 235432, { -5558.34f,   -499.46f, 414.12f, 2.08f }, { -5616.30f,   -481.89f, 398.99f, 0.0f } }, // Kharanos
    { 530, 235433, { -4163.58f, -12460.30f,  63.02f, 4.31f }, { -4198.10f, -12509.13f,  46.60f, 0.0f } }, // Azure Watch
    {   1, 235434, {   373.20f,  -4723.40f,  31.20f, 3.20f }, {   360.90f,  -4735.50f,  11.77f, 0.0f } }, // Razor Hill
    {   0, 235435, {  2195.20f,    264.00f,  55.62f, 0.15f }, {  2229.40f,    263.10f,  36.13f, 0.0f } }, // Brill
    { 530, 235436, {  9547.91f,  -6809.90f,  27.96f, 3.40f }, {  9532.90f,  -6833.80f,  18.50f, 0.0f } }  // Falconwing Square
};

constexpr float VillageRadius           = 120.0f;
constexpr uint8 MaxFireLevel            = 3;

static Village const* GetVillage(WorldObject const* object)
{
    for (Village const& village : Villages)
        if (village.MapId == object->GetMapId() && object->IsWithinDist2d(&village.ShadeLanding, VillageRadius))
            return &village;

    return nullptr;
}

// 23973 - Masked Orphan Matron, 24519 - Costumed Orphan Matron
struct npc_hallows_end_orphan_matron : public ScriptedAI
{
    npc_hallows_end_orphan_matron(Creature* creature) : ScriptedAI(creature) { }

    // The conditions of the quests hide these two as long as the shade is around
    void QuestAccept(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_LET_THE_FIRES_COME_A && quest->GetQuestId() != QUEST_LET_THE_FIRES_COME_H)
            return;

        if (ObjectAccessor::GetCreature(*me, _shadeGUID))
            return;

        if (Village const* village = GetVillage(me))
            if (Creature* shade = me->SummonCreature(NPC_SHADE_OF_THE_HORSEMAN, village->ShadeSpawn, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10s))
                _shadeGUID = shade->GetGUID();
    }

private:
    ObjectGuid _shadeGUID;
};

// 23543 - Shade of the Horseman
struct npc_hallows_end_shade_of_the_horseman : public ScriptedAI
{
    npc_hallows_end_shade_of_the_horseman(Creature* creature) : ScriptedAI(creature), _village(GetVillage(creature)), _volleys(0), _landed(false) { }

    void JustAppeared() override
    {
        me->setActive(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->SetCanFly(true);
        DoCastSelf(SPELL_HORSEMAN_MOUNT, true);

        if (!_village)
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->GetMotionMaster()->MovePath(_village->PathId, true);

        // Six and a half minutes to put out the fires
        _events.ScheduleEvent(EVENT_SHADE_ARRIVES, 3s);
        _events.ScheduleEvent(EVENT_SHADE_THROW_FIRE, 25s);
        _events.ScheduleEvent(EVENT_SHADE_CHECK_FIRES, 1min);
        _events.ScheduleEvent(EVENT_SHADE_HALFWAY, 150s);
        _events.ScheduleEvent(EVENT_SHADE_TIME_IS_SHORT, 270s);
        _events.ScheduleEvent(EVENT_SHADE_TIME_IS_UP, 390s);
    }

    void AttackStart(Unit* who) override
    {
        if (_landed)
            ScriptedAI::AttackStart(who);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.CancelEvent(EVENT_SHADE_LEAVE);
        _events.RescheduleEvent(EVENT_SHADE_CLEAVE, 7s);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_landed)
            return;

        ScriptedAI::EnterEvadeMode(why);
        _events.CancelEvent(EVENT_SHADE_CLEAVE);
        _events.RescheduleEvent(EVENT_SHADE_LEAVE, 1min);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || pointId != POINT_SHADE_LANDED)
            return;

        _landed = true;
        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->RemoveAurasDueToSpell(SPELL_HORSEMAN_MOUNT);
        me->SetHomePosition(me->GetPosition());
        me->SetImmuneToAll(false);
        me->SetReactState(REACT_AGGRESSIVE);
        _events.ScheduleEvent(EVENT_SHADE_LEAVE, 1min);

        if (Player* player = me->SelectNearestPlayer(100.0f))
            AttackStart(player);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_SHADE_DEATH);
        DoCastSelf(SPELL_QUEST_CREDIT, true);
        me->CastSpell(me->GetPosition(), SPELL_SUMMON_LARGE_JACK_O_LANTERN, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim() && _landed && me->IsInCombat())
            return;

        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHADE_ARRIVES:
                    Talk(SAY_SHADE_ARRIVES);
                    break;
                case EVENT_SHADE_THROW_FIRE:
                    // Two volleys set the village on fire, then single pumpkins follow
                    ThrowFires(_volleys < 2);
                    ++_volleys;
                    _events.Repeat(_volleys < 2 ? 18s : 40s);
                    break;
                case EVENT_SHADE_CHECK_FIRES:
                    if (GetFires(true).empty())
                    {
                        _events.Reset();
                        Talk(SAY_SHADE_FIRES_OUT);
                        me->GetMotionMaster()->Clear();
                        // Otherwise the flight goes on after the landing
                        me->GetMotionMaster()->MoveIdle();
                        me->GetMotionMaster()->MovePoint(POINT_SHADE_LANDED, _village->ShadeLanding, false);
                    }
                    else
                        _events.Repeat(1s);
                    break;
                case EVENT_SHADE_HALFWAY:
                    Talk(SAY_SHADE_HALFWAY);
                    break;
                case EVENT_SHADE_TIME_IS_SHORT:
                    Talk(SAY_SHADE_TIME_IS_SHORT);
                    // The last two minutes belong to those who fight the fires
                    _events.CancelEvent(EVENT_SHADE_THROW_FIRE);
                    for (Creature* fire : GetFires(true))
                        fire->AI()->DoAction(ACTION_STOP_SPREADING);
                    break;
                case EVENT_SHADE_TIME_IS_UP:
                    _events.Reset();
                    Talk(SAY_SHADE_FIRES_WIN);
                    for (Creature* fire : GetFires(true))
                        fire->AI()->EnterEvadeMode();
                    me->DespawnOrUnsummon(5s);
                    break;
                case EVENT_SHADE_LEAVE:
                    me->DespawnOrUnsummon();
                    break;
                case EVENT_SHADE_CLEAVE:
                    DoCastVictim(SPELL_HORSEMAN_CLEAVE);
                    _events.Repeat(8s, 10s);
                    break;
                default:
                    break;
            }
        }

        if (_landed)
            DoMeleeAttackIfReady();
    }

private:
    std::vector<Creature*> GetFires(bool burning) const
    {
        std::vector<Creature*> fires;
        me->GetCreatureListWithEntryInGrid(fires, NPC_FIRE, VillageRadius);
        fires.erase(std::remove_if(fires.begin(), fires.end(), [burning](Creature* fire)
        {
            return !fire->IsAIEnabled() || !fire->AI()->GetData(DATA_VILLAGE_FIRE) || fire->HasAura(SPELL_FIRE_EFFECT) != burning;
        }), fires.end());
        return fires;
    }

    // More players have to fight more fires, but one player alone can win and the village never burns as a whole. The numbers
    // of the original are not known.
    void ThrowFires(bool volley)
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, VillageRadius);

        std::size_t const burning = GetFires(true).size();
        std::size_t const maxBurning = 2 + players.size() * 2;
        if (burning >= maxBurning)
            return;

        std::vector<Creature*> fires = GetFires(false);
        Trinity::Containers::RandomResize(fires, std::min<std::size_t>(1 + players.size() / (volley ? 1 : 3), maxBurning - burning));
        for (Creature* fire : fires)
        {
            me->CastSpell(fire, SPELL_START_FIRE, true);
            // The shade does not see the fire places below a roof
            if (!fire->HasAura(SPELL_FIRE_EFFECT))
                fire->CastSpell(fire, SPELL_START_FIRE, true);
        }
    }

    EventMap _events;
    Village const* _village;
    uint8 _volleys;
    bool _landed;
};

// 23537 - Headless Horseman - Fire (DND), the ones on the houses
struct npc_hallows_end_village_fire : public NullCreatureAI
{
    npc_hallows_end_village_fire(Creature* creature) : NullCreatureAI(creature), _level(0), _spreads(true) { }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_VILLAGE_FIRE ? 1 : 0;
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        switch (spellInfo->Id)
        {
            case SPELL_START_FIRE:
            case SPELL_SPREAD_FIRE:
                if (!_level)
                    Burn(1);
                break;
            case SPELL_WATER_SPLASH:
                if (_level > 2)
                    Burn(_level - 2);
                else
                    Extinguish();
                break;
            default:
                break;
        }
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        Extinguish();
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_STOP_SPREADING)
            _spreads = false;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void Burn(uint8 level)
    {
        _level = level;
        me->SetObjectScale(0.5f + 0.5f * level);
        if (!me->HasAura(SPELL_FIRE_EFFECT))
            DoCastSelf(SPELL_FIRE_EFFECT, true);

        // A fire that has grown up sets its surroundings on fire
        _scheduler.CancelAll();
        _scheduler.Schedule(15s, [this](TaskContext context)
        {
            if (_level < MaxFireLevel)
                Burn(_level + 1);
            else if (_spreads)
            {
                DoCastSelf(SPELL_SPREAD_FIRE, true);
                context.Repeat(1min);
            }
        });
    }

    void Extinguish()
    {
        _level = 0;
        _spreads = true;
        _scheduler.CancelAll();
        me->RemoveAllAuras();
        me->SetObjectScale(1.0f);
    }

    TaskScheduler _scheduler;
    uint8 _level;
    bool _spreads;
};

// 23537 - Headless Horseman - Fire (DND), the ones of the training places
struct npc_hallows_end_training_fire : public NullCreatureAI
{
    npc_hallows_end_training_fire(Creature* creature) : NullCreatureAI(creature) { }

    void JustAppeared() override
    {
        DoCastSelf(SPELL_FIRE_EFFECT, true);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_WATER_SPLASH || !me->HasAura(SPELL_FIRE_EFFECT))
            return;

        me->RemoveAurasDueToSpell(SPELL_FIRE_EFFECT);
        if (Player* player = caster->ToPlayer())
            player->KilledMonsterCredit(me->GetEntry(), me->GetGUID());

        _scheduler.Schedule(10s, [this](TaskContext /*context*/)
        {
            DoCastSelf(SPELL_FIRE_EFFECT, true);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

// 42339 - Bucket Lands
class spell_hallows_end_bucket_lands : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_WATER_SPLASH, SPELL_GIVE_BUCKET, SPELL_FIRE_EFFECT });
    }

    // The water goes on a fire. Where nothing burns another player can catch the bucket.
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit const* caster = GetCaster();
        WorldLocation const* dest = GetExplTargetDest();
        if (!dest)
            return;

        WorldObject* best = nullptr;
        bool bestBurns = false;
        for (WorldObject* target : targets)
        {
            if (target == caster)
                continue;

            bool const burns = target->ToUnit() && target->ToUnit()->HasAura(SPELL_FIRE_EFFECT);
            if (!burns && target->GetTypeId() != TYPEID_PLAYER)
                continue;

            if (!best || (burns && !bestBurns) || (burns == bestBurns && target->GetExactDist(dest) < best->GetExactDist(dest)))
            {
                best = target;
                bestBurns = burns;
            }
        }

        targets.clear();
        if (best)
            targets.push_back(best);
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            GetCaster()->CastSpell(player, SPELL_GIVE_BUCKET, true);
        else
            GetCaster()->CastSpell(GetHitUnit()->GetPosition(), SPELL_WATER_SPLASH, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_hallows_end_bucket_lands::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_hallows_end_bucket_lands::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_event_hallows_end()
{
    using namespace HallowsEnd;
    RegisterCreatureAI(npc_hallows_end_broom);
    new player_hallows_end_bombing_run();
    RegisterSpellScript(spell_hallows_end_clean_up_stink_bomb);
    RegisterSpellScript(spell_hallows_end_force_throw_torch);
    RegisterSpellScript(spell_hallows_end_throw_torch);
    RegisterSpellScript(spell_hallows_end_force_grim_visage);
    RegisterSpellScript(spell_hallows_end_dousing_agent);
    RegisterCreatureAI(npc_hallows_end_orphan_matron);
    RegisterCreatureAI(npc_hallows_end_shade_of_the_horseman);
    RegisterCreatureAI(npc_hallows_end_village_fire);
    RegisterCreatureAI(npc_hallows_end_training_fire);
    RegisterSpellScript(spell_hallows_end_bucket_lands);
}
