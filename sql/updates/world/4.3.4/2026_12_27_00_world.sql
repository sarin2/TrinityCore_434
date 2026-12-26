-- 27635 Decontamination (Gnomeregan, first quests of the gnomes): the Sanitron 500 let players board, but never moved and never completed the quest,
-- so nobody could go on to 27674 To the Surface. Texts, spells (86075, 86084, 86086) and the scripts of the technicians were there already.
-- The stops lie between the cannons and bunnies of the room, the times are ESTIMATES
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=46185;
DELETE FROM `smart_scripts` WHERE (`entryorguid`=46185 AND `source_type`=0) OR (`entryorguid`=4618500 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46185, 0, 0, 0, 27, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4618500, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - On Passenger Boarded - Run Script'),
(4618500, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Say Line 0'),
(4618500, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5174, 720.5, 288.2, 4.7, 'Sanitron 500 - Script - Move to the first cannons'),
(4618500, 9, 2, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 11, 86075, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Cast ''Decontaminate Stage 1'' on the passenger'),
(4618500, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 86, 86080, 2, 11, 46208, 20, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Clean Cannons Cast ''Clean Cannon Clean Burst'''),
(4618500, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5174, 711, 288.2, 4.7, 'Sanitron 500 - Script - Move to the second cannons'),
(4618500, 9, 5, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 11, 86084, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Cast ''Decontaminate Stage 2'' on the passenger'),
(4618500, 9, 6, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Say Line 1'),
(4618500, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 80653, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Remove Aura ''Irradiated'' of the passenger'),
(4618500, 9, 8, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 69, 3, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5174.5, 699, 288.2, 4.7, 'Sanitron 500 - Script - Move to the exit'),
(4618500, 9, 9, 0, 0, 0, 100, 0, 5500, 5500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Say Line 2'),
(4618500, 9, 10, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 11, 86086, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Cast ''Decontaminate Stage 3'' on the passenger - completes the quest'),
(4618500, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 30934, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Cast ''Explosion'''),
(4618500, 9, 12, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 86106, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Release the passenger'),
(4618500, 9, 13, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 46230, 30, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Set Data 1 2 on a S.A.F.E. Technician'),
(4618500, 9, 14, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sanitron 500 - Script - Despawn, back after 5 s');

-- Reactions which waited for the quest numbers of the time before 4.0: the same person or object has a quest with the same title today
UPDATE `smart_scripts` SET `event_param1`=26797 WHERE `entryorguid`=61 AND `source_type`=1 AND `id`=0 AND `event_param1`=231; -- A Daughter's Love: Morgan Ladimore appears
UPDATE `smart_scripts` SET `event_param1`=26603 WHERE `entryorguid`=2634 AND `source_type`=0 AND `id`=0 AND `event_param1`=630; -- Message in a Bottle
UPDATE `smart_scripts` SET `event_param1`=26042 WHERE `entryorguid`=2688 AND `source_type`=1 AND `id`=0 AND `event_param1`=652; -- Breaking the Keystone: Thenan appears
UPDATE `smart_scripts` SET `event_param1`=26095 WHERE `entryorguid`=2700 AND `source_type`=0 AND `id`=0 AND `event_param1`=682; -- Stromgarde Badges
UPDATE `smart_scripts` SET `event_param1`=24457 WHERE `entryorguid`=3054 AND `source_type`=0 AND `id`=1 AND `event_param1`=771; -- Rite of Vision
UPDATE `smart_scripts` SET `event_param1`=25129 WHERE `entryorguid`=3287 AND `source_type`=0 AND `id`=0 AND `event_param1`=790; -- Sarkoth
UPDATE `smart_scripts` SET `event_param1`=29024 WHERE `entryorguid`=3442 AND `source_type`=0 AND `id`=0 AND `event_param1`=902; -- Samophlange
UPDATE `smart_scripts` SET `event_param1`=26474 WHERE `entryorguid`=3894 AND `source_type`=0 AND `id`=0 AND `event_param1`=1020; -- Orendil's Cure
UPDATE `smart_scripts` SET `event_param1`=26475 WHERE `entryorguid`=3894 AND `source_type`=0 AND `id`=2 AND `event_param1`=1033; -- Elune's Tear
UPDATE `smart_scripts` SET `event_param1`=26478 WHERE `entryorguid`=3916 AND `source_type`=0 AND `id`=0 AND `event_param1`=1027; -- Playing Possum
UPDATE `smart_scripts` SET `event_param1`=27247 WHERE `entryorguid`=4944 AND `source_type`=0 AND `id`=0 AND `event_param1`=1220; -- Captain Vimes
UPDATE `smart_scripts` SET `event_param1`=27262 WHERE `entryorguid`=4944 AND `source_type`=0 AND `id`=2 AND `event_param1`=1284; -- Suspicious Hoofprints
UPDATE `smart_scripts` SET `event_param1`=27239 WHERE `entryorguid`=4968 AND `source_type`=0 AND `id`=3 AND `event_param1`=11142; -- Survey Alcaz Island
UPDATE `smart_scripts` SET `event_param1`=29027 WHERE `entryorguid`=9316 AND `source_type`=0 AND `id`=0 AND `event_param1`=3922; -- Nugget Slugs
UPDATE `smart_scripts` SET `event_param1`=3363 WHERE `entryorguid`=164886 AND `source_type`=1 AND `id`=0 AND `event_param1`=2523; -- Corrupted Songflower
UPDATE `smart_scripts` SET `event_param1`=4443 WHERE `entryorguid`=164888 AND `source_type`=1 AND `id`=0 AND `event_param1`=4117; -- Corrupted Whipper Root

-- 27714 The Day that Deathwing Came: The Real Story: the second part of the story counts five times, only one was given
DELETE FROM `smart_scripts` WHERE `entryorguid`=292064 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(292064, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 33, 47080, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47080)'),
(292064, 9, 1, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 33, 47097, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47097)'),
(292064, 9, 2, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 33, 47097, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47097)'),
(292064, 9, 3, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 33, 47097, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47097)'),
(292064, 9, 4, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 33, 47097, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47097)'),
(292064, 9, 5, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 33, 47097, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47097)'),
(292064, 9, 6, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 33, 47103, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lucien Tosselwrench - On Script - Quest Credit ''The Day that Deathwing Came: The Real Story'' (47103)');
