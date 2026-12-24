-- The Lost Isles (map 648), second half: from the Town-In-A-Box to the departure for Orgrimmar

-- ---------------------------------------------------------------------------
-- Phases. The six phases follow each other without a gap, each quest status belongs to exactly one of them:
--   180 the town is standing        It's a Town-In-A-Box complete      -> Get Back to Town
--   181 the pygmies attack          Get Back to Town taken             -> Oomlot Dealt With
--   182 the volcano is besieged     Oomlot Dealt With taken            -> Volcanoth is slain
--   183 the volcano has erupted     Volcanoth! complete                -> Wild Mine Cart Ride
--   184 the lumber yard, the docks  Wild Mine Cart Ride complete       -> Victory!
--   185 the victory celebration     Victory! taken                     -> end of the zone
DELETE FROM `phase_area` WHERE `AreaId`=4720 AND `PhaseId` BETWEEN 180 AND 185;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4720, 180, 'The Lost Isles - Phase 180 from It\'s a Town-In-A-Box to Get Back to Town'),
(4720, 181, 'The Lost Isles - Phase 181 from Get Back to Town to Oomlot Dealt With'),
(4720, 182, 'The Lost Isles - Phase 182 from Oomlot Dealt With until Volcanoth is slain'),
(4720, 183, 'The Lost Isles - Phase 183 from the death of Volcanoth to the end of Wild Mine Cart Ride'),
(4720, 184, 'The Lost Isles - Phase 184 from the end of Wild Mine Cart Ride to Victory!'),
(4720, 185, 'The Lost Isles - Phase 185 after Final Confrontation');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=4720 AND `SourceGroup` BETWEEN 180 AND 185;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 180, 4720, 0, 0, 47, 0, 14245, 66, 0, 0, 0, 0, '', 'Phase 180 in area 4720 if quest 14245 is complete or rewarded'),
(26, 180, 4720, 0, 0, 47, 0, 24897, 1, 0, 0, 0, 0, '', 'Phase 180 in area 4720 if quest 24897 is not taken'),
(26, 181, 4720, 0, 0, 47, 0, 24897, 74, 0, 0, 0, 0, '', 'Phase 181 in area 4720 if quest 24897 is taken or rewarded'),
(26, 181, 4720, 0, 0, 47, 0, 24937, 1, 0, 0, 0, 0, '', 'Phase 181 in area 4720 if quest 24937 is not taken'),
(26, 182, 4720, 0, 0, 47, 0, 24937, 74, 0, 0, 0, 0, '', 'Phase 182 in area 4720 if quest 24937 is taken or rewarded'),
(26, 182, 4720, 0, 0, 47, 0, 24958, 9, 0, 0, 0, 0, '', 'Phase 182 in area 4720 if quest 24958 is not complete'),
(26, 183, 4720, 0, 0, 47, 0, 24958, 66, 0, 0, 0, 0, '', 'Phase 183 in area 4720 if quest 24958 is complete or rewarded'),
(26, 183, 4720, 0, 0, 47, 0, 25184, 9, 0, 0, 0, 0, '', 'Phase 183 in area 4720 if quest 25184 is not complete'),
(26, 184, 4720, 0, 0, 47, 0, 25184, 66, 0, 0, 0, 0, '', 'Phase 184 in area 4720 if quest 25184 is complete or rewarded'),
(26, 184, 4720, 0, 0, 47, 0, 25265, 1, 0, 0, 0, 0, '', 'Phase 184 in area 4720 if quest 25265 is not taken'),
(26, 185, 4720, 0, 0, 47, 0, 25265, 74, 0, 0, 0, 0, '', 'Phase 185 in area 4720 if quest 25265 is taken or rewarded');

-- The plunger of the Town-In-A-Box puts the aura Quest Phase 05 (68750, phase 180) on the player, it must go away with the phase.
-- Quest Phase 08, 09 and 10 (73065, 73756, 74025) bring the ash clouds of the erupted volcano together with their phase.
DELETE FROM `spell_area` WHERE `spell` IN (68750, 73065, 73756, 74025) AND `area`=4720;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(68750, 4720, 14245, 24897, 0, 0, 2, 3, 66, 1),
(73065, 4720, 24958, 25184, 0, 0, 2, 3, 66, 9),
(73756, 4720, 25184, 25265, 0, 0, 2, 3, 66, 1),
(74025, 4720, 25265, 0, 0, 0, 2, 3, 74, 11);

-- ---------------------------------------------------------------------------
-- Terrain: 661 is the island with the Town-In-A-Box, 659 the island after the eruption of the volcano
DELETE FROM `terrain_swap_defaults` WHERE `MapId`=648 AND `TerrainSwapMap` IN (659, 661);
INSERT INTO `terrain_swap_defaults` (`MapId`, `TerrainSwapMap`, `Comment`) VALUES
(648, 659, 'The Lost Isles - erupted volcano'),
(648, 661, 'The Lost Isles - Town-In-A-Box');

DELETE FROM `terrain_worldmap` WHERE `TerrainSwapMap` IN (659, 661);
INSERT INTO `terrain_worldmap` (`TerrainSwapMap`, `WorldMapArea`, `Comment`) VALUES
(659, 681, 'TheLostIsles_terrain1'),
(661, 682, 'TheLostIsles_terrain2');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceEntry` IN (659, 661);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(25, 0, 661, 0, 0, 47, 0, 14245, 66, 0, 0, 0, 0, '', 'The Lost Isles - Terrain Swap 661 - active when quest 14245 is complete or rewarded'),
(25, 0, 661, 0, 0, 47, 0, 24958, 9, 0, 0, 0, 0, '', 'The Lost Isles - Terrain Swap 661 - active until quest 24958 is complete'),
(25, 0, 659, 0, 0, 47, 0, 24958, 66, 0, 0, 0, 0, '', 'The Lost Isles - Terrain Swap 659 - active when quest 24958 is complete or rewarded');

-- The creatures of these phases walk on the same terrain as the players who see them
UPDATE `creature` SET `terrainSwapMap`=661 WHERE `map`=648 AND `PhaseId` BETWEEN 180 AND 182;
UPDATE `creature` SET `terrainSwapMap`=659 WHERE `map`=648 AND `PhaseId` BETWEEN 183 AND 185;
UPDATE `gameobject` SET `terrainSwapMap`=661 WHERE `map`=648 AND `PhaseId` BETWEEN 180 AND 182;
UPDATE `gameobject` SET `terrainSwapMap`=659 WHERE `map`=648 AND `PhaseId` BETWEEN 183 AND 185;

-- ---------------------------------------------------------------------------
-- Quest chain. Several quests had no requirement at all, and the pairs which belong together excluded each other.
UPDATE `quest_template_addon` SET `PrevQuestID`=24744 WHERE `ID`=24816; -- Who's Top of the Food Chain Now?
UPDATE `quest_template_addon` SET `NextQuestID`=24864, `ExclusiveGroup`=-24858 WHERE `ID` IN (24858, 24859); -- Bilgewater Cartel Represent, Naga Hide
UPDATE `quest_template_addon` SET `PrevQuestID`=24924, `NextQuestID`=24937, `ExclusiveGroup`=-24925 WHERE `ID` IN (24925, 24929); -- Free the Captives, Send a Message
UPDATE `quest_template_addon` SET `NextQuestID`=24952, `ExclusiveGroup`=-24945 WHERE `ID` IN (24942, 24945, 24946); -- Zombies vs. Super Booster Rocket Boots, Three Little Pygmies, Rockin' Powder
UPDATE `quest_template_addon` SET `PrevQuestID`=25023, `NextQuestID`=25066, `ExclusiveGroup`=-25024 WHERE `ID` IN (25024, 25058, 25093); -- Repel the Paratroopers, Mine Disposal, the Goblin Way, The Heads of the SI:7
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=25066; -- The Pride of Kezan
UPDATE `quest_template_addon` SET `PrevQuestID`=25110, `NextQuestID`=25125, `ExclusiveGroup`=-25122 WHERE `ID` IN (25122, 25123); -- Morale Boost, Throw It On the Ground!
UPDATE `quest_template_addon` SET `PrevQuestID`=25184, `NextQuestID`=25204, `ExclusiveGroup`=-25200 WHERE `ID` IN (25200, 25201); -- Shredder Shutdown, The Ultimate Footbomb Uniform
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=25204; -- Release the Valves
UPDATE `quest_template_addon` SET `PrevQuestID`=25184 WHERE `ID` IN (25202, 25203); -- The Fastest Way to His Heart, What Kind of Name is Chip, Anyway?
UPDATE `quest_template_addon` SET `PrevQuestID`=25213 WHERE `ID` IN (25214, 25243, 25244); -- Escape Velocity, She Loves Me, She Loves Me NOT!, What Kind of Name is Candy, Anyway?

-- The quests about the former lover exist once for women and once for men
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (25202, 25203, 25243, 25244);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25202, 0, 0, 20, 0, 1, 0, 0, 0, 0, 0, '', 'The Fastest Way to His Heart - only for women'),
(19, 0, 25203, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, '', 'What Kind of Name is Chip, Anyway? - only for men'),
(19, 0, 25243, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, '', 'She Loves Me, She Loves Me NOT! - only for men'),
(19, 0, 25244, 0, 0, 20, 0, 1, 0, 0, 0, 0, 0, '', 'What Kind of Name is Candy, Anyway? - only for women');

-- ---------------------------------------------------------------------------
-- The same creatures and objects were stored more than once at the same place
DELETE FROM `creature` WHERE `map`=648 AND `guid` IN (
392779, 392837, 392838, 392839, 392841, 392844, 392846, 392847, 392849, 392850, 392851, 392852, 392853, 392858,
392909, 392933, 392936, 392939, 392940, 392942, 392950, 392955, 392959, 392960, 392965, 392966, 392967, 392968,
392970, 392972, 392974, 392975, 393004, 393030, 393034, 393039, 393043, 393051, 393058, 393060, 393063, 393075,
393082, 393083, 393084, 393085, 393095, 393114, 393115, 393116, 393117, 393118, 393119, 393120, 393121, 393122,
393123, 393136, 393137, 393138, 393142, 393145, 393146, 393147, 393148, 393149, 393150, 393151, 393156, 393157,
393159, 393160, 393161, 393164, 393165, 393166, 393167, 393168, 393169, 393170, 393175, 393176, 393177, 393179,
393180, 393181, 393183, 393184, 393191, 393193, 393194, 393195, 393197, 393203, 393204, 393205, 393206, 393207,
393208, 393211, 393212, 393213, 393218, 393219, 393220, 393222, 393223, 393225, 393226, 393227, 393228, 393229,
393230, 393231, 393233, 393234, 393235, 393236, 393237, 393238, 393239, 393240, 393241, 393242, 393245, 393246,
393248, 393249, 393250, 393251, 393252, 393253, 393254, 393255, 393256, 393257, 393259, 393260, 393261, 393262,
393263, 393264, 393265, 393266, 393268, 393269, 393272, 393273, 393275, 393276, 393277, 393278, 393281, 393282,
393284, 393285, 393286, 393287, 393292, 393293, 393296, 393298, 393299, 393300, 393301, 393302, 393306, 393308,
393309, 393310, 393312, 393313, 393320, 393321, 393322, 393323, 393327, 393328, 393329, 393330, 393331, 393332,
393333, 393334, 393335, 393336, 393337, 393338, 393339, 393340, 393341, 393342, 393344, 393345, 393346, 393348,
393350, 393353, 393354, 393355, 393356, 393357, 393358, 393359, 393360, 393361, 393362, 393363, 393364, 393366,
393371, 393376, 393379, 393383, 393384, 393601, 393885, 393949, 393952, 393953, 394059, 394062, 394067, 394071,
394076, 394078, 394079, 394080, 394081, 394082, 394083, 394084, 394085, 394086, 394087, 394088, 394089, 394090,
394091, 394092, 394093, 394094, 394095, 394096, 394098, 394099, 394303, 394328, 394359, 394431, 394456, 394502,
394504, 394505, 394506, 394507, 394508, 394511, 394513, 394514, 394515, 394516, 394517, 394523, 394654, 394665,
394666, 394673, 394692, 394710, 394724, 394873, 394874, 394877, 394880, 394882, 394884, 394885, 394887, 394888,
394889, 394890, 394891, 394892, 394894, 394896, 394897, 394898, 394899, 394900, 394901, 394902, 394903, 394904,
394905, 394908, 394909, 394926, 394927, 394931, 394932, 394994, 394995, 394996, 394997, 394998, 394999, 395000,
395001, 395002);
DELETE FROM `creature_addon` WHERE `guid` IN (
392779, 392837, 392838, 392839, 392841, 392844, 392846, 392847, 392849, 392850, 392851, 392852, 392853, 392858,
392909, 392933, 392936, 392939, 392940, 392942, 392950, 392955, 392959, 392960, 392965, 392966, 392967, 392968,
392970, 392972, 392974, 392975, 393004, 393030, 393034, 393039, 393043, 393051, 393058, 393060, 393063, 393075,
393082, 393083, 393084, 393085, 393095, 393114, 393115, 393116, 393117, 393118, 393119, 393120, 393121, 393122,
393123, 393136, 393137, 393138, 393142, 393145, 393146, 393147, 393148, 393149, 393150, 393151, 393156, 393157,
393159, 393160, 393161, 393164, 393165, 393166, 393167, 393168, 393169, 393170, 393175, 393176, 393177, 393179,
393180, 393181, 393183, 393184, 393191, 393193, 393194, 393195, 393197, 393203, 393204, 393205, 393206, 393207,
393208, 393211, 393212, 393213, 393218, 393219, 393220, 393222, 393223, 393225, 393226, 393227, 393228, 393229,
393230, 393231, 393233, 393234, 393235, 393236, 393237, 393238, 393239, 393240, 393241, 393242, 393245, 393246,
393248, 393249, 393250, 393251, 393252, 393253, 393254, 393255, 393256, 393257, 393259, 393260, 393261, 393262,
393263, 393264, 393265, 393266, 393268, 393269, 393272, 393273, 393275, 393276, 393277, 393278, 393281, 393282,
393284, 393285, 393286, 393287, 393292, 393293, 393296, 393298, 393299, 393300, 393301, 393302, 393306, 393308,
393309, 393310, 393312, 393313, 393320, 393321, 393322, 393323, 393327, 393328, 393329, 393330, 393331, 393332,
393333, 393334, 393335, 393336, 393337, 393338, 393339, 393340, 393341, 393342, 393344, 393345, 393346, 393348,
393350, 393353, 393354, 393355, 393356, 393357, 393358, 393359, 393360, 393361, 393362, 393363, 393364, 393366,
393371, 393376, 393379, 393383, 393384, 393601, 393885, 393949, 393952, 393953, 394059, 394062, 394067, 394071,
394076, 394078, 394079, 394080, 394081, 394082, 394083, 394084, 394085, 394086, 394087, 394088, 394089, 394090,
394091, 394092, 394093, 394094, 394095, 394096, 394098, 394099, 394303, 394328, 394359, 394431, 394456, 394502,
394504, 394505, 394506, 394507, 394508, 394511, 394513, 394514, 394515, 394516, 394517, 394523, 394654, 394665,
394666, 394673, 394692, 394710, 394724, 394873, 394874, 394877, 394880, 394882, 394884, 394885, 394887, 394888,
394889, 394890, 394891, 394892, 394894, 394896, 394897, 394898, 394899, 394900, 394901, 394902, 394903, 394904,
394905, 394908, 394909, 394926, 394927, 394931, 394932, 394994, 394995, 394996, 394997, 394998, 394999, 395000,
395001, 395002);

DELETE FROM `gameobject` WHERE `map`=648 AND `guid` IN (
238913, 238914, 238916, 238917, 238918, 238919, 238920, 238921, 238922, 238923, 238945, 238946, 238947, 238948,
238949, 238950, 238951, 238952, 238953, 238954, 239120, 239189, 239268, 239375, 239385, 239387, 239393, 239399,
239406, 239408, 239412, 239420, 239422, 239426, 239427, 239429, 239430, 239433, 239434, 239436, 239439, 239452,
239453, 239455, 239456, 239457, 239461, 239466, 239467, 239469, 239473, 239478, 239480, 239481, 239485, 239487,
239488, 239489, 239491, 239492, 239493, 239494, 239495, 239497, 239498, 239499, 239502, 239503, 239504, 239505);
DELETE FROM `gameobject_addon` WHERE `guid` IN (
238913, 238914, 238916, 238917, 238918, 238919, 238920, 238921, 238922, 238923, 238945, 238946, 238947, 238948,
238949, 238950, 238951, 238952, 238953, 238954, 239120, 239189, 239268, 239375, 239385, 239387, 239393, 239399,
239406, 239408, 239412, 239420, 239422, 239426, 239427, 239429, 239430, 239433, 239434, 239436, 239439, 239452,
239453, 239455, 239456, 239457, 239461, 239466, 239467, 239469, 239473, 239478, 239480, 239481, 239485, 239487,
239488, 239489, 239491, 239492, 239493, 239494, 239495, 239497, 239498, 239499, 239502, 239503, 239504, 239505);

-- ---------------------------------------------------------------------------
-- Spawns

-- Thrall, Aggra and the orcs at the Warchief's Lookout belong to the time after the eruption (Old Friends to Borrow Bastia).
-- Kilag, Bastia and Scout Brax wait at the coast in that phase.
UPDATE `creature` SET `PhaseId`=183, `terrainSwapMap`=659 WHERE `map`=648 AND `guid` IN (
392458, 392459, 392460, 392461, 392462, 392464, 392467, 392468, 392469, 392470, 392473, 392475, 392476, 392477,
392478, 392479, 392480, 392483, 392484, 392485, 392486, 392487, 392489, 392490, 392492, 392494, 392525, 392528);
UPDATE `gameobject` SET `PhaseId`=183, `terrainSwapMap`=659 WHERE `map`=648 AND `guid` IN (238868, 238869, 238870);
DELETE FROM `creature` WHERE `map`=648 AND `guid` IN (392481, 392491, 392493);
DELETE FROM `creature_addon` WHERE `guid` IN (392481, 392491, 392493);

-- Blastshadow the Brutemaster and Delicia Whipsnaps stand together, the point is the one of the quest marker
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid` IN (394500, 394501) AND `id` IN (39194, 39195);

-- Town-In-A-Box: Under Attack: the warriors who stood in the town come down the slope now, 32 of them are enough
DELETE FROM `creature` WHERE `id`=38531 AND `guid` IN (392943, 392945, 392946, 392948, 392949, 392954, 392956, 392957, 392958, 392962, 392963, 392964, 392971, 392977);
DELETE FROM `creature_addon` WHERE `guid` IN (392943, 392945, 392946, 392948, 392949, 392954, 392956, 392957, 392958, 392962, 392963, 392964, 392971, 392977);
UPDATE `creature` SET `position_x`=892.0, `position_y`=2228.0, `position_z`=33.96, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392901 AND `id`=38531;
UPDATE `creature` SET `position_x`=897.0, `position_y`=2228.0, `position_z`=30.17, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392902 AND `id`=38531;
UPDATE `creature` SET `position_x`=902.0, `position_y`=2228.0, `position_z`=29.68, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392904 AND `id`=38531;
UPDATE `creature` SET `position_x`=907.0, `position_y`=2228.0, `position_z`=28.94, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392905 AND `id`=38531;
UPDATE `creature` SET `position_x`=912.0, `position_y`=2228.0, `position_z`=28.19, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392906 AND `id`=38531;
UPDATE `creature` SET `position_x`=917.0, `position_y`=2228.0, `position_z`=27.70, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392907 AND `id`=38531;
UPDATE `creature` SET `position_x`=922.0, `position_y`=2228.0, `position_z`=26.98, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392908 AND `id`=38531;
UPDATE `creature` SET `position_x`=927.0, `position_y`=2228.0, `position_z`=26.62, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392910 AND `id`=38531;
UPDATE `creature` SET `position_x`=892.0, `position_y`=2236.0, `position_z`=26.89, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392911 AND `id`=38531;
UPDATE `creature` SET `position_x`=897.0, `position_y`=2236.0, `position_z`=23.79, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392913 AND `id`=38531;
UPDATE `creature` SET `position_x`=902.0, `position_y`=2236.0, `position_z`=24.50, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392914 AND `id`=38531;
UPDATE `creature` SET `position_x`=907.0, `position_y`=2236.0, `position_z`=25.16, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392915 AND `id`=38531;
UPDATE `creature` SET `position_x`=912.0, `position_y`=2236.0, `position_z`=24.37, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392916 AND `id`=38531;
UPDATE `creature` SET `position_x`=917.0, `position_y`=2236.0, `position_z`=24.00, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392917 AND `id`=38531;
UPDATE `creature` SET `position_x`=922.0, `position_y`=2236.0, `position_z`=23.52, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392918 AND `id`=38531;
UPDATE `creature` SET `position_x`=927.0, `position_y`=2236.0, `position_z`=23.44, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392920 AND `id`=38531;
UPDATE `creature` SET `position_x`=892.0, `position_y`=2244.0, `position_z`=20.39, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392921 AND `id`=38531;
UPDATE `creature` SET `position_x`=897.0, `position_y`=2244.0, `position_z`=20.83, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392922 AND `id`=38531;
UPDATE `creature` SET `position_x`=902.0, `position_y`=2244.0, `position_z`=21.44, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392923 AND `id`=38531;
UPDATE `creature` SET `position_x`=907.0, `position_y`=2244.0, `position_z`=21.58, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392924 AND `id`=38531;
UPDATE `creature` SET `position_x`=912.0, `position_y`=2244.0, `position_z`=21.18, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392925 AND `id`=38531;
UPDATE `creature` SET `position_x`=917.0, `position_y`=2244.0, `position_z`=21.07, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392926 AND `id`=38531;
UPDATE `creature` SET `position_x`=922.0, `position_y`=2244.0, `position_z`=21.61, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392928 AND `id`=38531;
UPDATE `creature` SET `position_x`=927.0, `position_y`=2244.0, `position_z`=21.41, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392929 AND `id`=38531;
UPDATE `creature` SET `position_x`=892.0, `position_y`=2252.0, `position_z`=18.20, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392930 AND `id`=38531;
UPDATE `creature` SET `position_x`=897.0, `position_y`=2252.0, `position_z`=18.73, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392931 AND `id`=38531;
UPDATE `creature` SET `position_x`=902.0, `position_y`=2252.0, `position_z`=19.01, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392932 AND `id`=38531;
UPDATE `creature` SET `position_x`=907.0, `position_y`=2252.0, `position_z`=18.99, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392934 AND `id`=38531;
UPDATE `creature` SET `position_x`=912.0, `position_y`=2252.0, `position_z`=18.82, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392935 AND `id`=38531;
UPDATE `creature` SET `position_x`=917.0, `position_y`=2252.0, `position_z`=18.91, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392937 AND `id`=38531;
UPDATE `creature` SET `position_x`=922.0, `position_y`=2252.0, `position_z`=19.52, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392938 AND `id`=38531;
UPDATE `creature` SET `position_x`=927.0, `position_y`=2252.0, `position_z`=19.24, `orientation`=1.5708, `spawntimesecs`=8, `MovementType`=0, `wander_distance`=0 WHERE `guid`=392941 AND `id`=38531;

-- Sassy at the Warchief's Lookout (Mine Disposal, the Goblin Way to The Warchief Wants You), the place is the quest marker
DELETE FROM `creature` WHERE `guid` BETWEEN 399300 AND 399320;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(399300, 38387, 648, 4720, 4912, 1, 183, 0, 659, 0, 1, 1627, 2729, 80.3, 3.4, 120, 0, 0, 1, 0, 0);

-- The Pride of Kezan: more fighters above the coast, the four known places are too few for ten kills
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(399301, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1900, 2885, 95, 0.0, 30, 0, 0, 1, 0, 0),
(399302, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 2011, 2935, 110, 0.9, 30, 0, 0, 1, 0, 0),
(399303, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1914, 3049, 125, 1.8, 30, 0, 0, 1, 0, 0),
(399304, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1820, 3040, 140, 2.7, 30, 0, 0, 1, 0, 0),
(399305, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1650, 3040, 120, 3.6, 30, 0, 0, 1, 0, 0),
(399306, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1582, 3032, 100, 4.5, 30, 0, 0, 1, 0, 0),
(399307, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1617, 2940, 115, 5.4, 30, 0, 0, 1, 0, 0),
(399308, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1700, 2930, 100, 0.1, 30, 0, 0, 1, 0, 0),
(399309, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1840, 2960, 150, 1.0, 30, 0, 0, 1, 0, 0),
(399310, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1960, 3000, 90, 1.9, 30, 0, 0, 1, 0, 0),
(399311, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1680, 2990, 155, 2.8, 30, 0, 0, 1, 0, 0),
(399312, 39039, 648, 4720, 4914, 1, 183, 0, 659, 0, 0, 1880, 3010, 75, 3.7, 30, 0, 0, 1, 0, 0);

-- ---------------------------------------------------------------------------
-- Vehicles without a vehicle id, the ids are the ones of the seats which fit to their spells
UPDATE `creature_template` SET `VehicleId`=628 WHERE `entry`=38318; -- Mechashark X-Steam
UPDATE `creature_template` SET `VehicleId`=653, `speed_run`=2 WHERE `entry`=38802; -- Super Booster Rocket Boots
UPDATE `creature_template` SET `VehicleId`=657 WHERE `entry`=38918; -- Flying Bomber (Old Friends)

-- ---------------------------------------------------------------------------
-- Scripts
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_cartel_member' WHERE `entry` IN (36471, 38122, 38381, 38387, 38441, 38517, 38647, 38738, 39065, 39066);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_hobart_grapplehammer' WHERE `entry`=38120;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_cartel_member' WHERE `entry`=38124;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_megs_dreadshredder' WHERE `entry`=38432;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_wild_clucker_egg' WHERE `entry`=38195;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_mechachicken' WHERE `entry`=38224;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_mechashark' WHERE `entry`=38318;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_naga_hatchling' WHERE `entry` IN (38412, 44578, 44579, 44580);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_naga_hatchling_follower' WHERE `entry` IN (44588, 44589, 44590, 44591);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_ace_with_hatchlings' WHERE `entry`=38455;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_faceless_of_the_deep' WHERE `entry`=38448;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (71170, 71857);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(71170, 'spell_lost_isles_remote_control_fireworks'),
(71857, 'spell_lost_isles_bilgewater_cartel_banner');

-- ---------------------------------------------------------------------------
-- Cluster Cluck: the cluckers can be clicked while the quest is open
UPDATE `creature_template` SET `npcflag`=`npcflag` | 16777216 WHERE `entry`=38111;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38111 AND `SourceEntry`=71170;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38111, 71170, 0, 0, 47, 0, 24671, 8, 0, 0, 0, 0, '', 'Wild Clucker - Remote Control Fireworks only while Cluster Cluck is open');
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=38111 AND `PhaseId`=180;

-- The Biggest Egg Ever: there is one Mechachicken, and the egg in the town is only seen during the short scene of Hobart
DELETE FROM `creature` WHERE `guid`=392661 AND `id`=38224;
DELETE FROM `creature_addon` WHERE `guid`=392661;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=392345 AND `id`=38224;
DELETE FROM `gameobject` WHERE `guid`=238915 AND `id`=202104;

-- A Goblin in Shark's Clothing: the shark appears at the controller. Bilgewater Cartel Represent: the banner replaces the one of the naga.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (71648, 71857);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 71648, 0, 0, 31, 0, 5, 202108, 0, 0, 0, 0, '', 'Mechashark X-Steam - at the Mechashark X-Steam Controller'),
(13, 1, 71857, 0, 0, 31, 0, 5, 202133, 0, 0, 0, 0, '', 'Bilgewater Cartel Banner - at the Naga Banner'),
(13, 2, 71857, 0, 0, 31, 0, 3, 23837, 0, 0, 0, 0, '', 'Bilgewater Cartel Banner - effect at the bunny of the Naga Banner');
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=36682 AND `PhaseId`=180;
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=202133;
UPDATE `creature` SET `spawntimesecs`=90 WHERE `map`=648 AND `PhaseId`=180 AND `id` IN (38359, 38360);

-- Irresistible Pool Pony, Surrender or Else!
UPDATE `creature_template` SET `unit_flags`=`unit_flags` & ~256 WHERE `entry`=38448;
UPDATE `creature` SET `spawntimesecs`=30 WHERE `map`=648 AND `PhaseId`=180 AND `id` IN (38412, 44578, 44579, 44580, 38448);

-- ---------------------------------------------------------------------------
-- Town-In-A-Box: Under Attack: the player takes the seat of the citizen, and the shot hits only the pygmies
DELETE FROM `vehicle_template_accessory` WHERE `entry`=38526 AND `accessory_entry`=38745;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=72207;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 72207, 0, 0, 31, 0, 3, 38531, 0, 0, 0, 0, '', 'Cannon Blast - Oomlot Warrior');
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_oomlot_warrior', `unit_flags`=`unit_flags` | 512 WHERE `entry`=38531;

-- Oomlot Village
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_oomlot_pygmy' WHERE `entry` IN (38574, 38575);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_goblin_captive' WHERE `entry`=38643;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_yngwie' WHERE `entry`=38696;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=181 AND `id` IN (38643, 38696);
UPDATE `creature` SET `spawntimesecs`=120 WHERE `map`=648 AND `PhaseId`=181 AND `id` IN (38574, 38575);
UPDATE `creature` SET `spawntimesecs`=120 WHERE `map`=648 AND `PhaseId`=181 AND `id`=38531 AND `position_y`<2200;

-- ---------------------------------------------------------------------------
-- Zombies vs. Super Booster Rocket Boots: the flames burn only the zombies
DELETE FROM `spell_script_names` WHERE `spell_id` IN (72891, 73066);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(72891, 'spell_lost_isles_super_booster_rocket_boots'),
(73066, 'spell_lost_isles_bootzooka');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=72886;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 72886, 0, 0, 31, 0, 3, 38753, 0, 0, 0, 0, '', 'Super Booster Rocket Boots flames - Goblin Zombie'),
(13, 1, 72886, 0, 1, 31, 0, 3, 38813, 0, 0, 0, 0, '', 'Super Booster Rocket Boots flames - Goblin Zombie (Gaahl)'),
(13, 1, 72886, 0, 2, 31, 0, 3, 38815, 0, 0, 0, 0, '', 'Super Booster Rocket Boots flames - Goblin Zombie (Malmo)'),
(13, 1, 72886, 0, 3, 31, 0, 3, 38816, 0, 0, 0, 0, '', 'Super Booster Rocket Boots flames - Goblin Zombie (Teloch)');
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_super_booster_rocket_boots' WHERE `entry`=38802;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_goblin_zombie' WHERE `entry`=38753;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=38753 AND `PhaseId`=182;

-- Three Little Pygmies, Rockin' Powder
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_oostan_witch_doctor' WHERE `entry` IN (38808, 38809, 38810);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=182 AND `id` IN (38808, 38809, 38810);
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=182 AND `id`=202351;

-- Rocket Boot Boost: the jump starts next to Coach Crosscheck
DELETE FROM `gameobject` WHERE `guid`=241300;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(241300, 202362, 648, 4720, 4720, 1, 182, 0, 661, 1463.27, 2044.97, 225.834, 0, 0, 0, 0, 1, 120, 255, 1);

-- The items of the quests are only there for those who need them
UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE `Item` IN (52035, 52346, 52347, 52349, 52483, 52530, 52531, 52559) AND `Entry` IN (38845, 39141, 39142, 39193, 39354, 39363, 39426);

-- Children of a Turtle God, Volcanoth!
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=182 AND `id` IN (38845, 38850, 38855);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_volcanoth' WHERE `entry`=38855;

-- Old Friends: the flying bomber
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_sassy_in_lair' WHERE `entry`=38928;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_flying_bomber' WHERE `entry`=38918;
UPDATE `creature_template` SET `npcflag`=`npcflag` | 16777216, `unit_flags`=`unit_flags` & ~33554432 WHERE `entry`=38929;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=38929;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(38929, 73105, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38929;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=73105;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38929, 73105, 0, 0, 47, 0, 25023, 10, 0, 0, 0, 0, '', 'Flying Bomber - only while Old Friends is open'),
(13, 1, 73105, 0, 0, 31, 0, 3, 38929, 0, 0, 0, 0, '', 'Summon Flying Bomber - at the bomber in the lair');

-- ---------------------------------------------------------------------------
-- Warchief's Lookout
UPDATE `creature_template` SET `VehicleId`=669 WHERE `entry`=39074; -- Pride of Kezan
UPDATE `creature_template` SET `VehicleId`=678 WHERE `entry`=39152; -- Bastia, a seat without control
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_pride_of_kezan' WHERE `entry`=39074;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_stealth_fighter' WHERE `entry`=39039;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_bastia' WHERE `entry`=39152;
DELETE FROM `spell_script_names` WHERE `spell_id`=73425;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73425, 'spell_lost_isles_satchel_of_grenades');
UPDATE `creature` SET `spawntimesecs`=30 WHERE `map`=648 AND `PhaseId`=183 AND `id` IN (39039, 39069);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=183 AND `id` IN (39141, 39142, 39143);
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `id`=202472;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (73430, 73477);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73430, 0, 0, 31, 0, 3, 39037, 0, 0, 0, 0, '', 'Summon Pride of Kezan - at the bomber at the lookout'),
(13, 1, 73477, 0, 0, 31, 0, 3, 39039, 0, 0, 0, 0, '', 'Wild Weasel Rockets - Gnomeregan Stealth Fighter');

-- Let's Ride: Kilag calls Bastia again for those who lost her on the way
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11166 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11166, 0, 0, 'Bastia, let''s ride!', 39204, 1, 1, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11166 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11166, 0, 0, 0, 47, 0, 25100, 10, 0, 0, 0, 0, '', 'Kilag Gorefang - Bastia, let''s ride! - only while Let''s Ride is open');

-- ---------------------------------------------------------------------------
-- Gallywix Labor Mine: Greely belongs to the player who woke her up, she is there again after a login
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_personal_greely' WHERE `entry`=39199;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_freed_friend' WHERE `entry` IN (39198, 39200, 39201);
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_blastshadow' WHERE `entry`=39194;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_delicia_whipsnaps' WHERE `entry`=39195;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_mine_cart' WHERE `entry`=39341;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_wild_mine_cart', `VehicleId`=686 WHERE `entry`=39329;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (73568, 73616, 73583, 73702);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73616, 'spell_lost_isles_greely_is_with_player'),
(73583, 'spell_lost_isles_kajacola_zero_one'),
(73702, 'spell_lost_isles_blastshadows_soulstone');
-- The clueless Greely and the three friends are only seen until they are free, then they follow the player (invisibility of the types 5, 7, 8 and 9)
DELETE FROM `spell_area` WHERE `spell` IN (73568, 73593, 73595, 73597, 73616);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(73568, 4923, 25023, 25110, 0, 0, 2, 3, 64, 43),
(73568, 4924, 25023, 25110, 0, 0, 2, 3, 64, 43),
(73568, 4951, 25023, 25110, 0, 0, 2, 3, 64, 43),
(73593, 4923, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73593, 4924, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73593, 4951, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73595, 4923, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73595, 4924, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73595, 4951, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73597, 4923, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73597, 4924, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73597, 4951, 25023, 25122, 0, 0, 2, 3, 64, 41),
(73616, 4923, 25110, 25125, 0, 0, 2, 3, 64, 43),
(73616, 4924, 25110, 25125, 0, 0, 2, 3, 64, 43),
(73616, 4951, 25110, 25125, 0, 0, 2, 3, 64, 43);
DELETE FROM `creature_addon` WHERE `guid` IN (394435, 394492, 394452, 394469);
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `cyclicSplinePathId`, `mount`, `StandState`, `AnimTier`, `VisFlags`, `SheathState`, `PvPFlags`, `emote`, `visibilityDistanceType`, `auras`) VALUES
(394435, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, '73617 68231'),
(394492, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, '73617 66403'),
(394452, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, '73617 66404'),
(394469, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, '73617 66405');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (73601, 73603, 73609, 73611);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73601, 0, 0, 31, 0, 3, 38441, 0, 0, 0, 0, '', 'Clear Their Heads: Summon Ace - at Ace'),
(13, 1, 73603, 0, 0, 31, 0, 3, 38124, 0, 0, 0, 0, '', 'Kaja''Cola Gives You IDEAS!: Summon Assistant Greely - at Assistant Greely'),
(13, 1, 73609, 0, 0, 31, 0, 3, 38647, 0, 0, 0, 0, '', 'Clear Their Heads: Summon Izzy - at Izzy'),
(13, 1, 73611, 0, 0, 31, 0, 3, 38746, 0, 0, 0, 0, '', 'Clear Their Heads: Summon Gobber - at Gobber');

UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE `Entry`=39193 AND `Item`=52484;
UPDATE `creature` SET `spawntimesecs`=20 WHERE `map`=648 AND `PhaseId`=183 AND `id` IN (38409, 38441, 38647, 38745, 38746);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=183 AND `id` IN (39193, 39194, 39195);
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=183 AND `id` IN (202552, 202553, 202554);
-- The soulstone lies on the ground when Blastshadow is dead
DELETE FROM `gameobject` WHERE `map`=648 AND `id`=202574 AND `guid` IN (239207, 239211, 239212);

-- Wild Mine Cart Ride
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=73746;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73746, 0, 0, 31, 0, 3, 39341, 0, 0, 0, 0, '', 'Summon Mine Cart - at the Mine Cart');

-- They hand out the rocket boots and the uniform again
UPDATE `creature_template` SET `npcflag`=`npcflag` | 1 WHERE `entry` IN (38124, 38738, 39066);

-- Gobber carries the bank of the player
UPDATE `gossip_menu_option` SET `OptionType`=9, `OptionNpcflag`=131072 WHERE `MenuID`=10722 AND `OptionID`=0;

-- ---------------------------------------------------------------------------
-- Bilgewater Lumber Yard and KTC Oil Platform
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_chip_endale' WHERE `entry`=39363;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_candy_cane' WHERE `entry`=39426;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_oil_explosion_controller' WHERE `entry`=39383;
UPDATE `gameobject_template` SET `ScriptName`='go_lost_isles_big_red_button' WHERE `entry`=205061;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=39363 AND `Item`=52531;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=184 AND `id` IN (39354, 39376);
UPDATE `creature` SET `spawntimesecs`=30 WHERE `map`=648 AND `PhaseId`=184 AND `id` IN (39363, 39426);
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `map`=648 AND `PhaseId`=184 AND `id` IN (202607, 202608);
DELETE FROM `creature_addon` WHERE `guid`=394604; -- Chip Endale had the aura of a skill for all time
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (73890, 73891, 73904);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73890, 0, 0, 31, 0, 3, 23837, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 02 - ELM General Purpose Bunny'),
(13, 1, 73890, 0, 1, 31, 0, 3, 33765, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 02 - ELM General Purpose Bunny (scale x2)'),
(13, 1, 73890, 0, 2, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 02 - ELM General Purpose Bunny Gigantic (scale x2)'),
(13, 1, 73891, 0, 0, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 03 - ELM General Purpose Bunny Gigantic (scale x2)'),
(13, 1, 73904, 0, 0, 31, 0, 3, 23837, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 01 - ELM General Purpose Bunny'),
(13, 1, 73904, 0, 1, 31, 0, 3, 33765, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 01 - ELM General Purpose Bunny (scale x2)'),
(13, 1, 73904, 0, 2, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosion 01 - ELM General Purpose Bunny Gigantic (scale x2)');
-- The platform burns only for those who pressed the button
DELETE FROM `gameobject_addon` WHERE `guid` BETWEEN 239270 AND 239332;
INSERT INTO `gameobject_addon` (`guid`, `parent_rotation0`, `parent_rotation1`, `parent_rotation2`, `parent_rotation3`, `invisibilityType`, `invisibilityValue`) VALUES
(239270, 0, 0, 0, 1, 4, 1),
(239271, 0, 0, 0, 1, 4, 1),
(239272, 0, 0, 0, 1, 4, 1),
(239273, 0, 0, 0, 1, 4, 1),
(239274, 0, 0, 0, 1, 4, 1),
(239275, 0, 0, 0, 1, 4, 1),
(239276, 0, 0, 0, 1, 4, 1),
(239277, 0, 0, 0, 1, 4, 1),
(239278, 0, 0, 0, 1, 4, 1),
(239279, 0, 0, 0, 1, 4, 1),
(239280, 0, 0, 0, 1, 4, 1),
(239281, 0, 0, 0, 1, 4, 1),
(239282, 0, 0, 0, 1, 4, 1),
(239283, 0, 0, 0, 1, 4, 1),
(239284, 0, 0, 0, 1, 4, 1),
(239285, 0, 0, 0, 1, 4, 1),
(239286, 0, 0, 0, 1, 4, 1),
(239287, 0, 0, 0, 1, 4, 1),
(239288, 0, 0, 0, 1, 4, 1),
(239289, 0, 0, 0, 1, 4, 1),
(239290, 0, 0, 0, 1, 4, 1),
(239291, 0, 0, 0, 1, 4, 1),
(239292, 0, 0, 0, 1, 4, 1),
(239293, 0, 0, 0, 1, 4, 1),
(239294, 0, 0, 0, 1, 4, 1),
(239295, 0, 0, 0, 1, 4, 1),
(239296, 0, 0, 0, 1, 4, 1),
(239297, 0, 0, 0, 1, 4, 1),
(239298, 0, 0, 0, 1, 4, 1),
(239299, 0, 0, 0, 1, 4, 1),
(239300, 0, 0, 0, 1, 4, 1),
(239301, 0, 0, 0, 1, 4, 1),
(239302, 0, 0, 0, 1, 4, 1),
(239303, 0, 0, 0, 1, 4, 1),
(239304, 0, 0, 0, 1, 4, 1),
(239305, 0, 0, 0, 1, 4, 1),
(239306, 0, 0, 0, 1, 4, 1),
(239307, 0, 0, 0, 1, 4, 1),
(239308, 0, 0, 0, 1, 4, 1),
(239309, 0, 0, 0, 1, 4, 1),
(239310, 0, 0, 0, 1, 4, 1),
(239311, 0, 0, 0, 1, 4, 1),
(239312, 0, 0, 0, 1, 4, 1),
(239313, 0, 0, 0, 1, 4, 1),
(239314, 0, 0, 0, 1, 4, 1),
(239315, 0, 0, 0, 1, 4, 1),
(239316, 0, 0, 0, 1, 4, 1),
(239317, 0, 0, 0, 1, 4, 1),
(239318, 0, 0, 0, 1, 4, 1),
(239319, 0, 0, 0, 1, 4, 1),
(239320, 0, 0, 0, 1, 4, 1),
(239321, 0, 0, 0, 1, 4, 1),
(239322, 0, 0, 0, 1, 4, 1),
(239323, 0, 0, 0, 1, 4, 1),
(239324, 0, 0, 0, 1, 4, 1),
(239325, 0, 0, 0, 1, 4, 1),
(239326, 0, 0, 0, 1, 4, 1),
(239327, 0, 0, 0, 1, 4, 1),
(239328, 0, 0, 0, 1, 4, 1),
(239329, 0, 0, 0, 1, 4, 1),
(239330, 0, 0, 0, 1, 4, 1),
(239331, 0, 0, 0, 1, 4, 1),
(239332, 0, 0, 0, 1, 4, 1);
-- (these auras are only allowed in some of the subareas)
DELETE FROM `spell_area` WHERE `spell` IN (73893, 73993);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(73893, 4785, 25207, 25265, 0, 0, 2, 3, 66, 1),
(73893, 4951, 25207, 25265, 0, 0, 2, 3, 66, 1),
(73893, 4952, 25207, 25265, 0, 0, 2, 3, 66, 1),
(73893, 4954, 25207, 25265, 0, 0, 2, 3, 66, 1),
(73893, 4958, 25207, 25265, 0, 0, 2, 3, 66, 1),
(73993, 4956, 25251, 25265, 0, 0, 2, 3, 10, 1);

-- ---------------------------------------------------------------------------
-- The Slave Pits
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_unfinished_uniform', `VehicleId`=696 WHERE `entry`=47956;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_captured_goblin', `npcflag`=`npcflag` | 16777216 WHERE `entry`=39456;
UPDATE `creature` SET `spawntimesecs`=20 WHERE `map`=648 AND `PhaseId`=184 AND `id`=39456;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (39456, 39592);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 39456, 73947, 0, 0, 47, 0, 25214, 8, 0, 0, 0, 0, '', 'Captured Goblin - only while Escape Velocity is open'),
(18, 39592, 73991, 0, 0, 47, 0, 25251, 10, 0, 0, 0, 0, '', 'Ultimate Footbomb Uniform - only while Final Confrontation is open');

-- Final Confrontation
UPDATE `creature_template` SET `npcflag`=`npcflag` | 16777216 WHERE `entry`=39592;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_ultimate_uniform', `VehicleId`=696 WHERE `entry`=39598;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_trade_prince_gallywix' WHERE `entry`=39582;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_thrall_docks' WHERE `entry`=39594;
UPDATE `creature` SET `spawntimesecs`=30 WHERE `map`=648 AND `PhaseId`=184 AND `id` IN (39582, 39589, 39591, 39594);
DELETE FROM `creature_addon` WHERE `guid`=394714; -- Trade Prince Gallywix had the auras of his skills for all time
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (73991, 74031);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73991, 0, 0, 31, 0, 3, 39592, 0, 0, 0, 0, '', 'Summon Ultimate Footbomb Uniform - at the uniform in the workshop'),
(13, 1, 74031, 0, 0, 31, 0, 3, 39610, 0, 0, 0, 0, '', 'Summon Battleworg - at the battleworg of the Kor''kron Loyalist');

-- ---------------------------------------------------------------------------
-- Message for Garrosh
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_korkron_loyalist' WHERE `entry`=39609;
UPDATE `creature_template` SET `ScriptName`='npc_lost_isles_battleworg', `VehicleId`=678 WHERE `entry`=39611; -- a seat without control

-- ---------------------------------------------------------------------------
-- Official lines (broadcast_text) which were not assigned to their speakers yet
DELETE FROM `creature_text` WHERE (`CreatureID`, `GroupID`, `ID`) IN (
(38318, 0, 0), (38318, 1, 0), (38455, 0, 0), (38455, 1, 0), (38455, 1, 1), (38455, 1, 2), (38455, 1, 3), (38455, 1, 4),
(38455, 1, 5), (38455, 1, 6), (38455, 1, 7), (38455, 2, 0), (38455, 3, 0), (38928, 0, 0), (38869, 0, 0), (38869, 1, 0),
(38869, 2, 0), (38869, 3, 0), (38869, 4, 0), (38869, 5, 0), (38869, 6, 0), (38869, 7, 0), (39598, 0, 0));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38318, 0, 0, 'Return to the Dire Strait or the Mechashark X-Steam will mysteriously fall apart.', 42, 0, 100, 0, 0, 0, 0, 38282, 0, 'Mechashark X-Steam'),
(38318, 1, 0, 'Use the Mechashark\'s REPAIR!', 42, 0, 100, 0, 0, 0, 0, 40146, 0, 'Mechashark X-Steam'),
(38455, 0, 0, 'I got these little hellions on a short leash, $n. The naga won\'t attack us while we have their hatchlings.', 12, 0, 100, 0, 0, 0, 0, 38356, 0, 'Ace'),
(38455, 1, 0, 'Out of our way, or your hatchlings get it!', 14, 0, 100, 0, 0, 0, 0, 38373, 0, 'Ace'),
(38455, 1, 1, 'You naga keep your distance. We\'re not kidding around here!', 14, 0, 100, 0, 0, 0, 0, 38374, 0, 'Ace'),
(38455, 1, 2, 'We\'ve got your hatchlings. You better not attack us if you know what\'s good for you!', 14, 0, 100, 0, 0, 0, 0, 38375, 0, 'Ace'),
(38455, 1, 3, 'Prepare to surrender to the Bilgewater Cartel!', 14, 0, 100, 0, 0, 0, 0, 38376, 0, 'Ace'),
(38455, 1, 4, 'We know you were getting ready to attack us. You brought this on yourselves.', 14, 0, 100, 0, 0, 0, 0, 38377, 0, 'Ace'),
(38455, 1, 5, 'Nobody make any sudden movements! We\'ll just negotiate your surrender and leave peaceably.', 14, 0, 100, 0, 0, 0, 0, 38378, 0, 'Ace'),
(38455, 1, 6, 'We\'re planning on having a special naga appreciation sale after your surrender is all wrapped up.  Thirty percent off most goods we have in stock. Red light savings on Kaldorei artifacts today only!', 14, 0, 100, 0, 0, 0, 0, 38379, 0, 'Ace'),
(38455, 1, 7, 'We don\'t want any trouble. Just keep our path clear and everything will be fine. Nobody needs to get hurt. Especially me!', 14, 0, 100, 0, 0, 0, 0, 38380, 0, 'Ace'),
(38455, 2, 0, 'You ready to make their leader surrender, $g buddy : lady;? Okay, here we go.', 12, 0, 100, 0, 0, 0, 0, 38357, 0, 'Ace'),
(38455, 3, 0, 'Um, dude, this does not look good. I\'m out of here!', 12, 0, 100, 0, 0, 0, 0, 38358, 0, 'Ace'),
(38928, 0, 0, '$n, come on! Get over here!!!', 14, 0, 100, 5, 0, 0, 0, 38908, 0, 'Sassy Hardwrench'),
(38869, 0, 0, 'Hang on, $n! We have to get out of here, NOW!', 14, 0, 100, 0, 0, 0, 0, 38874, 0, 'Sassy Hardwrench'),
(38869, 1, 0, 'OH MY GOSH! BEHIND YOU!!!', 14, 0, 100, 0, 0, 0, 0, 38943, 0, 'Sassy Hardwrench'),
(38869, 2, 0, 'WE\'RE ON FIRE!', 14, 0, 100, 0, 0, 0, 0, 38955, 0, 'Sassy Hardwrench'),
(38869, 3, 0, 'YEEEEEEEEEEE HAAAAAAAAAAAA!!!', 14, 0, 100, 0, 0, 0, 0, 38958, 0, 'Sassy Hardwrench'),
(38869, 4, 0, 'We\'re coming up on the Town-In-A-Box now...', 12, 0, 100, 0, 0, 0, 0, 38970, 0, 'Sassy Hardwrench'),
(38869, 5, 0, 'Oh no! Where is everyone? I dropped them off here!', 12, 0, 100, 0, 0, 0, 0, 38971, 0, 'Sassy Hardwrench'),
(38869, 6, 0, 'Get in the back seat. We\'re getting out of here. I know where our old friends, the orcs, are!', 12, 0, 100, 0, 0, 0, 0, 38973, 0, 'Sassy Hardwrench'),
(38869, 7, 0, 'First Kezan and now here. We are toast if we don\'t find a way off of this island soon!', 12, 0, 100, 0, 0, 0, 0, 38992, 0, 'Sassy Hardwrench'),
(39598, 0, 0, 'Return to the Slave Pits or the Gallywix Docks, or forfeit your footbomb uniform!', 42, 0, 100, 0, 0, 0, 0, 39579, 0, 'Ultimate Footbomb Uniform');
