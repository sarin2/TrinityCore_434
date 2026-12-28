-- Quest objectives that nobody could see: the reclaimed Shrine of Goldrinn (25297), Needlerock Chasm (26836) and Za'brox at the Twilight Citadel (27608, 27609)
-- Mount Hyjal, Shrine of Goldrinn: the area stayed in the phase of Lycanthoth's vandals for ever. The ingredients of quest 25297 and the people of the reclaimed shrine were never visible.
-- The phase now ends with the reward of Lycanthoth the Corruptor (25272 Horde, 25273 Alliance). The row of spell_area only knew the quest of the Horde and gave the same phase.
DELETE FROM `spell_area` WHERE `spell` = 74091 AND `area` = 4979;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 4979;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 195, 4979, 0, 0, 47, 0, 25272, 64, 0, 1, 'Shrine of Goldrinn - Phase 195 until Lycanthoth the Corruptor is rewarded (Horde)'),
(26, 195, 4979, 0, 0, 47, 0, 25273, 64, 0, 1, 'Shrine of Goldrinn - Phase 195 until Lycanthoth the Corruptor is rewarded (Alliance)');

-- The quests of the shrine follow The Shrine Reclaimed (25279 / 25280) and Cleaning House (25277 / 25278).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (25297, 25300);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(19, 0, 25297, 0, 0, 8, 0, 25279, 0, 0, 0, 'From the Mouth of Madness - The Shrine Reclaimed rewarded (Horde)'),
(19, 0, 25297, 0, 1, 8, 0, 25280, 0, 0, 0, 'From the Mouth of Madness - The Shrine Reclaimed rewarded (Alliance)'),
(19, 0, 25300, 0, 0, 8, 0, 25279, 0, 0, 0, 'The Eye of Twilight - The Shrine Reclaimed rewarded (Horde)'),
(19, 0, 25300, 0, 1, 8, 0, 25280, 0, 0, 0, 'The Eye of Twilight - The Shrine Reclaimed rewarded (Alliance)');
UPDATE `quest_template_addon` SET `PrevQuestID` = 25277 WHERE `ID` IN (25354, 25355);
UPDATE `quest_template_addon` SET `PrevQuestID` = 25278 WHERE `ID` IN (25352, 25353);

-- Twilight Highlands, Twilight Citadel: Za'brox (46017) stands on the ground of the citadel, where phase 283 did not exist. He was visible from the Twilight Gate only.
DELETE FROM `phase_area` WHERE `AreaId` = 5473 AND `PhaseId` = 283;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5473, 283, 'Twilight Highlands - Twilight Citadel - Phase 283 before the attack');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceGroup` = 283 AND `SourceEntry` = 5473;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`)
SELECT * FROM (SELECT `SourceTypeOrReferenceId`, `SourceGroup`, 5473 AS `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`
FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceGroup` = 283 AND `SourceEntry` = 5472) AS `gate`;

-- Deepholm, Needlerock Chasm: phase 251 with the earthen, Flint, Stonefather Oremantle and Bouldergut did not exist, quest 26836 could not be done.
DELETE FROM `phase_area` WHERE `AreaId` = 5350;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5350, 251, 'Deepholm - Needlerock Chasm - Phase 251 during Rescue the Stonefather... and Flint');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 5350;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 251, 5350, 0, 0, 47, 0, 26836, 10, 0, 0, 'Needlerock Chasm - Phase 251 while Rescue the Stonefather... and Flint is in the log');

-- Flint Oremantle fights the chieftain Bouldergut for his father. Flint cannot win alone and does not fall, the player decides the fight. Afterwards father and son talk, their lines were in the database without a script.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (44151, 44152);
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND `entryorguid` IN (44151, 44152)) OR (`source_type` = 9 AND `entryorguid` = 4415200);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44151, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 42, 0, 35, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bouldergut - On Reset - Set Invincibility at 35% of the health'),
(44151, 0, 1, 0, 32, 0, 100, 0, 1, 100000000, 1000, 1000, 0, 42, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bouldergut - On Damage by a Player - Remove Invincibility'),
(44151, 0, 2, 3, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 44152, 60, 0, 0, 0, 0, 0, 'Bouldergut - On Death - Set Data 1 1 at Flint Oremantle'),
(44151, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 44151, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Bouldergut - On Death - Quest Credit, also if Flint Oremantle dealt most of the damage'),
(44152, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 42, 0, 15, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Reset - Set Invincibility at 15% of the health'),
(44152, 0, 1, 0, 10, 0, 100, 0, 1, 60, 5000, 5000, 1, 49, 0, 0, 0, 0, 0, 0, 19, 44151, 30, 0, 0, 0, 0, 0, 'Flint Oremantle - On Player in Sight, Bouldergut alive - Attack Bouldergut'),
(44152, 0, 2, 0, 26, 0, 100, 0, 1, 40, 60000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Player in Sight during the Fight - Say Line 0'),
(44152, 0, 3, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4415200, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Data Set 1 1 - Run Script'),
(4415200, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Say Line 1'),
(4415200, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1748.2, 1809.2, 357.28, 1.6, 'Flint Oremantle - On Script - Move to his Father'),
(4415200, 9, 2, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 44153, 40, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Stonefather Oremantle Says Line 0'),
(4415200, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 44153, 40, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Stonefather Oremantle Says Line 1'),
(4415200, 9, 4, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Say Line 2'),
(4415200, 9, 5, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 44153, 40, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Stonefather Oremantle Says Line 3'),
(4415200, 9, 6, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Say Line 3'),
(4415200, 9, 7, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 44153, 40, 0, 0, 0, 0, 0, 'Flint Oremantle - On Script - Stonefather Oremantle Says Line 2'),
(4415200, 9, 8, 0, 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1747.15, 1800.82, 357.276, 2.93215, 'Flint Oremantle - On Script - Move to his Place');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` IN (44151, 44152) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(22, 2, 44151, 0, 0, 32, 0, 16, 0, 0, 0, 'Bouldergut - Remove Invincibility only if a player deals the damage'),
(22, 2, 44152, 0, 0, 29, 1, 44151, 30, 0, 0, 'Flint Oremantle - Attack Bouldergut only if Bouldergut is alive'),
(22, 3, 44152, 0, 0, 29, 1, 44151, 30, 0, 0, 'Flint Oremantle - Say Line 0 only if Bouldergut is alive'),
(22, 3, 44152, 0, 0, 47, 0, 26836, 8, 0, 0, 'Flint Oremantle - Say Line 0 only to a player with Rescue the Stonefather... and Flint');
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `id` = 44151 AND `guid` = 353891;
