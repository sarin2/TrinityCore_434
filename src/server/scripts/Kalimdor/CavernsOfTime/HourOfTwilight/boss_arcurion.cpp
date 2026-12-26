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

#include "hour_of_twilight.h"
#include "Containers.h"
#include "InstanceScript.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptMgr.h"
#include "TemporarySummon.h"

namespace HourOfTwilight::Arcurion
{
enum Spells
{
    // Arcurion
    SPELL_HAND_OF_FROST     = 102593,
    SPELL_CHAINS_OF_FROST   = 102582,
    SPELL_ICY_TOMB          = 103252,
    SPELL_TORRENT_OF_FROST  = 104050,

    // Frozen Servitor
    SPELL_ICY_BOULDER       = 105433
};

enum Events
{
    // Arcurion
    EVENT_APPEAR = 1,
    EVENT_INTRO,
    EVENT_ATTACK,
    EVENT_AMBUSHERS,
    EVENT_HAND_OF_FROST,
    EVENT_CHAINS_OF_FROST,
    EVENT_ICY_TOMB,
    EVENT_SUMMON_SERVITOR,
    EVENT_TORRENT_OF_FROST,

    // Frozen Servitor
    EVENT_ICY_BOULDER
};

enum Texts
{
    // Arcurion
    // 0 and 2 are spoken on the way of Thrall to the arena
    SAY_APPEAR              = 1,
    SAY_ICY_TOMB            = 3,
    SAY_TORRENT_OF_FROST    = 4,
    SAY_SLAY                = 5,
    SAY_DEATH               = 6,
    SAY_INTRO               = 7,
    EMOTE_ICY_TOMB          = 8,
    EMOTE_AMBUSHERS         = 9
};

constexpr uint8 MaxServitors = 8;

struct boss_arcurion : public BossAI
{
    boss_arcurion(Creature* creature) : BossAI(creature, DATA_ARCURION), _introStarted(false), _ambushersAnnounced(false), _torrentCast(false) { }

    void Reset() override
    {
        _Reset();
        _introStarted = false;
        _torrentCast = false;

        // Arcurion hides until Thrall enters the canyon
        me->SetVisible(false);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetImmuneToAll(true);
        me->SetReactState(REACT_PASSIVE);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_ICY_TOMB_DESTROYED)
        {
            if (me->IsEngaged() && !_torrentCast)
                events.RescheduleEvent(EVENT_ICY_TOMB, 30s + 500ms);
            return;
        }

        if (action != ACTION_START_ENCOUNTER || _introStarted || me->IsEngaged() || me->IsInEvadeMode())
            return;

        _introStarted = true;
        if (Creature* stalker = me->FindNearestCreature(NPC_ARCURION_STALKER, 20.0f))
            stalker->CastSpell(stalker, SPELL_ICE_SPIKE_VISUAL, true);
        events.ScheduleEvent(EVENT_APPEAR, 1s);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        NotifyThrall(ACTION_ENCOUNTER_STARTED);
        events.ScheduleEvent(EVENT_HAND_OF_FROST, 2s);
        events.ScheduleEvent(EVENT_SUMMON_SERVITOR, 4s);
        events.ScheduleEvent(EVENT_CHAINS_OF_FROST, 12s);
        events.ScheduleEvent(EVENT_ICY_TOMB, 30s + 500ms);
        if (!_ambushersAnnounced)
        {
            _ambushersAnnounced = true;
            events.ScheduleEvent(EVENT_AMBUSHERS, 1s);
        }
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        summons.DespawnAll();
        NotifyThrall(ACTION_ENCOUNTER_RESET);
        BossAI::EnterEvadeMode(why);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _JustDied();
        Talk(SAY_DEATH);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        NotifyThrall(ACTION_ENCOUNTER_DONE);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->IsPlayer())
            Talk(SAY_SLAY);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        return target->IsControlledByPlayer() && BossAI::CanAIAttack(target);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_torrentCast || !me->IsEngaged() || !me->HealthBelowPctDamaged(30, damage))
            return;

        _torrentCast = true;
        events.Reset();
        events.ScheduleEvent(EVENT_TORRENT_OF_FROST, 2s + 500ms);
        NotifyThrall(ACTION_BLOODLUST);
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->IsEngaged() && !UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_APPEAR:
                    me->SetVisible(true);
                    Talk(SAY_APPEAR);
                    events.ScheduleEvent(EVENT_INTRO, 11s);
                    break;
                case EVENT_INTRO:
                    Talk(SAY_INTRO);
                    events.ScheduleEvent(EVENT_ATTACK, 8s + 500ms);
                    break;
                case EVENT_ATTACK:
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                    me->SetImmuneToAll(false);
                    me->SetReactState(REACT_AGGRESSIVE);
                    DoZoneInCombat();
                    if (!me->IsEngaged())
                    {
                        // Nobody is left to fight against
                        NotifyThrall(ACTION_ENCOUNTER_RESET);
                        Reset();
                        return;
                    }
                    break;
                case EVENT_AMBUSHERS:
                    Talk(EMOTE_AMBUSHERS);
                    break;
                case EVENT_HAND_OF_FROST:
                    DoCastVictim(SPELL_HAND_OF_FROST);
                    events.Repeat(4s, 6s);
                    break;
                case EVENT_CHAINS_OF_FROST:
                    DoCastAOE(SPELL_CHAINS_OF_FROST);
                    events.Repeat(15s + 500ms, 18s + 500ms);
                    break;
                case EVENT_ICY_TOMB:
                    // The next one follows after this tomb has been destroyed
                    if (Creature* thrall = instance->GetCreature(DATA_THRALL_ARCURION))
                    {
                        Talk(EMOTE_ICY_TOMB);
                        Talk(SAY_ICY_TOMB);
                        DoCast(thrall, SPELL_ICY_TOMB);
                        thrall->AI()->DoAction(ACTION_ICY_TOMB);
                    }
                    break;
                case EVENT_SUMMON_SERVITOR:
                    SummonServitor();
                    events.Repeat(8s, 10s);
                    break;
                case EVENT_TORRENT_OF_FROST:
                    Talk(SAY_TORRENT_OF_FROST);
                    DoCastSelf(SPELL_TORRENT_OF_FROST);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (me->IsEngaged())
            DoMeleeAttackIfReady();
    }

private:
    void NotifyThrall(int32 action)
    {
        if (Creature* thrall = instance->GetCreature(DATA_THRALL_ARCURION))
            if (thrall->IsAIEnabled())
                thrall->AI()->DoAction(action);
    }

    // The servitors appear on top of the cliffs around the canyon
    void SummonServitor()
    {
        if (summons.size() >= MaxServitors)
            return;

        std::vector<Creature*> spawnPoints;
        me->GetCreatureListWithEntryInGrid(spawnPoints, NPC_FROZEN_SERVITOR_SPAWN, 150.0f);
        if (spawnPoints.empty())
            return;

        Creature* spawnPoint = Trinity::Containers::SelectRandomContainerElement(spawnPoints);
        me->SummonCreature(NPC_FROZEN_SERVITOR, spawnPoint->GetPosition(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 3s);
    }

    bool _introStarted;
    bool _ambushersAnnounced;
    bool _torrentCast;
};

// Used for the servitors which ambush Thrall on his way as well as for those which are summoned by Arcurion
struct npc_arcurion_frozen_servitor : public ScriptedAI
{
    npc_arcurion_frozen_servitor(Creature* creature) : ScriptedAI(creature), _onCliff(false) { }

    void InitializeAI() override
    {
        if (TempSummon* summon = me->ToTempSummon())
            _onCliff = summon->GetSummonerGUID().GetEntry() == NPC_ARCURION;

        if (_onCliff)
        {
            SetCombatMovement(false);
            me->SetReactState(REACT_PASSIVE);
        }

        ScriptedAI::InitializeAI();
    }

    void Reset() override
    {
        _events.Reset();
        if (_onCliff)
            _events.ScheduleEvent(EVENT_ICY_BOULDER, 2s, 4s);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        if (!_onCliff)
            _events.ScheduleEvent(EVENT_ICY_BOULDER, 3s, 6s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_onCliff && !UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (_events.ExecuteEvent() == EVENT_ICY_BOULDER)
        {
            if (Player* target = SelectRandomPlayer())
                me->CastSpell(target, SPELL_ICY_BOULDER);
            _events.ScheduleEvent(EVENT_ICY_BOULDER, 5s, 8s);
            return;
        }

        if (!_onCliff)
            DoMeleeAttackIfReady();
    }

private:
    Player* SelectRandomPlayer() const
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && player->IsWithinDistInMap(me, 140.0f))
                    players.push_back(player);

        return players.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(players);
    }

    EventMap _events;
    bool _onCliff;
};
}

void AddSC_boss_arcurion()
{
    using namespace HourOfTwilight;
    using namespace HourOfTwilight::Arcurion;
    RegisterHourOfTwilightCreatureAI(boss_arcurion);
    RegisterHourOfTwilightCreatureAI(npc_arcurion_frozen_servitor);
}
