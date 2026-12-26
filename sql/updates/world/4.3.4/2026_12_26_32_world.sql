-- Dragon Soul: texts, positions, trash waves, conditions and scenes like in the original encounters (belongs to the changes in Northrend/DragonSoul)

-- Dragon Soul, first half: speeches of the siege, of the two maws, of the summit and of the Eye of Eternity
DELETE FROM `creature_text` WHERE (`CreatureID`=55265 AND `GroupID` BETWEEN 9 AND 11) OR `CreatureID` IN (55476, 57684, 57926) OR (`CreatureID`=55308 AND `GroupID` IN (20,21)) OR (`CreatureID`=55312 AND `GroupID` IN (28,29)) OR (`CreatureID`=56667 AND `GroupID` BETWEEN 4 AND 6) OR (`CreatureID`=56664 AND `GroupID` BETWEEN 2 AND 4) OR (`CreatureID` IN (56630,56665) AND `GroupID`=3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT x.`c`, x.`g`, 0, IF(b.`Text`='', b.`Text1`, b.`Text`), x.`t`, 0, 100, 0, 0, IF(x.`c`=55308 AND x.`g`=21, 0, b.`SoundEntriesID`), 0, IF(x.`c`=55308 AND x.`g`=21, 0, b.`ID`), x.`r`, x.`n` FROM `broadcast_text` b JOIN (
          SELECT 55265 `c`, 9 `g`, 14 `t`, 56475 `b`, 0 `r`, 'Morchok - siege, after the first group' `n`
UNION ALL SELECT 55265, 10, 14, 56478, 0, 'Morchok - siege, last group'
UNION ALL SELECT 55265, 11, 14, 56477, 0, 'Morchok - siege, last group'
UNION ALL SELECT 55476, 0, 14, 56269, 0, 'Lord Afrasastrasz - siege, after the first group'
UNION ALL SELECT 55476, 1, 14, 56270, 0, 'Lord Afrasastrasz - siege, after the first group'
UNION ALL SELECT 55476, 2, 14, 56276, 0, 'Lord Afrasastrasz - siege, last group'
UNION ALL SELECT 55476, 3, 14, 56277, 0, 'Lord Afrasastrasz - siege, last group'
UNION ALL SELECT 55476, 4, 14, 56312, 0, 'Lord Afrasastrasz - Morchok defeated'
UNION ALL SELECT 57684, 0, 14, 56366, 0, 'Image of Tyrygosa - siege, after the first group'
UNION ALL SELECT 57684, 1, 14, 56740, 0, 'Image of Tyrygosa - siege, after the first group'
UNION ALL SELECT 55308, 20, 14, 56754, 0, 'Warlord Zon''ozz - intro'
UNION ALL SELECT 55308, 21, 15, 56755, 0, 'Warlord Zon''ozz - intro, translation'
UNION ALL SELECT 55312, 28, 14, 56802, 0, 'Yor''sahj the Unsleeping - intro'
UNION ALL SELECT 55312, 29, 15, 56803, 0, 'Yor''sahj the Unsleeping - intro, translation'
UNION ALL SELECT 56667, 4, 12, 56666, 1, 'Thrall - summit, before the Eye of Eternity'
UNION ALL SELECT 56667, 5, 12, 56667, 1, 'Thrall - summit, before the Eye of Eternity'
UNION ALL SELECT 56667, 6, 12, 56670, 1, 'Thrall - summit, before the Eye of Eternity'
UNION ALL SELECT 56630, 3, 12, 56668, 1, 'Alexstrasza - summit, before the Eye of Eternity'
UNION ALL SELECT 56665, 3, 12, 56669, 1, 'Ysera - summit, before the Eye of Eternity'
UNION ALL SELECT 56664, 2, 12, 56664, 1, 'Kalecgos - summit, before the Eye of Eternity'
UNION ALL SELECT 56664, 3, 12, 56733, 1, 'Kalecgos - summit, before the Eye of Eternity'
UNION ALL SELECT 56664, 4, 12, 56665, 1, 'Kalecgos - summit, before the Eye of Eternity'
UNION ALL SELECT 57926, 0, 14, 56614, 0, 'Hagara the Stormbinder - trash, arrival'
UNION ALL SELECT 57926, 1, 14, 56615, 0, 'Hagara the Stormbinder - trash, second wave'
UNION ALL SELECT 57926, 2, 14, 56616, 0, 'Hagara the Stormbinder - trash, third wave'
UNION ALL SELECT 57926, 3, 14, 56617, 0, 'Hagara the Stormbinder - trash, Lieutenant Shara'
) x ON x.`b`=b.`ID`;
-- the broadcast text of the translation has the sound of the aggro yell, so the whisper has its own Korean row
DELETE FROM `creature_text_locale` WHERE `CreatureID`=55308 AND `GroupID`=21;
INSERT INTO `creature_text_locale` (`CreatureID`, `GroupID`, `ID`, `Locale`, `Text`)
SELECT 55308, 21, 0, `locale`, `Text` FROM `broadcast_text_locale` WHERE `ID`=56755 AND `locale`='koKR';

-- Kalecgos opens the way into the Eye of Eternity (109527): the beam goes to the travel orb
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=109527;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 109527, 0, 0, 31, 0, 3, 57377, 0, 0, 0, 0, '', 'Open Eye of Eternity Portal - Target Travel to the Eye of Eternity');

-- Image of Tyrygosa: visual effect of the illusion
UPDATE `creature_template_addon` SET `auras`='108841' WHERE `entry`=57684;

-- the orb stands behind the arch of the portal, the beam ignores the line of sight
DELETE FROM `disables` WHERE `sourceType`=0 AND `entry`=109527;
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(0, 109527, 64, '', '', 'Ignore LOS on Open Eye of Eternity Portal');

-- Eye of Eternity: the waves before Hagara
UPDATE `creature_template` SET `ScriptName`='npc_hagara_waves' WHERE `entry`=57926;
DELETE FROM `creature` WHERE `guid`=409600;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(409600,57924,967,5892,0,15,169,13525.5,13612,126,0,604800,0,0);
-- she stands on the Hover Disk
DELETE FROM `vehicle_template_accessory` WHERE `entry`=57924;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES (57924,57926,0,1,'Hover Disk - Hagara the Stormbinder',8,0);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=57924;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (57924,46598,1,0);
DELETE FROM `creature_template_movement` WHERE `CreatureId`=57924;
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES (57924,0,1,0,NULL);

-- the boss is still invisible during this yell, a yell for the whole area is heard with its voice
UPDATE `creature_text` SET `TextRange`=1 WHERE `CreatureID`=55689 AND `GroupID`=0;

-- the same damage as the other trash of this raid
UPDATE `creature_template` SET `DamageModifier`=12 WHERE `entry` IN (57807,57817,57819,57821,57823,57875,57877,57890,57333,57382,57384,57386,57387,57388,57425,57426,57427,57428,57430);

-- abilities of the waves and of the globules in the Maw of Shu'ma
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (57807,57817,57821,57823,57860,57921,57333,57384,57386,57387,57388);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (57807,57817,57821,57823,57860,57921,57333,57384,57386,57387,57388);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(57807,0,0,0,0,0,100,0,0,0,3400,4700,0,11,109334,64,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Frost Evoker - In Combat - Cast ''Frostbolt'''),
(57807,0,1,0,0,0,100,0,8000,11000,22000,26000,0,11,109360,0,0,0,0,0,5,100,1,0,0,0,0,0,'Twilight Frost Evoker - In Combat - Cast ''Blizzard'''),
(57807,0,2,0,0,0,100,0,5000,7000,15000,18000,0,11,109423,0,0,0,0,0,5,100,1,0,0,0,0,0,'Twilight Frost Evoker - In Combat - Cast ''Shackles of Ice'''),
(57817,0,0,0,0,0,100,0,4000,6000,10000,14000,0,11,109348,0,0,0,0,0,2,0,0,0,0,0,0,0,'Stormborn Myrmidon - In Combat - Cast ''Chain Lightning'''),
(57817,0,1,0,0,0,100,0,2000,3000,3000,5000,0,11,109368,0,0,0,0,0,2,0,0,0,0,0,0,0,'Stormborn Myrmidon - In Combat - Cast ''Spark'''),
(57823,0,0,0,0,0,100,0,4000,6000,20000,25000,0,11,109443,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormbinder Adept - In Combat - Cast ''Tornado'''),
(57821,0,0,0,0,0,100,0,5000,7000,8000,10000,0,11,109331,0,0,0,0,0,2,0,0,0,0,0,0,0,'Lieutenant Shara - In Combat - Cast ''Shatter'''),
(57821,0,1,0,0,0,100,0,8000,10000,15000,18000,0,11,109333,0,0,0,0,0,5,100,1,0,0,0,0,0,'Lieutenant Shara - In Combat - Cast ''Frost Corruption'''),
(57821,0,2,0,0,0,100,0,12000,14000,30000,35000,0,11,109305,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lieutenant Shara - In Combat - Cast ''Frozen Grasp'''),
(57860,0,0,0,63,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frost Grasp Stalker - On Create - Set Reactstate Passive'),
(57860,0,1,0,63,0,100,0,0,0,0,0,0,11,109295,2,0,0,0,0,1,0,0,0,0,0,0,0,'Frost Grasp Stalker - On Create - Cast ''Frozen Grasp'''),
(57860,0,2,0,60,0,100,0,3000,3000,8000,8000,0,11,109307,2,0,1,0,0,18,60,0,0,0,0,0,0,'Frost Grasp Stalker - On Update - Cast ''Frozen Grasp'' (one random player)'),
(57921,0,0,0,63,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tornado Stalker - On Create - Set Reactstate Passive'),
(57921,0,1,0,63,0,100,0,0,0,0,0,0,11,109440,2,0,0,0,0,1,0,0,0,0,0,0,0,'Tornado Stalker - On Create - Cast ''Tornado'''),
(57333,0,0,0,2,0,100,0,0,50,5000,7000,0,11,108233,2,0,0,0,0,1,0,0,0,0,0,0,0,'Acidic Globule - Between 0-50% Health - Cast ''Fusing Vapors'''),
(57384,0,0,0,4,0,100,0,0,0,0,0,0,11,108223,2,0,0,0,0,1,0,0,0,0,0,0,0,'Cobalt Globule - On Aggro - Cast ''Mana Void'''),
(57386,0,0,0,0,0,100,0,4000,6000,7000,9000,0,11,108218,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crimson Globule - In Combat - Cast ''Searing Blood'''),
(57387,0,0,0,4,0,100,0,0,0,0,0,0,11,108221,2,0,0,0,0,1,0,0,0,0,0,0,0,'Glowing Globule - On Aggro - Cast ''Glowing Blood of Shu''ma'''),
(57388,0,0,0,0,0,100,0,5000,7000,25000,28000,0,11,108220,2,0,0,0,0,5,100,1,0,0,0,0,0,'Shadowed Globule - In Combat - Cast ''Deep Corruption''');

-- Fusing Vapors of the trash heals the other globules of the trash only
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=108233;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,108233,0,0,31,0,3,57333,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57333'),
(13,1,108233,0,1,31,0,3,57382,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57382'),
(13,1,108233,0,2,31,0,3,57384,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57384'),
(13,1,108233,0,3,31,0,3,57386,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57386'),
(13,1,108233,0,4,31,0,3,57387,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57387'),
(13,1,108233,0,5,31,0,3,57388,0,0,0,0,'','Dragon Soul - Spell 108233 targets creature 57388');

-- the globules of the trash use the abilities of the boss: random targets, damage by distance, burst with the fifth stack
DELETE FROM `spell_script_names` WHERE `spell_id` IN (108218,108363,108220,109389);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(108218,'spell_yorsahj_searing_blood'),
(108363,'spell_yorsahj_searing_blood'),
(108220,'spell_yorsahj_deep_corruption'),
(109389,'spell_yorsahj_deep_corruption_stack');

-- Maw of Go'rath: three packs of tentacles at the pools, Maw of Shu'ma: four packs of globules which patrol around the pool in the centre
DELETE FROM `creature` WHERE `guid` BETWEEN 409500 AND 409540;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(409500,57890,967,5892,0,15,169,-1835.29,-3062.70,-179.33,0.39,7200,0,0),
(409501,57875,967,5892,0,15,169,-1824.20,-3058.11,-180.62,0.39,7200,0,0),
(409502,57877,967,5892,0,15,169,-1837.01,-3045.88,-178.82,0.17,7200,0,0),
(409503,57877,967,5892,0,15,169,-1824.62,-3075.81,-178.81,0.62,7200,0,0),
(409504,57877,967,5892,0,15,169,-1813.90,-3058.93,-180.14,0.48,7200,0,0),
(409505,57890,967,5892,0,15,169,-1737.30,-3103.29,-179.37,1.96,7200,0,0),
(409506,57875,967,5892,0,15,169,-1741.89,-3092.20,-180.61,1.96,7200,0,0),
(409507,57877,967,5892,0,15,169,-1754.12,-3105.01,-179.16,1.74,7200,0,0),
(409508,57877,967,5892,0,15,169,-1724.19,-3092.62,-179.09,2.19,7200,0,0),
(409509,57877,967,5892,0,15,169,-1741.07,-3081.90,-180.16,2.05,7200,0,0),
(409510,57890,967,5892,0,15,169,-1696.71,-3005.30,-179.32,3.53,7200,0,0),
(409511,57875,967,5892,0,15,169,-1707.80,-3009.89,-180.53,3.53,7200,0,0),
(409512,57877,967,5892,0,15,169,-1694.99,-3022.12,-179.34,3.31,7200,0,0),
(409513,57877,967,5892,0,15,169,-1707.38,-2992.19,-178.80,3.76,7200,0,0),
(409514,57877,967,5892,0,15,169,-1718.10,-3009.07,-180.07,3.62,7200,0,0),
(409520,57387,967,5892,0,15,169,-1755.54,-1868.77,-224.86,6.02,7200,0,2),
(409521,57384,967,5892,0,15,169,-1762.66,-1867.39,-225.18,6.02,7200,0,0),
(409522,57388,967,5892,0,15,169,-1769.91,-1867.01,-225.59,6.02,7200,0,0),
(409523,57384,967,5892,0,15,169,-1755.54,-1969.23,-224.93,0.26,7200,0,2),
(409524,57388,967,5892,0,15,169,-1762.66,-1970.61,-225.26,0.26,7200,0,0),
(409525,57387,967,5892,0,15,169,-1769.91,-1970.99,-225.12,0.26,7200,0,0),
(409526,57386,967,5892,0,15,169,-1805.77,-1882.23,-225.20,3.93,7200,0,2),
(409527,57387,967,5892,0,15,169,-1800.29,-1877.47,-224.79,3.93,7200,0,0),
(409528,57333,967,5892,0,15,169,-1794.21,-1873.52,-224.74,3.93,7200,0,0),
(409529,57384,967,5892,0,15,169,-1805.77,-1955.77,-225.15,2.36,7200,0,2),
(409530,57333,967,5892,0,15,169,-1800.29,-1960.53,-225.13,2.36,7200,0,0),
(409531,57382,967,5892,0,15,169,-1794.21,-1964.48,-224.68,2.36,7200,0,0),
(409532,57386,967,5892,0,15,169,-1787.64,-1967.55,-224.52,2.36,7200,0,0);
DELETE FROM `creature_formations` WHERE `MemberGUID` BETWEEN 409500 AND 409540;
INSERT INTO `creature_formations` (`LeaderGUID`,`MemberGUID`,`FollowDistance`,`FollowAngle`,`GroupAI`,`InversionPoint1`,`InversionPoint2`) VALUES
(409500,409500,0,0,3,-1,-1),
(409500,409501,0,0,3,-1,-1),
(409500,409502,0,0,3,-1,-1),
(409500,409503,0,0,3,-1,-1),
(409500,409504,0,0,3,-1,-1),
(409505,409505,0,0,3,-1,-1),
(409505,409506,0,0,3,-1,-1),
(409505,409507,0,0,3,-1,-1),
(409505,409508,0,0,3,-1,-1),
(409505,409509,0,0,3,-1,-1),
(409510,409510,0,0,3,-1,-1),
(409510,409511,0,0,3,-1,-1),
(409510,409512,0,0,3,-1,-1),
(409510,409513,0,0,3,-1,-1),
(409510,409514,0,0,3,-1,-1),
(409520,409520,0,0,515,-1,-1),
(409520,409521,8,150,515,-1,-1),
(409520,409522,8,210,515,-1,-1),
(409523,409523,0,0,515,-1,-1),
(409523,409524,8,150,515,-1,-1),
(409523,409525,8,210,515,-1,-1),
(409526,409526,0,0,515,-1,-1),
(409526,409527,8,150,515,-1,-1),
(409526,409528,8,210,515,-1,-1),
(409529,409529,0,0,515,-1,-1),
(409529,409530,8,150,515,-1,-1),
(409529,409531,8,210,515,-1,-1),
(409529,409532,14,180,515,-1,-1);
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 409500 AND 409540;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(409520,4095200,1,3,''),
(409523,4095230,1,3,''),
(409526,4095260,1,3,''),
(409529,4095290,1,3,'');
DELETE FROM `waypoint_data` WHERE `id` IN (4095200,4095230,4095260,4095290);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`) VALUES
(4095200,1,-1755.54,-1868.77,-224.96),
(4095200,2,-1743.00,-1873.97,-225.04),
(4095200,3,-1732.23,-1882.23,-225.36),
(4095200,4,-1723.97,-1893.00,-224.88),
(4095200,5,-1718.77,-1905.54,-225.38),
(4095200,6,-1723.97,-1893.00,-224.88),
(4095200,7,-1732.23,-1882.23,-225.36),
(4095200,8,-1743.00,-1873.97,-225.04),
(4095230,1,-1755.54,-1969.23,-225.03),
(4095230,2,-1743.00,-1964.03,-224.76),
(4095230,3,-1732.23,-1955.77,-225.46),
(4095230,4,-1723.97,-1945.00,-225.85),
(4095230,5,-1718.77,-1932.46,-225.21),
(4095230,6,-1723.97,-1945.00,-225.85),
(4095230,7,-1732.23,-1955.77,-225.46),
(4095230,8,-1743.00,-1964.03,-224.76),
(4095260,1,-1805.77,-1882.23,-225.30),
(4095260,2,-1814.03,-1893.00,-224.82),
(4095260,3,-1819.23,-1905.54,-224.69),
(4095260,4,-1814.03,-1893.00,-224.82),
(4095260,5,-1805.77,-1882.23,-225.30),
(4095260,6,-1795.00,-1873.97,-224.81),
(4095260,7,-1782.46,-1868.77,-225.22),
(4095260,8,-1795.00,-1873.97,-224.81),
(4095290,1,-1805.77,-1955.77,-225.25),
(4095290,2,-1814.03,-1945.00,-224.62),
(4095290,3,-1819.23,-1932.46,-224.89),
(4095290,4,-1814.03,-1945.00,-224.62),
(4095290,5,-1805.77,-1955.77,-225.25),
(4095290,6,-1795.00,-1964.03,-224.85),
(4095290,7,-1782.46,-1969.23,-224.69),
(4095290,8,-1795.00,-1964.03,-224.85);

-- the drakes which carry the players to the maws and to the summit; Nethestrasz teleported them at once before
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_drake' WHERE `entry` IN (57473,57474,57475);
UPDATE `creature_template` SET `VehicleId`=1940 WHERE `entry`=57473;
UPDATE `creature_template` SET `VehicleId`=1942 WHERE `entry`=57474;
UPDATE `creature_template` SET `VehicleId`=1943 WHERE `entry`=57475;
UPDATE `npc_spellclick_spells` SET `spell_id`=90102 WHERE `npc_entry`=57287 AND `spell_id`=109835;

-- Dragon Soul, second half (Ultraxion, Warmaster Blackhorn, Spine of Deathwing, Madness of Deathwing). Runs after the file of the first half

-- Warmaster Blackhorn: emotes of the Twilight Onslaught and of a drake which gets rid of the harpoon
DELETE FROM `creature_text` WHERE (`CreatureID`=56781 AND `GroupID`=2) OR (`CreatureID` IN (56587,56855) AND `GroupID`=1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT x.`c`, x.`g`, 0, IF(b.`Text`='', b.`Text1`, b.`Text`), x.`t`, 0, 100, 0, 0, b.`SoundEntriesID`, 0, b.`ID`, x.`r`, x.`n` FROM `broadcast_text` b JOIN (
          SELECT 56781 `c`, 2 `g`, 41 `t`, 56596 `b`, 3 `r`, 'Goriona - Twilight Onslaught' `n`
UNION ALL SELECT 56587, 1, 16, 56120, 3, 'Twilight Assault Drake - Harpoon ends'
UNION ALL SELECT 56855, 1, 16, 56120, 3, 'Twilight Assault Drake - Harpoon ends'
) x ON x.`b`=b.`ID`;
-- "COME ON!" is never heard in the encounter
DELETE FROM `creature_text` WHERE `CreatureID`=56427 AND `GroupID`=4 AND `ID`=1;
DELETE FROM `creature_text_locale` WHERE `CreatureID`=56427 AND `GroupID`=4 AND `ID`=1;

-- the films after Ultraxion (106087) and after Warmaster Blackhorn (106085) are for players only
DELETE FROM `spell_script_names` WHERE `spell_id` IN (106085,106087);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(106085,'spell_spine_play_movie'),
(106087,'spell_spine_play_movie');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (106085,106087);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,106085,0,0,31,0,4,0,0,0,0,0,'','Play Movie - Deathwing 2 - Target players'),
(13,1,106087,0,0,31,0,4,0,0,0,0,0,'','Play Movie - Deathwing 1 - Target players');

-- Spine of Deathwing: the five taunts are chosen at random, Swayze says a second line at the beginning
DELETE FROM `creature_text` WHERE (`CreatureID`=53879 AND `GroupID` BETWEEN 0 AND 2) OR (`CreatureID`=55870 AND `GroupID`=9);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT x.`c`, x.`g`, x.`i`, IF(b.`Text`='', b.`Text1`, b.`Text`), 14, 0, 100, 0, 0, b.`SoundEntriesID`, 0, b.`ID`, 3, x.`n` FROM `broadcast_text` b JOIN (
          SELECT 53879 `c`, 1 `g`, 0 `i`, 56624 `b`, 'Deathwing - taunt' `n`
UNION ALL SELECT 53879, 1, 1, 56625, 'Deathwing - taunt'
UNION ALL SELECT 53879, 1, 2, 56626, 'Deathwing - taunt'
UNION ALL SELECT 53879, 1, 3, 56623, 'Deathwing - taunt'
UNION ALL SELECT 53879, 1, 4, 55279, 'Deathwing - taunt'
UNION ALL SELECT 55870, 9, 0, 56619, 'Sky Captain Swayze - Spine of Deathwing'
) x ON x.`b`=b.`ID`;

-- Madness of Deathwing: Thrall's call to the Aspects is one of five lines, two lines had the voice of another one
DELETE FROM `creature_text` WHERE `CreatureID`=56103 AND `GroupID`=1 AND `ID` BETWEEN 1 AND 4;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT 56103, 1, x.`i`, IF(b.`Text`='', b.`Text1`, b.`Text`), 14, 0, 100, 0, 0, b.`SoundEntriesID`, 0, b.`ID`, 0, 'Thrall - Say Phase Two' FROM `broadcast_text` b JOIN (
          SELECT 1 `i`, 55844 `b`
UNION ALL SELECT 2, 55845
UNION ALL SELECT 3, 55846
UNION ALL SELECT 4, 56738
) x ON x.`b`=b.`ID`;
UPDATE `creature_text` SET `Sound`=25948 WHERE `CreatureID`=56102 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `Sound`=26353 WHERE `CreatureID`=56173 AND `GroupID`=10 AND `ID`=0;

-- Wyrmrest Summit: the speech after Hagara, Deathwing's dialogue with Alexstrasza around the twilight drakes, the lines after Ultraxion
-- 56667:0 was the text of Thrall's gossip window, he never says it
DELETE FROM `creature_text` WHERE (`CreatureID`=56667 AND `GroupID` IN (0,7,8,9)) OR (`CreatureID`=56630 AND `GroupID` IN (4,5)) OR (`CreatureID`=56665 AND `GroupID`=4) OR (`CreatureID`=56666 AND `GroupID`=2)
 OR (`CreatureID`=56664 AND `GroupID` IN (5,6)) OR `CreatureID`=55971 OR (`CreatureID`=55870 AND `GroupID`=10) OR (`CreatureID`=55294 AND `GroupID`=14);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT x.`c`, x.`g`, 0, IF(b.`Text`='', b.`Text1`, b.`Text`), x.`t`, 0, 100, 0, 0, b.`SoundEntriesID`, 0, b.`ID`, x.`r`, x.`n` FROM `broadcast_text` b JOIN (
          SELECT 56665 `c`, 4 `g`, 12 `t`, 56694 `b`, 1 `r`, 'Ysera - summit, after Hagara' `n`
UNION ALL SELECT 56666, 2, 12, 56695, 1, 'Nozdormu - summit, after Hagara'
UNION ALL SELECT 56664, 5, 12, 56696, 1, 'Kalecgos - summit, after Hagara'
UNION ALL SELECT 56630, 4, 12, 56699, 1, 'Alexstrasza - summit, after Hagara'
UNION ALL SELECT 56667, 7, 12, 56703, 1, 'Thrall - summit, after Hagara'
UNION ALL SELECT 56667, 8, 12, 56723, 1, 'Thrall - summit, after Hagara'
UNION ALL SELECT 56667, 9, 12, 56724, 1, 'Thrall - summit, after Hagara'
UNION ALL SELECT 55971, 0, 14, 56080, 3, 'Deathwing - summit, before the twilight drakes'
UNION ALL SELECT 55971, 1, 14, 56646, 3, 'Deathwing - summit, before the twilight drakes'
UNION ALL SELECT 55971, 2, 14, 55322, 3, 'Deathwing - summit, after the twilight drakes'
UNION ALL SELECT 55971, 3, 14, 56647, 3, 'Deathwing - summit, after the twilight drakes'
UNION ALL SELECT 55971, 4, 14, 56648, 3, 'Deathwing - summit, after the twilight drakes'
UNION ALL SELECT 56630, 5, 12, 56081, 1, 'Alexstrasza - summit, before the twilight drakes'
UNION ALL SELECT 55294, 14, 41, 55410, 3, 'Ultraxion - Twilight Realm'
UNION ALL SELECT 55870, 10, 14, 56629, 3, 'Sky Captain Swayze - after Ultraxion'
UNION ALL SELECT 56664, 6, 12, 56628, 1, 'Kalecgos - summit, after Ultraxion'
) x ON x.`b`=b.`ID`;
UPDATE `creature_text` SET `Type`=12 WHERE `BroadcastTextId` IN (55321,56530,56531) AND `CreatureID` IN (56665,56630,56667);

-- Twilight Assaulter: the versions for 25 players, script, damage like the other trash of this raid
UPDATE `creature_template` b JOIN `creature_template` h ON h.`entry`=(CASE b.`entry` WHEN 56249 THEN 56352 WHEN 56250 THEN 56353 WHEN 56251 THEN 56386 ELSE 56354 END)
SET b.`difficulty_entry_1`=h.`entry`, b.`DamageModifier`=12, b.`ScriptName`='npc_dragon_soul_twilight_assaulter',
 h.`minlevel`=b.`minlevel`, h.`maxlevel`=b.`maxlevel`, h.`HealthScalingExpansion`=b.`HealthScalingExpansion`, h.`faction`=b.`faction`, h.`speed_walk`=b.`speed_walk`, h.`speed_run`=b.`speed_run`,
 h.`unit_flags`=b.`unit_flags`, h.`unit_flags2`=b.`unit_flags2`, h.`HoverHeight`=b.`HoverHeight`, h.`DamageModifier`=12
WHERE b.`entry` IN (56249,56250,56251,56252);
DELETE FROM `creature_template_addon` WHERE `entry` IN (56352,56353,56354,56386);
INSERT INTO `creature_template_addon` (`entry`,`waypointPathId`,`cyclicSplinePathId`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`)
SELECT x.`h`,a.`waypointPathId`,a.`cyclicSplinePathId`,a.`mount`,a.`StandState`,a.`AnimTier`,a.`VisFlags`,a.`SheathState`,a.`PvPFlags`,a.`emote`,a.`aiAnimKit`,a.`movementAnimKit`,a.`meleeAnimKit`,a.`visibilityDistanceType`,a.`auras` FROM `creature_template_addon` a JOIN (
SELECT 56249 `b`, 56352 `h` UNION ALL SELECT 56250, 56353 UNION ALL SELECT 56251, 56386 UNION ALL SELECT 56252, 56354) x ON x.`b`=a.`entry`;
-- the place on the ground which is burned by a drake
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128 WHERE `entry`=57281;
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_kalecgos_summit' WHERE `entry`=56664;
UPDATE `creature_template` SET `ScriptName`='npc_dragon_soul_deathwing_summit' WHERE `entry`=55971;

-- Targets: the beams reach the Dragon Soul, the flames only their marker, the lightning goes from the ground to Ultraxion
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (105580,108242,108243,108471,108472,108473,109399,109405,109407,109408);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,105580,0,0,31,0,3,57281,0,0,0,0,'','Twilight Flames - Target Twilight Assaulter (ground)'),
(13,1,108242,0,0,31,0,3,56668,0,0,0,0,'','Charging the Dragon Soul - Target The Dragon Soul'),
(13,1,108243,0,0,31,0,3,56668,0,0,0,0,'','Charging the Dragon Soul - Target The Dragon Soul'),
(13,1,108471,0,0,31,0,3,56668,0,0,0,0,'','Charging the Dragon Soul - Target The Dragon Soul'),
(13,1,108472,0,0,31,0,3,56668,0,0,0,0,'','Charging the Dragon Soul - Target The Dragon Soul'),
(13,1,108473,0,0,31,0,3,56668,0,0,0,0,'','Charging the Dragon Soul - Target The Dragon Soul'),
(13,1,109399,0,0,31,0,3,45979,0,0,0,0,'','Ultraxion Intro Cosmetic Lightning - Target General Purpose Bunny JMF'),
(13,1,109407,0,0,31,0,3,45979,0,0,0,0,'','Ultraxion Intro Cosmetic Lightning - Target General Purpose Bunny JMF'),
(13,1,109408,0,0,31,0,3,45979,0,0,0,0,'','Ultraxion Intro Cosmetic Lightning - Target General Purpose Bunny JMF'),
(13,1,109405,0,0,31,0,3,55294,0,0,0,0,'','Cosmetic Lightning - Target Ultraxion');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (105580,109399,109407,109408,106042,106044,106047,106048,106049,106050,109340,109342,109344,109345,109346,109347,109349,109350,109351,109353,109354,109355,109356,109357,109358);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(105580,'spell_ultraxion_twilight_flames'),
(109399,'spell_ultraxion_intro_lightning'),
(109407,'spell_ultraxion_intro_lightning'),
(109408,'spell_ultraxion_intro_lightning'),
(106042,'spell_ultraxion_aspect_gift'),
(106044,'spell_ultraxion_aspect_gift'),
(109340,'spell_ultraxion_aspect_gift'),
(109345,'spell_ultraxion_aspect_gift'),
(109349,'spell_ultraxion_aspect_gift'),
(109350,'spell_ultraxion_aspect_gift'),
(109351,'spell_ultraxion_aspect_gift'),
(106047,'spell_ultraxion_aspect_gift'),
(106049,'spell_ultraxion_aspect_gift'),
(109342,'spell_ultraxion_aspect_gift'),
(109344,'spell_ultraxion_aspect_gift'),
(109356,'spell_ultraxion_aspect_gift'),
(109357,'spell_ultraxion_aspect_gift'),
(109358,'spell_ultraxion_aspect_gift'),
(106048,'spell_ultraxion_aspect_gift'),
(106050,'spell_ultraxion_aspect_gift'),
(109346,'spell_ultraxion_aspect_gift'),
(109347,'spell_ultraxion_aspect_gift'),
(109353,'spell_ultraxion_aspect_gift'),
(109354,'spell_ultraxion_aspect_gift'),
(109355,'spell_ultraxion_aspect_gift');

-- Deathwing and the distant Skyfire (with its cannons) are here until Ultraxion is dead, after that the Skyfire lies beside the summit
DELETE FROM `spawn_group` WHERE `groupId` IN (466,467);
DELETE FROM `spawn_group_template` WHERE `groupId` IN (466,467);
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(466,'Dragon Soul - Siege of the Wyrmrest Summit',4),
(467,'Dragon Soul - Docked Skyfire',4);
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(466,0,370606),
(466,0,370702),
(466,0,370711),
(466,0,370718),
(466,0,370719),
(466,0,370731),
(466,0,370732),
(466,0,370733),
(466,0,370734),
(466,1,224763),
(467,1,224764);
