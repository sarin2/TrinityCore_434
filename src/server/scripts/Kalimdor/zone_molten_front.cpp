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
 * Daily quests of patch 4.2 on the Molten Front and in Mount Hyjal that decide about these achievements:
 * 5860 The 'Unbeatable?' Pterodactyl: BEATEN., 5862 Ludicrous Speed, 5867 Flawless Victory, 5870 Fireside Chat,
 * 5872 King of the Spider-Hill, 5874 Death From Above, 4959 Beware of the 'Unbeatable?' Pterodactyl
 */

#include "ScriptMgr.h"
#include "GameEventSender.h"
#include "GameTime.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace MoltenFront
{
enum Creatures
{
    NPC_TWILIGHT_LANCER             = 40660,
    NPC_FIRELANDS_EGG               = 40762,
    NPC_JAROD_SHADOWSONG            = 52134,
    NPC_MALFURION_STORMRAGE         = 52135,
    NPC_THISALEE_CROW               = 52444,
    NPC_GOLDWING_HAWK               = 52594,
    NPC_ALPINE_SONGBIRD             = 52595,
    NPC_FOREST_OWL                  = 52596,
    NPC_MATOCLAW                    = 52669,
    NPC_TALDRIS_MOONFALL            = 52824,
    NPC_DELDREN_RAVENELM            = 52921,
    NPC_DORDAEN_NIGHTWEAVER         = 52986,
    NPC_ARTHORN_WINDSONG            = 53259,
    NPC_RAGEPYRE                    = 54252,
    NPC_BLAZEFURY                   = 54253,
    NPC_FLASHFIRE                   = 54254,
    NPC_HATESPARK                   = 54255,
    NPC_HEATFLAYER                  = 54256,
    NPC_SINGESLAYER                 = 54257
};

enum Spells
{
    // Molten Behemoth
    SPELL_BURNING_STOMP             = 97243,
    SPELL_FIERY_BOULDER             = 97247,

    // Call the Flock
    SPELL_CALL_THE_FLOCK_HAWK       = 97242,
    SPELL_CALL_THE_FLOCK_FLIGHT     = 97249,
    SPELL_CALL_THE_FLOCK_SONGBIRD   = 97269,
    SPELL_CALL_THE_FLOCK_OWL        = 97270,
    SPELL_SOAR                      = 98027,
    SPELL_SOAR_ACHIEVEMENT          = 100957,

    // Wounded Hyjal Defender
    SPELL_BURNS                     = 97664,
    SPELL_HEALING_TRACKER           = 97868,
    SPELL_HEALED_DEFENDER_CREDIT    = 97867,

    // Cinderweb Spinner
    SPELL_ENTANGLING_WEB            = 97959,
    SPELL_ENTANGLING_WEB_JUMP       = 97961,

    // Trained Fire Hawk
    SPELL_FIRE_HAWK_FLIGHT          = 98756,
    SPELL_FIRE_SEEDS_AURA           = 99587,
    SPELL_FIRE_SEEDS_DAMAGE         = 99589
};

enum Misc
{
    // sent by spell_firelands_elite_special_attack, see zone_mount_hyjal_firelands_invasion.cpp
    DATA_SPECIAL_ATTACK_HIT         = 5869,

    CREDIT_FLAWLESS_VICTORY         = 101167,
    GAME_EVENT_TOP_OF_THE_CLUTCH    = 29016,

    ITEM_TWILIGHT_FIRELANCE         = 52716,

    QUEST_WAVE_TWO                  = 25544,
    QUEST_EGG_WAVE                  = 25560,
    QUEST_CALL_THE_FLOCK            = 29147,
    QUEST_VIGILANCE_ON_WINGS        = 29177,

    ZONE_MOUNT_HYJAL                = 616
};

struct SchedulerAI : public ScriptedAI
{
    SchedulerAI(Creature* creature) : ScriptedAI(creature) { }

protected:
    TaskScheduler scheduler;
};

static Player* GetRider(Creature const* mount)
{
    Vehicle const* vehicle = mount->GetVehicleKit();
    Unit* passenger = vehicle ? vehicle->GetPassenger(0) : nullptr;
    return passenger ? passenger->ToPlayer() : nullptr;
}

// Mounts that a quest gives to a player: only he controls them and they leave with him
struct QuestMountAI : public SchedulerAI
{
    QuestMountAI(Creature* creature) : SchedulerAI(creature) { }

    void OnCharmed(bool /*isNew*/) override { }
    void AttackStart(Unit* /*victim*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        scheduler.Schedule(5s, [this](TaskContext context)
        {
            if (GetRider(me))
                context.Repeat();
            else
                me->DespawnOrUnsummon();
        });
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        if (apply)
            DoCastSelf(GetFlightSpell(), true);
        else
            me->DespawnOrUnsummon(1s);
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }

protected:
    virtual uint32 GetFlightSpell() const = 0;
};

/*######
## 5870 - Fireside Chat
######*/

struct FiresideChatPartner
{
    uint32 Entry;
    uint32 CreditSpell;
};

FiresideChatPartner constexpr FiresideChatPartners[] =
{
    { NPC_DORDAEN_NIGHTWEAVER, 101170 },
    { NPC_JAROD_SHADOWSONG,    101173 },
    { NPC_MALFURION_STORMRAGE, 101174 },
    { NPC_MATOCLAW,            101175 },
    { NPC_THISALEE_CROW,       101176 },
    { NPC_ARTHORN_WINDSONG,    101177 },
    { NPC_DELDREN_RAVENELM,    101179 },
    { NPC_TALDRIS_MOONFALL,    101182 }
};

// 52134, 52135, 52444, 52669, 52824, 52921, 52986, 53259
struct npc_molten_front_fireside_chat : public SchedulerAI
{
    npc_molten_front_fireside_chat(Creature* creature) : SchedulerAI(creature) { }

    // The spells of the criteria are not part of the client data, therefore the credit is given directly
    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        for (FiresideChatPartner const& partner : FiresideChatPartners)
            if (partner.Entry == me->GetEntry())
                player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, partner.CreditSpell, 0, 0, me);

        return false;
    }
};

/*######
## 5867 - Flawless Victory
######*/

// 52552 - Molten Behemoth
struct npc_molten_behemoth : public SchedulerAI
{
    npc_molten_behemoth(Creature* creature) : SchedulerAI(creature) { }

    void Reset() override
    {
        scheduler.CancelAll();
        _attackers.clear();
        _hitPlayers.clear();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        scheduler.Schedule(6s, 9s, [this](TaskContext context)
        {
            DoCastVictim(SPELL_FIERY_BOULDER);
            context.Repeat(12s, 16s);
        }).Schedule(12s, 15s, [this](TaskContext context)
        {
            DoCastSelf(SPELL_BURNING_STOMP);
            context.Repeat(16s, 20s);
        });
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_SPECIAL_ATTACK_HIT)
            _hitPlayers.insert(guid);
    }

    void DamageTaken(Unit* attacker, uint32& /*damage*/) override
    {
        if (Player* player = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr)
            _attackers.insert(player->GetGUID());
    }

    void JustDied(Unit* /*killer*/) override
    {
        scheduler.CancelAll();
        if (_attackers.size() != 1)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, *_attackers.begin());
        if (player && _hitPlayers.find(player->GetGUID()) == _hitPlayers.end())
            player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, CREDIT_FLAWLESS_VICTORY, 0, 0, me);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        scheduler.Update(diff);

        if (!me->HasUnitState(UNIT_STATE_CASTING))
            DoMeleeAttackIfReady();
    }

private:
    GuidSet _attackers;
    GuidSet _hitPlayers;
};

/*######
## 5872 - King of the Spider-Hill
######*/

// 52981 - Cinderweb Spinner. Its web is the only way up to the next pillar of the Widow's Clutch.
struct npc_cinderweb_spinner_molten_front : public SchedulerAI
{
    npc_cinderweb_spinner_molten_front(Creature* creature) : SchedulerAI(creature)
    {
        SetCombatMovement(false);
    }

    void Reset() override
    {
        scheduler.CancelAll();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        scheduler.Schedule(1s, [this](TaskContext context)
        {
            if (Unit* victim = me->GetVictim())
                if (!me->IsWithinMeleeRange(victim))
                    DoCast(victim, SPELL_ENTANGLING_WEB);
            context.Repeat(8s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        scheduler.Update(diff);

        if (!me->HasUnitState(UNIT_STATE_CASTING))
            DoMeleeAttackIfReady();
    }
};

// 97959 - Entangling Web
class spell_molten_front_entangling_web : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_ENTANGLING_WEB_JUMP });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        Unit* caster = GetCaster();
        if (caster && caster->IsAlive())
            GetTarget()->CastSpell(caster, SPELL_ENTANGLING_WEB_JUMP, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_molten_front_entangling_web::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 6927 - highest point of the Widow's Clutch
class at_molten_front_widows_clutch_top : public AreaTriggerScript
{
public:
    at_molten_front_widows_clutch_top() : AreaTriggerScript("at_molten_front_widows_clutch_top") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
    {
        // The top has to be climbed, nobody may land on it with the Trained Fire Hawk
        if (player->IsAlive() && !player->GetVehicle() && !player->IsFlying())
            GameEvents::TriggerForPlayer(GAME_EVENT_TOP_OF_THE_CLUTCH, player);
        return true;
    }
};

/*######
## 5862 - Ludicrous Speed (quest 29147 - Call the Flock)
######*/

struct FlockBird
{
    uint32 Entry;
    uint32 JoinSpell;
    uint32 SoarStacks;
};

FlockBird constexpr FlockBirds[] =
{
    { NPC_ALPINE_SONGBIRD, SPELL_CALL_THE_FLOCK_SONGBIRD, 1  },
    { NPC_FOREST_OWL,      SPELL_CALL_THE_FLOCK_OWL,      5  },
    { NPC_GOLDWING_HAWK,   SPELL_CALL_THE_FLOCK_HAWK,     15 }
};

float constexpr CallTheFlockRange = 30.0f;
uint32 constexpr LudicrousSpeedStacks = 65;

// 52597 - Wings of Aviana
struct npc_wings_of_aviana_call_the_flock : public QuestMountAI
{
    npc_wings_of_aviana_call_the_flock(Creature* creature) : QuestMountAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        QuestMountAI::IsSummonedBy(summoner);
        scheduler.Schedule(10s, [this](TaskContext context)
        {
            if (Player* rider = GetRider(me))
                if (rider->GetZoneId() != ZONE_MOUNT_HYJAL)
                    rider->ExitVehicle();
            context.Repeat();
        });
    }

    void CallTheFlock(Player* rider)
    {
        if (rider->GetQuestStatus(QUEST_CALL_THE_FLOCK) != QUEST_STATUS_INCOMPLETE)
            return;

        Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_CALL_THE_FLOCK);
        for (FlockBird const& flockBird : FlockBirds)
        {
            // a kind of which there are enough neither joins nor gives more speed
            int32 missing = 0;
            for (uint8 i = 0; i < QUEST_OBJECTIVES_COUNT; ++i)
                if (quest->RequiredNpcOrGo[i] == int32(flockBird.Entry))
                    missing = int32(quest->RequiredNpcOrGoCount[i]) - int32(rider->GetReqKillOrCastCurrentCount(QUEST_CALL_THE_FLOCK, flockBird.Entry));

            std::vector<Creature*> birds;
            me->GetCreatureListWithEntryInGrid(birds, flockBird.Entry, CallTheFlockRange);
            for (Creature* bird : birds)
            {
                if (missing <= 0)
                    break;

                if (bird->IsSummon() || !bird->IsAlive())
                    continue;

                --missing;
                bird->DespawnOrUnsummon(0ms, 45s);
                rider->CastSpell(rider, flockBird.JoinSpell, true);
                AddSoar(rider, flockBird.SoarStacks);
            }
        }
    }

protected:
    uint32 GetFlightSpell() const override { return SPELL_CALL_THE_FLOCK_FLIGHT; }

private:
    void AddSoar(Player* rider, uint32 stacks)
    {
        Aura* soar = me->GetAura(SPELL_SOAR);
        if (!soar)
        {
            rider->CastSpell(me, SPELL_SOAR, true);
            soar = me->GetAura(SPELL_SOAR);
            --stacks;
        }

        if (!soar)
            return;

        if (stacks)
            soar->ModStackAmount(stacks);

        if (soar->GetStackAmount() >= LudicrousSpeedStacks)
            DoCastSelf(SPELL_SOAR_ACHIEVEMENT, true);
    }
};

// 97240 - Call the Flock
class spell_call_the_flock : public SpellScript
{
    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        Unit* mount = caster->GetVehicleBase() ? caster->GetVehicleBase() : caster;
        if (Creature* wings = mount->ToCreature())
            if (Player* rider = GetRider(wings))
                if (npc_wings_of_aviana_call_the_flock* ai = dynamic_cast<npc_wings_of_aviana_call_the_flock*>(wings->AI()))
                    ai->CallTheFlock(rider);
    }

    void Register() override
    {
        AfterCast.Register(&spell_call_the_flock::HandleAfterCast);
    }
};

// 52594, 52595, 52596 - birds in the air above the Regrowth and those that have joined a player
struct npc_call_the_flock_bird : public SchedulerAI
{
    npc_call_the_flock_bird(Creature* creature) : SchedulerAI(creature) { }

    void InitializeAI() override
    {
        SchedulerAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void JustAppeared() override
    {
        // The hawks keep their height, they fly the widest circles
        if (!me->IsSummon())
            me->GetMotionMaster()->MoveCirclePath(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(),
                me->GetEntry() == NPC_GOLDWING_HAWK ? 18.0f : 8.0f, roll_chance_i(50), 12, 6.0f);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Unit* leader = summoner->GetVehicleBase() ? summoner->GetVehicleBase() : summoner;
        me->GetMotionMaster()->MoveFollow(leader, frand(3.0f, 7.0f), frand(float(M_PI) * 0.6f, float(M_PI) * 1.4f));
        scheduler.Schedule(5s, [this, guid = leader->GetGUID()](TaskContext context)
        {
            if (ObjectAccessor::GetUnit(*me, guid))
                context.Repeat();
            else
                me->DespawnOrUnsummon();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }
};

/*######
## 5874 - Death From Above (quest 29290 - Fire in the Skies)
######*/

struct FireInTheSkiesTarget
{
    uint32 Entry;
    uint32 CreditSpell;
    uint8 DayGroup;
};

// Only three of the six appear on one day
FireInTheSkiesTarget constexpr FireInTheSkiesTargets[] =
{
    { NPC_RAGEPYRE,    101098, 1 },
    { NPC_BLAZEFURY,   101097, 1 },
    { NPC_FLASHFIRE,   101099, 0 },
    { NPC_HATESPARK,   101100, 0 },
    { NPC_HEATFLAYER,  101101, 0 },
    { NPC_SINGESLAYER, 101103, 1 }
};

Position const FurnaceHawkPost = { 1250.0f, 517.0f, 59.8f, 0.0f };

static void CreditBombedElemental(Unit* fireHawk, Unit* victim)
{
    Creature* hawk = fireHawk ? fireHawk->ToCreature() : nullptr;
    Player* rider = hawk ? GetRider(hawk) : nullptr;
    if (!rider || !victim)
        return;

    for (FireInTheSkiesTarget const& target : FireInTheSkiesTargets)
        if (target.Entry == victim->GetEntry())
            rider->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_BE_SPELL_TARGET, target.CreditSpell, 0, 0, victim);
}

// 53300 - Trained Fire Hawk
struct npc_trained_fire_hawk : public QuestMountAI
{
    npc_trained_fire_hawk(Creature* creature) : QuestMountAI(creature) { }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        QuestMountAI::PassengerBoarded(passenger, seatId, apply);
        if (apply || passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        // The hawk brings its rider back to the Furnace, wherever the ride ends. Not inside of the vehicle code
        scheduler.Schedule(100ms, [this, guid = passenger->GetGUID()](TaskContext /*context*/)
        {
            Player* rider = ObjectAccessor::GetPlayer(*me, guid);
            if (rider && rider->IsAlive() && !rider->GetVehicle() && !rider->IsBeingTeleported() && rider->GetExactDist(FurnaceHawkPost) > 30.0f)
                rider->NearTeleportTo(FurnaceHawkPost);
        });
    }

protected:
    uint32 GetFlightSpell() const override { return SPELL_FIRE_HAWK_FLIGHT; }
};

// 54252, 54253, 54254, 54255, 54256, 54257
struct npc_fire_in_the_skies_firelord : public SchedulerAI
{
    npc_fire_in_the_skies_firelord(Creature* creature) : SchedulerAI(creature) { }

    void InitializeAI() override
    {
        SchedulerAI::InitializeAI();
        SetCombatMovement(false);
        scheduler.Schedule(0s, [this](TaskContext context)
        {
            uint8 const today = uint8((GameTime::GetGameTime() / DAY) % 2);
            for (FireInTheSkiesTarget const& target : FireInTheSkiesTargets)
                if (target.Entry == me->GetEntry())
                    me->SetVisible(target.DayGroup == today);
            context.Repeat(60s);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }
};

// 99587 - Fire Seeds
class spell_fire_hawk_fire_seeds : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FIRE_SEEDS_DAMAGE });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            if (Unit* caster = GetCaster())
                caster->CastSpell(GetTarget(), SPELL_FIRE_SEEDS_DAMAGE, true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_fire_hawk_fire_seeds::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 99589 - Fire Seeds
class spell_fire_hawk_fire_seeds_damage : public SpellScript
{
    void HandleAfterHit()
    {
        CreditBombedElemental(GetCaster(), GetHitUnit());
    }

    void Register() override
    {
        AfterHit.Register(&spell_fire_hawk_fire_seeds_damage::HandleAfterHit);
    }
};

// 99707 - Fire Blast
class spell_fire_hawk_fire_blast : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FIRE_SEEDS_AURA, SPELL_FIRE_SEEDS_DAMAGE });
    }

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        CreditBombedElemental(GetCaster(), target);
        if (!target->HasAura(SPELL_FIRE_SEEDS_AURA))
            return;

        // The seeds explode at once when they are hit
        target->RemoveAurasDueToSpell(SPELL_FIRE_SEEDS_AURA);
        GetCaster()->CastSpell(target, SPELL_FIRE_SEEDS_DAMAGE, true);
    }

    void Register() override
    {
        AfterHit.Register(&spell_fire_hawk_fire_blast::HandleAfterHit);
    }
};

// 99674 - Return to the Furnace
class spell_fire_hawk_return_to_furnace : public SpellScript
{
    void HandleAfterCast()
    {
        Unit* caster = GetCaster();
        Unit* mount = caster->GetVehicleBase() ? caster->GetVehicleBase() : caster;
        if (Creature* hawk = mount->ToCreature())
            if (Player* rider = GetRider(hawk))
            {
                rider->ExitVehicle(&FurnaceHawkPost);
                rider->NearTeleportTo(FurnaceHawkPost);
            }
    }

    void Register() override
    {
        AfterCast.Register(&spell_fire_hawk_return_to_furnace::HandleAfterCast);
    }
};

/*######
## 5860, 4959 - jousting on one of Aviana's Guardians (quests 25544 - Wave Two, 29177 - Vigilance on Wings)
######*/

float constexpr JoustRange = 9.0f;
float constexpr EggRange = 7.0f;

// 40720, 40723 - Aviana's Guardian. It waits on its perch for everybody: back to it as soon as the rider has left
struct npc_avianas_guardian_joust : public SchedulerAI
{
    npc_avianas_guardian_joust(Creature* creature) : SchedulerAI(creature) { }

    void OnCharmed(bool /*isNew*/) override { }
    void AttackStart(Unit* /*victim*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!apply && passenger->GetTypeId() == TYPEID_PLAYER && me->IsAlive())
        {
            // Nobody else may board it before it is gone
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            me->DespawnOrUnsummon(2s, 10s);
        }
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 40762 - Firelands Egg. The rider of a guardian does not trigger MoveInLineOfSight, so that the egg has to look for the players itself
struct npc_firelands_egg_joust : public SchedulerAI
{
    npc_firelands_egg_joust(Creature* creature) : SchedulerAI(creature) { }

    void JustAppeared() override
    {
        scheduler.CancelAll();
        scheduler.Schedule(500ms, [this](TaskContext context)
        {
            bool broken = false;
            std::vector<Player*> players;
            me->GetPlayerListInGrid(players, EggRange);
            for (Player* player : players)
            {
                if (!player->IsAlive() || player->GetQuestStatus(QUEST_EGG_WAVE) != QUEST_STATUS_INCOMPLETE)
                    continue;

                player->KilledMonsterCredit(NPC_FIRELANDS_EGG, me->GetGUID());
                broken = true;
            }

            if (broken)
                me->DespawnOrUnsummon(500ms, 60s);
            else
                context.Repeat(500ms);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }
};

// 40650 - Twilight Firebird, carries a Twilight Lancer
struct npc_twilight_firebird_joust : public SchedulerAI
{
    npc_twilight_firebird_joust(Creature* creature) : SchedulerAI(creature) { }

    void InitializeAI() override
    {
        SchedulerAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void JustAppeared() override
    {
        scheduler.CancelAll();
        me->GetMotionMaster()->MoveCirclePath(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), 10.0f, roll_chance_i(50), 12);
        scheduler.Schedule(2s, [this](TaskContext context)
        {
            if (!CheckCollision())
                context.Repeat(300ms);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }

private:
    // True as soon as the lancer has fallen
    bool CheckCollision()
    {
        Vehicle* vehicle = me->GetVehicleKit();
        Unit* passenger = vehicle ? vehicle->GetPassenger(0) : nullptr;
        Creature* lancer = passenger ? passenger->ToCreature() : nullptr;
        if (!lancer || !lancer->IsAlive())
            return false;

        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, JoustRange);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !player->HasItemOrGemWithIdEquipped(ITEM_TWILIGHT_FIRELANCE, 1))
                continue;

            // The players use a guardian or their own flying mount
            if (!player->GetVehicle() && !player->IsFlying())
                continue;

            if (player->GetQuestStatus(QUEST_WAVE_TWO) != QUEST_STATUS_INCOMPLETE && player->GetQuestStatus(QUEST_VIGILANCE_ON_WINGS) != QUEST_STATUS_INCOMPLETE)
                continue;

            player->KilledMonsterCredit(NPC_TWILIGHT_LANCER, lancer->GetGUID());
            lancer->KillSelf();
            me->DespawnOrUnsummon(2s, 30s);
            return true;
        }

        return false;
    }
};
// 52834 - Wounded Hyjal Defender (quest 29138): any healing by a player gets him on his feet, he runs back to Malfurion's Breach
Position const MalfurionsBreachPos = { 1018.28f, 390.47f, 42.24f };

struct npc_wounded_hyjal_defender : public SchedulerAI
{
    npc_wounded_hyjal_defender(Creature* creature) : SchedulerAI(creature), _healed(false) { }

    void Reset() override
    {
        scheduler.CancelAll();
        _healed = false;
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        me->SetHealth(me->CountPctFromMaxHealth(urand(25, 45)));
        me->SetStandState(UNIT_STAND_STATE_DEAD);
        me->CastSpell(me, SPELL_BURNS, true);
        me->CastSpell(me, SPELL_HEALING_TRACKER, true);
    }

    void HealReceived(Unit* healer, uint32& /*heal*/) override
    {
        Player* player = healer ? healer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        if (_healed || !player)
            return;

        _healed = true;
        me->CastSpell(player, SPELL_HEALED_DEFENDER_CREDIT, true);
        me->RemoveAurasDueToSpell(SPELL_BURNS);
        me->RemoveAurasDueToSpell(SPELL_HEALING_TRACKER);

        ObjectGuid guid = player->GetGUID();
        scheduler.Schedule(1s, [this, guid](TaskContext context)
        {
            switch (context.GetRepeatCounter())
            {
                case 0:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    context.Repeat(1500ms);
                    break;
                case 1:
                    if (Player* helper = ObjectAccessor::GetPlayer(*me, guid))
                        me->SetFacingToObject(helper);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_SALUTE);
                    context.Repeat(2500ms);
                    break;
                case 2:
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(0, MalfurionsBreachPos);
                    me->DespawnOrUnsummon(8 * IN_MILLISECONDS);
                    break;
            }
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }

private:
    bool _healed;
};
}

void AddSC_molten_front()
{
    using namespace MoltenFront;
    RegisterCreatureAI(npc_molten_front_fireside_chat);
    RegisterCreatureAI(npc_molten_behemoth);
    RegisterCreatureAI(npc_cinderweb_spinner_molten_front);
    RegisterSpellScript(spell_molten_front_entangling_web);
    new at_molten_front_widows_clutch_top();
    RegisterCreatureAI(npc_wings_of_aviana_call_the_flock);
    RegisterSpellScript(spell_call_the_flock);
    RegisterCreatureAI(npc_call_the_flock_bird);
    RegisterCreatureAI(npc_trained_fire_hawk);
    RegisterCreatureAI(npc_fire_in_the_skies_firelord);
    RegisterSpellScript(spell_fire_hawk_fire_seeds);
    RegisterSpellScript(spell_fire_hawk_fire_seeds_damage);
    RegisterSpellScript(spell_fire_hawk_fire_blast);
    RegisterSpellScript(spell_fire_hawk_return_to_furnace);
    RegisterCreatureAI(npc_avianas_guardian_joust);
    RegisterCreatureAI(npc_firelands_egg_joust);
    RegisterCreatureAI(npc_twilight_firebird_joust);
    RegisterCreatureAI(npc_wounded_hyjal_defender);
}
