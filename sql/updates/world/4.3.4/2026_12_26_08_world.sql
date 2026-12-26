-- 5481 / 5482 (Wildhammer Tour of Duty / Dragonmaw Tour of Duty)
-- 5482: Dillan MacHurley (46378) stands unseen behind the wall of the ruins of Thundermar (aura 49414, immune) and had no script that brings him out.
-- He and his three Warbrands jump out now when a hostile player comes near. His lines and the warning of the Marauder are the original broadcast texts
-- Estimates: distance of 40 yards, repeat time of 2 minutes, end point of his run
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=46378;
-- Karkrog (46756) and Dillan are often half dead because of the fights of the soldiers around them, players keep the credit then
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|0x00200000 WHERE `entry` IN (46378, 46756);
DELETE FROM `creature_text` WHERE `CreatureID`=46378;
DELETE FROM `creature_text` WHERE `CreatureID`=46310 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(46378, 0, 0, 'Over the wall, HUP!', 14, 7, 100, 0, 0, 0, 46547, 0, 'Dillan MacHurley - Attack'),
(46378, 1, 0, 'For glory! For honor! FOR THUNDERMAR!', 14, 7, 100, 0, 0, 0, 46548, 0, 'Dillan MacHurley - Aggro'),
(46310, 3, 0, '$C! Look sharp. I smell the stench of Wildhammer nearby...', 12, 1, 100, 0, 0, 0, 46557, 0, 'Dragonmaw Marauder - Warning');
DELETE FROM `smart_scripts` WHERE (`entryorguid`=46378 AND `source_type`=0) OR (`entryorguid`=4637800 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46378, 0, 0, 0, 10, 0, 100, 0, 0, 40, 120000, 120000, 1, 80, 4637800, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Hostile Player in Line of Sight - Start Attack'),
(46378, 0, 1, 2, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - On Aggro - Say Line 1'),
(46378, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 39, 30, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - On Aggro - Call For Help'),
(46378, 0, 3, 4, 21, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - On Home Reached - Set Immunity Flags'),
(46378, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 75, 49414, 0, 0, 0, 0, 0, 9, 46320, 0, 10, 0, 0, 0, 0, 'Dillan MacHurley - On Home Reached - Hide the Warbrands'),
(4637800, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 1, 0, 0, 0, 10, 381070, 46310, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Marauder Says Line 3'),
(4637800, 9, 1, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Say Line 0'),
(4637800, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 49414, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Remove Invisibility'),
(4637800, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 49414, 0, 0, 0, 0, 0, 9, 46320, 0, 10, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Remove Invisibility of the Warbrands'),
(4637800, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Remove Immunity Flags'),
(4637800, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Set Run'),
(4637800, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -3460, -4893, 85.92, 2.2, 'Dillan MacHurley - Attack - Run Over the Wall'),
(4637800, 9, 7, 0, 0, 0, 100, 0, 60000, 60000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dillan MacHurley - Attack - Go Back');

-- 5861 The Fiery Lords of Sethria's Roost: the four Fiery Lords were never spawned
-- Positions are the map coordinates that players reported (Wowhead, Warcraft Wiki), heights from the terrain. Only one of three places per lord is used at a time
-- Estimates: respawn of 4 hours ("very long" in the sources), wander distance. Their spells are not known, they fight with melee attacks
DELETE FROM `creature` WHERE `guid` BETWEEN 465000 AND 465011;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(465000, 53271, 1, 616, 5087, 1, 169, 3743.97, -2245.37, 1131.7, 1, 14400, 8, 1),
(465001, 53271, 1, 616, 5087, 1, 169, 3959.15, -2219.9, 1131.2, 3, 14400, 8, 1),
(465002, 53271, 1, 616, 5087, 1, 169, 3687.35, -2219.9, 1005.6, 5, 14400, 8, 1),
(465003, 53264, 1, 616, 5087, 1, 169, 3438.2, -2432.19, 968.8, 1, 14400, 8, 1),
(465004, 53264, 1, 616, 5087, 1, 169, 3489.16, -2262.36, 974.5, 3, 14400, 8, 1),
(465005, 53264, 1, 616, 5087, 1, 169, 3551.45, -2296.32, 985.5, 5, 14400, 8, 1),
(465006, 53265, 1, 616, 5087, 1, 169, 3908.18, -2228.39, 1123, 1, 14400, 8, 1),
(465007, 53265, 1, 616, 5087, 1, 169, 4027.1, -2194.42, 1132, 3, 14400, 8, 1),
(465008, 53265, 1, 616, 5087, 1, 169, 3976.13, -2219.9, 1132.1, 5, 14400, 8, 1),
(465009, 53267, 1, 616, 5087, 1, 169, 3806.26, -2253.87, 1207.2, 1, 14400, 8, 1),
(465010, 53267, 1, 616, 5087, 1, 169, 3970.47, -2194.42, 1134.1, 3, 14400, 8, 1),
(465011, 53267, 1, 616, 5087, 1, 169, 3913.85, -2194.42, 1124.3, 5, 14400, 8, 1);
DELETE FROM `pool_template` WHERE `entry` BETWEEN 465000 AND 465003;
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(465000, 1, 'Sethria\'s Roost - Fah Jarakk (53271)'),
(465001, 1, 'Sethria\'s Roost - Searris (53264)'),
(465002, 1, 'Sethria\'s Roost - Kelbnar (53265)'),
(465003, 1, 'Sethria\'s Roost - Andrazor (53267)');
DELETE FROM `pool_members` WHERE `type`=0 AND `poolSpawnId` BETWEEN 465000 AND 465003;
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`) VALUES
(0, 465000, 465000, 0, 'Fah Jarakk - Place 1'),
(0, 465001, 465000, 0, 'Fah Jarakk - Place 2'),
(0, 465002, 465000, 0, 'Fah Jarakk - Place 3'),
(0, 465003, 465001, 0, 'Searris - Place 1'),
(0, 465004, 465001, 0, 'Searris - Place 2'),
(0, 465005, 465001, 0, 'Searris - Place 3'),
(0, 465006, 465002, 0, 'Kelbnar - Place 1'),
(0, 465007, 465002, 0, 'Kelbnar - Place 2'),
(0, 465008, 465002, 0, 'Kelbnar - Place 3'),
(0, 465009, 465003, 0, 'Andrazor - Place 1'),
(0, 465010, 465003, 0, 'Andrazor - Place 2'),
(0, 465011, 465003, 0, 'Andrazor - Place 3');

-- 5868 / 5869 / 5871 / 5873: the Firelands invasion of patch 4.2. Everything was spawned (phases 425, 426, 431, 432, 433), but no area ever showed these phases
-- Order of the phases from the actors in them and the quest line 29389 - 29145 - 29195 - 29196 - 29197 - 29198 - 29199 - 29200 - 29201:
-- 426 ritual, 433 portal is open, 431 Hyjal burns, 432 defense of the sanctuary, 425 daily quests
-- Phase 194 stays, because the quest line of Mount Hyjal after Aessina's Miracle has most of its NPCs only there
DELETE FROM `phase_area` WHERE `PhaseId` IN (425, 426, 431, 432, 433) AND `AreaId` IN (4861, 4989, 5018, 5019, 5781);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4861, 425, 'Mount Hyjal - The Regrowth - Phase 425: daily quests of the Firelands invasion'),
(5018, 425, 'Mount Hyjal - Ashen Lake - Phase 425: daily quests of the Firelands invasion'),
(5019, 425, 'Mount Hyjal - Sanctuary of Malorne - Phase 425: daily quests of the Firelands invasion'),
(5781, 425, 'Mount Hyjal - Nordune Ridge - Phase 425: daily quests of the Firelands invasion'),
(4989, 426, 'Mount Hyjal - Grove of Aessina - Phase 426: before the portal is opened'),
(5018, 426, 'Mount Hyjal - Ashen Lake - Phase 426: before the portal is opened'),
(5019, 426, 'Mount Hyjal - Sanctuary of Malorne - Phase 426: before the portal is opened'),
(5781, 426, 'Mount Hyjal - Nordune Ridge - Phase 426: before the portal is opened'),
(4861, 431, 'Mount Hyjal - The Regrowth - Phase 431: while Hyjal burns again'),
(5018, 431, 'Mount Hyjal - Ashen Lake - Phase 431: while Hyjal burns again'),
(5019, 431, 'Mount Hyjal - Sanctuary of Malorne - Phase 431: while Hyjal burns again'),
(5781, 431, 'Mount Hyjal - Nordune Ridge - Phase 431: while Hyjal burns again'),
(5019, 432, 'Mount Hyjal - Sanctuary of Malorne - Phase 432: defense of the sanctuary'),
(5781, 433, 'Mount Hyjal - Nordune Ridge - Phase 433: after the portal was opened');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (425, 426, 431, 432, 433) AND `SourceEntry` IN (4861, 4989, 5018, 5019, 5781) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 426, 4989, 0, 0, 27, 0, 85, 3, 0, 0, 0, 0, '', 'Phase 426 in area 4989 if the player is level 85'),
(26, 426, 4989, 0, 0, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 4989 if quest 29195 is not complete or rewarded'),
(26, 426, 5018, 0, 0, 47, 0, 29387, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5018 if quest 29387 is taken, complete or rewarded'),
(26, 426, 5018, 0, 0, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5018 if quest 29195 is not complete or rewarded'),
(26, 426, 5018, 0, 1, 47, 0, 29388, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5018 if quest 29388 is taken, complete or rewarded'),
(26, 426, 5018, 0, 1, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5018 if quest 29195 is not complete or rewarded'),
(26, 426, 5018, 0, 2, 47, 0, 29389, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5018 if quest 29389 is taken, complete or rewarded'),
(26, 426, 5018, 0, 2, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5018 if quest 29195 is not complete or rewarded'),
(26, 426, 5018, 0, 3, 47, 0, 29145, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5018 if quest 29145 is taken, complete or rewarded'),
(26, 426, 5018, 0, 3, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5018 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 0, 47, 0, 29387, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29387 is taken, complete or rewarded'),
(26, 426, 5019, 0, 0, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 1, 47, 0, 29388, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29388 is taken, complete or rewarded'),
(26, 426, 5019, 0, 1, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 2, 47, 0, 29389, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29389 is taken, complete or rewarded'),
(26, 426, 5019, 0, 2, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 3, 47, 0, 29145, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29145 is taken, complete or rewarded'),
(26, 426, 5019, 0, 3, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 4, 47, 0, 29279, 10, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29279 is taken or complete'),
(26, 426, 5019, 0, 4, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5019, 0, 5, 47, 0, 29203, 10, 0, 0, 0, 0, '', 'Phase 426 in area 5019 if quest 29203 is taken or complete'),
(26, 426, 5019, 0, 5, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5019 if quest 29195 is not complete or rewarded'),
(26, 426, 5781, 0, 0, 47, 0, 29387, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5781 if quest 29387 is taken, complete or rewarded'),
(26, 426, 5781, 0, 0, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5781 if quest 29195 is not complete or rewarded'),
(26, 426, 5781, 0, 1, 47, 0, 29388, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5781 if quest 29388 is taken, complete or rewarded'),
(26, 426, 5781, 0, 1, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5781 if quest 29195 is not complete or rewarded'),
(26, 426, 5781, 0, 2, 47, 0, 29389, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5781 if quest 29389 is taken, complete or rewarded'),
(26, 426, 5781, 0, 2, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5781 if quest 29195 is not complete or rewarded'),
(26, 426, 5781, 0, 3, 47, 0, 29145, 74, 0, 0, 0, 0, '', 'Phase 426 in area 5781 if quest 29145 is taken, complete or rewarded'),
(26, 426, 5781, 0, 3, 47, 0, 29195, 66, 0, 1, 0, 0, '', 'Phase 426 in area 5781 if quest 29195 is not complete or rewarded'),
(26, 433, 5781, 0, 0, 47, 0, 29195, 2, 0, 0, 0, 0, '', 'Phase 433 in area 5781 if quest 29195 is complete'),
(26, 431, 4861, 0, 0, 47, 0, 29195, 66, 0, 0, 0, 0, '', 'Phase 431 in area 4861 if quest 29195 is complete or rewarded'),
(26, 431, 4861, 0, 0, 47, 0, 29198, 64, 0, 1, 0, 0, '', 'Phase 431 in area 4861 if quest 29198 is not rewarded'),
(26, 431, 5018, 0, 0, 47, 0, 29195, 66, 0, 0, 0, 0, '', 'Phase 431 in area 5018 if quest 29195 is complete or rewarded'),
(26, 431, 5018, 0, 0, 47, 0, 29198, 64, 0, 1, 0, 0, '', 'Phase 431 in area 5018 if quest 29198 is not rewarded'),
(26, 431, 5781, 0, 0, 47, 0, 29195, 64, 0, 0, 0, 0, '', 'Phase 431 in area 5781 if quest 29195 is rewarded'),
(26, 431, 5781, 0, 0, 47, 0, 29198, 64, 0, 1, 0, 0, '', 'Phase 431 in area 5781 if quest 29198 is not rewarded'),
(26, 431, 5019, 0, 0, 47, 0, 29195, 66, 0, 0, 0, 0, '', 'Phase 431 in area 5019 if quest 29195 is complete or rewarded'),
(26, 431, 5019, 0, 0, 47, 0, 29197, 66, 0, 1, 0, 0, '', 'Phase 431 in area 5019 if quest 29197 is not complete or rewarded'),
(26, 432, 5019, 0, 0, 47, 0, 29197, 66, 0, 0, 0, 0, '', 'Phase 432 in area 5019 if quest 29197 is complete or rewarded'),
(26, 432, 5019, 0, 0, 47, 0, 29198, 64, 0, 1, 0, 0, '', 'Phase 432 in area 5019 if quest 29198 is not rewarded'),
(26, 425, 4861, 0, 0, 47, 0, 29198, 64, 0, 0, 0, 0, '', 'Phase 425 in area 4861 if quest 29198 is rewarded'),
(26, 425, 5018, 0, 0, 47, 0, 29198, 64, 0, 0, 0, 0, '', 'Phase 425 in area 5018 if quest 29198 is rewarded'),
(26, 425, 5019, 0, 0, 47, 0, 29198, 64, 0, 0, 0, 0, '', 'Phase 425 in area 5019 if quest 29198 is rewarded'),
(26, 425, 5781, 0, 0, 47, 0, 29198, 64, 0, 0, 0, 0, '', 'Phase 425 in area 5781 if quest 29198 is rewarded');

-- The credits of the introduction quests were given by nothing
-- 29195, 29198, 29200 and 29201: scenes with a timer (90, 120, 3 and 3 seconds, estimates), players who stay close get the credit
UPDATE `creature_template` SET `ScriptName`='npc_a_ritual_of_flame_event' WHERE `entry`=52967;
UPDATE `creature` SET `ScriptName`='npc_the_sanctuary_must_not_fall_event' WHERE `guid`=387715 AND `id`=52845;
UPDATE `creature_template` SET `ScriptName`='npc_leyara_firelands_invasion' WHERE `entry`=53014;
UPDATE `creature_template` SET `ScriptName`='npc_molten_front_foothold_credit', `flags_extra`=`flags_extra`|128 WHERE `entry`=53370;
UPDATE `quest_template_addon` SET `PrevQuestID`=29200 WHERE `ID`=29201;
DELETE FROM `creature` WHERE `guid` BETWEEN 465020 AND 465063;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(465020, 52425, 1, 616, 5018, 1, 425, 4628, -1984, 1193.6, 0.6, 120, 0, 0),
(465021, 52175, 1, 616, 4861, 1, 425, 4924, -1489, 1328.7, 3.6, 300, 0, 0),
(465030, 52177, 1, 616, 5018, 1, 425, 4517, -1950, 1214, 0.2, 60, 0, 0),
(465031, 52177, 1, 616, 5018, 1, 425, 4514, -1958, 1207.1, 0.2, 60, 0, 0),
(465032, 52177, 1, 616, 5018, 1, 425, 4512, -1968, 1209.5, 0.2, 60, 0, 0),
(465033, 52177, 1, 616, 5018, 1, 425, 4513, -1977, 1206.9, 0.2, 60, 0, 0),
(465034, 52177, 1, 616, 5018, 1, 425, 4514, -1986, 1204.2, 0.2, 60, 0, 0),
(465035, 52177, 1, 616, 5018, 1, 425, 4519, -1994, 1207.7, 0.2, 60, 0, 0),
(465040, 53014, 1, 616, 5015, 1, 169, 5238, -1212, 1363, 3.1, 300, 0, 0),
(465041, 53370, 861, 5733, 5738, 1, 169, 1032.01, 317.815, 41.1, 1.86, 300, 0, 0),
(465050, 46910, 1, 616, 5016, 1, 194, 5263, -1480, 1363.3, 2.1, 120, 0, 0),
(465051, 46910, 1, 616, 5016, 1, 194, 5288, -1518, 1369.2, 4.3, 120, 0, 0),
(465052, 46910, 1, 616, 5016, 1, 194, 5240, -1452, 1360.3, 0.9, 120, 0, 0),
(465060, 53055, 861, 5733, 5749, 1, 169, 1546.9, 334.335, 62.1162, 3.15905, 120, 0, 0),
(465061, 53759, 861, 5733, 5749, 1, 169, 1546.9, 334.335, 62.1162, 3.15905, 120, 0, 0),
(465062, 53834, 861, 5733, 5749, 1, 169, 1546.9, 334.335, 62.1162, 3.15905, 120, 0, 0),
(465063, 53864, 861, 5733, 5749, 1, 169, 1546.9, 334.335, 62.1162, 3.15905, 120, 0, 0);
-- 29197: elementals that die near Elderlimb, Thisalee Crow or Tholo Whitehoof count for the quest
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (52219, 52557, 52791, 52794);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (52219, 52557, 52791, 52794) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(52219, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52906, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Flame Terror - On Death near Elderlimb - Quest Credit \'Caught Unawares\''),
(52219, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52907, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Flame Terror - On Death near Thisalee Crow - Quest Credit \'Caught Unawares\''),
(52219, 0, 2, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52903, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Flame Terror - On Death near Tholo Whitehoof - Quest Credit \'Caught Unawares\''),
(52557, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52906, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Raging Invader - On Death near Elderlimb - Quest Credit \'Caught Unawares\''),
(52557, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52907, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Raging Invader - On Death near Thisalee Crow - Quest Credit \'Caught Unawares\''),
(52557, 0, 2, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52903, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Raging Invader - On Death near Tholo Whitehoof - Quest Credit \'Caught Unawares\''),
(52791, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52906, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Charred Flamewaker - On Death near Elderlimb - Quest Credit \'Caught Unawares\''),
(52791, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52907, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Charred Flamewaker - On Death near Thisalee Crow - Quest Credit \'Caught Unawares\''),
(52791, 0, 2, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52903, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Charred Flamewaker - On Death near Tholo Whitehoof - Quest Credit \'Caught Unawares\''),
(52794, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52906, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Brimstone Destroyer - On Death near Elderlimb - Quest Credit \'Caught Unawares\''),
(52794, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52907, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Brimstone Destroyer - On Death near Thisalee Crow - Quest Credit \'Caught Unawares\''),
(52794, 0, 2, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 33, 52903, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Brimstone Destroyer - On Death near Tholo Whitehoof - Quest Credit \'Caught Unawares\'');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (52219, 52557, 52791, 52794) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 52219, 0, 0, 29, 1, 52906, 100, 0, 0, 0, 0, '', 'Flame Terror - Credit only near Elderlimb'),
(22, 2, 52219, 0, 0, 29, 1, 52907, 180, 0, 0, 0, 0, '', 'Flame Terror - Credit only near Thisalee Crow'),
(22, 3, 52219, 0, 0, 29, 1, 52903, 100, 0, 0, 0, 0, '', 'Flame Terror - Credit only near Tholo Whitehoof'),
(22, 1, 52557, 0, 0, 29, 1, 52906, 100, 0, 0, 0, 0, '', 'Raging Invader - Credit only near Elderlimb'),
(22, 2, 52557, 0, 0, 29, 1, 52907, 180, 0, 0, 0, 0, '', 'Raging Invader - Credit only near Thisalee Crow'),
(22, 3, 52557, 0, 0, 29, 1, 52903, 100, 0, 0, 0, 0, '', 'Raging Invader - Credit only near Tholo Whitehoof'),
(22, 1, 52791, 0, 0, 29, 1, 52906, 100, 0, 0, 0, 0, '', 'Charred Flamewaker - Credit only near Elderlimb'),
(22, 2, 52791, 0, 0, 29, 1, 52907, 180, 0, 0, 0, 0, '', 'Charred Flamewaker - Credit only near Thisalee Crow'),
(22, 3, 52791, 0, 0, 29, 1, 52903, 100, 0, 0, 0, 0, '', 'Charred Flamewaker - Credit only near Tholo Whitehoof'),
(22, 1, 52794, 0, 0, 29, 1, 52906, 100, 0, 0, 0, 0, '', 'Brimstone Destroyer - Credit only near Elderlimb'),
(22, 2, 52794, 0, 0, 29, 1, 52907, 180, 0, 0, 0, 0, '', 'Brimstone Destroyer - Credit only near Thisalee Crow'),
(22, 3, 52794, 0, 0, 29, 1, 52903, 100, 0, 0, 0, 0, '', 'Brimstone Destroyer - Credit only near Tholo Whitehoof');

-- The portal on Nordune Ridge leads to the Molten Front, it was only there in phase 426
-- Spell focus objects 1719 (eastern fire portal) and 1721 (western fire portal): the items that summon the elite invaders need them
DELETE FROM `gameobject_template` WHERE `entry` IN (300210, 300211);
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES
(300210, 8, 0, 'TEMP Eastern Fire Portal', '', '', '', 1, 1719, 40, '', '', 0),
(300211, 8, 0, 'TEMP Western Fire Portal', '', '', '', 1, 1721, 40, '', '', 0);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 265000 AND 265004;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(265000, 300210, 1, 616, 4861, 1, 425, 4616.3, -2711.52, 1144.88, 0, 0, 0, 0.000000, 1.000000, 300, 255, 1),
(265001, 300211, 1, 616, 4861, 1, 425, 4924, -1489, 1328.6, 0, 0, 0, 0.000000, 1.000000, 300, 255, 1),
(265002, 208901, 1, 616, 4861, 1, 425, 4924, -1489, 1328.6, 3.6, 0, 0, 0.973848, -0.227202, 300, 255, 1),
(265003, 208900, 1, 616, 5781, 1, 425, 4600.98, -2096.32, 1235.8, 3.30741, 0.105928, -0.0311155, -0.990806, 0.0781997, 300, 255, 1),
(265004, 208381, 1, 616, 4861, 1, 425, 4608, -2700, 1141.6, 0, 0, 0, 0.000000, 1.000000, 300, 255, 1);

-- 5869 Infernal Ambassadors: the elites are summoned with the quest items (97498, 97012, 97324, 97517) or by Tooga
-- They remember the players that were hit by their special attack, the criteria ask them (script achievement_firelands_elite_unharmed)
UPDATE `creature_template` SET `ScriptName`='npc_lylagar' WHERE `entry`=52766;
UPDATE `creature_template` SET `ScriptName`='npc_millagazor' WHERE `entry`=52649;
UPDATE `creature_template` SET `ScriptName`='npc_pyrachnis' WHERE `entry`=52749;
UPDATE `creature_template` SET `ScriptName`='npc_nemesis' WHERE `entry`=52383;
UPDATE `creature_template` SET `ScriptName`='npc_galenges' WHERE `entry`=52399;
UPDATE `creature_template` SET `ScriptName`='npc_tooga_firelands_invasion' WHERE `entry`=52425;
-- The option that starts the fight against Nemesis had no option type and no npc flag, so it was never shown
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12762 AND `OptionID`=0;
DELETE FROM `creature_text` WHERE `CreatureID` IN (52383, 52399, 52649, 52749, 52766);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(52383, 0, 0, '%s is about to erupt! Get under Tooga\'s shell!', 41, 0, 100, 0, 0, 0, 41520, 0, 'Nemesis - Molten Fury'),
(52399, 0, 0, 'Ahh! What is the meaning of this!?', 14, 0, 100, 0, 0, 0, 51236, 0, 'Galenges - Summoned'),
(52399, 1, 0, 'Galenges is weakened by Malorne\'s Antlers! Attack him now!', 41, 0, 100, 0, 0, 0, 51232, 0, 'Galenges - Weakened'),
(52399, 2, 0, 'A noble effort... but it will take more than one of your puny stags to take down Galenges, the UNBREAKABLE!', 14, 0, 100, 0, 0, 0, 51237, 0, 'Galenges - Recovered'),
(52399, 3, 0, 'You stand no chance against me!', 14, 0, 100, 0, 0, 0, 51239, 0, 'Galenges - Aggro'),
(52399, 3, 1, 'Which one dares to challenge Galenges? Stand forward, weakling!', 14, 0, 100, 0, 0, 0, 51240, 0, 'Galenges - Aggro'),
(52649, 0, 0, 'Who summons Millagazor?', 14, 0, 100, 0, 0, 0, 51352, 0, 'Millagazor - Summoned'),
(52649, 1, 0, 'Shower of Flame incoming! Don\'t stop moving!', 42, 0, 100, 0, 0, 0, 51629, 0, 'Millagazor - Shower of Flame'),
(52649, 2, 0, 'You pests are not worth my time!', 14, 0, 100, 0, 0, 0, 51351, 0, 'Millagazor - Escape'),
(52649, 3, 0, 'Millagazor begins to escape!', 41, 0, 100, 0, 0, 0, 51350, 0, 'Millagazor - Escape Emote'),
(52749, 0, 0, 'Use the Emerald of Aessina to cleanse yourself of Pyrachnis\' poison!', 41, 0, 100, 0, 0, 0, 51457, 0, 'Pyrachnis - Aggro'),
(52766, 0, 0, 'Lylagar is offended by your inferior howl.', 41, 0, 100, 0, 0, 0, 51455, 0, 'Lylagar - Summoned');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_firelands_elite_special_attack', 'spell_firelands_elite_special_ground', 'spell_firelands_summon_elite', 'spell_hyjal_climbing_tree_up', 'spell_hyjal_climbing_tree_down', 'spell_hyjal_treetop_climb_down', 'spell_hyjal_throw_bear', 'spell_flamewaker_flame_wave', 'spell_flamewaker_flame_wave_damage', 'spell_flamewaker_fierce_barrage');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(80550, 'spell_firelands_elite_special_attack'),
(96412, 'spell_firelands_elite_special_attack'),
(96917, 'spell_firelands_elite_special_attack'),
(97246, 'spell_firelands_elite_special_attack'),
(99996, 'spell_firelands_elite_special_attack'),
(100222, 'spell_firelands_elite_special_attack'),
(100262, 'spell_firelands_elite_special_attack'),
(100975, 'spell_firelands_elite_special_attack'),
(74868, 'spell_firelands_elite_special_attack'),
(98107, 'spell_firelands_elite_special_ground'),
(98111, 'spell_firelands_elite_special_ground'),
(100222, 'spell_firelands_elite_special_ground'),
(97012, 'spell_firelands_summon_elite'),
(97324, 'spell_firelands_summon_elite'),
(97498, 'spell_firelands_summon_elite'),
(97517, 'spell_firelands_summon_elite'),
(74922, 'spell_hyjal_climbing_tree_up'),
(74974, 'spell_hyjal_climbing_tree_down'),
(75070, 'spell_hyjal_treetop_climb_down'),
(75139, 'spell_hyjal_throw_bear'),
(97395, 'spell_hyjal_throw_bear'),
(98205, 'spell_flamewaker_flame_wave'),
(98185, 'spell_flamewaker_flame_wave_damage'),
(98369, 'spell_flamewaker_fierce_barrage');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (75139, 96919, 97324, 97395, 97617, 98185, 98205, 100237);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 75139, 0, 0, 31, 0, 3, 40242, 0, 0, 0, 0, '', 'Throw Bear hits the Soft Target or a Core Hound'),
(13, 1, 75139, 0, 1, 31, 0, 3, 46910, 0, 0, 0, 0, '', 'Throw Bear hits the Soft Target or a Core Hound'),
(13, 1, 97395, 0, 0, 31, 0, 3, 40242, 0, 0, 0, 0, '', 'Throw Bear hits a Soft Target or a Core Hound'),
(13, 1, 97395, 0, 1, 31, 0, 3, 52687, 0, 0, 0, 0, '', 'Throw Bear hits a Soft Target or a Core Hound'),
(13, 1, 97395, 0, 2, 31, 0, 3, 46910, 0, 0, 0, 0, '', 'Throw Bear hits a Soft Target or a Core Hound'),
(13, 3, 96919, 0, 0, 32, 0, 16, 0, 0, 0, 0, 0, '', 'Tooga\'s Shell protects players'),
(13, 1, 97324, 0, 0, 31, 0, 3, 52175, 0, 0, 0, 0, '', 'Quill of the Bird-Queen needs the western fire portal'),
(13, 1, 97617, 0, 0, 31, 0, 3, 52175, 0, 0, 0, 0, '', 'Emerald of Aessina needs the western fire portal'),
(13, 3, 98185, 0, 0, 31, 0, 3, 53093, 0, 0, 0, 0, '', 'Flame Wave rolls back over Flamewaker Shamans'),
(13, 1, 98205, 0, 0, 31, 0, 3, 53093, 0, 0, 0, 0, '', 'Flame Wave rolls back to a Flamewaker Shaman'),
(13, 2, 98205, 0, 0, 32, 0, 16, 0, 0, 0, 0, 0, '', 'Flame Wave burns players'),
(13, 1, 100237, 0, 0, 32, 0, 16, 0, 0, 0, 0, 0, '', 'Creeping Inferno marks players');

-- 5868 And the Meek Shall Inherit Kalimdor
-- Squirrels throw their acorns at invaders within 15 yards, Children of Tortolla are punted with a click in the direction the player looks at (simplified, the original used an aimed vehicle)
-- Bears: the climbing, the rescue and the throw of quests 25462 and 29161 had no scripts. Core Hounds asleep in the Whistling Grove are the target of the criterion (positions are estimates)
UPDATE `creature_template` SET `ScriptName`='npc_angry_little_squirrel' WHERE `entry`=52195;
UPDATE `creature_template` SET `ScriptName`='npc_child_of_tortolla_punt', `npcflag`=`npcflag`|1 WHERE `entry`=52177;
UPDATE `creature_template` SET `AIName`='SmartAI', `npcflag`=`npcflag`|16777216 WHERE `entry`=40240;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40240 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(40240, 0, 0, 0, 73, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hyjal Bear Cub - On Spellclick - Despawn');
DELETE FROM `creature_addon` WHERE `guid` IN (465050, 465051, 465052);
INSERT INTO `creature_addon` (`guid`, `StandState`, `SheathState`) VALUES
(465050, 3, 1),
(465051, 3, 1),
(465052, 3, 1);

-- 5871 Master of the Molten Flow: the Flamewakers had no AI. The rope into the Furnace did nothing
UPDATE `creature_template` SET `ScriptName`='npc_flamewaker_shaman_molten_flow' WHERE `entry`=53093;
UPDATE `creature_template` SET `ScriptName`='npc_flamewaker_hunter_molten_flow' WHERE `entry`=53143;
UPDATE `creature_template` SET `ScriptName`='npc_flamewaker_sentinel_molten_flow' WHERE `entry`=53085;
UPDATE `gameobject_template` SET `ScriptName`='go_molten_front_rappelling_rope' WHERE `entry`=208570;

-- 5873 Ready for Raiding II: only one of the five Lieutenants of Flame was spawned, and four of them were immune to players (unit flags 768)
-- One of the five waits in Ragnaros' Reach, another one can come after his death
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~768, `ScriptName`='npc_lieutenant_of_flame' WHERE `entry` IN (53055, 53759, 53771, 53834, 53864);
DELETE FROM `pool_template` WHERE `entry`=465004;
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(465004, 1, 'Molten Front - Lieutenants of Flame');
DELETE FROM `pool_members` WHERE `type`=0 AND `poolSpawnId`=465004;
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`) VALUES
(0, 395619, 465004, 0, 'Ancient Smoldering Behemoth'),
(0, 465060, 465004, 0, 'Ancient Charscale'),
(0, 465061, 465004, 0, 'Cinderweb Queen'),
(0, 465062, 465004, 0, 'Devout Harbinger'),
(0, 465063, 465004, 0, 'Ancient Firelord');

-- Extra conditions of the criteria
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (17829, 17831, 17832, 17834, 17836, 17840, 17841, 17842, 17843, 17844) AND `type`=11;
INSERT INTO `achievement_criteria_data` (`criteria_id`, `type`, `value1`, `value2`, `ScriptName`) VALUES
(17829, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17831, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17832, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17834, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17836, 11, 0, 0, 'achievement_flamewaker_sentinel_carries_ally'),
(17840, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17841, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17842, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17843, 11, 0, 0, 'achievement_firelands_elite_unharmed'),
(17844, 11, 0, 0, 'achievement_firelands_elite_unharmed');
