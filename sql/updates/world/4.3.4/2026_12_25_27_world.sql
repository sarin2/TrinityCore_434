-- Uldum: quests of Sullah and Harrison Jones from Two Tents (28274) to Shroud of the Makers (28367), Myzerian's Head (28376)
-- Two Tents, Unlimited Potential and Camel Tow could not be completed, Myzerian was never spawned
-- Order of the quests, health limits for the capture and the weakened Myzerian (387000 health, circles the obelisk) come from warcraft.wiki.gg
-- Two Tents: Sullah walks to his sideshow, the original ride on a wagon is not built
-- Estimates: route and place of the lines of Sullah, flight path of Myzerian

-- 399830: Myzerian, weakened, circles the Obelisk of the Moon (28376), estimate
DELETE FROM `creature` WHERE `guid`=399830;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399830, 48428, 1, 5034, 5668, 1, 0, -8890, 15, 160, 1.6, 120, 0, 0);
-- without regeneration the spawn health comes from `curhealth`; the flag is needed because the damage required for loot is taken from the full health
UPDATE `creature_template` SET `RegenHealth`=0, `flags_extra` = `flags_extra` | 2097152 WHERE `entry`=48428;
UPDATE `creature` SET `curhealth`=387450, `MovementType`=2, `spawntimesecs`=120 WHERE `guid`=399830;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=48428;
INSERT INTO `creature_template_movement` (`CreatureId`, `GravityInitiallyDisabled`) VALUES (48428, 1);
DELETE FROM `creature_template_addon` WHERE `entry`=48428;
INSERT INTO `creature_template_addon` (`entry`, `visibilityDistanceType`, `auras`) VALUES (48428, 4, '80797');
DELETE FROM `creature_addon` WHERE `guid`=399830;
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `visibilityDistanceType`, `auras`) VALUES (399830, 3998300, 4, '80797');
DELETE FROM `waypoint_data` WHERE `id`=3998300;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `move_type`) VALUES
(3998300, 1, -8890.0, 15.0, 160, 1),
(3998300, 2, -8902.7, 62.5, 160, 1),
(3998300, 3, -8937.5, 97.3, 160, 1),
(3998300, 4, -8985.0, 110.0, 160, 1),
(3998300, 5, -9032.5, 97.3, 160, 1),
(3998300, 6, -9067.3, 62.5, 160, 1),
(3998300, 7, -9080.0, 15.0, 160, 1),
(3998300, 8, -9067.3, -32.5, 160, 1),
(3998300, 9, -9032.5, -67.3, 160, 1),
(3998300, 10, -8985.0, -80.0, 160, 1),
(3998300, 11, -8937.5, -67.3, 160, 1),
(3998300, 12, -8902.7, -32.5, 160, 1);
-- Myzerian is weakened after Shroud of the Makers, until his head is delivered
DELETE FROM `spell_area` WHERE `spell`=94566 AND `area` IN (5668, 5672);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(94566, 5668, 28367, 28376, 0, 0, 2, 3, 66, 11),
(94566, 5672, 28367, 28376, 0, 0, 2, 3, 66, 11);

-- Two Tents opens three quests, one of them is enough for Jonesy Sent For You. That opens two, one of them is enough for Stirred the Hornet's Nest
UPDATE `quest_template_addon` SET `PrevQuestID`=28274, `NextQuestID`=28353 WHERE `ID` IN (28350, 28351, 28352);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=0 WHERE `ID` IN (28271, 28272);

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (48203, 48402, 51193);

DELETE FROM `creature_template_gossip` WHERE `CreatureID`=48203;
INSERT INTO `creature_template_gossip` (`CreatureID`, `MenuID`) VALUES (48203, 12405);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12405;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(12405, 0, 0, 'I will accompany you, Sullah.', 48654, 1, 1);
DELETE FROM `spell_target_position` WHERE `ID`=89973;
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(89973, 0, 1, -8365, 790, 150.5, 3.5, 0);

DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup`=12405) OR (`SourceTypeOrReferenceId`=17 AND `SourceEntry` IN (93753, 94428));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12405, 0, 0, 0, 47, 0, 28274, 8, 0, 0, 'Sullah - gossip option needs Two Tents'),
(17, 0, 93753, 0, 0, 31, 1, 3, 51217, 0, 0, 'Reinforced Cage - target is a Cavorting Pygmy'),
(17, 0, 93753, 0, 0, 38, 1, 20, 4, 0, 0, 'Reinforced Cage - target has at most 20% health'),
(17, 0, 94428, 0, 0, 31, 1, 3, 51193, 0, 0, 'Sullah\'s Harness - target is a Wild Camel'),
(17, 0, 94428, 0, 0, 38, 1, 35, 4, 0, 0, 'Sullah\'s Harness - target has at most 35% health');

DELETE FROM `smart_scripts` WHERE `entryorguid`=48203 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48402 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=51217 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=51193 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48203, 0, 0, 1, 62, 0, 100, 0, 12405, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Gossip Option 0 Selected - Close Gossip'),
(48203, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 89973, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Gossip Option 0 Selected - Invoker Casts \'Summon Sullah\''),
(48402, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Just Summoned - Set Active On'),
(48402, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Just Summoned - Say Line 0'),
(48402, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4840200, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Just Summoned - Start Waypoint'),
(48402, 0, 3, 0, 40, 0, 100, 0, 1, 4840200, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 1 Reached - Say Line 1'),
(48402, 0, 4, 0, 40, 0, 100, 0, 2, 4840200, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 2 Reached - Say Line 2'),
(48402, 0, 5, 0, 40, 0, 100, 0, 3, 4840200, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 3 Reached - Say Line 3'),
(48402, 0, 6, 0, 40, 0, 100, 0, 4, 4840200, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 4 Reached - Say Line 4'),
(48402, 0, 7, 0, 40, 0, 100, 0, 5, 4840200, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 5 Reached - Say Line 5'),
(48402, 0, 8, 0, 40, 0, 100, 0, 6, 4840200, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 6 Reached - Say Line 6'),
(48402, 0, 9, 0, 40, 0, 100, 0, 7, 4840200, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 7 Reached - Say Line 7'),
(48402, 0, 10, 0, 40, 0, 100, 0, 8, 4840200, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Waypoint 8 Reached - Say Line 8'),
(48402, 0, 11, 12, 58, 0, 100, 0, 9, 4840200, 0, 0, 0, 11, 93694, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Path Finished - Cast \'Kill Credit\''),
(48402, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Path Finished - Say Line 9'),
(48402, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 6000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sullah - On Path Finished - Despawn'),
(51217, 0, 0, 0, 9, 0, 100, 0, 0, 8, 12000, 12500, 0, 11, 86695, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cavorting Pygmy - Within 0-8 Range - Cast \'Whirlwind\''),
(51217, 0, 1, 0, 0, 0, 100, 0, 5000, 5000, 14500, 16900, 0, 11, 86699, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cavorting Pygmy - In Combat - Cast \'Shockwave\''),
(51217, 0, 2, 0, 2, 0, 100, 1, 0, 20, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Cavorting Pygmy - Between 0-20% Health - Say Line 0 (No Repeat)'),
(51217, 0, 3, 4, 8, 0, 100, 0, 93753, 0, 0, 0, 0, 33, 51188, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Cavorting Pygmy - On Spellhit \'Reinforced Cage\' - Kill Credit \'Captured Pygmy\''),
(51217, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Cavorting Pygmy - On Spellhit \'Reinforced Cage\' - Despawn'),
(51193, 0, 0, 0, 2, 0, 100, 1, 0, 35, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Wild Camel - Between 0-35% Health - Say Line 0 (No Repeat)'),
(51193, 0, 1, 2, 8, 0, 100, 0, 94428, 0, 0, 0, 0, 33, 51199, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wild Camel - On Spellhit \'Sullah\'s Harness\' - Kill Credit \'Wild Camel\''),
(51193, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 94432, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wild Camel - On Spellhit \'Sullah\'s Harness\' - Cast \'Force Cast Captured Wild Camel\''),
(51193, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wild Camel - On Spellhit \'Sullah\'s Harness\' - Despawn');

DELETE FROM `creature_text` WHERE `CreatureID` IN (48402, 51193, 51217);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48402, 0, 0, 'Come, friend.$b$bWalk with me a while. There is something I want to show you.', 12, 0, 100, 0, 0, 0, 48655, 0, 'Sullah - Two Tents'),
(48402, 1, 0, 'Uldum is full of treasures, my friend.', 12, 0, 100, 0, 0, 0, 48614, 0, 'Sullah - Two Tents'),
(48402, 2, 0, 'Some are easy for even simple men to discern, while others require wisdom to see.', 12, 0, 100, 0, 0, 0, 48615, 0, 'Sullah - Two Tents'),
(48402, 3, 0, 'I can see that Uldum will one day transform from a dangerous wilderness to a tourist magnet!', 12, 0, 100, 0, 0, 0, 48617, 0, 'Sullah - Two Tents'),
(48402, 4, 0, 'People will come from all over Azeroth to marvel at her wonders.', 12, 0, 100, 0, 0, 0, 48619, 0, 'Sullah - Two Tents'),
(48402, 5, 0, 'The sights, the sounds, the smells...', 12, 0, 100, 0, 0, 0, 48648, 0, 'Sullah - Two Tents'),
(48402, 6, 0, 'I plan on creating a wonder of my own for them to behold...', 12, 0, 100, 0, 0, 0, 48621, 0, 'Sullah - Two Tents'),
(48402, 7, 0, 'And I invite you to take part in its creation.', 12, 0, 100, 0, 0, 0, 48649, 0, 'Sullah - Two Tents'),
(48402, 8, 0, 'Together, we will make history!', 12, 0, 100, 0, 0, 0, 48650, 0, 'Sullah - Two Tents'),
(48402, 9, 0, 'Soon, our sideshow will be the talk of Azeroth!', 12, 0, 100, 0, 0, 0, 48651, 0, 'Sullah - Two Tents'),
(51217, 0, 0, 'Cage the pygmy!', 42, 0, 100, 0, 0, 0, 49489, 0, 'Cavorting Pygmy - Unlimited Potential'),
(51193, 0, 0, '%s weakens! Capture it with your harness!', 42, 0, 100, 0, 0, 0, 50643, 0, 'Wild Camel - Camel Tow');

DELETE FROM `waypoints` WHERE `entry`=4840200;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4840200, 1, -8430, 765, 147.7, 'Sullah'),
(4840200, 2, -8500, 740, 147.9, 'Sullah'),
(4840200, 3, -8575, 720, 150.4, 'Sullah'),
(4840200, 4, -8650, 700, 154.8, 'Sullah'),
(4840200, 5, -8725, 670, 151.5, 'Sullah'),
(4840200, 6, -8780, 650, 153.4, 'Sullah'),
(4840200, 7, -8820, 632, 153.4, 'Sullah'),
(4840200, 8, -8865, 620, 150.5, 'Sullah'),
(4840200, 9, -8925, 608, 151, 'Sullah');
