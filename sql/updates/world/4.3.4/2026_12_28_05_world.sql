-- The Slave Pens (map 547), The Underbog (map 546), The Steamvault (map 545)

-- Mekgineer Steamrigger: his call for the mechanics (the sound was right, the text was that of an aggro line)
UPDATE `creature_text` SET `Text`='Tune ''em up good, boys!', `BroadcastTextId`=14602 WHERE `CreatureID`=17796 AND `GroupID`=0 AND `ID`=0;

-- Warlord Kalithresh: the channel of the Naga Distillers
DELETE FROM `spell_script_names` WHERE `spell_id`=31543 AND `ScriptName`='spell_kalithresh_warlords_rage_naga';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31543, 'spell_kalithresh_warlords_rage_naga');

-- Warlord Kalithresh: everybody sees that he uses a distiller
DELETE FROM `creature_text` WHERE `CreatureID`=17798 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17798, 5, 0, '%s begins to channel from the nearby distiller...', 16, 0, 100, 0, 0, 0, 0, 19166, 1, 'kalithresh EMOTE_DISTILLER');

-- The Steamvault: the Coilfang Slavemasters call the Dreghood Slaves around them
DELETE FROM `creature_text` WHERE `CreatureID`=17805 AND `GroupID`=1;
DELETE FROM `creature_text` WHERE `CreatureID`=17799 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17805, 1, 0, 'Assist me slaves!', 14, 0, 100, 0, 0, 0, 0, 18972, 0, 'Coilfang Slavemaster - call for help'),
(17799, 0, 0, 'Free at last!', 14, 0, 100, 0, 0, 0, 0, 18707, 0, 'Dreghood Slave - freed'),
(17799, 0, 1, 'Thank you!', 14, 0, 100, 0, 0, 0, 0, 18708, 0, 'Dreghood Slave - freed'),
(17799, 0, 2, 'How can we ever repay you for this?', 14, 0, 100, 0, 0, 0, 0, 18710, 0, 'Dreghood Slave - freed'),
(17799, 0, 3, 'We have waited forever for this day to come!', 14, 0, 100, 0, 0, 0, 0, 18711, 0, 'Dreghood Slave - freed'),
(17799, 0, 4, 'The pain is finally over.', 14, 0, 100, 0, 0, 0, 0, 18712, 0, 'Dreghood Slave - freed'),
(17799, 0, 5, 'I spit on the corpse of these filthy naga.', 14, 0, 100, 0, 0, 0, 0, 18713, 0, 'Dreghood Slave - freed');
DELETE FROM `smart_scripts` WHERE `entryorguid`=17805 AND `source_type`=0 AND `id` IN (4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17805, 0, 4, 5, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Slavemaster - On Aggro - Say Line 1'),
(17805, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 35, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Slavemaster - On Aggro - Set Instance Data 6 to Self (Call the Slaves)'),
(17805, 0, 6, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 35, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Slavemaster - On Evade - Set Instance Data 7 to Self (Send the Slaves Back)');

-- The Slave Pens: the Coilfang Slavehandlers call the Wastewalkers around them every time, not only the yell of one in five
DELETE FROM `creature_text` WHERE `CreatureID` IN (17963, 17964) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17963, 0, 0, 'Free at last!', 14, 0, 100, 0, 0, 0, 0, 18707, 0, 'Wastewalker Slave - freed'),
(17963, 0, 1, 'Thank you!', 14, 0, 100, 0, 0, 0, 0, 18708, 0, 'Wastewalker Slave - freed'),
(17963, 0, 2, 'How can we ever repay you for this?', 14, 0, 100, 0, 0, 0, 0, 18710, 0, 'Wastewalker Slave - freed'),
(17963, 0, 3, 'We have waited forever for this day to come!', 14, 0, 100, 0, 0, 0, 0, 18711, 0, 'Wastewalker Slave - freed'),
(17963, 0, 4, 'The pain is finally over.', 14, 0, 100, 0, 0, 0, 0, 18712, 0, 'Wastewalker Slave - freed'),
(17963, 0, 5, 'I spit on the corpse of these filthy naga.', 14, 0, 100, 0, 0, 0, 0, 18713, 0, 'Wastewalker Slave - freed'),
(17964, 0, 0, 'Free at last!', 14, 0, 100, 0, 0, 0, 0, 18707, 0, 'Wastewalker Worker - freed'),
(17964, 0, 1, 'Thank you!', 14, 0, 100, 0, 0, 0, 0, 18708, 0, 'Wastewalker Worker - freed'),
(17964, 0, 2, 'How can we ever repay you for this?', 14, 0, 100, 0, 0, 0, 0, 18710, 0, 'Wastewalker Worker - freed'),
(17964, 0, 3, 'We have waited forever for this day to come!', 14, 0, 100, 0, 0, 0, 0, 18711, 0, 'Wastewalker Worker - freed'),
(17964, 0, 4, 'The pain is finally over.', 14, 0, 100, 0, 0, 0, 0, 18712, 0, 'Wastewalker Worker - freed'),
(17964, 0, 5, 'I spit on the corpse of these filthy naga.', 14, 0, 100, 0, 0, 0, 0, 18713, 0, 'Wastewalker Worker - freed');
UPDATE `smart_scripts` SET `event_chance`=100, `link`=5 WHERE `entryorguid`=17959 AND `source_type`=0 AND `id`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=17959 AND `source_type`=0 AND `id` IN (5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17959, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 35, 20, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Slavehandler - On Aggro - Set Instance Data 20 to Self (Call the Slaves)'),
(17959, 0, 6, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 35, 21, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Slavehandler - On Evade - Set Instance Data 21 to Self (Send the Slaves Back)');

-- Coilfang Champion: his yell when Naturalist Bite is freed
UPDATE `smart_scripts` SET `link`=4 WHERE `entryorguid`=17957 AND `source_type`=0 AND `id`=3;
DELETE FROM `smart_scripts` WHERE `entryorguid`=17957 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17957, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Coilfang Champion - On Just Summoned - Say Line 0');

-- Mennu the Betrayer: his totems had no effect in heroic because the spells of the normal templates were missing
UPDATE `creature_template` SET `spell1`=34978 WHERE `entry`=22322;
UPDATE `creature_template` SET `spell1`=31986 WHERE `entry`=19900;
DELETE FROM `creature_template_addon` WHERE `entry`=19897;
INSERT INTO `creature_template_addon` (`entry`, `SheathState`, `auras`) VALUES
(19897, 1, '31982');

-- Corrupted Nova Totem: Fire Nova after 18 seconds or at once when it is destroyed ('Explode' needs an enemy as target and always failed)
DELETE FROM `smart_scripts` WHERE `entryorguid`=18179 AND `source_type`=0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18179, 0, 2, 4, 60, 0, 100, 7, 18000, 18000, 0, 0, 0, 11, 16635, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Corrupted Nova Totem - On Update (18 Seconds) - Cast ''Fire Nova'' (No Repeat) (Dungeon)'),
(18179, 0, 3, 0, 6, 0, 100, 6, 0, 0, 0, 0, 0, 11, 16635, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Corrupted Nova Totem - On Just Died - Cast ''Fire Nova'' (Dungeon)'),
(18179, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Corrupted Nova Totem - On Update (18 Seconds) - Despawn');

-- Quagmirran respawned after two hours in the same instance, the other bosses do not
UPDATE `creature` SET `spawntimesecs`=43200 WHERE `guid`=80260 AND `id`=17942;

-- Ahune: levels since patch 4.1.0, the health comes from the level
UPDATE `creature_template` SET `minlevel`=87, `maxlevel`=87 WHERE `entry`=25740;
UPDATE `creature_template` SET `minlevel`=85, `maxlevel`=85 WHERE `entry` IN (25755, 25756, 25757, 25865, 26341);

-- Skar'this the Summoner stands at the ice stone during the Midsummer Fire Festival
DELETE FROM `creature` WHERE `guid`=415200;
INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(415200, 40446, 547, 1, 1, -75, -163, -2.727, 0.155, 86400, 0, 0);
DELETE FROM `game_event_creature` WHERE `eventEntry`=1 AND `guid`=415200;
INSERT INTO `game_event_creature` (`eventEntry`, `guid`) VALUES
(1, 415200);

-- Skar'this only appears in the version of the dungeon finder (spawned by the instance script): with level 80 he would kill the groups of the normal dungeon
DELETE FROM `spawn_group_template` WHERE `groupId`=646;
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(646, 'The Slave Pens - Skar''this the Summoner (only for Ahune)', 4);
DELETE FROM `spawn_group` WHERE `groupId`=646;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(646, 0, 415200);

-- The enemies of the first two rooms are absent in the version of the dungeon finder for Ahune
DELETE FROM `spawn_group_template` WHERE `groupId`=645;
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(645, 'The Slave Pens - Enemies of the first two rooms (absent for Ahune)', 32);
DELETE FROM `spawn_group` WHERE `groupId`=645;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(645, 0, 79528),
(645, 0, 79540),
(645, 0, 79543),
(645, 0, 79544),
(645, 0, 79545),
(645, 0, 79850),
(645, 0, 79855),
(645, 0, 135096),
(645, 0, 135097),
(645, 0, 135099),
(645, 0, 79495),
(645, 0, 79546),
(645, 0, 79571),
(645, 0, 79655),
(645, 0, 79657),
(645, 0, 79856),
(645, 0, 79858),
(645, 0, 80219),
(645, 0, 80235),
(645, 0, 135094),
(645, 0, 135095),
(645, 0, 135098),
(645, 0, 52353),
(645, 0, 72370),
(645, 0, 79364),
(645, 0, 79547),
(645, 0, 86371),
(645, 0, 88902),
(645, 0, 57017),
(645, 0, 57018),
(645, 0, 61959),
(645, 0, 79359),
(645, 0, 79382),
(645, 0, 57878),
(645, 0, 79416),
(645, 0, 76520),
(645, 0, 79426),
(645, 0, 52365),
(645, 0, 52367),
(645, 0, 52368),
(645, 0, 52371),
(645, 0, 52373),
(645, 0, 52374),
(645, 0, 52382),
(645, 0, 52394),
(645, 0, 52395),
(645, 0, 52396),
(645, 0, 135059),
(645, 0, 52366),
(645, 0, 52370),
(645, 0, 52372),
(645, 0, 52375),
(645, 0, 52380),
(645, 0, 52381),
(645, 0, 52384),
(645, 0, 52385),
(645, 0, 52387),
(645, 0, 52389),
(645, 0, 52393),
(645, 0, 52397),
(645, 0, 52398),
(645, 0, 79722),
(645, 0, 79424);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=33 AND `SourceEntry`=645;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(33, 0, 645, 0, 0, 13, 0, 22, 0, 0, 0, 0, 0, '', 'The Slave Pens - Enemies of the first two rooms only spawn if the dungeon was not entered for Ahune');

-- Swamplord Musel'ek and Claw: the order is repeated while Claw lives and enrages him, Claw is never brought back to life. He gives up at 20% health
-- instead of dying, also before the death of his master, and is restored if the fight is lost. Musel'ek runs away from a near enemy after the trap (spell script) and shoots
DELETE FROM `spell_script_names` WHERE `spell_id`=31946 AND `ScriptName`='spell_muselek_throw_freezing_trap';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31946, 'spell_muselek_throw_freezing_trap');
DELETE FROM `smart_scripts` WHERE `entryorguid`=17826 AND `source_type`=0 AND `id` IN (4, 5, 11, 12, 13, 14, 17, 18, 19, 20, 21, 22, 23);
DELETE FROM `smart_scripts` WHERE `entryorguid`=17827 AND `source_type`=0 AND `id` IN (2, 4, 6, 7, 8, 9);
DELETE FROM `smart_scripts` WHERE `entryorguid`=1782700 AND `source_type`=9 AND `id`=12;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17826, 0, 4, 17, 0, 0, 100, 6, 14000, 20000, 12000, 16000, 0, 11, 31946, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - In Combat - Cast ''Throw Freezing Trap'' (Dungeon)'),
(17826, 0, 5, 6, 0, 0, 100, 6, 12500, 21500, 20000, 30000, 0, 11, 31623, 0, 0, 0, 0, 0, 6, 40, 1, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - In Combat - Cast ''Aimed Shot'' (Dungeon)'),
(17826, 0, 11, 0, 6, 0, 100, 6, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - On Just Died - Say Line 3 (Dungeon)'),
(17826, 0, 12, 0, 7, 0, 100, 6, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 17827, 200, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - On Evade - Set Data 0 2 (Dungeon)'),
(17826, 0, 13, 14, 38, 0, 100, 6, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - On Data Set 0 1 - Say Line 0 (Dungeon)'),
(17826, 0, 14, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 3, 0, 0, 0, 0, 19, 17827, 100, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - On Data Set 0 1 - Set Data 0 3 (Dungeon)'),
(17826, 0, 17, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - In Combat - Disable Combat Movement (Dungeon)'),
(17826, 0, 18, 0, 34, 0, 100, 6, 8, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swamplord Musel''ek - On Point Reached - Disable Combat Movement (Dungeon)'),
(17827, 0, 2, 0, 0, 0, 100, 6, 6000, 10000, 12000, 50000, 0, 45, 0, 1, 0, 0, 0, 0, 19, 17826, 100, 0, 0, 0, 0, 0, 'Claw - In Combat - Set Data 0 1 (Dungeon)'),
(17827, 0, 4, 9, 2, 0, 100, 519, 0, 20, 0, 0, 0, 80, 1782700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Claw - Between 0-20% Health - Run Script (Dungeon)'),
(17827, 0, 6, 0, 38, 0, 100, 6, 0, 3, 0, 0, 0, 11, 34971, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Claw - On Data Set 0 3 - Cast ''Frenzy'' (Dungeon)'),
(17827, 0, 7, 0, 38, 1, 100, 518, 0, 2, 0, 0, 0, 41, 0, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Claw - On Data Set 0 2 - Despawn And Respawn (Phase 1) (Dungeon)'),
(17827, 0, 8, 0, 4, 0, 100, 6, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Claw - On Aggro - Set Invincibility Hp 1 (Dungeon)'),
(17827, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Claw - Between 0-20% Health - Set Event Phase 1 (Dungeon)');

-- Ghaz'an: swims in the water of the chamber until the players come near the end of the walkway, then he climbs onto his platform (path and area trigger in the instance script)
UPDATE `creature` SET `position_x`=251, `position_y`=-398, `position_z`=47.5, `orientation`=3.3 WHERE `guid`=56111 AND `id`=18105;
DELETE FROM `waypoint_data` WHERE `id`=561110;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`) VALUES
(561110, 1, 238, -400, 47.5),
(561110, 2, 222, -409, 47.5),
(561110, 3, 210, -424, 47.5),
(561110, 4, 205, -443, 47.5),
(561110, 5, 211, -457, 47.5),
(561110, 6, 221, -446, 47.5),
(561110, 7, 229, -430, 47.5),
(561110, 8, 241, -418, 47.5),
(561110, 9, 256, -407, 47.5),
(561110, 10, 251, -398, 47.5);
DELETE FROM `waypoint_data_addon` WHERE `PathID`=561110;
INSERT INTO `waypoint_data_addon` (`PathID`, `PointID`, `SplinePointIndex`, `PositionX`, `PositionY`, `PositionZ`) VALUES
(561110, 1, 0, 244.5, -399, 47.5),
(561110, 2, 0, 230, -404.5, 47.5),
(561110, 3, 0, 216, -416.5, 47.5),
(561110, 4, 0, 207.5, -433.5, 47.5),
(561110, 5, 0, 208, -450, 47.5),
(561110, 6, 0, 216, -451.5, 47.5),
(561110, 7, 0, 225, -438, 47.5),
(561110, 8, 0, 235, -424, 47.5),
(561110, 9, 0, 248.5, -412.5, 47.5),
(561110, 10, 0, 253.5, -402.5, 47.5);
DELETE FROM `areatrigger_scripts` WHERE `entry`=4303;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(4303, 'at_underbog_ghazan');
DELETE FROM `smart_scripts` WHERE `entryorguid`=18105 AND `source_type`=0 AND `id`=7;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18105, 0, 7, 0, 34, 0, 100, 6, 8, 1, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ghaz''an - On Point 1 Reached - Set Orientation Home Position (Dungeon)');

-- The Black Stalker walks around in her room
UPDATE `creature` SET `wander_distance`=10, `MovementType`=1 WHERE `guid`=57012 AND `id`=17882;

-- Hungarfen: the poison of the Spore Cloud only hits players
DELETE FROM `spell_script_names` WHERE `spell_id`=34168 AND `ScriptName`='spell_hungarfen_spore_cloud';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(34168, 'spell_hungarfen_spore_cloud');

-- The Black Stalker: Levitate hits the player it is cast at
DELETE FROM `spell_script_names` WHERE `spell_id`=31704 AND `ScriptName`='spell_black_stalker_levitate';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31704, 'spell_black_stalker_levitate');
