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
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"

namespace Naxxramas::Heroic::Noth
{
enum Spells
{
    SPELL_CURSE_OF_THE_PLAGUEBRINGER    = 130150,
    SPELL_CRIPPLE                       = 130154,
    SPELL_SUMMON_WARRIOR                = 130156,
    SPELL_SUMMON_CHAMPION               = 130158,
    SPELL_SUMMON_GUARDIAN               = 130160,
    SPELL_SUMMON_CONSTRUCT              = 130162,
    SPELL_TELEPORT_TO_BALCONY           = 29216,
    SPELL_TELEPORT_TO_GROUND            = 29231,
    SPELL_BERSERK                       = 26662
};

// Forward, backward, left and right
uint32 const BlinkSpells[] = { 29208, 29209, 29210, 29211 };

enum Texts
{
    SAY_AGGRO                           = 0,
    SAY_SUMMON                          = 1,
    SAY_SLAY                            = 2,
    SAY_DEATH                           = 3,
    EMOTE_SUMMON                        = 4, // on the ground
    EMOTE_SUMMON_WAVE                   = 5, // on the balcony
    EMOTE_TELEPORT_TO_BALCONY           = 6,
    EMOTE_TELEPORT_TO_GROUND            = 7,
    EMOTE_BLINK                         = 8
};

enum Events
{
    EVENT_CURSE                         = 1,
    EVENT_BLINK,
    EVENT_CALL_WARRIORS,
    EVENT_WARRIORS,
    EVENT_BALCONY,
    EVENT_ATTACKABLE,
    EVENT_CHECK_REACH,

    EVENT_BALCONY_TELEPORT,
    EVENT_WAVE,
    EVENT_CHECK_ROOM,
    EVENT_GROUND,

    EVENT_BERSERK
};

enum EventGroups
{
    GROUP_GROUND                        = 1,
    GROUP_BALCONY
};

Position const WarriorPositions[] =
{
    { 2648.83f, -3467.30f, 262.40f, 5.463f },
    { 2704.13f, -3462.44f, 262.40f, 4.312f },
    { 2722.42f, -3514.74f, 262.47f, 3.091f }
};

Position const ChampionPositions[] =
{
    { 2684.95f, -3457.55f, 262.58f, 4.622f },
    { 2704.22f, -3461.86f, 262.55f, 4.370f },
    { 2724.82f, -3466.21f, 262.62f, 3.856f },
    { 2722.03f, -3514.30f, 262.35f, 2.843f },
    { 2726.13f, -3534.64f, 262.31f, 2.603f },
    { 2711.72f, -3458.56f, 262.38f, 4.029f }
};

Position const GuardianPositions[] =
{
    { 2722.29f, -3514.68f, 262.43f, 2.870f },
    { 2706.78f, -3461.59f, 262.52f, 4.004f },
    { 2669.42f, -3463.75f, 262.63f, 5.078f },
    { 2646.93f, -3470.95f, 262.43f, 5.514f }
};

Position const ConstructPositions[] =
{
    { 2649.00f, -3456.00f, 264.00f, 5.463f },
    { 2727.00f, -3458.00f, 263.50f, 4.000f },
    { 2727.00f, -3534.00f, 268.00f, 2.603f }
};

struct VisitData
{
    Seconds TimeOnGround;       // before the teleport to the balcony
    Seconds TimeOnBalcony;      // he returns earlier when both waves are dead
    Seconds TimeBetweenWaves;
};

// The last row is used for every further visit
VisitData const Visits[] =
{
    {  90s,  70s, 30s },
    { 110s,  95s, 46s },
    { 180s, 120s, 60s }
};

constexpr uint8 WavesPerVisit = 2;
constexpr uint32 MaxSummons = 40;           // a raid that ignores the skeletons does not get more of them
constexpr Milliseconds FirstHitDelay = 2s;  // after a Blink, time for the tanks to taunt

struct boss_noth_heroic : public BossAI
{
    boss_noth_heroic(Creature* creature) : BossAI(creature, BOSS_NOTH), _visits(0), _waves(0), _onBalcony(false) { }

    void Reset() override
    {
        // Before the adds are removed: the last one that goes would start a ground phase in the next fight
        SetOnBalcony(false);
        _Reset();
        _visits = 0;
        _waves = 0;
        _waveAdds.clear();
        _reachCheck.Reset();
        instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(SPELL_CURSE_OF_THE_PLAGUEBRINGER, me));
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        bool const teleport = _onBalcony && me->IsAlive() && !me->IsInEvadeMode();

        BossAI::EnterEvadeMode(why);

        // His new position is known at the end of the map update only, a way home that starts later would begin on the balcony
        if (teleport)
            DoCastSelf(SPELL_TELEPORT_TO_GROUND, true);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        events.ScheduleEvent(EVENT_CURSE, randtime(9s, 12s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_CALL_WARRIORS, randtime(10s, 14s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_BLINK, randtime(25s, 30s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_BALCONY, GetVisitData().TimeOnGround, GROUP_GROUND);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 13min);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    // The skeletons fight on without him
    void JustDied(Unit* /*killer*/) override
    {
        events.Reset();
        instance->SetBossState(BOSS_NOTH, DONE);
        Talk(SAY_DEATH);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_onBalcony && damage >= me->GetHealth())
            damage = me->GetHealth() - 1;
    }

    void JustSummoned(Creature* summon) override
    {
        BossAI::JustSummoned(summon);
        if (summon->GetEntry() != NPC_H_PLAGUED_WARRIOR)
            _waveAdds.insert(summon->GetGUID());
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        RemoveWaveAdd(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        BossAI::SummonedCreatureDespawn(summon);
        RemoveWaveAdd(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CURSE:
                    DoCastAOE(SPELL_CURSE_OF_THE_PLAGUEBRINGER, true);
                    events.Repeat(randtime(50s, 60s));
                    break;
                case EVENT_BLINK:
                    Blink();
                    events.Repeat(randtime(25s, 30s));
                    break;
                case EVENT_CALL_WARRIORS:
                    Talk(SAY_SUMMON);
                    Talk(EMOTE_SUMMON);
                    events.ScheduleEvent(EVENT_WARRIORS, 5s);
                    events.Repeat(randtime(30s, 32s));
                    break;
                case EVENT_WARRIORS:
                    SummonAdds(SPELL_SUMMON_WARRIOR, WarriorPositions, Is25ManRaid() ? 3 : 2);
                    break;
                case EVENT_BALCONY:
                    StartBalconyPhase();
                    break;
                case EVENT_ATTACKABLE:
                    SetOnBalcony(false);
                    AttackNearestPlayer();
                    break;
                case EVENT_BALCONY_TELEPORT:
                    Talk(EMOTE_TELEPORT_TO_BALCONY);
                    DoCastSelf(SPELL_TELEPORT_TO_BALCONY, true);
                    break;
                case EVENT_WAVE:
                    SummonWave();
                    if (_waves < WavesPerVisit)
                        events.Repeat(GetVisitData().TimeBetweenWaves);
                    break;
                case EVENT_CHECK_ROOM:
                    // Up there he attacks nobody and would not notice that the fight is lost
                    if (!IsRaidInRoom())
                    {
                        EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        return;
                    }
                    events.Repeat(2s);
                    break;
                case EVENT_GROUND:
                    StartGroundPhase();
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    if (_onBalcony)
                    {
                        events.Repeat(1s);
                        break;
                    }
                    DoCastSelf(SPELL_BERSERK, true);
                    events.CancelEvent(EVENT_BALCONY);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    VisitData const& GetVisitData() const
    {
        return Visits[std::min<std::size_t>(_visits, std::size(Visits) - 1)];
    }

    bool IsRaidInRoom() const
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player const* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && CheckBoundary(player))
                    return true;

        return false;
    }

    // He stays in combat and keeps his threat list while he stands on the balcony
    void SetOnBalcony(bool apply)
    {
        _onBalcony = apply;
        if (apply)
        {
            me->SetReactState(REACT_PASSIVE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetImmuneToPC(true, true);
            me->PauseMovement(0, MOTION_SLOT_IDLE);
        }
        else
        {
            me->SetReactState(REACT_AGGRESSIVE);
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            me->SetImmuneToPC(false);
            me->ResumeMovement(0, MOTION_SLOT_IDLE);
        }
    }

    void StartBalconyPhase()
    {
        events.CancelEventGroup(GROUP_GROUND);
        SetOnBalcony(true);
        me->AttackStop();
        me->StopMoving();
        me->RemoveAllAuras();

        _waves = 0;
        _waveAdds.clear();
        events.ScheduleEvent(EVENT_BALCONY_TELEPORT, 3s, GROUP_BALCONY);
        events.ScheduleEvent(EVENT_WAVE, randtime(8s, 11s), GROUP_BALCONY);
        events.ScheduleEvent(EVENT_CHECK_ROOM, 2s, GROUP_BALCONY);
        events.ScheduleEvent(EVENT_GROUND, GetVisitData().TimeOnBalcony, GROUP_BALCONY);
    }

    void StartGroundPhase()
    {
        ++_visits;
        _waveAdds.clear();
        events.CancelEventGroup(GROUP_BALCONY);
        DoCastSelf(SPELL_TELEPORT_TO_GROUND, true);
        Talk(EMOTE_TELEPORT_TO_GROUND);

        DoZoneInCombat();
        events.ScheduleEvent(EVENT_ATTACKABLE, 2s, GROUP_GROUND);
        events.ScheduleEvent(EVENT_CURSE, randtime(5s, 10s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_CALL_WARRIORS, randtime(5s, 10s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_BLINK, randtime(15s, 20s), GROUP_GROUND);
        events.ScheduleEvent(EVENT_BALCONY, GetVisitData().TimeOnGround, GROUP_GROUND);
    }

    void Blink()
    {
        Talk(EMOTE_BLINK);
        DoCastAOE(SPELL_CRIPPLE, true);
        DoCastSelf(Trinity::Containers::SelectRandomContainerElement(BlinkSpells), true);
        AttackNearestPlayer();
        me->setAttackTimer(BASE_ATTACK, uint32(FirstHitDelay.count()));
    }

    // All threat is gone, everybody starts with zero
    void AttackNearestPlayer()
    {
        ResetThreatList();
        me->AttackStop();
        if (Unit* target = SelectTarget(SELECT_TARGET_MINDISTANCE, 0, 0.0f, true))
        {
            AddThreat(target, 1.0f);
            AttackStart(target);
        }
    }

    template <std::size_t N>
    void SummonAdds(uint32 spellId, Position const (&positions)[N], uint32 count)
    {
        std::vector<Position> places(std::begin(positions), std::end(positions));
        Trinity::Containers::RandomResize(places, count);
        for (Position const& place : places)
            if (summons.size() < MaxSummons)
                me->CastSpell(place, spellId, true);
    }

    void SummonWave()
    {
        Talk(EMOTE_SUMMON_WAVE);
        ++_waves;

        SummonAdds(SPELL_SUMMON_CHAMPION, ChampionPositions, Is25ManRaid() ? 4 : 2);
        if (_visits >= 1)
            SummonAdds(SPELL_SUMMON_GUARDIAN, GuardianPositions, Is25ManRaid() ? 2 : 1);
        if (_visits >= 2)
            SummonAdds(SPELL_SUMMON_CONSTRUCT, ConstructPositions, Is25ManRaid() ? 3 : 2);
    }

    // He comes back soon after both waves have been beaten
    void RemoveWaveAdd(Creature* summon)
    {
        if (!_waveAdds.erase(summon->GetGUID()))
            return;

        if (_onBalcony && _waves == WavesPerVisit && _waveAdds.empty() && events.GetTimeUntilEvent(EVENT_GROUND) > 3000)
            events.RescheduleEvent(EVENT_GROUND, 3s, GROUP_BALCONY);
    }

    uint8 _visits;
    uint8 _waves;
    GuidSet _waveAdds;
    ReachCheck _reachCheck;
    bool _onBalcony;
};

// 130150, 130151 - Curse of the Plaguebringer
class spell_noth_heroic_curse : public SpellScript
{
    // His victim and the players who are nearest to him
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Unit* victim = caster->GetVictim();
        targets.remove_if([](WorldObject const* target)
        {
            return target->GetTypeId() != TYPEID_PLAYER;
        });
        targets.sort([caster, victim](WorldObject const* left, WorldObject const* right)
        {
            if (left == victim || right == victim)
                return left == victim && right != victim;

            return caster->GetExactDistSq(left) < caster->GetExactDistSq(right);
        });
        if (targets.size() > GetSpellInfo()->MaxAffectedTargets)
            targets.resize(GetSpellInfo()->MaxAffectedTargets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_noth_heroic_curse::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
    }
};

// 130152, 130153 - Wrath of the Plaguebringer
class spell_noth_heroic_wrath : public SpellScript
{
    // The area spells of players lose damage with more than 10 targets, but a raid must not get away with standing close together
    void HandleHit()
    {
        if (GetHitPlayer() && GetHitDamage() > 0)
            SetHitDamage(GetSpellInfo()->Effects[EFFECT_0].CalcValue(GetCaster()));
    }

    void Register() override
    {
        OnHit.Register(&spell_noth_heroic_wrath::HandleHit);
    }
};
}

void AddSC_boss_noth_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::Noth;
    RegisterNaxxramasCreatureAI(boss_noth_heroic);
    RegisterSpellScript(spell_noth_heroic_curse);
    RegisterSpellScript(spell_noth_heroic_wrath);
}
