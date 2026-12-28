-- Quests that could not be done because something they need was missing in the world:
-- spell focus objects, the scenes around them, persons who came from nowhere.
-- Places and times without a source are marked as ESTIMATE.

-- ------------------------------------------------------------------
-- Echeyakee (881): the horn needs the lair, and he came at the place of the old Barrens
-- The place is the mark of the quest map.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472800;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472800,195290,1,17,17,1,0,1,169,0,-1,-6,-2353,91.75,0,0,0,0.000000,1.000000,300,255,1); -- Echeyakee's Lair
UPDATE `event_scripts` SET `x`=-13.5,`y`=-2346.5,`z`=91.8,`o`=5.57 WHERE `id`=2980 AND `command`=10 AND `datalong`=3475; -- ESTIMATE: some yards from the player

-- ------------------------------------------------------------------
-- Leave Nothing to Chance (12277): the two entrances of Wintergarde Mine. Their model is not in the client data,
-- the server does not load such an object: the invisible model of the other focus objects.
-- ------------------------------------------------------------------
UPDATE `gameobject_template` SET `displayId`=5811 WHERE `entry`=188711;
DELETE FROM `gameobject` WHERE `guid`=472801;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472801,188711,571,65,4178,1,0,1,169,0,-1,3882.8,-868.2,111.2,0,0,0,0.000000,1.000000,300,255,1); -- Wintergarde Mine Entrance, lower
DELETE FROM `gameobject` WHERE `guid`=472802;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472802,188711,571,65,4178,1,0,1,169,0,-1,3899.9,-883.6,119.5,0,0,0,0.000000,1.000000,300,255,1); -- Wintergarde Mine Entrance, upper
-- The bomb exploded and nobody had the credit: the player who laid it gets it for the shaft that is hit.
DELETE FROM `smart_scripts` WHERE `entryorguid`=27435 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27435,0,3,0,31,0,100,0,48742,0,0,0,0,33,27436,0,0,0,0,0,23,0,0,0,0,0,0,0,'Wintergarde Mine Bomb - The explosion hits the upper mine shaft - quest credit ''Leave Nothing to Chance'''),
(27435,0,4,0,31,0,100,0,48742,0,0,0,0,33,27437,0,0,0,0,0,23,0,0,0,0,0,0,0,'Wintergarde Mine Bomb - The explosion hits the lower mine shaft - quest credit ''Leave Nothing to Chance''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=27435 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,27435,0,0,31,0,3,27436,0,0,0,0,'','Wintergarde Mine Bomb - upper mine shaft');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=27435 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,27435,0,0,31,0,3,27437,0,0,0,0,'','Wintergarde Mine Bomb - lower mine shaft');

-- ------------------------------------------------------------------
-- Bathed in Light (13642)
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472804;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472804,194343,1,331,441,1,0,1,169,0,-1,3073.65,616.1,6.46,0,0,0,0.000000,1.000000,300,255,1); -- Light of Elune Spell Focus

-- ------------------------------------------------------------------
-- The Princess Unleashed (26049, 26912)
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472808;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472808,2705,0,45,45,1,0,1,169,0,-1,-942.8,-3116.8,48.4,0,0,0,0.000000,1.000000,300,255,1); -- Shards of Myzrael

-- ------------------------------------------------------------------
-- The Blood God Hakkar (27633)
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472821;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472821,148422,109,1477,1477,1,0,1,169,0,-1,-465,276,-90.5,0,0,0,0.000000,1.000000,300,255,1); -- Evil God Spell Focus


-- ------------------------------------------------------------------
-- Gorat's Vengeance (13621): the blood calls the spirit of Gorat. He tells his story, leads the way to the hill
-- over the island, calls the captain out with an arrow and fights at the side of the player.
-- The captain stood on the corpse all the time before. Lines and order after the original, times and the way are ESTIMATE.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472803;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472803,194290,1,331,422,1,0,1,169,0,-1,1425,-2000,96.4,0,0,0,0.000000,1.000000,300,255,1); -- Spell Focus: Gorat's Corpse
DELETE FROM `creature` WHERE `guid`=470150 AND `id`=33302;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33304,33336);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|256 WHERE `entry`=33304;
DELETE FROM `creature_text` WHERE `CreatureID`=33304;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33304,0,0,'Thank you, friend. I could not rest knowing that my mission had not been completed.',12,0,100,0,0,0,33440,0,'Spirit of Gorat, he appears'),
(33304,1,0,'...and that my mens'' sacrifice had not been avenged.',12,0,100,0,0,0,33441,0,'Spirit of Gorat, he appears'),
(33304,2,0,'We must hurry, now. I sense that my time is short.',12,0,100,0,0,0,33442,0,'Spirit of Gorat, he appears'),
(33304,3,0,'Follow me closely, and prepare for battle!',12,0,100,0,0,0,33443,0,'Spirit of Gorat, he leaves'),
(33304,4,0,'Captain Elendilad conceals himself on the island ahead, cowardly issuing orders to his underlings.',12,0,100,0,0,0,33444,0,'Spirit of Gorat, on the way'),
(33304,5,0,'He must fall!',12,0,100,0,0,0,33445,0,'Spirit of Gorat, on the way'),
(33304,6,0,'Show yourself, elf-coward! Face your death with honor!',14,0,100,0,0,0,33449,0,'Spirit of Gorat, on the hill');
DELETE FROM `creature_text` WHERE `CreatureID`=33302;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33302,0,0,'How many times must I have you killed, orc?!',14,0,100,0,0,0,33455,0,'Captain Elendilad, he appears'),
(33302,1,0,'Curse you, $r vermin! This forest belongs to the Kaldorei...',12,0,100,0,0,0,33462,0,'Captain Elendilad, death');
DELETE FROM `waypoints` WHERE `entry`=33304;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(33304,1,1432.5,-2004.8,94.8,NULL,0,'Spirit of Gorat to the hill'),
(33304,2,1443.8,-2008.9,94.6,NULL,0,'Spirit of Gorat to the hill'),
(33304,3,1455,-2013,96.2,NULL,0,'Spirit of Gorat to the hill'),
(33304,4,1466.3,-2017.1,97.4,NULL,0,'Spirit of Gorat to the hill'),
(33304,5,1473.9,-2019.6,101,NULL,0,'Spirit of Gorat to the hill'),
(33304,6,1481.7,-2021.4,108,NULL,0,'Spirit of Gorat to the hill'),
(33304,7,1485.6,-2022.3,112.7,NULL,0,'Spirit of Gorat to the hill');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33304 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33304,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Just summoned - passive'),
(33304,0,1,0,54,0,100,0,0,0,0,0,0,80,3330400,0,2,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Just summoned - the story'),
(33304,0,2,0,40,0,100,0,3,33304,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - At point 3 - Say line 4'),
(33304,0,3,0,40,0,100,0,5,33304,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - At point 5 - Say line 5'),
(33304,0,4,0,58,0,100,0,0,33304,0,0,0,80,3330401,0,2,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - On the hill - the captain'),
(33304,0,5,0,38,0,100,0,1,1,0,0,0,80,3330402,0,2,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - The captain is dead - leave'),
(33304,0,6,0,60,0,100,1,300000,300000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - After 5 minutes - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3330400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3330400,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Story - Say line 0'),
(3330400,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Story - Say line 1'),
(3330400,9,2,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Story - Say line 2'),
(3330400,9,3,0,0,0,100,0,4000,4000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Story - Say line 3'),
(3330400,9,4,0,0,0,100,0,3000,3000,0,0,0,53,1,33304,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - Story - to the hill');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3330401 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3330401,9,0,0,0,0,100,0,500,500,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.89,'Spirit of Gorat - On the hill - to the island'),
(3330401,9,1,0,0,0,100,0,1000,1000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - On the hill - Yell line 6'),
(3330401,9,2,0,0,0,100,0,2500,2500,0,0,0,11,62792,2,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - On the hill - the arrow'),
(3330401,9,3,0,0,0,100,0,1000,1000,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - On the hill - ready to fight');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3330402 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3330402,9,0,0,0,0,100,0,1000,1000,0,0,0,33,33302,0,0,0,0,0,23,0,0,0,0,0,0,0,'Spirit of Gorat - The captain is dead - quest credit for his player'),
(3330402,9,1,0,0,0,100,0,5000,5000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Gorat - The captain is dead - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=62792 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62792,0,0,31,0,3,33336,0,0,0,0,'','Gorat''s Shoot - the bunny on the island');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33336 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33336,0,0,0,8,0,100,0,62792,0,0,0,0,11,62814,2,0,0,0,0,1,0,0,0,0,0,0,0,'Gorat''s Target Bunny - Hit by the arrow - Captain Elendilad');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33302 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33302,0,0,0,9,0,100,0,0,5,13600,14500,0,11,78828,2,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Elendilad - Within 0-5 Range - Cast ''Bladestorm'''),
(33302,0,1,0,0,0,100,0,8000,9000,120000,120000,0,11,78823,2,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Elendilad - In Combat - Cast ''Commanding Shout'''),
(33302,0,2,3,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Elendilad - Just summoned - Yell line 0'),
(33302,0,3,4,61,0,100,0,0,0,0,0,0,101,0,0,0,0,0,0,8,0,0,0,1484.5,-2030,113.4,1.6,'Captain Elendilad - Just summoned - his place is the hill now'),
(33302,0,4,8,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Elendilad - Just summoned - run'),
(33302,0,5,0,34,0,100,0,8,1,0,0,0,49,0,0,0,0,0,0,19,33304,40,0,0,0,0,0,'Captain Elendilad - At the hill - attack the spirit'),
(33302,0,6,7,6,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,21,60,0,0,0,0,0,0,'Captain Elendilad - On death - Say line 1'),
(33302,0,7,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,33304,100,0,0,0,0,0,'Captain Elendilad - On death - the spirit'),
(33302,0,8,9,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Elendilad - Just summoned - moves although the player is far away'),
(33302,0,9,0,61,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,1484.5,-2030,113.4,1.6,'Captain Elendilad - Just summoned - to the hill');

-- ------------------------------------------------------------------
-- Mission Improbable to As Good as it Gets (13808, 13815, 13865, 13870): the signal powder brings Krokk to the brazier,
-- one Krokk for everybody who is there (his summoning spell cannot be cast, it names the corpse of Gorat as its focus object).
-- He stood there all the time before. Kadrak hands out new powder. The time Krokk stays is an ESTIMATE: 30 minutes from the last signal.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472805;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472805,194621,1,331,430,1,0,1,169,0,-1,2610.4,-3061.2,156.3,0,0,0,0.000000,1.000000,300,255,1); -- Smoldering Brazier, spell focus
DELETE FROM `gameobject` WHERE `guid`=472823;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472823,194613,1,331,430,1,0,1,169,0,-1,2610.4,-3061.2,156.3,0,0,0,0.000000,1.000000,300,255,1); -- Smoldering Brazier, its name
DELETE FROM `creature` WHERE `guid`=470148 AND `id`=33889;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33859,33889,33837);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=63829 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,63829,0,0,31,0,3,33859,0,0,0,0,'','Sprinkle Signal Powder - the brazier');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33859 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33859,0,0,0,8,0,100,0,63829,0,0,0,0,11,63936,2,0,0,0,0,1,0,0,0,0,0,0,0,'Smoldering Brazier Bunny - Signal powder - the brazier flares up'),
(33859,0,1,0,8,0,100,0,63829,0,0,0,0,45,1,1,0,0,0,0,11,33889,40,0,0,0,0,0,'Smoldering Brazier Bunny - Signal powder - Krokk is there already'),
(33859,0,2,0,8,0,100,0,63829,0,0,0,0,12,33889,8,0,0,0,0,8,0,0,0,2583.25,-3063.91,151.2,0.52,'Smoldering Brazier Bunny - Signal powder - Krokk comes');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=33859 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,33859,0,0,29,1,33889,40,0,0,0,0,'','Smoldering Brazier Bunny - Krokk is there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=33859 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,33859,0,0,29,1,33889,40,0,1,0,0,'','Smoldering Brazier Bunny - Krokk is not there');
DELETE FROM `creature_text` WHERE `CreatureID`=33889;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33889,0,0,'You may wish to put some more signal powder on the brazier next time. I''m not sure they could see that from Orgrimmar....',12,0,100,1,0,0,34396,0,'Krokk, he comes'),
(33889,0,1,'You didn''t need to use the whole sack at once, did you?',12,0,100,1,0,0,34397,0,'Krokk, he comes'),
(33889,0,2,'When this is over, you may want to brush up on your secrecy skills....',12,0,100,1,0,0,34398,0,'Krokk, he comes');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33889 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33889,0,0,0,54,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,2605.5,-3063,156.1,0.4,'Krokk - Just summoned - to the brazier'),
(33889,0,1,0,54,0,100,0,0,0,0,0,0,67,1,7000,7000,0,0,0,1,0,0,0,0,0,0,0,'Krokk - Just summoned - timer 1'),
(33889,0,2,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Krokk - Timer 1 - Say line 0'),
(33889,0,3,0,38,0,100,0,1,1,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Krokk - Another signal - he stays longer'),
(33889,0,4,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Krokk - Another signal - Say line 0'),
(33889,0,5,0,60,0,100,0,60000,60000,60000,60000,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Krokk - Every minute - count'),
(33889,0,6,0,77,0,100,0,1,30,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Krokk - After 30 minutes - Despawn');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10481 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcFlag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10481,0,0,'I require more of the Secret Signal Powder, Kadrak.',50656,1,1,0,0,0,0,'',0,15595);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10481 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10481,0,0,0,47,0,13808,10,0,0,0,0,'','Kadrak - new powder: 13808 is not handed in yet'),
(15,10481,0,0,0,2,0,45710,1,1,1,0,0,'','Kadrak - new powder: none left'),
(15,10481,0,0,1,8,0,13808,0,0,0,0,0,'','Kadrak - new powder: 13808 is done'),
(15,10481,0,0,1,8,0,13870,0,0,1,0,0,'','Kadrak - new powder: 13870 is not done yet'),
(15,10481,0,0,1,2,0,45710,1,1,1,0,0,'','Kadrak - new powder: none left');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33837 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33837,0,0,1,62,0,100,0,10481,0,0,0,0,56,45710,1,0,0,0,0,7,0,0,0,0,0,0,0,'Kadrak - Gossip option 0 - Secret Signal Powder'),
(33837,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kadrak - Gossip option 0 - close the menu');

-- ------------------------------------------------------------------
-- Keep the Fires Burning (13890): the blubber is melted at the forge of Zoram'gar, a click on the fire of the
-- lighthouse pours one oil into it. Before, everybody near the fire had the credit without any oil.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472806;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472806,195026,1,331,2897,1,0,1,169,0,-1,3349,1011,3.7,0,0,0,0.000000,1.000000,300,255,1); -- Zoram'gar Forge
-- Nobody had the blubber: the Mystlash Hydras of the coast. The chance is an ESTIMATE.
DELETE FROM `creature_loot_template` WHERE `Entry` IN (3721,3722) AND `Item`=46365;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(3721,46365,0,80,1,0,1,0,1,1,NULL),
(3722,46365,0,80,1,0,1,0,1,1,NULL);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=195024;
DELETE FROM `smart_scripts` WHERE `entryorguid`=195024 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(195024,1,0,0,64,0,100,0,0,0,0,0,0,134,65203,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lighthouse Fire - Used - the player throws the oil');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=65203 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,65203,0,0,31,0,3,34329,0,0,0,0,'','Throw Oil - the lighthouse');
DELETE FROM `smart_scripts` WHERE `entryorguid`=34329 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34329,0,0,0,8,0,100,0,65203,0,0,0,0,33,34329,0,0,0,0,0,7,0,0,0,0,0,0,0,'Zoram''gar Lighthouse Bunny - Hit by the oil - quest credit 34329');

-- ------------------------------------------------------------------
-- The Titans' Terminal (13918): the detector works at the whole beach, shows the buried debris, and the archaeologists
-- see the message at the hand-in. Lines and order after the original, times are ESTIMATE.
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34356,34342);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=65300 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,65300,0,0,31,0,3,34356,0,0,0,0,'','Locate Artifact - Buried Treasure Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=34356 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,34356,0,0,30,1,195085,20,0,1,0,0,'','Buried Treasure Bunny - no focus object near');
DELETE FROM `smart_scripts` WHERE `entryorguid`=34356 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34356,0,0,0,11,0,100,0,0,0,0,0,0,50,195085,0,0,0,0,0,1,0,0,0,0,0,0,0,'Buried Treasure Bunny - On respawn - the beach as spell focus'),
(34356,0,1,0,8,0,100,0,65300,0,60000,60000,0,85,65306,2,0,0,0,0,1,0,0,0,0,0,0,0,'Buried Treasure Bunny - Hit by the detector - Buried Debris');
DELETE FROM `creature_text` WHERE `CreatureID`=34342 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34342,0,0,'Let''s see what this artifact tells us...',12,0,100,0,0,0,34537,0,'Jr. Archaeologist Ferd, The Titans'' Terminal'),
(34342,1,0,'I knew it! It''s calling up a message!',12,0,100,5,0,0,34538,0,'Jr. Archaeologist Ferd, The Titans'' Terminal'),
(34342,2,0,'Amazing. Prospector Remtravel''s done it again! We''ll see if Ironforge can make sense of this.',12,0,100,1,0,0,34543,0,'Jr. Archaeologist Ferd, The Titans'' Terminal');
DELETE FROM `creature_text` WHERE `CreatureID`=34357;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34357,0,0,'...Diagnostic ... Diagnostic ... Fail. ',12,0,100,0,0,0,34541,0,'Aman, The Titans'' Terminal'),
(34357,1,0,'The site has been compromised. The aspects must be alerted.',12,0,100,0,0,0,34542,0,'Aman, The Titans'' Terminal');
DELETE FROM `creature_text` WHERE `CreatureID`=34340 AND `GroupID` IN (1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34340,1,0,'Kill it!',12,0,100,0,0,0,34539,0,'Archaeologist Groff, The Titans'' Terminal');
DELETE FROM `creature_text` WHERE `CreatureID`=34343 AND `GroupID` IN (8);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34343,8,0,'Mother?',12,0,100,0,0,0,34540,0,'Prospector Remtravel, The Titans'' Terminal');
DELETE FROM `smart_scripts` WHERE `entryorguid`=34342 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34342,0,0,0,20,0,100,0,13918,0,0,0,0,80,3434200,0,2,0,0,0,1,0,0,0,0,0,0,0,'Jr. Archaeologist Ferd - On quest 13918 rewarded - the message');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3434200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3434200,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Say line 0'),
(3434200,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Say line 1'),
(3434200,9,2,0,0,0,100,0,2000,2000,0,0,0,12,34357,3,25000,0,0,0,8,0,0,0,4655,575,22.7,2.9,'Jr. Archaeologist Ferd - The message - Aman appears'),
(3434200,9,3,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,19,34340,30,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Groff says line 1'),
(3434200,9,4,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,19,34357,30,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Aman says line 0'),
(3434200,9,5,0,0,0,100,0,4000,4000,0,0,0,1,8,0,0,0,0,0,19,34343,30,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Remtravel says line 8'),
(3434200,9,6,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,34357,30,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Aman says line 1'),
(3434200,9,7,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jr. Archaeologist Ferd - The message - Say line 2');


-- ------------------------------------------------------------------
-- Mistmantle's Revenge (26674): the ring calls Stalvan, his brother Tobias comes into the manor, they talk,
-- Tobias turns into a worgen and fights Stalvan together with the player.
-- Lines and order after the original, times and the way of Tobias are ESTIMATE.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472809;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472809,204811,0,10,1098,1,0,1,169,0,-1,-10372,-1252,35.9,0,0,0,0.000000,1.000000,300,255,1); -- Manor Mistmantle Spell Focus
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43797;
UPDATE `event_scripts` SET `x`=-10371.5,`y`=-1253.5,`z`=35.95 WHERE `id`=25759 AND `command`=10 AND `datalong`=315; -- he stood in the rubble
DELETE FROM `creature_text` WHERE `CreatureID`=315;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(315,0,0,'My ring... Who holds my family ring... Tilloa, is that you?',12,0,100,0,0,0,43963,0,'Stalvan Mistmantle, he appears'),
(315,1,0,'Tobias...',12,0,100,0,0,0,43964,0,'Stalvan Mistmantle, the brothers'),
(315,2,0,'It''s all true, brother. Every word. You doubted it?',12,0,100,1,0,0,43965,0,'Stalvan Mistmantle, the brothers'),
(315,3,0,'You know why!',12,0,100,5,0,0,43968,0,'Stalvan Mistmantle, the brothers'),
(315,4,0,'Surely you''ve felt anger. Anger so foul and vicious that it makes you want to tear someone to shreds...',12,0,100,1,0,0,43978,0,'Stalvan Mistmantle, the brothers'),
(315,5,0,'Aren''t you feeling it right now?',12,0,100,1,0,0,43979,0,'Stalvan Mistmantle, the brothers'),
(315,6,0,'You see, brother... we''re not so different...',12,0,100,0,0,0,43981,0,'Stalvan Mistmantle, death');
DELETE FROM `creature_text` WHERE `CreatureID`=43797;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43797,0,0,'Brother!',12,0,100,5,0,0,43966,0,'Tobias Mistmantle, he comes'),
(43797,1,0,'Tell me it''s not true, brother. Tell me you didn''t die a murderer!',12,0,100,1,0,0,43967,0,'Tobias Mistmantle, the brothers'),
(43797,2,0,'But why?! How could you?',12,0,100,5,0,0,43973,0,'Tobias Mistmantle, the brothers'),
(43797,3,0,'No... NO! STOP IT!',14,0,100,0,0,0,43980,0,'Tobias Mistmantle, he turns into a worgen'),
(43797,4,0,'No...',12,0,100,0,0,0,43982,0,'Tobias Mistmantle, Stalvan is dead');
DELETE FROM `waypoints` WHERE `entry`=43797;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(43797,1,-10384.5,-1242.5,37,NULL,0,'Tobias Mistmantle into the manor'),
(43797,2,-10372.8,-1243.5,35.8,NULL,0,'Tobias Mistmantle into the manor'),
(43797,3,-10361,-1246.5,35.3,NULL,0,'Tobias Mistmantle into the manor'),
(43797,4,-10358,-1249,35.3,NULL,0,'Tobias Mistmantle into the manor'),
(43797,5,-10358.5,-1254,35.3,NULL,0,'Tobias Mistmantle into the manor'),
(43797,6,-10362,-1256.4,35.9,NULL,0,'Tobias Mistmantle into the manor'),
(43797,7,-10367,-1254.4,35.9,NULL,0,'Tobias Mistmantle into the manor');
DELETE FROM `waypoints` WHERE `entry`=4379700;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(4379700,1,-10362,-1256.4,35.9,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,2,-10358.5,-1254,35.3,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,3,-10358,-1249,35.3,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,4,-10361,-1246.5,35.3,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,5,-10372.8,-1243.5,35.8,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,6,-10384.5,-1242.5,37,NULL,0,'Tobias Mistmantle out of the manor'),
(4379700,7,-10392.5,-1242.6,38.7,NULL,0,'Tobias Mistmantle out of the manor');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=315 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,315,0,0,29,1,315,40,0,1,0,0,'','Stalvan Mistmantle - he was not called by somebody else');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=13 AND `SourceEntry`=315 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,13,315,0,0,29,1,315,40,0,0,0,0,'','Stalvan Mistmantle - somebody else called him already');
DELETE FROM `smart_scripts` WHERE `entryorguid`=315 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(315,0,0,13,54,0,100,0,0,0,0,0,0,12,43797,3,240000,0,0,0,8,0,0,0,-10392.5,-1242.6,38.8,0,'Stalvan Mistmantle - Just summoned - Tobias comes'),
(315,0,13,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Just summoned - set active'),
(315,0,12,0,54,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Just summoned - somebody else called him already - Despawn'),
(315,0,14,0,1,0,100,1,90000,90000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Nobody fights him - Despawn'),
(315,0,1,2,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Just summoned - passive'),
(315,0,2,3,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Just summoned - cannot be attacked'),
(315,0,3,0,61,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Just summoned - timer 1'),
(315,0,4,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Timer 1 - Say line 0'),
(315,0,5,0,38,0,100,0,1,1,0,0,0,80,31500,0,2,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - Tobias is there - the brothers talk'),
(315,0,6,7,6,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - On death - Say line 6'),
(315,0,7,8,61,0,100,0,0,0,0,0,0,33,315,0,0,0,0,0,18,30,0,0,0,0,0,0,'Stalvan Mistmantle - On death - quest credit for the helpers of Tobias'),
(315,0,8,0,61,0,100,0,0,0,0,0,0,45,2,2,0,0,0,0,11,43797,60,0,0,0,0,0,'Stalvan Mistmantle - On death - Tobias'),
(315,0,9,0,0,0,100,0,4000,7000,16000,18000,0,11,85234,0,0,0,0,0,2,0,0,0,0,0,0,0,'Stalvan Mistmantle - In Combat - Cast ''Fetid Breath'''),
(315,0,10,0,0,0,100,0,2000,3000,65000,68000,0,11,3105,0,0,0,0,0,2,0,0,0,0,0,0,0,'Stalvan Mistmantle - In Combat - Cast ''Curse of Stalvan'''),
(315,0,11,0,7,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - On evade - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=31500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(31500,9,0,0,0,0,100,0,2500,2500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Say line 1'),
(31500,9,1,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,43797,40,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Tobias says line 1'),
(31500,9,2,0,0,0,100,0,5000,5000,0,0,0,5,11,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - laugh'),
(31500,9,3,0,0,0,100,0,2500,2500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Say line 2'),
(31500,9,4,0,0,0,100,0,4500,4500,0,0,0,1,2,0,0,0,0,0,19,43797,40,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Tobias says line 2'),
(31500,9,5,0,0,0,100,0,3500,3500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Say line 3'),
(31500,9,6,0,0,0,100,0,3000,3000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Say line 4'),
(31500,9,7,0,0,0,100,0,6500,6500,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Say line 5'),
(31500,9,8,0,0,0,100,0,3000,3000,0,0,0,45,1,1,0,0,0,0,11,43797,40,0,0,0,0,0,'Stalvan Mistmantle - The brothers - Tobias turns into a worgen'),
(31500,9,9,0,0,0,100,0,2000,2000,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - can be attacked'),
(31500,9,10,0,0,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stalvan Mistmantle - The brothers - aggressive'),
(31500,9,11,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,43797,40,0,0,0,0,0,'Stalvan Mistmantle - The brothers - attack Tobias');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43797 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43797,0,12,0,54,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Just summoned - set active'),
(43797,0,13,0,1,0,100,1,120000,120000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Nobody fights - Despawn'),
(43797,0,0,1,54,0,100,0,0,0,0,0,0,3,0,31161,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Just summoned - human'),
(43797,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Just summoned - passive'),
(43797,0,2,0,61,0,100,0,0,0,0,0,0,53,1,43797,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Just summoned - into the manor'),
(43797,0,3,4,58,0,100,0,0,43797,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - In the manor - Say line 0'),
(43797,0,4,5,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,19,315,40,0,0,0,0,0,'Tobias Mistmantle - In the manor - to his brother'),
(43797,0,5,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,315,40,0,0,0,0,0,'Tobias Mistmantle - In the manor - Stalvan answers'),
(43797,0,6,7,38,0,100,0,1,1,0,0,0,3,0,33508,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Data 1 - worgen'),
(43797,0,7,8,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Data 1 - Yell line 3'),
(43797,0,8,9,61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Data 1 - aggressive'),
(43797,0,9,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,315,40,0,0,0,0,0,'Tobias Mistmantle - Data 1 - attack Stalvan'),
(43797,0,10,0,38,0,100,0,2,2,0,0,0,80,4379701,0,2,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Stalvan is dead - leave'),
(43797,0,11,0,58,0,100,0,0,4379700,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Out of the manor - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4379701 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4379701,9,0,0,0,0,100,0,2500,2500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Stalvan is dead - Say line 4'),
(4379701,9,1,0,0,0,100,0,3000,3000,0,0,0,53,1,4379700,0,0,0,0,1,0,0,0,0,0,0,0,'Tobias Mistmantle - Stalvan is dead - out of the manor');

-- ------------------------------------------------------------------
-- Peace at Last (27291): time to read the lines, the credit for the wreath, for everybody at the monument.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472814;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472814,186324,1,15,15,1,0,1,169,0,-1,-3532,-4317,6.9,0,0,0,0.000000,1.000000,300,255,1); -- Hyal Family Monument
DELETE FROM `smart_scripts` WHERE `entryorguid`=23768 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23768,0,1,0,54,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Just summoned - set active'),
(23768,0,2,0,54,0,100,0,0,0,0,0,0,33,23768,0,0,0,0,0,18,25,0,0,0,0,0,0,'Lynn Hyal - Just summoned - the wreath is laid, quest credit ''Peace at Last'''),
(23768,0,0,0,54,0,100,0,0,0,0,0,0,80,2376800,0,2,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Just summoned - the scene'),
(23768,0,3,0,54,0,100,0,0,0,0,0,0,41,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Just summoned - she stands here already, the running scene is for both');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=23768 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,23768,0,0,29,1,23768,10,0,1,0,0,'','Lynn Hyal - the scene begins only once');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=23768 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,23768,0,0,29,1,23768,10,0,0,0,0,'','Lynn Hyal - another one stands here already');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2376800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2376800,9,0,0,0,0,100,0,1000,1000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Say line 1'),
(2376800,9,1,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Say line 2'),
(2376800,9,2,0,0,0,100,0,5000,5000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Say line 3'),
(2376800,9,3,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Say line 4'),
(2376800,9,4,0,0,0,100,0,8000,8000,0,0,0,66,0,0,0,0,0,0,19,23768,10,0,0,0,0,0,'Lynn Hyal - Scene - Jimmy turns to his mother'),
(2376800,9,5,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,19,23769,10,0,0,0,0,0,'Lynn Hyal - Scene - Jimmy says line 1'),
(2376800,9,6,0,0,0,100,0,3000,3000,0,0,0,66,0,0,0,0,0,0,19,23769,10,0,0,0,0,0,'Lynn Hyal - Scene - to Jimmy'),
(2376800,9,7,0,0,0,100,0,500,500,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - kneel'),
(2376800,9,8,0,0,0,100,0,500,500,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Say line 5'),
(2376800,9,9,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,19,23769,10,0,0,0,0,0,'Lynn Hyal - Scene - Jimmy vanishes'),
(2376800,9,10,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lynn Hyal - Scene - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23769;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23769 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23769,0,0,0,54,0,100,0,0,0,0,0,0,41,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Jimmy Hyal - Just summoned - he stands here already');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=23769 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,23769,0,0,29,1,23769,10,0,0,0,0,'','Jimmy Hyal - another one stands here already');

-- ------------------------------------------------------------------
-- Something that Burns (27135): the totem at a lava pool of the Blood Trail calls Magmatooth, he has the heart.
-- Before, every Living Blood had it. The pools with a liquid are measured, the other places are the marks of the
-- quest map (ESTIMATE).
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472810;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472810,205232,646,5042,5418,1,0,1,169,0,-1,810,195.5,-60.5,0,0,0,0.000000,1.000000,300,255,1); -- Blood Trail Lava Pool Spell Focus
DELETE FROM `gameobject` WHERE `guid`=472811;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472811,205232,646,5042,5418,1,0,1,169,0,-1,799,123,-66.5,0,0,0,0.000000,1.000000,300,255,1); -- Blood Trail Lava Pool Spell Focus
DELETE FROM `gameobject` WHERE `guid`=472812;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472812,205232,646,5042,5418,1,0,1,169,0,-1,830,15,-70,0,0,0,0.000000,1.000000,300,255,1); -- Blood Trail Lava Pool Spell Focus
DELETE FROM `gameobject` WHERE `guid`=472813;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472813,205232,646,5042,5418,1,0,1,169,0,-1,819,459,-68.2,0,0,0,0.000000,1.000000,300,255,1); -- Blood Trail Lava Pool Spell Focus
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45100,45099,42574);
DELETE FROM `creature_loot_template` WHERE `Entry`=43123 AND `Item`=60837;
UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE `Entry`=45099 AND `Item`=60837;
DELETE FROM `creature_text` WHERE `CreatureID`=45099;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45099,0,0,'Deepholm? I hate this place. Wait... you''re not Initiate Goldmine!',14,0,100,0,0,0,45238,0,'Magmatooth, he appears'),
(45099,1,0,'I know what you''re after. I can sense it!',14,0,100,0,0,0,45239,0,'Magmatooth, he appears'),
(45099,2,0,'This is not in my contract! Die, $r!',14,0,100,0,0,0,45240,0,'Magmatooth, he attacks'),
(45099,3,0,'NOOOOOO! You tell Goldmine he''s a dead goblin! Our contract is over!',14,0,100,0,0,0,45236,0,'Magmatooth, death');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45100 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,45100,0,0,29,1,45099,40,0,1,0,0,'','Goldmine''s Fire Totem - no Magmatooth near');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45100 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45100,0,0,0,54,0,100,0,0,0,0,0,0,12,45099,4,120000,0,0,0,1,0,0,0,0,0,0,0,'Goldmine''s Fire Totem - Just summoned - Magmatooth');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45099 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45099,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - Just summoned - passive'),
(45099,0,1,2,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - Just summoned - cannot be attacked'),
(45099,0,2,3,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Magmatooth - Just summoned - to the player'),
(45099,0,3,0,61,0,100,0,0,0,0,0,0,80,4509900,0,2,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - Just summoned - his lines'),
(45099,0,4,0,6,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - On death - Yell line 3');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4509900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4509900,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - His lines - Yell line 0'),
(4509900,9,1,0,0,0,100,0,4500,4500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - His lines - Yell line 1'),
(4509900,9,2,0,0,0,100,0,4000,4000,0,0,0,1,2,0,1,0,0,0,21,40,0,0,0,0,0,0,'Magmatooth - His lines - Yell line 2'),
(4509900,9,3,0,0,0,100,0,1000,1000,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - His lines - can be attacked'),
(4509900,9,4,0,0,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magmatooth - His lines - aggressive'),
(4509900,9,5,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Magmatooth - His lines - attack');
DELETE FROM `creature_text` WHERE `CreatureID`=42574;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(42574,0,0,'Eureka!',12,0,100,5,0,0,43515,0,'Initiate Goldmine, Something that Burns is done'),
(42574,1,0,'I''m not made of fire totems, you know!',12,0,100,1,0,0,45242,0,'Initiate Goldmine, a new totem');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11641 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcFlag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11641,0,0,'Um, Goldmine, I seem to have misplaced your fire totem.',45241,1,1,0,0,0,0,'',0,15595);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11641 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11641,0,0,0,47,0,27135,8,0,0,0,0,'','Goldmine - new totem: 27135 is running'),
(15,11641,0,0,0,2,0,60834,1,1,1,0,0,'','Goldmine - new totem: none left');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42574 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42574,0,0,0,20,0,100,0,27135,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - On quest 27135 rewarded - Say line 0'),
(42574,0,1,2,62,0,100,0,11641,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Initiate Goldmine - Gossip option 0 - Say line 1'),
(42574,0,2,3,61,0,100,0,0,0,0,0,0,56,60834,1,0,0,0,0,7,0,0,0,0,0,0,0,'Initiate Goldmine - Gossip option 0 - Goldmine''s Fire Totem'),
(42574,0,3,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Initiate Goldmine - Gossip option 0 - close the menu');


-- ------------------------------------------------------------------
-- Amidst Death, Life (27421): Rayne's Seeds need the centre of a ziggurat; the flowers spread over the floor and wither.
-- The aura of the flowers is from the client data, the spreading time is an ESTIMATE.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472816;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472816,205434,0,139,2258,1,0,1,169,0,-1,2406.4,-3801.1,185.6,0,0,0,0.000000,1.000000,300,255,1); -- Fungal Vale Necropolis Spell Focus, southeast
DELETE FROM `gameobject` WHERE `guid`=472817;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472817,205434,0,139,2258,1,0,1,169,0,-1,2509.8,-3645.2,186.7,0,0,0,0.000000,1.000000,300,255,1); -- Fungal Vale Necropolis Spell Focus, west
DELETE FROM `gameobject` WHERE `guid`=472818;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472818,205434,0,139,2258,1,0,1,169,0,-1,2562.5,-3810.2,185.1,0,0,0,0.000000,1.000000,300,255,1); -- Fungal Vale Necropolis Spell Focus, northeast
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45485;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45486 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45486,0,0,1,8,0,100,0,84964,0,0,0,0,33,45486,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller SE - On spell 84964 hit - quest credit 45486'),
(45486,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,45485,50,0,0,0,0,0,'Necropolis Flower Controller SE - On spell 84964 hit - the flowers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45487 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45487,0,0,1,8,0,100,0,84964,0,0,0,0,33,45487,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller NE - On spell 84964 hit - quest credit 45487'),
(45487,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,45485,50,0,0,0,0,0,'Necropolis Flower Controller NE - On spell 84964 hit - the flowers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45488 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45488,0,0,1,8,0,100,0,84964,0,0,0,0,33,45488,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller W - On spell 84964 hit - quest credit 45488'),
(45488,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,45485,50,0,0,0,0,0,'Necropolis Flower Controller W - On spell 84964 hit - the flowers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45485 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45485,0,0,0,38,0,100,0,1,1,0,0,0,67,1,200,6000,0,0,0,1,0,0,0,0,0,0,0,'Necropolis Flowers - Seeds planted - timer 1'),
(45485,0,1,0,59,0,100,0,1,0,0,0,0,85,84961,2,0,0,0,0,1,0,0,0,0,0,0,0,'Necropolis Flowers - Timer 1 - bloom');

-- ------------------------------------------------------------------
-- Argent Call: The Trial of the Crypt (27464): the scroll read in the crypt calls Lord Raymond George, he sends
-- four Argent Wardens and then fights himself. Gidwin and Tarenar go with the player.
-- Lines and order after the original, times and the place of Lord Raymond George are ESTIMATE.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472819;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472819,205535,0,139,2268,1,0,1,169,0,-1,2323,-5398,75.5,0,0,0,0.000000,1.000000,300,255,1); -- Light's Hope Chapel Crypt
DELETE FROM `event_scripts` WHERE `id`=26356;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(26356,1,10,45707,600000,0,2323.2,-5390.5,75.6,4.71);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45707,45698);
DELETE FROM `creature_text` WHERE `CreatureID`=45707;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45707,0,0,'Let the trial begin.  Rise, champions!  Rise, and meet these three in combat!',12,0,100,1,0,0,45805,0,'Lord Raymond George, the trial begins'),
(45707,1,0,'Your warm-up is complete.  Now, the real trial begins!',12,0,100,1,0,0,45806,0,'Lord Raymond George, he fights himself'),
(45707,2,0,'Well-done, heroes.  You have passed my test of combat.',12,0,100,0,0,0,45812,0,'Lord Raymond George, he is beaten');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45707 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,45707,0,0,29,1,45707,40,0,0,0,0,'','Lord Raymond George - a trial is running already');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=45707 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,45707,0,0,29,1,45707,40,0,1,0,0,'','Lord Raymond George - no other trial is running');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45707 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45707,0,0,0,54,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Just summoned - a trial is running already - Despawn'),
(45707,0,1,10,54,0,100,0,0,0,0,0,0,80,4570700,0,2,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Just summoned - the trial'),
(45707,0,10,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Just summoned - set active'),
(45707,0,2,3,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Just summoned - passive'),
(45707,0,3,0,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Just summoned - cannot be attacked'),
(45707,0,4,0,38,0,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - A warden is dead - count'),
(45707,0,5,0,77,0,100,0,1,4,0,0,0,80,4570701,0,2,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - Four wardens are dead - he fights himself'),
(45707,0,6,0,38,0,100,0,2,2,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The wardens have won - Despawn'),
(45707,0,7,0,7,1,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - On evade - Despawn'),
(45707,0,8,9,6,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - On death - Say line 2'),
(45707,0,9,0,61,0,100,0,0,0,0,0,0,33,45707,0,0,0,0,0,18,50,0,0,0,0,0,0,'Lord Raymond George - On death - quest credit for everybody in the crypt');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4570700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4570700,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The trial - Say line 0'),
(4570700,9,1,0,0,0,100,0,5000,5000,0,0,0,11,85263,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The trial - Argent Warden northwest'),
(4570700,9,2,0,0,0,100,0,0,0,0,0,0,11,85264,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The trial - Argent Warden northeast'),
(4570700,9,3,0,0,0,100,0,0,0,0,0,0,11,85265,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The trial - Argent Warden southeast'),
(4570700,9,4,0,0,0,100,0,0,0,0,0,0,11,85266,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - The trial - Argent Warden southwest');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4570701 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4570701,9,0,0,0,0,100,0,2500,2500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - He fights himself - Say line 1'),
(4570701,9,1,0,0,0,100,0,3500,3500,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - He fights himself - can be attacked'),
(4570701,9,2,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - He fights himself - phase 1'),
(4570701,9,3,0,0,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Raymond George - He fights himself - aggressive'),
(4570701,9,4,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,50,0,0,0,0,0,0,'Lord Raymond George - He fights himself - attack');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45698 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45698,0,0,0,54,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,0,1,0,0,0,0,0,0,0,'Argent Warden - Just summoned - timer 1'),
(45698,0,1,0,59,0,100,0,1,0,0,0,0,49,0,0,0,0,0,0,21,50,0,0,0,0,0,0,'Argent Warden - Timer 1 - attack'),
(45698,0,2,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,23,0,0,0,0,0,0,0,'Argent Warden - On death - Lord Raymond George counts'),
(45698,0,3,4,7,0,100,0,0,0,0,0,0,45,2,2,0,0,0,0,23,0,0,0,0,0,0,0,'Argent Warden - On evade - the trial is over'),
(45698,0,4,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Argent Warden - On evade - Despawn');
-- the summoning spells work at Light's Hope Chapel only, as long as the quest is in the log
DELETE FROM `spell_area` WHERE `spell` IN (85217,85218,85334);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(85217,2268,27464,0,0,0,2,3,10,0), -- Summon Tarenar Sunstrike
(85218,2268,27464,0,0,0,2,3,10,0), -- Summon Gidwin Goldbraids
(85334,2273,27482,0,0,0,2,3,8,0); -- Summon Vex'tul, in Zul'Mashar
DELETE FROM `creature_text` WHERE `CreatureID`=45677;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45677,0,0,'Did you see that, Tarenar?',12,0,100,0,0,0,50403,0,'Gidwin Goldbraids, in the fight'),
(45677,0,1,'Ka-boom!',12,0,100,0,0,0,50404,0,'Gidwin Goldbraids, in the fight'),
(45677,0,2,'FOR CLAN WILDHAMMER!',12,0,100,0,0,0,50405,0,'Gidwin Goldbraids, in the fight'),
(45677,0,3,'Can we slow down just a bit?',12,0,100,0,0,0,50406,0,'Gidwin Goldbraids, in the fight'),
(45677,0,4,'I can''t believe we''re actually fighting for the Crusade!',12,0,100,0,0,0,50407,0,'Gidwin Goldbraids, in the fight'),
(45677,0,5,'Take that, ye beardless coward!',12,0,100,0,0,0,50408,0,'Gidwin Goldbraids, in the fight'),
(45677,0,6,'When I''m done with ye, ye won''t have a toe to stand on!',12,0,100,0,0,0,50409,0,'Gidwin Goldbraids, in the fight'),
(45677,0,7,'Say goodbye to yer kneecaps, baddie!',12,0,100,0,0,0,50410,0,'Gidwin Goldbraids, in the fight');
UPDATE `creature_template` SET `ScriptName`='npc_fionas_caravan_companion' WHERE `entry` IN (45677,45678,45741);

-- ------------------------------------------------------------------
-- Into the Flames (27482): Vex'tul meets the player in Zul'Mashar (area of his summoning spell), says goodbye at the bonfire of Zul'Mashar and jumps into it.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472820;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472820,205536,0,139,2273,1,0,1,169,0,-1,3464.2,-5005.5,202.5,0,0,0,0.000000,1.000000,300,255,1); -- Zul'Mashar Ziggurat Bonfire
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85327 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85327,0,0,31,0,3,41200,0,0,0,0,'','Destroy Thresh''jin''s Remains - the bonfire');
DELETE FROM `creature_text` WHERE `CreatureID`=45741;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45741,0,0,'I will be goin'' now.  I have no reason to remain here.  I may be undead, but my will is my own.',12,0,100,1,0,0,45810,0,'Vex''tul, Into the Flames'),
(45741,1,0,'I will see you in green fields on the other side, $n.',12,0,100,1,0,0,45811,0,'Vex''tul, Into the Flames');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (85308,85327);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85308,'spell_the_trial_of_the_crypt'),
(85327,'spell_destroy_threshjins_remains');


-- ------------------------------------------------------------------
-- The Battle of Darrowshire (27390): the relic bundle needs the town square. A lost battle failed the quest of the old world
-- (5721), since patch 4.0.3a the bundle simply starts it again. One battle at a time. Joseph Redpath was gone after some
-- seconds: he waits for the players now and goes to Pamela after the first talk (the times are an ESTIMATE).
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472807;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472807,177528,0,139,2262,1,0,1,169,0,-1,1445,-3701,79.6,0,0,0,0.000000,1.000000,300,255,1); -- Darrowshire Town Square spell focus
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid` IN (1093701,1094400) AND `action_type`=6 AND `action_param1`=5721;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=177526 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,177526,1,0,29,1,10937,150,0,1,0,0,'','Relic Bundle - no battle is running');
DELETE FROM `creature_text` WHERE `CreatureID`=10937 AND `GroupID` IN (1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(10937,1,0,'Help Joseph Carlin''s troops defend Darrowshire!',41,0,100,0,0,0,45680,0,'Captain Redpath, the battle begins');
DELETE FROM `creature_text` WHERE `CreatureID`=10945 AND `GroupID` IN (4);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(10945,4,0,'Horgus the Ravager has appeared!  Kill him quickly!',41,0,100,0,0,0,45682,0,'Davil Crokford, Horgus appears');
DELETE FROM `smart_scripts` WHERE `entryorguid`=17752600 AND `source_type`=9 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(17752600,9,1,0,0,0,100,0,1000,1000,0,0,0,1,1,0,0,0,0,0,19,10937,60,0,0,0,0,0,'Relic - action list - Help the troops');
DELETE FROM `smart_scripts` WHERE `entryorguid`=10937 AND `source_type`=0 AND `id` IN (10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10937,0,10,0,63,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Redpath - On spawn - set active'),
(10937,0,11,0,60,0,100,1,600000,600000,0,0,0,80,1093701,2,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Redpath - After 10 minutes - the battle is over');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1093700 AND `source_type`=9 AND `id` IN (12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1093700,9,12,0,0,0,100,0,5000,5000,0,0,0,1,4,0,0,0,0,0,19,10945,100,0,0,0,0,0,'Redpath - Kill Horgus - action list');
DELETE FROM `smart_scripts` WHERE `entryorguid`=10936 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10936,0,0,0,63,0,100,0,0,0,0,0,0,80,1093600,0,2,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - On spawn - action list'),
(10936,0,1,0,40,0,100,0,4,10936,0,0,0,80,1093601,0,2,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - On waypoint 4 - with Pamela'),
(10936,0,2,0,64,0,100,0,0,0,0,0,0,33,10936,0,0,0,0,0,7,0,0,0,0,0,0,0,'Joseph Redpath - On gossip hello - quest credit ''The Battle of Darrowshire'''),
(10936,0,3,0,64,0,100,1,0,0,0,0,0,67,1,15000,15000,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - On gossip hello - timer 1'),
(10936,0,4,5,59,0,100,0,1,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - Timer 1 - no gossip'),
(10936,0,5,0,61,0,100,0,0,0,0,0,0,53,0,10936,0,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - Timer 1 - to Pamela');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1093600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1093600,9,0,0,0,0,100,0,300000,300000,0,0,0,41,0,0,0,0,0,0,19,10945,100,0,0,0,0,0,'Joseph Redpath - On spawn - Davil Crokford leaves'),
(1093600,9,1,0,0,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - On spawn - no gossip'),
(1093600,9,2,0,0,0,100,0,0,0,0,0,0,53,0,10936,0,0,0,0,1,0,0,0,0,0,0,0,'Joseph Redpath - On spawn - nobody spoke to him, to Pamela');


-- ------------------------------------------------------------------
-- Water of Life (27719, 27798): the dead smith says what he knows. The lines existed and were never spoken,
-- the times are an ESTIMATE. The credit comes with the name of the weapon.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472822;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472822,206385,0,4922,5563,1,0,1,169,0,-1,-4303.5,-4286.9,288.3,0,0,0,0.000000,1.000000,300,255,1); -- Corpse of Forgemaster Finlay Spell Focus
DELETE FROM `creature_text` WHERE `CreatureID`=46819;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(46819,0,0,'Wh... what is this?',12,0,100,0,0,0,46913,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,1,0,'I''m dead! Murdered by the Twilight''s Hammer.',12,0,100,0,0,0,46914,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,2,0,'The Spirit of the Loch sent you here. You seek information.',12,0,100,0,0,0,46915,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,3,0,'They captured and enslaved us. Put us to work on a weapon.',12,0,100,0,0,0,46916,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,4,0,'A special project... an artifact for Cho''gall.',12,0,100,0,0,0,46917,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,5,0,'We were to be rewarded for the best work we''d ever done, and we were... with this.',12,0,100,0,0,0,46918,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,6,0,'They imbued it with the power of an Old God.',12,0,100,0,0,0,46919,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,7,0,'The weapon which you seek is called the Hammer of Twilight.',12,0,100,0,0,0,46920,0,'Corpse of Forgemaster Finlay, Water of Life'),
(46819,8,0,'Now leave me be. I see the Light....',12,0,100,0,0,0,46921,0,'Corpse of Forgemaster Finlay, Water of Life');
-- The speaker whom the water calls belongs to one player only, therefore the smith himself speaks: once for all who are there.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=46848 AND `SourceId`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4684800 AND `source_type`=9;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46819,46848);
DELETE FROM `smart_scripts` WHERE `entryorguid`=46819 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46819,0,0,0,38,0,100,0,1,1,0,0,0,80,4681900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Data 1 1 - the smith speaks, if he does not already');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4681900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4681900,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 0'),
(4681900,9,1,0,0,0,100,0,3500,3500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 1'),
(4681900,9,2,0,0,0,100,0,4500,4500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 2'),
(4681900,9,3,0,0,0,100,0,4500,4500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 3'),
(4681900,9,4,0,0,0,100,0,4500,4500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 4'),
(4681900,9,5,0,0,0,100,0,4500,4500,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 5'),
(4681900,9,6,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 6'),
(4681900,9,7,0,0,0,100,0,4000,4000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 7, the name of the weapon'),
(4681900,9,8,0,0,0,100,0,500,500,0,0,0,45,2,2,0,0,0,0,11,46848,20,0,0,0,0,0,'Corpse of Forgemaster Finlay - everybody who used the water knows it now'),
(4681900,9,9,0,0,0,100,0,4500,4500,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Corpse of Forgemaster Finlay - Line 8');
DELETE FROM `smart_scripts` WHERE `entryorguid`=46848 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46848,0,0,0,54,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,46819,20,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - Just summoned - the smith speaks'),
(46848,0,1,0,54,0,100,0,0,0,0,0,0,67,1,35000,35000,0,0,0,1,0,0,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - Just summoned - at the latest after 35 seconds'),
(46848,0,2,4,38,0,100,0,2,2,0,0,0,33,46819,0,0,0,0,0,23,0,0,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - Data 2 2 - quest credit 46819'),
(46848,0,3,4,59,0,100,0,1,0,0,0,0,33,46819,0,0,0,0,0,23,0,0,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - After 35 seconds - quest credit 46819'),
(46848,0,4,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - Despawn');


-- ------------------------------------------------------------------
-- Ethereal Soul-Trader (item 38050): the companion steals the essence of what his master kills and gives him his share,
-- the coins for his own goods. The scripts were there and connected with nothing.
-- ------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_ethereal_pet_aura','spell_ethereal_pet_onsummon','spell_ethereal_pet_aura_remove','spell_steal_essence_visual');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(50051,'spell_ethereal_pet_aura'),
(50052,'spell_ethereal_pet_onsummon'),
(50055,'spell_ethereal_pet_aura_remove'),
(50101,'spell_steal_essence_visual');

-- ------------------------------------------------------------------
-- Rare animals and persons of the open world that stood nowhere. Places: older data of the same persons, else the coordinates of the
-- wiki page (the height is the floor there) or the place beside their own kind. The time until they come back is that of the older
-- data, 8 hours where none is known (the usual time of rares here). Ways are an ESTIMATE: they stay around their place.
-- ------------------------------------------------------------------
DELETE FROM `creature` WHERE `guid`=474962;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474962,5785,1,215,215,1,0,1,169,0,-1,0,0,-947.50,521.90,66.00,0.000,28800,5,0,1,0,1); -- Sister Hatelash (10, Mulgore), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=474963;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474963,5787,1,215,215,1,0,1,169,0,-1,0,0,-810.70,-28.62,-13.01,5.498,19900,5,0,1,0,1); -- Enforcer Emilgund (8, Mulgore), place from older data
DELETE FROM `creature` WHERE `guid`=474964;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474964,5807,1,215,820,1,0,1,169,0,-1,0,0,-856.66,-694.39,-27.98,4.249,19900,5,0,1,0,1); -- The Rake (9, Mulgore), place from older data
DELETE FROM `creature` WHERE `guid`=474965;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474965,2609,0,45,318,1,0,1,169,0,-1,0,0,-906.83,-3847.56,141.69,4.119,7200,5,0,1,0,1); -- Geomancer Flintdagger (29, Arathi), place from older data
DELETE FROM `creature` WHERE `guid`=474966;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474966,3735,1,331,411,1,0,1,169,0,-1,0,0,3845.60,-213.60,4.90,1.670,19990,5,0,1,0,1); -- Apothecary Falthis (22, Ashenvale), place from older data
DELETE FROM `creature` WHERE `guid`=474967;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474967,10640,1,331,2359,1,0,1,169,0,-1,0,0,2260.87,-1529.81,89.02,0.481,19990,5,0,1,0,1); -- Oakpaw (25, Ashenvale), place from older data
DELETE FROM `creature` WHERE `guid`=474968;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474968,10642,1,331,421,1,0,1,169,0,-1,0,0,1980.50,-1342.54,83.41,3.525,75600,5,0,1,0,1); -- Eck'alom (25, Ashenvale), place from older data
DELETE FROM `creature` WHERE `guid`=474969;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474969,10647,1,331,430,1,0,1,169,0,-1,0,0,2808.24,-3003.13,157.27,4.119,19990,5,0,1,0,1); -- Prince Raze (21, Ashenvale), place from older data
DELETE FROM `creature` WHERE `guid`=474970;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474970,2751,0,3,3,1,0,1,169,0,-1,0,0,-6212.70,-3382.75,239.38,0.179,50400,15,0,1,0,1); -- War Golem (46, Badlands), place from older data
DELETE FROM `creature` WHERE `guid`=474971;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474971,2753,0,3,3,1,0,1,169,0,-1,0,0,-7122.20,-3229.70,242.60,4.040,100800,15,0,1,0,1); -- Barnabus (46, Badlands), place from older data
DELETE FROM `creature` WHERE `guid`=474972;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474972,7057,0,3,3,1,0,1,169,0,-1,0,0,-6272.73,-2939.81,222.41,5.725,43200,5,0,1,0,1); -- Digmaster Shovelphlange (38, Badlands), place from older data
DELETE FROM `creature` WHERE `guid`=474973;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474973,14224,0,3,3,1,0,1,169,0,-1,0,0,-7276.23,-3448.95,305.23,1.234,151200,15,0,1,0,1); -- 7:XT (46, Badlands), place from older data
DELETE FROM `creature` WHERE `guid`=474974;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474974,3652,1,17,0,1,0,1,169,0,-1,0,0,-621.61,-2270.82,19.04,2.671,216000,5,0,1,0,1); -- Trigore the Lasher (17, Barrens), place from older data
DELETE FROM `creature` WHERE `guid`=474975;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474975,5830,1,17,383,1,0,1,169,0,-1,0,0,587.18,-1433.46,91.89,4.924,43200,5,0,1,0,1); -- Sister Rathtalon (18, Barrens), place from older data
DELETE FROM `creature` WHERE `guid`=474976;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474976,5831,1,17,17,1,0,1,169,0,-1,0,0,-685.51,-3594.81,92.01,6.231,43200,5,0,1,0,1); -- Swiftmane (16, Barrens), place from older data
DELETE FROM `creature` WHERE `guid`=474977;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474977,8297,0,4,4,1,0,1,169,0,-1,0,0,-11619.40,-2822.70,3.18,2.794,100800,10,0,1,0,1); -- Magronos the Unyielding (57, BlastedLands), place from older data
DELETE FROM `creature` WHERE `guid`=474978;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474978,8298,0,4,72,1,0,1,169,0,-1,0,0,-11753.00,-2960.59,8.37,0.082,21600,10,0,1,0,1); -- Akubar the Seer (57, BlastedLands), place from older data
DELETE FROM `creature` WHERE `guid`=474979;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474979,8301,0,4,1439,1,0,1,169,0,-1,0,0,-11430.70,-2860.58,0.82,1.371,50400,10,0,1,0,1); -- Clack the Reaver (55, BlastedLands), place from older data
DELETE FROM `creature` WHERE `guid`=474980;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474980,8302,0,4,4,1,0,1,169,0,-1,0,0,-11029.50,-2922.28,12.63,4.473,104400,10,0,1,0,1); -- Deatheye (56, BlastedLands), place from older data
DELETE FROM `creature` WHERE `guid`=474981;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474981,45258,0,4,5081,1,0,1,169,0,-1,0,0,-12415.56,-3417.25,22.39,0.000,28800,5,0,1,0,1); -- Cassia the Slitherqueen (58, BlastedLands), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=474982;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474982,45260,0,4,5044,1,0,1,169,0,-1,0,0,-12292.50,-2329.12,32.24,0.000,28800,5,0,1,0,1); -- Blackleaf (59, BlastedLands), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=474983;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474983,45262,0,4,73,1,0,1,169,0,-1,0,0,-11667.43,-2380.40,0.82,0.000,28800,5,0,1,0,1); -- Narixxus the Doombringer (60, BlastedLands), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=474984;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474984,8978,0,46,250,1,0,1,169,0,-1,0,0,-7794.80,-1854.22,135.90,1.115,21600,10,0,1,0,1); -- Thauris Balgarr (51, BurningSteppes), place from older data
DELETE FROM `creature` WHERE `guid`=474985;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474985,8981,0,46,249,1,0,1,169,0,-1,0,0,-7611.25,-2585.78,133.49,3.153,50400,15,0,1,0,1); -- Malfunctioning Reaver (53, BurningSteppes), place from older data
DELETE FROM `creature` WHERE `guid`=474986;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474986,9604,0,46,5655,1,0,1,169,0,-1,0,0,-7840.39,-2623.52,121.39,3.242,108000,5,0,1,0,1); -- Gorgon'och (51, BurningSteppes), place from older data
DELETE FROM `creature` WHERE `guid`=474987;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474987,10077,0,46,2420,1,0,1,169,0,-1,0,0,-8016.11,-2825.60,133.76,2.513,25200,15,0,1,0,1); -- Deathmaw (51, BurningSteppes), place from older data
DELETE FROM `creature` WHERE `guid`=474988;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474988,11688,1,405,0,1,0,1,169,0,-1,0,0,-1367.46,2863.52,77.10,4.554,27000,5,0,1,0,1); -- Cursed Centaur (35, Desolace), place from older data
DELETE FROM `creature` WHERE `guid`=474989;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474989,14227,1,405,4804,1,0,1,169,0,-1,0,0,-1049.27,1856.88,63.93,4.449,9900,5,0,1,0,1); -- Hissperak (32, Desolace), place from older data
DELETE FROM `creature` WHERE `guid`=474990;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474990,14228,1,405,405,1,0,1,169,0,-1,0,0,-414.57,1477.82,90.86,4.686,46800,5,0,1,0,1); -- Giggler (31, Desolace), place from older data
DELETE FROM `creature` WHERE `guid`=474991;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474991,14229,1,405,4796,1,0,1,169,0,-1,0,0,-117.75,2337.50,-23.82,6.125,95400,15,0,1,0,1); -- Accursed Slitherblade (33, Desolace), place from older data
DELETE FROM `creature` WHERE `guid`=474992;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474992,18241,1,405,4796,1,0,1,169,0,-1,0,0,-100.61,2832.51,-40.16,3.983,21600,15,0,1,0,1); -- Crusty (32, Desolace), place from older data
DELETE FROM `creature` WHERE `guid`=474993;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474993,1130,0,1,804,1,0,1,169,0,-1,0,0,-5796.19,-1279.61,380.81,0.024,7200,15,0,1,0,1); -- Bjarn (8, DunMorogh), place from older data
DELETE FROM `creature` WHERE `guid`=474994;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474994,5809,1,14,372,1,0,1,169,0,-1,0,0,-226.81,-5093.53,41.45,4.399,9900,5,0,1,0,1); -- Sergeant Curtis (8, Durotar), place from older data
DELETE FROM `creature` WHERE `guid`=474995;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474995,507,0,10,242,1,0,1,169,0,-1,0,0,-10379.90,-833.19,44.62,3.332,25200,5,0,1,0,1); -- Fenros (22, Duskwood), place from older data
DELETE FROM `creature` WHERE `guid`=474996;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474996,534,0,10,10,1,0,1,169,0,-1,0,0,-11222.70,-880.73,78.76,5.595,25200,5,0,1,0,1); -- Nefaru (24, Duskwood), place from older data
DELETE FROM `creature` WHERE `guid`=474997;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474997,574,0,10,10,1,0,1,169,0,-1,0,0,-10573.00,-1498.31,91.68,4.146,3600,5,0,1,0,1); -- Naraxis (21, Duskwood), place from older data
DELETE FROM `creature` WHERE `guid`=474998;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474998,771,0,10,2098,1,0,1,169,0,-1,0,0,-10398.80,347.00,24.58,1.222,21600,5,0,1,0,1); -- Commander Felstrom (24, Duskwood), place from older data
DELETE FROM `creature` WHERE `guid`=474999;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474999,45740,0,10,10,1,0,1,169,0,-1,0,0,-10783.60,-1349.88,38.39,0.000,28800,5,0,1,0,1); -- Watcher Eva (21, Duskwood), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475000,45771,0,10,2161,1,0,1,169,0,-1,0,0,-11092.80,-1145.75,41.70,0.000,28800,5,0,1,0,1); -- Marus (23, Duskwood), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475001;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475001,45785,0,10,245,1,0,1,169,0,-1,0,0,-11034.80,-518.35,31.81,0.000,28800,5,0,1,0,1); -- Carved One (23, Duskwood), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475002;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475002,45801,0,10,492,1,0,1,169,0,-1,0,0,-10283.67,77.33,38.95,0.000,28800,5,0,1,0,1); -- Eliza (24, Duskwood), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475003;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475003,4380,1,15,499,1,0,1,169,0,-1,0,0,-2747.28,-2610.38,28.29,5.690,3600,5,0,1,0,1); -- Darkmist Widow (37, Dustwallow), place from older data
DELETE FROM `creature` WHERE `guid`=475004;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475004,14231,1,15,507,1,0,1,169,0,-1,0,0,-2608.36,-3011.72,29.52,0.020,27000,10,0,1,0,1); -- Drogoth the Roamer (36, Dustwallow), place from older data
DELETE FROM `creature` WHERE `guid`=475005;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475005,14232,1,15,15,1,0,1,169,0,-1,0,0,-2714.64,-3489.85,34.95,4.460,18000,5,0,1,0,1); -- Dart (37, Dustwallow), place from older data
DELETE FROM `creature` WHERE `guid`=475006;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475006,14234,1,15,517,1,0,1,169,0,-1,0,0,-4233.95,-3706.17,67.97,3.551,3600,5,0,1,0,1); -- Hayoc (37, Dustwallow), place from older data
DELETE FROM `creature` WHERE `guid`=475007;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475007,14236,1,15,517,1,0,1,169,0,-1,0,0,-4250.64,-3849.09,-6.62,5.121,108000,5,0,1,0,1); -- Lord Angler (36, Dustwallow), place from older data
DELETE FROM `creature` WHERE `guid`=475008;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475008,10824,0,139,2276,1,0,1,169,0,-1,0,0,3322.89,-4204.41,159.34,4.534,43200,5,0,1,0,1); -- Death-Hunter Hawkspear (44, EasternPlaguelands), place from older data
DELETE FROM `creature` WHERE `guid`=475009;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475009,10825,0,139,139,1,0,1,169,0,-1,0,0,2432.24,-5062.68,80.27,1.164,72000,5,0,1,0,1); -- Gish the Unmoving (41, EasternPlaguelands), place from older data
DELETE FROM `creature` WHERE `guid`=475010;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475010,10828,0,139,2266,1,0,1,169,0,-1,0,0,1567.00,-5611.38,114.37,1.065,43200,5,0,1,0,1); -- Lynnia Abbendis (43, EasternPlaguelands), place from older data
DELETE FROM `creature` WHERE `guid`=475011;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475011,7137,1,361,1766,1,0,1,169,0,-1,0,0,5546.75,-837.56,357.23,1.085,43200,5,0,1,0,1); -- Immolatus (48, Felwood), place from older data
DELETE FROM `creature` WHERE `guid`=475012;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475012,14340,1,361,2480,1,0,1,169,0,-1,0,0,3866.84,-672.53,328.99,3.998,9900,5,0,1,0,1); -- Alshirr Banebreath (45, Felwood), place from older data
DELETE FROM `creature` WHERE `guid`=475013;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475013,14342,1,361,1761,1,0,1,169,0,-1,0,0,3565.93,-1103.12,222.14,1.351,9900,5,0,1,0,1); -- Ragepaw (45, Felwood), place from older data
DELETE FROM `creature` WHERE `guid`=475014;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475014,14344,1,361,5626,1,0,1,169,0,-1,0,0,4250.07,-781.84,262.53,0.234,136800,10,0,1,0,1); -- Mongress (46, Felwood), place from older data
DELETE FROM `creature` WHERE `guid`=475015;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475015,5349,1,357,1119,1,0,1,169,0,-1,0,0,-3525.88,2328.92,64.06,2.024,9900,15,0,1,0,1); -- Arash-ethis (36, Feralas), place from older data
DELETE FROM `creature` WHERE `guid`=475016;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475016,14277,0,267,294,1,0,1,169,0,-1,0,0,-1300.57,-998.32,-0.62,0.553,43200,5,0,1,0,1); -- Lady Zephris (22, HillsbradFoothills), place from older data
DELETE FROM `creature` WHERE `guid`=475017;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475017,2476,0,38,556,1,0,1,169,0,-1,0,0,-5058.99,-3618.54,301.93,3.938,18000,15,0,1,0,1); -- Gosh-Haldir (15, LochModan), place from older data
DELETE FROM `creature` WHERE `guid`=475018;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475018,14268,0,38,147,1,0,1,169,0,-1,0,0,-5865.87,-4138.18,381.15,0.436,18000,15,0,1,0,1); -- Lord Condar (17, LochModan), place from older data
DELETE FROM `creature` WHERE `guid`=475019;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475019,45384,0,38,38,1,0,1,169,0,-1,0,0,-5410.04,-2751.69,369.21,0.000,28800,5,0,1,0,1); -- Sagepaw (12, LochModan), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475020;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475020,45401,0,38,556,1,0,1,169,0,-1,0,0,-5380.15,-3215.33,275.55,0.000,28800,5,0,1,0,1); -- Whitefin (14, LochModan), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475021;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475021,54321,861,5733,5742,1,0,1,169,0,-1,0,0,1229.01,212.45,57.41,0.000,28800,5,0,1,0,1); -- Solix (85, MoltenFront), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475022;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475022,54324,861,5733,5748,1,0,1,169,0,-1,0,0,1298.86,695.42,90.15,0.000,28800,5,0,1,0,1); -- Skitterflame (85, MoltenFront), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475023;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475023,43613,1,215,215,1,0,1,169,0,-1,0,0,-1508.91,367.20,62.92,0.000,28800,5,0,1,0,1); -- Doomsayer Wiserunner (8, Mulgore), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475024;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475024,43720,1,215,4878,1,0,1,169,0,-1,0,0,-3234.68,-602.10,33.47,0.000,28800,5,0,1,0,1); -- "Pokey" Thornmantle (4, Mulgore), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475025;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475025,14272,0,44,44,1,0,1,169,0,-1,0,0,-9023.74,-2492.91,129.67,5.607,9000,5,0,1,0,1); -- Snarlflare (17, Redridge), place from older data
DELETE FROM `creature` WHERE `guid`=475026;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475026,8280,0,51,51,1,0,1,169,0,-1,0,0,-6941.22,-1629.85,243.02,1.946,72000,5,0,1,0,1); -- Shleipnarr (47, SearingGorge), place from older data
DELETE FROM `creature` WHERE `guid`=475027;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475027,8282,0,51,51,1,0,1,169,0,-1,0,0,-6653.42,-647.41,242.04,6.112,25200,10,0,1,0,1); -- Highlord Mastrogonde (48, SearingGorge), place from older data
DELETE FROM `creature` WHERE `guid`=475028;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475028,8283,0,51,51,1,0,1,169,0,-1,0,0,-6443.68,-1269.57,181.08,1.469,21600,15,0,1,0,1); -- Slave Master Blackheart (49, SearingGorge), place from older data
DELETE FROM `creature` WHERE `guid`=475029;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475029,1920,0,130,233,1,0,1,169,0,-1,0,0,-107.00,781.14,66.12,1.169,43200,5,0,1,0,1); -- Ambermill Spellscribe (18, Silverpine), place from older data
DELETE FROM `creature` WHERE `guid`=475030;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475030,3253,1,4709,4853,1,0,1,169,0,-1,0,0,-3122.22,-1741.87,92.11,2.348,9900,15,0,1,0,1); -- Silithid Harvester (34, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475031;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475031,5848,1,4709,4872,1,0,1,169,0,-1,0,0,-4084.18,-2403.32,125.40,1.996,9900,5,0,1,0,1); -- Malgin Barleybrew (34, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475032;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475032,5849,1,4709,4946,1,0,1,169,0,-1,0,0,-4163.38,-2194.61,50.37,0.471,19900,5,0,1,0,1); -- Digger Flameforge (34, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475033;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475033,5851,1,4709,4872,1,0,1,169,0,-1,0,0,-4040.98,-2383.34,125.40,1.984,43200,5,0,1,0,1); -- Captain Gerogg Hammertoe (35, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475034;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475034,5859,1,4709,4709,1,0,1,169,0,-1,0,0,-4006.34,-1752.70,97.49,5.725,43200,5,0,1,0,1); -- Hagg Taurenbane (36, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475035;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475035,5864,1,4709,4709,1,0,1,169,0,-1,0,0,-1439.23,-1506.82,92.77,3.627,43200,5,0,1,0,1); -- Swinegart Spearhide (33, SouthernBarrens), place from older data
DELETE FROM `creature` WHERE `guid`=475036;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475036,5928,1,406,4934,1,0,1,169,0,-1,0,0,1738.61,839.92,131.48,0.976,43200,5,0,1,0,1); -- Sorrow Wing (28, StonetalonMountains), place from older data
DELETE FROM `creature` WHERE `guid`=475037;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475037,5932,1,406,636,1,0,1,169,0,-1,0,0,1152.17,93.84,-7.05,0.908,43200,5,0,1,0,1); -- Taskmaster Whipfang (26, StonetalonMountains), place from older data
DELETE FROM `creature` WHERE `guid`=475038;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475038,14488,0,33,129,1,0,1,169,0,-1,0,0,-12491.60,-137.07,14.33,4.244,100800,5,0,1,0,1); -- Roloch (26, StranglethornJungle), place from older data
DELETE FROM `creature` WHERE `guid`=475039;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475039,51658,0,33,103,1,0,1,169,0,-1,0,0,-12886.20,-747.62,54.36,0.000,28800,5,0,1,0,1); -- Mogh the Dead (29, StranglethornJungle), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475040;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475040,51661,0,33,33,1,0,1,169,0,-1,0,0,-11891.33,-207.85,19.07,0.000,28800,5,0,1,0,1); -- Tsul'Kalu (28, StranglethornJungle), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475041;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475041,51662,0,33,37,1,0,1,169,0,-1,0,0,-11836.67,-494.85,18.01,0.000,28800,5,0,1,0,1); -- Mahamba (28, StranglethornJungle), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475042;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475042,1106,0,8,8,1,0,1,169,0,-1,0,0,-9969.50,-3719.20,22.28,3.630,21600,5,0,1,0,1); -- Lost One Cook (54, SwampOfSorrows), place from older data
DELETE FROM `creature` WHERE `guid`=475043;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475043,14446,0,8,1817,1,0,1,169,0,-1,0,0,-10950.30,-3636.01,24.44,4.548,46800,5,0,1,0,1); -- Fingat (53, SwampOfSorrows), place from older data
DELETE FROM `creature` WHERE `guid`=475044;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475044,8200,1,440,979,1,0,1,169,0,-1,0,0,-7195.04,-2979.69,9.15,5.341,43200,5,0,1,0,1); -- Jin'Zallah the Sandbringer (45, Tanaris), place from older data
DELETE FROM `creature` WHERE `guid`=475045;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475045,8204,1,440,982,1,0,1,169,0,-1,0,0,-7932.00,-2569.26,8.90,2.984,9900,5,0,1,0,1); -- Soriid the Devourer (48, Tanaris), place from older data
DELETE FROM `creature` WHERE `guid`=475046;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475046,8207,1,440,1939,1,0,1,169,0,-1,0,0,-7532.62,-3626.84,10.43,2.117,9900,5,0,1,0,1); -- Emberwing (45, Tanaris), place from older data
DELETE FROM `creature` WHERE `guid`=475047;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475047,39183,1,440,440,1,0,1,169,0,-1,0,0,-8559.67,-3596.62,15.16,0.000,28800,5,0,1,0,1); -- Scorpitar (47, Tanaris), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475048;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475048,44722,1,440,977,1,0,1,169,0,-1,0,0,-6732.50,-4707.35,13.44,0.000,28800,5,0,1,0,1); -- Twisted Reflection of Narain (45, Tanaris), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475049;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475049,44750,1,440,984,1,0,1,169,0,-1,0,0,-8905.87,-3452.37,11.93,0.000,28800,5,0,1,0,1); -- Caliph Scorpidsting (48, Tanaris), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475050;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475050,44759,1,440,1940,1,0,1,169,0,-1,0,0,-8463.50,-5039.12,5.97,0.000,28800,5,0,1,0,1); -- Andre Firebeard (47, Tanaris), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475051;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475051,44767,1,440,2300,1,0,1,169,0,-1,0,0,-8194.23,-4457.08,13.02,0.000,28800,5,0,1,0,1); -- Occulus the Corrupted (50, Tanaris), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475052;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475052,1552,0,5287,310,1,0,1,169,0,-1,0,0,-13113.20,-551.11,10.60,5.271,25200,5,0,1,0,1); -- Scale Belly (31, TheCapeOfStranglethorn), place from older data
DELETE FROM `creature` WHERE `guid`=475053;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475053,2541,0,5287,1738,1,0,1,169,0,-1,0,0,-13830.00,412.78,87.10,2.148,21600,5,0,1,0,1); -- Lord Sakrasis (31, TheCapeOfStranglethorn), place from older data
DELETE FROM `creature` WHERE `guid`=475054;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475054,50065,1,5034,5034,1,0,1,169,0,-1,0,0,-9771.67,-357.91,74.73,0.000,28800,5,0,1,0,1); -- Armagedillo (84, Uldum), coordinates of the wiki page
DELETE FROM `creature` WHERE `guid`=475055;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475055,520,0,40,2,1,0,1,169,0,-1,0,0,-10439.30,2062.36,9.38,5.894,9000,5,0,1,0,1); -- Brack (14, Westfall), place from older data
DELETE FROM `creature` WHERE `guid`=475056;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475056,572,0,40,40,1,0,1,169,0,-1,0,0,-10084.60,1557.27,40.95,3.927,72000,5,0,1,0,1); -- Leprithus (12, Westfall), place from older data
DELETE FROM `creature` WHERE `guid`=475057;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475057,44224,0,11,1022,1,0,1,169,0,-1,0,0,-3291.11,-987.11,9.26,0.000,28800,5,0,1,0,1); -- Two-Toes (22, Wetlands), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475058;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475058,44225,0,11,11,1,0,1,169,0,-1,0,0,-3004.15,-2089.01,9.70,0.000,28800,5,0,1,0,1); -- Rufus Darkshot (23, Wetlands), beside his own kind, ESTIMATE
DELETE FROM `creature` WHERE `guid`=475059;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(475059,10198,1,618,2249,1,0,1,169,0,-1,0,0,5211.14,-4815.45,701.18,0.733,43200,5,0,1,0,1); -- Kashoch the Reaver (55, Winterspring), place from older data
UPDATE `creature` SET `equipment_id`=1 WHERE `guid` BETWEEN 474962 AND 475059 AND `id` IN (SELECT `CreatureID` FROM `creature_equip_template` WHERE `ID`=1);


-- ------------------------------------------------------------------
-- Loch Modan. Resupplying the Excavation (13639): the area around Huldar belonged to the quest of the same name from before the Cataclysm (273).
-- ------------------------------------------------------------------
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=171;
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES
(171,13639); -- The Loch, Huldar

-- Protecting the Shipment (309): the attack on the cart did not exist. The places of the Dark Irons and the times are an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2057,1380,1981);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=288345 AND `id`=2057; -- Huldar
DELETE FROM `creature_text` WHERE `CreatureID`=1379;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(1379,0,0,'I''m off. Stay safe - I''ll be back as quickly as I''m able.',12,0,100,0,0,0,33534,0,'Miran, Protecting the Shipment');
DELETE FROM `creature_text` WHERE `CreatureID`=2057;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(2057,0,0,'I appreciate your help in this. We never would have suspected Saean as a sympathizer - we just weren''t prepared for this.',12,0,100,0,0,0,33547,0,'Huldar, Protecting the Shipment'),
(2057,1,0,'Good work! I''m glad to see some revenge taken on that traitor. Go ahead and take the path Miran did to the east and let Prospector Ironband know we''re all set. I''m sure he''ll have some work for you as well.',12,0,100,0,0,0,33546,0,'Huldar, Protecting the Shipment');
DELETE FROM `creature_text` WHERE `CreatureID`=1981;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(1981,0,0,'We have need of your explosives. I''ll take pleasure in killing you for them.',14,0,100,0,0,0,33535,0,'Dark Iron Ambusher, Protecting the Shipment');
DELETE FROM `creature_text` WHERE `CreatureID`=1380;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(1380,0,0,'Sorry, Huldar... But it seems I''ve misled you.',12,0,100,0,0,0,192,0,'Saean, Protecting the Shipment');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2057 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2057,0,0,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - On spawn - event phase 1'),
(2057,0,1,0,19,1,100,0,309,0,0,0,0,80,205700,2,1,0,0,0,1,0,0,0,0,0,0,0,'Huldar - On quest "Protecting the Shipment" taken - the attack begins (phase 1)'),
(2057,0,2,0,38,16,100,0,1,1,0,0,0,80,205702,2,1,0,0,0,1,0,0,0,0,0,0,0,'Huldar - Everybody is beaten - end of the event (phase 5)'),
(2057,0,3,0,38,8,100,0,1,1,0,0,0,22,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The third attacker is beaten - event phase 5 (phase 4)'),
(2057,0,4,5,38,4,100,0,1,1,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The second attacker is beaten - event phase 4 (phase 3)'),
(2057,0,5,0,61,0,100,0,0,0,0,0,0,80,205701,2,1,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The second attacker is beaten - Saean comes'),
(2057,0,6,0,38,2,100,0,1,1,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The first attacker is beaten - event phase 3 (phase 2)'),
(2057,0,7,0,6,0,100,0,0,0,0,0,0,6,309,0,0,0,0,0,18,80,0,0,0,0,0,0,'Huldar - On death - the quest fails for everybody near him'),
(2057,0,8,0,59,0,100,0,1,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The time is over - event phase 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=205700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205700,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - Event phase 2'),
(205700,9,1,0,0,0,100,0,0,0,0,0,0,67,1,240000,240000,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The attack is over after four minutes at the latest'),
(205700,9,3,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,19,1379,20,0,0,0,0,0,'Huldar - Miran - Say line 0'),
(205700,9,4,0,0,0,100,0,3500,3500,0,0,0,45,1,1,0,0,0,0,19,1379,20,0,0,0,0,0,'Huldar - Miran leaves'),
(205700,9,5,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - Say line 0'),
(205700,9,6,0,0,0,100,0,9000,9000,0,0,0,12,1981,4,60000,1,0,0,8,0,0,0,-5684.6,-3573.3,309.4,2.2,'Huldar - Summon Dark Iron Ambusher'),
(205700,9,7,0,0,0,100,0,0,0,0,0,0,12,1981,4,60000,1,0,0,8,0,0,0,-5678,-3567.3,308.9,2.5,'Huldar - Summon Dark Iron Ambusher'),
(205700,9,8,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,19,1981,60,0,0,0,0,0,'Huldar - Dark Iron Ambusher - Yell line 0');
DELETE FROM `smart_scripts` WHERE `entryorguid`=205701 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205701,9,0,0,0,0,100,0,4000,4000,0,0,0,12,1981,4,60000,1,0,0,8,0,0,0,-5684.6,-3573.3,309.4,2.2,'Huldar - Summon Dark Iron Ambusher'),
(205701,9,1,0,0,0,100,0,0,0,0,0,0,12,1380,4,60000,1,0,0,8,0,0,0,-5678,-3567.3,308.9,2.5,'Huldar - Summon Saean'),
(205701,9,2,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,19,1380,60,0,0,0,0,0,'Huldar - Saean - Say line 0');
DELETE FROM `smart_scripts` WHERE `entryorguid`=205702 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205702,9,0,0,0,0,100,0,0,0,0,0,0,15,309,0,0,0,0,0,18,80,0,0,0,0,0,0,'Huldar - Quest credit "Protecting the Shipment"'),
(205702,9,1,0,0,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - The end by time is not needed any more'),
(205702,9,2,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - Event phase 1, whoever takes the quest from now on gets an attack of his own'),
(205702,9,3,0,0,0,100,0,2500,2500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huldar - Say line 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1981 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1981,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,2057,80,0,0,0,0,0,'Dark Iron Ambusher - Just summoned - attack Huldar'),
(1981,0,1,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,2057,100,0,0,0,0,0,'Dark Iron Ambusher - On death - Huldar counts');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1380 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1380,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,2057,80,0,0,0,0,0,'Saean - Just summoned - attack Huldar'),
(1380,0,1,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,2057,100,0,0,0,0,0,'Saean - On death - Huldar counts');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=1379;
DELETE FROM `smart_scripts` WHERE `entryorguid`=1379 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1379,0,0,0,38,0,100,0,1,1,0,0,0,80,137900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Miran - Data 1 1 - carries the powder away');
DELETE FROM `smart_scripts` WHERE `entryorguid`=137900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(137900,9,0,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-5677.3,-3555.4,305.3,0,'Miran - Walk to the east'),
(137900,9,1,0,0,0,100,0,12000,12000,0,0,0,41,0,30,0,0,0,0,1,0,0,0,0,0,0,0,'Miran - Despawn, back after 30 seconds');

-- Keep Your Hands Off The Goods! (13650): the three artifacts are areas of the client, nothing gave the credit there.
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (5375,5376,5377);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES
(5375,'SmartTrigger'),
(5376,'SmartTrigger'),
(5377,'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5375 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5375,2,0,0,46,0,100,0,0,0,0,0,0,134,63073,2,0,0,0,0,7,0,0,0,0,0,0,0,'Upturned Giant Artifact - Player comes close - Cast ''Upturned Giant Artifact Credit'' (he and his group)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5376 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5376,2,0,0,46,0,100,0,0,0,0,0,0,134,63074,2,0,0,0,0,7,0,0,0,0,0,0,0,'Overdressed Woman Artifact - Player comes close - Cast ''Overdressed Woman Artifact Credit'' (he and his group)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5377 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5377,2,0,0,46,0,100,0,0,0,0,0,0,134,63075,2,0,0,0,0,7,0,0,0,0,0,0,0,'Broken Tablet Artifact - Player comes close - Cast ''Broken Tablet Artifact Credit'' (he and his group)');

-- Axis of Awful (26868): Cannary's Cache was empty and nobody noticed the pheromones. The words are those of the original, their times and the way of the kobold are an ESTIMATE.
DELETE FROM `item_loot_template` WHERE `Entry`=60681;
INSERT INTO `item_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(60681,2596,0,100,0,0,1,0,1,1,'Cannary''s Cache - Skin of Dwarven Stout'),
(60681,60502,0,100,0,0,1,0,1,1,'Cannary''s Cache - Clever Plant Disguise Kit'),
(60681,60503,0,100,0,0,1,0,1,1,'Cannary''s Cache - Potent Murloc Pheromones');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=82799 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,82799,0,0,31,0,3,44262,0,0,0,0,'','Potent Murloc Pheromones - Mosshide Representative');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44262,44263,44264);
DELETE FROM `creature_text` WHERE `CreatureID`=44262;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(44262,0,0,'With your strength, murlocs, our plan will succeed. Our kobold friends will mine us plenty of ore...',12,0,100,0,0,0,44497,0,'Mosshide Representative, Axis of Awful'),
(44262,1,0,'And, armed with gnoll-forged weapons of indestructible copper, you murlocs will be unstoppable!',12,0,100,0,0,0,44498,0,'Mosshide Representative, Axis of Awful'),
(44262,2,0,'What was that? And what the heck is that smell?',12,0,100,0,0,0,44499,0,'Mosshide Representative, Axis of Awful'),
(44262,3,0,'...why are you looking at me like that?',12,0,100,0,0,0,44500,0,'Mosshide Representative, Axis of Awful'),
(44262,4,0,'You''ll regret this! This is your only chance, you fishy fools!',12,0,100,0,0,0,44501,0,'Mosshide Representative, Axis of Awful'),
(44262,5,0,'AAAAAAGH! CURSE YOUR SUDDEN YET INEVITABLE BETRAYAL!',14,0,100,0,0,0,44502,0,'Mosshide Representative, Axis of Awful');
DELETE FROM `creature_text` WHERE `CreatureID`=44263;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(44263,0,0,'*sniff sniff*',12,0,100,0,0,0,44504,0,'Bluegill Representative, Axis of Awful'),
(44263,1,0,'Rrglrglrglrglrgl.',12,0,100,0,0,0,44505,0,'Bluegill Representative, Axis of Awful'),
(44263,2,0,'Rrglrglrglrglrgl!',12,0,100,0,0,0,44506,0,'Bluegill Representative, Axis of Awful'),
(44263,3,0,'RRGLRGLRGLRGLRLR!!',14,0,100,0,0,0,44507,0,'Bluegill Representative, Axis of Awful');
DELETE FROM `creature_text` WHERE `CreatureID`=44264;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(44264,0,0,'EEEEEEEEEEE! RUN AWAY!',14,0,100,0,0,0,44503,0,'Tunnel Rat Lackey, Axis of Awful');
DELETE FROM `smart_scripts` WHERE `entryorguid`=44262 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44262,0,0,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - On spawn - event phase 1'),
(44262,0,1,0,1,1,100,0,5000,15000,60000,60000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Out of combat - Say line 0 (phase 1)'),
(44262,0,2,0,1,1,100,0,12000,22000,60000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Out of combat - Say line 1 (phase 1)'),
(44262,0,3,0,8,1,100,0,82799,0,0,0,0,80,4426200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - On spellhit "Potent Murloc Pheromones" - the murlocs smell it (phase 1)'),
(44262,0,4,0,8,2,100,0,82799,0,0,0,0,33,44266,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mosshide Representative - On spellhit "Potent Murloc Pheromones" - quest credit 44266 for the next one (phase 2)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4426200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4426200,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Event phase 2'),
(4426200,9,1,0,0,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Nobody fights the player during the scene'),
(4426200,9,2,0,0,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Stop fighting'),
(4426200,9,3,0,0,0,100,0,0,0,0,0,0,45,2,2,0,0,0,0,11,44263,30,0,0,0,0,0,'Mosshide Representative - Bluegill Representative - Stop fighting'),
(4426200,9,4,0,0,0,100,0,0,0,0,0,0,45,2,2,0,0,0,0,11,44264,30,0,0,0,0,0,'Mosshide Representative - Tunnel Rat Lackey - Stop fighting'),
(4426200,9,5,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,10,287871,44263,0,0,0,0,0,'Mosshide Representative - Bluegill Representative - Say line 0'),
(4426200,9,6,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Say line 2'),
(4426200,9,7,0,0,0,100,0,500,500,0,0,0,12,44263,3,30000,0,0,0,8,0,0,0,-5525,-3396,272.2,0.8,'Mosshide Representative - Summon Bluegill Representative'),
(4426200,9,8,0,0,0,100,0,0,0,0,0,0,12,44263,3,30000,0,0,0,8,0,0,0,-5512.5,-3386.5,268.5,3.6,'Mosshide Representative - Summon Bluegill Representative'),
(4426200,9,9,0,0,0,100,0,0,0,0,0,0,12,44263,3,30000,0,0,0,8,0,0,0,-5514,-3394,268.5,2.4,'Mosshide Representative - Summon Bluegill Representative'),
(4426200,9,10,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,10,287874,44263,0,0,0,0,0,'Mosshide Representative - Bluegill Representative - Say line 1'),
(4426200,9,11,0,0,0,100,0,2500,2500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Say line 3'),
(4426200,9,12,0,0,0,100,0,3500,3500,0,0,0,1,2,0,0,0,0,0,10,287872,44263,0,0,0,0,0,'Mosshide Representative - Bluegill Representative - Say line 2'),
(4426200,9,13,0,0,0,100,0,2000,2000,0,0,0,1,3,0,0,0,0,0,10,287871,44263,0,0,0,0,0,'Mosshide Representative - Bluegill Representative - Yell line 3'),
(4426200,9,14,0,0,0,100,0,2500,2500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Say line 4'),
(4426200,9,15,0,0,0,100,0,3500,3500,0,0,0,5,35,0,0,0,0,0,11,44263,15,0,0,0,0,0,'Mosshide Representative - The murlocs attack'),
(4426200,9,16,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,19,44264,20,0,0,0,0,0,'Mosshide Representative - Tunnel Rat Lackey - Yell line 0'),
(4426200,9,17,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,44264,20,0,0,0,0,0,'Mosshide Representative - Tunnel Rat Lackey runs away'),
(4426200,9,18,0,0,0,100,0,1500,1500,0,0,0,5,35,0,0,0,0,0,11,44263,15,0,0,0,0,0,'Mosshide Representative - The murlocs attack'),
(4426200,9,19,0,0,0,100,0,500,500,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Yell line 5'),
(4426200,9,20,0,0,0,100,0,1000,1000,0,0,0,33,44266,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mosshide Representative - Quest credit 44266'),
(4426200,9,21,0,0,0,100,0,500,500,0,0,0,90,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Lies dead'),
(4426200,9,22,0,0,0,100,0,5000,5000,0,0,0,45,1,1,0,0,0,0,11,44263,15,0,0,0,0,0,'Mosshide Representative - The murlocs swim away'),
(4426200,9,23,0,0,0,100,0,9000,9000,0,0,0,41,0,35,0,0,0,0,1,0,0,0,0,0,0,0,'Mosshide Representative - Despawn, back after 35 seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=44263 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44263,0,0,0,38,0,100,0,1,1,0,0,0,80,4426300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Data 1 1 - swim away'),
(44263,0,1,2,38,0,100,0,2,2,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Data 2 2 - nobody fights the player during the scene'),
(44263,0,2,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Data 2 2 - Stop fighting'),
(44263,0,3,0,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Just summoned - nobody fights the player during the scene');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4426300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4426300,9,0,0,0,0,100,0,0,1500,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Run'),
(4426300,9,1,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-5485,-3365,261.5,0,'Bluegill Representative - Into the water'),
(4426300,9,2,0,0,0,100,0,7000,7000,0,0,0,41,0,35,0,0,0,0,1,0,0,0,0,0,0,0,'Bluegill Representative - Despawn, back after 35 seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=44264 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44264,0,0,0,38,0,100,0,1,1,0,0,0,80,4426400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Tunnel Rat Lackey - Data 1 1 - run away'),
(44264,0,1,2,38,0,100,0,2,2,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tunnel Rat Lackey - Data 2 2 - nobody fights the player during the scene'),
(44264,0,2,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tunnel Rat Lackey - Data 2 2 - Stop fighting');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4426400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4426400,9,0,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tunnel Rat Lackey - Run'),
(4426400,9,1,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-5560,-3400,283.9,0,'Tunnel Rat Lackey - Run away'),
(4426400,9,2,0,0,0,100,0,7000,7000,0,0,0,41,0,42,0,0,0,0,1,0,0,0,0,0,0,0,'Tunnel Rat Lackey - Despawn, back after 42 seconds');


-- ------------------------------------------------------------------
-- Eastern Plaguelands. Just a Drop in the Bucket (27454): the plague cauldron spoke, but no choice did anything.
-- A drop is enough for the quest; the flasks explode as they always did (the two spells of the cauldron exist in the client data).
-- ------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=205485;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID` IN (12043,12044);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12043 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12043,0,0,0,9,0,27454,0,0,0,0,0,'','Mereldar Plague Cauldron - "Just a Drop in the Bucket" is in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12043 AND `SourceEntry`=1 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12043,1,0,0,9,0,27454,0,0,0,0,0,'','Mereldar Plague Cauldron - "Just a Drop in the Bucket" is in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12043 AND `SourceEntry`=2 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12043,2,0,0,9,0,27454,0,0,0,0,0,'','Mereldar Plague Cauldron - "Just a Drop in the Bucket" is in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85172 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85172,0,0,31,0,4,0,0,0,0,0,'','Cauldron Explosion (area) - Players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85173 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85173,0,0,31,0,4,0,0,0,0,0,'','Huge Cauldron Explosion - Players');
DELETE FROM `smart_scripts` WHERE `entryorguid`=205485 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205485,1,0,0,62,0,100,0,12043,0,0,0,0,15,27454,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Put in a drop of liquid, as Betina requested." - Quest credit "Just a Drop in the Bucket"'),
(205485,1,1,2,62,0,100,0,12043,1,0,0,0,15,27454,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in an entire flask." - Quest credit "Just a Drop in the Bucket"'),
(205485,1,2,3,61,0,100,0,0,0,0,0,0,11,85172,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in an entire flask." - Cast "Cauldron Explosion"'),
(205485,1,3,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in an entire flask." - Close gossip'),
(205485,1,4,5,62,0,100,0,12043,2,0,0,0,15,27454,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in all 12 flasks." - Quest credit "Just a Drop in the Bucket"'),
(205485,1,5,6,61,0,100,0,0,0,0,0,0,11,85173,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in all 12 flasks." - Cast "Huge Cauldron Explosion"'),
(205485,1,6,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in all 12 flasks." - Close gossip'),
(205485,1,7,0,62,0,100,0,12044,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Do nothing." - Close gossip'),
(205485,1,8,9,62,0,100,0,12044,1,0,0,0,11,85172,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in an entire flask." - Cast "Cauldron Explosion"'),
(205485,1,9,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in an entire flask." - Close gossip'),
(205485,1,10,11,62,0,100,0,12044,2,0,0,0,11,85173,2,0,0,0,0,1,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in all 12 flasks." - Cast "Huge Cauldron Explosion"'),
(205485,1,11,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mereldar Plague Cauldron - "Throw in all 12 flasks." - Close gossip');

-- The Corpsebeasts (27530): the lightwells did nothing. Three of them near one hulk destroy it.
-- The way to count them and the time until the hulk is back are an ESTIMATE, the spells are those of the client data.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45886,45921);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `id`=45886;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85593 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85593,0,0,31,0,3,45886,0,0,0,0,'','Light Barrage - Corpsebeast');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85594 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85594,0,0,31,0,4,0,0,0,0,0,'','Holy Overload - Players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=85594 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,85594,0,0,31,0,3,45921,0,0,0,0,'','Holy Overload - Argent Lightwell');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45921 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45921,0,0,1,54,0,100,0,0,0,0,0,0,11,85591,2,0,0,0,0,1,0,0,0,0,0,0,0,'Argent Lightwell - Just summoned - Cast "Lightwell''s Glow"'),
(45921,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,45886,15,0,0,0,0,0,'Argent Lightwell - Just summoned - One more next to the Corpsebeast'),
(45921,0,2,0,8,0,100,0,85594,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Argent Lightwell - On spellhit "Holy Overload" - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45886 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45886,0,0,1,38,0,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - One more lightwell - count'),
(45886,0,1,0,61,0,100,0,0,0,0,0,0,67,1,85000,85000,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - One more lightwell - they are gone after 85 seconds'),
(45886,0,2,0,59,0,100,0,1,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - The lightwells are gone - count anew'),
(45886,0,3,0,77,0,100,0,1,3,0,0,0,80,4588600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - Three lightwells - destroyed'),
(45886,0,4,0,11,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - On respawn - count anew');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4588600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4588600,9,0,0,0,0,100,0,4000,4000,0,0,0,11,85594,2,0,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - Cast "Holy Overload" (quest credit for the players around)'),
(4588600,9,1,0,0,0,100,0,500,500,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - Count anew'),
(4588600,9,2,0,0,0,100,0,0,0,0,0,0,41,0,60,0,0,0,0,1,0,0,0,0,0,0,0,'Corpsebeast - Despawn, back after 60 seconds');

-- Like Rats (27620): Crusader Lord Valdelmar stood nowhere. The place is the point of the quest map on the steps of the cathedral, the direction is an ESTIMATE.
DELETE FROM `creature` WHERE `guid`=474960;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474960,46096,0,139,2266,1,0,1,169,0,-1,0,0,1570,-5606,114.19,0.9,300,0,0,1,0,0); -- Crusader Lord Valdelmar

-- ------------------------------------------------------------------
-- Eastern Plaguelands. Honor and Strength (27449): only one Mossflayer Rogue came when the quest was taken, the player had to find out that he
-- must talk to Vex'tul after each of them. Now three come at once and Vex'tul calls to them, as in the original. Who has lost the fight
-- talks to Vex'tul and gets them again.
-- ------------------------------------------------------------------
DELETE FROM `creature_text` WHERE `CreatureID`=45574;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45574,0,0,'Now, brothers!  Attack the $r!',14,0,100,0,0,0,45708,0,'Vex''tul, Honor and Strength');
DELETE FROM `smart_scripts` WHERE `entryorguid`=45574 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45574,0,0,2,19,0,100,0,27449,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vex''tul - On quest "Honor and Strength" taken - Say line 0'),
(45574,0,1,0,64,0,100,0,0,0,0,0,0,11,85093,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vex''tul - On gossip hello - Cast "Honor and Strength: Summon Rogue"'),
(45574,0,2,0,61,0,100,0,0,0,0,0,0,11,85093,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vex''tul - On quest "Honor and Strength" taken - Cast "Honor and Strength: Summon Rogue"');


-- ------------------------------------------------------------------
-- Duskwood. Cry For The Moon (26760): nothing happened after the quest was taken. The player sees his own copy of the scene, as the spells
-- of the client data provide it. The times are an ESTIMATE. The worgen is seen by everybody who is near.
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43730,43857,43858);
UPDATE `creature_template` SET `unit_flags`=768 WHERE `entry` IN (43857,43858,43859,43950); -- persons of a scene
DELETE FROM `creature_text` WHERE `CreatureID`=43858;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43858,0,0,'Here we go...',12,0,100,0,0,0,44300,0,'Oliver Harris, Cry For The Moon'),
(43858,1,0,'It''s working. Hold him still, Jitters.',12,0,100,0,0,0,44288,0,'Oliver Harris, Cry For The Moon'),
(43858,2,0,'Damn it, Jitters, I said HOLD!',12,0,100,0,0,0,44290,0,'Oliver Harris, Cry For The Moon'),
(43858,3,0,'Letting him go is the only thing that''s going to separate you from the beasts now, my friend.',12,0,100,0,0,0,44296,0,'Oliver Harris, Cry For The Moon');
DELETE FROM `creature_text` WHERE `CreatureID`=43859;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43859,0,0,'I... I can''t...',12,0,100,0,0,0,44289,0,'Jitters, Cry For The Moon');
DELETE FROM `creature_text` WHERE `CreatureID`=43950;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43950,0,0,'Jitters...',12,0,100,0,0,0,44291,0,'Lurking Worgen, Cry For The Moon'),
(43950,1,0,'JITTERS!',14,0,100,0,0,0,44292,0,'Lurking Worgen, Cry For The Moon'),
(43950,2,0,'I remember now... it''s all your fault!',12,0,100,0,0,0,44293,0,'Lurking Worgen, Cry For The Moon'),
(43950,3,0,'You brought the worgen to Duskwood! You led the Dark Riders to my farm, and hid while they murdered my family!',12,0,100,0,0,0,44294,0,'Lurking Worgen, Cry For The Moon'),
(43950,4,0,'Every speck of suffering in my life is YOUR PATHETIC FAULT! I SHOULD KILL YOU!',14,0,100,0,0,0,44295,0,'Lurking Worgen, Cry For The Moon'),
(43950,5,0,'You''ve got a lot to make up for, Jitters. I won''t give you the easy way out.',12,0,100,0,0,0,44297,0,'Sven Yorgen, Cry For The Moon');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43730 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43730,0,0,1,19,0,100,0,26760,0,0,0,0,28,80695,0,0,0,0,0,7,0,0,0,0,0,0,0,'Oliver Harris - On quest "Cry For The Moon" taken - the player sees his copy of the scene'),
(43730,0,1,2,61,0,100,0,0,0,0,0,0,11,82234,2,0,0,0,0,7,0,0,0,0,0,0,0,'Oliver Harris - On quest "Cry For The Moon" taken - Cast "Force Player: Summon Oliver Harris"'),
(43730,0,2,3,61,0,100,0,0,0,0,0,0,11,82236,2,0,0,0,0,7,0,0,0,0,0,0,0,'Oliver Harris - On quest "Cry For The Moon" taken - Cast "Force Player: Summon Jitters"'),
(43730,0,3,0,61,0,100,0,0,0,0,0,0,11,82231,2,0,0,0,0,7,0,0,0,0,0,0,0,'Oliver Harris - On quest "Cry For The Moon" taken - Cast "Force Player: Summon Guillotine"');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43857 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43857,0,0,0,54,0,100,0,0,0,0,0,0,12,43950,3,60000,0,0,0,1,0,0,0,0,0,0,0,'Master Harris''s Guillotine - Just summoned - the Lurking Worgen lies in it');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43858 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43858,0,0,0,54,0,100,0,0,0,0,0,0,80,4385800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Just summoned - the scene');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4385800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4385800,9,0,0,0,0,100,0,2000,2000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Say line 0'),
(4385800,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Say line 1'),
(4385800,9,2,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,43859,30,0,0,0,0,0,'Oliver Harris - Jitters - Say line 0'),
(4385800,9,3,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Say line 0'),
(4385800,9,4,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Say line 2'),
(4385800,9,5,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Yell line 1'),
(4385800,9,6,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Say line 2'),
(4385800,9,7,0,0,0,100,0,4500,4500,0,0,0,1,3,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Say line 3'),
(4385800,9,8,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Yell line 4'),
(4385800,9,9,0,0,0,100,0,6000,6000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Say line 3'),
(4385800,9,10,0,0,0,100,0,5000,5000,0,0,0,3,43861,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - The worgen is Sven Yorgen again'),
(4385800,9,11,0,0,0,100,0,2000,2000,0,0,0,1,5,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Sven Yorgen - Say line 5'),
(4385800,9,12,0,0,0,100,0,5000,5000,0,0,0,11,82286,2,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Cast "Cry For The Moon" (quest credit, the persons of Raven Hill are seen again)'),
(4385800,9,13,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,19,43950,30,0,0,0,0,0,'Oliver Harris - Lurking Worgen - Despawn'),
(4385800,9,14,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,19,43859,30,0,0,0,0,0,'Oliver Harris - Jitters - Despawn'),
(4385800,9,15,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,19,43857,30,0,0,0,0,0,'Oliver Harris - Guillotine - Despawn'),
(4385800,9,16,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Oliver Harris - Despawn');

-- ------------------------------------------------------------------
-- Duskwood. A Curse We Cannot Lift (26720): Harris's Ampule works only on a worgen with less than 20 % of his health, but nobody could
-- fight the one in the barn of the Addle Stead. He attacks now, stops at 20 % and waits for the ampule. The time until the next worgen
-- is there (one minute) is an ESTIMATE.
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~768 WHERE `entry`=43814;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=279596 AND `id`=43814;
DELETE FROM `creature_text` WHERE `CreatureID`=43814;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43814,0,0,'The worgen stares and hesitates!',41,0,100,0,0,0,44126,0,'Lurking Worgen, A Curse We Cannot Lift');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43814 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43814,0,0,1,8,0,100,0,82058,0,0,0,0,33,43860,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lurking Worgen - On spellhit "Harris''s Ampule" - Quest credit'),
(43814,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - On spellhit "Harris''s Ampule" - Despawn'),
(43814,0,2,3,25,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - On reset - Cannot be killed'),
(43814,0,3,4,61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - On reset - Aggressive'),
(43814,0,4,5,61,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - On reset - Attacks'),
(43814,0,5,0,61,0,100,0,0,0,0,0,0,21,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - On reset - Follows his enemy'),
(43814,0,6,7,2,0,100,1,0,20,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - Below 20% health - Say line 0'),
(43814,0,7,8,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - Below 20% health - Passive'),
(43814,0,8,9,61,0,100,0,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - Below 20% health - Attacks no more'),
(43814,0,9,0,61,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lurking Worgen - Below 20% health - Stands still');


-- ------------------------------------------------------------------
-- This Can Only Mean One Thing... (28732): the mole machine brought the player to Blackrock Mountain, but the quest was not told.
-- ------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=207327;
DELETE FROM `smart_scripts` WHERE `entryorguid`=207327 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(207327,1,0,0,64,0,100,0,0,0,0,0,0,15,28732,0,0,0,0,0,7,0,0,0,0,0,0,0,'Finkle''s Mole Machine - On use - quest credit "This Can Only Mean One Thing..."');

-- Kill the Courier (28853): Drahga Shadowburner carried no missive.
DELETE FROM `creature_loot_template` WHERE `Item`=66927;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(40319,66927,0,100,1,0,1,0,1,1,'Drahga Shadowburner - Missive to Cho''gall'),
(48784,66927,0,100,1,0,1,0,1,1,'Drahga Shadowburner (1) - Missive to Cho''gall');

-- Argent Reinforcements (27359): the banshees of Stratholme gave no essence. The chance is an ESTIMATE.
DELETE FROM `creature_loot_template` WHERE `Item`=60975;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(10463,60975,0,80,1,0,1,0,1,1,'Shrieking Banshee - Banshee Essence'),
(10464,60975,0,80,1,0,1,0,1,1,'Wailing Banshee - Banshee Essence');

-- Retribution (27223): The Unforgiven stood nowhere. The place is that of the older data of the dungeon.
DELETE FROM `creature` WHERE `guid`=474961;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474961,10516,329,5916,5916,1,0,1,169,0,-1,0,0,3706.78,-3412.97,132.05,2.08,7200,0,0,1,0,0); -- The Unforgiven

-- The Twilight Prophet (30105): who beats Archbishop Benedictus has unmasked the prophet.
UPDATE `creature_template` SET `KillCredit1`=57854 WHERE `entry`=54938;

-- Deeprun Rat Roundup (6661): the rats did not hear the flute.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=13016;
DELETE FROM `smart_scripts` WHERE `entryorguid`=13016 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(13016,0,0,1,8,1,100,0,21050,0,0,0,0,33,13017,0,0,0,0,0,7,0,0,0,0,0,0,0,'Deeprun Rat - On spellhit "Melodious Rapture" - quest credit 13017 (phase 1)'),
(13016,0,1,2,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deeprun Rat - On spellhit "Melodious Rapture" - event phase 2'),
(13016,0,2,3,61,0,100,0,0,0,0,0,0,11,21051,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deeprun Rat - On spellhit "Melodious Rapture" - Cast "Melodious Rapture Visual"'),
(13016,0,3,4,61,0,100,0,0,0,0,0,0,29,1,180,0,0,0,0,7,0,0,0,0,0,0,0,'Deeprun Rat - On spellhit "Melodious Rapture" - Follow the player'),
(13016,0,4,0,61,0,100,0,0,0,0,0,0,41,90000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Deeprun Rat - On spellhit "Melodious Rapture" - Despawn after 90 seconds'),
(13016,0,5,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deeprun Rat - On spawn - event phase 1');


-- ------------------------------------------------------------------
-- Azshara. Weapons of Mass Dysfunction (26294): nobody could be inspected. Two demolishers are sound, the one in the east is not
-- (which one it is, the times and the way of the engineer are an ESTIMATE).
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42671,42673);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=79545 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,79545,0,0,31,0,3,42673,0,0,0,0,'','Inspect - Hellscream Demolisher');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=79568 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,79568,0,0,31,0,3,42671,0,0,0,0,'','Discipline - Chief Engineer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=42673 AND `SourceEntry`=79545 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,42673,79545,0,0,9,0,26294,0,0,0,0,0,'','Hellscream Demolisher - "Weapons of Mass Dysfunction" is in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=42671 AND `SourceEntry`=79568 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,42671,79568,0,0,9,0,26294,0,0,0,0,0,'','Chief Engineer - "Weapons of Mass Dysfunction" is in the log'),
(18,42671,79568,0,0,1,0,79569,0,0,0,0,0,'','Chief Engineer - the player has found the faulty demolisher'),
(18,42671,79568,0,0,1,1,79569,0,0,0,0,0,'','Chief Engineer - he is the one who cowers');
DELETE FROM `creature_text` WHERE `CreatureID`=42671;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(42671,0,0,'Ready for inspection, $gsir:ma''am;!',12,0,100,66,0,0,42555,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,1,0,'See that? Ironclad!',12,0,100,0,0,0,42558,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,2,0,'This baby is all mine! I call her, "The Throttler."',12,0,100,66,0,0,42556,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,3,0,'That''s right. Takes a lickin'' but keeps on kickin'' butt!',12,0,100,0,0,0,42559,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,4,0,'Ready for inspection! ...Be gentle.',12,0,100,66,0,0,42557,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,5,0,'Uh oh. Um. Oops.',12,0,100,0,0,0,42561,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,6,0,'Look, look, it''s okay! It''s just a tiny little glitch. See?',12,0,100,0,0,0,42562,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,7,0,'A little paint and it''ll be fine!',12,0,100,0,0,0,42563,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,8,0,'It''s still good enough to ship. I can fix it with a patch!',12,0,100,0,0,0,42568,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,9,0,'I ... I never wanted to be an engineer anyways.',12,0,100,0,0,0,42564,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,10,0,'I always wanted to be... a dancer! Power tools frighten me.
',12,0,100,0,0,0,42565,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,11,0,'I can float. On my toes. I''m like a butterfly. Wanna see?',12,0,100,0,0,0,42566,0,'Chief Engineer, Weapons of Mass Dysfunction'),
(42671,12,0,'%s takes off running.',16,0,100,0,0,0,42567,0,'Chief Engineer, Weapons of Mass Dysfunction');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375557 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375557,0,0,0,73,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,375556,42671,0,0,0,0,0,'Hellscream Demolisher - Inspected - its engineer is proud');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375560 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375560,0,0,0,73,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,10,375563,42671,0,0,0,0,0,'Hellscream Demolisher - Inspected - its engineer is proud');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375574 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375574,0,0,1,73,0,100,0,0,0,0,0,0,33,42674,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hellscream Demolisher - Inspected - quest credit 42674'),
(-375574,0,1,2,61,0,100,0,0,0,0,0,0,11,79569,2,0,0,0,0,7,0,0,0,0,0,0,0,'Hellscream Demolisher - Inspected - Cast "Faulty Demolisher Discovered"'),
(-375574,0,2,0,61,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,10,375575,42671,0,0,0,0,0,'Hellscream Demolisher - Inspected - its engineer is found out');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375556 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375556,0,0,0,38,0,100,0,1,1,0,0,0,80,4267100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Data 1 1 - proud of his demolisher');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375563 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375563,0,0,0,38,0,100,0,1,2,0,0,0,80,4267101,2,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Data 1 2 - proud of his demolisher');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-375575 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-375575,0,0,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - On spawn - event phase 1'),
(-375575,0,1,0,38,1,100,0,1,3,0,0,0,80,4267102,2,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Data 1 3 - found out (phase 1)'),
(-375575,0,2,0,73,2,100,0,0,0,0,0,0,80,4267103,2,1,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Disciplined (phase 2)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4267100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4267100,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 0'),
(4267100,9,1,0,0,0,100,0,3500,3500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4267101 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4267101,9,0,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 2'),
(4267101,9,1,0,0,0,100,0,4000,4000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 3');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4267102 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4267102,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Event phase 2'),
(4267102,9,1,0,0,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 4'),
(4267102,9,2,0,0,0,100,0,0,0,0,0,0,11,79569,2,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Cast "Faulty Demolisher Discovered"'),
(4267102,9,3,0,0,0,100,0,3000,3000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 5'),
(4267102,9,4,0,0,0,100,0,0,0,0,0,0,17,431,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Cower'),
(4267102,9,5,0,0,0,100,0,3000,3000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 6'),
(4267102,9,6,0,0,0,100,0,5000,5000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 7'),
(4267102,9,7,0,0,0,100,0,5000,5000,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 8'),
(4267102,9,8,0,0,0,100,0,5000,5000,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 9'),
(4267102,9,9,0,0,0,100,0,5000,5000,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 10'),
(4267102,9,10,0,0,0,100,0,5000,5000,0,0,0,1,11,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Say line 11'),
(4267102,9,11,0,0,0,100,0,15000,15000,0,0,0,1,12,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Emote line 12'),
(4267102,9,12,0,0,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Event phase 3'),
(4267102,9,13,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Run'),
(4267102,9,14,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,2482,-4815,143,0,'Chief Engineer - Run away'),
(4267102,9,15,0,0,0,100,0,4000,4000,0,0,0,41,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Despawn, back after 10 seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4267103 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4267103,9,0,0,0,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Event phase 3'),
(4267103,9,1,0,0,0,100,0,0,0,0,0,0,33,42675,0,0,0,0,0,7,0,0,0,0,0,0,0,'Chief Engineer - Quest credit 42675'),
(4267103,9,2,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,19,42650,40,0,0,0,0,0,'Chief Engineer - Goblin Siegeworker - Say line 0'),
(4267103,9,3,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,19,42650,40,0,0,0,0,0,'Chief Engineer - Goblin Siegeworker - Say line 1'),
(4267103,9,4,0,0,0,100,0,1500,1500,0,0,0,41,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Chief Engineer - Despawn, back after 10 seconds');

-- ------------------------------------------------------------------
-- Items of quests whose spell searches the nearest person of a certain kind, but nobody said which one
-- ------------------------------------------------------------------
-- Wisp-napping (28370): only the item of the other side (28383) had an answer
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=90114 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,90114,0,0,31,0,3,48454,0,0,0,0,'','Spell 90114 - target Talonbranch Wisp');
DELETE FROM `smart_scripts` WHERE `entryorguid`=48454 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`target_type`,`target_param1`,`comment`) VALUES
(48454,0,2,3,8,0,100,0,90114,0,0,0,33,48454,0,7,0,'Talonbranch Wisp - On spell 90114 hit - quest credit 48454'),
(48454,0,3,0,61,0,100,0,0,0,0,0,41,2000,0,1,0,'Talonbranch Wisp - On spell hit - despawn');
-- Helcular's Rod Giveth... (28331)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=89821 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,89821,0,0,31,0,3,48269,0,0,0,0,'','Helcular''s Rod - target Dark Ranger');
-- Not a Bug (13342, 13344, 13358, 13365): the rod draws from the corpse of an enslaved minion, the stone needs five of them
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=60528 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,60528,0,0,31,0,3,32260,0,0,0,0,'','Rod of Siphoning - target Enslaved Minion'),
(13,1,60528,0,0,36,0,0,0,0,1,0,0,'','Rod of Siphoning - only a corpse');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=60561 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,60561,0,0,31,0,3,32318,0,0,0,0,'','Summon Dark Messenger - target Summoning Stone Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=60578 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,60578,0,0,2,1,44434,5,0,0,0,0,'','Summoning Stone - five Dark Matters in the bag');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (32260,32318);
DELETE FROM `smart_scripts` WHERE `entryorguid`=32260 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32260,0,0,1,8,0,100,0,60528,0,0,0,0,134,60531,2,0,0,0,0,1,0,0,0,0,0,0,0,'Enslaved Minion - On Spellhit ''Rod of Siphoning'' - The holder of the rod gets a Dark Matter'),
(32260,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Enslaved Minion - Drawn empty - Gone');
DELETE FROM `smart_scripts` WHERE `entryorguid`=32318 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(32318,0,0,0,8,0,100,0,60561,0,0,0,0,80,3231800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Summoning Stone Bunny - On Spellhit ''Summon Dark Messenger'' - The messenger comes');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3231800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3231800,9,0,0,0,0,100,0,5200,5200,0,0,0,33,32314,0,0,0,0,0,7,0,0,0,0,0,0,0,'Summoning Stone Bunny - The messenger is there - Quest credit');
-- The Edge Of Winter (13616 and the other eleven)
-- The spell takes no target from the player, but asked for one: nobody could use the ember
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=62767;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=62767 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62767,0,0,31,0,3,33303,0,0,0,0,'','Everburning Ember - target Maiden of Winter''s Breath Lake'),
(13,1,62767,0,0,1,0,45776,0,0,0,0,0,'','Everburning Ember - she is in the ice');
-- Scourged Mass (27528): the corpse burns, not the crusader
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85555 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85555,0,0,31,0,3,45851,0,0,0,0,'','Crusader''s Torch - target Overstuffed Golem'),
(13,1,85555,0,0,36,0,0,0,0,1,0,0,'','Crusader''s Torch - only a corpse');
-- The Summoning Chamber (10585, 10602)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=37285 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,37285,0,0,31,0,3,21210,0,0,0,0,'','Elemental Displacer - target Invis Deathforge Caster');
-- ------------------------------------------------------------------
-- Ashes to Ashes (26010): the tents did not burn. A tent stands again after 60 seconds (ESTIMATE)
-- ------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203431;
DELETE FROM `smart_scripts` WHERE `entryorguid`=203431 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(203431,1,0,1,8,0,100,0,78140,0,0,0,0,33,41936,0,0,0,0,0,7,0,0,0,0,0,0,0,'Northwatch Tent - Burnt - Quest credit'),
(203431,1,1,0,61,0,100,0,0,0,0,0,0,41,1500,60,0,0,0,0,1,0,0,0,0,0,0,0,'Northwatch Tent - Burnt - Gone for a minute');
-- ------------------------------------------------------------------
-- Saving Foreman Oslow (26520): the orb did nothing. An ettin follows the holder of the orb and lifts the boulder at the bridge.
-- The way of the ettin and all times are an ESTIMATE, the order of the lines is that of the original.
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43094,43196,43197);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=80704 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,80704,0,0,31,0,3,43094,0,0,0,0,'','Ettin Control Orb - target Canyon Ettin'),
(13,2,80704,0,1,31,0,3,43197,0,0,0,0,'','Ettin Control Orb - target Subdued Canyon Ettin');
DELETE FROM `creature_text` WHERE `CreatureID`=43197;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43197,0,0,'ROCK NOT SO HEAVY! PUNY HUMIES!',14,0,100,0,0,0,43218,0,'Subdued Canyon Ettin, Saving Foreman Oslow'),
(43197,1,0,'Where trow? TROW ON BRIDGE??',12,0,100,0,0,0,43220,0,'Subdued Canyon Ettin, Saving Foreman Oslow'),
(43197,2,0,'OK! Me trow in water!',12,0,100,0,0,0,43222,0,'Subdued Canyon Ettin, Saving Foreman Oslow'),
(43197,3,0,'BYE, BYE, DADDY!',14,0,100,0,0,0,43226,0,'Subdued Canyon Ettin, Saving Foreman Oslow');
DELETE FROM `creature_text` WHERE `CreatureID`=650 AND `GroupID` IN (10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(650,10,0,'NO, NO, NO! Please!',12,0,100,0,0,0,43230,0,'Bridge Worker Jess, Saving Foreman Oslow');
DELETE FROM `creature_text` WHERE `CreatureID`=649 AND `GroupID` IN (10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(649,10,0,'ANYWHERE BUT THE BRIDGE!',12,0,100,0,0,0,43232,0,'Bridge Worker Dmitri, Saving Foreman Oslow');
DELETE FROM `creature_text` WHERE `CreatureID`=653 AND `GroupID` IN (10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(653,10,0,'NOOOOOO!!!',12,0,100,0,0,0,43231,0,'Bridge Worker Alex, Saving Foreman Oslow');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=43197 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,43197,0,0,29,1,43196,25,0,0,0,0,'','Subdued Canyon Ettin - SAI 2 - Huge Boulder within 25 yards');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43094 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43094,0,0,0,0,0,100,0,8000,8000,18000,22000,0,11,88421,0,0,0,0,0,2,0,0,0,0,0,0,0,'Canyon Ettin - In Combat - Cast ''Log Smash'''),
(43094,0,1,0,8,0,100,0,80704,0,0,0,0,134,80702,2,0,0,0,0,1,0,0,0,0,0,0,0,'Canyon Ettin - On Spellhit ''Ettin Control Orb'' - The holder of the orb takes the ettin'),
(43094,0,2,0,8,0,100,0,80702,0,0,0,0,41,1,30,0,0,0,0,1,0,0,0,0,0,0,0,'Canyon Ettin - Taken - Another one after 30 seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43197 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43197,0,2,0,8,0,100,0,80704,0,0,0,0,80,4319700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - On Spellhit ''Ettin Control Orb'' near the boulder - Lift it');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43196 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43196,0,0,0,38,0,100,0,1,1,0,0,0,80,4319600,2,1,0,0,0,1,0,0,0,0,0,0,0,'Huge Boulder - Lifted');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4319600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4319600,9,0,0,0,0,100,0,0,0,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huge Boulder - Not on Oslow any more'),
(4319600,9,1,0,0,0,100,0,0,0,0,0,0,91,7,0,0,0,0,0,19,341,10,0,0,0,0,0,'Huge Boulder - Oslow stands up'),
(4319600,9,2,0,0,0,100,0,1500,1500,0,0,0,5,1,0,0,0,0,0,19,341,10,0,0,0,0,0,'Huge Boulder - Oslow looks at himself'),
(4319600,9,3,0,0,0,100,0,28000,28000,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Huge Boulder - Back for the next one'),
(4319600,9,4,0,0,0,100,0,0,0,0,0,0,90,7,0,0,0,0,0,19,341,10,0,0,0,0,0,'Huge Boulder - Oslow lies again');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4319700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4319700,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Passive'),
(4319700,9,1,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-9275.6,-2286.9,67.9,4.9,'Subdued Canyon Ettin - To the boulder'),
(4319700,9,2,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Say Line 0'),
(4319700,9,3,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,43196,30,0,0,0,0,0,'Subdued Canyon Ettin - Lifts the boulder'),
(4319700,9,4,0,0,0,100,0,0,0,0,0,0,11,80744,2,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Cast ''Ettin Quest Kill Credit'' (its player and his group)'),
(4319700,9,5,0,0,0,100,0,0,0,0,0,0,33,341,0,0,0,0,0,7,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Quest Credit ''Saving Foreman Oslow'' for the holder of the orb, if it was the ettin of somebody else'),
(4319700,9,6,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Say Line 1'),
(4319700,9,7,0,0,0,100,0,1800,1800,0,0,0,1,10,0,0,0,0,0,19,650,40,0,0,0,0,0,'Subdued Canyon Ettin - Jess speaks'),
(4319700,9,8,0,0,0,100,0,900,900,0,0,0,1,10,0,0,0,0,0,19,649,40,0,0,0,0,0,'Subdued Canyon Ettin - Dmitri speaks'),
(4319700,9,9,0,0,0,100,0,900,900,0,0,0,1,10,0,0,0,0,0,19,653,40,0,0,0,0,0,'Subdued Canyon Ettin - Alex speaks'),
(4319700,9,10,0,0,0,100,0,2500,2500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Say Line 2'),
(4319700,9,11,0,0,0,100,0,1500,1500,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-9290.0,-2313.0,65.0,4.2,'Subdued Canyon Ettin - To the dock'),
(4319700,9,12,0,0,0,100,0,4000,4000,0,0,0,69,3,0,0,0,0,0,8,0,0,0,-9303.0,-2334.0,61.4,4.2,'Subdued Canyon Ettin - To the end of the dock'),
(4319700,9,13,0,0,0,100,0,4000,4000,0,0,0,5,36,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Throws the boulder'),
(4319700,9,14,0,0,0,100,0,2500,2500,0,0,0,69,4,0,0,0,0,0,8,0,0,0,-9243.0,-2261.0,64.1,1.0,'Subdued Canyon Ettin - Back to the canyons'),
(4319700,9,15,0,0,0,100,0,3000,3000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Say Line 3'),
(4319700,9,16,0,0,0,100,0,8000,8000,0,0,0,41,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subdued Canyon Ettin - Gone');

-- ------------------------------------------------------------------
-- The Fel and the Furious (10612, 10613): the consoles gave no fel reaver and the rockets destroyed nothing
-- ------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `spell_id` IN (38002,38120,38122,38125,38127,38129,38020,38055);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(38002,'spell_shadowmoon_fel_reaver_controller'),
(38120,'spell_shadowmoon_fel_reaver_controller'),
(38122,'spell_shadowmoon_fel_reaver_controller'),
(38125,'spell_shadowmoon_fel_reaver_controller'),
(38127,'spell_shadowmoon_fel_reaver_controller'),
(38129,'spell_shadowmoon_fel_reaver_controller'),
(38020,'spell_shadowmoon_fel_reaver_sentinel_mark'),
(38055,'spell_shadowmoon_destroy_deathforged_infernal');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38003 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38003,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38121 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38121,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38123 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38123,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38126 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38126,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38128 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38128,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38130 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38130,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Controller - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38020 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38020,0,0,31,0,3,21949,0,0,0,0,'','Fel Reaver Sentinel Mark - target Fel Reaver Sentinel');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=38054 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,38054,0,0,31,0,5,184979,0,0,0,0,'','Random Rocket Missile - target Deathforged Infernal');

-- ------------------------------------------------------------------
-- The Ritual Bond (13569): the incense did nothing, the three great spirits of Darkshore never came. Who has taken the quest breathes in
-- the smoke, the spirits come to their places (coordinates of the wiki pages, the height is the floor there) and stay for five minutes
-- (ESTIMATE); the first one that is chosen gives its blessing, the others refuse. The blessing is worn everywhere in Darkshore.
-- ------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=194771;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=33048;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcFlag`=1 WHERE `MenuID`=10410;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10410 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10410,0,0,0,9,0,13569,0,0,0,0,0,'','Grovekeeper''s Incense - option only with ''The Ritual Bond''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=194771 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(194771,1,0,0,62,0,100,0,10410,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grovekeeper''s Incense - Breathe in the smoke - Close the window'),
(194771,1,1,0,62,0,100,0,10410,0,0,0,0,80,19477100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grovekeeper''s Incense - Breathe in the smoke - The spirits come');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=194771 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,194771,1,0,29,1,33133,100,0,1,0,0,'','Grovekeeper''s Incense - only when the spirits are not there yet');
DELETE FROM `smart_scripts` WHERE `entryorguid`=19477100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(19477100,9,0,0,0,0,100,0,1000,1000,0,0,0,12,33133,3,300000,0,0,0,8,0,0,0,6490.1,198.1,6.9,0.67,'Grovekeeper''s Incense - The Great Stag Spirit comes'),
(19477100,9,1,0,0,0,100,0,0,0,0,0,0,12,33131,3,300000,0,0,0,8,0,0,0,6498.7,249.8,6.3,6.08,'Grovekeeper''s Incense - The Great Moonstalker Spirit comes'),
(19477100,9,2,0,0,0,100,0,0,0,0,0,0,12,33132,3,300000,0,0,0,8,0,0,0,6559.1,275.7,11.5,4.22,'Grovekeeper''s Incense - The Great Thistle Bear Spirit comes');
DELETE FROM `creature_queststarter` WHERE (`id`=33133 AND `quest`=13567) OR (`id`=33131 AND `quest`=13568) OR (`id`=33132 AND `quest`=13597);
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (33133,13567),(33131,13568),(33132,13597);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=13567 WHERE `ID` IN (13567,13568,13597);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=13567 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13567,0,0,9,0,13569,0,0,0,0,0,'','Spirit of the Stag - only during ''The Ritual Bond''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=13568 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13568,0,0,9,0,13569,0,0,0,0,0,'','Spirit of the Moonstalker - only during ''The Ritual Bond''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=13597 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13597,0,0,9,0,13569,0,0,0,0,0,'','Spirit of the Thistle Bear - only during ''The Ritual Bond''');
DELETE FROM `creature_text` WHERE `CreatureID`=33048;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33048,0,0,'Please hold still for a moment.',12,0,100,1,0,0,34060,0,'Keeper Karithus - The Ritual Bond'),
(33048,1,0,'It is done. The spirit is bound with you and you will carry it with you anytime you are in Darkshore. May you serve nature well.',12,0,100,1,0,0,34088,0,'Keeper Karithus - The Ritual Bond');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33048 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33048,0,0,0,19,0,100,0,13569,0,0,0,0,85,62802,2,0,0,0,0,7,0,0,0,0,0,0,0,'Keeper Karithus - On Quest ''The Ritual Bond'' Accepted - A choice of an earlier try is forgotten'),
(33048,0,1,0,20,0,100,0,13569,0,0,0,0,80,3304800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Keeper Karithus - On Quest ''The Ritual Bond'' Rewarded - The ritual');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3304800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3304800,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Keeper Karithus - The ritual - Says line 0'),
(3304800,9,1,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Keeper Karithus - The ritual - Says line 1');
DELETE FROM `spell_area` WHERE `spell` IN (64329,64340,64341) AND `area`=148;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(64341,148,13567,13569,0,0,2,3,64,64),
(64340,148,13568,13569,0,0,2,3,64,64),
(64329,148,13597,13569,0,0,2,3,64,64);
-- ------------------------------------------------------------------
-- Dressed to Impress (14340): who comes near the image of the archmage with the hat on his head has done it
-- ------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35187;
DELETE FROM `smart_scripts` WHERE `entryorguid`=35187 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35187,0,0,0,10,0,100,0,1,15,2000,2000,0,134,68537,2,0,0,0,0,1,0,0,0,0,0,0,0,'Image of Archmage Xylem - Somebody with the wizard hat comes near - Quest completed');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=35187 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35187,0,0,1,0,68531,0,0,0,0,0,'','Image of Archmage Xylem - only who wears the hat'),
(22,1,35187,0,0,9,0,14340,0,0,0,0,0,'','Image of Archmage Xylem - only with ''Dressed to Impress''');

-- ------------------------------------------------------------------
-- Options of a window that nobody ever saw
-- ------------------------------------------------------------------
-- A Giant's Feast (26600): Whiskey Slim did not show what he sells, the Crate of Pupellyverbos Port could not be bought.
-- The quartermasters Craw MacGraw and Grot Deathblow and the vendors of Winter Veil were closed in the same way.
UPDATE `gossip_menu_option` SET `OptionType`=3,`OptionNpcflag`=128 WHERE `MenuID` IN (5181,11727,12602,12607) AND `OptionID`=0;
-- Galaen's Journal: the pages can be turned
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID` IN (7492,7493);
-- Firestarter (14196) and Rider on the Storm (14198): who has lost his gem gets another one from the runestone, as the quests say
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=10639;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=195445;
DELETE FROM `smart_scripts` WHERE `entryorguid`=195445 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(195445,1,0,0,62,0,100,0,10639,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ancient Vortex Runestone - Option 0 - Close the window'),
(195445,1,1,0,62,0,100,0,10639,0,0,0,0,56,48110,1,0,0,0,0,7,0,0,0,0,0,0,0,'Ancient Vortex Runestone - Option 0 - Another Vortex Gem'),
(195445,1,2,0,62,0,100,0,10639,0,0,0,0,56,48249,1,0,0,0,0,7,0,0,0,0,0,0,0,'Ancient Vortex Runestone - Option 0 - Another Raging Vortex Gem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10639 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10639,0,0,0,9,0,14196,0,0,0,0,0,'','Ancient Vortex Runestone - ''Firestarter'' is not done'),
(15,10639,0,0,0,2,0,48110,1,1,1,0,0,'','Ancient Vortex Runestone - no Vortex Gem in bag or bank'),
(15,10639,0,0,1,9,0,14198,0,0,0,0,0,'','Ancient Vortex Runestone - ''Rider on the Storm'' is not done'),
(15,10639,0,0,1,2,0,48249,1,1,1,0,0,'','Ancient Vortex Runestone - no Raging Vortex Gem in bag or bank');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=195445 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,195445,1,0,9,0,14196,0,0,0,0,0,'','Ancient Vortex Runestone - Vortex Gem only with ''Firestarter''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=195445 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,195445,1,0,9,0,14198,0,0,0,0,0,'','Ancient Vortex Runestone - Raging Vortex Gem only with ''Rider on the Storm''');

-- ------------------------------------------------------------------
-- Tortolla and Niden (Mount Hyjal): they stand on the border of The Regrowth, the ground around them already belongs to The Flamewake.
-- There nobody could see them, and the chain Tortolla's Revenge (25843), The Hammer and the Key, The Third Flamegate, Tortolla's Triumph
-- and The Ancients are With Us ended at an empty place
-- ------------------------------------------------------------------
DELETE FROM `spell_area` WHERE `spell`=94997 AND `area`=5020;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(94997,5020,0,0,0,0,2,3,64,11);

-- ---------------------------------------------------------------------------------------------------------------------------------
-- Quest credits that nobody gave any more
-- ---------------------------------------------------------------------------------------------------------------------------------

-- Gather the Orbs (10859): the light orbs that the totem draws in gave no credit
DELETE FROM `smart_scripts` WHERE `entryorguid`=20635 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20635,0,3,4,61,0,100,0,0,0,0,0,0,33,21929,0,0,0,0,0,12,1,0,0,0,0,0,0,'Razaani Light Orb - Linked - Quest Credit ''Razaani Light Orb collected'''),
(20635,0,4,0,61,0,100,512,0,0,0,0,0,80,2084135,2,0,0,0,0,1,0,0,0,0,0,0,0,'Razaani Light Orb - Linked - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=20771 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(20771,0,3,4,61,0,100,0,0,0,0,0,0,33,21929,0,0,0,0,0,12,1,0,0,0,0,0,0,'Razaani Light Orb - Mini - Linked - Quest Credit ''Razaani Light Orb collected'''),
(20771,0,4,0,61,0,100,512,0,0,0,0,0,80,2084135,2,0,0,0,0,1,0,0,0,0,0,0,0,'Razaani Light Orb - Mini - Linked - Run Script');

-- On Spirit's Wings (10714): the whistle called nobody and the bird gave no credit
DELETE FROM `spell_script_names` WHERE `spell_id`=38173;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(38173, 'spell_q10714_on_spirits_wings');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2202300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2202300,9,0,0,0,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,19,22160,50,0,0,0,0,0,'Spirit - Script - Move To Closest Creature ''Bloodmaul Taskmaster'''),
(2202300,9,1,0,0,0,100,0,5000,5000,0,0,0,69,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Spirit - Script - Move To Invoker'),
(2202300,9,2,0,0,0,100,0,5000,5000,0,0,0,33,22383,0,0,0,0,0,7,0,0,0,0,0,0,0,'Spirit - Script - Quest Credit ''Eavesdrop on the Bloodmaul ogres'' plans'''),
(2202300,9,3,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit - Script - Despawn');

-- Burn Victims (29138): the wounded were whole and nobody noticed the healing
UPDATE `creature_template` SET `ScriptName`='npc_wounded_hyjal_defender' WHERE `entry`=52834;

-- The Power of the Elements (11893, 11894): the condition for a Steam Rager who dies near the totem was there, its credit was not.
-- It goes to the owner of the prey and his group, as with the credit spell of the client data (46378), and also when a pet lands the last blow.
DELETE FROM `smart_scripts` WHERE `entryorguid`=24601 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(24601,0,2,0,6,0,100,0,0,0,0,0,0,33,25987,0,0,0,0,0,1,0,0,0,0,0,0,0,'Steam Rager - On Death - Quest Credit ''Energies captured'' (Windsoul Totem Aura)');

-- Bloody Imp-ossible! (10924): only the nearest imp was told of a dead chaser, whoever it belongs to. With two players side by side
-- the one who killed it got nothing. Every imp beside the chaser gathers for its own master now.
DELETE FROM `smart_scripts` WHERE `entryorguid`=18884 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18884,0,3,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,22484,10,0,0,0,0,0,'Warp Chaser - On Death - Set Data 1 1 (every Zeppit within 10 yards)');

-- The End of the Line (12107, 12110): nobody noticed that the player had found the end of the ley line
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=26889;
DELETE FROM `smart_scripts` WHERE `entryorguid`=26889 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(26889,0,0,0,60,0,100,512,0,0,8000,8000,0,33,26889,0,0,0,0,0,18,30,0,0,0,0,0,0,'End of the Line Bunny - On Update - Quest Credit ''End of the ley line located''');
-- and the marks above the first two focus points hung higher than the reach of the item (heights are ESTIMATES)
UPDATE `creature` SET `position_x`=2899.0, `position_y`=1817.5, `position_z`=124.5 WHERE `guid`=98534 AND `id`=23837;
UPDATE `creature` SET `position_x`=3062.0, `position_y`=1400.0, `position_z`=110.5 WHERE `guid`=98564 AND `id`=23837;

-- Corrosion Prevention (27347): the device of the player did nothing; the oozes cast a spell of another quest that would have bound
-- the hearthstone of the player to another place
DELETE FROM `spell_script_names` WHERE `spell_id` IN (42483,42485,42489,42492);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(42483, 'spell_q27347_ooze_zap'),
(42489, 'spell_q27347_cast_ooze_zap'),
(42492, 'spell_q27347_cast_energized');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4393,4394) AND `source_type`=0 AND `action_type`=11 AND `action_param1`=73135;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4393 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4393,0,1,0,2,0,100,1,0,15,0,0,0,11,43135,0,0,0,0,0,2,0,0,0,0,0,0,0,'Acidic Swamp Ooze - Between 0-15% Health - Cast ''Bubbling Ooze''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4394 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4394,0,1,0,2,0,100,1,0,15,0,0,0,11,43135,0,0,0,0,0,2,0,0,0,0,0,0,0,'Bubbling Swamp Ooze - Between 0-15% Health - Cast ''Bubbling Ooze''');
-- the power core near the main crash works all the time, the others flicker (which one it is, is an ESTIMATE)
DELETE FROM `smart_scripts` WHERE `entryorguid`=-298041 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-298041,0,0,0,25,0,100,512,0,0,0,0,0,11,42491,2,0,0,0,0,1,0,0,0,0,0,0,0,'Zeppelin Power Core - On Reset - Cast ''Energized Periodic''');


-- A Spirit Ally? (9847): the serpent spirit stood silent and did nothing
DELETE FROM `creature_text` WHERE `CreatureID`=18185;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(18185,0,0,'The %s hisses loudly and prepares to attack.',16,0,100,0,0,0,14853,0,'Feralfen Serpent Spirit');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18185;
DELETE FROM `smart_scripts` WHERE `entryorguid`=18185 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(18185,0,0,1,1,0,100,1,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Feralfen Serpent Spirit - Out of Combat - Say Line 0 (No Repeat)'),
(18185,0,1,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,80,0,0,0,0,0,0,'Feralfen Serpent Spirit - Linked - Start Attacking');

-- The Fallen Exarch (10915): the coffin called two exarchs, one of them under the ground
DELETE FROM `event_scripts` WHERE `id`=14444 AND `datalong`=22452;

-- Rallying the Troops (12070): the blessed giant went on only while he was in a fight, he throws boulders and is in none
UPDATE `smart_scripts` SET `action_param2`=2 WHERE `entryorguid`=26261 AND `source_type`=0 AND `id`=0 AND `action_type`=80;

-- A Means to an End (12240), Without a Trace of Mercy: the foreman who is lured out could not be attacked by players
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256 WHERE `entry`=27238;

-- A Dish Best Served Huge (26602): the lifeboat waited for a quest of the old world, nobody could call Negolash
DELETE FROM `npc_text` WHERE `ID` IN (16419,16421); -- the numbers beside the known text 16420 are an ESTIMATE, the texts are the original ones
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES
(16419,1,43447),
(16421,1,43449);
DELETE FROM `gossip_menu` WHERE `MenuId`=11728;
INSERT INTO `gossip_menu` (`MenuId`,`TextId`) VALUES (11728,16419),(11728,16420),(11728,16421);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=11728 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11728 AND `SourceEntry`=16419 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11728,16419,0,0,47,0,26602,74,0,1,0,0,'','Ruined Lifeboat - Text without the quest ''A Dish Best Served Huge''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11728 AND `SourceEntry`=16420 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11728,16420,0,0,47,0,26602,10,0,0,0,0,'','Ruined Lifeboat - Text while the quest ''A Dish Best Served Huge'' is in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11728 AND `SourceEntry`=16421 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11728,16421,0,0,47,0,26602,64,0,0,0,0,'','Ruined Lifeboat - Text after the quest ''A Dish Best Served Huge''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11728 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11728,0,0,0,9,0,26602,0,0,0,0,0,'','Ruined Lifeboat - Option only while the quest ''A Dish Best Served Huge'' is active'),
(15,11728,0,0,0,29,0,1494,100,0,1,0,0,'','Ruined Lifeboat - Option only when Negolash is not there');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2289 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2289,1,0,1,62,0,100,0,11728,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ruined Lifeboat - On Gossip Option 0 Selected - Close Gossip'),
(2289,1,1,0,61,0,100,0,0,0,0,0,0,12,1494,1,300000,1,0,0,8,0,0,0,-14621.9,148.133,1.72,0.994,'Ruined Lifeboat - Linked - Summon Creature ''Negolash''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1494 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1494,0,1,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Negolash - On Just Summoned - Say Line 0');

-- Sludge Beast! (29089): the two lines of the original
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=52165 AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID`=52165;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(52165,0,0,'Huuuuuuuunnnnnngggrryyyy!',14,0,100,0,0,0,51018,0,'Sludge Beast - On Just Summoned'),
(52165,1,0,'Meeeee sooooorrryyyy....',14,0,100,0,0,0,51019,0,'Sludge Beast - On Death');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52165 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52165,0,0,0,11,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sludge Beast - On Respawn - Say Line 0'),
(52165,0,1,0,6,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sludge Beast - On Just Died - Say Line 1');

-- Rallying the Troops (12070), both factions: thirteen of the giants have a script of their own and did not know the blessing
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109908 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109908,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109908,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109909 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109909,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109909,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109910 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109910,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109910,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109911 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109911,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109911,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109912 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109912,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109912,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109913 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109913,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109913,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109919 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109919,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109919,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109920 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109920,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109920,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109921 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109921,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109921,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109922 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109922,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109922,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109923 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109923,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109923,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109925 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109925,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109925,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-109926 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-109926,0,2,0,8,0,100,513,47394,0,0,0,0,80,2626100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Grizzly Hills Giant - On Spellhit ''Kurun''s Blessing'' - Run Script'),
(-109926,0,3,0,75,0,100,0,0,26417,30,0,0,49,0,0,0,0,0,0,19,26417,0,0,0,0,0,0,'Grizzly Hills Giant - Runed Giant near - Attack Runed Giant');
DELETE FROM `smart_scripts` WHERE `entryorguid`=27238 AND `source_type`=0 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(27238,0,4,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Foreman Kaleiki - On Just Summoned - Attack the player who burnt his mill');

-- Imposing Confrontation (26315): nobody answered the proclamation. The lines and the kick that throws the player away and gives the credit are the original ones, the pauses are an ESTIMATE
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42471 AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID`=42471 AND `GroupID` IN (3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(42471,3,0,'Boden the Imposing, I come on behalf of the Earthen Ring. We wish your kind no harm. We seek to repair the rift between our worlds. Why do you attack us?',12,0,100,0,0,0,42664,0,'Player to Boden the Imposing');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42471 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42471,0,0,0,8,0,100,0,79715,0,15000,15000,0,80,4247100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Boden the Imposing - On Spellhit ''Earthen Ring Proclamation'' - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4247100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4247100,9,0,0,0,0,100,0,0,0,0,0,0,84,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boden the Imposing - On Script - The player reads the proclamation'),
(4247100,9,1,0,0,0,100,0,6000,6000,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boden the Imposing - On Script - Say Line 0'),
(4247100,9,2,0,0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boden the Imposing - On Script - Say Line 1'),
(4247100,9,3,0,0,0,100,0,8000,8000,0,0,0,11,79843,2,0,0,0,0,7,0,0,0,0,0,0,0,'Boden the Imposing - On Script - Cast ''Imposing Confrontation Credit''');

-- Teron Gorefiend, I am... (10639, 10645): Karsius was invisible for the body the player fights with, he could not be attacked
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=21877;


-- ---------------------------------------------------------------------------------------------------------------------------------
-- Uldum. The Pit of Scales (27738): nobody could free Tahet, his jailer Caimas and the crocolisks never came. The quest ends the
-- chain of the vizier, The High Council's Decision (28533) waits for it. The order of the event and the lines are those of the
-- original, the pauses and the places on the ledge are an ESTIMATE.
-- ---------------------------------------------------------------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_uldum_tahet' WHERE `entry`=46496;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_uldum_caimas_the_pit_master' WHERE `entry`=46276;
DELETE FROM `creature_text` WHERE `CreatureID`=46496;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(46496,0,0,'I... *cough* I owe you my life, stranger.  Thank you.',12,0,100,0,0,0,46636,0,'Tahet - Freed');
DELETE FROM `creature_text` WHERE `CreatureID`=46276;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(46276,0,0,'I''m afraid your friend won''t be waking up any time soon.  I always sedate my croc''s food.  I hate to see them struggle with their meal.',14,0,100,0,0,0,46637,0,'Caimas the Pit Master - Arrives on the ledge'),
(46276,1,0,'But perhaps I will make an exception for you.  Let the crocs out!  IT''S FEEDING TIME!',14,0,100,0,0,0,46638,0,'Caimas the Pit Master - Sends Gorebite'),
(46276,2,0,'Bah!  Mere luck!  My pets will make mincemeat out of you yet!',14,0,100,0,0,0,46541,0,'Caimas the Pit Master - Gorebite is dead'),
(46276,3,0,'Enough!  I grow tired of you!',14,0,100,0,0,0,46542,0,'Caimas the Pit Master - Khamen and Thartep are dead'),
(46276,4,0,'Lure Caimas over the Croc Eggs without stepping on them yourself!',42,0,100,0,0,0,46546,0,'Caimas the Pit Master - Hint for the fight');
DELETE FROM `creature_text` WHERE `CreatureID`=46477;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(46477,0,0,'Jump to shake off the young crocolisks!',42,0,100,0,0,0,46536,0,'Young Crocolisk - Hint, bites the player');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (86569, 86593, 86595);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(86569, 'spell_uldum_tiny_teeth'),
(86593, 'spell_uldum_tiny_teeth'),
(86595, 'spell_uldum_caimas_periodic');
-- Every jump of the player shakes off one crocolisk
DELETE FROM `spell_proc` WHERE `SpellId`=86569;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(86569, 0, 0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 100, 0, 0);
-- The eggs are back after one minute (ESTIMATE), nine of them have to last for the whole fight
UPDATE `gameobject` SET `spawntimesecs`=60 WHERE `id`=206112;

-- ------------------------------------------------------------------
-- Stasis Chambers of the Mana-Tombs (10977) and Nexus-Prince Shaffar's Personal Chamber (10981): both chambers were missing in the heroic
-- Mana-Tombs, the chain of the Consortium ended there. The first chamber frees Ambassador Pax'ivi, who warns of Shaffar's prisoner; the
-- second one holds Yor, the void hound of Shaffar. Places as in the data of the older versions of the game.
-- ------------------------------------------------------------------
DELETE FROM `gameobject` WHERE `guid`=472815;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472815,185519,557,0,0,1,0,1,169,0,-1,8.73419,-223.864,-0.954936,0.284522,0,0,0.141782,0.989898,300,255,1); -- Mana-Tombs Stasis Chamber
DELETE FROM `gameobject` WHERE `guid`=472824;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472824,185522,557,0,0,1,0,1,169,0,-1,-235.563,-13.4403,17.066,1.43332,0,0,0.656870,0.754004,300,255,1); -- Shaffar's Stasis Chamber
UPDATE `gameobject` SET `spawnMask`=2,`spawntimesecs`=7200 WHERE `guid` IN (472815,472824);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (185519,185522);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=22928;
UPDATE `creature_template` SET `faction`=16 WHERE `entry`=22930; -- Yor was friendly, nobody could fight him
DELETE FROM `smart_scripts` WHERE `entryorguid`=185519 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(185519,1,0,1,70,0,100,0,2,0,0,0,0,15,10977,0,0,0,0,0,16,0,0,0,0,0,0,0,'Mana-Tombs Stasis Chamber - Opened - Quest completed for the group'),
(185519,1,1,0,61,0,100,0,0,0,0,0,0,12,22928,3,60000,0,0,0,1,0,0,0,0,0,0,0,'Mana-Tombs Stasis Chamber - Opened - Summon Ambassador Pax''ivi');
DELETE FROM `smart_scripts` WHERE `entryorguid`=185522 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(185522,1,0,0,70,0,100,0,2,0,0,0,0,12,22930,7,0,1,0,0,8,0,0,0,-235.563,-13.4403,17.066,1.43332,'Shaffar''s Stasis Chamber - Opened - Summon Yor, who attacks');
DELETE FROM `smart_scripts` WHERE `entryorguid`=22928 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22928,0,0,0,11,0,100,0,0,0,0,0,0,80,2292800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ambassador Pax''ivi - Freed - Speech');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2292800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2292800,9,0,0,0,0,100,0,2000,2000,0,0,0,1,0,0,0,0,0,0,21,50,0,0,0,0,0,0,'Ambassador Pax''ivi - Say Line 0'),
(2292800,9,1,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,21,50,0,0,0,0,0,0,'Ambassador Pax''ivi - Say Line 1'),
(2292800,9,2,0,0,0,100,0,14000,14000,0,0,0,11,34427,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ambassador Pax''ivi - Cast ''Ethereal Teleport'''),
(2292800,9,3,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ambassador Pax''ivi - Despawn');
DELETE FROM `creature_text` WHERE `CreatureID`=22928;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(22928,0,0,'I... I am free! Ethereum were planning on torturing me until I gave in to their requests. I fear that, had you not come along, I would have surely given in to their torment.',12,0,100,0,0,0,20633,0,'Ambassador Pax''ivi - freed'),
(22928,1,0,'Know this, $r. Within Shaffar''s chambers at the end of these tombs rests a creature of unimaginable power. It is held in check by the power of the stasis chamber. You must return to Ameer before you venture further if you wish to destroy it!',12,0,100,0,0,0,20634,0,'Ambassador Pax''ivi - warning of Yor');

-- ------------------------------------------------------------------
-- Spells of quest items that want "the nearest creature of a certain kind" while nothing said which kind. The nearest one of all was taken:
-- a pet, or another player.
-- ------------------------------------------------------------------
-- Playing With Felfire (13730): with two players at one fire the other one got the credit
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=63565 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,63565,0,0,31,0,3,33736,0,0,0,0,'','Siphon Felfire - target Fel Fire Bunny'),
(13,1,63565,0,0,1,0,63565,0,0,1,0,0,'','Siphon Felfire - nobody else is at this fire');
-- The credit is cast by the target of the channel after its 5 seconds, so the fire hands it on to the one who channelled
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=33736;
DELETE FROM `smart_scripts` WHERE `entryorguid`=33736 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33736,0,0,0,8,0,100,0,63565,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fel Fire Bunny - On Spellhit ''Siphon Felfire'' - Remember who it is'),
(33736,0,1,0,8,0,100,0,63566,0,0,0,0,33,33736,0,0,0,0,0,12,1,0,0,0,0,0,0,'Fel Fire Bunny - Siphoned for 5 seconds - Quest Credit');
-- Core Access Codes (27777): the scrambler stunned the pet or the friend of the player instead of Twizzleflux
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=87368 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,87368,0,0,31,0,3,46587,0,0,0,0,'','Mech Control Scrambler - target Twizzleflux the Insane');

-- Morbent's Bane (26754): the relic did nothing, Morbent kept the shield that stops nearly every blow. Now it takes the shield away and he is the
-- Weakened Morbent Fel, whose data were there.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=82130 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,82130,0,0,31,0,3,43761,0,0,0,0,'','Sacred Cleansing - target Morbent Fel');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43761 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43761,0,3,4,8,0,100,0,82130,0,0,0,0,28,8909,0,0,0,0,0,1,0,0,0,0,0,0,0,'Morbent Fel - On Spellhit ''Sacred Cleansing'' - Remove Aura ''Unholy Shield'''),
(43761,0,4,0,61,0,100,0,0,0,0,0,0,36,43762,0,1,0,0,0,1,0,0,0,0,0,0,0,'Morbent Fel - On Spellhit ''Sacred Cleansing'' - Update Template To ''Weakened Morbent Fel''');

-- From Whence He Came (28062): the stone did nothing and the archduke could simply be killed. Now it works once he is down to half his health; the
-- one who banishes him and his group get the credit. Who goes on hitting him instead does not get rid of him: he mocks and leaves, and comes back.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=88547 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,88547,0,0,31,0,3,47462,0,0,0,0,'','Sanctified Tripetricine - target Archduke Calcinder'),
(13,1,88547,0,0,38,0,50,4,0,0,0,0,'','Sanctified Tripetricine - target has 50 % health or less');
DELETE FROM `creature_text` WHERE `CreatureID`=47462 AND `GroupID` IN (3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(47462,3,0,'NOOOOOO!  THIS CANNOT BE!  I... AM... IMMORTAL...!',14,0,100,0,0,0,47656,0,'Archduke Calcinder, he is banished');
-- ESTIMATE: 8 seconds at 1 health, so that somebody whose first blow takes all his health can still use the stone
DELETE FROM `smart_scripts` WHERE `entryorguid`=47462 AND `source_type`=0 AND `id` IN (4,5,6,7,8,9,10,11,12,13,14);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47462,0,4,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Aggro - Say Line 0'),
(47462,0,5,0,25,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Cannot fall below 1 health'),
(47462,0,6,0,2,0,100,1,0,50,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - Below 50% Health - Say Line 1 (No Repeat)'),
(47462,0,7,0,2,0,100,1,0,1,0,0,0,67,1,8000,8000,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - At 1 health - He leaves soon (No Repeat)'),
(47462,0,8,9,59,0,100,0,1,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - Nobody banished him - Say Line 2'),
(47462,0,9,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - Nobody banished him - Despawn'),
(47462,0,10,11,8,0,100,0,88547,0,0,0,0,33,47462,0,0,0,0,0,16,0,0,0,0,0,0,0,'Archduke Calcinder - On Spellhit ''From Whence He Came'' - Quest Credit'),
(47462,0,11,12,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Spellhit ''From Whence He Came'' - Say Line 3'),
(47462,0,12,13,61,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Spellhit ''From Whence He Came'' - He does not leave twice'),
(47462,0,13,14,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Spellhit ''From Whence He Came'' - Nobody can fight him'),
(47462,0,14,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Archduke Calcinder - On Spellhit ''From Whence He Came'' - Despawn');

-- A Curse Upon Both of Your Clans! (10544): the fetish did nothing at Northmaul Tower and Southmaul Tower, the two towers of the Bloodmaul clan,
-- although the entrances to be cursed stand there
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=21498 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,21498,0,0,23,0,3776,0,0,0,0,0,'','Ogre Building Cursed Spirit Bunny - Bloodmaul spirit in Bloodmaul Outpost'),
(22,2,21498,0,1,23,0,3924,0,0,0,0,0,'','Ogre Building Cursed Spirit Bunny - Bloodmaul spirit at Northmaul Tower'),
(22,2,21498,0,2,23,0,3925,0,0,0,0,0,'','Ogre Building Cursed Spirit Bunny - Bloodmaul spirit at Southmaul Tower');

-- The Heart of the Storm (12998): a second player who touched the heart during the scene called a second Narvir, the first Narvir took him for the
-- one he has to credit, and the player whose scene it was got nothing. Now the heart answers again when Narvir is gone (27 seconds).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=192181 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,192181,1,0,29,1,30299,60,0,1,0,0,'','The Heart of the Storm - Only if Overseer Narvir is not already there');

-- Teron Gorefiend, I am... (10645, 10639): the spirit still offered the quest for four seconds after somebody had taken it. Who accepted it in that
-- time got the ghost, and the first player stood there with a quest that did not go on. Now the spirit offers nothing from the first acceptance on.
DELETE FROM `smart_scripts` WHERE `entryorguid`=21797 AND `source_type`=0 AND `id` IN (1,3,9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21797,0,1,9,61,0,100,0,0,0,0,0,0,80,2179700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ancient Shadowmoon Spirit - On Quest ''Teron Gorefiend, I am...'' Taken - Run Script'),
(21797,0,3,9,61,0,100,0,0,0,0,0,0,80,2179700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ancient Shadowmoon Spirit - On Quest ''Teron Gorefiend, I am...'' Taken - Run Script'),
(21797,0,9,0,61,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ancient Shadowmoon Spirit - On Quest ''Teron Gorefiend, I am...'' Taken - offers nothing any more');
