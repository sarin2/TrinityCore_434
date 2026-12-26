-- Quests that nobody could finish in Hillsbrad Foothills (achievement 4895), Western Plaguelands (4893), Arathi Highlands (4896), The Hinterlands (4897), Wetlands (4898) and Redridge Mountains (4902)
-- Creature guids 472700-472849, gameobject guids 472000-472059. No waypoint_data; the ways are in `waypoints` 2713, 2768 and 43450. The repairs were played in a simulator without forcing the credit; quest items from corpses could not be looted there, and nothing was seen in a real client yet

-- ################ Redridge Mountains, achievement 4902 ################
-- 26512 Tuning the Gnomecorder: the quest asks to reach an area, area trigger 6034 at its place had no quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6034;
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES (6034, 26512); -- Tuning the Gnomecorder

-- 26616 It's Never Over: nothing brought the player over Lake Everstill. The riverboat lies at the dock now. Who clicks it calls the own boat (spell 81243, position from spell_target_position), sits in it
-- and is brought to Camp Everstill, where the ride gives the credit. SIMPLER than the original: the five men of the Bravo Company do not sit in the boat, they already stand in the camp
-- ESTIMATE: way over the lake (water height 55.58 from the summon position), 14 yards per second
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=43443;
UPDATE `creature_template` SET `VehicleId`=964 WHERE `entry`=43450;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43443;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES (43443, 81243, 3, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=43443 AND `SourceEntry`=81243 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 43443, 81243, 0, 0, 9, 0, 26616, 0, 0, 0, 0, 0, '', 'Keeshan''s Riverboat - click only with quest 26616');
DELETE FROM `creature` WHERE `guid` IN (472700);
DELETE FROM `creature_addon` WHERE `guid` IN (472700);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472700, 43443, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -9309, -2356, 55.58, 4.4, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43450;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43450 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43450, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 67, 1, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Just Summoned - Create Timed Event 1'),
(43450, 0, 1, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 67, 2, 2500, 2500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Just Summoned - Create Timed Event 2'),
(43450, 0, 2, 0, 59, 0, 100, 512, 1, 0, 0, 0, 0, 86, 46598, 2, 23, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Timed Event 1 - Summoner Cast ''Ride Vehicle'''),
(43450, 0, 5, 0, 59, 0, 100, 512, 2, 0, 0, 0, 0, 53, 1, 43450, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Timed Event 2 - Start Waypoint'),
(43450, 0, 3, 4, 40, 0, 100, 512, 9, 43450, 0, 0, 0, 15, 26616, 0, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Waypoint 9 Reached - Quest Credit ''It''s Never Over'''),
(43450, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 1500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Keeshan''s Riverboat - On Waypoint 9 Reached - Despawn In 1500 ms');
DELETE FROM `waypoints` WHERE `entry`=43450;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(43450, 1, -9314, -2372, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 2, -9322, -2392, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 3, -9335, -2460, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 4, -9355, -2518, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 5, -9375, -2576, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 6, -9396, -2634, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 7, -9417, -2692, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 8, -9437, -2750, 55.58, NULL, 14, 0, 1, 'Keeshan''s Riverboat - 26616'),
(43450, 9, -9455, -2801, 55.58, NULL, 14, 0, 0, 'Keeshan''s Riverboat - 26616');

-- 26646 Prisoners of War: the cages could be opened with the key, but nobody got the credit 43574. Two of the three cages stood there twice, one inside of the other, so one of them stayed closed
DELETE FROM `gameobject` WHERE `guid` IN (214379, 214380) AND `id` IN (204435, 204441);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204435;
DELETE FROM `smart_scripts` WHERE `entryorguid`=204435 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(204435, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 43574, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Quest Credit ''Prisoners of War'''),
(204435, 1, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43571, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)'),
(204435, 1, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43572, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204441;
DELETE FROM `smart_scripts` WHERE `entryorguid`=204441 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(204441, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 43574, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Quest Credit ''Prisoners of War'''),
(204441, 1, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43571, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)'),
(204441, 1, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43572, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204442;
DELETE FROM `smart_scripts` WHERE `entryorguid`=204442 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(204442, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 43574, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Quest Credit ''Prisoners of War'''),
(204442, 1, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43571, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)'),
(204442, 1, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43572, 12, 0, 0, 0, 0, 0, 'Blackrock Holding Pen - On State Changed Activated - Set Data 1 1 (Kidnapped Redridge Citizen)');
DELETE FROM `creature_text` WHERE `CreatureID`=43571;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43571, 0, 0, 'We''re free! RUN FOR YOUR LIVES!', 12, 0, 100, 0, 0, 0, 0, 43638, 0, 'Kidnapped Redridge Citizen - 43638');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43571;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43571 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43571, 0, 0, 0, 38, 0, 30, 0, 1, 1, 60000, 60000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Say Line 0'),
(43571, 0, 1, 2, 38, 0, 100, 0, 1, 1, 60000, 60000, 0, 5, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Play Emote 4'),
(43571, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Despawn In 6000 ms');
DELETE FROM `creature_text` WHERE `CreatureID`=43572;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43572, 0, 0, 'We''re free! RUN FOR YOUR LIVES!', 12, 0, 100, 0, 0, 0, 0, 43638, 0, 'Kidnapped Redridge Citizen - 43638');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43572;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43572 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43572, 0, 0, 0, 38, 0, 30, 0, 1, 1, 60000, 60000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Say Line 0'),
(43572, 0, 1, 2, 38, 0, 100, 0, 1, 1, 60000, 60000, 0, 5, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Play Emote 4'),
(43572, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kidnapped Redridge Citizen - On Data Set 1 1 - Despawn In 6000 ms');

-- 26651 To Win a War, You Gotta Become War: the seaforium (spell 82585) asks for the spell focus 1676, the object 204448 was not spawned, and the two places gave no credit
DELETE FROM `gameobject` WHERE `guid` IN (472000, 472001);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472000, 204448, 0, 0, 0, 1, 0, 1, 169, 0, -1, -9722.1, -3117.1, 59.7, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472001, 204448, 0, 0, 0, 1, 0, 1, 169, 0, -1, -9738.5, -3185, 82.1, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=82585 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 82585, 0, 0, 31, 0, 3, 43589, 0, 0, 0, 0, '', 'Plant Seaforium - target Munitions Dump / Blackrock Tower'),
(13, 1, 82585, 0, 1, 31, 0, 3, 43590, 0, 0, 0, 0, '', 'Plant Seaforium - target Munitions Dump / Blackrock Tower');
DELETE FROM `creature_text` WHERE `CreatureID`=43589;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43589, 0, 0, 'You have successfully planted the seaforium at the munitions hut.', 42, 0, 100, 0, 0, 0, 0, 43646, 0, 'Munitions Dump - 43646');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43589;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43589 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43589, 0, 0, 1, 8, 0, 100, 0, 82585, 0, 3000, 3000, 0, 33, 43589, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Munitions Dump - On Spellhit ''Plant Seaforium'' - Quest Credit ''To Win a War, You Gotta Become War'''),
(43589, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Munitions Dump - On Spellhit ''Plant Seaforium'' - Say Line 0');
DELETE FROM `creature_text` WHERE `CreatureID`=43590;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43590, 0, 0, 'You have successfully planted the seaforium at the Blackrock tower.', 42, 0, 100, 0, 0, 0, 0, 43647, 0, 'Blackrock Tower - 43647');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43590;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43590 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43590, 0, 0, 1, 8, 0, 100, 0, 82585, 0, 3000, 3000, 0, 33, 43590, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Tower - On Spellhit ''Plant Seaforium'' - Quest Credit ''To Win a War, You Gotta Become War'''),
(43590, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Tower - On Spellhit ''Plant Seaforium'' - Say Line 0');

-- 26668 Detonation: Keeshan asks the player to push the button, but nothing happened. SIMPLER than the original: no camera flight over Render's Valley, the button is pushed when the quest is taken
DELETE FROM `creature_text` WHERE `CreatureID`=43607;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43607, 0, 0, 'Johnny, you do realize that we just blew up half of Redridge, right?', 12, 0, 100, 0, 0, 0, 0, 43784, 0, 'Danforth - 43784');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43611;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43611 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43611, 0, 0, 1, 19, 0, 100, 512, 26668, 0, 0, 0, 0, 15, 26668, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'John J. Keeshan - On Quest ''Detonation'' Taken - Quest Credit ''Detonation'''),
(43611, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 4, 23802, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'John J. Keeshan - On Quest ''Detonation'' Taken - Play Sound (explosion)'),
(43611, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 5, 60, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'John J. Keeshan - On Quest ''Detonation'' Taken - Play Emote 60'),
(43611, 0, 3, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 1, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'John J. Keeshan - On Quest ''Detonation'' Taken - Create Timed Event 1'),
(43611, 0, 4, 0, 59, 0, 100, 512, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 43607, 15, 0, 0, 0, 0, 0, 'John J. Keeshan - On Timed Event 1 - Say Line 0 (Danforth)');

-- 26616 and 26668 had no quest before them. Both are finished by the repairs above without any further condition, so whoever met Keeshan too early could finish them at once. Order as in the original story: 26607 They Drew First Blood -> 26616, 26651 To Win a War, You Gotta Become War -> 26668
UPDATE `quest_template_addon` SET `PrevQuestID`=26607 WHERE `ID`=26616 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=26651 WHERE `ID`=26668 AND `PrevQuestID`=0;

-- ################ Western Plaguelands, achievement 4893 ################
-- 26930 and 27152: the quests ask to reach an area, the area triggers at their places had no quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6213;
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES (6213, 26930); -- After the Crusade
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6238;
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES (6238, 27152); -- Unusual Behavior... Even For Gnolls

-- 26978 Who Needs Cauldrons?: the drums (spell 83176) ask for the spell focus 1679, the four focus objects were not spawned. Positions: the credit creatures 44622-44625
DELETE FROM `gameobject` WHERE `guid` IN (472002, 472003, 472004, 472005);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472002, 205070, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1752.5, -1186.8, 60, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472003, 205071, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1805.9, -1166.2, 61.5, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472004, 205072, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1811.3, -1223.7, 60.5, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472005, 205073, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1785.6, -1251.3, 60.1, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);

-- 27000 Learning the Ropes and 27001 This Means WAR: the mustangs at the mill could not be mounted and the spiders did not fear them.
-- A click on a mustang calls the horse to ride (spell 83604), it has the ability Whinny (spell 83605). ESTIMATE: vehicle 123 (one rider who steers and casts, used by the other quest horses)
-- 27000: a scared spider gives the credit and runs away. 27001: the horse carries a mark (hidden spell 83613, no effect), a scared spider runs to the recruits at the mill and gives the credit there if the rider followed
-- SIMPLER than the original: the spiders find the way to the mill alone, they do not have to be driven there
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=44836;
UPDATE `creature_template` SET `VehicleId`=123, `spell1`=83605 WHERE `entry`=44832;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=44836;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES (44836, 83604, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=44836 AND `SourceEntry`=83604 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 44836, 83604, 0, 0, 9, 0, 27000, 0, 0, 0, 0, 0, '', 'Hearthglen Mustang - click only with quest 27000 or 27001'),
(18, 44836, 83604, 0, 1, 9, 0, 27001, 0, 0, 0, 0, 0, '', 'Hearthglen Mustang - click only with quest 27000 or 27001');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=83621 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83621, 0, 0, 31, 0, 3, 44284, 0, 0, 0, 0, '', 'Spider Roundup - target Northridge Spider');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=83605 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83605, 0, 0, 31, 0, 3, 44284, 0, 0, 0, 0, '', 'Whinny - target Northridge Spider');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44832;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44832 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44832, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 75, 83613, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hearthglen Mustang - On Just Summoned - Add Aura (quest 27001: the spiders have to run to the mill)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=44832 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 44832, 0, 0, 9, 0, 27001, 0, 0, 0, 0, 0, '', 'Hearthglen Mustang - mark only for riders with quest 27001');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44284;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44284 AND `source_type`=0 AND `id` IN (1, 2, 3, 4, 5, 6, 7, 14, 8, 15, 16, 9, 10, 11, 12, 13, 17, 18);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44284, 0, 1, 2, 8, 0, 100, 0, 83605, 0, 15000, 15000, 0, 33, 44850, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' - Quest Credit ''Learning the Ropes'''),
(44284, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' - Stop Auto Attack'),
(44284, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' - Flee'),
(44284, 0, 4, 0, 8, 0, 100, 0, 83605, 0, 15000, 15000, 0, 41, 6000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' - Despawn In 6000 ms'),
(44284, 0, 5, 6, 8, 0, 100, 0, 83605, 0, 15000, 15000, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' (27001) - Set Reactstate Passive'),
(44284, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' (27001) - Evade'),
(44284, 0, 7, 14, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 300, 300, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' (27001) - Create Timed Event 1'),
(44284, 0, 14, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Spellhit ''Whinny'' (27001) - Set Run Off'),
(44284, 0, 8, 15, 59, 0, 100, 0, 1, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Timed Event 1 - Set Run On'),
(44284, 0, 15, 16, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2426, -1651, 104.2, 0, 'Northridge Spider - On Timed Event 1 - Move To Lumber Mill'),
(44284, 0, 16, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Timed Event 1 - Set Event Phase 1'),
(44284, 0, 9, 10, 34, 0, 100, 0, 8, 1, 0, 0, 0, 33, 44838, 0, 0, 0, 0, 0, 18, 80, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Quest Credit ''This Means WAR'''),
(44284, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Set Reactstate Aggressive'),
(44284, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Set Faction 14'),
(44284, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 83621, 2, 19, 44437, 25, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Hearthglen Recruit Cast ''Spider Roundup'''),
(44284, 0, 13, 17, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 12000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Despawn In 12000 ms'),
(44284, 0, 17, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Lumber Mill Reached - Set Event Phase 2'),
(44284, 0, 18, 0, 6, 1, 100, 0, 0, 0, 0, 0, 0, 33, 44838, 0, 0, 0, 0, 0, 18, 80, 0, 0, 0, 0, 0, 0, 'Northridge Spider - On Just Died - Quest Credit ''This Means WAR'' (killed by a recruit before it reached the point) (Phase 1)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=19 AND `SourceEntry`=44284 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 19, 44284, 0, 0, 29, 1, 44437, 25, 0, 0, 0, 0, '', 'Northridge Spider - credit at death only beside the Hearthglen Recruits');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=44284 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 44284, 0, 0, 1, 0, 83613, 0, 0, 1, 0, 0, '', 'Northridge Spider - flee from a mustang without the mark of quest 27001');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=44284 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 44284, 0, 0, 1, 0, 83613, 0, 0, 1, 0, 0, '', 'Northridge Spider - flee from a mustang without the mark of quest 27001');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=44284 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 6, 44284, 0, 0, 1, 0, 83613, 0, 0, 0, 0, 0, '', 'Northridge Spider - run to the mill from a mustang with the mark of quest 27001');

-- 26938 Combat Training: neither the Forsaken Troopers nor the Opengut Behemoth existed. SIMPLER than the original: the val'kyr with the ability Call to Arms is not there, the player calls the troopers with a click.
-- They follow for five minutes and fight along. ESTIMATE: 14 troopers at the points of the quest map, the behemoth stands in the barn (quest map)
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=45085;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=45085;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES (45085, 84155, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=45085 AND `SourceEntry`=84155 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 45085, 84155, 0, 0, 9, 0, 26938, 0, 0, 0, 0, 0, '', 'Forsaken Trooper - click only with quest 26938');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45085;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45085 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45085, 0, 0, 1, 73, 0, 100, 512, 0, 0, 0, 0, 0, 33, 45090, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Quest Credit ''Combat Training'''),
(45085, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Remove Npc Flag Spellclick'),
(45085, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 19, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Remove Flag Immune To NPC''s'),
(45085, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 5, 66, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Play Emote 66'),
(45085, 0, 4, 5, 61, 0, 100, 512, 0, 0, 0, 0, 0, 29, 3, 60, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Start Follow Invoker'),
(45085, 0, 5, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 300000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Spellclick - Despawn In 300000 ms'),
(45085, 0, 6, 7, 11, 0, 100, 512, 0, 0, 0, 0, 0, 82, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Respawn - Add Npc Flag Spellclick'),
(45085, 0, 7, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 18, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Respawn - Set Flag Immune To NPC''s'),
(45085, 0, 8, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 45098, 60, 0, 0, 0, 0, 0, 'Forsaken Trooper - On Data Set 1 1 - Start Attacking Opengut Behemoth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=9 AND `SourceEntry`=45085 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 9, 45085, 0, 0, 29, 1, 45098, 60, 0, 0, 0, 0, '', 'Forsaken Trooper - attack only when the Opengut Behemoth is alive');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45098;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45098 AND `source_type`=0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45098, 0, 2, 0, 11, 0, 100, 512, 0, 0, 0, 0, 0, 8, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Opengut Behemoth - On Respawn - Set Reactstate Defensive'),
(45098, 0, 3, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 45085, 40, 0, 0, 0, 0, 0, 'Opengut Behemoth - On Aggro - Set Data 1 1 (Forsaken Trooper)');
DELETE FROM `creature` WHERE `guid` IN (472701, 472702, 472703, 472704, 472705, 472706, 472707, 472708, 472709, 472710, 472711, 472712, 472713, 472714, 472715);
DELETE FROM `creature_addon` WHERE `guid` IN (472701, 472702, 472703, 472704, 472705, 472706, 472707, 472708, 472709, 472710, 472711, 472712, 472713, 472714, 472715);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472701, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1749, -1260, 60.6, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472702, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1819, -1197, 59.8, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472703, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1808, -1162, 59.7, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472704, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1749, -1092, 66.2, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472705, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1728, -1085, 65.2, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472706, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1703, -1102, 64.4, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472707, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1682, -1123, 63.4, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472708, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1676, -1144, 60.9, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472709, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1676, -1176, 59.6, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472710, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1686, -1197, 60.2, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472711, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1703, -1225, 60.1, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472712, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1717, -1246, 60.9, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472713, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1775, -1100, 65.6, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472714, 45085, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1800, -1125, 60.4, 1, 60, 5, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472715, 45098, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1789.5, -1252, 60.1, 1.2, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);

-- 27144 The Reckoning could be taken before Sylvanas had sent the player away (27089, 27090). After it she is invisible for the player and 27090 could not be handed in. The Reckoning is the end of the story, "your performance was admirable"
UPDATE `quest_template_addon` SET `PrevQuestID`=27090 WHERE `ID`=27144 AND `PrevQuestID`=0;

-- ################ Arathi Highlands, achievement 4896 ################
-- 26628 Death From Below: Shakes O'Breen's script still asked for the retired quest 667
UPDATE `smart_scripts` SET `event_param1`=26628 WHERE `entryorguid`=2610 AND `source_type`=0 AND `id`=0 AND `event_param1`=667;
UPDATE `smart_scripts` SET `action_param1`=26628 WHERE `entryorguid`=2610 AND `source_type`=0 AND `id`=1 AND `action_param1`=667;
UPDATE `smart_scripts` SET `event_param1`=26628 WHERE `entryorguid`=2610 AND `source_type`=0 AND `id`=3 AND `event_param1`=667;
UPDATE `smart_scripts` SET `action_param1`=26628 WHERE `entryorguid`=261000 AND `source_type`=9 AND `id`=13 AND `action_param1`=667;

-- 26628: Shakes keeps the quest mark during the fight (the credit goes to everybody with the quest near the cannon, so a second player can join). He does not start a second fight while the first one goes on
DELETE FROM `smart_scripts` WHERE `entryorguid`=2610 AND `source_type`=0 AND `id`=4;
UPDATE `smart_scripts` SET `link`=0, `event_param1`=0, `action_type`=8, `action_param1`=2, `comment`='Shakes O''Breen - On Quest ''Death From Below'' Taken - Set Reactstate Aggressive' WHERE `entryorguid`=2610 AND `source_type`=0 AND `id`=3;

-- 26050 Goggle Boggle (was 665): Professor Phizzlethorpe had his lines but no script. Way and two Vengeful Surges as in the old escort quest
-- Nobody else can take the quest while the professor is on his way: that would begin the way again and take the credit from the first player
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2768;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2768 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2768, 0, 0, 1, 19, 0, 100, 512, 26050, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Quest ''Goggle Boggle'' Taken - Say Line 0'),
(2768, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 2, 113, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Quest ''Goggle Boggle'' Taken - Set Faction 113'),
(2768, 0, 2, 15, 61, 0, 100, 512, 0, 0, 0, 0, 0, 53, 0, 2768, 0, 26050, 0, 1, 7, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Quest ''Goggle Boggle'' Taken - Start Waypoint'),
(2768, 0, 3, 4, 40, 0, 100, 512, 5, 2768, 0, 0, 0, 54, 9000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint 5 Reached - Pause Waypoint'),
(2768, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 276800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint 5 Reached - Run Script'),
(2768, 0, 5, 6, 40, 0, 100, 512, 8, 2768, 0, 0, 0, 54, 38000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint 8 Reached - Pause Waypoint'),
(2768, 0, 6, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 276801, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint 8 Reached - Run Script'),
(2768, 0, 7, 0, 40, 0, 100, 512, 15, 2768, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint 15 Reached - Say Line 7'),
(2768, 0, 8, 9, 58, 0, 100, 512, 0, 2768, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint Finished - Say Line 8'),
(2768, 0, 9, 10, 61, 0, 100, 512, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint Finished - Set Run Off'),
(2768, 0, 10, 11, 61, 0, 100, 512, 0, 0, 0, 0, 0, 2, 120, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Waypoint Finished - Set Faction 120'),
(2768, 0, 11, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0.1, 'Professor Phizzlethorpe - On Waypoint Finished - Set Orientation'),
(2768, 0, 12, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Aggro - Say Line 4'),
(2768, 0, 13, 16, 11, 0, 100, 512, 0, 0, 0, 0, 0, 2, 120, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Respawn - Set Faction 120'),
(2768, 0, 14, 0, 6, 0, 100, 512, 0, 0, 0, 0, 0, 6, 26050, 0, 0, 0, 0, 0, 18, 100, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Just Died - Fail Quest ''Goggle Boggle'''),
(2768, 0, 15, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Quest ''Goggle Boggle'' Taken - Remove Npc Flag Questgiver (the end of the way gives it back)'),
(2768, 0, 16, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 82, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Respawn - Add Npc Flag Questgiver');
DELETE FROM `smart_scripts` WHERE `entryorguid`=276800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(276800, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Say Line 1'),
(276800, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 18, 30, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Say Line 2');
DELETE FROM `smart_scripts` WHERE `entryorguid`=276801 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(276801, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Say Line 3'),
(276801, 9, 1, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 12, 2776, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -2052.96, -2142.49, 20.2, 5.5, 'Professor Phizzlethorpe - On Script - Summon Creature ''Vengeful Surge'''),
(276801, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 2776, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -2055.5, -2140.8, 20.5, 5.5, 'Professor Phizzlethorpe - On Script - Summon Creature ''Vengeful Surge'''),
(276801, 9, 3, 0, 0, 0, 100, 0, 18000, 18000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Say Line 5'),
(276801, 9, 4, 0, 0, 0, 100, 0, 10000, 10000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Say Line 6'),
(276801, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Professor Phizzlethorpe - On Script - Set Run On');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2776;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2776 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2776, 0, 1, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Vengeful Surge - On Just Summoned - Start Attacking Summoner');
DELETE FROM `waypoints` WHERE `entry`=2768;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(2768, 1, -2077.73, -2091.17, 9.49, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 2, -2077.99, -2105.33, 13.24, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 3, -2074.6, -2109.67, 14.24, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 4, -2076.6, -2117.46, 16.67, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 5, -2073.51, -2123.46, 18.42, NULL, 0, 0, 0, 'Professor Phizzlethorpe - 26050'),
(2768, 6, -2066.6, -2131.85, 21.56, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 7, -2053.85, -2143.19, 20.31, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 8, -2043.49, -2153.73, 20.2, NULL, 0, 0, 0, 'Professor Phizzlethorpe - 26050'),
(2768, 9, -2053.85, -2143.19, 20.31, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 10, -2066.6, -2131.85, 21.56, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 11, -2073.51, -2123.46, 18.42, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 12, -2076.6, -2117.46, 16.67, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 13, -2074.6, -2109.67, 14.24, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 14, -2077.99, -2105.33, 13.24, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 15, -2077.73, -2091.17, 9.49, NULL, 0, 0, 1, 'Professor Phizzlethorpe - 26050'),
(2768, 16, -2066.5, -2086, 8.97, NULL, 0, 0, 0, 'Professor Phizzlethorpe - 26050');

-- 26116 Kinelory Strikes (was 660): Kinelory had no script for the escort to the apothecary's camp and back. Way and lines as in the old escort quest. Nobody else can take the quest while she is on her way
DELETE FROM `creature_text` WHERE `CreatureID`=2713;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(2713, 0, 0, 'Well then, let''s get this started. The longer we''re here, the more damage the undead could be doing back in Hillsbrad.', 12, 0, 100, 0, 0, 0, 0, 816, 0, 'Kinelory - 816'),
(2713, 1, 0, 'Alright, this is where we really have to be on our paws. Be ready!', 12, 0, 100, 0, 0, 0, 0, 817, 0, 'Kinelory - 817'),
(2713, 2, 0, 'Watch my rear! I''ll see what I can find in all this junk...', 12, 0, 100, 0, 0, 0, 0, 818, 0, 'Kinelory - 818'),
(2713, 3, 0, '%s begins rummaging through the apothecary''s belongings.', 16, 0, 100, 0, 0, 0, 0, 819, 0, 'Kinelory - 819'),
(2713, 4, 0, 'Found something... I think.', 12, 0, 100, 0, 0, 0, 0, 820, 0, 'Kinelory - 820'),
(2713, 5, 0, 'I bet Quae''ll think this is important. She''s pretty knowledgeable about these things--no expert, but knowledgeable.', 12, 0, 100, 0, 0, 0, 0, 821, 0, 'Kinelory - 821'),
(2713, 6, 0, 'Okay, let''s get out of here quick quick! Try and keep up. I''m going to make a break for it.', 12, 0, 100, 0, 0, 0, 0, 822, 0, 'Kinelory - 822'),
(2713, 7, 0, 'We made it! Quae, we made it!', 12, 0, 100, 0, 0, 0, 0, 892, 0, 'Kinelory - 892'),
(2713, 8, 0, '%s hands her pack to Quae.', 16, 0, 100, 0, 0, 0, 0, 891, 0, 'Kinelory - 891'),
(2713, 9, 0, 'Attack me if you will, but you won''t stop me from getting back to Quae.', 12, 0, 100, 0, 0, 0, 0, 897, 0, 'Kinelory - 897');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2713;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2713 AND `source_type`=0 AND `id` IN (2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2713, 0, 2, 3, 19, 0, 100, 512, 26116, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Quest ''Kinelory Strikes'' Taken - Say Line 0'),
(2713, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 19, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Quest ''Kinelory Strikes'' Taken - Remove Flag Immune To NPC''s'),
(2713, 0, 4, 17, 61, 0, 100, 512, 0, 0, 0, 0, 0, 53, 0, 2713, 0, 26116, 0, 1, 7, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Quest ''Kinelory Strikes'' Taken - Start Waypoint'),
(2713, 0, 5, 6, 40, 0, 100, 512, 10, 2713, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint 10 Reached - Say Line 1'),
(2713, 0, 6, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 54, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint 10 Reached - Pause Waypoint'),
(2713, 0, 7, 8, 40, 0, 100, 512, 17, 2713, 0, 0, 0, 54, 14000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint 17 Reached - Pause Waypoint'),
(2713, 0, 8, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 271300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint 17 Reached - Run Script'),
(2713, 0, 9, 0, 40, 0, 100, 512, 32, 2713, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint 32 Reached - Say Line 7'),
(2713, 0, 10, 11, 58, 0, 100, 512, 0, 2713, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint Finished - Say Line 8'),
(2713, 0, 11, 12, 61, 0, 100, 512, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint Finished - Set Run Off'),
(2713, 0, 12, 13, 61, 0, 100, 512, 0, 0, 0, 0, 0, 18, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Waypoint Finished - Set Flag Immune To NPC''s'),
(2713, 0, 13, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 3.1, 'Kinelory - On Waypoint Finished - Set Orientation'),
(2713, 0, 14, 0, 4, 0, 50, 0, 0, 0, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Aggro - Say Line 9'),
(2713, 0, 15, 0, 6, 0, 100, 512, 0, 0, 0, 0, 0, 6, 26116, 0, 0, 0, 0, 0, 18, 100, 0, 0, 0, 0, 0, 0, 'Kinelory - On Just Died - Fail Quest ''Kinelory Strikes'''),
(2713, 0, 16, 18, 11, 0, 100, 512, 0, 0, 0, 0, 0, 18, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Respawn - Set Flag Immune To NPC''s'),
(2713, 0, 17, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Quest ''Kinelory Strikes'' Taken - Remove Npc Flag Questgiver (the end of the way gives it back)'),
(2713, 0, 18, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 82, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Respawn - Add Npc Flag Questgiver');
DELETE FROM `smart_scripts` WHERE `entryorguid`=271300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(271300, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Say Line 2'),
(271300, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Say Line 3'),
(271300, 9, 2, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Say Line 4'),
(271300, 9, 3, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Say Line 5'),
(271300, 9, 4, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Say Line 6'),
(271300, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kinelory - On Script - Set Run On');
DELETE FROM `waypoints` WHERE `entry`=2713;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(2713, 1, -1416.91, -3044.12, 36.21, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 2, -1408.43, -3051.35, 37.79, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 3, -1399.45, -3069.2, 31.25, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 4, -1400.28, -3083.14, 27.06, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 5, -1405.3, -3096.72, 26.36, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 6, -1406.12, -3105.95, 24.82, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 7, -1417.41, -3106.8, 16.61, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 8, -1433.06, -3101.55, 12.56, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 9, -1439.86, -3086.36, 12.29, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 10, -1450.48, -3065.16, 12.58, NULL, 0, 0, 0, 'Kinelory - 26116'),
(2713, 11, -1456.15, -3055.53, 12.54, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 12, -1459.41, -3035.16, 12.11, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 13, -1472.47, -3034.18, 12.44, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 14, -1495.57, -3034.48, 12.55, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 15, -1524.91, -3035.47, 13.15, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 16, -1549.05, -3037.77, 12.98, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 17, -1555.69, -3028.02, 13.64, NULL, 0, 0, 0, 'Kinelory - 26116'),
(2713, 18, -1551.19, -3037.78, 12.96, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 19, -1584.6, -3048.77, 13.67, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 20, -1602.14, -3042.82, 15.12, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 21, -1610.68, -3027.42, 17.22, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 22, -1601.65, -3007.97, 24.65, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 23, -1581.05, -2992.32, 30.85, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 24, -1559.95, -2979.51, 34.3, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 25, -1536.51, -2969.78, 32.64, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 26, -1511.81, -2961.09, 29.12, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 27, -1484.83, -2960.87, 32.54, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 28, -1458.23, -2966.8, 40.52, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 29, -1440.2, -2971.2, 43.15, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 30, -1427.85, -2989.15, 38.09, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 31, -1420.27, -3008.91, 35.01, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 32, -1427.4, -3032, 32.4, NULL, 0, 0, 1, 'Kinelory - 26116'),
(2713, 33, -1427.4, -3035.17, 32.26, NULL, 0, 0, 0, 'Kinelory - 26116');

-- 26116 follows 26114 Quae Trusts You, which is handed in to Kinelory. Without this order the escort could be taken first, and Kinelory did not take 26114 while she was on her way
UPDATE `quest_template_addon` SET `PrevQuestID`=26114 WHERE `ID`=26116 AND `PrevQuestID`=0;

-- ################ The Hinterlands, achievement 4897 ################
-- 26532 (Alliance) and 26419 (Horde) Shadra the Venom Queen: Shadra did not exist. The lookouts call her with the quest (or when a player with the quest comes back), she climbs out of the lake and attacks. Two helpers of the own side come when the fight begins.
-- ESTIMATE: shore north-west of the lookouts (floor heights measured), helpers by their names and factions (43213 Wildhammer Spirithunter, 43016 Deathstalker Bodychopper). SIMPLER: Gryphon Master Talonaxe does not come himself
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43298;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43298 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43298, 0, 0, 0, 19, 0, 100, 512, 26532, 0, 0, 0, 0, 12, 43007, 4, 300000, 0, 0, 0, 8, 0, 0, 0, -362, -2893, 66.6, 5.2, 'Wildhammer Lookout - On Quest ''Shadra the Venom Queen'' Taken - Summon Creature ''Shadra'''),
(43298, 0, 1, 0, 10, 0, 100, 512, 1, 25, 20000, 20000, 1, 12, 43007, 4, 300000, 0, 0, 0, 8, 0, 0, 0, -362, -2893, 66.6, 5.2, 'Wildhammer Lookout - Out Of Combat LoS - Summon Creature ''Shadra''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43298 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 43298, 0, 0, 29, 1, 43007, 200, 0, 1, 0, 0, '', 'Wildhammer Lookout - call Shadra only when she is not there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=43298 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 43298, 0, 0, 29, 1, 43007, 200, 0, 1, 0, 0, '', 'Wildhammer Lookout - call Shadra only when she is not there and the player is on the quest'),
(22, 2, 43298, 0, 0, 9, 0, 26532, 0, 0, 0, 0, 0, '', 'Wildhammer Lookout - call Shadra only when she is not there and the player is on the quest');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43299;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43299 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43299, 0, 0, 0, 19, 0, 100, 512, 26419, 0, 0, 0, 0, 12, 43007, 4, 300000, 0, 0, 0, 8, 0, 0, 0, -362, -2893, 66.6, 5.2, 'Deathstalker Lookout - On Quest ''Shadra the Venom Queen'' Taken - Summon Creature ''Shadra'''),
(43299, 0, 1, 0, 10, 0, 100, 512, 1, 25, 20000, 20000, 1, 12, 43007, 4, 300000, 0, 0, 0, 8, 0, 0, 0, -362, -2893, 66.6, 5.2, 'Deathstalker Lookout - Out Of Combat LoS - Summon Creature ''Shadra''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43299 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 43299, 0, 0, 29, 1, 43007, 200, 0, 1, 0, 0, '', 'Deathstalker Lookout - call Shadra only when she is not there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=43299 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 43299, 0, 0, 29, 1, 43007, 200, 0, 1, 0, 0, '', 'Deathstalker Lookout - call Shadra only when she is not there and the player is on the quest'),
(22, 2, 43299, 0, 0, 9, 0, 26419, 0, 0, 0, 0, 0, '', 'Deathstalker Lookout - call Shadra only when she is not there and the player is on the quest');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43007;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43007 AND `source_type`=0 AND `id` IN (3, 4, 5, 6, 7, 8);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43007, 0, 3, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 69, 1, 0, 1, 0, 0, 0, 8, 0, 0, 0, -345, -2917, 76.7, 0, 'Shadra - On Just Summoned - Move To Shore'),
(43007, 0, 4, 0, 34, 0, 100, 512, 8, 1, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Shadra - On Shore Reached - Start Attacking'),
(43007, 0, 5, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 12, 43213, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -341, -2922, 77.1, 1.8, 'Shadra - On Aggro - Summon Creature ''Wildhammer Spirithunter'' (No Repeat)'),
(43007, 0, 6, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 12, 43213, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -338.5, -2925, 77, 1.8, 'Shadra - On Aggro - Summon Creature ''Wildhammer Spirithunter'' (No Repeat)'),
(43007, 0, 7, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 12, 43016, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -341, -2922, 77.1, 1.8, 'Shadra - On Aggro - Summon Creature ''Deathstalker Bodychopper'' (No Repeat)'),
(43007, 0, 8, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 12, 43016, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -338.5, -2925, 77, 1.8, 'Shadra - On Aggro - Summon Creature ''Deathstalker Bodychopper'' (No Repeat)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=43007 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 6, 43007, 0, 0, 6, 0, 469, 0, 0, 0, 0, 0, '', 'Shadra - helpers of the player''s side');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=7 AND `SourceEntry`=43007 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 7, 43007, 0, 0, 6, 0, 469, 0, 0, 0, 0, 0, '', 'Shadra - helpers of the player''s side');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=8 AND `SourceEntry`=43007 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 8, 43007, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Shadra - helpers of the player''s side');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=9 AND `SourceEntry`=43007 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 9, 43007, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Shadra - helpers of the player''s side');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43213;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43213 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43213, 0, 2, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Wildhammer Spirithunter - On Just Summoned - Start Attacking Shadra');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43016;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43016 AND `source_type`=0 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43016, 0, 4, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Bodychopper - On Just Summoned - Start Attacking Shadra');

-- 27626 The Highvale Documents: the three documents (objects 205890-205892 with the loot 61972-61974) were not spawned. Places: quest map, floor heights measured
DELETE FROM `gameobject` WHERE `guid` IN (472006, 472007, 472008);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472006, 205890, 0, 0, 0, 1, 0, 1, 169, 0, -1, 285, -2675, 120, 2, 0, 0, 0.841471, 0.540302, 60, 255, 1, '', 0),
(472007, 205891, 0, 0, 0, 1, 0, 1, 169, 0, -1, 265, -2804, 125.2, 1, 0, 0, 0.479426, 0.877583, 60, 255, 1, '', 0),
(472008, 205892, 0, 0, 0, 1, 0, 1, 169, 0, -1, 218, -2716, 121.7, 2.5, 0, 0, 0.948985, 0.315322, 60, 255, 1, '', 0);

-- ################ Wetlands, achievement 4898 ################
-- 25939 For Peat's Sake: the Blessed Floodlily (spell 77571) found no target, the fires gave no credit. An extinguished fire burns again after a minute
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=77571 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 77571, 0, 0, 31, 0, 3, 41628, 0, 0, 0, 0, '', 'Water Burst - target Marsh Fire Bunny');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41628;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41628 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41628, 0, 0, 1, 8, 0, 100, 0, 77571, 0, 0, 0, 0, 33, 41628, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Marsh Fire Bunny - On Spellhit ''Water Burst'' - Quest Credit ''For Peat''s Sake'''),
(41628, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 500, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Marsh Fire Bunny - On Spellhit ''Water Burst'' - Despawn In 500 ms');

-- 26128 The Battle of Thandol Span: Calamoth Ashbeard did not exist. Thargas Anvilmar calls him with the quest (or when a player with the quest comes back), he waits at the broken end of the bridge. SIMPLER: Thargas stays in Dun Modr
-- ESTIMATE: place at the end of the bridge towards the point of the quest map (floor height measured)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42160;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42160 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42160, 0, 0, 0, 19, 0, 100, 512, 26128, 0, 0, 0, 0, 12, 41522, 4, 600000, 0, 0, 0, 8, 0, 0, 0, -2418, -2503, 83.1, 3.1, 'Thargas Anvilmar - On Quest ''The Battle of Thandol Span'' Taken - Summon Creature ''Calamoth Ashbeard'''),
(42160, 0, 1, 0, 10, 0, 100, 512, 1, 25, 20000, 20000, 1, 12, 41522, 4, 600000, 0, 0, 0, 8, 0, 0, 0, -2418, -2503, 83.1, 3.1, 'Thargas Anvilmar - Out Of Combat LoS - Summon Creature ''Calamoth Ashbeard''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=42160 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 42160, 0, 0, 29, 1, 41522, 300, 0, 1, 0, 0, '', 'Thargas Anvilmar - call Calamoth Ashbeard only when he is not there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=42160 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 42160, 0, 0, 29, 1, 41522, 300, 0, 1, 0, 0, '', 'Thargas Anvilmar - call Calamoth Ashbeard only when he is not there and the player is on the quest'),
(22, 2, 42160, 0, 0, 9, 0, 26128, 0, 0, 0, 0, 0, '', 'Thargas Anvilmar - call Calamoth Ashbeard only when he is not there and the player is on the quest');

-- ################ Hillsbrad Foothills, achievement 4895 ################
-- 28138 Human Infestation: the shackles (spell 88797) did nothing. A webbed human below half of the health is captured now and follows the player (spells 88793 and 88800). ESTIMATE: 50 percent for "weakened"
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2269;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2269 AND `source_type`=0 AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2269, 0, 10, 11, 8, 0, 100, 0, 88797, 0, 3000, 3000, 0, 33, 47697, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Miner - On Spellhit ''Shackles'' - Quest Credit ''Human Infestation'''),
(2269, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 88793, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Miner - On Spellhit ''Shackles'' - Invoker Cast ''Captured Hillsbrad Human'''),
(2269, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Miner - On Spellhit ''Shackles'' - Despawn In 100 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=2269 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2269, 0, 0, 38, 1, 50, 4, 0, 0, 0, 0, '', 'Hillsbrad Miner - captured only at 50 percent health or less');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2270;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2270 AND `source_type`=0 AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2270, 0, 10, 11, 8, 0, 100, 0, 88797, 0, 3000, 3000, 0, 33, 47697, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Sentry - On Spellhit ''Shackles'' - Quest Credit ''Human Infestation'''),
(2270, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 88793, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Sentry - On Spellhit ''Shackles'' - Invoker Cast ''Captured Hillsbrad Human'''),
(2270, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Sentry - On Spellhit ''Shackles'' - Despawn In 100 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=2270 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2270, 0, 0, 38, 1, 50, 4, 0, 0, 0, 0, '', 'Hillsbrad Sentry - captured only at 50 percent health or less');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2503;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2503 AND `source_type`=0 AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2503, 0, 10, 11, 8, 0, 100, 0, 88797, 0, 3000, 3000, 0, 33, 47697, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Foreman - On Spellhit ''Shackles'' - Quest Credit ''Human Infestation'''),
(2503, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 88800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Foreman - On Spellhit ''Shackles'' - Invoker Cast ''Captured Hillsbrad Human'''),
(2503, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Foreman - On Spellhit ''Shackles'' - Despawn In 100 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=2503 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2503, 0, 0, 38, 1, 50, 4, 0, 0, 0, 0, '', 'Hillsbrad Foreman - captured only at 50 percent health or less');

-- 28156 Deep Mine Rescue: Dumass stayed in the web. He follows the player to Captain Keyton now, the arrival gives the credit. After ten minutes he is back in the web
DELETE FROM `creature_text` WHERE `CreatureID`=47681;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47681, 0, 0, 'THANKS FOR RESCUING ME!', 12, 0, 100, 0, 0, 0, 0, 48072, 0, 'Dumass - 48072'),
(47681, 1, 0, 'I USED TO BE A FARMER!', 12, 0, 100, 0, 0, 0, 0, 48069, 0, 'Dumass - 48069'),
(47681, 1, 1, 'WHEN I WOKE UP I SAW THE BANSHEE QUEEN TALKING TO A BIG BROWN ORC!', 12, 0, 100, 0, 0, 0, 0, 48073, 0, 'Dumass - 48073'),
(47681, 1, 2, 'HOW DID ALL THESE PEOPLE GET IN HERE?!?', 12, 0, 100, 0, 0, 0, 0, 48066, 0, 'Dumass - 48066'),
(47681, 1, 3, 'WHO ARE OUR FRIENDS?', 12, 0, 100, 0, 0, 0, 0, 48074, 0, 'Dumass - 48074'),
(47681, 1, 4, 'WERE YOU IN SILVERPINE WHEN THE BANSHEE QUEEN KILLED ALL OF THE WORGEN!?', 12, 0, 100, 0, 0, 0, 0, 48075, 0, 'Dumass - 48075'),
(47681, 2, 0, 'YAY! CAPTAIN I AM BACK! HOORAY!', 12, 0, 100, 0, 0, 0, 0, 48060, 0, 'Dumass - 48060');
DELETE FROM `creature_text` WHERE `CreatureID`=47554;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47554, 0, 0, 'Wow, yea, that''s great. I''m SO HAPPY to see that $P helped you out of the mine, postponing your tragic and inevitable death. Now why don''t you scurry along now. I hear Tarren Mill is looking for Forsaken just like you, Dumass.', 12, 0, 100, 0, 0, 0, 0, 48061, 0, 'Captain Keyton - 48061');
UPDATE `creature` SET `spawntimesecs`=30 WHERE `guid`=323654 AND `id`=47681;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47681;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47681 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47681, 0, 0, 1, 19, 0, 100, 512, 28156, 0, 0, 0, 0, 28, 87969, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Remove Aura ''Paralyzing Poison'''),
(47681, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Remove Npc Flag Questgiver'),
(47681, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Say Line 0'),
(47681, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 29, 2, 180, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Start Follow Invoker'),
(47681, 0, 4, 5, 61, 0, 100, 512, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Store Targetlist'),
(47681, 0, 5, 6, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Set Event Phase 1'),
(47681, 0, 6, 7, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 1, 600000, 600000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Create Timed Event 1'),
(47681, 0, 7, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 2, 25000, 25000, 25000, 25000, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Quest ''Deep Mine Rescue'' Taken - Create Timed Event 2'),
(47681, 0, 8, 0, 59, 0, 100, 512, 1, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Timed Event 1 - Despawn Instant'),
(47681, 0, 9, 0, 59, 1, 100, 512, 2, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Timed Event 2 - Say Line 1 (Phase 1)'),
(47681, 0, 10, 11, 60, 1, 100, 512, 1000, 1000, 1000, 1000, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Update - Set Event Phase 2 (Captain Keyton is near) (Phase 1)'),
(47681, 0, 11, 12, 61, 0, 100, 512, 0, 0, 0, 0, 0, 15, 28156, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Dumass - On Update - Quest Credit ''Deep Mine Rescue'' (Captain Keyton is near)'),
(47681, 0, 12, 13, 61, 0, 100, 512, 0, 0, 0, 0, 0, 29, 3, 90, 0, 0, 0, 0, 19, 47554, 30, 0, 0, 0, 0, 0, 'Dumass - On Update - Start Follow Captain Keyton'),
(47681, 0, 13, 14, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Update - Say Line 2'),
(47681, 0, 14, 15, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 3, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Update - Create Timed Event 3'),
(47681, 0, 15, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 15000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Update - Despawn In 15000 ms'),
(47681, 0, 16, 0, 59, 0, 100, 512, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 47554, 30, 0, 0, 0, 0, 0, 'Dumass - On Timed Event 3 - Say Line 0 (Captain Keyton)'),
(47681, 0, 17, 18, 11, 0, 100, 512, 0, 0, 0, 0, 0, 82, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Respawn - Add Npc Flag Questgiver'),
(47681, 0, 18, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dumass - On Respawn - Set Event Phase 0');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=47681 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 47681, 0, 0, 29, 1, 47554, 12, 0, 0, 0, 0, '', 'Dumass - arrival only within 12 yards of Captain Keyton');

-- 28192 No One Here Gets Out Alive: the view of the Sludge Fields never came. SIMPLER than the original: no camera flight, the warden shows the situation from his place (text 48139), then the original spell 89148 brings the player to the laboratory and gives the credit
DELETE FROM `creature_text` WHERE `CreatureID`=47781 AND `GroupID` IN (3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47781, 3, 0, '|cFFFFFFFFThere''s trouble at the Sludge Fields...|r', 42, 0, 100, 0, 0, 0, 0, 48139, 0, 'Warden Stillwater - 48139');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47781;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47781 AND `source_type`=0 AND `id` IN (3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47781, 0, 3, 4, 19, 0, 100, 512, 28192, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Quest ''No One Here Gets Out Alive'' Taken - Say Line 3'),
(47781, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 134, 89148, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Quest ''No One Here Gets Out Alive'' Taken - Invoker Cast ''Teleport to Sludge Fields Lab''');

-- 28324 Studies in Lethality: the lethality analyzer (spell 89752) drains the slime four times a second (spell 89756), every drain is one sample
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48136;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48136 AND `source_type`=0 AND `id` IN (10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48136, 0, 10, 0, 8, 0, 100, 0, 89756, 0, 0, 0, 0, 33, 48290, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blight Slime - On Spellhit ''Exhaustion'' - Quest Credit ''Studies in Lethality''');

-- 28345 *Gurgle* HELP! *Gurgle* and 28348 Stormpike Rendezvous: Kingslayer Orkus stood on Purgation Isle beside his two other spawns of the later quests. He belongs to the shore of Southshore (quest map of 28344, 28345, 28348, 28354).
-- Phase 224: he stands in the shallow water until 28345 is handed in. Phase 225: he stands on the shore until he flies to Purgation Isle (28375)
-- 28345: gossip option (broadcast text 48606), he walks to the shore and gives the credit. 28348: he tells the story, the lines of the original scene are told by him, no camera
DELETE FROM `phase_area` WHERE `AreaId`=271 AND `PhaseId` IN (169, 224, 225);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(271, 169, 'Ruins of Southshore - Default phase'),
(271, 224, 'Ruins of Southshore - Kingslayer Orkus in the water until quest 28345 is rewarded'),
(271, 225, 'Ruins of Southshore - Kingslayer Orkus on the shore after quest 28345 until quest 28375');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=224 AND `SourceEntry`=271 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 224, 271, 0, 0, 8, 0, 28345, 0, 0, 1, 0, 0, '', 'Ruins of Southshore - Phase 224 until quest 28345 is rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=225 AND `SourceEntry`=271 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 225, 271, 0, 0, 8, 0, 28345, 0, 0, 0, 0, 0, '', 'Ruins of Southshore - Phase 225 after quest 28345 is rewarded until quest 28375 is complete'),
(26, 225, 271, 0, 0, 8, 0, 28375, 0, 0, 1, 0, 0, '', 'Ruins of Southshore - Phase 225 after quest 28345 is rewarded until quest 28375 is complete'),
(26, 225, 271, 0, 0, 28, 0, 28375, 0, 0, 1, 0, 0, '', 'Ruins of Southshore - Phase 225 after quest 28345 is rewarded until quest 28375 is complete');
DELETE FROM `creature` WHERE `guid`=470329 AND `id`=48218;
DELETE FROM `creature` WHERE `guid` IN (472716, 472717);
DELETE FROM `creature_addon` WHERE `guid` IN (472716, 472717);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472716, 48218, 0, 0, 0, 1, 0, 1, 224, 0, -1, 0, 0, -931, -560, -1.9, 4.7, 1, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472717, 48218, 0, 0, 0, 1, 0, 1, 225, 0, -1, 0, 0, -929, -583, 1.6, 1.5, 30, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `creature_text` WHERE `CreatureID`=48218;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48218, 0, 0, 'I will not survive!$B$B*GULP*$B$BHELP ME!', 14, 0, 100, 0, 0, 0, 0, 48604, 1, 'Kingslayer Orkus - 48604'),
(48218, 1, 0, 'Your feet are touching the ground, Orkus. This is shallow water. Just stand up and walk to shore.', 12, 0, 100, 0, 0, 0, 0, 48605, 0, 'Kingslayer Orkus - 48605'),
(48218, 2, 0, 'Oh... OH! YES! Orkus has regained his senses! The foul human mage must have cursed Orkus'' mind. Quickly we must get to shore! Kasha is hurt!', 12, 0, 100, 0, 0, 0, 0, 48601, 0, 'Kingslayer Orkus - 48601'),
(48218, 3, 0, '|cFFFFFFFFI had just finished making use of the facilities on the docks when...|r', 42, 0, 100, 0, 0, 0, 0, 48624, 0, 'Kingslayer Orkus - 48624'),
(48218, 4, 0, 'Ugh, the lok''tar must have been cooking up a turd - which would explain the smell.', 12, 0, 100, 0, 0, 0, 0, 48625, 0, 'Kingslayer Orkus - 48625'),
(48218, 5, 0, '$B$B|cFFFFFFFFAs I emerged from the outhouse, I saw them! It should be noted that Orkus prefers silence when he is doing his duty.|r$B', 42, 0, 100, 0, 0, 0, 0, 48626, 0, 'Kingslayer Orkus - 48626'),
(48218, 6, 0, 'Oy, ''Linda, where are we meetin'' up with this Ivar Bloodfang fella? An'' what in Bronzebeard''s name is that terrible smell?', 12, 0, 100, 0, 0, 0, 0, 48635, 0, 'Kingslayer Orkus - 48635'),
(48218, 7, 0, 'They are massing at Purgation Isle, just west of us here, off the coast. We are to meet them there, general.', 12, 0, 100, 0, 0, 0, 0, 48639, 0, 'Kingslayer Orkus - 48639'),
(48218, 8, 0, 'As for the smell... *Balinda sniffs at the air* I think it''s coming from over there...', 12, 0, 100, 0, 0, 0, 0, 48640, 0, 'Kingslayer Orkus - 48640'),
(48218, 9, 0, 'You face Kingslayer Orkus now, dwarf!', 12, 0, 100, 0, 0, 0, 0, 48643, 0, 'Kingslayer Orkus - 48643'),
(48218, 10, 0, 'KASHA! Your master needs you!', 12, 0, 100, 0, 0, 0, 0, 48644, 0, 'Kingslayer Orkus - 48644'),
(48218, 11, 0, 'Let''s get outta here, ''Linda. We dun wanna draw any unwanted attention!', 12, 0, 100, 0, 0, 0, 0, 48646, 0, 'Kingslayer Orkus - 48646'),
(48218, 12, 0, 'TO PURGATION ISLE, KASHA! RIDE LIKE THUNDER!', 14, 0, 100, 0, 0, 0, 0, 48671, 1, 'Kingslayer Orkus - 48671'),
(48218, 13, 0, '|cFFFFFFFF$n, Orkus and Kasha flew off to Purgation Isle...|r', 42, 0, 100, 0, 0, 0, 0, 48675, 0, 'Kingslayer Orkus - 48675');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12430;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12430, 0, 0, 'Explain to Orkus that he is standing in shallow water.|TInterface\\GossipFrame\\GOSSIPGOSSIPICON.blp:32|t', 48606, 1, 1, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12430 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12430, 0, 0, 0, 9, 0, 28345, 0, 0, 0, 0, 0, '', 'Kingslayer Orkus - show option while quest 28345 is taken');
UPDATE `npc_text` SET `text0_0`='I will not survive!$B$B*GULP*$B$BHELP ME!', `text0_1`='I will not survive!$B$B*GULP*$B$BHELP ME!', `BroadcastTextID0`=48604, `Probability0`=1 WHERE `ID`=17476;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-472716 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-472716, 0, 0, 0, 1, 0, 100, 0, 8000, 20000, 40000, 70000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - Out of Combat - Say Line 0'),
(-472716, 0, 1, 2, 62, 0, 100, 512, 12430, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Close Gossip'),
(-472716, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Store Targetlist'),
(-472716, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(-472716, 0, 4, 5, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Say Line 2'),
(-472716, 0, 5, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 69, 1, 0, 1, 0, 0, 0, 8, 0, 0, 0, -929, -583, 1.6, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Move To Shore'),
(-472716, 0, 6, 7, 34, 0, 100, 512, 8, 1, 0, 0, 0, 15, 28345, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Shore Reached - Quest Credit ''*Gurgle* HELP! *Gurgle*'''),
(-472716, 0, 7, 8, 61, 0, 100, 512, 0, 0, 0, 0, 0, 15, 28345, 0, 0, 0, 0, 0, 18, 30, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Shore Reached - Quest Credit ''*Gurgle* HELP! *Gurgle*'' (players near)'),
(-472716, 0, 8, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 120000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Shore Reached - Despawn In 120000 ms'),
(-472716, 0, 9, 0, 11, 0, 100, 512, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Respawn - Add Npc Flag Gossip');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48218;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4821800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4821800, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 3'),
(4821800, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 4'),
(4821800, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 5'),
(4821800, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 6'),
(4821800, 9, 4, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 7'),
(4821800, 9, 5, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 8'),
(4821800, 9, 6, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 9'),
(4821800, 9, 7, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 10'),
(4821800, 9, 8, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Say Line 11'),
(4821800, 9, 9, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 15, 28348, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Script - Quest Credit ''Stormpike Rendezvous''');

-- 28375 The Road to Purgation: SIMPLER than the original: no flight on Kasha, the player is brought to Orkus on Purgation Isle at once
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48218;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48218 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48218, 0, 0, 1, 19, 0, 100, 512, 28348, 0, 0, 0, 0, 80, 4821800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''Stormpike Rendezvous'' Taken - Run Script'),
(48218, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 1, 43000, 43000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''Stormpike Rendezvous'' Taken - Create Timed Event 1'),
(48218, 0, 2, 0, 59, 0, 100, 512, 1, 0, 0, 0, 0, 15, 28348, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Timed Event 1 - Quest Credit ''Stormpike Rendezvous'''),
(48218, 0, 5, 6, 19, 0, 100, 512, 28375, 0, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''The Road to Purgation'' Taken - Say Line 12'),
(48218, 0, 6, 7, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 13, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''The Road to Purgation'' Taken - Say Line 13'),
(48218, 0, 7, 8, 61, 0, 100, 512, 0, 0, 0, 0, 0, 15, 28375, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''The Road to Purgation'' Taken - Quest Credit ''The Road to Purgation'''),
(48218, 0, 8, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 62, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, -1254, 433, 4.6, 4.2, 'Kingslayer Orkus - On Quest ''The Road to Purgation'' Taken - Teleport Invoker');

-- 28400 Heroes of the Horde!: the credit is given when the player brings the battle plans before High Warlord Cromush. SIMPLER than the original: Orkus' fight and the flight on Kasha are missing, the plans lie on the table (object 207143).
-- Kingslayer Orkus 48503 stood beside his other spawn on Purgation Isle. He belongs to the place where 28397 is handed in (quest map -1297,608), and he takes the quest there
UPDATE `creature` SET `position_x`=-1297, `position_y`=608, `position_z`=46.7, `orientation`=5.3 WHERE `guid`=470333 AND `id`=48503;
DELETE FROM `creature_questender` WHERE `id`=48503 AND `quest`=28397;
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (48503, 28397);

-- 28506 March of the Stormpike and 28616 Stormpike Apocalypse: SIMPLER than the originals: no camera flights, the lines of the scenes are shown while the player stands with Cromush, then the credit is given
DELETE FROM `creature_text` WHERE `CreatureID`=48545;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48545, 0, 0, 'What happened? What have you got in your hands there?', 12, 0, 100, 0, 0, 0, 0, 48797, 0, 'High Warlord Cromush - 48797'),
(48545, 1, 0, '%s reads the Alliance battle plan.', 16, 0, 100, 0, 0, 0, 0, 48798, 0, 'High Warlord Cromush - 48798'),
(48545, 2, 0, 'He... He died to get this here?', 12, 0, 100, 0, 0, 0, 0, 48799, 0, 'High Warlord Cromush - 48799'),
(48545, 3, 0, 'Do not mourn Orkus. He died with honor... with pride. He died a hero of the Horde.', 12, 0, 100, 0, 0, 0, 0, 48801, 0, 'High Warlord Cromush - 48801'),
(48545, 4, 0, 'From Lordaeron to Kalimdor, they will know his name and they will sing songs of glory, praising the fallen champion of the Horde.', 12, 0, 100, 0, 0, 0, 0, 48802, 0, 'High Warlord Cromush - 48802'),
(48545, 5, 0, 'Know that what you did will save hundreds, maybe thousands of lives. You are also a true hero of the Horde, $n.', 12, 0, 100, 0, 0, 0, 0, 48803, 0, 'High Warlord Cromush - 48803'),
(48545, 6, 0, '|cFFFFFFFFSofera''s Naze, the first of the four fingers of Hillsbrad.|r', 42, 0, 100, 0, 0, 0, 0, 48893, 0, 'High Warlord Cromush - 48893'),
(48545, 7, 0, '|cFFFFFFFFThe Stormpike have enlisted the help of SI:7 operatives. This is their scouting outpost.|r', 42, 0, 100, 0, 0, 0, 0, 48904, 0, 'High Warlord Cromush - 48904'),
(48545, 8, 0, '|cFFFFFFFFCorrahn''s Dagger, the second of the four fingers of Hillsbrad.|r', 42, 0, 100, 0, 0, 0, 0, 48901, 0, 'High Warlord Cromush - 48901'),
(48545, 9, 0, '|cFFFFFFFFThe Stormpike are using this as a forward base camp for their soldiers.|r', 42, 0, 100, 0, 0, 0, 0, 48906, 0, 'High Warlord Cromush - 48906'),
(48545, 10, 0, '|cFFFFFFFFThe Headland, the third of the four fingers of Hillsbrad.|r', 42, 0, 100, 0, 0, 0, 0, 48902, 0, 'High Warlord Cromush - 48902'),
(48545, 11, 0, '|cFFFFFFFFThey train their military here, teaching them new and exciting ways to kill us.|r', 42, 0, 100, 0, 0, 0, 0, 48907, 0, 'High Warlord Cromush - 48907'),
(48545, 12, 0, '|cFFFFFFFFGavin''s Naze, the fourth and final finger of Hillsbrad.|r', 42, 0, 100, 0, 0, 0, 0, 48903, 0, 'High Warlord Cromush - 48903'),
(48545, 13, 0, '|cFFFFFFFFMost well protected of the fingers. Their terrible siege engines are assembled here.|r', 42, 0, 100, 0, 0, 0, 0, 48908, 0, 'High Warlord Cromush - 48908'),
(48545, 14, 0, '|cFFFFFFFFTogether the fingers represent the grasp of Stormpike closing upon us. They must be destroyed.|r', 42, 0, 100, 0, 0, 0, 0, 48909, 0, 'High Warlord Cromush - 48909'),
(48545, 15, 0, 'LOK''TAR! HILLSBRAD IS OURS!', 14, 0, 100, 0, 0, 0, 0, 49255, 1, 'High Warlord Cromush - 49255');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4854501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4854501, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 6'),
(4854501, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 7'),
(4854501, 9, 2, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 8'),
(4854501, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 9'),
(4854501, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 10'),
(4854501, 9, 5, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 11'),
(4854501, 9, 6, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 12'),
(4854501, 9, 7, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 13, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 13'),
(4854501, 9, 8, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 14, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 14'),
(4854501, 9, 9, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 15, 28506, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Quest Credit ''March of the Stormpike''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4854502 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4854502, 9, 0, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 15, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 15'),
(4854502, 9, 1, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 15, 28616, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Quest Credit ''Stormpike Apocalypse''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48545;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48545 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48545, 0, 0, 1, 10, 0, 100, 512, 1, 30, 1000, 1000, 1, 15, 28400, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - Out Of Combat LoS - Quest Credit ''Heroes of the Horde!'''),
(48545, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4854500, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - Out Of Combat LoS - Run Script'),
(48545, 0, 4, 5, 19, 0, 100, 512, 28506, 0, 0, 0, 0, 80, 4854501, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Quest ''March of the Stormpike'' Taken - Run Script'),
(48545, 0, 5, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 5, 43000, 43000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Quest ''March of the Stormpike'' Taken - Create Timed Event 5'),
(48545, 0, 6, 0, 59, 0, 100, 512, 5, 0, 0, 0, 0, 15, 28506, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Timed Event 5 - Quest Credit ''March of the Stormpike'''),
(48545, 0, 8, 9, 19, 0, 100, 512, 28616, 0, 0, 0, 0, 80, 4854502, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Quest ''Stormpike Apocalypse'' Taken - Run Script'),
(48545, 0, 9, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 67, 9, 7000, 7000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Quest ''Stormpike Apocalypse'' Taken - Create Timed Event 9'),
(48545, 0, 10, 0, 59, 0, 100, 512, 9, 0, 0, 0, 0, 15, 28616, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Timed Event 9 - Quest Credit ''Stormpike Apocalypse''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48545 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 48545, 0, 0, 9, 0, 28400, 0, 0, 0, 0, 0, '', 'High Warlord Cromush - credit only for players on quest 28400 who carry the battle plans'),
(22, 1, 48545, 0, 0, 2, 0, 64307, 1, 0, 0, 0, 0, '', 'High Warlord Cromush - credit only for players on quest 28400 who carry the battle plans');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4854500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4854500, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 0'),
(4854500, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 1'),
(4854500, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 2'),
(4854500, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 3'),
(4854500, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 4'),
(4854500, 9, 5, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On Script - Say Line 5');

-- 28556 Breaking the Hand: the goblin pocket-nuke (spell 91085) asks for the spell focus 1704, the object 207214 was not spawned. Positions: the credit creatures 48862, 48864, 48865 and 48867, on the floor
DELETE FROM `gameobject` WHERE `guid` IN (472009, 472010, 472011, 472012);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472009, 207214, 0, 0, 0, 1, 0, 1, 169, 0, -1, 235.5, -850.5, 146.9, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472010, 207214, 0, 0, 0, 1, 0, 1, 169, 0, -1, -26.3, -550.6, 156.0, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472011, 207214, 0, 0, 0, 1, 0, 1, 169, 0, -1, -105, -287.2, 147.1, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(472012, 207214, 0, 0, 0, 1, 0, 1, 169, 0, -1, -105, -69.9, 147.1, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);

-- 28600 Matters of Loyalty: Drek'Thar comes out to speak with the player (original lines 49091-49100), then the credit is given. SIMPLER: he walks instead of sitting in his wheelchair with Captain Galvangar beside him. ESTIMATE: way from the point of the quest map to Voggah Deathgrip
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=13817;
DELETE FROM `smart_scripts` WHERE `entryorguid`=13817 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(13817, 0, 0, 0, 19, 0, 100, 512, 28600, 0, 0, 0, 0, 12, 48969, 3, 90000, 0, 0, 0, 8, 0, 0, 0, 377, -968, 109.6, 4.6, 'Voggah Deathgrip - On Quest ''Matters of Loyalty'' Taken - Summon Creature ''Drek''Thar''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=13817 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 13817, 0, 0, 29, 1, 48969, 60, 0, 1, 0, 0, '', 'Voggah Deathgrip - call Drek''Thar only when he is not there');
DELETE FROM `creature_text` WHERE `CreatureID`=48969;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48969, 0, 0, '%s coughs.', 16, 0, 100, 0, 0, 0, 0, 49090, 0, 'Drek''Thar - 49090'),
(48969, 1, 0, 'I... *cough* I have been alive for a very long time. In that time I have seen and done terrible things.', 12, 0, 100, 0, 0, 0, 0, 49091, 0, 'Drek''Thar - 49091'),
(48969, 2, 0, 'Things that still keep me awake at night.', 12, 0, 100, 0, 0, 0, 0, 49092, 0, 'Drek''Thar - 49092'),
(48969, 3, 0, 'But these terrible things that I have done and the people that I have harmed - I know them... I face them... and I feel remorse for them.', 12, 0, 100, 0, 0, 0, 0, 49093, 0, 'Drek''Thar - 49093'),
(48969, 4, 0, 'But the Forsaken. *cough* What do they feel?', 12, 0, 100, 0, 0, 0, 0, 49094, 0, 'Drek''Thar - 49094'),
(48969, 5, 0, 'They ravage the land and destroy everything that they touch. How many lives have been lost to their vile poisons?', 12, 0, 100, 0, 0, 0, 0, 49095, 0, 'Drek''Thar - 49095'),
(48969, 6, 0, 'How many innocents have fallen before the Forsaken war machine?', 12, 0, 100, 0, 0, 0, 0, 49096, 0, 'Drek''Thar - 49096'),
(48969, 7, 0, 'Countless... countless lives... *cough*', 12, 0, 100, 0, 0, 0, 0, 49097, 0, 'Drek''Thar - 49097'),
(48969, 8, 0, 'Yes... I have done terrible things, but nothing could ever be as terrible as lending aid to the Forsaken.', 12, 0, 100, 0, 0, 0, 0, 49098, 0, 'Drek''Thar - 49098'),
(48969, 9, 0, 'You go back to that spineless orc who would not come see me and you tell him that the Frostwolf clan will not aid the Forsaken. Not now, not ever!', 12, 0, 100, 0, 0, 0, 0, 49099, 0, 'Drek''Thar - 49099'),
(48969, 10, 0, 'BEGONE!', 14, 0, 100, 0, 0, 0, 0, 49100, 1, 'Drek''Thar - 49100');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48969;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48969 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48969, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 373.5, -997, 109.4, 0, 'Drek''Thar - On Just Summoned - Move To Voggah Deathgrip'),
(48969, 0, 1, 2, 34, 0, 100, 512, 8, 1, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 4.5, 'Drek''Thar - On Point Reached - Set Orientation'),
(48969, 0, 2, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4896900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Point Reached - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4896900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4896900, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 0'),
(4896900, 9, 1, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 1'),
(4896900, 9, 2, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 2'),
(4896900, 9, 3, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 3'),
(4896900, 9, 4, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 4'),
(4896900, 9, 5, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 5'),
(4896900, 9, 6, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 6'),
(4896900, 9, 7, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 7'),
(4896900, 9, 8, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 8'),
(4896900, 9, 9, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 9'),
(4896900, 9, 10, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Say Line 10'),
(4896900, 9, 11, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 15, 28600, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Quest Credit ''Matters of Loyalty'''),
(4896900, 9, 12, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Drek''Thar - On Script - Despawn Instant');

-- 28635 A Haunting in Hillsbrad: the quest asks to reach an area, area trigger 6571 at its place had no quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6571;
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES (6571, 28635); -- A Haunting in Hillsbrad

-- 28329 Angry Scrubbing Bubbles and 28355 Terrible Little Creatures: these quests (flag auto accept) begin with the monster itself, nobody can talk to it. The first kill of such a monster gives the quest now (28355: gnoll or shaman, both count)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48319;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48319 AND `source_type`=0 AND `id` IN (10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48319, 0, 10, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28329, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Angry Blight Slime - On Just Died - Offer Quest ''Angry Scrubbing Bubbles''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=48319 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 48319, 0, 0, 47, 0, 28329, 1, 0, 0, 0, 0, '', 'Angry Blight Slime - quest 28329 for the Horde from level 20 on, when it was never taken'),
(22, 11, 48319, 0, 0, 27, 0, 20, 3, 0, 0, 0, 0, '', 'Angry Blight Slime - quest 28329 for the Horde from level 20 on, when it was never taken'),
(22, 11, 48319, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Angry Blight Slime - quest 28329 for the Horde from level 20 on, when it was never taken');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2372;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2372 AND `source_type`=0 AND `id` IN (10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2372, 0, 10, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28355, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Gnoll - On Just Died - Offer Quest ''Terrible Little Creatures''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=2372 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2372, 0, 0, 47, 0, 28355, 1, 0, 0, 0, 0, '', 'Mudsnout Gnoll - quest 28355 for the Horde from level 20 on, when it was never taken'),
(22, 11, 2372, 0, 0, 27, 0, 20, 3, 0, 0, 0, 0, '', 'Mudsnout Gnoll - quest 28355 for the Horde from level 20 on, when it was never taken'),
(22, 11, 2372, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Mudsnout Gnoll - quest 28355 for the Horde from level 20 on, when it was never taken');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2373;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2373 AND `source_type`=0 AND `id` IN (10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2373, 0, 10, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28355, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Shaman - On Just Died - Offer Quest ''Terrible Little Creatures''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=2373 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2373, 0, 0, 47, 0, 28355, 1, 0, 0, 0, 0, '', 'Mudsnout Shaman - quest 28355 for the Horde from level 20 on, when it was never taken'),
(22, 11, 2373, 0, 0, 27, 0, 20, 3, 0, 0, 0, 0, '', 'Mudsnout Shaman - quest 28355 for the Horde from level 20 on, when it was never taken'),
(22, 11, 2373, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Mudsnout Shaman - quest 28355 for the Horde from level 20 on, when it was never taken');

-- 28375, 28400, 28587 and 28616 could be taken before the story reached them. Who took 28375 first lost Kingslayer Orkus and the rest of his story. Order: 28344, 28345, 28348, 28354, 28375, 28397, 28400, 28587, 28600, 28506, 28556, 28616
UPDATE `quest_template_addon` SET `PrevQuestID`=28354 WHERE `ID`=28375 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28397 WHERE `ID`=28400 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28400 WHERE `ID`=28587 AND `PrevQuestID`=0;
UPDATE `quest_template_addon` SET `PrevQuestID`=28556 WHERE `ID`=28616 AND `PrevQuestID`=0;
