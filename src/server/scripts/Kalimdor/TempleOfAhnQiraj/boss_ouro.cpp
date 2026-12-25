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
    EVENT_BOULDER,
    EVENT_SUBMERGE,
    EVENT_SUBMERGED,
    EVENT_EMERGE
};

enum Misc
{
    CUSTOM_ANIM_CREATE = 0
};

QuaternionData sandwormBaseRotation = { 0.f, 0.f, -0.3987484f, 0.9170604f };

struct boss_ouro : public BossAI
{
    boss_ouro(Creature* creature) : BossAI(creature, DATA_OURO), _submerged(false), _berserk(false)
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
        if (GameObject* sandwormBase = me->SummonGameObject(GO_SANDWORM_BASE, me->GetPosition(), sandwormBaseRotation, 0, GO_SUMMON_TIMED_OR_CORPSE_DESPAWN))
        {
            sandwormBase->SendCustomAnim(CUSTOM_ANIM_CREATE);
            _sandwormBaseGUID = sandwormBase->GetGUID();
        }
        DoCastSelf(SPELL_BIRTH);

        events.ScheduleEvent(EVENT_GROUND_RUPTURE, 2s);
        events.ScheduleEvent(EVENT_SWEEP, 15s, 25s);
        events.ScheduleEvent(EVENT_SAND_BLAST, 20s, 35s);
        events.ScheduleEvent(EVENT_BOULDER, 5s);
        events.ScheduleEvent(EVENT_SUBMERGE, 90s);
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
        summon->SetWanderDistance(40.0f);
        summon->GetMotionMaster()->MoveRandom(40.0f);
        summon->CastSpell(summon, SPELL_QUAKE_PERIODIC, true);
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
                    events.Repeat(15s, 30s);
                    break;
                case EVENT_SAND_BLAST:
                    DoCastVictim(SPELL_SAND_BLAST);
                    events.Repeat(20s, 35s);
                    break;
                case EVENT_BOULDER:
                    // he cannot move, without somebody in melee range he throws boulders
                    if (!me->IsWithinMeleeRange(me->GetVictim()))
                        if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                            DoCast(target, SPELL_BOULDER);
                    events.Repeat(3s);
                    break;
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
    bool _submerged;
    bool _berserk;
};

struct npc_ouro_spawner : public ScriptedAI
{
    npc_ouro_spawner(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        DoSummon(BOSS_OURO, me->GetPosition());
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
