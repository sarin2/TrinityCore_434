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

/*
 * "Through a Glass, Darkly" (29194), part of the quest line of the legendary staff "Dragonwrath, Tarecgosa's Rest"
 * Players on the quest enter their own phase of the Nexus and follow Tarecgosa to the rift
 */

#include "ScriptMgr.h"
#include "CellImpl.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "nexus.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "PassiveAI.h"
#include "PathGenerator.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"

namespace Nexus::ThroughAGlassDarkly
{
enum Quests
{
    QUEST_THROUGH_A_GLASS_DARKLY        = 29194
};

enum Creatures
{
    NPC_ARYGOS_VISION                   = 52868,
    NPC_DEATHWING_VISION                = 52869,
    NPC_MAGIC_HUNTER                    = 53414,
    NPC_TWILIGHT_BEAM_TARGET            = 53468,
    NPC_THYRINAR                        = 53472,
    NPC_ICEBOUND_SENTINEL               = 53484,
    NPC_TWILIGHT_INVADER                = 53486,
    NPC_IMPRISONED_WRAITH               = 53513,
    NPC_TWILIGHT_RIFTWEAVER             = 53532,
    NPC_CEREDOS                         = 53614,

    CREDIT_VISION_WITNESSED             = 52867,

    // Hostile to the players and to Tarecgosa
    FACTION_NEXUS_GUARDIAN              = 1692
};

enum Spells
{
    SPELL_TELEPORT_VISUAL_ONLY          = 41232,
    SPELL_TWILIGHT_BLAST                = 99148,
    SPELL_ARCANE_MISSILES               = 99282,
    SPELL_FROSTBOLT                     = 99376,
    SPELL_ESSENCE_OF_THE_BLUE           = 99391,
    SPELL_TWILIGHT_RESTORATION          = 99392,
    SPELL_TWILIGHT_EXPLOSION            = 99393,
    SPELL_ICE_ERUPTION                  = 99407,
    SPELL_FROST_RAY                     = 99490,
    SPELL_TWISTING_TWILIGHT             = 99502,
    SPELL_TWILIGHT_PRISON               = 99561
};

enum Texts
{
    TEXT_THROUGH_THIS_HALL              = 52020,
    TEXT_STAY_CLOSE                     = 52021,
    TEXT_SECURITY_IS_STRONGER           = 52022,
    TEXT_ASSIST_ME                      = 52023,
    TEXT_MORE_SENTRIES                  = 52024,
    TEXT_PROTECT_ME                     = 52025,
    TEXT_TWILIGHT_DRAGONS               = 52026,
    TEXT_FOLLOW_ME                      = 52079,
    TEXT_SENTRY_APPROACHES              = 52081,
    TEXT_ACROSS_THE_CHASM               = 52085,
    TEXT_HANDLE_THIS_ONE                = 52086,
    TEXT_CANNOT_AFFORD_DELAY            = 52090,
    TEXT_WE_HAVE_ARRIVED                = 52117,
    TEXT_DEFEND_YOURSELF                = 52118,
    TEXT_AVOID_HIS_BREATH               = 52121,
    TEXT_DESTROYED_HIS_SHIELD           = 52122,
    TEXT_FILLED_WITH_MY_POWER           = 52123,
    TEXT_ACCEPT_THE_BLESSING            = 52124,
    TEXT_EMOTE_PIERCING_HOWL            = 53003,
    TEXT_EMOTE_DEFEAT_THE_HUNTERS       = 53017,

    // The vision
    TEXT_ARYGOS_AT_GREAT_RISK           = 51509,
    TEXT_ARYGOS_PLACE_SECURE            = 51510,
    TEXT_DEATHWING_CALM_YOURSELF        = 51512,
    TEXT_DEATHWING_KALECGOS_DEAD        = 51513,
    TEXT_DEATHWING_YOUR_REIGN           = 51514,
    TEXT_DEATHWING_BE_WARNED            = 51515,
    TEXT_DEATHWING_PUNISHMENT           = 51516,

    SOUND_ARYGOS_AT_GREAT_RISK          = 24845,
    SOUND_ARYGOS_PLACE_SECURE           = 24846
};

enum Actions
{
    ACTION_BREATH_WARNING               = 1,
    ACTION_BREAK_SHIELD
};

enum Stages : uint8
{
    STAGE_ENTRANCE                      = 0,
    STAGE_FIRST_SENTRY,
    STAGE_MORE_SENTRIES,
    STAGE_WRAITHS,
    STAGE_LIBRARIUM,
    STAGE_CEREDOS,
    STAGE_TWILIGHT_DRAGONS,
    STAGE_THYRINAR,
    STAGE_VISION
};

// The way to each of the stages, it starts at the current position of Tarecgosa
std::vector<Position> const StagePaths[] =
{
    { },
    { { 200.0f, -5.0f, -16.6f }, { 260.0f, -1.0f, -16.6f }, { 296.0f, 0.0f, -16.6f } },
    { { 300.0f, 43.0f, -16.6f }, { 300.0f, 54.0f, -16.6f }, { 300.0f, 96.0f, -16.6f } },
    { { 306.0f, 134.0f, -16.4f }, { 310.0f, 146.0f, -18.5f }, { 318.0f, 153.0f, -22.5f }, { 325.0f, 155.0f, -23.0f }, { 367.0f, 157.0f, -34.0f }, { 373.0f, 158.0f, -34.4f }, { 405.0f, 171.0f, -34.6f } },
    {
        { 427.0f, 177.0f, -34.6f }, { 430.0f, 177.0f, -34.6f }, { 473.0f, 157.5f, -34.2f }, { 478.0f, 157.0f, -33.6f }, { 521.0f, 155.0f, -23.0f }, { 528.0f, 153.0f, -23.0f }, { 533.0f, 149.0f, -20.0f },
        { 536.0f, 146.0f, -18.0f }, { 538.0f, 139.0f, -18.0f }, { 546.0f, 103.0f, -16.4f }, { 545.0f, 95.0f, -16.5f }, { 538.0f, 92.0f, -16.3f }, { 526.0f, 92.0f, -16.3f }
    },
    { { 538.0f, 92.0f, -16.3f }, { 554.0f, 92.0f, -16.6f } },
    { { 588.0f, 95.0f, -16.6f }, { 600.0f, 98.0f, -17.9f }, { 607.0f, 98.0f, -17.6f }, { 613.0f, 91.0f, -18.3f } },
    { { 616.0f, 86.0f, -19.6f }, { 620.0f, 80.0f, -19.9f } }
};

Position const ThyrinarSpawnPosition    = { 637.0f, 78.0f, -20.0f, 3.14f };
Position const ArygosVisionPosition     = { 634.0f, 66.0f, -20.4f, 1.57f };
Position const DeathwingVisionPosition  = { 634.0f, 90.0f, -19.5f, 4.71f };

float const TarecgosaRunSpeed           = 7.0f;
float const StageStartDistance          = 35.0f;
float const CreditDistance              = 100.0f;

void SpeakLine(Unit* speaker, uint32 textId, WorldObject const* target = nullptr, uint32 soundId = 0)
{
    speaker->Say(textId, target);
    if (!soundId)
        if (BroadcastText const* text = sObjectMgr->GetBroadcastText(textId))
            soundId = text->SoundEntriesID;
    if (soundId)
        speaker->PlayDirectSound(soundId);
}

// 53505 - Tarecgosa. Controls the whole scenario
struct npc_nexus_tarecgosa : public ScriptedAI
{
    npc_nexus_tarecgosa(Creature* creature) : ScriptedAI(creature), _summons(creature), _stage(STAGE_ENTRANCE), _active(false), _waitingForPlayer(false),
        _moveTime(0), _checkTimer(1000), _damageTimer(2000)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        ResetScenario();
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // Arygos' guards are not able to defeat her
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->HealthBelowPctDamaged(20, damage))
            damage = 0;
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
        _enemyGUIDs.erase(summon->GetGUID());
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (!_active || !_enemyGUIDs.erase(summon->GetGUID()))
            return;

        if (summon->GetGUID() == _freezingSentinelGUID && _stage == STAGE_LIBRARIUM)
        {
            // The second sentinel is not able to hold Tarecgosa alone
            _freezingSentinelGUID.Clear();
            me->RemoveAurasDueToSpell(SPELL_FROST_RAY);
            me->SetControlled(false, UNIT_STATE_ROOT);
            for (ObjectGuid const& guid : _enemyGUIDs)
            {
                if (Creature* enemy = ObjectAccessor::GetCreature(*me, guid))
                {
                    enemy->InterruptNonMeleeSpells(true);
                    enemy->SetReactState(REACT_AGGRESSIVE);
                    enemy->AI()->AttackStart(me);
                    Assist(enemy);
                }
            }

            // The hunters join one after another
            SummonEnemy(NPC_MAGIC_HUNTER, { 500.0f, 95.0f, -16.3f, 0.0f }, GetPlayer());
            _scheduler.Schedule(15s, [this](TaskContext /*context*/)
            {
                if (!_enemyGUIDs.empty())
                    SummonEnemy(NPC_MAGIC_HUNTER, { 500.0f, 85.0f, -16.3f, 0.0f }, GetPlayer());
            });
        }

        if (_stage == STAGE_THYRINAR && summon->GetEntry() == NPC_THYRINAR)
        {
            _enemyGUIDs.clear();
            _summons.DespawnEntry(NPC_TWILIGHT_INVADER);
            _summons.DespawnEntry(NPC_TWILIGHT_BEAM_TARGET);
        }

        if (_stage == STAGE_CEREDOS && summon->GetEntry() == NPC_MAGIC_HUNTER)
        {
            // Ceredos follows his hunter
            _scheduler.Schedule(2s, [this](TaskContext /*context*/)
            {
                SummonEnemy(NPC_CEREDOS, { 584.0f, 85.0f, -16.8f, 3.14f }, GetPlayer());
            });
            return;
        }

        if (_enemyGUIDs.empty())
            CompleteStage();
        else if (!me->GetVictim() && me->HasReactState(REACT_AGGRESSIVE))
            AssistAny();
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_BREATH_WARNING:
                SpeakLine(me, TEXT_AVOID_HIS_BREATH, GetPlayer());
                break;
            case ACTION_BREAK_SHIELD:
                SpeakLine(me, TEXT_DESTROYED_HIS_SHIELD, GetPlayer());
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (_checkTimer <= diff)
        {
            _checkTimer = 1000;
            if (_active)
                CheckPlayer();
            else
                SearchPlayer();
        }
        else
            _checkTimer -= diff;

        if (!_active)
            return;

        UpdateMovement(diff);
        UpdateCombat(diff);
    }

private:
    Player* GetPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    bool IsOnQuest(Player const* player) const
    {
        return player->IsAlive() && player->GetQuestStatus(QUEST_THROUGH_A_GLASS_DARKLY) == QUEST_STATUS_INCOMPLETE && player->IsInPhase(me);
    }

    void ResetScenario()
    {
        _active = false;
        _waitingForPlayer = false;
        _stage = STAGE_ENTRANCE;
        _moveTime = 0;
        _playerGUID.Clear();
        _freezingSentinelGUID.Clear();
        _enemyGUIDs.clear();
        _scheduler.CancelAll();
        _summons.DespawnAll();
        me->SetVisible(true);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->RemoveAllAuras();
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
        me->SetFullHealth();
        me->GetMotionMaster()->Clear();
        me->NearTeleportTo(me->GetHomePosition());
    }

    void SearchPlayer()
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 30.0f);
        for (Player* player : players)
        {
            if (!IsOnQuest(player) || player->IsBeingTeleported())
                continue;

            _active = true;
            _playerGUID = player->GetGUID();
            me->SetFacingToObject(player);
            _scheduler.Schedule(2s, [this](TaskContext /*context*/) { SpeakLine(me, TEXT_THROUGH_THIS_HALL, GetPlayer()); })
                .Schedule(6s, [this](TaskContext /*context*/) { SpeakLine(me, TEXT_STAY_CLOSE, GetPlayer()); })
                .Schedule(11s, [this](TaskContext /*context*/) { MoveToStage(STAGE_FIRST_SENTRY); });
            return;
        }
    }

    void CheckPlayer()
    {
        Player* player = GetPlayer();
        if (!player || !IsOnQuest(player))
        {
            ResetScenario();
            return;
        }

        if (_waitingForPlayer && me->IsWithinDist(player, StageStartDistance))
        {
            _waitingForPlayer = false;
            StartStage(player);
        }

        // Nobody is allowed to end the fight by hiding
        for (ObjectGuid const& guid : _enemyGUIDs)
            if (Creature* enemy = ObjectAccessor::GetCreature(*me, guid))
                if (enemy->IsAlive() && enemy->HasReactState(REACT_AGGRESSIVE) && !enemy->IsEngaged() && !enemy->IsInEvadeMode())
                    enemy->AI()->AttackStart(player);
    }

    void MoveToStage(uint8 stage)
    {
        _stage = stage;
        std::vector<Position> const& waypoints = StagePaths[stage];
        me->SetWalk(false);

        // The first point of a spline is always the current position
        std::vector<Position> path = { me->GetPosition() };

        // The fights end at different positions
        PathGenerator generator(me);
        if (generator.CalculatePath(waypoints.front()) && generator.GetPathType() == PATHFIND_NORMAL)
            for (size_t i = 1; i + 1 < generator.GetPath().size(); ++i)
                AddToPath(path, { generator.GetPath()[i].x, generator.GetPath()[i].y, generator.GetPath()[i].z });
        for (Position const& waypoint : waypoints)
            AddToPath(path, waypoint);

        float distance = 0.0f;
        for (size_t i = 1; i < path.size(); ++i)
            distance += path[i - 1].GetExactDist(path[i]);

        _moveTime = uint32(distance / TarecgosaRunSpeed * float(IN_MILLISECONDS)) + 500;
        me->GetMotionMaster()->MoveSmoothPath(stage, path.data(), path.size(), false, false, TarecgosaRunSpeed);
    }

    // Follows the ground, the straight line between two points passes through stairs and ramps
    void AddToPath(std::vector<Position>& path, Position const& destination) const
    {
        Position const start = path.back();
        uint32 const steps = std::max<uint32>(1, uint32(std::ceil(start.GetExactDist2d(&destination) / 4.0f)));
        for (uint32 i = 1; i <= steps; ++i)
        {
            float const progress = float(i) / float(steps);
            float const x = start.GetPositionX() + (destination.GetPositionX() - start.GetPositionX()) * progress;
            float const y = start.GetPositionY() + (destination.GetPositionY() - start.GetPositionY()) * progress;
            float const z = start.GetPositionZ() + (destination.GetPositionZ() - start.GetPositionZ()) * progress;
            float groundZ = z;
            me->UpdateGroundPositionZ(x, y, groundZ);
            path.emplace_back(x, y, std::fabs(groundZ - z) < 4.0f ? groundZ : z);
        }
    }

    void UpdateMovement(uint32 diff)
    {
        if (!_moveTime)
            return;

        if (_moveTime > diff)
        {
            _moveTime -= diff;
            return;
        }

        _moveTime = 0;
        Position const& destination = StagePaths[_stage].back();
        if (me->GetExactDist(destination) > 3.0f)
            me->NearTeleportTo(destination.GetPositionX(), destination.GetPositionY(), destination.GetPositionZ(), me->GetOrientation());
        if (Player* player = GetPlayer())
            me->SetFacingToObject(player);
        _waitingForPlayer = true;
    }

    Creature* SummonEnemy(uint32 entry, Position const& position, Unit* target)
    {
        Creature* enemy = me->SummonCreature(entry, position, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 15 * IN_MILLISECONDS);
        if (!enemy)
            return nullptr;

        _enemyGUIDs.insert(enemy->GetGUID());
        enemy->SetFaction(FACTION_NEXUS_GUARDIAN);
        enemy->CastSpell(enemy, SPELL_TELEPORT_VISUAL_ONLY, true);
        if (target)
            enemy->AI()->AttackStart(target);
        return enemy;
    }

    void Assist(Creature* enemy)
    {
        me->SetReactState(REACT_AGGRESSIVE);
        AttackStart(enemy);
    }

    void AssistAny()
    {
        for (ObjectGuid const& guid : _enemyGUIDs)
        {
            if (Creature* enemy = ObjectAccessor::GetCreature(*me, guid))
            {
                Assist(enemy);
                return;
            }
        }
    }

    // Tarecgosa slowly wears her enemies down
    void UpdateCombat(uint32 diff)
    {
        Unit* victim = me->GetVictim();
        if (!victim || !me->HasReactState(REACT_AGGRESSIVE) || !victim->IsAlive() || me->HasUnitState(UNIT_STATE_STUNNED | UNIT_STATE_ROOT))
            return;

        if (_damageTimer <= diff)
        {
            _damageTimer = 2000;
            if (me->IsWithinMeleeRange(victim))
            {
                Unit::DealDamage(me, victim, victim->CountPctFromMaxHealth(3), 0, SPELL_DIRECT_DAMAGE, SPELL_SCHOOL_MASK_FROST);
                if (!me->GetVictim())
                    return;
            }
        }
        else
            _damageTimer -= diff;

        DoMeleeAttackIfReady();
    }

    void StartStage(Player* player)
    {
        switch (_stage)
        {
            case STAGE_FIRST_SENTRY:
                SpeakLine(me, TEXT_SECURITY_IS_STRONGER, player);
                _scheduler.Schedule(6s, [this](TaskContext /*context*/)
                {
                    SpeakLine(me, TEXT_SENTRY_APPROACHES, GetPlayer());
                }).Schedule(9s, [this](TaskContext /*context*/)
                {
                    Player* player = GetPlayer();
                    if (Creature* sentinel = SummonEnemy(NPC_ICEBOUND_SENTINEL, { 300.0f, 34.0f, -16.5f, 4.71f }, player))
                        Assist(sentinel);
                    SummonEnemy(NPC_MAGIC_HUNTER, { 292.0f, 28.0f, -16.5f, 4.71f }, player);
                    SpeakLine(me, TEXT_ASSIST_ME, player);
                }).Schedule(20s, [this](TaskContext /*context*/)
                {
                    if (!_enemyGUIDs.empty())
                        SummonEnemy(NPC_MAGIC_HUNTER, { 308.0f, 28.0f, -16.5f, 4.71f }, GetPlayer());
                });
                break;
            case STAGE_MORE_SENTRIES:
                SpeakLine(me, TEXT_MORE_SENTRIES, player);
                _scheduler.Schedule(3s, [this](TaskContext /*context*/)
                {
                    SummonEnemy(NPC_ICEBOUND_SENTINEL, { 303.0f, 70.0f, -16.5f, 1.57f }, GetPlayer());
                    if (Creature* sentinel = SummonEnemy(NPC_ICEBOUND_SENTINEL, { 304.0f, 124.0f, -16.5f, 4.71f }, me))
                        Assist(sentinel);
                }).Schedule(6s, [this](TaskContext /*context*/)
                {
                    SpeakLine(me, TEXT_HANDLE_THIS_ONE, GetPlayer());
                });
                break;
            case STAGE_WRAITHS:
                for (uint8 i = 0; i < 5; ++i)
                {
                    float const angle = float(M_PI) * 2.0f / 5.0f * i;
                    SummonEnemy(NPC_IMPRISONED_WRAITH, me->GetFirstCollisionPosition(9.0f, angle), player);
                }
                AssistAny();
                break;
            case STAGE_LIBRARIUM:
            {
                SpeakLine(me, TEXT_CANNOT_AFFORD_DELAY, player);
                me->TextEmote(TEXT_EMOTE_DEFEAT_THE_HUNTERS, player, true);
                me->SetReactState(REACT_PASSIVE);
                me->SetControlled(true, UNIT_STATE_ROOT);
                if (Creature* sentinel = SummonEnemy(NPC_ICEBOUND_SENTINEL, { 508.0f, 98.0f, -16.3f, 0.0f }, player))
                    _freezingSentinelGUID = sentinel->GetGUID();
                if (Creature* sentinel = SummonEnemy(NPC_ICEBOUND_SENTINEL, { 508.0f, 82.0f, -16.3f, 0.4f }, nullptr))
                {
                    sentinel->SetReactState(REACT_PASSIVE);
                    sentinel->CastSpell(me, SPELL_FROST_RAY, true);
                }
                break;
            }
            case STAGE_CEREDOS:
                me->TextEmote(TEXT_EMOTE_PIERCING_HOWL, player, true);
                me->SetFacingTo(0.0f);
                me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_READY_SPELL_OMNI);
                SpeakLine(me, TEXT_PROTECT_ME, player);
                _scheduler.Schedule(3s, [this](TaskContext /*context*/)
                {
                    SummonEnemy(NPC_MAGIC_HUNTER, { 584.0f, 92.0f, -16.8f, 3.14f }, GetPlayer());
                });
                break;
            case STAGE_TWILIGHT_DRAGONS:
                SpeakLine(me, TEXT_WE_HAVE_ARRIVED, player);
                _scheduler.Schedule(5s, [this](TaskContext /*context*/)
                {
                    SpeakLine(me, TEXT_TWILIGHT_DRAGONS, GetPlayer());
                    SummonEnemy(NPC_TWILIGHT_RIFTWEAVER, { 634.0f, 74.0f, -20.5f, 2.4f }, GetPlayer());
                    if (Creature* riftweaver = SummonEnemy(NPC_TWILIGHT_RIFTWEAVER, { 632.0f, 92.0f, -19.2f, 3.1f }, me))
                        Assist(riftweaver);
                }).Schedule(9s, [this](TaskContext /*context*/)
                {
                    SpeakLine(me, TEXT_DEFEND_YOURSELF, GetPlayer());
                });
                break;
            case STAGE_THYRINAR:
                me->SetReactState(REACT_PASSIVE);
                SummonEnemy(NPC_THYRINAR, ThyrinarSpawnPosition, player);
                _scheduler.Schedule(2s, [this](TaskContext /*context*/)
                {
                    // Tarecgosa is held by a dark rune until Thyrinar is defeated
                    me->AttackStop();
                    DoCastSelf(SPELL_TWILIGHT_PRISON, true);
                    SpeakLine(me, TEXT_ACCEPT_THE_BLESSING, GetPlayer());
                }).Schedule(5s, [this](TaskContext context)
                {
                    if (Player* player = GetPlayer())
                    {
                        if (context.GetRepeatCounter())
                            SpeakLine(me, TEXT_FILLED_WITH_MY_POWER, player);
                        me->CastSpell(player, SPELL_ESSENCE_OF_THE_BLUE, true);
                    }
                    context.Repeat(45s);
                });
                break;
            default:
                break;
        }
    }

    void CompleteStage()
    {
        _scheduler.CancelAll();
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE);
        me->RemoveAurasDueToSpell(SPELL_TWILIGHT_PRISON);
        me->SetFullHealth();

        if (_stage == STAGE_THYRINAR)
        {
            StartVision();
            return;
        }

        switch (_stage)
        {
            case STAGE_FIRST_SENTRY:
            case STAGE_MORE_SENTRIES:
                SpeakLine(me, TEXT_FOLLOW_ME, GetPlayer());
                break;
            case STAGE_TWILIGHT_DRAGONS:
                SpeakLine(me, TEXT_ACROSS_THE_CHASM, GetPlayer());
                break;
            default:
                break;
        }

        _scheduler.Schedule(3s, [this](TaskContext /*context*/) { MoveToStage(_stage + 1); });
    }

    void VisionLine(Milliseconds time, uint32 entry, uint32 textId, uint32 soundId = 0)
    {
        _scheduler.Schedule(time, [this, entry, textId, soundId](TaskContext /*context*/)
        {
            for (ObjectGuid const& guid : _summons)
                if (guid.GetEntry() == entry)
                    if (Creature* speaker = ObjectAccessor::GetCreature(*me, guid))
                        SpeakLine(speaker, textId, nullptr, soundId);
        });
    }

    // The Timeless Eye shows what has happened at the Eye of Eternity
    void StartVision()
    {
        _stage = STAGE_VISION;
        _scheduler.Schedule(3s, [this](TaskContext /*context*/)
        {
            for (auto const& [entry, position] : { std::make_pair(NPC_ARYGOS_VISION, ArygosVisionPosition), std::make_pair(NPC_DEATHWING_VISION, DeathwingVisionPosition) })
            {
                if (Creature* actor = me->SummonCreature(entry, position, TEMPSUMMON_MANUAL_DESPAWN))
                {
                    actor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                    actor->SetReactState(REACT_PASSIVE);
                    actor->SetObjectScale(0.4f);
                }
            }
        });

        VisionLine(6s,  NPC_ARYGOS_VISION,    TEXT_ARYGOS_AT_GREAT_RISK, SOUND_ARYGOS_AT_GREAT_RISK);
        VisionLine(14s, NPC_DEATHWING_VISION, TEXT_DEATHWING_CALM_YOURSELF);
        VisionLine(20s, NPC_DEATHWING_VISION, TEXT_DEATHWING_KALECGOS_DEAD);
        VisionLine(27s, NPC_ARYGOS_VISION,    TEXT_ARYGOS_PLACE_SECURE, SOUND_ARYGOS_PLACE_SECURE);
        VisionLine(33s, NPC_DEATHWING_VISION, TEXT_DEATHWING_YOUR_REIGN);
        VisionLine(40s, NPC_DEATHWING_VISION, TEXT_DEATHWING_BE_WARNED);
        VisionLine(46s, NPC_DEATHWING_VISION, TEXT_DEATHWING_PUNISHMENT);
        _scheduler.Schedule(53s, [this](TaskContext /*context*/)
        {
            // Completing the quest changes the phase of the players. Tarecgosa waits for them there
            std::vector<Player*> players;
            me->GetPlayerListInGrid(players, CreditDistance);
            for (Player* player : players)
                if (IsOnQuest(player))
                    player->KilledMonsterCredit(CREDIT_VISION_WITNESSED);
            ResetScenario();
        });
    }

    SummonList _summons;
    TaskScheduler _scheduler;
    GuidSet _enemyGUIDs;
    ObjectGuid _playerGUID;
    ObjectGuid _freezingSentinelGUID;
    uint8 _stage;
    bool _active;
    bool _waitingForPlayer;
    uint32 _moveTime;
    uint32 _checkTimer;
    uint32 _damageTimer;
};

struct GuardianSpell
{
    uint32 Entry;
    uint32 SpellId;
    Milliseconds InitialTime;
    Milliseconds RepeatTime;
};

GuardianSpell const GuardianSpells[] =
{
    { NPC_MAGIC_HUNTER,        SPELL_ARCANE_MISSILES,    7s,  20s },
    { NPC_ICEBOUND_SENTINEL,   SPELL_ICE_ERUPTION,       6s,  15s },
    { NPC_IMPRISONED_WRAITH,   SPELL_FROSTBOLT,          2s,  6s  },
    { NPC_TWILIGHT_RIFTWEAVER, SPELL_TWILIGHT_BLAST,     2s,  6s  },
    { NPC_TWILIGHT_RIFTWEAVER, SPELL_TWILIGHT_EXPLOSION, 9s,  14s },
    { NPC_TWILIGHT_INVADER,    SPELL_TWILIGHT_BLAST,     4s,  12s }
};

// 53414 - Magic Hunter
// 53484 - Icebound Sentinel
// 53486 - Twilight Invader
// 53513 - Imprisoned Wraith
// 53532 - Twilight Riftweaver
// 53614 - Ceredos
struct npc_nexus_legendary_guardian : public ScriptedAI
{
    npc_nexus_legendary_guardian(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _scheduler.CancelAll();
        for (GuardianSpell const& spell : GuardianSpells)
        {
            if (spell.Entry != me->GetEntry())
                continue;

            _scheduler.Schedule(spell.InitialTime, spell.InitialTime + 5s, [this, &spell](TaskContext context)
            {
                if (me->HasUnitState(UNIT_STATE_CASTING))
                {
                    context.Repeat(1s);
                    return;
                }

                DoCastVictim(spell.SpellId);
                context.Repeat(spell.RepeatTime);
            });
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _scheduler.Update(diff);
        if (!me->HasUnitState(UNIT_STATE_CASTING))
            DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
};

// 53472 - Thyrinar
struct npc_nexus_thyrinar : public ScriptedAI
{
    npc_nexus_thyrinar(Creature* creature) : ScriptedAI(creature), _summonedInvaders(0) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _summonedInvaders = 0;
        _events.Reset();
        _events.ScheduleEvent(EVENT_TWILIGHT_BLAST, 3s);
        _events.ScheduleEvent(EVENT_TWILIGHT_EXPLOSION, 11s);
        _events.ScheduleEvent(EVENT_TWILIGHT_RESTORATION, 20s);
        _events.ScheduleEvent(EVENT_TWISTING_TWILIGHT, 32s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_summonedInvaders < 2 && me->HealthBelowPctDamaged(_summonedInvaders ? 33 : 66, damage))
        {
            ++_summonedInvaders;
            _events.ScheduleEvent(EVENT_SUMMON_INVADER, 1ms);
        }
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
                case EVENT_TWILIGHT_BLAST:
                    DoCastVictim(SPELL_TWILIGHT_BLAST);
                    _events.Repeat(7s);
                    break;
                case EVENT_TWILIGHT_EXPLOSION:
                    DoCastVictim(SPELL_TWILIGHT_EXPLOSION);
                    _events.Repeat(17s);
                    break;
                case EVENT_TWILIGHT_RESTORATION:
                    DoCastSelf(SPELL_TWILIGHT_RESTORATION);
                    _events.ScheduleEvent(EVENT_BREAK_SHIELD, 10s);
                    _events.Repeat(40s);
                    break;
                case EVENT_BREAK_SHIELD:
                    // Not every class is able to remove the effect
                    if (me->HasAura(SPELL_TWILIGHT_RESTORATION))
                    {
                        me->RemoveAurasDueToSpell(SPELL_TWILIGHT_RESTORATION);
                        InformTarecgosa(ACTION_BREAK_SHIELD);
                    }
                    break;
                case EVENT_TWISTING_TWILIGHT:
                    CastTwistingTwilight();
                    _events.Repeat(45s);
                    break;
                case EVENT_SUMMON_INVADER:
                    if (Creature* tarecgosa = GetTarecgosa())
                    {
                        if (Creature* invader = tarecgosa->SummonCreature(NPC_TWILIGHT_INVADER, ThyrinarSpawnPosition, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10 * IN_MILLISECONDS))
                        {
                            invader->SetFaction(FACTION_NEXUS_GUARDIAN);
                            invader->CastSpell(invader, SPELL_TELEPORT_VISUAL_ONLY, true);
                            invader->AI()->AttackStart(me->GetVictim());
                        }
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
    enum Events
    {
        EVENT_TWILIGHT_BLAST = 1,
        EVENT_TWILIGHT_EXPLOSION,
        EVENT_TWILIGHT_RESTORATION,
        EVENT_BREAK_SHIELD,
        EVENT_TWISTING_TWILIGHT,
        EVENT_SUMMON_INVADER
    };

    Creature* GetTarecgosa() const
    {
        TempSummon* summon = me->ToTempSummon();
        return summon ? summon->GetSummonerCreatureBase() : nullptr;
    }

    void InformTarecgosa(int32 action) const
    {
        if (Creature* tarecgosa = GetTarecgosa())
            if (tarecgosa->IsAIEnabled())
                tarecgosa->AI()->DoAction(action);
    }

    // The beam follows its target slowly and burns the ground
    void CastTwistingTwilight()
    {
        Unit* victim = me->GetVictim();
        Creature* tarecgosa = GetTarecgosa();
        if (!victim || !tarecgosa)
            return;

        Position position = me->GetPosition();
        Creature* target = tarecgosa->SummonCreature(NPC_TWILIGHT_BEAM_TARGET, position, TEMPSUMMON_TIMED_DESPAWN, 18 * IN_MILLISECONDS);
        if (!target)
            return;

        target->SetReactState(REACT_PASSIVE);
        target->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        target->SetWalk(true);
        target->GetMotionMaster()->MoveFollow(victim, 0.0f, 0.0f);
        DoCast(target, SPELL_TWISTING_TWILIGHT);
        InformTarecgosa(ACTION_BREATH_WARNING);
    }

    EventMap _events;
    uint8 _summonedInvaders;
};
}

void AddSC_nexus_through_a_glass_darkly()
{
    using namespace Nexus;
    using namespace Nexus::ThroughAGlassDarkly;
    RegisterCreatureAIWithFactory(npc_nexus_tarecgosa, GetNexusAI);
    RegisterCreatureAIWithFactory(npc_nexus_legendary_guardian, GetNexusAI);
    RegisterCreatureAIWithFactory(npc_nexus_thyrinar, GetNexusAI);
}
