-- Achievements of the battlegrounds, arenas, Wintergrasp and Tol Barad
-- The scripts named here are in scripts/World/achievement_scripts.cpp and scripts/Northrend/zone_wintergrasp.cpp

-- Player conditions used by achievement criteria which are missing in the client data. Without a row the condition always fails,
-- what they mean is written in ConditionMgr::IsPlayerMeetingCondition
DELETE FROM `playercondition_dbc` WHERE `ID` IN (923, 924, 6686, 8127, 8128, 8466, 11835, 11836, 12506, 12507, 12673, 12674, 12675, 12676);
INSERT INTO `playercondition_dbc` (`ID`, `FailureDescription`) VALUES
(923, 'Serverside/Non-DB2: Requires Horde'),
(924, 'Serverside/Non-DB2: Requires Alliance'),
(6686, 'Serverside/Non-DB2: Requires title Champion of the Naaru'),
(8127, 'Serverside/Non-DB2: Requires level 18'),
(8128, 'Serverside/Non-DB2: Requires female character'),
(8466, 'Serverside/Non-DB2: Unknown, no restriction'), -- 1761, 2193
(11835, 'Serverside/Non-DB2: Requires Alliance side of a battleground'), -- 161, 3851, 4177, 5231, 5252
(11836, 'Serverside/Non-DB2: Requires Horde side of a battleground'), -- 161, 3851, 4177, 5252, 5552
(12506, 'Serverside/Non-DB2: Unknown, no restriction'), -- 5867, 5869
(12507, 'Serverside/Non-DB2: Unknown, no restriction'), -- 5871, 5873
(12673, 'Serverside/Non-DB2: Requires title Duelist'),
(12674, 'Serverside/Non-DB2: Requires title Rival'),
(12675, 'Serverside/Non-DB2: Requires title Challenger'),
(12676, 'Serverside/Non-DB2: Requires title Gladiator');

-- Special conditions of battleground achievements which are missing in the client data, without them every victory counts (156, 161, 207, 211, 220, 225, 784, 873, 1164, 1755, 1757, 1762,
-- 2192, 2200, 3846, 3851, 4176, 4177, 5215, 5231, 5247, 5252, 5253, 5255, 5552), or the row had a wrong value (162, 233, 1258)
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (1234, 1235, 1236, 1239, 1242, 3386, 3387, 3388, 3389, 3684, 3693, 3804, 3879, 5605, 5606, 7626, 7634, 7636, 7666, 7740,
    12060, 12061, 12062, 12063, 12064, 12065, 14822, 14891, 14928, 14933, 14938, 14943, 14945, 14966, 16247, 17847, 17848, 17849, 17850);
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` BETWEEN 1803 AND 1819 OR `criteria_id` IN (1825, 1826);
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(1234, 11, 0, 0, 'achievement_bg_ab_five_bases'), -- 156: five bases
(3804, 11, 0, 0, 'achievement_bg_ab_resilient_victory'), -- 161: own team was 500 resources behind
(14966, 11, 0, 0, 'achievement_bg_ab_resilient_victory'),
(1235, 17, 1550, 1600, ''), -- 162: won by 50 or less, before exactly 10
(1236, 17, 0, 0, ''), -- 168: 3 to 0, a victory by time needs only one flag
(1236, 11, 0, 0, 'achievement_bg_three_flags'),
(5605, 7, 23333, 0, ''), -- 207: the flag of the enemy is in its base
(5605, 11, 0, 0, 'achievement_bg_ws_save_the_day'),
(5606, 7, 23335, 0, ''),
(5606, 11, 0, 0, 'achievement_bg_ws_save_the_day'),
(3693, 11, 0, 0, 'achievement_bg_ey_four_bases'), -- 211: four bases
(1239, 11, 0, 0, 'achievement_bg_ey_four_bases'), -- 784: four bases
(3684, 5, 24378, 0, ''), -- 233: the berserk buff of Eye of the Storm is 24378 in the client condition
(3879, 7, 24378, 0, ''), -- 1258
(1242, 11, 0, 0, 'achievement_bg_av_perfection'), -- 220
(1803, 11, 0, 0, 'achievement_bg_av_perfection'),
(1804, 11, 0, 0, 'achievement_bg_av_perfection'),
(1805, 11, 0, 0, 'achievement_bg_av_perfection'),
(1806, 11, 0, 0, 'achievement_bg_av_perfection'),
(1807, 11, 0, 0, 'achievement_bg_av_perfection'),
(1808, 11, 0, 0, 'achievement_bg_av_perfection'),
(1809, 11, 0, 0, 'achievement_bg_av_perfection'),
(1810, 11, 0, 0, 'achievement_bg_av_perfection'),
(1825, 11, 0, 0, 'achievement_bg_av_perfection'),
(1811, 11, 0, 0, 'achievement_bg_av_perfection'), -- 873
(1812, 11, 0, 0, 'achievement_bg_av_perfection'),
(1813, 11, 0, 0, 'achievement_bg_av_perfection'),
(1814, 11, 0, 0, 'achievement_bg_av_perfection'),
(1815, 11, 0, 0, 'achievement_bg_av_perfection'),
(1816, 11, 0, 0, 'achievement_bg_av_perfection'),
(1817, 11, 0, 0, 'achievement_bg_av_perfection'),
(1818, 11, 0, 0, 'achievement_bg_av_perfection'),
(1819, 11, 0, 0, 'achievement_bg_av_perfection'),
(1826, 11, 0, 0, 'achievement_bg_av_perfection'),
(3386, 11, 0, 0, 'achievement_bg_av_both_mines'), -- 225
(3387, 11, 0, 0, 'achievement_bg_av_both_mines'),
(3388, 11, 0, 0, 'achievement_bg_av_both_mines'), -- 1164
(3389, 11, 0, 0, 'achievement_bg_av_both_mines'),
(7626, 11, 0, 0, 'achievement_bg_sa_not_even_a_scratch'), -- 1762
(7634, 11, 0, 0, 'achievement_bg_sa_not_even_a_scratch'), -- 2192
(7636, 11, 0, 0, 'achievement_bg_sa_defense_of_the_ancients'), -- 1757
(7740, 11, 0, 0, 'achievement_bg_sa_defense_of_the_ancients'), -- 2200
(7666, 11, 0, 0, 'achievement_wg_within_our_grasp'), -- 1755: victory within 10 minutes
(12060, 11, 0, 0, 'achievement_bg_ic_resource_glut'), -- 3846
(12061, 11, 0, 0, 'achievement_bg_ic_resource_glut'), -- 4176
(12062, 11, 0, 0, 'achievement_bg_ic_mine'), -- 3851
(12063, 11, 0, 0, 'achievement_bg_ic_mine'),
(17849, 11, 0, 0, 'achievement_bg_ic_mine'),
(17850, 11, 0, 0, 'achievement_bg_ic_mine'),
(12064, 11, 0, 0, 'achievement_bg_ic_mine'), -- 4177
(12065, 11, 0, 0, 'achievement_bg_ic_mine'),
(17847, 11, 0, 0, 'achievement_bg_ic_mine'),
(17848, 11, 0, 0, 'achievement_bg_ic_mine'),
(14822, 17, 0, 0, ''), -- 5215: 3 to 0
(14822, 11, 0, 0, 'achievement_bg_three_flags'),
(14891, 11, 0, 0, 'achievement_bg_tp_double_rainbow'), -- 5231: won after 0 to 2
(16247, 11, 0, 0, 'achievement_bg_tp_double_rainbow'), -- 5552
(14928, 17, 0, 0, ''), -- 5247: 2000 to 0
(14933, 11, 0, 0, 'achievement_bg_bfg_resilient_victory'), -- 5252
(14938, 11, 0, 0, 'achievement_bg_bfg_resilient_victory'),
(14943, 11, 0, 0, 'achievement_bg_bfg_three_bases'), -- 5253: three bases
(14945, 17, 1900, 2000, ''); -- 5255: won by 100 or less

-- Titles promised by the client text without a row. 5363 (250,000 honorable kills) can be earned now, the others belong to rated battlegrounds
DELETE FROM `achievement_reward` WHERE `ID` IN (5325, 5326, 5328, 5329, 5363, 6316, 6317) OR `ID` BETWEEN 5330 AND 5359;
INSERT INTO `achievement_reward` (`ID`, `TitleA`, `TitleH`, `ItemID`, `Sender`, `Subject`, `Text`, `MailTemplateID`) VALUES
(5363, 225, 225, 0, 0, '', '', 0),
(5328, 193, 0, 0, 0, '', '', 0),
(5329, 260, 0, 0, 0, '', '', 0),
(5325, 0, 194, 0, 0, '', '', 0),
(5326, 0, 259, 0, 0, '', '', 0),
(5330, 1, 0, 0, 0, '', '', 0),
(5331, 2, 0, 0, 0, '', '', 0),
(5332, 3, 0, 0, 0, '', '', 0),
(5333, 4, 0, 0, 0, '', '', 0),
(5334, 5, 0, 0, 0, '', '', 0),
(5335, 6, 0, 0, 0, '', '', 0),
(5336, 7, 0, 0, 0, '', '', 0),
(5337, 8, 0, 0, 0, '', '', 0),
(5359, 9, 0, 0, 0, '', '', 0),
(5339, 10, 0, 0, 0, '', '', 0),
(5340, 11, 0, 0, 0, '', '', 0),
(5341, 12, 0, 0, 0, '', '', 0),
(5357, 13, 0, 0, 0, '', '', 0),
(5343, 14, 0, 0, 0, '', '', 0),
(5345, 0, 15, 0, 0, '', '', 0),
(5346, 0, 16, 0, 0, '', '', 0),
(5347, 0, 17, 0, 0, '', '', 0),
(5348, 0, 18, 0, 0, '', '', 0),
(5349, 0, 19, 0, 0, '', '', 0),
(5350, 0, 20, 0, 0, '', '', 0),
(5351, 0, 21, 0, 0, '', '', 0),
(5352, 0, 22, 0, 0, '', '', 0),
(5338, 0, 23, 0, 0, '', '', 0),
(5353, 0, 24, 0, 0, '', '', 0),
(5354, 0, 25, 0, 0, '', '', 0),
(5355, 0, 26, 0, 0, '', '', 0),
(5342, 0, 27, 0, 0, '', '', 0),
(5356, 0, 28, 0, 0, '', '', 0),
(5344, 223, 0, 0, 0, '', '', 0),
(6316, 223, 0, 0, 0, '', '', 0),
(5358, 0, 224, 0, 0, '', '', 0),
(6317, 0, 224, 0, 0, '', '', 0);

-- Isle of Conquest: the siege engines were no vehicles, so nobody could drive them (3847, blocks 3857 and 3957)
-- VehicleId as in the old update 2012_05_30_01_world_creature_template.sql, the seats match vehicle_template_accessory
UPDATE `creature_template` SET `VehicleId`=435 WHERE `entry`=34776;
UPDATE `creature_template` SET `VehicleId`=514 WHERE `entry`=35069;

-- Bombs Away! (28275, 28696; 5718 and 5719): there were no supply boats and the cannons could not be used
-- Cannon Blast (89786) of the cannon triggers 72755 at the target place, which has to hit a boat
-- Estimates: places of the boats (inside the area of the quest poi, 30 to 200 yards away from the cannons), they lie at anchor, respawn time
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777216 WHERE `entry`=48283;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48286;
UPDATE `creature_template_addon` SET `auras`='72697' WHERE `entry`=48286; -- the creature is invisible, this aura shows the rowboat
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=48283;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(48283, 46598, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=48283 AND `SourceEntry`=46598;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=72755;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(18, 48283, 46598, 0, 0, 9, 0, 28275, 0, 0, 0, 'Wellson Cannon - quest Bombs Away! (Alliance) taken'),
(18, 48283, 46598, 0, 1, 9, 0, 28696, 0, 0, 0, 'Wellson Cannon - quest Bombs Away! (Horde) taken'),
(13, 1, 72755, 0, 0, 31, 0, 3, 48286, 0, 0, 'Impact of the Cannon Blast hits Wellson Supply Boat');
DELETE FROM `smart_scripts` WHERE `entryorguid`=48286 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48286, 0, 0, 1, 8, 0, 100, 1, 72755, 0, 0, 0, 0, 33, 48286, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wellson Supply Boat - On Hit by the Cannon Blast - Quest Credit for the Gunner'),
(48286, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wellson Supply Boat - On Hit by the Cannon Blast - Despawn');
DELETE FROM `creature` WHERE `guid` BETWEEN 461000 AND 461008;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `modelid`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(461000, 48286, 732, 5389, 5535, 1, 169, 23258, -20, 2105, 0, 4.2, 30, 0, 0),
(461001, 48286, 732, 5389, 5535, 1, 169, 23258, 45, 2080, 0, 3.7, 30, 0, 0),
(461002, 48286, 732, 5389, 5535, 1, 169, 23258, -95, 2130, 0, 4.6, 30, 0, 0),
(461003, 48286, 732, 5389, 5535, 1, 169, 23258, -150, 2160, 0, 4.4, 30, 0, 0),
(461004, 48286, 732, 5389, 5535, 1, 169, 23258, -215, 2125, 0, 4.7, 30, 0, 0),
(461005, 48286, 732, 5389, 5535, 1, 169, 23258, -275, 2155, 0, 5.1, 30, 0, 0),
(461006, 48286, 732, 5389, 5535, 1, 169, 23258, -330, 2095, 0, 5.8, 30, 0, 0),
(461007, 48286, 732, 5389, 5535, 1, 169, 23258, 60, 2140, 0, 3.9, 30, 0, 0),
(461008, 48286, 732, 5389, 5535, 1, 169, 23258, -60, 2185, 0, 4.5, 30, 0, 0);
