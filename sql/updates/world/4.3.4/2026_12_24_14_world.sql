-- Quest creatures which were missing in the world or had no script, so that their quests could not be completed
-- Positions come from the quest points of interest, texts from broadcast_text, spells from the client. The order of the events is an approximation of the original one.

-- War Dance (24540): Orno Grimtotem at Stonetalon Pass
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=36931;
DELETE FROM `creature` WHERE `guid`=398500;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398500, 36931, 1, 215, 4836, 1, 169, -601, 190, 53.1, 4.2, 120, 0, 0); -- Orno Grimtotem

-- Invoking the Serpent (27329, 27330): the relic calls Arikara at Arikara's Needle
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~104 WHERE `entry`=45447;
DELETE FROM `event_scripts` WHERE `id`=26323;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(26323, 1, 10, 45447, 300000, 0, -5004, -2109, 90, 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45447);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45447) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45447, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3000, 5000, 0, 11, 79085, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Arikara - In Combat - Cast \'Lightning Bolt\''),
(45447, 0, 1, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Arikara - On Just Summoned - Start Attacking');

-- Into the Depths (29203): Leyara in the Igneous Depths, Malfurion joins the fight
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=53366;
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~768 WHERE `entry`=53366;
DELETE FROM `creature` WHERE `guid`=398501;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398501, 53366, 861, 5733, 5741, 1, 169, 1302, 236, 23.1, 1.57, 120, 0, 0); -- Leyara
DELETE FROM `creature_text` WHERE `CreatureID`=53366 AND `GroupID` IN (0, 1);
DELETE FROM `creature_text` WHERE `CreatureID`=53364 AND `GroupID` IN (0, 1, 2, 3, 4);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(53366, 0, 0, 'I thought you might come. You\'ve proven very persistent. Annoyingly so.', 12, 0, 100, 0, 0, 24900, 52677, 0, 'Leyara - Aggro'),
(53366, 1, 0, 'It is time to be rid of you.', 12, 0, 100, 0, 0, 24901, 52678, 0, 'Leyara - Aggro'),
(53364, 0, 0, 'And I have come for you, Leyara.', 12, 0, 100, 0, 0, 24847, 52688, 0, 'Malfurion Stormrage - Into the Depths'),
(53364, 1, 0, 'Leyara, you must see that Fandral is beyond redemption. The corruption within him runs deeper than you know.', 12, 0, 100, 0, 0, 24946, 52692, 0, 'Malfurion Stormrage - Into the Depths'),
(53364, 2, 0, 'You did not kill Hamuul, Leyara. He lives.', 12, 0, 100, 0, 0, 24947, 52693, 0, 'Malfurion Stormrage - Into the Depths'),
(53364, 3, 0, 'I release you from this fate Leyara. May you finally find your peace in death.', 12, 0, 100, 0, 0, 24848, 52689, 0, 'Malfurion Stormrage - Into the Depths'),
(53364, 4, 0, 'We\'ll meet you back in camp.', 12, 0, 100, 0, 0, 24850, 52691, 0, 'Malfurion Stormrage - Into the Depths');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (53364, 53366);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (53366, 53364) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (5336600) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(53366, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 6000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Leyara - On Aggro - Say Line 0'),
(53366, 0, 1, 0, 52, 0, 100, 0, 0, 53366, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Leyara - On Text 0 Over - Say Line 1'),
(53366, 0, 2, 3, 2, 0, 100, 1, 0, 60, 0, 0, 0, 12, 53364, 3, 120000, 0, 0, 0, 1, 0, 0, 0, -8, -3, 1, 0, 'Leyara - Between 0-60% Health - Summon Creature \'Malfurion Stormrage\''),
(53366, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 5336600, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Leyara - Between 0-60% Health - Run Script'),
(53366, 0, 4, 5, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - On Just Died - Say Line 3 (Malfurion Stormrage)'),
(53366, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - On Just Died - Set Data 1 1 (Malfurion Stormrage)'),
(5336600, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - Actionlist - Say Line 0 (Malfurion Stormrage)'),
(5336600, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - Actionlist - Set Data 1 2 (Malfurion Stormrage)'),
(5336600, 9, 2, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - Actionlist - Say Line 1 (Malfurion Stormrage)'),
(5336600, 9, 3, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 53364, 60, 0, 0, 0, 0, 0, 'Leyara - Actionlist - Say Line 2 (Malfurion Stormrage)'),
(53364, 0, 0, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Malfurion Stormrage - On Data Set 1 2 - Start Attacking'),
(53364, 0, 1, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 67, 1, 5000, 5000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 'Malfurion Stormrage - On Data Set 1 1 - Create Timed Event 1'),
(53364, 0, 2, 3, 59, 0, 100, 0, 1, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Malfurion Stormrage - On Timed Event 1 Triggered - Say Line 4'),
(53364, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Malfurion Stormrage - On Timed Event 1 Triggered - Despawn In 5000 ms');

-- The moonwell quest before it (29279) ends at Matoclaw, who only exists in the later phases of the Sanctuary of Malorne
DELETE FROM `phase_area` WHERE `AreaId`=5019 AND `PhaseId`=426;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5019, 426, 'Mount Hyjal - Sanctuary of Malorne - Phase 426 while quest 29279 or 29203 is active');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=426 AND `SourceEntry`=5019 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 426, 5019, 0, 0, 47, 0, 29279, 10, 0, 0, 'Sanctuary of Malorne - Phase 426 if quest 29279 is in progress or complete'),
(26, 426, 5019, 0, 1, 47, 0, 29203, 10, 0, 0, 'Sanctuary of Malorne - Phase 426 if quest 29203 is in progress or complete');

-- Combat Training (27174): Gory accepts the challenge and gives up at 15% health. The Forsaken Outriders of the quest before it (27173) were missing
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11953 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(11953, 0, 0, 'Let\'s fight!', 53229, 1, 1);
DELETE FROM `creature` WHERE `guid` BETWEEN 398502 AND 398516;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398502, 45209, 0, 28, 202, 1, 169, 1470, -1937, 60.6, 1.36, 60, 4, 1), -- Forsaken Outrider
(398503, 45209, 0, 28, 202, 1, 169, 1518, -1865, 59.4, 0.72, 60, 4, 1), -- Forsaken Outrider
(398504, 45209, 0, 28, 202, 1, 169, 1475, -1806, 60.7, 2.32, 60, 4, 1), -- Forsaken Outrider
(398505, 45209, 0, 28, 202, 1, 169, 1446, -1800, 60.1, 5.72, 60, 4, 1), -- Forsaken Outrider
(398506, 45209, 0, 28, 202, 1, 169, 1426, -1818, 59.8, 0.12, 60, 4, 1), -- Forsaken Outrider
(398507, 45209, 0, 28, 202, 1, 169, 1416, -1858, 58, 4.8, 60, 4, 1), -- Forsaken Outrider
(398508, 45209, 0, 28, 202, 1, 169, 1415, -1880, 60, 0.88, 60, 4, 1), -- Forsaken Outrider
(398509, 45209, 0, 28, 202, 1, 169, 1446, -1920, 60.7, 3.68, 60, 4, 1), -- Forsaken Outrider
(398510, 45209, 0, 28, 202, 1, 169, 1440, -1850, 57.9, 2.12, 60, 4, 1), -- Forsaken Outrider
(398511, 45209, 0, 28, 202, 1, 169, 1445, -1890, 58.7, 5.04, 60, 4, 1), -- Forsaken Outrider
(398512, 45209, 0, 28, 202, 1, 169, 1490, -1840, 58.2, 5.32, 60, 4, 1), -- Forsaken Outrider
(398513, 45209, 0, 28, 202, 1, 169, 1500, -1890, 61.2, 0.68, 60, 4, 1), -- Forsaken Outrider
(398514, 45209, 0, 28, 202, 1, 169, 1480, -1905, 59.8, 4.08, 60, 4, 1), -- Forsaken Outrider
(398515, 45209, 0, 28, 202, 1, 169, 1500, -1920, 59.4, 4.88, 60, 4, 1), -- Forsaken Outrider
(398516, 45209, 0, 28, 202, 1, 169, 1455, -1830, 57.9, 3.84, 60, 4, 1); -- Forsaken Outrider
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45212);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45212) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45212, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 8000, 10000, 0, 11, 40504, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Gory - In Combat - Cast \'Cleave\''),
(45212, 0, 1, 0, 9, 0, 100, 0, 8, 40, 12000, 15000, 0, 11, 50335, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Gory - Within 8-40 Range - Cast \'Scourge Hook\''),
(45212, 0, 2, 3, 62, 0, 100, 0, 11953, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Gory - On Gossip Option 0 Selected - Close Gossip'),
(45212, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gory - On Gossip Option 0 Selected - Set Faction 14'),
(45212, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Gory - On Gossip Option 0 Selected - Start Attacking'),
(45212, 0, 5, 6, 2, 0, 100, 1, 0, 15, 0, 0, 0, 33, 45212, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Gory - Between 0-15% Health - Quest Credit \'45212\''),
(45212, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gory - Between 0-15% Health - Evade'),
(45212, 0, 7, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gory - On Reset - Restore Faction');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11953 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 11953, 0, 0, 0, 9, 0, 27174, 0, 0, 0, 'Gory - Show option 0 if quest 27174 is in progress');

-- Wanted: The Demon Hunter (28217): Feronas Sindweller fights, then surrenders and becomes the quest giver
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12353 AND `OptionID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=47923 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47923, 0, 0, 'Blind fool! You have no idea what you are doing!', 12, 0, 100, 0, 0, 0, 48136, 0, 'Feronas Sindweller - Challenged'),
(47923, 1, 0, 'Enough! Stay your hand!', 12, 0, 100, 0, 0, 0, 48137, 0, 'Feronas Sindweller - Surrender');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47923);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (47923) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47923, 0, 0, 1, 62, 0, 100, 0, 12353, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Gossip Option 0 Selected - Close Gossip'),
(47923, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Gossip Option 0 Selected - Remove Unit Flags'),
(47923, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Gossip Option 0 Selected - Set Faction 14'),
(47923, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Gossip Option 0 Selected - Say Line 0'),
(47923, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Gossip Option 0 Selected - Start Attacking'),
(47923, 0, 5, 6, 2, 0, 100, 1, 0, 25, 0, 0, 0, 33, 47923, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Between 0-25% Health - Quest Credit \'47923\''),
(47923, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Between 0-25% Health - Say Line 1'),
(47923, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - Between 0-25% Health - Evade'),
(47923, 0, 8, 9, 25, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Reset - Restore Faction'),
(47923, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feronas Sindweller - On Reset - Set Unit Flags');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12353 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12353, 0, 0, 0, 9, 0, 28217, 0, 0, 0, 'Feronas Sindweller - Show option 0 if quest 28217 is in progress');

-- The Darkscale Warlord (13899): Wrathspine gives up at 20% health and talks for two minutes
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34423);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (34423) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34423, 0, 0, 0, 0, 0, 100, 0, 2000, 4500, 8000, 12000, 0, 11, 5164, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Warlord Wrathspine - In Combat - Cast \'Knockdown\''),
(34423, 0, 1, 2, 2, 0, 100, 1, 0, 20, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warlord Wrathspine - Between 0-20% Health - Set Faction 35'),
(34423, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 120000, 120000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 'Warlord Wrathspine - Between 0-20% Health - Create Timed Event 1'),
(34423, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warlord Wrathspine - Between 0-20% Health - Evade'),
(34423, 0, 4, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warlord Wrathspine - On Timed Event 1 Triggered - Restore Faction');

-- Resonating Blow (26659) and The Restless Brood (28391): the mallet calls Aeosera down from her perch, she surrenders at 20% health
DELETE FROM `event_scripts` WHERE `id`=25815;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(25815, 0, 10, 43640, 5000, 0, 1967.41, 1390.4, 182, 0);
UPDATE `creature_text` SET `BroadcastTextId`=44305 WHERE `CreatureID`=43641 AND `GroupID`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43640, 43641);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43640, 43641) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43640, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 10, 355626, 43641, 0, 0, 0, 0, 0, 'Resonating Blow Credit - On Just Summoned - Set Data 1 1 (Aeosera)'),
(43641, 0, 0, 1, 38, 0, 100, 1, 1, 1, 0, 0, 0, 19, 320, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - On Data Set 1 1 - Remove Unit Flags'),
(43641, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - On Data Set 1 1 - Set Reactstate Passive'),
(43641, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - On Data Set 1 1 - Set Run On'),
(43641, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1952, 1397, 184, 0, 'Aeosera - On Data Set 1 1 - Move To Pos'),
(43641, 0, 4, 5, 34, 0, 100, 0, 8, 1, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - On Point 1 Reached - Set Reactstate Aggressive'),
(43641, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - On Point 1 Reached - Set Home Position'),
(43641, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Aeosera - On Point 1 Reached - Start Attacking'),
(43641, 0, 7, 8, 2, 0, 100, 1, 0, 20, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - Between 0-20% Health - Say Line 0'),
(43641, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 96167, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - Between 0-20% Health - Cast \'Aeosera Kill Credit\''),
(43641, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - Between 0-20% Health - Set Faction 35'),
(43641, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - Between 0-20% Health - Evade'),
(43641, 0, 11, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Aeosera - Between 0-20% Health - Despawn In 8000 ms');

-- The focus object for the relics of quest 27329 and 27330 was missing
DELETE FROM `gameobject` WHERE `guid`=240500;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(240500, 205424, 1, 400, 5675, 169, -5004, -2109, 83.8, 0, 0, 1, 60, 100, 1); -- Arikara's Circle Spell Focus

-- Darkcloud Pinnacle: a sentinel or a brave accompanies the player and hands out the quests before Invoking the Serpent
DELETE FROM `spell_area` WHERE `spell` IN (84657, 84658);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(84657, 2097, 0, 0, 0, 2098253, 2, 3, 64, 11),
(84658, 2097, 0, 0, 0, 946, 2, 3, 64, 11);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45277, 45278);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45277, 45278) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45277, 0, 0, 0, 60, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Feralas Sentinel - On Update - Despawn In 500 ms'),
(45278, 0, 0, 0, 60, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Freewind Brave - On Update - Despawn In 500 ms');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45277 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45278 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(22, 1, 45277, 0, 0, 23, 1, 2097, 0, 0, 1, 'Feralas Sentinel - Despawn outside of Darkcloud Pinnacle'),
(22, 1, 45278, 0, 0, 23, 1, 2097, 0, 0, 1, 'Freewind Brave - Despawn outside of Darkcloud Pinnacle');

-- Chillwind Camp: Thurman Grant and his settlers were invisible for everybody
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=3197;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 3197, 27172, 0, 0, 0, 2, 3, 74, 11);

-- An Ancient Enemy (24814): Vol'jin challenges Zar'jira
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=38306;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (11020, 12143) AND `OptionID`=0;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=308741;
DELETE FROM `creature_text` WHERE `CreatureID`=38225 AND `GroupID` IN (0, 1, 2, 3, 4);
DELETE FROM `creature_text` WHERE `CreatureID`=38306 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38225, 0, 0, 'Ya were foolish to come \'ere, Sea Witch. Ya escaped our vengeance once, but the Darkspear Tribe will not abide ya trespassin\' again.', 12, 0, 100, 0, 0, 20119, 38318, 0, 'Vol\'jin - An Ancient Enemy'),
(38225, 1, 0, 'Tha Darkspear shall never give in to ya kind, Zar\'jira. We\'re stronga\' than you\'ll eva\' be.', 12, 0, 100, 0, 0, 20120, 39042, 0, 'Vol\'jin - An Ancient Enemy'),
(38225, 2, 0, 'Take care of her spirits! We be handlin\' Zar\'jira.', 14, 0, 100, 0, 0, 21944, 38826, 0, 'Vol\'jin - An Ancient Enemy'),
(38225, 3, 0, 'She\'s drawing power from the fires! Stamp out the braziers, quickly!', 14, 0, 100, 0, 0, 0, 38825, 0, 'Vol\'jin - An Ancient Enemy'),
(38225, 4, 0, 'It be done. Our ancient enemy is defeated.', 12, 0, 100, 0, 0, 20121, 38829, 0, 'Vol\'jin - An Ancient Enemy'),
(38306, 0, 0, 'No! I will make your death slow and painful, little trolls.', 14, 0, 100, 0, 0, 21813, 38820, 0, 'Zar\'jira - An Ancient Enemy'),
(38306, 1, 0, 'What is this?! Release me!', 14, 0, 100, 0, 0, 21816, 38822, 0, 'Zar\'jira - An Ancient Enemy'),
(38306, 2, 0, 'This is not right - this is not how it was supposed to end!', 14, 0, 100, 0, 0, 21817, 38823, 0, 'Zar\'jira - An Ancient Enemy'),
(38306, 3, 0, 'The waves shall rise and consume your tribe, Vol\'jin! You should never have returned!', 14, 0, 100, 0, 0, 21818, 38824, 0, 'Zar\'jira - An Ancient Enemy');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38225, 38302, 38306);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (202215, 202216, 202217);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38225, 38306, 38302) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (202215, 202216, 202217) AND `source_type`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3822500, 3822501) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38225, 0, 0, 1, 62, 0, 100, 0, 11020, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Gossip Option 0 Selected - Close Gossip'),
(38225, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73589, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Gossip Option 0 Selected - Cast \'Vol\'jin Dialogue Credit\''),
(38225, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(38225, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3822500, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Gossip Option 0 Selected - Run Script'),
(38225, 0, 4, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 80, 3822501, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Data Set 1 2 - Run Script'),
(38225, 0, 5, 0, 38, 0, 100, 0, 1, 3, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Data Set 1 3 - Say Line 3'),
(38225, 0, 6, 0, 38, 0, 100, 0, 1, 4, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Data Set 1 4 - Say Line 2'),
(38225, 0, 7, 8, 25, 0, 100, 0, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Reset - Add Npc Flag Gossip'),
(38225, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - On Reset - Restore Faction'),
(3822500, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Say Line 0'),
(3822500, 9, 1, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 38306, 100, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Say Line 0 (Zar\'jira)'),
(3822500, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Say Line 1'),
(3822500, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 38306, 100, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Set Data 1 1 (Zar\'jira)'),
(3822500, 9, 4, 0, 0, 0, 100, 0, 200, 200, 0, 0, 0, 2, 495, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Set Faction 495'),
(3822500, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 38306, 100, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Start Attacking'),
(3822501, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73534, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Cast \'Sea Witch Kill Credit\''),
(3822501, 9, 1, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Say Line 4'),
(3822501, 9, 2, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Vol\'jin - Actionlist - Evade'),
(38306, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 832, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Data Set 1 1 - Remove Unit Flags'),
(38306, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 38225, 150, 0, 0, 0, 0, 0, 'Zar\'jira - On Data Set 1 1 - Start Attacking'),
(38306, 0, 2, 0, 0, 0, 100, 0, 4000, 4000, 14000, 16000, 0, 12, 38302, 4, 30000, 0, 0, 0, 1, 0, 0, 0, 6, 5, 0.3, 0, 'Zar\'jira - In Combat - Summon Creature \'Manifestation of the Sea Witch\''),
(38306, 0, 3, 0, 0, 0, 100, 0, 4000, 4000, 14000, 16000, 0, 12, 38302, 4, 30000, 0, 0, 0, 1, 0, 0, 0, -6, 5, 0.3, 0, 'Zar\'jira - In Combat - Summon Creature \'Manifestation of the Sea Witch\''),
(38306, 0, 4, 0, 0, 0, 100, 1, 5000, 5000, 0, 0, 0, 45, 1, 4, 0, 0, 0, 0, 19, 38225, 150, 0, 0, 0, 0, 0, 'Zar\'jira - In Combat - Set Data 1 4 (Vol\'jin) (No Repeat)'),
(38306, 0, 5, 6, 2, 0, 100, 1, 0, 60, 0, 0, 0, 45, 1, 3, 0, 0, 0, 0, 19, 38225, 150, 0, 0, 0, 0, 0, 'Zar\'jira - Between 0-60% Health - Set Data 1 3 (Vol\'jin)'),
(38306, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - Between 0-60% Health - Set Event Phase 1'),
(38306, 0, 7, 0, 0, 1, 100, 0, 3000, 3000, 4000, 4000, 0, 11, 11986, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - In Combat - Cast \'Healing Wave\' (Phase 1)'),
(38306, 0, 8, 0, 38, 0, 100, 0, 2, 1, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Data Set 2 1 - Increase Counter 1'),
(38306, 0, 9, 10, 77, 0, 100, 0, 1, 3, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Counter 1 Reached 3 - Set Event Phase 2'),
(38306, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Counter 1 Reached 3 - Say Line 1'),
(38306, 0, 11, 0, 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - Between 0-15% Health - Say Line 2'),
(38306, 0, 12, 13, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Just Died - Say Line 3'),
(38306, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 38225, 150, 0, 0, 0, 0, 0, 'Zar\'jira - On Just Died - Set Data 1 2 (Vol\'jin)'),
(38306, 0, 14, 15, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 832, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Reset - Set Unit Flags'),
(38306, 0, 15, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira - On Reset - Set Event Phase 0'),
(38302, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Manifestation of the Sea Witch - On Just Summoned - Start Attacking'),
(202215, 1, 0, 1, 64, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 19, 38306, 80, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Set Data 2 1 (Zar\'jira)'),
(202215, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 200, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Despawn In 200 ms, Respawn In 60 s'),
(202216, 1, 0, 1, 64, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 19, 38306, 80, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Set Data 2 1 (Zar\'jira)'),
(202216, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 200, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Despawn In 200 ms, Respawn In 60 s'),
(202217, 1, 0, 1, 64, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 19, 38306, 80, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Set Data 2 1 (Zar\'jira)'),
(202217, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 200, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zar\'jira\'s Brazier - On Gossip Hello - Despawn In 200 ms, Respawn In 60 s');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11020 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 11020, 0, 0, 0, 9, 0, 24814, 0, 0, 0, 'Vol\'jin - Show option 0 if quest 24814 is in progress'),
(15, 11020, 0, 0, 0, 29, 1, 38306, 100, 0, 0, 'Vol\'jin - Show option 0 if Zar\'jira is alive');

-- Dunwald (27646, 27648, 27650, 27651): the phases of the holdout and of the town square were never shown
DELETE FROM `phase_area` WHERE `AreaId` IN (5486, 5487);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5486, 169, 'Twilight Highlands - Dunwald Town - Default phase'),
(5486, 285, 'Twilight Highlands - Dunwald Town - Phase 285 while quest 27651 is active'),
(5487, 169, 'Twilight Highlands - Dunwald Town Gate - Default phase'),
(5487, 299, 'Twilight Highlands - Dunwald Town Gate - Phase 299');
DELETE FROM `spell_area` WHERE `spell`=86875 AND `area`=5485;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(86875, 5485, 27643, 0, 0, 0, 2, 3, 74, 11);
DELETE FROM `creature` WHERE `guid` BETWEEN 398517 AND 398519;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398517, 46599, 0, 4922, 5485, 1, 169, -4270, -4827, 122.3, 0, 60, 0, 0), -- Dunwald Hovel, South Credit
(398518, 46600, 0, 4922, 5485, 1, 169, -4055, -4876, 108.9, 0, 60, 0, 0), -- Dunwald Hovel, Northwest Credit
(398519, 46601, 0, 4922, 5485, 1, 169, -4005, -4989, 79.5, 0, 60, 0, 0); -- Dunwald Hovel, East Credit
DELETE FROM `creature_text` WHERE `CreatureID`=46174 AND `GroupID` IN (4, 5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(46174, 4, 0, 'Ain\'t no messin\' with Cayden Dunwald!', 12, 0, 100, 0, 0, 0, 46640, 0, 'Cayden Dunwald'),
(46174, 5, 0, 'They\'ve gone too far! Some Twilight are goin\' to be dyin\' this day!', 12, 0, 100, 0, 0, 0, 46643, 0, 'Cayden Dunwald');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46174, 46599, 46600, 46601);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46599, 46600, 46601, 46174) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4617400) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46599, 0, 0, 0, 10, 0, 100, 0, 1, 12, 1000, 1000, 1, 33, 46599, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunwald Hovel, South Credit - Within 0-12 Range Out of Combat LoS - Quest Credit \'Dunwald Hovel, South Credit\''),
(46600, 0, 0, 0, 10, 0, 100, 0, 1, 12, 1000, 1000, 1, 33, 46600, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunwald Hovel, Northwest Credit - Within 0-12 Range Out of Combat LoS - Quest Credit \'Dunwald Hovel, Northwest Credit\''),
(46601, 0, 0, 0, 10, 0, 100, 0, 1, 12, 1000, 1000, 1, 33, 46601, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunwald Hovel, East Credit - Within 0-12 Range Out of Combat LoS - Quest Credit \'Dunwald Hovel, East Credit\''),
(46174, 0, 0, 0, 19, 0, 100, 0, 27648, 0, 0, 0, 0, 80, 4617400, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - On Quest \'Bait and Throttle\' Taken - Run Script'),
(4617400, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Say Line 4'),
(4617400, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 83, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Remove Npc Flags'),
(4617400, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -4717, -4896, 156, 0, 'Cayden Dunwald - Actionlist - Move To Pos'),
(4617400, 9, 3, 0, 0, 0, 100, 0, 16000, 16000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Say Line 5'),
(4617400, 9, 4, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 12, 46144, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -4731, -4902, 157.5, 0.8, 'Cayden Dunwald - Actionlist - Summon Creature \'Twilight Pillager\''),
(4617400, 9, 5, 0, 0, 0, 100, 0, 100, 100, 0, 0, 0, 12, 46144, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -4724, -4909, 157.5, 0.8, 'Cayden Dunwald - Actionlist - Summon Creature \'Twilight Pillager\''),
(4617400, 9, 6, 0, 0, 0, 100, 0, 12000, 12000, 0, 0, 0, 12, 46144, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -4733, -4896, 157.5, 0.8, 'Cayden Dunwald - Actionlist - Summon Creature \'Twilight Pillager\''),
(4617400, 9, 7, 0, 0, 0, 100, 0, 100, 100, 0, 0, 0, 12, 46144, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -4722, -4911, 157.5, 0.8, 'Cayden Dunwald - Actionlist - Summon Creature \'Twilight Pillager\''),
(4617400, 9, 8, 0, 0, 0, 100, 0, 14000, 14000, 0, 0, 0, 11, 86417, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Cast \'Ravine Ambush Credit\''),
(4617400, 9, 9, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Evade'),
(4617400, 9, 10, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 82, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - Actionlist - Add Npc Flags');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=285 AND `SourceEntry`=5486 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 285, 5486, 0, 0, 47, 0, 27651, 10, 0, 0, 'Dunwald Town - Phase 285 if quest 27651 is in progress or complete');
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=46624;
UPDATE `creature_text` SET `BroadcastTextId`=50308 WHERE `CreatureID`=46624 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=46628 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(46628, 0, 0, 'Let\'s give\'m a proper Dunwald welcome, brothers!', 12, 0, 100, 0, 0, 0, 46717, 0, 'Flynn Dunwald'),
(46628, 1, 0, 'Like a Dunwald. I like you.', 12, 0, 100, 0, 0, 0, 46762, 0, 'Flynn Dunwald');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46624, 46625, 46626, 46627, 46628);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46628, 46625, 46626, 46627, 46624) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46628, 0, 0, 1, 62, 0, 100, 0, 12143, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Close Gossip'),
(46628, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Say Line 0'),
(46628, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 46624, 60, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Set Data 1 1 (Darunga)'),
(46628, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 46625, 60, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Set Data 1 1 (Cayden Dunwald)'),
(46628, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 46626, 60, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Set Data 1 1 (Donnelly Dunwald)'),
(46628, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 46627, 60, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Set Data 1 1 (Eoin Dunwald)'),
(46628, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Remove Unit Flags'),
(46628, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 46624, 60, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Gossip Option 0 Selected - Start Attacking'),
(46628, 0, 8, 0, 38, 0, 100, 0, 1, 2, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Data Set 1 2 - Say Line 1'),
(46628, 0, 9, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Flynn Dunwald - On Reset - Set Unit Flags'),
(46625, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - On Data Set 1 1 - Remove Unit Flags'),
(46625, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 46624, 60, 0, 0, 0, 0, 0, 'Cayden Dunwald - On Data Set 1 1 - Start Attacking'),
(46625, 0, 2, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cayden Dunwald - On Reset - Set Unit Flags'),
(46626, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Donnelly Dunwald - On Data Set 1 1 - Remove Unit Flags'),
(46626, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 46624, 60, 0, 0, 0, 0, 0, 'Donnelly Dunwald - On Data Set 1 1 - Start Attacking'),
(46626, 0, 2, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Donnelly Dunwald - On Reset - Set Unit Flags'),
(46627, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eoin Dunwald - On Data Set 1 1 - Remove Unit Flags'),
(46627, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 46624, 60, 0, 0, 0, 0, 0, 'Eoin Dunwald - On Data Set 1 1 - Start Attacking'),
(46627, 0, 2, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eoin Dunwald - On Reset - Set Unit Flags'),
(46624, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 832, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darunga - On Data Set 1 1 - Remove Unit Flags'),
(46624, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 46628, 60, 0, 0, 0, 0, 0, 'Darunga - On Data Set 1 1 - Start Attacking'),
(46624, 0, 2, 3, 0, 0, 100, 0, 8000, 10000, 15000, 18000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darunga - In Combat - Say Line 0'),
(46624, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 55821, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darunga - In Combat - Cast \'Massive Stomp\''),
(46624, 0, 4, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 832, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darunga - On Reset - Set Unit Flags'),
(46624, 0, 5, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 46628, 100, 0, 0, 0, 0, 0, 'Darunga - On Just Died - Set Data 1 2 (Flynn Dunwald)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12143 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12143, 0, 0, 0, 9, 0, 27651, 0, 0, 0, 'Flynn Dunwald - Show option 0 if quest 27651 is in progress'),
(15, 12143, 0, 0, 0, 29, 1, 46624, 60, 0, 0, 'Flynn Dunwald - Show option 0 if Darunga is alive');

-- The Maw of Iso'rath (27376 - 27380): the stomach was never shown and nothing led through it
DELETE FROM `phase_area` WHERE `AreaId`=5664;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5664, 169, 'Twilight Highlands - Iso''rath - Default phase'),
(5664, 327, 'Twilight Highlands - Iso''rath - Phase 327');
DELETE FROM `spell_area` WHERE `area`=5664 AND `spell` BETWEEN 91067 AND 91070;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(91067, 5664, 27379, 0, 0, 0, 2, 3, 8, 11),
(91068, 5664, 27379, 0, 0, 0, 2, 3, 8, 11),
(91069, 5664, 27379, 0, 0, 0, 2, 3, 8, 11),
(91070, 5664, 27379, 0, 0, 0, 2, 3, 8, 11);
UPDATE `creature_template` SET `npcflag`=`npcflag` | 16777216 WHERE `entry`=45435;
UPDATE `creature_text` SET `BroadcastTextId`=48336 WHERE `CreatureID`=48051 AND `GroupID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=48377 WHERE `CreatureID`=48051 AND `GroupID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=48379 WHERE `CreatureID`=48051 AND `GroupID`=2;
UPDATE `creature_text` SET `BroadcastTextId`=48380 WHERE `CreatureID`=48051 AND `GroupID`=3;
UPDATE `creature_text` SET `BroadcastTextId`=48381 WHERE `CreatureID`=48051 AND `GroupID`=4;
UPDATE `creature_text` SET `BroadcastTextId`=48382 WHERE `CreatureID`=48051 AND `GroupID`=5;
UPDATE `creature_text` SET `BroadcastTextId`=48383 WHERE `CreatureID`=48051 AND `GroupID`=6;
UPDATE `creature_text` SET `BroadcastTextId`=48386 WHERE `CreatureID`=48051 AND `GroupID`=7;
UPDATE `creature_text` SET `BroadcastTextId`=48384 WHERE `CreatureID`=48059 AND `GroupID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49001 WHERE `CreatureID`=47960 AND `GroupID`=0;
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=47960;
DELETE FROM `creature` WHERE `guid`=398520;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398520, 48051, 730, 5416, 5416, 1, 169, 852, 1036.5, -5.6, 2.6, 60, 0, 0); -- Thrall
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45435, 47960, 47991, 48051, 48059, 48739, 48790, 48794, 48796);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45435, 47991, 48051, 48059, 48739, 48790, 48794, 48796, 47960) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4799100, 4805100) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45435, 0, 0, 1, 73, 0, 100, 0, 0, 0, 0, 0, 0, 33, 48281, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Gryphon - On Spellclick - Quest Credit \'Iso\'rath Maw Credit\''),
(45435, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 62, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, -2664, -5006, -128, 1.6, 'Earthen Ring Gryphon - On Spellclick - Teleport'),
(47991, 0, 0, 0, 19, 0, 100, 0, 27377, 0, 0, 0, 0, 80, 4799100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthcaller Yevaa - On Quest \'Devoured\' Taken - Run Script'),
(4799100, 9, 0, 0, 0, 0, 100, 0, 25000, 25000, 0, 0, 0, 86, 89458, 2, 18, 60, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Earthcaller Yevaa - Actionlist - Cross Cast \'Iso\'rath Feign Death Aura\''),
(48051, 0, 0, 0, 10, 0, 100, 0, 1, 20, 30000, 30000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Within 1-20 Range Out of Combat LoS - Say Line 0'),
(48051, 0, 1, 0, 19, 0, 100, 0, 27378, 0, 0, 0, 0, 80, 4805100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Thrall - On Quest \'The Worldbreaker\' Taken - Run Script'),
(4805100, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 2'),
(4805100, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 1'),
(4805100, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 5'),
(4805100, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 3'),
(4805100, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 4'),
(4805100, 9, 5, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 6'),
(4805100, 9, 6, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Say Line 7'),
(4805100, 9, 7, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 86, 89656, 2, 18, 60, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Thrall - Actionlist - Cross Cast \'Maelstrom Feign Death Aura\''),
(48059, 0, 0, 0, 10, 0, 100, 0, 1, 15, 30000, 30000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Earthcaller Yevaa - Within 1-15 Range Out of Combat LoS - Say Line 0'),
(48059, 0, 1, 0, 19, 0, 100, 0, 27380, 0, 0, 0, 0, 12, 47960, 4, 300000, 0, 0, 0, 8, 0, 0, 0, -2675, -4986, -128.7, 3.6, 'Earthcaller Yevaa - On Quest \'Nightmare\' Taken - Summon Creature \'Brain of Iso\'rath\''),
(48739, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 90922, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tentacle of Iso\'rath - On Just Died - Cast \'Quest Credit: Hargoth\''),
(48790, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 90926, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tentacle of Iso\'rath - On Just Died - Cast \'Quest Credit: Jalara\''),
(48794, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 90934, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tentacle of Iso\'rath - On Just Died - Cast \'Quest Credit: Duarn\''),
(48796, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 90942, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tentacle of Iso\'rath - On Just Died - Cast \'Quest Credit: Mylra\''),
(47960, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Brain of Iso\'rath - On Aggro - Say Line 0'),
(47960, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 62, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, -2530, -4766, 181.4, 1.5, 'Brain of Iso\'rath - On Just Died - Teleport Invoker Party');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=45435 AND `SourceEntry`=91271 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=89458 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48051 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=89656 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48059 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(18, 45435, 91271, 0, 0, 47, 0, 27376, 10, 0, 0, 'Earthen Ring Gryphon - Spellclick if quest 27376 is in progress or complete'),
(17, 0, 89458, 0, 0, 9, 0, 27377, 0, 0, 0, 'Iso\'rath Feign Death Aura - Only with quest 27377 in progress'),
(22, 1, 48051, 0, 0, 47, 0, 27377, 2, 0, 0, 'Thrall - Say Line 0 if quest 27377 is complete'),
(17, 0, 89656, 0, 0, 9, 0, 27378, 0, 0, 0, 'Maelstrom Feign Death Aura - Only with quest 27378 in progress'),
(22, 1, 48059, 0, 0, 47, 0, 27378, 2, 0, 0, 'Earthcaller Yevaa - Say Line 0 if quest 27378 is complete');

-- The Restless Brood (28391): Terrath the Steady at Therazane's Throne was never visible
DELETE FROM `spell_area` WHERE `spell`=83937 AND `area`=5296;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(83937, 5296, 26709, 0, 0, 0, 2, 3, 64, 11);

-- You Are Rakh'likh, Demon (25701, 26171): Loramus, the Deathly Usher and the fight on top of the Rise of the Defiler
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=41280;
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=41292;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=1541 AND `OptionID`=0;
DELETE FROM `creature` WHERE `guid` BETWEEN 398521 AND 398523;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398521, 7783, 0, 4, 5086, 1, 169, -11462, -2626, 3.2, 3.7, 120, 0, 0), -- Loramus Thalipedes
(398522, 7783, 0, 4, 1440, 1, 169, -11228, -3480, 9.1, 1.3, 120, 0, 0), -- Loramus Thalipedes
(398523, 8816, 0, 4, 2517, 1, 169, -11220, -2750, 17, 1.6, 120, 0, 0); -- Deathly Usher
DELETE FROM `creature_text` WHERE `CreatureID`=41279 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID`=41280 AND `GroupID` IN (1, 2, 3, 4, 5);
DELETE FROM `creature_text` WHERE `CreatureID`=41292 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41279, 0, 0, 'Demon!  I have returned from beyond the grave to destroy you!', 12, 0, 100, 0, 0, 0, 41232, 0, ''),
(41279, 1, 0, 'Death has not erased my memory.  I still know your name...', 12, 0, 100, 0, 0, 0, 41233, 0, ''),
(41279, 2, 0, 'RAKH\'LIKH!  Come, and know demise!', 12, 0, 100, 0, 0, 0, 41234, 0, ''),
(41280, 1, 0, 'Fool of a demon hunter.  How many pieces must I cut you into this time?', 12, 0, 100, 0, 0, 0, 41235, 0, ''),
(41280, 2, 0, 'Enough games!', 12, 0, 100, 0, 0, 0, 41236, 0, ''),
(41280, 3, 0, 'What\'s this?  Loramus... I see, they used the Altar of Storms, didn\'t they?', 12, 0, 100, 0, 0, 0, 41237, 0, ''),
(41280, 4, 0, 'You must feel it already then... the demonic energy entering your heart, your lungs, your soul...', 12, 0, 100, 0, 0, 0, 41238, 0, ''),
(41280, 5, 0, 'Allow me to speed up the process a bit!', 12, 0, 100, 0, 0, 0, 41239, 0, ''),
(41292, 0, 0, 'Now, heroes!  Finish me, while Rakh\'likh possesses my body!', 12, 0, 100, 0, 0, 0, 41241, 0, ''),
(41292, 1, 0, 'Quickly!  Use the knife on me!  Time runs short!', 12, 0, 100, 0, 0, 0, 41242, 0, ''),
(41292, 2, 0, 'The stone knife!  Use it NOW!  I can\'t maintain control of him for much longer...', 12, 0, 100, 0, 0, 0, 41244, 0, ''),
(41292, 3, 0, 'It is done.  Leave me here, then, while I wrestle with Rakh\'likh in the next world.  Your job here is done, heroes.', 12, 0, 100, 0, 0, 0, 41246, 0, '');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8816, 41279, 41280, 41292);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (8816, 41279, 41280, 41292) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4127900, 4128000, 4129200) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(8816, 0, 0, 1, 62, 0, 100, 0, 1541, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Deathly Usher - On Gossip Option 0 Selected - Close Gossip'),
(8816, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 13142, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Deathly Usher - On Gossip Option 0 Selected - Invoker Cast \'Teleport to Razelikh\''),
(8816, 0, 2, 0, 62, 0, 100, 0, 1541, 0, 0, 0, 0, 12, 41279, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -11235.3, -2840, 158.3, 4.71, 'Deathly Usher - On Gossip Option 0 Selected - Summon Creature \'Loramus Thalipedes\''),
(41279, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4127900, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - On Just Summoned - Run Script'),
(41279, 0, 1, 2, 38, 0, 100, 0, 1, 2, 0, 0, 0, 12, 41292, 4, 120000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - On Data Set 1 2 - Summon Creature \'Loramus the Defiled\''),
(41279, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - On Data Set 1 2 - Despawn Instant'),
(4127900, 9, 0, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 41280, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -11235.3, -2853, 158, 1.57, 'Loramus Thalipedes - Actionlist - Summon Creature \'Razelikh the Defiler\''),
(4127900, 9, 1, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Say Line 0'),
(4127900, 9, 2, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Say Line 1'),
(4127900, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Say Line 2'),
(4127900, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 41280, 80, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Say Line 1 (Razelikh the Defiler)'),
(4127900, 9, 5, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 41280, 80, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Say Line 2 (Razelikh the Defiler)'),
(4127900, 9, 6, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 41280, 80, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Set Data 1 1 (Razelikh the Defiler)'),
(4127900, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 41280, 80, 0, 0, 0, 0, 0, 'Loramus Thalipedes - Actionlist - Start Attacking'),
(41280, 0, 0, 0, 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 8269, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-30% Health - Cast \'Frenzy\' (No Repeat)'),
(41280, 0, 1, 0, 2, 0, 100, 1, 0, 30, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-30% Health - Say Line 0 (No Repeat)'),
(41280, 0, 2, 0, 2, 0, 100, 1, 0, 60, 0, 0, 0, 11, 77374, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-60% Health - Cast \'Summon Minion\' (No Repeat)'),
(41280, 0, 3, 0, 0, 0, 100, 0, 2000, 2000, 4500, 4500, 0, 11, 8255, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - In Combat - Cast \'Strong Cleave\''),
(41280, 0, 4, 0, 0, 0, 100, 0, 8000, 8000, 11000, 11000, 0, 11, 13459, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - In Combat - Cast \'Decimate\''),
(41280, 0, 5, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - On Just Summoned - Set Unit Flags'),
(41280, 0, 6, 7, 38, 0, 100, 0, 1, 1, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - On Data Set 1 1 - Remove Unit Flags'),
(41280, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - On Data Set 1 1 - Start Attacking'),
(41280, 0, 8, 9, 2, 0, 100, 1, 0, 10, 0, 0, 0, 33, 41280, 0, 0, 0, 0, 0, 18, 80, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-10% Health - Quest Credit \'Razelikh the Defiler\''),
(41280, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33555200, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-10% Health - Set Unit Flags'),
(41280, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-10% Health - Set Faction 35'),
(41280, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-10% Health - Evade'),
(41280, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4128000, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Between 0-10% Health - Run Script'),
(4128000, 9, 0, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Actionlist - Say Line 3'),
(4128000, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Actionlist - Say Line 4'),
(4128000, 9, 2, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Actionlist - Say Line 5'),
(4128000, 9, 3, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 45, 1, 2, 0, 0, 0, 0, 19, 41279, 80, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Actionlist - Set Data 1 2 (Loramus Thalipedes)'),
(4128000, 9, 4, 0, 0, 0, 100, 0, 200, 200, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razelikh the Defiler - Actionlist - Despawn Instant'),
(41292, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4129200, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - On Just Summoned - Run Script'),
(41292, 0, 1, 2, 8, 0, 100, 1, 77380, 0, 0, 0, 0, 33, 41292, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - On Spellhit \'Stone Knife\' - Quest Credit \'Loramus the Defiled\''),
(41292, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - On Spellhit \'Stone Knife\' - Say Line 3'),
(41292, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - On Spellhit \'Stone Knife\' - Die'),
(4129200, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - Actionlist - Say Line 0'),
(4129200, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - Actionlist - Say Line 1'),
(4129200, 9, 2, 0, 0, 0, 100, 0, 15000, 15000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loramus the Defiled - Actionlist - Say Line 2');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=1541 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=8816 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 1541, 0, 0, 0, 47, 0, 25701, 8, 0, 0, 'Deathly Usher - Show option 0 if quest 25701 is in progress'),
(15, 1541, 0, 0, 1, 47, 0, 26171, 8, 0, 0, 'Deathly Usher - Show option 0 if quest 26171 is in progress'),
(22, 3, 8816, 0, 0, 29, 1, 41279, 250, 0, 1, 'Deathly Usher - Summon Loramus only if he is not on the rise'),
(22, 3, 8816, 0, 0, 29, 1, 41292, 250, 0, 1, 'Deathly Usher - Summon Loramus only if he is not on the rise');

-- Protocol, Burnside Must Fall and A Blight Upon the Land (28230, 28235, 28237): Lydon at his places, the trial of Warden Stillwater
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=48080;
UPDATE `creature_template` SET `faction`=14 WHERE `entry`=48080;
DELETE FROM `creature` WHERE `guid` BETWEEN 398524 AND 398527;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398524, 47900, 0, 267, 286, 1, 169, -441, -112, 59.7, 2.4, 120, 0, 0), -- Master Apothecary Lydon
(398525, 47900, 0, 267, 286, 1, 169, -502, 79, 55.7, 1.5, 120, 0, 0), -- Master Apothecary Lydon
(398526, 48020, 0, 267, 286, 1, 169, -361, -9, 50.8, 3.9, 120, 0, 0), -- Master Apothecary Lydon
(398527, 48020, 0, 267, 286, 1, 169, -402, 68, 54.9, 1.5, 120, 0, 0); -- Master Apothecary Lydon
DELETE FROM `creature_text` WHERE `CreatureID`=47900 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID`=47781 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(47900, 0, 0, 'Warden Stillwater, you are deranged and a threat to our way of life. By authority of the Dark Lady herself, I hereby impose upon you the harshest penalty allowed under Forsaken law - true death.', 12, 0, 100, 0, 0, 0, 48309, 0, ''),
(47900, 1, 0, 'That goes for all of you traitorous scum who supported this fool!', 12, 0, 100, 0, 0, 0, 48310, 0, ''),
(47900, 2, 0, 'KNEEL!', 12, 0, 100, 0, 0, 0, 48311, 0, ''),
(47781, 0, 0, 'I AM A THREAT? I AM DERANGED?! ', 12, 0, 100, 0, 0, 0, 48312, 0, ''),
(47781, 1, 0, 'What I\'ve created here is an evolution! THIS is how the Forsaken will thrive, not through some magical winged fairy sprinkling happy dust on corpses!', 12, 0, 100, 0, 0, 0, 48313, 0, ''),
(47781, 2, 0, 'Kill them all! They will serve as subjects for our next study!', 12, 0, 100, 0, 0, 0, 48314, 0, '');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47781, 47790, 47900, 48080);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (47790, 47781, 48080, 47900) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4778100, 4790000) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(47790, 0, 0, 1, 10, 0, 100, 1, 0, 30, 2000, 2000, 1, 28, 89159, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - Within 1-30 Range Out of Combat LoS - Remove Aura \'Aegis of Energy\''),
(47790, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 89161, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - Within 1-30 Range Out of Combat LoS - Remove Aura \'Arcane Storm\''),
(47790, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - Within 1-30 Range Out of Combat LoS - Set Disable Gravity Off'),
(47790, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - Within 1-30 Range Out of Combat LoS - Remove Unit Flags'),
(47790, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -400.2, 71, 54.9, 0, 'Magistrate Burnside - Within 1-30 Range Out of Combat LoS - Move To Pos'),
(47790, 0, 5, 6, 34, 0, 100, 0, 8, 1, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - On Point 1 Reached - Set Home Position'),
(47790, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - On Point 1 Reached - Start Attacking'),
(47790, 0, 7, 0, 9, 0, 100, 0, 0, 10, 15000, 25000, 0, 11, 11969, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - Within 0-10 Range - Cast \'Fire Nova\''),
(47790, 0, 8, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 20811, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - In Combat - Cast \'Fireball\''),
(47790, 0, 9, 0, 0, 0, 100, 0, 8000, 8000, 18000, 22000, 0, 11, 7739, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Magistrate Burnside - In Combat - Cast \'Inferno Shell\''),
(47781, 0, 0, 0, 10, 0, 100, 0, 1, 15, 5000, 5000, 1, 80, 4778100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Within 1-15 Range Out of Combat LoS - Run Script'),
(47781, 0, 1, 2, 35, 0, 100, 0, 0, 0, 0, 0, 0, 47, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Summoned Unit \'Warden Stillwater\' Despawned - Set Visibility On'),
(47781, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 82, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Summoned Unit \'Warden Stillwater\' Despawned - Add Npc Flags'),
(4778100, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 83, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Remove Npc Flags'),
(4778100, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 47900, 40, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Say Line 0 (Master Apothecary Lydon)'),
(4778100, 9, 2, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Say Line 0'),
(4778100, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Say Line 1'),
(4778100, 9, 4, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Say Line 2'),
(4778100, 9, 5, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 12, 48080, 4, 120000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Summon Creature \'Warden Stillwater\''),
(4778100, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 47, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - Actionlist - Set Visibility Off'),
(48080, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 10000, 15000, 0, 11, 89463, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - In Combat - Cast \'Plague Barrel\''),
(48080, 0, 1, 0, 0, 0, 100, 0, 10000, 10000, 20000, 20000, 0, 11, 89461, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - In Combat - Cast \'Plague Slime\''),
(48080, 0, 2, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Just Summoned - Start Attacking'),
(48080, 0, 3, 4, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 47900, 40, 0, 0, 0, 0, 0, 'Warden Stillwater - On Just Died - Set Data 1 1 (Master Apothecary Lydon)'),
(48080, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 90000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Warden Stillwater - On Just Died - Despawn In 90000 ms'),
(47900, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4790000, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Master Apothecary Lydon - On Data Set 1 1 - Run Script'),
(4790000, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Master Apothecary Lydon - Actionlist - Say Line 1'),
(4790000, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Master Apothecary Lydon - Actionlist - Say Line 2');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=47790 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=47781 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(22, 1, 47790, 0, 0, 47, 0, 28235, 8, 0, 0, 'Magistrate Burnside - Come down if quest 28235 is in progress'),
(22, 1, 47781, 0, 0, 47, 0, 28237, 8, 0, 0, 'Warden Stillwater - Run Script if quest 28237 is in progress'),
(22, 1, 47781, 0, 0, 29, 1, 48080, 100, 0, 1, 'Warden Stillwater - Run Script if the hostile Warden Stillwater is not there');

-- The Chamber of the Moon (28363, 28367, 28402, 28403, 28404): Harrison Jones, Sullah, the powder kegs and the Titanic Guardian
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~552 WHERE `entry`=48437;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12441 AND `OptionID`=0;
DELETE FROM `waypoints` WHERE `entry`=4854700;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4854700, 1, -8880, 190, -21.7, 'Harrison Jones'),
(4854700, 2, -8900, 150, -21.7, 'Harrison Jones'),
(4854700, 3, -8940, 80, -21.7, 'Harrison Jones'),
(4854700, 4, -8985, 31, -18.0, 'Harrison Jones');
DELETE FROM `creature` WHERE `guid` BETWEEN 398528 AND 398531;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398528, 48186, 1, 5034, 5670, 1, 169, -8341, 767, 152.6, 3.3, 120, 0, 0), -- Harrison Jones
(398529, 48431, 1, 5034, 5673, 1, 169, -8931, 608, 151.3, 4.7, 120, 0, 0), -- Sullah
(398530, 48528, 1, 5034, 5672, 1, 169, -8866, 202, -21.7, 2.4, 120, 0, 0), -- Harrison Jones
(398531, 48558, 1, 5034, 5672, 1, 169, -8989, 26, -17.9, 4.1, 120, 0, 0); -- Harrison Jones
DELETE FROM `gameobject` WHERE `guid` BETWEEN 240501 AND 240516;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(240501, 207127, 1, 5034, 5668, 169, -9036, -103, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240502, 207127, 1, 5034, 5668, 169, -8965, -81, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240503, 207127, 1, 5034, 5668, 169, -8901, -49, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240504, 207127, 1, 5034, 5668, 169, -8833, 16, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240505, 207127, 1, 5034, 5668, 169, -8914, 101, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240506, 207127, 1, 5034, 5668, 169, -9022, 98, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240507, 207127, 1, 5034, 5668, 169, -9050, 75, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240508, 207127, 1, 5034, 5668, 169, -9059, 57, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240509, 207127, 1, 5034, 5668, 169, -9074, 18, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240510, 207127, 1, 5034, 5668, 169, -9079, -6, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240511, 207127, 1, 5034, 5668, 169, -9071, -79, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240512, 207127, 1, 5034, 5668, 169, -9000, -90, 141.7, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240513, 207127, 1, 5034, 5668, 169, -8930, -60, 141.4, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240514, 207127, 1, 5034, 5668, 169, -8870, -20, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240515, 207127, 1, 5034, 5668, 169, -8860, 60, 141.1, 0, 0, 1, 60, 100, 1), -- Schnottz Powder Keg
(240516, 207127, 1, 5034, 5668, 169, -8960, 95, 141.1, 0, 0, 1, 60, 100, 1); -- Schnottz Powder Keg
DELETE FROM `creature_text` WHERE `CreatureID`=48528 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=48547 AND `GroupID` IN (0, 1, 2, 3, 4, 5);
DELETE FROM `creature_text` WHERE `CreatureID`=48437 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48528, 0, 0, 'Alright, $n. Follow me!', 12, 0, 100, 0, 0, 0, 48789, 0, ''),
(48547, 0, 0, 'My gut\'s telling me....', 12, 0, 100, 0, 0, 0, 48791, 0, ''),
(48547, 1, 0, '...this way!', 12, 0, 100, 0, 0, 0, 48792, 0, ''),
(48547, 2, 0, 'This should just take a moment.', 12, 0, 100, 0, 0, 0, 48793, 0, ''),
(48547, 3, 0, 'Well, that went smoothly for a change.', 12, 0, 100, 0, 0, 0, 48804, 0, ''),
(48547, 4, 0, 'Too good to be true. I might have known.', 12, 0, 100, 0, 0, 0, 48805, 0, ''),
(48547, 5, 0, 'Looks like we do this the hard way. Let\'s go!', 12, 0, 100, 0, 0, 0, 48806, 0, ''),
(48437, 0, 0, 'Constructing defense mechanism.', 12, 0, 100, 0, 0, 0, 48808, 0, '');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (48437, 48528, 48547, 48558);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (48528, 48547, 48558, 48437) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4854701, 4855800, 4843700) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48528, 0, 0, 1, 62, 0, 100, 0, 12441, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Close Gossip'),
(48528, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Say Line 0'),
(48528, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 48547, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Gossip Option 0 Selected - Summon Creature \'Harrison Jones\''),
(48547, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4854700, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Start Waypoint'),
(48547, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Just Summoned - Say Line 0'),
(48547, 0, 2, 0, 40, 0, 100, 0, 2, 4854700, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Waypoint 2 Reached - Say Line 1'),
(48547, 0, 3, 0, 58, 0, 100, 0, 0, 4854700, 0, 0, 0, 80, 4854701, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Waypoint Finished - Run Script'),
(4854701, 9, 0, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Say Line 2'),
(4854701, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Say Line 3'),
(4854701, 9, 2, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Say Line 4'),
(4854701, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Say Line 5'),
(4854701, 9, 4, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 33, 48547, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Quest Credit \'Harrison Jones\''),
(4854701, 9, 5, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Actionlist - Despawn Instant'),
(48558, 0, 0, 0, 19, 0, 100, 0, 28404, 0, 0, 0, 0, 80, 4855800, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - On Quest \'I\'ll Do It By Hand\' Taken - Run Script'),
(48558, 0, 1, 0, 10, 0, 100, 0, 1, 12, 10000, 10000, 1, 80, 4855800, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Within 1-12 Range Out of Combat LoS - Run Script'),
(4855800, 9, 0, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 48437, 4, 120000, 0, 0, 0, 8, 0, 0, 0, -9010, -20, -21.7, 1.1, 'Harrison Jones - Actionlist - Summon Creature \'Titanic Guardian\''),
(48437, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Just Summoned - Say Line 0'),
(48437, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4843700, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - On Just Summoned - Run Script'),
(4843700, 9, 0, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 19, 33555200, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - Actionlist - Remove Unit Flags'),
(4843700, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 150, 0, 0, 0, 0, 0, 0, 'Titanic Guardian - Actionlist - Start Attacking');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12441 AND `SourceEntry`=0 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=48558 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=48558 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12441, 0, 0, 0, 47, 0, 28403, 8, 0, 0, 'Harrison Jones - Show option 0 if quest 28403 is in progress'),
(22, 1, 48558, 0, 0, 29, 1, 48437, 150, 0, 1, 'Harrison Jones - Run Script if the Titanic Guardian is not there'),
(22, 2, 48558, 0, 0, 29, 1, 48437, 150, 0, 1, 'Harrison Jones - Run Script if the Titanic Guardian is not there'),
(22, 2, 48558, 0, 0, 47, 0, 28404, 8, 0, 0, 'Harrison Jones - Run Script if quest 28404 is in progress');

-- High Priestess Jeklik and High Priest Venoxis (26550 - 26555, 26809 - 26814): the totem, Zanzil, his portals and both resurrections
DELETE FROM `spell_target_position` WHERE `ID` IN (80811, 80812, 80830, 80914, 80985);
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(80811, 0, 0, -13340.0, -28.0, 22.4, 4.2, 0), -- Backdoor Dealings: Summon Zanzil
(80812, 0, 0, -13344.0, -37.0, 23.0, 1.1, 0), -- Backdoor Dealings: Summon Jin'do
(80830, 0, 0, -12058.0, -1471.0, 109.9, 2.9, 0), -- Through the Troll Hole: Portal to Zul'Gurub
(80914, 0, 0, -11989.0, -1634.0, 34.7, 4.6, 0), -- Plunging Into Zul'Gurub: Portal to Venoxis
(80985, 0, 0, -13254.5, 742.5, 3.6, 0.7, 0); -- Idol of Chabal
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry`=43257;
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` IN (43255, 43322);
DELETE FROM `creature_template_addon` WHERE `entry` IN (43257, 43323);
INSERT INTO `creature_template_addon` (`entry`, `StandState`, `SheathState`, `auras`) VALUES
(43257, 7, 1, '80838'),
(43323, 7, 1, '80932');
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11711 AND `OptionID`=1;
DELETE FROM `creature` WHERE `guid` BETWEEN 398532 AND 398536;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398532, 43245, 0, 5287, 311, 1, 169, -13682, -307, 8.1, 0.9, 60, 0, 0), -- Zanzil the Outcast
(398533, 43257, 0, 33, 19, 1, 169, -12256, -1436, 130.7, 5.4, 60, 0, 0), -- High Priestess Jeklik
(398534, 43255, 0, 33, 19, 1, 169, -12250, -1441, 132, 2.4, 60, 0, 0), -- Zanzil the Outcast
(398535, 43323, 0, 33, 19, 1, 169, -11998, -1690, 32.3, 1.6, 60, 0, 0), -- High Priest Venoxis
(398536, 43322, 0, 33, 19, 1, 169, -11998, -1697, 32.3, 1.6, 60, 0, 0); -- Zanzil the Outcast
DELETE FROM `gameobject` WHERE `guid` BETWEEN 240517 AND 240518;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(240517, 204372, 0, 5287, 311, 169, -13670, -284, 8.2, 3.9, 0.92896, -0.370181, 60, 100, 1), -- Zanzil's Portal
(240518, 204386, 0, 33, 19, 169, -12235, -1450, 131.6, 2.6, 0.963558, 0.267499, 60, 100, 1); -- Zanzil's Portal
DELETE FROM `creature_text` WHERE `CreatureID`=43245 AND `GroupID` IN (0, 1, 2, 3, 4, 5);
DELETE FROM `creature_text` WHERE `CreatureID`=43246 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6, 7, 8);
DELETE FROM `creature_text` WHERE `CreatureID`=43255 AND `GroupID` IN (0, 1);
DELETE FROM `creature_text` WHERE `CreatureID`=43322 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43245, 0, 0, 'Jin\'do the Hexxer!  It\'s been a while since I\'ve seen that mask.', 12, 0, 100, 0, 0, 0, 43362, 0, ''),
(43245, 1, 0, 'What brings you out to my part of Stranglethorn?  I\'m not accustomed to taking visitors from the esteemed Zul\'Gurub.', 12, 0, 100, 0, 0, 0, 43363, 0, ''),
(43245, 2, 0, 'What a shame... but not a concern for an old exile like Zanzil.', 12, 0, 100, 0, 0, 0, 43366, 0, ''),
(43245, 3, 0, 'Friend?  You were among those who spit and threw stones, Jin\'do.  But let\'s let bygones be bygones, eh?', 12, 0, 100, 0, 0, 0, 43369, 0, ''),
(43245, 4, 0, 'So your bat and your snake need Zanzil\'s help?  Very well.  I\'ll see you inside Zul\'Gurub... old friend.', 12, 0, 100, 0, 0, 0, 43370, 0, ''),
(43245, 5, 0, 'Zanzil teleports to another location!', 16, 0, 100, 0, 0, 0, 43409, 0, 'Zanzil the Outcast'),
(43246, 0, 0, 'You know well enough about why I\'m here, Zanzil.', 12, 0, 100, 0, 0, 0, 43364, 0, ''),
(43246, 1, 0, 'The Gurubashi have fallen on hard times.  I live, and Mandokir has returned... but the rest of us are gone.', 12, 0, 100, 0, 0, 0, 43365, 0, ''),
(43246, 2, 0, 'Well, Zanzil, I\'d like to make it your concern.  I\'ve recovered the bodies of High Priestess Jeklik and High Priest Venoxis.', 12, 0, 100, 0, 0, 0, 43367, 0, ''),
(43246, 3, 0, 'I remember what you can do with those elixirs of yours.  Can your elixirs help out an old friend?', 12, 0, 100, 0, 0, 0, 43368, 0, ''),
(43246, 4, 0, 'Zanzil!  Finish with Venoxis, then we\'ll talk about your failures.', 12, 0, 100, 0, 0, 0, 43383, 0, ''),
(43246, 5, 0, 'And you.  You\'ve interfered with my plans for the last time.', 12, 0, 100, 0, 0, 0, 43385, 0, ''),
(43246, 6, 0, 'Hakkar grows impatient.  And so do I.', 12, 0, 100, 0, 0, 0, 43386, 0, ''),
(43246, 7, 0, 'You may have slain Jeklik, but you will not leave Zul\'Gurub alive.', 12, 0, 100, 0, 0, 0, 43387, 0, ''),
(43246, 8, 0, 'Prepare to die!', 12, 0, 100, 0, 0, 0, 43388, 0, ''),
(43255, 0, 0, 'What\'re you doin\' here?  Don\' matter, I\'m gonna resurrect Jeklik before you get a chance to interfere!', 12, 0, 100, 0, 0, 0, 43300, 0, ''),
(43255, 1, 0, 'Nooo!  Zanzil is a failure...', 12, 0, 100, 0, 0, 0, 43324, 0, ''),
(43322, 0, 0, 'You\'re back for more, huh?  Too bad, because I\'ve got a stronger potion mixed up this time!  Venoxis will live!', 12, 0, 100, 0, 0, 0, 43320, 0, ''),
(43322, 1, 0, 'Ahahaha!  Zanzil is the winner this time!  And look who came to celebrate!', 12, 0, 100, 0, 0, 0, 43323, 0, ''),
(43322, 2, 0, 'Yes, Jin\'do.', 12, 0, 100, 0, 0, 0, 43384, 0, '');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43245, 43246, 43255, 43257, 43322, 43323);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (204361, 204372, 204386);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43246, 43245, 43255, 43257, 43322, 43323) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (204361, 204372, 204386) AND `source_type`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4324500, 4325500, 4332300) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(204361, 1, 0, 1, 62, 0, 100, 0, 11711, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Totem of Hir\'eek - On Gossip Option 1 Selected - Close Gossip'),
(204361, 1, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 43252, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Totem of Hir\'eek - On Gossip Option 1 Selected - Quest Credit \'Bat Totem Credit\''),
(204361, 1, 2, 0, 62, 0, 100, 0, 11711, 1, 0, 0, 0, 85, 80811, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Totem of Hir\'eek - On Gossip Option 1 Selected - Invoker Cast \'Backdoor Dealings: Summon Zanzil\''),
(43246, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shade of the Hexxer - On Just Summoned - Set Reactstate Passive'),
(43246, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shade of the Hexxer - On Just Summoned - Set Unit Flags'),
(43245, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Just Summoned - Set Faction 35'),
(43245, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Just Summoned - Set Reactstate Passive'),
(43245, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Just Summoned - Set Unit Flags'),
(43245, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4324500, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Just Summoned - Run Script'),
(43245, 0, 4, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Just Died - Say Line 5'),
(4324500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Set Faction 35 (Shade of the Hexxer)'),
(4324500, 9, 1, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 0'),
(4324500, 9, 2, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 1'),
(4324500, 9, 3, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 0 (Shade of the Hexxer)'),
(4324500, 9, 4, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 1 (Shade of the Hexxer)'),
(4324500, 9, 5, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 2'),
(4324500, 9, 6, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 2 (Shade of the Hexxer)'),
(4324500, 9, 7, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 3 (Shade of the Hexxer)'),
(4324500, 9, 8, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 3'),
(4324500, 9, 9, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 4'),
(4324500, 9, 10, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 33, 43245, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Quest Credit \'Zanzil the Outcast\''),
(4324500, 9, 11, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Despawn Instant (Shade of the Hexxer)'),
(4324500, 9, 12, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Despawn Instant'),
(204372, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 33, 43253, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Zanzil\'s Portal - On Gossip Hello - Quest Credit'),
(204386, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 33, 43321, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Zanzil\'s Portal - On Gossip Hello - Quest Credit'),
(43255, 0, 0, 0, 10, 0, 100, 0, 0, 25, 60000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Within 0-25 Range Out of Combat LoS - Say Line 0'),
(43255, 0, 1, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4325500, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - On Data Set 1 1 - Run Script'),
(4325500, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Say Line 1'),
(4325500, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 41, 0, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Actionlist - Despawn Instant, Respawn In 60 s'),
(43257, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 43255, 40, 0, 0, 0, 0, 0, 'High Priestess Jeklik - On Just Died - Set Data 1 1 (Zanzil the Outcast)'),
(43322, 0, 0, 0, 10, 0, 100, 0, 0, 30, 60000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zanzil the Outcast - Within 0-30 Range Out of Combat LoS - Say Line 0'),
(43323, 0, 0, 1, 2, 0, 100, 1, 0, 40, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Priest Venoxis - Between 0-40% Health - Set Unit Flags'),
(43323, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Priest Venoxis - Between 0-40% Health - Evade'),
(43323, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4332300, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Priest Venoxis - Between 0-40% Health - Run Script'),
(4332300, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 43322, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 1 (Zanzil the Outcast)'),
(4332300, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 12, 43246, 3, 60000, 0, 0, 0, 8, 0, 0, 0, -11992, -1688, 32.3, 2.8, 'High Priest Venoxis - Actionlist - Summon Creature \'Shade of the Hexxer\''),
(4332300, 9, 2, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 4 (Shade of the Hexxer)'),
(4332300, 9, 3, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 43322, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 2 (Zanzil the Outcast)'),
(4332300, 9, 4, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 60, 0, 0, 0, 0, 19, 43322, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Despawn Instant, Respawn In 60 s (Zanzil the Outcast)'),
(4332300, 9, 5, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 5 (Shade of the Hexxer)'),
(4332300, 9, 6, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 6 (Shade of the Hexxer)'),
(4332300, 9, 7, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 7 (Shade of the Hexxer)'),
(4332300, 9, 8, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Say Line 8 (Shade of the Hexxer)'),
(4332300, 9, 9, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 33, 43323, 0, 0, 0, 0, 0, 18, 60, 0, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Quest Credit \'High Priest Venoxis\''),
(4332300, 9, 10, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 43246, 40, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Despawn Instant (Shade of the Hexxer)'),
(4332300, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Priest Venoxis - Actionlist - Despawn Instant, Respawn In 60 s');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11711 AND `SourceEntry`=1 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=204361 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=80830 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=80914 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43255 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43322 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 11711, 1, 0, 0, 47, 0, 26550, 8, 0, 0, 'Totem of Hir\'eek - Show option 1 if quest 26550 is in progress'),
(15, 11711, 1, 0, 1, 47, 0, 26809, 8, 0, 0, 'Totem of Hir\'eek - Show option 1 if quest 26809 is in progress'),
(22, 3, 204361, 1, 0, 29, 1, 43246, 60, 0, 1, 'Totem of Hir\'eek - Summon Zanzil only if the vision is not running'),
(17, 0, 80830, 0, 0, 47, 1, 26552, 74, 0, 0, 'Zanzil\'s Portal - Only with quest 26552 in progress, complete or rewarded'),
(17, 0, 80830, 0, 1, 47, 1, 26811, 74, 0, 0, 'Zanzil\'s Portal - Only with quest 26811 in progress, complete or rewarded'),
(17, 0, 80914, 0, 0, 47, 1, 26554, 74, 0, 0, 'Zanzil\'s Portal - Only with quest 26554 in progress, complete or rewarded'),
(17, 0, 80914, 0, 1, 47, 1, 26813, 74, 0, 0, 'Zanzil\'s Portal - Only with quest 26813 in progress, complete or rewarded'),
(22, 1, 43255, 0, 0, 47, 0, 26553, 8, 0, 0, 'Zanzil the Outcast - Say Line 0 if quest 26553 is in progress'),
(22, 1, 43255, 0, 1, 47, 0, 26812, 8, 0, 0, 'Zanzil the Outcast - Say Line 0 if quest 26812 is in progress'),
(22, 1, 43322, 0, 0, 47, 0, 26555, 8, 0, 0, 'Zanzil the Outcast - Say Line 0 if quest 26555 is in progress'),
(22, 1, 43322, 0, 1, 47, 0, 26814, 8, 0, 0, 'Zanzil the Outcast - Say Line 0 if quest 26814 is in progress');

-- Darkblaze, Brood of the Worldbreaker (26708, 26713, 26714): Troteman, the siege tank, the Blackrock invaders, Stonewatch Keep and the dragon
DELETE FROM `spell_target_position` WHERE `ID` IN (81808);
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(81808, 1, 0, -9155.0, -3065.0, 108.8, 4.1, 0); -- Summon Bravo Company Siege Tank
UPDATE `creature_template` SET `VehicleId`=336, `spell1`=81874 WHERE `entry`=43734;
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~104 WHERE `entry`=43496;
DELETE FROM `event_scripts` WHERE `id`=25752;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(25752, 1, 10, 43496, 300000, 0, -9474, -2992, 128.5, 1.6);
DELETE FROM `creature` WHERE `guid` BETWEEN 398537 AND 398585;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(398537, 43733, 0, 44, 5325, 1, 169, -9142, -3037, 108.5, 3.6, 120, 0, 0), -- Colonel Troteman
(398538, 43733, 0, 44, 5325, 1, 242, -9142, -3037, 108.5, 3.6, 120, 0, 0), -- Colonel Troteman
(398539, 334, 0, 44, 70, 1, 169, -9479, -2963, 129.4, 4.7, 120, 0, 0), -- Gath'Ilzogg
(398540, 486, 0, 44, 70, 1, 169, -9326, -3028, 133.1, 3.1, 120, 0, 0), -- Tharil'zun
(398541, 43775, 0, 44, 1000, 1, 242, -9308.7, -3396.8, 95.2, 2.4, 10, 5, 1), -- Blackrock Invader
(398542, 43775, 0, 44, 1000, 1, 242, -9241.7, -3315.4, 101.4, 6, 10, 5, 1), -- Blackrock Invader
(398543, 43775, 0, 44, 1000, 1, 242, -9388.9, -3419.6, 91.9, 0.6, 10, 5, 1), -- Blackrock Invader
(398544, 43775, 0, 44, 1000, 1, 242, -9371.9, -3369.4, 89.7, 0.2, 10, 5, 1), -- Blackrock Invader
(398545, 43775, 0, 44, 1000, 1, 242, -9365.4, -3409.4, 91.7, 1, 10, 5, 1), -- Blackrock Invader
(398546, 43775, 0, 44, 1000, 1, 242, -9209.1, -3312.9, 100.8, 3, 10, 5, 1), -- Blackrock Invader
(398547, 43775, 0, 44, 1000, 1, 242, -9196, -3291.9, 99.4, 0.7, 10, 5, 1), -- Blackrock Invader
(398548, 43775, 0, 44, 1000, 1, 242, -9311.7, -3232.1, 100.8, 4.5, 10, 5, 1), -- Blackrock Invader
(398549, 43775, 0, 44, 1000, 1, 242, -9180.5, -3344.9, 102.8, 0.5, 10, 5, 1), -- Blackrock Invader
(398550, 43775, 0, 44, 1000, 1, 242, -9363, -3268.7, 88.4, 0.3, 10, 5, 1), -- Blackrock Invader
(398551, 43775, 0, 44, 1000, 1, 242, -9169.4, -3236.8, 103.5, 0.6, 10, 5, 1), -- Blackrock Invader
(398552, 43775, 0, 44, 1000, 1, 242, -9227.8, -3281.1, 104.3, 5.2, 10, 5, 1), -- Blackrock Invader
(398553, 43775, 0, 44, 1000, 1, 242, -9261.2, -3202.3, 102.4, 1.5, 10, 5, 1), -- Blackrock Invader
(398554, 43775, 0, 44, 1000, 1, 242, -9152.1, -3126.5, 104.8, 0.4, 10, 5, 1), -- Blackrock Invader
(398555, 43775, 0, 44, 1000, 1, 242, -9323, -3296.6, 98.2, 2, 10, 5, 1), -- Blackrock Invader
(398556, 43775, 0, 44, 1000, 1, 242, -9337.3, -3270.2, 94.5, 6.2, 10, 5, 1), -- Blackrock Invader
(398557, 43775, 0, 44, 1000, 1, 242, -9224.8, -3354.4, 101.9, 1, 10, 5, 1), -- Blackrock Invader
(398558, 43775, 0, 44, 1000, 1, 242, -9345, -3392.5, 92, 6.1, 10, 5, 1), -- Blackrock Invader
(398559, 43775, 0, 44, 1000, 1, 242, -9378.9, -3316.2, 91.4, 4, 10, 5, 1), -- Blackrock Invader
(398560, 43775, 0, 44, 1000, 1, 242, -9331.3, -3322.3, 89.5, 4.9, 10, 5, 1), -- Blackrock Invader
(398561, 43775, 0, 44, 1000, 1, 242, -9341.3, -3368, 88.5, 5.1, 10, 5, 1), -- Blackrock Invader
(398562, 43775, 0, 44, 1000, 1, 242, -9145.4, -3272.3, 101.4, 5.5, 10, 5, 1), -- Blackrock Invader
(398563, 43775, 0, 44, 1000, 1, 242, -9204.7, -3150.9, 103, 4.9, 10, 5, 1), -- Blackrock Invader
(398564, 43775, 0, 44, 1000, 1, 242, -9174, -3272.8, 100.7, 4.8, 10, 5, 1), -- Blackrock Invader
(398565, 43775, 0, 44, 1000, 1, 242, -9369.6, -3448.6, 91.6, 4.8, 10, 5, 1), -- Blackrock Invader
(398566, 43775, 0, 44, 1000, 1, 242, -9271.9, -3384.6, 100.1, 1.5, 10, 5, 1), -- Blackrock Invader
(398567, 43775, 0, 44, 1000, 1, 242, -9308, -3257.5, 101, 4.5, 10, 5, 1), -- Blackrock Invader
(398568, 43775, 0, 44, 1000, 1, 242, -9122.7, -3286, 103.6, 4, 10, 5, 1), -- Blackrock Invader
(398569, 43775, 0, 44, 1000, 1, 242, -9190, -3121.8, 99.1, 0.4, 10, 5, 1), -- Blackrock Invader
(398570, 43775, 0, 44, 1000, 1, 242, -9213.8, -3259.9, 100.2, 3.5, 10, 5, 1), -- Blackrock Invader
(398571, 43775, 0, 44, 1000, 1, 242, -9395.1, -3377.5, 89, 1.9, 10, 5, 1), -- Blackrock Invader
(398572, 43775, 0, 44, 1000, 1, 242, -9187.7, -3213, 103.1, 0.4, 10, 5, 1), -- Blackrock Invader
(398573, 43775, 0, 44, 1000, 1, 242, -9103.7, -3246.7, 101.3, 3.7, 10, 5, 1), -- Blackrock Invader
(398574, 43775, 0, 44, 1000, 1, 242, -9179.1, -3146.2, 98.8, 3.5, 10, 5, 1), -- Blackrock Invader
(398575, 43775, 0, 44, 1000, 1, 242, -9234.5, -3216.1, 101.3, 2.6, 10, 5, 1), -- Blackrock Invader
(398576, 43775, 0, 44, 1000, 1, 242, -9391.8, -3352.1, 88.4, 0.7, 10, 5, 1), -- Blackrock Invader
(398577, 43775, 0, 44, 1000, 1, 242, -9266.5, -3245, 102, 5.9, 10, 5, 1), -- Blackrock Invader
(398578, 43775, 0, 44, 1000, 1, 242, -9108.4, -3220.2, 104.4, 0.1, 10, 5, 1), -- Blackrock Invader
(398579, 43775, 0, 44, 1000, 1, 242, -9332.9, -3429.5, 94.9, 5, 10, 5, 1), -- Blackrock Invader
(398580, 43775, 0, 44, 1000, 1, 242, -9250.7, -3366.3, 100.5, 3.8, 10, 5, 1), -- Blackrock Invader
(398581, 43775, 0, 44, 1000, 1, 242, -9135.1, -3243.6, 101, 0.5, 10, 5, 1), -- Blackrock Invader
(398582, 43775, 0, 44, 1000, 1, 242, -9340.1, -3232.8, 96, 4.6, 10, 5, 1), -- Blackrock Invader
(398583, 43775, 0, 44, 1000, 1, 242, -9190.7, -3174.8, 100.6, 6.1, 10, 5, 1), -- Blackrock Invader
(398584, 43775, 0, 44, 1000, 1, 242, -9350.5, -3339.7, 91.3, 0.4, 10, 5, 1), -- Blackrock Invader
(398585, 43775, 0, 44, 1000, 1, 242, -9165.1, -3306.7, 103.2, 3.1, 10, 5, 1); -- Blackrock Invader
DELETE FROM `gameobject` WHERE `guid`=240519;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(240519, 204818, 0, 44, 70, 169, -9474, -2977, 128.3, 4.7, 0.711473, -0.702713, 60, 100, 1); -- Horn of Summoning
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43496, 43733, 43734);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43733, 43734, 43496) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43733, 0, 0, 0, 19, 0, 100, 0, 26708, 0, 0, 0, 0, 85, 81808, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On Quest \'AHHHHHHHHHHHH! AHHHHHHHHH!!!\' Taken - Invoker Cast \'Summon Bravo Company Siege Tank\''),
(43733, 0, 1, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 81808, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On Gossip Hello - Invoker Cast \'Summon Bravo Company Siege Tank\''),
(43733, 0, 2, 0, 20, 0, 100, 0, 26708, 0, 0, 0, 0, 28, 81808, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On Quest \'AHHHHHHHHHHHH! AHHHHHHHHH!!!\' Finished - Remove Aura \'Summon Bravo Company Siege Tank\''),
(43734, 0, 0, 0, 28, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bravo Company Siege Tank - On Passenger Removed - Despawn In 1000 ms'),
(43496, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Darkblaze - On Just Summoned - Start Attacking');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=43733 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=82066 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(22, 2, 43733, 0, 0, 47, 0, 26708, 8, 0, 0, 'Colonel Troteman - Give another tank if quest 26708 is in progress'),
(17, 0, 82066, 0, 0, 47, 1, 26714, 8, 0, 0, 'Horn of Summoning - Only with quest 26714 in progress'),
(17, 0, 82066, 0, 0, 29, 1, 43496, 100, 0, 1, 'Horn of Summoning - Only if Darkblaze is not there');
