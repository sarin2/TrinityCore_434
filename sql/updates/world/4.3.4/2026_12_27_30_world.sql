-- Dragon Soul: Warlord Zon'ozz lives in the Maw of Go'rath in the west, Yor'sahj the Unsleeping in the Maw of Shu'ma in the east
UPDATE `creature` SET `position_x`=-1769, `position_y`=-1919, `position_z`=-225.8, `orientation`=1.25664 WHERE `guid`=396674 AND `id`=55308;
UPDATE `creature` SET `position_x`=-1766, `position_y`=-3034, `position_z`=-181.9, `orientation`=3.5514 WHERE `guid`=396675 AND `id`=55312;

-- The three packs of the Maw of Go'rath: the eye in the pit, the claw behind it, three flails around it (south, east, north; the west is the landing place)
DELETE FROM `creature` WHERE `guid` BETWEEN 409500 AND 409514;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(409500, 57890, 967, 5892, 0, 15, 169, -1856.3, -1910.2, -221.28, 6.18, 7200, 0, 0),
(409501, 57875, 967, 5892, 0, 15, 169, -1840.2, -1892.5, -221.46, 5.93, 7200, 0, 0),
(409502, 57877, 967, 5892, 0, 15, 169, -1837, -1911.9, -224.3, 6.18, 7200, 0, 0),
(409503, 57877, 967, 5892, 0, 15, 169, -1843.7, -1881.8, -221.9, 5.82, 7200, 0, 0),
(409504, 57877, 967, 5892, 0, 15, 169, -1860.5, -1889.9, -219.96, 5.98, 7200, 0, 0),
(409505, 57890, 967, 5892, 0, 15, 169, -1805, -2007.9, -219.94, 1.19, 7200, 0, 0),
(409506, 57875, 967, 5892, 0, 15, 169, -1793.4, -1990.5, -221.31, 1.24, 7200, 0, 0),
(409507, 57877, 967, 5892, 0, 15, 169, -1786.1, -2010.3, -220.53, 1.39, 7200, 0, 0),
(409508, 57877, 967, 5892, 0, 15, 169, -1810.4, -1987.3, -222.4, 1.03, 7200, 0, 0),
(409509, 57877, 967, 5892, 0, 15, 169, -1786.7, -1979, -222.9, 1.28, 7200, 0, 0),
(409510, 57890, 967, 5892, 0, 15, 169, -1682.3, -1958.8, -220.11, 2.71, 7200, 0, 0),
(409511, 57875, 967, 5892, 0, 15, 169, -1696.2, -1942, -221.36, 2.84, 7200, 0, 0),
(409512, 57877, 967, 5892, 0, 15, 169, -1707.7, -1931.7, -223.52, 2.94, 7200, 0, 0),
(409513, 57877, 967, 5892, 0, 15, 169, -1702.7, -1960.8, -222.96, 2.58, 7200, 0, 0),
(409514, 57877, 967, 5892, 0, 15, 169, -1674.9, -1936.9, -220.45, 2.95, 7200, 0, 0);

-- Void Diffusion (104031): the explosion of the void only hits Warlord Zon'ozz
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=104031;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 104031, 0, 0, 31, 0, 3, 55308, 0, 0, 0, 0, '', 'Void Diffusion - effect 0 only hits Warlord Zon''ozz');

-- The globules of the Maw of Shu'ma: four patrols on the ring between the pool and the pits, away from the landing place in the south-east
DELETE FROM `creature` WHERE `guid` BETWEEN 409520 AND 409532;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`) VALUES
(409520, 57387, 967, 5892, 0, 15, 169, -1739.41, -2987, -180.21, 2.63, 7200, 0, 2),
(409521, 57384, 967, 5892, 0, 15, 169, -1733.13, -2991.16, -180.31, 2.49, 7200, 0, 0),
(409522, 57388, 967, 5892, 0, 15, 169, -1727.48, -2996.15, -180.34, 2.35, 7200, 0, 0),
(409523, 57384, 967, 5892, 0, 15, 169, -1713.49, -3046.61, -180.33, 1.34, 7200, 0, 2),
(409524, 57388, 967, 5892, 0, 15, 169, -1715.76, -3053.79, -180.27, 1.2, 7200, 0, 0),
(409525, 57387, 967, 5892, 0, 15, 169, -1719, -3060.59, -180.3, 1.06, 7200, 0, 0),
(409526, 57386, 967, 5892, 0, 15, 169, -1803.17, -2994.83, -180.41, 3.9, 7200, 0, 2),
(409527, 57387, 967, 5892, 0, 15, 169, -1797.36, -2990.04, -180.4, 3.76, 7200, 0, 0),
(409528, 57333, 967, 5892, 0, 15, 169, -1790.93, -2986.1, -180.37, 3.62, 7200, 0, 0),
(409529, 57384, 967, 5892, 0, 15, 169, -1762.7, -3087.9, -180.52, 0.06, 7200, 0, 2),
(409530, 57333, 967, 5892, 0, 15, 169, -1770.24, -3087.83, -180.43, 6.2, 7200, 0, 0),
(409531, 57382, 967, 5892, 0, 15, 169, -1777.69, -3086.72, -180.34, 6.07, 7200, 0, 0),
(409532, 57386, 967, 5892, 0, 15, 169, -1784.91, -3084.58, -180.26, 5.93, 7200, 0, 0);

DELETE FROM `waypoint_data` WHERE `id` IN (4095200, 4095230, 4095260, 4095290);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`) VALUES
(4095200, 1, -1739.41, -2987, -180.21),
(4095200, 2, -1748.87, -2982.79, -180.29),
(4095200, 3, -1758.95, -2980.46, -180.45),
(4095200, 4, -1748.87, -2982.79, -180.29),
(4095200, 5, -1739.41, -2987, -180.21),
(4095200, 6, -1730.93, -2992.94, -180.32),
(4095200, 7, -1723.74, -3000.38, -180.33),
(4095200, 8, -1730.93, -2992.94, -180.32),
(4095230, 1, -1713.49, -3046.61, -180.33),
(4095230, 2, -1712.05, -3036.36, -180.48),
(4095230, 3, -1712.59, -3026.02, -180.41),
(4095230, 4, -1712.05, -3036.36, -180.48),
(4095230, 5, -1713.49, -3046.61, -180.33),
(4095230, 6, -1716.86, -3056.39, -180.26),
(4095230, 7, -1722.04, -3065.36, -180.4),
(4095230, 8, -1716.86, -3056.39, -180.26),
(4095260, 1, -1803.17, -2994.83, -180.41),
(4095260, 2, -1809.96, -3002.64, -180.4),
(4095260, 3, -1815.14, -3011.61, -180.36),
(4095260, 4, -1809.96, -3002.64, -180.4),
(4095260, 5, -1803.17, -2994.83, -180.41),
(4095260, 6, -1795.01, -2988.46, -180.39),
(4095260, 7, -1785.79, -2983.76, -180.36),
(4095260, 8, -1795.01, -2988.46, -180.39),
(4095290, 1, -1762.7, -3087.9, -180.52),
(4095290, 2, -1752.48, -3086.28, -180.31),
(4095290, 3, -1742.75, -3082.74, -180.26),
(4095290, 4, -1752.48, -3086.28, -180.31),
(4095290, 5, -1762.7, -3087.9, -180.52),
(4095290, 6, -1773.05, -3087.54, -180.41),
(4095290, 7, -1783.13, -3085.21, -180.27),
(4095290, 8, -1773.05, -3087.54, -180.41);

-- Color Combination: the call of Yor'sahj the Unsleeping only reaches the pits of the globules
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (105420, 105435, 105436, 105437, 105439, 105440);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 105420, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 1 - effect 0 only hits Maw of Shu''ma'),
(13, 1, 105435, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 2 - effect 0 only hits Maw of Shu''ma'),
(13, 1, 105436, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 3 - effect 0 only hits Maw of Shu''ma'),
(13, 1, 105437, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 4 - effect 0 only hits Maw of Shu''ma'),
(13, 1, 105439, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 5 - effect 0 only hits Maw of Shu''ma'),
(13, 1, 105440, 0, 0, 31, 0, 3, 55544, 0, 0, 0, 0, '', 'Color Combination 6 - effect 0 only hits Maw of Shu''ma');

-- Everybody in the raid sees which colors Yor'sahj the Unsleeping calls, not only the players close to him
UPDATE `creature_text` SET `TextRange`=3 WHERE `CreatureID`=55312 AND `Type`=41;

-- Dragon Soul: the travel portals to the temple and to the Skyfire were triggers, which players cannot select
UPDATE `creature_template` SET `flags_extra`=8192 WHERE `entry` IN (57378,57882);

-- The portals out of the arenas of Zon'ozz and Yor'sahj are called "Travel to Wyrmrest Temple" and appear when the general is dead
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_travel' WHERE `entry`=57328;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=57328;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (57328,108202,1,0);
UPDATE `creature` SET `id`=57328, `position_x`=-1738.72, `position_y`=-1825.8, `position_z`=-216.68, `orientation`=4.3982 WHERE `guid`=396682;
UPDATE `creature` SET `id`=57328, `position_x`=-1855.89, `position_y`=-3073.05, `position_z`=-174.9, `orientation`=0.4098 WHERE `guid`=396681;

-- All travel portals float
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (57328,57377,57379,57443);
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES
(57328,NULL,1,0,NULL),
(57377,NULL,1,0,NULL),
(57379,NULL,1,0,NULL),
(57443,NULL,1,0,NULL);

-- The portal to the Eye of Eternity was inside a pillar, it belongs to the place at which Kalecgos aims
UPDATE `creature` SET `position_x`=-1815.5, `position_y`=-2408.23, `position_z`=343.879, `orientation`=0.471239 WHERE `guid`=396679 AND `id`=57377;

-- The portal back to the summit stands at the northern edge of the platform in the Eye of Eternity
UPDATE `creature` SET `position_x`=13634, `position_y`=13612, `position_z`=126.56, `orientation`=3.14159 WHERE `guid`=396683 AND `id`=57379;

-- The raid walks from the summit on board of the Skyfire, there is no portal. The second target dummy stood in the place of the first one
DELETE FROM `creature` WHERE (`guid`=396680 AND `id`=57378) OR (`guid`=396284 AND `id`=56126);

-- Players who come late reach Deathwing in the Maelstrom from the hall of the temple
DELETE FROM `creature` WHERE `guid`=409702;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`spawnMask`,`phaseMask`,`PhaseId`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(409702,57443,967,5892,15,1,169,-1,-1762,-2372.2,50.45,3.86,300);

-- Valeera, Eiendormi and Nethestrasz wait at the gates to which they fly and face the middle of the hall
UPDATE `creature` SET `position_x`=-1783, `position_y`=-2362, `position_z`=47.4, `orientation`=4.71 WHERE `guid`=396676 AND `id`=57289;
UPDATE `creature` SET `position_x`=-1787, `position_y`=-2426, `position_z`=47.4, `orientation`=1.57 WHERE `guid`=396677 AND `id`=57288;
UPDATE `creature` SET `position_x`=-1754, `position_y`=-2395, `position_z`=47.4, `orientation`=3.14 WHERE `guid`=396678 AND `id`=57287;

-- Nothing is left to do on the Skyfire once the Spine of Deathwing is torn apart, the way to the Maelstrom starts in the hall
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=13411 AND `SourceEntry`=4 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=13 AND `ConditionTarget`=0 AND `ConditionValue1`=6 AND `ConditionValue2`=3 AND `ConditionValue3`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,13411,4,0,0,13,0,6,3,2,1,0,0,'','Lord Afrasastrasz - Show gossip option 4 if boss 6 is not defeated');

-- Lord Afrasastrasz offers his help to raids with 25 players, too
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=57481;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`,`VerifiedBuild`) VALUES (57481,13411,15595);

-- The army of the Wyrmrest Accord follows the raid to Morchok and into the temple, it takes no part in the fights before Morchok is dead
UPDATE `creature_template` SET `unit_flags`=512, `ScriptName`='npc_dragon_soul_siege_army' WHERE `entry` IN (57334,57348,57380,57398,57632);
UPDATE `creature_template` SET `unit_flags`=512 WHERE `entry`=55476;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|512 WHERE `entry` IN (57468,57469,57471,57472,57481);

-- The twelfth defender of the eastern column, the lifebinder who revives the vendors in the temple, and the vendor Dasnurimi
DELETE FROM `creature` WHERE `guid` IN (409700,409701,409703);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`ScriptName`) VALUES
(409700,57632,967,5892,5923,15,1,169,-1,-1800,-2373,45.67,5.3,7200,'npc_dragon_soul_vendor_healer'),
(409701,58153,967,5892,5923,15,1,169,-1,-1813.4,-2375.4,47.37,5.59,7200,NULL),
(409703,57348,967,5892,5926,15,1,169,-1,-2314.3,-2439.2,82.35,6.14356,7200,NULL);

-- What is left of the siege is destroyed together with Morchok and does not come back
DELETE FROM `spawn_group_template` WHERE `groupId`=468;
INSERT INTO `spawn_group_template` (`groupId`,`groupName`,`groupFlags`) VALUES (468,'Dragon Soul - Siege of Wyrmrest Temple',4);
DELETE FROM `spawn_group` WHERE `groupId`=468;
INSERT INTO `spawn_group` (`groupId`,`spawnType`,`spawnId`) SELECT 468,0,`guid` FROM `creature` WHERE `map`=967 AND `id` IN (57158,57159,57160,57231,57280);
DELETE FROM `instance_spawn_groups` WHERE `instanceMapId`=967 AND `bossStateId`=0 AND `spawnGroupId`=468;
INSERT INTO `instance_spawn_groups` (`instanceMapId`,`bossStateId`,`bossStates`,`spawnGroupId`,`flags`) VALUES (967,0,23,468,1);

-- Tyrygosa speaks to the players in the hall of the temple, Lord Afrasastrasz is heard on the whole battlefield
UPDATE `creature_text` SET `Type`=12, `TextRange`=1 WHERE `CreatureID`=57682 AND `GroupID` BETWEEN 0 AND 6;
UPDATE `creature_text` SET `TextRange`=3 WHERE `CreatureID`=55476 AND `GroupID` BETWEEN 0 AND 4;

-- The servants of the Old Gods attack the outer gates of the temple as long as the general in their maw is alive, the raid is not drawn into this battle. The group is the column of the army
UPDATE `creature_template` SET `unit_flags`=256, `AIName`='', `ScriptName`='npc_dragon_soul_siege_faceless' WHERE `entry` IN (57746,57749,57751);
DELETE FROM `smart_scripts` WHERE `entryorguid`=57749 AND `source_type`=0;
DELETE FROM `creature_summon_groups` WHERE `summonerId`=967 AND `summonerType`=2 AND `groupId` IN (1,2);
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(967,2,1,57751,-1785.00,-2224.00,44.04,4.7124,8,0),
(967,2,1,57334,-1788.07,-2227.29,43.05,0.8208,8,0),
(967,2,1,57380,-1781.93,-2227.29,45.42,2.3208,8,0),
(967,2,1,57751,-1811.00,-2166.00,43.48,4.7124,8,0),
(967,2,1,57334,-1811.00,-2170.50,43.47,1.5708,8,0),
(967,2,1,57751,-1787.00,-2098.00,43.56,4.7124,8,0),
(967,2,1,57348,-1787.00,-2102.50,43.65,1.5708,8,0),
(967,2,1,57751,-1798.50,-2080.00,43.47,4.7124,8,0),
(967,2,1,57334,-1798.50,-2084.50,43.47,1.5708,8,0),
(967,2,1,57751,-1809.00,-2098.00,43.47,4.7124,8,0),
(967,2,1,57348,-1809.00,-2102.50,43.47,1.5708,8,0),
(967,2,1,57749,-1804.00,-2206.00,42.88,4.7124,8,0),
(967,2,1,57334,-1807.07,-2209.29,42.82,0.8208,8,0),
(967,2,1,57348,-1800.93,-2209.29,42.24,2.3208,8,0),
(967,2,1,57749,-1801.00,-2186.00,43.47,4.7124,8,0),
(967,2,1,57334,-1804.07,-2189.29,43.47,0.8208,8,0),
(967,2,1,57348,-1797.93,-2189.29,43.47,2.3208,8,0),
(967,2,1,57746,-1796.00,-2147.00,43.66,4.7124,8,0),
(967,2,1,57334,-1799.07,-2150.29,43.48,0.8208,8,0),
(967,2,1,57348,-1792.93,-2150.29,43.84,2.3208,8,0),
(967,2,1,57749,-1807.00,-2121.00,43.47,4.7124,8,0),
(967,2,1,57334,-1810.07,-2124.29,43.47,0.8208,8,0),
(967,2,1,57348,-1803.93,-2124.29,43.47,2.3208,8,0),
(967,2,1,57746,-1796.00,-2119.00,43.48,4.7124,8,0),
(967,2,1,57334,-1799.07,-2122.29,43.47,0.8208,8,0),
(967,2,1,57348,-1792.93,-2122.29,43.66,2.3208,8,0),
(967,2,1,57749,-1792.50,-2070.00,43.47,4.7124,8,0),
(967,2,1,57746,-1801.50,-2068.00,43.48,4.7124,8,0),
(967,2,1,57749,-1797.00,-2064.00,44.10,4.7124,8,0),
(967,2,2,57751,-1772.00,-2692.00,59.79,1.5708,8,0),
(967,2,2,57334,-1768.93,-2688.71,59.81,3.9624,8,0),
(967,2,2,57380,-1775.07,-2688.71,59.87,5.4624,8,0),
(967,2,2,57751,-1762.00,-2727.00,59.77,1.5708,8,0),
(967,2,2,57334,-1762.00,-2722.50,59.79,4.7124,8,0),
(967,2,2,57751,-1777.00,-2741.00,59.77,1.5708,8,0),
(967,2,2,57348,-1777.00,-2736.50,59.77,4.7124,8,0),
(967,2,2,57751,-1760.00,-2760.00,59.70,1.5708,8,0),
(967,2,2,57334,-1760.00,-2755.50,59.70,4.7124,8,0),
(967,2,2,57751,-1787.00,-2787.00,60.10,1.5708,8,0),
(967,2,2,57348,-1787.00,-2782.50,59.92,4.7124,8,0),
(967,2,2,57749,-1764.00,-2562.00,51.65,1.5708,8,0),
(967,2,2,57334,-1760.93,-2558.71,51.18,3.9624,8,0),
(967,2,2,57348,-1767.07,-2558.71,51.34,5.4624,8,0),
(967,2,2,57746,-1780.00,-2574.00,53.55,1.5708,8,0),
(967,2,2,57334,-1776.93,-2570.71,52.98,3.9624,8,0),
(967,2,2,57348,-1783.07,-2570.71,53.49,5.4624,8,0),
(967,2,2,57749,-1798.00,-2566.00,52.61,1.5708,8,0),
(967,2,2,57334,-1794.93,-2562.71,52.62,3.9624,8,0),
(967,2,2,57348,-1801.07,-2562.71,52.54,5.4624,8,0),
(967,2,2,57746,-1790.00,-2598.00,53.45,1.5708,8,0),
(967,2,2,57334,-1786.93,-2594.71,53.56,3.9624,8,0),
(967,2,2,57348,-1793.07,-2594.71,53.62,5.4624,8,0),
(967,2,2,57749,-1766.00,-2596.00,52.91,1.5708,8,0),
(967,2,2,57334,-1762.93,-2592.71,52.75,3.9624,8,0),
(967,2,2,57348,-1769.07,-2592.71,53.32,5.4624,8,0),
(967,2,2,57749,-1794.50,-2844.00,59.67,1.5708,8,0),
(967,2,2,57746,-1803.50,-2850.00,59.67,1.5708,8,0),
(967,2,2,57749,-1799.00,-2857.00,59.67,1.5708,8,0);

-- Deathwing at Wyrmrest Temple: his health was above the signed 32 bit range of the client, which showed him as a corpse
UPDATE `creature_template` SET `HealthScalingExpansion`=3, `HealthModifier`=1480 WHERE `entry`=55971;

-- The Dragon Soul on the summit floats, without this flag the client lets it drop to the floor
DELETE FROM `creature_template_movement` WHERE `CreatureId`=56668;
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES (56668,NULL,1,0,NULL);

-- Sky Captain Swayze and Ka'anu Reevs welcome the raid on the docked Skyfire, right of the cabin door. The captain there brings the raid to the open sea, the one on that ship starts the battle
DELETE FROM `creature` WHERE `guid` IN (409740,409741);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`spawnMask`,`phaseMask`,`PhaseId`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`ScriptName`) VALUES
(409740,55870,967,5892,15,1,169,-1,-1695.7,-2353.6,339.75,4.774,300,'npc_dragon_soul_sky_captain_swayze_docked'),
(409741,55891,967,5892,15,1,169,-1,-1692.8,-2353.3,339.75,4.774,300,NULL);
DELETE FROM `spawn_group` WHERE `groupId`=467 AND `spawnType`=0 AND `spawnId` IN (409740,409741);
INSERT INTO `spawn_group` (`groupId`,`spawnType`,`spawnId`) VALUES (467,0,409740),(467,0,409741);

-- Lord Afrasastrasz is heard on the whole battlefield, Ultraxion hovers 220 yards and the twilight drakes behind Deathwing 300 yards away from the raid
UPDATE `creature_template_addon` SET `visibilityDistanceType`=4 WHERE `entry` IN (55476,57481,55294,56576,56577,56578,56249,56250,56251,56252,56352,56353,56354,56386);

-- The captain and Ka'anu Reevs stand right of the cabin door on the ship at sea, too
UPDATE `creature` SET `position_x`=13468.8, `position_y`=-12138.4, `position_z`=150.85, `orientation`=3.14159 WHERE `guid`=396686;
UPDATE `creature` SET `position_x`=13468.9, `position_y`=-12141.3, `position_z`=150.85, `orientation`=3.14159 WHERE `guid`=396687;

-- Twilight Shift: the phase of the spell is removed by the spell corrections of the core
DELETE FROM `spell_script_names` WHERE `spell_id`=106368 AND `ScriptName`='spell_ultraxion_twilight_shift';

-- Dragon Soul: lines for the whole raid, their speakers are far away or have just been summoned
UPDATE `creature_text` SET `TextRange`=3 WHERE (`CreatureID`=55265 AND `GroupID` IN (7,8,9,10,11)) OR (`CreatureID`=55308 AND `GroupID`=20) OR (`CreatureID`=55312 AND `GroupID`=28) OR (`CreatureID`=55689 AND `GroupID`=11) OR (`CreatureID`=57926 AND `GroupID` IN (0,1,2,3));

-- Madness of Deathwing: the warning about the wing and arm tentacles reaches everybody, like the one of the first arm tentacle
UPDATE `creature_text` SET `TextRange`=1 WHERE `CreatureID` IN (56168,56846) AND `GroupID`=0;

-- Madness of Deathwing: this line used the text of a later client version
UPDATE `creature_text` SET `BroadcastTextId`=55779 WHERE `CreatureID`=56173 AND `GroupID`=9 AND `ID`=0;

-- Maelstrom: Thrall, Alexstrasza and Nozdormu celebrate the fall of Deathwing before the raid discovers that he is still alive
UPDATE `creature_text` SET `TextRange`=1 WHERE `CreatureID`=56103 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE (`CreatureID`=56099 AND `GroupID` IN (4,5)) OR (`CreatureID`=56102 AND `GroupID`=5);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(56099,4,0,'You have accomplished the impossible, succeeded where all Azeroth feared you would fail.',14,0,100,0,0,26501,0,55769,1,'Alexstrasza - Before the Fight 1'),
(56099,5,0,'Before you is the Cache of the Aspects: Take from it what you will, for you have more than earned the right.',14,0,100,0,0,26502,0,56771,1,'Alexstrasza - Before the Fight 2'),
(56102,5,0,'...although, you may want to hurry.',14,0,100,0,0,25952,0,55770,1,'Nozdormu - Before the Fight');

-- The dragons around the temple fight against each other: every twilight dragon flies to a guardian and circles with him, the cannons of the gunships fire at the twilight dragons
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_temple_guardian' WHERE `entry` IN (55911,55912,55913,55914,56139,56140,56141,56142);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_temple_attacker' WHERE `entry` IN (55967,55969,56143,56144);
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_gunship_cannon' WHERE `entry`=58287;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=55914;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`) VALUES (55914,1);
UPDATE `creature` SET `wander_distance`=0, `MovementType`=0 WHERE `map`=967 AND `id` IN (55911,55912,55913,55914,56139,56140,56141,56142,55967,55969,56143,56144);
-- Two Time Wardens hovered at the same point, the other Wardens have 20 yards between them
UPDATE `creature` SET `position_x`=-1852.2, `position_y`=-2326.9 WHERE `guid`=370738;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (110254,110255);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(110254,'spell_dragon_soul_fire_gunship_cannon'),
(110255,'spell_dragon_soul_fire_gunship_cannon');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (110254,110255);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,110254,0,0,31,0,3,55967,0,0,0,0,'','Fire Gunship Cannon - target Harbinger of Destruction'),
(13,3,110254,0,1,31,0,3,55969,0,0,0,0,'','Fire Gunship Cannon - target Harbinger of Twilight'),
(13,3,110254,0,2,31,0,3,56143,0,0,0,0,'','Fire Gunship Cannon - target Force of Destruction'),
(13,3,110254,0,3,31,0,3,56144,0,0,0,0,'','Fire Gunship Cannon - target Portent of Twilight'),
(13,3,110255,0,0,31,0,3,55967,0,0,0,0,'','Fire Gunship Cannon - target Harbinger of Destruction'),
(13,3,110255,0,1,31,0,3,55969,0,0,0,0,'','Fire Gunship Cannon - target Harbinger of Twilight'),
(13,3,110255,0,2,31,0,3,56143,0,0,0,0,'','Fire Gunship Cannon - target Force of Destruction'),
(13,3,110255,0,3,31,0,3,56144,0,0,0,0,'','Fire Gunship Cannon - target Portent of Twilight');
