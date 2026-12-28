-- Serpentshrine Cavern (map 548)

-- Leotheras the Blind: his three Greyheart Spellbinders are called by the script and stand around him, the fixed spawns doubled them
DELETE FROM `creature` WHERE `guid` IN (93770, 93771, 93772) AND `id`=21806;
DELETE FROM `creature_addon` WHERE `guid` IN (93770, 93771, 93772);
DELETE FROM `linked_respawn` WHERE `guid` IN (93770, 93771, 93772) AND `linkType`=0;

-- Shadow of Leotheras: the demon speaks with his own lines
DELETE FROM `creature_text` WHERE `CreatureID`=21875 AND `GroupID` IN (3, 6);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(21875, 3, 0, 'I have no equal!', 14, 0, 100, 0, 0, 11306, 0, 19993, 0, 'Shadow of Leotheras SAY_DEMON_SLAY1'),
(21875, 3, 1, 'Perish, mortal!', 14, 0, 100, 0, 0, 11307, 0, 19994, 0, 'Shadow of Leotheras SAY_DEMON_SLAY2'),
(21875, 3, 2, 'Yes... yes!', 14, 0, 100, 0, 0, 11308, 0, 19995, 0, 'Shadow of Leotheras SAY_DEMON_SLAY3'),
(21875, 6, 0, 'At last I am liberated. It has been too long since I have tasted true freedom!', 14, 0, 100, 0, 0, 11309, 0, 19502, 0, 'Shadow of Leotheras SAY_FREE');

-- Coilfang Beast-Tamers in a ring around Lady Vashj: nobody else stands on her platform
DELETE FROM `creature` WHERE `guid` BETWEEN 93900 AND 93909 AND `id`=21221;
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 93900 AND 93909;
DELETE FROM `linked_respawn` WHERE `guid` BETWEEN 93900 AND 93909 AND `linkType`=0;

-- The six packs on the platforms around The Lurker Below: a Vashj'ir Honor Guard leads two Shatterers and two Priestesses
UPDATE `creature` SET `id`=21218, `curhealth`=175934 WHERE `guid` IN (93829, 93820, 93843, 82954, 93821, 82964) AND `map`=548;

-- Between Fathom-Lord Karathress and Morogrim: Coilfang Serpentguards and Coilfang Fathom-Witches, no Beast-Tamers and Hate-Screamers
UPDATE `creature` SET `id`=21298, `curhealth`=125668 WHERE `guid` IN (93855, 93858, 93862, 93866, 93870, 93873, 93876, 81764) AND `map`=548;
UPDATE `creature` SET `id`=21299, `equipment_id`=0 WHERE `guid` IN (80273, 81104, 93856, 93857, 93859, 93861, 93863, 93864, 93867, 93869, 93871, 93874, 93875, 93878, 93879) AND `map`=548;

-- Four Greyheart Technicians on each platform (414000-414007), two Tidewalker Warriors in each murloc pack of Morogrim (414010-414019); the places are estimates
DELETE FROM `creature` WHERE `guid` BETWEEN 414000 AND 414019;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `curhealth`, `curmana`, `MovementType`, `VerifiedBuild`) VALUES
(414000, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 11.93, -313.94, 0.74, 0.349, 7200, 0, 10053, 0, 0, 0),
(414001, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 73.51, -308.56, 0.74, 2.967, 7200, 0, 10053, 0, 0, 0),
(414002, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 120.37, -331.37, 0.74, 5.498, 7200, 0, 10053, 0, 0, 0),
(414003, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 151.28, -384.91, 0.74, 1.833, 7200, 0, 10053, 0, 0, 0),
(414004, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, -25.93, -360.06, 0.74, 3.491, 7200, 0, 10053, 0, 0, 0),
(414005, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, -80.51, -350.43, 0.74, 5.585, 7200, 0, 10053, 0, 0, 0),
(414006, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 133.72, -480.09, 0.74, 4.974, 7200, 0, 10053, 0, 0, 0),
(414007, 21263, 548, 3607, 3607, 1, 1, 169, 0, 1, 21.65, -528.79, 0.74, 5.323, 7200, 0, 10053, 0, 0, 0),
(414010, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 406.5, -686.5, -7.17, 5.6, 7200, 0, 125668, 0, 2, 0),
(414011, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 398.0, -679.0, -7.31, 5.6, 7200, 0, 125668, 0, 2, 0),
(414012, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 320.4, -682.6, -13.15, 5.3, 7200, 0, 125668, 0, 2, 0),
(414013, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 321.2, -694.2, -13.15, 5.3, 7200, 0, 125668, 0, 2, 0),
(414014, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 399.6, -757.2, -7.52, 1.2, 7200, 0, 125668, 0, 2, 0),
(414015, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 399.0, -748.4, -7.65, 1.2, 7200, 0, 125668, 0, 2, 0),
(414016, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 438.0, -756.2, -7.14, 2.4, 7200, 0, 125668, 0, 2, 0),
(414017, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 437.0, -762.4, -7.14, 2.4, 7200, 0, 125668, 0, 2, 0),
(414018, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 321.6, -758.2, -13.15, 0.5, 7200, 0, 125668, 0, 2, 0),
(414019, 21225, 548, 3607, 3607, 1, 1, 169, 0, 1, 318.5, -765.0, -13.15, 0.5, 7200, 0, 125668, 0, 2, 0);

DELETE FROM `creature_addon` WHERE `guid` BETWEEN 414000 AND 414019;
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `SheathState`, `visibilityDistanceType`) VALUES
(414010, 938870, 1, 3),
(414011, 938880, 1, 3),
(414012, 938930, 1, 3),
(414013, 938920, 1, 3),
(414014, 938900, 1, 3),
(414015, 938940, 1, 3),
(414016, 938860, 1, 3),
(414017, 938890, 1, 3),
(414018, 938850, 1, 3),
(414019, 938910, 1, 3);

DELETE FROM `linked_respawn` WHERE `guid` BETWEEN 414000 AND 414019 AND `linkType`=0;
INSERT INTO `linked_respawn` (`guid`, `linkedGuid`, `linkType`) VALUES
(414000, 93838, 0),
(414001, 93838, 0),
(414002, 93838, 0),
(414003, 93838, 0),
(414004, 93838, 0),
(414005, 93838, 0),
(414006, 93838, 0),
(414007, 93838, 0),
(414010, 82974, 0),
(414011, 82974, 0),
(414012, 82974, 0),
(414013, 82974, 0),
(414014, 82974, 0),
(414015, 82974, 0),
(414016, 82974, 0),
(414017, 82974, 0),
(414018, 82974, 0),
(414019, 82974, 0);

-- The instance script knows the platform packs itself, their deaths need not be reported any more
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (21220, 21301) AND `source_type`=0 AND `id`=0 AND `action_type`=34;

-- Hydross the Unstable: one Tainted Water Elemental after the other comes from the edge, is purified in front of him and goes on.
-- The boss script summons them, so the four fixed ones on their endless ways are not needed
DELETE FROM `creature` WHERE `guid` IN (82865, 82967, 81027, 93788) AND `map`=548;
DELETE FROM `creature_addon` WHERE `guid` IN (82865, 82967, 81027, 93788);
DELETE FROM `linked_respawn` WHERE `guid` IN (82865, 82967, 81027, 93788) AND `linkType`=0;
DELETE FROM `waypoint_data` WHERE `id` IN (828650, 829670, 810270, 937880, 2125300);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `delay`, `move_type`) VALUES
(2125300, 1, -336.0, -339.3, 1.0, 0, 0),
(2125300, 2, -315.0, -335.5, -1.62, 0, 0),
(2125300, 3, -266.9, -327.4, -1.62, 0, 0),
(2125300, 4, -247.0, -345.2, -0.83, 0, 0),
(2125300, 5, -236.0, -354.0, -0.83, 0, 0),
(2125300, 6, -214.5, -345.8, -1.62, 0, 0),
(2125300, 7, -195.3, -352.0, -1.62, 0, 0),
(2125300, 8, -176.5, -370.9, -1.62, 0, 0),
(2125300, 9, -156.7, -396.4, -1.6, 0, 0),
(2125300, 10, -142.7, -413.3, 1.07, 0, 0),
(2125300, 11, -144.1, -425.2, 1.07, 0, 0);
UPDATE `creature_template` SET `ScriptName`='npc_tainted_water_elemental' WHERE `entry`=21253;
-- They never end, so they are worth no experience
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry` IN (21253, 21260);
