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


#include "end_time.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

#include <array>

namespace EndTime::EchoOfTyrande
{
enum Spells
{
    // Echo of Tyrande
    SPELL_IN_SHADOW                 = 101841,
    SPELL_DARK_MOONLIGHT            = 102414,
    SPELL_MOONBOLT                  = 102193,
    SPELL_STARDUST                  = 102173,
    SPELL_MOONLANCE                 = 102151,
    SPELL_EYES_OF_THE_GODDESS_1     = 102181,
    SPELL_EYES_OF_THE_GODDESS_2     = 102605,
    SPELL_EYES_OF_THE_GODDESS_3     = 102606,
    SPELL_LUNAR_GUIDANCE            = 102472,
    SPELL_TEARS_OF_ELUNE            = 102241,
    SPELL_ACHIEVEMENT_CREDIT        = 102542,
    SPELL_ACHIEVEMENT_TRACKER       = 102491, // The healer fails the achievement when he is hit in melee

    // Pool of Moonlight
    SPELL_MOONLIGHT                 = 101946,
    SPELL_MOONLIGHT_VISUAL          = 102479,

    // Moonlance
    SPELL_MOONLANCE_PERIODIC        = 102150,
    SPELL_MOONLANCE_SPLIT           = 102152,

    // Eye of Elune
    SPELL_PIERCING_GAZE_OF_ELUNE    = 102182
};

enum Events
{
    // Pools of Moonlight
    EVENT_CHECK_PLAYERS = 1,
    EVENT_NEXT_POOL,
    EVENT_LIGHT_POOL,
    EVENT_CHECK_POOL,
    EVENT_SEND_ATTACKERS,
    EVENT_DARK_MOONLIGHT,
    EVENT_MAKE_ATTACKABLE,

    // Combat
    EVENT_MOONBOLT,
    EVENT_STARDUST,
    EVENT_MOONLANCE,
    EVENT_EYES_OF_THE_GODDESS,
    EVENT_LUNAR_GUIDANCE,
    EVENT_TEARS_OF_ELUNE,

    // Moonlance
    EVENT_SPLIT
};

enum Texts
{
    SAY_INTRO           = 0, // one line for each pool of moonlight, offset until group Id 4
    SAY_AGGRO           = 5,
    SAY_GUIDANCE_1      = 6,
    SAY_GUIDANCE_2      = 7,
    SAY_TEARS_OF_ELUNE  = 8,
    SAY_EYES            = 9,
    SAY_MOONLANCE       = 10,
    SAY_SLAY            = 11,
    SAY_DEATH           = 12,
    EMOTE_POOL          = 13, // one emote for each pool of moonlight, offset until group Id 17
    EMOTE_POOL_FADES    = 18,
    EMOTE_DARK_POOL     = 19,
    EMOTE_GUIDANCE      = 20,
    EMOTE_TEARS         = 21
};

constexpr uint8 PoolCount           = 5;
constexpr float PoolStartDistance   = 75.0f;    // distance to the first pool at which the event starts
constexpr float PoolDistance        = 25.0f;    // players have to stay near the active pool to attract further attackers
constexpr uint8 AttackersPerWave    = 4;

// Pools in the order in which they light up
std::array<Position, PoolCount> const PoolPositions =
{
    Position(2903.26f, 63.1788f,  3.2449f),
    Position(2862.83f, 131.462f,  3.18436f),
    Position(2756.57f, 129.971f,  5.58215f),
    Position(2695.44f, 28.7969f,  1.2324f),
    Position(2792.82f, 1.93924f,  2.46328f)
};

struct boss_echo_of_tyrande : public BossAI
{
    boss_echo_of_tyrande(Creature* creature) : BossAI(creature, DATA_ECHO_OF_TYRANDE), _activePool(0), _eyesCount(0), _guidanceCount(0), _moonlanceAnnounced(false), _tearsCast(false) { }

    void Reset() override
    {
        _Reset();
        _eyesCount = 0;
        _guidanceCount = 0;
        _moonlanceAnnounced = false;
        _tearsCast = false;

        if (instance->GetData(DATA_TYRANDE_POOLS_OF_MOONLIGHT))
            events.ScheduleEvent(EVENT_MAKE_ATTACKABLE, 1s);
        else
            events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        // Achievement "Moon Guard" has already been decided on the way to Tyrande
        DoCastAOE(SPELL_ACHIEVEMENT_CREDIT, true);
        DoCastSelf(SPELL_DARK_MOONLIGHT, true);
        events.ScheduleEvent(EVENT_MOONBOLT, 1s);
        events.ScheduleEvent(EVENT_STARDUST, 8s);
        events.ScheduleEvent(EVENT_MOONLANCE, 12s);
        events.ScheduleEvent(EVENT_EYES_OF_THE_GODDESS, 30s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        me->RemoveAllDynObjects();
        summons.DespawnAll();
        _DespawnAtEvade();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        me->RemoveAllDynObjects();
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        if (spell->Id == SPELL_LUNAR_GUIDANCE)
            Talk(EMOTE_GUIDANCE);
        else if (spell->Id == SPELL_TEARS_OF_ELUNE)
            Talk(EMOTE_TEARS);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!me->IsEngaged())
            return;

        if ((_guidanceCount == 0 && me->HealthBelowPctDamaged(80, damage)) || (_guidanceCount == 1 && me->HealthBelowPctDamaged(55, damage)))
        {
            ++_guidanceCount;
            events.ScheduleEvent(EVENT_LUNAR_GUIDANCE, 1ms);
        }

        if (!_tearsCast && me->HealthBelowPctDamaged(30, damage))
        {
            _tearsCast = true;
            events.ScheduleEvent(EVENT_TEARS_OF_ELUNE, 1ms);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsEngaged())
        {
            UpdatePoolEvent(diff);
            return;
        }

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_STUNNED))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_MOONBOLT:
                    DoCastVictim(SPELL_MOONBOLT);
                    events.Repeat(2s);
                    break;
                case EVENT_STARDUST:
                    DoCastAOE(SPELL_STARDUST);
                    events.Repeat(12s, 15s);
                    break;
                case EVENT_MOONLANCE:
                    if (!_moonlanceAnnounced)
                    {
                        _moonlanceAnnounced = true;
                        Talk(SAY_MOONLANCE);
                    }
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 60.0f, true))
                        DoCast(target, SPELL_MOONLANCE);
                    events.Repeat(7s, 10s);
                    break;
                case EVENT_EYES_OF_THE_GODDESS:
                {
                    static constexpr std::array<uint32, 3> eyeSpells = { SPELL_EYES_OF_THE_GODDESS_1, SPELL_EYES_OF_THE_GODDESS_2, SPELL_EYES_OF_THE_GODDESS_3 };
                    if (_eyesCount == 0)
                        Talk(SAY_EYES);
                    DoCastSelf(eyeSpells[_eyesCount % eyeSpells.size()]);
                    ++_eyesCount;
                    events.Repeat(26s);
                    break;
                }
                case EVENT_LUNAR_GUIDANCE:
                    Talk(me->HasAura(SPELL_LUNAR_GUIDANCE) ? SAY_GUIDANCE_2 : SAY_GUIDANCE_1);
                    DoCastSelf(SPELL_LUNAR_GUIDANCE);
                    break;
                case EVENT_TEARS_OF_ELUNE:
                    Talk(SAY_TEARS_OF_ELUNE);
                    DoCastSelf(SPELL_TEARS_OF_ELUNE);
                    // There are no eyes in the first part of the rain
                    events.RescheduleEvent(EVENT_EYES_OF_THE_GODDESS, 40s);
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
    // Players have to fight off the servants of Tyrande in five pools of moonlight before the boss can be attacked
    void UpdatePoolEvent(uint32 diff)
    {
        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_PLAYERS:
                    if (IsPlayerNearPool(0, PoolStartDistance))
                        StartPoolEvent();
                    else
                        events.Repeat(1s);
                    break;
                case EVENT_NEXT_POOL:
                    Talk(SAY_INTRO + _activePool);
                    events.ScheduleEvent(EVENT_LIGHT_POOL, 7s + 500ms);
                    break;
                case EVENT_LIGHT_POOL:
                    LightPool();
                    break;
                case EVENT_CHECK_POOL:
                    if (HasAttackerLeft())
                        events.Repeat(1s);
                    else
                        ActivateNextPool();
                    break;
                case EVENT_SEND_ATTACKERS:
                    SendAttackers();
                    events.Repeat(6s);
                    break;
                case EVENT_DARK_MOONLIGHT:
                    Talk(EMOTE_DARK_POOL);
                    MakeAttackable();
                    break;
                case EVENT_MAKE_ATTACKABLE:
                    MakeAttackable();
                    break;
                default:
                    break;
            }
        }
    }

    bool IsPlayerNearPool(uint8 poolIndex, float distance) const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDist3d(&PoolPositions[poolIndex], distance))
                    return true;

        return false;
    }

    void StartPoolEvent()
    {
        _activePool = 0;
        me->setActive(true);

        for (GuidVector& attackers : _attackers)
            attackers.clear();

        for (uint32 entry : { NPC_TIME_TWISTED_SENTINEL, NPC_TIME_TWISTED_SABER_1, NPC_TIME_TWISTED_SABER_2, NPC_TIME_TWISTED_SABER_3, NPC_TIME_TWISTED_HUNTRESS })
        {
            std::vector<Creature*> creatures;
            me->GetCreatureListWithEntryInGrid(creatures, entry, 250.0f);
            for (Creature* creature : creatures)
            {
                if (!creature->IsAlive())
                    continue;

                uint8 nearestPool = 0;
                for (uint8 i = 1; i < PoolCount; ++i)
                    if (creature->GetExactDist2dSq(&PoolPositions[i]) < creature->GetExactDist2dSq(&PoolPositions[nearestPool]))
                        nearestPool = i;

                _attackers[nearestPool].push_back(creature->GetGUID());
            }
        }

        instance->SetData(DATA_TYRANDE_ACHIEVEMENT_FAILED, 0);
        DoCastAOE(SPELL_ACHIEVEMENT_TRACKER, true);
        ActivatePool();
    }

    void ActivatePool()
    {
        Talk(SAY_INTRO + _activePool);
        events.ScheduleEvent(EVENT_LIGHT_POOL, 4s);
    }

    void LightPool()
    {
        if (Creature* pool = GetPool(_activePool))
        {
            pool->CastSpell(pool, SPELL_MOONLIGHT, true);
            pool->CastSpell(pool, SPELL_MOONLIGHT_VISUAL, true);
        }

        Talk(EMOTE_POOL + _activePool);
        events.ScheduleEvent(EVENT_CHECK_POOL, 1s);
        events.ScheduleEvent(EVENT_SEND_ATTACKERS, 4s);
    }

    void ActivateNextPool()
    {
        events.CancelEvent(EVENT_SEND_ATTACKERS);
        if (Creature* pool = GetPool(_activePool))
        {
            pool->RemoveAurasDueToSpell(SPELL_MOONLIGHT);
            pool->RemoveAurasDueToSpell(SPELL_MOONLIGHT_VISUAL);
        }

        Talk(EMOTE_POOL_FADES);
        ++_activePool;
        if (_activePool < PoolCount)
        {
            events.ScheduleEvent(EVENT_NEXT_POOL, 1s);
            return;
        }

        me->setActive(false);
        instance->SetData(DATA_TYRANDE_POOLS_OF_MOONLIGHT, DONE);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        events.ScheduleEvent(EVENT_DARK_MOONLIGHT, 7s);
    }

    Creature* GetPool(uint8 poolIndex) const
    {
        std::vector<Creature*> pools;
        me->GetCreatureListWithEntryInGrid(pools, NPC_POOL_OF_MOONLIGHT, 250.0f);
        for (Creature* pool : pools)
            if (pool->GetExactDist2d(PoolPositions[poolIndex]) < 5.0f)
                return pool;

        return nullptr;
    }

    bool HasAttackerLeft() const
    {
        for (ObjectGuid const& guid : _attackers[_activePool])
            if (Creature* attacker = ObjectAccessor::GetCreature(*me, guid))
                if (attacker->IsAlive())
                    return true;

        return false;
    }

    void SendAttackers()
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDist3d(&PoolPositions[_activePool], PoolDistance))
                    players.push_back(player);

        if (players.empty())
            return;

        uint8 count = 0;
        for (ObjectGuid const& guid : _attackers[_activePool])
        {
            Creature* attacker = ObjectAccessor::GetCreature(*me, guid);
            if (!attacker || !attacker->IsAlive() || attacker->IsInCombat() || attacker->IsInEvadeMode())
                continue;

            attacker->EngageWithTarget(Trinity::Containers::SelectRandomContainerElement(players));
            if (++count >= AttackersPerWave)
                break;
        }
    }

    void MakeAttackable()
    {
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->RemoveAurasDueToSpell(SPELL_IN_SHADOW);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    std::array<GuidVector, PoolCount> _attackers;
    uint8 _activePool;
    uint8 _eyesCount;
    uint8 _guidanceCount;
    bool _moonlanceAnnounced;
    bool _tearsCast;
};

struct npc_echo_of_tyrande_moonlance : public NullCreatureAI
{
    npc_echo_of_tyrande_moonlance(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (InstanceScript* instance = me->GetInstanceScript())
            if (Creature* tyrande = instance->GetCreature(DATA_ECHO_OF_TYRANDE))
                if (tyrande != summoner && tyrande->IsAIEnabled())
                    tyrande->AI()->JustSummoned(me);

        float angle = summoner->GetOrientation();
        switch (me->GetEntry())
        {
            case NPC_MOONLANCE_SPLIT_LEFT:
                angle += float(M_PI) / 6.0f;
                break;
            case NPC_MOONLANCE_SPLIT_RIGHT:
                angle -= float(M_PI) / 6.0f;
                break;
            case NPC_MOONLANCE:
                _events.ScheduleEvent(EVENT_SPLIT, 2s);
                break;
            default:
                break;
        }

        me->SetFacingTo(angle);
        me->SetOrientation(Position::NormalizeOrientation(angle));
        DoCastSelf(SPELL_MOONLANCE_PERIODIC, true);

        // The lance pierces everything on its way, including obstacles
        Position destination = me->GetPosition();
        destination.m_positionX += std::cos(angle) * 60.0f;
        destination.m_positionY += std::sin(angle) * 60.0f;
        me->UpdateGroundPositionZ(destination.m_positionX, destination.m_positionY, destination.m_positionZ);
        me->GetMotionMaster()->MovePoint(0, destination, false, 7.0f);
        me->DespawnOrUnsummon(me->GetEntry() == NPC_MOONLANCE ? 2500 : 8000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_SPLIT)
        {
            me->RemoveAurasDueToSpell(SPELL_MOONLANCE_PERIODIC);
            me->GetMotionMaster()->Clear();
            me->StopMoving();
            DoCastSelf(SPELL_MOONLANCE_SPLIT, true);
        }
    }

private:
    EventMap _events;
};

struct npc_echo_of_tyrande_eye_of_elune : public NullCreatureAI
{
    npc_echo_of_tyrande_eye_of_elune(Creature* creature) : NullCreatureAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        // Each pair of eyes circles further away from Tyrande. Both eyes of a pair start at opposite sides.
        float radius = 0.0f;
        float angle = summoner->GetOrientation();
        switch (me->GetEntry())
        {
            case NPC_EYE_OF_ELUNE_2:
                angle += float(M_PI);
                [[fallthrough]];
            case NPC_EYE_OF_ELUNE_1:
                radius = 10.0f;
                break;
            case NPC_EYE_OF_ELUNE_4:
                angle += float(M_PI);
                [[fallthrough]];
            case NPC_EYE_OF_ELUNE_3:
                radius = 15.0f;
                break;
            case NPC_EYE_OF_ELUNE_6:
                angle += float(M_PI);
                [[fallthrough]];
            default:
                radius = 20.0f;
                break;
        }

        Position center = summoner->GetPosition();
        Position start = center;
        start.m_positionX += std::cos(angle) * radius;
        start.m_positionY += std::sin(angle) * radius;
        me->UpdateGroundPositionZ(start.m_positionX, start.m_positionY, start.m_positionZ);
        me->NearTeleportTo(start);
        me->GetMotionMaster()->MoveCirclePath(center.GetPositionX(), center.GetPositionY(), center.GetPositionZ(), radius, true, 16, 6.0f);
        DoCastSelf(SPELL_PIERCING_GAZE_OF_ELUNE);
    }
};

// 102242 - Tears of Elune
class spell_echo_of_tyrande_tears_of_elune : public SpellScript
{
    void HandleScriptEffect(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit()->GetPosition(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_echo_of_tyrande_tears_of_elune::HandleScriptEffect, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 102491 - Tyrande Achievement Tracker
class spell_echo_of_tyrande_achievement_tracker : public SpellScript
{
    static bool IsHealer(WorldObject const* target)
    {
        Player const* player = target->ToPlayer();
        if (!player)
            return false;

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

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject const* target) { return !target->IsPlayer(); });

        // Everybody is responsible for himself in a party without a healer
        if (std::any_of(targets.begin(), targets.end(), IsHealer))
            targets.remove_if([](WorldObject const* target) { return !IsHealer(target); });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_echo_of_tyrande_achievement_tracker::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};
}

void AddSC_boss_echo_of_tyrande()
{
    using namespace EndTime;
    using namespace EndTime::EchoOfTyrande;
    RegisterEndTimeCreatureAI(boss_echo_of_tyrande);
    RegisterEndTimeCreatureAI(npc_echo_of_tyrande_moonlance);
    RegisterEndTimeCreatureAI(npc_echo_of_tyrande_eye_of_elune);
    RegisterSpellScript(spell_echo_of_tyrande_tears_of_elune);
    RegisterSpellScript(spell_echo_of_tyrande_achievement_tracker);
}
