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

#include "temple_of_ahnqiraj.h"
#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObject.h"
#include "Containers.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"

namespace TempleOfAhnqiraj::Ouro
{
enum Spells
{
    // Ouro
    SPELL_BIRTH             = 26586,
    SPELL_GROUND_RUPTURE    = 26100,
    SPELL_SWEEP             = 26103,
    SPELL_SAND_BLAST        = 26102,
    SPELL_BOULDER           = 26616,
    SPELL_BERSERK           = 26615,    // also summons a Dirt Mound every 10 seconds
    SPELL_SUBMERGE          = 26234,
    SPELL_SUMMON_MOUNDS     = 26058,

    // Dirt Mound
    SPELL_QUAKE_PERIODIC    = 26092,
    SPELL_SUMMON_SCARABS    = 26060
};

enum Creatures
{
    NPC_DIRT_MOUND          = 15712
};

// timers are estimates
enum Events
{
    EVENT_GROUND_RUPTURE    = 1,
    EVENT_SWEEP,
    EVENT_SAND_BLAST,
    EVENT_CHECK_MELEE,
    EVENT_MOUND_TARGETS,
    EVENT_SUBMERGE,
    EVENT_SUBMERGED,
    EVENT_EMERGE
};

enum Misc
{
    CUSTOM_ANIM_CREATE      = 0,

    MAX_CHECKS_WITHOUT_MELEE = 3    // one per second
};

QuaternionData sandwormBaseRotation = { 0.f, 0.f, -0.3987484f, 0.9170604f };

struct boss_ouro : public BossAI
{
    boss_ouro(Creature* creature) : BossAI(creature, DATA_OURO), _checksWithoutMelee(0), _submerged(false), _berserk(false)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        Emerge();
        DoZoneInCombat();
    }

    void Emerge()
    {
        _submerged = false;
        _checksWithoutMelee = 0;
        if (GameObject* sandwormBase = me->SummonGameObject(GO_SANDWORM_BASE, me->GetPosition(), sandwormBaseRotation, 0, GO_SUMMON_TIMED_OR_CORPSE_DESPAWN))
        {
            sandwormBase->SendCustomAnim(CUSTOM_ANIM_CREATE);
            _sandwormBaseGUID = sandwormBase->GetGUID();
        }
        DoCastSelf(SPELL_BIRTH);

        events.ScheduleEvent(EVENT_GROUND_RUPTURE, 2s);
        events.ScheduleEvent(EVENT_SWEEP, 22500ms, 26s);
        events.ScheduleEvent(EVENT_SAND_BLAST, 20s, 26s);
        events.ScheduleEvent(EVENT_CHECK_MELEE, 8s); // the tanks have ten seconds to reach him
        events.ScheduleEvent(EVENT_SUBMERGE, 180s, 185s);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_DIRT_MOUND)
        {
            BossAI::JustSummoned(summon);
            return;
        }

        summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        summon->SetWalk(true); // slower than the players, the speed is estimated
        SelectMoundTarget(summon);
        summon->CastSpell(summon, SPELL_QUAKE_PERIODIC, true);
        events.RescheduleEvent(EVENT_MOUND_TARGETS, 8s);
    }

    void SelectMoundTarget(Creature* mound)
    {
        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
            mound->GetMotionMaster()->MoveFollow(target, 0.0f, 0.0f);
    }

    bool IsAnyoneInMeleeRange() const
    {
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
            if (Unit* target = ref->GetVictim())
                if (target->IsAlive() && me->IsWithinMeleeRange(target))
                    return true;

        return false;
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        BossAI::EnterEvadeMode(why);
        summons.DespawnAll();
        _DespawnAtEvade();
    }

    // Ouro comes back to the surface at one of the mounds, all of them turn into scarabs
    void MoveToRandomMound()
    {
        std::vector<Creature*> mounds;
        for (ObjectGuid const& guid : summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->GetEntry() == NPC_DIRT_MOUND)
                    mounds.push_back(summon);

        if (mounds.empty())
            return;

        me->NearTeleportTo(Trinity::Containers::SelectRandomContainerElement(mounds)->GetPosition());
        for (Creature* mound : mounds)
        {
            mound->CastSpell(mound, SPELL_SUMMON_SCARABS, me->GetGUID());
            mound->DespawnOrUnsummon();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        // Ouro does not submerge anymore below 20% health
        if (!_berserk && !_submerged && HealthBelowPct(20))
        {
            _berserk = true;
            DoCastSelf(SPELL_BERSERK, true);
        }

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GROUND_RUPTURE:
                    DoCastVictim(SPELL_GROUND_RUPTURE);
                    break;
                case EVENT_SWEEP:
                    DoCastSelf(SPELL_SWEEP);
                    events.Repeat(20500ms, 22500ms);
                    break;
                case EVENT_SAND_BLAST:
                    DoCastVictim(SPELL_SAND_BLAST);
                    events.Repeat(22s, 27s);
                    break;
                case EVENT_CHECK_MELEE:
                    // he cannot move, without somebody in melee range he submerges early or throws boulders in the last part
                    if (IsAnyoneInMeleeRange())
                        _checksWithoutMelee = 0;
                    else if (_berserk)
                    {
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                            DoCast(target, SPELL_BOULDER);
                        events.Repeat(3s);
                        break;
                    }
                    else if (++_checksWithoutMelee >= MAX_CHECKS_WITHOUT_MELEE)
                    {
                        events.RescheduleEvent(EVENT_SUBMERGE, 1ms);
                        break;
                    }
                    events.Repeat(1s);
                    break;
                case EVENT_MOUND_TARGETS:
                {
                    bool mounds = false;
                    for (ObjectGuid const& guid : summons)
                    {
                        Creature* summon = ObjectAccessor::GetCreature(*me, guid);
                        if (summon && summon->GetEntry() == NPC_DIRT_MOUND)
                        {
                            SelectMoundTarget(summon);
                            mounds = true;
                        }
                    }
                    if (mounds)
                        events.Repeat(8s);
                    break;
                }
                case EVENT_SUBMERGE:
                    if (_berserk)
                        break;
                    _submerged = true;
                    events.Reset();
                    DoCastSelf(SPELL_SUBMERGE);
                    events.ScheduleEvent(EVENT_SUBMERGED, 2s);
                    break;
                case EVENT_SUBMERGED:
                    me->SetReactState(REACT_PASSIVE);
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
                    if (GameObject* sandwormBase = me->GetMap()->GetGameObject(_sandwormBaseGUID))
                        sandwormBase->Delete();
                    DoCastSelf(SPELL_SUMMON_MOUNDS, true);
                    events.ScheduleEvent(EVENT_EMERGE, 30s);
                    break;
                case EVENT_EMERGE:
                    MoveToRandomMound();
                    me->RemoveAurasDueToSpell(SPELL_SUBMERGE);
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
                    me->SetReactState(REACT_AGGRESSIVE);
                    Emerge();
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!_submerged)
            DoMeleeAttackIfReady();
    }

private:
    ObjectGuid _sandwormBaseGUID;
    uint8 _checksWithoutMelee;
    bool _submerged;
    bool _berserk;
};

struct npc_ouro_spawner : public ScriptedAI
{
    npc_ouro_spawner(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        // his body has to stay for the loot
        DoSummon(BOSS_OURO, me->GetPosition(), 0, TEMPSUMMON_DEAD_DESPAWN);
        me->DespawnOrUnsummon();
    }

    void AttackStart(Unit* /*victim*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};
}

void AddSC_boss_ouro()
{
    using namespace TempleOfAhnqiraj;
    using namespace TempleOfAhnqiraj::Ouro;
    RegisterTempleOfAhnqirajhCreatureAI(boss_ouro);
    RegisterTempleOfAhnqirajhCreatureAI(npc_ouro_spawner);
}
