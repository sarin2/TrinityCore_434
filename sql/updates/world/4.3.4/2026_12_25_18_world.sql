-- Fortune and Glory (27748): the Obsidian Colossus in the Temple of Uldum never woke up, and the quests before it could not be taken
-- Positions of the quest givers come from the quest points of interest, texts from broadcast_text, spells from the client
-- Estimates: Sullah stands beside Harrison in the Chamber of the Moon, wake-up range, respawn of the infantry, place of the usable artillery

-- Harrison Jones and Sullah
DELETE FROM `creature` WHERE `guid` BETWEEN 399701 AND 399705;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399701, 48621, 1, 5034, 5672, 1, 169, -8986, 22, -17.99, 4.1, 120, 0, 0), -- Sullah (28482)
(399702, 48698, 1, 5034, 5685, 1, 169, -8270, -81, 320.29, 2.86, 120, 0, 0), -- Harrison Jones at Pilgrim's Precipice (28482, 28497, 28613)
(399703, 48699, 1, 5034, 5685, 1, 169, -8264, -119, 320.06, 2.8, 120, 0, 0), -- Confiscated Artillery which can be used
(399704, 47158, 1, 5034, 5671, 1, 169, -8681, 204, 338.87, 5.36, 120, 0, 0), -- Harrison Jones at the top of Maker's Ascent (28613, 27748)
(399705, 49151, 1, 5034, 5671, 1, 169, -8841, 377, 353.57, 5.44, 120, 0, 0); -- Harrison Jones behind the colossus (27748, 28612)

-- Fire From the Sky (28497): the artillery calls the spotter seat, the seat marks targets and the shelling gives the credit
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777216 WHERE `entry`=48699;
UPDATE `creature_template` SET `VehicleId`=1346, `unit_flags` = `unit_flags` | 768, `AIName`='SmartAI' WHERE `entry`=48728;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47048, 48629, 48631);
UPDATE `creature_template_addon` SET `visibilityDistanceType`=4 WHERE `entry` IN (48629, 48631); -- like 48713 and 48720, the stairs are more than 200 yards away from the artillery
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=48699;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(48699, 90800, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=48699 AND `SourceEntry`=90800;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=91108;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=47048 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(18, 48699, 90800, 0, 0, 9, 0, 28497, 0, 0, 0, 'Confiscated Artillery - quest Fire From the Sky taken'),
(13, 3, 91108, 0, 0, 31, 0, 3, 48629, 0, 0, 'Battery Shock hits Schnottz Infantryman'),
(13, 3, 91108, 0, 1, 31, 0, 3, 48631, 0, 0, 'Battery Shock hits Schnottz Elite Infantryman'),
(22, 1, 47048, 0, 0, 9, 0, 27748, 0, 0, 0, 'Temple of Uldum Sensor - quest Fortune and Glory taken');
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=46646; -- the stun is added when he is back home, otherwise he would fall asleep on the way
DELETE FROM `smart_scripts` WHERE `entryorguid`=48631 AND `source_type`=0 AND `id` BETWEEN 3 AND 7;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46646 AND `source_type`=0 AND `id` BETWEEN 3 AND 13;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48728 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48629 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47048 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48728, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 134, 90763, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Artillery Spotter Seat - On Just Summoned - Summoner Casts \'Ride Confiscated Artillery\''),
(48728, 0, 1, 2, 28, 0, 100, 512, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Artillery Spotter Seat - On Passenger Removed - Store Passenger'),
(48728, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 500, 500, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Artillery Spotter Seat - On Passenger Removed - Create Timed Event'),
(48728, 0, 3, 4, 59, 0, 100, 512, 1, 0, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 12, 1, 0, 0, -8262, -112, 320, 2.8, 'Artillery Spotter Seat - On Timed Event - Teleport Passenger to the Artillery'),
(48728, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Artillery Spotter Seat - On Timed Event - Despawn'),
(48629, 0, 0, 1, 8, 0, 100, 1, 91108, 0, 0, 0, 0, 134, 91122, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Spellhit \'Battery Shock\' - Invoker Casts \'Kill Credit\''),
(48629, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Spellhit \'Battery Shock\' - Set Active On'),
(48629, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 600, 600, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Spellhit \'Battery Shock\' - Create Timed Event'),
(48629, 0, 3, 4, 59, 0, 100, 0, 1, 0, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Timed Event - Kill Self'),
(48629, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Timed Event - Despawn'),
(47048, 0, 0, 1, 10, 0, 100, 0, 1, 15, 3000, 3000, 1, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Temple of Uldum Sensor - On Player in Line of Sight - Store Target'),
(47048, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 0, 0, 10, 290103, 46646, 0, 0, 0, 0, 0, 'Temple of Uldum Sensor - On Player in Line of Sight - Send Target to Obsidian Colossus'),
(47048, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 10, 290103, 46646, 0, 0, 0, 0, 0, 'Temple of Uldum Sensor - On Player in Line of Sight - Set Data 1 1'),
(48631, 0, 3, 4, 8, 0, 100, 1, 91108, 0, 0, 0, 0, 134, 91122, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Spellhit \'Battery Shock\' - Invoker Casts \'Kill Credit\''),
(48631, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Spellhit \'Battery Shock\' - Set Active On'),
(48631, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 600, 600, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Spellhit \'Battery Shock\' - Create Timed Event'),
(48631, 0, 6, 7, 59, 0, 100, 0, 1, 0, 0, 0, 0, 51, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Timed Event - Kill Self'),
(48631, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Timed Event - Despawn'),
(46646, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - In Combat - Say Line 1'),
(46646, 0, 4, 5, 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Reset - Set Event Phase 1'),
(46646, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Reset - Set Flag Not Selectable'),
(46646, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 75, 86985, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Reset - Add Aura'),
(46646, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Reset - Set Active Off'),
(46646, 0, 8, 9, 38, 1, 100, 0, 1, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Set Event Phase 2'),
(46646, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 86985, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Remove Aura'),
(46646, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33554432, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Remove Flag Not Selectable'),
(46646, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Set Active On'),
(46646, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Say Line 0'),
(46646, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Obsidian Colossus - On Data Set 1 1 - Start Attacking');
UPDATE `smart_scripts` SET `link`=3 WHERE `entryorguid`=46646 AND `source_type`=0 AND `id`=2;
DELETE FROM `creature_text` WHERE `CreatureID`=46646;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(46646, 0, 0, 'Destroy the Obsidian Colossus!', 42, 0, 100, 0, 0, 0, 47270, 0, 'Obsidian Colossus - Wakes up'),
(46646, 1, 0, 'Get behind the Colossus!', 42, 0, 100, 0, 0, 0, 47372, 0, 'Obsidian Colossus - Sweeping Attack');
