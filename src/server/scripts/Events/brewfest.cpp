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
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"

namespace Brewfest
{
/*######
## Dark Iron Attack - quests 12020 and 12192
######*/

enum DarkIronAttack
{
    NPC_BARLEYBREW_KEG                  = 23700,
    NPC_THUNDERBREW_KEG                 = 23702,
    NPC_GORDOK_KEG                      = 23706,
    NPC_DROHN_KEG                       = 24372,
    NPC_VOODOO_KEG                      = 24373,
    NPC_BARLEYBREW_BARKER               = 23683,
    NPC_THUNDERBREW_BARKER              = 23684,
    NPC_DROHN_BARKER                    = 24492,
    NPC_VOODOO_BARKER                   = 24493,
    NPC_EVENT_GENERATOR                 = 23703,
    NPC_DARK_IRON_GUZZLER               = 23709,
    NPC_MOLE_MACHINE_BUNNY              = 23894,

    SPELL_ATTACK_KEG                    = 42393,
    SPELL_DRINK_AND_THROW_MUG           = 42436,
    SPELL_MUG_BOUNCE                    = 42522,
    SPELL_SPAWN_MOLE_MACHINE            = 43563,
    SPELL_SUMMON_PLANS_ALLIANCE         = 48145,
    SPELL_SUMMON_PLANS_HORDE            = 49318,

    ACTION_START_ATTACK                 = 1,

    EVENT_CHECK_TIME                    = 1,
    EVENT_MOLE_MACHINE,
    EVENT_CHECK_KEGS,
    EVENT_BARKER_TEXT,
    EVENT_STOP_MOLE_MACHINES,
    EVENT_FINISH_ATTACK,

    EVENT_FIND_KEG                      = 1,
    EVENT_ATTACK_KEG,

    SAY_GUZZLER_SPAWN                   = 0,
    // The drinking calls have the same group at all four barkers
    SAY_BARKER_ATTACK                   = 1,

    MAP_EASTERN_KINGDOMS                = 0
};

constexpr float CampRadius                  = 60.0f;
constexpr float MoleMachineRadius           = 18.0f;
constexpr float KegAttackDistance           = 3.0f;

// The attack starts at every full and half hour
constexpr uint32 AttackInterval             = 30 * MINUTE;
constexpr uint32 AttackStartWindow          = 10;

// One mole machine every three seconds was made for a crowd of defenders. Fewer defenders have to stop fewer dwarves.
constexpr uint32 MoleMachineIntervalAlone   = 15 * IN_MILLISECONDS;
constexpr uint32 MoleMachineIntervalMin     = 3 * IN_MILLISECONDS;

struct npc_brewfest_dark_iron_event_generator : public ScriptedAI
{
    npc_brewfest_dark_iron_event_generator(Creature* creature) : ScriptedAI(creature), _summons(creature), _active(false) { }

    void Reset() override
    {
        _active = false;
        _events.Reset();
        _summons.DespawnAll();

        _events.ScheduleEvent(EVENT_CHECK_TIME, 2s);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_START_ATTACK && !_active)
            StartAttack();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_TIME:
                    if (uint32(GameTime::GetGameTime()) % AttackInterval < AttackStartWindow && CountPlayers() && IsFirstGenerator())
                        StartAttack();
                    else
                        _events.Repeat(2s);
                    break;
                case EVENT_MOLE_MACHINE:
                {
                    uint32 const players = CountPlayers();
                    if (players)
                        SummonMoleMachine();

                    _events.Repeat(Milliseconds(std::max(MoleMachineIntervalMin, MoleMachineIntervalAlone / std::max(players, 1u))));
                    break;
                }
                case EVENT_CHECK_KEGS:
                {
                    std::vector<Creature*> kegs = GetKegs();
                    if (std::none_of(kegs.begin(), kegs.end(), [](Creature* keg) { return keg->IsAlive(); }))
                    {
                        FinishAttack(false);
                        return;
                    }
                    _events.Repeat(1s);
                    break;
                }
                case EVENT_BARKER_TEXT:
                    if (Creature* barker = GetRandomBarker())
                        barker->AI()->Talk(SAY_BARKER_ATTACK);
                    _events.Repeat(12s);
                    break;
                case EVENT_STOP_MOLE_MACHINES:
                    _events.CancelEvent(EVENT_MOLE_MACHINE);
                    break;
                case EVENT_FINISH_ATTACK:
                    FinishAttack(true);
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Orgrimmar has two of them, one is enough
    bool IsFirstGenerator() const
    {
        std::vector<Creature*> generators;
        me->GetCreatureListWithEntryInGrid(generators, NPC_EVENT_GENERATOR, CampRadius);
        return std::none_of(generators.begin(), generators.end(), [this](Creature* generator) { return generator->GetSpawnId() < me->GetSpawnId(); });
    }

    uint32 CountPlayers() const
    {
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, CampRadius);
        return uint32(std::count_if(players.begin(), players.end(), [](Player* player) { return player->IsAlive() && !player->IsGameMaster(); }));
    }

    std::vector<Creature*> GetKegs() const
    {
        std::vector<Creature*> kegs;
        for (uint32 entry : { NPC_BARLEYBREW_KEG, NPC_THUNDERBREW_KEG, NPC_GORDOK_KEG, NPC_DROHN_KEG, NPC_VOODOO_KEG })
        {
            std::vector<Creature*> found;
            me->GetCreatureListWithEntryInGrid(found, entry, CampRadius);
            kegs.insert(kegs.end(), found.begin(), found.end());
        }
        return kegs;
    }

    void RestoreKegs() const
    {
        for (Creature* keg : GetKegs())
        {
            if (keg->IsAlive())
            {
                keg->CombatStop(true);
                keg->SetFullHealth();
            }
            else
                keg->Respawn(true);
        }
    }

    Creature* GetRandomBarker() const
    {
        if (me->GetMapId() == MAP_EASTERN_KINGDOMS)
            return me->FindNearestCreature(urand(0, 1) ? NPC_BARLEYBREW_BARKER : NPC_THUNDERBREW_BARKER, CampRadius);

        return me->FindNearestCreature(urand(0, 1) ? NPC_DROHN_BARKER : NPC_VOODOO_BARKER, CampRadius);
    }

    void SummonMoleMachine()
    {
        Position const pos = me->GetRandomPoint(me->GetPosition(), MoleMachineRadius);
        if (Creature* bunny = me->SummonCreature(NPC_MOLE_MACHINE_BUNNY, pos, TEMPSUMMON_TIMED_DESPAWN, 20s))
            bunny->CastSpell(bunny, SPELL_SPAWN_MOLE_MACHINE, true);
    }

    void StartAttack()
    {
        _active = true;
        RestoreKegs();
        _events.Reset();
        _events.ScheduleEvent(EVENT_MOLE_MACHINE, 1500ms);
        _events.ScheduleEvent(EVENT_CHECK_KEGS, 5s);
        _events.ScheduleEvent(EVENT_BARKER_TEXT, 5s);
        _events.ScheduleEvent(EVENT_STOP_MOLE_MACHINES, 280s);
        _events.ScheduleEvent(EVENT_FINISH_ATTACK, 300s);
    }

    void FinishAttack(bool won)
    {
        // The plans lie in the wreckage of a mole machine for fifteen minutes
        if (won && CountPlayers())
            me->CastSpell(me, me->GetMapId() == MAP_EASTERN_KINGDOMS ? SPELL_SUMMON_PLANS_ALLIANCE : SPELL_SUMMON_PLANS_HORDE, true);

        RestoreKegs();
        Reset();
    }

    EventMap _events;
    SummonList _summons;
    bool _active;
};

struct npc_brewfest_mole_machine_bunny : public NullCreatureAI
{
    npc_brewfest_mole_machine_bunny(Creature* creature) : NullCreatureAI(creature), _guzzlers(0), _timer(5000) { }

    void UpdateAI(uint32 diff) override
    {
        if (_guzzlers >= 2)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 8000;
        ++_guzzlers;

        // The event generator owns the dwarves, they have to leave with the end of the attack
        if (TempSummon* summon = me->ToTempSummon())
            if (Unit* generator = summon->GetSummoner())
                generator->SummonCreature(NPC_DARK_IRON_GUZZLER, me->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 6s);
    }

private:
    uint8 _guzzlers;
    uint32 _timer;
};

struct npc_brewfest_dark_iron_guzzler : public ScriptedAI
{
    npc_brewfest_dark_iron_guzzler(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void Reset() override
    {
        _kegGUID.Clear();
        _events.Reset();
        _events.ScheduleEvent(EVENT_FIND_KEG, 500ms);
        if (roll_chance_i(5))
            Talk(SAY_GUZZLER_SPAWN);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_DRINK_AND_THROW_MUG || !me->IsAlive())
            return;

        me->CastSpell(me, SPELL_MUG_BOUNCE, true);
        me->KillSelf();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FIND_KEG:
                {
                    // The generator disappears with the end of the holiday, even in the middle of an attack
                    TempSummon* summon = me->ToTempSummon();
                    if (!summon || !summon->GetSummoner())
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }

                    FindKeg();
                    _events.ScheduleEvent(EVENT_ATTACK_KEG, 2s);
                    break;
                }
                case EVENT_ATTACK_KEG:
                {
                    Creature* keg = ObjectAccessor::GetCreature(*me, _kegGUID);
                    if (!keg || !keg->IsAlive())
                    {
                        _events.ScheduleEvent(EVENT_FIND_KEG, 1ms);
                        break;
                    }

                    if (me->IsWithinDist(keg, KegAttackDistance))
                    {
                        me->SetFacingToObject(keg);
                        me->CastSpell(keg, SPELL_ATTACK_KEG, false);
                    }
                    _events.Repeat(2s);
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    void FindKeg()
    {
        std::vector<Creature*> kegs;
        for (uint32 entry : { NPC_BARLEYBREW_KEG, NPC_THUNDERBREW_KEG, NPC_GORDOK_KEG, NPC_DROHN_KEG, NPC_VOODOO_KEG })
            if (Creature* keg = me->FindNearestCreature(entry, CampRadius))
                kegs.push_back(keg);

        if (kegs.empty())
            return;

        Creature* keg = kegs[urand(0, uint32(kegs.size() - 1))];
        _kegGUID = keg->GetGUID();
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(0, keg->GetNearPosition(1.5f, keg->GetRelativeAngle(me)));
    }

    EventMap _events;
    ObjectGuid _kegGUID;
};
}

void AddSC_event_brewfest()
{
    using namespace Brewfest;
    RegisterCreatureAI(npc_brewfest_dark_iron_event_generator);
    RegisterCreatureAI(npc_brewfest_mole_machine_bunny);
    RegisterCreatureAI(npc_brewfest_dark_iron_guzzler);
}
