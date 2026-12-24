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
 * Quests of Gilneas after the shore broke: evacuation of Duskhaven, exodus, Blackwald, the battle for the city and Keel Harbor
 */

#include "ScriptMgr.h"
#include "CreatureAIImpl.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Transport.h"
#include "Vehicle.h"

namespace Gilneas::Chapter3
{
/*######
## Quest 14401 - Grandma's Cat
######*/

enum GrandmasCat
{
    NPC_GRANDMA_WAHL        = 36458,
    NPC_CHANCE              = 36459,

    SAY_LUCIUS_AGGRO        = 0,
    SAY_GRANDMA_ATTACK      = 0
};

Position const GrandmaAttackPos = { -2098.37f, 2352.07f, 7.16064f, 4.92618f };

struct npc_gilneas_lucius_the_cruel : public ScriptedAI
{
    npc_gilneas_lucius_the_cruel(Creature* creature) : ScriptedAI(creature), _summons(creature), _grandmaCalled(false) { }

    void Reset() override
    {
        _summons.DespawnAll();
        _grandmaCalled = false;
    }

    void JustEngagedWith(Unit* who) override
    {
        Talk(SAY_LUCIUS_AGGRO, who);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // Grandma Wahl joins the fight for her cat
        if (_grandmaCalled || !me->HealthBelowPctDamaged(60, damage))
            return;

        _grandmaCalled = true;
        if (Creature* grandma = me->SummonCreature(NPC_GRANDMA_WAHL, GrandmaAttackPos, TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS))
        {
            grandma->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
            grandma->AI()->Talk(SAY_GRANDMA_ATTACK, me);
            grandma->AI()->AttackStart(me);
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        for (ObjectGuid const& guid : _summons)
            if (Creature* grandma = ObjectAccessor::GetCreature(*me, guid))
                grandma->DespawnOrUnsummon(Seconds(8));
        if (Creature* cat = me->FindNearestCreature(NPC_CHANCE, 20.0f))
            cat->DespawnOrUnsummon(0, Seconds(me->GetRespawnDelay()));
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    SummonList _summons;
    bool _grandmaCalled;
};

/*######
## Quest 14416 - The Hungry Ettin
######*/

enum TheHungryEttin
{
    QUEST_THE_HUNGRY_ETTIN  = 14416,

    NPC_LORNA_ORCHARD       = 36457,
    NPC_MOUNTAIN_HORSE      = 36540,
    NPC_ROPED_HORSE         = 36555,
    NPC_HORSE_CREDIT        = 36560,

    ROPED_HORSE_LIFETIME    = 20 * MINUTE * IN_MILLISECONDS
};

static std::vector<Creature*> GetRopedHorses(Player* player)
{
    std::vector<Creature*> horses;
    GetCreatureListWithEntryInGrid(horses, player, NPC_ROPED_HORSE, 80.0f);
    horses.erase(std::remove_if(horses.begin(), horses.end(), [player](Creature* horse)
    {
        TempSummon* summon = horse->ToTempSummon();
        return !summon || summon->GetSummonerGUID() != player->GetGUID();
    }), horses.end());
    return horses;
}

struct npc_gilneas_mountain_horse : public ScriptedAI
{
    npc_gilneas_mountain_horse(Creature* creature) : ScriptedAI(creature) { }

    // keep this AI while a player rides the horse
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        _scheduler.CancelAll();
        if (!apply)
        {
            // the horse goes back to the stable grounds, the roped ones stay with the player
            me->DespawnOrUnsummon(Seconds(3), Seconds(30));
            return;
        }

        ObjectGuid playerGuid = passenger->GetGUID();
        _scheduler.Schedule(Seconds(1), [this, playerGuid](TaskContext task)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, playerGuid);
            if (player && player->GetVehicleBase() == me && me->FindNearestCreature(NPC_LORNA_ORCHARD, 20.0f))
            {
                HandOverHorses(player);
                return;
            }
            task.Repeat();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void HandOverHorses(Player* player)
    {
        for (Creature* horse : GetRopedHorses(player))
        {
            player->KilledMonsterCredit(NPC_HORSE_CREDIT);
            horse->DespawnOrUnsummon(Seconds(5));
        }

        player->KilledMonsterCredit(NPC_HORSE_CREDIT);
        player->ExitVehicle();
    }

    TaskScheduler _scheduler;
};

// Follows the ridden horse of its player, or the player on foot
struct npc_gilneas_roped_horse : public ScriptedAI
{
    npc_gilneas_roped_horse(Creature* creature) : ScriptedAI(creature), _angle(frand(0.7f, 1.3f) * float(M_PI)), _distance(frand(3.0f, 7.0f)) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        _playerGUID = summoner->GetGUID();
        _scheduler.Schedule(Milliseconds(100), [this](TaskContext task)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || player->GetQuestStatus(QUEST_THE_HUNGRY_ETTIN) != QUEST_STATUS_INCOMPLETE)
            {
                me->DespawnOrUnsummon(Seconds(5));
                return;
            }

            Unit* leader = player->GetVehicleBase() ? player->GetVehicleBase() : player;
            if (me->GetDistance(leader) > 40.0f)
            {
                me->NearTeleportTo(leader->GetNearPosition(_distance, _angle));
                _leaderGUID.Clear();
            }

            if (_leaderGUID != leader->GetGUID())
            {
                _leaderGUID = leader->GetGUID();
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MoveFollow(leader, _distance, _angle, false, true);
            }
            task.Repeat(Seconds(1));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
    ObjectGuid _leaderGUID;
    float _angle;
    float _distance;
};

// 68903 - Round Up Horse
class spell_gilneas_round_up_horse : public SpellScript
{
    // a horse which nobody rides; without a proper target the nearest one is taken
    Creature* FindWildHorse() const
    {
        // the spell is cast by the charmer of the horse, which is the player
        Unit* rider = GetCaster()->GetVehicleBase() ? GetCaster()->GetVehicleBase() : GetCaster();
        auto isWild = [rider](Creature* horse)
        {
            return horse && horse != rider && horse->GetEntry() == NPC_MOUNTAIN_HORSE && horse->IsAlive()
                && (!horse->GetVehicleKit() || !horse->GetVehicleKit()->GetPassenger(0));
        };

        if (Unit* target = GetExplTargetUnit())
            if (isWild(target->ToCreature()))
                return target->ToCreature();

        std::vector<Creature*> horses;
        GetCreatureListWithEntryInGrid(horses, rider, NPC_MOUNTAIN_HORSE, 20.0f);
        Creature* nearest = nullptr;
        for (Creature* horse : horses)
            if (isWild(horse) && rider->CanSeeOrDetect(horse) && (!nearest || rider->GetDistance(horse) < rider->GetDistance(nearest)))
                nearest = horse;
        return nearest;
    }

    SpellCastResult CheckTarget()
    {
        return FindWildHorse() ? SPELL_CAST_OK : SPELL_FAILED_BAD_TARGETS;
    }

    // the summon spell would tie the roped horse to the ridden one, it has to follow the player
    void PreventSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void HandleRope(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* wildHorse = FindWildHorse();
        if (!player || !player->GetVehicleBase() || !wildHorse)
            return;

        Position const pos = wildHorse->GetPosition();
        wildHorse->DespawnOrUnsummon(0, Seconds(30));
        player->SummonCreature(NPC_ROPED_HORSE, pos, TEMPSUMMON_TIMED_DESPAWN, ROPED_HORSE_LIFETIME);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_gilneas_round_up_horse::CheckTarget);
        OnEffectLaunchTarget.Register(&spell_gilneas_round_up_horse::PreventSummon, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget.Register(&spell_gilneas_round_up_horse::HandleRope, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};
/*######
## Quest 24438 - Exodus
######*/

enum Exodus
{
    QUEST_EXODUS                = 24438,

    NPC_CARRIAGE_HARNESS        = 43336,
    NPC_CARRIAGE                = 43337,
    NPC_CARRIAGE_HORSE          = 43338,

    VEHICLE_CARRIAGE_HARNESS    = 970,
    VEHICLE_CARRIAGE            = 959,

    SEAT_HORSE_LEFT             = 0,
    SEAT_HORSE_RIGHT            = 1,
    SEAT_CARRIAGE               = 2,
    SEAT_TRAVELLER              = 1,

    POINT_CRASH_SITE            = 1
};

// From the manor over the bridge at the King's Gate down to the crash site
Position const CarriagePath[] =
{
    { -1686.9f, 2497.1f, 96.4f }, { -1696.8f, 2475.2f, 88.5f }, { -1706.7f, 2453.3f, 81.9f }, { -1704.4f, 2429.5f, 74.6f },
    { -1709.7f, 2406.9f, 65.7f }, { -1727.0f, 2390.3f, 60.7f }, { -1738.5f, 2369.5f, 61.9f }, { -1748.8f, 2347.8f, 66.8f },
    { -1753.9f, 2324.6f, 71.1f }, { -1761.3f, 2301.8f, 76.1f }, { -1777.8f, 2284.3f, 80.7f }, { -1791.5f, 2264.7f, 84.9f },
    { -1807.4f, 2246.7f, 88.9f }, { -1832.3f, 2220.8f, 89.3f }, { -1857.9f, 2195.5f, 89.3f }, { -1863.9f, 2160.0f, 89.3f },
    { -1867.7f, 2124.2f, 89.3f }, { -1871.5f, 2088.4f, 89.3f }, { -1875.9f, 2044.3f, 89.3f }, { -1878.9f, 1996.4f, 89.3f },
    { -1889.0f, 1950.0f, 89.2f }, { -1908.0f, 1915.0f, 89.3f }, { -1944.9f, 1908.0f, 89.3f }, { -1980.9f, 1906.8f, 89.3f },
    { -2016.8f, 1905.6f, 87.5f }, { -2040.8f, 1904.7f, 81.2f }, { -2064.4f, 1900.4f, 71.5f }, { -2082.3f, 1885.3f, 59.4f },
    { -2090.0f, 1866.0f, 46.3f }, { -2109.1f, 1853.3f, 39.2f }, { -2125.3f, 1841.3f, 30.6f }, { -2144.5f, 1826.9f, 21.8f },
    { -2165.8f, 1816.5f, 15.1f }, { -2189.3f, 1812.1f, 12.5f }, { -2212.0f, 1813.5f, 12.0f }
};

// The waiting carriage: gives every traveller a carriage of his own
struct npc_gilneas_waiting_carriage : public ScriptedAI
{
    npc_gilneas_waiting_carriage(Creature* creature) : ScriptedAI(creature) { }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        result = true;
        Player* player = clicker->ToPlayer();
        if (!player || player->GetVehicle() || player->GetQuestStatus(QUEST_EXODUS) != QUEST_STATUS_COMPLETE)
            return;

        player->SummonCreature(NPC_CARRIAGE_HARNESS, CarriagePath[0], TEMPSUMMON_TIMED_DESPAWN, 3 * MINUTE * IN_MILLISECONDS, VEHICLE_CARRIAGE_HARNESS);
    }
};

struct npc_gilneas_carriage_harness : public ScriptedAI
{
    npc_gilneas_carriage_harness(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void OnCharmed(bool /*isNew*/) override { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        Vehicle* harness = me->GetVehicleKit();
        if (!player || !harness)
        {
            me->DespawnOrUnsummon();
            return;
        }

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
        _playerGUID = player->GetGUID();
        for (int8 seat : { SEAT_HORSE_LEFT, SEAT_HORSE_RIGHT })
            if (Creature* horse = me->SummonCreature(NPC_CARRIAGE_HORSE, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 3 * MINUTE * IN_MILLISECONDS))
                horse->EnterVehicle(me, seat);

        if (Creature* carriage = me->SummonCreature(NPC_CARRIAGE, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 3 * MINUTE * IN_MILLISECONDS, VEHICLE_CARRIAGE))
        {
            carriage->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_NON_ATTACKABLE);
            carriage->EnterVehicle(me, SEAT_CARRIAGE);
            player->EnterVehicle(carriage, SEAT_TRAVELLER);
            _carriageGUID = carriage->GetGUID();
        }

        _scheduler.Schedule(Seconds(2), [this](TaskContext /*task*/)
        {
            me->GetMotionMaster()->MoveSmoothPath(POINT_CRASH_SITE, CarriagePath, std::size(CarriagePath), false, false, 18.0f);
        }).Schedule(Seconds(3), [this](TaskContext task)
        {
            // nobody aboard any more: jumped off, logged out or died
            Player* traveller = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!traveller || !traveller->GetVehicleBase() || traveller->GetVehicleBase()->GetGUID() != _carriageGUID)
            {
                Finish(Seconds(2));
                return;
            }
            task.Repeat(Seconds(1));
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != POINT_CRASH_SITE)
            return;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            player->ExitVehicle();
        Finish(Seconds(4));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _summons.DespawnAll();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    // horses and carriage leave together with the harness
    void Finish(Milliseconds delay)
    {
        _scheduler.CancelAll();
        for (ObjectGuid const& guid : _summons)
            if (Creature* part = ObjectAccessor::GetCreature(*me, guid))
                part->DespawnOrUnsummon(delay);
        me->DespawnOrUnsummon(delay);
    }

    TaskScheduler _scheduler;
    SummonList _summons;
    ObjectGuid _playerGUID;
    ObjectGuid _carriageGUID;
};

/*######
## Quest 24468 - Stranded at the Marsh
######*/

enum StrandedAtTheMarsh
{
    QUEST_STRANDED_AT_THE_MARSH = 24468,
    NPC_CRASH_SURVIVOR_CREDIT   = 37078
};

Position const CrashSiteGatherPos = { -2213.0f, 1816.0f, 12.0f };

struct npc_gilneas_crash_survivor : public ScriptedAI
{
    npc_gilneas_crash_survivor(Creature* creature) : ScriptedAI(creature), _rescued(false) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();
        _rescued = false;
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        result = true;
        Player* player = clicker->ToPlayer();
        if (!player || _rescued || player->GetQuestStatus(QUEST_STRANDED_AT_THE_MARSH) != QUEST_STATUS_INCOMPLETE)
            return;

        _rescued = true;
        player->KilledMonsterCredit(NPC_CRASH_SURVIVOR_CREDIT);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->HandleEmoteCommand(EMOTE_ONESHOT_CHEER);
        me->GetMotionMaster()->MovePoint(0, CrashSiteGatherPos);
        me->DespawnOrUnsummon(Seconds(8), Seconds(30));
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool _rescued;
};

/*######
## Quest 24616 - Losing Your Tail
######*/

enum LosingYourTail
{
    QUEST_LOSING_YOUR_TAIL      = 24616,

    NPC_DARK_SCOUT              = 37953,

    SPELL_FREEZING_TRAP_EFFECT  = 70794, // freezes the player and calls the scout
    SPELL_AIMED_SHOT            = 70796,

    SAY_SCOUT_TRAPPED           = 0,

    FACTION_FORSAKEN_SCOUT      = 2213
};

static Creature* GetDarkScout(Player* player)
{
    std::vector<Creature*> scouts;
    GetCreatureListWithEntryInGrid(scouts, player, NPC_DARK_SCOUT, 60.0f);
    for (Creature* scout : scouts)
        if (TempSummon* summon = scout->ToTempSummon())
            if (scout->IsAlive() && summon->GetSummonerGUID() == player->GetGUID())
                return scout;
    return nullptr;
}

// Invisible trap on the road north of the mill
struct npc_gilneas_dark_scout_trap : public ScriptedAI
{
    npc_gilneas_dark_scout_trap(Creature* creature) : ScriptedAI(creature)
    {
        _scheduler.Schedule(Seconds(1), [this](TaskContext task)
        {
            std::vector<Player*> players;
            GetPlayerListInGrid(players, me, 15.0f);
            for (Player* player : players)
                if (player->IsAlive() && !player->IsGameMaster() && me->IsInPhase(player)
                    && player->GetQuestStatus(QUEST_LOSING_YOUR_TAIL) == QUEST_STATUS_INCOMPLETE
                    && !player->HasAura(SPELL_FREEZING_TRAP_EFFECT) && !GetDarkScout(player))
                {
                    player->Dismount();
                    me->CastSpell(player, SPELL_FREEZING_TRAP_EFFECT, true);
                }
            task.Repeat();
        });
    }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

struct npc_gilneas_dark_scout : public ScriptedAI
{
    npc_gilneas_dark_scout(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFaction(FACTION_FORSAKEN_SCOUT);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        me->SetFacingToObject(summoner);
        Talk(SAY_SCOUT_TRAPPED, summoner);

        _scheduler.Schedule(Seconds(3), [this](TaskContext /*task*/)
        {
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                me->CastSpell(player, SPELL_AIMED_SHOT);
        }).Schedule(Seconds(1), [this](TaskContext task)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || !player->IsAlive() || !me->IsWithinDist(player, 80.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }

            // free again, by the talisman or because the trap ran out
            if (!player->HasAura(SPELL_FREEZING_TRAP_EFFECT) && me->HasReactState(REACT_PASSIVE))
            {
                me->InterruptNonMeleeSpells(false);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                me->SetReactState(REACT_AGGRESSIVE);
                AttackStart(player);
            }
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
    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
};

// 70794 - Freezing Trap Effect
// The talisman may not be used against a freeze effect, so the trap roots the player instead of stunning him
class spell_gilneas_dark_scout_freezing_trap : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PreventDefaultAction();
        GetTarget()->SetControlled(true, UNIT_STATE_ROOT);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PreventDefaultAction();
        GetTarget()->SetControlled(false, UNIT_STATE_ROOT);
    }

    void Register() override
    {
        OnEffectApply.Register(&spell_gilneas_dark_scout_freezing_trap::HandleApply, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove.Register(&spell_gilneas_dark_scout_freezing_trap::HandleRemove, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

// 70797 - Belysra's Talisman
class spell_gilneas_belysras_talisman : public SpellScript
{
    SpellCastResult CheckTrapped()
    {
        return GetCaster()->HasAura(SPELL_FREEZING_TRAP_EFFECT) ? SPELL_CAST_OK : SPELL_FAILED_NOT_HERE;
    }

    void HandleFree()
    {
        GetCaster()->RemoveAurasDueToSpell(SPELL_FREEZING_TRAP_EFFECT);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_gilneas_belysras_talisman::CheckTrapped);
        AfterCast.Register(&spell_gilneas_belysras_talisman::HandleFree);
    }
};

/*######
## Quest 24646 - Take Back What's Ours
######*/

enum TakeBackWhatsOurs
{
    QUEST_TAKE_BACK_WHATS_OURS  = 24646,

    NPC_VETERAN_DARK_RANGER     = 38022,
    NPC_TOBIAS_AT_THE_CABIN     = 38029,
    NPC_TRACKER                 = 37197,

    SAY_TOBIAS_ATTACK           = 0,

    TRACKER_COUNT               = 5,
    TRACKER_LIFETIME            = 90 * IN_MILLISECONDS
};

Position const TrackerStartPos = { -2146.1f, 1583.4f, -48.8f, 1.2f };

// 71061 - Horn of Tal'doren
class spell_gilneas_horn_of_taldoren : public SpellScript
{
    SpellCastResult CheckPlace()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_TAKE_BACK_WHATS_OURS) != QUEST_STATUS_INCOMPLETE)
            return SPELL_FAILED_DONT_REPORT;

        return player->FindNearestCreature(NPC_VETERAN_DARK_RANGER, 80.0f) ? SPELL_CAST_OK : SPELL_FAILED_NOT_HERE;
    }

    // Tobias and his trackers engage the Dark Rangers, the way to the cabin gets free
    void HandleCall()
    {
        Unit* player = GetCaster();
        if (Creature* tobias = player->FindNearestCreature(NPC_TOBIAS_AT_THE_CABIN, 100.0f))
            tobias->AI()->Talk(SAY_TOBIAS_ATTACK, player);

        std::vector<Creature*> rangers;
        GetCreatureListWithEntryInGrid(rangers, player, NPC_VETERAN_DARK_RANGER, 100.0f);
        rangers.erase(std::remove_if(rangers.begin(), rangers.end(), [](Creature* ranger) { return !ranger->IsAlive(); }), rangers.end());
        if (rangers.empty())
            return;

        for (uint32 i = 0; i < TRACKER_COUNT; ++i)
        {
            Position pos = TrackerStartPos;
            pos.m_positionX += frand(-5.0f, 5.0f);
            pos.m_positionY += frand(-3.0f, 3.0f);
            if (Creature* tracker = player->SummonCreature(NPC_TRACKER, pos, TEMPSUMMON_TIMED_DESPAWN, TRACKER_LIFETIME))
            {
                Creature* ranger = rangers[i % rangers.size()];
                tracker->AI()->AttackStart(ranger);
                ranger->AI()->AttackStart(tracker);
            }
        }
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_gilneas_horn_of_taldoren::CheckPlace);
        AfterCast.Register(&spell_gilneas_horn_of_taldoren::HandleCall);
    }
};

/*######
## Rides which run on their own
######*/

enum ScriptedRide
{
    POINT_RIDE_END              = 1,
    RIDE_LIFETIME               = 3 * MINUTE * IN_MILLISECONDS
};

// Carries the summoner along a path and leaves with him, whatever happens on the way
struct ScriptedRideAI : public ScriptedAI
{
    ScriptedRideAI(Creature* creature, Position const* path, size_t count, float speed, bool fly) : ScriptedAI(creature),
        _path(path), _count(count), _speed(speed), _fly(fly) { }

    void OnCharmed(bool /*isNew*/) override { }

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
        if (_fly)
        {
            me->SetCanFly(true);
            me->SetDisableGravity(true);
        }
        player->EnterVehicle(me, 0);

        _scheduler.Schedule(Seconds(1), [this](TaskContext /*task*/)
        {
            StartRide();
        }).Schedule(Seconds(2), [this](TaskContext task)
        {
            // jumped off, logged out or died
            Player* rider = GetRider();
            if (!rider)
            {
                me->DespawnOrUnsummon(Seconds(1));
                return;
            }
            task.Repeat(Seconds(1));
        });
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != POINT_RIDE_END)
            return;

        _scheduler.CancelAll();
        if (Player* rider = GetRider())
        {
            rider->ExitVehicle();
            RideFinished(rider);
        }
        me->DespawnOrUnsummon(Seconds(2));
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

protected:
    virtual void RideFinished(Player* /*rider*/) { }

    virtual void StartRide()
    {
        me->GetMotionMaster()->MoveSmoothPath(POINT_RIDE_END, _path, _count, false, _fly, _speed);
    }

    Player* GetRider() const
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        return player && player->GetVehicleBase() == me ? player : nullptr;
    }

    TaskScheduler _scheduler;
    ObjectGuid _playerGUID;
    Position const* _path;
    size_t _count;
    float _speed;
    bool _fly;
};

/*######
## Quest 24677 - Flank the Forsaken
######*/

enum FlankTheForsaken
{
    QUEST_FLANK_THE_FORSAKEN    = 24677,
    NPC_STOUT_MOUNTAIN_HORSE    = 38765,
    GOSSIP_MENU_LORD_HEWELL     = 11079,
    VEHICLE_STOUT_HORSE         = 143
};

// From Tempest's Reach down to the livery outpost of Emberstone
Position const LiveryPath[] =
{
    { -2041.0f, 970.0f, 70.1f },
    { -2040.0f, 960.0f, 70.2f },
    { -2028.0f, 936.0f, 66.3f },
    { -2004.0f, 948.0f, 66.2f },
    { -1980.0f, 960.0f, 69.4f },
    { -1956.0f, 948.0f, 72.9f },
    { -1932.0f, 948.0f, 74.4f },
    { -1908.0f, 972.0f, 76.2f },
    { -1884.0f, 996.0f, 73.5f },
    { -1872.0f, 1020.0f, 66.8f },
    { -1860.0f, 1044.0f, 60.5f },
    { -1836.0f, 1056.0f, 53.2f },
    { -1812.0f, 1056.0f, 46.1f },
    { -1788.0f, 1056.0f, 44.9f },
    { -1764.0f, 1056.0f, 43.1f },
    { -1740.0f, 1056.0f, 41.1f },
    { -1716.0f, 1068.0f, 38.4f },
    { -1692.0f, 1068.0f, 38.0f },
    { -1668.0f, 1068.0f, 34.0f },
    { -1644.0f, 1080.0f, 32.9f },
    { -1620.0f, 1092.0f, 31.6f },
    { -1596.0f, 1116.0f, 30.1f },
    { -1572.0f, 1116.0f, 30.5f },
    { -1548.0f, 1116.0f, 30.4f },
    { -1524.0f, 1104.0f, 29.7f },
    { -1500.0f, 1104.0f, 29.3f },
    { -1476.0f, 1104.0f, 28.9f },
    { -1452.0f, 1116.0f, 28.4f },
    { -1428.0f, 1116.0f, 29.4f },
    { -1404.0f, 1128.0f, 30.5f },
    { -1380.0f, 1128.0f, 30.9f },
    { -1368.0f, 1152.0f, 31.1f },
    { -1368.0f, 1176.0f, 32.0f },
    { -1368.0f, 1200.0f, 35.6f },
    { -1369.0f, 1204.0f, 35.6f }
};

struct npc_gilneas_lord_hewell : public ScriptedAI
{
    npc_gilneas_lord_hewell(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_LORD_HEWELL)
            return false;

        CloseGossipMenuFor(player);
        if (!player->GetVehicle() && player->GetQuestStatus(QUEST_FLANK_THE_FORSAKEN) == QUEST_STATUS_COMPLETE)
        {
            player->Dismount();
            player->SummonCreature(NPC_STOUT_MOUNTAIN_HORSE, LiveryPath[0], TEMPSUMMON_TIMED_DESPAWN, RIDE_LIFETIME, VEHICLE_STOUT_HORSE);
        }
        return true;
    }
};

struct npc_gilneas_stout_mountain_horse : public ScriptedRideAI
{
    npc_gilneas_stout_mountain_horse(Creature* creature) : ScriptedRideAI(creature, LiveryPath, std::size(LiveryPath), 18.0f, false) { }
};

/*######
## Quest 24575 - Liberation Day
######*/

enum LiberationDay
{
    QUEST_LIBERATION_DAY        = 24575,
    NPC_ENSLAVED_VILLAGER       = 37694,
    VILLAGER_LINES              = 3
};

struct go_gilneas_ball_and_chain : public GameObjectAI
{
    go_gilneas_ball_and_chain(GameObject* go) : GameObjectAI(go) { }

    // the credit comes from the object itself
    bool GossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_LIBERATION_DAY) != QUEST_STATUS_INCOMPLETE)
            return true;

        if (Creature* villager = me->FindNearestCreature(NPC_ENSLAVED_VILLAGER, 5.0f))
        {
            villager->SetFacingToObject(player);
            villager->AI()->Talk(urand(0, VILLAGER_LINES - 1), player);
            villager->GetMotionMaster()->MovePoint(0, villager->GetNearPosition(20.0f, frand(-1.5f, 1.5f)));
            villager->DespawnOrUnsummon(Seconds(5), Seconds(45));
        }
        me->DespawnOrUnsummon(Milliseconds(500), Seconds(45));
        return false;
    }
};

/*######
## Quest 24904 - The Battle for Gilneas City
######*/

enum BattleForGilneasCity
{
    QUEST_BATTLE_FOR_GILNEAS        = 24904,
    NPC_BATTLE_CREDIT               = 38854,

    GOSSIP_MENU_KRENNAN_BATTLE      = 11061,
    SPAWN_ID_LIAM                   = 256670,

    NPC_GILNEAN_MILITIA             = 38221,
    NPC_BATTLE_CROWLEY              = 38415,
    NPC_BATTLE_GOREROT              = 38331,
    NPC_BATTLE_ABOMINATION          = 38420,
    NPC_BATTLE_INFANTRY             = 38192,
    NPC_BATTLE_CROSSBOWMAN          = 38210,
    NPC_BATTLE_SYLVANAS             = 38469,
    NPC_BATTLE_GREYMANE             = 38470,
    NPC_BATTLE_LIAM_LAST_STAND      = 38474,

    SAY_KRENNAN_JOIN                = 0,
    SAY_LIAM_SPEECH_FIRST           = 0,
    SAY_LIAM_SPEECH_LAST            = 6,
    SAY_LIAM_ATTACK                 = 7,
    SAY_LIAM_PUSH                   = 8,
    SAY_LIAM_ABOMINATIONS           = 9,
    SAY_LIAM_CANNONS                = 10,
    SAY_LIAM_PRESS_ON               = 11,
    SAY_GOREROT                     = 0,
    SAY_CROWLEY_CATAPULTS           = 0,
    SAY_CROWLEY_JOIN_FATHER         = 1,
    SAY_SYLVANAS_ENOUGH             = 0,
    SAY_SYLVANAS_LEADER             = 1,
    SAY_GREYMANE_BLOCK              = 0,
    SAY_GREYMANE_SYLVANAS           = 1,
    SAY_GREYMANE_LIAM               = 2,
    SAY_LIAM_FATHER                 = 0,
    SAY_NOTHING                     = 255,

    MILITIA_ESCORT_COUNT            = 6,
    ABOMINATION_GOAL                = 6,
    ABOMINATION_CALLS               = 3,

    POINT_BATTLE                    = 1,
    POINT_GOREROT_DOWN              = 2,

    BATTLE_LONELY_LIMIT             = 60,   // seconds without any player near Liam
    BATTLE_MARCH_LIMIT              = 45,   // after this time Liam does not let himself be held up any more
    BATTLE_ABOMINATION_LIMIT        = 120,
    BATTLE_GOREROT_LIMIT            = 240
};

enum BattleStage
{
    BATTLE_IDLE,
    BATTLE_SPEECH,
    BATTLE_MARCH,
    BATTLE_HOLD,
    BATTLE_ABOMINATIONS,
    BATTLE_GOREROT,
    BATTLE_FINALE
};

struct BattlePoint
{
    Position Pos;
    uint8 SayOnStart;       // said when he sets out for the point
    BattleStage Stage;      // what happens there
    uint32 HoldTime;        // longest fight at the point in seconds
};

BattlePoint const BattlePoints[] =
{
    { { -1430.0f, 1345.0f, 35.5f }, SAY_LIAM_ATTACK,       BATTLE_HOLD,         30 },
    { { -1500.0f, 1385.0f, 35.6f }, SAY_LIAM_PUSH,         BATTLE_HOLD,         30 },
    { { -1560.0f, 1345.0f, 35.6f }, SAY_NOTHING,           BATTLE_HOLD,         25 },
    { { -1603.7f, 1308.1f, 18.3f }, SAY_LIAM_ABOMINATIONS, BATTLE_HOLD,          5 },
    { { -1636.0f, 1274.0f, 20.3f }, SAY_LIAM_CANNONS,      BATTLE_ABOMINATIONS, BATTLE_ABOMINATION_LIMIT },
    { { -1700.0f, 1310.0f, 19.8f }, SAY_LIAM_PRESS_ON,     BATTLE_HOLD,         15 },
    { { -1750.0f, 1340.0f, 19.9f }, SAY_LIAM_PUSH,         BATTLE_HOLD,         20 },
    { { -1722.0f, 1398.0f, 21.7f }, SAY_NOTHING,           BATTLE_GOREROT,      BATTLE_GOREROT_LIMIT },
    { { -1790.0f, 1440.0f, 20.1f }, SAY_NOTHING,           BATTLE_HOLD,         15 },
    { { -1800.0f, 1500.0f, 19.8f }, SAY_LIAM_PUSH,         BATTLE_HOLD,         15 },
    { { -1785.0f, 1590.0f, 20.5f }, SAY_NOTHING,           BATTLE_HOLD,         15 },
    { { -1720.0f, 1640.0f, 20.5f }, SAY_NOTHING,           BATTLE_HOLD,         10 },
    { { -1645.0f, 1628.0f, 21.1f }, SAY_NOTHING,           BATTLE_FINALE,        0 }
};

Position const GorerotDownPos  = { -1702.0f, 1416.0f, 21.7f, 3.9f };
Position const SylvanasFinalePos = { -1678.25f, 1612.0f, 20.5f, 2.4f };
Position const GreymaneStartPos  = { -1720.0f, 1640.0f, 20.5f, 5.8f };
Position const GreymaneFinalePos = { -1692.0f, 1623.0f, 20.5f, 5.6f };
Position const LiamFallPos       = { -1688.0f, 1619.5f, 20.5f, 5.6f };

// Defenders who take part in the scripted battle: they do not fall, and they are of real use against the Forsaken
struct BattleAllyAI : public ScriptedAI
{
    BattleAllyAI(Creature* creature) : ScriptedAI(creature), _inBattle(false) { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_inBattle && int64(me->GetHealth()) - int64(damage) < int64(me->CountPctFromMaxHealth(20)))
            damage = 0;
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (!_inBattle)
            return;

        switch (victim->GetEntry())
        {
            case NPC_BATTLE_INFANTRY:
            case NPC_BATTLE_CROSSBOWMAN:
                damage = std::max<uint32>(damage, victim->CountPctFromMaxHealth(25));
                break;
            case NPC_BATTLE_ABOMINATION:
                damage = std::max<uint32>(damage, victim->CountPctFromMaxHealth(8));
                break;
            case NPC_BATTLE_GOREROT:
                damage = std::max<uint32>(damage, CalculatePct(victim->GetMaxHealth(), 0.5f));
                break;
            default:
                break;
        }
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_inBattle)
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        // no way back home in the middle of the battle
        me->CombatStop(true);
        me->SetHealth(me->GetMaxHealth());
        me->GetMotionMaster()->Clear();
        ResumeMovement();
    }

    void UpdateAI(uint32 diff) override
    {
        // creatures do not fight far away from their home, so the home moves on with the battle
        if (_inBattle)
            me->SetHomePosition(me->GetPosition());

        _scheduler.Update(diff);
        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

protected:
    virtual void ResumeMovement() { }

    TaskScheduler _scheduler;
    bool _inBattle;
};

struct npc_gilneas_battle_militia : public BattleAllyAI
{
    npc_gilneas_battle_militia(Creature* creature) : BattleAllyAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetEntry() == me->GetEntry() || summoner->GetTypeId() != TYPEID_UNIT)
            return;

        _inBattle = true;
        _leaderGUID = summoner->GetGUID();
        ResumeMovement();
    }

protected:
    void ResumeMovement() override
    {
        if (Creature* leader = ObjectAccessor::GetCreature(*me, _leaderGUID))
            me->GetMotionMaster()->MoveFollow(leader, 3.0f, frand(float(M_PI) * 0.6f, float(M_PI) * 1.4f));
    }

private:
    ObjectGuid _leaderGUID;
};

struct npc_gilneas_battle_liam : public BattleAllyAI
{
    npc_gilneas_battle_liam(Creature* creature) : BattleAllyAI(creature), _summons(creature), _stage(BATTLE_IDLE), _point(0), _stageTime(0), _lonelyTime(0), _abominationsFallen(0) { }

    void JustAppeared() override
    {
        BattleAllyAI::JustAppeared();
        SetIdle();
    }

    void Join(Player* player)
    {
        if (!me->IsAlive() || !me->IsVisible())
            return;

        _fighters.insert(player->GetGUID());
        if (_stage == BATTLE_IDLE)
            StartBattle();
        else if (!player->IsWithinDist(me, 60.0f) && _stage != BATTLE_FINALE)
            player->NearTeleportTo(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 0.5f, me->GetOrientation());
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    void JustDied(Unit* killer) override
    {
        BattleAllyAI::JustDied(killer);
        _scheduler.CancelAll();
        _summons.DespawnAll();
    }

protected:
    void ResumeMovement() override
    {
        if (_stage == BATTLE_MARCH || _stage == BATTLE_FINALE)
            me->GetMotionMaster()->MovePoint(POINT_BATTLE, BattlePoints[_point].Pos);
    }

private:
    void SetIdle()
    {
        _scheduler.CancelAll();
        _summons.DespawnAll();
        _fighters.clear();
        _stage = BATTLE_IDLE;
        _inBattle = false;
        _point = 0;
        _stageTime = 0;
        _lonelyTime = 0;
        me->SetReactState(REACT_PASSIVE);
        me->setActive(false);
    }

    // Everybody who fell in an earlier attempt stands again
    void ReviveFallen()
    {
        std::vector<RespawnInfo const*> fallen;
        me->GetMap()->GetRespawnInfo(fallen, SPAWN_TYPEMASK_CREATURE);
        std::vector<ObjectGuid::LowType> spawnIds;
        for (RespawnInfo const* info : fallen)
            switch (info->entry)
            {
                case NPC_BATTLE_INFANTRY:
                case NPC_BATTLE_CROSSBOWMAN:
                case NPC_BATTLE_ABOMINATION:
                case NPC_BATTLE_GOREROT:
                case NPC_BATTLE_CROWLEY:
                    spawnIds.push_back(info->spawnId);
                    break;
                default:
                    break;
            }

        for (ObjectGuid::LowType spawnId : spawnIds)
            me->GetMap()->Respawn(SPAWN_TYPE_CREATURE, spawnId);
    }

    void StartBattle()
    {
        ReviveFallen();
        me->setActive(true);
        _inBattle = true;
        SetStage(BATTLE_SPEECH);
        for (uint8 line = SAY_LIAM_SPEECH_FIRST; line <= SAY_LIAM_SPEECH_LAST; ++line)
            _scheduler.Schedule(Seconds(2 + 5 * line), [this, line](TaskContext /*task*/)
            {
                Talk(line);
            });

        _scheduler.Schedule(Seconds(38), [this](TaskContext /*task*/)
        {
            for (uint8 i = 0; i < MILITIA_ESCORT_COUNT; ++i)
                me->SummonCreature(NPC_GILNEAN_MILITIA, me->GetNearPosition(4.0f, float(M_PI) * (0.6f + 0.16f * i)), TEMPSUMMON_MANUAL_DESPAWN);
            me->Dismount();
            me->SetWalk(false);
            MarchTo(0);
        });

        _scheduler.Schedule(Seconds(1), [this](TaskContext task)
        {
            if (Tick())
                task.Repeat();
        });
    }

    void SetStage(BattleStage stage)
    {
        _stage = stage;
        _stageTime = 0;
    }

    void MarchTo(uint32 point)
    {
        _point = point;
        SetStage(BATTLE_MARCH);
        me->SetReactState(REACT_AGGRESSIVE);
        if (BattlePoints[point].SayOnStart != SAY_NOTHING)
            Talk(BattlePoints[point].SayOnStart);
        if (!me->IsInCombat())
            ResumeMovement();
    }

    // false ends the ticks
    bool Tick()
    {
        ++_stageTime;
        if (!FindFighters())
        {
            if (++_lonelyTime >= BATTLE_LONELY_LIMIT)
            {
                EndBattle(Seconds(0));
                return false;
            }
        }
        else
            _lonelyTime = 0;

        BattlePoint const& point = BattlePoints[_point];
        switch (_stage)
        {
            case BATTLE_MARCH:
                if (me->IsWithinDist3d(&point.Pos, 6.0f))
                {
                    Arrive();
                    break;
                }
                // held up for too long: fight on the way no more
                if (_stageTime == BATTLE_MARCH_LIMIT)
                {
                    me->SetReactState(REACT_PASSIVE);
                    EnterEvadeMode(EVADE_REASON_OTHER);
                }
                else if (_stageTime >= 2 * BATTLE_MARCH_LIMIT)
                    me->NearTeleportTo(point.Pos.GetPositionX(), point.Pos.GetPositionY(), point.Pos.GetPositionZ() + 0.5f, me->GetOrientation());
                else if (!me->IsInCombat() && !me->isMoving())
                    ResumeMovement();
                break;
            case BATTLE_HOLD:
                if (_stageTime >= point.HoldTime || !SendIntoFight(30.0f))
                    MarchTo(_point + 1);
                break;
            case BATTLE_ABOMINATIONS:
                TickAbominations();
                break;
            case BATTLE_GOREROT:
                TickGorerot();
                break;
            default:
                break;
        }
        return true;
    }

    void Arrive()
    {
        BattlePoint const& point = BattlePoints[_point];
        me->SetReactState(REACT_AGGRESSIVE);
        SetStage(point.Stage);
        switch (point.Stage)
        {
            case BATTLE_ABOMINATIONS:
                // those further away would turn back on their way to the wharf
                _abominations.clear();
                for (Creature* abomination : FindEnemies({ NPC_BATTLE_ABOMINATION }, 75.0f, 20.0f))
                    _abominations.push_back(abomination->GetGUID());
                _abominationsFallen = 0;
                _calls.clear();
                break;
            case BATTLE_GOREROT:
                if (Creature* crowley = me->FindNearestCreature(NPC_BATTLE_CROWLEY, 100.0f))
                    crowley->AI()->Talk(SAY_CROWLEY_CATAPULTS);
                if (Creature* gorerot = me->FindNearestCreature(NPC_BATTLE_GOREROT, 150.0f))
                {
                    gorerot->AI()->Talk(SAY_GOREROT);
                    gorerot->GetMotionMaster()->MoveJump(GorerotDownPos, 20.0f, 10.0f, POINT_GOREROT_DOWN);
                }
                break;
            case BATTLE_FINALE:
                StartFinale();
                break;
            default:
                break;
        }
    }

    // The abominations come out onto the wharf, within reach of the cannons on the other bank
    void TickAbominations()
    {
        uint32 alive = 0, fighting = 0;
        Creature* next = nullptr;
        for (ObjectGuid const& guid : _abominations)
        {
            Creature* abomination = ObjectAccessor::GetCreature(*me, guid);
            if (!abomination || !abomination->IsAlive())
                continue;

            ++alive;
            if (abomination->GetVictim() && abomination->IsWithinDist(me, 15.0f))
                ++fighting;
            else if (_calls[guid] < ABOMINATION_CALLS && (!next || me->GetExactDistSq(abomination) < me->GetExactDistSq(next)))
                next = abomination;
        }

        _abominationsFallen = uint32(_abominations.size()) - alive;
        if ((!fighting && !next) || _abominationsFallen >= ABOMINATION_GOAL || _stageTime >= BATTLE_ABOMINATION_LIMIT)
        {
            MarchTo(_point + 1);
            return;
        }

        if (fighting < 2 && next)
        {
            // some of them do not find the way
            ++_calls[next->GetGUID()];
            next->AI()->AttackStart(me);
            AddThreat(me, 100.0f, next);
        }

        if (!SendIntoFight(15.0f) && !me->IsInCombat() && !me->IsWithinDist3d(&BattlePoints[_point].Pos, 4.0f))
            me->GetMotionMaster()->MovePoint(POINT_BATTLE, BattlePoints[_point].Pos);
    }

    void TickGorerot()
    {
        Creature* gorerot = me->FindNearestCreature(NPC_BATTLE_GOREROT, 150.0f);
        if (!gorerot || _stageTime >= BATTLE_GOREROT_LIMIT)
        {
            if (Creature* crowley = me->FindNearestCreature(NPC_BATTLE_CROWLEY, 100.0f))
                crowley->AI()->Talk(SAY_CROWLEY_JOIN_FATHER);
            if (gorerot)
                Unit::Kill(me, gorerot);
            MarchTo(_point + 1);
            return;
        }

        if (_stageTime < 5)
            return;

        if (!me->GetVictim())
            AttackStart(gorerot);
        if (!gorerot->IsInCombat())
            gorerot->AI()->AttackStart(me);
        for (ObjectGuid const& guid : _summons)
            if (Creature* militia = ObjectAccessor::GetCreature(*me, guid))
                if (!militia->GetVictim())
                    militia->AI()->AttackStart(gorerot);
    }

    std::vector<Creature*> FindEnemies(std::initializer_list<uint32> entries, float range, float maxHeight) const
    {
        std::vector<Creature*> enemies;
        for (uint32 entry : entries)
        {
            std::vector<Creature*> found;
            GetCreatureListWithEntryInGrid(found, me, entry, range);
            for (Creature* enemy : found)
                if (enemy->IsAlive() && enemy->IsInPhase(me) && std::abs(enemy->GetPositionZ() - me->GetPositionZ()) <= maxHeight)
                    enemies.push_back(enemy);
        }
        std::sort(enemies.begin(), enemies.end(), [this](Creature* left, Creature* right) { return me->GetExactDistSq(left) < me->GetExactDistSq(right); });
        return enemies;
    }

    // Liam and his men take on the nearest enemies, false if there are none
    bool SendIntoFight(float range)
    {
        std::vector<Creature*> enemies = FindEnemies({ NPC_BATTLE_INFANTRY, NPC_BATTLE_CROSSBOWMAN, NPC_BATTLE_ABOMINATION }, range, 6.0f);
        if (enemies.empty())
            return false;

        if (!me->GetVictim())
            AttackStart(enemies.front());

        size_t next = 0;
        for (ObjectGuid const& guid : _summons)
            if (Creature* militia = ObjectAccessor::GetCreature(*me, guid))
                if (militia->IsAlive() && !militia->GetVictim())
                    militia->AI()->AttackStart(enemies[next++ % enemies.size()]);
        return true;
    }

    // Everybody who fought beside Liam takes part, false if nobody is left here
    bool FindFighters()
    {
        bool found = false;
        std::vector<Player*> players;
        GetPlayerListInGrid(players, me, 150.0f);
        for (Player* player : players)
            if (player->IsInPhase(me) && player->GetQuestStatus(QUEST_BATTLE_FOR_GILNEAS) == QUEST_STATUS_INCOMPLETE)
            {
                _fighters.insert(player->GetGUID());
                found = true;
            }
        return found;
    }

    void StartFinale()
    {
        // from here on he is played by the one who falls
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->SetVisible(false);
        _summons.DespawnAll();

        Creature* sylvanas = me->SummonCreature(NPC_BATTLE_SYLVANAS, SylvanasFinalePos, TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS);
        Creature* greymane = me->SummonCreature(NPC_BATTLE_GREYMANE, GreymaneStartPos, TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS);
        Creature* liam = me->SummonCreature(NPC_BATTLE_LIAM_LAST_STAND, me->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, 60 * IN_MILLISECONDS);
        for (Creature* actor : { sylvanas, greymane, liam })
            if (actor)
            {
                actor->SetReactState(REACT_PASSIVE);
                actor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            }

        if (greymane)
        {
            greymane->SetWalk(false);
            greymane->GetMotionMaster()->MovePoint(POINT_BATTLE, GreymaneFinalePos);
        }

        auto say = [this](Seconds delay, uint32 entry, uint8 line)
        {
            _scheduler.Schedule(delay, [this, entry, line](TaskContext /*task*/)
            {
                if (Creature* actor = FindActor(entry))
                    actor->AI()->Talk(line);
            });
        };
        say(Seconds(3), NPC_BATTLE_GREYMANE, SAY_GREYMANE_BLOCK);
        say(Seconds(9), NPC_BATTLE_SYLVANAS, SAY_SYLVANAS_ENOUGH);
        say(Seconds(13), NPC_BATTLE_GREYMANE, SAY_GREYMANE_SYLVANAS);
        say(Seconds(17), NPC_BATTLE_SYLVANAS, SAY_SYLVANAS_LEADER);
        say(Seconds(22), NPC_BATTLE_LIAM_LAST_STAND, SAY_LIAM_FATHER);
        say(Seconds(26), NPC_BATTLE_GREYMANE, SAY_GREYMANE_LIAM);

        _scheduler.Schedule(Seconds(22), [this](TaskContext /*task*/)
        {
            if (Creature* falling = FindActor(NPC_BATTLE_LIAM_LAST_STAND))
                falling->GetMotionMaster()->MoveJump(LiamFallPos, 22.0f, 8.0f);
        }).Schedule(Seconds(25), [this](TaskContext /*task*/)
        {
            if (Creature* falling = FindActor(NPC_BATTLE_LIAM_LAST_STAND))
                falling->SetStandState(UNIT_STAND_STATE_DEAD);
        }).Schedule(Seconds(28), [this](TaskContext /*task*/)
        {
            if (Creature* fleeing = FindActor(NPC_BATTLE_SYLVANAS))
                fleeing->DespawnOrUnsummon();
        }).Schedule(Seconds(31), [this](TaskContext /*task*/)
        {
            for (ObjectGuid const& guid : _fighters)
                if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                    if (player->IsInPhase(me) && player->IsWithinDist(me, 350.0f))
                        player->KilledMonsterCredit(NPC_BATTLE_CREDIT);
        }).Schedule(Seconds(45), [this](TaskContext /*task*/)
        {
            EndBattle(Seconds(0));
        });
    }

    Creature* FindActor(uint32 entry) const
    {
        for (ObjectGuid const& guid : _summons)
            if (guid.GetEntry() == entry)
                return ObjectAccessor::GetCreature(*me, guid);
        return nullptr;
    }

    // Back to the trenches, ready for the next one who wants to take the city back
    void EndBattle(Seconds delay)
    {
        _summons.DespawnAll();
        _stage = BATTLE_FINALE;
        me->SetVisible(true);
        me->DespawnOrUnsummon(delay, Seconds(5));
    }

    SummonList _summons;
    GuidSet _fighters;
    GuidVector _abominations;
    BattleStage _stage;
    uint32 _point;
    uint32 _stageTime;
    uint32 _lonelyTime;
    uint32 _abominationsFallen;
    std::map<ObjectGuid, uint32> _calls;
};

struct npc_gilneas_krennan_battle : public ScriptedAI
{
    npc_gilneas_krennan_battle(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_KRENNAN_BATTLE)
            return false;

        CloseGossipMenuFor(player);
        if (player->GetQuestStatus(QUEST_BATTLE_FOR_GILNEAS) != QUEST_STATUS_INCOMPLETE)
            return true;

        auto bounds = me->GetMap()->GetCreatureBySpawnIdStore().equal_range(SPAWN_ID_LIAM);
        for (auto itr = bounds.first; itr != bounds.second; ++itr)
            if (npc_gilneas_battle_liam* liam = CAST_AI(npc_gilneas_battle_liam, itr->second->AI()))
            {
                Talk(SAY_KRENNAN_JOIN, player);
                liam->Join(player);
                break;
            }
        return true;
    }
};

/*######
## Quest 24902 - The Hunt For Sylvanas
######*/

enum TheHuntForSylvanas
{
    QUEST_THE_HUNT_FOR_SYLVANAS     = 24902,
    GOSSIP_MENU_LORNA_HUNT          = 12693,

    NPC_TOBIAS_ON_THE_HUNT          = 38507,
    NPC_CATHEDRAL_SYLVANAS          = 38530,
    NPC_GENERAL_WARHOWL             = 38533,
    NPC_HIGH_EXECUTOR_CRENSHAW      = 38537,
    NPC_FORSAKEN_GENERAL            = 38617,

    SAY_TOBIAS_START                = 0,
    SAY_TOBIAS_FOLLOW               = 1,
    SAY_TOBIAS_QUIET                = 2,
    SAY_TOBIAS_CATHEDRAL            = 3,
    SAY_FORSAKEN_GENERAL            = 0,

    HUNT_LIFETIME                   = 10 * MINUTE * IN_MILLISECONDS
};

struct HuntPoint
{
    Position Pos;
    uint8 Say;
    bool GeneralSpeaks;
};

HuntPoint const HuntPoints[] =
{
    { { -1651.0f, 1616.0f, 21.1f }, SAY_TOBIAS_FOLLOW,    false },
    { { -1631.1f, 1614.8f, 20.5f }, SAY_NOTHING,          false },
    { { -1591.3f, 1611.3f, 21.6f }, SAY_TOBIAS_QUIET,     false },
    { { -1554.5f, 1625.1f, 20.8f }, SAY_NOTHING,          false },
    { { -1524.2f, 1611.9f, 20.5f }, SAY_NOTHING,          true  },
    { { -1536.8f, 1627.4f, 20.5f }, SAY_TOBIAS_CATHEDRAL, false },
    { { -1543.2f, 1587.9f, 26.7f }, SAY_NOTHING,          false },
    { { -1548.3f, 1568.5f, 29.2f }, SAY_NOTHING,          false },
    { { -1573.3f, 1543.8f, 29.2f }, SAY_NOTHING,          false }
};

Position const TobiasHuntStartPos = { -1655.3f, 1607.8f, 23.1f, 1.8f };
Position const CathedralSylvanasPos = { -1617.0f, 1501.0f, 32.0f, 0.8f };
Position const CathedralWarhowlPos  = { -1611.5f, 1506.5f, 31.5f, 3.9f };
Position const CathedralCrenshawPos = { -1619.0f, 1508.0f, 31.5f, 4.9f };

static void StartHunt(Player* player)
{
    if (player->GetQuestStatus(QUEST_THE_HUNT_FOR_SYLVANAS) != QUEST_STATUS_INCOMPLETE)
        return;

    std::vector<Creature*> guides;
    GetCreatureListWithEntryInGrid(guides, player, NPC_TOBIAS_ON_THE_HUNT, 200.0f);
    for (Creature* guide : guides)
        if (TempSummon* summon = guide->ToTempSummon())
            if (summon->GetSummonerGUID() == player->GetGUID())
                return;

    player->SummonCreature(NPC_TOBIAS_ON_THE_HUNT, TobiasHuntStartPos, TEMPSUMMON_TIMED_DESPAWN, HUNT_LIFETIME, 0, player->GetGUID());
}

// Lorna in the inn: Tobias sets out with the player, again if they lost each other
struct npc_gilneas_lorna_hunt : public ScriptedAI
{
    npc_gilneas_lorna_hunt(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_THE_HUNT_FOR_SYLVANAS)
            StartHunt(player);
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_LORNA_HUNT)
            return false;

        CloseGossipMenuFor(player);
        StartHunt(player);
        return true;
    }
};

struct npc_gilneas_tobias_hunt : public ScriptedAI
{
    npc_gilneas_tobias_hunt(Creature* creature) : ScriptedAI(creature), _summons(creature), _point(0), _overhearing(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetWalk(false);
        me->SetSpeedRate(MOVE_RUN, 1.0f);
        Talk(SAY_TOBIAS_START, summoner);

        _scheduler.Schedule(Seconds(4), [this](TaskContext task)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || player->GetQuestStatus(QUEST_THE_HUNT_FOR_SYLVANAS) != QUEST_STATUS_INCOMPLETE || !me->IsWithinDist(player, 200.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }

            if (!_overhearing)
                Proceed(player);
            task.Repeat(Seconds(1));
        });
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
        summon->SetReactState(REACT_PASSIVE);
        summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void Proceed(Player* player)
    {
        HuntPoint const& point = HuntPoints[_point];
        if (!me->IsWithinDist3d(&point.Pos, 3.0f))
        {
            // he waits for his companion
            if (!me->IsWithinDist(player, 25.0f))
                me->StopMoving();
            else if (!me->isMoving())
                me->GetMotionMaster()->MovePoint(_point, point.Pos);
            return;
        }

        if (!me->IsWithinDist(player, 25.0f))
            return;

        if (point.Say != SAY_NOTHING)
            Talk(point.Say, player);
        if (point.GeneralSpeaks)
            if (Creature* general = me->FindNearestCreature(NPC_FORSAKEN_GENERAL, 100.0f))
                general->AI()->Talk(SAY_FORSAKEN_GENERAL);

        if (++_point == std::size(HuntPoints))
            Overhear();
    }

    void Overhear()
    {
        _overhearing = true;
        me->SetStandState(UNIT_STAND_STATE_KNEEL);
        ObjectGuid const owner = _playerGUID;
        me->SummonCreature(NPC_CATHEDRAL_SYLVANAS, CathedralSylvanasPos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, owner);
        me->SummonCreature(NPC_GENERAL_WARHOWL, CathedralWarhowlPos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, owner);
        me->SummonCreature(NPC_HIGH_EXECUTOR_CRENSHAW, CathedralCrenshawPos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, owner);

        std::pair<uint32, uint8> const lines[] =
        {
            { NPC_GENERAL_WARHOWL, 0 }, { NPC_CATHEDRAL_SYLVANAS, 0 }, { NPC_GENERAL_WARHOWL, 1 }, { NPC_CATHEDRAL_SYLVANAS, 1 }, { NPC_GENERAL_WARHOWL, 2 },
            { NPC_CATHEDRAL_SYLVANAS, 2 }, { NPC_HIGH_EXECUTOR_CRENSHAW, 0 }, { NPC_CATHEDRAL_SYLVANAS, 3 }, { NPC_HIGH_EXECUTOR_CRENSHAW, 1 }
        };
        Seconds delay(2);
        for (auto const& [entry, line] : lines)
        {
            _scheduler.Schedule(delay, [this, entry = entry, line = line](TaskContext /*task*/)
            {
                for (ObjectGuid const& guid : _summons)
                    if (guid.GetEntry() == entry)
                        if (Creature* speaker = ObjectAccessor::GetCreature(*me, guid))
                            speaker->AI()->Talk(line);
            });
            delay += Seconds(6);
        }

        _scheduler.Schedule(delay, [this](TaskContext /*task*/)
        {
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                player->AreaExploredOrEventHappens(QUEST_THE_HUNT_FOR_SYLVANAS);
            _summons.DespawnAll();
            me->DespawnOrUnsummon(Seconds(3));
        });
    }

    TaskScheduler _scheduler;
    SummonList _summons;
    ObjectGuid _playerGUID;
    uint32 _point;
    bool _overhearing;
};

/*######
## Quest 24593 - Neither Human Nor Beast
######*/

enum NeitherHumanNorBeast
{
    NPC_CROWLEY_TALDOREN        = 37195,
    NPC_GODFREY_TALDOREN        = 38766,
    NPC_GREYMANE_TALDOREN       = 38767,

    SPELL_SUMMON_LORNA          = 72774,
    SPELL_SUMMON_GODFREY        = 72775,
    SPELL_SUMMON_GREYMANE       = 72776,

    SAY_CROWLEY_LORNA           = 1,
    SAY_CROWLEY_TOAD            = 2,
    SAY_CROWLEY_AYE             = 3,
    SAY_GODFREY_ORDER           = 0,
    SAY_GODFREY_IMPOSSIBLE      = 1,
    SAY_GREYMANE_EQUAL          = 0,
    SAY_GREYMANE_DECIDED        = 1,
    SAY_LORNA_FATHER            = 0,

    TALDOREN_MEETING_STEPS      = 9
};

// In front of Crowley
Position const TaldorenLornaPos    = { -2072.6f, 1276.6f, -85.2f, 0.42f };
Position const TaldorenGreymanePos = { -2074.3f, 1279.4f, -85.1f, 5.98f };
Position const TaldorenGodfreyPos  = { -2076.0f, 1277.2f, -85.1f, 0.11f };

// 72774, 72775, 72776 - Gilneas - Tal'doren - Summon Lorna, Godfrey, Greymane
class spell_gilneas_summon_taldoren_guest : public SpellScript
{
    void SetDest(SpellDestination& dest)
    {
        switch (GetSpellInfo()->Id)
        {
            case SPELL_SUMMON_LORNA:
                dest.Relocate(TaldorenLornaPos);
                break;
            case SPELL_SUMMON_GODFREY:
                dest.Relocate(TaldorenGodfreyPos);
                break;
            case SPELL_SUMMON_GREYMANE:
                dest.Relocate(TaldorenGreymanePos);
                break;
            default:
                break;
        }
    }

    void Register() override
    {
        OnDestinationTargetSelect.Register(&spell_gilneas_summon_taldoren_guest::SetDest, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
    }
};

// Lorna leads the talk, the two men are only looked for when it is their turn
struct npc_gilneas_taldoren_lorna : public ScriptedAI
{
    npc_gilneas_taldoren_lorna(Creature* creature) : ScriptedAI(creature), _step(0) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner)
            _player = summoner->GetGUID();

        _scheduler.Schedule(Seconds(2), [this](TaskContext task)
        {
            Say(_step);
            if (++_step < TALDOREN_MEETING_STEPS)
                task.Repeat(_step < 2 ? Seconds(3) : Seconds(7));
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    void TalkBy(uint32 entry, uint8 text)
    {
        std::list<Creature*> speakers;
        me->GetCreatureListWithEntryInGrid(speakers, entry, 30.0f);
        for (Creature* speaker : speakers)
        {
            // everyone who finishes the quest has visitors of his own
            if (entry != NPC_CROWLEY_TALDOREN)
                if (TempSummon* guest = speaker->ToTempSummon())
                    if (guest->GetSummonerGUID() != _player)
                        continue;
            speaker->AI()->Talk(text, ObjectAccessor::GetPlayer(*me, _player));
            return;
        }
    }

    void Dismiss(uint32 entry)
    {
        std::list<Creature*> guests;
        me->GetCreatureListWithEntryInGrid(guests, entry, 30.0f);
        for (Creature* creature : guests)
            if (TempSummon* guest = creature->ToTempSummon())
                if (guest->GetSummonerGUID() == _player)
                    guest->DespawnOrUnsummon();
    }

    void Say(uint32 step)
    {
        switch (step)
        {
            case 0:
                Talk(SAY_LORNA_FATHER, ObjectAccessor::GetPlayer(*me, _player));
                break;
            case 1:
                TalkBy(NPC_CROWLEY_TALDOREN, SAY_CROWLEY_LORNA);
                break;
            case 2:
                TalkBy(NPC_GODFREY_TALDOREN, SAY_GODFREY_ORDER);
                break;
            case 3:
                TalkBy(NPC_CROWLEY_TALDOREN, SAY_CROWLEY_TOAD);
                break;
            case 4:
                TalkBy(NPC_GREYMANE_TALDOREN, SAY_GREYMANE_EQUAL);
                break;
            case 5:
                TalkBy(NPC_CROWLEY_TALDOREN, SAY_CROWLEY_AYE);
                break;
            case 6:
                TalkBy(NPC_GREYMANE_TALDOREN, SAY_GREYMANE_DECIDED);
                break;
            case 7:
                TalkBy(NPC_GODFREY_TALDOREN, SAY_GODFREY_IMPOSSIBLE);
                break;
            default:
                Dismiss(NPC_GODFREY_TALDOREN);
                Dismiss(NPC_GREYMANE_TALDOREN);
                me->DespawnOrUnsummon();
                break;
        }
    }

    TaskScheduler _scheduler;
    ObjectGuid _player;
    uint32 _step;
};

/*######
## Quest 24920 - Slowing the Inevitable
######*/

enum SlowingTheInevitable
{
    SPELL_FLY_BACK              = 72849,
    SPELL_PARACHUTE             = 45472,

    BAT_FLIGHT_SPEED            = 3
};

// In front of King Greymane, where the bat waits
Position const BatLandingPos = { -1665.0f, 1657.0f, 20.5f, 5.6f };

struct npc_gilneas_captured_riding_bat : public ScriptedAI
{
    npc_gilneas_captured_riding_bat(Creature* creature) : ScriptedAI(creature), _landing(false) { }

    void OnCharmed(bool /*isNew*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeedRate(MOVE_FLIGHT, float(BAT_FLIGHT_SPEED));
        me->SetSpeedRate(MOVE_RUN, float(BAT_FLIGHT_SPEED));

        // nobody took the seat
        _scheduler.Schedule(Seconds(3), [this](TaskContext task)
        {
            Vehicle* bat = me->GetVehicleKit();
            if (!bat || !bat->GetPassenger(0))
                me->DespawnOrUnsummon();
            else
                task.Repeat(Seconds(3));
        });
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_FLY_BACK || _landing)
            return;

        _landing = true;
        me->NearTeleportTo(BatLandingPos.GetPositionX(), BatLandingPos.GetPositionY(), BatLandingPos.GetPositionZ() + 1.0f, BatLandingPos.GetOrientation());
        _scheduler.Schedule(Seconds(1), [this](TaskContext /*task*/)
        {
            if (Vehicle* bat = me->GetVehicleKit())
                bat->RemoveAllPassengers();
        });
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
            return;

        // not into the depth
        if (me->GetPositionZ() - me->GetFloorZ() > 10.0f)
            passenger->CastSpell(passenger, SPELL_PARACHUTE, true);
        me->DespawnOrUnsummon(Seconds(1));
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    bool _landing;
};

/*######
## Quest 24678 - Knee-Deep
######*/

// 70631 - Swing Torch
class spell_gilneas_swing_torch : public SpellScript
{
    void HandleScare(SpellEffIndex /*effIndex*/)
    {
        Creature* vermin = GetHitCreature();
        if (!vermin || !vermin->IsAlive())
            return;

        // the fight goes on, ending it would send them home and right back at the player
        vermin->GetMotionMaster()->MoveFleeing(GetCaster(), 10 * IN_MILLISECONDS);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_gilneas_swing_torch::HandleScare, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

/*######
## Quest 24679 - Patriarch's Blessing
######*/

enum PatriarchsBlessing
{
    NPC_FUNERAL_GREYMANE        = 38145,
    NPC_FUNERAL_LORNA           = 38612,

    SAY_LORNA_FAREWELL          = 0,

    FUNERAL_LIFETIME            = 40 * IN_MILLISECONDS
};

// Beside the tomb of Aderic, in which Liam is laid to rest
Position const FuneralLornaPos    = { -1649.0f, 1897.0f, 29.4f, 1.0f };
Position const FuneralGreymanePos = { -1642.0f, 1903.0f, 30.1f, 3.1f };

// 72853 - Place Blessed Offerings
class spell_gilneas_blessed_offerings : public SpellScript
{
    void BeginFuneral()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->FindNearestCreature(NPC_FUNERAL_LORNA, 40.0f))
            return;

        if (Creature* greymane = player->SummonCreature(NPC_FUNERAL_GREYMANE, FuneralGreymanePos, TEMPSUMMON_TIMED_DESPAWN, FUNERAL_LIFETIME, 0, player->GetGUID()))
        {
            greymane->SetReactState(REACT_PASSIVE);
            greymane->SetImmuneToNPC(true);
            greymane->SetStandState(UNIT_STAND_STATE_KNEEL);
        }
        player->SummonCreature(NPC_FUNERAL_LORNA, FuneralLornaPos, TEMPSUMMON_TIMED_DESPAWN, FUNERAL_LIFETIME, 0, player->GetGUID());
    }

    void Register() override
    {
        AfterCast.Register(&spell_gilneas_blessed_offerings::BeginFuneral);
    }
};

struct npc_gilneas_funeral_lorna : public ScriptedAI
{
    npc_gilneas_funeral_lorna(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetImmuneToNPC(true);
        ObjectGuid const mourner = summoner ? summoner->GetGUID() : ObjectGuid::Empty;
        _scheduler.Schedule(Seconds(4), [this, mourner](TaskContext task)
        {
            Talk(SAY_LORNA_FAREWELL, ObjectAccessor::GetPlayer(*me, mourner));
            task.Schedule(Seconds(8), [this](TaskContext /*task*/)
            {
                me->HandleEmoteCommand(EMOTE_ONESHOT_SALUTE);
            });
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
## Quest 24681 - They Have Allies, But So Do We
######*/

struct npc_gilneas_glaive_thrower : public ScriptedAI
{
    npc_gilneas_glaive_thrower(Creature* creature) : ScriptedAI(creature) { }

    void OnCharmed(bool /*isNew*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        _scheduler.Schedule(Seconds(3), [this](TaskContext task)
        {
            Vehicle* thrower = me->GetVehicleKit();
            if (!thrower || !thrower->GetPassenger(0))
                me->DespawnOrUnsummon();
            else
                task.Repeat(Seconds(3));
        });
    }

    // one crew against two hundred orcs
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage /= 4;
    }

    void PassengerBoarded(Unit* /*passenger*/, int8 /*seatId*/, bool apply) override
    {
        if (!apply)
            me->DespawnOrUnsummon(Seconds(3));
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
};

/*######
## Quest 26706 - Endgame
######*/

enum Endgame
{
    QUEST_ENDGAME               = 26706,
    NPC_FINALE_CREDIT           = 43729,
    NPC_RAID_HIPPOGRYPH         = 43751,
    NPC_KEEL_HARBOR_TOBIAS      = 43749,
    NPC_EXPLOSION_TRIGGER       = 43718,

    VEHICLE_RAID_HIPPOGRYPH     = 110,
    TRANSPORT_ID_ORC_GUNSHIP    = 28,       // `transports`.`guid`

    SPELL_EXPLOSION_VISUAL      = 71495,
    SPELL_FINAL_EXPLOSION       = 81774,

    SAY_TOBIAS_GATHER           = 1,
    SAY_TOBIAS_GO               = 2,

    POINT_RAID_CLIMB            = 1,
    POINT_RAID_APPROACH         = 2,
    POINT_RAID_CIRCLE           = 3,
    POINT_RAID_RETURN           = 4,
    POINT_RAID_LAND             = 5,

    RAID_BOMBS                  = 4,
    RAID_LIFETIME               = 10 * MINUTE * IN_MILLISECONDS
};

Position const RaidStartPos  = { -1291.3f, 2129.3f, 6.0f, 2.2f };
Position const RaidClimbPos  = { -1305.0f, 2170.0f, 60.0f, 1.7f };
Position const RaidLandPos   = { -1296.0f, 2124.0f, 6.2f, 4.5f };
// where the gunship lies in wait north of the harbor
Position const RaidHoverPos  = { -1465.8f, 3251.5f, 93.8f, 0.0f };

struct npc_gilneas_lorna_keel_harbor : public ScriptedAI
{
    npc_gilneas_lorna_keel_harbor(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_ENDGAME)
            if (Creature* tobias = me->FindNearestCreature(NPC_KEEL_HARBOR_TOBIAS, 30.0f))
                tobias->AI()->Talk(SAY_TOBIAS_GATHER, player);
    }
};

struct npc_gilneas_waiting_hippogryph : public ScriptedAI
{
    npc_gilneas_waiting_hippogryph(Creature* creature) : ScriptedAI(creature) { }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        result = true;
        Player* player = clicker->ToPlayer();
        if (!player || player->GetVehicle() || player->GetQuestStatus(QUEST_ENDGAME) != QUEST_STATUS_INCOMPLETE)
            return;

        player->Dismount();
        if (Creature* tobias = me->FindNearestCreature(NPC_KEEL_HARBOR_TOBIAS, 30.0f))
            tobias->AI()->Talk(SAY_TOBIAS_GO, player);
        player->SummonCreature(NPC_RAID_HIPPOGRYPH, RaidStartPos, TEMPSUMMON_TIMED_DESPAWN, RAID_LIFETIME, VEHICLE_RAID_HIPPOGRYPH);
    }
};

// Out to the gunship, wherever it is just now, once around it with the explosives and back to the harbor
struct npc_gilneas_raid_hippogryph : public ScriptedRideAI
{
    npc_gilneas_raid_hippogryph(Creature* creature) : ScriptedRideAI(creature, nullptr, 0, 0.0f, true), _bombs(0), _angle(0.0f) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE)
            return;

        switch (id)
        {
            case POINT_RAID_CLIMB:
            case POINT_RAID_APPROACH:
                Approach();
                break;
            case POINT_RAID_CIRCLE:
                Attack();
                break;
            case POINT_RAID_RETURN:
                FlyTo(POINT_RAID_LAND, RaidLandPos, 15.0f);
                break;
            case POINT_RAID_LAND:
                if (Player* rider = GetRider())
                    rider->ExitVehicle();
                me->DespawnOrUnsummon(Seconds(2));
                break;
            default:
                break;
        }
    }

protected:
    void StartRide() override
    {
        FlyTo(POINT_RAID_CLIMB, RaidClimbPos, 15.0f);
    }

private:
    Position GetGunshipPosition() const
    {
        if (Transport* gunship = me->GetMap()->GetTransport(ObjectGuid(HighGuid::Mo_Transport, ObjectGuid::LowType(TRANSPORT_ID_ORC_GUNSHIP))))
            return gunship->GetPosition();
        return RaidHoverPos;
    }

    void FlyTo(uint32 point, Position const& pos, float speed)
    {
        // one intermediate point, the movement needs a path
        Position path[2] = { me->GetPosition(), pos };
        path[0].m_positionX += (pos.GetPositionX() - me->GetPositionX()) * 0.5f;
        path[0].m_positionY += (pos.GetPositionY() - me->GetPositionY()) * 0.5f;
        path[0].m_positionZ += (pos.GetPositionZ() - me->GetPositionZ()) * 0.5f;
        me->GetMotionMaster()->MoveSmoothPath(point, path, 2, false, true, speed);
    }

    // the ship moves, so the course is set anew every few seconds
    void Approach()
    {
        Position const gunship = GetGunshipPosition();
        float const distance = me->GetExactDist2d(&gunship);
        if (distance < 90.0f)
        {
            _angle = gunship.GetAngle(me);
            Attack();
            return;
        }

        float const step = std::min(distance - 70.0f, 160.0f);
        float const angle = me->GetAngle(&gunship);
        float const share = step / distance;
        Position const next = { me->GetPositionX() + step * std::cos(angle), me->GetPositionY() + step * std::sin(angle),
            me->GetPositionZ() + share * (gunship.GetPositionZ() + 45.0f - me->GetPositionZ()), angle };
        FlyTo(POINT_RAID_APPROACH, next, 40.0f);
    }

    void Attack()
    {
        Player* rider = GetRider();
        if (!rider)
            return;

        // at the end of its course the ship starts again on the other side of the land, the attack ends where it was hit
        Position gunship = GetGunshipPosition();
        if (_bombs && me->GetExactDist2d(&gunship) > 200.0f)
            gunship = _lastGunshipPos;
        _lastGunshipPos = gunship;

        if (_bombs)
        {
            Position blast = gunship;
            blast.m_positionX += frand(-20.0f, 20.0f);
            blast.m_positionY += frand(-10.0f, 10.0f);
            blast.m_positionZ += 15.0f;
            if (Creature* trigger = me->SummonCreature(NPC_EXPLOSION_TRIGGER, blast, TEMPSUMMON_TIMED_DESPAWN, 8 * IN_MILLISECONDS, 0, rider->GetGUID()))
            {
                trigger->SetCanFly(true);
                trigger->SetDisableGravity(true);
                trigger->CastSpell(trigger, SPELL_EXPLOSION_VISUAL, true);
                if (_bombs == RAID_BOMBS)
                    trigger->CastSpell(trigger, SPELL_FINAL_EXPLOSION, true);
            }
        }

        if (_bombs == RAID_BOMBS)
        {
            rider->KilledMonsterCredit(NPC_FINALE_CREDIT);
            FlyTo(POINT_RAID_RETURN, RaidClimbPos, 45.0f);
            return;
        }

        ++_bombs;
        _angle += float(M_PI) / 3.0f;
        Position const next = { gunship.GetPositionX() + 65.0f * std::cos(_angle), gunship.GetPositionY() + 65.0f * std::sin(_angle), gunship.GetPositionZ() + 45.0f, _angle };
        FlyTo(POINT_RAID_CIRCLE, next, 25.0f);
    }

    uint32 _bombs;
    float _angle;
    Position _lastGunshipPos;
};

/*######
## Quest 14434 - Rut'theran Village
######*/

enum RuttheranVillage
{
    QUEST_RUTTHERAN_VILLAGE     = 14434,
    GOSSIP_MENU_NIGHTWIND       = 12609,
    SPELL_TO_RUTTHERAN_VILLAGE  = 78107
};

// The ship leaves with the turn-in of the quest, this is for those who stayed behind
struct npc_gilneas_admiral_nightwind : public ScriptedAI
{
    npc_gilneas_admiral_nightwind(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_NIGHTWIND)
            return false;

        CloseGossipMenuFor(player);
        if (player->GetQuestRewardStatus(QUEST_RUTTHERAN_VILLAGE))
            player->CastSpell(player, SPELL_TO_RUTTHERAN_VILLAGE, true);
        return true;
    }
};
}

void AddSC_gilneas_chapter_3()
{
    using namespace Gilneas::Chapter3;
    RegisterCreatureAI(npc_gilneas_lucius_the_cruel);
    RegisterCreatureAI(npc_gilneas_mountain_horse);
    RegisterCreatureAI(npc_gilneas_roped_horse);
    RegisterSpellScript(spell_gilneas_round_up_horse);
    RegisterCreatureAI(npc_gilneas_waiting_carriage);
    RegisterCreatureAI(npc_gilneas_carriage_harness);
    RegisterCreatureAI(npc_gilneas_crash_survivor);
    RegisterCreatureAI(npc_gilneas_dark_scout_trap);
    RegisterCreatureAI(npc_gilneas_dark_scout);
    RegisterSpellScript(spell_gilneas_dark_scout_freezing_trap);
    RegisterSpellScript(spell_gilneas_belysras_talisman);
    RegisterSpellScript(spell_gilneas_horn_of_taldoren);
    RegisterCreatureAI(npc_gilneas_lord_hewell);
    RegisterCreatureAI(npc_gilneas_stout_mountain_horse);
    RegisterGameObjectAI(go_gilneas_ball_and_chain);
    RegisterCreatureAI(npc_gilneas_battle_militia);
    RegisterCreatureAI(npc_gilneas_battle_liam);
    RegisterCreatureAI(npc_gilneas_krennan_battle);
    RegisterCreatureAI(npc_gilneas_lorna_hunt);
    RegisterCreatureAI(npc_gilneas_tobias_hunt);
    RegisterSpellScript(spell_gilneas_summon_taldoren_guest);
    RegisterCreatureAI(npc_gilneas_taldoren_lorna);
    RegisterCreatureAI(npc_gilneas_captured_riding_bat);
    RegisterSpellScript(spell_gilneas_swing_torch);
    RegisterSpellScript(spell_gilneas_blessed_offerings);
    RegisterCreatureAI(npc_gilneas_funeral_lorna);
    RegisterCreatureAI(npc_gilneas_glaive_thrower);
    RegisterCreatureAI(npc_gilneas_lorna_keel_harbor);
    RegisterCreatureAI(npc_gilneas_waiting_hippogryph);
    RegisterCreatureAI(npc_gilneas_raid_hippogryph);
    RegisterCreatureAI(npc_gilneas_admiral_nightwind);
}
