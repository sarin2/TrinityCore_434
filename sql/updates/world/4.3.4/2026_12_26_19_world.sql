-- Objectives that no player could finish in Borean Tundra (achievements 33 / 1358), Howling Fjord (34 / 1356) and Sholazar Basin (39)
-- creature guids 471200-471210, waypoint paths = guid * 10, gameobject guids 399900-399902. Idempotent.

-- ---------------------------------------------------------------------------------------------------------------------
-- Sholazar Basin (39), quest 12547 "The Activation Rune": the Omega Rune (38708) is only carried by High Cultist Herenn (28601), who had no spawn.
-- Also holds back 12797 and 12546. The quest marker of the objective is the single point -6028 -1249 on the Shaper's Terrace.
DELETE FROM `creature` WHERE `guid`=471200;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`curhealth`,`MovementType`) VALUES
(471200,28601,1,490,4382,1,1,169,0,-1,-6028,-1249,-146.77,3.142,120,1,0);

-- ---------------------------------------------------------------------------------------------------------------------
-- Howling Fjord (34 / 1356), quest 11319 "Seeds of the Blacksouled Keepers": the frozen spore gave credit for the number of an older version (24235), the quest counts 51087.
UPDATE `smart_scripts` SET `action_param1`=51087 WHERE `entryorguid`=23876 AND `source_type`=0 AND `event_type`=8 AND `action_type`=33;

-- ---------------------------------------------------------------------------------------------------------------------
-- Howling Fjord (34), quest 11418 "We Call Him Steelfeather": the player looks through the eyes of Steelfeather for 35 seconds, nothing gave the credit.
-- Steelfeather now flies to his nest with the hatchlings (24515) and the player gets the credit when he arrives there. Afterwards he goes on with his circle.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=24514;
DELETE FROM `smart_scripts` WHERE (`entryorguid`=24514 AND `source_type`=0) OR (`entryorguid`=2451400 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(24514,0,0,1,8,0,100,512,43969,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Steelfeather - On Spellhit ''Feathered Charm'' - Store Targetlist'),
(24514,0,1,0,61,0,100,512,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,2572,-5228,382,1.3,'Steelfeather - On Spellhit ''Feathered Charm'' - Move To Position (nest)'),
(24514,0,2,0,34,0,100,512,8,1,0,0,33,24515,0,0,0,0,0,12,1,0,0,0,0,0,0,'Steelfeather - On Reached Point 1 (nest) - Quest Credit ''We Call Him Steelfeather''');

-- ---------------------------------------------------------------------------------------------------------------------
-- Howling Fjord (34), quest 11421 "It Goes to 11..." (needed for 11436 "Let's Go Surfing Now"): the harpoon gun could not be taken over, had no spells, and nothing gave credit.
-- 1. The control mechanism (item 34032, spell 50331, "nearby entry") takes over the Vrykul Harpoon Gun (27992).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=50331;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,50331,0,0,31,0,3,27992,0,0,0,0,'','Vrykul Harpoon Control - target Vrykul Harpoon Gun');
-- 2. The two spells made for this gun: 43986 against the three buildings, 43997 against the defenders.
UPDATE `creature_template` SET `spell1`=43986,`spell2`=43997 WHERE `entry`=27992;
-- 3. The buildings count when they are hit. The gun is the invoker, its passenger gets the credit.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (24538,24646,24647,24533);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (24538,24646,24647,24533) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(24538,0,0,0,8,0,100,512,43990,0,0,0,33,24538,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonflayer Installation I - On Spellhit ''Fiery Harpoon'' - Quest Credit ''It Goes to 11...'''),
(24646,0,0,0,8,0,100,512,43990,0,0,0,33,24646,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonflayer Installation II - On Spellhit ''Fiery Harpoon'' - Quest Credit ''It Goes to 11...'''),
(24647,0,0,0,8,0,100,512,43990,0,0,0,33,24647,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonflayer Installation III - On Spellhit ''Fiery Harpoon'' - Quest Credit ''It Goes to 11...'''),
-- 4. One lance brings a defender down (the credit spell 43998 of the lance belongs to the gunner)
(24533,0,0,1,8,0,100,512,43997,0,0,0,33,24533,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonflayer Defender - On Spellhit ''Fiery Lance'' - Quest Credit ''It Goes to 11...'''),
(24533,0,1,0,61,0,100,512,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dragonflayer Defender - On Spellhit ''Fiery Lance'' - Kill Self'),
(24533,0,2,0,6,0,100,512,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dragonflayer Defender - On Just Died - Despawn In 8000 ms');
-- 5. The defenders on their proto-drakes circle over the water 50 to 82 yards in front of the gun, in the directions of the points of the quest marker
--    (farther away creatures are not updated, they would neither move nor come back).
DELETE FROM `creature_template_movement` WHERE `CreatureId`=24533;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`,`Random`) VALUES (24533,1,0);
DELETE FROM `creature` WHERE `guid` BETWEEN 471201 AND 471210;
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 471201 AND 471210;
DELETE FROM `waypoint_data` WHERE `id` BETWEEN 4712010 AND 4712100;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`curhealth`,`MovementType`) VALUES
(471201,24533,571,495,0,1,1,169,0,-1,996.88,-5230.04,135.00,4.421,45,1,2),
(471202,24533,571,495,0,1,1,169,0,-1,996.36,-5260.04,174.00,0.316,45,1,2),
(471203,24533,571,495,0,1,1,169,0,-1,1006.10,-5247.07,196.00,2.316,45,1,2),
(471204,24533,571,495,0,1,1,169,0,-1,957.78,-5238.58,144.00,4.914,45,1,2),
(471205,24533,571,495,0,1,1,169,0,-1,968.31,-5266.95,180.00,0.879,45,1,2),
(471206,24533,571,495,0,1,1,169,0,-1,1004.40,-5246.78,202.00,2.342,45,1,2),
(471207,24533,571,495,0,1,1,169,0,-1,1001.85,-5230.35,153.00,4.361,45,1,2),
(471208,24533,571,495,0,1,1,169,0,-1,978.49,-5262.46,186.00,0.665,45,1,2),
(471209,24533,571,495,0,1,1,169,0,-1,972.32,-5249.76,208.00,2.835,45,1,2),
(471210,24533,571,495,0,1,1,169,0,-1,957.10,-5238.92,162.00,4.924,45,1,2);
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`mount`,`AnimTier`,`visibilityDistanceType`) VALUES
(471201,4712010,22657,3,3),
(471202,4712020,22657,3,3),
(471203,4712030,22657,3,3),
(471204,4712040,22657,3,3),
(471205,4712050,22657,3,3),
(471206,4712060,22657,3,3),
(471207,4712070,22657,3,3),
(471208,4712080,22657,3,3),
(471209,4712090,22657,3,3),
(471210,4712100,22657,3,3);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`delay`,`move_type`) VALUES
(4712010,1,987.78,-5260.41,172.00,0,1),
(4712010,2,1011.16,-5248.19,192.00,0,1),
(4712010,3,996.88,-5230.04,135.00,0,1),
(4712020,1,1021.44,-5251.84,194.00,0,1),
(4712020,2,1010.34,-5231.59,138.00,0,1),
(4712020,3,996.36,-5260.04,174.00,0,1),
(4712030,1,990.44,-5230.09,141.00,0,1),
(4712030,2,983.75,-5261.08,176.00,0,1),
(4712030,3,1006.10,-5247.07,196.00,0,1),
(4712040,1,964.13,-5269.63,178.00,0,1),
(4712040,2,978.95,-5247.81,198.00,0,1),
(4712040,3,957.78,-5238.58,144.00,0,1),
(4712050,1,985.13,-5246.64,200.00,0,1),
(4712050,2,964.94,-5235.43,147.00,0,1),
(4712050,3,968.31,-5266.95,180.00,0,1),
(4712060,1,988.30,-5230.22,150.00,0,1),
(4712060,2,982.42,-5261.37,182.00,0,1),
(4712060,3,1004.40,-5246.78,202.00,0,1),
(4712070,1,990.92,-5260.11,184.00,0,1),
(4712070,2,1015.00,-5249.33,204.00,0,1),
(4712070,3,1001.85,-5230.35,153.00,0,1),
(4712080,1,999.25,-5246.19,206.00,0,1),
(4712080,2,981.90,-5230.94,156.00,0,1),
(4712080,3,978.49,-5262.46,186.00,0,1),
(4712090,1,950.30,-5242.80,159.00,0,1),
(4712090,2,959.87,-5273.02,188.00,0,1),
(4712090,3,972.32,-5249.76,208.00,0,1),
(4712100,1,963.74,-5269.92,190.00,0,1),
(4712100,2,978.35,-5247.95,210.00,0,1),
(4712100,3,957.10,-5238.92,162.00,0,1);

-- ---------------------------------------------------------------------------------------------------------------------
-- Borean Tundra (33 / 1358), quest 11949 "Not Without a Fight!" (needed for 11950 and what follows): the 37 Kvaldir Raiders (25760) of Kaskala were "not selectable", so nobody could attack them.
UPDATE `creature_template` SET `unit_flags`=`unit_flags` & ~33554432 WHERE `entry`=25760;

-- Borean Tundra (1358), quest 11647 "Neutralizing the Cauldrons": the totem (item 34806, spell 45653) can only be used at a cauldron (spell focus 1491 = object 187690, radius 15),
-- and that object stood nowhere. One invisible focus at each of the three credit creatures (East 25490, Central 25492, West 25493), which already react on the spell.
-- Its display 1287 no longer exists in the client (the server would not load the object), its neighbours 187666, 187705 and 187706 use none (0) as well.
UPDATE `gameobject_template` SET `displayId`=0 WHERE `entry`=187690;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 399900 AND 399902;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(399900,187690,571,3537,4125,1,1,169,0,-1,3747.49,3516.68,69.5826,1.78024,0,0,0.777147,0.629319,300,100,1),
(399901,187690,571,3537,4125,1,1,169,0,-1,4022.88,3604.84,104.911,1.67552,0,0,0.743146,0.669129,300,100,1),
(399902,187690,571,3537,4125,1,1,169,0,-1,4126.15,3638.16,93.3448,3.63029,0,0,0.970295,-0.241924,300,100,1);

-- Borean Tundra (33), quest 11653 "Hah... You're Not So Big Now!": the Crushers (25434) count through their C++ script, the Mates of Magmothregar (25432) named by the quest did not.
DELETE FROM `smart_scripts` WHERE `entryorguid`=25432 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(25432,0,3,0,6,0,100,512,0,0,0,0,33,25505,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mate of Magmothregar - On Just Died - Quest Credit ''Hah... You''re Not So Big Now!''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=25432 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,25432,0,0,1,1,45672,0,0,0,0,0,'','Mate of Magmothregar - credit only while an effect of the Shortening Blaster is on her'),
(22,4,25432,0,1,1,1,45673,0,0,0,0,0,'','Mate of Magmothregar - credit only while an effect of the Shortening Blaster is on her'),
(22,4,25432,0,2,1,1,45677,0,0,0,0,0,'','Mate of Magmothregar - credit only while an effect of the Shortening Blaster is on her'),
(22,4,25432,0,3,1,1,45681,0,0,0,0,0,'','Mate of Magmothregar - credit only while an effect of the Shortening Blaster is on her'),
(22,4,25432,0,4,1,1,45683,0,0,0,0,0,'','Mate of Magmothregar - credit only while an effect of the Shortening Blaster is on her');

-- ---------------------------------------------------------------------------------------------------------------------
-- Borean Tundra (33 / 1358), quest 11969 "Springing the Trap" (needed for 11973): Raelorasz' Spark (item 44950, spell 62272) sends event 17491 at the signal fire, but the event had no script.
-- Short form of the original scene with its own lines: Keristrasza comes, calls Malygos, sends the player away and is frozen. The credit spell 37712 (100 yards around her) is the original one.
DELETE FROM `event_scripts` WHERE `id`=17491;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(17491,0,10,26237,60000,0,4066,7103,169.7,3.803);
-- The spark does nothing while she is still there, and the credit is only for players
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=17 AND `SourceEntry`=62272) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry`=37712);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,62272,0,0,29,0,26237,100,0,1,0,0,'','Raelorasz'' Spark - only while Keristrasza is not there'),
(13,1,37712,0,0,31,0,4,0,0,0,0,0,'','Keristrasza kill credit - players');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=26237;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=26310;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`,`Random`) VALUES (26310,1,0);
DELETE FROM `creature_text` WHERE `CreatureID` IN (26237,26310);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(26237,0,0,'Stay close to me, $n. I could not bear for any harm to come to you.',12,0,100,1,0,0,25474,0,'Keristrasza - Springing the Trap'),
(26237,1,0,'MALYGOS!!',14,0,100,1,0,0,25475,0,'Keristrasza - Springing the Trap'),
(26237,2,0,'Your precious consort has failed you. You shall be the next to fall!',14,0,100,1,0,0,25476,0,'Keristrasza - Springing the Trap'),
(26237,3,0,'Come, Lord of Magic, and recover your precious consort....',14,0,100,1,0,0,25477,0,'Keristrasza - Springing the Trap'),
(26237,4,0,'...what remains of her!',14,0,100,1,0,0,25478,0,'Keristrasza - Springing the Trap'),
(26237,5,0,'Hurry, $n! Flee! Live to finish what we''ve begun here....',12,0,100,1,0,0,25491,0,'Keristrasza - Springing the Trap'),
(26237,6,0,'Never!',12,0,100,1,0,0,25489,0,'Keristrasza - Springing the Trap'),
(26310,0,0,'Saragosa! What has become of you?',14,0,100,0,0,0,25480,0,'Malygos - Springing the Trap'),
(26310,1,0,'Keristrasza! You''ve bested my consort... and now YOU shall take her place!',14,0,100,0,0,0,25485,0,'Malygos - Springing the Trap');
DELETE FROM `smart_scripts` WHERE (`entryorguid`=26237 AND `source_type`=0) OR (`entryorguid`=2623700 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(26237,0,0,0,54,0,100,512,0,0,0,0,80,2623700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Just Summoned - Run Script'),
(2623700,9,0,0,0,0,100,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Set Flags Immune To Players And NPCs'),
(2623700,9,1,0,0,0,100,0,0,0,0,0,11,51347,2,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Cast ''Teleport Visual Only'''),
(2623700,9,2,0,0,0,100,0,2000,2000,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 0'),
(2623700,9,3,0,0,0,100,0,5000,5000,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 1'),
(2623700,9,4,0,0,0,100,0,4000,4000,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 2'),
(2623700,9,5,0,0,0,100,0,5000,5000,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 3'),
(2623700,9,6,0,0,0,100,0,4000,4000,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 4'),
(2623700,9,7,0,0,0,100,0,2000,2000,0,0,12,26310,3,30000,0,0,0,8,0,0,0,4030,7075,196,0.661,'Keristrasza - On Script - Summon Creature ''Malygos'''),
(2623700,9,8,0,0,0,100,0,0,0,0,0,8,0,0,0,0,0,0,19,26310,150,0,0,0,0,0,'Keristrasza - On Script - Set Reactstate Passive (''Malygos'')'),
(2623700,9,9,0,0,0,100,0,3000,3000,0,0,1,0,0,0,0,0,0,19,26310,150,0,0,0,0,0,'Keristrasza - On Script - Say Line 0 (''Malygos'')'),
(2623700,9,10,0,0,0,100,0,5000,5000,0,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 5'),
(2623700,9,11,0,0,0,100,0,0,0,0,0,11,37712,2,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Cast ''Keristrasza Kill Credit'''),
(2623700,9,12,0,0,0,100,0,5000,5000,0,0,1,1,0,0,0,0,0,19,26310,150,0,0,0,0,0,'Keristrasza - On Script - Say Line 1 (''Malygos'')'),
(2623700,9,13,0,0,0,100,0,4000,4000,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Say Line 6'),
(2623700,9,14,0,0,0,100,0,1500,1500,0,0,11,47854,2,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Cast ''Frozen Prison'''),
(2623700,9,15,0,0,0,100,0,6000,6000,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Keristrasza - On Script - Despawn Instant');
