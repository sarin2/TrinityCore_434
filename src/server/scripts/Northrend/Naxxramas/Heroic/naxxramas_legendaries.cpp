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
#include "CellImpl.h"
#include "Containers.h"
#include "GameObject.h"
#include "GridNotifiersImpl.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "naxxramas_heroic.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "Spell.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

// Quests of the two legendary weapons of heroic Naxxramas: Atiesh (healers) and the Ashbringer (tanks)
namespace Naxxramas::Heroic::Legendaries
{
enum Spells
{
    // Hand of Sargeras
    SPELL_GRASP_OF_SARGERAS         = 131414,
    SPELL_NETHER_WAVE               = 131415,
    SPELL_RAIN_OF_FEL               = 131416,
    SPELL_WRATH_OF_SARGERAS         = 131417,

    // Shade of the Highlord
    SPELL_RUINOUS_STRIKE            = 131418,

    // Visuals
    SPELL_PILLAR_OF_LIGHT           = 95660,
    SPELL_FORGIVENESS               = 28697
};

enum Quests
{
    QUEST_ATIESH_PRIEST             = 40003,
    QUEST_ATIESH_DRUID              = 40004,
    QUEST_ATIESH_PALADIN            = 40005,
    QUEST_ATIESH_SHAMAN             = 40006,
    QUEST_CORRUPTED_ASHBRINGER      = 40010,
    QUEST_ASHBRINGER_ONE_HAND       = 40013,
    QUEST_ASHBRINGER_DEATH_KNIGHT   = 40014,
    QUEST_ASHBRINGER_DRUID          = 40015
};

enum Creatures
{
    NPC_SCARLET_COMMANDER_MOGRAINE  = 3976
};

enum GameObjects
{
    GO_CONSECRATED_EARTH            = 181206
};

enum Texts
{
    // Hand of Sargeras
    SAY_DEMON_AGGRO                 = 0,
    SAY_DEMON_KNIGHT_DIED           = 1,
    SAY_DEMON_DEATH                 = 2,
    SAY_DEMON_VICTORY               = 3,

    // Spirit of a Lordaeron Knight
    SAY_KNIGHT_BEGIN                = 0,
    SAY_KNIGHT_VICTORY              = 1,

    // Shade of the Highlord
    SAY_SHADE_AGGRO                 = 0,
    SAY_SHADE_GHOULS                = 1,
    SAY_SHADE_FREED                 = 2,
    SAY_SHADE_VICTORY               = 3,

    // Priest
    SAY_PRIEST_BEGIN                = 0,
    SAY_PRIEST_HALF                 = 1,
    SAY_PRIEST_DONE                 = 2,

    // Scene in the Scarlet Monastery
    SAY_RENAULT_GREETING            = 0,
    SAY_RENAULT_FATHER              = 1,
    SAY_RENAULT_FORGIVE_ME          = 2,
    SAY_MOGRAINE_RENAULT            = 0,
    SAY_MOGRAINE_BETRAYAL           = 1,
    SAY_MOGRAINE_FORGIVEN           = 2
};

enum Data
{
    MAP_SCARLET_MONASTERY           = 189,
    TRIAL_RADIUS                    = 60,
    CLEAR_RADIUS                    = 45,
    ACTION_TRIAL_LOST               = 1
};

Position const ConsecratedEarth     = { 3642.07f, -3486.78f, 137.613f, 4.71f };
Position const RenaultPosition      = { 1153.87f, 1398.39f, 32.6112f, 3.1416f };
Position const MograineStart        = { 1098.0f, 1398.8f, 30.35f, 0.0f };
Position const MograineEnd          = { 1148.8f, 1398.4f, 32.4f, 0.0f };
Position const FairbanksPosition    = { 1149.5f, 1393.5f, 32.4f, 1.6f };

// Base of the two trials: they belong to the player who uses the staff or the sword and end with his death, when he leaves or when he fails
struct TrialAI : public ScriptedAI
{
    TrialAI(Creature* creature) : ScriptedAI(creature), _summons(creature), _finished(false)
    {
        me->SetReactState(REACT_PASSIVE);
        SetCombatMovement(false);
    }

    virtual void StartTrial(Player* player) = 0;
    virtual void UpdateTrial(uint32 eventId) = 0;

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();

        _events.ScheduleEvent(EVENT_HOLY_GROUND, 1ms);
        DoCastSelf(SPELL_PILLAR_OF_LIGHT, true);
        StartTrial(player);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_TRIAL_LOST)
            Finish(false);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_finished)
            return;

        Player* player = GetPlayer();
        if (!player || !player->IsAlive() || !player->IsWithinDist(me, float(TRIAL_RADIUS)))
        {
            Finish(false);
            return;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_HOLY_GROUND)
            {
                DestroyWeakUndead();
                _events.Repeat(3s);
                continue;
            }

            UpdateTrial(eventId);
            if (_finished)
                return;
        }
    }

protected:
    Player* GetPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    bool IsFinished() const
    {
        return _finished;
    }

    virtual void OnFinish(bool success) = 0;

    void Finish(bool success)
    {
        if (_finished)
            return;

        _finished = true;
        OnFinish(success);
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                summon->DespawnOrUnsummon(success ? 10s : 4s);

        me->DespawnOrUnsummon(success ? 12s : 6s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _playerGUID;

private:
    // The holy ground burns the weak undead that wander over it
    void DestroyWeakUndead()
    {
        std::list<Creature*> creatures;
        Trinity::AnyUnitInObjectRangeCheck check(me, float(CLEAR_RADIUS));
        Trinity::CreatureListSearcher<Trinity::AnyUnitInObjectRangeCheck> searcher(me, creatures, check);
        Cell::VisitGridObjects(me, searcher, float(CLEAR_RADIUS));
        for (Creature* creature : creatures)
            if (creature->IsAlive() && creature->GetFaction() == FACTION_UNDEAD_SCOURGE)
                creature->KillSelf();
    }

    enum
    {
        FACTION_UNDEAD_SCOURGE  = 21,
        EVENT_HOLY_GROUND       = 100
    };

    bool _finished;
};

// ------------------------------------------------------------------------------------------------ Trial of Atiesh
enum TrialOfAtieshEvents
{
    EVENT_KNIGHTS_APPEAR            = 1,
    EVENT_DEMON_APPEARS,
    EVENT_DEMON_ATTACKS
};

struct npc_nax40_atiesh_trial : public TrialAI
{
    npc_nax40_atiesh_trial(Creature* creature) : TrialAI(creature) { }

    void StartTrial(Player* /*player*/) override
    {
        _events.ScheduleEvent(EVENT_KNIGHTS_APPEAR, 2s);
    }

    void UpdateTrial(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_KNIGHTS_APPEAR:
                // The first of them is the one who holds the demon
                for (uint8 i = 0; i < 3; ++i)
                    if (Creature* knight = me->SummonCreature(NPC_H_SPIRIT_KNIGHT, me->GetNearPosition(5.0f, float(M_PI) * 2.0f / 3.0f * i), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                        _knights.push_back(knight->GetGUID());

                if (Creature* knight = GetKnight(0))
                    knight->AI()->Talk(SAY_KNIGHT_BEGIN);

                _events.ScheduleEvent(EVENT_DEMON_APPEARS, 5s);
                break;
            case EVENT_DEMON_APPEARS:
                if (Creature* demon = me->SummonCreature(NPC_H_ATIESH_DEMON, me->GetNearPosition(12.0f, 0.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                {
                    _demonGUID = demon->GetGUID();
                    demon->SetImmuneToAll(true);
                    demon->SetFacingToObject(me);
                    demon->AI()->Talk(SAY_DEMON_AGGRO);
                }
                _events.ScheduleEvent(EVENT_DEMON_ATTACKS, 4s);
                break;
            case EVENT_DEMON_ATTACKS:
                if (Creature* demon = ObjectAccessor::GetCreature(*me, _demonGUID))
                {
                    demon->SetImmuneToAll(false);
                    for (ObjectGuid const& guid : _knights)
                        if (Creature* knight = ObjectAccessor::GetCreature(*me, guid))
                        {
                            knight->AI()->AttackStart(demon);
                            demon->GetThreatManager().AddThreat(knight, 1.0f);
                        }

                    HoldDemon(demon);
                    if (Player* player = GetPlayer())
                        demon->GetThreatManager().AddThreat(player, 1.0f);
                }
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (IsFinished())
            return;

        if (summon->GetEntry() == NPC_H_ATIESH_DEMON)
        {
            Finish(true);
            return;
        }

        if (summon->GetEntry() != NPC_H_SPIRIT_KNIGHT)
            return;

        _knights.erase(std::remove(_knights.begin(), _knights.end(), summon->GetGUID()), _knights.end());
        Creature* demon = ObjectAccessor::GetCreature(*me, _demonGUID);
        if (_knights.empty() || !demon)
        {
            Finish(false);
            return;
        }

        demon->AI()->Talk(SAY_DEMON_KNIGHT_DIED);
        HoldDemon(demon);
    }

protected:
    void OnFinish(bool success) override
    {
        if (success)
        {
            if (Player* player = GetPlayer())
                player->KilledMonsterCredit(NPC_H_CREDIT_ATIESH);

            if (Creature* knight = GetKnight(0))
                knight->AI()->Talk(SAY_KNIGHT_VICTORY);

            for (ObjectGuid const& guid : _knights)
                if (Creature* knight = ObjectAccessor::GetCreature(*me, guid))
                    knight->HandleEmoteCommand(EMOTE_ONESHOT_SALUTE);
        }
        else if (Creature* demon = ObjectAccessor::GetCreature(*me, _demonGUID))
        {
            demon->AI()->Talk(SAY_DEMON_VICTORY);
            demon->SetImmuneToAll(true);
            demon->DespawnOrUnsummon(4s);
        }
    }

private:
    Creature* GetKnight(std::size_t index) const
    {
        return index < _knights.size() ? ObjectAccessor::GetCreature(*me, _knights[index]) : nullptr;
    }

    // The healing of the player must not draw the demon away from the knights
    void HoldDemon(Creature* demon)
    {
        if (Creature* knight = GetKnight(0))
        {
            demon->GetThreatManager().AddThreat(knight, 1.0f);
            demon->GetThreatManager().FixateTarget(knight);
        }
    }

    std::vector<ObjectGuid> _knights;
    ObjectGuid _demonGUID;
};

enum HandOfSargerasEvents
{
    EVENT_GRASP_OF_SARGERAS         = 1,
    EVENT_NETHER_WAVE,
    EVENT_RAIN_OF_FEL
};

struct npc_nax40_atiesh_demon : public ScriptedAI
{
    npc_nax40_atiesh_demon(Creature* creature) : ScriptedAI(creature), _enraged(false) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_GRASP_OF_SARGERAS, 6s);
        _events.ScheduleEvent(EVENT_NETHER_WAVE, 14s);
        _events.ScheduleEvent(EVENT_RAIN_OF_FEL, 9s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& /*damage*/) override
    {
        if (_enraged || !HealthBelowPct(40))
            return;

        _enraged = true;
        DoCastSelf(SPELL_WRATH_OF_SARGERAS, true);
    }

    void JustDied(Unit* /*killer*/) override
    {
        Talk(SAY_DEMON_DEATH);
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
                case EVENT_GRASP_OF_SARGERAS:
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [](Unit* unit) { return unit->IsAlive() && !unit->HasAura(SPELL_GRASP_OF_SARGERAS); }))
                        DoCast(target, SPELL_GRASP_OF_SARGERAS, true);
                    _events.Repeat(14s, 17s);
                    break;
                case EVENT_NETHER_WAVE:
                    DoCastAOE(SPELL_NETHER_WAVE);
                    _events.Repeat(18s, 20s);
                    return;
                case EVENT_RAIN_OF_FEL:
                    // Falls on the healer, who has to leave the place
                    if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, [](Unit* unit) { return unit->IsPlayer(); }))
                        DoCast(target, SPELL_RAIN_OF_FEL);
                    _events.Repeat(16s, 19s);
                    return;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _enraged;
};

struct npc_nax40_spirit_knight : public ScriptedAI
{
    npc_nax40_spirit_knight(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_DEFENSIVE);
        me->setRegeneratingHealth(false);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        // Nobody leaves the holy ground
        me->AttackStop();
        me->GetMotionMaster()->Clear();
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// ------------------------------------------------------------------------------------------------ Trial of the Ashbringer
enum TrialOfTheAshbringerEvents
{
    EVENT_PRIESTS_BEGIN             = 1,
    EVENT_SHADE_APPEARS,
    EVENT_GHOULS,
    EVENT_RITUAL_HALF,
    EVENT_RITUAL_DONE
};

struct npc_nax40_ashbringer_trial : public TrialAI
{
    npc_nax40_ashbringer_trial(Creature* creature) : TrialAI(creature) { }

    void StartTrial(Player* /*player*/) override
    {
        for (uint8 i = 0; i < 3; ++i)
            if (Creature* priest = me->SummonCreature(NPC_H_TRIAL_PRIEST, me->GetNearPosition(4.0f, float(M_PI) * 2.0f / 3.0f * i), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
            {
                priest->SetFacingToObject(me);
                _priests.push_back(priest->GetGUID());
            }

        _events.ScheduleEvent(EVENT_PRIESTS_BEGIN, 2s);
    }

    void UpdateTrial(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_PRIESTS_BEGIN:
                if (Creature* priest = GetPriest())
                    priest->AI()->Talk(SAY_PRIEST_BEGIN);
                ForEachPriest([](Creature* priest) { priest->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_SPELL_CHANNEL_OMNI); });
                _events.ScheduleEvent(EVENT_SHADE_APPEARS, 5s);
                _events.ScheduleEvent(EVENT_GHOULS, 14s);
                _events.ScheduleEvent(EVENT_RITUAL_HALF, 60s);
                _events.ScheduleEvent(EVENT_RITUAL_DONE, 110s);
                break;
            case EVENT_SHADE_APPEARS:
                if (Creature* shade = me->SummonCreature(NPC_H_MOGRAINE_SHADE, me->GetNearPosition(18.0f, 0.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                {
                    _shadeGUID = shade->GetGUID();
                    shade->AI()->Talk(SAY_SHADE_AGGRO);
                    SendAgainstRitual(shade);
                }
                break;
            case EVENT_GHOULS:
                if (Creature* shade = ObjectAccessor::GetCreature(*me, _shadeGUID))
                    shade->AI()->Talk(SAY_SHADE_GHOULS);

                for (uint8 i = 0; i < 4; ++i)
                    if (Creature* ghoul = me->SummonCreature(NPC_H_TRIAL_GHOUL, me->GetRandomPoint(me->GetNearPosition(24.0f, float(M_PI_2) * i), 3.0f), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 5000))
                        SendAgainstRitual(ghoul);
                _events.Repeat(20s);
                break;
            case EVENT_RITUAL_HALF:
                if (Creature* priest = GetPriest())
                    priest->AI()->Talk(SAY_PRIEST_HALF);
                break;
            case EVENT_RITUAL_DONE:
                Finish(true);
                break;
            default:
                break;
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        switch (summon->GetEntry())
        {
            case NPC_H_TRIAL_PRIEST:
                _priests.erase(std::remove(_priests.begin(), _priests.end(), summon->GetGUID()), _priests.end());
                if (_priests.empty())
                    Finish(false);
                break;
            case NPC_H_MOGRAINE_SHADE:
                // Nobody has to defeat him, but who does it may enjoy the rest of the ritual without him
                _shadeGUID.Clear();
                break;
            default:
                break;
        }
    }

protected:
    void OnFinish(bool success) override
    {
        Creature* shade = ObjectAccessor::GetCreature(*me, _shadeGUID);
        if (shade)
        {
            shade->AI()->DoAction(success ? 1 : 0);
            shade->DespawnOrUnsummon(success ? 9s : 4s);
        }

        std::list<Creature*> ghouls;
        me->GetCreatureListWithEntryInGrid(ghouls, NPC_H_TRIAL_GHOUL, 80.0f);
        for (Creature* ghoul : ghouls)
            if (ghoul->IsAlive())
            {
                if (success)
                    ghoul->KillSelf();
                else
                    ghoul->DespawnOrUnsummon(2s);
            }

        if (!success)
            return;

        if (Player* player = GetPlayer())
            player->KilledMonsterCredit(NPC_H_CREDIT_ASHBRINGER);

        ForEachPriest([](Creature* priest) { priest->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_ONESHOT_NONE); });
        if (Creature* priest = GetPriest())
            priest->AI()->Talk(SAY_PRIEST_DONE);
    }

private:
    Creature* GetPriest() const
    {
        return _priests.empty() ? nullptr : ObjectAccessor::GetCreature(*me, _priests.front());
    }

    template<typename Action>
    void ForEachPriest(Action&& action)
    {
        for (ObjectGuid const& guid : _priests)
            if (Creature* priest = ObjectAccessor::GetCreature(*me, guid))
                action(priest);
    }

    // Everything runs to the priests until the player draws its attention
    void SendAgainstRitual(Creature* creature)
    {
        if (_priests.empty())
            return;

        if (Creature* priest = ObjectAccessor::GetCreature(*me, Trinity::Containers::SelectRandomContainerElement(_priests)))
        {
            creature->AI()->AttackStart(priest);
            creature->GetThreatManager().AddThreat(priest, 10.0f, nullptr, true, true);
        }

        ForEachPriest([creature](Creature* priest) { creature->GetThreatManager().AddThreat(priest, 1.0f, nullptr, true, true); });
        if (Player* player = GetPlayer())
            creature->GetThreatManager().AddThreat(player, 1.0f, nullptr, true, true);
    }

    std::vector<ObjectGuid> _priests;
    ObjectGuid _shadeGUID;
};

enum ShadeOfTheHighlordEvents
{
    EVENT_RUINOUS_STRIKE            = 1
};

struct npc_nax40_mograine_shade : public ScriptedAI
{
    npc_nax40_mograine_shade(Creature* creature) : ScriptedAI(creature), _freed(false) { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_RUINOUS_STRIKE, 10s);
    }

    void DoAction(int32 success) override
    {
        _freed = true;
        _events.Reset();
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToAll(true);
        me->GetMotionMaster()->Clear();
        if (success)
            me->SetStandState(UNIT_STAND_STATE_KNEEL);
        Talk(success ? SAY_SHADE_FREED : SAY_SHADE_VICTORY);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_freed || !UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_RUINOUS_STRIKE)
            {
                // Strikes everything in front of him, the tank has to turn him away from the priests
                me->SetOrientationTowards(me->GetVictim());
                DoCastAOE(SPELL_RUINOUS_STRIKE);
                _events.Repeat(14s, 16s);
                return;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _freed;
};

struct npc_nax40_trial_ghoul : public ScriptedAI
{
    npc_nax40_trial_ghoul(Creature* creature) : ScriptedAI(creature) { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }
};

struct npc_nax40_trial_priest : public ScriptedAI
{
    npc_nax40_trial_priest(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        SetCombatMovement(false);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// 131418 - Ruinous Strike
class spell_nax40_shade_ruinous_strike : public SpellScript
{
    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        if (!GetHitUnit()->IsPlayer())
            SetHitDamage(GetHitDamage() * 4);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_nax40_shade_ruinous_strike::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// ------------------------------------------------------------------------------------------------ Scene in the Scarlet Monastery
enum AshbringerSceneEvents
{
    EVENT_SCENE_GREETING            = 1,
    EVENT_SCENE_MOGRAINE,
    EVENT_SCENE_RENAULT,
    EVENT_SCENE_FATHER,
    EVENT_SCENE_BETRAYAL,
    EVENT_SCENE_FORGIVE_ME,
    EVENT_SCENE_FORGIVEN,
    EVENT_SCENE_JUDGEMENT,
    EVENT_SCENE_FAIRBANKS,
    EVENT_SCENE_END
};

struct npc_nax40_ashbringer_scene : public ScriptedAI
{
    npc_nax40_ashbringer_scene(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();

        // The living commander makes room for the scene and returns later
        if (Creature* commander = me->FindNearestCreature(NPC_SCARLET_COMMANDER_MOGRAINE, 60.0f))
            commander->DespawnOrUnsummon(0, 10min);

        // The other crusaders kneel before the Ashbringer
        std::list<Creature*> crusaders;
        Trinity::AnyUnitInObjectRangeCheck check(me, 65.0f);
        Trinity::CreatureListSearcher<Trinity::AnyUnitInObjectRangeCheck> searcher(me, crusaders, check);
        Cell::VisitGridObjects(me, searcher, 65.0f);
        for (Creature* crusader : crusaders)
        {
            if (!crusader->IsAlive() || crusader->IsSummon() || (crusader->GetFaction() != FACTION_SCARLET_CRUSADE && crusader->GetFaction() != FACTION_MONSTER))
                continue;

            crusader->CombatStop(true);
            crusader->SetReactState(REACT_PASSIVE);
            crusader->SetImmuneToAll(true);
            crusader->SetStandState(UNIT_STAND_STATE_KNEEL);
            _crusaders.push_back(crusader->GetGUID());
        }

        if (Creature* renault = me->SummonCreature(NPC_H_RENAULT_VISION, RenaultPosition, TEMPSUMMON_MANUAL_DESPAWN))
        {
            _renaultGUID = renault->GetGUID();
            renault->SetFacingToObject(summoner);
            renault->SetStandState(UNIT_STAND_STATE_KNEEL);
        }

        _events.ScheduleEvent(EVENT_SCENE_GREETING, 3s);
        _events.ScheduleEvent(EVENT_SCENE_MOGRAINE, 12s);
        _events.ScheduleEvent(EVENT_SCENE_RENAULT, 24s);
        _events.ScheduleEvent(EVENT_SCENE_FATHER, 28s);
        _events.ScheduleEvent(EVENT_SCENE_BETRAYAL, 32s);
        _events.ScheduleEvent(EVENT_SCENE_FORGIVE_ME, 45s);
        _events.ScheduleEvent(EVENT_SCENE_FORGIVEN, 49s);
        _events.ScheduleEvent(EVENT_SCENE_JUDGEMENT, 51s);
        _events.ScheduleEvent(EVENT_SCENE_FAIRBANKS, 58s);
        _events.ScheduleEvent(EVENT_SCENE_END, 5min);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            Creature* renault = ObjectAccessor::GetCreature(*me, _renaultGUID);
            Creature* mograine = ObjectAccessor::GetCreature(*me, _mograineGUID);

            switch (eventId)
            {
                case EVENT_SCENE_GREETING:
                    if (renault)
                        renault->AI()->Talk(SAY_RENAULT_GREETING, ObjectAccessor::GetUnit(*me, _playerGUID));
                    break;
                case EVENT_SCENE_MOGRAINE:
                    if (Creature* spirit = me->SummonCreature(NPC_H_MOGRAINE_SPIRIT, MograineStart, TEMPSUMMON_MANUAL_DESPAWN))
                    {
                        _mograineGUID = spirit->GetGUID();
                        spirit->SetWalk(true);
                        spirit->GetMotionMaster()->MovePoint(0, MograineEnd);
                    }
                    break;
                case EVENT_SCENE_RENAULT:
                    if (mograine)
                        mograine->AI()->Talk(SAY_MOGRAINE_RENAULT);
                    break;
                case EVENT_SCENE_FATHER:
                    if (renault)
                    {
                        renault->SetStandState(UNIT_STAND_STATE_STAND);
                        if (mograine)
                            renault->SetFacingToObject(mograine);
                        renault->AI()->Talk(SAY_RENAULT_FATHER);
                    }
                    break;
                case EVENT_SCENE_BETRAYAL:
                    if (mograine)
                        mograine->AI()->Talk(SAY_MOGRAINE_BETRAYAL);
                    break;
                case EVENT_SCENE_FORGIVE_ME:
                    if (renault)
                    {
                        renault->SetStandState(UNIT_STAND_STATE_KNEEL);
                        renault->AI()->Talk(SAY_RENAULT_FORGIVE_ME);
                    }
                    break;
                case EVENT_SCENE_FORGIVEN:
                    if (mograine)
                        mograine->AI()->Talk(SAY_MOGRAINE_FORGIVEN);
                    break;
                case EVENT_SCENE_JUDGEMENT:
                    if (mograine && renault)
                    {
                        mograine->CastSpell(renault, SPELL_FORGIVENESS, true);
                        renault->KillSelf();
                        mograine->DespawnOrUnsummon(5s);
                    }
                    GiveCredit();
                    break;
                case EVENT_SCENE_FAIRBANKS:
                    me->SummonCreature(NPC_H_FAIRBANKS_FREED, FairbanksPosition, TEMPSUMMON_TIMED_DESPAWN, 240000);
                    break;
                case EVENT_SCENE_END:
                    if (renault)
                        renault->DespawnOrUnsummon();
                    ReleaseCrusaders();
                    me->DespawnOrUnsummon();
                    break;
                default:
                    break;
            }
        }
    }

private:
    enum
    {
        FACTION_SCARLET_CRUSADE = 67
    };

    void GiveCredit() const
    {
        // Everybody who came along with the sword sees the judgement
        for (MapReference const& reference : me->GetMap()->GetPlayers())
            if (Player* player = reference.GetSource())
                if (player->IsWithinDist(me, 80.0f) && player->GetQuestStatus(QUEST_CORRUPTED_ASHBRINGER) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(NPC_H_CREDIT_SCENE);
    }

    void ReleaseCrusaders()
    {
        for (ObjectGuid const& guid : _crusaders)
            if (Creature* crusader = ObjectAccessor::GetCreature(*me, guid))
            {
                crusader->SetStandState(UNIT_STAND_STATE_STAND);
                crusader->SetImmuneToAll(false);
                crusader->SetReactState(REACT_AGGRESSIVE);
            }
        _crusaders.clear();
    }

    EventMap _events;
    std::vector<ObjectGuid> _crusaders;
    ObjectGuid _playerGUID;
    ObjectGuid _renaultGUID;
    ObjectGuid _mograineGUID;
};

// ------------------------------------------------------------------------------------------------ Use of the quest items
// The items stay with their owner until the end of the quest, but nobody repeats a trial that is done
bool IsOnQuest(Unit const* caster, std::initializer_list<uint32> quests)
{
    Player const* player = caster->ToPlayer();
    return player && std::any_of(quests.begin(), quests.end(), [player](uint32 quest) { return player->GetQuestStatus(quest) == QUEST_STATUS_INCOMPLETE; });
}

template<uint32 TrialEntry, uint32 OtherTrialEntry, uint32... Quests>
class ConsecratedEarthSpellScript : public SpellScript
{
    SpellCastResult CheckTrial()
    {
        Unit* caster = GetCaster();
        if (!caster->FindNearestGameObject(GO_CONSECRATED_EARTH, 15.0f))
            return SPELL_FAILED_REQUIRES_SPELL_FOCUS;

        if (!IsOnQuest(caster, { Quests... }))
            return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;

        // One trial at a time
        if (caster->FindNearestCreature(TrialEntry, 100.0f) || caster->FindNearestCreature(OtherTrialEntry, 100.0f))
            return SPELL_FAILED_NOT_READY;

        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->SummonCreature(TrialEntry, ConsecratedEarth, TEMPSUMMON_MANUAL_DESPAWN);
    }

    void Register() override
    {
        OnCheckCast.Register(&ConsecratedEarthSpellScript::CheckTrial);
        OnEffectHitTarget.Register(&ConsecratedEarthSpellScript::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 131410 - Exorcise Atiesh
class spell_item_nax40_exorcise_atiesh : public ConsecratedEarthSpellScript<NPC_H_ATIESH_TRIAL, NPC_H_ASHBRINGER_TRIAL,
    QUEST_ATIESH_PRIEST, QUEST_ATIESH_DRUID, QUEST_ATIESH_PALADIN, QUEST_ATIESH_SHAMAN> { };

// 131412 - Cleanse the Ashbringer
class spell_item_nax40_cleanse_ashbringer : public ConsecratedEarthSpellScript<NPC_H_ASHBRINGER_TRIAL, NPC_H_ATIESH_TRIAL,
    QUEST_ASHBRINGER_ONE_HAND, QUEST_ASHBRINGER_DEATH_KNIGHT, QUEST_ASHBRINGER_DRUID> { };

// 131411 - Raise the Ashbringer
class spell_item_nax40_raise_ashbringer : public SpellScript
{
    SpellCastResult CheckPlace()
    {
        Unit* caster = GetCaster();
        if (caster->GetMapId() != MAP_SCARLET_MONASTERY || !caster->IsWithinDist3d(&RenaultPosition, 45.0f))
            return SPELL_FAILED_INCORRECT_AREA;

        if (!IsOnQuest(caster, { QUEST_CORRUPTED_ASHBRINGER }))
            return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;

        if (caster->FindNearestCreature(NPC_H_SCENE_CONTROL, 100.0f))
            return SPELL_FAILED_NOT_READY;

        // The fight against the commander is not interrupted by the scene
        if (InstanceScript* instance = caster->GetInstanceScript())
            if (instance->IsEncounterInProgress())
                return SPELL_FAILED_AFFECTING_COMBAT;

        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->SummonCreature(NPC_H_SCENE_CONTROL, RenaultPosition, TEMPSUMMON_MANUAL_DESPAWN);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_item_nax40_raise_ashbringer::CheckPlace);
        OnEffectHitTarget.Register(&spell_item_nax40_raise_ashbringer::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_naxxramas_legendaries()
{
    using namespace Naxxramas::Heroic::Legendaries;
    RegisterCreatureAI(npc_nax40_atiesh_trial);
    RegisterCreatureAI(npc_nax40_atiesh_demon);
    RegisterCreatureAI(npc_nax40_spirit_knight);
    RegisterCreatureAI(npc_nax40_ashbringer_trial);
    RegisterCreatureAI(npc_nax40_mograine_shade);
    RegisterCreatureAI(npc_nax40_trial_ghoul);
    RegisterCreatureAI(npc_nax40_trial_priest);
    RegisterCreatureAI(npc_nax40_ashbringer_scene);
    RegisterSpellScript(spell_nax40_shade_ruinous_strike);
    RegisterSpellScript(spell_item_nax40_exorcise_atiesh);
    RegisterSpellScript(spell_item_nax40_cleanse_ashbringer);
    RegisterSpellScript(spell_item_nax40_raise_ashbringer);
}
