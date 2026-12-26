-- Quests that nobody could finish in Dustwallow Marsh (achievements 4929, 4978), Stonetalon Mountains (4936, 4980), Southern Barrens (4937, 4981) and Northern Barrens (4933)
-- Creature guids 472550-472699, gameobject guids 471940-471999. The repairs were played in a simulator without forcing the credit; quest items from corpses could not be looted there, and nothing was seen in a real client yet

-- ################ Dustwallow Marsh, achievements 4929 and 4978 ################
-- The quests got new ids in Cataclysm. Scripts and gossip conditions still asked for the retired id, so the options never appeared and the scripts never started.
-- 27210 (was 11126), 27212 (was 11133), 27239 (was 11142): gossip options
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=8762 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 8762, 0, 0, 0, 9, 0, 27210, 0, 0, 0, 0, 0, '', 'Deserter Agitator - show option when quest 27210 is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=8782 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 8782, 0, 0, 0, 9, 0, 27239, 0, 0, 0, 0, 0, '', 'Cassa Crimsonwing - show option when quest 27239 is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=8851 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 8851, 0, 0, 0, 9, 0, 27212, 0, 0, 0, 0, 0, '', 'Theramore Guard - show leaflet option when quest 27212 is taken and the guard has no leaflet yet'),
(15, 8851, 0, 0, 0, 1, 1, 42246, 0, 0, 1, 0, 0, '', 'Theramore Guard - show leaflet option when quest 27212 is taken and the guard has no leaflet yet');

-- 27239: the survey spell 42295 (quest flight 724 and after 90 seconds the credit) works on its caster. Cassa cast it on herself, the player has to
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23704;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23704 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23704, 0, 0, 1, 62, 0, 100, 512, 8782, 0, 0, 0, 0, 134, 42295, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Cassa Crimsonwing - On Gossip Option 0 Selected - Invoker Cast ''Survey Alcaz Island''');

-- 27210: the agitator who attacks was still immune to players and could not be fought
DELETE FROM `smart_scripts` WHERE `entryorguid`=2360200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2360200, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Deserter Agitator - On Script - Set Faction 14'),
(2360200, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Deserter Agitator - On Script - Remove Flags Immune To Players & Immune To NPC''s'),
(2360200, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Deserter Agitator - On Script - Start Attacking');

-- 27212: the leaflet option of the guards did nothing. The player gives the leaflet (spell 42246, marks the guard for 2 minutes), the guard reads it and the credit is given
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=4979;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4979 AND `source_type`=0 AND `id` IN (3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4979, 0, 3, 4, 62, 0, 100, 512, 8851, 0, 0, 0, 0, 134, 42246, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Gossip Option 0 Selected - Invoker Cast ''Leaflet Given!'''),
(4979, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Gossip Option 0 Selected - Close Gossip'),
(4979, 0, 5, 6, 8, 0, 100, 512, 42246, 0, 0, 0, 0, 33, 4979, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Spellhit ''Leaflet Given!'' - Quest Credit ''Discrediting the Deserters'''),
(4979, 0, 6, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 497900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Spellhit ''Leaflet Given!'' - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=497900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(497900, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Script - Say Line 0'),
(497900, 9, 1, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Script - Say Line 1'),
(497900, 9, 2, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Theramore Guard - On Script - Say Line 2');

-- 27222 (was 11198) Take Down Tethyr!, 27261 (was 1273) Questioning Reethe, 27418 (was 1173) Challenge Overlord Mok'Morokk: scripts exist, only the quest id is old
UPDATE `smart_scripts` SET `event_param1`=27222 WHERE `entryorguid`=23905 AND `source_type`=0 AND `id`=0 AND `event_param1`=11198;
UPDATE `smart_scripts` SET `action_param1`=27222 WHERE `entryorguid`=23905 AND `source_type`=0 AND `id`=3 AND `action_param1`=11198;
UPDATE `smart_scripts` SET `action_param1`=27222 WHERE `entryorguid`=2389901 AND `source_type`=9 AND `id`=3 AND `action_param1`=11198;
UPDATE `smart_scripts` SET `action_param1`=27261 WHERE `entryorguid`=4983 AND `source_type`=0 AND `id`=0 AND `action_param1`=1273;
UPDATE `smart_scripts` SET `event_param1`=27261 WHERE `entryorguid`=4983 AND `source_type`=0 AND `id`=1 AND `event_param1`=1273;
UPDATE `smart_scripts` SET `action_param1`=27261 WHERE `entryorguid`=498001 AND `source_type`=9 AND `id`=0 AND `action_param1`=1273;
UPDATE `smart_scripts` SET `event_param1`=27418 WHERE `entryorguid`=4500 AND `source_type`=0 AND `id`=1 AND `event_param1`=1173;
UPDATE `smart_scripts` SET `action_param1`=27418 WHERE `entryorguid`=450001 AND `source_type`=9 AND `id`=4 AND `action_param1`=1173;

-- 27261: Paval Reethe dies at the end of every escort and was away for 5 minutes, Ogron came to an empty place with the next player and stayed there. ESTIMATE: 65 seconds, then the corpse is gone and the next escort is still on its way
UPDATE `creature` SET `spawntimesecs`=65 WHERE `guid`=297543 AND `id`=4980;

-- 27222: Tethyr reported his death to a spawn id of another database, so Major Mills never gave the credit. He is found by his entry now
UPDATE `smart_scripts` SET `target_type`=19, `target_param1`=23905, `target_param2`=200 WHERE `entryorguid`=23899 AND `source_type`=0 AND `id`=6 AND `target_type`=10;
UPDATE `smart_scripts` SET `target_type`=19, `target_param1`=23905, `target_param2`=200 WHERE `entryorguid`=2389901 AND `source_type`=9 AND `id`=5 AND `target_type`=10;

-- 27188 What's Haunting Witch Hill?: the apparition gives the information, credit 23861. It was only summoned for the retired quest 11180 and nothing gave the credit
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=23554 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 23554, 0, 0, 9, 0, 27188, 0, 0, 0, 0, 0, '', 'Risen Spirit - summon Restless Apparition only for players on ''What''s Haunting Witch Hill?''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=23555 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 23555, 0, 0, 9, 0, 27188, 0, 0, 0, 0, 0, '', 'Risen Husk - summon Restless Apparition only for players on ''What''s Haunting Witch Hill?''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=23555 AND `SourceId`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23554;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23554 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23554, 0, 3, 0, 6, 0, 100, 1, 0, 0, 0, 0, 0, 33, 23861, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Risen Spirit - On Just Died - Quest Credit ''What''s Haunting Witch Hill?'' (No Repeat)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23555;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23555 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23555, 0, 3, 0, 6, 0, 100, 1, 0, 0, 0, 0, 0, 33, 23861, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Risen Husk - On Just Died - Quest Credit ''What''s Haunting Witch Hill?'' (No Repeat)');

-- The dead cannot cast: the summon spell of the apparition was always refused and it never came. Cast flag 2 (triggered) lets it work
UPDATE `smart_scripts` SET `action_param2`=2 WHERE `entryorguid`=23554 AND `source_type`=0 AND `id`=1 AND `action_type`=11 AND `action_param1`=42511;
UPDATE `smart_scripts` SET `action_param2`=2 WHERE `entryorguid`=23555 AND `source_type`=0 AND `id`=2 AND `action_type`=11 AND `action_param1`=42511;

-- 27190 Cleansing Witch Hill: the torch (spell 42521) asks for the spell focus 1464 at the end of the dock, the object 186424 was not spawned. Position: summon point of event 15452
-- Zelfrax came out of the event as an untouchable statue. He speaks, jumps ashore (bunny 23868 marks the place) and attacks
DELETE FROM `gameobject` WHERE `guid` IN (471940);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471940, 186424, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2984.98, -3853.72, 36, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23864;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23864 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23864, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 80, 2386400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2386400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2386400, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 50, 186425, 60, 0, 0, 0, 0, 21, 30, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Summon Gameobject ''Witchbane Torch'''),
(2386400, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Say Line 0'),
(2386400, 9, 2, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 97, 12, 8, 0, 0, 0, 0, 1, 0, 0, 0, -2967.2, -3872.2, 31.3, 2.3, 'Zelfrax - On Script - Jump To Position'),
(2386400, 9, 3, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Say Line 1'),
(2386400, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Set Home Position'),
(2386400, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Remove Flags Immune To Players & Immune To NPC''s'),
(2386400, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Set Faction 14'),
(2386400, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 80, 0, 0, 0, 0, 0, 0, 'Zelfrax - On Script - Attack Closest Player');

-- 27213 The End of the Deserters: Gavis Greyshield was not in the world. Place from quest_poi, floor of the hold of the ship. He cannot die (static flag), he has to surrender
-- ESTIMATE: he gives up at 20% health, stays 8 seconds and is back after 1 minute
DELETE FROM `creature` WHERE `guid` IN (472550);
DELETE FROM `creature_addon` WHERE `guid` IN (472550);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472550, 23941, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -4031, -4979, 7.8, 0.8, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23941;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23941 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23941, 0, 0, 0, 2, 0, 100, 1, 0, 20, 0, 0, 0, 80, 2394100, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - Between 0-20% Health - Run Script (No Repeat)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2394100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2394100, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 23941, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Quest Credit ''The End of the Deserters'''),
(2394100, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Set Flags Immune To Players & Immune To NPC''s'),
(2394100, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Set Faction Friendly'),
(2394100, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Set Reactstate Passive'),
(2394100, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Stop Combat'),
(2394100, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 90, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Set Flag Standstate Kneel'),
(2394100, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gavis Greyshield - On Script - Despawn');

-- 27336 The Grimtotem Weapon: credit 23811 for a crocolisk that dies near the Captured Totem, nothing gave it. ESTIMATE: 30 yards
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=4344;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4344 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4344, 0, 1, 0, 6, 0, 100, 1, 0, 0, 0, 0, 0, 33, 23811, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mottled Drywallow Crocolisk - On Just Died - Quest Credit ''The Grimtotem Weapon'' (No Repeat)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=4345;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4345 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4345, 0, 1, 0, 6, 0, 100, 1, 0, 0, 0, 0, 0, 33, 23811, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Drywallow Daggermaw - On Just Died - Quest Credit ''The Grimtotem Weapon'' (No Repeat)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=4344 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 4344, 0, 0, 29, 1, 23811, 30, 0, 0, 0, 0, '', 'Crocolisk - quest credit 23811 only near the Captured Totem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=4345 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 4345, 0, 0, 29, 1, 23811, 30, 0, 0, 0, 0, '', 'Crocolisk - quest credit 23811 only near the Captured Totem');

-- The totem is immune to creatures by its static flags, but as a totem of a player it loses them and the crocolisk destroys it at once: aura 48695 (immune to damage)
DELETE FROM `creature_template_addon` WHERE `entry`=23811;
INSERT INTO `creature_template_addon` (`entry`, `auras`) VALUES (23811, '48695');

-- 27411 Challenge to the Black Flight: the banner (spell 42425) asks for the spell focus 1463 at the entrance of Onyxia's Lair, the object 186336 was not spawned. Smolderwing (event 15406) could not be attacked
DELETE FROM `gameobject` WHERE `guid` IN (471941);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471941, 186336, 1, 0, 0, 1, 0, 1, 169, 0, -1, -4709, -3728, 54.5, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23789;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23789 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(23789, 0, 1, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 80, 2378900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Smolderwing - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2378900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2378900, 9, 0, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Smolderwing - On Script - Remove Flags Immune To Players & Immune To NPC''s'),
(2378900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 80, 0, 0, 0, 0, 0, 0, 'Smolderwing - On Script - Attack Closest Player');

-- 27296 and 27429 Raze Direhorn Post!: the torch (spell 42356) asks for the spell focus 1460 at each of the three tents, the objects 186310 were not spawned. Positions: the tent bunnies 23751, 23752, 23753
DELETE FROM `gameobject` WHERE `guid` IN (471942, 471943, 471944);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471942, 186310, 1, 0, 0, 1, 0, 1, 169, 0, -1, -3640.9, -3421.7, 37.4, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(471943, 186310, 1, 0, 0, 1, 0, 1, 169, 0, -1, -3662.1, -3455.6, 37.3, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0),
(471944, 186310, 1, 0, 0, 1, 0, 1, 169, 0, -1, -3700.9, -3470.2, 37.5, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);

-- ################ Stonetalon Mountains, achievements 4936 and 4980 ################
-- 25621 and 25930: the client knows the area triggers 5881 and 5940, the server did not know their quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5881, 5940);
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES
(5881, 25621),
(5940, 25930);

-- 25669 Rumble in the Lumber... Mill: "Prepare yourself! The Warlord comes!" Warlord Roktrog did not exist in the world and the cage gave no credit
-- He comes when the quest is taken. Who lost him talks to Huntress Illiona again (only while the quest is open, without the key and while he is not there)
-- ESTIMATE: he comes out of the cave behind her. The cage closes again and Illiona is back after 15 seconds
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41071;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41071 AND `source_type`=0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41071, 0, 2, 0, 19, 0, 100, 512, 25669, 0, 0, 0, 0, 80, 4107100, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona - On Quest ''Rumble in the Lumber... Mill'' Taken - Run Script'),
(41071, 0, 3, 0, 64, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4107100, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona - On Gossip Hello - Run Script'),
(41071, 0, 4, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 41, 5000, 15, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona - On Data Set 0 1 - Despawn In 5000 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=41071 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 4, 41071, 0, 0, 9, 0, 25669, 0, 0, 0, 0, 0, '', 'Huntress Illiona - call Warlord Roktrog again only for quest 25669, without the key and while he is not there'),
(22, 4, 41071, 0, 0, 2, 0, 55213, 1, 1, 1, 0, 0, '', 'Huntress Illiona - call Warlord Roktrog again only for quest 25669, without the key and while he is not there'),
(22, 4, 41071, 0, 0, 29, 1, 41063, 150, 0, 1, 0, 0, '', 'Huntress Illiona - call Warlord Roktrog again only for quest 25669, without the key and while he is not there');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4107100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4107100, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 12, 41063, 4, 180000, 1, 0, 0, 8, 0, 0, 0, 1240, 5, -4, 5.9, 'Huntress Illiona - On Script - Summon Creature ''Warlord Roktrog''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41063;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41063 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41063, 0, 3, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Warlord Roktrog - On Just Summoned - Attack Closest Player');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203171;
DELETE FROM `smart_scripts` WHERE `entryorguid`=203171 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(203171, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 41071, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona''s Cage - On State Changed Activated - Quest Credit ''Rumble in the Lumber... Mill'''),
(203171, 1, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 41071, 20, 0, 0, 0, 0, 0, 'Huntress Illiona''s Cage - On State Changed Activated - Set Data 0 1'),
(203171, 1, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 15000, 15000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona''s Cage - On State Changed Activated - Create Timed Event'),
(203171, 1, 3, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Huntress Illiona''s Cage - On Timed Event 1 Triggered - Reset Gameobject');

-- 25848 Downfall: the chest with the insignia (quest_poi) and three of the four generals did not exist in the world. ESTIMATE: the places of the generals around the chest
DELETE FROM `creature` WHERE `guid` IN (472551, 472552, 472553);
DELETE FROM `creature_addon` WHERE `guid` IN (472551, 472552, 472553);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472551, 41367, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -64, -478, -30.7, 0.9, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472552, 41368, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -70, -462, -25.9, 5.6, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472553, 41369, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -48, -462, -25.5, 4, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `gameobject` WHERE `guid` IN (471945);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471945, 203281, 1, 0, 0, 1, 0, 1, 169, 0, -1, -59, -473, -29.5, 1.2, 0, 0, 0.564642, 0.825336, 120, 255, 1, '', 0);

-- 25891 Last Ditch Effort: "I will take the reins. You search for any druids that might be left behind." The ride with Master Thal'darah does not exist
-- STAND-IN: the quest flight path 2175 of the client data, it goes over Thal'darah Grove and ends at the Overlook. It starts when the quest is taken and again on talking to him. The Bomb TARGET bunny over the grove gives the credit
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41482;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41482 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41482, 0, 0, 1, 19, 0, 100, 512, 25891, 0, 0, 0, 0, 52, 2175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Master Thal''darah - On Quest ''Last Ditch Effort'' Taken - Activate Taxi'),
(41482, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4148200, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Master Thal''darah - On Quest ''Last Ditch Effort'' Taken - Run Script'),
(41482, 0, 2, 0, 64, 0, 100, 512, 0, 0, 0, 0, 0, 52, 2175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Master Thal''darah - On Gossip Hello - Activate Taxi');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=41482 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 41482, 0, 0, 9, 0, 25891, 0, 0, 0, 0, 0, '', 'Master Thal''darah - fly to the grove only for quest 25891');
DELETE FROM `creature_text` WHERE `CreatureID`=41482;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41482, 0, 0, 'Garrosh Hellscream, curse the day you were born.', 12, 0, 100, 0, 0, 0, 0, 41407, 0, 'Master Thal''darah - 41407');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4148200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4148200, 9, 0, 0, 0, 0, 100, 0, 75000, 75000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Master Thal''darah - On Script - Say Line 0');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41550 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41550, 0, 0, 0, 60, 0, 100, 0, 2000, 2000, 2000, 2000, 0, 15, 25891, 0, 0, 0, 0, 0, 18, 90, 0, 0, 0, 0, 0, 0, 'The Bomb TARGET - On Update - Quest Credit ''Last Ditch Effort''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41550;

-- 26077 Final Delivery: nothing gave the credit for the balloon. As with 26074 (rope ladder 42029) the rope ladder of the balloon is used. STAND-IN: it brings the player to Cliffwalker Post at once
-- The ladder hung 19 yards under the platform and could not be reached from there, it is raised by 8 yards (ESTIMATE)
UPDATE `creature_template` SET `npcflag`=1 WHERE `entry`=41019;
UPDATE `creature` SET `position_z`=136 WHERE `guid`=332582 AND `id`=41019;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41019;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41019 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41019, 0, 0, 1, 64, 0, 100, 512, 0, 0, 0, 0, 0, 33, 42037, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rope Ladder - On Gossip Hello - Quest Credit ''Final Delivery'''),
(41019, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rope Ladder - On Gossip Hello - Close Gossip'),
(41019, 0, 2, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 2075, 1218, 451, 0.75, 'Rope Ladder - On Gossip Hello - Teleport To Cliffwalker Post');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=41019 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 41019, 0, 0, 9, 0, 26077, 0, 0, 0, 0, 0, '', 'Rope Ladder - only for quest 26077');

-- 26099 Is This Justice?: High Chieftain Cliffwalker calls General Grebo to account, Grebo attacks the player. Nothing happened after the quest was taken
-- The two enforcers next to Grebo stay out of the fight (ESTIMATE), Cliffwalker and Masha help. Everybody within 50 yards who has the quest gets the credit when Grebo dies
DELETE FROM `creature_text` WHERE `CreatureID`=42039;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42039, 0, 0, 'GENERAL! Come out from your tent and face me!', 14, 0, 100, 0, 0, 0, 0, 41963, 1, 'High Chieftain Cliffwalker - 41963'),
(42039, 1, 0, 'Did you lose this, General?', 12, 0, 100, 0, 0, 0, 0, 41970, 0, 'High Chieftain Cliffwalker - 41970'),
(42039, 2, 0, '$n found it.', 12, 0, 100, 0, 0, 0, 0, 41972, 0, 'High Chieftain Cliffwalker - 41972'),
(42039, 3, 0, 'On the corpse of my only child, you miserable son of a pig.', 12, 0, 100, 0, 0, 0, 0, 41973, 0, 'High Chieftain Cliffwalker - 41973'),
(42039, 4, 0, 'That was for my son!', 14, 0, 100, 0, 0, 0, 0, 41978, 1, 'High Chieftain Cliffwalker - 41978'),
(42039, 5, 0, 'Masha, we have to run. We must get far away from here. They will come for us.', 12, 0, 100, 0, 0, 0, 0, 41979, 0, 'High Chieftain Cliffwalker - 41979'),
(42039, 6, 0, 'You are about to cross a terrible threshold, Krom''gar. May the Earth Mother have mercy on your soul.', 12, 0, 100, 0, 0, 0, 0, 42030, 0, 'High Chieftain Cliffwalker - 42030'),
(42039, 7, 0, 'What have you done, Krom''gar?', 12, 0, 100, 0, 0, 0, 0, 42047, 0, 'High Chieftain Cliffwalker - 42047'),
(42039, 8, 0, 'Wait, Warchief! Please! $n was the hero responsible for uncovering this corruption. $g He:She; tried to stop Krom''gar!', 14, 0, 100, 0, 0, 0, 0, 42067, 1, 'High Chieftain Cliffwalker - 42067'),
(42039, 9, 0, 'Have mercy, Warchief.', 12, 0, 100, 0, 0, 0, 0, 42068, 0, 'High Chieftain Cliffwalker - 42068');
DELETE FROM `creature_text` WHERE `CreatureID`=42050;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42050, 0, 0, 'What is the meaning of this interruption?', 12, 0, 100, 0, 0, 0, 0, 41969, 0, 'General Grebo - 41969'),
(42050, 1, 0, 'My insignia! Yes. I did lose it. Where did you find it, tauren?', 12, 0, 100, 0, 0, 0, 0, 41971, 0, 'General Grebo - 41971'),
(42050, 2, 0, '%s laughs.', 16, 0, 100, 0, 0, 0, 0, 41974, 0, 'General Grebo - 41974'),
(42050, 3, 0, 'Your boy was weak. Spineless. Just like his father.', 12, 0, 100, 0, 0, 0, 0, 41975, 0, 'General Grebo - 41975'),
(42050, 4, 0, 'And as for you, $n, disappointing. You are a disgrace to the Horde!', 12, 0, 100, 0, 0, 0, 0, 41976, 0, 'General Grebo - 41976'),
(42050, 5, 0, 'The punishment for you all is DEATH!', 14, 0, 100, 0, 0, 0, 0, 41977, 1, 'General Grebo - 41977');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42039;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42039 AND `source_type`=0 AND `id` IN (3, 4, 5, 6, 7, 8, 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42039, 0, 3, 0, 19, 0, 100, 512, 26099, 0, 0, 0, 0, 80, 4203900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Quest ''Is This Justice?'' Taken - Run Script'),
(42039, 0, 4, 0, 64, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4203900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Gossip Hello - Run Script'),
(42039, 0, 5, 0, 38, 0, 100, 512, 0, 2, 0, 0, 0, 80, 4203901, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Data Set 0 2 - Run Script'),
(42039, 0, 6, 0, 38, 0, 100, 512, 0, 3, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2071, 1211, 450.8, 2.6, 'High Chieftain Cliffwalker - On Data Set 0 3 - Move To Position'),
(42039, 0, 7, 8, 38, 0, 100, 512, 0, 4, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2115.7, 1245, 452, 4.7, 'High Chieftain Cliffwalker - On Data Set 0 4 - Move Back'),
(42039, 0, 8, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Data Set 0 4 - Set Run Off'),
(42039, 0, 9, 0, 34, 0, 100, 512, 8, 2, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 4.7, 'High Chieftain Cliffwalker - On Reached Point 2 - Set Orientation');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=42039 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 42039, 0, 0, 9, 0, 26099, 0, 0, 0, 0, 0, '', 'High Chieftain Cliffwalker - start again only for quest 26099 and while General Grebo is there'),
(22, 5, 42039, 0, 0, 29, 1, 42050, 40, 0, 0, 0, 0, '', 'High Chieftain Cliffwalker - start again only for quest 26099 and while General Grebo is there');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4203900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4203900, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 0'),
(4203900, 9, 1, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 0 (General Grebo)'),
(4203900, 9, 2, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 1'),
(4203900, 9, 3, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 1 (General Grebo)'),
(4203900, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 2'),
(4203900, 9, 5, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 3'),
(4203900, 9, 6, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 2 (General Grebo)'),
(4203900, 9, 7, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 3 (General Grebo)'),
(4203900, 9, 8, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 4 (General Grebo)'),
(4203900, 9, 9, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 5 (General Grebo)'),
(4203900, 9, 10, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 10, 332525, 41870, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Reactstate Passive (Krom''gar Enforcer)'),
(4203900, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 10, 332526, 41870, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Reactstate Passive (Krom''gar Enforcer)'),
(4203900, 9, 12, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Data 0 1 (General Grebo)'),
(4203900, 9, 13, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 10, 332522, 42047, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Data 0 1 (Masha Cliffwalker)'),
(4203900, 9, 14, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Start Attacking General Grebo');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4203901 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4203901, 9, 0, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 4'),
(4203901, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Say Line 5'),
(4203901, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 10, 332525, 41870, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Reactstate Aggressive (Krom''gar Enforcer)'),
(4203901, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 10, 332526, 41870, 0, 0, 0, 0, 0, 'High Chieftain Cliffwalker - On Script - Set Reactstate Aggressive (Krom''gar Enforcer)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42047;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42047 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42047, 0, 3, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 10, 332523, 42050, 0, 0, 0, 0, 0, 'Masha Cliffwalker - On Data Set 0 1 - Start Attacking General Grebo');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42050;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42050 AND `source_type`=0 AND `id` IN (3, 4, 5, 6, 7, 8, 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42050, 0, 3, 4, 38, 0, 100, 512, 0, 1, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'General Grebo - On Data Set 0 1 - Set Faction 14'),
(42050, 0, 4, 5, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'General Grebo - On Data Set 0 1 - Remove Npc Flag Questgiver'),
(42050, 0, 5, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'General Grebo - On Data Set 0 1 - Attack Closest Player'),
(42050, 0, 6, 7, 25, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'General Grebo - On Reset - Restore Faction'),
(42050, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 82, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'General Grebo - On Reset - Add Npc Flag Questgiver'),
(42050, 0, 8, 9, 6, 0, 100, 0, 0, 0, 0, 0, 0, 15, 26099, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'General Grebo - On Just Died - Quest Credit ''Is This Justice?'''),
(42050, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'General Grebo - On Just Died - Set Data 0 2 (High Chieftain Cliffwalker)');

-- 26115 To Be Horde...: Overlord Krom'gar has the bomb dropped, Garrosh Hellscream comes and dismisses him. Nothing happened after the quest was taken
-- Overlord Krom'gar stood 23 yards under the platform of Cliffwalker Post (floor of the platform 450.78), nobody could talk to him
-- ESTIMATE: Garrosh comes from the middle of the platform; speaking pauses
UPDATE `creature` SET `position_z`=450.8 WHERE `guid`=470285 AND `id`=42106;
DELETE FROM `creature_text` WHERE `CreatureID`=42106;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42106, 0, 0, 'Watch now, Cliffwalker, as this battle comes to its glorious conclusion.', 12, 0, 100, 0, 0, 0, 0, 42029, 0, 'Overlord Krom''gar - 42029'),
(42106, 1, 0, 'Look upon the world, Cliffwalker, and see the might of the Horde!', 14, 0, 100, 0, 0, 0, 0, 42045, 1, 'Overlord Krom''gar - 42045'),
(42106, 2, 0, 'Warchief! I... I was carrying out your command!', 12, 0, 100, 0, 0, 0, 0, 42049, 0, 'Overlord Krom''gar - 42049'),
(42106, 3, 0, 'Warchief... Sir... I...', 12, 0, 100, 0, 0, 0, 0, 42053, 0, 'Overlord Krom''gar - 42053'),
(42106, 4, 0, 'No, Warchief!', 12, 0, 100, 0, 0, 0, 0, 42055, 0, 'Overlord Krom''gar - 42055');
DELETE FROM `creature_text` WHERE `CreatureID`=42124;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42124, 0, 0, 'My command?', 12, 0, 100, 0, 0, 0, 0, 42050, 0, 'Garrosh Hellscream - 42050'),
(42124, 1, 0, 'Was my command to murder innocents, Krom''gar?', 12, 0, 100, 0, 0, 0, 0, 42051, 0, 'Garrosh Hellscream - 42051'),
(42124, 2, 0, 'Am I a murderer, Krom''gar?', 12, 0, 100, 0, 0, 0, 0, 42054, 0, 'Garrosh Hellscream - 42054'),
(42124, 3, 0, 'Then I ask you again: WHAT HAVE YOU DONE!', 14, 0, 100, 0, 0, 0, 0, 42056, 1, 'Garrosh Hellscream - 42056'),
(42124, 4, 0, 'I sent you into Stonetalon Mountains with an army.  Your orders were to secure this land for the Horde.', 12, 0, 100, 0, 0, 0, 0, 42057, 0, 'Garrosh Hellscream - 42057'),
(42124, 5, 0, 'Instead, you laid waste to the land. Murdered innocents. Children even...', 12, 0, 100, 0, 0, 0, 0, 42058, 0, 'Garrosh Hellscream - 42058'),
(42124, 6, 0, 'I spent a very long time in Northrend, Krom''gar. I learned much about the Horde in that time.', 12, 0, 100, 0, 0, 0, 0, 42059, 0, 'Garrosh Hellscream - 42059'),
(42124, 7, 0, 'While there, a wise old war hero told me something that I would carry with me forever...', 12, 0, 100, 0, 0, 0, 0, 42060, 0, 'Garrosh Hellscream - 42060'),
(42124, 8, 0, '"Honor," Krom''gar, "No matter how dire the battle... never forsake it."', 12, 0, 100, 0, 0, 0, 0, 42061, 0, 'Garrosh Hellscream - 42061'),
(42124, 9, 0, 'Overlord Krom''gar, you have disgraced the Horde.', 12, 0, 100, 0, 0, 0, 0, 42062, 0, 'Garrosh Hellscream - 42062'),
(42124, 10, 0, 'You have brought shame to us as a people.', 12, 0, 100, 0, 0, 0, 0, 42063, 0, 'Garrosh Hellscream - 42063'),
(42124, 11, 0, 'By my right as Warchief, I hereby relieve you of duty.', 12, 0, 100, 0, 0, 0, 0, 42064, 0, 'Garrosh Hellscream - 42064'),
(42124, 12, 0, 'YOU ARE DISMISSED.', 14, 0, 100, 0, 0, 0, 0, 42065, 1, 'Garrosh Hellscream - 42065'),
(42124, 13, 0, 'And you, $r!', 12, 0, 100, 0, 0, 0, 0, 42066, 0, 'Garrosh Hellscream - 42066'),
(42124, 14, 0, 'Mercy... Your wife and child were murdered. Your kin wiped out. Your home burned to the ground.', 12, 0, 100, 0, 0, 0, 0, 42069, 0, 'Garrosh Hellscream - 42069'),
(42124, 15, 0, 'Mercy... Chieftain, on this day I learn from you.', 12, 0, 100, 0, 0, 0, 0, 42070, 0, 'Garrosh Hellscream - 42070');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42106;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42106 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42106, 0, 0, 0, 19, 0, 100, 512, 26115, 0, 0, 0, 0, 80, 4210600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Quest ''To Be Horde...'' Taken - Run Script'),
(42106, 0, 1, 0, 64, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4210600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Gossip Hello - Run Script');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=42106 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 42106, 0, 0, 9, 0, 26115, 0, 0, 0, 0, 0, '', 'Overlord Krom''gar - start again only for quest 26115 and while Garrosh is not there'),
(22, 2, 42106, 0, 0, 29, 1, 42124, 60, 0, 1, 0, 0, '', 'Overlord Krom''gar - start again only for quest 26115 and while Garrosh is not there');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4210600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4210600, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 45, 0, 3, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Script - Set Data 0 3 (High Chieftain Cliffwalker)'),
(4210600, 9, 1, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Script - Say Line 0'),
(4210600, 9, 2, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Script - Say Line 6 (High Chieftain Cliffwalker)'),
(4210600, 9, 3, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Script - Say Line 1'),
(4210600, 9, 4, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Overlord Krom''gar - On Script - Say Line 7 (High Chieftain Cliffwalker)'),
(4210600, 9, 5, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 42124, 3, 120000, 0, 0, 0, 8, 0, 0, 0, 2083, 1221, 451.8, 3.5, 'Overlord Krom''gar - On Script - Summon Creature ''Garrosh Hellscream''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42124;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42124 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42124, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4212400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4212400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4212400, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Set Run On'),
(4212400, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2065.5, 1214, 450.8, 3.5, 'Garrosh Hellscream - On Script - Move To Position'),
(4212400, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 42106, 40, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 2 (Overlord Krom''gar)'),
(4212400, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 0'),
(4212400, 9, 4, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 1'),
(4212400, 9, 5, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 42106, 40, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 3 (Overlord Krom''gar)'),
(4212400, 9, 6, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 2'),
(4212400, 9, 7, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 19, 42106, 40, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 4 (Overlord Krom''gar)'),
(4212400, 9, 8, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 3'),
(4212400, 9, 9, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 4'),
(4212400, 9, 10, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 5'),
(4212400, 9, 11, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 6'),
(4212400, 9, 12, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 7'),
(4212400, 9, 13, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 8'),
(4212400, 9, 14, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 9'),
(4212400, 9, 15, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 10'),
(4212400, 9, 16, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 11'),
(4212400, 9, 17, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 12'),
(4212400, 9, 18, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 19, 42106, 40, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Kill Overlord Krom''gar'),
(4212400, 9, 19, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 13, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 13'),
(4212400, 9, 20, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 8 (High Chieftain Cliffwalker)'),
(4212400, 9, 21, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 9 (High Chieftain Cliffwalker)'),
(4212400, 9, 22, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 14'),
(4212400, 9, 23, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 15, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Say Line 15'),
(4212400, 9, 24, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 33, 42124, 0, 0, 0, 0, 0, 18, 40, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Quest Credit ''To Be Horde...'''),
(4212400, 9, 25, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 45, 0, 4, 0, 0, 0, 0, 10, 332524, 42039, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Set Data 0 4 (High Chieftain Cliffwalker)'),
(4212400, 9, 26, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, 2083, 1221, 451.8, 0.5, 'Garrosh Hellscream - On Script - Move To Position'),
(4212400, 9, 27, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Garrosh Hellscream - On Script - Despawn');

-- ################ Dustwallow Marsh, extra quests ################
-- 27235, 27236, 27237, 27238: the diver Renn McGill, the tool kit and the damaged diving gear did not exist in the world (places: quest_poi)
DELETE FROM `creature` WHERE `guid` IN (472554);
DELETE FROM `creature_addon` WHERE `guid` IN (472554);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472554, 23569, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -2630, -4322, -2.8, 3.6, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `gameobject` WHERE `guid` IN (471946, 471947);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471946, 186273, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2694, -4247, 4.6, 0.6, 0, 0, 0.29552, 0.955336, 120, 255, 1, '', 0),
(471947, 186272, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2691, -4280, 3.6, 2.1, 0, 0, 0.867423, 0.497571, 120, 255, 1, '', 0);

-- 27287 The Deserters: Balos Jacken gives up at 20% health, but his script made him evade before it counted the surrender, so he stayed hostile and nobody could hand the quest in
-- The surrender was also possible only once until the next server start. He is friendly for 2 minutes now
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=5089;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5089 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5089, 0, 0, 1, 2, 0, 100, 1, 0, 20, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balos Jacken - Between 0-20% Health - Say Line 0 (No Repeat)'),
(5089, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balos Jacken - Between 0-20% Health - Set Faction 35'),
(5089, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 120000, 120000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balos Jacken - Between 0-20% Health - Create Timed Event'),
(5089, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balos Jacken - Between 0-20% Health - Evade'),
(5089, 0, 4, 0, 59, 0, 100, 512, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balos Jacken - On Timed Event 1 Triggered - Restore Faction');

-- 1270 Stinky's Escape: the start of the way (react state 0) made Stinky passive again one row after he was set aggressive, he let the raptors kill him without defending himself
UPDATE `smart_scripts` SET `action_param6`=2 WHERE `entryorguid`=488000 AND `source_type`=9 AND `id`=5 AND `action_type`=53;

-- ################ Southern Barrens, achievements 4937 and 4981 ################
-- 25081 and 24618: the client knows the area triggers 5784 and 5667, the server did not know their quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5667, 5784);
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES
(5667, 24618),
(5784, 25081);

-- 25044 Diplomacy By Another Means and 24534 Speaking Their Language: the challenge ring (spell focus 1637) was missing, so nobody could call Sabersnout. Position: summon point of event 22771
DELETE FROM `gameobject` WHERE `guid` IN (471948);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471948, 201732, 1, 0, 0, 1, 0, 1, 169, 0, -1, -1856, -1827, 90.05, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);

-- 25151 He Needs Ale!: the kegs did not exist in the world (places: quest_poi, on the tables of the dining hall of Bael'dun Keep)
DELETE FROM `gameobject` WHERE `guid` IN (471949, 471950);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471949, 202567, 1, 0, 0, 1, 0, 1, 169, 0, -1, -4084, -2401, 126.17, 0.5, 0, 0, 0.247404, 0.968912, 120, 255, 1, '', 0),
(471950, 202567, 1, 0, 0, 1, 0, 1, 169, 0, -1, -4041.5, -2381.5, 126.17, 0.5, 0, 0, 0.247404, 0.968912, 120, 255, 1, '', 0);

-- 25045 and 24546 A Line in the Dirt: the neutral banners did nothing. The click gives the first credit, the banner of the own faction stands for two minutes and the enemy attacks
-- three times. Who is at the hill after 75 seconds gets the second credit (original credit spells 70310 and 73310, 16 yards, only living players)
-- ESTIMATE: number (3 x 2), places and times of the attackers. The neutral banner comes back after 2 minutes, before it was 5
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `guid` IN (215852, 215862, 215877) AND `id` IN (201743, 201781, 201810);
DELETE FROM `creature_text` WHERE `CreatureID`=37669;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37669, 0, 0, 'Defend the hill!', 41, 0, 100, 0, 0, 0, 0, 37214, 0, 'Fields of Blood Capture Point Bunny - 37214'),
(37669, 1, 0, 'Success! The hill is yours!', 41, 0, 100, 0, 0, 0, 0, 37215, 0, 'Fields of Blood Capture Point Bunny - 37215');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=201743;
DELETE FROM `smart_scripts` WHERE `entryorguid`=201743 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(201743, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 37667, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Horde)'),
(201743, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 1 (Capture Point Bunny)'),
(201743, 1, 2, 3, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 39029, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Alliance)'),
(201743, 1, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 2 (Capture Point Bunny)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=201743 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 201743, 1, 0, 9, 0, 24546, 0, 0, 0, 0, 0, '', 'Field Banner - Horde part only for quest 24546');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=201743 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 201743, 1, 0, 9, 0, 25045, 0, 0, 0, 0, 0, '', 'Field Banner - Alliance part only for quest 25045');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=201781;
DELETE FROM `smart_scripts` WHERE `entryorguid`=201781 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(201781, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 37667, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Horde)'),
(201781, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 1 (Capture Point Bunny)'),
(201781, 1, 2, 3, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 39029, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Alliance)'),
(201781, 1, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 2 (Capture Point Bunny)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=201781 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 201781, 1, 0, 9, 0, 24546, 0, 0, 0, 0, 0, '', 'Field Banner - Horde part only for quest 24546');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=201781 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 201781, 1, 0, 9, 0, 25045, 0, 0, 0, 0, 0, '', 'Field Banner - Alliance part only for quest 25045');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=201810;
DELETE FROM `smart_scripts` WHERE `entryorguid`=201810 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(201810, 1, 0, 1, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 37667, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Horde)'),
(201810, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 1 (Capture Point Bunny)'),
(201810, 1, 2, 3, 70, 0, 100, 0, 2, 0, 0, 0, 0, 33, 39029, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Quest Credit ''A Line in the Dirt'' (Alliance)'),
(201810, 1, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 37669, 20, 0, 0, 0, 0, 0, 'Field Banner - On State Changed Activated - Set Data 0 2 (Capture Point Bunny)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=201810 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 201810, 1, 0, 9, 0, 24546, 0, 0, 0, 0, 0, '', 'Field Banner - Horde part only for quest 24546');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=201810 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 201810, 1, 0, 9, 0, 25045, 0, 0, 0, 0, 0, '', 'Field Banner - Alliance part only for quest 25045');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=70310 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70310, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Capture point defend credit - only living players'),
(13, 1, 70310, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Capture point defend credit - only living players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=73310 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73310, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Capture point defend credit - only living players'),
(13, 1, 73310, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Capture point defend credit - only living players');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37669;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-299337 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-299337, 0, 0, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 80, 3766910, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 1 - Run Script (Horde)'),
(-299337, 0, 1, 0, 38, 0, 100, 512, 0, 2, 0, 0, 0, 80, 3766911, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 2 - Run Script (Alliance)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766910 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766910, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 201744, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2466.4, -2307.1, 100.2, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766910, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766910, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2442.4, -2307.1, 99.9, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2483.4, -2290.1, 97.2, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2483.4, -2324.1, 96.1, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2449.4, -2290.1, 97.3, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2449.4, -2324.1, 98.6, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2490.4, -2307.1, 96.4, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766910, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766910, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766910, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766910, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766911 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766911, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 202460, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2466.4, -2307.1, 100.2, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766911, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766911, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2442.4, -2307.1, 99.9, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2483.4, -2290.1, 97.2, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2483.4, -2324.1, 96.1, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2449.4, -2290.1, 97.3, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2449.4, -2324.1, 98.6, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2490.4, -2307.1, 96.4, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766911, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766911, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766911, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766911, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-299247 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-299247, 0, 0, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 80, 3766920, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 1 - Run Script (Horde)'),
(-299247, 0, 1, 0, 38, 0, 100, 512, 0, 2, 0, 0, 0, 80, 3766921, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 2 - Run Script (Alliance)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766920 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766920, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 201744, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2129.8, -2080.9, 99.3, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766920, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766920, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2105.8, -2080.9, 94.5, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2146.8, -2063.9, 96.4, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2146.8, -2097.9, 97.8, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2112.8, -2063.9, 96.3, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2112.8, -2097.9, 95.9, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2153.8, -2080.9, 96.8, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766920, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766920, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766920, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766920, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766921 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766921, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 202460, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2129.8, -2080.9, 99.3, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766921, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766921, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2105.8, -2080.9, 94.5, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2146.8, -2063.9, 96.4, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2146.8, -2097.9, 97.8, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2112.8, -2063.9, 96.3, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2112.8, -2097.9, 95.9, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2153.8, -2080.9, 96.8, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766921, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766921, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766921, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766921, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-299208 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-299208, 0, 0, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 80, 3766930, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 1 - Run Script (Horde)'),
(-299208, 0, 1, 0, 38, 0, 100, 512, 0, 2, 0, 0, 0, 80, 3766931, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Data Set 0 2 - Run Script (Alliance)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766930 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766930, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 201744, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2600.1, -2074.7, 97.6, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766930, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766930, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2576.1, -2074.7, 94.4, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2617.1, -2057.7, 94.5, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2617.1, -2091.7, 96.4, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2583.1, -2057.7, 98.2, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2583.1, -2091.7, 94, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37585, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2624.1, -2074.7, 94.3, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Northwatch Recon'''),
(3766930, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766930, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766930, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766930, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 70310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3766931 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3766931, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 50, 202460, 120, 0, 0, 0, 0, 8, 0, 0, 0, -2600.1, -2074.7, 97.6, 1, 'Fields of Blood Capture Point Bunny - On Script - Summon Gameobject Field Banner'),
(3766931, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 0'),
(3766931, 9, 2, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2576.1, -2074.7, 94.4, 3.1, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2617.1, -2057.7, 94.5, 5.5, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 4, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2617.1, -2091.7, 96.4, 0.8, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2583.1, -2057.7, 98.2, 3.9, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 6, 0, 0, 0, 100, 0, 22000, 22000, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2583.1, -2091.7, 94, 2.4, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37706, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -2624.1, -2074.7, 94.3, 0.0, 'Fields of Blood Capture Point Bunny - On Script - Summon Creature ''Desolation Grunt'''),
(3766931, 9, 8, 0, 0, 0, 100, 0, 27000, 27000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Say Line 1'),
(3766931, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766931, 9, 10, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit'),
(3766931, 9, 11, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73310, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fields of Blood Capture Point Bunny - On Script - Cast Defend Credit');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37585;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37585 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37585, 0, 2, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Northwatch Recon - On Just Summoned - Attack Closest Player');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37706;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37706 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37706, 0, 1, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Desolation Grunt - On Just Summoned - Attack Closest Player');

-- 24939 Run Out the Guns: no shore battery existed and the boats could not be hit. Two batteries next to Cannoneer Smythe, usable with the quest, their shot is the original spell 72741 (impact 72755)
-- ESTIMATE: places of the batteries and the ways of four boats from the Rageroar ship to the shore (between the map points of the quest). A hit boat sinks and a new one comes after 5 seconds
UPDATE `creature_template` SET `spell1`=72741 WHERE `entry`=38754;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=38754;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(38754, 46598, 1, 0);
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=38754;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38754 AND `SourceEntry`=46598 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38754, 46598, 0, 0, 9, 0, 24939, 0, 0, 0, 0, 0, '', 'Northwatch Shore Battery - only for quest 24939');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=72755 AND `SourceId`=0 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 72755, 0, 1, 31, 0, 3, 38747, 0, 0, 0, 0, '', 'Northwatch Battery Impact hits Rageroar Rowboat');
DELETE FROM `waypoint_data` WHERE `id` IN (236000, 236001, 236002, 236003);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`) VALUES
(236000, 1, -1912, -3880, 0),
(236000, 2, -1926, -3845, 0),
(236000, 3, -1967, -3790, 0),
(236001, 1, -1925, -3870, 0),
(236001, 2, -1945, -3825, 0),
(236001, 3, -1985, -3795, 0),
(236002, 1, -2035, -3890, 0),
(236002, 2, -2045, -3845, 0),
(236002, 3, -2030, -3805, 0),
(236003, 1, -2015, -3885, 0),
(236003, 2, -2030, -3840, 0),
(236003, 3, -2018, -3798, 0);
DELETE FROM `creature` WHERE `guid` IN (472555, 472556, 472557, 472558, 472559, 472560);
DELETE FROM `creature_addon` WHERE `guid` IN (472555, 472556, 472557, 472558, 472559, 472560);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472555, 38754, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -1985, -3738, 5.5, 5.09, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472556, 38754, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -2000, -3740, 5.4, 4.9, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472557, 38747, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -1912, -3880, 0, 1.6, 5, 0, 0, 1, 0, 2, NULL, NULL, NULL, '', 0),
(472558, 38747, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -1925, -3870, 0, 1.6, 5, 0, 0, 1, 0, 2, NULL, NULL, NULL, '', 0),
(472559, 38747, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -2035, -3890, 0, 1.6, 5, 0, 0, 1, 0, 2, NULL, NULL, NULL, '', 0),
(472560, 38747, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -2015, -3885, 0, 1.6, 5, 0, 0, 1, 0, 2, NULL, NULL, NULL, '', 0);
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `mount`, `StandState`, `emote`, `auras`) VALUES
(472557, 236000, 0, 0, 0, NULL),
(472558, 236001, 0, 0, 0, NULL),
(472559, 236002, 0, 0, 0, NULL),
(472560, 236003, 0, 0, 0, NULL);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38747;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38747 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38747, 0, 0, 1, 8, 0, 100, 1, 72755, 0, 0, 0, 0, 33, 38747, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rageroar Rowboat - On Spellhit ''Northwatch Battery Impact'' - Quest Credit ''Run Out the Guns'' (No Repeat)'),
(38747, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 700, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rageroar Rowboat - On Spellhit ''Northwatch Battery Impact'' - Despawn In 700 ms'),
(38747, 0, 2, 0, 34, 0, 100, 0, 2, 2, 0, 0, 0, 41, 4000, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rageroar Rowboat - On Reached The Shore - Despawn In 4000 ms'),
(38747, 0, 3, 0, 11, 0, 100, 512, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rageroar Rowboat - On Respawn - Set Active On (the way begins 150 yards from the batteries)');

-- 25191 Survey the Destruction: Nibb Spindlegear is asked again and the flight starts. STAND-IN: the quest flight path 1859 of the client data (Honor's Stand to Northwatch Hold, over the Overgrowth
-- and the Battlescar) instead of the survey craft. An invisible trigger at the end of the path gives the credit, Horton Gimbleheart waits there
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38383;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38383 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38383, 0, 0, 1, 64, 0, 100, 512, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Nibb Spindlegear - On Gossip Hello - Close Gossip'),
(38383, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 52, 1859, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Nibb Spindlegear - On Gossip Hello - Activate Taxi');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=38383 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 38383, 0, 0, 9, 0, 25191, 0, 0, 0, 0, 0, '', 'Nibb Spindlegear - fly only for quest 25191');
DELETE FROM `creature` WHERE `guid` IN (472561);
DELETE FROM `creature_addon` WHERE `guid` IN (472561);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472561, 37522, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -2121, -3564, 101.5, 0, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-472561 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-472561, 0, 0, 0, 60, 0, 100, 0, 2000, 2000, 2000, 2000, 0, 15, 25191, 0, 0, 0, 0, 0, 18, 90, 0, 0, 0, 0, 0, 0, 'Romo''s Standard Bunny - On Update - Quest Credit ''Survey the Destruction''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37522;

-- 24601 The Nightmare Scar: "Go to the west, to the center of the overgrowth, and meet me again there." Naralex comes to the bunny in the centre for players with the quest (185 yards from his usual place)
-- The gossip option was never offered (option type 0). It calls the Nightmare Mass, two Nightmare Stalkers help it. ESTIMATE: the places around the centre
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (10940, 10941) AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10941 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10941, 0, 0, 0, 9, 0, 24601, 0, 0, 0, 0, 0, '', 'Naralex - show option for quest 24601 in the centre of the overgrowth'),
(15, 10941, 0, 0, 0, 29, 0, 37522, 40, 0, 0, 0, 0, '', 'Naralex - show option for quest 24601 in the centre of the overgrowth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10941 AND `SourceEntry`=15205 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10941, 15205, 0, 0, 9, 0, 24601, 0, 0, 0, 0, 0, '', 'Naralex - show text 15205 in the centre of the overgrowth'),
(14, 10941, 15205, 0, 0, 29, 0, 37522, 40, 0, 0, 0, 0, '', 'Naralex - show text 15205 in the centre of the overgrowth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10941 AND `SourceEntry`=10299 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10941, 10299, 0, 0, 29, 0, 37522, 40, 0, 1, 0, 0, '', 'Naralex - other texts not in the centre of the overgrowth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10941 AND `SourceEntry`=15288 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10941, 15288, 0, 0, 29, 0, 37522, 40, 0, 1, 0, 0, '', 'Naralex - other texts not in the centre of the overgrowth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10941 AND `SourceEntry`=15289 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10941, 15289, 0, 0, 29, 0, 37522, 40, 0, 1, 0, 0, '', 'Naralex - other texts not in the centre of the overgrowth');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10941 AND `SourceEntry`=15293 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10941, 15293, 0, 0, 29, 0, 37522, 40, 0, 1, 0, 0, '', 'Naralex - other texts not in the centre of the overgrowth');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-299632 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-299632, 0, 0, 0, 10, 0, 100, 512, 1, 40, 5000, 5000, 1, 12, 37570, 3, 300000, 0, 0, 0, 8, 0, 0, 0, -1722, -2208, 100.3, 5.4, 'Romo''s Standard Bunny - Within 0-40 Range Out of Combat LoS - Summon Creature ''Naralex''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37522;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-299632 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, -299632, 0, 0, 9, 0, 24601, 0, 0, 0, 0, 0, '', 'Romo''s Standard Bunny - summon Naralex only for quest 24601 and while he is not there'),
(22, 1, -299632, 0, 0, 29, 1, 37570, 80, 0, 1, 0, 0, '', 'Romo''s Standard Bunny - summon Naralex only for quest 24601 and while he is not there');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37570;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37570 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37570, 0, 0, 1, 62, 0, 100, 512, 10941, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Naralex - On Gossip Option 0 Selected - Close Gossip'),
(37570, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 80, 3757000, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Naralex - On Gossip Option 0 Selected - Run Script'),
(37570, 0, 2, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 41, 12000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Naralex - On Data Set 0 1 - Despawn In 12000 ms');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3757000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3757000, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Naralex - On Script - Remove Npc Flags Gossip & Questgiver'),
(3757000, 9, 1, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 12, 37753, 4, 60000, 1, 0, 0, 8, 0, 0, 0, -1712, -2220, 98.3, 2, 'Naralex - On Script - Summon Creature ''Nightmare Mass'''),
(3757000, 9, 2, 0, 0, 0, 100, 0, 10000, 10000, 0, 0, 0, 12, 37736, 4, 30000, 1, 0, 0, 8, 0, 0, 0, -1735, -2215, 98, 0, 'Naralex - On Script - Summon Creature ''Nightmare Stalker'''),
(3757000, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 37736, 4, 30000, 1, 0, 0, 8, 0, 0, 0, -1700, -2210, 97.9, 3.4, 'Naralex - On Script - Summon Creature ''Nightmare Stalker'''),
(3757000, 9, 4, 0, 0, 0, 100, 0, 110000, 110000, 0, 0, 0, 82, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Naralex - On Script - Add Npc Flags Gossip & Questgiver');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37753;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37753 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37753, 0, 1, 0, 6, 0, 100, 512, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 37570, 60, 0, 0, 0, 0, 0, 'Nightmare Mass - On Just Died - Set Data 0 1 (Naralex)');

-- 24633 Mahka's Plea: the gossip option of Mankrik was never offered (option type 0) and gave nothing
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10940 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10940, 0, 0, 0, 9, 0, 24633, 0, 0, 0, 0, 0, '', 'Mankrik - show option when quest 24633 is taken');
DELETE FROM `creature_text` WHERE `CreatureID`=37847;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37847, 0, 0, 'Mahka wishes to see me? ...very well. Return to her, I will follow.', 12, 0, 100, 0, 0, 0, 0, 37756, 0, 'Mankrik - 37756');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37847;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37847 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37847, 0, 0, 1, 62, 0, 100, 512, 10940, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mankrik - On Gossip Option 0 Selected - Close Gossip'),
(37847, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 15, 24633, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mankrik - On Gossip Option 0 Selected - Quest Credit ''Mahka''s Plea'''),
(37847, 0, 2, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mankrik - On Gossip Option 0 Selected - Say Line 0');

-- 24747 Sabotage!: the two artillery shells could not be used and nothing gave the credits. The click casts the original credit spell 71451, the shell goes up into the magazine and comes back after 2 minutes
-- The way out is the area trigger 5702 in the gate of Bael'dun Keep. It counts only while one of the two shells is sabotaged
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry` IN (38109, 38190);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (38109, 38190);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(38109, 71451, 2, 0),
(38190, 71451, 2, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38109 AND `SourceEntry`=71451 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38109, 71451, 0, 0, 9, 0, 24747, 0, 0, 0, 0, 0, '', 'Dwarven Artillery Shell - only for quest 24747');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38109;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38109 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38109, 0, 0, 0, 73, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 120, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dwarven Artillery Shell - On Spellclick - Despawn In 1500 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38190 AND `SourceEntry`=71451 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38190, 71451, 0, 0, 9, 0, 24747, 0, 0, 0, 0, 0, '', 'Dwarven Artillery Shell - only for quest 24747');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38190;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38190 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38190, 0, 0, 0, 73, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 120, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dwarven Artillery Shell - On Spellclick - Despawn In 1500 ms');
DELETE FROM `areatrigger_scripts` WHERE `entry`=5702;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(5702, 'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5702 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5702, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 33, 38251, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Quest Credit ''Sabotage!''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=5702 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 5702, 2, 0, 9, 0, 24747, 0, 0, 0, 0, 0, '', 'Areatrigger - escape from Bael''dun Keep counts only after the sabotage'),
(22, 1, 5702, 2, 0, 29, 0, 38109, 200, 0, 1, 0, 0, '', 'Areatrigger - escape from Bael''dun Keep counts only after the sabotage'),
(22, 1, 5702, 2, 1, 9, 0, 24747, 0, 0, 0, 0, 0, '', 'Areatrigger - escape from Bael''dun Keep counts only after the sabotage'),
(22, 1, 5702, 2, 1, 29, 0, 38190, 200, 0, 1, 0, 0, '', 'Areatrigger - escape from Bael''dun Keep counts only after the sabotage');

-- 24504 Clear the High Road and 24505 Holdout at Hunter's Hill: Tunawa Stillwind and the scouts did not exist in the world (places: quest_poi)
DELETE FROM `creature` WHERE `guid` IN (472562, 472563, 472564, 472565, 472566, 472567, 472568);
DELETE FROM `creature_addon` WHERE `guid` IN (472562, 472563, 472564, 472565, 472566, 472567, 472568);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472562, 37137, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -636, -1426, 153.6, 1.2, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(472563, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -612, -1339, 163.9, 5, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472564, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -529, -1280, 154.5, 3, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472565, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -532, -1284, 155.2, 2, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472566, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -445, -1218, 166, 5, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472567, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -449, -1222, 162.7, 3, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472568, 37159, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -417, -1144, 169.2, 5, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0);

-- The calls to the zones and similar quests unlocked the first quest of the zone (NextQuestID), so a player who did not have one of them could never take it (for example 24504 from Nura Pathfinder).
-- Nobody needs them any more: 840, 26642, 28494 for 871; 28549 for 24504; 25191, 28551 for 24921; 26702, 28552 for 27210. The calls themselves stay available (no BreadcrumbForQuestId, it would close them for everybody who came without them)
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (840, 26642, 28494, 28549, 25191, 28551, 26702, 28552) AND `NextQuestID` IN (871, 24504, 24921, 27210);

-- ################ Northern Barrens, achievement 4933 ################
-- 14066 and 869: the client knows the area triggers 5482 and 5483, the server did not know their quest
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (5482, 5483);
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES
(5482, 14066),
(5483, 869);

-- 13961 Drag it Out of Them: the net did nothing and the option "<Pound this chump.>" was never offered (option type 0). The netted pillager gives up the fight, after the blow he is dragged to Togrik
-- (12 yards are near enough). He is free again after 5 minutes
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (10519, 10528) AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10519 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10519, 0, 0, 0, 9, 0, 13961, 0, 0, 0, 0, 0, '', 'Razormane Pillager - show option when quest 13961 is taken');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34503;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34503 AND `source_type`=0 AND `id` IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34503, 0, 1, 2, 8, 0, 100, 512, 65580, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Spellhit ''Grol''dom Net'' - Set Faction 35'),
(34503, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Spellhit ''Grol''dom Net'' - Set Home Position'),
(34503, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Spellhit ''Grol''dom Net'' - Set Event Phase 1'),
(34503, 0, 4, 5, 61, 0, 100, 512, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Spellhit ''Grol''dom Net'' - Evade'),
(34503, 0, 5, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 300000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Spellhit ''Grol''dom Net'' - Despawn In 5 Minutes'),
(34503, 0, 6, 0, 21, 1, 100, 512, 0, 0, 0, 0, 0, 103, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Reached Home - Set Rooted (Phase 1)'),
(34503, 0, 7, 8, 62, 0, 100, 512, 10519, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Close Gossip'),
(34503, 0, 8, 9, 61, 0, 100, 512, 0, 0, 0, 0, 0, 103, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Set Rooted Off'),
(34503, 0, 9, 10, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(34503, 0, 10, 11, 61, 0, 100, 512, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Store Targetlist'),
(34503, 0, 11, 12, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Set Event Phase 2'),
(34503, 0, 12, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 29, 2, 180, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Gossip Option 0 Selected - Start Follow Invoker'),
(34503, 0, 13, 14, 60, 2, 100, 512, 1000, 1000, 1000, 1000, 0, 15, 13961, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Update - Quest Credit ''Drag it Out of Them'' (Phase 2)'),
(34503, 0, 14, 15, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Update - Set Event Phase 3'),
(34503, 0, 15, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 10000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Update - Despawn In 10000 ms'),
(34503, 0, 16, 17, 11, 0, 100, 512, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Respawn - Restore Faction'),
(34503, 0, 17, 18, 61, 0, 100, 512, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Respawn - Add Npc Flag Gossip'),
(34503, 0, 18, 19, 61, 0, 100, 512, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Respawn - Set Event Phase 0'),
(34503, 0, 19, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 103, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razormane Pillager - On Respawn - Set Rooted Off');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=34503 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 34503, 0, 0, 9, 0, 13961, 0, 0, 0, 0, 0, '', 'Razormane Pillager - the net works only for quest 13961');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=14 AND `SourceEntry`=34503 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 14, 34503, 0, 0, 29, 1, 34513, 12, 0, 0, 0, 0, '', 'Razormane Pillager - quest credit only next to Togrik');

-- 13975 Crossroads Caravan Delivery: the option of Rocco was never offered (option type 0) and did nothing. STAND-IN: the head kodo of the caravan walks to the Crossroads, the player goes with it (not further than 60 yards away)
-- and fights three ambushes of the Burning Blade. ESTIMATE: the way (floor heights measured) and the ambushes. The credit comes at the end of the way
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10528 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10528, 0, 0, 0, 9, 0, 13975, 0, 0, 0, 0, 0, '', 'Rocco Whipshank - show option when quest 13975 is taken');
DELETE FROM `creature_text` WHERE `CreatureID`=34578;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(34578, 0, 0, 'Head ''em up! Move ''em out!', 14, 0, 100, 0, 0, 0, 0, 34626, 1, 'Rocco Whipshank - 34626');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34578;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34578 AND `source_type`=0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34578, 0, 2, 3, 62, 0, 100, 512, 10528, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rocco Whipshank - On Gossip Option 0 Selected - Close Gossip'),
(34578, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rocco Whipshank - On Gossip Option 0 Selected - Say Line 0'),
(34578, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34577, 3, 900000, 0, 0, 0, 8, 0, 0, 0, 212, -2943, 92.4, 2.6, 'Rocco Whipshank - On Gossip Option 0 Selected - Summon Creature ''Head Caravan Kodo''');
DELETE FROM `creature_text` WHERE `CreatureID`=34577;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(34577, 0, 0, 'Defend the Caravan Kodo!', 41, 0, 100, 0, 0, 0, 0, 34625, 0, 'Head Caravan Kodo - 34625');
DELETE FROM `waypoints` WHERE `entry`=34577;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(34577, 1, 194, -2932, 93.2, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 2, 155, -2911, 91.9, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 3, 115, -2890, 92.1, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 4, 75, -2870, 96.1, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 5, 36, -2849, 92, NULL, 0, 0, 0, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 6, -4, -2829, 93.5, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 7, -44, -2808, 93.3, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 8, -83, -2787, 95.1, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 9, -123, -2767, 93.7, NULL, 0, 0, 0, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 10, -163, -2746, 92.6, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 11, -202, -2726, 92.2, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 12, -242, -2705, 96.8, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 13, -281, -2684, 93.4, NULL, 0, 0, 0, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 14, -321, -2664, 93.1, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 15, -361, -2643, 96, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 16, -381, -2633, 95.7, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 17, -394, -2609, 96.3, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 18, -420, -2612, 95.7, NULL, 0, 0, 1, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads'),
(34577, 19, -440, -2602, 95.9, NULL, 0, 0, 0, 'Head Caravan Kodo - Grol''dom Farm to the Crossroads');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34577;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34577 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34577, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 53, 1, 34577, 0, 13975, 0, 0, 21, 30, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Just Summoned - Start Waypoint (Quest ''Crossroads Caravan Delivery'')'),
(34577, 0, 1, 2, 40, 0, 100, 512, 5, 34577, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 5 Reached - Pause Waypoint'),
(34577, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 5 Reached - Say Line 0'),
(34577, 0, 3, 4, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, 42, -2835, 94, 0, 'Head Caravan Kodo - On Waypoint 5 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 4, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, 30, -2863, 92.3, 0, 'Head Caravan Kodo - On Waypoint 5 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 5, 6, 40, 0, 100, 512, 9, 34577, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 9 Reached - Pause Waypoint'),
(34577, 0, 6, 7, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 9 Reached - Say Line 0'),
(34577, 0, 7, 8, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -117, -2753, 93.9, 0, 'Head Caravan Kodo - On Waypoint 9 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 8, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -129, -2781, 92.3, 0, 'Head Caravan Kodo - On Waypoint 9 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 9, 10, 40, 0, 100, 512, 13, 34577, 0, 0, 0, 54, 20000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 13 Reached - Pause Waypoint'),
(34577, 0, 10, 11, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint 13 Reached - Say Line 0'),
(34577, 0, 11, 12, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -275, -2670, 92.7, 0, 'Head Caravan Kodo - On Waypoint 13 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 12, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 12, 34594, 4, 30000, 0, 0, 0, 8, 0, 0, 0, -287, -2698, 93.9, 0, 'Head Caravan Kodo - On Waypoint 13 Reached - Summon Creature ''Burning Blade Raider'''),
(34577, 0, 13, 0, 58, 0, 100, 512, 0, 34577, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Head Caravan Kodo - On Waypoint Finished - Despawn In 8000 ms');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34594;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34594 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34594, 0, 0, 0, 54, 0, 100, 512, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Burning Blade Raider - On Just Summoned - Attack Closest Player');

-- 13995 King of Centaur Mountain: Gorgal Angerscar did nothing after the quest was taken. He goes to Kurak and fights him, everybody with the quest within 50 yards gets the credit when Kurak dies
DELETE FROM `creature_text` WHERE `CreatureID`=34634;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(34634, 0, 0, 'Sneak, sneak, sneak. Let me tell you something about Gorgal: Gorgal doesn''t sneak.', 12, 0, 100, 0, 0, 0, 0, 34895, 0, 'Gorgal Angerscar - 34895'),
(34634, 1, 0, 'Ha hah! That was glorious! I would fight by your side any day, $n.', 12, 0, 100, 0, 0, 0, 0, 34896, 0, 'Gorgal Angerscar - 34896');
DELETE FROM `creature_text` WHERE `CreatureID`=34638;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(34638, 0, 0, 'Wait ''til Shoe hears about THIS.', 12, 0, 100, 0, 0, 0, 0, 34893, 0, 'Shoe - 34893');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34634;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34634 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34634, 0, 0, 0, 19, 0, 100, 512, 13995, 0, 0, 0, 0, 80, 3463400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Quest ''King of Centaur Mountain'' Taken - Run Script'),
(34634, 0, 1, 0, 64, 0, 100, 512, 0, 0, 0, 0, 0, 80, 3463400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Gossip Hello - Run Script'),
(34634, 0, 2, 0, 34, 0, 100, 512, 8, 1, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 34635, 40, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Reached Point 1 - Start Attacking Kurak'),
(34634, 0, 3, 0, 38, 0, 100, 512, 0, 1, 0, 0, 0, 80, 3463401, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Data Set 0 1 - Run Script');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=34634 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 34634, 0, 0, 9, 0, 13995, 0, 0, 0, 0, 0, '', 'Gorgal Angerscar - start again only for quest 13995');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3463400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3463400, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Say Line 0'),
(3463400, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 34638, 20, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Say Line 0 (Shoe)'),
(3463400, 9, 2, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Set Run On'),
(3463400, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -1161, -2957, 93.6, 0.2, 'Gorgal Angerscar - On Script - Move To Position'),
(3463400, 9, 4, 0, 0, 0, 100, 0, 90000, 90000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Evade');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3463401 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3463401, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 21, 50, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Say Line 1'),
(3463401, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Script - Evade');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34635;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34635 AND `source_type`=0 AND `id` IN (1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34635, 0, 1, 2, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 34635, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Kurak - On Just Died - Quest Credit ''King of Centaur Mountain'' (Kurak)'),
(34635, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 15, 13995, 0, 0, 0, 0, 0, 18, 50, 0, 0, 0, 0, 0, 0, 'Kurak - On Just Died - Quest Credit ''King of Centaur Mountain'''),
(34635, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 34634, 60, 0, 0, 0, 0, 0, 'Kurak - On Just Died - Set Data 0 1 (Gorgal Angerscar)');

-- 14063 Mutiny, Mon!: the horn (spell 66204) needs the spell focus 1617 on the deck of the Maiden's Dagger, the object 195216 was missing, and its event 21888 was empty. Three mutineers come aboard,
-- Alicia Cuthbert waits below decks. ESTIMATE: the places on the ship (floor heights measured)
DELETE FROM `gameobject` WHERE `guid` IN (471951);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471951, 195216, 1, 0, 0, 1, 0, 1, 169, 0, -1, -1672, -4378, 10.7, 0, 0, 0, 0.0, 1.0, 120, 255, 1, '', 0);
DELETE FROM `event_scripts` WHERE `id`=21888;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(21888, 1, 10, 34782, 300000, 0, -1645, -4384, 5.4, 2.9),
(21888, 2, 10, 34790, 120000, 0, -1675, -4378, 10.8, 0),
(21888, 2, 10, 34790, 120000, 0, -1684, -4376, 10.8, 0),
(21888, 2, 10, 34790, 120000, 0, -1678, -4374, 10.7, 0);
DELETE FROM `creature_text` WHERE `CreatureID`=34790;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(34790, 0, 0, 'Mutiny!', 14, 0, 100, 0, 0, 0, 0, 35074, 1, 'Southsea Mutineer - 35074');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34790;
-- The three combat rows of the mutineers stay as they were, only row 3 is new
DELETE FROM `smart_scripts` WHERE `entryorguid`=34790 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34790, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Southsea Mutineer - In Combat - Cast ''Shoot'''),
(34790, 0, 1, 0, 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Southsea Mutineer - Between 0-15% Health - Flee For Assist (No Repeat)'),
(34790, 0, 2, 0, 0, 0, 100, 0, 8000, 9000, 120000, 120000, 0, 11, 32064, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Southsea Mutineer - In Combat - Cast ''Battle Shout'''),
(34790, 0, 3, 0, 54, 0, 40, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Southsea Mutineer - On Just Summoned - Say Line 0');

-- 29110 Mor'shan Caravan Rescue and 29112 Demon Seed: Balgor Whipshank did not exist in the world (place: quest_poi, among the Burning Blade on Dreadmist Peak). His guards do not fight him
DELETE FROM `creature` WHERE `guid` IN (472569);
DELETE FROM `creature_addon` WHERE `guid` IN (472569);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472569, 52309, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 309, -2158, 214.3, 5.1, 120, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=52309;
DELETE FROM `smart_scripts` WHERE `entryorguid`=52309 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(52309, 0, 0, 0, 11, 0, 100, 512, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Balgor Whipshank - On Respawn - Set Flags Immune To Players & Immune To NPC''s');
