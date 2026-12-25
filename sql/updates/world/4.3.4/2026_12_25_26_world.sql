-- Uldum: quests of Commander Schnottz from The Desert Fox (27939) to Meet Me In Vir'sar (28269)
-- Schnottz, the writer, the witnesses of Crisis Management, the third captain and Harrison Jones were never spawned, the targets of Battlezone neither
-- Positions come from the summon spells of the client, from the quest points of interest and from the static Decrepit Watchers, texts from broadcast_text
-- Battlezone: the tank drives by itself past the watchers and returns after seven kills. Firing Squad: without the scene in between
-- Estimates: orientations, route and speed of the tank, vehicle ids of tank and gun, dead ambassador, who says what in the hostel

-- 399810: Commander Schnottz until Battlezone (27939 to 27990), position of spell 89178
-- 399811: Commander Schnottz after Battlezone (27990, 28187)
-- 399812: Commander Schnottz beside his hostel (28187 to 28267)
-- 399813: Prolific Writer in the hostel (28194), position of spell 89218
-- 399814: Dead Ambassador Laurent (28002)
-- 399815: Prolific Writer (28002)
-- 399816: Privileged Socialite (28002)
-- 399817: Privileged Socialite (28002)
-- 399818: Pretentious Businessman (28002)
-- 399819: Captain Cork (28195)
-- 399820: Harrison Jones after the Firing Squad (28267, 28269)
-- 399821-399829: Decrepit Watcher (27990), same positions as the static ones
DELETE FROM `creature` WHERE `guid` BETWEEN 399810 AND 399829;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399810, 47159, 1, 5034, 5602, 1, 0, -10675.3, 929.936, 26.3194, 0.1, 120, 0, 0),
(399811, 47940, 1, 5034, 5602, 1, 325, -10675.3, 929.936, 26.3194, 0.1, 120, 0, 0),
(399812, 47972, 1, 5034, 5602, 1, 325, -10638, 1047, 26.036, 3.1, 120, 0, 0),
(399813, 47967, 1, 5034, 5700, 1, 325, -10672.7, 1088.26, 25.1865, 4.3, 120, 0, 0),
(399814, 47515, 1, 5034, 5602, 1, 315, -10637.3, 1050.2, 26.036, 3.1, 120, 0, 0),
(399815, 47516, 1, 5034, 5602, 1, 315, -10665, 1056, 23.9, 0.5, 120, 0, 0),
(399816, 47519, 1, 5034, 5700, 1, 315, -10674, 1089, 25.2, 4.9, 120, 0, 0),
(399817, 47519, 1, 5034, 5602, 1, 315, -10668, 1064, 24.0, 1.0, 120, 0, 0),
(399818, 47520, 1, 5034, 5602, 1, 315, -10674, 1060, 23.9, 2.6, 120, 0, 0),
(399819, 47980, 1, 5034, 5602, 1, 325, -10877, 901, 18.2, 0.2, 120, 0, 0),
(399820, 48162, 1, 5034, 5602, 1, 377, -10519.1, 979.9, 42.6, 1.9, 120, 0, 0);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399821, 47385, 1, 5034, 5602, 1, 336, -10587.2, 1140.6, 11.9, 4.8, 120, 0, 0),
(399822, 47385, 1, 5034, 5602, 1, 336, -10599.5, 1299.6, 19.6, 4.1, 120, 0, 0),
(399823, 47385, 1, 5034, 5602, 1, 336, -10473.8, 1262.2, 59.4, 4.8, 120, 0, 0),
(399824, 47385, 1, 5034, 5602, 1, 336, -10469.2, 1158, 30.9, 3.5, 120, 0, 0),
(399825, 47385, 1, 5034, 5602, 1, 336, -10266.9, 1173, 94.8, 2.2, 120, 0, 0),
(399826, 47385, 1, 5034, 5602, 1, 336, -10378.7, 1091.4, 46.9, 4.9, 120, 0, 0),
(399827, 47385, 1, 5034, 5602, 1, 336, -10352.6, 888.4, 45.1, 0.3, 120, 0, 0),
(399828, 47385, 1, 5034, 5602, 1, 336, -10519, 962.6, 23.8, 2.8, 120, 0, 0),
(399829, 47385, 1, 5034, 5602, 1, 336, -10647.6, 850.6, 23.1, 0.2, 120, 0, 0);
-- without regeneration the spawn health comes from `curhealth`, the core limits it to the maximum
UPDATE `creature` SET `spawntimesecs`=30, `curhealth`=154980 WHERE `guid` BETWEEN 399821 AND 399829;
UPDATE `creature` SET `PhaseId`=0, `PhaseGroup`=532 WHERE `guid`=399810;

-- Players in Schnottz's Landing always have one of the chapter phases, spawns in the default phase are not visible to them
-- Guests of Eastern Hospitality (27926): chapter 1, Budding Artist (28002): chapter 2, captains (28195): chapter 4
UPDATE `creature` SET `PhaseId`=313 WHERE `PhaseId`=169 AND `zoneId`=5034 AND `areaId`=5602 AND `id` IN (47176, 47185, 47187, 47189, 47461, 47472, 47514);
UPDATE `creature` SET `PhaseId`=315 WHERE `PhaseId`=169 AND `zoneId`=5034 AND `areaId`=5602 AND `id`=47707;
UPDATE `creature` SET `PhaseId`=325 WHERE `PhaseId`=169 AND `zoneId`=5034 AND `areaId`=5602 AND `id` IN (47978, 47981);

-- 325 (chapter 4) had no condition, 336 is not used by anything else and holds the targets of Battlezone, 377 is the phase of Firing Squad
DELETE FROM `phase_area` WHERE (`AreaId`=5700 AND `PhaseId`=325) OR (`AreaId`=5602 AND `PhaseId` IN (336, 377));
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5700, 325, 'Schnottz\'s Hostel phase after quest 27990 Completed'),
(5602, 336, 'Schnottz\'s Landing phase between quest 28002 rewarded and 27990 Completed'),
(5602, 377, 'Schnottz\'s Landing phase after quest 28267 Completed');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (325, 336, 377) AND `SourceEntry` IN (5602, 5700);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 325, 5602, 0, 0, 47, 0, 27990, 66, 0, 0, 'Schnottz\'s Landing Chapter 4 - quest Battlezone completed or rewarded'),
(26, 325, 5700, 0, 0, 47, 0, 27990, 66, 0, 0, 'Schnottz\'s Landing Chapter 4 - quest Battlezone completed or rewarded'),
(26, 336, 5602, 0, 0, 8, 0, 28002, 0, 0, 0, 'Watchers of Battlezone - quest Crisis Management rewarded'),
(26, 336, 5602, 0, 0, 47, 0, 27990, 66, 0, 1, 'Watchers of Battlezone - quest Battlezone not completed or rewarded'),
(26, 377, 5602, 0, 0, 47, 0, 28267, 66, 0, 0, 'Harrison Jones - quest Firing Squad completed or rewarded');

-- Only one Schnottz at a time: 47159 until Battlezone is completed, 47940 until Missed Me By Zhat Much! is completed, then 47972 until Firing Squad is completed
-- The writer appears in the hostel with Lockdown! (28193)
DELETE FROM `creature_template_addon` WHERE `entry` IN (47159, 47515, 47940, 47967, 47972);
INSERT INTO `creature_template_addon` (`entry`, `StandState`, `auras`) VALUES
(47159, 0, '87237'),
(47515, 7, ''),
(47940, 0, '83080'),
(47967, 0, '85813'),
(47972, 0, '81717');
DELETE FROM `spell_area` WHERE `spell` IN (89153, 89184, 89215, 89216) AND `area` IN (5602, 5700);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(89216, 5602, 0, 27990, 0, 0, 2, 3, 64, 9),
(89184, 5602, 0, 28187, 0, 0, 2, 3, 64, 9),
(89153, 5602, 28187, 28267, 0, 0, 2, 3, 66, 9),
(89215, 5602, 28193, 0, 0, 0, 2, 3, 74, 0),
(89215, 5700, 28193, 0, 0, 0, 2, 3, 74, 0);

-- Gossip options without type are never shown
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (12354, 12403) AND `OptionID`=0;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47159, 47385, 47743, 47744, 47746, 47940, 47957, 47972, 47986, 47987, 47988, 48162, 49467);
UPDATE `creature_template` SET `VehicleId`=1281 WHERE `entry`=47743;
UPDATE `creature_template` SET `VehicleId`=1282, `npcflag` = `npcflag` | 16777216 WHERE `entry`=47744;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (47743, 47744);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(47744, 46598, 1, 0);

-- Make Yourself Useful (27969): the uniform makes the laborers friendly, talking to the slackers gives the credit
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=88236;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(88236, 88225, 0, 'Repaired Trooper Uniform - Make Yourself Useful - Uniform 01'),
(88236, 88235, 0, 'Repaired Trooper Uniform - Force Reaction 1');

-- Battlezone (27990): cannon hits start no combat, the watchers would heal between two shots
UPDATE `creature_template` SET `RegenHealth`=0 WHERE `entry`=47385;

-- Fashionism (27941) needs ten uniforms from four Dead Troopers
UPDATE `creature` SET `spawntimesecs`=30 WHERE `id`=47219;

DELETE FROM `areatrigger_scripts` WHERE `entry`=6475;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6475, 'SmartTrigger');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=88891;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (12238, 12354, 12403) AND `SourceEntry`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=47744;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=47159 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=6475 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(13, 7, 88891, 0, 0, 31, 0, 3, 47385, 0, 0, 'Cannon hits Decrepit Watcher'),
(15, 12238, 0, 0, 0, 47, 0, 27969, 8, 0, 0, 'Slacking Laborer - gossip option needs Make Yourself Useful'),
(15, 12354, 0, 0, 0, 47, 0, 28187, 8, 0, 0, 'Commander Schnottz - gossip option needs Missed Me By Zhat Much!'),
(15, 12403, 0, 0, 0, 47, 0, 28267, 8, 0, 0, 'Commander Schnottz - gossip option needs Firing Squad'),
(18, 47744, 46598, 0, 0, 47, 0, 27990, 8, 0, 0, 'Siege Tank Gun - quest Battlezone taken'),
(22, 4, 47159, 0, 0, 47, 0, 27990, 8, 0, 0, 'Commander Schnottz - quest Battlezone taken'),
(22, 1, 6475, 2, 0, 47, 0, 28193, 8, 0, 0, 'Hostel - quest Lockdown! taken');

DELETE FROM `smart_scripts` WHERE `entryorguid`=47159 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4715900 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47746 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4774600 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47743 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47744 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47385 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47292 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47940 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47957 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=6475 AND `source_type`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47988 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47987 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47986 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47972 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4797200 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48162 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4816200 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49467 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47159, 0, 0, 1, 62, 0, 100, 0, 12213, 0, 0, 0, 0, 11, 88107, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Option 0 Selected - Cast \'Gobbles Initialize\''),
(47159, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Option 0 Selected - Close Gossip'),
(47159, 0, 2, 0, 19, 0, 100, 0, 27990, 0, 0, 0, 0, 80, 4715900, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Quest \'Battlezone\' Taken - Run Script'),
(47159, 0, 3, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4715900, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Hello - Run Script'),
(4715900, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Close Gossip'),
(4715900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Set Active On'),
(4715900, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89315, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Invoker Casts \'Fade to Black\''),
(4715900, 9, 3, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, -10691.5, 1112, 22.9, 1.2, 'Commander Schnottz - On Script - Teleport to the Siege Tank'),
(4715900, 9, 4, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 88870, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Invoker Casts \'Summon Siege Tank\''),
(4715900, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 88874, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Invoker Casts \'Summon Siege Tank Driver\''),
(4715900, 9, 6, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 48, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Set Active Off'),
(47746, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Driver - On Just Summoned - Say Line 0'),
(4774600, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Driver - On Script - Say Line 1'),
(4774600, 9, 1, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Driver - On Script - Say Line 2'),
(4774600, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Driver - On Script - Despawn'),
(47743, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Just Summoned - Set Reactstate Passive'),
(47743, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Just Summoned - Set Active On'),
(47743, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Just Summoned - Set Event Phase 1'),
(47743, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 136, 1, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Just Summoned - Set Run Speed'),
(47743, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 88871, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Just Summoned - Cast \'Summon Siege Tank Gun\''),
(47743, 0, 5, 0, 60, 1, 100, 0, 120000, 120000, 120000, 120000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Update - Despawn (Phase 1)'),
(47743, 0, 6, 7, 38, 0, 100, 0, 1, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Data Set 1 1 - Set Event Phase 2'),
(47743, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4774300, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Data Set 1 1 - Start Waypoint'),
(47743, 0, 8, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Data Set 1 2 - Add 1 to Counter 1'),
(47743, 0, 9, 10, 77, 0, 100, 0, 1, 7, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Counter 1 Set to 7 - Set Event Phase 3'),
(47743, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Counter 1 Set to 7 - Say Line 0'),
(47743, 0, 11, 0, 58, 4, 100, 0, 0, 4774300, 0, 0, 0, 45, 1, 3, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Path Finished - Set Data 1 3 on Siege Tank Gun (Phase 3)'),
(47743, 0, 12, 0, 38, 0, 100, 0, 1, 4, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz\'s Siege Tank - On Data Set 1 4 - Despawn'),
(47744, 0, 0, 1, 54, 0, 100, 512, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Just Summoned - Set Reactstate Passive'),
(47744, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 11, 46598, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Just Summoned - Cast \'Ride Vehicle Hardcoded\''),
(47744, 0, 2, 3, 27, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Passenger Boarded - Remove Npc Flag Spellclick'),
(47744, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 47743, 20, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Passenger Boarded - Set Data 1 1 on Siege Tank'),
(47744, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4774600, 0, 2, 0, 0, 0, 19, 47746, 40, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Passenger Boarded - Run Script on Siege Tank Driver'),
(47744, 0, 5, 6, 28, 0, 100, 512, 0, 0, 0, 0, 0, 45, 1, 4, 0, 0, 0, 0, 19, 47743, 20, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Passenger Removed - Set Data 1 4 on Siege Tank'),
(47744, 0, 6, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Passenger Removed - Despawn'),
(47744, 0, 7, 8, 38, 0, 100, 512, 1, 3, 0, 0, 0, 33, 47898, 0, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Kill Credit \'Blitzkrieg Schnottz Kill Credit\''),
(47744, 0, 8, 9, 61, 0, 100, 512, 0, 0, 0, 0, 0, 85, 89108, 2, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Passenger Casts \'Summon Explosion 01\''),
(47744, 0, 9, 10, 61, 0, 100, 512, 0, 0, 0, 0, 0, 85, 89109, 2, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Passenger Casts \'Summon Explosion 02\''),
(47744, 0, 10, 11, 61, 0, 100, 512, 0, 0, 0, 0, 0, 85, 89110, 2, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Passenger Casts \'Summon Explosion 03\''),
(47744, 0, 11, 12, 61, 0, 100, 512, 0, 0, 0, 0, 0, 85, 89111, 2, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Passenger Casts \'Summon Explosion 04\''),
(47744, 0, 12, 13, 61, 0, 100, 512, 0, 0, 0, 0, 0, 85, 89114, 2, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Passenger Casts \'Summon Explosion 06\''),
(47744, 0, 13, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 28, 46598, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Siege Tank Gun - On Data Set 1 3 - Remove Aura \'Ride Vehicle Hardcoded\''),
(47385, 0, 0, 0, 0, 0, 100, 0, 8000, 8000, 16000, 19000, 0, 11, 87753, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Watcher - In Combat - Cast \'Blazing Eruption\''),
(47385, 0, 1, 2, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 47778, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Watcher - On Just Died - Kill Credit \'Decrepit Watcher\''),
(47385, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Watcher - On Just Died - Set Data 1 2 on Siege Tank'),
(47292, 0, 0, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 14890, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Aggro - Cast \'Dismounting Blow\' (No Repeat)'),
(47292, 0, 1, 2, 62, 0, 100, 0, 12238, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Gossip Option 0 Selected - Close Gossip'),
(47292, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(47292, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Gossip Option 0 Selected - Say Line 0'),
(47292, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 47127, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Gossip Option 0 Selected - Kill Credit \'Belloc Brightblade\''),
(47292, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Slacking Laborer - On Gossip Option 0 Selected - Despawn'),
(47940, 0, 0, 1, 62, 0, 100, 0, 12354, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Option 0 Selected - Close Gossip'),
(47940, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89178, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Option 0 Selected - Invoker Casts \'Summon Commander Schnottz\''),
(47957, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Just Summoned - Set Active On'),
(47957, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Just Summoned - Say Line 0'),
(47957, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4795700, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Just Summoned - Start Waypoint'),
(47957, 0, 3, 0, 40, 0, 100, 0, 2, 4795700, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Waypoint 2 Reached - Say Line 1'),
(47957, 0, 4, 5, 58, 0, 100, 0, 3, 4795700, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Path Finished - Say Line 2'),
(47957, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89179, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Path Finished - Cast \'Kill Credit\''),
(47957, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Path Finished - Despawn'),
(6475, 2, 0, 1, 46, 0, 100, 0, 6475, 0, 0, 0, 0, 134, 89219, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Invoker Casts \'Summon Artist\''),
(6475, 2, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89220, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Invoker Casts \'Summon Socialite\''),
(6475, 2, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89222, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Invoker Casts \'Summon Gentleman\''),
(6475, 2, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89223, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Invoker Casts \'Summon Starlet\''),
(6475, 2, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 47970, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Kill Credit \'Schnottz Guests\''),
(47988, 0, 0, 0, 60, 0, 100, 1, 2000, 2000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Aspiring Starlet - On Update - Say Line 0'),
(47987, 0, 0, 0, 60, 0, 100, 1, 7000, 7000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Budding Artist - On Update - Say Line 0'),
(47986, 0, 0, 0, 60, 0, 100, 1, 12000, 12000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Refined Gentleman - On Update - Say Line 0'),
(47972, 0, 0, 0, 62, 0, 100, 0, 12403, 0, 0, 0, 0, 80, 4797200, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Gossip Option 0 Selected - Run Script'),
(4797200, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Close Gossip'),
(4797200, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Set Active On'),
(4797200, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 89315, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Invoker Casts \'Fade to Black\''),
(4797200, 9, 3, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, -10517, 985, 44, 3.6, 'Commander Schnottz - On Script - Teleport to the Firing Squad'),
(4797200, 9, 4, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 94671, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Invoker Casts \'Kill Credit\''),
(4797200, 9, 5, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 80, 4816200, 0, 2, 0, 0, 0, 10, 399820, 48162, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Run Script on Harrison Jones'),
(4797200, 9, 6, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 48, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Script - Set Active Off'),
(48162, 0, 0, 0, 19, 0, 100, 0, 28269, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Quest \'Meet Me In Vir\'sar\' Taken - Say Line 1'),
(4816200, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 49467, 3, 12000, 0, 0, 0, 8, 0, 0, 0, -10528, 992, 43.864, 5.7, 'Harrison Jones - On Script - Summon \'Commander Schnottz\''),
(4816200, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 49467, 40, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Commander Schnottz Says Line 0'),
(4816200, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Script - Say Line 0'),
(49467, 0, 0, 1, 60, 0, 100, 1, 5000, 5000, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Commander Schnottz - On Update - Set Run On'),
(49467, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -10600, 1010, 30, 0, 'Commander Schnottz - On Update - Move To Position');

DELETE FROM `creature_text` WHERE `CreatureID` IN (47743, 47746, 47957, 47986, 47987, 47988, 48162, 49467);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47746, 0, 0, 'Come, $n! Into zhe siege tank! NOW!', 14, 0, 100, 0, 0, 0, 48015, 0, 'Siege Tank Driver - Battlezone'),
(47746, 1, 0, 'You vorry about zhe killink!', 14, 0, 100, 0, 0, 0, 48042, 0, 'Siege Tank Driver - Battlezone'),
(47746, 2, 0, 'I vill vorry about zhe drivink!', 14, 0, 100, 0, 0, 0, 48045, 0, 'Siege Tank Driver - Battlezone'),
(47743, 0, 0, 'Zhat\'s it!$b$bZhe scrubs vill clean up zhe rest$b$bBack to zhe base ve go!', 14, 0, 100, 0, 0, 0, 48125, 0, 'Schnottz\'s Siege Tank - Battlezone'),
(47957, 0, 0, 'Follow me! Zhere is much to be done!', 12, 0, 100, 0, 0, 0, 48156, 0, 'Commander Schnottz - Missed Me By Zhat Much!'),
(47957, 1, 0, 'I am goink find out who is behind zhis treachery, and you are goink to help me!', 12, 0, 100, 0, 0, 0, 48159, 0, 'Commander Schnottz - Missed Me By Zhat Much!'),
(47957, 2, 0, 'Soon, zhey shall learn... and vhen zhey do, zhey vill tremble!', 12, 0, 100, 0, 0, 0, 48162, 0, 'Commander Schnottz - Missed Me By Zhat Much!'),
(47986, 0, 0, 'I was blinded by all of the excitement.$b$bI should have seen this coming from a mile away...', 12, 0, 100, 0, 0, 0, 48165, 0, 'Refined Gentleman - Lockdown!'),
(47987, 0, 0, 'How did I ever get myself into this?!', 12, 0, 100, 0, 0, 0, 48164, 0, 'Budding Artist - Lockdown!'),
(47988, 0, 0, 'Oh... I wish I\'d never come to this place!', 12, 0, 100, 0, 0, 0, 48163, 0, 'Aspiring Starlet - Lockdown!'),
(48162, 0, 0, 'Beat it, Schnottz!', 14, 0, 100, 0, 0, 0, 49510, 0, 'Harrison Jones - Firing Squad'),
(48162, 1, 0, 'See ya around, kid.', 12, 0, 100, 0, 0, 0, 48281, 0, 'Harrison Jones - Meet Me In Vir\'sar'),
(49467, 0, 0, 'You haven\'t seen zhe last of me, $p!', 14, 0, 100, 0, 0, 0, 49503, 0, 'Commander Schnottz - Firing Squad');

DELETE FROM `waypoints` WHERE `entry` IN (4774300, 4795700);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4774300, 1, -10640, 1155, 23.4, 'Schnottz\'s Siege Tank'),
(4774300, 2, -10625, 1200, 25.9, 'Schnottz\'s Siege Tank'),
(4774300, 3, -10610, 1250, 30.2, 'Schnottz\'s Siege Tank'),
(4774300, 4, -10550, 1265, 41.2, 'Schnottz\'s Siege Tank'),
(4774300, 5, -10510, 1235, 50.2, 'Schnottz\'s Siege Tank'),
(4774300, 6, -10500, 1195, 46.2, 'Schnottz\'s Siege Tank'),
(4774300, 7, -10440, 1185, 59.3, 'Schnottz\'s Siege Tank'),
(4774300, 8, -10370, 1170, 84.2, 'Schnottz\'s Siege Tank'),
(4774300, 9, -10310, 1160, 99.4, 'Schnottz\'s Siege Tank'),
(4774300, 10, -10345, 1110, 85.3, 'Schnottz\'s Siege Tank'),
(4774300, 11, -10345, 1050, 71.2, 'Schnottz\'s Siege Tank'),
(4774300, 12, -10375, 960, 61.6, 'Schnottz\'s Siege Tank'),
(4774300, 13, -10395, 905, 48.1, 'Schnottz\'s Siege Tank'),
(4774300, 14, -10450, 915, 43.3, 'Schnottz\'s Siege Tank'),
(4774300, 15, -10500, 915, 42.8, 'Schnottz\'s Siege Tank'),
(4774300, 16, -10580, 895, 41.5, 'Schnottz\'s Siege Tank'),
(4774300, 17, -10651, 870, 24.9, 'Schnottz\'s Siege Tank'),
(4795700, 1, -10650, 945, 25, 'Commander Schnottz'),
(4795700, 2, -10640, 1000, 26, 'Commander Schnottz'),
(4795700, 3, -10641, 1044, 26, 'Commander Schnottz');
