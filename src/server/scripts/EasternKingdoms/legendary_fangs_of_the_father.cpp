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
#include "CreatureTextMgr.h"
#include "DBCStores.h"
#include "EventProcessor.h"
#include "Item.h"
#include "Map.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "PhasingHandler.h"
#include "Player.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "SpellHistory.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

// The legendary quest line of the rogues: "Fangs of the Father"
//   Ravenholdt Manor (29934, 29847), Ruins of Gilneas City (30093), Master's Cellar below Karazhan (30109) and the finale (30118).
// Phases, area triggers, spells and texts are the ones of the client. Timers, positions and proc chances are not part of the
// client files, these values are estimates.

namespace FangsOfTheFather
{
enum Quests
{
    QUEST_A_HIDDEN_MESSAGE                  = 29802,
    QUEST_TO_CATCH_A_THIEF                  = 29847,
    QUEST_TO_RAVENHOLDT                     = 29934,
    QUEST_OUR_MAN_IN_GILNEAS                = 30092,
    QUEST_ASSASSINATE_CREED                 = 30093,
    QUEST_THE_DEED_IS_DONE                  = 30106,
    QUEST_CLUSTER_CLUTCH                    = 30107,
    QUEST_OUR_MAN_IN_KARAZHAN               = 30108,
    QUEST_BLOOD_OF_THE_BETRAYER             = 30109,
    QUEST_VICTORY_IN_THE_DEPTHS             = 30113,
    QUEST_SHARPENING_YOUR_FANGS             = 30116,
    QUEST_PATRICIDE                         = 30118
};

enum Creatures
{
    // Ravenholdt Manor
    NPC_MOSTRASZ_CAVE                       = 56375,
    NPC_RAVENHOLDT_SENTRY                   = 56455,
    NPC_RAVENHOLDT_LOOKOUT                  = 56456,
    NPC_FAHRAD_HOSTILE                      = 57755,
    NPC_WINSTONE_WOLFE_HOSTILE              = 58072,
    NPC_CUTSCENE_CONTROLLER                 = 57759,
    NPC_FAHRAD_MAP_ROOM                     = 57761,
    NPC_MOSTRASZ_CAPTIVE                    = 57762,
    NPC_RAVENHOLDT_GOON                     = 57764,
    NPC_WRATHION_CUTSCENE                   = 57767,

    // Ruins of Gilneas City
    NPC_ZAZZO_TWINKLEFINGERS                = 57770,
    NPC_BLACKHOWL_FOOTSOLDIER               = 57805,
    NPC_BLACKHOWL_PACKMASTER                = 57806,
    NPC_BLACKHOWL_SNIPER                    = 57810,
    NPC_BLACKHOWL_BLOODHOUND                = 57861,
    NPC_CREED_SHADOW_BREATH                 = 58002,

    // Master's Cellar
    NPC_BLACKWYRM_CULTIST                   = 57883,
    NPC_BLACKWYRM_MAGE                      = 57892,
    NPC_BLACKWYRM_BRUISER                   = 57893,
    NPC_NALICE                              = 57910,
    NPC_ARCANE_PILLAR                       = 58039,
    NPC_BLAZING_SHADOWS                     = 58148,

    // Finale
    NPC_WRATHION_FINALE                     = 58118,
    NPC_FAHRAD_FINALE                       = 58119,
    NPC_FINALE_CONTROLLER                   = 58121
};

enum Spells
{
    // A Hidden Message
    SPELL_CHARGE_DECODER_RING               = 104480,

    // Ravenholdt Manor
    SPELL_SUMMON_MOSTRASZ_MOUNT             = 105829,
    SPELL_EYE_OF_MOSTRASZ                   = 106015,
    SPELL_RAVENHOLDT_INFILTRATION           = 106067,
    SPELL_RAVENHOLDT_INTERCEPT              = 106212,
    SPELL_RAVENHOLDT_RETURN                 = 106220,
    SPELL_SUMMON_RAVENHOLDT_STALKER         = 106237,
    SPELL_RAVENHOLDT_FLIGHT_ATTEMPT         = 106297,
    SPELL_RAVENHOLDT_RETURN_FLYING          = 106298,
    SPELL_CUTSCENE_PHASE                    = 108994,

    // Ruins of Gilneas City
    SPELL_EYE_OF_ZAZZO_GILNEAS              = 109156,
    SPELL_GILNEAS_INTERCEPT                 = 109168,
    SPELL_GILNEAS_FLIGHT_ATTEMPT            = 109169,
    SPELL_GILNEAS_RETURN                    = 109170,
    SPELL_GILNEAS_RETURN_FLYING             = 109171,
    SPELL_SUMMON_BLACKHOWL_STALKER          = 109179,
    SPELL_CANCEL_ZAZZO_GILNEAS              = 109189,
    SPELL_GILNEAS_VICTORY                   = 109234,
    SPELL_GILNEAS_RETURN_VICTORY            = 109235,

    // Lord Hiram Creed
    SPELL_CONSUMING_DARKNESS                = 109196,
    SPELL_DRAGON_FORM                       = 109232,
    SPELL_BLACKHOWLS_WILL                   = 109664,
    SPELL_SHADOW_BREATH_CHANNEL             = 109669,
    SPELL_SHADOW_BREATH_SUMMON              = 109673,
    SPELL_BLACKHOWLS_RAGE                   = 109706,
    SPELL_CREED_BERSERK                     = 110055,

    // Master's Cellar
    SPELL_ARCANE_EYES                       = 109366,
    SPELL_SUMMON_CONSTRUCT                  = 109367,
    SPELL_ELECTRIC_SPARK                    = 109368,
    SPELL_EYE_OF_ZAZZO_KARAZHAN             = 109374,
    SPELL_KARAZHAN_INTERCEPT                = 109380,
    SPELL_KARAZHAN_FLIGHT_ATTEMPT           = 109381,
    SPELL_KARAZHAN_VICTORY                  = 109382,
    SPELL_KARAZHAN_RETURN                   = 109383,
    SPELL_KARAZHAN_RETURN_FLYING            = 109384,
    SPELL_KARAZHAN_RETURN_VICTORY           = 109385,
    SPELL_CANCEL_ZAZZO_KARAZHAN             = 109386,
    SPELL_ARCANE_OVERLOAD                   = 110004,
    SPELL_CONTAINMENT_DEVICE_VISUAL         = 110005,
    SPELL_SABOTAGE                          = 110097,

    // Nalice
    SPELL_ARCANE_DESTRUCTION_IMPACT         = 109836,
    SPELL_ARCANE_INFUSED_WEAPON             = 109886,
    SPELL_ARCANE_INFUSED_WEAPON_CAST        = 109887,
    SPELL_NALICE_ENRAGE                     = 109889,
    SPELL_NALICE_ENRAGE_CAST                = 109890,
    SPELL_SATED                             = 109891,
    SPELL_ARCANE_INFUSED_ARMOR              = 109892,
    SPELL_ARCANE_INFUSED_ARMOR_CAST         = 109893,
    SPELL_ARCANE_MISSILES                   = 109901,
    SPELL_ARCANE_DESTRUCTION_TELEPORT       = 109903,
    SPELL_ARCANE_SHIELD                     = 109912,
    SPELL_ARCANE_DESTRUCTION_DAMAGE         = 109931,
    SPELL_PILLAR_DESTROYED                  = 109940,
    SPELL_ARCANE_DESTRUCTION_CHANNEL        = 109951,
    SPELL_BLAZING_SHADOWS_TRAIL             = 109970,
    SPELL_BLAZING_SHADOWS_FIRE              = 109981,
    SPELL_BLAZING_SHADOWS_CAST              = 109988,
    SPELL_ARCANE_DESTRUCTION_BLAST          = 110001,
    SPELL_ARCANE_DESTRUCTION_CAST           = 110038,
    SPELL_NALICE_TRANSFORM                  = 110464,
    SPELL_EXPOSE_ARMOR                      = 8647,

    // Finale
    SPELL_FINALE_CUTSCENE                   = 109916,
    SPELL_WRATHIONS_WRATH                   = 109920,
    SPELL_FAHRADS_TRUE_FORM                 = 109922,
    SPELL_FAHRADS_DEATH                     = 109923,
    SPELL_WRATHIONS_TRUE_FORM               = 109924,

    // Weapons
    SPELL_SHADOWS_OF_THE_DESTROYER          = 109941,
    SPELL_FURY_OF_THE_DESTROYER             = 109949,
    SPELL_FURY_OF_THE_DESTROYER_COMBO       = 109950,
    SPELL_TILTED_BLADES                     = 110211
};

enum Items
{
    ITEM_CHARGED_DECODER_RING               = 74748
};

enum AreaTriggers
{
    AT_RAVENHOLDT_CAVE_EXIT                 = 7092,
    AT_RAVENHOLDT_FRONT_PATH                = 7096,
    AT_RAVENHOLDT_FRONT_DOOR                = 7097,
    AT_RAVENHOLDT_NORTH_WEST                = 7098,
    AT_RAVENHOLDT_WEST                      = 7099,
    AT_RAVENHOLDT_REAR                      = 7100,
    AT_RAVENHOLDT_EAST                      = 7101,
    AT_RAVENHOLDT_NORTH                     = 7102,
    AT_RAVENHOLDT_ROOF_WINDOW               = 7232,
    AT_RAVENHOLDT_MAP_ROOM                  = 7269,
    AT_RAVENHOLDT_GROUND_FLOOR              = 7331,
    AT_GILNEAS_CREED                        = 7276,
    AT_KARAZHAN_NALICE                      = 7307
};

enum Texts
{
    // Mostrasz in the cave
    SAY_MOSTRASZ_BRIEFING                   = 0,
    SAY_MOSTRASZ_STEALTH                    = 1,
    SAY_MOSTRASZ_FAIL                       = 2,
    SAY_MOSTRASZ_FLYING                     = 3,
    SAY_MOSTRASZ_FRONT_DOOR                 = 4,
    SAY_MOSTRASZ_WRONG_WAY                  = 5,
    SAY_MOSTRASZ_NOTHING_HERE               = 6,
    SAY_MOSTRASZ_REAR                       = 7,
    SAY_MOSTRASZ_ROOF                       = 8,
    SAY_MOSTRASZ_INSIDE                     = 9,

    // Zazzo Twinklefingers
    SAY_ZAZZO_GILNEAS_FAIL                  = 0,
    SAY_ZAZZO_GILNEAS_FLYING                = 1,
    SAY_ZAZZO_GILNEAS_ARRIVAL               = 2,
    SAY_ZAZZO_GILNEAS_VICTORY               = 3,
    SAY_ZAZZO_KARAZHAN_FAIL                 = 4,
    SAY_ZAZZO_KARAZHAN_FLYING               = 5,
    SAY_ZAZZO_KARAZHAN_ARRIVAL              = 6,
    SAY_ZAZZO_KARAZHAN_VICTORY              = 7,

    // Guards
    SAY_GUARD_ALARM                         = 0,

    // Lord Hiram Creed
    SAY_CREED_AGGRO                         = 0,
    SAY_CREED_TRANSFORM                     = 1,
    SAY_CREED_DEATH                         = 2,

    // Nalice
    SAY_NALICE_AGGRO                        = 0,
    SAY_NALICE_SECRETS                      = 1,
    SAY_NALICE_DESTRUCTION                  = 2,
    SAY_NALICE_LOW_HEALTH                   = 3,
    EMOTE_NALICE_WEAPON                     = 4,
    EMOTE_NALICE_ARMOR                      = 5,
    EMOTE_NALICE_DESTRUCTION                = 6,

    // Wrathion outside of the burning manor
    SAY_WRATHION_BETRAYAL                   = 0
};

enum Misc
{
    GOSSIP_MENU_MOSTRASZ                    = 13246,
    AREA_MASTERS_CELLAR                     = 2837,
    DISTANCE_GUARDIAN                       = 40,
    MAX_GUARDIAN_RANGE                      = 500
};

// The accomplice who watches the infiltration from outside and pulls the rogue back
struct InfiltrationInfo
{
    uint32 EyeSpell;
    uint32 GuardianEntry;
    Position GuardianPos;
    uint32 ReturnSpell;
    uint32 ReturnFlyingSpell;
    uint32 ReinforcementSpell;
};

InfiltrationInfo const Infiltrations[] =
{
    { SPELL_EYE_OF_MOSTRASZ,       NPC_MOSTRASZ_CAVE,        { 18.0f, -1448.0f, 176.0f },      SPELL_RAVENHOLDT_RETURN, SPELL_RAVENHOLDT_RETURN_FLYING, SPELL_SUMMON_RAVENHOLDT_STALKER },
    { SPELL_EYE_OF_ZAZZO_GILNEAS,  NPC_ZAZZO_TWINKLEFINGERS, { -1388.0f, 1235.0f, 35.6f },     SPELL_GILNEAS_RETURN,    SPELL_GILNEAS_RETURN_FLYING,    SPELL_SUMMON_BLACKHOWL_STALKER  },
    { SPELL_EYE_OF_ZAZZO_KARAZHAN, NPC_ZAZZO_TWINKLEFINGERS, { -11162.0f, -2145.0f, 64.7f },   SPELL_KARAZHAN_RETURN,   SPELL_KARAZHAN_RETURN_FLYING,   SPELL_SUMMON_CONSTRUCT          }
};

InfiltrationInfo const* GetInfiltrationOf(Unit const* target)
{
    for (InfiltrationInfo const& info : Infiltrations)
        if (target->HasAura(info.EyeSpell))
            return &info;

    return nullptr;
}

// The guardian can stand in another grid than the player, so the grid has to be loaded first
void LetGuardianTalk(Player* player, InfiltrationInfo const& info, uint8 textGroup)
{
    player->GetMap()->LoadGrid(info.GuardianPos.GetPositionX(), info.GuardianPos.GetPositionY());
    if (Creature* guardian = player->FindNearestCreature(info.GuardianEntry, float(MAX_GUARDIAN_RANGE)))
        if (guardian->IsAIEnabled())
            guardian->AI()->Talk(textGroup, player);
}

/*######
## Infiltration
######*/

struct InfiltrationTrigger
{
    uint32 EyeSpell;
    uint32 AreaTriggerId;
    uint8 TextGroup;
};

InfiltrationTrigger const InfiltrationTriggers[] =
{
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_CAVE_EXIT,    SAY_MOSTRASZ_STEALTH       },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_FRONT_PATH,   SAY_MOSTRASZ_FRONT_DOOR    },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_FRONT_DOOR,   SAY_MOSTRASZ_FRONT_DOOR    },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_NORTH_WEST,   SAY_MOSTRASZ_NOTHING_HERE  },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_WEST,         SAY_MOSTRASZ_NOTHING_HERE  },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_REAR,         SAY_MOSTRASZ_REAR          },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_EAST,         SAY_MOSTRASZ_WRONG_WAY     },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_NORTH,        SAY_MOSTRASZ_WRONG_WAY     },
    { SPELL_EYE_OF_MOSTRASZ,       AT_RAVENHOLDT_GROUND_FLOOR, SAY_MOSTRASZ_INSIDE        },
    { SPELL_EYE_OF_ZAZZO_GILNEAS,  AT_GILNEAS_CREED,           SAY_ZAZZO_GILNEAS_ARRIVAL  },
    { SPELL_EYE_OF_ZAZZO_KARAZHAN, AT_KARAZHAN_NALICE,         SAY_ZAZZO_KARAZHAN_ARRIVAL }
};

Position const RavenholdtAtticPos = { 12.2f, -1630.5f, 204.3f, 1.57f };

// 106015 - Eye of Mostrasz
// 109156 - Eye of Zazzo
// 109374 - Eye of Zazzo
class spell_fangs_watching_eye : public AuraScript
{
    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsAlive())
            return;

        InfiltrationInfo const* info = GetInfiltrationOf(player);
        if (!info || player->HasAura(info->ReturnSpell) || player->HasAura(info->ReturnFlyingSpell))
            return;

        // Everybody would see a flying rogue
        if (player->IsFlying() && player->GetExactDist(info->GuardianPos) > float(DISTANCE_GUARDIAN))
        {
            player->CastSpell(player, info->ReturnFlyingSpell, true);
            return;
        }

        if (GetId() == SPELL_EYE_OF_MOSTRASZ)
        {
            if (player->IsInAreaTriggerRadius(sAreaTriggerStore.LookupEntry(AT_RAVENHOLDT_MAP_ROOM)))
            {
                if (player->GetQuestStatus(QUEST_TO_CATCH_A_THIEF) == QUEST_STATUS_INCOMPLETE)
                    player->CastSpell(player, SPELL_CUTSCENE_PHASE, true);
                return;
            }

            // The open window in the roof
            if (player->IsInAreaTriggerRadius(sAreaTriggerStore.LookupEntry(AT_RAVENHOLDT_ROOF_WINDOW)))
            {
                player->NearTeleportTo(RavenholdtAtticPos);
                SayOnce(player, *info, SAY_MOSTRASZ_INSIDE);
                return;
            }
        }

        for (InfiltrationTrigger const& trigger : InfiltrationTriggers)
        {
            if (trigger.EyeSpell != GetId() || !player->IsInAreaTriggerRadius(sAreaTriggerStore.LookupEntry(trigger.AreaTriggerId)))
                continue;

            // The aura returns each time the area is updated, so do not repeat the text while the rogue fights
            if (!player->IsInCombat())
                SayOnce(player, *info, trigger.TextGroup);

            // The magic of the dragons blocks the eye of Zazzo, from here on the rogue is alone. This removes the aura of this script.
            if (trigger.AreaTriggerId == AT_GILNEAS_CREED)
                player->CastSpell(player, SPELL_CANCEL_ZAZZO_GILNEAS, true);
            else if (trigger.AreaTriggerId == AT_KARAZHAN_NALICE)
                player->CastSpell(player, SPELL_CANCEL_ZAZZO_KARAZHAN, true);
            return;
        }
    }

    void SayOnce(Player* player, InfiltrationInfo const& info, uint8 textGroup)
    {
        if (_said & (1 << textGroup))
            return;

        _said |= 1 << textGroup;
        LetGuardianTalk(player, info, textGroup);
    }

    void Register() override
    {
        OnEffectPeriodic.Register(&spell_fangs_watching_eye::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_DUMMY);
    }

    uint32 _said = 0;
};

// 106220, 109170, 109383 - Teleport Back Timing Aura
// 106298, 109171, 109384 - Teleport Back Timing Aura - Flying
// 109235, 109385 - Teleport Back Timing Aura - Victory
class spell_fangs_teleport_back_timer : public AuraScript
{
    void AfterRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode().HasFlag(AuraRemoveFlags::Expired))
            GetTarget()->CastSpell(GetTarget(), uint32(aurEff->GetAmount()), true);
    }

    void Register() override
    {
        AfterEffectRemove.Register(&spell_fangs_teleport_back_timer::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 106212, 109168, 109380 - Intercept
// 106297, 109169, 109381 - Attempted to Fly
// 109234, 109382 - Victory
class spell_fangs_teleport_back : public SpellScript
{
    void HandleBeforeCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
        {
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
            player->CombatStop(true);
        }
    }

    void HandleAfterCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        InfiltrationInfo const* info = nullptr;
        uint8 textGroup = 0;
        switch (GetSpellInfo()->Id)
        {
            case SPELL_RAVENHOLDT_INTERCEPT:      info = &Infiltrations[0]; textGroup = SAY_MOSTRASZ_FAIL;          break;
            case SPELL_RAVENHOLDT_FLIGHT_ATTEMPT: info = &Infiltrations[0]; textGroup = SAY_MOSTRASZ_FLYING;        break;
            case SPELL_GILNEAS_INTERCEPT:         info = &Infiltrations[1]; textGroup = SAY_ZAZZO_GILNEAS_FAIL;     break;
            case SPELL_GILNEAS_FLIGHT_ATTEMPT:    info = &Infiltrations[1]; textGroup = SAY_ZAZZO_GILNEAS_FLYING;   break;
            case SPELL_GILNEAS_VICTORY:           info = &Infiltrations[1]; textGroup = SAY_ZAZZO_GILNEAS_VICTORY;  break;
            case SPELL_KARAZHAN_INTERCEPT:        info = &Infiltrations[2]; textGroup = SAY_ZAZZO_KARAZHAN_FAIL;    break;
            case SPELL_KARAZHAN_FLIGHT_ATTEMPT:   info = &Infiltrations[2]; textGroup = SAY_ZAZZO_KARAZHAN_FLYING;  break;
            case SPELL_KARAZHAN_VICTORY:          info = &Infiltrations[2]; textGroup = SAY_ZAZZO_KARAZHAN_VICTORY; break;
            default:
                return;
        }

        player->m_Events.AddEventAtOffset([player, info, textGroup]() { LetGuardianTalk(player, *info, textGroup); }, 1500ms);
    }

    void Register() override
    {
        BeforeCast.Register(&spell_fangs_teleport_back::HandleBeforeCast);
        AfterCast.Register(&spell_fangs_teleport_back::HandleAfterCast);
    }
};

// Everybody who guards one of the three places. The alarm calls a reinforcement and the accomplice of the rogue.
struct npc_fangs_infiltration_guard : public ScriptedAI
{
    npc_fangs_infiltration_guard(Creature* creature) : ScriptedAI(creature) { }

    void JustEngagedWith(Unit* who) override
    {
        Player* player = who->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!player)
            return;

        Talk(SAY_GUARD_ALARM);

        InfiltrationInfo const* info = GetInfiltrationOf(player);
        if (!info || player->HasAura(info->ReturnSpell) || player->HasAura(info->ReturnFlyingSpell))
            return;

        DoCastSelf(info->ReinforcementSpell, true);
        player->CastSpell(player, info->ReturnSpell, true);
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// 56515 - Ravenholdt Stalker
// 57812 - Blackhowl Stalker
// 57894 - Summoned Construct
struct npc_fangs_reinforcement : public ScriptedAI
{
    npc_fangs_reinforcement(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Unit* victim = summoner->GetVictim())
            AttackStart(victim);
    }

    void JustEngagedWith(Unit* who) override
    {
        if (me->GetEntry() == NPC_CONSTRUCT)
            DoCast(who, SPELL_ELECTRIC_SPARK, true);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    static constexpr uint32 NPC_CONSTRUCT = 57894;
};

class player_fangs_of_the_father : public PlayerScript
{
public:
    player_fangs_of_the_father() : PlayerScript("player_fangs_of_the_father") { }

    // The phases of the infiltrations depend on the quests, but only some of these quests have the flag which updates the phases
    void OnQuestStatusChange(Player* player, uint32 questId) override
    {
        switch (questId)
        {
            case QUEST_TO_CATCH_A_THIEF:
            case QUEST_ASSASSINATE_CREED:
            case QUEST_BLOOD_OF_THE_BETRAYER:
            case QUEST_PATRICIDE:
                PhasingHandler::OnConditionChange(player);
                break;
            default:
                return;
        }

        if (questId == QUEST_BLOOD_OF_THE_BETRAYER && player->GetQuestStatus(questId) == QUEST_STATUS_COMPLETE && player->GetAreaId() == AREA_MASTERS_CELLAR)
            player->CastSpell(player, SPELL_KARAZHAN_RETURN_VICTORY, true);
    }
};

/*######
## Ravenholdt Manor
######*/

// 56314 - Mostrasz
struct npc_fangs_mostrasz_redoubt : public ScriptedAI
{
    npc_fangs_mostrasz_redoubt(Creature* creature) : ScriptedAI(creature) { }

    bool GossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_MOSTRASZ || gossipListId != 0)
            return false;

        CloseGossipMenuFor(player);
        player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        player->CastSpell(player, SPELL_SUMMON_MOSTRASZ_MOUNT, true);
        return true;
    }
};

Position const FlightPath[] =
{
    { -3066.0f, -3985.0f,  268.0f },
    { -3035.0f, -3955.0f,  292.0f },
    { -2916.0f, -3866.0f,  325.0f },
    { -2684.0f, -3675.0f,  300.0f },
    { -2453.0f, -3484.0f,  270.0f },
    { -2221.0f, -3293.0f,  275.0f },
    { -2067.0f, -3166.0f,  300.0f },
    { -1912.0f, -3039.0f,  235.0f },
    { -1603.0f, -2784.0f,  165.0f },
    { -1294.0f, -2530.0f,  160.0f },
    {  -985.0f, -2275.0f,  150.0f },
    {  -677.0f, -2020.0f,  155.0f },
    {  -368.0f, -1766.0f,  205.0f },
    {  -213.0f, -1650.0f,  265.0f },
    {  -110.0f, -1625.0f,  295.0f },
    {    10.0f, -1605.0f,  275.0f },
    {    85.0f, -1555.0f,  225.0f },
    {    84.0f, -1515.0f,  192.0f },
    {    62.0f, -1504.0f,  180.0f },
    {    43.0f, -1499.0f,  177.5f },
    {    32.0f, -1485.0f,  175.5f }
};

// 56333 - Mostrasz
struct npc_fangs_mostrasz_mount : public ScriptedAI
{
    npc_fangs_mostrasz_mount(Creature* creature) : ScriptedAI(creature), _landed(false) { }

    static constexpr float FLIGHT_SPEED = 43.0f;
    static constexpr uint8 SAY_LANDED = 13;

    enum Events
    {
        // 1 - 13: the lines during the flight
        EVENT_START_FLIGHT  = 20,
        EVENT_CHECK_ARRIVAL = 21,
        EVENT_LEAVE         = 22
    };

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->setActive(true);
        _events.ScheduleEvent(EVENT_LEAVE, 3min);
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (who->GetTypeId() != TYPEID_PLAYER)
            return;

        if (!apply)
        {
            _events.Reset();
            _events.ScheduleEvent(EVENT_LEAVE, 4s);
            return;
        }

        static constexpr Seconds lineTimes[] = { 1s, 5s, 15s, 20s, 26s, 34s, 40s, 46s, 55s, 64s, 71s, 80s, 84s };
        for (uint32 i = 0; i < std::size(lineTimes); ++i)
            _events.ScheduleEvent(i + 1, lineTimes[i]);

        _events.ScheduleEvent(EVENT_START_FLIGHT, 1500ms);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_START_FLIGHT:
                    me->GetMotionMaster()->MoveSmoothPath(1, FlightPath, std::size(FlightPath), false, true, FLIGHT_SPEED);
                    _events.ScheduleEvent(EVENT_CHECK_ARRIVAL, 5s);
                    break;
                case EVENT_CHECK_ARRIVAL:
                    if (!me->movespline->Finalized())
                    {
                        _events.ScheduleEvent(EVENT_CHECK_ARRIVAL, 250ms);
                        break;
                    }
                    if (!_landed)
                    {
                        _landed = true;
                        Talk(SAY_LANDED);
                        if (Vehicle* vehicle = me->GetVehicleKit())
                            vehicle->RemoveAllPassengers();
                    }
                    break;
                case EVENT_LEAVE:
                    me->DespawnOrUnsummon();
                    break;
                default:
                    Talk(uint8(eventId - 1));
                    break;
            }
        }
    }

private:
    EventMap _events;
    bool _landed;
};

// 56375 - Mostrasz
struct npc_fangs_mostrasz_cave : public ScriptedAI
{
    npc_fangs_mostrasz_cave(Creature* creature) : ScriptedAI(creature) { }

    void QuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_TO_CATCH_A_THIEF)
            Talk(SAY_MOSTRASZ_BRIEFING, player);
    }
};

Position const RavenholdtRoofPos = { 12.2f, -1639.2f, 209.9f, 1.57f };

// 106561 - Throw Grapple
class spell_fangs_throw_grapple : public SpellScript
{
    // The rope is no vehicle, the rogue is pulled onto the roof instead
    void HandleHit()
    {
        PreventHitAura();
    }

    void HandleAfterCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        player->GetMotionMaster()->MoveJump(RavenholdtRoofPos, 14.0f, 10.0f);
        player->m_Events.AddEventAtOffset([player]()
        {
            if (player->HasAura(SPELL_EYE_OF_MOSTRASZ))
                LetGuardianTalk(player, Infiltrations[0], SAY_MOSTRASZ_ROOF);
        }, 2500ms);
    }

    void Register() override
    {
        OnHit.Register(&spell_fangs_throw_grapple::HandleHit);
        AfterCast.Register(&spell_fangs_throw_grapple::HandleAfterCast);
    }
};

/*######
## Cutscenes
######*/

constexpr uint8 SCENE_ACTION = 0xFF;

struct SceneStep
{
    Milliseconds Time;
    uint8 Actor;                                            // actor who says the text group or SCENE_ACTION
    uint8 Value;                                            // text group or action
};

// Directs the actors, which only the player of the scene can see
struct SceneControllerAI : public ScriptedAI
{
    SceneControllerAI(Creature* creature, SceneStep const* steps, uint32 stepCount) : ScriptedAI(creature), _steps(steps), _stepCount(stepCount) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        me->SetReactState(REACT_PASSIVE);
        _playerGUID = summoner->GetGUID();
        for (uint32 i = 0; i < _stepCount; ++i)
            _events.ScheduleEvent(i + 1, _steps[i].Time);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        _events.Update(diff);

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsAlive() || !player->HasAura(me->GetEntry() == NPC_FINALE_CONTROLLER ? SPELL_FINALE_CUTSCENE : SPELL_CUTSCENE_PHASE))
        {
            EndScene();
            return;
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            SceneStep const& step = _steps[eventId - 1];
            if (step.Actor == SCENE_ACTION)
                DoSceneAction(player, step.Value);
            else if (Creature* actor = GetActor(step.Actor))
                actor->AI()->Talk(step.Value, player);      // the texts are only sent to this player

            if (_playerGUID.IsEmpty())
                return;
        }
    }

protected:
    virtual void DoSceneAction(Player* player, uint8 action) = 0;

    Creature* SummonActor(Player* player, uint8 actor, uint32 entry, Position const& pos)
    {
        // The phase of the player has changed since the controller was summoned
        PhasingHandler::InheritPhaseShift(me, player);
        Creature* creature = me->SummonCreature(entry, pos, TEMPSUMMON_TIMED_DESPAWN, 5min, 0, _playerGUID);
        if (creature)
        {
            creature->SetReactState(REACT_PASSIVE);
            creature->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
            _actors[actor] = creature->GetGUID();
        }
        return creature;
    }

    Creature* GetActor(uint8 actor) const
    {
        auto itr = _actors.find(actor);
        return itr != _actors.end() ? ObjectAccessor::GetCreature(*me, itr->second) : nullptr;
    }

    void MoveActor(uint8 actor, Position const& pos, bool walk = false)
    {
        if (Creature* creature = GetActor(actor))
        {
            creature->SetWalk(walk);
            creature->GetMotionMaster()->MovePoint(0, pos);
        }
    }

    void EndScene()
    {
        for (auto const& [actor, guid] : _actors)
            if (Creature* creature = ObjectAccessor::GetCreature(*me, guid))
                creature->DespawnOrUnsummon();

        _actors.clear();
        _playerGUID.Clear();
        _events.Reset();
        me->DespawnOrUnsummon();
    }

private:
    SceneStep const* _steps;
    uint32 _stepCount;
    EventMap _events;
    ObjectGuid _playerGUID;
    std::map<uint8, ObjectGuid> _actors;
};

// 108994 - Summon All Cast and Phase Shift
// 109916 - Summon Main Cutscene Vehicle
class spell_fangs_cutscene : public AuraScript
{
    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        target->RemoveAurasByType(SPELL_AURA_MOD_STEALTH);
        target->SetControlled(true, UNIT_STATE_ROOT);
        target->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);

        // Longer than the scene, which removes the aura at its end. Releases the player if the scene is interrupted.
        SetDuration(GetId() == SPELL_CUTSCENE_PHASE ? 120 * IN_MILLISECONDS : 160 * IN_MILLISECONDS);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        target->SetControlled(false, UNIT_STATE_ROOT);
        target->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);

        // The burning manor stays visible until the end of the scene
        if (GetId() == SPELL_FINALE_CUTSCENE)
            if (Player* player = target->ToPlayer())
                player->m_Events.AddEventAtOffset([player]() { PhasingHandler::OnConditionChange(player); }, 1ms);
    }

    void Register() override
    {
        AfterEffectApply.Register(&spell_fangs_cutscene::AfterApply, EFFECT_1, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove.Register(&spell_fangs_cutscene::AfterRemove, EFFECT_1, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

Position const CutsceneControllerPos = {  9.0f, -1622.0f, 189.6f, 4.20f };
Position const CutsceneWrathionPos   = {  9.0f, -1620.0f, 189.6f, 4.20f };
Position const CutsceneStairsPos[]   =
{
    { 17.0f, -1631.4f, 196.6f, 3.14f },                     // Fahrad
    { 15.0f, -1631.2f, 195.4f, 3.14f },                     // Mostrasz
    { 18.6f, -1631.8f, 197.4f, 3.14f },                     // Goons
    { 18.4f, -1630.8f, 197.4f, 3.14f }
};
Position const CutscenePositions[]   =
{
    { 13.0f, -1625.0f, 189.6f, 2.20f },
    { 10.5f, -1625.5f, 189.6f, 1.80f },
    { 12.0f, -1627.5f, 189.6f, 1.90f },
    {  9.0f, -1627.5f, 189.6f, 1.57f }
};

// 108994 - Summon All Cast and Phase Shift
class spell_fangs_cutscene_summon : public SpellScript
{
    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        caster->SummonCreature(NPC_CUTSCENE_CONTROLLER, CutsceneControllerPos, TEMPSUMMON_TIMED_DESPAWN, 3min, 0, caster->GetGUID());
    }

    void Register() override
    {
        OnEffectHitTarget.Register(&spell_fangs_cutscene_summon::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

enum CutsceneActors
{
    ACTOR_WRATHION,
    ACTOR_FAHRAD,
    ACTOR_MOSTRASZ,
    ACTOR_GOON_1,
    ACTOR_GOON_2
};

enum CutsceneActions
{
    ACTION_SUMMON_WRATHION,
    ACTION_BRING_CAPTIVE,
    ACTION_KNEEL,
    ACTION_TAKE_AWAY_CAPTIVE,
    ACTION_FAHRAD_LEAVES,
    ACTION_WRATHION_LEAVES,
    ACTION_END_CUTSCENE
};

SceneStep const CutsceneSteps[] =
{
    {    500ms, SCENE_ACTION,   ACTION_SUMMON_WRATHION   },
    {   2000ms, ACTOR_WRATHION, 0                        }, // Yes, mortal. The object of your quest is no longer in its shell.
    {   9500ms, ACTOR_WRATHION, 1                        }, // I am no trophy of the red dragonflight.
    {  16000ms, ACTOR_WRATHION, 2                        }, // We dragons are conscious in our eggs.
    {  26000ms, ACTOR_WRATHION, 3                        }, // I am unique, the only black dragon free of corruption.
    {  35000ms, ACTOR_WRATHION, 4                        }, // How did you get past all these guards?
    {  42000ms, SCENE_ACTION,   ACTION_BRING_CAPTIVE     },
    {  45000ms, ACTOR_FAHRAD,   0                        }, // Your majesty, we found this beast in the cave outside.
    {  48000ms, SCENE_ACTION,   ACTION_KNEEL             },
    {  52500ms, ACTOR_MOSTRASZ, 0                        }, // I am not afraid of you! Wait... who are you?
    {  58000ms, ACTOR_WRATHION, 5                        }, // Do you not recognize the prisoner you seek?
    {  62000ms, ACTOR_FAHRAD,   1                        }, // Shall we execute him, my prince?
    {  65500ms, ACTOR_WRATHION, 6                        }, // No. He has to take a message to the red dragonflight.
    {  71000ms, ACTOR_WRATHION, 7                        }, // Leave me alone. This is my first and last warning.
    {  82000ms, ACTOR_MOSTRASZ, 1                        }, // But Deathwing's minions might kill you...
    {  87500ms, ACTOR_WRATHION, 8                        }, // They should be afraid of me! Take him away!
    {  91500ms, SCENE_ACTION,   ACTION_TAKE_AWAY_CAPTIVE },
    {  93500ms, ACTOR_WRATHION, 9                        }, // Oh, and Fahrad?
    {  96500ms, ACTOR_FAHRAD,   2                        }, // Yes, your majesty?
    {  99000ms, ACTOR_WRATHION, 10                       }, // Break his legs.
    { 102000ms, SCENE_ACTION,   ACTION_FAHRAD_LEAVES     },
    { 103500ms, ACTOR_WRATHION, 11                       }, // Now, my new friend. We have so much to discuss...
    { 107000ms, SCENE_ACTION,   ACTION_WRATHION_LEAVES   },
    { 110500ms, SCENE_ACTION,   ACTION_END_CUTSCENE      }
};

// 57759 - Cutscene Controller Bunny
struct npc_fangs_cutscene_controller : public SceneControllerAI
{
    npc_fangs_cutscene_controller(Creature* creature) : SceneControllerAI(creature, CutsceneSteps, uint32(std::size(CutsceneSteps))) { }

    void DoSceneAction(Player* player, uint8 action) override
    {
        switch (action)
        {
            case ACTION_SUMMON_WRATHION:
                if (Creature* wrathion = SummonActor(player, ACTOR_WRATHION, NPC_WRATHION_CUTSCENE, CutsceneWrathionPos))
                {
                    wrathion->SetFacingToObject(player);
                    player->SetFacingToObject(wrathion);
                }
                break;
            case ACTION_BRING_CAPTIVE:
                SummonActor(player, ACTOR_FAHRAD, NPC_FAHRAD_MAP_ROOM, CutsceneStairsPos[0]);
                SummonActor(player, ACTOR_MOSTRASZ, NPC_MOSTRASZ_CAPTIVE, CutsceneStairsPos[1]);
                SummonActor(player, ACTOR_GOON_1, NPC_RAVENHOLDT_GOON, CutsceneStairsPos[2]);
                SummonActor(player, ACTOR_GOON_2, NPC_RAVENHOLDT_GOON, CutsceneStairsPos[3]);
                for (uint8 i = 0; i < std::size(CutscenePositions); ++i)
                    MoveActor(ACTOR_FAHRAD + i, CutscenePositions[i]);
                break;
            case ACTION_KNEEL:
                if (Creature* mostrasz = GetActor(ACTOR_MOSTRASZ))
                    mostrasz->SetStandState(UNIT_STAND_STATE_KNEEL);
                for (uint8 i = ACTOR_FAHRAD; i <= ACTOR_GOON_2; ++i)
                    if (Creature* actor = GetActor(i))
                        if (Creature* wrathion = GetActor(ACTOR_WRATHION))
                            actor->SetFacingToObject(wrathion);
                break;
            case ACTION_TAKE_AWAY_CAPTIVE:
                if (Creature* mostrasz = GetActor(ACTOR_MOSTRASZ))
                    mostrasz->SetStandState(UNIT_STAND_STATE_STAND);
                MoveActor(ACTOR_MOSTRASZ, CutsceneStairsPos[1], true);
                MoveActor(ACTOR_GOON_1, CutsceneStairsPos[2], true);
                MoveActor(ACTOR_GOON_2, CutsceneStairsPos[3], true);
                break;
            case ACTION_FAHRAD_LEAVES:
                MoveActor(ACTOR_FAHRAD, CutsceneStairsPos[0]);
                break;
            case ACTION_WRATHION_LEAVES:
                // He waits upstairs for the player
                MoveActor(ACTOR_WRATHION, CutsceneStairsPos[0], true);
                break;
            case ACTION_END_CUTSCENE:
                EndScene();
                player->RemoveAurasDueToSpell(SPELL_CUTSCENE_PHASE);
                break;
            default:
                break;
        }
    }
};

enum FinaleActors
{
    FINALE_WRATHION,
    FINALE_FAHRAD
};

enum FinaleActions
{
    ACTION_FINALE_START,
    ACTION_FINALE_FAHRAD_ARRIVES,
    ACTION_FINALE_FACE_FAHRAD,
    ACTION_FINALE_TRUE_FORM,
    ACTION_FINALE_WRATH,
    ACTION_FINALE_STRIKE,
    ACTION_FINALE_FAHRAD_DIES,
    ACTION_FINALE_FACE_PLAYER,
    ACTION_FINALE_WRATHION_TRUE_FORM,
    ACTION_FINALE_FLY_AWAY,
    ACTION_FINALE_END
};

Position const FinaleWrathionPos    = {  -35.0f, -1580.0f, 194.6f, 0.0f };
Position const FinaleFahradSpawnPos = {   -8.0f, -1580.0f, 194.6f, 3.14f };
Position const FinaleFahradPos      = {  -24.0f, -1580.0f, 194.6f, 3.14f };
Position const FinaleFlyAwayPos[]   =
{
    {  -35.0f, -1580.0f, 194.6f },
    {  -45.0f, -1572.0f, 225.0f },
    { -110.0f, -1540.0f, 275.0f },
    { -230.0f, -1500.0f, 330.0f }
};

SceneStep const FinaleSteps[] =
{
    {    500ms, SCENE_ACTION,    ACTION_FINALE_START              },
    {   2000ms, FINALE_WRATHION, 0                                }, // My father is dead!
    {   9500ms, FINALE_WRATHION, 1                                }, // There is one more dragon to be dealt with.
    {  13500ms, SCENE_ACTION,    ACTION_FINALE_FAHRAD_ARRIVES     },
    {  17500ms, FINALE_FAHRAD,   0                                }, // My prince, we have to leave this place.
    {  20000ms, SCENE_ACTION,    ACTION_FINALE_FACE_FAHRAD        },
    {  25500ms, FINALE_WRATHION, 2                                }, // Fahrad! We were just talking about you.
    {  34000ms, FINALE_FAHRAD,   1                                }, // I never tried to hide what I am from you!
    {  40000ms, FINALE_WRATHION, 3                                }, // Yes. I owe you my life.
    {  46500ms, FINALE_WRATHION, 4                                }, // But you are a black dragon as well.
    {  54000ms, FINALE_FAHRAD,   2                                }, // That's... not true!
    {  57500ms, FINALE_WRATHION, 5                                }, // Do you deny it? The dark visions? The voices?
    {  63500ms, FINALE_FAHRAD,   3                                }, // No! I control the voices.
    {  70000ms, FINALE_WRATHION, 6                                }, // What are they saying now, Fahrad?
    {  76500ms, FINALE_FAHRAD,   4                                }, // To kill you...
    {  87000ms, FINALE_WRATHION, 7                                }, // No one controls me!
    {  96500ms, FINALE_FAHRAD,   5                                }, // You are too hard to control!
    {  99500ms, SCENE_ACTION,    ACTION_FINALE_TRUE_FORM          },
    { 102500ms, SCENE_ACTION,    ACTION_FINALE_WRATH              },
    { 104500ms, FINALE_WRATHION, 8                                }, // Attack now, hero! Finish him!
    { 110000ms, SCENE_ACTION,    ACTION_FINALE_STRIKE             },
    { 111500ms, FINALE_FAHRAD,   6                                }, // Nooooo!
    { 112500ms, SCENE_ACTION,    ACTION_FINALE_FAHRAD_DIES        },
    { 118000ms, SCENE_ACTION,    ACTION_FINALE_FACE_PLAYER        },
    { 119000ms, FINALE_WRATHION, 9                                }, // It is done, my friend.
    { 125000ms, FINALE_WRATHION, 10                               }, // A new age of mortals has begun.
    { 131500ms, FINALE_WRATHION, 11                               }, // I have to disappear now...
    { 135500ms, SCENE_ACTION,    ACTION_FINALE_WRATHION_TRUE_FORM },
    { 137500ms, FINALE_WRATHION, 12                               }, // We may meet again.
    { 143500ms, SCENE_ACTION,    ACTION_FINALE_FLY_AWAY           },
    { 150000ms, SCENE_ACTION,    ACTION_FINALE_END                }
};

// 58121 - Main Cutscene Vehicle
struct npc_fangs_finale_controller : public SceneControllerAI
{
    npc_fangs_finale_controller(Creature* creature) : SceneControllerAI(creature, FinaleSteps, uint32(std::size(FinaleSteps))) { }

    void DoSceneAction(Player* player, uint8 action) override
    {
        Creature* wrathion = GetActor(FINALE_WRATHION);
        Creature* fahrad = GetActor(FINALE_FAHRAD);

        switch (action)
        {
            case ACTION_FINALE_START:
                if ((wrathion = SummonActor(player, FINALE_WRATHION, NPC_WRATHION_FINALE, FinaleWrathionPos)))
                {
                    wrathion->SetFacingToObject(player);
                    player->SetFacingToObject(wrathion);
                }
                break;
            case ACTION_FINALE_FAHRAD_ARRIVES:
                SummonActor(player, FINALE_FAHRAD, NPC_FAHRAD_FINALE, FinaleFahradSpawnPos);
                MoveActor(FINALE_FAHRAD, FinaleFahradPos);
                break;
            case ACTION_FINALE_FACE_FAHRAD:
                if (wrathion && fahrad)
                {
                    wrathion->SetFacingToObject(fahrad);
                    player->SetFacingToObject(fahrad);
                }
                break;
            case ACTION_FINALE_TRUE_FORM:
                if (fahrad)
                    fahrad->CastSpell(fahrad, SPELL_FAHRADS_TRUE_FORM, true);
                break;
            case ACTION_FINALE_WRATH:
                if (wrathion)
                    wrathion->CastSpell(wrathion, SPELL_WRATHIONS_WRATH, true);
                break;
            case ACTION_FINALE_STRIKE:
                // This also triggers the death visual of Fahrad
                player->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_OFF);
                player->CastSpell(player, SPELL_LEGENDARY_WINGS, true);
                break;
            case ACTION_FINALE_FAHRAD_DIES:
                if (fahrad)
                {
                    fahrad->CastSpell(fahrad, SPELL_FAHRADS_DEATH, true);
                    fahrad->SetStandState(UNIT_STAND_STATE_DEAD);
                    fahrad->DespawnOrUnsummon(20s);
                }
                if (wrathion)
                    wrathion->RemoveAurasDueToSpell(SPELL_WRATHIONS_WRATH);
                break;
            case ACTION_FINALE_FACE_PLAYER:
                if (wrathion)
                {
                    wrathion->SetFacingToObject(player);
                    player->SetFacingToObject(wrathion);
                }
                break;
            case ACTION_FINALE_WRATHION_TRUE_FORM:
                if (wrathion)
                    wrathion->CastSpell(wrathion, SPELL_WRATHIONS_TRUE_FORM, true);
                break;
            case ACTION_FINALE_FLY_AWAY:
                if (wrathion)
                {
                    wrathion->SetCanFly(true);
                    wrathion->SetDisableGravity(true);
                    wrathion->GetMotionMaster()->MoveSmoothPath(1, FinaleFlyAwayPos, std::size(FinaleFlyAwayPos), false, true, 18.0f);
                }
                break;
            case ACTION_FINALE_END:
                EndScene();
                player->RemoveAurasDueToSpell(SPELL_FINALE_CUTSCENE);
                break;
            default:
                break;
        }
    }

private:
    static constexpr uint32 SPELL_LEGENDARY_WINGS = 109921;
};

/*######
## Wrathion
######*/

struct DialogLine
{
    bool Fahrad;                                            // said by Fahrad, otherwise by Wrathion
    uint8 TextGroup;
    Milliseconds Duration;
};

std::vector<DialogLine> const DialogTheEgg         = { { false, 0, 7500ms }, { false, 1, 7500ms }, { false, 2, 9s }, { false, 3, 3500ms }, { false, 4, 6s } };
std::vector<DialogLine> const DialogGilneas        = { { false, 5, 4s }, { false, 6, 9500ms }, { true, 3, 9s }, { true, 4, 7s }, { false, 7, 5s } };
std::vector<DialogLine> const DialogCreedIsDead    = { { false, 8, 8500ms }, { true, 7, 4500ms }, { false, 9, 5s } };
std::vector<DialogLine> const DialogKarazhan       = { { false, 10, 10s }, { false, 11, 10s }, { true, 5, 11s }, { true, 6, 9s }, { false, 12, 10s } };
std::vector<DialogLine> const DialogNaliceIsDead   = { { false, 13, 8s }, { true, 8, 6s }, { false, 14, 5s } };
std::vector<DialogLine> const DialogMoreGems       = { { false, 15, 6s } };
std::vector<DialogLine> const DialogSuicideMission = { { true, 9, 5500ms }, { false, 16, 6s } };
std::vector<DialogLine> const DialogDeathwing      = { { false, 17, 9s }, { false, 18, 4500ms }, { false, 19, 5500ms }, { false, 20, 6s } };

// 57777 - Wrathion
struct npc_fangs_wrathion : public ScriptedAI
{
    npc_fangs_wrathion(Creature* creature) : ScriptedAI(creature), _dialog(nullptr), _line(0) { }

    void QuestAccept(Player* /*player*/, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_OUR_MAN_IN_GILNEAS:    StartDialog(DialogGilneas);   break;
            case QUEST_OUR_MAN_IN_KARAZHAN:   StartDialog(DialogKarazhan);  break;
            case QUEST_SHARPENING_YOUR_FANGS: StartDialog(DialogMoreGems);  break;
            case QUEST_PATRICIDE:             StartDialog(DialogDeathwing); break;
            default: break;
        }
    }

    void QuestReward(Player* /*player*/, Quest const* quest, uint32 /*opt*/) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_TO_CATCH_A_THIEF:      StartDialog(DialogTheEgg);         break;
            case QUEST_THE_DEED_IS_DONE:      StartDialog(DialogCreedIsDead);    break;
            case QUEST_VICTORY_IN_THE_DEPTHS: StartDialog(DialogNaliceIsDead);   break;
            case QUEST_SHARPENING_YOUR_FANGS: StartDialog(DialogSuicideMission); break;
            default: break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_dialog)
            return;

        _events.Update(diff);
        if (!_events.ExecuteEvent())
            return;

        if (_line >= _dialog->size())
        {
            _dialog = nullptr;
            return;
        }

        DialogLine const& line = (*_dialog)[_line++];
        Creature* speaker = line.Fahrad ? me->FindNearestCreature(NPC_FAHRAD_MAP_ROOM, 30.0f) : me;
        if (speaker && speaker->IsAIEnabled())
            speaker->AI()->Talk(line.TextGroup);

        _events.ScheduleEvent(1, line.Duration);
    }

private:
    void StartDialog(std::vector<DialogLine> const& dialog)
    {
        _dialog = &dialog;
        _line = 0;
        _events.Reset();
        _events.ScheduleEvent(1, 1s);
    }

    EventMap _events;
    std::vector<DialogLine> const* _dialog;
    uint32 _line;
};

// 58038 - Wrathion
struct npc_fangs_wrathion_betrayed : public ScriptedAI
{
    npc_fangs_wrathion_betrayed(Creature* creature) : ScriptedAI(creature) { }

    void MoveInLineOfSight(Unit* who) override
    {
        if (who->GetTypeId() != TYPEID_PLAYER || !me->IsWithinDist(who, 12.0f) || !who->ToPlayer()->CanSeeOrDetect(me))
            return;

        // One time for each visitor
        if (who->ToPlayer()->GetQuestStatus(QUEST_PATRICIDE) == QUEST_STATUS_COMPLETE && _greeted.insert(who->GetGUID()).second)
            Talk(SAY_WRATHION_BETRAYAL, who);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    GuidSet _greeted;
};

/*######
## Lord Hiram Creed
######*/

// 57802 - Lord Hiram Creed
struct npc_fangs_lord_hiram_creed : public ScriptedAI
{
    npc_fangs_lord_hiram_creed(Creature* creature) : ScriptedAI(creature), _engaged(false), _transformed(false), _searching(false) { }

    enum Events
    {
        EVENT_CONSUMING_DARKNESS = 1,
        EVENT_BLACKHOWLS_WILL,
        EVENT_SHADOW_BREATH,
        EVENT_SHADOW_BREATH_CHANNEL,
        EVENT_SHADOW_BREATH_END,
        EVENT_BERSERK,
        EVENT_STOP_SEARCHING
    };

    static constexpr float ARENA_RANGE = 70.0f;

    void Reset() override
    {
        _events.Reset();
        _engaged = false;
        _transformed = false;
        _searching = false;
        _challengerGUID.Clear();
        _breathGUID.Clear();
        me->SetReactState(REACT_AGGRESSIVE);
        me->RemoveAurasDueToSpell(SPELL_DRAGON_FORM);
        me->RemoveAurasDueToSpell(SPELL_CREED_BERSERK);
        me->RemoveAurasDueToSpell(SPELL_BLACKHOWLS_RAGE);
    }

    void JustEngagedWith(Unit* who) override
    {
        if (Player* player = who->GetCharmerOrOwnerPlayerOrPlayerItself())
            _challengerGUID = player->GetGUID();

        // The fight goes on after the rogue vanished
        if (_engaged)
            return;

        _engaged = true;
        Talk(SAY_CREED_AGGRO);
        _events.ScheduleEvent(EVENT_CONSUMING_DARKNESS, 6s);
        _events.ScheduleEvent(EVENT_BLACKHOWLS_WILL, 12s);
        _events.ScheduleEvent(EVENT_BERSERK, 4min);
    }

    // Vanishing does not end the fight, it only makes him angry
    void EnterEvadeMode(EvadeReason why) override
    {
        if (_searching)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _challengerGUID);
        if (_engaged && why == EVADE_REASON_NO_HOSTILES && player && player->IsAlive() && player->HasAuraType(SPELL_AURA_MOD_STEALTH) && me->IsWithinDist(player, ARENA_RANGE))
        {
            _searching = true;
            DoCastSelf(SPELL_BLACKHOWLS_RAGE, true);
            _events.ScheduleEvent(EVENT_STOP_SEARCHING, 12s);
            return;
        }

        ScriptedAI::EnterEvadeMode(why);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (!_transformed && me->HealthBelowPctDamaged(75, damage))
        {
            _transformed = true;
            Talk(SAY_CREED_TRANSFORM);
            DoCastSelf(SPELL_DRAGON_FORM, true);
            _events.ScheduleEvent(EVENT_SHADOW_BREATH, 8s);
        }
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_CREED_SHADOW_BREATH)
            return;

        summon->SetReactState(REACT_PASSIVE);
        summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        _breathGUID = summon->GetGUID();
        _events.ScheduleEvent(EVENT_SHADOW_BREATH_CHANNEL, 1ms);
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetGUID() == _challengerGUID)
            _searching = false;
    }

    void JustDied(Unit* killer) override
    {
        Talk(SAY_CREED_DEATH);

        // Every rogue who fought gets the credit and is brought back to Zazzo
        me->CastSpell(me, SPELL_GILNEAS_RETURN_VICTORY, true);
        if (Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr)
            if (!player->HasAura(SPELL_GILNEAS_RETURN_VICTORY))
                player->CastSpell(player, SPELL_GILNEAS_RETURN_VICTORY, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_searching)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _challengerGUID);
            if (player && player->IsAlive() && me->CanSeeOrDetect(player) && me->IsWithinDist(player, ARENA_RANGE) && me->IsValidAttackTarget(player))
            {
                _searching = false;
                _events.CancelEvent(EVENT_STOP_SEARCHING);
                AttackStart(player);
                AddThreat(player, 1.0f);
            }
            else
            {
                _events.Update(diff);
                while (uint32 eventId = _events.ExecuteEvent())
                {
                    if (eventId == EVENT_STOP_SEARCHING)
                    {
                        _searching = false;
                        ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
                        return;
                    }

                    // The abilities wait until he found the rogue
                    _events.ScheduleEvent(eventId, 3s);
                }
                return;
            }
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CONSUMING_DARKNESS:
                    if (DelayOnCooldown(SPELL_CONSUMING_DARKNESS, eventId))
                        break;
                    DoCastVictim(SPELL_CONSUMING_DARKNESS);
                    _events.Repeat(14s, 18s);
                    break;
                case EVENT_BLACKHOWLS_WILL:
                    if (DelayOnCooldown(SPELL_BLACKHOWLS_WILL, eventId))
                        break;
                    DoCastVictim(SPELL_BLACKHOWLS_WILL);
                    _events.Repeat(16s, 20s);
                    break;
                case EVENT_SHADOW_BREATH:
                    if (DelayOnCooldown(SPELL_SHADOW_BREATH_SUMMON, eventId))
                        break;
                    DoCastVictim(SPELL_SHADOW_BREATH_SUMMON);
                    _events.Repeat(18s, 22s);
                    break;
                case EVENT_SHADOW_BREATH_CHANNEL:
                    // He does not turn while he is breathing
                    if (Creature* target = ObjectAccessor::GetCreature(*me, _breathGUID))
                    {
                        me->SetReactState(REACT_PASSIVE);
                        me->AttackStop();
                        me->StopMoving();
                        me->SetFacingToObject(target);
                        DoCast(target, SPELL_SHADOW_BREATH_CHANNEL);
                        _events.ScheduleEvent(EVENT_SHADOW_BREATH_END, 3500ms);
                    }
                    break;
                case EVENT_SHADOW_BREATH_END:
                    me->SetReactState(REACT_AGGRESSIVE);
                    if (Unit* target = SelectTarget(SELECT_TARGET_MAXTHREAT, 0))
                        AttackStart(target);
                    break;
                case EVENT_BERSERK:
                    DoCastSelf(SPELL_CREED_BERSERK, true);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    // His abilities share a category cooldown of 5 seconds
    bool DelayOnCooldown(uint32 spellId, uint32 eventId)
    {
        if (!me->GetSpellHistory()->HasCooldown(spellId))
            return false;

        _events.ScheduleEvent(eventId, 1s);
        return true;
    }

    EventMap _events;
    ObjectGuid _challengerGUID;
    ObjectGuid _breathGUID;
    bool _engaged;
    bool _transformed;
    bool _searching;
};

/*######
## Master's Cellar
######*/

// 58150 - Arcane Containment Device
struct npc_fangs_arcane_containment_device : public ScriptedAI
{
    npc_fangs_arcane_containment_device(Creature* creature) : ScriptedAI(creature), _sabotaged(false) { }

    void JustAppeared() override
    {
        _sabotaged = false;
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        DoCastSelf(SPELL_CONTAINMENT_DEVICE_VISUAL, true);
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id != SPELL_SABOTAGE || _sabotaged)
            return;

        _sabotaged = true;
        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        DoCastSelf(SPELL_ARCANE_OVERLOAD);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (spell->Id != SPELL_ARCANE_OVERLOAD || reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        me->RemoveAurasDueToSpell(SPELL_CONTAINMENT_DEVICE_VISUAL);
        me->DespawnOrUnsummon(2s, 2min);
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool _sabotaged;
};

enum NaliceActions
{
    ACTION_PILLAR_ACTIVATED = 1
};

// 58039 - Arcane Pillar
struct npc_fangs_arcane_pillar : public ScriptedAI
{
    npc_fangs_arcane_pillar(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void OnSpellClick(Unit* /*clicker*/, bool& result) override
    {
        if (!result || !me->HasFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
            return;

        me->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->RemoveAurasDueToSpell(SPELL_ARCANE_DESTRUCTION_CHANNEL);
        if (Creature* nalice = me->FindNearestCreature(NPC_NALICE, 100.0f))
            nalice->AI()->DoAction(ACTION_PILLAR_ACTIVATED);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 58148 - Blazing Shadows
struct npc_fangs_blazing_shadows : public ScriptedAI
{
    npc_fangs_blazing_shadows(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE);
        DoCastSelf(SPELL_BLAZING_SHADOWS_FIRE, true);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 57910 - Nalice
struct npc_fangs_nalice : public ScriptedAI
{
    npc_fangs_nalice(Creature* creature) : ScriptedAI(creature), _destructionCount(0), _activatedPillars(0), _shielded(false), _lowHealth(false) { }

    enum Events
    {
        EVENT_INFUSED_WEAPON = 1,
        EVENT_BLAZING_SHADOWS,
        EVENT_ARCANE_MISSILES,
        EVENT_INFUSED_ARMOR,
        EVENT_ENRAGE,
        EVENT_SECRETS,
        EVENT_DESTRUCTION_TELEPORT,
        EVENT_DESTRUCTION_BLAST,
        EVENT_DESTRUCTION_IMPACT,
        EVENT_DESTRUCTION_END
    };

    static constexpr uint8 PILLAR_COUNT = 4;
    static constexpr float ARENA_RANGE = 80.0f;

    void Reset() override
    {
        _events.Reset();
        _destructionCount = 0;
        _lowHealth = false;
        EndDestruction();
        me->RemoveAurasDueToSpell(SPELL_NALICE_TRANSFORM);
        RemoveFires();
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        Talk(SAY_NALICE_AGGRO);
        _events.ScheduleEvent(EVENT_INFUSED_WEAPON, 8s);
        _events.ScheduleEvent(EVENT_SECRETS, 18s);
        _events.ScheduleEvent(EVENT_BLAZING_SHADOWS, 19s);
        _events.ScheduleEvent(EVENT_ARCANE_MISSILES, 30s);
        _events.ScheduleEvent(EVENT_INFUSED_ARMOR, 38s);
        _events.ScheduleEvent(EVENT_ENRAGE, 55s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        EndDestruction();
        RemoveFires();
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        // The shield protects her from all damage
        if (_shielded)
        {
            damage = 0;
            return;
        }

        if ((_destructionCount == 0 && me->HealthBelowPctDamaged(70, damage)) || (_destructionCount == 1 && me->HealthBelowPctDamaged(35, damage)))
        {
            ++_destructionCount;
            StartDestruction();
        }

        if (!_lowHealth && me->HealthBelowPctDamaged(10, damage))
        {
            _lowHealth = true;
            Talk(SAY_NALICE_LOW_HEALTH);
            DoCastSelf(SPELL_NALICE_TRANSFORM, true);
        }
    }

    void SpellHit(WorldObject* /*caster*/, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_EXPOSE_ARMOR)
            me->RemoveAurasDueToSpell(SPELL_ARCANE_INFUSED_ARMOR);
    }

    void OnSpellCastFinished(SpellInfo const* spell, SpellFinishReason reason) override
    {
        if (reason != SPELL_FINISHED_SUCCESSFUL_CAST)
            return;

        switch (spell->Id)
        {
            case SPELL_ARCANE_INFUSED_WEAPON_CAST: DoCastSelf(SPELL_ARCANE_INFUSED_WEAPON, true); break;
            case SPELL_ARCANE_INFUSED_ARMOR_CAST:  DoCastSelf(SPELL_ARCANE_INFUSED_ARMOR, true);  break;
            case SPELL_NALICE_ENRAGE_CAST:         DoCastSelf(SPELL_NALICE_ENRAGE, true);         break;
            default: break;
        }
    }

    void SpellHitTarget(WorldObject* target, SpellInfo const* spellInfo) override
    {
        if (spellInfo->Id == SPELL_BLAZING_SHADOWS_CAST && target->IsUnit())
            DoCast(target->ToUnit(), SPELL_BLAZING_SHADOWS_TRAIL, true);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_PILLAR_ACTIVATED || !_shielded)
            return;

        if (++_activatedPillars < PILLAR_COUNT)
            return;

        // All pillars are destroyed, the magic turns against her
        EndDestruction();
        DoCastSelf(SPELL_SATED, true);
        ResumeFight();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        // She channels all the time while the pillars are active
        if (!_shielded && me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_INFUSED_WEAPON:
                    Talk(EMOTE_NALICE_WEAPON);
                    DoCastSelf(SPELL_ARCANE_INFUSED_WEAPON_CAST);
                    _events.Repeat(40s, 45s);
                    break;
                case EVENT_SECRETS:
                    Talk(SAY_NALICE_SECRETS);
                    break;
                case EVENT_BLAZING_SHADOWS:
                    DoCastVictim(SPELL_BLAZING_SHADOWS_CAST);
                    _events.Repeat(30s, 35s);
                    break;
                case EVENT_ARCANE_MISSILES:
                    DoCastVictim(SPELL_ARCANE_MISSILES);
                    _events.Repeat(20s, 25s);
                    break;
                case EVENT_INFUSED_ARMOR:
                    Talk(EMOTE_NALICE_ARMOR);
                    DoCastSelf(SPELL_ARCANE_INFUSED_ARMOR_CAST);
                    _events.Repeat(60s);
                    break;
                case EVENT_ENRAGE:
                    DoCastSelf(SPELL_NALICE_ENRAGE_CAST);
                    _events.Repeat(60s);
                    break;
                case EVENT_DESTRUCTION_TELEPORT:
                    // Everybody is thrown into the middle of the hall
                    DoCastAOE(SPELL_ARCANE_DESTRUCTION_TELEPORT, true);
                    me->NearTeleportTo(me->GetHomePosition());
                    DoCastSelf(SPELL_ARCANE_SHIELD, true);
                    ActivatePillars();
                    DoCastAOE(SPELL_ARCANE_DESTRUCTION_CHANNEL, true);
                    _events.ScheduleEvent(EVENT_DESTRUCTION_BLAST, 4s);
                    _events.ScheduleEvent(EVENT_DESTRUCTION_END, 18s);
                    break;
                case EVENT_DESTRUCTION_BLAST:
                    if (Player* target = GetArenaPlayer())
                    {
                        _blastPos = target->GetPosition();
                        me->CastSpell(_blastPos, SPELL_ARCANE_DESTRUCTION_IMPACT, true);
                        _events.ScheduleEvent(EVENT_DESTRUCTION_IMPACT, 1500ms);
                    }
                    _events.Repeat(3s);
                    break;
                case EVENT_DESTRUCTION_IMPACT:
                    me->CastSpell(_blastPos, SPELL_ARCANE_DESTRUCTION_BLAST, true);
                    break;
                case EVENT_DESTRUCTION_END:
                    DoCastAOE(SPELL_ARCANE_DESTRUCTION_DAMAGE, true);
                    EndDestruction();
                    ResumeFight();
                    break;
                default:
                    break;
            }

            if (!_shielded && me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (!_shielded)
            DoMeleeAttackIfReady();
    }

private:
    Player* GetArenaPlayer() const
    {
        for (auto const& pair : me->GetCombatManager().GetPvECombatRefs())
            if (Player* player = pair.second->GetOther(me)->ToPlayer())
                if (player->IsAlive() && me->IsWithinDist(player, ARENA_RANGE))
                    return player;

        return nullptr;
    }

    std::vector<Creature*> GetPillars() const
    {
        std::vector<Creature*> pillars;
        me->GetCreatureListWithEntryInGrid(pillars, NPC_ARCANE_PILLAR, ARENA_RANGE);
        return pillars;
    }

    void StartDestruction()
    {
        _shielded = true;
        _activatedPillars = 0;
        _events.Reset();
        me->InterruptNonMeleeSpells(false);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();
        me->GetMotionMaster()->Clear();
        me->SetControlled(true, UNIT_STATE_ROOT);
        Talk(SAY_NALICE_DESTRUCTION);
        Talk(EMOTE_NALICE_DESTRUCTION);
        DoCastSelf(SPELL_ARCANE_DESTRUCTION_CAST);
        _events.ScheduleEvent(EVENT_DESTRUCTION_TELEPORT, 1600ms);
    }

    void ActivatePillars()
    {
        for (Creature* pillar : GetPillars())
        {
            pillar->RemoveAurasDueToSpell(SPELL_PILLAR_DESTROYED);
            pillar->SetFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        }
    }

    void EndDestruction()
    {
        _shielded = false;
        _activatedPillars = 0;
        me->RemoveAurasDueToSpell(SPELL_ARCANE_SHIELD);
        me->SetControlled(false, UNIT_STATE_ROOT);
        me->SetReactState(REACT_AGGRESSIVE);
        for (Creature* pillar : GetPillars())
        {
            pillar->RemoveFlag(UNIT_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
            pillar->RemoveAurasDueToSpell(SPELL_ARCANE_DESTRUCTION_CHANNEL);
            pillar->RemoveAurasDueToSpell(SPELL_PILLAR_DESTROYED);
        }
    }

    void ResumeFight()
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_BLAZING_SHADOWS, 9s);
        _events.ScheduleEvent(EVENT_INFUSED_WEAPON, 15s);
        _events.ScheduleEvent(EVENT_ARCANE_MISSILES, 26s);
        _events.ScheduleEvent(EVENT_INFUSED_ARMOR, 34s);
        _events.ScheduleEvent(EVENT_ENRAGE, 48s);
        if (Unit* target = SelectTarget(SELECT_TARGET_MAXTHREAT, 0))
            AttackStart(target);
    }

    void RemoveFires()
    {
        std::vector<Creature*> fires;
        me->GetCreatureListWithEntryInGrid(fires, NPC_BLAZING_SHADOWS, ARENA_RANGE);
        for (Creature* fire : fires)
            fire->DespawnOrUnsummon();
    }

    EventMap _events;
    Position _blastPos;
    uint8 _destructionCount;
    uint8 _activatedPillars;
    bool _shielded;
    bool _lowHealth;
};

/*######
## Items
######*/

// 74749 - Charging Decoder Ring
class item_fangs_charging_decoder_ring : public ItemScript
{
public:
    item_fangs_charging_decoder_ring() : ItemScript("item_fangs_charging_decoder_ring") { }

    // The charged ring takes the place of the charging one, which is destroyed after this call
    bool OnExpire(Player* player, ItemTemplate const* /*proto*/) override
    {
        player->m_Events.AddEventAtOffset([player]()
        {
            if (player->GetQuestStatus(QUEST_A_HIDDEN_MESSAGE) == QUEST_STATUS_INCOMPLETE && !player->HasItemCount(ITEM_CHARGED_DECODER_RING, 1, true))
                player->AddItem(ITEM_CHARGED_DECODER_RING, 1);
        }, 500ms);
        return true;
    }
};

// 109196 - Consuming Darkness
class spell_fangs_consuming_darkness : public SpellScript
{
    bool Validate(SpellInfo const* spellInfo) override
    {
        return ValidateSpellInfo({ spellInfo->Effects[EFFECT_0].TriggerSpell });
    }

    // The zone needs an enemy as target, the default handling would only provide the caster
    void HandleTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* target = GetCaster()->GetVictim())
            GetCaster()->CastSpell(target, GetSpellInfo()->Effects[effIndex].TriggerSpell, true);
    }

    void Register() override
    {
        OnEffectLaunch.Register(&spell_fangs_consuming_darkness::HandleTrigger, EFFECT_0, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// 109939 - Item - Dragon Soul Legendary Daggers
class spell_fangs_golad_and_tiriosh : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SHADOWS_OF_THE_DESTROYER, SPELL_FURY_OF_THE_DESTROYER });
    }

    // Each application past the threshold raises the chance, the last one always succeeds. The exact formula is not known.
    void HandleProc(AuraEffect const* aurEff, ProcEventInfo& eventInfo)
    {
        Unit* target = GetTarget();
        Aura const* shadows = target->GetAura(SPELL_SHADOWS_OF_THE_DESTROYER);
        if (!shadows)
            return;

        int32 const stacks = shadows->GetStackAmount();
        int32 const maxStacks = int32(shadows->GetSpellInfo()->StackAmount);
        Unit* victim = eventInfo.GetActionTarget();
        if (!victim || victim == target || stacks <= aurEff->GetAmount() || !roll_chance_f(100.0f / float(maxStacks + 1 - stacks)))
            return;

        PreventDefaultAction();
        target->RemoveAurasDueToSpell(SPELL_SHADOWS_OF_THE_DESTROYER);
        target->CastSpell(victim, SPELL_FURY_OF_THE_DESTROYER, true);
    }

    void Register() override
    {
        OnEffectProc.Register(&spell_fangs_golad_and_tiriosh::HandleProc, EFFECT_0, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 109949 - Fury of the Destroyer
class spell_fangs_fury_of_the_destroyer : public AuraScript
{
    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_FURY_OF_THE_DESTROYER_COMBO });
    }

    bool CheckProc(ProcEventInfo& eventInfo)
    {
        SpellInfo const* spellInfo = eventInfo.GetSpellInfo();
        return spellInfo && spellInfo->NeedsComboPoints();
    }

    // The combo points of the finishing move are removed after the proc, so the new ones have to come later
    void HandleProc(AuraEffect const* /*aurEff*/, ProcEventInfo& eventInfo)
    {
        PreventDefaultAction();

        Unit* target = GetTarget();
        Unit* victim = eventInfo.GetActionTarget();
        if (!victim || victim == target)
            victim = target->GetVictim();
        if (!victim)
            return;

        ObjectGuid const victimGUID = victim->GetGUID();
        target->m_Events.AddEventAtOffset([target, victimGUID]()
        {
            if (Unit* unit = ObjectAccessor::GetUnit(*target, victimGUID))
                target->CastSpell(unit, SPELL_FURY_OF_THE_DESTROYER_COMBO, true);
        }, 1ms);
    }

    void Register() override
    {
        DoCheckProc.Register(&spell_fangs_fury_of_the_destroyer::CheckProc);
        OnEffectProc.Register(&spell_fangs_fury_of_the_destroyer::HandleProc, EFFECT_1, SPELL_AURA_PROC_TRIGGER_SPELL);
    }
};

// 1752 - Sinister Strike
// 84617 - Revealing Strike
class spell_fangs_tilted_blades : public SpellScript
{
    void HandleHit()
    {
        if (AuraEffect const* tiltedBlades = GetCaster()->GetAuraEffect(SPELL_TILTED_BLADES, EFFECT_0))
            SetHitDamage(CalculatePct(GetHitDamage(), 100 + tiltedBlades->GetAmount()));
    }

    void Register() override
    {
        OnHit.Register(&spell_fangs_tilted_blades::HandleHit);
    }
};
}

void AddSC_legendary_fangs_of_the_father()
{
    using namespace FangsOfTheFather;
    new player_fangs_of_the_father();
    RegisterCreatureAI(npc_fangs_infiltration_guard);
    RegisterCreatureAI(npc_fangs_reinforcement);
    RegisterCreatureAI(npc_fangs_mostrasz_redoubt);
    RegisterCreatureAI(npc_fangs_mostrasz_mount);
    RegisterCreatureAI(npc_fangs_mostrasz_cave);
    RegisterCreatureAI(npc_fangs_cutscene_controller);
    RegisterCreatureAI(npc_fangs_finale_controller);
    RegisterCreatureAI(npc_fangs_wrathion);
    RegisterCreatureAI(npc_fangs_wrathion_betrayed);
    RegisterCreatureAI(npc_fangs_lord_hiram_creed);
    RegisterCreatureAI(npc_fangs_arcane_containment_device);
    RegisterCreatureAI(npc_fangs_arcane_pillar);
    RegisterCreatureAI(npc_fangs_blazing_shadows);
    RegisterCreatureAI(npc_fangs_nalice);
    RegisterSpellScript(spell_fangs_watching_eye);
    RegisterSpellScript(spell_fangs_teleport_back_timer);
    RegisterSpellScript(spell_fangs_teleport_back);
    RegisterSpellScript(spell_fangs_throw_grapple);
    RegisterSpellScript(spell_fangs_cutscene);
    RegisterSpellScript(spell_fangs_cutscene_summon);
    new item_fangs_charging_decoder_ring();
    RegisterSpellScript(spell_fangs_consuming_darkness);
    RegisterSpellScript(spell_fangs_golad_and_tiriosh);
    RegisterSpellScript(spell_fangs_fury_of_the_destroyer);
    RegisterSpellScript(spell_fangs_tilted_blades);
}
