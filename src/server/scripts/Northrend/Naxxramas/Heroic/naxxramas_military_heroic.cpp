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
#include "Map.h"
#include "naxxramas_heroic.h"
#include "naxxramas_military_heroic.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellInfo.h"
#include "TemporarySummon.h"

namespace Naxxramas::Heroic::MilitaryQuarter
{
enum Spells
{
    // Death Knight Captain
    SPELL_CAPTAIN_WHIRLWIND         = 130450,

    // Death Knight
    SPELL_INTIMIDATING_SHOUT        = 130452,
    SPELL_VEIL_OF_DARKNESS          = 28440,
    SPELL_RAISE_DEAD                = 130454,

    // Death Knight Cavalier, Death Lord
    SPELL_DEATH_COIL                = 130456,
    SPELL_AURA_OF_AGONY             = 130458,
    SPELL_CAVALIER_CLEAVE           = 130488,
    SPELL_DEATH_LORD_CLEAVE         = 15284,

    // Deathcharger Steed
    SPELL_STEED_TRAMPLE             = 130486,

    // Shade of Naxxramas
    SPELL_SHADOW_BOLT_VOLLEY        = 130460,
    SPELL_PORTAL_OF_SHADOWS         = 130462,

    // Necro Knight
    SPELL_BLAST_WAVE                = 130464,
    SPELL_FLAMESTRIKE               = 130466,
    SPELL_FROST_NOVA                = 130468,
    SPELL_ARCANE_EXPLOSION          = 130470,
    SPELL_BLINK                     = 130472,
    SPELL_CONE_OF_COLD              = 130474,

    // Bony Construct, Unholy Swords
    SPELL_CLEAVE                    = 19632,
    SPELL_TRAMPLE                   = 130476,
    SPELL_THRASH                    = 3391,

    // Skeletal Smith
    SPELL_SUNDER_ARMOR              = 130478,
    SPELL_DISARM                    = 6713,
    SPELL_THUNDERCLAP               = 130480,

    // Unholy Axe, Unholy Staff, touched warriors
    SPELL_MORTAL_STRIKE             = 130489,
    SPELL_WHIRLWIND                 = 24236,
    SPELL_STAFF_EXPLOSION           = 130482,
    SPELL_POLYMORPH                 = 130484
};

enum Events
{
    EVENT_CAPTAIN_WHIRLWIND         = 1,
    EVENT_INTIMIDATING_SHOUT,
    EVENT_VEIL_OF_DARKNESS,
    EVENT_RAISE_DEAD,
    EVENT_DEATH_COIL,
    EVENT_AURA_OF_AGONY,
    EVENT_CAVALIER_CLEAVE,
    EVENT_STEED_TRAMPLE,
    EVENT_SHADOW_BOLT_VOLLEY,
    EVENT_PORTAL_OF_SHADOWS,
    EVENT_SUMMON_GHOST,
    EVENT_BLAST_WAVE,
    EVENT_FLAMESTRIKE,
    EVENT_FROST_NOVA,
    EVENT_ARCANE_EXPLOSION,
    EVENT_BLINK,
    EVENT_CONE_OF_COLD,
    EVENT_CLEAVE,
    EVENT_TRAMPLE,
    EVENT_THRASH,
    EVENT_SUNDER_ARMOR,
    EVENT_DISARM,
    EVENT_THUNDERCLAP,
    EVENT_MORTAL_STRIKE,
    EVENT_WHIRLWIND,
    EVENT_STAFF_EXPLOSION,
    EVENT_POLYMORPH,
    EVENT_DROP_THREAT
};

constexpr float GroupRange          = 15.0f;    // members of a group stand this close to each other
constexpr float SquireRange         = 17.0f;    // the squires join a captain who stands a little further away
constexpr float GroupSearchRange    = 60.0f;
constexpr float WhirlwindRange      = 8.0f;
constexpr float RaiseDeadRange      = 20.0f;
constexpr float SummonAttackRange   = 60.0f;

struct MilitaryTrashAI : public ScriptedAI
{
    MilitaryTrashAI(Creature* creature) : ScriptedAI(creature), _chaseCheck(creature) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();

        // The patrols are copies of the normal spawn points, which return after an hour
        me->SetRespawnDelay(WEEK);
    }

    void Reset() override
    {
        _events.Reset();
        _chaseCheck.Reset();
    }

    void JustEngagedWith(Unit* who) override
    {
        _events.Reset();
        ScheduleEvents();

        for (Creature* member : GetGroup())
            if (member->IsAlive() && !member->IsEngaged() && !member->IsInEvadeMode())
                member->EngageWithTarget(who);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        // Crowd control stops the abilities as well
        if (me->HasUnitState(UNIT_STATE_LOST_CONTROL))
            return;

        _chaseCheck.Update(diff);
        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            ExecuteEvent(eventId);
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

protected:
    virtual void ScheduleEvents() { }
    virtual void ExecuteEvent(uint32 /*eventId*/) { }

    // Everybody who stands next to a member belongs to the group, dead members included
    std::vector<Creature*> GetGroup() const
    {
        std::vector<Creature*> candidates;
        me->GetCreatureListWithEntryInGrid(candidates, 0, GroupSearchRange);

        std::vector<Creature*> group = { me };
        for (size_t i = 0; i < group.size(); ++i)
            for (Creature* candidate : candidates)
                if (std::find(group.begin(), group.end(), candidate) == group.end() && dynamic_cast<MilitaryTrashAI*>(candidate->AI())
                    && AreNeighbours(group[i], candidate))
                    group.push_back(candidate);

        group.erase(group.begin());
        return group;
    }

    static bool AreNeighbours(Creature const* first, Creature const* second)
    {
        bool const squireAndCaptain = (first->GetEntry() == NPC_H_MIL_RISEN && second->GetEntry() == NPC_H_MIL_CAPTAIN)
            || (first->GetEntry() == NPC_H_MIL_CAPTAIN && second->GetEntry() == NPC_H_MIL_RISEN);
        return first->GetHomePosition().GetExactDist(second->GetHomePosition()) < (squireAndCaptain ? SquireRange : GroupRange);
    }

    // Not from the threat list: a member that was called by its group knows only the one who pulled
    Player* SelectPlayer(float range, bool exceptVictim = false) const
    {
        std::vector<Player*> players;
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsAlive() && !player->IsGameMaster() && (!exceptVictim || player != me->GetVictim()) && me->IsWithinDist(player, range)
                    && me->IsValidAttackTarget(player) && me->IsWithinLOSInMap(player))
                    players.push_back(player);

        return players.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(players);
    }

    EventMap _events;

private:
    ChaseCheck _chaseCheck;
};

struct npc_deathknight_captain_heroic : public MilitaryTrashAI
{
    npc_deathknight_captain_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_CAPTAIN_WHIRLWIND, 3s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId != EVENT_CAPTAIN_WHIRLWIND)
            return;

        // Alone with the one who holds him he keeps to normal attacks
        if (!IsSomeoneNextToVictim())
        {
            _events.Repeat(1s);
            return;
        }

        DoCastAOE(SPELL_CAPTAIN_WHIRLWIND);
        _events.Repeat(8s);
    }

private:
    bool IsSomeoneNextToVictim() const
    {
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player != me->GetVictim() && player->IsAlive() && !player->IsGameMaster() && me->IsInDist(player, WhirlwindRange))
                    return true;

        return false;
    }
};

struct npc_deathknight_heroic : public MilitaryTrashAI
{
    npc_deathknight_heroic(Creature* creature) : MilitaryTrashAI(creature), _summons(creature) { }

    void Reset() override
    {
        MilitaryTrashAI::Reset();
        _summons.DespawnAll();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_INTIMIDATING_SHOUT, 6s, 10s);
        _events.ScheduleEvent(EVENT_VEIL_OF_DARKNESS, 8s);
        _events.ScheduleEvent(EVENT_RAISE_DEAD, 2s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_INTIMIDATING_SHOUT:
                DoCastAOE(SPELL_INTIMIDATING_SHOUT);
                _events.Repeat(18s, 22s);
                break;
            case EVENT_VEIL_OF_DARKNESS:
                DoCastAOE(SPELL_VEIL_OF_DARKNESS);
                _events.Repeat(15s);
                break;
            case EVENT_RAISE_DEAD:
                // Only one attempt, whoever interrupts it has got rid of the servants
                if (Creature* corpse = GetDeadCompanion())
                    me->CastSpell(corpse->GetPosition(), SPELL_RAISE_DEAD);
                else
                    _events.Repeat(1s);
                break;
            default:
                break;
        }
    }

private:
    Creature* GetDeadCompanion() const
    {
        for (Creature* member : GetGroup())
            if (!member->IsAlive() && me->IsWithinDist(member, RaiseDeadRange) && me->IsWithinLOSInMap(member))
                return member;

        return nullptr;
    }

    SummonList _summons;
};

struct npc_deathknight_cavalier_heroic : public MilitaryTrashAI
{
    npc_deathknight_cavalier_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_AURA_OF_AGONY, 1s);
        _events.ScheduleEvent(EVENT_DEATH_COIL, 3s);
        _events.ScheduleEvent(EVENT_CAVALIER_CLEAVE, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_AURA_OF_AGONY:
                DoCastAOE(SPELL_AURA_OF_AGONY);
                _events.Repeat(7s);
                break;
            case EVENT_DEATH_COIL:
                if (Player* target = SelectPlayer(30.0f))
                    DoCast(target, SPELL_DEATH_COIL);
                _events.Repeat(10s);
                break;
            case EVENT_CAVALIER_CLEAVE:
                // The cavaliers strike all around, the Death Lord only at those in front of him
                if (me->GetEntry() == NPC_H_MIL_DEATH_LORD)
                    DoCastVictim(SPELL_DEATH_LORD_CLEAVE);
                else
                    DoCastAOE(SPELL_CAVALIER_CLEAVE);
                _events.Repeat(8s);
                break;
            default:
                break;
        }
    }
};

struct npc_deathcharger_steed_heroic : public MilitaryTrashAI
{
    npc_deathcharger_steed_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_STEED_TRAMPLE, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        if (eventId == EVENT_STEED_TRAMPLE)
        {
            DoCastAOE(SPELL_STEED_TRAMPLE);
            _events.Repeat(5s);
        }
    }
};

struct npc_shade_of_naxxramas_heroic : public MilitaryTrashAI
{
    npc_shade_of_naxxramas_heroic(Creature* creature) : MilitaryTrashAI(creature), _summons(creature) { }

    void Reset() override
    {
        MilitaryTrashAI::Reset();
        _summons.DespawnAll();
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_SHADOW_BOLT_VOLLEY, 2s);
        _events.ScheduleEvent(EVENT_PORTAL_OF_SHADOWS, 15s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SHADOW_BOLT_VOLLEY:
                DoCastAOE(SPELL_SHADOW_BOLT_VOLLEY);
                _events.Repeat(5s);
                break;
            case EVENT_PORTAL_OF_SHADOWS:
                DoCastSelf(SPELL_PORTAL_OF_SHADOWS);
                _events.Repeat(75s, 85s);
                break;
            default:
                break;
        }
    }

private:
    SummonList _summons;
};

struct npc_portal_of_shadows_heroic : public ScriptedAI
{
    npc_portal_of_shadows_heroic(Creature* creature) : ScriptedAI(creature), _ghosts(0)
    {
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        _ghosts = me->GetMap()->Is25ManRaid() ? 6 : 3;
        _events.ScheduleEvent(EVENT_SUMMON_GHOST, 2s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_events.ExecuteEvent() != EVENT_SUMMON_GHOST)
            return;

        // The ghosts vanish together with the portal
        TempSummon* portal = me->ToTempSummon();
        if (!portal || !portal->GetTimer())
            return;

        me->SummonCreature(NPC_H_MIL_GHOST, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, portal->GetTimer());
        if (--_ghosts)
            _events.Repeat(me->GetMap()->Is25ManRaid() ? 5s : 8s);
    }

private:
    EventMap _events;
    uint8 _ghosts;
};

// Deathchill Servant, Ghost of Naxxramas: nothing but melee
struct npc_military_summon_heroic : public ScriptedAI
{
    npc_military_summon_heroic(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();

        if (Player* player = me->SelectNearestPlayer(SummonAttackRange))
            me->EngageWithTarget(player);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->DespawnOrUnsummon();
    }
};

struct npc_necro_knight_heroic : public MilitaryTrashAI
{
    npc_necro_knight_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_BLAST_WAVE, 2s);
        _events.ScheduleEvent(EVENT_FLAMESTRIKE, 5s);
        _events.ScheduleEvent(EVENT_FROST_NOVA, 8s);
        _events.ScheduleEvent(EVENT_ARCANE_EXPLOSION, 11s);
        _events.ScheduleEvent(EVENT_BLINK, 12s);
        _events.ScheduleEvent(EVENT_CONE_OF_COLD, 14s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_BLAST_WAVE:
                DoCastAOE(SPELL_BLAST_WAVE);
                break;
            case EVENT_FLAMESTRIKE:
                if (Player* target = SelectPlayer(30.0f))
                    DoCast(target, SPELL_FLAMESTRIKE);
                break;
            case EVENT_FROST_NOVA:
                DoCastAOE(SPELL_FROST_NOVA);
                break;
            case EVENT_ARCANE_EXPLOSION:
                DoCastAOE(SPELL_ARCANE_EXPLOSION);
                break;
            case EVENT_BLINK:
                DoCastAOE(SPELL_BLINK);
                ResetThreatList();
                break;
            case EVENT_CONE_OF_COLD:
                DoCastAOE(SPELL_CONE_OF_COLD);
                break;
            default:
                return;
        }

        _events.Repeat(15s);
    }
};

struct npc_bony_construct_heroic : public MilitaryTrashAI
{
    npc_bony_construct_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_CLEAVE, 4s);
        _events.ScheduleEvent(EVENT_TRAMPLE, 7s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CLEAVE:
                DoCastVictim(SPELL_CLEAVE);
                _events.Repeat(8s);
                break;
            case EVENT_TRAMPLE:
                DoCastAOE(SPELL_TRAMPLE);
                _events.Repeat(10s);
                break;
            default:
                break;
        }
    }
};

struct npc_skeletal_smith_heroic : public MilitaryTrashAI
{
    npc_skeletal_smith_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_SUNDER_ARMOR, 1s);
        _events.ScheduleEvent(EVENT_THUNDERCLAP, 2s);
        _events.ScheduleEvent(EVENT_DISARM, 6s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_SUNDER_ARMOR:
                DoCastVictim(SPELL_SUNDER_ARMOR);
                _events.Repeat(3s);
                break;
            case EVENT_THUNDERCLAP:
                DoCastAOE(SPELL_THUNDERCLAP);
                _events.Repeat(12s);
                break;
            case EVENT_DISARM:
                DoCastVictim(SPELL_DISARM);
                _events.Repeat(12s);
                break;
            default:
                break;
        }
    }
};

struct npc_unholy_axe_heroic : public MilitaryTrashAI
{
    npc_unholy_axe_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_MORTAL_STRIKE, 7s, 12s);
        _events.ScheduleEvent(EVENT_WHIRLWIND, 5s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_MORTAL_STRIKE:
                DoCastVictim(SPELL_MORTAL_STRIKE);
                _events.Repeat(7s, 12s);
                break;
            case EVENT_WHIRLWIND:
                DoCastSelf(SPELL_WHIRLWIND);
                _events.Repeat(15s);
                break;
            default:
                break;
        }
    }
};

struct npc_unholy_staff_heroic : public MilitaryTrashAI
{
    npc_unholy_staff_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_STAFF_EXPLOSION, 4s);
        _events.ScheduleEvent(EVENT_POLYMORPH, 8s);
        _events.ScheduleEvent(EVENT_FROST_NOVA, 12s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_STAFF_EXPLOSION:
                DoCastAOE(SPELL_STAFF_EXPLOSION);
                _events.Repeat(15s);
                break;
            case EVENT_POLYMORPH:
                if (Player* target = SelectPlayer(45.0f, true))
                    DoCast(target, SPELL_POLYMORPH);
                _events.Repeat(15s);
                break;
            case EVENT_FROST_NOVA:
                DoCastAOE(SPELL_FROST_NOVA);
                _events.Repeat(15s);
                break;
            default:
                break;
        }
    }
};

struct npc_unholy_swords_heroic : public MilitaryTrashAI
{
    npc_unholy_swords_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_CLEAVE, 4s);
        _events.ScheduleEvent(EVENT_THRASH, 8s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CLEAVE:
                DoCastVictim(SPELL_CLEAVE);
                _events.Repeat(8s);
                break;
            case EVENT_THRASH:
                // The extra attacks go to the explicit target
                DoCastVictim(SPELL_THRASH);
                _events.Repeat(8s);
                break;
            default:
                break;
        }
    }
};

struct npc_risen_squire_heroic : public MilitaryTrashAI
{
    npc_risen_squire_heroic(Creature* creature) : MilitaryTrashAI(creature) { }
};

// Dark, Doom and Death Touched Warrior
struct npc_touched_warrior_heroic : public MilitaryTrashAI
{
    npc_touched_warrior_heroic(Creature* creature) : MilitaryTrashAI(creature) { }

protected:
    void ScheduleEvents() override
    {
        _events.ScheduleEvent(EVENT_WHIRLWIND, 6s);
        _events.ScheduleEvent(EVENT_DROP_THREAT, 8s);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_WHIRLWIND:
                DoCastSelf(SPELL_WHIRLWIND);
                _events.Repeat(12s);
                break;
            case EVENT_DROP_THREAT:
                ResetThreatList();
                _events.Repeat(8s);
                break;
            default:
                break;
        }
    }
};
}

void AddSC_naxxramas_military_heroic()
{
    using namespace Naxxramas;
    using namespace Naxxramas::Heroic::MilitaryQuarter;
    RegisterNaxxramasCreatureAI(npc_deathknight_captain_heroic);
    RegisterNaxxramasCreatureAI(npc_deathknight_heroic);
    RegisterNaxxramasCreatureAI(npc_deathknight_cavalier_heroic);
    RegisterNaxxramasCreatureAI(npc_deathcharger_steed_heroic);
    RegisterNaxxramasCreatureAI(npc_shade_of_naxxramas_heroic);
    RegisterNaxxramasCreatureAI(npc_portal_of_shadows_heroic);
    RegisterNaxxramasCreatureAI(npc_military_summon_heroic);
    RegisterNaxxramasCreatureAI(npc_necro_knight_heroic);
    RegisterNaxxramasCreatureAI(npc_bony_construct_heroic);
    RegisterNaxxramasCreatureAI(npc_skeletal_smith_heroic);
    RegisterNaxxramasCreatureAI(npc_unholy_axe_heroic);
    RegisterNaxxramasCreatureAI(npc_unholy_staff_heroic);
    RegisterNaxxramasCreatureAI(npc_unholy_swords_heroic);
    RegisterNaxxramasCreatureAI(npc_risen_squire_heroic);
    RegisterNaxxramasCreatureAI(npc_touched_warrior_heroic);
}
