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
 * The three visions of the Naz'jar Battlemaiden in the Shimmering Expanse
 *
 * The Blade of the Naz'jar Battlemaiden puts the player into the body of the Battlemaiden, a vehicle which hides its rider. The vision
 * has its own phase and goes on until the last quest of it is rewarded, the player leaves the vehicle or the Battlemaiden dies.
 */

#include "ScriptMgr.h"
#include "CombatAI.h"
#include "Containers.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

namespace VashjirBattlemaiden
{
enum Quests
{
    // Vision 1
    QUEST_INVASION_OF_VASHJIR_ALLIANCE      = 25760,
    QUEST_INVASION_OF_VASHJIR_HORDE         = 25957,
    QUEST_REOCCUPATION                      = 25619,
    QUEST_THE_REVERED_LADY                  = 25620,
    QUEST_TO_THE_FATHOM_LORDS_CALL          = 25637,
    QUEST_BUILT_TO_LAST                     = 25658,
    QUEST_NOT_SOON_FORGOTTEN                = 25659,

    // Vision 2
    QUEST_SLAUGHTER_OF_BIELARAN_ALLIANCE    = 25755,
    QUEST_SLAUGHTER_OF_BIELARAN_HORDE       = 25966,
    QUEST_BY_HER_LADYS_WORD                 = 25858,
    QUEST_NO_TRESPASS_FORGIVEN              = 25859,
    QUEST_SETTING_AN_EXAMPLE                = 25861,
    QUEST_STOLEN_PROPERTY                   = 25862,
    QUEST_CHOSEN_BURDEN                     = 25863,
    QUEST_THE_CULMINATION_OF_OUR_EFFORTS    = 26191,

    // Vision 3
    QUEST_RISE_FROM_THE_DEEP_ALLIANCE       = 25626,
    QUEST_RISE_FROM_THE_DEEP_HORDE          = 26135,
    QUEST_HER_LADYS_HAND                    = 25629,
    QUEST_AT_ALL_COSTS                      = 25860,
    QUEST_DEVOUT_ASSEMBLY                   = 25896,
    QUEST_FINAL_JUDGEMENT                   = 25951
};

enum Creatures
{
    NPC_BATTLEMAIDEN_VISION_1               = 39584,
    NPC_BATTLEMAIDEN_VISION_2               = 41225,
    NPC_BATTLEMAIDEN_VISION_3               = 41986,

    NPC_TIME_FOCUS_VISION_1                 = 41160,
    NPC_TIME_FOCUS_VISION_2                 = 41436,
    NPC_TIME_FOCUS_VISION_3                 = 41484,

    NPC_ZINJATAR                            = 41049,
    NPC_IDRAKESS                            = 41455,
    NPC_SIRAKESS                            = 41456,
    NPC_VERATHRESS                          = 41457,
    NPC_KVALDIR_HIGH_SHAMAN                 = 41537,
    NPC_AZRAJAR                             = 41980,
    NPC_LADY_NAZJAR_VISION_3                = 42077,
    NPC_HAGRIM_HOPEBREAKER                  = 42063,

    NPC_KVALDIR_PAINREAVER                  = 41994,
    NPC_KVALDIR_RECKONER                    = 41995,
    NPC_KVALDIR_SKINFLAYER                  = 42060,
    NPC_KVALDIR_DREADBRINGER                = 42061,
    NPC_KVALDIR_FEARWEAVER                  = 42062,

    CREDIT_HONOR_GUARD_RELIEVED             = 41999,
    CREDIT_TEMPLE_INFILTRATED               = 41982,
    CREDIT_BRIDGE_DEFENDED                  = 42135
};

enum Spells
{
    // Visions
    SPELL_VISION_1                          = 73974,
    SPELL_VISION_2                          = 77565,
    SPELL_VISION_3                          = 78264,
    SPELL_RETURN_VISION_1                   = 77287,
    SPELL_RETURN_VISION_2                   = 77590,
    SPELL_RETURN_VISION_3                   = 78262,
    SPELL_CREDIT_VISION_1                   = 77283,
    SPELL_CREDIT_VISION_2                   = 77284,
    SPELL_CREDIT_VISION_3                   = 77285,

    // Battlemaiden
    SPELL_SPIRIT_STRIKE                     = 75678,
    SPELL_IMPALING_PULL                     = 75684,
    SPELL_SPINNING_TRIDENT                  = 75698,
    SPELL_FRENZIED_RUSH                     = 76664,
    SPELL_SOUL_FEAST                        = 77001,
    SPELL_BATTLEMAIDENS_FERVOR              = 76789,

    // By Her Lady's Word, Devout Assembly
    SPELL_CREDIT_ZINJATAR                   = 77633,
    SPELL_CREDIT_IDRAKESS                   = 77634,
    SPELL_CREDIT_SIRAKESS                   = 77635,
    SPELL_CREDIT_TIDE_PRIESTESS             = 78266,
    SPELL_CREDIT_AZRAJAR                    = 78267
};

enum BroadcastTexts
{
    TEXT_VISION_ALREADY_WITNESSED           = 41155,
    TEXT_VISION_NOT_ATTUNED                 = 41156,
    TEXT_NEW_ABILITY                        = 41701
};

struct VisionInfo
{
    uint32 VisionSpell;
    uint32 ReturnSpell;
    uint32 CreditSpell;
    uint32 Battlemaiden;
    uint32 TimeFocus;
    std::array<uint32, 2> MainQuests;
    std::vector<uint32> Quests;     // the last one gives the credit for the main quest
    Position Focus;
};

static std::array<VisionInfo, 3> const Visions =
{{
    {
        SPELL_VISION_1, SPELL_RETURN_VISION_1, SPELL_CREDIT_VISION_1, NPC_BATTLEMAIDEN_VISION_1, NPC_TIME_FOCUS_VISION_1,
        {{ QUEST_INVASION_OF_VASHJIR_ALLIANCE, QUEST_INVASION_OF_VASHJIR_HORDE }},
        { QUEST_REOCCUPATION, QUEST_THE_REVERED_LADY, QUEST_TO_THE_FATHOM_LORDS_CALL, QUEST_BUILT_TO_LAST, QUEST_NOT_SOON_FORGOTTEN },
        { -7193.88f, 4717.12f, -594.475f }
    },
    {
        SPELL_VISION_2, SPELL_RETURN_VISION_2, SPELL_CREDIT_VISION_2, NPC_BATTLEMAIDEN_VISION_2, NPC_TIME_FOCUS_VISION_2,
        {{ QUEST_SLAUGHTER_OF_BIELARAN_ALLIANCE, QUEST_SLAUGHTER_OF_BIELARAN_HORDE }},
        { QUEST_BY_HER_LADYS_WORD, QUEST_NO_TRESPASS_FORGIVEN, QUEST_SETTING_AN_EXAMPLE, QUEST_STOLEN_PROPERTY, QUEST_CHOSEN_BURDEN, QUEST_THE_CULMINATION_OF_OUR_EFFORTS },
        { -7299.18f, 5271.07f, -426.64f }
    },
    {
        SPELL_VISION_3, SPELL_RETURN_VISION_3, SPELL_CREDIT_VISION_3, NPC_BATTLEMAIDEN_VISION_3, NPC_TIME_FOCUS_VISION_3,
        {{ QUEST_RISE_FROM_THE_DEEP_ALLIANCE, QUEST_RISE_FROM_THE_DEEP_HORDE }},
        { QUEST_HER_LADYS_HAND, QUEST_DEVOUT_ASSEMBLY, QUEST_AT_ALL_COSTS, QUEST_FINAL_JUDGEMENT },
        { -7263.79f, 5071.66f, -243.356f }
    }
}};

static constexpr uint32 MAP_EASTERN_KINGDOMS    = 0;
static constexpr uint32 ZONE_SHIMMERING_EXPANSE = 5144;
static constexpr float MAX_DISTANCE_TO_FOCUS    = 2200.0f;  // everything that belongs to the visions is nearer than 1700 yards

static VisionInfo const* GetVisionByFocus(uint32 entry)
{
    for (VisionInfo const& vision : Visions)
        if (vision.TimeFocus == entry)
            return &vision;

    return nullptr;
}

static VisionInfo const* GetVisionByBattlemaiden(uint32 entry)
{
    for (VisionInfo const& vision : Visions)
        if (vision.Battlemaiden == entry)
            return &vision;

    return nullptr;
}

static bool IsMainQuestIncomplete(Player const* player, VisionInfo const& vision)
{
    return std::any_of(vision.MainQuests.begin(), vision.MainQuests.end(), [player](uint32 questId)
    {
        return player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE;
    });
}

static bool IsMainQuestDone(Player const* player, VisionInfo const& vision)
{
    return std::any_of(vision.MainQuests.begin(), vision.MainQuests.end(), [player](uint32 questId)
    {
        QuestStatus status = player->GetQuestStatus(questId);
        return status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED;
    });
}

static bool HasQuestOfVision(Player const* player, VisionInfo const& vision)
{
    return std::any_of(vision.Quests.begin(), vision.Quests.end(), [player](uint32 questId)
    {
        QuestStatus status = player->GetQuestStatus(questId);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    });
}

// The player still has something to do in the vision
static bool IsVisionNeeded(Player const* player, VisionInfo const& vision)
{
    return HasQuestOfVision(player, vision) || (IsMainQuestIncomplete(player, vision) && !player->GetQuestRewardStatus(vision.Quests.back()));
}

static Creature* GetBattlemaiden(Player const* player)
{
    Creature* vehicle = player->GetVehicleCreatureBase();
    return vehicle && GetVisionByBattlemaiden(vehicle->GetEntry()) ? vehicle : nullptr;
}

// Ends the vision and brings the player back to the time focus, away from the places which are full of enemies today
static void EndVision(Player* player, VisionInfo const& vision)
{
    player->RemoveAurasDueToSpell(vision.VisionSpell);

    player->m_Events.AddEventAtOffset([player, returnSpell = vision.ReturnSpell, focus = vision.Focus]()
    {
        // Dead players and players who left by a teleport stay where they are
        if (!player->IsInWorld() || player->IsBeingTeleported() || !player->IsAlive() || player->GetVehicle())
            return;

        if (player->GetMapId() != MAP_EASTERN_KINGDOMS || player->GetExactDist2d(focus) > 2.0f * MAX_DISTANCE_TO_FOCUS)
            return;

        player->CastSpell(player, returnSpell, true);
    }, 500ms);
}

// Players within the distance who are the Battlemaiden and need the given objective
static std::vector<Player*> GetBattlemaidensWithQuest(Creature const* source, uint32 questId, float distance)
{
    std::vector<Player*> players;
    source->GetPlayerListInGrid(players, distance);
    players.erase(std::remove_if(players.begin(), players.end(), [source, questId](Player const* player)
    {
        return !player->IsAlive() || !player->IsInPhase(source) || player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE || !GetBattlemaiden(player);
    }), players.end());
    return players;
}

// ----------------------------------------------------------------------------------------------------------------------------------
// The Battlemaiden

enum BattlemaidenMisc
{
    SEAT_PLAYER                             = 0,
    SEAT_CAPTIVE                            = 1,

    SAY_BATTLEMAIDEN                        = 0,

    ACTION_JOIN_THE_BATTLE                  = 1,

    TIME_UNTIL_VISION_ENDS                  = 15000
};

static constexpr float CAPTURE_HEALTH_PCT   = 50.0f;    // estimate

// 39584, 41225, 41986 - Naz'jar Battlemaiden
struct npc_vashjir_battlemaiden : public VehicleAI
{
    npc_vashjir_battlemaiden(Creature* creature) : VehicleAI(creature), _vision(GetVisionByBattlemaiden(creature->GetEntry())),
        _abilities(0), _checkTimer(0), _endTimer(0), _emptyTimer(0) { }

    void JustAppeared() override
    {
        VehicleAI::JustAppeared();
        DoCastSelf(SPELL_BATTLEMAIDENS_FERVOR, true);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player || seatId != SEAT_PLAYER)
            return;

        if (apply)
        {
            _playerGUID = player->GetGUID();
            _abilities = 0;
            UpdateAbilities(player);
        }
        else
        {
            _playerGUID.Clear();
            RemoveCaptive();
            EndVision(player, *_vision);
            if (me->IsAlive())
                me->DespawnOrUnsummon(1s);
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        RemoveCaptive();
        me->DespawnOrUnsummon(3s);
    }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (!me->IsAlive())
            return;

        Player* player = _playerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player)
        {
            // The player never entered or is gone
            _emptyTimer += diff;
            if (_emptyTimer >= 5000)
            {
                _emptyTimer = 0;
                RemoveCaptive();
                me->DespawnOrUnsummon();
            }
            return;
        }

        _emptyTimer = 0;
        _checkTimer += diff;
        if (_checkTimer < 500)
            return;

        uint32 elapsed = _checkTimer;
        _checkTimer = 0;

        if (me->GetExactDist2d(_vision->Focus) > MAX_DISTANCE_TO_FOCUS || me->GetZoneId() != ZONE_SHIMMERING_EXPANSE)
        {
            player->ExitVehicle();
            return;
        }

        if (IsVisionNeeded(player, *_vision))
            _endTimer = 0;
        else
        {
            _endTimer += elapsed;
            if (_endTimer >= TIME_UNTIL_VISION_ENDS)
            {
                player->ExitVehicle();
                return;
            }
        }

        UpdateAbilities(player);
        UpdateCaptive(player);
    }

private:
    // The player attunes himself with the Battlemaiden during the first vision
    uint32 GetAbilityCount(Player const* player) const
    {
        if (_vision->VisionSpell != SPELL_VISION_1 || player->GetQuestRewardStatus(QUEST_TO_THE_FATHOM_LORDS_CALL))
            return 5;

        if (player->GetQuestRewardStatus(QUEST_THE_REVERED_LADY))
            return 4;

        if (player->GetQuestRewardStatus(QUEST_REOCCUPATION))
            return 3;

        return 2;
    }

    void UpdateAbilities(Player* player)
    {
        static std::array<uint32, 5> const abilities = {{ SPELL_SPIRIT_STRIKE, SPELL_IMPALING_PULL, SPELL_SPINNING_TRIDENT, SPELL_FRENZIED_RUSH, SPELL_SOUL_FEAST }};

        uint32 count = GetAbilityCount(player);
        if (count == _abilities)
            return;

        for (uint32 i = 0; i < abilities.size(); ++i)
            me->m_spells[i] = i < count ? abilities[i] : 0;

        if (_abilities && count > _abilities)
            me->Whisper(TEXT_NEW_ABILITY, player, true);

        _abilities = count;
        player->VehicleSpellInitialize();
    }

    // Setting An Example: a weakened High-Shaman is bound and carried to the executioner
    void UpdateCaptive(Player* player)
    {
        if (_vision->VisionSpell != SPELL_VISION_2)
            return;

        if (player->GetQuestStatus(QUEST_SETTING_AN_EXAMPLE) != QUEST_STATUS_INCOMPLETE)
        {
            RemoveCaptive();
            return;
        }

        if (Creature* captive = ObjectAccessor::GetCreature(*me, _captiveGUID))
        {
            if (Creature* executioner = me->FindNearestCreature(NPC_VERATHRESS, 15.0f))
            {
                _captiveGUID.Clear();
                captive->ExitVehicle();
                executioner->AI()->SetGUID(captive->GetGUID());
                player->KilledMonsterCredit(NPC_VERATHRESS);
            }
            return;
        }

        std::vector<Creature*> shamans;
        me->GetCreatureListWithEntryInGrid(shamans, NPC_KVALDIR_HIGH_SHAMAN, 40.0f);
        for (Creature* shaman : shamans)
        {
            if (!shaman->IsAlive() || shaman->IsSummon() || (!shaman->IsInCombatWith(me) && !shaman->IsInCombatWith(player)) || shaman->GetHealthPct() > CAPTURE_HEALTH_PCT)
                continue;

            Position pos = shaman->GetPosition();
            shaman->DespawnOrUnsummon(0s, 60s);

            if (Creature* captive = me->SummonCreature(NPC_KVALDIR_HIGH_SHAMAN, pos, TEMPSUMMON_TIMED_DESPAWN, 10min))
            {
                captive->SetReactState(REACT_PASSIVE);
                captive->SetFaction(me->GetFaction());
                captive->SetImmuneToAll(true);
                captive->setRegeneratingHealth(false);
                captive->SetHealth(captive->CountPctFromMaxHealth(int32(CAPTURE_HEALTH_PCT)));
                captive->EnterVehicle(me, SEAT_CAPTIVE);
                _captiveGUID = captive->GetGUID();
            }
            break;
        }
    }

    void RemoveCaptive()
    {
        if (_captiveGUID.IsEmpty())
            return;

        if (Creature* captive = ObjectAccessor::GetCreature(*me, _captiveGUID))
            captive->DespawnOrUnsummon(1ms);
        _captiveGUID.Clear();
    }

    VisionInfo const* _vision;
    ObjectGuid _playerGUID;
    ObjectGuid _captiveGUID;
    uint32 _abilities;
    uint32 _checkTimer;
    uint32 _endTimer;
    uint32 _emptyTimer;
};

// 77292 - Blade of the Naz'jar Battlemaiden
class spell_vashjir_blade_of_the_battlemaiden : public SpellScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_VISION_1, SPELL_VISION_2, SPELL_VISION_3, SPELL_CREDIT_VISION_1, SPELL_CREDIT_VISION_2, SPELL_CREDIT_VISION_3 });
    }

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        Creature* focus = GetHitCreature();
        if (!player || !focus || player->GetVehicle())
            return;

        VisionInfo const* vision = GetVisionByFocus(focus->GetEntry());
        if (!vision)
            return;

        if (IsVisionNeeded(player, *vision))
        {
            player->CastSpell(player, vision->VisionSpell, true);
            return;
        }

        // The main quest was abandoned after the vision had been finished and was taken again
        if (IsMainQuestIncomplete(player, *vision))
        {
            focus->Whisper(TEXT_VISION_ALREADY_WITNESSED, player, true);
            player->CastSpell(player, vision->CreditSpell, true);
            return;
        }

        focus->Whisper(IsMainQuestDone(player, *vision) ? TEXT_VISION_ALREADY_WITNESSED : TEXT_VISION_NOT_ATTUNED, player, true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_blade_of_the_battlemaiden::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 73974, 77565, 78264 - Naz'jar Battlemaiden
class spell_vashjir_battlemaiden_vision : public AuraScript
{
    // The phases of the area depend on this aura. They are otherwise only updated when a quest or the area changes
    void HandlePhases(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PhasingHandler::OnConditionChange(GetTarget());
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_vashjir_battlemaiden_vision::HandlePhases, EFFECT_2, SPELL_AURA_SCREEN_EFFECT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_vashjir_battlemaiden_vision::HandlePhases, EFFECT_2, SPELL_AURA_SCREEN_EFFECT, AURA_EFFECT_HANDLE_REAL);
    }
};

// The vision ends when the player leaves the game. His character is saved while he is still inside
class player_vashjir_battlemaiden_vision : public PlayerScript
{
public:
    player_vashjir_battlemaiden_vision() : PlayerScript("player_vashjir_battlemaiden_vision") { }

    void OnLogin(Player* player, bool /*firstLogin*/) override
    {
        for (VisionInfo const& vision : Visions)
            if (player->HasAura(vision.VisionSpell) && !player->GetVehicle())
                EndVision(player, vision);
    }
};

// 75685 - Impaling Pull
class spell_vashjir_battlemaiden_impaling_pull : public SpellScript
{
    void HandlePull(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!target || !target->IsAlive())
            return;

        target->CastSpell(GetCaster()->GetNearPosition(3.0f, 0.0f), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_battlemaiden_impaling_pull::HandlePull, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 76664 - Frenzied Rush
class spell_vashjir_battlemaiden_frenzied_rush : public SpellScript
{
    // The area of the spell is a circle, but only enemies in a straight line are hit
    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        Unit* target = GetExplTargetUnit();
        if (!target)
            return;

        targets.remove_if([caster, target](WorldObject const* object)
        {
            return object != target && !object->IsInBetween(caster, target, 5.0f);
        });
    }

    // The spell itself does not generate threat, the enemies would not notice the attack
    void StartFight()
    {
        Unit* target = GetHitUnit();
        if (target->IsAlive() && !target->IsEngagedBy(GetCaster()))
            target->EngageWithTarget(GetCaster());
    }

    void Register() override
    {
        OnObjectAreaTargetSelect.Register(&spell_vashjir_battlemaiden_frenzied_rush::FilterTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ENEMY);
        OnObjectAreaTargetSelect.Register(&spell_vashjir_battlemaiden_frenzied_rush::FilterTargets, EFFECT_2, TARGET_UNIT_DEST_AREA_ENEMY);
        AfterHit.Register(&spell_vashjir_battlemaiden_frenzied_rush::StartFight);
    }
};

// 75698 - Spinning Trident
class spell_vashjir_battlemaiden_spinning_trident : public SpellScript
{
    // The first effect belongs to a captive on the second seat. The spell would fail without a target for it
    void SelectTarget(WorldObject*& target)
    {
        if (!target)
            target = GetCaster();
    }

    void Register() override
    {
        OnObjectTargetSelect.Register(&spell_vashjir_battlemaiden_spinning_trident::SelectTarget, EFFECT_0, TARGET_UNIT_PASSENGER_1);
    }
};

// 77001 - Soul Feast
class spell_vashjir_battlemaiden_soul_feast : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetHitUnit()->CastSpell(GetCaster(), uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_vashjir_battlemaiden_soul_feast::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ----------------------------------------------------------------------------------------------------------------------------------
// People of the visions

// Several lines of one speaker, one after another
struct VisionSpeakerAI : public ScriptedAI
{
    VisionSpeakerAI(Creature* creature) : ScriptedAI(creature) { }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        UpdateVictim();
    }

protected:
    void SpeakLines(Player const* player, uint8 first, uint8 last)
    {
        ObjectGuid playerGUID = player->GetGUID();
        _scheduler.CancelAll();
        for (uint8 line = first; line <= last; ++line)
        {
            _scheduler.Schedule(Milliseconds(1 + (line - first) * 5000), [this, line, playerGUID](TaskContext /*context*/)
            {
                Talk(line, ObjectAccessor::GetPlayer(*me, playerGUID));
            });
        }
    }

    TaskScheduler _scheduler;
};

// 40978 - Fathom-Stalker Azjentus
struct npc_vashjir_fathom_stalker_azjentus : public VisionSpeakerAI
{
    npc_vashjir_fathom_stalker_azjentus(Creature* creature) : VisionSpeakerAI(creature) { }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_REOCCUPATION)
            return;

        ObjectGuid playerGUID = player->GetGUID();
        _scheduler.CancelAll();
        Talk(0, player);
        _scheduler.Schedule(5s, [this, playerGUID](TaskContext /*context*/)
        {
            if (Player* target = ObjectAccessor::GetPlayer(*me, playerGUID))
                if (Creature* battlemaiden = GetBattlemaiden(target))
                    battlemaiden->AI()->Talk(SAY_BATTLEMAIDEN);
        }).Schedule(9s, [this, playerGUID](TaskContext /*context*/)
        {
            Talk(1, ObjectAccessor::GetPlayer(*me, playerGUID));
        });
    }
};

// By Her Lady's Word: the player needs the credit of this speaker
static bool NeedsToSpeakTo(Player const* player, uint32 entry)
{
    return player->GetQuestStatus(QUEST_BY_HER_LADYS_WORD) == QUEST_STATUS_INCOMPLETE && !player->GetReqKillOrCastCurrentCount(QUEST_BY_HER_LADYS_WORD, entry);
}

// 41049 - Fathom-Lord Zin'jatar
enum Zinjatar
{
    SAY_ZINJATAR_CITY_ROUTED                = 0,
    SAY_ZINJATAR_BEST_MEN                   = 2,
    EMOTE_ZINJATAR_ENTERED_THE_BATTLE       = 3
};

struct npc_vashjir_fathom_lord_zinjatar : public VisionSpeakerAI
{
    npc_vashjir_fathom_lord_zinjatar(Creature* creature) : VisionSpeakerAI(creature) { }

    void Reset() override
    {
        me->SetImmuneToAll(true);
    }

    // He helps against Hagrim, who is too strong for the Battlemaiden alone. Lady Naz'jar never leaves her place
    void DoAction(int32 action) override
    {
        if (action != ACTION_JOIN_THE_BATTLE)
            return;

        if (Creature* hagrim = me->FindNearestCreature(NPC_HAGRIM_HOPEBREAKER, 100.0f))
        {
            Talk(EMOTE_ZINJATAR_ENTERED_THE_BATTLE);
            me->SetImmuneToAll(false);
            AttackStart(hagrim);
        }
    }

    // He needs less than two minutes for him. Every player on the bridge gets the credit when Hagrim falls
    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (victim->GetEntry() == NPC_HAGRIM_HOPEBREAKER)
            damage = victim->CountPctFromMaxHealth(2);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

    bool GossipHello(Player* player) override
    {
        if (!NeedsToSpeakTo(player, NPC_ZINJATAR))
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_CREDIT_ZINJATAR, true);
        SpeakLines(player, SAY_ZINJATAR_CITY_ROUTED, SAY_ZINJATAR_BEST_MEN);
        return true;
    }
};

// 41456 - Lady Sira'kess
struct npc_vashjir_lady_sirakess : public VisionSpeakerAI
{
    npc_vashjir_lady_sirakess(Creature* creature) : VisionSpeakerAI(creature) { }

    bool GossipHello(Player* player) override
    {
        if (!NeedsToSpeakTo(player, NPC_SIRAKESS))
            return false;

        CloseGossipMenuFor(player);
        player->CastSpell(player, SPELL_CREDIT_SIRAKESS, true);
        SpeakLines(player, 0, 1);
        return true;
    }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_DEVOUT_ASSEMBLY:
                Talk(2, player);
                break;
            case QUEST_AT_ALL_COSTS:
                Talk(3, player);
                break;
            default:
                break;
        }
    }
};

// 41455 - Overseer Idra'kess
struct npc_vashjir_overseer_idrakess : public VisionSpeakerAI
{
    npc_vashjir_overseer_idrakess(Creature* creature) : VisionSpeakerAI(creature) { }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (NeedsToSpeakTo(player, NPC_IDRAKESS))
        {
            player->CastSpell(player, SPELL_CREDIT_IDRAKESS, true);
            Talk(0, player);
        }
        return true;
    }
};

// 41457 - Executioner Verathress
struct npc_vashjir_executioner_verathress : public VisionSpeakerAI
{
    npc_vashjir_executioner_verathress(Creature* creature) : VisionSpeakerAI(creature) { }

    // The Battlemaiden has brought a High-Shaman
    void SetGUID(ObjectGuid const& guid, int32 /*id*/) override
    {
        ObjectGuid captiveGUID = guid;
        if (Creature* captive = ObjectAccessor::GetCreature(*me, captiveGUID))
        {
            captive->DespawnOrUnsummon(20s);
            captive->NearTeleportTo(me->GetNearPosition(3.0f, 0.0f));
            captive->SetFacingToObject(me);
            captive->SetStandState(UNIT_STAND_STATE_KNEEL);
        }

        Talk(0);
        _scheduler.Schedule(5s, [this](TaskContext /*context*/)
        {
            Talk(1);
        }).Schedule(9s, [this, captiveGUID](TaskContext /*context*/)
        {
            me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK2HTIGHT);
            if (Creature* captive = ObjectAccessor::GetCreature(*me, captiveGUID))
                captive->KillSelf();
        }).Schedule(12s, [this](TaskContext /*context*/)
        {
            Talk(2);
        });
    }
};

// They swim towards the temple and are back on their place for the next player soon afterwards
static void LeaveForTheTemple(Creature* creature)
{
    Position dest = creature->GetPosition();
    float angle = creature->GetAngle(Visions[2].Focus);
    dest.m_positionX += 40.0f * std::cos(angle);
    dest.m_positionY += 40.0f * std::sin(angle);
    dest.m_positionZ += 15.0f;
    creature->GetMotionMaster()->MovePoint(0, dest, false);
    creature->DespawnOrUnsummon(6s, 30s);
}

// 41985 - Sira'kess Tide Priestess, 41980 - Fathom-Caller Azrajar
struct npc_vashjir_called_to_the_ritual : public ScriptedAI
{
    npc_vashjir_called_to_the_ritual(Creature* creature) : ScriptedAI(creature), _called(false) { }

    void Reset() override
    {
        _called = false;
    }

    bool GossipSelect(Player* player, uint32 /*menuId*/, uint32 /*gossipListId*/) override
    {
        CloseGossipMenuFor(player);
        if (_called || player->GetQuestStatus(QUEST_DEVOUT_ASSEMBLY) != QUEST_STATUS_INCOMPLETE)
            return true;

        _called = true;
        player->CastSpell(player, me->GetEntry() == NPC_AZRAJAR ? SPELL_CREDIT_AZRAJAR : SPELL_CREDIT_TIDE_PRIESTESS, true);
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Talk(0, player);
        LeaveForTheTemple(me);
        return true;
    }

private:
    bool _called;
};

// 41999 - Naz'jar Honor Guard
struct npc_vashjir_nazjar_honor_guard : public ScriptedAI
{
    npc_vashjir_nazjar_honor_guard(Creature* creature) : ScriptedAI(creature), _relieved(false) { }

    void Reset() override
    {
        _relieved = false;
        _scheduler.CancelAll();
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            CheckOpponent();
            if (!_relieved)
                context.Repeat(1s);
        });
    }

    // The duel lasts until the player ends it
    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (!attacker || !attacker->IsControlledByPlayer())
            if (me->HealthBelowPctDamaged(50, damage))
                damage = 0;
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (victim->GetTypeId() == TYPEID_UNIT && victim->HealthBelowPctDamaged(80, damage))
            damage = 0;
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_relieved)
            ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        if (!_relieved && UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    void CheckOpponent()
    {
        static std::array<uint32, 5> const opponents = {{ NPC_KVALDIR_PAINREAVER, NPC_KVALDIR_RECKONER, NPC_KVALDIR_SKINFLAYER, NPC_KVALDIR_DREADBRINGER, NPC_KVALDIR_FEARWEAVER }};

        for (uint32 entry : opponents)
        {
            Creature* opponent = me->FindNearestCreature(entry, 12.0f);
            if (!opponent)
                continue;

            if (!me->GetVictim() && !opponent->IsInEvadeMode())
                AttackStart(opponent);
            if (!opponent->GetVictim() && !opponent->IsInEvadeMode())
                opponent->AI()->AttackStart(me);
            return;
        }

        std::vector<Player*> players = GetBattlemaidensWithQuest(me, QUEST_HER_LADYS_HAND, 20.0f);
        if (players.empty())
            return;

        _relieved = true;
        me->CombatStop(true);

        for (Player* player : players)
            player->KilledMonsterCredit(CREDIT_HONOR_GUARD_RELIEVED);

        if (Creature* battlemaiden = GetBattlemaiden(players.front()))
        {
            battlemaiden->AI()->Talk(SAY_BATTLEMAIDEN);
            me->SetFacingToObject(battlemaiden);
        }

        _scheduler.Schedule(3s, [this](TaskContext /*context*/)
        {
            Talk(0);
        }).Schedule(5s, [this](TaskContext /*context*/)
        {
            LeaveForTheTemple(me);
        });
    }

    TaskScheduler _scheduler;
    bool _relieved;
};

// 42077 - Lady Naz'jar
enum LadyNazjar
{
    SAY_NAZJAR_DEFEND                       = 0,
    SAY_NAZJAR_ALLIES_ARRIVED               = 1,
    SAY_NAZJAR_VICTORY                      = 2,
    SAY_NAZJAR_RESPECT                      = 3,
    SAY_NAZJAR_ARMIES                       = 5
};

struct npc_vashjir_lady_nazjar : public VisionSpeakerAI
{
    npc_vashjir_lady_nazjar(Creature* creature) : VisionSpeakerAI(creature) { }

    void QuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() == QUEST_FINAL_JUDGEMENT)
            SpeakLines(player, SAY_NAZJAR_RESPECT, SAY_NAZJAR_ARMIES);
    }
};

// 41484 - Battlemaiden Transform Controller, the time focus in the temple
struct npc_vashjir_temple_time_focus : public ScriptedAI
{
    npc_vashjir_temple_time_focus(Creature* creature) : ScriptedAI(creature), _checkTimer(0) { }

    void UpdateAI(uint32 diff) override
    {
        _checkTimer += diff;
        if (_checkTimer < 2000)
            return;

        _checkTimer = 0;
        std::vector<Player*> players;
        me->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !player->IsInPhase(me))
                continue;

            for (uint32 questId : Visions[2].MainQuests)
                if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE && !player->GetReqKillOrCastCurrentCount(questId, CREDIT_TEMPLE_INFILTRATED))
                    player->KilledMonsterCredit(CREDIT_TEMPLE_INFILTRATED);
        }
    }

private:
    uint32 _checkTimer;
};

// ----------------------------------------------------------------------------------------------------------------------------------
// Final Judgement

// 42135 - Defend the Bridge Quad Credit
struct npc_vashjir_defend_the_bridge : public ScriptedAI
{
    npc_vashjir_defend_the_bridge(Creature* creature) : ScriptedAI(creature), _summons(creature), _running(false), _emptyChecks(0) { }

    void Reset() override
    {
        StopDefense();
        _scheduler.CancelAll();
        _scheduler.Schedule(2s, [this](TaskContext context)
        {
            CheckPlayers();
            context.Repeat(2s);
        });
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
        if (summon->GetEntry() != NPC_HAGRIM_HOPEBREAKER || !_running)
            return;

        for (Player* player : GetBattlemaidensWithQuest(me, QUEST_FINAL_JUDGEMENT, 200.0f))
        {
            player->KilledMonsterCredit(CREDIT_BRIDGE_DEFENDED);
            player->KilledMonsterCredit(NPC_HAGRIM_HOPEBREAKER);
        }

        NazjarTalk(SAY_NAZJAR_ALLIES_ARRIVED);

        // The next defense starts for players who come later
        _events.CancelAll();
        _events.Schedule(6s, [this](TaskContext /*context*/)
        {
            NazjarTalk(SAY_NAZJAR_VICTORY);
            StopDefense();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
        _events.Update(diff);
    }

private:
    void NazjarTalk(uint8 group)
    {
        if (Creature* nazjar = me->FindNearestCreature(NPC_LADY_NAZJAR_VISION_3, 60.0f))
            nazjar->AI()->Talk(group);
    }

    void CheckPlayers()
    {
        std::vector<Player*> players = GetBattlemaidensWithQuest(me, QUEST_FINAL_JUDGEMENT, _running ? 200.0f : 70.0f);
        if (players.empty())
        {
            if (_running && ++_emptyChecks >= 10)
                StopDefense();
            return;
        }

        _emptyChecks = 0;
        if (!_running)
        {
            StartDefense();
            return;
        }

        // Kvaldir who lost their enemy attack again
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->IsAlive() && !summon->GetVictim())
                    Attack(summon, players);
    }

    void StartDefense()
    {
        _running = true;
        _emptyChecks = 0;
        _wave = 0;
        NazjarTalk(SAY_NAZJAR_DEFEND);

        _events.CancelAll();
        _events.Schedule(3s, [this](TaskContext context)
        {
            if (_wave < 4)
            {
                ++_wave;
                SummonWave(3);
                context.Repeat(18s);
            }
            else
            {
                NazjarTalk(SAY_NAZJAR_DEFEND);
                SummonWave(2);
                SummonAttacker(NPC_HAGRIM_HOPEBREAKER, 0.0f);

                _events.Schedule(10s, [this](TaskContext /*context*/)
                {
                    if (Creature* zinjatar = me->FindNearestCreature(NPC_ZINJATAR, 60.0f))
                        zinjatar->AI()->DoAction(ACTION_JOIN_THE_BATTLE);
                });
            }
        });
    }

    void StopDefense()
    {
        _running = false;
        _emptyChecks = 0;
        _events.CancelAll();
        _summons.DespawnAll();
    }

    void SummonWave(uint32 count)
    {
        static std::array<uint32, 5> const attackers = {{ NPC_KVALDIR_PAINREAVER, NPC_KVALDIR_RECKONER, NPC_KVALDIR_SKINFLAYER, NPC_KVALDIR_DREADBRINGER, NPC_KVALDIR_FEARWEAVER }};
        for (uint32 i = 0; i < count; ++i)
            SummonAttacker(Trinity::Containers::SelectRandomContainerElement(attackers), 8.0f * (i + 1) * (i % 2 ? 1.0f : -1.0f));
    }

    // They come out of the depths where the bridge is broken
    void SummonAttacker(uint32 entry, float offset)
    {
        Position pos(-7296.0f + offset, 4590.0f, -284.0f, float(M_PI_2));
        if (Creature* attacker = me->SummonCreature(entry, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10s))
            Attack(attacker, GetBattlemaidensWithQuest(me, QUEST_FINAL_JUDGEMENT, 200.0f));
    }

    void Attack(Creature* attacker, std::vector<Player*> const& players)
    {
        if (players.empty())
            return;

        if (Creature* battlemaiden = GetBattlemaiden(Trinity::Containers::SelectRandomContainerElement(players)))
            attacker->AI()->AttackStart(battlemaiden);
    }

    TaskScheduler _scheduler;
    TaskScheduler _events;
    SummonList _summons;
    bool _running;
    uint32 _emptyChecks;
    uint32 _wave = 0;
};
}

void AddSC_vashjir_battlemaiden()
{
    using namespace VashjirBattlemaiden;

    RegisterCreatureAI(npc_vashjir_battlemaiden);
    RegisterCreatureAI(npc_vashjir_fathom_stalker_azjentus);
    RegisterCreatureAI(npc_vashjir_fathom_lord_zinjatar);
    RegisterCreatureAI(npc_vashjir_lady_sirakess);
    RegisterCreatureAI(npc_vashjir_overseer_idrakess);
    RegisterCreatureAI(npc_vashjir_executioner_verathress);
    RegisterCreatureAI(npc_vashjir_called_to_the_ritual);
    RegisterCreatureAI(npc_vashjir_nazjar_honor_guard);
    RegisterCreatureAI(npc_vashjir_lady_nazjar);
    RegisterCreatureAI(npc_vashjir_temple_time_focus);
    RegisterCreatureAI(npc_vashjir_defend_the_bridge);
    RegisterSpellScript(spell_vashjir_blade_of_the_battlemaiden);
    RegisterSpellScript(spell_vashjir_battlemaiden_vision);
    RegisterSpellScript(spell_vashjir_battlemaiden_impaling_pull);
    RegisterSpellScript(spell_vashjir_battlemaiden_frenzied_rush);
    RegisterSpellScript(spell_vashjir_battlemaiden_spinning_trident);
    RegisterSpellScript(spell_vashjir_battlemaiden_soul_feast);
    new player_vashjir_battlemaiden_vision();
}
