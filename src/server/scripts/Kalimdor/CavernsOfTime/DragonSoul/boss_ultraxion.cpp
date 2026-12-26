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

#include "dragon_soul.h"
#include "Containers.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "InstanceScript.h"
#include "Map.h"
#include "MotionMaster.h"
#include "PassiveAI.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"

namespace DragonSoul::Ultraxion
{
enum Texts
{
    // Ultraxion
    SAY_INTRO_1                         = 0,
    SAY_INTRO_2                         = 1,
    SAY_AGGRO                           = 2,
    SAY_SLAY                            = 3,
    SAY_UNSTABLE                        = 4,
    SAY_TWILIGHT_ERUPTION               = 5,
    SAY_DEATH                           = 6,
    SAY_ANNOUNCE_HEROIC_WILL            = 7,
    SAY_ANNOUNCE_HOUR_OF_TWILIGHT       = 8,
    SAY_ANNOUNCE_MORE_UNSTABLE          = 9,
    SAY_ANNOUNCE_MAXIMUM_INSTABILITY    = 10,
    SAY_ANNOUNCE_TWILIGHT_ERUPTION      = 11,
    SAY_ANNOUNCE_SHIELD_DESTROYED       = 12,
    SAY_HOUR_OF_TWILIGHT                = 13,

    // Thrall
    SAY_THRALL_START_EVENT              = 0,
    SAY_THRALL_LAST_DEFENDER            = 1,
    SAY_THRALL_ANNOUNCE_LAST_DEFENDER   = 2,
    SAY_THRALL_VICTORY                  = 3,

    // Alexstrasza, Ysera, Kalecgos and Nozdormu
    SAY_ASPECT_SUPPORT                  = 0,
    SAY_ASPECT_ANNOUNCE_SUPPORT         = 1,

    // Alexstrasza and Ysera
    SAY_ALEXSTRASZA_VICTORY             = 2,
    SAY_YSERA_ULTRAXION_ARRIVES         = 2
};

enum Spells
{
    // Ultraxion
    SPELL_INTRO_VISUAL                  = 109395,
    SPELL_INTRO_LIGHTNING               = 109397,
    SPELL_UNSTABLE_MONSTROSITY_1        = 106372,
    SPELL_UNSTABLE_MONSTROSITY_2        = 106376,
    SPELL_UNSTABLE_MONSTROSITY_3        = 106377,
    SPELL_UNSTABLE_MONSTROSITY_4        = 106378,
    SPELL_UNSTABLE_MONSTROSITY_5        = 106379,
    SPELL_UNSTABLE_MONSTROSITY_6        = 106380,
    SPELL_TWILIGHT_INSTABILITY          = 106375,
    SPELL_TWILIGHT_SHIFT_AREA           = 106369,
    SPELL_HEROIC_WILL_BUTTON            = 105554,
    SPELL_HOUR_OF_TWILIGHT              = 106371,
    SPELL_TWILIGHT_BURST                = 106415,
    SPELL_TWILIGHT_ERUPTION             = 106388,

    // Players
    SPELL_TWILIGHT_SHIFT                = 106368,
    SPELL_HEROIC_WILL                   = 106108,
    SPELL_LOOMING_DARKNESS              = 106498,
    SPELL_FADING_LIGHT_TANK             = 105925,
    SPELL_FADING_LIGHT                  = 109075,
    SPELL_FADING_LIGHT_KILL             = 105926,
    SPELL_FADED_INTO_TWILIGHT           = 105927,

    // Thrall
    SPELL_LAST_DEFENDER_SCALE           = 106182,
    SPELL_LAST_DEFENDER_WARRIOR         = 106080,
    SPELL_LAST_DEFENDER_DRUID           = 106224,
    SPELL_LAST_DEFENDER_PALADIN         = 106226,
    SPELL_LAST_DEFENDER_DEATH_KNIGHT    = 106227,

    // Alexstrasza
    SPELL_GIFT_OF_LIFE_SUMMON           = 106042,
    SPELL_GIFT_OF_LIFE                  = 105896,

    // Ysera
    SPELL_ESSENCE_OF_DREAMS_SUMMON      = 106049,
    SPELL_ESSENCE_OF_DREAMS             = 105900,
    SPELL_ESSENCE_OF_DREAMS_HEAL        = 105996,

    // Kalecgos
    SPELL_SOURCE_OF_MAGIC_SUMMON        = 106050,
    SPELL_SOURCE_OF_MAGIC               = 105903,

    // Nozdormu
    SPELL_TIMELOOP                      = 105984,
    SPELL_TIMELOOP_HEAL                 = 105992
};

enum Events
{
    // Introduction
    EVENT_INTRO_1 = 1,
    EVENT_INTRO_2,
    EVENT_INTRO_FINISHED,

    // Fight
    EVENT_CHECK_PLAYERS,
    EVENT_HOUR_OF_TWILIGHT,
    EVENT_MORE_UNSTABLE,
    EVENT_TWILIGHT_BURST,
    EVENT_TWILIGHT_ERUPTION,
    EVENT_THRALL,
    EVENT_ALEXSTRASZA,
    EVENT_YSERA,
    EVENT_KALECGOS,
    EVENT_NOZDORMU
};

enum Actions
{
    // The Hour of Twilight did not hit enough players
    ACTION_SHIELD_DESTROYED = 1
};

enum Data
{
    // SetGUID, the player who has been hit
    DATA_HIT_BY_HOUR_OF_TWILIGHT = 1
};

enum MovePoints
{
    POINT_WYRMREST_SUMMIT = 1
};

enum Gossips
{
    GOSSIP_MENU_THRALL              = 13322,
    GOSSIP_OPTION_BEGIN_RITUAL      = 0,
    GOSSIP_OPTION_CONTINUE_RITUAL   = 1
};

static constexpr std::array<uint32, 6> const UnstableMonstrositySpells =
{
    SPELL_UNSTABLE_MONSTROSITY_1,
    SPELL_UNSTABLE_MONSTROSITY_2,
    SPELL_UNSTABLE_MONSTROSITY_3,
    SPELL_UNSTABLE_MONSTROSITY_4,
    SPELL_UNSTABLE_MONSTROSITY_5,
    SPELL_UNSTABLE_MONSTROSITY_6
};

static constexpr std::array<uint32, 3> const AspectGifts = { SPELL_GIFT_OF_LIFE, SPELL_ESSENCE_OF_DREAMS, SPELL_SOURCE_OF_MAGIC };

Position const UltraxionSummonPosition      = { -1564.f, -2369.f, 250.083f, 3.28122f };
Position const UltraxionFightPosition       = { -1699.47f, -2388.03f, 355.77f, 3.12264f };
Position const LesserCacheSummonPosition    = { -1763.f, -2391.5f, 341.44f, 3.12264f };

// Players who take part in the fight are on the summit, the base of the temple is 300 yards below
static constexpr float const SummitRange    = 150.f;
static constexpr float const FlightSpeed    = 20.f;

static bool IsInTwilightRealm(WorldObject* target)
{
    Player* player = target->ToPlayer();
    return player && player->HasAura(SPELL_TWILIGHT_SHIFT);
}

static bool IsHealer(Player const* player)
{
    switch (player->GetPrimaryTalentTree(player->GetActiveSpec()))
    {
        case TALENT_TREE_PALADIN_HOLY:
        case TALENT_TREE_PRIEST_DISCIPLINE:
        case TALENT_TREE_PRIEST_HOLY:
        case TALENT_TREE_SHAMAN_RESTORATION:
        case TALENT_TREE_DRUID_RESTORATION:
            return true;
        default:
            return false;
    }
}

// Returns the version of Last Defender of Azeroth which fits the player, zero for everybody who is not a tank
static uint32 GetLastDefenderSpell(Player const* player)
{
    switch (player->GetPrimaryTalentTree(player->GetActiveSpec()))
    {
        case TALENT_TREE_WARRIOR_PROTECTION:
            return SPELL_LAST_DEFENDER_WARRIOR;
        case TALENT_TREE_PALADIN_PROTECTION:
            return SPELL_LAST_DEFENDER_PALADIN;
        case TALENT_TREE_DEATH_KNIGHT_BLOOD:
            return SPELL_LAST_DEFENDER_DEATH_KNIGHT;
        case TALENT_TREE_DRUID_FERAL_COMBAT:
            return player->GetShapeshiftForm() == FORM_BEAR ? SPELL_LAST_DEFENDER_DRUID : 0;
        default:
            return 0;
    }
}

struct boss_ultraxion : public BossAI
{
    boss_ultraxion(Creature* creature) : BossAI(creature, DATA_ULTRAXION), _instability(0)
    {
        SetCombatMovement(false);
    }

    void JustAppeared() override
    {
        // Thrall calls him with every attempt, he can be attacked when he has reached the temple
        me->SetReactState(REACT_PASSIVE);
        me->SetSessile(false);
        me->SetDisableGravity(true);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setActive(true);
        _introEvents.ScheduleEvent(EVENT_INTRO_1, 8s);
        _introEvents.ScheduleEvent(EVENT_INTRO_2, 24s);
        _introEvents.ScheduleEvent(EVENT_INTRO_FINISHED, 35s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_WYRMREST_SUMMIT)
            return;

        me->SetSessile(true);
        me->SetFacingTo(UltraxionFightPosition.GetOrientation());
        me->SetHomePosition(UltraxionFightPosition);
        DoCastSelf(SPELL_INTRO_VISUAL, true);
        DoCastSelf(SPELL_INTRO_LIGHTNING, true);
    }

    void JustEngagedWith(Unit* who) override
    {
        BossAI::JustEngagedWith(who);
        if (instance->GetBossState(DATA_ULTRAXION) != IN_PROGRESS)
            return;

        Talk(SAY_AGGRO);
        Talk(SAY_ANNOUNCE_HEROIC_WILL);
        _hourOfTwilightHits.clear();
        instance->DoUpdateWorldState(WORLD_STATE_ID_MINUTES_TO_MIDNIGHT, 0);
        instance->SendEncounterUnit(ENCOUNTER_FRAME_ENGAGE, me, 1);
        DoZoneInCombat();

        _instability = 0;
        DoCastSelf(UnstableMonstrositySpells[_instability], true);
        DoCastAOE(SPELL_TWILIGHT_SHIFT_AREA, true);
        DoCastAOE(SPELL_HEROIC_WILL_BUTTON, true);

        events.ScheduleEvent(EVENT_CHECK_PLAYERS, 1s);
        events.ScheduleEvent(EVENT_TWILIGHT_BURST, 5s);
        events.ScheduleEvent(EVENT_THRALL, 7s);
        events.ScheduleEvent(EVENT_HOUR_OF_TWILIGHT, 45s + 500ms);
        events.ScheduleEvent(EVENT_MORE_UNSTABLE, 1min);
        events.ScheduleEvent(EVENT_ALEXSTRASZA, 80s);
        events.ScheduleEvent(EVENT_YSERA, 155s);
        events.ScheduleEvent(EVENT_KALECGOS, 215s);
        events.ScheduleEvent(EVENT_NOZDORMU, 5min);
        events.ScheduleEvent(EVENT_TWILIGHT_ERUPTION, 6min);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;

        CleanUp();
        summons.DespawnAll();
        _EnterEvadeMode();
        instance->SetBossState(DATA_ULTRAXION, FAIL);
        me->DespawnOrUnsummon();
    }

    void JustDied(Unit* killer) override
    {
        BossAI::JustDied(killer);
        CleanUp();
        Talk(SAY_DEATH);
        me->GetMotionMaster()->MoveFall();

        if (Creature* thrall = instance->GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
            thrall->AI()->Talk(SAY_THRALL_VICTORY);
        if (Creature* alexstrasza = instance->GetCreature(DATA_ALEXSTRASZA_WYRMREST_SUMMIT))
            alexstrasza->AI()->Talk(SAY_ALEXSTRASZA_VICTORY);

        SummonCache();
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_HIT_BY_HOUR_OF_TWILIGHT && ++_hourOfTwilightHits[guid] >= 2)
            instance->DoUpdateWorldState(WORLD_STATE_ID_MINUTES_TO_MIDNIGHT, 1);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_PLAYER)
            Talk(SAY_SLAY);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_SHIELD_DESTROYED || !me->IsEngaged())
            return;

        Talk(SAY_ANNOUNCE_SHIELD_DESTROYED);
        events.RescheduleEvent(EVENT_TWILIGHT_ERUPTION, 1ms);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_introEvents.Empty())
        {
            _introEvents.Update(diff);
            while (uint32 eventId = _introEvents.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_INTRO_1:
                        Talk(SAY_INTRO_1);
                        me->GetMotionMaster()->MovePoint(POINT_WYRMREST_SUMMIT, UltraxionFightPosition, false, FlightSpeed);
                        break;
                    case EVENT_INTRO_2:
                        Talk(SAY_INTRO_2);
                        break;
                    case EVENT_INTRO_FINISHED:
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                        me->SetReactState(REACT_AGGRESSIVE);
                        break;
                    default:
                        break;
                }
            }
        }

        BossAI::UpdateAI(diff);
    }

    void ExecuteEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_CHECK_PLAYERS:
                // Heroic Will ended or the player has been resurrected
                DoOnPlayers([](Player* player)
                {
                    if (!player->HasAura(SPELL_TWILIGHT_SHIFT) && !player->HasAura(SPELL_HEROIC_WILL))
                        player->CastSpell(player, SPELL_TWILIGHT_SHIFT, true);
                });
                events.Repeat(500ms);
                break;
            case EVENT_HOUR_OF_TWILIGHT:
                Talk(SAY_HOUR_OF_TWILIGHT);
                Talk(SAY_ANNOUNCE_HOUR_OF_TWILIGHT);
                DoCastSelf(SPELL_HOUR_OF_TWILIGHT);
                events.Repeat(45s + 500ms);
                break;
            case EVENT_MORE_UNSTABLE:
                me->RemoveAurasDueToSpell(UnstableMonstrositySpells[_instability]);
                ++_instability;
                DoCastSelf(UnstableMonstrositySpells[_instability], true);
                Talk(SAY_UNSTABLE);
                if (_instability + 1u < UnstableMonstrositySpells.size())
                {
                    Talk(SAY_ANNOUNCE_MORE_UNSTABLE);
                    events.Repeat(1min);
                }
                else
                    Talk(SAY_ANNOUNCE_MAXIMUM_INSTABILITY);
                break;
            case EVENT_TWILIGHT_BURST:
            {
                bool inReach = false;
                DoOnPlayers([&](Player* player) { inReach = inReach || me->IsWithinMeleeRange(player); });
                if (!inReach)
                    DoCastAOE(SPELL_TWILIGHT_BURST);
                events.Repeat(2s);
                break;
            }
            case EVENT_TWILIGHT_ERUPTION:
                Talk(SAY_TWILIGHT_ERUPTION);
                Talk(SAY_ANNOUNCE_TWILIGHT_ERUPTION);
                me->InterruptNonMeleeSpells(true);
                DoCastAOE(SPELL_TWILIGHT_ERUPTION);
                events.Repeat(10s);
                break;
            case EVENT_THRALL:
                if (Creature* thrall = instance->GetCreature(DATA_THRALL_WYRMREST_SUMMIT))
                {
                    thrall->AI()->Talk(SAY_THRALL_LAST_DEFENDER);
                    thrall->AI()->Talk(SAY_THRALL_ANNOUNCE_LAST_DEFENDER);
                    DoOnPlayers([thrall](Player* player)
                    {
                        if (uint32 spellId = GetLastDefenderSpell(player))
                        {
                            thrall->AddAura(spellId, player);
                            thrall->AddAura(SPELL_LAST_DEFENDER_SCALE, player);
                        }
                    });
                }
                break;
            case EVENT_ALEXSTRASZA:
                CallAspect(DATA_ALEXSTRASZA_WYRMREST_SUMMIT, SPELL_GIFT_OF_LIFE_SUMMON);
                break;
            case EVENT_YSERA:
                CallAspect(DATA_YSERA_WYRMREST_SUMMIT, SPELL_ESSENCE_OF_DREAMS_SUMMON);
                break;
            case EVENT_KALECGOS:
                CallAspect(DATA_KALECGOS_WYRMREST_SUMMIT, SPELL_SOURCE_OF_MAGIC_SUMMON);
                break;
            case EVENT_NOZDORMU:
                CallAspect(DATA_NOZDORMU_WYRMREST_SUMMIT, SPELL_TIMELOOP);
                break;
            default:
                break;
        }
    }

private:
    template<class T>
    void DoOnPlayers(T&& worker) const
    {
        me->GetMap()->DoOnPlayers([&](Player* player)
        {
            if (player->IsAlive() && !player->IsGameMaster() && me->IsWithinDist(player, SummitRange))
                worker(player);
        });
    }

    void CallAspect(uint32 aspectData, uint32 spellId)
    {
        if (Creature* aspect = instance->GetCreature(aspectData))
        {
            aspect->AI()->Talk(SAY_ASPECT_SUPPORT);
            aspect->AI()->Talk(SAY_ASPECT_ANNOUNCE_SUPPORT);
            aspect->CastSpell(aspect, spellId, true);
        }
    }

    void CleanUp()
    {
        instance->SendEncounterUnit(ENCOUNTER_FRAME_DISENGAGE, me);
        for (uint32 spellId : { SPELL_TWILIGHT_SHIFT, SPELL_HEROIC_WILL, SPELL_HEROIC_WILL_BUTTON, SPELL_LOOMING_DARKNESS, SPELL_FADING_LIGHT_TANK, SPELL_FADING_LIGHT, SPELL_FADED_INTO_TWILIGHT,
            SPELL_LAST_DEFENDER_SCALE, SPELL_LAST_DEFENDER_WARRIOR, SPELL_LAST_DEFENDER_DRUID, SPELL_LAST_DEFENDER_PALADIN, SPELL_LAST_DEFENDER_DEATH_KNIGHT,
            SPELL_GIFT_OF_LIFE, SPELL_ESSENCE_OF_DREAMS, SPELL_SOURCE_OF_MAGIC, SPELL_TIMELOOP })
            instance->DoRemoveAurasDueToSpellOnPlayers(sSpellMgr->GetSpellIdForDifficulty(spellId, me));

        std::list<GameObject*> gifts;
        for (uint32 entry : { GO_GIFT_OF_LIFE, GO_ESSENCE_OF_DREAMS, GO_SOURCE_OF_MAGIC })
            me->GetGameObjectListWithEntryInGrid(gifts, entry, SummitRange);
        for (GameObject* gift : gifts)
            gift->Delete();
    }

    // His remains are out of reach, the reward appears on the summit
    void SummonCache()
    {
        uint32 cacheId = 0;
        switch (me->GetMap()->GetDifficulty())
        {
            case RAID_DIFFICULTY_10MAN_NORMAL:
                cacheId = GO_LESSER_CACHE_10_NORMAL;
                break;
            case RAID_DIFFICULTY_25MAN_NORMAL:
                cacheId = GO_LESSER_CACHE_25_NORMAL;
                break;
            case RAID_DIFFICULTY_10MAN_HEROIC:
                cacheId = GO_LESSER_CACHE_10_HEROIC;
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                cacheId = GO_LESSER_CACHE_25_HEROIC;
                break;
            default:
                return;
        }

        me->SummonGameObject(cacheId, LesserCacheSummonPosition, QuaternionData::fromEulerAnglesZYX(LesserCacheSummonPosition.GetOrientation(), 0.f, 0.f), WEEK, GO_SUMMON_TIMED_DESPAWN);
    }

    EventMap _introEvents;
    uint8 _instability;
    std::map<ObjectGuid, uint32> _hourOfTwilightHits;
};

// 56667 - Thrall
struct npc_dragon_soul_thrall_summit : public ScriptedAI
{
    npc_dragon_soul_thrall_summit(Creature* creature) : ScriptedAI(creature), _instance(creature->GetInstanceScript()), _firstAttempt(true) { }

    void JustAppeared() override
    {
        UpdateAvailability();
    }

    void SetData(uint32 type, uint32 /*bossId*/) override
    {
        if (type == DATA_BOSS_STATE_CHANGED)
            UpdateAvailability();
    }

    bool GossipHello(Player* player) override
    {
        InitGossipMenuFor(player, GOSSIP_MENU_THRALL);
        if (CanStartEvent())
            AddGossipItemFor(player, GOSSIP_MENU_THRALL, _firstAttempt ? GOSSIP_OPTION_BEGIN_RITUAL : GOSSIP_OPTION_CONTINUE_RITUAL, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF);
        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_THRALL, me), me->GetGUID());
        return true;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (!CanStartEvent())
            return true;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        if (_firstAttempt)
            Talk(SAY_THRALL_START_EVENT);
        _firstAttempt = false;

        if (Creature* ysera = _instance->GetCreature(DATA_YSERA_WYRMREST_SUMMIT))
            ysera->AI()->Talk(SAY_YSERA_ULTRAXION_ARRIVES);
        me->GetMap()->SummonCreature(BOSS_ULTRAXION, UltraxionSummonPosition);
        return true;
    }

private:
    bool CanStartEvent() const
    {
        return _instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE && _instance->GetBossState(DATA_ULTRAXION) != DONE
            && !_instance->GetCreature(DATA_ULTRAXION) && !_instance->IsEncounterInProgress();
    }

    void UpdateAvailability()
    {
        if (_instance->GetBossState(DATA_HAGARA_THE_STORMBINDER) == DONE && _instance->GetBossState(DATA_ULTRAXION) != DONE && _instance->GetBossState(DATA_ULTRAXION) != IN_PROGRESS)
            me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        else
            me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    InstanceScript* const _instance;
    bool _firstAttempt;
};

// 209873 - Gift of Life, 209874 - Essence of Dreams, 209875 - Source of Magic
struct go_ultraxion_aspect_gift : public GameObjectAI
{
    go_ultraxion_aspect_gift(GameObject* go) : GameObjectAI(go) { }

    bool GossipHello(Player* player) override
    {
        // Only healers can use the gifts and nobody can hold two of them
        if (!IsHealer(player))
            return true;

        return std::any_of(AspectGifts.begin(), AspectGifts.end(), [player](uint32 spellId) { return player->HasAura(spellId); });
    }
};

// 106368 - Twilight Shift
class spell_ultraxion_twilight_shift : public AuraScript
{
    void HandlePhase(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // Ultraxion, the Aspects and their gifts are part of both realms.
        // The realms are told apart by this aura, a different phase would hide them
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectApply.Register(&spell_ultraxion_twilight_shift::HandlePhase, EFFECT_2, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove.Register(&spell_ultraxion_twilight_shift::HandlePhase, EFFECT_2, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 109176 - Twilight Instability
class spell_ultraxion_twilight_instability_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        if (targets.empty())
            return;

        Unit* victim = GetCaster()->GetVictim();
        if (victim && std::find(targets.begin(), targets.end(), victim) != targets.end())
        {
            targets.clear();
            targets.push_back(victim);
        }
        else
            Trinity::Containers::RandomResize(targets, 1);
    }

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->CastSpell(GetHitUnit(), SPELL_TWILIGHT_INSTABILITY, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_instability_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_ultraxion_twilight_instability_targeting::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 106375, 109182, 109183, 109184 - Twilight Instability
class spell_ultraxion_twilight_instability : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        _targetCount = targets.size();
    }

    void SplitDamage(SpellEffIndex /*effIndex*/)
    {
        if (_targetCount)
            SetHitDamage(GetHitDamage() / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_twilight_instability::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnEffectHitTarget.Register(&spell_ultraxion_twilight_instability::SplitDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }

    size_t _targetCount = 0;
};

// 106371, 109415, 109416, 109417 - Hour of Twilight
class spell_ultraxion_hour_of_twilight : public AuraScript
{
    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();
        if (Unit* victim = GetTarget()->GetVictim())
            GetTarget()->CastSpell(victim, GetSpellInfo()->Effects[EFFECT_2].TriggerSpell, aurEff);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_ultraxion_hour_of_twilight::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 103327 - Hour of Twilight
class spell_ultraxion_hour_of_twilight_damage : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target); });
        _targetCount = targets.size();
    }

    void FilterDoomedTargets(std::list<WorldObject*>& targets)
    {
        // Looming Darkness kills everybody who has been hit before
        targets.remove_if([](WorldObject* target) { return !IsInTwilightRealm(target) || !target->ToPlayer()->HasAura(SPELL_LOOMING_DARKNESS); });
    }

    void CheckShield()
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster)
            return;

        // The Aspects get hit when there are not enough players in the Twilight Realm
        size_t requiredTargets = 1;
        switch (caster->GetMap()->GetDifficulty())
        {
            case RAID_DIFFICULTY_25MAN_NORMAL:
                requiredTargets = 3;
                break;
            case RAID_DIFFICULTY_10MAN_HEROIC:
                requiredTargets = 2;
                break;
            case RAID_DIFFICULTY_25MAN_HEROIC:
                requiredTargets = 5;
                break;
            default:
                break;
        }

        if (_targetCount < requiredTargets)
            caster->AI()->DoAction(ACTION_SHIELD_DESTROYED);
    }

    void CountHits()
    {
        if (Player* player = GetHitPlayer())
            if (Creature* caster = GetCaster()->ToCreature())
                caster->AI()->SetGUID(player->GetGUID(), DATA_HIT_BY_HOUR_OF_TWILIGHT);
    }

    void ApplyLoomingDarkness()
    {
        if (GetCaster()->GetMap()->IsHeroic())
            if (Unit* target = GetHitUnit())
                target->CastSpell(target, SPELL_LOOMING_DARKNESS, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterDoomedTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_hour_of_twilight_damage::FilterTargets, EFFECT_2, TARGET_UNIT_SRC_AREA_ENTRY);
        AfterCast.Register(&spell_ultraxion_hour_of_twilight_damage::CheckShield);
        AfterHit.Register(&spell_ultraxion_hour_of_twilight_damage::CountHits);
        AfterHit.Register(&spell_ultraxion_hour_of_twilight_damage::ApplyLoomingDarkness);
    }

    size_t _targetCount = 0;
};

// 105925, 110068, 110069, 110070 - Fading Light
// 109075, 110078, 110079, 110080 - Fading Light
class spell_ultraxion_fading_light_targeting : public SpellScript
{
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        // The current target gets the effect through a spell of its own
        Unit* victim = GetCaster()->GetVictim();
        targets.remove_if([victim](WorldObject* target) { return target->GetTypeId() != TYPEID_PLAYER || target == victim; });

        Map* map = GetCaster()->GetMap();
        Trinity::Containers::RandomResize(targets, map->Is25ManRaid() ? (map->IsHeroic() ? 6 : 3) : (map->IsHeroic() ? 2 : 1));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_fading_light_targeting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

class spell_ultraxion_fading_light : public AuraScript
{
    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        int32 const duration = irand(5, 10) * IN_MILLISECONDS;
        SetMaxDuration(duration);
        SetDuration(duration);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (!GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            return;

        Unit* target = GetTarget();
        target->CastSpell(target, IsInTwilightRealm(target) ? SPELL_FADING_LIGHT_KILL : SPELL_FADED_INTO_TWILIGHT, true);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_ultraxion_fading_light::AfterApply, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_ultraxion_fading_light::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 105900 - Essence of Dreams
class spell_ultraxion_essence_of_dreams : public AuraScript
{
    bool CheckProc(ProcEventInfo& eventInfo)
    {
        HealInfo* healInfo = eventInfo.GetHealInfo();
        return healInfo && healInfo->GetHeal() && healInfo->GetSpellInfo() && healInfo->GetSpellInfo()->Id != SPELL_ESSENCE_OF_DREAMS_HEAL;
    }

    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();
        _healing += eventInfo.GetHealInfo()->GetHeal();
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        if (!_healing)
            return;

        int32 const healing = int32(std::min<uint64>(_healing, std::numeric_limits<int32>::max()));
        _healing = 0;
        GetTarget()->CastSpell(GetTarget(), SPELL_ESSENCE_OF_DREAMS_HEAL, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_BASE_POINT0, healing));
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_ultraxion_essence_of_dreams::CheckProc);
        OnEffectProc.Register(&spell_ultraxion_essence_of_dreams::HandleProc, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
        OnEffectPeriodic.Register(&spell_ultraxion_essence_of_dreams::HandlePeriodic, EFFECT_1, SPELL_AURA_PERIODIC_DUMMY);
    }

    uint64 _healing = 0;
};

// 105996 - Essence of Dreams
class spell_ultraxion_essence_of_dreams_heal : public SpellScript
{
    void CountTargets(std::list<WorldObject*>& targets)
    {
        _targetCount = targets.size();
    }

    void SplitHeal(SpellEffIndex /*effIndex*/)
    {
        // The healing has been increased by all the modifiers already
        if (_targetCount)
            SetHitHeal(GetSpellValue()->EffectBasePoints[EFFECT_0] / int32(_targetCount));
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_ultraxion_essence_of_dreams_heal::CountTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget.Register(&spell_ultraxion_essence_of_dreams_heal::SplitHeal, EFFECT_0, SPELL_EFFECT_HEAL);
    }

    size_t _targetCount = 0;
};

// 105984 - Timeloop
class spell_ultraxion_timeloop : public AuraScript
{
    void CalculateAmount(AuraEffect const* /*aurEff*/, int32& amount, bool& /*canBeRecalculated*/)
    {
        // Unlimited, only a deadly attack uses it up
        amount = -1;
    }

    void Absorb(AuraEffect* aurEff, DamageInfo& dmgInfo, uint32& absorbAmount)
    {
        Unit* target = GetTarget();
        if (dmgInfo.GetDamage() < target->GetHealth())
        {
            absorbAmount = 0;
            return;
        }

        absorbAmount = dmgInfo.GetDamage();
        target->CastSpell(target, SPELL_TIMELOOP_HEAL, CastSpellExtraArgs(aurEff).AddSpellMod(SPELLVALUE_BASE_POINT0, int32(target->GetMaxHealth())));
        Remove();
    }

    void Register() override
    {
        DoEffectCalcAmount.Register(&spell_ultraxion_timeloop::CalculateAmount, EFFECT_1, SPELL_AURA_SCHOOL_ABSORB);
        OnEffectAbsorb.Register(&spell_ultraxion_timeloop::Absorb, EFFECT_1);
    }
};
}

void AddSC_boss_ultraxion()
{
    using namespace DragonSoul;
    using namespace DragonSoul::Ultraxion;
    RegisterDragonSoulCreatureAI(boss_ultraxion);
    RegisterDragonSoulCreatureAI(npc_dragon_soul_thrall_summit);
    RegisterGameObjectAI(go_ultraxion_aspect_gift);
    RegisterSpellScript(spell_ultraxion_twilight_shift);
    RegisterSpellScript(spell_ultraxion_twilight_instability_targeting);
    RegisterSpellScript(spell_ultraxion_twilight_instability);
    RegisterSpellScript(spell_ultraxion_hour_of_twilight);
    RegisterSpellScript(spell_ultraxion_hour_of_twilight_damage);
    RegisterSpellScript(spell_ultraxion_fading_light_targeting);
    RegisterSpellScript(spell_ultraxion_fading_light);
    RegisterSpellScript(spell_ultraxion_essence_of_dreams);
    RegisterSpellScript(spell_ultraxion_essence_of_dreams_heal);
    RegisterSpellScript(spell_ultraxion_timeloop);
}
