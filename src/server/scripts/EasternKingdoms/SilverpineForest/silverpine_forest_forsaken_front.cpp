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
 * The Forsaken Front in Silverpine Forest: the resurrection of Lord Godfrey, the war for Ambermill, Pyrewood Village with Godfrey, Walden and
 * Ashbury at the side of the player, and the end of the campaign at the Greymane Wall.
 *
 * The three big scenes belong to one player. A leader summons the other actors, checks once a second that his player still wants to see the scene
 * and removes everybody together with himself when that is no longer the case. The auras of the player start the scenes again after a login, a
 * death or when he comes back.
 */

#include "ScriptMgr.h"
#include "Containers.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include <algorithm>

namespace SilverpineForestForsakenFront
{
enum Quests
{
    QUEST_TRANSDIMENSIONAL_WARFARE_CHAPTER_3    = 27518,
    QUEST_OF_NO_CONSEQUENCE                     = 27547,
    QUEST_ON_HER_MAJESTYS_SECRET_SERVICE        = 27594
};

enum Creatures
{
    // Rise, Godfrey
    NPC_SYLVANAS_FRONT                          = 45605,
    NPC_GODFREY_CORPSE                          = 45606,
    NPC_ASHBURY_CORPSE                          = 45607,
    NPC_WALDEN_CORPSE                           = 45608,
    NPC_AGATHA_FRONT                            = 45609,
    NPC_DASCHLA_FRONT                           = 45610,
    NPC_ARTHURA_FRONT                           = 45611,
    NPC_CROMUSH_FRONT                           = 45612,

    // Transdimensional Warfare
    NPC_ARCANE_FIEND                            = 45766,
    NPC_DASCHLA_AMBERMILL                       = 45775,
    NPC_FORSAKEN_VANGUARD                       = 45777,
    NPC_AMBERMILL_MAGE                          = 45781,

    // Pyrewood Village
    NPC_GODFREY                                 = 45878,
    NPC_WALDEN                                  = 45879,
    NPC_ASHBURY                                 = 45880,
    NPC_TORCH_TARGET_INN                        = 45937,
    NPC_TORCH_TARGET_CHAPEL                     = 45938,
    NPC_TORCH_TARGET_TOWN_HALL                  = 45939,
    NPC_LORNA_CREDIT                            = 46002,

    // Cities in Dust
    NPC_SYLVANAS_MARCH                          = 46026,
    NPC_LORNA_MARCH                             = 46027,
    NPC_GODFREY_MARCH                           = 46028,
    NPC_WALDEN_MARCH                            = 46029,
    NPC_ASHBURY_MARCH                           = 46030,
    NPC_CROMUSH_MARCH                           = 46031,
    NPC_ARTHURA_MARCH                           = 46032,
    NPC_DASCHLA_MARCH                           = 46033,
    NPC_AGATHA_MARCH                            = 46034,
    NPC_BLOODFANG_MARCH                         = 46035,
    NPC_CROWLEY_MARCH                           = 46036,
    NPC_CITIES_IN_DUST_CREDIT                   = 46019
};

enum GameObjects
{
    GO_FIRE_1                                   = 205577,
    GO_FIRE_2                                   = 205578
};

enum Spells
{
    // Rise, Godfrey
    SPELL_SUMMON_FORSAKEN_FRONT_ACTORS          = 85149,
    SPELL_SUMMON_SYLVANAS_FRONT                 = 85150,
    SPELL_SUMMON_CROMUSH_FRONT                  = 85151,
    SPELL_SUMMON_AGATHA_FRONT                   = 85152,
    SPELL_SUMMON_DASCHLA_FRONT                  = 85153,
    SPELL_SUMMON_ARTHURA_FRONT                  = 85154,
    SPELL_SUMMON_WALDEN_CORPSE                  = 85155,
    SPELL_SUMMON_GODFREY_CORPSE                 = 85156,
    SPELL_SUMMON_ASHBURY_CORPSE                 = 85157,
    SPELL_RAISE_FORSAKEN                        = 85197,
    SPELL_TRANSFORM_GODFREY                     = 85198,
    SPELL_TRANSFORM_ASHBURY                     = 85200,
    SPELL_TRANSFORM_WALDEN                      = 85201,
    SPELL_GODFREY_KILL_CREDIT                   = 85177,

    // Transdimensional Warfare
    SPELL_DIMENSIONAL_SHIFT                     = 85361,
    SPELL_ATAERIC_KILL_CREDIT                   = 85376,
    SPELL_DIMENSIONAL_COLLAPSE                  = 85400,
    SPELL_TRANSFORM_AMBERMILL_MAGE              = 85409,
    SPELL_RAISE_FORSAKEN_AMBERMILL              = 85411,

    // Pyrewood Village
    SPELL_FRONT_LINE_MASTER_AURA                = 85516,
    SPELL_SUMMON_GODFREY                        = 85517,
    SPELL_SUMMON_WALDEN                         = 85518,
    SPELL_SUMMON_ASHBURY                        = 85519,
    SPELL_OF_NO_CONSEQUENCE_CREDIT              = 85580,
    SPELL_EXECUTE                               = 85584,
    SPELL_THROW_TORCH                           = 85600,
    SPELL_COMPANION_PERIODIC_HEAL               = 85642,
    SPELL_CAPTURE_LORNA_CREDIT                  = 85750,
    SPELL_KNOCKED_OUT_SELF                      = 85751,

    // Cities in Dust
    SPELL_SUMMON_SYLVANAS_MARCH                 = 85864,
    SPELL_SUMMON_CROMUSH_MARCH                  = 85868,
    SPELL_SUMMON_ARTHURA_MARCH                  = 85869,
    SPELL_SUMMON_AGATHA_MARCH                   = 85870,
    SPELL_SUMMON_DASCHLA_MARCH                  = 85871,
    SPELL_SONG_OF_SYLVANAS                      = 85874,
    SPELL_VALKYR_SHIELD                         = 85934,
    SPELL_RAISE_FORSAKEN_SYLVANAS               = 85950,
    SPELL_CITIES_IN_DUST_CREDIT                 = 85952
};

enum Actions
{
    ACTION_END_SCENE                            = 1
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// The leader of a scene
// ---------------------------------------------------------------------------------------------------------------------------------------------
struct SceneLeaderAI : public ScriptedAI
{
    SceneLeaderAI(Creature* creature, uint32 sceneAura) : ScriptedAI(creature), _summons(creature), _sceneAura(sceneAura), _ownerCheckTimer(1000), _step(0), _ended(false) { }

    // JustAppeared comes with the first update, there is none if the player is far away from the place of the summon
    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->setActive(true);
    }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);

        // The scene decides itself when it is over
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);

        _events.ScheduleEvent(1, 2s);
    }

    void JustSummoned(Creature* summon) override
    {
        summon->SetReactState(REACT_PASSIVE);
        if (TempSummon* actor = summon->ToTempSummon())
            actor->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);

        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_END_SCENE)
            EndScene();
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        if (_ownerCheckTimer <= diff)
        {
            _ownerCheckTimer = 1000;

            Player* player = GetPlayer();
            if (!player || (_sceneAura && !player->HasAura(_sceneAura)))
            {
                EndScene();
                return;
            }

            if (!UpdateScene(player))
                return;
        }
        else
            _ownerCheckTimer -= diff;

        _events.Update(diff);
        while (!_ended && _events.ExecuteEvent())
            if (Player* player = GetPlayer())
                if (uint32 delay = PlayStep(_step++, player))
                    _events.ScheduleEvent(1, Milliseconds(delay));
    }

    // Once a second, false if the scene is over
    virtual bool UpdateScene(Player* /*player*/) { return true; }

    // Plays one step of the scene and returns the time to the next one, 0 = the scene stands still
    virtual uint32 PlayStep(uint32 step, Player* player) = 0;

protected:
    Player* GetPlayer() const
    {
        TempSummon* summon = me->ToTempSummon();
        if (!summon)
            return nullptr;

        Unit* summoner = summon->GetSummoner();
        return summoner ? summoner->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
    }

    Creature* GetActor(uint32 entry) const
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor->GetEntry() == entry)
                    return actor;

        return nullptr;
    }

    void ActorTalk(uint32 entry, uint8 text, Player* player = nullptr) const
    {
        if (entry == me->GetEntry())
            me->AI()->Talk(text, player);
        else if (Creature* actor = GetActor(entry))
            actor->AI()->Talk(text, player);
    }

    Creature* SummonActor(uint32 entry, Position const& position, Player* player) const
    {
        return me->SummonCreature(entry, position, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
    }

    void EndScene()
    {
        if (_ended)
            return;

        _ended = true;
        _events.Reset();
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    static void LieDown(Creature* creature)
    {
        creature->SetFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
        creature->SetStandState(UNIT_STAND_STATE_DEAD);
    }

    static void StandUp(Creature* creature)
    {
        creature->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
        creature->SetStandState(UNIT_STAND_STATE_STAND);
    }

    EventMap _events;
    SummonList _summons;
    uint32 const _sceneAura;
    uint32 _ownerCheckTimer;
    uint32 _step;
    bool _ended;
};

// Removes the leaders of a scene that belong to the player
void EndScenesOf(Player* player, uint32 leaderEntry)
{
    std::vector<Creature*> leaders;
    player->GetCreatureListWithEntryInGrid(leaders, leaderEntry, 250.0f);

    // A guardian can also be far away
    for (Unit* controlled : player->m_Controlled)
        if (controlled->GetEntry() == leaderEntry && std::find(leaders.begin(), leaders.end(), controlled) == leaders.end())
            if (Creature* leader = controlled->ToCreature())
                leaders.push_back(leader);

    for (Creature* leader : leaders)
        if (TempSummon* summon = leader->ToTempSummon())
            if (summon->GetSummonerGUID() == player->GetGUID() && leader->IsAIEnabled())
                leader->AI()->DoAction(ACTION_END_SCENE);
}

// One of the three companions of the player
Creature* GetCompanion(Player* player, uint32 entry)
{
    for (Unit* controlled : player->m_Controlled)
        if (controlled->GetEntry() == entry && controlled->IsAlive())
            return controlled->ToCreature();

    return nullptr;
}

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27472 Rise, Godfrey
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum RiseGodfreyTexts
{
    SAY_SYLVANAS_RISE_GODFREY                   = 0,
    SAY_SYLVANAS_LIVE_TO_SERVE                  = 1,
    SAY_SYLVANAS_OF_COURSE                      = 2,
    SAY_SYLVANAS_PREPARE                        = 3,
    SAY_SYLVANAS_SUPPLIES                       = 4,
    SAY_SYLVANAS_WALK_WITH_ME                   = 5,

    SAY_GODFREY_LIVE_AGAIN                      = 0,
    SAY_GODFREY_IRONY                           = 1,
    SAY_GODFREY_BETTER_DEAD                     = 2,
    SAY_GODFREY_BETTER_UNDEAD                   = 3,
    SAY_GODFREY_AS_YOU_WISH                     = 4,

    SAY_CROMUSH_FOR_THE_HORDE                   = 0
};

Position const SylvanasHubPosition = { -155.0f, 1270.5f, 51.3f };
Position const CromushHubPosition = { -177.0f, 1281.0f, 46.4f };

struct npc_silverpine_sylvanas_rise_godfrey : public SceneLeaderAI
{
    npc_silverpine_sylvanas_rise_godfrey(Creature* creature) : SceneLeaderAI(creature, SPELL_SUMMON_FORSAKEN_FRONT_ACTORS) { }

    void JustAppeared() override
    {
        SceneLeaderAI::JustAppeared();

        for (uint32 spellId = SPELL_SUMMON_CROMUSH_FRONT; spellId <= SPELL_SUMMON_ASHBURY_CORPSE; ++spellId)
            DoCastSelf(spellId, true);
    }

    void JustSummoned(Creature* summon) override
    {
        SceneLeaderAI::JustSummoned(summon);

        switch (summon->GetEntry())
        {
            case NPC_GODFREY_CORPSE:
            case NPC_ASHBURY_CORPSE:
            case NPC_WALDEN_CORPSE:
                LieDown(summon);
                break;
            default:
                break;
        }
    }

    uint32 PlayStep(uint32 step, Player* player) override
    {
        switch (step)
        {
            case 0:
                Talk(SAY_SYLVANAS_RISE_GODFREY);
                return 3000;
            case 1:
                for (uint32 entry : { NPC_AGATHA_FRONT, NPC_DASCHLA_FRONT, NPC_ARTHURA_FRONT })
                    if (Creature* valkyr = GetActor(entry))
                        valkyr->CastSpell(valkyr, SPELL_RAISE_FORSAKEN, true);
                return 5000;
            case 2:
                Raise(NPC_GODFREY_CORPSE, SPELL_TRANSFORM_GODFREY);
                Raise(NPC_ASHBURY_CORPSE, SPELL_TRANSFORM_ASHBURY);
                Raise(NPC_WALDEN_CORPSE, SPELL_TRANSFORM_WALDEN);
                return 2000;
            case 3:
                ActorTalk(NPC_GODFREY_CORPSE, SAY_GODFREY_LIVE_AGAIN);
                return 4000;
            case 4:
                Talk(SAY_SYLVANAS_LIVE_TO_SERVE);
                return 8000;
            case 5:
                ActorTalk(NPC_CROMUSH_FRONT, SAY_CROMUSH_FOR_THE_HORDE);
                return 3000;
            case 6:
                Talk(SAY_SYLVANAS_OF_COURSE);
                return 3000;
            case 7:
                ActorTalk(NPC_GODFREY_CORPSE, SAY_GODFREY_IRONY);
                return 6000;
            case 8:
                ActorTalk(NPC_GODFREY_CORPSE, SAY_GODFREY_BETTER_DEAD);
                return 5000;
            case 9:
                ActorTalk(NPC_GODFREY_CORPSE, SAY_GODFREY_BETTER_UNDEAD);
                return 5000;
            case 10:
                Talk(SAY_SYLVANAS_PREPARE);
                return 10000;
            case 11:
                ActorTalk(NPC_GODFREY_CORPSE, SAY_GODFREY_AS_YOU_WISH);
                return 3000;
            case 12:
                Talk(SAY_SYLVANAS_SUPPLIES);
                return 6000;
            case 13:
                Talk(SAY_SYLVANAS_WALK_WITH_ME, player);
                return 6000;
            case 14:
                me->SetWalk(true);
                me->GetMotionMaster()->MovePoint(1, SylvanasHubPosition);
                if (Creature* cromush = GetActor(NPC_CROMUSH_FRONT))
                {
                    cromush->SetWalk(true);
                    cromush->GetMotionMaster()->MovePoint(1, CromushHubPosition);
                }
                return 12000;
            case 15:
                // The quest is complete now: the aura goes and the inhabitants of the camp take the place of the actors
                DoCastSelf(SPELL_GODFREY_KILL_CREDIT, true);
                return 0;
            default:
                return 0;
        }
    }

private:
    void Raise(uint32 entry, uint32 transformSpell)
    {
        if (Creature* actor = GetActor(entry))
        {
            StandUp(actor);
            actor->CastSpell(actor, transformSpell, true);
            actor->SetFacingToObject(me);
        }
    }
};

// 85149 - Summon Forsaken Front Actors
class spell_silverpine_summon_forsaken_front_actors : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_SYLVANAS_FRONT });
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        SetMaxDuration(-1);
        SetDuration(-1);

        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        EndScenesOf(player, NPC_SYLVANAS_FRONT);
        player->CastSpell(player, SPELL_SUMMON_SYLVANAS_FRONT, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld())
            EndScenesOf(player, NPC_SYLVANAS_FRONT);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_silverpine_summon_forsaken_front_actors::HandleApply, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_silverpine_summon_forsaken_front_actors::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27518 Transdimensional Warfare: Chapter III
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum AmbermillTexts
{
    YELL_ATAERIC_DESTROY_THE_INTERLOPER         = 0,
    YELL_ATAERIC_YOU_WILL_NOT_SUCCEED           = 1,

    YELL_DASCHLA_BARRIER_BROKEN                 = 0,
    YELL_DASCHLA_RISE_MAGI                      = 1,

    SAY_AMBERMILL_MAGE_DYING                    = 0
};

// 85361 - Dimensional Shift
class spell_silverpine_dimensional_shift : public AuraScript
{
    // The phase of the pocket dimension depends on this aura
    void HandleChange(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTarget()->IsInWorld())
            PhasingHandler::OnConditionChange(GetTarget());
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_silverpine_dimensional_shift::HandleChange, EFFECT_0, SPELL_AURA_SCREEN_EFFECT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_silverpine_dimensional_shift::HandleChange, EFFECT_0, SPELL_AURA_SCREEN_EFFECT, AURA_EFFECT_HANDLE_REAL);
    }
};

enum AtaericEvents
{
    EVENT_SUMMON_ARCANE_FIEND                   = 1,
    EVENT_COLLAPSE                              = 2
};

// The shield of the archmage cannot be broken by weapons, the energy of the fiends that die next to him overloads it
struct npc_silverpine_archmage_ataeric : public ScriptedAI
{
    npc_silverpine_archmage_ataeric(Creature* creature) : ScriptedAI(creature), _summons(creature), _absorbedFiends(0), _engaged(false), _collapsing(false) { }

    static constexpr float FIGHT_RANGE = 50.0f;
    static constexpr float OVERLOAD_RANGE = 20.0f;
    static constexpr uint32 FIENDS_TO_OVERLOAD = 10;
    static constexpr uint32 MAX_FIENDS = 6;

    void Reset() override
    {
        _events.Reset();
        _summons.DespawnAll();
        _absorbedFiends = 0;
        _engaged = false;
        _collapsing = false;

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_REGENERATE_POWER);
        me->SetPowerType(POWER_ENERGY);
        me->SetMaxPower(POWER_ENERGY, 100);
        me->SetPower(POWER_ENERGY, 0);
        _events.ScheduleEvent(EVENT_SUMMON_ARCANE_FIEND, 1s);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _summons.Despawn(summon);

        if (_collapsing || !me->IsWithinDist(summon, OVERLOAD_RANGE))
            return;

        ++_absorbedFiends;
        me->SetPower(POWER_ENERGY, _absorbedFiends * 100 / FIENDS_TO_OVERLOAD);
        if (_absorbedFiends == FIENDS_TO_OVERLOAD / 2)
            Talk(YELL_ATAERIC_YOU_WILL_NOT_SUCCEED);

        if (_absorbedFiends >= FIENDS_TO_OVERLOAD)
        {
            _collapsing = true;
            _summons.DespawnAll();
            DoCastSelf(SPELL_DIMENSIONAL_COLLAPSE, true);
            _events.ScheduleEvent(EVENT_COLLAPSE, 2s);
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SUMMON_ARCANE_FIEND:
                    _events.Repeat(3s);

                    if (_collapsing)
                        break;

                    if (Player* player = GetIntruder())
                    {
                        if (!_engaged)
                        {
                            _engaged = true;
                            Talk(YELL_ATAERIC_DESTROY_THE_INTERLOPER);
                        }

                        if (_summons.size() < MAX_FIENDS)
                            if (Creature* fiend = me->SummonCreature(NPC_ARCANE_FIEND, me->GetRandomNearPosition(8.0f), TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 20000))
                                fiend->AI()->AttackStart(player);
                    }
                    else if (_engaged)
                    {
                        // The intruders have gone
                        _engaged = false;
                        _absorbedFiends = 0;
                        _summons.DespawnAll();
                        me->SetPower(POWER_ENERGY, 0);
                    }
                    break;
                case EVENT_COLLAPSE:
                    Collapse();
                    return;
                default:
                    break;
            }
        }
    }

private:
    // Only who has come through the portal, not somebody who stands at the same place in the normal Ambermill
    bool IsIntruder(Player const* player, float range) const
    {
        return player->GetQuestStatus(QUEST_TRANSDIMENSIONAL_WARFARE_CHAPTER_3) == QUEST_STATUS_INCOMPLETE && player->HasAura(SPELL_DIMENSIONAL_SHIFT)
            && me->IsWithinDistInMap(player, range);
    }

    Player* GetIntruder() const
    {
        std::vector<Player*> players;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (player->IsAlive() && IsIntruder(player, FIGHT_RANGE))
                    players.push_back(player);

        return players.empty() ? nullptr : Trinity::Containers::SelectRandomContainerElement(players);
    }

    void Collapse()
    {
        for (MapReference const& ref : me->GetMap()->GetPlayers())
        {
            Player* player = ref.GetSource();
            if (!player || !IsIntruder(player, 100.0f))
                continue;

            player->CastSpell(player, SPELL_ATAERIC_KILL_CREDIT, true);

            // The dimension breaks down behind the player, in Ambermill the Forsaken attack at the same moment
            player->m_Events.AddEventAtOffset([player]()
            {
                player->RemoveAurasDueToSpell(SPELL_DIMENSIONAL_SHIFT);
                if (player->IsInWorld() && player->GetMapId() == 0)
                    player->SummonCreature(NPC_DASCHLA_AMBERMILL, { -138.0f, 1054.0f, 71.0f, 1.6f }, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
            }, 3s);
        }

        me->KillSelf();
    }

    EventMap _events;
    SummonList _summons;
    uint32 _absorbedFiends;
    bool _engaged;
    bool _collapsing;
};

// The attack on Ambermill after the barrier has fallen, only for the player who has destroyed it
struct npc_silverpine_daschla_ambermill : public SceneLeaderAI
{
    npc_silverpine_daschla_ambermill(Creature* creature) : SceneLeaderAI(creature, 0) { }

    void JustAppeared() override
    {
        SceneLeaderAI::JustAppeared();

        Player* player = GetPlayer();
        if (!player)
            return;

        static Position const mages[] = { { -146.0f, 1064.0f, 67.5f, 4.7f }, { -130.0f, 1066.0f, 67.5f, 4.7f }, { -134.0f, 1080.0f, 66.5f, 4.7f }, { -143.0f, 1078.0f, 66.5f, 4.7f } };
        for (Position position : mages)
        {
            me->UpdateGroundPositionZ(position.GetPositionX(), position.GetPositionY(), position.m_positionZ);
            SummonActor(NPC_AMBERMILL_MAGE, position, player);
        }

        static Position const vanguards[] = { { -150.0f, 1056.0f, 68.0f, 1.0f }, { -128.0f, 1056.0f, 68.0f, 1.8f }, { -140.0f, 1058.0f, 68.0f, 1.6f } };
        for (Position position : vanguards)
        {
            me->UpdateGroundPositionZ(position.GetPositionX(), position.GetPositionY(), position.m_positionZ);
            SummonActor(NPC_FORSAKEN_VANGUARD, position, player);
        }
    }

    uint32 PlayStep(uint32 step, Player* /*player*/) override
    {
        switch (step)
        {
            case 0:
                Talk(YELL_DASCHLA_BARRIER_BROKEN);
                return 2000;
            case 1:
                ActorTalk(NPC_AMBERMILL_MAGE, SAY_AMBERMILL_MAGE_DYING);
                ForEach(NPC_FORSAKEN_VANGUARD, [this](Creature* vanguard)
                {
                    if (Creature* mage = GetActor(NPC_AMBERMILL_MAGE))
                        vanguard->GetMotionMaster()->MovePoint(1, mage->GetNearPosition(2.0f, frand(3.0f, 6.0f)));
                });
                return 3000;
            case 2:
                ForEach(NPC_FORSAKEN_VANGUARD, [](Creature* vanguard) { vanguard->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H); });
                return 1000;
            case 3:
                ForEach(NPC_AMBERMILL_MAGE, [](Creature* mage) { LieDown(mage); });
                return 4000;
            case 4:
                Talk(YELL_DASCHLA_RISE_MAGI);
                DoCastSelf(SPELL_RAISE_FORSAKEN_AMBERMILL, true);
                return 4000;
            case 5:
                ForEach(NPC_AMBERMILL_MAGE, [](Creature* mage)
                {
                    StandUp(mage);
                    mage->CastSpell(mage, SPELL_TRANSFORM_AMBERMILL_MAGE, true);
                });
                return 10000;
            default:
                EndScene();
                return 0;
        }
    }

private:
    template<typename T>
    void ForEach(uint32 entry, T const& action) const
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                if (actor->GetEntry() == entry)
                    action(actor);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// Lord Godfrey, Lord Walden and Baron Ashbury accompany the player from 27518 until 27601
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum CompanionTexts
{
    SAY_COMPANION_IDLE                          = 0,
    SAY_COMPANION_EXECUTION                     = 1,
    SAY_COMPANION_COWARDS                       = 2,

    // Lord Godfrey
    SAY_GODFREY_BURNING                         = 3,
    SAY_GODFREY_LORNA_GREETING                  = 4,
    SAY_GODFREY_LORNA_NO_KINGDOM                = 5,
    SAY_GODFREY_LORNA_BEASTS                    = 6,
    SAY_GODFREY_LORNA_SURRENDER                 = 7,
    SAY_GODFREY_LORNA_CAPTURED                  = 8,
    SAY_GODFREY_DEMPSEY_SAVED                   = 9,
    SAY_GODFREY_DEMPSEY_COWARD                  = 10
};

struct npc_silverpine_front_line_companion : public ScriptedAI
{
    npc_silverpine_front_line_companion(Creature* creature) : ScriptedAI(creature), _leashTimer(2000), _stuckChecks(0) { }

    static constexpr float LEASH_RANGE = 70.0f;
    static constexpr float STUCK_RANGE = 15.0f;
    static constexpr uint32 MAX_STUCK_CHECKS = 2;

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();
        me->SetReactState(REACT_DEFENSIVE);
        // Must be able to catch up when the player has been teleported far away
        me->setActive(true);
        DoCastSelf(SPELL_COMPANION_PERIODIC_HEAL, true);
    }

    // The companions do not start fights on their own
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_leashTimer <= diff)
        {
            _leashTimer = 2000;
            Unit* owner = me->GetOwner();
            bool const ownerOnGround = owner && owner->IsAlive() && !owner->IsInFlight() && !owner->IsFlying() && !owner->IsFalling();

            // There is no way to the player from some places, such as the well of Pyrewood Village
            if (ownerOnGround && !me->IsEngaged() && !me->isMoving() && !me->IsWithinDist(owner, STUCK_RANGE))
                ++_stuckChecks;
            else
                _stuckChecks = 0;

            if (ownerOnGround && (_stuckChecks >= MAX_STUCK_CHECKS || !me->IsWithinDist(owner, LEASH_RANGE)))
            {
                _stuckChecks = 0;
                if (me->IsEngaged())
                    EnterEvadeMode(EVADE_REASON_OTHER);

                me->NearTeleportTo(owner->GetPosition());
                me->GetMotionMaster()->Clear();
                me->FollowTarget(owner);
            }
        }
        else
            _leashTimer -= diff;

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    uint32 _leashTimer;
    uint32 _stuckChecks;
};

uint32 const CompanionSummons[][2] =
{
    { NPC_GODFREY, SPELL_SUMMON_GODFREY },
    { NPC_WALDEN,  SPELL_SUMMON_WALDEN  },
    { NPC_ASHBURY, SPELL_SUMMON_ASHBURY }
};

// 85516 - Front Line Summon Master Aura
class spell_silverpine_front_line_master_aura : public AuraScript
{
    static constexpr int32 COMPANION_CHECK_INTERVAL = 5 * IN_MILLISECONDS;
    static constexpr uint32 TICKS_BETWEEN_TALKS = 12;

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_GODFREY, SPELL_SUMMON_WALDEN, SPELL_SUMMON_ASHBURY });
    }

    void SummonMissing(Player* player)
    {
        if (!player->IsInWorld() || !player->IsAlive())
            return;

        for (auto const& companion : CompanionSummons)
            if (!GetCompanion(player, companion[0]))
                player->CastSpell(player, companion[1], true);
    }

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            SummonMissing(player);
    }

    // The original period only fits the idle talk, a companion who has fallen or was lost with the death of the player has to come back sooner
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = COMPANION_CHECK_INTERVAL;
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // Who has fallen comes back
        SummonMissing(player);

        if (aurEff->GetTickNumber() % TICKS_BETWEEN_TALKS != 0 || player->IsInCombat())
            return;

        if (Creature* companion = GetCompanion(player, CompanionSummons[urand(0, 2)][0]))
            if (!companion->IsInCombat())
                companion->AI()->Talk(SAY_COMPANION_IDLE);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        for (auto const& companion : CompanionSummons)
        {
            player->RemoveAurasDueToSpell(companion[1]);

            std::vector<Creature*> creatures;
            for (Unit* controlled : player->m_Controlled)
                if (controlled->GetEntry() == companion[0])
                    if (Creature* creature = controlled->ToCreature())
                        creatures.push_back(creature);

            for (Creature* creature : creatures)
                creature->DespawnOrUnsummon();
        }

        // The aura has a row in spell_area for each of their quests and is taken away with any of these quests, another one can still need it
        player->m_Events.AddEventAtOffset([player]()
        {
            if (player->IsInWorld())
                player->UpdateZoneDependentAuras(player->GetZoneId());
        }, 1s);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_silverpine_front_line_master_aura::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic.Register(&spell_silverpine_front_line_master_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic.Register(&spell_silverpine_front_line_master_aura::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove.Register(&spell_silverpine_front_line_master_aura::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27547 Of No Consequence
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum CoweringTrooperMisc
{
    SAY_TROOPER_RESCUED                         = 0,

    EVENT_TROOPER_JUDGED                        = 1,
    EVENT_TROOPER_RUNS_AWAY                     = 2,

    EXECUTION_CHANCE                            = 35
};

struct npc_silverpine_cowering_trooper : public ScriptedAI
{
    npc_silverpine_cowering_trooper(Creature* creature) : ScriptedAI(creature), _rescued(false) { }

    void Reset() override
    {
        _events.Reset();
        _rescued = false;
        _rescuer.Clear();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, EMOTE_STATE_COWER);
    }

    bool GossipHello(Player* player) override
    {
        CloseGossipMenuFor(player);

        if (_rescued || player->GetQuestStatus(QUEST_OF_NO_CONSEQUENCE) != QUEST_STATUS_INCOMPLETE)
            return true;

        _rescued = true;
        _rescuer = player->GetGUID();
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        me->SetUInt32Value(UNIT_NPC_EMOTESTATE, 0);
        me->SetFacingToObject(player);
        Talk(SAY_TROOPER_RESCUED);
        DoCast(player, SPELL_OF_NO_CONSEQUENCE_CREDIT, true);
        _events.ScheduleEvent(EVENT_TROOPER_JUDGED, 3s);
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_TROOPER_JUDGED:
                {
                    Creature* judge = nullptr;
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _rescuer))
                        judge = GetCompanion(player, CompanionSummons[urand(0, 2)][0]);

                    if (judge && me->IsWithinDist(judge, 40.0f) && !judge->IsInCombat())
                    {
                        if (roll_chance_i(EXECUTION_CHANCE))
                        {
                            judge->SetFacingToObject(me);
                            judge->AI()->Talk(SAY_COMPANION_EXECUTION);
                            judge->CastSpell(me, SPELL_EXECUTE, true);
                        }
                        else
                            judge->AI()->Talk(SAY_COMPANION_COWARDS);
                    }

                    _events.ScheduleEvent(EVENT_TROOPER_RUNS_AWAY, 2s);
                    break;
                }
                case EVENT_TROOPER_RUNS_AWAY:
                    // Back to the Forsaken Front
                    me->GetMotionMaster()->MovePoint(1, me->GetNearPosition(20.0f, frand(-0.5f, 0.5f)));
                    me->DespawnOrUnsummon(5s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _rescuer;
    bool _rescued;
};

// 85584 - Execute
class spell_silverpine_execute : public SpellScript
{
    // The trooper has been counted already, his death must not count as a kill of the player
    void HandleKill(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Creature* target = GetHitCreature();
        if (target && target->IsAlive())
        {
            target->KillSelf();
            target->DespawnOrUnsummon(8s);
        }
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_silverpine_execute::HandleKill, EFFECT_0, SPELL_EFFECT_INSTAKILL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27550 Pyrewood's Fall
// ---------------------------------------------------------------------------------------------------------------------------------------------
struct TorchFire
{
    uint32 TargetEntry;
    Position Location;
};

// The same places burn for good after the quest (game objects in the phase of the burnt village)
TorchFire const TorchFires[] =
{
    { NPC_TORCH_TARGET_INN,       { -340.0f, 1560.0f, 34.8f } },
    { NPC_TORCH_TARGET_INN,       { -334.0f, 1558.0f, 43.3f } },
    { NPC_TORCH_TARGET_CHAPEL,    { -390.0f, 1510.0f, 45.7f } },
    { NPC_TORCH_TARGET_CHAPEL,    { -390.0f, 1499.0f, 49.3f } },
    { NPC_TORCH_TARGET_TOWN_HALL, { -384.0f, 1617.0f, 53.0f } },
    { NPC_TORCH_TARGET_TOWN_HALL, { -382.0f, 1609.0f, 59.7f } }
};

struct npc_silverpine_pyrewood_torch_target : public ScriptedAI
{
    npc_silverpine_pyrewood_torch_target(Creature* creature) : ScriptedAI(creature), _burnTimer(0) { }

    static constexpr uint32 BURN_TIME = 60;

    void SpellHit(WorldObject* caster, SpellInfo const* spellInfo) override
    {
        Player* player = caster->ToPlayer();
        if (!player || spellInfo->Id != SPELL_THROW_TORCH)
            return;

        player->KilledMonsterCredit(me->GetEntry(), me->GetGUID());

        if (_burnTimer)
            return;

        _burnTimer = BURN_TIME * IN_MILLISECONDS;
        for (TorchFire const& fire : TorchFires)
            if (fire.TargetEntry == me->GetEntry())
                me->SummonGameObject(urand(0, 1) ? GO_FIRE_1 : GO_FIRE_2, fire.Location, QuaternionData(), BURN_TIME);

        if (Creature* godfrey = GetCompanion(player, NPC_GODFREY))
            godfrey->AI()->Talk(SAY_GODFREY_BURNING);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_burnTimer > diff)
            _burnTimer -= diff;
        else
            _burnTimer = 0;
    }

private:
    uint32 _burnTimer;
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27575 From the Belly of the Beast, the rescued man after the quest
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum DempseyTexts
{
    SAY_DEMPSEY_WHO_ARE_YOU                     = 0,
    SAY_DEMPSEY_HELP                            = 1,
    SAY_DEMPSEY_DAMNED_MONSTER                  = 2
};

struct npc_silverpine_sean_dempsey : public SceneLeaderAI
{
    npc_silverpine_sean_dempsey(Creature* creature) : SceneLeaderAI(creature, 0) { }

    uint32 PlayStep(uint32 step, Player* player) override
    {
        Creature* godfrey = GetCompanion(player, NPC_GODFREY);
        switch (step)
        {
            case 0:
                Talk(SAY_DEMPSEY_WHO_ARE_YOU);
                return 4000;
            case 1:
                Talk(SAY_DEMPSEY_HELP);
                return 4000;
            case 2:
                if (godfrey)
                    godfrey->AI()->Talk(SAY_GODFREY_DEMPSEY_SAVED);
                return 9000;
            case 3:
                Talk(SAY_DEMPSEY_DAMNED_MONSTER);
                return 6000;
            case 4:
                if (godfrey)
                {
                    godfrey->AI()->Talk(SAY_GODFREY_DEMPSEY_COWARD);
                    godfrey->SetFacingToObject(me);
                }
                return 3000;
            case 5:
                if (godfrey)
                    godfrey->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                LieDown(me);
                return 6000;
            default:
                EndScene();
                return 0;
        }
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27594 On Her Majesty's Secret Service
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum LornaMisc
{
    SAY_LORNA_RUMORS                            = 0,
    SAY_LORNA_BETRAY                            = 1,
    SAY_LORNA_DIE                               = 2,
    EMOTE_LORNA_UNCONSCIOUS                     = 3,

    EVENT_LORNA_DIALOGUE                        = 1,
    EVENT_LORNA_HEAD_BACK                       = 2,
    EVENT_LORNA_TAKEN_AWAY                      = 3
};

struct npc_silverpine_lorna_crowley : public ScriptedAI
{
    npc_silverpine_lorna_crowley(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _step(0), _talking(false), _defeated(false) { }

    static constexpr float TALK_RANGE = 20.0f;

    void Reset() override
    {
        _events.Reset();
        _checkTimer = 1000;
        _step = 0;
        _talking = false;
        _defeated = false;
        _player.Clear();
        SetArmed(false);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_defeated)
        {
            damage = 0;
            return;
        }

        if (me->HealthBelowPctDamaged(10, damage))
        {
            damage = 0;
            Capture();
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LORNA_DIALOGUE:
                    ContinueDialogue();
                    break;
                case EVENT_LORNA_HEAD_BACK:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _player))
                        if (Creature* godfrey = GetCompanion(player, NPC_GODFREY))
                            godfrey->AI()->Talk(SAY_GODFREY_LORNA_CAPTURED);
                    _events.ScheduleEvent(EVENT_LORNA_TAKEN_AWAY, 4s);
                    break;
                case EVENT_LORNA_TAKEN_AWAY:
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }

        if (_defeated)
            return;

        if (!_talking)
        {
            if (_checkTimer <= diff)
            {
                _checkTimer = 1000;
                for (MapReference const& ref : me->GetMap()->GetPlayers())
                {
                    Player* player = ref.GetSource();
                    if (player && IsHunter(player) && player->IsAlive() && me->IsWithinDistInMap(player, TALK_RANGE))
                    {
                        _talking = true;
                        _player = player->GetGUID();
                        me->SetFacingToObject(player);
                        _events.ScheduleEvent(EVENT_LORNA_DIALOGUE, 1ms);
                        break;
                    }
                }
            }
            else
                _checkTimer -= diff;
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    static bool IsHunter(Player const* player)
    {
        return player->GetQuestStatus(QUEST_ON_HER_MAJESTYS_SECRET_SERVICE) == QUEST_STATUS_INCOMPLETE;
    }

    void SetArmed(bool armed)
    {
        if (armed)
        {
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetReactState(REACT_AGGRESSIVE);
        }
        else
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetReactState(REACT_PASSIVE);
        }
    }

    void ContinueDialogue()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _player);
        if (!player || !IsHunter(player) || !me->IsWithinDistInMap(player, 60.0f))
        {
            // Nobody is listening any more
            Reset();
            return;
        }

        Creature* godfrey = GetCompanion(player, NPC_GODFREY);
        auto godfreyTalk = [godfrey](uint8 text)
        {
            if (godfrey)
                godfrey->AI()->Talk(text);
        };

        Milliseconds delay = 0ms;
        switch (_step++)
        {
            case 0: godfreyTalk(SAY_GODFREY_LORNA_GREETING);    delay = 4s; break;
            case 1: Talk(SAY_LORNA_RUMORS);                     delay = 4s; break;
            case 2: Talk(SAY_LORNA_BETRAY);                     delay = 4s; break;
            case 3: godfreyTalk(SAY_GODFREY_LORNA_NO_KINGDOM);  delay = 4s; break;
            case 4: godfreyTalk(SAY_GODFREY_LORNA_BEASTS);      delay = 8s; break;
            case 5: godfreyTalk(SAY_GODFREY_LORNA_SURRENDER);   delay = 6s; break;
            case 6: Talk(SAY_LORNA_DIE);                        delay = 2s; break;
            default:
                SetArmed(true);
                AttackStart(player);
                return;
        }

        _events.ScheduleEvent(EVENT_LORNA_DIALOGUE, delay);
    }

    void Capture()
    {
        _defeated = true;
        _events.Reset();
        me->CombatStop(true);
        SetArmed(false);
        me->GetMotionMaster()->Clear();
        Talk(EMOTE_LORNA_UNCONSCIOUS);
        DoCastSelf(SPELL_KNOCKED_OUT_SELF, true);
        me->SetStandState(UNIT_STAND_STATE_DEAD);

        // Everybody who came for her gets the credit
        std::vector<Player*> hunters;
        for (MapReference const& ref : me->GetMap()->GetPlayers())
            if (Player* player = ref.GetSource())
                if (IsHunter(player) && me->IsWithinDistInMap(player, 60.0f))
                    hunters.push_back(player);

        for (Player* player : hunters)
        {
            // Lord Godfrey takes her, the target of the spell is his master
            if (Creature* godfrey = GetCompanion(player, NPC_GODFREY))
                godfrey->CastSpell(godfrey, SPELL_CAPTURE_LORNA_CREDIT, true);

            if (IsHunter(player))
                player->KilledMonsterCredit(NPC_LORNA_CREDIT);
        }

        _events.ScheduleEvent(EVENT_LORNA_HEAD_BACK, 3s);
    }

    EventMap _events;
    ObjectGuid _player;
    uint32 _checkTimer;
    uint32 _step;
    bool _talking;
    bool _defeated;
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// 27601 Cities in Dust
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum CitiesInDustTexts
{
    // Lady Sylvanas Windrunner
    SAY_SYLVANAS_ONWARD                         = 0,
    YELL_SYLVANAS_CITIES_IN_DUST                = 1,
    YELL_SYLVANAS_LAY_DOWN_ARMS                 = 2,
    SAY_SYLVANAS_LIKE_RATS                      = 3,
    SAY_SYLVANAS_GREYMANE_WALL                  = 4,
    YELL_SYLVANAS_YOU_HAVE_LOST                 = 5,
    SAY_SYLVANAS_THROW_AWAY_LIVES               = 6,
    SAY_SYLVANAS_CANNOT_WIN                     = 7,
    SAY_SYLVANAS_YOUR_DAUGHTER                  = 8,
    SAY_SYLVANAS_NOTHING_YET                    = 9,
    SAY_SYLVANAS_CHOICE                         = 10,
    SAY_SYLVANAS_OFFER                          = 11,
    SAY_SYLVANAS_CHOOSE_WISELY                  = 12,
    YELL_SYLVANAS_BRING_HER                     = 13,
    SAY_SYLVANAS_RELEASE_HER                    = 14,
    SAY_SYLVANAS_LEAVE                          = 15,
    SAY_SYLVANAS_LORDAERON_BELONGS              = 16,
    YELL_SYLVANAS_VICTORIOUS                    = 17,
    EMOTE_SYLVANAS_DIES                         = 18,
    SAY_SYLVANAS_ONLY_DARKNESS                  = 19,
    SAY_SYLVANAS_BRILLIANT_LIGHT                = 20,
    SAY_SYLVANAS_OUR_FUTURE                     = 21,
    SAY_SYLVANAS_NEVER_STOP                     = 22,

    // Lord Darius Crowley
    SAY_CROWLEY_NOT_OVER                        = 0,
    YELL_CROWLEY_LORNA                          = 1,
    SAY_CROWLEY_RETREAT                         = 2,
    SAY_CROWLEY_FORGIVE_ME                      = 3,

    // Packleader Ivar Bloodfang
    YELL_BLOODFANG_DIE_TRYING                   = 0,
    YELL_BLOODFANG_GODFREY                      = 1,
    YELL_BLOODFANG_BASTARD                      = 2,

    // Lord Godfrey
    SAY_GODFREY_OLD_FRIEND                      = 0,
    SAY_GODFREY_OF_COURSE                       = 1,
    SAY_GODFREY_FILTHY_ANIMAL                   = 2,
    SAY_GODFREY_GILNEAS_BELONGS                 = 3,
    YELL_GODFREY_JOIN_IN_DEATH                  = 4,
    YELL_GODFREY_FALL_BACK                      = 5,
    YELL_GODFREY_THIS_LAND                      = 6,

    // High Warlord Cromush
    YELL_CROMUSH_WHAT_HAVE_YOU_DONE             = 0,
    YELL_CROMUSH_FIX_HER                        = 1,

    // The val'kyr
    SAY_AGATHA_BOUND                            = 0,
    SAY_AGATHA_LET_IT_BE_DONE                   = 1,
    SAY_DASCHLA_DESTROY_US                      = 0,
    SAY_ARTHURA_SACRED_DUTY                     = 0
};

// Way from the Forsaken Front to the Greymane Wall along the road
Position const MarchPath[] =
{
    { -178.0f, 1277.5f, 47.0f },
    { -223.9f, 1291.5f, 43.1f },
    { -268.8f, 1307.8f, 41.7f },
    { -300.0f, 1325.0f, 37.6f },
    { -347.5f, 1329.8f, 38.1f },
    { -395.5f, 1329.9f, 38.5f },
    { -443.5f, 1330.0f, 38.5f },
    { -474.4f, 1344.1f, 38.2f },
    { -513.3f, 1372.2f, 33.4f },
    { -552.7f, 1399.7f, 27.7f },
    { -614.0f, 1436.0f, 28.5f }, // she stops here and looks at the battlefield
    { -642.0f, 1475.0f, 28.7f },
    { -673.7f, 1510.9f, 29.6f },
    { -704.0f, 1541.0f, 28.1f }
};

uint32 const MARCH_POINT_YELL_1     = 4;
uint32 const MARCH_POINT_YELL_2     = 7;
uint32 const MARCH_POINT_STOP       = 10;
uint32 const MARCH_POINT_END        = 13;

Position const CrowleyEntrance      = { -730.0f, 1556.0f, 28.3f, 5.7f };
Position const CrowleyPosition      = { -714.0f, 1550.0f, 28.0f };
Position const BloodfangPosition    = { -716.0f, 1543.0f, 28.0f };
Position const GodfreyEntrance      = { -676.0f, 1520.0f, 29.2f, 2.3f };
Position const GodfreyPosition      = { -699.0f, 1549.0f, 28.0f };
Position const LornaPosition        = { -702.0f, 1551.0f, 28.0f };
Position const WaldenPosition       = { -695.0f, 1547.0f, 28.0f };
Position const AshburyPosition      = { -697.0f, 1552.0f, 28.0f };

struct npc_silverpine_sylvanas_cities_in_dust : public SceneLeaderAI
{
    npc_silverpine_sylvanas_cities_in_dust(Creature* creature) : SceneLeaderAI(creature, SPELL_SUMMON_SYLVANAS_MARCH), _nextPoint(0), _marching(false), _waiting(false), _moveOn(false), _teleported(false) { }

    static constexpr float WAIT_RANGE = 50.0f;
    static constexpr float RESUME_RANGE = 30.0f;
    static constexpr float SCENE_RANGE = 120.0f;

    void JustAppeared() override
    {
        SceneLeaderAI::JustAppeared();

        // Whoever comes back to the battlefield does not have to walk the way again
        Player* player = GetPlayer();
        if (player && player->IsWithinDist2d(MarchPath[MARCH_POINT_END].GetPositionX(), MarchPath[MARCH_POINT_END].GetPositionY(), SCENE_RANGE))
        {
            _nextPoint = MARCH_POINT_END;
            _step = STEP_END_OF_MARCH;
            me->NearTeleportTo(MarchPath[MARCH_POINT_END - 1]);
        }

        for (uint32 spellId : { SPELL_SUMMON_CROMUSH_MARCH, SPELL_SUMMON_ARTHURA_MARCH, SPELL_SUMMON_AGATHA_MARCH, SPELL_SUMMON_DASCHLA_MARCH })
            DoCastSelf(spellId, true);

        DoCastSelf(SPELL_SONG_OF_SYLVANAS, true);
    }

    void JustSummoned(Creature* summon) override
    {
        SceneLeaderAI::JustSummoned(summon);

        switch (summon->GetEntry())
        {
            case NPC_CROMUSH_MARCH:
                summon->GetMotionMaster()->MoveFollow(me, 3.0f, float(M_PI) * 0.5f);
                break;
            case NPC_ARTHURA_MARCH:
                summon->GetMotionMaster()->MoveFollow(me, 5.0f, float(M_PI) * 0.75f);
                break;
            case NPC_AGATHA_MARCH:
                summon->GetMotionMaster()->MoveFollow(me, 5.0f, float(M_PI));
                break;
            case NPC_DASCHLA_MARCH:
                summon->GetMotionMaster()->MoveFollow(me, 5.0f, float(M_PI) * 1.25f);
                break;
            default:
                break;
        }
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE || !_marching || pointId != _nextPoint)
            return;

        ++_nextPoint;
        switch (pointId)
        {
            case MARCH_POINT_YELL_1:
                Talk(YELL_SYLVANAS_CITIES_IN_DUST);
                break;
            case MARCH_POINT_YELL_2:
                Talk(YELL_SYLVANAS_LAY_DOWN_ARMS);
                break;
            case MARCH_POINT_STOP:
                _marching = false;
                _events.ScheduleEvent(1, 1s);
                return;
            case MARCH_POINT_END:
                _marching = false;
                _events.ScheduleEvent(1, 1s);
                return;
            default:
                break;
        }

        _moveOn = true;
    }

    void UpdateAI(uint32 diff) override
    {
        SceneLeaderAI::UpdateAI(diff);

        if (_moveOn && !_ended)
        {
            _moveOn = false;
            MoveToNextPoint();
        }
    }

    bool UpdateScene(Player* player) override
    {
        float const distance = me->GetExactDist2d(player);

        if (_teleported)
        {
            // A creature is only moved to another cell at the end of the map update, the way must not start before that
            _teleported = false;
            _moveOn = true;
            return true;
        }

        bool const playerIsAhead = player->IsWithinDist2d(MarchPath[MARCH_POINT_END].GetPositionX(), MarchPath[MARCH_POINT_END].GetPositionY(), WAIT_RANGE);

        // The player went ahead to the battlefield, wherever she is on her way now
        if (playerIsAhead && _nextPoint < MARCH_POINT_END && distance > WAIT_RANGE)
        {
            _events.Reset();
            _nextPoint = MARCH_POINT_END;
            _step = STEP_END_OF_MARCH;
            _marching = true;
            _waiting = false;
            _moveOn = false;
            _teleported = true;
            me->NearTeleportTo(MarchPath[MARCH_POINT_END - 1]);
            for (ObjectGuid const& guid : _summons)
                if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                    actor->NearTeleportTo(MarchPath[MARCH_POINT_END - 1]);
            return true;
        }

        if (_marching)
        {
            // She does not run away from the player
            if (std::abs(me->GetSpeed(MOVE_RUN) - player->GetSpeed(MOVE_RUN)) > 0.5f)
                me->SetSpeed(MOVE_RUN, player->GetSpeed(MOVE_RUN));

            if (!_waiting && distance > WAIT_RANGE && !playerIsAhead)
            {
                _waiting = true;
                me->GetMotionMaster()->Clear();
                me->StopMoving();
            }
            else if (_waiting && (distance < RESUME_RANGE || playerIsAhead))
            {
                _waiting = false;
                _moveOn = true;
            }
        }

        return true;
    }

    uint32 PlayStep(uint32 step, Player* player) override
    {
        // The scene goes on when the player is there
        if (me->GetExactDist2d(player) > SCENE_RANGE)
        {
            --_step;
            return 2000;
        }

        switch (step)
        {
            // Forsaken Front
            case 0:
                Talk(SAY_SYLVANAS_ONWARD, player);
                return 4000;
            case 1:
                _marching = true;
                MoveToNextPoint();
                return 0;
            // On the way
            case 2:
                Talk(SAY_SYLVANAS_LIKE_RATS, player);
                return 8000;
            case 3:
                Talk(SAY_SYLVANAS_GREYMANE_WALL);
                return 4000;
            case 4:
                _marching = true;
                MoveToNextPoint();
                return 0;
            // Battlefield
            case STEP_END_OF_MARCH:
                if (_nextPoint == MARCH_POINT_END)
                {
                    // Summoned at the battlefield, the last yards are still to go
                    --_step;
                    _marching = true;
                    MoveToNextPoint();
                    return 0;
                }

                me->RemoveAurasDueToSpell(SPELL_SONG_OF_SYLVANAS);
                SummonActor(NPC_CROWLEY_MARCH, CrowleyEntrance, player);
                SummonActor(NPC_BLOODFANG_MARCH, CrowleyEntrance, player);
                MoveActor(NPC_CROWLEY_MARCH, CrowleyPosition);
                MoveActor(NPC_BLOODFANG_MARCH, BloodfangPosition);
                return 3000;
            case 6:
                FaceActors({ NPC_CROWLEY_MARCH, NPC_BLOODFANG_MARCH });
                if (Creature* crowley = GetActor(NPC_CROWLEY_MARCH))
                    me->SetFacingToObject(crowley);
                Talk(YELL_SYLVANAS_YOU_HAVE_LOST);
                return 6000;
            case 7:
                ActorTalk(NPC_CROWLEY_MARCH, SAY_CROWLEY_NOT_OVER);
                return 4000;
            case 8:
                Talk(SAY_SYLVANAS_THROW_AWAY_LIVES);
                return 8000;
            case 9:
                Talk(SAY_SYLVANAS_CANNOT_WIN);
                return 6000;
            case 10:
                ActorTalk(NPC_BLOODFANG_MARCH, YELL_BLOODFANG_DIE_TRYING);
                return 3000;
            case 11:
                Talk(SAY_SYLVANAS_YOUR_DAUGHTER);
                return 7000;
            case 12:
                ActorTalk(NPC_CROWLEY_MARCH, YELL_CROWLEY_LORNA);
                return 5000;
            case 13:
                Talk(SAY_SYLVANAS_NOTHING_YET);
                return 3000;
            case 14:
                Talk(SAY_SYLVANAS_CHOICE);
                return 6000;
            case 15:
                Talk(SAY_SYLVANAS_OFFER);
                return 5000;
            case 16:
                Talk(SAY_SYLVANAS_CHOOSE_WISELY);
                return 7000;
            case 17:
                Talk(YELL_SYLVANAS_BRING_HER);
                for (uint32 entry : { NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH, NPC_LORNA_MARCH })
                    SummonActor(entry, GodfreyEntrance, player);
                MoveActor(NPC_GODFREY_MARCH, GodfreyPosition);
                MoveActor(NPC_WALDEN_MARCH, WaldenPosition);
                MoveActor(NPC_ASHBURY_MARCH, AshburyPosition);
                MoveActor(NPC_LORNA_MARCH, LornaPosition);
                return 7000;
            case 18:
                FaceActors({ NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH, NPC_LORNA_MARCH }, NPC_CROWLEY_MARCH);
                ActorTalk(NPC_GODFREY_MARCH, SAY_GODFREY_OLD_FRIEND);
                return 3000;
            case 19:
                ActorTalk(NPC_BLOODFANG_MARCH, YELL_BLOODFANG_GODFREY);
                return 4000;
            case 20:
                ActorTalk(NPC_CROWLEY_MARCH, SAY_CROWLEY_RETREAT);
                return 5000;
            case 21:
                ActorTalk(NPC_BLOODFANG_MARCH, YELL_BLOODFANG_BASTARD);
                return 5000;
            case 22:
                Talk(SAY_SYLVANAS_RELEASE_HER);
                return 3000;
            case 23:
                ActorTalk(NPC_GODFREY_MARCH, SAY_GODFREY_OF_COURSE);
                MoveActor(NPC_LORNA_MARCH, { CrowleyPosition.GetPositionX() + 2.0f, CrowleyPosition.GetPositionY() + 1.0f, CrowleyPosition.GetPositionZ() });
                return 4000;
            case 24:
                Talk(SAY_SYLVANAS_LEAVE);
                return 4000;
            case 25:
                Talk(SAY_SYLVANAS_LORDAERON_BELONGS);
                return 4000;
            case 26:
                ActorTalk(NPC_CROWLEY_MARCH, SAY_CROWLEY_FORGIVE_ME);
                return 4000;
            case 27:
                for (uint32 entry : { NPC_CROWLEY_MARCH, NPC_BLOODFANG_MARCH, NPC_LORNA_MARCH })
                    MoveActor(entry, CrowleyEntrance);
                return 5000;
            case 28:
                DespawnActors({ NPC_CROWLEY_MARCH, NPC_BLOODFANG_MARCH, NPC_LORNA_MARCH });
                me->SetFacingToObject(player);
                Talk(YELL_SYLVANAS_VICTORIOUS);
                return 4000;
            case 29:
                // Betrayal
                FaceActors({ NPC_GODFREY_MARCH });
                if (Creature* godfrey = GetActor(NPC_GODFREY_MARCH))
                    godfrey->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                return 500;
            case 30:
                Talk(EMOTE_SYLVANAS_DIES);
                LieDown(me);
                return 3000;
            case 31:
                FaceActors({ NPC_CROMUSH_MARCH }, NPC_GODFREY_MARCH);
                ActorTalk(NPC_CROMUSH_MARCH, YELL_CROMUSH_WHAT_HAVE_YOU_DONE);
                return 4000;
            case 32:
                ActorTalk(NPC_GODFREY_MARCH, SAY_GODFREY_FILTHY_ANIMAL);
                return 5000;
            case 33:
                ActorTalk(NPC_GODFREY_MARCH, SAY_GODFREY_GILNEAS_BELONGS);
                return 5000;
            case 34:
                FaceActors({ NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH }, NPC_CROMUSH_MARCH);
                ActorTalk(NPC_GODFREY_MARCH, YELL_GODFREY_JOIN_IN_DEATH);
                return 2000;
            case 35:
                // The val'kyr protect the player and Cromush from the bullets
                for (uint32 entry : { NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH })
                    if (Creature* actor = GetActor(entry))
                        actor->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                if (Creature* agatha = GetActor(NPC_AGATHA_MARCH))
                    agatha->CastSpell(agatha, SPELL_VALKYR_SHIELD, true);
                return 3000;
            case 36:
                ActorTalk(NPC_GODFREY_MARCH, YELL_GODFREY_FALL_BACK);
                return 3000;
            case 37:
                ActorTalk(NPC_GODFREY_MARCH, YELL_GODFREY_THIS_LAND);
                for (uint32 entry : { NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH })
                    MoveActor(entry, GodfreyEntrance);
                return 6000;
            case 38:
                DespawnActors({ NPC_GODFREY_MARCH, NPC_WALDEN_MARCH, NPC_ASHBURY_MARCH });
                ActorTalk(NPC_CROMUSH_MARCH, YELL_CROMUSH_FIX_HER);
                return 4000;
            case 39:
                if (Creature* agatha = GetActor(NPC_AGATHA_MARCH))
                    agatha->RemoveAurasDueToSpell(SPELL_VALKYR_SHIELD);
                FaceActors({ NPC_AGATHA_MARCH, NPC_DASCHLA_MARCH, NPC_ARTHURA_MARCH });
                ActorTalk(NPC_AGATHA_MARCH, SAY_AGATHA_BOUND);
                return 5000;
            case 40:
                ActorTalk(NPC_DASCHLA_MARCH, SAY_DASCHLA_DESTROY_US);
                return 5000;
            case 41:
                ActorTalk(NPC_ARTHURA_MARCH, SAY_ARTHURA_SACRED_DUTY);
                return 6000;
            case 42:
                ActorTalk(NPC_AGATHA_MARCH, SAY_AGATHA_LET_IT_BE_DONE);
                return 3000;
            case 43:
                for (uint32 entry : { NPC_AGATHA_MARCH, NPC_DASCHLA_MARCH, NPC_ARTHURA_MARCH })
                    if (Creature* valkyr = GetActor(entry))
                        valkyr->CastSpell(valkyr, SPELL_RAISE_FORSAKEN_SYLVANAS, true);
                return 6000;
            case 44:
                // They give their lives for hers
                for (uint32 entry : { NPC_AGATHA_MARCH, NPC_DASCHLA_MARCH, NPC_ARTHURA_MARCH })
                    if (Creature* valkyr = GetActor(entry))
                    {
                        valkyr->GetMotionMaster()->Clear();
                        LieDown(valkyr);
                    }
                StandUp(me);
                return 4000;
            case 45:
                Talk(SAY_SYLVANAS_ONLY_DARKNESS);
                return 4000;
            case 46:
                Talk(SAY_SYLVANAS_BRILLIANT_LIGHT);
                return 8000;
            case 47:
                Talk(SAY_SYLVANAS_OUR_FUTURE);
                return 7000;
            case 48:
                Talk(SAY_SYLVANAS_NEVER_STOP);
                return 5000;
            case 49:
                // The quest is complete, the aura goes and the Dark Lady of the battlefield is there
                player->CastSpell(player, SPELL_CITIES_IN_DUST_CREDIT, true);
                player->RewardPlayerAndGroupAtEvent(NPC_CITIES_IN_DUST_CREDIT, player);
                return 0;
            default:
                return 0;
        }
    }

private:
    enum
    {
        STEP_END_OF_MARCH                       = 5
    };

    void MoveToNextPoint()
    {
        if (_nextPoint <= MARCH_POINT_END)
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MovePoint(_nextPoint, MarchPath[_nextPoint]);
        }
    }

    void MoveActor(uint32 entry, Position const& position) const
    {
        if (Creature* actor = GetActor(entry))
            actor->GetMotionMaster()->MovePoint(1, position);
    }

    void FaceActors(std::initializer_list<uint32> entries, uint32 targetEntry = 0) const
    {
        Creature* target = targetEntry ? GetActor(targetEntry) : me;
        if (!target)
            return;

        for (uint32 entry : entries)
            if (Creature* actor = GetActor(entry))
                actor->SetFacingToObject(target);
    }

    void DespawnActors(std::initializer_list<uint32> entries) const
    {
        for (uint32 entry : entries)
            if (Creature* actor = GetActor(entry))
                actor->DespawnOrUnsummon();
    }

    uint32 _nextPoint;
    bool _marching;
    bool _waiting;
    bool _moveOn;
    bool _teleported;
};

// 85864 - Summon Sylvanas
class spell_silverpine_summon_sylvanas_march : public AuraScript
{
    static constexpr int32 SYLVANAS_CHECK_INTERVAL = 5 * IN_MILLISECONDS;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // The effect of the spell summons her, the aura only has to stay as long as the quest needs it
        SetMaxDuration(-1);
        SetDuration(-1);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = SYLVANAS_CHECK_INTERVAL;
    }

    // She vanishes when the player dies, the aura does not
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && player->IsAlive() && !GetCompanion(player, NPC_SYLVANAS_MARCH))
            player->CastSpell(player, SPELL_SUMMON_SYLVANAS_MARCH, true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld())
            EndScenesOf(player, NPC_SYLVANAS_MARCH);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_silverpine_summon_sylvanas_march::HandleApply, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL_OR_REAPPLY_MASK);
        DoEffectCalcPeriodic.Register(&spell_silverpine_summon_sylvanas_march::CalcPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        OnEffectPeriodic.Register(&spell_silverpine_summon_sylvanas_march::HandlePeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove.Register(&spell_silverpine_summon_sylvanas_march::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddSC_silverpine_forest_forsaken_front()
{
    using namespace SilverpineForestForsakenFront;

    RegisterCreatureAI(npc_silverpine_sylvanas_rise_godfrey);
    RegisterSpellScript(spell_silverpine_summon_forsaken_front_actors);
    RegisterSpellScript(spell_silverpine_dimensional_shift);
    RegisterCreatureAI(npc_silverpine_archmage_ataeric);
    RegisterCreatureAI(npc_silverpine_daschla_ambermill);
    RegisterCreatureAI(npc_silverpine_front_line_companion);
    RegisterSpellScript(spell_silverpine_front_line_master_aura);
    RegisterSpellScript(spell_silverpine_execute);
    RegisterCreatureAI(npc_silverpine_cowering_trooper);
    RegisterCreatureAI(npc_silverpine_pyrewood_torch_target);
    RegisterCreatureAI(npc_silverpine_sean_dempsey);
    RegisterCreatureAI(npc_silverpine_lorna_crowley);
    RegisterCreatureAI(npc_silverpine_sylvanas_cities_in_dust);
    RegisterSpellScript(spell_silverpine_summon_sylvanas_march);
}
