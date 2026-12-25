-- Uldum: the coffer after Harrison Jones and the Temple of Uldum (28612 to 28633), Prince Nadun's three votes (27629 to 27631), Neferset Prison (27707),
-- Salhet (28198 to 28276) and Salhet's Gambit (28486)
-- The quest givers and enders, the flare positions, the coffer, the prisoner and the escorted captain were never spawned
-- Positions come from the quest points of interest, from a summon spell of the client and from a map pin, texts from broadcast_text
-- 28612 and 28622: without the camera scenes, the player goes to the Cradle of the Ancients alone
-- Estimates: orientations, flare positions, place and time of the guards in Neferset Prison, start distance and speed of the escort

-- 399831: Harrison Jones at the Temple of Uldum (28621, 28622), point of interest
-- 399832: Brann Bronzebeard at the Temple of Uldum (28612, 28621), point of interest
-- 399833: Signal Flare Position, north (28622), estimate on the marked line
-- 399834: Signal Flare Position, west (28622), estimate on the marked line
-- 399835: Signal Flare Position, south (28622), estimate on the marked line
-- 399836: Brann Bronzebeard in the Cradle of the Ancients (28622, 28633), position of spell 94575
-- 399837: Brann Bronzebeard after The Coffer of Promise (28633), same place
-- 399838: Prince Nadun outside of the palace (27629 to 27631), map pin 55.0, 34.0 of warcraft.wiki.gg
-- 399839: Salhet at the Ramkahen Legion Outpost (28198, 28210), point of interest
-- 399840: Salhet at Sunwatcher's Ridge (28210, 28276), point of interest
-- 399841: Salhet before Neferset City (28486), point of interest
-- 399842: Ramkahen Prisoner (27707), point of interest
-- gameobject 399816: Coffer of Promise (28633), point of interest
DELETE FROM `creature` WHERE `guid` BETWEEN 399831 AND 399842;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(399831, 49203, 1, 5034, 5669, 1, 0, -9295, 423, 242.939, 2.6, 120, 0, 0),
(399832, 49204, 1, 5034, 5669, 1, 0, -9305, 423, 242.944, 0.4, 120, 0, 0),
(399833, 49211, 1, 5034, 5669, 1, 0, -9253, 440, 243.171, 0, 120, 0, 0),
(399834, 49215, 1, 5034, 5669, 1, 0, -9310, 510, 243.164, 0, 120, 0, 0),
(399835, 49216, 1, 5034, 5669, 1, 0, -9353, 440, 245.224, 0, 120, 0, 0),
(399836, 49248, 1, 5034, 5596, 1, 0, -10808.7, -336.406, 4.8413, 4.2, 120, 0, 0),
(399837, 49351, 1, 5034, 5596, 1, 0, -10808.7, -336.406, 4.8413, 4.2, 120, 0, 0),
(399838, 47959, 1, 5034, 5466, 1, 0, -9432, -966, 111.011, 0.1, 120, 0, 0),
(399839, 46883, 1, 5034, 5500, 1, 0, -9984, -1248, 41.858, 0.7, 120, 0, 0),
(399840, 48022, 1, 5034, 5665, 1, 0, -10356, -830, 130.306, 5.4, 120, 0, 0),
(399841, 49345, 1, 5034, 5679, 1, 0, -10734, -837, 91.764, 1.5, 120, 0, 0),
(399842, 46425, 1, 5034, 5717, 1, 0, -11072, -1972, 9.707, 0.5, 120, 0, 0);
DELETE FROM `gameobject` WHERE `guid`=399816;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(399816, 207294, 1, 5034, 5596, 1, 169, -10805, -344, 5.348, 2.1, 0, 0, 0.867423, 0.497571, 30, 255, 1);

-- Visibility. Temple of Uldum: from 28612 taken until the flares of 28622 are placed. Cradle: first Brann until the discs are found, then the second one
-- Prince Nadun after Send Word to Phaoris (27628), Salhet at the outpost until Shaping Up (28210) is rewarded, on the ridge from Shaping Up until Salhet's Secret (28276)
DELETE FROM `creature_template_addon` WHERE `entry` IN (46883, 47959, 48022, 49203, 49204, 49211, 49215, 49216, 49248, 49351);
INSERT INTO `creature_template_addon` (`entry`, `auras`) VALUES
(46883, '82358'),
(47959, '82358'),
(48022, '85096'),
(49203, '82358'),
(49204, '82358'),
(49211, '82358'),
(49215, '82358'),
(49216, '82358'),
(49248, '82358'),
(49351, '85096');
DELETE FROM `spell_area` WHERE (`spell`=94567 AND `area` IN (5466, 5500, 5596, 5669)) OR (`spell`=94568 AND `area` IN (5596, 5665));
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(94567, 5669, 28612, 28622, 0, 0, 2, 3, 74, 9),
(94567, 5596, 28622, 28633, 0, 0, 2, 3, 66, 9),
(94568, 5596, 28633, 0, 0, 0, 2, 3, 66, 0),
(94567, 5466, 27628, 0, 0, 0, 2, 3, 64, 0),
(94567, 5500, 0, 28210, 0, 0, 2, 3, 64, 11),
(94568, 5665, 28210, 28276, 0, 0, 2, 3, 74, 11);
UPDATE `quest_template_addon` SET `PrevQuestID`=27628 WHERE `ID` IN (27629, 27630, 27631);

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46432, 46441, 49203, 49211, 49215, 49216, 49244);

-- Options with type 0 are never shown
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12121 AND `OptionID`=0;
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup`=12121) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (86544, 91877, 91878, 91957)) OR (`SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (46425, 49203, 49244) AND `SourceId`=0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12121, 0, 0, 0, 47, 0, 27707, 8, 0, 0, 'Ramkahen Prisoner - gossip option needs Neferset Prison'),
(13, 1, 86544, 0, 0, 31, 0, 4, 0, 0, 0, 'Ramkahen Prisoner Kill Credit - targets players'),
(13, 3, 91877, 0, 0, 31, 0, 3, 49244, 0, 0, 'Summon Ramkahen Ranger Captain - at the Ramkahen Ranger Captain'),
(13, 1, 91878, 0, 0, 31, 0, 3, 49242, 0, 0, 'Summon Ramkahen Rangers - targets Ramkahen Rangers'),
(13, 1, 91957, 0, 0, 31, 0, 3, 49211, 0, 0, 'Place Signal Flare - targets Signal Flare Position'),
(13, 1, 91957, 0, 1, 31, 0, 3, 49215, 0, 0, 'Place Signal Flare - targets Signal Flare Position'),
(13, 1, 91957, 0, 2, 31, 0, 3, 49216, 0, 0, 'Place Signal Flare - targets Signal Flare Position'),
(22, 1, 49203, 0, 0, 47, 0, 28612, 8, 0, 0, 'Harrison Jones - quest Harrison Jones and the Temple of Uldum taken'),
(22, 3, 46425, 0, 0, 47, 0, 27707, 8, 0, 0, 'Ramkahen Prisoner - quest Neferset Prison taken'),
(22, 1, 49244, 0, 0, 47, 0, 28486, 8, 0, 0, 'Ramkahen Ranger Captain - quest Salhet\'s Gambit taken'),
(22, 1, 49244, 0, 0, 29, 0, 49253, 250, 0, 1, 'Ramkahen Ranger Captain - no escort is under way');

DELETE FROM `smart_scripts` WHERE `entryorguid`=49203 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49211 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49215 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49216 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46425 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4642500 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4642501 AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46432 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46441 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49244 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49253 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(49203, 0, 0, 1, 10, 0, 100, 0, 1, 25, 5000, 5000, 1, 33, 49204, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Within 25 Range Out of Combat LoS - Kill Credit \'Brann Bronzebeard\''),
(49203, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Harrison Jones - Within 25 Range Out of Combat LoS - Say Line 0'),
(49211, 0, 0, 0, 8, 0, 100, 0, 91957, 0, 0, 0, 0, 85, 91774, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Signal Flare Position - On Spellhit \'Place Signal Flare\' - Invoker Casts \'Signal Flare 01 Kill Credit\''),
(49215, 0, 0, 0, 8, 0, 100, 0, 91957, 0, 0, 0, 0, 85, 91784, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Signal Flare Position - On Spellhit \'Place Signal Flare\' - Invoker Casts \'Signal Flare 02 Kill Credit\''),
(49216, 0, 0, 0, 8, 0, 100, 0, 91957, 0, 0, 0, 0, 85, 91794, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Signal Flare Position - On Spellhit \'Place Signal Flare\' - Invoker Casts \'Signal Flare 03 Kill Credit\''),
(46425, 0, 0, 0, 9, 0, 100, 0, 0, 8, 12000, 15000, 0, 11, 13730, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - Within 0-8 Range - Cast \'Demoralizing Shout\''),
(46425, 0, 1, 0, 0, 0, 100, 0, 5000, 5000, 12000, 15000, 0, 11, 74720, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - In Combat - Cast \'Pound\''),
(46425, 0, 2, 0, 10, 0, 100, 0, 1, 12, 60000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - Within 12 Range Out of Combat LoS - Say Line 0'),
(46425, 0, 3, 0, 62, 0, 100, 0, 12121, 0, 0, 0, 0, 80, 4642500, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Gossip Option 0 Selected - Run Script'),
(46425, 0, 4, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4642501, 2, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Data Set 1 1 - Run Script'),
(4642500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Close Gossip'),
(4642500, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Remove Npc Flag Gossip'),
(4642500, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Say Line 1'),
(4642500, 9, 3, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 12, 46432, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -11072, -1956, 4.5, 4.7, 'Ramkahen Prisoner - On Script - Summon \'Neferset Enforcer\''),
(4642500, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 46432, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -11085.9, -1964, 5.7, 5.8, 'Ramkahen Prisoner - On Script - Summon \'Neferset Enforcer\''),
(4642500, 9, 5, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 12, 46441, 4, 60000, 0, 0, 0, 8, 0, 0, 0, -11080, -1958.1, 6.3, 5.2, 'Ramkahen Prisoner - On Script - Summon \'Neferset Overlord\''),
(4642500, 9, 6, 0, 0, 0, 100, 0, 90000, 90000, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Add Npc Flag Gossip'),
(4642501, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Say Line 2'),
(4642501, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 11, 86544, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Cast \'Ramkahen Prisoner Kill Credit\''),
(4642501, 9, 2, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Say Line 3'),
(4642501, 9, 3, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Say Line 4'),
(4642501, 9, 4, 0, 0, 0, 100, 0, 20000, 20000, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Prisoner - On Script - Add Npc Flag Gossip'),
(46432, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Neferset Enforcer - On Just Summoned - Start Attacking'),
(46441, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 40, 0, 0, 0, 0, 0, 0, 'Neferset Overlord - On Just Summoned - Start Attacking'),
(46441, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 46425, 60, 0, 0, 0, 0, 0, 'Neferset Overlord - On Just Died - Set Data 1 1 on Ramkahen Prisoner'),
(49244, 0, 0, 1, 10, 0, 100, 0, 1, 8, 10000, 10000, 1, 134, 91877, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - Within 8 Range Out of Combat LoS - Invoker Casts \'Summon Ramkahen Ranger Captain\''),
(49244, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 91878, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - Within 8 Range Out of Combat LoS - Invoker Casts \'Summon Ramkahen Rangers\' (one per cast, the core ignores the number 4 of the spell)'),
(49244, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 91878, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - Within 8 Range Out of Combat LoS - Invoker Casts \'Summon Ramkahen Rangers\' (one per cast, the core ignores the number 4 of the spell)'),
(49244, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 91878, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - Within 8 Range Out of Combat LoS - Invoker Casts \'Summon Ramkahen Rangers\' (one per cast, the core ignores the number 4 of the spell)'),
(49244, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 91878, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - Within 8 Range Out of Combat LoS - Invoker Casts \'Summon Ramkahen Rangers\' (one per cast, the core ignores the number 4 of the spell)'),
(49253, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 85232, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - In Combat - Cast \'Shoot\''),
(49253, 0, 1, 2, 54, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - On Just Summoned - Set Active On'),
(49253, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 4925300, 0, 0, 0, 2, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - On Just Summoned - Start Waypoint'),
(49253, 0, 3, 4, 58, 0, 100, 0, 0, 4925300, 0, 0, 0, 33, 49250, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - On Path Finished - Kill Credit \'Ranger Captain Kill Credit\''),
(49253, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 15000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ramkahen Ranger Captain - On Path Finished - Despawn');

DELETE FROM `creature_text` WHERE `CreatureID` IN (46425, 49203);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(49203, 0, 0, 'Here she is, $n... the coffer of promise!', 12, 0, 100, 0, 0, 0, 49266, 0, 'Harrison Jones - Harrison Jones and the Temple of Uldum'),
(46425, 0, 0, 'Are you with the Neferset scum?  Did they send you to do their dirty work?  Speak!', 12, 0, 100, 0, 0, 0, 46514, 0, 'Ramkahen Prisoner - Neferset Prison'),
(46425, 1, 0, 'Wait!  Here come the Neferset guards!  Fight near me so I can beat their skulls in!', 12, 0, 100, 0, 0, 0, 46520, 0, 'Ramkahen Prisoner - Neferset Prison'),
(46425, 2, 0, '%s picks up a key from Neferset Enforcer.', 16, 0, 100, 0, 0, 0, 46524, 0, 'Ramkahen Prisoner - Neferset Prison'),
(46425, 3, 0, 'Freedom at last.  I thank you, stranger.  Tahet is no longer here.  A cruel Neferset warlord called Caimas took him.', 12, 0, 100, 0, 0, 0, 46521, 0, 'Ramkahen Prisoner - Neferset Prison'),
(46425, 4, 0, 'I must warn you.  Caimas does horrible things to prisoners... he forces them to fight his pet beasts.  Prepare for the worst, friend.', 12, 0, 100, 0, 0, 0, 46522, 0, 'Ramkahen Prisoner - Neferset Prison');

DELETE FROM `waypoints` WHERE `entry`=4925300;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(4925300, 1, -10977.7, -893.7, 110.2, 'Ramkahen Ranger Captain'),
(4925300, 2, -10986, -880, 117.2, 'Ramkahen Ranger Captain'),
(4925300, 3, -10994.4, -866.4, 129.4, 'Ramkahen Ranger Captain'),
(4925300, 4, -11004.1, -835.9, 149.4, 'Ramkahen Ranger Captain'),
(4925300, 5, -11015.8, -825, 161.7, 'Ramkahen Ranger Captain'),
(4925300, 6, -11029.5, -820.9, 174.9, 'Ramkahen Ranger Captain'),
(4925300, 7, -11035.8, -852.3, 187.3, 'Ramkahen Ranger Captain'),
(4925300, 8, -11042, -880, 188.7, 'Ramkahen Ranger Captain'),
(4925300, 9, -11053.1, -884.5, 193.2, 'Ramkahen Ranger Captain'),
(4925300, 10, -11067.9, -890.6, 201.5, 'Ramkahen Ranger Captain'),
(4925300, 11, -11079.8, -900.2, 211.2, 'Ramkahen Ranger Captain'),
(4925300, 12, -11078.7, -916.2, 219, 'Ramkahen Ranger Captain'),
(4925300, 13, -11078.7, -932.2, 234.7, 'Ramkahen Ranger Captain'),
(4925300, 14, -11087.4, -927.9, 239.4, 'Ramkahen Ranger Captain'),
(4925300, 15, -11099, -916.9, 243.5, 'Ramkahen Ranger Captain'),
(4925300, 16, -11111.7, -907.1, 248.9, 'Ramkahen Ranger Captain'),
(4925300, 17, -11124.6, -897.7, 258.5, 'Ramkahen Ranger Captain'),
(4925300, 18, -11138, -888, 262.3, 'Ramkahen Ranger Captain');

-- Fire From the Sky (28497): a dying creature loses the active state, the troopers are 200 to 300 yards away and were not updated any more, so the respawn after 30 seconds never started
UPDATE `smart_scripts` SET `link`=5 WHERE `entryorguid`=48629 AND `source_type`=0 AND `id`=4;
UPDATE `smart_scripts` SET `link`=8 WHERE `entryorguid`=48631 AND `source_type`=0 AND `id`=7;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=48629 AND `id`=5) OR (`entryorguid`=48631 AND `id`=8));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48629, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Infantryman - On Timed Event - Set Active On'),
(48631, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Schnottz Elite Infantryman - On Timed Event - Set Active On');
