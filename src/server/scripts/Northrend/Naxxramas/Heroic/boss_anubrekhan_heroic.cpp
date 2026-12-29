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
#include "GameTime.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "naxxramas_heroic_reach.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::AnubRekhan
{
enum Spells
{
    // Anub'Rekhan
    SPELL_IMPALE                    = 130000,
    SPELL_LOCUST_SWARM              = 130002,
    SPELL_SUMMON_SCARABS_GUARD      = 130006,   // cast by the corpse of a Crypt Guard
    SPELL_SUMMON_SCARABS_PLAYER     = 130008,   // cast by the corpse of a player
    SPELL_BERSERK                   = 26662,

    // Crypt Guard
    SPELL_ACID_SPIT                 = 130010,
    SPELL_WEB                       = 130012,
    SPELL_CLEAVE                    = 130014,
    SPELL_ENRAGE                    = 8269
};

enum Texts
{
    // Anub'Rekhan
    SAY_AGGRO                       = 0,
    SAY_SLAY                        = 2,
    EMOTE_LOCUST                    = 3,

    // Crypt Guard
    EMOTE_ENRAGE                    = 0,
    EMOTE_SPAWN                     = 1,
    EMOTE_SCARABS                   = 2
};

enum Events
{
    // Anub'Rekhan
    EVENT_IMPALE                    = 1,
    EVENT_LOCUST_SWARM,
    EVENT_LOCUST_SWARM_END,
    EVENT_SPAWN_GUARD,
    EVENT_SCARABS,
    EVENT_CHECK_DEAD_PLAYERS,
    EVENT_CHECK_REACH,
    EVENT_BERSERK,

    // Crypt Guard
    EVENT_ACID_SPIT,
    EVENT_WEB,
    EVENT_CLEAVE
};

Position const InitialGuardPositions[] =
{
    { 3300.5f,  -3503.57f, 287.161f, 2.32129f },
    { 3299.28f, -3450.94f, 287.161f, 3.83972f }
};

Position const SwarmGuardPosition = { 3334.41f, -3476.84f, 287.155f, 3.14159f };

constexpr float ImpaleRange = 45.0f;
constexpr float ScarabThreat = 100000.0f;
constexpr Milliseconds NoImpaleBeforeSwarm = 5s;
constexpr Milliseconds SlayTextPause = 5s;
constexpr Seconds GuardCorpseDelay = 30min;

struct boss_anubrekhan_heroic : public BossAI
{
    boss_anubrekhan_heroic(Creature* creature) : BossAI(creature, BOSS_ANUBREKHAN), _swarm(false), _nextSlayText(0) { }

    void InitializeAI() override
    {
        if (me->isDead() || instance->GetBossState(BOSS_ANUBREKHAN) == DONE)
            return;

        Reset();
        SummonInitialGuards();
    }

    void Reset() override
    {
        _Reset();
        _guardCorpses.clear();
        _deadPlayers.clear();
        _swarm = false;
        _nextSlayText = 0;
        _reachCheck.Reset();
    }

    void JustReachedHome() override
    {
        _JustReachedHome();
        SummonInitialGuards();
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        Talk(SAY_AGGRO);
        summons.DoZoneInCombat();

        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (!player->IsAlive())
                    _deadPlayers.insert(player->GetGUID());

        events.ScheduleEvent(EVENT_IMPALE, randtime(12s, 18s));
        events.ScheduleEvent(EVENT_SCARABS, randtime(40s, 60s));
        events.ScheduleEvent(EVENT_LOCUST_SWARM, randtime(80s, 100s));
        events.ScheduleEvent(EVENT_CHECK_DEAD_PLAYERS, 1s);
        events.ScheduleEvent(EVENT_CHECK_REACH, 1s);
        events.ScheduleEvent(EVENT_BERSERK, 10min);
    }

    void JustSummoned(Creature* summon) override
    {
        BossAI::JustSummoned(summon);

        if (!me->IsEngaged())
            return;

        switch (summon->GetEntry())
        {
            case NPC_H_CRYPT_GUARD:
                summon->AI()->Talk(EMOTE_SPAWN, me);
                break;
            case NPC_H_CORPSE_SCARAB:
                // Every scarab hunts a player of its own
                AddThreat(SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true), ScarabThreat, summon);
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        BossAI::SummonedCreatureDies(summon, killer);

        if (summon->GetEntry() == NPC_H_CRYPT_GUARD)
            _guardCorpses.insert(summon->GetGUID());
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        BossAI::SummonedCreatureDespawn(summon);
        _guardCorpses.erase(summon->GetGUID());
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() != TYPEID_PLAYER || GameTime::GetGameTimeMS() < _nextSlayText)
            return;

        _nextSlayText = GameTime::GetGameTimeMS() + SlayTextPause.count();
        Talk(SAY_SLAY);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Living guards and scarabs stay and have to be killed
        events.Reset();
        for (ObjectGuid const& guid : _guardCorpses)
            if (Creature* corpse = ObjectAccessor::GetCreature(*me, guid))
                corpse->DespawnOrUnsummon(1min);

        instance->SetBossState(BOSS_ANUBREKHAN, DONE);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_IMPALE:
                    DoImpale();
                    break;
                case EVENT_LOCUST_SWARM:
                    Talk(EMOTE_LOCUST);
                    DoCastSelf(SPELL_LOCUST_SWARM);
                    _swarm = true;
                    events.CancelEvent(EVENT_IMPALE);
                    events.ScheduleEvent(EVENT_SPAWN_GUARD, 3s);
                    events.ScheduleEvent(EVENT_LOCUST_SWARM_END, 23s);
                    events.Repeat(randtime(85s, 100s));
                    break;
                case EVENT_LOCUST_SWARM_END:
                    _swarm = false;
                    events.ScheduleEvent(EVENT_IMPALE, randtime(5s, 10s));
                    break;
                case EVENT_SPAWN_GUARD:
                    me->SummonCreature(NPC_H_CRYPT_GUARD, SwarmGuardPosition, TEMPSUMMON_MANUAL_DESPAWN);
                    break;
                case EVENT_SCARABS:
                    events.Repeat(SummonScarabsFromGuard() ? randtime(30s, 50s) : Milliseconds(10s));
                    break;
                case EVENT_CHECK_DEAD_PLAYERS:
                    SummonScarabsFromDeadPlayers();
                    events.Repeat(1s);
                    break;
                case EVENT_CHECK_REACH:
                    _reachCheck.Update(me);
                    events.Repeat(1s);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_BERSERK, true);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        // He only follows his victim while the swarm is out
        if (!_swarm)
            DoMeleeAttackIfReady();
    }

private:
    void SummonInitialGuards()
    {
        for (Position const& position : InitialGuardPositions)
            me->SummonCreature(NPC_H_CRYPT_GUARD, position, TEMPSUMMON_MANUAL_DESPAWN);
    }

    void DoImpale()
    {
        // The next one follows after the swarm
        if (events.GetTimeUntilEvent(EVENT_LOCUST_SWARM) < NoImpaleBeforeSwarm.count())
            return;

        // Never his victim, the melee group stands around it
        Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [this](Unit const* unit)
        {
            return unit->GetTypeId() == TYPEID_PLAYER && unit != me->GetVictim() && me->IsWithinCombatRange(unit, ImpaleRange);
        });

        if (!target)
        {
            events.Repeat(2s);
            return;
        }

        DoCast(target, SPELL_IMPALE);
        events.Repeat(randtime(12s, 18s));
    }

    bool SummonScarabsFromGuard()
    {
        if (_guardCorpses.empty() || !HasRoomForScarabs())
            return false;

        Creature* corpse = ObjectAccessor::GetCreature(*me, Trinity::Containers::SelectRandomContainerElement(_guardCorpses));
        if (!corpse)
            return false;

        corpse->CastSpell(corpse, SPELL_SUMMON_SCARABS_GUARD, me->GetGUID());
        corpse->AI()->Talk(EMOTE_SCARABS);
        corpse->DespawnOrUnsummon();
        return true;
    }

    // Every player who dies in the fight feeds the scarabs, no matter what has killed him
    void SummonScarabsFromDeadPlayers()
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player)
                continue;

            if (player->IsAlive())
                _deadPlayers.erase(player->GetGUID());
            else if (_deadPlayers.insert(player->GetGUID()).second && CheckBoundary(player) && HasRoomForScarabs())
                player->CastSpell(player, SPELL_SUMMON_SCARABS_PLAYER, me->GetGUID());
        }
    }

    // A dying raid must not fill the room without end
    bool HasRoomForScarabs() const
    {
        std::ptrdiff_t alive = std::count_if(summons.begin(), summons.end(), [this](ObjectGuid const& guid)
        {
            Creature const* summon = ObjectAccessor::GetCreature(*me, guid);
            return summon && summon->GetEntry() == NPC_H_CORPSE_SCARAB && summon->IsAlive();
        });

        return alive < (Is25ManRaid() ? 40 : 20);
    }

    GuidSet _guardCorpses;
    GuidSet _deadPlayers;
    bool _swarm;
    uint32 _nextSlayText;
    ReachCheck _reachCheck;
};

struct npc_crypt_guard_heroic : public ScriptedAI
{
    npc_crypt_guard_heroic(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _enraged(false)
    {
        // The corpse stays until the scarabs crawl out of it
        me->SetCorpseDelay(uint32(GuardCorpseDelay.count()));
    }

    void Reset() override
    {
        _events.Reset();
        _enraged = false;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_ACID_SPIT, randtime(4s, 6s));
        _events.ScheduleEvent(EVENT_CLEAVE, randtime(7s, 9s));
        _events.ScheduleEvent(EVENT_WEB, 12s);

        if (Creature* anubrekhan = ObjectAccessor::GetCreature(*me, _instance->GetGuidData(DATA_ANUBREKHAN)))
            if (anubrekhan->IsAlive() && !anubrekhan->IsEngaged())
                anubrekhan->AI()->DoZoneInCombat();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_enraged || damage >= me->GetHealth() || !me->HealthBelowPctDamaged(50, damage))
            return;

        _enraged = true;
        DoCastSelf(SPELL_ENRAGE, true);
        Talk(EMOTE_ENRAGE);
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
                case EVENT_ACID_SPIT:
                    DoCastVictim(SPELL_ACID_SPIT);
                    _events.Repeat(randtime(4s, 7s));
                    break;
                case EVENT_WEB:
                    // He forgets everybody he has webbed
                    DoCastAOE(SPELL_WEB);
                    ResetThreatList();
                    _events.Repeat(15s);
                    break;
                case EVENT_CLEAVE:
                    DoCastVictim(SPELL_CLEAVE);
                    _events.Repeat(randtime(7s, 9s));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    InstanceScript* const _instance;
    EventMap _events;
    bool _enraged;
};

struct npc_corpse_scarab_heroic : public ScriptedAI
{
    npc_corpse_scarab_heroic(Creature* creature) : ScriptedAI(creature)
    {
        me->SetCorpseDelay(5);
    }
};
}

void AddSC_boss_anubrekhan_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::AnubRekhan;
    RegisterNaxxramasCreatureAI(boss_anubrekhan_heroic);
    RegisterNaxxramasCreatureAI(npc_crypt_guard_heroic);
    RegisterNaxxramasCreatureAI(npc_corpse_scarab_heroic);
}
