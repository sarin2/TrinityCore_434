-- Quests inside dungeons whose objectives nothing completed: the class quests of Blackrock Depths and one quest of the Magisters' Terrace
-- Creature guids 474000-474004, gameobject guids 472400-472447

-- ################ Blackrock Depths ################
-- The call to the class trainer in the capital only leads to the quest and is not needed for it. The trainers in Stormwind and Orgrimmar do not offer the call themselves, only those of the other capitals.
-- While the call is in the quest log it has to be handed in first.
-- 28328, 28474, 28475, 28476, 28477, 28478 Twilight Scheming - 28343 The Breath of Cenarius - 28394, 28461 The Golem Lord's Creations - 28398, 28458 The Pyromancer's Grimoire
-- 28399, 28459 Stones of Binding - 28405, 28466, 28473 Weapons of Darkness - 28406, 28463 The Dark Iron Army - 28393, 28457 A Dangerous Alliance - 28401, 28465 Slaves of the Firelord
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28328, 28343, 28393, 28394, 28398, 28399, 28401, 28405, 28406, 28457, 28458, 28459, 28461, 28463, 28465, 28466, 28473, 28474, 28475, 28476, 28477, 28478);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28328 WHERE `ID`=28285;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28343 WHERE `ID`=28289;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28394 WHERE `ID`=28260;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28398 WHERE `ID`=28263;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28399 WHERE `ID`=28259;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28405 WHERE `ID`=28268;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28406 WHERE `ID`=28262;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28458 WHERE `ID`=28300;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28459 WHERE `ID`=28299;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28461 WHERE `ID`=28297;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28463 WHERE `ID`=28298;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28466 WHERE `ID`=28302;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28473 WHERE `ID`=28303;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28474 WHERE `ID`=28304;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28475 WHERE `ID`=28307;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28476 WHERE `ID`=28308;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28477 WHERE `ID`=28309;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28478 WHERE `ID`=28323;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28393 WHERE `ID`=28258;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28457 WHERE `ID`=28290;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28401 WHERE `ID`=28287;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=28465 WHERE `ID`=28301;
-- The tauren and the goblin version of Twilight Scheming are for priests only, like the other four
UPDATE `quest_template_addon` SET `AllowableClasses`=16 WHERE `ID` IN (28476, 28478);

-- 28328, 28474 to 28478 Twilight Scheming
-- No copy of The Twilight Creed existed. The Glowing Torch burns a copy, a burned copy is gone after three seconds and comes back after five minutes.
-- The core has no respawn time for an object that is not consumed (Data5 0), so the despawn action itself sets the five minutes.
-- ESTIMATE: places of the copies, spread over the rooms of the Domicile, most of them inside the area that the quest map marks, and the five minutes
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472400 AND 472414;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472400, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 800, -214, -43.28, 1.46, 0, 0, 0.66687, 0.745174, 300, 255, 1, '', 0),
(472401, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 806, -222, -43.29, 0.64, 0, 0, 0.314567, 0.949235, 300, 255, 1, '', 0),
(472402, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 784, -228, -43.28, 2.46, 0, 0, 0.942489, 0.334238, 300, 255, 1, '', 0),
(472403, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 768, -252, -43.35, 0.96, 0, 0, 0.461779, 0.886995, 300, 255, 1, '', 0),
(472404, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 786, -262, -43.36, 0.41, 0, 0, 0.203567, 0.979061, 300, 255, 1, '', 0),
(472405, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 742, -270, -42.83, 2.49, 0, 0, 0.947396, 0.320063, 300, 255, 1, '', 0),
(472406, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 774, -296, -43.34, 5.69, 0, 0, 0.292263, -0.956338, 300, 255, 1, '', 0),
(472407, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 814, -296, -43.29, 4.96, 0, 0, 0.614374, -0.789015, 300, 255, 1, '', 0),
(472408, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 832, -318, -50.28, 4.74, 0, 0, 0.697278, -0.716801, 300, 255, 1, '', 0),
(472409, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 794, -310, -43.29, 1.38, 0, 0, 0.636537, 0.771246, 300, 255, 1, '', 0),
(472410, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 830, -332, -50.28, 3.33, 0, 0, 0.995566, -0.094064, 300, 255, 1, '', 0),
(472411, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 846, -286, -50.27, 1.72, 0, 0, 0.757843, 0.652437, 300, 255, 1, '', 0),
(472412, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 862, -286, -49.94, 1.07, 0, 0, 0.509841, 0.860269, 300, 255, 1, '', 0),
(472413, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 844, -247, -49.33, 0.66, 0, 0, 0.324043, 0.946042, 300, 255, 1, '', 0),
(472414, 207088, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 848, -264, -49.96, 1.33, 0, 0, 0.617059, 0.786917, 300, 255, 1, '', 0);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry`=207088;
DELETE FROM `smart_scripts` WHERE `entryorguid`=207088 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(207088, 1, 0, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 41, 3000, 300, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'The Twilight Creed - On Activated - Despawn After Three Seconds');

-- 28406, 28463 The Dark Iron Army
-- No grain rations existed. The Fast-Acting Poison spoils them.
-- The places are the points of the quest map marks, which are the same for both factions; only the height is measured
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472415 AND 472426;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472415, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 687, 30, -45.47, 0.55, 0, 0, 0.271547, 0.962425, 300, 255, 1, '', 0),
(472416, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 717, 62, -45.02, 5.79, 0, 0, 0.244101, -0.96975, 300, 255, 1, '', 0),
(472417, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 681, 59, -45.47, 5.37, 0, 0, 0.440892, -0.89756, 300, 255, 1, '', 0),
(472418, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 626, -125, -45.26, 3.4, 0, 0, 0.991665, -0.128844, 300, 255, 1, '', 0),
(472419, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 634, -109, -46.01, 1.86, 0, 0, 0.80162, 0.597834, 300, 255, 1, '', 0),
(472420, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 635, -80, -45.74, 5.63, 0, 0, 0.320818, -0.947141, 300, 255, 1, '', 0),
(472421, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 626.5, -53, -45.48, 3.55, 0, 0, 0.979223, -0.202787, 300, 255, 1, '', 0),
(472422, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 616, -37, -45.47, 5.47, 0, 0, 0.395482, -0.918474, 300, 255, 1, '', 0),
(472423, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 589, -34.5, -45.47, 5.26, 0, 0, 0.489567, -0.871966, 300, 255, 1, '', 0),
(472424, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 561, -67.5, -45.47, 3.15, 0, 0, 0.999991, -0.004204, 300, 255, 1, '', 0),
(472425, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 558, -86, -45.02, 2.57, 0, 0, 0.959437, 0.281922, 300, 255, 1, '', 0),
(472426, 207165, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 570, -104.5, -45.02, 3.71, 0, 0, 0.959885, -0.280393, 300, 255, 1, '', 0);

-- 28399, 28459 Stones of Binding
-- The stones had loot, but none existed.
-- ESTIMATE: places of the stones, inside or close to the areas that the quest map marks: Domicile, Shrine of Thaurissan, West Garrison, East Garrison and Shadowforge City
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472427 AND 472442;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472427, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 760, -282, -42.88, 5.75, 0, 0, 0.263446, -0.964674, 300, 255, 1, '', 0),
(472428, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 864, -270, -49.94, 5.14, 0, 0, 0.540972, -0.84104, 300, 255, 1, '', 0),
(472429, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 792, -214, -43.28, 5.0, 0, 0, 0.598472, -0.801144, 300, 255, 1, '', 0),
(472430, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 532, -252, -43.1, 4.96, 0, 0, 0.614374, -0.789015, 300, 255, 1, '', 0),
(472431, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 570, -292, -43.1, 1.2, 0, 0, 0.564642, 0.825336, 300, 255, 1, '', 0),
(472432, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 684, -276, -43.19, 1.92, 0, 0, 0.819192, 0.57352, 300, 255, 1, '', 0),
(472433, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 722, -10, -46.08, 3.89, 0, 0, 0.930799, -0.365531, 300, 255, 1, '', 0),
(472434, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 720, 8, -45.82, 4.54, 0, 0, 0.765355, -0.643608, 300, 255, 1, '', 0),
(472435, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 688, 46, -45.47, 5.3, 0, 0, 0.472031, -0.881582, 300, 255, 1, '', 0),
(472436, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 720, 50, -45.02, 5.46, 0, 0, 0.400069, -0.916485, 300, 255, 1, '', 0),
(472437, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 632, -94, -45.88, 0.54, 0, 0, 0.266731, 0.963771, 300, 255, 1, '', 0),
(472438, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 558, -94, -45.02, 3.76, 0, 0, 0.952576, -0.3043, 300, 255, 1, '', 0),
(472439, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 574, -72, -45.47, 4.16, 0, 0, 0.873133, -0.487482, 300, 255, 1, '', 0),
(472440, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 758, -62, -46.23, 3.14, 0, 0, 1.0, 0.000796, 300, 255, 1, '', 0),
(472441, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 694, -132, -46.23, 1.1, 0, 0, 0.522687, 0.852525, 300, 255, 1, '', 0),
(472442, 207145, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 748, -24, -46.23, 2.94, 0, 0, 0.994924, 0.100626, 300, 255, 1, '', 0);

-- 28343 The Breath of Cenarius
-- Pyromancer Loregrain did not drop the artifact, no elemental gate existed and the spell of the artifact found no target.
-- Every gate has a marker creature. The artifact closes the gate (it opens again after five minutes) and the marker gives the credit.
-- ESTIMATE: places of the gates at the walls of the Shrine of Thaurissan, inside the area that the quest map marks, and the five minutes
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472443 AND 472447;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472443, 207103, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 550, -270, -43.1, 0.0, 0, 0, 0.0, 1.0, 300, 255, 1, '', 0),
(472444, 207103, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 556, -284, -43.1, 0.0, 0, 0, 0.0, 1.0, 300, 255, 1, '', 0),
(472445, 207103, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 596, -268, -43.1, 4.712, 0, 0, 0.707244, -0.706969, 300, 255, 1, '', 0),
(472446, 207103, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 582, -292, -43.1, 1.571, 0, 0, 0.707179, 0.707035, 300, 255, 1, '', 0),
(472447, 207103, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 640, -290, -43.1, 1.571, 0, 0, 0.707179, 0.707035, 300, 255, 1, '', 0);
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 474000 AND 474004;
DELETE FROM `creature` WHERE `guid` BETWEEN 474000 AND 474004;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(474000, 48362, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 0, 0, 550, -270, -42.6, 0.0, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(474001, 48362, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 0, 0, 556, -284, -42.6, 0.0, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(474002, 48362, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 0, 0, 596, -268, -42.6, 4.712, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(474003, 48362, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 0, 0, 582, -292, -42.6, 1.571, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0),
(474004, 48362, 230, 1584, 1584, 1, 0, 1, 0, 0, -1, 0, 0, 640, -290, -42.6, 1.571, 300, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='', `flags_extra`=`flags_extra`|128 WHERE `entry`=48362;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48362 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48362, 0, 0, 1, 8, 0, 100, 0, 89914, 0, 0, 0, 0, 33, 48362, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 'Elemental Gate Bunny - On Spellhit ''Breath of Cenarius'' - Quest Credit ''The Breath of Cenarius'''),
(48362, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 20, 207103, 5, 0, 0, 0, 0, 0, 'Elemental Gate Bunny - On Spellhit ''Breath of Cenarius'' - Despawn the Elemental Gate'),
(48362, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Elemental Gate Bunny - On Spellhit ''Breath of Cenarius'' - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89914;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 89914, 0, 0, 31, 0, 3, 48362, 0, 0, 0, 0, '', 'Breath of Cenarius - only on Elemental Gate Bunny');
DELETE FROM `creature_loot_template` WHERE `Item` IN (63469);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(9024, 63469, 0, 100, 1, 0, 1, 0, 1, 1, 'Pyromancer Loregrain - Breath of Cenarius');

-- 28398, 28458 The Pyromancer's Grimoire
-- Pyromancer Loregrain did not drop his grimoire
DELETE FROM `creature_loot_template` WHERE `Item` IN (64305);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(9024, 64305, 0, 100, 1, 0, 1, 0, 1, 1, 'Pyromancer Loregrain - Loregrain''s Grimoire');

-- 28394, 28461 The Golem Lord's Creations
-- Neither Golem Lord Argelmach nor the golems of the Manufactory dropped the quest items. The sources are those of the client data.
-- ESTIMATE: 100% for the modules, because there are only seven of these golems and five modules are needed
DELETE FROM `creature_loot_template` WHERE `Item` IN (64303, 64304);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(8983, 64303, 0, 100, 1, 0, 1, 0, 1, 1, 'Golem Lord Argelmach - Elemental Golem Blueprints'),
(8906, 64304, 0, 100, 1, 0, 1, 0, 1, 1, 'Ragereaver Golem - Elemental Module'),
(8907, 64304, 0, 100, 1, 0, 1, 0, 1, 1, 'Wrath Hammer Construct - Elemental Module');

-- 28405, 28466, 28473 Weapons of Darkness
-- The Anvilrage dwarves did not drop the weapons, everything else (Black Anvil, spell of the weapon) works. The sources are those of the client data.
-- 8891 is also the loot of the Anvilrage Overseer and the Anvilrage Warden. The Anvilrage Reservist had no loot at all and the flag for creatures without loot (StaticFlags 4),
-- he only drops the weapon now.
-- ESTIMATE: 30%
UPDATE `creature_template` SET `lootid`=8901, `StaticFlags`=`StaticFlags`&~4 WHERE `entry`=8901;
DELETE FROM `creature_loot_template` WHERE `Item` IN (64313);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(8891, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Guardsman, Overseer, Warden - Elemental-Imbued Weapon'),
(8892, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Footman - Elemental-Imbued Weapon'),
(8893, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Soldier - Elemental-Imbued Weapon'),
(8894, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Medic - Elemental-Imbued Weapon'),
(8895, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Officer - Elemental-Imbued Weapon'),
(8898, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Marshal - Elemental-Imbued Weapon'),
(8901, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Reservist - Elemental-Imbued Weapon'),
(8903, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Captain - Elemental-Imbued Weapon'),
(24818, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Taskmaster - Elemental-Imbued Weapon'),
(24819, 64313, 0, 30, 1, 0, 1, 0, 1, 1, 'Anvilrage Enforcer - Elemental-Imbued Weapon');

-- 28393, 28457 A Dangerous Alliance
-- General Angerforge did not drop his plans. The source is that of the client data.
DELETE FROM `creature_loot_template` WHERE `Item` IN (64302);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(9033, 64302, 0, 100, 1, 0, 1, 0, 1, 1, 'General Angerforge - General''s Attack Plans');

-- 28401, 28465 Slaves of the Firelord
-- The Totem of Freedom gave the credit on every target, also on the player. It is for the dead fireguards of all three kinds (description of the spell).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=90292;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 90292, 0, 0, 31, 1, 3, 8909, 0, 0, 0, 0, '', 'Free Fireguard - target is a Fireguard'),
(17, 0, 90292, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Free Fireguard - target is dead'),
(17, 0, 90292, 0, 1, 31, 1, 3, 8910, 0, 0, 0, 0, '', 'Free Fireguard - target is a Blazing Fireguard'),
(17, 0, 90292, 0, 1, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Free Fireguard - target is dead'),
(17, 0, 90292, 0, 2, 31, 1, 3, 8911, 0, 0, 0, 0, '', 'Free Fireguard - target is a Fireguard Destroyer'),
(17, 0, 90292, 0, 2, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Free Fireguard - target is dead');

-- ################ Magisters' Terrace ################
-- 29686 A Radical Notion
-- Vexallus did not drop his essence, neither in the normal (24744) nor in the heroic version (25573)
DELETE FROM `creature_loot_template` WHERE `Item` IN (73084);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(24744, 73084, 0, 100, 1, 0, 1, 0, 1, 1, 'Vexallus - Volatile Essence'),
(25573, 73084, 0, 100, 1, 0, 1, 0, 1, 1, 'Vexallus (heroic) - Volatile Essence');
