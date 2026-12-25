-- Dimensius the All-Devouring (10439): Captain Saeed leads his troops to Dimensius and starts the fight on the player's command
-- Path, order of the event and texts follow the script of the older game versions, spells come from the client and the creature templates
-- Estimates: timers of the spells, formation, respawn time; the quest does not fail when Saeed dies, the player may finish the fight alone

UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 0x00200000 WHERE `entry`=19554; -- the troops do most of the damage
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (19554, 20985, 20984, 21783, 21805, 21780);
UPDATE `creature` SET `spawntimesecs`=120 WHERE `guid` IN (73766, 73763, 73764, 73765, 76162, 76163, 76164, 76165, 76080, 76081);

-- Saeed goes on at once after the player talked to him
DELETE FROM `creature_template_movement` WHERE `CreatureId`=20985;
INSERT INTO `creature_template_movement` (`CreatureId`, `HoverInitiallyEnabled`, `GravityInitiallyDisabled`, `InteractionPauseTimer`) VALUES
(20985, 0, 0, 0);

-- The troops follow Saeed
DELETE FROM `creature_formations` WHERE `LeaderGUID`=73766 OR `MemberGUID` IN (73766, 73763, 73764, 73765, 76162, 76163, 76164, 76165, 76080, 76081);
INSERT INTO `creature_formations` (`LeaderGUID`, `MemberGUID`, `FollowDistance`, `FollowAngle`, `GroupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(73766, 73766, 0, 0, 515, -1, -1),
(73766, 73763, 4, 150, 515, -1, -1),
(73766, 73764, 4, 180, 515, -1, -1),
(73766, 73765, 4, 210, 515, -1, -1),
(73766, 76162, 7, 155, 515, -1, -1),
(73766, 76163, 7, 170, 515, -1, -1),
(73766, 76164, 7, 190, 515, -1, -1),
(73766, 76165, 7, 205, 515, -1, -1),
(73766, 76080, 10, 172, 515, -1, -1),
(73766, 76081, 10, 188, 515, -1, -1);

DELETE FROM `waypoints` WHERE `entry`=20985;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(20985, 1, 4254.23, 2108.69, 144.247, 'Captain Saeed'),
(20985, 2, 4239.06, 2114.86, 146.952, 'Captain Saeed'),
(20985, 3, 4225.45, 2118.14, 152.244, 'Captain Saeed'),
(20985, 4, 4211.32, 2107.93, 156.698, 'Captain Saeed'),
(20985, 5, 4206.56, 2104.48, 160.319, 'Captain Saeed'),
(20985, 6, 4178.02, 2075.21, 163.157, 'Captain Saeed'),
(20985, 7, 4175.38, 2061.21, 167.984, 'Captain Saeed'),
(20985, 8, 4188.63, 2023.8, 184.663, 'Captain Saeed'),
(20985, 9, 4173.8, 1993.33, 204.116, 'Captain Saeed'),
(20985, 10, 4142.52, 1973.01, 218.002, 'Captain Saeed'),
(20985, 11, 4101.52, 2007.56, 230.967, 'Captain Saeed'),
(20985, 12, 4092.63, 2026.51, 236.429, 'Captain Saeed'),
(20985, 13, 4059.49, 2060.78, 250.161, 'Captain Saeed'),
(20985, 14, 4032.52, 2077.06, 254.449, 'Captain Saeed'),
(20985, 15, 4001.34, 2099.2, 254.212, 'Captain Saeed'),
(20985, 16, 3993.95, 2090.21, 254.32, 'Captain Saeed'),
(20985, 17, 3989.37, 2083.43, 256.391, 'Captain Saeed'),
(20985, 18, 3951.24, 2024.99, 257.005, 'Captain Saeed'),
(20985, 19, 3936.4, 2003, 255.68, 'Captain Saeed');

-- Gossip
DELETE FROM `gossip_menu` WHERE `MenuID`=8230;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(8230, 10232);
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (8228, 8230);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(8228, 0, 0, 'I am that fleshling, Saeed. Let\'s go!', 18639, 1, 1),
(8230, 0, 0, 'I am ready. Let\'s make history!', 18641, 1, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (8228, 8230);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=37422;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=20985 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 8228, 0, 0, 0, 9, 0, 10439, 0, 0, 0, 'Captain Saeed - quest Dimensius the All-Devouring taken'),
(15, 8230, 0, 0, 0, 9, 0, 10439, 0, 0, 0, 'Captain Saeed - quest Dimensius the All-Devouring taken'),
(22, 24, 20985, 0, 0, 29, 1, 19554, 60, 0, 0, 'Captain Saeed - Dimensius is there and alive'),
(13, 1, 37422, 0, 0, 31, 0, 3, 20984, 0, 0, 'Consume targets Protectorate Defender'),
(13, 1, 37422, 0, 1, 31, 0, 3, 21783, 0, 0, 'Consume targets Protectorate Regenerator'),
(13, 1, 37422, 0, 2, 31, 0, 3, 21805, 0, 0, 'Consume targets Protectorate Avenger');

DELETE FROM `smart_scripts` WHERE `entryorguid`=20985 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2098500 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=20984 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=21783 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=21805 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=19554 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=21780 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(20985, 0, 0, 1, 62, 0, 100, 0, 8228, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Close Gossip'),
(20985, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 20985, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Quest Credit'),
(20985, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Active On'),
(20985, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Event Phase 1'),
(20985, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(20985, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 250, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Faction'),
(20985, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Say Line 0'),
(20985, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 20984, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Data 1 1 on Defenders'),
(20985, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 21783, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Data 1 1 on Regenerators'),
(20985, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 21805, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Data 1 1 on Avengers'),
(20985, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 20985, 0, 0, 0, 2, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Start Waypoint'),
(20985, 0, 11, 12, 40, 0, 100, 0, 16, 20985, 0, 0, 0, 54, 900000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 16 Reached - Pause Waypoint'),
(20985, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 16 Reached - Set Event Phase 2'),
(20985, 0, 13, 14, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 16 Reached - Say Line 1'),
(20985, 0, 14, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 16 Reached - Add Npc Flag Gossip'),
(20985, 0, 15, 0, 64, 2, 100, 0, 0, 0, 0, 0, 0, 98, 8230, 10232, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Hello - Send Gossip'),
(20985, 0, 16, 17, 62, 2, 100, 0, 8230, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Close Gossip'),
(20985, 0, 17, 18, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(20985, 0, 18, 19, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Set Event Phase 1'),
(20985, 0, 19, 20, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Say Line 2'),
(20985, 0, 20, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Gossip Option 0 Selected - Resume Waypoint'),
(20985, 0, 21, 22, 40, 0, 100, 0, 18, 20985, 0, 0, 0, 54, 1800000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 18 Reached - Pause Waypoint'),
(20985, 0, 22, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Waypoint 18 Reached - Set Event Phase 3'),
(20985, 0, 23, 0, 60, 4, 100, 0, 2000, 2000, 3000, 3000, 0, 80, 2098500, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Update - Run Script'),
(20985, 0, 24, 25, 38, 0, 100, 0, 2, 1, 0, 0, 0, 22, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Set Event Phase 5'),
(20985, 0, 25, 26, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Say Line 4'),
(20985, 0, 26, 27, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 20000, 60, 0, 0, 0, 0, 11, 20984, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Despawn on Defenders'),
(20985, 0, 27, 28, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 20000, 60, 0, 0, 0, 0, 11, 21783, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Despawn on Regenerators'),
(20985, 0, 28, 29, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 20000, 60, 0, 0, 0, 0, 11, 21805, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Despawn on Avengers'),
(20985, 0, 29, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 20000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Data Set 2 1 - Despawn'),
(20985, 0, 30, 31, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 11, 20984, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Just Died - Set Data 3 1 on Defenders'),
(20985, 0, 31, 32, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 11, 21783, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Just Died - Set Data 3 1 on Regenerators'),
(20985, 0, 32, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 11, 21805, 200, 0, 0, 0, 0, 0, 'Captain Saeed - On Just Died - Set Data 3 1 on Avengers'),
(20985, 0, 33, 34, 1, 8, 100, 0, 20000, 20000, 20000, 20000, 0, 41, 1000, 30, 0, 0, 0, 0, 11, 20984, 200, 0, 0, 0, 0, 0, 'Captain Saeed - Out of Combat - Despawn on Defenders'),
(20985, 0, 34, 35, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 30, 0, 0, 0, 0, 11, 21783, 200, 0, 0, 0, 0, 0, 'Captain Saeed - Out of Combat - Despawn on Regenerators'),
(20985, 0, 35, 36, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 30, 0, 0, 0, 0, 11, 21805, 200, 0, 0, 0, 0, 0, 'Captain Saeed - Out of Combat - Despawn on Avengers'),
(20985, 0, 36, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 30, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - Out of Combat - Despawn'),
(20985, 0, 37, 0, 0, 0, 100, 0, 4000, 6000, 8000, 12000, 0, 11, 15496, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - In Combat - Cast \'Cleave\''),
(2098500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Set Event Phase 4'),
(2098500, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Say Line 3'),
(2098500, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 19554, 60, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Say Line 2 (Dimensius)'),
(2098500, 9, 3, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 19554, 60, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Say Line 1 (Dimensius)'),
(2098500, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 19554, 60, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Set Data 1 1 on Dimensius'),
(2098500, 9, 5, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 19554, 60, 0, 0, 0, 0, 0, 'Captain Saeed - On Script - Start Attacking'),
(20984, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - On Data Set 1 1 - Set Active On'),
(20984, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 250, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - On Data Set 1 1 - Set Faction'),
(20984, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - On Data Set 1 1 - Set Reactstate Aggressive'),
(20984, 0, 3, 0, 38, 0, 100, 0, 3, 1, 0, 0, 0, 41, 15000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - On Data Set 3 1 - Despawn'),
(20984, 0, 4, 0, 9, 0, 100, 0, 10, 25, 3000, 5000, 0, 11, 36500, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - Within 10-25 Range - Cast \'Glaive\''),
(20984, 0, 5, 0, 0, 0, 100, 0, 3000, 6000, 10000, 14000, 0, 11, 31553, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Defender - In Combat - Cast \'Hamstring\''),
(21783, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - On Data Set 1 1 - Set Active On'),
(21783, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 250, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - On Data Set 1 1 - Set Faction'),
(21783, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - On Data Set 1 1 - Set Reactstate Aggressive'),
(21783, 0, 3, 0, 38, 0, 100, 0, 3, 1, 0, 0, 0, 41, 15000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - On Data Set 3 1 - Despawn'),
(21783, 0, 4, 0, 9, 0, 100, 0, 10, 25, 3000, 5000, 0, 11, 36500, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - Within 10-25 Range - Cast \'Glaive\''),
(21783, 0, 5, 0, 0, 0, 100, 0, 0, 0, 3000, 4000, 0, 11, 34232, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Regenerator - In Combat - Cast \'Holy Bolt\''),
(21805, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Avenger - On Data Set 1 1 - Set Active On'),
(21805, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 250, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Avenger - On Data Set 1 1 - Set Faction'),
(21805, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Avenger - On Data Set 1 1 - Set Reactstate Aggressive'),
(21805, 0, 3, 0, 38, 0, 100, 0, 3, 1, 0, 0, 0, 41, 15000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Avenger - On Data Set 3 1 - Despawn'),
(21805, 0, 4, 0, 9, 0, 100, 0, 10, 25, 3000, 5000, 0, 11, 36500, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Protectorate Avenger - Within 10-25 Range - Cast \'Glaive\''),
(19554, 0, 0, 1, 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Reset - Set Event Phase 1'),
(19554, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33555200, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Reset - Set Immunity Flags'),
(19554, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Reset - Set Reactstate Passive'),
(19554, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 35939, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Reset - Cast \'Dimensius Transform\''),
(19554, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Reset - Set Active Off'),
(19554, 0, 5, 6, 38, 1, 100, 0, 1, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Set Event Phase 2'),
(19554, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 35939, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Remove Aura \'Dimensius Transform\''),
(19554, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33555200, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Remove Immunity Flags'),
(19554, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Set Reactstate Aggressive'),
(19554, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Set Active On'),
(19554, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 20985, 60, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Data Set 1 1 - Start Attacking'),
(19554, 0, 11, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Aggro - Say Line 0'),
(19554, 0, 12, 0, 0, 0, 100, 0, 3000, 4000, 7000, 10000, 0, 11, 37500, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - In Combat - Cast \'Shadow Spiral\''),
(19554, 0, 13, 0, 0, 0, 100, 0, 6000, 9000, 12000, 16000, 0, 11, 37412, 0, 0, 0, 0, 0, 5, 100, 1, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - In Combat - Cast \'Shadow Vault\''),
(19554, 0, 14, 0, 0, 0, 100, 0, 15000, 20000, 20000, 30000, 0, 11, 37422, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - In Combat - Cast \'Consume\''),
(19554, 0, 15, 16, 2, 0, 100, 1, 0, 75, 0, 0, 0, 12, 21780, 1, 30000, 0, 0, 0, 8, 0, 0, 0, 3964.8, 2003.8, 257, 0, 'Dimensius the All-Devouring - At 75% Health - Summon \'Spawn of Dimensius\''),
(19554, 0, 16, 17, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 21780, 1, 30000, 0, 0, 0, 8, 0, 0, 0, 3908.8, 2003.8, 257, 0, 'Dimensius the All-Devouring - At 75% Health - Summon \'Spawn of Dimensius\''),
(19554, 0, 17, 18, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 21780, 1, 30000, 0, 0, 0, 8, 0, 0, 0, 3936.8, 2031.8, 257, 0, 'Dimensius the All-Devouring - At 75% Health - Summon \'Spawn of Dimensius\''),
(19554, 0, 18, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 21780, 1, 30000, 0, 0, 0, 8, 0, 0, 0, 3936.8, 1975.8, 257, 0, 'Dimensius the All-Devouring - At 75% Health - Summon \'Spawn of Dimensius\''),
(19554, 0, 19, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 19, 20985, 150, 0, 0, 0, 0, 0, 'Dimensius the All-Devouring - On Just Died - Set Data 2 1 on Captain Saeed'),
(21780, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Spawn of Dimensius - On Just Summoned - Set Reactstate Passive'),
(21780, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Spawn of Dimensius - On Just Summoned - Say Line 0'),
(21780, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 37450, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Spawn of Dimensius - On Just Summoned - Cast \'Dimensius Feeding\'');

DELETE FROM `creature_text` WHERE `CreatureID` IN (19554, 20985, 21780);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(20985, 0, 0, 'You heard the fleshling! MOVE OUT!', 14, 0, 100, 0, 0, 0, 18642, 0, 'Captain Saeed - Starts the escort'),
(20985, 1, 0, 'Tell me when you are ready, $n. We will attack on your command.', 12, 0, 100, 0, 0, 0, 18643, 0, 'Captain Saeed - Waits'),
(20985, 2, 0, 'It\'s now or never, soldiers! Let\'s do this! For K\'aresh! For the Protectorate!', 14, 0, 100, 0, 0, 0, 18644, 0, 'Captain Saeed - Attacks'),
(20985, 3, 0, 'The time for your destruction has finally come, Dimensius!', 14, 0, 100, 0, 0, 0, 18645, 0, 'Captain Saeed - Meets Dimensius'),
(20985, 4, 0, 'We are victorious! Dimensius is no more! Report back to the Professor, hero.', 12, 0, 100, 0, 0, 0, 18649, 0, 'Captain Saeed - Victory'),
(19554, 0, 0, 'You only hasten the inevitable. In time, all will be devoured!', 14, 0, 100, 0, 0, 0, 18602, 0, 'Dimensius - Aggro'),
(19554, 1, 0, 'Time only has meaning to mortals, insect. Dimensius is infinite!', 14, 0, 100, 0, 0, 0, 18647, 0, 'Dimensius - Answers Captain Saeed'),
(19554, 2, 0, '%s laughs.', 16, 0, 100, 0, 0, 0, 18646, 0, 'Dimensius - Laughs'),
(21780, 0, 0, '%s begins channelling power into Dimensius.', 16, 0, 100, 0, 0, 0, 19694, 0, 'Spawn of Dimensius - Feeds Dimensius');
