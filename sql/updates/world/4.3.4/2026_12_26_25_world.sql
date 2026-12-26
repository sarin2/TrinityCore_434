-- Quest objectives of Thousand Needles (achievement 4938), Feralas (4932 / 4979), Un'Goro Crater (4939) and Felwood (4931) that nobody could finish
-- Creature guids 472250-472399, gameobject guids 471820-471879. The repairs were played in a simulator without forcing the credit; quest items from corpses could not be looted there, and nothing was seen in a real client yet

-- ################ Thousand Needles, achievement 4938 ################
-- Item spells that need a spell focus object: the objects exist as templates (server only, never sent to a client) but stood nowhere, so every use of the item was refused.
-- 25798 and 25799 (oil drilling rig, spell 77390): focus 203233 at the two oil pools of the quest map points. 25762 (brand, spell 77327): focus 203223 at the Ancient Brazier. 25524 and 25526 (crowbar, spell 75689): focus 202995 at the sunken outhouse
DELETE FROM `gameobject` WHERE `guid` IN (471820, 471821, 471822, 471823);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471820, 203233, 1, 0, 0, 1, 0, 1, 169, 0, -1, -5424, -4396, 91.3, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471821, 203233, 1, 0, 0, 1, 0, 1, 169, 0, -1, -5322, -4284, 89.24, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471822, 203223, 1, 0, 0, 1, 0, 1, 169, 0, -1, -4889.7, -2281.9, -70.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471823, 202995, 1, 0, 0, 1, 0, 1, 169, 0, -1, -6168.55, -3932.71, -69, 0, 0, 0, 0, 1, 120, 255, 1, '', 0);

-- 25798 and 25799 (Defend the Drill): the rig had no script. The centaurs come in waves every 30 seconds, after two minutes the oil is up; a destroyed rig can be set up again (the item is reusable)
-- ESTIMATE: places of the centaurs 13 to 14 yards beside the rig on the low side of both pools (the other side rises by 6 to 10 yards, they would stand in the ground there), fourth wave, three times 1500 health (the centaurs of this server hit harder than the 2200 health of the original rig stand for two minutes)
UPDATE `creature_template` SET `HealthModifier`=3 WHERE `entry`=41299;
DELETE FROM `creature_text` WHERE `CreatureID`=41299 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41299, 0, 0, 'The Splithoof Heights centaur have destroyed the oil drilling rig!', 41, 0, 100, 0, 0, 0, 0, 41213, 0, 'Oil Drilling Rig');
DELETE FROM `creature_text` WHERE `CreatureID`=41306 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41306, 0, 0, 'To arms, brothers and sisters! They are destroying the land!', 14, 0, 100, 0, 0, 0, 0, 45417, 0, 'Galak Wrangler');
DELETE FROM `creature_text` WHERE `CreatureID`=41305 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41305, 0, 0, 'There Will Be Blood!', 14, 0, 100, 0, 0, 0, 0, 45419, 0, 'Galak Stormer');
DELETE FROM `creature_text` WHERE `CreatureID`=41302 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41302, 0, 0, 'You''re polluting our new home!', 14, 0, 100, 0, 0, 0, 0, 45416, 0, 'Galak Mauler');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=41299;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41299 AND `source_type`=0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41299, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Just summoned - does not fight'),
(41299, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4129900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Just summoned - start the waves'),
(41299, 0, 2, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Oil Drilling Rig - On death - announcement');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4129900 AND `source_type`=9 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4129900, 9, 0, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 12, 41306, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 12, 8, 1, 0, 'Oil Drilling Rig - Wave 1: Galak Wrangler attacks the rig'),
(4129900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 41306, 40, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Wave 1: Galak Wrangler yells'),
(4129900, 9, 2, 0, 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 12, 41305, 4, 60000, 1, 0, 0, 1, 0, 0, 0, -10, 9, 1, 0, 'Oil Drilling Rig - Wave 2: Galak Stormer attacks the rig'),
(4129900, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41305, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 7, 12, 1, 0, 'Oil Drilling Rig - Wave 2: Galak Stormer attacks the rig'),
(4129900, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 41305, 40, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Wave 2: Galak Stormer yells'),
(4129900, 9, 5, 0, 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 12, 41302, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 0, 14, 1, 0, 'Oil Drilling Rig - Wave 3: Galak Mauler attacks the rig'),
(4129900, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41306, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 12, 5, 1, 0, 'Oil Drilling Rig - Wave 3: Galak Wrangler attacks the rig'),
(4129900, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 41302, 40, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Wave 3: Galak Mauler yells'),
(4129900, 9, 8, 0, 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 12, 41305, 4, 60000, 1, 0, 0, 1, 0, 0, 0, -10, 9, 1, 0, 'Oil Drilling Rig - Wave 4: Galak Stormer attacks the rig'),
(4129900, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41306, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 12, 8, 1, 0, 'Oil Drilling Rig - Wave 4: Galak Wrangler attacks the rig'),
(4129900, 9, 10, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 15, 25798, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Two minutes are over - quest 25798'),
(4129900, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25799, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Oil Drilling Rig - Two minutes are over - quest 25799');

-- 25762 (The Ancient Brazier): the relit brazier handed out the Sacred Flame at once. Quest text: "Aquarian is sure to come". He appears now, speaks and carries the flame (loot of 41236)
DELETE FROM `event_scripts` WHERE `id`=24689;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(24689, 1, 8, 41242, 0, 0, 0, 0, 0, 0),
(24689, 3, 10, 41236, 300000, 0, -4895, -2281.9, -71, 0);
DELETE FROM `creature_text` WHERE `CreatureID`=41236 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41236, 0, 0, 'I know who you are, $n! I''ll not surrender the Sacred Flame to a filthy meatbag such as yourself!', 14, 0, 100, 0, 0, 0, 0, 41191, 0, 'Aquarian');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=41236;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41236 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41236, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Aquarian - Just summoned - remember the player'),
(41236, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Aquarian - Just summoned - yell'),
(41236, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 4000, 4000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aquarian - Just summoned - attack in 4 seconds'),
(41236, 0, 3, 4, 59, 0, 100, 0, 1, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aquarian - After the speech - can be attacked'),
(41236, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Aquarian - After the speech - attack');

-- Darkcloud Pinnacle (companions 45277 and 45278): 'The Writ of History', 'The Drums of War' and 'The Chief of Chiefs' of both factions were in one group of which a player gets only one quest,
-- so two of them were lost for everybody. The next quest in the quest data of the client says that all three lead to 'The Captive Bride' (27357, Horde 27358); the Horde quests pointed to those of the Alliance
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27320, `NextQuestID`=27357 WHERE `ID` IN (27320, 27325, 27327);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27321, `NextQuestID`=27358 WHERE `ID` IN (27321, 27326, 27328);
UPDATE `quest_template_addon` SET `NextQuestID`=27327 WHERE `ID`=27323;
UPDATE `quest_template_addon` SET `NextQuestID`=27328 WHERE `ID`=27324;
UPDATE `quest_template_addon` SET `NextQuestID`=27319 WHERE `ID`=27315;
UPDATE `quest_template_addon` SET `NextQuestID`=27324 WHERE `ID`=27319;
UPDATE `quest_template_addon` SET `NextQuestID`=27330 WHERE `ID`=27358;

-- ################ Feralas, achievements 4932 (Alliance) and 4979 (Horde) ################
-- 25368 (Verinias the Twisted): the dead tree had no focus object (spell 74804, focus 1652) and the event of the spell had no script. 25340 and 25654 (Dark Heart): the horn (spell 11840, focus 343) needs the focus object 144569 at the place where event 3973 summons Edana Hatetalon
DELETE FROM `gameobject` WHERE `guid` IN (471824, 471825);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471824, 202873, 1, 0, 0, 1, 0, 1, 169, 0, -1, -4956, 972, 156.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471825, 144569, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2764.68, 2623.21, 70.42, 0, 0, 0, 0, 1, 120, 255, 1, '', 0);
DELETE FROM `event_scripts` WHERE `id`=24189;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(24189, 1, 10, 40136, 300000, 0, -4945, 972, 155.6, 3.14);

-- 25403 and 25344 (Ogre Abduction): the Modified Soulstone (spell 74415) had no effect on the Gordok Ogre-Mages
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=11443;
DELETE FROM `smart_scripts` WHERE `entryorguid`=11443 AND `source_type`=0 AND `id` IN (4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11443, 0, 4, 5, 8, 0, 100, 1, 74415, 0, 0, 0, 0, 33, 39845, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Gordok Ogre-Mage - On spell Capture Gordok Soul - quest credit'),
(11443, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gordok Ogre-Mage - On spell Capture Gordok Soul - is captured');
-- 25409, 25410 and 25469 (Forces of Nature): the whistles of Tesina and Jesana (spells 74674, 74756, 80995) called nobody. The creature now follows the call and leaves for Feathermoon Stronghold
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=5300;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5300 AND `source_type`=0 AND `id` IN (3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5300, 0, 3, 4, 8, 0, 100, 1, 74674, 0, 0, 0, 0, 33, 40072, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Hippogryph - On whistle - quest credit'),
(5300, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Hippogryph - On whistle - stops fighting'),
(5300, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 2500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Hippogryph - On whistle - leaves for Feathermoon Stronghold');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=5304;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5304 AND `source_type`=0 AND `id` IN (1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5304, 0, 1, 2, 8, 0, 100, 1, 74674, 0, 0, 0, 0, 33, 40072, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Stagwing - On whistle - quest credit'),
(5304, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Stagwing - On whistle - stops fighting'),
(5304, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 2500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frayfeather Stagwing - On whistle - leaves for Feathermoon Stronghold');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=7584;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7584 AND `source_type`=0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(7584, 0, 2, 3, 8, 0, 100, 1, 74756, 0, 0, 0, 0, 33, 40090, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wandering Forest Walker - On whistle - quest credit'),
(7584, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wandering Forest Walker - On whistle - stops fighting'),
(7584, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 2500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wandering Forest Walker - On whistle - leaves for Feathermoon Stronghold');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=40026;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40026 AND `source_type`=0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(40026, 0, 2, 3, 8, 0, 100, 1, 80995, 0, 0, 0, 0, 33, 43347, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mountain Giant - On whistle - quest credit'),
(40026, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountain Giant - On whistle - stops fighting'),
(40026, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 2500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountain Giant - On whistle - leaves for Feathermoon Stronghold');
-- 25465: Zorbin's Ultra-Shrinker (spell 23359) shrinks four of the five giants, the Shore Strider lacked the row of the others
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=5359;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5359 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5359, 0, 2, 0, 8, 0, 100, 512, 23359, 0, 0, 0, 0, 36, 14603, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shore Strider - On Spellhit ''Transmogrify!'' - Update Template To ''Zapped Shore Strider''');

-- 25476 (Rescue OOX-22/FE!): the robot had no script. It walks from the gorilla caves up to the main road and is ambushed three times
-- ESTIMATE: the route and the places of the ambushes come from the old script of the same escort (heights checked with the floor of this client), last point shortly after the third ambush
-- ESTIMATE: 2.5 instead of 1.2 times the basic health: the three Lurking Feral Scars (level 46) destroyed the robot (level 37) in 15 seconds, too fast for a player of the level of the quest
UPDATE `creature_template` SET `HealthModifier`=2.5 WHERE `entry`=7807;
DELETE FROM `waypoints` WHERE `entry`=7807;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(7807, 1, -4943.74, 1715.74, 63, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 2, -4944.93, 1706.66, 63.16, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 3, -4942.82, 1690.22, 64.25, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 4, -4946.47, 1669.62, 63.69, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 5, -4955.93, 1651.88, 63.0, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 6, -4967.58, 1643.86, 64.29, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 7, -4978.12, 1607.9, 64.3, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 8, -4975.38, 1596.16, 64.69, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 9, -4972.82, 1581.89, 61.75, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 10, -4958.65, 1581.05, 61.81, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 11, -4936.72, 1594.89, 65.96, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 12, -4885.69, 1598.1, 67.46, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 13, -4874.2, 1601.73, 68.54, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 14, -4816.64, 1594.47, 78.2, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 15, -4802.2, 1571.92, 85.3, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 16, -4746.4, 1576.11, 85.19, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 17, -4739.72, 1707.16, 94.04, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 18, -4674.03, 1840.44, 89.17, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 19, -4667.94, 1864.11, 85.17, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 20, -4668.08, 1886.39, 81.14, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 21, -4679.43, 1932.32, 73.76, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 22, -4674.17, 1946.66, 70.82, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 23, -4643.94, 1967.45, 65.27, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 24, -4595.78, 2010.75, 52.14, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 25, -4562.65, 2029.28, 45.41, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 26, -4538.56, 2032.65, 45.28, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 27, -4531.96, 2034.15, 48.34, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 28, -4507.75, 2039.32, 51.57, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 29, -4482.74, 2045.67, 48.15, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 30, -4460.87, 2051.54, 45.55, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 31, -4449.97, 2060.03, 45.51, NULL, 0, 0, 0, 'OOX-22/FE'),
(7807, 32, -4448.99, 2079.05, 44.64, NULL, 0, 0, 0, 'OOX-22/FE');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=7807;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7807 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(7807, 0, 0, 1, 19, 0, 100, 0, 25476, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On quest accept - start text'),
(7807, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On quest accept - can be attacked'),
(7807, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 113, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On quest accept - on the side of the players'),
(7807, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On quest accept - no second start'),
(7807, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 0, 7807, 0, 25476, 0, 1, 7, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On quest accept - start the escort (defends itself), quest credit at the end'),
(7807, 0, 5, 0, 4, 0, 50, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - On aggro - text'),
(7807, 0, 6, 7, 40, 0, 100, 0, 12, 7807, 0, 0, 0, 54, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 12 - stop'),
(7807, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 12 - ambush warning'),
(7807, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7848, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 44.68, -4.19, 6.46, 0, 'Homing Robot OOX-22/FE - Waypoint 12 - ambusher'),
(7807, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7848, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 48.08, -29.52, 11.25, 0, 'Homing Robot OOX-22/FE - Waypoint 12 - ambusher'),
(7807, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7848, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 43.8, -28.15, 9.57, 0, 'Homing Robot OOX-22/FE - Waypoint 12 - ambusher'),
(7807, 0, 11, 12, 40, 0, 100, 0, 22, 7807, 0, 0, 0, 54, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 22 - stop'),
(7807, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 22 - ambush warning'),
(7807, 0, 13, 14, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5260, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 78.36, 59.33, -17.24, 0, 'Homing Robot OOX-22/FE - Waypoint 22 - ambusher'),
(7807, 0, 14, 15, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5260, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 76.64, 61.65, -17.62, 0, 'Homing Robot OOX-22/FE - Waypoint 22 - ambusher'),
(7807, 0, 15, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5260, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 74.8, 63.93, -17.55, 0, 'Homing Robot OOX-22/FE - Waypoint 22 - ambusher'),
(7807, 0, 16, 17, 40, 0, 100, 0, 31, 7807, 0, 0, 0, 54, 10000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - stop'),
(7807, 0, 17, 18, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - ambush warning'),
(7807, 0, 18, 19, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5255, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 24.83, 15.84, 2.76, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - ambusher'),
(7807, 0, 19, 20, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5253, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 23.29, 17.95, 2.56, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - ambusher'),
(7807, 0, 20, 21, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5254, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 21.64, 20.21, 2.42, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - ambusher'),
(7807, 0, 21, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 5258, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 19.93, 15.51, 1.82, 0, 'Homing Robot OOX-22/FE - Waypoint 31 - ambusher'),
(7807, 0, 22, 23, 58, 0, 100, 0, 0, 7807, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - End of the way - text'),
(7807, 0, 23, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Homing Robot OOX-22/FE - End of the way - flies away');
-- The three rescues of the OOX robots were 'only one of them' (exclusive group 648): whoever helped the robot of Tanaris could not take this quest any more
UPDATE `quest_template_addon` SET `ExclusiveGroup`=0 WHERE `ID`=25476 AND `ExclusiveGroup`=648;

-- 25437 (Ysondre's Call, Alliance): asked for 25349 (Twisted Sisters), a quest of the Horde camp. The Alliance has 25436 (Spiteful Sisters, the same task from Adella, who gives 25437 too)
UPDATE `quest_template_addon` SET `PrevQuestID`=25436 WHERE `ID`=25437 AND `PrevQuestID`=25349;
-- 25379 (Taerar's Fall): Ysondre stood only at Dreamer's Rest. The quests 25378 and 25437 send the player to the Emerald Summit and the quest area of 25379 is there. She stands on the summit now until the farewell
-- (25383 Horde, 25438 Alliance) is handed in, and at Dreamer's Rest afterwards, never at both places for the same player (invisibility 49414, detection 49416). STAND-IN: she only talks and does not fight, Taerar is weak enough for one player
-- ESTIMATE: both places on the summit (inside the quest area, floor heights checked)
DELETE FROM `creature` WHERE `guid` IN (472250);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472250, 39407, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -4315, -220, 125.2, 3.2, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `creature_addon` WHERE `guid` IN (472250, 370293);
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `cyclicSplinePathId`, `mount`, `StandState`, `AnimTier`, `VisFlags`, `SheathState`, `PvPFlags`, `emote`, `aiAnimKit`, `movementAnimKit`, `meleeAnimKit`, `visibilityDistanceType`, `auras`) VALUES
(472250, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, '49414'),
(370293, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, '49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area` IN (5023, 5024);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 5023, 0, 25383, 0, 946, 2, 3, 64, 11),
(49416, 5023, 0, 25438, 0, 2098253, 2, 3, 64, 11),
(49416, 5024, 25383, 0, 0, 946, 2, 3, 64, 11),
(49416, 5024, 25438, 0, 0, 2098253, 2, 3, 64, 11);
DELETE FROM `creature_text` WHERE `CreatureID`=39407 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39407, 0, 0, 'Come forth, Taerar! I stand before you!', 14, 0, 100, 0, 0, 0, 0, 39956, 0, 'Ysondre'),
(39407, 1, 0, 'I''ve returned only to end this, Taerar. This land will finally have peace.', 14, 0, 100, 0, 0, 0, 0, 39959, 0, 'Ysondre');
DELETE FROM `creature_text` WHERE `CreatureID`=39853 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39853, 0, 0, 'I knew you''d return, Ysondre...It was only a matter of time...', 14, 0, 100, 0, 0, 0, 0, 39957, 0, 'Taerar'),
(39853, 1, 0, 'Peace? PEACE?', 14, 0, 100, 0, 0, 0, 0, 39958, 0, 'Taerar'),
(39853, 2, 0, 'My essence...will...persist...', 14, 0, 100, 0, 0, 0, 0, 39963, 0, 'Taerar');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=39407;
DELETE FROM `smart_scripts` WHERE `entryorguid`=39407 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39407, 0, 0, 0, 19, 0, 100, 0, 25379, 0, 0, 0, 0, 80, 3940700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ysondre - On quest accept - call Taerar');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3940700 AND `source_type`=9 AND `id` IN (0, 1, 2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3940700, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ysondre - calls Taerar'),
(3940700, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 12, 39853, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -4333, -226, 125.3, 0.3, 'Ysondre - Taerar comes'),
(3940700, 9, 2, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 39853, 60, 0, 0, 0, 0, 0, 'Ysondre - Taerar talks'),
(3940700, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ysondre - answers'),
(3940700, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 84, 1, 0, 0, 0, 0, 0, 19, 39853, 60, 0, 0, 0, 0, 0, 'Ysondre - Taerar talks'),
(3940700, 9, 5, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 39853, 60, 0, 0, 0, 0, 0, 'Ysondre - Taerar may fight');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=39853;
DELETE FROM `smart_scripts` WHERE `entryorguid`=39853 AND `source_type`=0 AND `id` IN (2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39853, 0, 2, 3, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Taerar - After the talk - can be attacked'),
(39853, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Taerar - After the talk - attacks the nearest player'),
(39853, 0, 4, 5, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Taerar - On death - last words'),
(39853, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25379, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Taerar - On death - quest Taerar''s Fall');

-- ################ Un'Goro Crater, achievement 4939 ################
-- 24687 (Bouquets of Death): a pack of juveniles cannot be attacked and did nothing. When a player comes near, the pack now breaks up into five Juvenile Bloodpetals that attack; when all five are dead, the pack counts
-- (the summon spell 71358 of the client also calls 5). STAND-IN: direct summons instead of the spells; ESTIMATE: reach 8 yards, two minutes time
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38214;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38214 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38214, 0, 0, 1, 10, 0, 100, 1, 1, 8, 1000, 1000, 1, 67, 1, 120000, 120000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - two minutes time'),
(38214, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38213, 4, 20000, 0, 0, 0, 1, 0, 0, 0, 2, 0, 0.3, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - juvenile 1'),
(38214, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38213, 4, 20000, 0, 0, 0, 1, 0, 0, 0, -2, 1, 0.3, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - juvenile 2'),
(38214, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38213, 4, 20000, 0, 0, 0, 1, 0, 0, 0, 0, 2.5, 0.3, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - juvenile 3'),
(38214, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38213, 4, 20000, 0, 0, 0, 1, 0, 0, 0, 1.5, -2, 0.3, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - juvenile 4'),
(38214, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38213, 4, 20000, 0, 0, 0, 1, 0, 0, 0, -1.5, -2, 0.3, 0, 'Pack of Juvenile Bloodpetals - Player within 8 yards - juvenile 5'),
(38214, 0, 6, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Pack of Juvenile Bloodpetals - A juvenile died - count'),
(38214, 0, 7, 8, 77, 0, 100, 0, 1, 5, 0, 0, 0, 33, 38214, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Pack of Juvenile Bloodpetals - All juveniles dead - quest credit'),
(38214, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Pack of Juvenile Bloodpetals - All juveniles dead - the pack is gone'),
(38214, 0, 9, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Pack of Juvenile Bloodpetals - Time is over - come again later');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38213;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38213 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38213, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 20, 0, 0, 0, 0, 0, 0, 'Juvenile Bloodpetal - Just summoned - attack the nearest player'),
(38213, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Juvenile Bloodpetal - On death - tell the pack');

-- 24697 (How to Make Meat Fresh Again): the pit bunnies (aura 71989) kill every second what is in the pit with spell 71771, but no targets were named and nobody gave the credit (spell 71991, players within 20 yards)
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38354;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38354 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38354, 0, 0, 0, 5, 0, 100, 0, 1000, 1000, 0, 0, 0, 11, 71991, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Un''Goro Pit Bunny - A dinosaur died in the pit - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=71771 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=71991 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 71771, 0, 0, 31, 0, 3, 6498, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Devilsaur'),
(13, 1, 71771, 0, 1, 31, 0, 3, 6499, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Ironhide Devilsaur'),
(13, 1, 71771, 0, 2, 31, 0, 3, 6500, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Tyrant Devilsaur'),
(13, 1, 71771, 0, 3, 31, 0, 3, 6501, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Stegodon'),
(13, 1, 71771, 0, 4, 31, 0, 3, 6502, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Plated Stegodon'),
(13, 1, 71771, 0, 5, 31, 0, 3, 6503, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Spiked Stegodon'),
(13, 1, 71771, 0, 6, 31, 0, 3, 6504, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Thunderstomp Stegodon'),
(13, 1, 71771, 0, 7, 31, 0, 3, 6505, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Ravasaur'),
(13, 1, 71771, 0, 8, 31, 0, 3, 6506, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Ravasaur Runner'),
(13, 1, 71771, 0, 9, 31, 0, 3, 6507, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Ravasaur Hunter'),
(13, 1, 71771, 0, 10, 31, 0, 3, 6508, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Venomhide Ravasaur'),
(13, 1, 71771, 0, 11, 31, 0, 3, 9162, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Young Diemetradon'),
(13, 1, 71771, 0, 12, 31, 0, 3, 9163, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Diemetradon'),
(13, 1, 71771, 0, 13, 31, 0, 3, 9164, 0, 0, 0, 0, '', 'Un''Goro Pit - kills Elder Diemetradon'),
(13, 1, 71991, 0, 0, 32, 0, 16, 0, 0, 0, 0, 0, '', 'Un''Goro Pit - quest credit for players');

-- 24703 (An Important Lesson): the gossip story of Maximillian ended without completing the quest
-- 24704 to 24707: Maximillian now comes along (spell 71458 / 71710 summon him as a companion), also again by the two gossip options that did nothing
-- 24706 (The Spirits of Golakka Hot Springs): nobody gave the credit 38253. The companion prays to a Steaming Fury near him, the spirit hears him and leaves
-- 24707 (The Ballad of Maximillian): the credit creature 38708 stood nowhere. STAND-IN: originally a ride with Maximillian's armour as missiles; here he goes along and the Devilsaur Queen of the crater (38346, at the quest map point) counts
-- The gossip options 'Woo hoo!', 'ready for (more) adventure', the questions of the companion and 'Examine the pylon' had no option type and never appeared
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE (`MenuID`=10978 AND `OptionID` IN (1, 2)) OR (`MenuID`=10982 AND `OptionID`=0) OR (`MenuID`=10994 AND `OptionID` IN (0, 1, 2)) OR (`MenuID` IN (2177, 2178, 2179) AND `OptionID`=0);
UPDATE `gossip_menu_option` SET `OptionBroadcastTextID`=37970 WHERE `MenuID`=10982 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionBroadcastTextID`=37963 WHERE `MenuID`=10980 AND `OptionID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=38255 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38255, 0, 0, 'Come, Squire $n, for adventure awaits us!', 12, 0, 100, 0, 0, 0, 0, 38182, 0, 'Maximillian of Northshire'),
(38255, 1, 0, 'For Doloria!', 12, 0, 100, 0, 0, 0, 0, 37981, 0, 'Maximillian of Northshire');
DELETE FROM `creature_text` WHERE `CreatureID`=38343 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38343, 0, 0, 'Come, Squire $n, for adventure awaits us!', 12, 0, 100, 0, 0, 0, 0, 38182, 0, 'Maximillian of Northshire'),
(38343, 1, 0, 'I see the dragon up ahead.  She is larger than I had first anticipated.', 12, 0, 100, 0, 0, 0, 0, 38686, 0, 'Maximillian of Northshire'),
(38343, 2, 0, 'Dragon!  Hear me out!  I am Maximillian of Northshire, and I have come to deliver you.  Your blood shall fill...', 14, 0, 100, 0, 0, 0, 0, 38687, 0, 'Maximillian of Northshire'),
(38343, 3, 0, 'We have done it!  Un''Goro is cleansed.', 12, 0, 100, 0, 0, 0, 0, 38696, 0, 'Maximillian of Northshire');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38237;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38237 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38237, 0, 0, 1, 62, 0, 100, 0, 10982, 0, 0, 0, 0, 15, 24703, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Woo hoo! - quest An Important Lesson'),
(38237, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Woo hoo! - close gossip'),
(38237, 0, 2, 3, 62, 0, 100, 0, 10978, 1, 0, 0, 0, 134, 71458, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Ready for adventure - companion'),
(38237, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Ready for adventure - close gossip'),
(38237, 0, 4, 5, 62, 0, 100, 0, 10978, 2, 0, 0, 0, 134, 71710, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Ready for more adventure - companion'),
(38237, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Ready for more adventure - close gossip'),
(38237, 0, 6, 0, 19, 0, 100, 0, 24704, 0, 0, 0, 0, 134, 71458, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24704 - companion'),
(38237, 0, 7, 0, 19, 0, 100, 0, 24705, 0, 0, 0, 0, 134, 71458, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24705 - companion'),
(38237, 0, 8, 9, 19, 0, 100, 0, 24706, 0, 0, 0, 0, 134, 71458, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24706 - companion'),
(38237, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3823700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24706 - companion prays to the spirits'),
(38237, 0, 10, 0, 19, 0, 100, 0, 24707, 0, 0, 0, 0, 134, 71710, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24707 - companion'),
(38237, 0, 11, 0, 62, 0, 100, 0, 10978, 1, 0, 0, 0, 80, 3823700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Ready for adventure with quest 24706 - companion prays to the spirits');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3823700 AND `source_type`=9 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3823700, 9, 0, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 38255, 20, 0, 0, 0, 0, 0, 'Maximillian of Northshire - the companion prays to the spirits');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=12 AND `SourceEntry`=38237 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10978 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10978 AND `SourceEntry`=1 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10978 AND `SourceEntry`=2 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 12, 38237, 0, 0, 9, 0, 24706, 0, 0, 0, 0, 0, '', 'Maximillian - companion prays only with quest 24706'),
(15, 10978, 0, 0, 0, 9, 0, 24703, 0, 0, 0, 0, 0, '', 'Maximillian - gossip option only with quest 24703'),
(15, 10978, 1, 0, 0, 9, 0, 24704, 0, 0, 0, 0, 0, '', 'Maximillian - gossip option only with quest 24704'),
(15, 10978, 1, 0, 1, 9, 0, 24705, 0, 0, 0, 0, 0, '', 'Maximillian - gossip option only with quest 24705'),
(15, 10978, 1, 0, 2, 9, 0, 24706, 0, 0, 0, 0, 0, '', 'Maximillian - gossip option only with quest 24706'),
(15, 10978, 2, 0, 0, 9, 0, 24707, 0, 0, 0, 0, 0, '', 'Maximillian - gossip option only with quest 24707');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38255;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38255 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38255, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 1, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Just summoned - follow'),
(38255, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Just summoned - text'),
(38255, 0, 2, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Quest 24706 - pray to the spirits'),
(38255, 0, 3, 0, 19, 0, 100, 0, 24706, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - On accept 24706 - pray to the spirits'),
(38255, 0, 4, 5, 75, 1, 100, 0, 0, 38254, 15, 6000, 0, 45, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Steaming Fury near - speak to the spirit'),
(38255, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Steaming Fury near - text'),
(38255, 0, 6, 7, 62, 0, 100, 0, 10994, 2, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Player goes on alone - leaves'),
(38255, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Player goes on alone - close gossip');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38254;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38254 AND `source_type`=0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38254, 0, 1, 2, 38, 0, 100, 1, 1, 1, 0, 0, 0, 33, 38253, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Steaming Fury - Maximillian prays - quest credit'),
(38254, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Steaming Fury - Maximillian prays - the spirit leaves');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38343;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38343 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38343, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 1, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Just summoned - follow'),
(38343, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Just summoned - text'),
(38343, 0, 2, 0, 75, 0, 100, 1, 0, 38346, 80, 5000, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Devilsaur Queen ahead - text'),
(38343, 0, 3, 0, 75, 0, 100, 1, 0, 38346, 35, 5000, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Devilsaur Queen near - text'),
(38343, 0, 4, 5, 62, 0, 100, 0, 10994, 2, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Player goes on alone - leaves'),
(38343, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Player goes on alone - close gossip'),
(38343, 0, 6, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Maximillian of Northshire - Devilsaur Queen dead - text');
UPDATE `creature_template` SET `KillCredit1`=38708 WHERE `entry`=38346;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=38346;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38346 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38346, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 38343, 60, 0, 0, 0, 0, 0, 'Devilsaur Queen - On death - tell Maximillian');

-- 24708 (The Fossil-Finder 3000): the focus object lies at the bone, but the shovel (item 50408) has no source and the Suspicious Mound of Dirt (202165, loot: the talon) stood nowhere
-- STAND-IN: the Fossil-Finder does not tell the direction (its spell has only a dummy effect), the mound is inside the quest area
-- 24733 (The Bait for Lar'korwi): the flat rock 169217 had no focus object 172619, and the carcass 169216 did not appear on it. ESTIMATE: Lar'korwi comes from the quest map point (his old place was far away from the rock)
DELETE FROM `gameobject` WHERE `guid` IN (471826, 471827, 471828);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471826, 202165, 1, 0, 0, 1, 0, 1, 169, 0, -1, -7806.98, -684.82, -260.1, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471827, 172619, 1, 0, 0, 1, 0, 1, 169, 0, -1, -6976.7, -2060.27, -274.9, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471828, 169216, 1, 0, 0, 1, 0, 1, 169, 0, -1, -6976.7, -2060.27, -271.3, 0, 0, 0, 0, 1, -180, 255, 1, '', 0);
DELETE FROM `event_scripts` WHERE `id`=3980;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(3980, 1, 9, 471828, 180, 0, 0, 0, 0, 0);
DELETE FROM `event_scripts` WHERE `id`=3981;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(3981, 2, 10, 9684, 300000, 0, -6965, -2035, -269.5, 4.6);

-- 24715 (Repairing A-Me 01): the cracked coconut was empty
DELETE FROM `item_loot_template` WHERE `Entry`=50238;
INSERT INTO `item_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(50238, 50236, 0, 100, 1, 0, 1, 0, 1, 1, 'Cracked Un''Goro Coconut - High Viscosity Coconut Milk');

-- 24721, 24722 and 24723: touching the three pylons completed nothing
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry`=164957;
DELETE FROM `smart_scripts` WHERE `entryorguid`=164957 AND `source_type`=1 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(164957, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 15, 24721, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Eastern Crystal Pylon - On touch - quest 24721');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry`=164955;
DELETE FROM `smart_scripts` WHERE `entryorguid`=164955 AND `source_type`=1 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(164955, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 15, 24722, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Northern Crystal Pylon - On touch - quest 24722');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry`=164956;
DELETE FROM `smart_scripts` WHERE `entryorguid`=164956 AND `source_type`=1 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(164956, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 15, 24723, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Western Crystal Pylon - On touch - quest 24723');

-- 24735 (A Little Help From My Friends): Ringo did not move. He follows the player to Spraggle, faints now and then and is woken up with the canteen (spell 15591) or a slap. ESTIMATE: he faints after 50 to 70 seconds, 15 minutes for the way
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=9999;
DELETE FROM `smart_scripts` WHERE `entryorguid`=9999 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(9999, 0, 0, 1, 19, 0, 100, 0, 24735, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On quest accept - text'),
(9999, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On quest accept - no second start'),
(9999, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 3, 9997, 24735, 1, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On quest accept - follow to Spraggle, quest credit there'),
(9999, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 900000, 900000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On quest accept - time for the way'),
(9999, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On quest accept - on the way'),
(9999, 0, 5, 6, 1, 1, 100, 0, 50000, 70000, 50000, 70000, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On the way - text before he faints'),
(9999, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 103, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Faints - stops'),
(9999, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 90, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Faints - lies down'),
(9999, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Faints'),
(9999, 0, 9, 10, 8, 2, 100, 0, 15591, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On spell Revive Ringo - on the way again'),
(9999, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 91, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Woken up - stands up'),
(9999, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 103, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Woken up - moves'),
(9999, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Woken up - text'),
(9999, 0, 13, 10, 22, 2, 100, 0, 130, 1000, 1000, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - On slap - on the way again'),
(9999, 0, 14, 15, 65, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - At Spraggle - text'),
(9999, 0, 15, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 9997, 20, 0, 0, 0, 0, 0, 'Ringo - At Spraggle - Spraggle greets him'),
(9999, 0, 16, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ringo - Time is over - back to his place');

-- ################ Felwood, achievement 4931 ################
-- 28218, 28256, 28257 (Feronas Sindweller): the battles of Illidan that the player shall relive did not exist, nothing completed the quests
-- STAND-IN: the player does not act as Illidan, he watches the battle at the quest map point 40 yards beside Feronas. The credit goes to all players within 60 yards
-- Feronas starts the scene when the quest is taken, and again for a player who comes back to him with the unfinished quest (only one scene at a time)
-- ESTIMATE: places, times and the kind of the demons; the texts are the original ones (broadcast_text 48016 to 48361)
-- The three quests, 28217 before and 28261 after them are one story, they were all offered at once
UPDATE `quest_template_addon` SET `PrevQuestID`=28217 WHERE `ID`=28218 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28218 WHERE `ID`=28256 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28256 WHERE `ID`=28257 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28257 WHERE `ID`=28261 AND `PrevQuestID`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47923 AND `source_type`=0 AND `id` IN (10, 13, 11, 14, 12, 15);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47923, 0, 10, 0, 19, 0, 100, 0, 28218, 0, 0, 0, 0, 80, 4792300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On accept 28218 - battle for Arthas'),
(47923, 0, 13, 0, 10, 0, 100, 0, 1, 12, 10000, 10000, 1, 80, 4792300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Player with unfinished 28218 - battle for Arthas'),
(47923, 0, 11, 0, 19, 0, 100, 0, 28256, 0, 0, 0, 0, 80, 4792301, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On accept 28256 - battle for Skull of Gul''dan'),
(47923, 0, 14, 0, 10, 0, 100, 0, 1, 12, 10000, 10000, 1, 80, 4792301, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Player with unfinished 28256 - battle for Skull of Gul''dan'),
(47923, 0, 12, 0, 19, 0, 100, 0, 28257, 0, 0, 0, 0, 80, 4792302, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On accept 28257 - battle for Tichondrius'),
(47923, 0, 15, 0, 10, 0, 100, 0, 1, 12, 10000, 10000, 1, 80, 4792302, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Player with unfinished 28257 - battle for Tichondrius');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=14 AND `SourceEntry`=47923 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=15 AND `SourceEntry`=47923 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=16 AND `SourceEntry`=47923 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 14, 47923, 0, 0, 47, 0, 28218, 8, 0, 0, 0, 0, '', 'Feronas Sindweller - battle again only with unfinished quest 28218'),
(22, 15, 47923, 0, 0, 47, 0, 28256, 8, 0, 0, 0, 0, '', 'Feronas Sindweller - battle again only with unfinished quest 28256'),
(22, 16, 47923, 0, 0, 47, 0, 28257, 8, 0, 0, 0, 0, '', 'Feronas Sindweller - battle again only with unfinished quest 28257');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4792300 AND `source_type`=9 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4792300, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 47735, 3, 93000, 0, 0, 0, 8, 0, 0, 0, 6434, -942, 423.3, 0.7, 'Feronas Sindweller - battle for Arthas - Illidan'),
(4792300, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 47735, 60, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Arthas - Illidan begins'),
(4792300, 9, 2, 0, 0, 0, 100, 0, 78000, 78000, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Arthas - end of the scene');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4792301 AND `source_type`=9 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4792301, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 47735, 3, 69300, 0, 0, 0, 8, 0, 0, 0, 6434, -942, 423.3, 0.7, 'Feronas Sindweller - battle for Skull of Gul''dan - Illidan'),
(4792301, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 206840, 70, 0, 0, 0, 0, 8, 0, 0, 0, 6450, -926, 424.3, 3.9, 'Feronas Sindweller - battle for Skull of Gul''dan - the Skull of Gul''dan'),
(4792301, 9, 2, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 47735, 60, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Skull of Gul''dan - Illidan begins'),
(4792301, 9, 3, 0, 0, 0, 100, 0, 54300, 54300, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Skull of Gul''dan - end of the scene');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4792302 AND `source_type`=9 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4792302, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 47735, 3, 95000, 0, 0, 0, 8, 0, 0, 0, 6434, -942, 423.3, 0.7, 'Feronas Sindweller - battle for Tichondrius - Illidan'),
(4792302, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 1, 3, 0, 0, 0, 0, 19, 47735, 60, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Tichondrius - Illidan begins'),
(4792302, 9, 2, 0, 0, 0, 100, 0, 80000, 80000, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - battle for Tichondrius - end of the scene');
DELETE FROM `creature_text` WHERE `CreatureID`=47735 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47735, 0, 0, 'I am free after ten thousand years, yet still my own brother thinks I am a villain! I''ll show him my true power! I''ll show him that the demons have no hold over me!', 14, 0, 100, 0, 0, 0, 0, 48016, 0, 'Illidan Stormrage'),
(47735, 1, 0, 'You reek of death, human. You''ll regret approaching me.', 12, 0, 100, 0, 0, 0, 0, 48018, 0, 'Illidan Stormrage'),
(47735, 2, 0, 'We could go on fighting like this forever.  What is it you truly want?', 12, 0, 100, 0, 0, 0, 0, 48268, 0, 'Illidan Stormrage'),
(47735, 3, 0, 'And you wish for me to steal it. Why?', 12, 0, 100, 0, 0, 0, 0, 48023, 0, 'Illidan Stormrage'),
(47735, 4, 0, 'That is where the skull of Gul''dan is being kept! These paltry demons will not prevent me from claiming it!', 14, 0, 100, 0, 0, 0, 0, 48080, 0, 'Illidan Stormrage'),
(47735, 5, 0, 'Now at least the demons will no longer corrupt the forests. But, if I claim this power as my own, I will become stronger than any of Archimonde''s lieutenants.', 12, 0, 100, 0, 0, 0, 0, 48081, 0, 'Illidan Stormrage'),
(47735, 6, 0, 'Yes... the power should be mine!', 12, 0, 100, 0, 0, 0, 0, 48082, 0, 'Illidan Stormrage'),
(47735, 7, 0, 'Now I am complete!', 14, 0, 100, 0, 0, 0, 0, 48083, 0, 'Illidan Stormrage'),
(47735, 8, 0, 'Let''s see how confident you are against one of your own kind, dreadlord.', 12, 0, 100, 0, 0, 0, 0, 48124, 0, 'Illidan Stormrage'),
(47735, 9, 0, 'It is I, Malfurion. This is what I''ve become.', 12, 0, 100, 0, 0, 0, 0, 48359, 0, 'Illidan Stormrage'),
(47735, 10, 0, 'The leader of the undead has been destroyed, and the forests will heal in time.', 12, 0, 100, 0, 0, 0, 0, 48360, 0, 'Illidan Stormrage'),
(47735, 11, 0, 'So be it... brother.', 12, 0, 100, 0, 0, 0, 0, 48361, 0, 'Illidan Stormrage');
DELETE FROM `creature_text` WHERE `CreatureID`=47733 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47733, 0, 0, 'Are you certain of that, demon hunter? Are you certain your will is your own?', 12, 0, 100, 0, 0, 0, 0, 48017, 0, 'Arthas'),
(47733, 1, 0, 'Come then. You''ll find that we''re evenly matched.', 12, 0, 100, 0, 0, 0, 0, 48019, 0, 'Arthas'),
(47733, 2, 0, 'The dreadlord who commands this undead army is called Tichondrius.  He controls a powerful warlock artifact called the Skull of Gul''dan.  It is responsible for corrupting these forests.', 12, 0, 100, 0, 0, 0, 0, 48267, 0, 'Arthas'),
(47733, 3, 0, 'Let''s just say that I have no love for Tichondrius, and the lord I serve would... benefit from the Legion''s downfall.', 12, 0, 100, 0, 0, 0, 0, 48025, 0, 'Arthas');
DELETE FROM `creature_text` WHERE `CreatureID`=47917 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47917, 0, 0, 'What? Who are... you?', 12, 0, 100, 0, 0, 0, 0, 48362, 0, 'Tichondrius');
DELETE FROM `creature_text` WHERE `CreatureID`=48134 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48134, 0, 0, 'Foul demon! What have you done with my brother?', 12, 0, 100, 0, 0, 0, 0, 48356, 0, 'Malfurion Stormrage'),
(48134, 1, 0, 'At the cost of your soul? You are no brother of mine! Begone from this place, and never set foot in our lands again!', 14, 0, 100, 0, 0, 0, 0, 48357, 0, 'Malfurion Stormrage');
DELETE FROM `creature_text` WHERE `CreatureID`=48135 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48135, 0, 0, 'No! Illidan, how could you?', 12, 0, 100, 0, 0, 0, 0, 48358, 0, 'Tyrande Whisperwind');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=47735;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47735 AND `source_type`=0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47735, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4773500, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - Battle for Arthas'),
(47735, 0, 1, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 80, 4773501, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - Battle for the Skull of Gul''dan'),
(47735, 0, 2, 0, 38, 0, 100, 0, 1, 3, 0, 0, 0, 80, 4773502, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - Battle for Tichondrius');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=47733;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47733 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47733, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 6441, -936, 423.3, 3.9, 'Arthas - Just summoned - goes to Illidan');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48134;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48134 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48134, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 6444, -945, 423.3, 2.8, 'Malfurion Stormrage - Just summoned - goes to Illidan');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48135;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48135 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48135, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 6446, -942, 423.3, 2.8, 'Tyrande Whisperwind - Just summoned - goes to Illidan');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4773500 AND `source_type`=9 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4773500, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773500, 9, 1, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 12, 47733, 3, 75000, 0, 0, 0, 8, 0, 0, 0, 6450, -926, 424.1, 3.9, 'Illidan Stormrage - Arthas comes'),
(4773500, 9, 2, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas talks'),
(4773500, 9, 3, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773500, 9, 4, 0, 0, 0, 100, 0, 5500, 5500, 0, 0, 0, 84, 1, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas talks'),
(4773500, 9, 5, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 19, 512, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas may be attacked by creatures'),
(4773500, 9, 6, 0, 0, 0, 100, 0, 100, 100, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks Arthas'),
(4773500, 9, 7, 0, 0, 0, 100, 0, 17000, 17000, 0, 0, 0, 18, 512, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - the fight is over'),
(4773500, 9, 8, 0, 0, 0, 100, 0, 100, 100, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - the fight is over'),
(4773500, 9, 9, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773500, 9, 10, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 84, 2, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas talks'),
(4773500, 9, 11, 0, 0, 0, 100, 0, 11000, 11000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773500, 9, 12, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 84, 3, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas talks'),
(4773500, 9, 13, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 15, 28218, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - quest A Destiny of Flame and Sorrow'),
(4773500, 9, 14, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 47733, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Arthas leaves'),
(4773500, 9, 15, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - the picture fades');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4773501 AND `source_type`=9 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4773501, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 7136, 3, 60000, 0, 0, 0, 8, 0, 0, 0, 6447, -930, 423.25, 3.9, 'Illidan Stormrage - demon 1'),
(4773501, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7136, 3, 60000, 0, 0, 0, 8, 0, 0, 0, 6453, -932, 423.25, 3.9, 'Illidan Stormrage - demon 2'),
(4773501, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7136, 3, 60000, 0, 0, 0, 8, 0, 0, 0, 6444, -925, 423.25, 3.9, 'Illidan Stormrage - demon 3'),
(4773501, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 7136, 3, 60000, 0, 0, 0, 8, 0, 0, 0, 6450, -937, 423.25, 3.9, 'Illidan Stormrage - demon 4'),
(4773501, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 11, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - the demons do not touch players'),
(4773501, 9, 5, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773501, 9, 6, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks demon 1'),
(4773501, 9, 7, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon 1 dies'),
(4773501, 9, 8, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks demon 2'),
(4773501, 9, 9, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon 2 dies'),
(4773501, 9, 10, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks demon 3'),
(4773501, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon 3 dies'),
(4773501, 9, 12, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks demon 4'),
(4773501, 9, 13, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 7136, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon 4 dies'),
(4773501, 9, 14, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 6448, -928, 423.3, 0.8, 'Illidan Stormrage - goes to the Skull of Gul''dan'),
(4773501, 9, 15, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773501, 9, 16, 0, 0, 0, 100, 0, 10000, 10000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773501, 9, 17, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 20, 206840, 40, 0, 0, 0, 0, 0, 'Illidan Stormrage - takes the Skull of Gul''dan'),
(4773501, 9, 18, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 11, 88967, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon form'),
(4773501, 9, 19, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773501, 9, 20, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 15, 28256, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - quest The Skull of Gul''dan'),
(4773501, 9, 21, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - the picture fades');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4773502 AND `source_type`=9 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4773502, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 11, 88967, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon form'),
(4773502, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 47917, 3, 45000, 0, 0, 0, 8, 0, 0, 0, 6448, -929, 423.3, 3.9, 'Illidan Stormrage - Tichondrius'),
(4773502, 9, 2, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 47917, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Tichondrius talks'),
(4773502, 9, 3, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773502, 9, 4, 0, 0, 0, 100, 0, 5500, 5500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 47917, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - attacks Tichondrius'),
(4773502, 9, 5, 0, 0, 0, 100, 0, 15000, 15000, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 47917, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Tichondrius dies'),
(4773502, 9, 6, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 15, 28257, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - quest The Fall of Tichondrius'),
(4773502, 9, 7, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 11, 88967, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - demon form'),
(4773502, 9, 8, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 48134, 3, 45000, 0, 0, 0, 8, 0, 0, 0, 6456, -948, 423.5, 2.8, 'Illidan Stormrage - Malfurion comes'),
(4773502, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 48135, 3, 45000, 0, 0, 0, 8, 0, 0, 0, 6457, -944, 423.5, 2.8, 'Illidan Stormrage - Tyrande comes'),
(4773502, 9, 10, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 48134, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Malfurion talks'),
(4773502, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773502, 9, 12, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 84, 0, 0, 0, 0, 0, 0, 19, 48135, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Tyrande talks'),
(4773502, 9, 13, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773502, 9, 14, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 84, 1, 0, 0, 0, 0, 0, 19, 48134, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - Malfurion talks'),
(4773502, 9, 15, 0, 0, 0, 100, 0, 8500, 8500, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - text'),
(4773502, 9, 16, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 6418, -925, 422.8, 3, 'Illidan Stormrage - goes away'),
(4773502, 9, 17, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 48134, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - the picture fades'),
(4773502, 9, 18, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 48135, 60, 0, 0, 0, 0, 0, 'Illidan Stormrage - the picture fades'),
(4773502, 9, 19, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Illidan Stormrage - the picture fades');

-- 28229 (Nature and Nurture): the hill had no focus object 1716 for the moonwell water
DELETE FROM `gameobject_template` WHERE `entry` IN (300220, 300221, 300222);
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES
(300220, 8, 0, 'TEMP Irontree Hill', '', '', '', 1, 1716, 10, '', '', 0),
(300221, 5, 20, '', '', '', '', 1.5, 0, 0, '', '', 0),
(300222, 5, 3272, '', '', '', '', 1, 0, 0, '', '', 0);
-- 28219, 28220, 28222, 28221, 28224, 28228: the seedling did not appear. It comes with the moonwell water (spell 89338), grows after 28219 and 28220 (89356) and after the death of the Withered Protector (89357).
-- At the hill it comes again to a player who has lost it. 28220: 12 patches of soil, 28222: 10 sunbeams, each counts once and is back after a minute. 28228: ends on the hill
-- ESTIMATE: places of the patches and sunbeams inside the quest map areas (ground heights from the map), the pictures (dirt mound 20, light beam 3272), reach 7 yards
DELETE FROM `gameobject` WHERE `guid` IN (471830, 471831, 471832, 471833, 471834, 471835, 471836, 471837, 471838, 471839, 471840, 471841, 471842, 471843, 471844, 471845, 471846, 471847, 471848, 471849, 471850, 471851, 471852);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471830, 300220, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6220.73, -1152.09, 383.32, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471831, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6104, -1248, 375.69, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471832, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6112, -1190, 374.20, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471833, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6118, -1130, 375.98, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471834, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6073, -1095, 382.80, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471835, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6030, -1110, 381.99, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471836, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 5980, -1122, 380.95, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471837, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 5990, -1160, 380.93, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471838, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 5998, -1195, 376.76, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471839, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6017, -1234, 377.47, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471840, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6060, -1240, 380.30, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471841, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6060, -1160, 375.69, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471842, 300221, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6085, -1200, 371.49, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471843, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6174, -1374, 383.11, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471844, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6230, -1372, 369.25, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471845, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6288, -1369, 368.03, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471846, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6350, -1340, 365.68, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471847, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6416, -1308, 377.6, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471848, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6440, -1245, 384.67, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471849, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6457, -1183, 399.48, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471850, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6393, -1156, 384.96, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471851, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6335, -1140, 372.87, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471852, 300222, 1, 0, 0, 1, 0, 1, 169, 0, -1, 6283, -1123, 368.65, 0, 0, 0, 0, 1, 120, 255, 1, '', 0);
DELETE FROM `creature` WHERE `guid` IN (472251, 472252, 472253, 472254, 472255, 472256, 472257, 472258, 472259, 472260, 472261, 472262, 472263, 472264, 472265, 472266, 472267, 472268, 472269, 472270, 472271, 472272);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472251, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6104, -1248, 375.84, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472252, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6112, -1190, 374.35, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472253, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6118, -1130, 376.13, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472254, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6073, -1095, 382.95, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472255, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6030, -1110, 382.14, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472256, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 5980, -1122, 381.10, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472257, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 5990, -1160, 381.08, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472258, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 5998, -1195, 376.91, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472259, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6017, -1234, 377.62, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472260, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6060, -1240, 380.45, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472261, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6060, -1160, 375.84, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472262, 48164, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6085, -1200, 371.64, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472263, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6174, -1374, 385.71, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472264, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6230, -1372, 371.85, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472265, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6288, -1369, 370.63, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472266, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6350, -1340, 368.28, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472267, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6416, -1308, 380.2, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472268, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6440, -1245, 387.27, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472269, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6457, -1183, 402.08, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472270, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6393, -1156, 387.56, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472271, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6335, -1140, 375.47, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472272, 48008, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 6283, -1123, 371.25, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48164;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48164 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48164, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 41, 500, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Irontree Soil Credit - Used by the protector - back after a minute');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48008;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48008 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48008, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 41, 500, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sunlight Bunny - Used by the protector - back after a minute');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48032;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48032 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48032, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Just summoned - follow'),
(48032, 0, 1, 2, 75, 0, 100, 0, 0, 48164, 7, 3000, 0, 45, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Rich soil near - use it'),
(48032, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89545, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Rich soil near - ''Rich Soil'''),
(48032, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 48164, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Rich soil near - quest credit'),
(48032, 0, 4, 0, 20, 0, 100, 0, 28219, 0, 0, 0, 0, 134, 89356, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Quests 28219 and 28220 done - grows'),
(48032, 0, 5, 0, 20, 0, 100, 0, 28220, 0, 0, 0, 0, 134, 89356, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Seedling Protector - Quests 28219 and 28220 done - grows');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48042;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48042 AND `source_type`=0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48042, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sapling Protector - Just summoned - follow'),
(48042, 0, 1, 2, 75, 0, 100, 0, 0, 48008, 7, 3000, 0, 45, 1, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sapling Protector - Sunbeam near - use it'),
(48042, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 48200, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sapling Protector - Sunbeam near - quest credit'),
(48042, 0, 3, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 86, 89357, 2, 23, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sapling Protector - Withered Protector dead - grows');
DELETE FROM `creature_text` WHERE `CreatureID`=48044 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48044, 0, 0, 'Yes, this is the spot.', 12, 0, 100, 0, 0, 0, 0, 48453, 0, 'Flourishing Protector'),
(48044, 1, 0, 'Farewell, $n...', 12, 0, 100, 0, 0, 0, 0, 48454, 0, 'Flourishing Protector');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48044;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48044 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48044, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Flourishing Protector - Just summoned - follow'),
(48044, 0, 1, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4804400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flourishing Protector - On the hill - farewell');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4804400 AND `source_type`=9 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4804400, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Flourishing Protector - text'),
(4804400, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Flourishing Protector - text'),
(4804400, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flourishing Protector - is part of the forest again');
DELETE FROM `smart_scripts` WHERE `entryorguid`=7149 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(7149, 0, 3, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 48042, 60, 0, 0, 0, 0, 0, 'Withered Protector - On death - the sapling grows');
DELETE FROM `smart_scripts` WHERE `entryorguid`=48077 AND `source_type`=0 AND `id` IN (1, 2, 3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48077, 0, 1, 0, 8, 0, 100, 0, 89406, 0, 0, 0, 0, 134, 89338, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Woods Island - On spell Pour Moonwell Water - the seedling appears'),
(48077, 0, 2, 0, 10, 0, 100, 0, 1, 10, 10000, 10000, 1, 134, 89338, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Woods Island - Player without protector - seedling'),
(48077, 0, 3, 0, 10, 0, 100, 0, 1, 10, 10000, 10000, 1, 134, 89356, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Woods Island - Player without protector - sapling'),
(48077, 0, 4, 0, 10, 0, 100, 0, 1, 10, 10000, 10000, 1, 134, 89357, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Woods Island - Player without protector - flourishing protector'),
(48077, 0, 5, 6, 10, 0, 100, 0, 1, 10, 5000, 5000, 1, 15, 28228, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Woods Island - Flourishing Protector on the hill - quest Rejoining the Forest'),
(48077, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 48044, 25, 0, 0, 0, 0, 0, 'Irontree Woods Island - Flourishing Protector on the hill - farewell');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=48032 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=48032 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=48077 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=48077 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=48077 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=48077 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 48032, 0, 0, 8, 0, 28220, 0, 0, 0, 0, 0, '', 'Seedling Protector - grows when both quests are done'),
(22, 6, 48032, 0, 0, 8, 0, 28219, 0, 0, 0, 0, 0, '', 'Seedling Protector - grows when both quests are done'),
(22, 3, 48077, 0, 0, 47, 0, 28229, 66, 0, 0, 0, 0, '', 'Irontree hill - seedling after quest 28229'),
(22, 3, 48077, 0, 0, 8, 0, 28219, 0, 0, 1, 0, 0, '', 'Irontree hill - seedling until quest 28219 is done'),
(22, 3, 48077, 0, 0, 29, 0, 48032, 40, 0, 1, 0, 0, '', 'Irontree hill - only without seedling'),
(22, 3, 48077, 0, 1, 47, 0, 28229, 66, 0, 0, 0, 0, '', 'Irontree hill - seedling after quest 28229'),
(22, 3, 48077, 0, 1, 8, 0, 28220, 0, 0, 1, 0, 0, '', 'Irontree hill - seedling until quest 28220 is done'),
(22, 3, 48077, 0, 1, 29, 0, 48032, 40, 0, 1, 0, 0, '', 'Irontree hill - only without seedling'),
(22, 4, 48077, 0, 0, 8, 0, 28219, 0, 0, 0, 0, 0, '', 'Irontree hill - sapling after quest 28219'),
(22, 4, 48077, 0, 0, 8, 0, 28220, 0, 0, 0, 0, 0, '', 'Irontree hill - sapling after quest 28220'),
(22, 4, 48077, 0, 0, 47, 0, 28224, 66, 0, 1, 0, 0, '', 'Irontree hill - sapling until quest 28224 is complete'),
(22, 4, 48077, 0, 0, 29, 0, 48042, 40, 0, 1, 0, 0, '', 'Irontree hill - only without sapling'),
(22, 5, 48077, 0, 0, 47, 0, 28224, 66, 0, 0, 0, 0, '', 'Irontree hill - flourishing protector after quest 28224 is complete'),
(22, 5, 48077, 0, 0, 47, 0, 28228, 66, 0, 1, 0, 0, '', 'Irontree hill - flourishing protector until quest 28228 is complete'),
(22, 5, 48077, 0, 0, 29, 0, 48044, 40, 0, 1, 0, 0, '', 'Irontree hill - only without flourishing protector'),
(22, 6, 48077, 0, 0, 47, 0, 28228, 8, 0, 0, 0, 0, '', 'Irontree hill - farewell only with quest 28228'),
(22, 6, 48077, 0, 0, 29, 0, 48044, 15, 0, 0, 0, 0, '', 'Irontree hill - farewell only with the flourishing protector');
-- 28222 is a quest of the sapling (it is returned to it and its text speaks of the sapling)
DELETE FROM `creature_queststarter` WHERE `id`=48042 AND `quest`=28222;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (48042, 28222);
UPDATE `quest_template_addon` SET `PrevQuestID`=28220 WHERE `ID`=28222 AND `PrevQuestID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=28222 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28222, 0, 0, 8, 0, 28219, 0, 0, 0, 0, 0, '', 'Singin'' in the Sun - only after quest 28219, too (the seedling must have grown)');

-- 27989 (Ruumbo Demands Honey): the quest worked before (2 of 2 hives without this row), the condition only names the hive bunny as the target
-- 28333 (It's Time to Oil Up): the grapple and the oil can had no targets, and nobody gave the credit 48330. A shredder with 'Oiled Up' (89829, 30 seconds) is not taken again
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=88254 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=89822 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=89828 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 88254, 0, 0, 31, 0, 3, 47308, 0, 0, 0, 0, '', 'Swipe Honey - target Felwood Honey Bunny'),
(13, 1, 89822, 0, 0, 31, 0, 3, 48310, 0, 0, 0, 0, '', 'Grapple Oil Balloon - target Oil Balloon'),
(13, 1, 89828, 0, 0, 31, 0, 3, 48259, 0, 0, 0, 0, '', 'Oil Shredder - target Irontree Shredder'),
(13, 1, 89828, 0, 0, 1, 0, 89829, 0, 0, 1, 0, 0, '', 'Oil Shredder - not a shredder that is oiled');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=48310;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48310 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48310, 0, 0, 0, 8, 0, 100, 0, 89822, 0, 0, 0, 0, 41, 300, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Oil Balloon - On spell ''Grapple Oil Balloon'' - the can is gone, back after a minute');
-- the shredders oiled themselves for 30 of every 35 to 45 seconds; 'Oiled Up' says that somebody has oiled this shredder already, look for another one, so most of them could not be used
DELETE FROM `smart_scripts` WHERE `entryorguid`=48259 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=89829;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48259 AND `source_type`=0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48259, 0, 2, 3, 8, 0, 100, 0, 89828, 0, 0, 0, 0, 33, 48330, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Irontree Shredder - On spell ''Oil Shredder'' - quest credit'),
(48259, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89829, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Irontree Shredder - On spell ''Oil Shredder'' - ''Oiled Up''');
