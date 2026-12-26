-- Quests inside the dungeons of Outland, Northrend and the Throne of the Tides that nobody could take, fulfil or hand in
-- Creature guids 473400-473599, gameobject guids 472350-472399, spawn groups 560-573

-- ################ Quest givers and enders ################
-- The map part of the quests marks where each person takes the quests back; direction towards the entrance, height 0.08 above the floor as with the recorded spawns.
-- ESTIMATE in a line: no source for the place, the person was put next to the marked one.
-- All persons can be neither attacked nor drawn into fights (unit flags 256 and 512).
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 473400 AND 473599;
DELETE FROM `creature` WHERE `guid` BETWEEN 473400 AND 473599;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `npcflag`, `unit_flags`) VALUES
(473400, 56072, 575, 1196, 1196, 3, 1, 169, 571, -334, 110.22, 0.57, 300, NULL, 768), -- Image of Argent Confessor Paletress, Utgarde Pinnacle, behind the entrance
(473401, 54606, 543, 3562, 3562, 3, 1, 169, -1347.5, 1653, 68.90, 4.11, 300, NULL, 768), -- Stone Guard Stok'ton, Hellfire Ramparts, entrance (Horde)
(473402, 54603, 543, 3562, 3562, 3, 1, 169, -1350, 1653.5, 68.85, 4.29, 300, NULL, 768), -- Advance Scout Chadwick, Hellfire Ramparts, entrance (Alliance)
(473403, 54636, 542, 3713, 3713, 3, 1, 169, 0, -16, -42.58, 1.65, 300, NULL, 768), -- Caza'rez, Blood Furnace, entrance (Horde)
(473404, 54629, 542, 3713, 3713, 3, 1, 169, -0.5, -14, -42.72, 1.64, 300, NULL, 768), -- Gunny, Blood Furnace, entrance (Alliance)
(473405, 54931, 540, 3714, 3714, 3, 1, 169, -10, 7, -13.13, 3.85, 300, NULL, 768), -- Stone Guard Stok'ton, Shattered Halls, entrance (Horde)
(473406, 54932, 540, 3714, 3714, 3, 1, 169, -8.5, 9.5, -13.12, 3.83, 300, NULL, 768), -- Caza'rez, Shattered Halls, wounded beside Stok'ton (Horde), ESTIMATE
(473407, 54933, 540, 3714, 3714, 3, 1, 169, -10, 7, -13.13, 3.85, 300, NULL, 768), -- Advance Scout Chadwick, Shattered Halls, entrance (Alliance)
(473408, 54934, 540, 3714, 3714, 3, 1, 169, -8.5, 9.5, -13.12, 3.83, 300, NULL, 768), -- Gunny, Shattered Halls, wounded beside Chadwick (Alliance), ESTIMATE
(473409, 55136, 540, 3714, 3714, 3, 1, 169, 229.5, -84.5, 5.02, 1.51, 300, NULL, 768), -- Stone Guard Stok'ton, Shattered Halls, after the death of Kargath (Horde)
(473410, 55138, 540, 3714, 3714, 3, 1, 169, 229.5, -84.5, 5.02, 1.51, 300, NULL, 768), -- Advance Scout Chadwick, Shattered Halls, after the death of Kargath (Alliance)
(473411, 54848, 545, 3715, 3715, 3, 1, 169, -3, 2, -4.23, 2.84, 300, NULL, 768), -- Watcher Jhang, Steamvault, entrance
(473412, 54849, 545, 3715, 3715, 3, 1, 169, 5, 5, -3.89, 3.10, 300, NULL, 768), -- Naturalist Bite, Steamvault, entrance
(473413, 54851, 545, 3715, 3715, 3, 1, 169, 2, -2, -4.03, 2.72, 300, NULL, 768), -- Windcaller Claw, Steamvault, entrance
(473414, 54674, 546, 3716, 3716, 3, 1, 169, 33.5, -42, -2.66, 2.28, 300, NULL, 768), -- T'shu, Underbog, entrance
(473415, 54675, 546, 3716, 3716, 3, 1, 169, 33, -39.5, -2.66, 2.34, 300, NULL, 768), -- Watcher Jhang, Underbog, entrance
(473416, 54678, 546, 3716, 3716, 3, 1, 169, 40, -37, -2.67, 2.61, 300, NULL, 768), -- Naturalist Bite, Underbog, entrance
(473417, 54667, 547, 3717, 3717, 3, 1, 169, 125, -109, -0.74, 4.54, 300, NULL, 768), -- Watcher Jhang, Slave Pens, entrance
(473418, 54668, 547, 3717, 3717, 3, 1, 169, 126, -113, -1.04, 4.38, 300, NULL, 768), -- Nahuud, Slave Pens, entrance
(473419, 54890, 555, 3789, 3789, 3, 1, 169, -19, 0, -1.05, 6.27, 300, NULL, 768), -- Field Commander Mahfuun, Shadow Labyrinth, entrance
(473420, 54891, 555, 3789, 3789, 3, 1, 169, -16.5, -2.5, -1.05, 0.25, 300, NULL, 768), -- Spy Grik'tha, Shadow Labyrinth, entrance
(473421, 54725, 558, 3790, 3790, 3, 1, 169, -1, 0, -0.04, 3.14, 300, NULL, 768), -- Draenei Spirit, Auchenai Crypts, entrance
(473422, 54698, 558, 3790, 3790, 3, 1, 169, 240, -204, 26.67, 3.14, 300, NULL, 768), -- Tormented Soulpriest, Auchenai Crypts, on the way to Shirrak
(473423, 54840, 556, 3791, 3791, 3, 1, 169, 5.5, 4, 0.09, 4.11, 300, NULL, 768), -- Isfar, Sethekk Halls, entrance
(473424, 54847, 556, 3791, 3791, 3, 1, 169, -145, 215, 0.09, 5.14, 300, NULL, 768), -- Dealer Vijaad, Sethekk Halls, room of Darkweaver Syth, after his death
(473425, 54692, 557, 3792, 3792, 3, 1, 169, -17, -6, -0.87, 0.52, 300, NULL, 768), -- Artificer Morphalius, Mana-Tombs, entrance
(473426, 54694, 557, 3792, 3792, 3, 1, 169, -17, 8, -0.87, 5.76, 300, NULL, 768), -- Mamdy the "Ologist", Mana-Tombs, entrance
(473427, 55677, 600, 4196, 4196, 3, 1, 169, -526, -527, 11.09, 1.34, 300, NULL, 768), -- Kurzel, Drak'Tharon Keep, entrance
(473428, 58149, 600, 4196, 4196, 3, 1, 169, -512, -505, 11.11, 1.88, 300, NULL, 768), -- Image of Drakuru, Drak'Tharon Keep, entrance, ESTIMATE
(473429, 55835, 599, 4264, 4264, 3, 1, 169, 1155, 798, 196.02, 1.65, 300, NULL, 768), -- Kaldir Ironbane, Halls of Stone, entrance
(473430, 56027, 602, 4272, 4272, 3, 1, 169, 1332, 217, 53.48, 1.59, 300, NULL, 768), -- Stormherald Eljrrin, Halls of Lightning, entrance
(473431, 56027, 602, 4272, 4272, 3, 1, 169, 1132.5, 32, 58.42, 0.07, 300, NULL, 768), -- Stormherald Eljrrin, Halls of Lightning, after the death of Loken
(473432, 55564, 601, 4277, 4277, 3, 1, 169, 441, 774, 827.71, 2.53, 300, NULL, 768), -- Reclaimer A'zak, Azjol-Nerub, entrance
(473433, 55564, 601, 4277, 4277, 3, 1, 169, 551, 337, 240.90, 4.71, 300, NULL, 768), -- Reclaimer A'zak, Azjol-Nerub, after the death of Anub'arak
(473434, 55738, 604, 4416, 4416, 3, 1, 169, 1860, 646, 176.76, 5.69, 300, NULL, 768), -- Tol'mar, Gundrak, southern entrance
(473435, 55737, 604, 4416, 4416, 3, 1, 169, 1857, 834, 176.76, 0.70, 300, NULL, 768), -- Chronicler Bah'Kini, Gundrak, northern entrance
(473436, 55738, 604, 4416, 4416, 3, 1, 169, 1947, 665, 135.30, 1.96, 300, NULL, 768), -- Tol'mar, Gundrak, southern exit, after the death of Gal'darah
(473437, 55737, 604, 4416, 4416, 3, 1, 169, 1948, 821, 135.36, 4.31, 300, NULL, 768), -- Chronicler Bah'Kini, Gundrak, northern exit, after the death of Gal'darah
(473438, 55658, 619, 4494, 4494, 3, 1, 169, 378, -1082, 47.81, 3.70, 300, NULL, 768), -- Seer Ixit, Ahn'kahet, entrance
(473439, 50272, 643, 5004, 5004, 3, 1, 169, -616.8, 808.8, 245.25, 3.26, 300, NULL, NULL); -- Legionnaire Nazgrim, Throne of the Tides, entrance (Horde), the place of Captain Taylor
-- ESTIMATE: the two wounded officers of the Shattered Halls sit on the floor
INSERT INTO `creature_addon` (`guid`, `StandState`, `SheathState`) VALUES
(473406, 1, 0),
(473408, 1, 0);

-- ################ Who stands there for whom, and when ################
-- One side only (flags 5: Alliance, 9: Horde), and persons who come after a boss is dead (state 8)
DELETE FROM `spawn_group_template` WHERE `groupId` BETWEEN 560 AND 573;
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(560, 'Hellfire Ramparts - Alliance Quest Givers', 4),
(561, 'Hellfire Ramparts - Horde Quest Givers', 4),
(562, 'Blood Furnace - Alliance Quest Givers', 4),
(563, 'Blood Furnace - Horde Quest Givers', 4),
(564, 'Shattered Halls - Alliance Quest Givers', 4),
(565, 'Shattered Halls - Horde Quest Givers', 4),
(566, 'Shattered Halls - Kargath Dead - Alliance Quest Enders', 4),
(567, 'Shattered Halls - Kargath Dead - Horde Quest Enders', 4),
(568, 'Sethekk Halls - Darkweaver Syth Dead - Dealer Vijaad', 4),
(569, 'Halls of Lightning - Loken Dead - Stormherald Eljrrin', 4),
(570, 'Azjol-Nerub - Anub''arak Dead - Reclaimer A''zak', 4),
(571, 'Throne of the Tides - Alliance Quest Givers', 4),
(572, 'Throne of the Tides - Horde Quest Givers', 4),
(573, 'Gundrak - Gal''darah Dead - Quest Enders', 4);
DELETE FROM `instance_spawn_groups` WHERE `spawnGroupId` BETWEEN 560 AND 573;
INSERT INTO `instance_spawn_groups` (`instanceMapId`, `bossStateId`, `bossStates`, `spawnGroupId`, `flags`) VALUES
(543, 0, 31, 560, 5),
(543, 0, 31, 561, 9),
(542, 0, 31, 562, 5),
(542, 0, 31, 563, 9),
(540, 0, 31, 564, 5),
(540, 0, 31, 565, 9),
(540, 2, 8, 566, 5),
(540, 2, 8, 567, 9),
(556, 0, 8, 568, 1),
(602, 3, 8, 569, 1),
(601, 2, 8, 570, 1),
(643, 0, 31, 571, 5),
(643, 0, 31, 572, 9),
(604, 3, 8, 573, 1);
DELETE FROM `spawn_group` WHERE `groupId` BETWEEN 560 AND 573;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(560, 0, 473402),
(560, 1, 472361),
(560, 1, 472362),
(560, 1, 472363),
(560, 1, 472364),
(560, 1, 472365),
(560, 1, 472366),
(560, 1, 472367),
(560, 1, 472368),
(560, 1, 472369),
(560, 1, 472370),
(560, 1, 472371),
(561, 0, 473401),
(561, 1, 472350),
(561, 1, 472351),
(561, 1, 472352),
(561, 1, 472353),
(561, 1, 472354),
(561, 1, 472355),
(561, 1, 472356),
(561, 1, 472357),
(561, 1, 472358),
(561, 1, 472359),
(561, 1, 472360),
(562, 0, 473404),
(563, 0, 473403),
(564, 0, 473407),
(564, 0, 473408),
(565, 0, 473405),
(565, 0, 473406),
(566, 0, 473410),
(567, 0, 473409),
(568, 0, 473424),
(569, 0, 473431),
(570, 0, 473433),
(571, 0, 254923),
(572, 0, 473439),
(573, 0, 473436),
(573, 0, 473437);

-- ################ 29593 / 29594 Hitting Them Where It Hurts, 29649 How to Save a Life, 29650 Fel Ember ################
-- The Hellfire Supplies stood nowhere, 3 are needed. The two versions belong to the quests of the two sides.
-- ESTIMATE: the map part of the quests marks areas around the fel orc camps, the objects lie on the floor inside of these areas.
-- One pile serves one player only and a group of five needs 15, therefore they come back after 3 minutes like the tablets in Gundrak.
-- The Grand Warlock's Amulet (Grand Warlock Nethekurse) makes the ember only beside a Fel Brazier (spell focus 1376), and none was placed.
-- They stand at the two purple braziers beside his throne. Their model is unknown to the client, the object loads only without one.
UPDATE `gameobject_template` SET `displayId`=0 WHERE `entry`=181679 AND `displayId`=1287;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472350 AND 472399;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(472350, 209347, 543, 3562, 3562, 3, 1, 169, -1236, 1607, 68.45, 0, 0.0000000, 1.0000000, 180, 100, 1),
(472351, 209347, 543, 3562, 3562, 3, 1, 169, -1244, 1632, 68.50, 0.9, 0.4349655, 0.9004471, 180, 100, 1),
(472352, 209347, 543, 3562, 3562, 3, 1, 169, -1295, 1514, 68.59, 1.8, 0.7833269, 0.6216100, 180, 100, 1),
(472353, 209347, 543, 3562, 3562, 3, 1, 169, -1260, 1563, 68.66, 2.7, 0.9757234, 0.2190067, 180, 100, 1),
(472354, 209347, 543, 3562, 3562, 3, 1, 169, -1258, 1464, 68.59, 3.6, 0.9738476, -0.2272021, 180, 100, 1),
(472355, 209347, 543, 3562, 3562, 3, 1, 169, -1278, 1498, 68.57, 4.5, 0.7780732, -0.6281736, 180, 100, 1),
(472356, 209347, 543, 3562, 3562, 3, 1, 169, -1181, 1521, 68.46, 5.4, 0.4273799, -0.9040721, 180, 100, 1),
(472357, 209347, 543, 3562, 3562, 3, 1, 169, -1175, 1458, 68.43, 0.02, 0.0099998, 0.9999500, 180, 100, 1),
(472358, 209347, 543, 3562, 3562, 3, 1, 169, -1313, 1601, 91.75, 0.92, 0.4439481, 0.8960525, 180, 100, 1),
(472359, 209347, 543, 3562, 3562, 3, 1, 169, -1291, 1632, 91.75, 1.82, 0.7895037, 0.6137457, 180, 100, 1),
(472360, 209347, 543, 3562, 3562, 3, 1, 169, -1270, 1662, 68.85, 2.72, 0.9778646, 0.2092387, 180, 100, 1),
(472361, 209348, 543, 3562, 3562, 3, 1, 169, -1236, 1607, 68.45, 0, 0.0000000, 1.0000000, 180, 100, 1),
(472362, 209348, 543, 3562, 3562, 3, 1, 169, -1244, 1632, 68.50, 0.9, 0.4349655, 0.9004471, 180, 100, 1),
(472363, 209348, 543, 3562, 3562, 3, 1, 169, -1295, 1514, 68.59, 1.8, 0.7833269, 0.6216100, 180, 100, 1),
(472364, 209348, 543, 3562, 3562, 3, 1, 169, -1260, 1563, 68.66, 2.7, 0.9757234, 0.2190067, 180, 100, 1),
(472365, 209348, 543, 3562, 3562, 3, 1, 169, -1258, 1464, 68.59, 3.6, 0.9738476, -0.2272021, 180, 100, 1),
(472366, 209348, 543, 3562, 3562, 3, 1, 169, -1278, 1498, 68.57, 4.5, 0.7780732, -0.6281736, 180, 100, 1),
(472367, 209348, 543, 3562, 3562, 3, 1, 169, -1181, 1521, 68.46, 5.4, 0.4273799, -0.9040721, 180, 100, 1),
(472368, 209348, 543, 3562, 3562, 3, 1, 169, -1175, 1458, 68.43, 0.02, 0.0099998, 0.9999500, 180, 100, 1),
(472369, 209348, 543, 3562, 3562, 3, 1, 169, -1313, 1601, 91.75, 0.92, 0.4439481, 0.8960525, 180, 100, 1),
(472370, 209348, 543, 3562, 3562, 3, 1, 169, -1291, 1632, 91.75, 1.82, 0.7895037, 0.6137457, 180, 100, 1),
(472371, 209348, 543, 3562, 3562, 3, 1, 169, -1270, 1662, 68.85, 2.72, 0.9778646, 0.2092387, 180, 100, 1),
(472372, 181679, 540, 3714, 3714, 3, 1, 169, 169.3, 291.3, -8.05, 0, 0.0000000, 1.0000000, 300, 100, 1),
(472373, 181679, 540, 3714, 3714, 3, 1, 169, 188, 291.3, -8.09, 0, 0.0000000, 1.0000000, 300, 100, 1);

-- ################ Quest items without a source ################
-- 29535, 29538 Make Them Bleed; 29655 A Very Special Cloth; 29656 O'mrogg's Warcloth; 29614 Containment is Key; 29565 The Heart of the Matter;
-- 29607 Eyes of Desire; 29574 Intriguing Specimens; 29828 What the Scourge Dred; 29848 The Forlorn Watcher; 29811 The Gatewatcher's Talisman
DELETE FROM `creature_loot_template` WHERE `Entry`=17381 AND `Item`=73200;
DELETE FROM `creature_loot_template` WHERE `Entry`=18621 AND `Item`=73200;
DELETE FROM `creature_loot_template` WHERE `Entry`=16809 AND `Item`=72597;
DELETE FROM `creature_loot_template` WHERE `Entry`=20596 AND `Item`=72597;
DELETE FROM `creature_loot_template` WHERE `Entry`=17796 AND `Item`=72574;
DELETE FROM `creature_loot_template` WHERE `Entry`=20630 AND `Item`=72574;
DELETE FROM `creature_loot_template` WHERE `Entry`=17991 AND `Item`=72118;
DELETE FROM `creature_loot_template` WHERE `Entry`=19895 AND `Item`=72118;
DELETE FROM `creature_loot_template` WHERE `Entry`=17942 AND `Item`=72119;
DELETE FROM `creature_loot_template` WHERE `Entry`=19894 AND `Item`=72119;
DELETE FROM `creature_loot_template` WHERE `Entry`=19428 AND `Item`=72480;
DELETE FROM `creature_loot_template` WHERE `Entry`=20267 AND `Item`=72126;
DELETE FROM `creature_loot_template` WHERE `Entry`=18343 AND `Item`=72127;
DELETE FROM `creature_loot_template` WHERE `Entry`=20268 AND `Item`=72127;
DELETE FROM `creature_loot_template` WHERE `Entry`=27483 AND `Item`=74755;
DELETE FROM `creature_loot_template` WHERE `Entry`=31349 AND `Item`=74755;
DELETE FROM `creature_loot_template` WHERE `Entry`=27975 AND `Item`=74830;
DELETE FROM `creature_loot_template` WHERE `Entry`=31384 AND `Item`=74830;
DELETE FROM `creature_loot_template` WHERE `Entry`=28684 AND `Item`=74616;
DELETE FROM `creature_loot_template` WHERE `Entry`=31612 AND `Item`=74616;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(17381, 73200, 0, 100, 1, 0, 1, 0, 1, 1, 'The Maker - Fel Infusion Rod'),
(18621, 73200, 0, 100, 1, 0, 1, 0, 1, 1, 'The Maker (heroic) - Fel Infusion Rod'),
(16809, 72597, 0, 100, 1, 0, 1, 0, 1, 1, 'Warbringer O''mrogg - O''mrogg''s Warcloth'),
(20596, 72597, 0, 100, 1, 0, 1, 0, 1, 1, 'Warbringer O''mrogg (heroic) - O''mrogg''s Warcloth'),
(17796, 72574, 0, 100, 1, 0, 1, 0, 1, 1, 'Mekgineer Steamrigger - Irradiated Gear'),
(20630, 72574, 0, 100, 1, 0, 1, 0, 1, 1, 'Mekgineer Steamrigger (heroic) - Irradiated Gear'),
(17991, 72118, 0, 100, 1, 0, 1, 0, 1, 1, 'Rokmar the Crackler - The Invader''s Claw'),
(19895, 72118, 0, 100, 1, 0, 1, 0, 1, 1, 'Rokmar the Crackler (heroic) - The Invader''s Claw'),
(17942, 72119, 0, 100, 1, 0, 1, 0, 1, 1, 'Quagmirran - The Slave Master''s Eye'),
(19894, 72119, 0, 100, 1, 0, 1, 0, 1, 1, 'Quagmirran (heroic) - The Slave Master''s Eye'),
(19428, 72480, 0, 100, 1, 0, 1, 0, 1, 1, 'Cobalt Serpent - Cobalt Eye'),
(20267, 72126, 0, 100, 1, 0, 1, 0, 1, 1, 'Pandemonius (heroic) - Pandemonius'' Essence'),
(18343, 72127, 0, 100, 1, 0, 1, 0, 1, 1, 'Tavarok - Tavarok''s Heart'),
(20268, 72127, 0, 100, 1, 0, 1, 0, 1, 1, 'Tavarok (heroic) - Tavarok''s Heart'),
(27483, 74755, 0, 100, 1, 0, 1, 0, 1, 1, 'King Dred - tooth for What the Scourge Dred'),
(31349, 74755, 0, 100, 1, 0, 1, 0, 1, 1, 'King Dred (heroic) - tooth for What the Scourge Dred'),
(27975, 74830, 0, 100, 1, 0, 1, 0, 1, 1, 'Maiden of Grief - Crystal Tear of Grief'),
(31384, 74830, 0, 100, 1, 0, 1, 0, 1, 1, 'Maiden of Grief (heroic) - Crystal Tear of Grief'),
(28684, 74616, 0, 100, 1, 0, 1, 0, 1, 1, 'Krik''thir the Gatewatcher - Gatewatcher''s Talisman'),
(31612, 74616, 0, 100, 1, 0, 1, 0, 1, 1, 'Krik''thir the Gatewatcher (heroic) - Gatewatcher''s Talisman');

-- ################ 29536 / 29539 Heart of Rage ################
-- The room before Keli'dan has two area triggers one behind the other. They still belonged to the two old quests that nobody offers any more.
DELETE FROM `areatrigger_involvedrelation` WHERE `id` IN (4200, 4201);
INSERT INTO `areatrigger_involvedrelation` (`id`, `quest`) VALUES
(4200, 29536),
(4201, 29539);

-- ################ 29692 Bring Me Another Shrubbery! ################
-- Follows after 29691 Bring Me A Shrubbery! and can be repeated, as with the older pair 9715 and 9714
UPDATE `quest_template_addon` SET `PrevQuestID`=29691, `SpecialFlags`=`SpecialFlags`|1 WHERE `ID`=29692;

-- ################ 29674 Unbound Darkness (leads to 29675 and 29681), 29851 Champion of the Tournament ################
-- Both start on their own when the player enters the Arcatraz and the Trial of the Champion. Nothing offered them,
-- so 29681 Maximum Security Breakout could not be reached either. The area triggers of patch 4.3 at the two entrances give them now.
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6964, 7049);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6964, 'SmartTrigger'),
(7049, 'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (6964, 7049) AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6964, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29674, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Unbound Darkness'''),
(7049, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29851, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Champion of the Tournament''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (6964, 7049) AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 6964, 2, 0, 14, 0, 29674, 0, 0, 0, 0, 0, '', 'Arcatraz entrance - only without the quest Unbound Darkness'),
(22, 1, 6964, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Arcatraz entrance - from level 67'),
(22, 1, 7049, 2, 0, 14, 0, 29851, 0, 0, 0, 0, 0, '', 'Trial of the Champion entrance - only without the quest Champion of the Tournament'),
(22, 1, 7049, 2, 0, 27, 0, 75, 3, 0, 0, 0, 0, '', 'Trial of the Champion entrance - from level 75');
-- The objective counts another entry of the Black Knight (35557) than the one that is fought
UPDATE `creature_template` SET `KillCredit1`=35557 WHERE `entry` IN (35451, 35490);

-- ################ Quest items and answers that only the older version of the quest unlocked ################
-- The dungeons got new versions of these quests, but loot and gossip still asked for the old ones, so that the objective could never be fulfilled.
-- 29861 Whatever it Takes! (Loken's Tongue), 29807 Death to the Traitor King (Anub'arak's Broken Husk), 29838 and 29839 One of a Kind (piece of the Drakkari Colossus)
-- 29763 Stealing Their Thunder (Utgarde Keep, Ingvar) has the same defect
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceId`=0 AND `ElseGroup`=1 AND ((`SourceGroup` IN (28923, 31538) AND `SourceEntry`=43151) OR (`SourceGroup` IN (29120, 31610) AND `SourceEntry`=43411));
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=10 AND `SourceId`=0 AND `ElseGroup` IN (1, 2) AND `SourceGroup` IN (35038, 35040) AND `SourceEntry`=43158;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=10 AND `SourceId`=0 AND `ElseGroup`=1 AND `SourceGroup`=35046 AND `SourceEntry`=33330;
-- In normal mode Ingvar had the head as a direct drop too, it would lie there twice now
DELETE FROM `creature_loot_template` WHERE `Entry`=23980 AND `Item`=33330 AND `Reference`=0;
-- 29563 Lost in Action (Naturalist Bite in his cage), 29605 Brother Against Brother (Lakka in his cage)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (7520, 7868) AND `SourceEntry`=0 AND `SourceId`=0 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(1, 28923, 43151, 0, 1, 9, 0, 29861, 0, 0, 0, 0, 0, '', 'Loken''s Tongue - also with quest Whatever it Takes! (29861)'),
(1, 31538, 43151, 0, 1, 9, 0, 29861, 0, 0, 0, 0, 0, '', 'Loken''s Tongue - also with quest Whatever it Takes! (29861)'),
(1, 29120, 43411, 0, 1, 9, 0, 29807, 0, 0, 0, 0, 0, '', 'Anub''arak''s Broken Husk - also with quest Death to the Traitor King (29807)'),
(1, 31610, 43411, 0, 1, 9, 0, 29807, 0, 0, 0, 0, 0, '', 'Anub''arak''s Broken Husk - also with quest Death to the Traitor King (29807)'),
(10, 35038, 43158, 0, 1, 9, 0, 29838, 0, 0, 0, 0, 0, '', 'Piece of the Drakkari Colossus - also with quest One of a Kind (29838)'),
(10, 35038, 43158, 0, 2, 9, 0, 29839, 0, 0, 0, 0, 0, '', 'Piece of the Drakkari Colossus - also with quest One of a Kind (29839)'),
(10, 35040, 43158, 0, 1, 9, 0, 29838, 0, 0, 0, 0, 0, '', 'Piece of the Drakkari Colossus - also with quest One of a Kind (29838)'),
(10, 35040, 43158, 0, 2, 9, 0, 29839, 0, 0, 0, 0, 0, '', 'Piece of the Drakkari Colossus - also with quest One of a Kind (29839)'),
(10, 35046, 33330, 0, 1, 9, 0, 29763, 0, 0, 0, 0, 0, '', 'Head of Ingvar - also with quest Stealing Their Thunder (29763)'),
(15, 7520, 0, 0, 1, 9, 0, 29563, 0, 0, 0, 0, 0, '', 'Naturalist Bite - option also with quest Lost in Action (29563)'),
(15, 7868, 0, 0, 1, 9, 0, 29605, 0, 0, 0, 0, 0, '', 'Lakka - option also with quest Brother Against Brother (29605)');
-- Naturalist Bite showed the text for the time after his release while he sat in the cage. His script waits for the answer of menu 7520.
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=17893 AND `MenuID` IN (7520, 7540);
INSERT INTO `creature_template_gossip` (`CreatureID`, `MenuID`) VALUES
(17893, 7520);

-- ################ 28833 Rescue the Earthspeaker!, 28843 Sins of the Sea Witch (Throne of the Tides) ################
-- The groups of the two sides are not brought up when this instance is new, only after a boss or when it is loaded again.
-- An invisible helper at the entrance does it for the side of the first player who comes in.
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`) VALUES
(473440, 23837, 643, 5004, 5004, 3, 1, 169, -603, 809.5, 245, 0, 300);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-473440 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-473440, 0, 0, 0, 10, 0, 100, 513, 1, 60, 0, 0, 1, 131, 571, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'ELM General Purpose Bunny - Out Of Combat Line Of Sight (Alliance Player) - Spawn Group ''Throne of the Tides - Alliance Quest Givers'' (No Repeat)'),
(-473440, 0, 1, 0, 10, 0, 100, 513, 1, 60, 0, 0, 1, 131, 572, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'ELM General Purpose Bunny - Out Of Combat Line Of Sight (Horde Player) - Spawn Group ''Throne of the Tides - Horde Quest Givers'' (No Repeat)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=-473440 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, -473440, 0, 0, 6, 0, 469, 0, 0, 0, 0, 0, '', 'Throne of the Tides entrance - Alliance quest givers only for the Alliance'),
(22, 2, -473440, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Throne of the Tides entrance - Horde quest givers only for the Horde');

-- ################ 29861 Whatever it Takes! (Halls of Lightning), 29596 The End of the Exarch (Auchenai Crypts) ################
-- Both waited for a quest that only shows the way into the dungeon: 29863 Stormherald Eljrrin (King Jokkum) and 29595 Everything Will Be Alright
-- (Greatfather Aldrimus, a ghost who is seen only after a chain outside). The givers in the dungeon offer them to everybody, and the quests
-- that show the way stay possible as long as the target is open. 13047 The Reckoning ends at King Jokkum, who then sends the player on with 29863.
UPDATE `quest_template_addon` SET `NextQuestID`=0, `ExclusiveGroup`=0 WHERE `ID`=13047;
UPDATE `quest_template_addon` SET `NextQuestID`=0, `ExclusiveGroup`=0, `BreadcrumbForQuestId`=29861 WHERE `ID`=29863;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=29596 WHERE `ID`=29595;
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=29596;
