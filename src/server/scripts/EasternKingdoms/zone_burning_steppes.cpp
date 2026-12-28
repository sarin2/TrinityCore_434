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
 * The campaign of John J. Keeshan and Ariok against the Blackrock orcs: the disguise, the sabotage of the Black Tooth Hovel, the blackrock
 * cudgel, the companions at the side of the player and the assault on Dreadmaul Rock.
 *
 * Both factions play the same quests with different numbers, so most lists of this file hold an Alliance and a Horde entry.
 */

#include "ScriptMgr.h"
#include "Creature.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GossipDef.h"
#include "Map.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <unordered_map>

namespace BurningSteppes
{
enum Zones
{
    ZONE_BURNING_STEPPES                        = 46,
    AREA_DREADMAUL_ROCK                         = 249,
    AREA_RUINS_OF_THAURISSAN                    = 250,
    AREA_BLACKROCK_PASS                         = 2417,
    AREA_SLITHER_ROCK                           = 2419,
    AREA_DRACODAR                               = 2420,
    AREA_FIREGUT_FURNACE                        = 5655,
    AREA_SKULL_WARREN                           = 5656,
    AREA_VALLEY_OF_ASH                          = 5677
};

enum Quests
{
    QUEST_PERFECT_COSTUME_ORC_A                 = 28202,
    QUEST_PERFECT_COSTUME_OGRE_A                = 28203,
    QUEST_PERFECT_COSTUME_GOBLIN_A              = 28204,
    QUEST_PERFECT_COSTUME_TROLL_A               = 28205,
    QUEST_INTO_THE_HOVEL_A                      = 28239,
    QUEST_GRUNT_WORK_A                          = 28245,
    QUEST_STRATEGIC_CUTS_A                      = 28246,
    QUEST_LAW_AND_LASH_A                        = 28278,
    QUEST_ABUSE_OF_POWER_A                      = 28279,
    QUEST_ENOUGH_DAMAGE_A                       = 28286,
    QUEST_BLOOD_TOUR_A                          = 28314,
    QUEST_DRACONIC_VANGUARD_A                   = 28315,
    QUEST_DEAL_WITH_A_DRAGON_A                  = 28316,
    QUEST_DELIVERY_FOR_THORGIZOG_A              = 28317,
    QUEST_DELIVERY_FOR_NEERALAK_A               = 28318,
    QUEST_DELIVERY_FOR_XILUN_A                  = 28319,
    QUEST_ASSAULT_ON_DREADMAUL_ROCK_A           = 28320,
    QUEST_PLACING_THE_PAWNS_A                   = 28326,
    QUEST_LOCKED_AND_LOADED_A                   = 28327,

    QUEST_PERFECT_COSTUME_ORC_H                 = 28428,
    QUEST_PERFECT_COSTUME_OGRE_H                = 28429,
    QUEST_PERFECT_COSTUME_GOBLIN_H              = 28430,
    QUEST_PERFECT_COSTUME_TROLL_H               = 28431,
    QUEST_INTO_THE_HOVEL_H                      = 28432,
    QUEST_GRUNT_WORK_H                          = 28433,
    QUEST_STRATEGIC_CUTS_H                      = 28434,
    QUEST_LAW_AND_LASH_H                        = 28439,
    QUEST_ABUSE_OF_POWER_H                      = 28440,
    QUEST_ENOUGH_DAMAGE_H                       = 28441,
    QUEST_BLOOD_TOUR_H                          = 28446,
    QUEST_DRACONIC_VANGUARD_H                   = 28447,
    QUEST_DEAL_WITH_A_DRAGON_H                  = 28448,
    QUEST_PLACING_THE_PAWNS_H                   = 28449,
    QUEST_DELIVERY_FOR_THORGIZOG_H              = 28450,
    QUEST_DELIVERY_FOR_NEERALAK_H               = 28451,
    QUEST_DELIVERY_FOR_XILUN_H                  = 28452,
    QUEST_LOCKED_AND_LOADED_H                   = 28453,
    QUEST_ASSAULT_ON_DREADMAUL_ROCK_H           = 28454
};

enum Creatures
{
    NPC_BLACKROCK_SOLDIER                       = 7025,
    NPC_BLACKROCK_SORCERER                      = 7026,
    NPC_BLACKROCK_SLAYER                        = 7027,
    NPC_BLACKROCK_WORG                          = 7055,
    NPC_GORLOP                                  = 9176,
    NPC_THELARON_DIRENEEDLE                     = 48001,
    NPC_WORGMISTRESS_OTHANA                     = 48099,
    NPC_VOODOOIST_TIMAN                         = 48100,
    NPC_BLACKROCK_WAR_KODO                      = 48111,
    NPC_SMOLDERTHORN_SHAMAN                     = 48118,
    NPC_SMOLDERTHORN_ASSASSIN                   = 48119,
    NPC_FIREGUT_REAVER                          = 48120,
    NPC_FIREGUT_FLAMESPEAKER                    = 48121,
    NPC_BLACKROCK_SERGEANT                      = 48201,

    NPC_KEESHAN_COMPANION                       = 48345,
    NPC_KEESHAN_QUEST_COMPANION                 = 48346,
    NPC_TROTEMAN_COMPANION                      = 48347,
    NPC_ARIOK_COMPANION                         = 48566,
    NPC_ARIOK_QUEST_COMPANION                   = 48567,
    NPC_EITRIGG_COMPANION                       = 48570,

    NPC_XILUN                                   = 48370,
    NPC_NEERALAK                                = 48371,
    NPC_THORGIZOG                               = 48372,
    NPC_EVENT_CAMERA                            = 48373,
    NPC_HELLMONDATH                             = 48409,

    CREDIT_COSTUME                              = 47910,
    CREDIT_KODO                                 = 48112,
    CREDIT_SERGEANT                             = 48210
};

enum Items
{
    ITEM_BLACKROCK_DISGUISE                     = 63357,
    ITEM_BLACKROCK_CUDGEL                       = 63390
};

enum Spells
{
    SPELL_PARACHUTE                             = 45472,

    SPELL_ORC_DISGUISE_MALE                     = 89253,
    SPELL_ORC_DISGUISE_FEMALE                   = 89254,
    SPELL_OGRE_DISGUISE_MALE                    = 89255,
    SPELL_OGRE_DISGUISE_FEMALE                  = 89256,
    SPELL_GOBLIN_DISGUISE_MALE                  = 89257,
    SPELL_GOBLIN_DISGUISE_FEMALE                = 89258,
    SPELL_TROLL_DISGUISE_MALE                   = 89259,
    SPELL_TROLL_DISGUISE_FEMALE                 = 89260,
    SPELL_BLACKROCK_DISGUISE                    = 89261,
    SPELL_UNMASK                                = 89596,

    SPELL_KEESHAN_GUARDIAN                      = 89868,
    SPELL_KEESHAN_QUEST_GUARDIAN                = 89869,
    SPELL_TROTEMAN_GUARDIAN                     = 89871,
    SPELL_ARIOK_GUARDIAN                        = 90482,
    SPELL_ARIOK_QUEST_GUARDIAN                  = 90483,
    SPELL_EITRIGG_GUARDIAN                      = 90485,
    SPELL_BLOODTHIRST                           = 79877,
    SPELL_SLAM                                  = 79881,

    SPELL_GROUND_SMASH                          = 12734,
    SPELL_KNOCK_AWAY                            = 10101,
    SPELL_THRASH                                = 12787,
    SPELL_HEX                                   = 89459,
    SPELL_SHRINK                                = 15802,
    SPELL_DRAIN_LIFE                            = 17173,
    SPELL_POISON_BOLT                           = 21067,
    SPELL_KODO_STOMP                            = 6266,

    SPELL_AODR_CINEMATIC                        = 89947,
    SPELL_SMOKY_NEERALAK                        = 89966,
    SPELL_ARMS_BEHIND_BACK                      = 89967,
    SPELL_SUMMON_OBSIDIAN_DRAGON                = 90069,
    SPELL_OBSIDIAN_DRAGON_FLIGHT                = 90071
};

// broadcast_text
enum Texts
{
    TEXT_TOO_FEW_HIDES                          = 48235,
    TEXT_TOO_MUCH_MUD                           = 48236,
    TEXT_TOO_MANY_HIDES                         = 48237,
    TEXT_MORE_MUD                               = 48238,
    TEXT_MORE_THREAD                            = 48239,
    TEXT_TOO_MUCH_THREAD                        = 48240,
    TEXT_PERFECT                                = 48241,

    TEXT_OTHANA_WHIP_1                          = 48319,
    TEXT_OTHANA_WHIP_5                          = 48323,
    TEXT_OTHANA_STABBED                         = 48325,
    TEXT_OTHANA_WORGS                           = 48326,
    TEXT_OTHANA_DEATH                           = 48327,
    TEXT_TIMAN_STABBED                          = 48328,
    TEXT_TIMAN_HEX                              = 48329,
    TEXT_GORLOP_STABBED                         = 48330,
    TEXT_GORLOP_HOT_LAVA                        = 48334,
    TEXT_GORLOP_OTHER_LAVA                      = 48335,

    TEXT_CUDGEL_SPOTTED_1                       = 48424,
    TEXT_CUDGEL_SPOTTED_4                       = 48427,
    TEXT_CUDGEL_SORRY_1                         = 48428,
    TEXT_CUDGEL_SORRY_4                         = 48431,
    TEXT_YOU_ARE_SPOTTED                        = 48432,
    TEXT_YOU_ARE_UNMASKED                       = 48433,
    TEXT_SERGEANT_1                             = 48434,
    TEXT_SERGEANT_4                             = 48437,
    TEXT_DISGUISE_FELL_OFF                      = 48751,

    TEXT_RETURN_TO_DREADMAUL                    = 48653,
    TEXT_BLACKROCK_PANIC                        = 48656,
    TEXT_MEANWHILE                              = 48658
};

bool IsActive(Player const* player, uint32 questId)
{
    QuestStatus const status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------------
// A Perfect Costume: the player takes hides, mud and thread from the table of Thelaron, who judges the choice
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum CostumeMenus
{
    MENU_TABLE_HIDES                            = 12372,
    MENU_TABLE_MUD                              = 12373,
    MENU_TABLE_THREAD                           = 12374,
    MENU_THELARON                               = 12376,

    MAX_COSTUME_PARTS                           = 3
};

struct CostumeRecipe
{
    uint32 Quests[2];
    std::array<uint8, MAX_COSTUME_PARTS> Parts; // hides, mud, thread
};

CostumeRecipe const CostumeRecipes[] =
{
    { { QUEST_PERFECT_COSTUME_ORC_A,    QUEST_PERFECT_COSTUME_ORC_H    }, { { 2, 4, 2 } } },
    { { QUEST_PERFECT_COSTUME_OGRE_A,   QUEST_PERFECT_COSTUME_OGRE_H   }, { { 4, 1, 3 } } },
    { { QUEST_PERFECT_COSTUME_GOBLIN_A, QUEST_PERFECT_COSTUME_GOBLIN_H }, { { 1, 3, 4 } } },
    { { QUEST_PERFECT_COSTUME_TROLL_A,  QUEST_PERFECT_COSTUME_TROLL_H  }, { { 3, 2, 1 } } }
};

// 206947 - Tailor's Table
struct go_burning_steppes_tailors_table : public GameObjectAI
{
    go_burning_steppes_tailors_table(GameObject* go) : GameObjectAI(go) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId >= MENU_TABLE_HIDES && menuId <= MENU_TABLE_THREAD && gossipListId < 4)
            if (Creature* thelaron = me->FindNearestCreature(NPC_THELARON_DIRENEEDLE, 50.0f))
                thelaron->AI()->SetGUID(player->GetGUID(), int32((menuId - MENU_TABLE_HIDES) * 10 + gossipListId + 1));

        // The menu goes on to the next part
        return false;
    }
};

// 48001 - Thelaron Direneedle
struct npc_burning_steppes_thelaron : public ScriptedAI
{
    npc_burning_steppes_thelaron(Creature* creature) : ScriptedAI(creature) { }

    // part * 10 + amount
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        uint32 const part = uint32(id) / 10;
        if (part < MAX_COSTUME_PARTS)
            _choices[guid][part] = uint8(id % 10);
    }

    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != MENU_THELARON)
            return false;

        CloseGossipMenuFor(player);

        for (CostumeRecipe const& recipe : CostumeRecipes)
            for (uint32 questId : recipe.Quests)
                if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                {
                    uint32 const text = Judge(_choices[player->GetGUID()], recipe.Parts);
                    _choices.erase(player->GetGUID());
                    me->Say(text, player);
                    if (text == TEXT_PERFECT)
                        player->KilledMonsterCredit(CREDIT_COSTUME);

                    return true;
                }

        return true;
    }

private:
    static uint32 Judge(std::array<uint8, MAX_COSTUME_PARTS> const& choice, std::array<uint8, MAX_COSTUME_PARTS> const& recipe)
    {
        static constexpr uint32 Texts[MAX_COSTUME_PARTS][2] =
        {
            { TEXT_TOO_FEW_HIDES, TEXT_TOO_MANY_HIDES  },
            { TEXT_MORE_MUD,      TEXT_TOO_MUCH_MUD    },
            { TEXT_MORE_THREAD,   TEXT_TOO_MUCH_THREAD }
        };

        for (uint32 part = 0; part < MAX_COSTUME_PARTS; ++part)
            if (choice[part] != recipe[part])
                return Texts[part][choice[part] > recipe[part] ? 1 : 0];

        return TEXT_PERFECT;
    }

    std::unordered_map<ObjectGuid, std::array<uint8, MAX_COSTUME_PARTS>> _choices;
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// The Blackrock Disguise
// ---------------------------------------------------------------------------------------------------------------------------------------------
uint32 GetDisguiseLook(Player const* player)
{
    bool const female = player->getGender() == GENDER_FEMALE;
    switch (player->getRace())
    {
        case RACE_HUMAN:
        case RACE_DWARF:
        case RACE_ORC:
        case RACE_UNDEAD_PLAYER:
            return female ? SPELL_ORC_DISGUISE_FEMALE : SPELL_ORC_DISGUISE_MALE;
        case RACE_DRAENEI:
        case RACE_WORGEN:
        case RACE_TAUREN:
            return female ? SPELL_OGRE_DISGUISE_FEMALE : SPELL_OGRE_DISGUISE_MALE;
        case RACE_GNOME:
        case RACE_GOBLIN:
            return female ? SPELL_GOBLIN_DISGUISE_FEMALE : SPELL_GOBLIN_DISGUISE_MALE;
        default:
            return female ? SPELL_TROLL_DISGUISE_FEMALE : SPELL_TROLL_DISGUISE_MALE;
    }
}

// 89261 - Blackrock Disguise
class spell_burning_steppes_blackrock_disguise : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->CastSpell(player, GetDisguiseLook(player), true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        for (uint32 spellId = SPELL_ORC_DISGUISE_MALE; spellId <= SPELL_TROLL_DISGUISE_FEMALE; ++spellId)
            player->RemoveAurasDueToSpell(spellId);

        if (player->IsInWorld() && GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::ByCancel | AuraRemoveFlags::ByDeath))
            player->Whisper(TEXT_DISGUISE_FELL_OFF, player, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_burning_steppes_blackrock_disguise::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_burning_steppes_blackrock_disguise::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 89596 - Unmask
class spell_burning_steppes_unmask : public AuraScript
{
    // Hostile to players and to nobody else. The disguise makes the player a friend of the faction of the Blackrock orcs
    static constexpr uint32 FACTION_SPOTTED_THE_PLAYER = 575;

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        Unit* caster = GetCaster();
        if (!player || !caster || !player->HasAura(SPELL_BLACKROCK_DISGUISE))
            return;

        caster->Whisper(TEXT_YOU_ARE_SPOTTED, player, true);

        if (Creature* creature = caster->ToCreature())
        {
            creature->SetFaction(FACTION_SPOTTED_THE_PLAYER);
            if (creature->IsAIEnabled())
                creature->AI()->AttackStart(player);
        }
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* caster = GetCaster();
        if (caster && caster->GetTypeId() == TYPEID_UNIT)
            caster->RestoreFaction();
    }

    // The disguise is only saved by the death of the one who has seen through it
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        Unit* caster = GetCaster();
        if (!player || !caster || !caster->IsAlive() || !player->HasAura(SPELL_BLACKROCK_DISGUISE))
            return;

        player->RemoveAurasDueToSpell(SPELL_BLACKROCK_DISGUISE);
        caster->Whisper(TEXT_YOU_ARE_UNMASKED, player, true);

        if (Creature* creature = caster->ToCreature())
            if (creature->IsAIEnabled() && creature->IsWithinDist(player, 40.0f))
                creature->AI()->AttackStart(player);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_burning_steppes_unmask::HandleApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic.Register(&spell_burning_steppes_unmask::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
        AfterEffectRemove.Register(&spell_burning_steppes_unmask::HandleRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// The cudgel of General Thorg'izog
// ---------------------------------------------------------------------------------------------------------------------------------------------

// 89562 - Blackrock Discipline Cudgel
class spell_burning_steppes_discipline_cudgel : public SpellScript
{
    static constexpr uint32 SPOTTED_CHANCE = 25;

    static bool IsBlackrockTroop(uint32 entry)
    {
        switch (entry)
        {
            case NPC_BLACKROCK_SOLDIER:
            case NPC_BLACKROCK_SORCERER:
            case NPC_BLACKROCK_SLAYER:
            case NPC_SMOLDERTHORN_SHAMAN:
            case NPC_SMOLDERTHORN_ASSASSIN:
            case NPC_FIREGUT_REAVER:
            case NPC_FIREGUT_FLAMESPEAKER:
            case NPC_BLACKROCK_SERGEANT:
                return true;
            default:
                return false;
        }
    }

    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || !target->IsAlive() || !IsBlackrockTroop(target->GetEntry()))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    // A quarter of the health with each blow, the armor of the victim does not count: four blows have to be enough before the disguise is lost
    void IgnoreArmor(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        uint32 const damage = target->CountPctFromMaxHealth(GetEffectValue());
        if (uint32 const reduced = Unit::CalcArmorReducedDamage(GetCaster(), target, damage, GetSpellInfo()))
            SetEffectValue(int32(std::ceil(float(GetEffectValue()) * float(damage) / float(reduced))));
    }

    void HandleHit()
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* target = GetHitCreature();
        if (!player || !target)
            return;

        bool const sergeant = target->GetEntry() == NPC_BLACKROCK_SERGEANT;
        if (!target->IsAlive())
        {
            if (sergeant)
                player->KilledMonsterCredit(CREDIT_SERGEANT);

            return;
        }

        target->SetFacingToObject(player);

        // Somebody who already tries to see through the disguise has said enough
        if (player->HasAura(SPELL_UNMASK, target->GetGUID()))
            return;

        // The sergeants are not beaten without a question
        if (sergeant || roll_chance_i(SPOTTED_CHANCE))
        {
            target->Say(sergeant ? urand(TEXT_SERGEANT_1, TEXT_SERGEANT_4) : urand(TEXT_CUDGEL_SPOTTED_1, TEXT_CUDGEL_SPOTTED_4), player);
            target->CastSpell(player, SPELL_UNMASK, true);
        }
        else
            target->Say(urand(TEXT_CUDGEL_SORRY_1, TEXT_CUDGEL_SORRY_4), player);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_burning_steppes_discipline_cudgel::CheckTarget);
        OnEffectHitTarget.Register(&spell_burning_steppes_discipline_cudgel::IgnoreArmor, EFFECT_0, SPELL_EFFECT_DAMAGE_FROM_MAX_HEALTH_PCT);
        AfterHit.Register(&spell_burning_steppes_discipline_cudgel::HandleHit);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// Strategic Cuts: three accidents
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum AccidentEvents
{
    EVENT_ACCIDENT                              = 1,
    EVENT_IDLE,
    EVENT_COMBAT_1,
    EVENT_COMBAT_2,
    EVENT_COMBAT_3,
    EVENT_COMBAT_4,

    POINT_FALL                                  = 1,
    POINT_LAVA                                  = 2,

    GUID_STABBED                                = 1
};

// Common part of Othana, Timan and Gorlop. The accident is played once for everybody, the credit is for each player who stabs the victim
struct AccidentVictimAI : public ScriptedAI
{
    AccidentVictimAI(Creature* creature) : ScriptedAI(creature), _step(0), _accident(false) { }

    void Reset() override
    {
        _events.Reset();
        _combatEvents.Reset();
        _step = 0;
        _accident = false;
        _player.Clear();
        me->SetReactState(REACT_AGGRESSIVE);
        me->SetControlled(false, UNIT_STATE_ROOT);
        ScheduleIdle();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        ScheduleCombat();
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != GUID_STABBED || !me->IsAlive())
            return;

        if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
            player->KilledMonsterCredit(me->GetEntry());

        if (_accident)
            return;

        _accident = true;
        _player = guid;
        _events.Reset();
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->SetControlled(true, UNIT_STATE_ROOT);
        _events.ScheduleEvent(EVENT_ACCIDENT, 1ms);
    }

    void AttackStart(Unit* target) override
    {
        if (!_accident)
            ScriptedAI::AttackStart(target);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_accident)
            ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_accident)
        {
            _events.Update(diff);
            if (_events.ExecuteEvent() == EVENT_ACCIDENT)
                if (uint32 delay = PlayAccident(_step++))
                    _events.ScheduleEvent(EVENT_ACCIDENT, Milliseconds(delay));

            return;
        }

        if (!UpdateVictim())
        {
            _events.Update(diff);
            if (_events.ExecuteEvent() == EVENT_IDLE)
                PlayIdle();

            return;
        }

        _combatEvents.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (uint32 eventId = _combatEvents.ExecuteEvent())
            PlayCombat(eventId);

        DoMeleeAttackIfReady();
    }

protected:
    // One step of the accident, returns the time to the next one, 0 = nothing follows
    virtual uint32 PlayAccident(uint32 step) = 0;
    virtual void ScheduleIdle() { }
    virtual void PlayIdle() { }
    virtual void ScheduleCombat() { }
    virtual void PlayCombat(uint32 /*eventId*/) { }

    EventMap _events;
    EventMap _combatEvents;
    ObjectGuid _player;
    uint32 _step;
    bool _accident;
};

// 48099 - Worgmistress Othana, eaten by the worgs she has whipped
struct npc_burning_steppes_othana : public AccidentVictimAI
{
    npc_burning_steppes_othana(Creature* creature) : AccidentVictimAI(creature) { }

    static constexpr float WORG_RANGE = 40.0f;
    static constexpr size_t MAX_WORGS = 4;

    void ScheduleIdle() override
    {
        _events.ScheduleEvent(EVENT_IDLE, 10s, 30s);
    }

    void PlayIdle() override
    {
        me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
        me->Say(urand(TEXT_OTHANA_WHIP_1, TEXT_OTHANA_WHIP_5));
        _events.ScheduleEvent(EVENT_IDLE, 30s, 60s);
    }

    uint32 PlayAccident(uint32 step) override
    {
        switch (step)
        {
            case 0:
                me->Say(TEXT_OTHANA_STABBED);
                return 3000;
            case 1:
                CallWorgs();
                return 2000;
            case 2:
                me->Say(TEXT_OTHANA_WORGS);
                WorgsBite();
                return 2000;
            case 3:
                WorgsBite();
                return 1500;
            case 4:
                me->Say(TEXT_OTHANA_DEATH);
                WorgsBite();
                return 2000;
            default:
                SendWorgsHome();
                me->KillSelf();
                return 0;
        }
    }

private:
    void CallWorgs()
    {
        _worgs.clear();

        std::vector<Creature*> worgs;
        me->GetCreatureListWithEntryInGrid(worgs, NPC_BLACKROCK_WORG, WORG_RANGE);
        worgs.erase(std::remove_if(worgs.begin(), worgs.end(), [](Creature* worg) { return !worg->IsAlive() || worg->IsInCombat(); }), worgs.end());
        std::sort(worgs.begin(), worgs.end(), [this](Creature* left, Creature* right) { return me->GetDistance(left) < me->GetDistance(right); });
        if (worgs.size() > MAX_WORGS)
            worgs.resize(MAX_WORGS);

        for (size_t i = 0; i < worgs.size(); ++i)
        {
            _worgs.push_back(worgs[i]->GetGUID());
            worgs[i]->SetWalk(false);
            worgs[i]->GetMotionMaster()->MovePoint(0, me->GetNearPosition(2.0f, float(i) * float(M_PI) / 2.0f));
        }
    }

    void WorgsBite()
    {
        for (ObjectGuid const& guid : _worgs)
            if (Creature* worg = ObjectAccessor::GetCreature(*me, guid))
            {
                worg->SetFacingToObject(me);
                worg->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_UNARMED);
            }
    }

    void SendWorgsHome()
    {
        for (ObjectGuid const& guid : _worgs)
            if (Creature* worg = ObjectAccessor::GetCreature(*me, guid))
                if (worg->IsAlive() && !worg->IsInCombat())
                    worg->GetMotionMaster()->MoveTargetedHome();

        _worgs.clear();
    }

    GuidVector _worgs;
};

// 48100 - Voodooist Timan, falls from the Pillar of Ash
struct npc_burning_steppes_timan : public AccidentVictimAI
{
    npc_burning_steppes_timan(Creature* creature) : AccidentVictimAI(creature) { }

    uint32 PlayAccident(uint32 step) override
    {
        // The ground north of the pillar
        static Position const Ground = { -8074.0f, -1869.0f, 138.1f, 0.0f };

        switch (step)
        {
            case 0:
                me->Say(TEXT_TIMAN_STABBED);
                return 1500;
            case 1:
                me->Say(TEXT_TIMAN_HEX);
                me->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST_OMNI);
                return 3000;
            case 2:
                me->SetControlled(false, UNIT_STATE_ROOT);
                me->GetMotionMaster()->MoveJump(Ground, 10.0f, 5.0f, POINT_FALL);
                return 6000;
            default:
                // Only if the end of the fall was not noticed
                if (me->IsAlive())
                    me->KillSelf();
                return 0;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_FALL && _accident && me->IsAlive())
            me->KillSelf();
    }

    void ScheduleCombat() override
    {
        _combatEvents.ScheduleEvent(EVENT_COMBAT_1, 9s);
        _combatEvents.ScheduleEvent(EVENT_COMBAT_2, 5s);
        _combatEvents.ScheduleEvent(EVENT_COMBAT_3, 15s);
        _combatEvents.ScheduleEvent(EVENT_COMBAT_4, 1ms);
    }

    void PlayCombat(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_COMBAT_1:
                if (Unit* target = SelectTarget(SELECT_TARGET_RANDOM, 0, 20.0f))
                    DoCast(target, SPELL_HEX);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_1, 24s, 27s);
                break;
            case EVENT_COMBAT_2:
                DoCastVictim(SPELL_SHRINK);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_2, 27s, 32s);
                break;
            case EVENT_COMBAT_3:
                if (HealthBelowPct(40))
                    DoCastVictim(SPELL_DRAIN_LIFE);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_3, HealthBelowPct(40) ? 23s : 3s);
                break;
            case EVENT_COMBAT_4:
                DoCastVictim(SPELL_POISON_BOLT);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_4, 3400ms, 4700ms);
                break;
            default:
                break;
        }
    }
};

// 9176 - Gorlop, walks from one lava pool to the other
struct npc_burning_steppes_gorlop : public AccidentVictimAI
{
    npc_burning_steppes_gorlop(Creature* creature) : AccidentVictimAI(creature), _pool(0) { }

    void ScheduleIdle() override
    {
        _pool = 0;
        _events.ScheduleEvent(EVENT_IDLE, 10s);
    }

    void PlayIdle() override
    {
        // The two pools, the first one is the marker of the quest
        static Position const Pools[2] =
        {
            { -8256.0f, -1722.0f, 140.4f, 0.0f },
            { -8248.0f, -1848.0f, 144.2f, 0.0f }
        };

        me->Say(TEXT_GORLOP_OTHER_LAVA);
        _pool ^= 1;
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_LAVA, Pools[_pool]);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_LAVA || _accident)
            return;

        me->SetHomePosition(me->GetPosition());
        me->Say(TEXT_GORLOP_HOT_LAVA);
        _events.RescheduleEvent(EVENT_IDLE, 10s, 20s);
    }

    uint32 PlayAccident(uint32 step) override
    {
        switch (step)
        {
            case 0:
                me->Say(TEXT_GORLOP_STABBED);
                return 3500;
            default:
                me->KillSelf();
                return 0;
        }
    }

    void ScheduleCombat() override
    {
        _combatEvents.ScheduleEvent(EVENT_COMBAT_1, 10s, 12s);
        _combatEvents.ScheduleEvent(EVENT_COMBAT_2, 17s, 21s);
        _combatEvents.ScheduleEvent(EVENT_COMBAT_3, 5s, 19s);
    }

    void PlayCombat(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_COMBAT_1:
                DoCastSelf(SPELL_GROUND_SMASH);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_1, 19s, 23s);
                break;
            case EVENT_COMBAT_2:
                DoCastVictim(SPELL_KNOCK_AWAY);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_2, 39s, 44s);
                break;
            case EVENT_COMBAT_3:
                DoCastSelf(SPELL_THRASH);
                _combatEvents.ScheduleEvent(EVENT_COMBAT_3, 7s, 12s);
                break;
            default:
                break;
        }
    }

    void JustReachedHome() override
    {
        _events.RescheduleEvent(EVENT_IDLE, 10s, 20s);
    }

private:
    uint32 _pool;
};

// 89447 - Razor-Sharp Scorpid Barb
class spell_burning_steppes_scorpid_barb : public SpellScript
{
    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || !target->IsAlive())
            return SPELL_FAILED_BAD_TARGETS;

        switch (target->GetEntry())
        {
            case NPC_GORLOP:
            case NPC_WORGMISTRESS_OTHANA:
            case NPC_VOODOOIST_TIMAN:
                return SPELL_CAST_OK;
            default:
                return SPELL_FAILED_BAD_TARGETS;
        }
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Creature* target = GetHitCreature())
            if (target->IsAIEnabled())
                target->AI()->SetGUID(GetCaster()->GetGUID(), GUID_STABBED);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_burning_steppes_scorpid_barb::CheckTarget);
        OnEffectHitTarget.Register(&spell_burning_steppes_scorpid_barb::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// The Kodocaller's Horn
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum WarKodoMisc
{
    GUID_CALLED                                 = 1,

    EVENT_KODO_STOMP                            = 1,

    FACTION_WILD_KODO                           = 14,
    KODO_OBEYS_BELOW_PCT                        = 75,
    KODO_OBEYS_CHANCE                           = 50
};

// 48111 - Blackrock War Kodo
struct npc_burning_steppes_war_kodo : public ScriptedAI
{
    npc_burning_steppes_war_kodo(Creature* creature) : ScriptedAI(creature), _obeys(false) { }

    void Reset() override
    {
        _events.Reset();
        _caller.Clear();
        _obeys = false;
        me->RestoreFaction();
        me->SetReactState(REACT_AGGRESSIVE);
    }

    bool CanBeCalled() const { return me->IsAlive() && !_obeys && _caller.IsEmpty(); }

    // It follows the horn or it has to be weakened first
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != GUID_CALLED || !CanBeCalled())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player)
            return;

        _caller = guid;
        if (roll_chance_i(KODO_OBEYS_CHANCE))
        {
            Obey();
            return;
        }

        // The disguise does not help against an angry kodo
        me->SetFaction(FACTION_WILD_KODO);
        AttackStart(player);
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_KODO_STOMP, 3s);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_caller.IsEmpty() || _obeys || !me->HealthBelowPctDamaged(KODO_OBEYS_BELOW_PCT, damage))
            return;

        // The blow that tames it does not kill it
        damage = std::min<uint32>(damage, me->GetHealth() - 1);
        Obey();
    }

    void AttackStart(Unit* target) override
    {
        if (!_obeys)
            ScriptedAI::AttackStart(target);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_obeys)
            ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_obeys || !UpdateVictim())
            return;

        _events.Update(diff);
        if (_events.ExecuteEvent() == EVENT_KODO_STOMP)
        {
            DoCastSelf(SPELL_KODO_STOMP);
            _events.ScheduleEvent(EVENT_KODO_STOMP, 15s, 25s);
        }

        DoMeleeAttackIfReady();
    }

private:
    void Obey()
    {
        // The camp of the Black Tooth Hovel
        static Position const Camp = { -8110.0f, -1893.0f, 133.3f, 0.0f };

        _obeys = true;
        if (Player* player = ObjectAccessor::GetPlayer(*me, _caller))
            player->KilledMonsterCredit(CREDIT_KODO);

        me->SetReactState(REACT_PASSIVE);
        me->m_Events.AddEventAtOffset([this]()
        {
            me->CombatStop(true);
            me->RestoreFaction();
            me->SetWalk(false);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MovePoint(0, Camp);
        }, 1ms);
        me->DespawnOrUnsummon(8s, 60s);
    }

    EventMap _events;
    ObjectGuid _caller;
    bool _obeys;
};

// 89477 - Kodocaller's Horn
class spell_burning_steppes_kodocallers_horn : public SpellScript
{
    // The client has no radius for the area of the spell
    static constexpr float HORN_RANGE = 40.0f;

    Creature* FindKodo() const
    {
        std::vector<Creature*> kodos;
        GetCaster()->GetCreatureListWithEntryInGrid(kodos, NPC_BLACKROCK_WAR_KODO, HORN_RANGE);

        Creature* nearest = nullptr;
        for (Creature* kodo : kodos)
            if (npc_burning_steppes_war_kodo const* ai = dynamic_cast<npc_burning_steppes_war_kodo const*>(kodo->AI()))
                if (ai->CanBeCalled() && (!nearest || GetCaster()->GetDistance(kodo) < GetCaster()->GetDistance(nearest)))
                    nearest = kodo;

        return nearest;
    }

    SpellCastResult CheckKodo()
    {
        return FindKodo() ? SPELL_CAST_OK : SPELL_FAILED_NO_VALID_TARGETS;
    }

    void HandleCast()
    {
        if (Creature* kodo = FindKodo())
            kodo->AI()->SetGUID(GetCaster()->GetGUID(), GUID_CALLED);
    }

    void Register() override
    {
        OnCheckCast.Register(&spell_burning_steppes_kodocallers_horn::CheckKodo);
        AfterCast.Register(&spell_burning_steppes_kodocallers_horn::HandleCast);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// A Heap of Delicious Worg
// ---------------------------------------------------------------------------------------------------------------------------------------------

// 89776 - Worgsaw
class spell_burning_steppes_worgsaw : public SpellScript
{
    // The second effect of the spell gives the meat, nothing is left of the worg
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Creature* worg = GetHitCreature())
            worg->DespawnOrUnsummon(500ms);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_burning_steppes_worgsaw::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// Keeshan, Troteman, Ariok and Eitrigg at the side of the player
// ---------------------------------------------------------------------------------------------------------------------------------------------
enum CompanionEvents
{
    EVENT_COMPANION_BLOODTHIRST                 = 1,
    EVENT_COMPANION_SLAM
};

struct npc_burning_steppes_companion : public ScriptedAI
{
    npc_burning_steppes_companion(Creature* creature) : ScriptedAI(creature), _leashTimer(2000), _stuckChecks(0) { }

    static constexpr float LEASH_RANGE = 70.0f;
    static constexpr float STUCK_RANGE = 15.0f;
    static constexpr uint32 MAX_STUCK_CHECKS = 2;

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();
        me->SetReactState(REACT_DEFENSIVE);
        // Must be able to catch up when the player has been teleported far away
        me->setActive(true);
    }

    // They do not start fights on their own
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_COMPANION_BLOODTHIRST, 4s, 7s);
        _events.ScheduleEvent(EVENT_COMPANION_SLAM, 2s, 4s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_leashTimer <= diff)
        {
            _leashTimer = 2000;
            StayNearOwner();
        }
        else
            _leashTimer -= diff;

        if (!UpdateVictim())
            return;

        _events.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        switch (_events.ExecuteEvent())
        {
            case EVENT_COMPANION_BLOODTHIRST:
                DoCastVictim(SPELL_BLOODTHIRST);
                _events.ScheduleEvent(EVENT_COMPANION_BLOODTHIRST, 8s, 12s);
                break;
            case EVENT_COMPANION_SLAM:
                DoCastVictim(SPELL_SLAM);
                _events.ScheduleEvent(EVENT_COMPANION_SLAM, 6s, 9s);
                break;
            default:
                break;
        }

        DoMeleeAttackIfReady();
    }

private:
    void StayNearOwner()
    {
        Unit* owner = me->GetOwner();
        if (!owner || !owner->IsAlive() || owner->IsInFlight() || owner->IsFlying() || owner->IsFalling() || owner->GetVehicle())
            return;

        if (!me->IsEngaged() && !me->isMoving() && !me->IsWithinDist(owner, STUCK_RANGE))
            ++_stuckChecks;
        else
            _stuckChecks = 0;

        if (_stuckChecks < MAX_STUCK_CHECKS && me->IsWithinDist(owner, LEASH_RANGE))
            return;

        _stuckChecks = 0;
        if (me->IsEngaged())
            EnterEvadeMode(EVADE_REASON_OTHER);

        me->NearTeleportTo(owner->GetPosition());
        me->GetMotionMaster()->Clear();
        me->FollowTarget(owner);
    }

    EventMap _events;
    uint32 _leashTimer;
    uint32 _stuckChecks;
};

// 89868, 89869, 89871, 90482, 90483, 90485 - Summon Personal Guardian. spell_area gives these auras to the player for the quests of the companion
class spell_burning_steppes_personal_guardian : public AuraScript
{
    static constexpr int32 COMPANION_CHECK_INTERVAL = 5 * IN_MILLISECONDS;

    uint32 GetCompanionEntry() const
    {
        return GetSpellInfo()->Effects[EFFECT_0].MiscValue;
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = COMPANION_CHECK_INTERVAL;
    }

    // Who has fallen or was lost with the death or the logout of the player comes back
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetVehicle())
            return;

        for (Unit* controlled : player->m_Controlled)
            if (controlled->GetEntry() == GetCompanionEntry() && controlled->IsAlive())
                return;

        player->CastSpell(player, GetId(), true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        std::vector<Creature*> companions;
        for (Unit* controlled : player->m_Controlled)
            if (controlled->GetEntry() == GetCompanionEntry())
                if (Creature* companion = controlled->ToCreature())
                    companions.push_back(companion);

        for (Creature* companion : companions)
            companion->DespawnOrUnsummon();

        // The aura has a row in spell_area for each quest of the companion and is taken away with any of them, another one can still need it
        player->m_Events.AddEventAtOffset([player]()
        {
            if (player->IsInWorld())
                player->UpdateZoneDependentAuras(player->GetZoneId());
        }, 1s);
    }

    void Register() override
    {
        DoEffectCalcPeriodic.Register(&spell_burning_steppes_personal_guardian::CalcPeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        OnEffectPeriodic.Register(&spell_burning_steppes_personal_guardian::HandlePeriodic, EFFECT_1, SPELL_AURA_DUMMY);
        AfterEffectRemove.Register(&spell_burning_steppes_personal_guardian::HandleRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// Assault on Dreadmaul Rock: the player sees how the plan of the last weeks works out, then he gets a dragon
// ---------------------------------------------------------------------------------------------------------------------------------------------

// The place of the player on the top of Dreadmaul Rock, between the three commanders
Position const CinematicViewPosition = { -7930.0f, -2558.0f, 222.6f, 3.52f };

// 89916, 89919, 89921 and 89977 have these positions in spell_target_position
Position const XilunPosition = { -7939.7f, -2561.91f, 221.497f, 2.01f };
Position const NeeralakPosition = { -7928.45f, -2554.93f, 222.717f, 3.45f };
Position const ThorgizogPosition = { -7942.4f, -2561.74f, 221.099f, 1.55f };
Position const HellmondathPosition = { -7956.91f, -2442.87f, 129.61f, 4.82f };

struct CinematicLine
{
    uint32 Actor;
    uint32 Text;
    uint32 Duration;
};

CinematicLine const CinematicLines[] =
{
    { NPC_XILUN,     48535, 6000 },
    { NPC_THORGIZOG, 48536, 6000 },
    { NPC_XILUN,     48537, 5000 },
    { NPC_THORGIZOG, 48538, 8000 },
    { NPC_XILUN,     48539, 5000 },
    { NPC_NEERALAK,  48540, 6000 },
    { NPC_XILUN,     48541, 5500 },
    { NPC_NEERALAK,  48542, 5000 },
    { NPC_NEERALAK,  48543, 6500 },
    { NPC_XILUN,     48544, 6500 },
    { NPC_XILUN,     48545, 4000 },
    { NPC_XILUN,     48546, 5000 },
    { NPC_XILUN,     48547, 4500 },
    { NPC_THORGIZOG, 48548, 3500 },
    { NPC_THORGIZOG, 48549, 5500 },
    { NPC_NEERALAK,  48550, 3500 }
};

uint32 const LINE_PIT_LORD_APPEARS = 10;

// 48373 - AODR Event Camera, leads the scene of one player
struct npc_burning_steppes_assault_director : public ScriptedAI
{
    npc_burning_steppes_assault_director(Creature* creature) : ScriptedAI(creature), _summons(creature), _ownerCheckTimer(1000), _line(0), _ended(false) { }

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->setActive(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _player = player->GetGUID();
        for (auto const& actor : { std::make_pair(NPC_XILUN, &XilunPosition), std::make_pair(NPC_NEERALAK, &NeeralakPosition), std::make_pair(NPC_THORGIZOG, &ThorgizogPosition) })
            if (Creature* summon = me->SummonCreature(actor.first, *actor.second, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _player))
            {
                if (actor.first == NPC_NEERALAK)
                    summon->CastSpell(summon, SPELL_SMOKY_NEERALAK, true);
                if (actor.first == NPC_THORGIZOG)
                    summon->CastSpell(summon, SPELL_ARMS_BEHIND_BACK, true);
            }

        me->Whisper(TEXT_MEANWHILE, player, true);
        _events.ScheduleEvent(1, 4s);
    }

    void JustSummoned(Creature* summon) override
    {
        summon->SetReactState(REACT_PASSIVE);
        summon->SetImmuneToAll(true);
        _summons.Summon(summon);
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
            Player* player = ObjectAccessor::GetPlayer(*me, _player);
            if (!player || !player->HasAura(SPELL_AODR_CINEMATIC))
            {
                EndScene();
                return;
            }

            // Has given up the quest
            if (player->GetQuestStatus(QUEST_ASSAULT_ON_DREADMAUL_ROCK_A) == QUEST_STATUS_NONE && player->GetQuestStatus(QUEST_ASSAULT_ON_DREADMAUL_ROCK_H) == QUEST_STATUS_NONE)
            {
                player->RemoveAurasDueToSpell(SPELL_AODR_CINEMATIC);
                EndScene();
                return;
            }
        }
        else
            _ownerCheckTimer -= diff;

        _events.Update(diff);
        if (!_events.ExecuteEvent())
            return;

        if (_line < std::size(CinematicLines))
        {
            CinematicLine const& line = CinematicLines[_line];
            for (ObjectGuid const& guid : _summons)
                if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                    if (actor->GetEntry() == line.Actor)
                    {
                        actor->Say(line.Text, ObjectAccessor::GetPlayer(*me, _player));
                        actor->HandleEmoteCommand(EMOTE_ONESHOT_TALK);
                        break;
                    }

            if (_line == LINE_PIT_LORD_APPEARS)
                me->SummonCreature(NPC_HELLMONDATH, HellmondathPosition, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _player);

            ++_line;
            _events.ScheduleEvent(1, Milliseconds(line.Duration));
            return;
        }

        // The dragon takes the aura of the scene away
        if (Player* player = ObjectAccessor::GetPlayer(*me, _player))
        {
            player->RemoveAurasDueToSpell(SPELL_AODR_CINEMATIC);
            if (player->IsAlive())
                player->CastSpell(player, SPELL_SUMMON_OBSIDIAN_DRAGON, true);
        }

        EndScene();
    }

private:
    void EndScene()
    {
        _ended = true;
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _player;
    uint32 _ownerCheckTimer;
    uint32 _line;
    bool _ended;
};

// 89947 - AODR: Summon Camera/Phase. Only the aura is used, it holds the player and protects him while he watches the scene
class spell_burning_steppes_assault_cinematic : public AuraScript
{
    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->SetControlled(true, UNIT_STATE_ROOT);
        GetTarget()->SetImmuneToAll(true);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        GetTarget()->SetControlled(false, UNIT_STATE_ROOT);
        GetTarget()->SetImmuneToAll(false);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_burning_steppes_assault_cinematic::HandleApply, EFFECT_1, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_burning_steppes_assault_cinematic::HandleRemove, EFFECT_1, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 48306 - John J. Keeshan, 48565 - Ariok
struct npc_burning_steppes_assault_leader : public ScriptedAI
{
    npc_burning_steppes_assault_leader(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_ASSAULT_ON_DREADMAUL_ROCK_A && quest->GetQuestId() != QUEST_ASSAULT_ON_DREADMAUL_ROCK_H)
            return;

        player->m_Events.AddEventAtOffset([player]() { BringToDreadmaulRock(player); }, 1s);
    }

private:
    // Who misses the scene still has the horn that calls the dragon
    static void BringToDreadmaulRock(Player* player)
    {
        if (!player->IsInWorld() || !player->IsAlive() || player->IsInCombat() || player->GetVehicle() || player->IsInFlight() || player->IsBeingTeleported())
            return;

        if (player->GetZoneId() != ZONE_BURNING_STEPPES || player->HasAura(SPELL_AODR_CINEMATIC))
            return;

        player->Dismount();
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->NearTeleportTo(CinematicViewPosition);
        player->m_Events.AddEventAtOffset([player]() { StartScene(player); }, 2s);
    }

    static void StartScene(Player* player)
    {
        if (!player->IsInWorld() || !player->IsAlive() || player->IsBeingTeleported() || !player->IsWithinDist3d(&CinematicViewPosition, 20.0f))
            return;

        player->AddAura(SPELL_AODR_CINEMATIC, player);
        player->SummonCreature(NPC_EVENT_CAMERA, XilunPosition, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID());
    }
};

// 48434 - Obsidian-Cloaked Dragon
struct npc_burning_steppes_obsidian_dragon : public ScriptedAI
{
    npc_burning_steppes_obsidian_dragon(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _secondsAway(0), _secondsAlone(0) { }

    static constexpr uint32 MAX_SECONDS_AWAY = 10;
    static constexpr uint32 MAX_SECONDS_ALONE = 10;
    static constexpr float SAFE_HEIGHT = 5.0f;

    void InitializeAI() override
    {
        ScriptedAI::InitializeAI();
        me->SetReactState(REACT_PASSIVE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->setActive(true);
    }

    void AttackStart(Unit* /*target*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // The AI has to go on while the player flies the dragon
    void OnCharmed(bool /*isNew*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _secondsAlone = 0;
            DoCastSelf(SPELL_OBSIDIAN_DRAGON_FLIGHT, true);
            me->Whisper(TEXT_BLACKROCK_PANIC, player, true);
            return;
        }

        // The dragon does not wait, the horn calls it again
        if (player->IsAlive() && player->GetPositionZ() > player->GetFloorZ() + SAFE_HEIGHT)
            player->CastSpell(player, SPELL_PARACHUTE, true);

        me->DespawnOrUnsummon(2s);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Player* player = nullptr;
        if (Vehicle* vehicle = me->GetVehicleKit())
            if (Unit* passenger = vehicle->GetPassenger(0))
                player = passenger->ToPlayer();

        if (!player)
        {
            if (++_secondsAlone >= MAX_SECONDS_ALONE)
                me->DespawnOrUnsummon();
            return;
        }

        if (IsNearDreadmaulRock(player))
        {
            _secondsAway = 0;
            return;
        }

        if (_secondsAway % 5 == 0)
            me->Whisper(TEXT_RETURN_TO_DREADMAUL, player, true);

        if (++_secondsAway > MAX_SECONDS_AWAY)
            player->ExitVehicle();
    }

private:
    static bool IsNearDreadmaulRock(Player const* player)
    {
        if (player->GetZoneId() != ZONE_BURNING_STEPPES)
            return false;

        // The way home after the battle
        if (player->GetQuestStatus(QUEST_ASSAULT_ON_DREADMAUL_ROCK_A) == QUEST_STATUS_COMPLETE || player->GetQuestStatus(QUEST_ASSAULT_ON_DREADMAUL_ROCK_H) == QUEST_STATUS_COMPLETE)
            return true;

        // The area of the horn
        switch (player->GetAreaId())
        {
            case AREA_DREADMAUL_ROCK:
            case AREA_RUINS_OF_THAURISSAN:
            case AREA_BLACKROCK_PASS:
            case AREA_SLITHER_ROCK:
            case AREA_DRACODAR:
            case AREA_FIREGUT_FURNACE:
            case AREA_SKULL_WARREN:
            case AREA_VALLEY_OF_ASH:
                return true;
            default:
                return false;
        }
    }

    uint32 _checkTimer;
    uint32 _secondsAway;
    uint32 _secondsAlone;
};

// ---------------------------------------------------------------------------------------------------------------------------------------------
// The radio of Colonel Troteman and Eitrigg, which gives quests in the field, and the tools the player needs for several quests
// ---------------------------------------------------------------------------------------------------------------------------------------------
struct RadioCall
{
    uint32 TriggerQuest;
    QuestStatus TriggerStatus;
    uint32 OfferedQuest;
};

RadioCall const RadioCalls[] =
{
    { QUEST_GRUNT_WORK_A,             QUEST_STATUS_INCOMPLETE, QUEST_STRATEGIC_CUTS_A    },
    { QUEST_LAW_AND_LASH_A,           QUEST_STATUS_INCOMPLETE, QUEST_ABUSE_OF_POWER_A    },
    { QUEST_LAW_AND_LASH_A,           QUEST_STATUS_REWARDED,   QUEST_ENOUGH_DAMAGE_A     },
    { QUEST_BLOOD_TOUR_A,             QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_A },
    { QUEST_DRACONIC_VANGUARD_A,      QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_A },
    { QUEST_DEAL_WITH_A_DRAGON_A,     QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_A },
    { QUEST_DELIVERY_FOR_THORGIZOG_A, QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_A },
    { QUEST_DELIVERY_FOR_NEERALAK_A,  QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_A },
    { QUEST_DELIVERY_FOR_XILUN_A,     QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_A },

    { QUEST_GRUNT_WORK_H,             QUEST_STATUS_INCOMPLETE, QUEST_STRATEGIC_CUTS_H    },
    { QUEST_LAW_AND_LASH_H,           QUEST_STATUS_INCOMPLETE, QUEST_ABUSE_OF_POWER_H    },
    { QUEST_LAW_AND_LASH_H,           QUEST_STATUS_REWARDED,   QUEST_ENOUGH_DAMAGE_H     },
    { QUEST_BLOOD_TOUR_H,             QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_H },
    { QUEST_DRACONIC_VANGUARD_H,      QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_H },
    { QUEST_DEAL_WITH_A_DRAGON_H,     QUEST_STATUS_REWARDED,   QUEST_PLACING_THE_PAWNS_H },
    { QUEST_DELIVERY_FOR_THORGIZOG_H, QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_H },
    { QUEST_DELIVERY_FOR_NEERALAK_H,  QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_H },
    { QUEST_DELIVERY_FOR_XILUN_H,     QUEST_STATUS_REWARDED,   QUEST_LOCKED_AND_LOADED_H }
};

class player_burning_steppes : public PlayerScript
{
public:
    player_burning_steppes() : PlayerScript("player_burning_steppes") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        // The scene is over, the actors are gone
        player->RemoveAurasDueToSpell(SPELL_AODR_CINEMATIC);
    }

    void OnQuestStatusChange(Player* player, uint32 questId) override
    {
        if (questId < QUEST_PERFECT_COSTUME_ORC_A || questId > QUEST_ASSAULT_ON_DREADMAUL_ROCK_H)
            return;

        QuestStatus const status = player->GetQuestStatus(questId);
        uint32 offered = 0;
        for (RadioCall const& call : RadioCalls)
            if (call.TriggerQuest == questId && call.TriggerStatus == status)
                offered = call.OfferedQuest;

        bool const usesTools = questId >= QUEST_INTO_THE_HOVEL_A && (questId <= QUEST_ENOUGH_DAMAGE_A || (questId >= QUEST_DELIVERY_FOR_THORGIZOG_A && questId <= QUEST_LOCKED_AND_LOADED_A)
            || (questId >= QUEST_INTO_THE_HOVEL_H && questId <= QUEST_ENOUGH_DAMAGE_H) || (questId >= QUEST_PLACING_THE_PAWNS_H && questId <= QUEST_LOCKED_AND_LOADED_H));
        if (!offered && !usesTools)
            return;

        player->m_Events.AddEventAtOffset([player, offered, usesTools]()
        {
            if (!player->IsInWorld())
                return;

            if (usesTools)
                SupplyTools(player);

            if (offered)
                Offer(player, offered);
        }, 2s);
    }

private:
    // The quests are accepted automatically. Who has no room for them finds them with Troteman or Eitrigg
    static void Offer(Player* player, uint32 questId)
    {
        Quest const* quest = sObjectMgr->GetQuestTemplate(questId);
        if (!quest || player->GetQuestStatus(questId) != QUEST_STATUS_NONE || !player->CanTakeQuest(quest, false) || !player->CanAddQuest(quest, false))
            return;

        player->AddQuestAndCheckCompletion(quest, player);
        player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, player->GetGUID(), true, true);
    }

    // The disguise and the cudgel belong to several quests and are taken away with the first one
    static void SupplyTools(Player* player)
    {
        bool const spy = (IsActiveOrDone(player, QUEST_INTO_THE_HOVEL_A) && !player->GetQuestRewardStatus(QUEST_ENOUGH_DAMAGE_A))
            || (IsActiveOrDone(player, QUEST_INTO_THE_HOVEL_H) && !player->GetQuestRewardStatus(QUEST_ENOUGH_DAMAGE_H))
            || (player->GetQuestRewardStatus(QUEST_PLACING_THE_PAWNS_A) && !player->GetQuestRewardStatus(QUEST_LOCKED_AND_LOADED_A))
            || (player->GetQuestRewardStatus(QUEST_PLACING_THE_PAWNS_H) && !player->GetQuestRewardStatus(QUEST_LOCKED_AND_LOADED_H));
        if (spy)
            Supply(player, ITEM_BLACKROCK_DISGUISE);

        if (IsActive(player, QUEST_LAW_AND_LASH_A) || IsActive(player, QUEST_ABUSE_OF_POWER_A) || IsActive(player, QUEST_LAW_AND_LASH_H) || IsActive(player, QUEST_ABUSE_OF_POWER_H))
            Supply(player, ITEM_BLACKROCK_CUDGEL);
    }

    static bool IsActiveOrDone(Player const* player, uint32 questId)
    {
        return IsActive(player, questId) || player->GetQuestRewardStatus(questId);
    }

    static void Supply(Player* player, uint32 itemId)
    {
        if (!player->HasItemCount(itemId, 1, true))
            player->AddItem(itemId, 1);
    }
};
}

void AddSC_burning_steppes()
{
    using namespace BurningSteppes;

    RegisterGameObjectAI(go_burning_steppes_tailors_table);
    RegisterCreatureAI(npc_burning_steppes_thelaron);
    RegisterSpellScript(spell_burning_steppes_blackrock_disguise);
    RegisterSpellScript(spell_burning_steppes_unmask);
    RegisterSpellScript(spell_burning_steppes_discipline_cudgel);
    RegisterCreatureAI(npc_burning_steppes_othana);
    RegisterCreatureAI(npc_burning_steppes_timan);
    RegisterCreatureAI(npc_burning_steppes_gorlop);
    RegisterSpellScript(spell_burning_steppes_scorpid_barb);
    RegisterCreatureAI(npc_burning_steppes_war_kodo);
    RegisterSpellScript(spell_burning_steppes_kodocallers_horn);
    RegisterSpellScript(spell_burning_steppes_worgsaw);
    RegisterCreatureAI(npc_burning_steppes_companion);
    RegisterSpellScript(spell_burning_steppes_personal_guardian);
    RegisterCreatureAI(npc_burning_steppes_assault_director);
    RegisterSpellScript(spell_burning_steppes_assault_cinematic);
    RegisterCreatureAI(npc_burning_steppes_assault_leader);
    RegisterCreatureAI(npc_burning_steppes_obsidian_dragon);
    new player_burning_steppes();
}
