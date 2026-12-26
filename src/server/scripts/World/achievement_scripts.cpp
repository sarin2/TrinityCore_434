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
#include "Battleground.h"
#include "BattlegroundTP.h"
#include "BattlegroundWS.h"
#include "Vehicle.h"
#include "Player.h"
#include "Creature.h"
#include "WorldStateMgr.h"

namespace AchievementScripts
{
class achievement_arena_kills : public AchievementCriteriaScript
{
    public:
        achievement_arena_kills(char const* name, uint8 arenaType) : AchievementCriteriaScript(name),
            _arenaType(arenaType)
        {
        }

        bool OnCheck(Player* source, Unit* /*target*/) override
        {
            // this checks GetBattleground() for NULL already
            if (!source->InArena())
                return false;

            return source->GetBattleground()->GetArenaType() == _arenaType;
        }

    private:
        uint8 const _arenaType;
};

enum ArgentTournamentAreas
{
    AREA_ARGENT_TOURNAMENT_FIELDS  = 4658,
    AREA_RING_OF_ASPIRANTS         = 4670,
    AREA_RING_OF_ARGENT_VALIANTS   = 4671,
    AREA_RING_OF_ALLIANCE_VALIANTS = 4672,
    AREA_RING_OF_HORDE_VALIANTS    = 4673,
    AREA_RING_OF_CHAMPIONS         = 4669,
};

class achievement_tilted : public AchievementCriteriaScript
{
    public:
        achievement_tilted() : AchievementCriteriaScript("achievement_tilted") { }

        bool OnCheck(Player* player, Unit* /*target*/) override
        {
            if (!player)
                return false;

            bool checkArea = player->GetAreaId() == AREA_ARGENT_TOURNAMENT_FIELDS ||
                                player->GetAreaId() == AREA_RING_OF_ASPIRANTS ||
                                player->GetAreaId() == AREA_RING_OF_ARGENT_VALIANTS ||
                                player->GetAreaId() == AREA_RING_OF_ALLIANCE_VALIANTS ||
                                player->GetAreaId() == AREA_RING_OF_HORDE_VALIANTS ||
                                player->GetAreaId() == AREA_RING_OF_CHAMPIONS;

            return checkArea && player->duel && player->duel->isMounted;
        }
};

enum FlirtWithDisaster
{
    AURA_PERFUME_FOREVER           = 70235,
    AURA_PERFUME_ENCHANTRESS       = 70234,
    AURA_PERFUME_VICTORY           = 70233,
};

class achievement_flirt_with_disaster_perf_check : public AchievementCriteriaScript
{
    public:
        achievement_flirt_with_disaster_perf_check() : AchievementCriteriaScript("achievement_flirt_with_disaster_perf_check") { }

        bool OnCheck(Player* player, Unit* /*target*/) override
        {
            if (!player)
                return false;

            if (player->HasAura(AURA_PERFUME_FOREVER) || player->HasAura(AURA_PERFUME_ENCHANTRESS) || player->HasAura(AURA_PERFUME_VICTORY))
                return true;

            return false;
        }
};

class achievement_killed_exp_or_honor_target : public AchievementCriteriaScript
{
    public:
        achievement_killed_exp_or_honor_target() : AchievementCriteriaScript("achievement_killed_exp_or_honor_target") { }

        bool OnCheck(Player* player, Unit* target) override
        {
            return target && player->isHonorOrXPTarget(target);
        }
};

// Compares a list of world states of the current battleground with the wanted value.
// The first list is used for players of the Alliance, the second one for players of the Horde
class achievement_bg_world_states : public AchievementCriteriaScript
{
    public:
        achievement_bg_world_states(char const* name, uint32 mapId, std::vector<std::pair<int32, int32>> allianceStates, std::vector<std::pair<int32, int32>> hordeStates)
            : AchievementCriteriaScript(name), _mapId(mapId), _states{ std::move(allianceStates), std::move(hordeStates) }
        {
        }

        bool OnCheck(Player* source, Unit* /*target*/) override
        {
            if (!source->GetBattleground() || source->GetMapId() != _mapId)
                return false;

            for (std::pair<int32, int32> const& state : _states[source->GetBGTeam() == HORDE ? TEAM_HORDE : TEAM_ALLIANCE])
                if (sWorldStateMgr->GetValue(state.first, source->GetMap()) != state.second)
                    return false;

            return true;
        }

    private:
        uint32 const _mapId;
        std::vector<std::pair<int32, int32>> const _states[2];
};

enum BattlegroundAchievementMaps
{
    MAP_ALTERAC_VALLEY          = 30,
    MAP_WARSONG_GULCH           = 489,
    MAP_ARATHI_BASIN            = 529,
    MAP_EYE_OF_THE_STORM        = 566,
    MAP_STRAND_OF_THE_ANCIENTS  = 607,
    MAP_ISLE_OF_CONQUEST        = 628,
    MAP_TWIN_PEAKS              = 726,
    MAP_BATTLE_FOR_GILNEAS      = 761
};

enum StrandOfTheAncientsWorldStates
{
    WS_SA_PURPLE_GATE           = 3614,
    WS_SA_RED_GATE              = 3617,
    WS_SA_BLUE_GATE             = 3620,
    WS_SA_GREEN_GATE            = 3623,
    WS_SA_YELLOW_GATE           = 3638,
    WS_SA_ANCIENT_GATE          = 3849,
    WS_SA_ATTACKER_TEAM         = 3690,

    WS_SA_GATE_DESTROYED_ALLIANCE_DEFENDS = 3,
    WS_SA_GATE_DESTROYED_HORDE_DEFENDS    = 6
};

// Criteria 7636 and 7740 - Defense of the Ancients
class achievement_bg_sa_defense_of_the_ancients : public AchievementCriteriaScript
{
    public:
        achievement_bg_sa_defense_of_the_ancients() : AchievementCriteriaScript("achievement_bg_sa_defense_of_the_ancients") { }

        bool OnCheck(Player* source, Unit* /*target*/) override
        {
            if (!source->GetBattleground() || source->GetMapId() != MAP_STRAND_OF_THE_ANCIENTS)
                return false;

            TeamId team = source->GetBGTeam() == HORDE ? TEAM_HORDE : TEAM_ALLIANCE;
            if (sWorldStateMgr->GetValue(WS_SA_ATTACKER_TEAM, source->GetMap()) == int32(team))
                return false;

            for (int32 gate : { WS_SA_PURPLE_GATE, WS_SA_RED_GATE, WS_SA_BLUE_GATE, WS_SA_GREEN_GATE, WS_SA_YELLOW_GATE, WS_SA_ANCIENT_GATE })
            {
                int32 state = sWorldStateMgr->GetValue(gate, source->GetMap());
                if (state == WS_SA_GATE_DESTROYED_ALLIANCE_DEFENDS || state == WS_SA_GATE_DESTROYED_HORDE_DEFENDS)
                    return false;
            }

            return true;
        }
};

// Criteria 5605 and 5606 - Save the Day
class achievement_bg_ws_save_the_day : public AchievementCriteriaScript
{
    public:
        achievement_bg_ws_save_the_day() : AchievementCriteriaScript("achievement_bg_ws_save_the_day") { }

        bool OnCheck(Player* source, Unit* target) override
        {
            Player* victim = target ? target->ToPlayer() : nullptr;
            if (!victim || source->GetMapId() != MAP_WARSONG_GULCH)
                return false;

            // The victim carries the flag of the source, his own flag has to be in its base
            BattlegroundWS* bg = dynamic_cast<BattlegroundWS*>(source->GetBattleground());
            return bg && bg->GetFlagState(victim->GetBGTeam()) == BG_WS_FLAG_STATE_ON_BASE;
        }
};

// Criteria 14891 and 16247 - Double Rainbow
class achievement_bg_tp_double_rainbow : public AchievementCriteriaScript
{
    public:
        achievement_bg_tp_double_rainbow() : AchievementCriteriaScript("achievement_bg_tp_double_rainbow") { }

        bool OnCheck(Player* source, Unit* /*target*/) override
        {
            if (source->GetMapId() != MAP_TWIN_PEAKS)
                return false;

            BattlegroundTP* bg = dynamic_cast<BattlegroundTP*>(source->GetBattleground());
            return bg && bg->HadTwoFlagDeficit(source->GetBGTeam() == HORDE ? TEAM_HORDE : TEAM_ALLIANCE);
        }
};

// Criteria 1236 and 14822 - Warsong Gulch and Twin Peaks Perfection: a victory by time is possible with less than three flags
class achievement_bg_three_flags : public AchievementCriteriaScript
{
    public:
        achievement_bg_three_flags() : AchievementCriteriaScript("achievement_bg_three_flags") { }

        bool OnCheck(Player* source, Unit* /*target*/) override
        {
            Battleground* bg = source->GetBattleground();
            return bg && bg->GetTeamScore(source->GetBGTeam() == HORDE ? TEAM_HORDE : TEAM_ALLIANCE) == 3;
        }
};
}

void AddSC_achievement_scripts()
{
    using namespace AchievementScripts;
    new achievement_arena_kills("achievement_arena_2v2_kills", ARENA_TYPE_2v2);
    new achievement_arena_kills("achievement_arena_3v3_kills", ARENA_TYPE_3v3);
    new achievement_arena_kills("achievement_arena_5v5_kills", ARENA_TYPE_5v5);
    new achievement_tilted();
    new achievement_flirt_with_disaster_perf_check();
    new achievement_killed_exp_or_honor_target();
    // Criteria 1234 - Arathi Basin Domination
    new achievement_bg_world_states("achievement_bg_ab_five_bases", MAP_ARATHI_BASIN, { { 1779, 5 } }, { { 1778, 5 } });
    // Criteria 3804 and 14966 - Resilient Victory
    new achievement_bg_world_states("achievement_bg_ab_resilient_victory", MAP_ARATHI_BASIN, { { 3644, 1 } }, { { 3645, 1 } });
    // Criteria 14943 - Full Coverage
    new achievement_bg_world_states("achievement_bg_bfg_three_bases", MAP_BATTLE_FOR_GILNEAS, { { 1779, 3 } }, { { 1778, 3 } });
    // Criteria 14933 and 14938 - Don't Get Cocky Kid
    new achievement_bg_world_states("achievement_bg_bfg_resilient_victory", MAP_BATTLE_FOR_GILNEAS, { { 3644, 1 } }, { { 3645, 1 } });
    // Criteria 1239 - Eye of the Storm Domination, 3693 - Storm Glory
    new achievement_bg_world_states("achievement_bg_ey_four_bases", MAP_EYE_OF_THE_STORM, { { 2752, 4 } }, { { 2753, 4 } });
    // Criteria 3386 to 3389 - Everything Counts: both mines
    new achievement_bg_world_states("achievement_bg_av_both_mines", MAP_ALTERAC_VALLEY, { { 801, 1 }, { 804, 1 } }, { { 801, 2 }, { 804, 2 } });
    // Criteria 1242, 1803 to 1819, 1825, 1826 - Stormpike and Frostwolf Perfection: own captain and general alive, own towers held, towers of the enemy destroyed
    new achievement_bg_world_states("achievement_bg_av_perfection", MAP_ALTERAC_VALLEY,
        { { 1351, 1 }, { 602, 1 }, { 1361, 1 }, { 1362, 1 }, { 1363, 1 }, { 1364, 1 }, { 1365, 1 }, { 1366, 1 }, { 1367, 1 }, { 1368, 1 } },
        { { 1352, 1 }, { 601, 1 }, { 1382, 1 }, { 1383, 1 }, { 1384, 1 }, { 1385, 1 }, { 1370, 1 }, { 1371, 1 }, { 1372, 1 }, { 1373, 1 } });
    // Criteria 7626 and 7634 - Not Even a Scratch: no own vehicle was destroyed
    new achievement_bg_world_states("achievement_bg_sa_not_even_a_scratch", MAP_STRAND_OF_THE_ANCIENTS, { { 3955, 0 } }, { { 3956, 0 } });
    // Criteria 12060 and 12061 - Resource Glut: quarry and refinery
    new achievement_bg_world_states("achievement_bg_ic_resource_glut", MAP_ISLE_OF_CONQUEST, { { 4289, 1 }, { 4287, 1 } }, { { 4289, 2 }, { 4287, 2 } });
    // Criteria 12062 to 12065 and 17847 to 17850 - Mine
    new achievement_bg_world_states("achievement_bg_ic_mine", MAP_ISLE_OF_CONQUEST,
        { { 4232, 1 }, { 4234, 1 }, { 4235, 1 }, { 4287, 1 }, { 4289, 1 } },
        { { 4232, 2 }, { 4234, 2 }, { 4235, 2 }, { 4287, 2 }, { 4289, 2 } });
    new achievement_bg_sa_defense_of_the_ancients();
    new achievement_bg_ws_save_the_day();
    new achievement_bg_tp_double_rainbow();
    new achievement_bg_three_flags();
}
