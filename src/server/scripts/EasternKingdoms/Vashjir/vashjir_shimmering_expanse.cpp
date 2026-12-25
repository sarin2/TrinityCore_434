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
 * Quests of the Shimmering Expanse in Vashj'ir: Nespirah, Tranquil Wash, Legion's Rest and the assault on Nar'shola Terrace
 */

#include "ScriptMgr.h"
#include "CreatureAIImpl.h"
#include "CreatureTextMgr.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace Vashjir::ShimmeringExpanse
{
/*######
## Places which have to be reached
######*/

struct VisitCredit
{
    uint32 Entry;
    uint32 QuestAlliance;
    uint32 QuestHorde;
    float Range;
    bool OnSurface;
};

VisitCredit const VisitCredits[] =
{
    { 40963, 25582, 25955, 45.0f, false },  // Quel'Dormir Gardens
    { 40964, 25582, 25955, 35.0f, false },  // passage under the ruins
    { 40965, 25582, 25955, 45.0f, false },  // structures under the bridges
    { 41304, 25754, 25965, 35.0f, false },  // tunnel to the north
    { 41303, 25754, 25965, 45.0f, false },  // northwestern terrace
    { 41562, 25892,     0, 25.0f, false },  // Injured Lookout, Alliance forward post
    { 41779,     0, 25967, 25.0f, false },  // Injured Lookout, Horde forward post
    { 40645, 25898,     0, 20.0f, true  },  // Jorlan Trueblade beside the rescue balloon
    { 40921,     0, 25972, 20.0f, true  }   // Blood Guard Toldrek beside the rescue balloon
};

enum VisitCreditMisc
{
    SAY_VISIT_ARRIVAL   = 0,
    SAY_VISIT_FLARE     = 1
};

struct npc_shimmering_expanse_visit_credit : public ScriptedAI
{
    npc_shimmering_expanse_visit_credit(Creature* creature) : ScriptedAI(creature), _credit(nullptr)
    {
        for (VisitCredit const& credit : VisitCredits)
            if (credit.Entry == creature->GetEntry() && (!credit.OnSurface || creature->GetHomePosition().GetPositionZ() > -20.0f))
                _credit = &credit;

        if (!_credit)
            return;

        _scheduler.Schedule(Seconds(1), [this](TaskContext task)
        {
            CheckVisitors();
            task.Repeat();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void CheckVisitors()
    {
        std::vector<Player*> players;
        GetPlayerListInGrid(players, me, _credit->Range);
        for (Player* player : players)
        {
            for (uint32 questId : { _credit->QuestAlliance, _credit->QuestHorde })
            {
                if (!questId || player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE || player->GetReqKillOrCastCurrentCount(questId, me->GetEntry()))
                    continue;

                player->KilledMonsterCredit(me->GetEntry());
                if (sCreatureTextMgr->TextExist(me->GetEntry(), SAY_VISIT_ARRIVAL))
                    Talk(SAY_VISIT_ARRIVAL, player);
            }
        }
    }

    VisitCredit const* _credit;
    TaskScheduler _scheduler;
};

/*######
## Earthmender Duarn and the voice of Nespirah
######*/

enum Nespirah
{
    QUEST_NESPIRAH                      = 25890,
    QUEST_MAKING_CONTACT                = 25900,
    QUEST_BREAKING_THROUGH_A            = 25916,
    QUEST_BREAKING_THROUGH_H            = 25990,
    QUEST_WAKING_THE_BEAST_A            = 25922,
    QUEST_WAKING_THE_BEAST_H            = 25996,

    NPC_DUARN_NESPIRAH                  = 41531,
    NPC_VOICE_OF_NESPIRAH               = 41633,

    SPELL_FORCE_SUMMON_VOICE            = 77804,
    SPELL_FORCE_SUMMON_ERUNAK_AND_VOICE = 77945,

    GOSSIP_MENU_DUARN                   = 11525,
    GOSSIP_OPTION_OBSERVE               = 0,
    GOSSIP_OPTION_SPEAK                 = 1,

    SAY_DUARN_ARRIVAL                   = 0,
    SAY_DUARN_CALL_ELEMENTS             = 1,
    SAY_DUARN_GRANT_CLARITY             = 2,
    EMOTE_DUARN_WAITS                   = 3,
    SAY_DUARN_NO_ANSWER                 = 4,

    SAY_VOICE_FIRST                     = 0,
    SAY_VOICE_CONTACT_COUNT             = 6,
    SAY_VOICE_FREED                     = 0,
    SAY_VOICE_WARNING                   = 1,
    SAY_VOICE_FAREWELL                  = 2,
    SAY_VOICE_TO_ERUNAK                 = 3,

    SAY_ERUNAK_EXCELLENT                = 0,
    SAY_ERUNAK_BOARD                    = 1
};

struct npc_shimmering_expanse_earthmender_duarn : public ScriptedAI
{
    npc_shimmering_expanse_earthmender_duarn(Creature* creature) : ScriptedAI(creature)
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext task)
        {
            std::vector<Player*> players;
            GetPlayerListInGrid(players, me, 30.0f);
            for (Player* player : players)
            {
                if (player->GetQuestStatus(QUEST_NESPIRAH) != QUEST_STATUS_INCOMPLETE)
                    continue;

                player->AreaExploredOrEventHappens(QUEST_NESPIRAH);
                Talk(SAY_DUARN_ARRIVAL, player);
            }
            task.Repeat();
        });
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_DUARN)
            return false;

        CloseGossipMenuFor(player);
        if (gossipListId == GOSSIP_OPTION_SPEAK)
            me->CastSpell(player, SPELL_FORCE_SUMMON_ERUNAK_AND_VOICE, true);
        else if (gossipListId == GOSSIP_OPTION_OBSERVE)
        {
            if (player->GetQuestStatus(QUEST_MAKING_CONTACT) == QUEST_STATUS_INCOMPLETE)
                CallNespirah(player);
            else
                me->CastSpell(player, SPELL_FORCE_SUMMON_VOICE, true);
        }
        return true;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    // everybody who joins while Duarn speaks sees the end of it
    void CallNespirah(Player* player)
    {
        bool const running = !_observers.empty();
        _observers.insert(player->GetGUID());
        if (running)
            return;

        Talk(SAY_DUARN_CALL_ELEMENTS);
        _scheduler.Schedule(Seconds(5), [this](TaskContext /*task*/)
        {
            Talk(SAY_DUARN_GRANT_CLARITY);
        }).Schedule(Seconds(11), [this](TaskContext /*task*/)
        {
            Talk(EMOTE_DUARN_WAITS);
        }).Schedule(Seconds(16), [this](TaskContext /*task*/)
        {
            Talk(SAY_DUARN_NO_ANSWER);
            for (ObjectGuid const& guid : _observers)
                if (Player* observer = ObjectAccessor::GetPlayer(*me, guid))
                    if (observer->GetQuestStatus(QUEST_MAKING_CONTACT) == QUEST_STATUS_INCOMPLETE && observer->IsWithinDist(me, 60.0f))
                        observer->AreaExploredOrEventHappens(QUEST_MAKING_CONTACT);
            _observers.clear();
        });
    }

    TaskScheduler _scheduler;
    GuidSet _observers;
};

// The crab through which Nespirah speaks, only seen by its player
struct npc_shimmering_expanse_voice_of_nespirah : public ScriptedAI
{
    npc_shimmering_expanse_voice_of_nespirah(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        _playerGUID = summoner->GetGUID();

        if (me->GetEntry() == NPC_VOICE_OF_NESPIRAH)
        {
            Milliseconds const times[SAY_VOICE_CONTACT_COUNT] = { 1s, 4s, 8s, 14s, 20s, 27s };
            for (uint8 line = 0; line < SAY_VOICE_CONTACT_COUNT; ++line)
                Say(times[line], SAY_VOICE_FIRST + line);

            _scheduler.Schedule(Seconds(33), [this](TaskContext /*task*/)
            {
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    for (uint32 questId : { QUEST_BREAKING_THROUGH_A, QUEST_BREAKING_THROUGH_H })
                        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                            player->AreaExploredOrEventHappens(questId);
                me->DespawnOrUnsummon(Seconds(4));
            });
        }
        else
        {
            Say(1s, SAY_VOICE_FREED);
            Say(6s, SAY_VOICE_WARNING);
            Say(13s, SAY_VOICE_FAREWELL);
            Say(27s, SAY_VOICE_TO_ERUNAK);
            _scheduler.Schedule(Seconds(32), [this](TaskContext /*task*/)
            {
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                    for (uint32 questId : { QUEST_WAKING_THE_BEAST_A, QUEST_WAKING_THE_BEAST_H })
                        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE && !player->GetReqKillOrCastCurrentCount(questId, NPC_DUARN_NESPIRAH))
                            player->KilledMonsterCredit(NPC_DUARN_NESPIRAH);
                me->DespawnOrUnsummon(Seconds(10));
            });
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void Say(Milliseconds time, uint8 line)
    {
        _scheduler.Schedule(time, [this, line](TaskContext /*task*/)
        {
            Talk(line, ObjectAccessor::GetPlayer(*me, _playerGUID));
        });
    }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
};

struct npc_shimmering_expanse_erunak : public ScriptedAI
{
    npc_shimmering_expanse_erunak(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        ObjectGuid const playerGUID = summoner->GetGUID();
        _scheduler.Schedule(Seconds(20), [this, playerGUID](TaskContext /*task*/)
        {
            Talk(SAY_ERUNAK_EXCELLENT, ObjectAccessor::GetPlayer(*me, playerGUID));
        }).Schedule(Seconds(32), [this, playerGUID](TaskContext /*task*/)
        {
            Talk(SAY_ERUNAK_BOARD, ObjectAccessor::GetPlayer(*me, playerGUID));
            me->DespawnOrUnsummon(Seconds(20));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

/*######
## Quest 25907 - Slave Labor
######*/

enum SlaveLabor
{
    NPC_PEARL_MINER_CREDIT  = 41555,
    SAY_MINER_FREED         = 0
};

// 77664 - Throw Rope
class spell_shimmering_expanse_duarns_rope : public SpellScript
{
    void HandleRescue()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* miner = GetHitCreature();
        if (!player || !miner)
            return;

        player->KilledMonsterCredit(NPC_PEARL_MINER_CREDIT);
        if (miner->IsAIEnabled())
            miner->AI()->Talk(SAY_MINER_FREED, player);
        miner->DespawnOrUnsummon(Milliseconds(1900), Seconds(45));
    }

    void Register() override
    {
        AfterHit.Register(&spell_shimmering_expanse_duarns_rope::HandleRescue);
    }
};

/*######
## Quests 25909 and 25989 - Capture the Crab
######*/

enum CaptureTheCrab
{
    NPC_DEEPSEEKER_CRAB     = 41520,
    FACTION_NETTED_CRAB     = 35
};

// 77682 - Throw Net
class spell_shimmering_expanse_duarns_net : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        return target && target->GetEntry() == NPC_DEEPSEEKER_CRAB && target->IsAlive() ? SPELL_CAST_OK : SPELL_FAILED_BAD_TARGETS;
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_shimmering_expanse_duarns_net::CheckTarget);
    }
};

// 77682 - Throw Net
class spell_shimmering_expanse_duarns_net_aura : public AuraScript
{
    // the netted crab can be picked up
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->CombatStop(true);
        GetTarget()->SetFaction(FACTION_NETTED_CRAB);
        GetTarget()->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->RestoreFaction();
        GetTarget()->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_shimmering_expanse_duarns_net_aura::HandleApply, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_shimmering_expanse_duarns_net_aura::HandleRemove, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

/*######
## Quests 25922 and 25996 - Waking the Beast
######*/

enum WakingTheBeast
{
    NPC_ESCAPE_SEAHORSE_HORDE       = 41778,

    SPELL_SUMMON_ESCAPE_SEAHORSE    = 77927,

    POINT_RIDE_END                  = 1
};

// 86358 - Seahorse Riding Manual
class spell_shimmering_expanse_seahorse_manual : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (player && !player->GetVehicle())
            player->CastSpell(player, SPELL_SUMMON_ESCAPE_SEAHORSE, true);
    }

    void Register() override
    {
        OnEffectHit.Register(&spell_shimmering_expanse_seahorse_manual::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 77927 - Summon Escape Seahorse
class spell_shimmering_expanse_summon_escape_seahorse : public SpellScript
{
    // effect 0 holds the seahorse of the Horde, effect 1 the one of the Alliance
    void HandleDummy(SpellEffIndex effIndex)
    {
        Player* player = GetHitPlayer();
        if (player && (player->GetTeam() == HORDE) == (effIndex == EFFECT_0))
            player->CastSpell(player, uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_shimmering_expanse_summon_escape_seahorse::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget.Register(&spell_shimmering_expanse_summon_escape_seahorse::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// Through the membrane of Nespirah into the cave of the survivors (estimate, line of sight checked)
Position const TranquilWashPath[] =
{
    { -6549.0f, 4244.0f, -492.0f },
    { -6575.0f, 4275.0f, -495.0f },
    { -6640.0f, 4310.0f, -490.0f },
    { -6695.0f, 4380.0f, -500.0f },
    { -6680.0f, 4392.0f, -550.0f },
    { -6645.0f, 4384.0f, -551.0f },
    { -6625.0f, 4385.0f, -560.0f },
    { -6613.0f, 4382.0f, -560.0f },
    { -6613.0f, 4362.0f, -556.0f },
    { -6612.0f, 4345.0f, -551.0f },
    { -6611.0f, 4328.0f, -550.0f },
    { -6609.0f, 4314.0f, -553.0f },
    { -6605.0f, 4300.0f, -559.0f }
};

Position const LegionsRestPath[] =
{
    { -6549.0f, 4244.0f, -492.0f },
    { -6590.0f, 4250.0f, -495.0f },
    { -6650.0f, 4290.0f, -490.0f },
    { -6720.0f, 4320.0f, -490.0f },
    { -6790.0f, 4340.0f, -490.0f },
    { -6860.0f, 4330.0f, -495.0f },
    { -6895.0f, 4305.0f, -497.0f },
    { -6893.0f, 4290.0f, -490.0f },
    { -6865.0f, 4270.0f, -472.0f },
    { -6838.0f, 4255.0f, -470.0f },
    { -6826.0f, 4246.0f, -471.0f },
    { -6812.0f, 4226.0f, -470.0f },
    { -6800.0f, 4210.0f, -475.0f },
    { -6793.0f, 4202.0f, -478.0f }
};

// Carries its summoner and leaves with him, whatever happens on the way
struct SeahorseRideAI : public ScriptedAI
{
    SeahorseRideAI(Creature* creature) : ScriptedAI(creature) { }

    // neither the control by the player nor the fight with the naga below may end the ride
    void OnCharmed(bool /*isNew*/) override { }
    void AttackStart(Unit* /*victim*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player || !me->GetVehicleKit())
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);

        _scheduler.Schedule(Seconds(1), [this](TaskContext /*task*/)
        {
            if (GetRider())
                StartRide();
        }).Schedule(Seconds(2), [this](TaskContext task)
        {
            Player* rider = GetRider();
            if (!rider)
            {
                me->DespawnOrUnsummon(Seconds(1));
                return;
            }
            RideContinues(rider);
            task.Repeat(Seconds(1));
        });
    }

    // also when he is teleported, logs out or dies
    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (Player* player = passenger->ToPlayer())
            if (!apply)
                RideFinished(player);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

protected:
    virtual void StartRide() = 0;
    virtual void RideContinues(Player* /*rider*/) { }
    virtual void RideFinished(Player* /*player*/) { }

    void EndRide()
    {
        _scheduler.CancelAll();
        if (Player* rider = GetRider())
            rider->ExitVehicle();
        me->DespawnOrUnsummon(Seconds(2));
    }

    Player* GetRider() const
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        return player && player->GetVehicleBase() == me ? player : nullptr;
    }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
};

struct npc_shimmering_expanse_escape_seahorse : public SeahorseRideAI
{
    npc_shimmering_expanse_escape_seahorse(Creature* creature) : SeahorseRideAI(creature) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_RIDE_END)
            EndRide();
    }

protected:
    void StartRide() override
    {
        if (me->GetEntry() == NPC_ESCAPE_SEAHORSE_HORDE)
            me->GetMotionMaster()->MoveSmoothPath(POINT_RIDE_END, LegionsRestPath, std::size(LegionsRestPath), false, true, 16.0f);
        else
            me->GetMotionMaster()->MoveSmoothPath(POINT_RIDE_END, TranquilWashPath, std::size(TranquilWashPath), false, true, 16.0f);
    }
};

/*######
## Quest 25538 - Odor Coater
######*/

enum OdorCoater
{
    NPC_GLIMMERDEEP_DIVER   = 40646,
    NPC_ANEMONE_GUARDIAN    = 40710
};

// 76033 - Spray Anemone Chemicals
class spell_shimmering_expanse_anemone_applicator : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target == GetCaster())
            return SPELL_CAST_OK;

        if (target->GetEntry() != NPC_GLIMMERDEEP_DIVER)
            return SPELL_FAILED_BAD_TARGETS;

        // a diver who already has his guardian
        std::vector<Creature*> guardians;
        GetCreatureListWithEntryInGrid(guardians, target, NPC_ANEMONE_GUARDIAN, 40.0f);
        for (Creature* guardian : guardians)
            if (TempSummon* summon = guardian->ToTempSummon())
                if (guardian->IsAlive() && summon->GetSummonerGUID() == target->GetGUID())
                    return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void HandleCredit()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* diver = GetHitCreature();
        if (player && diver && diver->GetEntry() == NPC_GLIMMERDEEP_DIVER)
            player->KilledMonsterCredit(NPC_GLIMMERDEEP_DIVER);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_shimmering_expanse_anemone_applicator::CheckTarget);
        AfterHit.Register(&spell_shimmering_expanse_anemone_applicator::HandleCredit);
    }
};

/*######
## Quests 25749 and 25960 - Not Entirely Unprepared
######*/

enum NotEntirelyUnprepared
{
    NPC_ALLIANCE_LOOKOUT    = 41235,
    NPC_HORDE_LOOKOUT       = 41780
};

// 77313 - Restock Bolts
class spell_shimmering_expanse_crossbow_bolts : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || (target->GetEntry() != NPC_ALLIANCE_LOOKOUT && target->GetEntry() != NPC_HORDE_LOOKOUT))
            return SPELL_FAILED_BAD_TARGETS;

        return target->HasAura(GetSpellInfo()->Id, GetCaster()->GetGUID()) ? SPELL_FAILED_BAD_TARGETS : SPELL_CAST_OK;
    }

    void HandleCredit()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* lookout = GetHitCreature();
        if (player && lookout)
            player->KilledMonsterCredit(lookout->GetEntry());
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_shimmering_expanse_crossbow_bolts::CheckTarget);
        AfterHit.Register(&spell_shimmering_expanse_crossbow_bolts::HandleCredit);
    }
};

/*######
## Quest 25593 - Shelled Salvation
######*/

enum ShelledSalvation
{
    NPC_NESPIRAH_SURVIVOR   = 39729
};

// 76350 - Spiralung
class spell_shimmering_expanse_spiralung : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        return target && target->GetEntry() == NPC_NESPIRAH_SURVIVOR && !target->HasAura(GetSpellInfo()->Id) ? SPELL_CAST_OK : SPELL_FAILED_BAD_TARGETS;
    }

    void HandleRescue()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* survivor = GetHitCreature();
        if (!player || !survivor)
            return;

        player->KilledMonsterCredit(NPC_NESPIRAH_SURVIVOR);
        survivor->DespawnOrUnsummon(Seconds(5), Seconds(45));
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_shimmering_expanse_spiralung::CheckTarget);
        AfterHit.Register(&spell_shimmering_expanse_spiralung::HandleRescue);
    }
};

/*######
## Quests 25752 and 25963 - Swift Action
######*/

enum SwiftAction
{
    QUEST_SWIFT_ACTION_A            = 25752,
    QUEST_SWIFT_ACTION_H            = 25963,

    NPC_BOMBING_SEAHORSE_HORDE      = 41868,

    SPELL_BOMBING_SEAHORSE_ALLIANCE = 77322,
    SPELL_BOMBING_SEAHORSE_HORDE    = 78051,

    POINT_BOMBING_APPROACH          = 2,
    POINT_BOMBING_ROUND             = 3,

    MAX_BOMBING_ROUNDS              = 6
};

Position const ApproachAlliance[] =
{
    { -7006.8f, 5072.0f, -608.0f },
    { -7030.0f, 5010.0f, -560.0f },
    { -7050.0f, 4880.0f, -480.0f },
    { -7110.0f, 4790.0f, -400.0f },
    { -7180.0f, 4840.0f, -390.0f },
    { -7230.0f, 4900.0f, -395.0f }
};

Position const ApproachHorde[] =
{
    { -6530.9f, 4766.0f, -602.0f },
    { -6560.0f, 4740.0f, -560.0f },
    { -6620.0f, 4720.0f, -500.0f },
    { -6750.0f, 4740.0f, -430.0f },
    { -6950.0f, 4780.0f, -400.0f },
    { -7110.0f, 4790.0f, -400.0f },
    { -7180.0f, 4840.0f, -390.0f },
    { -7230.0f, 4900.0f, -395.0f }
};

// Around Nar'shola Terrace, 30 yards above the naga (estimate, line of sight checked)
Position const BombingRound[] =
{
    { -7230.0f, 4900.0f, -395.0f },
    { -7280.0f, 4925.0f, -395.0f },
    { -7340.0f, 4890.0f, -395.0f },
    { -7400.0f, 4860.0f, -395.0f },
    { -7470.0f, 4905.0f, -395.0f },
    { -7450.0f, 4965.0f, -395.0f },
    { -7380.0f, 4950.0f, -395.0f },
    { -7340.0f, 4960.0f, -395.0f },
    { -7360.0f, 5030.0f, -405.0f },
    { -7350.0f, 5090.0f, -395.0f },
    { -7410.0f, 5140.0f, -395.0f },
    { -7400.0f, 5170.0f, -400.0f },
    { -7390.0f, 5240.0f, -395.0f },
    { -7330.0f, 5262.0f, -395.0f },
    { -7270.0f, 5262.0f, -395.0f },
    { -7200.0f, 5210.0f, -395.0f },
    { -7140.0f, 5150.0f, -395.0f },
    { -7090.0f, 5130.0f, -395.0f },
    { -7085.0f, 5060.0f, -395.0f },
    { -7100.0f, 4950.0f, -395.0f },
    { -7160.0f, 4870.0f, -390.0f },
    { -7230.0f, 4900.0f, -395.0f }
};

Position const RendezvousPath[] =
{
    { -7230.0f, 4850.0f, -395.0f },
    { -7240.0f, 4800.0f, -400.0f },
    { -7295.0f, 4792.0f, -424.0f }
};

// Carries the player around the terrace while he throws his explosives, then to the rendezvous
struct npc_shimmering_expanse_bombing_seahorse : public SeahorseRideAI
{
    npc_shimmering_expanse_bombing_seahorse(Creature* creature) : SeahorseRideAI(creature), _rounds(0), _leaving(false) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_BOMBING_APPROACH:
            case POINT_BOMBING_ROUND:
                // the movement is not finished yet
                _scheduler.Schedule(Milliseconds(1), [this](TaskContext /*task*/)
                {
                    if (Player* rider = GetRider())
                        NextRound(rider);
                });
                break;
            case POINT_RIDE_END:
                EndRide();
                break;
            default:
                break;
        }
    }

protected:
    void StartRide() override
    {
        // the naga of the assault are in a phase for those who take part
        if (Player* rider = GetRider())
        {
            PhasingHandler::OnConditionChange(rider);
            PhasingHandler::InheritPhaseShift(me, rider);
            me->UpdateObjectVisibility();
        }

        if (me->GetEntry() == NPC_BOMBING_SEAHORSE_HORDE)
            me->GetMotionMaster()->MoveSmoothPath(POINT_BOMBING_APPROACH, ApproachHorde, std::size(ApproachHorde), false, true, 28.0f);
        else
            me->GetMotionMaster()->MoveSmoothPath(POINT_BOMBING_APPROACH, ApproachAlliance, std::size(ApproachAlliance), false, true, 28.0f);
    }

    void RideContinues(Player* rider) override
    {
        if (!_leaving && _rounds && !IsAssaulting(rider))
            Leave();
    }

    void RideFinished(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_BOMBING_SEAHORSE_ALLIANCE);
        player->RemoveAurasDueToSpell(SPELL_BOMBING_SEAHORSE_HORDE);
        PhasingHandler::OnConditionChange(player);
    }

private:
    static bool IsAssaulting(Player const* player)
    {
        return player->GetQuestStatus(QUEST_SWIFT_ACTION_A) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(QUEST_SWIFT_ACTION_H) == QUEST_STATUS_INCOMPLETE;
    }

    void NextRound(Player* rider)
    {
        if (_leaving)
            return;

        if (_rounds >= MAX_BOMBING_ROUNDS || !IsAssaulting(rider))
        {
            Leave();
            return;
        }

        ++_rounds;
        me->GetMotionMaster()->MoveSmoothPath(POINT_BOMBING_ROUND, BombingRound, std::size(BombingRound), false, true, 20.0f);
    }

    void Leave()
    {
        _leaving = true;
        me->GetMotionMaster()->MoveSmoothPath(POINT_RIDE_END, RendezvousPath, std::size(RendezvousPath), false, true, 28.0f);
    }

    uint8 _rounds;
    bool _leaving;
};

/*######
## Quests 25898 and 25972 - Honor and Privilege
######*/

enum HonorAndPrivilege
{
    NPC_RESCUE_BALLOON      = 41572,
    NPC_JORLAN_TRUEBLADE    = 40645,
    NPC_BLOOD_GUARD_TOLDREK = 40921
};

// 77741 - Rescue Flare
class spell_shimmering_expanse_rescue_flare : public SpellScript
{
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        player->KilledMonsterCredit(NPC_RESCUE_BALLOON);
        for (uint32 entry : { NPC_JORLAN_TRUEBLADE, NPC_BLOOD_GUARD_TOLDREK })
            if (Creature* witness = player->FindNearestCreature(entry, 60.0f))
                if (witness->IsAIEnabled())
                    witness->AI()->Talk(SAY_VISIT_FLARE, player);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_shimmering_expanse_rescue_flare::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};
}

void AddSC_vashjir_shimmering_expanse()
{
    using namespace Vashjir::ShimmeringExpanse;
    RegisterCreatureAI(npc_shimmering_expanse_visit_credit);
    RegisterCreatureAI(npc_shimmering_expanse_earthmender_duarn);
    RegisterCreatureAI(npc_shimmering_expanse_voice_of_nespirah);
    RegisterCreatureAI(npc_shimmering_expanse_erunak);
    RegisterSpellScript(spell_shimmering_expanse_duarns_rope);
    RegisterSpellScript(spell_shimmering_expanse_duarns_net);
    RegisterSpellScript(spell_shimmering_expanse_duarns_net_aura);
    RegisterSpellScript(spell_shimmering_expanse_seahorse_manual);
    RegisterSpellScript(spell_shimmering_expanse_summon_escape_seahorse);
    RegisterCreatureAI(npc_shimmering_expanse_escape_seahorse);
    RegisterSpellScript(spell_shimmering_expanse_anemone_applicator);
    RegisterSpellScript(spell_shimmering_expanse_crossbow_bolts);
    RegisterSpellScript(spell_shimmering_expanse_spiralung);
    RegisterCreatureAI(npc_shimmering_expanse_bombing_seahorse);
    RegisterSpellScript(spell_shimmering_expanse_rescue_flare);
}
