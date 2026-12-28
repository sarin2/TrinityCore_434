-- 67 rare creatures of the old world had a template but stood nowhere
-- Places: list of an addon of 2012-08-30, compared with the wiki. A creature with several places is a pool, one of it lives at a time
-- ESTIMATE: 28800 s respawn time where no value is documented, the intervals of the added skills, the heights of the flying ones

-- ---------- Cape of Stranglethorn

-- Rippa (14490): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417000);
DELETE FROM `creature` WHERE `guid` IN (417000) AND `id`=14490;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417000,14490,0,5287,35,1,0,1,169,0,-1,0,0,-14342.8,553.7,-17,0,28800,15,0,1,0,1);

-- Kurmokk (14491): 3 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417001,417002,417003);
DELETE FROM `creature` WHERE `guid` IN (417001,417002,417003) AND `id`=14491;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417001,14491,0,5287,1737,1,0,1,169,0,-1,0,0,-14032.3,206.4,13.51,0.7,28800,8,0,1,0,1),
(417002,14491,0,5287,1737,1,0,1,169,0,-1,0,0,-13911.2,1.3,23.4,2,28800,8,0,1,0,1),
(417003,14491,0,5287,311,1,0,1,169,0,-1,0,0,-13763.9,-203.9,27.22,3.3,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417001,417002,417003);
DELETE FROM `pool_template` WHERE `entry`=417000;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417000,1,'Rare: Kurmokk (1 of 3)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417001,417000,0,'Kurmokk - place 1'),
(0,417002,417000,0,'Kurmokk - place 2'),
(0,417003,417000,0,'Kurmokk - place 3');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14491;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=14491 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14491,0,0,0,4,0,100,1,0,0,0,0,0,11,80512,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kurmokk - On Aggro - Cast ''Fling Filth'' (No Repeat)'),
(14491,0,1,0,2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kurmokk - Between 0-30% Health - Cast ''Enrage'' (No Repeat)');

-- ---------- Arathi Highlands

-- Prince Nazjak (2779): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417004,417005);
DELETE FROM `creature` WHERE `guid` IN (417004,417005) AND `id`=2779;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417004,2779,0,45,328,1,0,1,169,0,-1,0,1,-2154.3,-1593,-47.98,4.9,28800,10,0,1,0,1),
(417005,2779,0,45,328,1,0,1,169,0,-1,0,1,-2274.9,-1620.8,-64.52,6.2,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417004,417005);
DELETE FROM `pool_template` WHERE `entry`=417001;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417001,1,'Rare: Prince Nazjak (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417004,417001,0,'Prince Nazjak - place 1'),
(0,417005,417001,0,'Prince Nazjak - place 2');

-- Darbel Montrose (2598): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417006);
DELETE FROM `creature` WHERE `guid` IN (417006) AND `id`=2598;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417006,2598,0,45,324,1,0,1,169,0,-1,0,1,-1639.6,-1794.7,80.22,4.2,28800,6,0,1,0,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=2598;

-- Foulbelly (2601): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417007);
DELETE FROM `creature` WHERE `guid` IN (417007) AND `id`=2601;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417007,2601,0,45,324,1,0,1,169,0,-1,0,1,-1704.5,-1613.9,60.23,0,144000,6,0,1,0,1);
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=2601 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2601,0,2,0,0,0,100,0,6000,12000,9000,15000,0,11,3106,0,0,0,0,0,1,0,0,0,0,0,0,0,'Foulbelly - In Combat - Cast ''Aura of Rot'''),
(2601,0,3,0,0,0,100,0,9000,14000,22000,28000,0,11,3256,0,0,0,0,0,2,0,0,0,0,0,0,0,'Foulbelly - In Combat - Cast ''Plague Cloud''');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=2601;

-- ---------- Swamp of Sorrows

-- Gilmorian (14447): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417008);
DELETE FROM `creature` WHERE `guid` IN (417008) AND `id`=14447;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417008,14447,0,8,300,1,0,1,169,0,-1,0,1,-10639.5,-4328.7,7.57,1.4,28800,8,0,1,0,1);

-- Dreamwatcher Forktongue (5348): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417009);
DELETE FROM `creature` WHERE `guid` IN (417009) AND `id`=5348;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417009,5348,0,8,1777,1,0,1,169,0,-1,0,0,-10703.1,-2532.7,28.46,1.4,28800,5,0,1,0,1);
-- had no loot at all: one uncommon item of his level and money (estimate)
UPDATE `creature_template` SET `lootid`=5348,`mingold`=538,`maxgold`=699 WHERE `entry`=5348;
DELETE FROM `creature_loot_template` WHERE `Entry`=5348;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(5348,24031,24031,50,0,0,1,1,1,1,'Dreamwatcher Forktongue - uncommon item'),
(5348,24033,24033,50,0,0,1,1,1,1,'Dreamwatcher Forktongue - uncommon item');

-- Lost One Chieftain (763): 4 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417010,417011,417012,417013);
DELETE FROM `creature` WHERE `guid` IN (417010,417011,417012,417013) AND `id`=763;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417010,763,0,8,76,1,0,1,169,0,-1,0,1,-10007.2,-3571.2,21.68,4.9,28800,8,0,1,0,1),
(417011,763,0,8,76,1,0,1,169,0,-1,0,1,-9900.1,-3631.4,27.48,6.2,28800,8,0,1,0,1),
(417012,763,0,8,8,1,0,1,169,0,-1,0,1,-9987.1,-3751.8,21.92,1.2,28800,8,0,1,0,1),
(417013,763,0,8,8,1,0,1,169,0,-1,0,1,-9893.4,-3761.8,20.45,2.5,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417010,417011,417012,417013);
DELETE FROM `pool_template` WHERE `entry`=417002;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417002,1,'Rare: Lost One Chieftain (1 of 4)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417010,417002,0,'Lost One Chieftain - place 1'),
(0,417011,417002,0,'Lost One Chieftain - place 2'),
(0,417012,417002,0,'Lost One Chieftain - place 3'),
(0,417013,417002,0,'Lost One Chieftain - place 4');

-- Jade (1063): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417014);
DELETE FROM `creature` WHERE `guid` IN (417014) AND `id`=1063;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417014,1063,0,8,8,1,0,1,169,0,-1,0,0,-10328.4,-2838.8,23.9,0.7,28800,8,0,1,0,1);

-- ---------- Western and Eastern Plaguelands, Tirisfal Glades

-- Deathspeaker Selendre (10827): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417015);
DELETE FROM `creature` WHERE `guid` IN (417015) AND `id`=10827;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417015,10827,0,139,5446,1,0,1,169,0,-1,0,1,1575.7,-2988.9,82.66,0,28800,8,0,1,0,1);

-- Death Knight Soulbearer (10818): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417016);
DELETE FROM `creature` WHERE `guid` IN (417016) AND `id`=10818;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417016,10818,0,139,2272,1,0,1,169,0,-1,0,1,3048.4,-4923.9,102.89,0,28800,8,0,1,0,1);
-- had no loot at all: one uncommon item of his level and money (estimate)
UPDATE `creature_template` SET `lootid`=10818,`mingold`=129,`maxgold`=168 WHERE `entry`=10818;
DELETE FROM `creature_loot_template` WHERE `Entry`=10818;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(10818,24043,24043,50,0,0,1,1,1,1,'Death Knight Soulbearer - uncommon item'),
(10818,24045,24045,50,0,0,1,1,1,1,'Death Knight Soulbearer - uncommon item');

-- Nerubian Overseer (16184): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417017);
DELETE FROM `creature` WHERE `guid` IN (417017) AND `id`=16184;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417017,16184,0,139,2619,1,0,1,169,0,-1,0,0,2736.7,-2456.8,69.62,1.4,28800,8,0,1,0,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=16184;

-- Foreman Marcrid (1844): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417018);
DELETE FROM `creature` WHERE `guid` IN (417018) AND `id`=1844;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417018,1844,0,139,2621,1,0,1,169,0,-1,0,1,1865.9,-4464.4,73.97,5.6,28800,8,0,1,0,1);

-- Foulmane (1847): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417019);
DELETE FROM `creature` WHERE `guid` IN (417019) AND `id`=1847;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417019,1847,0,28,5427,1,0,1,169,0,-1,0,0,1061.9,-1905.3,30.7,1.4,28800,5,0,1,0,1);

-- The Husk (1851): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417020);
DELETE FROM `creature` WHERE `guid` IN (417020) AND `id`=1851;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417020,1851,0,28,2297,1,0,1,169,0,-1,0,0,987.3,-2300.9,57.49,4.2,28800,8,0,1,0,1);

-- Scarlet Executioner (1841): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417021,417022);
DELETE FROM `creature` WHERE `guid` IN (417021,417022) AND `id`=1841;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417021,1841,0,28,5421,1,0,1,169,0,-1,0,1,2208.5,-1767.7,62.54,3.5,28800,8,0,1,0,1),
(417022,1841,0,28,5421,1,0,1,169,0,-1,0,1,2116.8,-1896.7,63.83,4.8,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417021,417022);
DELETE FROM `pool_template` WHERE `entry`=417003;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417003,1,'Rare: Scarlet Executioner (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417021,417003,0,'Scarlet Executioner - place 1'),
(0,417022,417003,0,'Scarlet Executioner - place 2');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=1841;

-- Scarlet Judge (1837): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417023);
DELETE FROM `creature` WHERE `guid` IN (417023) AND `id`=1837;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417023,1837,0,28,2620,1,0,1,169,0,-1,0,1,1950.5,-2550.3,60.31,0.7,28800,5,0,1,0,1);
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=1837 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1837,0,2,0,0,0,100,0,6000,8000,9000,14000,0,11,13953,0,0,0,0,0,2,0,0,0,0,0,0,0,'Scarlet Judge - In Combat - Cast ''Holy Strike''');

-- ---------- Burning Steppes, Searing Gorge

-- Hematos (8976): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417024);
DELETE FROM `creature` WHERE `guid` IN (417024) AND `id`=8976;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417024,8976,0,46,46,1,0,1,169,0,-1,0,0,-8228.6,-1328.3,144.99,2.1,28800,10,0,1,0,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=8976;

-- Gruklash (8979): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417025);
DELETE FROM `creature` WHERE `guid` IN (417025) AND `id`=8979;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417025,8979,0,46,5653,1,0,1,169,0,-1,0,1,-7758.2,-1517.4,131.93,4.2,28800,8,0,1,0,1);
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=8979 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8979,0,2,0,9,0,100,0,0,5,10000,14000,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,'Gruklash - Within 0-5 Range - Cast ''Pummel''');

-- Terrorspark (10078): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417026);
DELETE FROM `creature` WHERE `guid` IN (417026) AND `id`=10078;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417026,10078,0,46,250,1,0,1,169,0,-1,0,0,-7724.6,-2229.7,135.5,4.9,28800,8,0,1,0,1);
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=10078 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10078,0,1,0,0,0,100,0,0,0,3400,4700,0,11,79938,64,0,0,0,0,2,0,0,0,0,0,0,0,'Terrorspark - In Combat - Cast ''Incinerate''');

-- Volchan (10119): one documented place, walks his way
DELETE FROM `creature_addon` WHERE `guid` IN (417027);
DELETE FROM `creature` WHERE `guid` IN (417027) AND `id`=10119;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417027,10119,0,46,254,1,0,1,169,0,-1,0,0,-7847,-1057,123.35,1.57,28800,0,0,1,0,2);
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`visibilityDistanceType`) VALUES (417027,101190,0);
DELETE FROM `waypoint_data` WHERE `id`=101190;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`velocity`,`delay`,`smoothTransition`,`move_type`) VALUES
(101190,1,-7847,-1180,123.9,0,0,0,0),
(101190,2,-7847,-1097,123.7,0,0,0,0),
(101190,3,-7847,-1057,123.35,0,0,0,0),
(101190,4,-7850.5,-1033.4,124.4,0,0,0,0),
(101190,5,-7850.6,-1001.4,122.6,0,0,0,0),
(101190,6,-7875.4,-975.3,123.1,0,0,0,0),
(101190,7,-7850.6,-1001.4,122.6,0,0,0,0),
(101190,8,-7850.5,-1033.4,124.4,0,0,0,0),
(101190,9,-7847,-1057,123.35,0,0,0,0),
(101190,10,-7847,-1097,123.7,0,0,0,0);

-- Hahk'Zor (9602): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417028);
DELETE FROM `creature` WHERE `guid` IN (417028) AND `id`=9602;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417028,9602,0,46,5655,1,0,1,169,0,-1,0,1,-7833.8,-2620.6,121.16,5.6,28800,8,0,1,0,1);

-- Smoldar (8278): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417029);
DELETE FROM `creature` WHERE `guid` IN (417029) AND `id`=8278;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417029,8278,0,51,1443,1,0,1,169,0,-1,0,0,-6653.3,-1402.8,144.42,4.9,28800,8,0,1,0,1);

-- Faulty War Golem (8279): 3 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417030,417031,417032);
DELETE FROM `creature` WHERE `guid` IN (417030,417031,417032) AND `id`=8279;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417030,8279,0,51,246,1,0,1,169,0,-1,0,0,-6909.2,-1559,242.8,5.6,47700,10,0,1,0,1),
(417031,8279,0,51,51,1,0,1,169,0,-1,0,0,-6989.5,-1603.7,242.19,0.6,47700,10,0,1,0,1),
(417032,8279,0,51,51,1,0,1,169,0,-1,0,0,-6864.6,-1688.4,250.34,1.9,47700,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417030,417031,417032);
DELETE FROM `pool_template` WHERE `entry`=417004;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417004,1,'Rare: Faulty War Golem (1 of 3)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417030,417004,0,'Faulty War Golem - place 1'),
(0,417031,417004,0,'Faulty War Golem - place 2'),
(0,417032,417004,0,'Faulty War Golem - place 3');

-- ---------- Loch Modan, Wetlands

-- Gazz the Loch-Hunter (44227): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417033);
DELETE FROM `creature` WHERE `guid` IN (417033) AND `id`=44227;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417033,44227,0,11,1020,1,0,1,169,0,-1,0,1,-3730,-2928.7,11.41,0.7,28800,8,0,1,0,1);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44227;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=44227 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44227,0,0,0,11,0,100,1,0,0,0,0,0,11,8852,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gazz the Loch-Hunter - On Respawn - Cast ''Moss Hide'' (No Repeat)'),
(44227,0,1,0,4,0,100,1,0,0,0,0,0,11,82742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gazz the Loch-Hunter - On Aggro - Cast ''Impaling Pull'' (No Repeat)');

-- Sludginn (14433): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417034);
DELETE FROM `creature` WHERE `guid` IN (417034) AND `id`=14433;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417034,14433,0,11,309,1,0,1,169,0,-1,0,0,-2828.35,-2225.1,-0.65,4.2,28800,6,0,1,0,1);

-- ---------- Badlands

-- Anathemus (2754): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417035);
DELETE FROM `creature` WHERE `guid` IN (417035) AND `id`=2754;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417035,2754,0,3,3,1,0,1,169,0,-1,0,1,-7208.5,-2129.3,316.53,0,28800,10,0,1,0,1);

-- Shadowforge Commander (2744): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417036);
DELETE FROM `creature` WHERE `guid` IN (417036) AND `id`=2744;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417036,2744,0,3,338,1,0,1,169,0,-1,0,1,-6355,-3120,284.5,5.6,28800,5,0,1,0,1);

-- Zaricotl (2931): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417037,417038);
DELETE FROM `creature` WHERE `guid` IN (417037,417038) AND `id`=2931;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417037,2931,0,3,3,1,0,1,169,0,-1,0,0,-6828,-3529.6,242.56,4.2,28800,10,0,1,0,1),
(417038,2931,0,3,3,1,0,1,169,0,-1,0,0,-6717.5,-3597.2,241.95,5.5,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417037,417038);
DELETE FROM `pool_template` WHERE `entry`=417005;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417005,1,'Rare: Zaricotl (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417037,417005,0,'Zaricotl - place 1'),
(0,417038,417005,0,'Zaricotl - place 2');

-- Broken Tooth (2850): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417039);
DELETE FROM `creature` WHERE `guid` IN (417039) AND `id`=2850;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417039,2850,0,3,5564,1,0,1,169,0,-1,0,0,-7098,-2589.9,272.68,4.2,28800,10,0,1,0,1);

-- ---------- Stormwind City, Duskwood, Dun Morogh

-- Sewer Beast (3581): 11 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417040,417041,417042,417043,417044,417045,417046,417047,417048,417049,417050);
DELETE FROM `creature` WHERE `guid` IN (417040,417041,417042,417043,417044,417045,417046,417047,417048,417049,417050) AND `id`=3581;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417040,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8848.4,968.8,89.5,5.6,28800,15,0,1,0,1),
(417041,3581,0,1519,5409,1,0,1,169,0,-1,0,0,-8690.8,906.3,88.9,0.6,28800,15,0,1,0,1),
(417042,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8781.2,888.9,88.2,1.9,28800,15,0,1,0,1),
(417043,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8746.4,798.6,94.4,3.2,28800,15,0,1,0,1),
(417044,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8813.6,763.8,94.2,4.5,28800,15,0,1,0,1),
(417045,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8876.2,739.5,94.2,5.8,28800,15,0,1,0,1),
(417046,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8473.1,718.6,94.2,0.8,28800,15,0,1,0,1),
(417047,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8535.6,676.9,94.9,2.1,28800,15,0,1,0,1),
(417048,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8616.7,562.3,94.2,3.4,28800,15,0,1,0,1),
(417049,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8700.1,558.8,94.2,4.7,28800,15,0,1,0,1),
(417050,3581,0,1519,5390,1,0,1,169,0,-1,0,0,-8760.3,506.7,94.2,6,28800,15,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417040,417041,417042,417043,417044,417045,417046,417047,417048,417049,417050);
DELETE FROM `pool_template` WHERE `entry`=417006;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417006,1,'Rare: Sewer Beast (1 of 11)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417040,417006,0,'Sewer Beast - place 1'),
(0,417041,417006,0,'Sewer Beast - place 2'),
(0,417042,417006,0,'Sewer Beast - place 3'),
(0,417043,417006,0,'Sewer Beast - place 4'),
(0,417044,417006,0,'Sewer Beast - place 5'),
(0,417045,417006,0,'Sewer Beast - place 6'),
(0,417046,417006,0,'Sewer Beast - place 7'),
(0,417047,417006,0,'Sewer Beast - place 8'),
(0,417048,417006,0,'Sewer Beast - place 9'),
(0,417049,417006,0,'Sewer Beast - place 10'),
(0,417050,417006,0,'Sewer Beast - place 11');

-- Lupos (521): 4 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417051,417052,417053,417054);
DELETE FROM `creature` WHERE `guid` IN (417051,417052,417053,417054) AND `id`=521;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417051,521,0,10,799,1,0,1,169,0,-1,0,0,-10058.7,-765.1,35.87,5.6,18000,10,0,1,0,1),
(417052,521,0,10,799,1,0,1,169,0,-1,0,0,-10065.9,-905.5,34.7,0.6,18000,10,0,1,0,1),
(417053,521,0,10,242,1,0,1,169,0,-1,0,0,-10220.7,-997.3,33.68,1.9,18000,10,0,1,0,1),
(417054,521,0,10,242,1,0,1,169,0,-1,0,0,-10130.7,-1056.7,32.36,3.2,18000,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417051,417052,417053,417054);
DELETE FROM `pool_template` WHERE `entry`=417007;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417007,1,'Rare: Lupos (1 of 4)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417051,417007,0,'Lupos - place 1'),
(0,417052,417007,0,'Lupos - place 2'),
(0,417053,417007,0,'Lupos - place 3'),
(0,417054,417007,0,'Lupos - place 4');

-- Gibblewilt (8503): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417055);
DELETE FROM `creature` WHERE `guid` IN (417055) AND `id`=8503;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417055,8503,0,1,5178,1,0,1,169,0,-1,0,1,-5280.1,462.4,383.23,4.9,3900,8,0,1,0,1);

-- ---------- Blasted Lands

-- Ravage (8300): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417056);
DELETE FROM `creature` WHERE `guid` IN (417056) AND `id`=8300;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417056,8300,0,4,4,1,0,1,169,0,-1,0,0,-11437.9,-2966.4,4.06,1.4,28800,10,0,1,0,1);

-- Teremus the Devourer (7846): one documented place, flies round the crater
DELETE FROM `creature_addon` WHERE `guid` IN (417057);
DELETE FROM `creature` WHERE `guid` IN (417057) AND `id`=7846;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417057,7846,0,4,72,1,0,1,169,0,-1,0,0,-11813.9,-3068.9,30,0,28800,0,0,1,0,3);
INSERT INTO `creature_addon` (`guid`,`cyclicSplinePathId`,`visibilityDistanceType`) VALUES (417057,78460,3);
DELETE FROM `waypoint_data` WHERE `id`=78460;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`velocity`,`delay`,`smoothTransition`,`move_type`) VALUES
(78460,1,-11813.9,-3068.9,30,8,0,0,1),
(78460,2,-11770,-3065,33,8,0,0,1),
(78460,3,-11725,-3085,36,8,0,0,1),
(78460,4,-11690,-3120,36,8,0,0,1),
(78460,5,-11682.1,-3142.2,35,8,0,0,1),
(78460,6,-11682,-3190,33,8,0,0,1),
(78460,7,-11705,-3235,31,8,0,0,1),
(78460,8,-11745,-3275,27,8,0,0,1),
(78460,9,-11795,-3295,20,8,0,0,1),
(78460,10,-11845,-3288,8,8,0,0,1),
(78460,11,-11887.2,-3259.4,2,8,0,0,1),
(78460,12,-11880,-3215,0,8,0,0,1),
(78460,13,-11868,-3165,2,8,0,0,1),
(78460,14,-11850,-3115,18,8,0,0,1);
DELETE FROM `creature_template_movement` WHERE `CreatureId`=7846;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`) VALUES (7846,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=7846;

-- Spiteflayer (8299): 4 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417058,417059,417060,417061);
DELETE FROM `creature` WHERE `guid` IN (417058,417059,417060,417061) AND `id`=8299;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417058,8299,0,4,5078,1,0,1,169,0,-1,0,0,-12614.8,-3127.6,1.57,0.7,28800,10,0,1,0,1),
(417059,8299,0,4,4,1,0,1,169,0,-1,0,0,-11447.7,-3369.3,8.47,2,28800,10,0,1,0,1),
(417060,8299,0,4,72,1,0,1,169,0,-1,0,0,-11584.4,-3435.2,16.53,3.3,28800,10,0,1,0,1),
(417061,8299,0,4,5077,1,0,1,169,0,-1,0,0,-11428.1,-3552.4,13.58,4.6,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417058,417059,417060,417061);
DELETE FROM `pool_template` WHERE `entry`=417008;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417008,1,'Rare: Spiteflayer (1 of 4)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417058,417008,0,'Spiteflayer - place 1'),
(0,417059,417008,0,'Spiteflayer - place 2'),
(0,417060,417008,0,'Spiteflayer - place 3'),
(0,417061,417008,0,'Spiteflayer - place 4');
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=8299 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8299,0,2,0,0,0,100,0,3500,4500,60000,65000,0,11,84497,0,0,0,0,0,2,0,0,0,0,0,0,0,'Spiteflayer - In Combat - Cast ''Feltaint''');

-- Mordak Nightbender (45257): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417062);
DELETE FROM `creature` WHERE `guid` IN (417062) AND `id`=45257;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417062,45257,0,4,1440,1,0,1,169,0,-1,0,1,-11296.3,-3405.9,7.47,3.5,28800,8,0,1,0,1);

-- Grunter (8303): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417063);
DELETE FROM `creature` WHERE `guid` IN (417063) AND `id`=8303;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417063,8303,0,4,4,1,0,1,169,0,-1,0,0,-11520.9,-3186.2,8.78,3.5,28800,10,0,1,0,1);

-- Mojo the Twisted (8296): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417064);
DELETE FROM `creature` WHERE `guid` IN (417064) AND `id`=8296;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417064,8296,0,4,2517,1,0,1,169,0,-1,0,1,-11223,-2893,7.75,4.9,28800,7,0,1,0,1);

-- Dreadscorn (8304): one documented place, walks his way
DELETE FROM `creature_addon` WHERE `guid` IN (417065);
DELETE FROM `creature` WHERE `guid` IN (417065) AND `id`=8304;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417065,8304,0,4,1441,1,0,1,169,0,-1,0,1,-11267,-2541.6,89.93,3.2,28800,0,0,1,0,2);
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`visibilityDistanceType`) VALUES (417065,83040,0);
DELETE FROM `waypoint_data` WHERE `id`=83040;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`velocity`,`delay`,`smoothTransition`,`move_type`) VALUES
(83040,1,-11267,-2541.6,89.93,0,0,0,0),
(83040,2,-11322,-2546,89.98,0,0,0,0),
(83040,3,-11331,-2546,89.15,0,0,0,0),
(83040,4,-11365,-2554,81.08,0,0,0,0),
(83040,5,-11440,-2620,39.67,0,0,0,0),
(83040,6,-11465,-2668,12.57,0,0,0,0),
(83040,7,-11485,-2687,6.42,0,0,0,0),
(83040,8,-11465,-2668,12.57,0,0,0,0),
(83040,9,-11440,-2620,39.67,0,0,0,0),
(83040,10,-11365,-2554,81.08,0,0,0,0),
(83040,11,-11331,-2546,89.15,0,0,0,0),
(83040,12,-11322,-2546,89.98,0,0,0,0);

-- ---------- Tanaris, Thousand Needles

-- Omgorn the Lost (8201): 3 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417066,417067,417068);
DELETE FROM `creature` WHERE `guid` IN (417066,417067,417068) AND `id`=8201;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417066,8201,1,440,983,1,0,1,169,0,-1,0,1,-8502,-2788.8,12.58,1.4,28800,8,0,1,0,1),
(417067,8201,1,440,983,1,0,1,169,0,-1,0,1,-8223.1,-2904.2,18.89,2.7,28800,8,0,1,0,1),
(417068,8201,1,440,440,1,0,1,169,0,-1,0,1,-8415.4,-3279.3,9.42,4,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417066,417067,417068);
DELETE FROM `pool_template` WHERE `entry`=417009;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417009,1,'Rare: Omgorn the Lost (1 of 3)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417066,417009,0,'Omgorn the Lost - place 1'),
(0,417067,417009,0,'Omgorn the Lost - place 2'),
(0,417068,417009,0,'Omgorn the Lost - place 3');

-- Aquementas the Unchained (44761): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417069);
DELETE FROM `creature` WHERE `guid` IN (417069) AND `id`=44761;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417069,44761,1,440,1336,1,0,1,169,0,-1,0,0,-8175,-5068,16.05,2.8,28800,8,0,1,0,1);
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=44761 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44761,0,3,0,0,0,100,0,4000,7000,17000,20000,0,11,79831,0,0,0,0,0,2,0,0,0,0,0,0,0,'Aquementas the Unchained - In Combat - Cast ''Wave Crash''');

-- Haarka the Ravenous (8205): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417070);
DELETE FROM `creature` WHERE `guid` IN (417070) AND `id`=8205;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417070,8205,1,440,981,1,0,1,169,0,-1,0,0,-9050.1,-4130.3,-28.05,4.2,28800,8,0,1,0,1);

-- ---------- Un'Goro Crater

-- Gruff (6583): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417071);
DELETE FROM `creature` WHERE `guid` IN (417071) AND `id`=6583;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417071,6583,1,490,539,1,0,1,169,0,-1,0,0,-7895.6,-643.3,-259.08,2.8,28800,8,0,1,0,1);

-- King Mosh (6584): 5 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417072,417073,417074,417075,417076);
DELETE FROM `creature` WHERE `guid` IN (417072,417073,417074,417075,417076) AND `id`=6584;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417072,6584,1,490,4884,1,0,1,169,0,-1,0,0,-6859.6,-517.5,-273.14,3.5,28800,10,0,1,0,1),
(417073,6584,1,490,543,1,0,1,169,0,-1,0,0,-7061.9,-532.3,-275.73,4.8,28800,10,0,1,0,1),
(417074,6584,1,490,4884,1,0,1,169,0,-1,0,0,-6716.5,-621.1,-272.2,6.1,28800,10,0,1,0,1),
(417075,6584,1,490,4884,1,0,1,169,0,-1,0,0,-6864.5,-739.5,-272.32,1.1,28800,10,0,1,0,1),
(417076,6584,1,490,4884,1,0,1,169,0,-1,0,0,-6736.3,-813.5,-272.11,2.4,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417072,417073,417074,417075,417076);
DELETE FROM `pool_template` WHERE `entry`=417010;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417010,1,'Rare: King Mosh (1 of 5)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417072,417010,0,'King Mosh - place 1'),
(0,417073,417010,0,'King Mosh - place 2'),
(0,417074,417010,0,'King Mosh - place 3'),
(0,417075,417010,0,'King Mosh - place 4'),
(0,417076,417010,0,'King Mosh - place 5');
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=6584 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6584,0,3,0,2,0,100,1,0,30,0,0,0,11,79871,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Mosh - Between 0-30% Health - Cast ''Recklessness'' (No Repeat)');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=6584;

-- Ravasaur Matriarch (6581): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417077,417078);
DELETE FROM `creature` WHERE `guid` IN (417077,417078) AND `id`=6581;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417077,6581,1,490,1942,1,0,1,169,0,-1,0,0,-7752.5,-1701.5,-271.99,1.4,21600,10,0,1,0,1),
(417078,6581,1,490,1942,1,0,1,169,0,-1,0,0,-7634.1,-1908.7,-267.75,2.7,21600,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417077,417078);
DELETE FROM `pool_template` WHERE `entry`=417011;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417011,1,'Rare: Ravasaur Matriarch (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417077,417011,0,'Ravasaur Matriarch - place 1'),
(0,417078,417011,0,'Ravasaur Matriarch - place 2');

-- ---------- Dustwallow Marsh, Southern Barrens

-- Krkk'kx (4132): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417079);
DELETE FROM `creature` WHERE `guid` IN (417079) AND `id`=4132;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417079,4132,1,400,5591,1,0,1,169,0,-1,0,0,-6471.7,-3513.3,-70.04,0.7,28800,8,0,1,0,1);

-- The Rot (14235): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417080,417081);
DELETE FROM `creature` WHERE `guid` IN (417080,417081) AND `id`=14235;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417080,14235,1,15,2302,1,0,1,169,0,-1,0,0,-3790.3,-3621,37.5,4.2,28800,8,0,1,0,1),
(417081,14235,1,15,501,1,0,1,169,0,-1,0,0,-4098.3,-3673.5,43.84,5.5,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417080,417081);
DELETE FROM `pool_template` WHERE `entry`=417012;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417012,1,'Rare: The Rot (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417080,417012,0,'The Rot - place 1'),
(0,417081,417012,0,'The Rot - place 2');

-- Ripscale (14233): 4 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417082,417083,417084,417085);
DELETE FROM `creature` WHERE `guid` IN (417082,417083,417084,417085) AND `id`=14233;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417082,14233,1,15,2302,1,0,1,169,0,-1,0,0,-3790.3,-2938.5,28.59,2.8,28800,8,0,1,0,1),
(417083,14233,1,15,2302,1,0,1,169,0,-1,0,0,-3979.3,-3180,30.54,4.1,28800,8,0,1,0,1),
(417084,14233,1,15,2302,1,0,1,169,0,-1,0,0,-3783.3,-3274.5,28.73,5.4,28800,8,0,1,0,1),
(417085,14233,1,15,2302,1,0,1,169,0,-1,0,0,-4042.3,-3558,28.52,0.4,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417082,417083,417084,417085);
DELETE FROM `pool_template` WHERE `entry`=417013;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417013,1,'Rare: Ripscale (1 of 4)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417082,417013,0,'Ripscale - place 1'),
(0,417083,417013,0,'Ripscale - place 2'),
(0,417084,417013,0,'Ripscale - place 3'),
(0,417085,417013,0,'Ripscale - place 4');

-- Brimgore (4339): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417086);
DELETE FROM `creature` WHERE `guid` IN (417086) AND `id`=4339;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417086,4339,1,15,511,1,0,1,169,0,-1,0,0,-4679.3,-3600,53.72,0.7,28800,8,0,1,0,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=4339;

-- Heggin Stonewhisker (5847): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417087);
DELETE FROM `creature` WHERE `guid` IN (417087) AND `id`=5847;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417087,5847,1,4709,4946,1,0,1,169,0,-1,0,1,-4164.3,-2127.6,70.4,4.2,18000,5,0,1,0,1);

-- ---------- Durotar, Northern Barrens

-- Captain Flat Tusk (5824): 3 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417088,417089,417090);
DELETE FROM `creature` WHERE `guid` IN (417088,417089,417090) AND `id`=5824;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417088,5824,1,14,4981,1,0,1,169,0,-1,0,1,-81.1,-4003.5,20.75,0.7,28800,8,0,1,0,1),
(417089,5824,1,14,4981,1,0,1,169,0,-1,0,1,447.7,-4204.4,28.02,2,28800,8,0,1,0,1),
(417090,5824,1,14,816,1,0,1,169,0,-1,0,1,24.7,-4320.7,43.53,3.3,28800,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417088,417089,417090);
DELETE FROM `pool_template` WHERE `entry`=417014;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417014,1,'Rare: Captain Flat Tusk (1 of 3)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417088,417014,0,'Captain Flat Tusk - place 1'),
(0,417089,417014,0,'Captain Flat Tusk - place 2'),
(0,417090,417014,0,'Captain Flat Tusk - place 3');
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=5824 AND `source_type`=0 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5824,0,4,0,2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Flat Tusk - Between 0-30% Health - Cast ''Enrage'' (No Repeat)');

-- Brokespear (5838): 3 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417091,417092,417093);
DELETE FROM `creature` WHERE `guid` IN (417091,417092,417093) AND `id`=5838;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417091,5838,1,17,17,1,0,1,169,0,-1,0,1,-1384.8,-2751.3,92.17,4.2,9000,8,0,1,0,1),
(417092,5838,1,17,17,1,0,1,169,0,-1,0,1,-1093.7,-2797.2,91.73,5.5,9000,8,0,1,0,1),
(417093,5838,1,17,388,1,0,1,169,0,-1,0,1,-1331.2,-3119,91.67,0.5,9000,8,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417091,417092,417093);
DELETE FROM `pool_template` WHERE `entry`=417015;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417015,1,'Rare: Brokespear (1 of 3)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417091,417015,0,'Brokespear - place 1'),
(0,417092,417015,0,'Brokespear - place 2'),
(0,417093,417015,0,'Brokespear - place 3');

-- ---------- Felwood, Winterspring, Darkshore

-- Dessecus (7104): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417094);
DELETE FROM `creature` WHERE `guid` IN (417094) AND `id`=7104;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417094,7104,1,361,1768,1,0,1,169,0,-1,0,0,6453.4,-1706.2,418.23,2.1,28800,8,0,1,0,1);

-- Grizzle Snowpaw (10199): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417095);
DELETE FROM `creature` WHERE `guid` IN (417095) AND `id`=10199;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417095,10199,1,618,2244,1,0,1,169,0,-1,0,0,6735.6,-5198.3,758.95,1.4,28800,8,0,1,0,1);

-- Mezzir the Howler (10197): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417096);
DELETE FROM `creature` WHERE `guid` IN (417096) AND `id`=10197;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417096,10197,1,618,2246,1,0,1,169,0,-1,0,0,6678.1,-2480,537.28,0,28800,8,0,1,0,1);

-- Azurous (10202): 6 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417097,417098,417099,417100,417101,417102);
DELETE FROM `creature` WHERE `guid` IN (417097,417098,417099,417100,417101,417102) AND `id`=10202;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417097,10202,1,618,2252,1,0,1,169,0,-1,0,0,6358.4,-4202,713.02,3.5,28800,10,0,1,0,1),
(417098,10202,1,618,618,1,0,1,169,0,-1,0,0,6456.8,-4521.8,725.52,4.8,28800,10,0,1,0,1),
(417099,10202,1,618,618,1,0,1,169,0,-1,0,0,7703.1,-4546.4,655.01,6.1,28800,10,0,1,0,1),
(417100,10202,1,618,618,1,0,1,169,0,-1,0,0,6563.4,-4829.3,703.96,1.1,28800,10,0,1,0,1),
(417101,10202,1,618,2247,1,0,1,169,0,-1,0,0,6112.4,-5013.8,790.52,2.4,28800,10,0,1,0,1),
(417102,10202,1,618,2247,1,0,1,169,0,-1,0,0,6333.8,-5050.7,761.46,3.7,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417097,417098,417099,417100,417101,417102);
DELETE FROM `pool_template` WHERE `entry`=417016;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417016,1,'Rare: Azurous (1 of 6)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417097,417016,0,'Azurous - place 1'),
(0,417098,417016,0,'Azurous - place 2'),
(0,417099,417016,0,'Azurous - place 3'),
(0,417100,417016,0,'Azurous - place 4'),
(0,417101,417016,0,'Azurous - place 5'),
(0,417102,417016,0,'Azurous - place 6');

-- Rak'shiri (10200): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417103);
DELETE FROM `creature` WHERE `guid` IN (417103) AND `id`=10200;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417103,10200,1,618,2241,1,0,1,169,0,-1,0,0,7990.1,-3882.2,687.02,2.1,28800,10,0,1,0,1);

-- Licillin (2191): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417104);
DELETE FROM `creature` WHERE `guid` IN (417104) AND `id`=2191;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417104,2191,1,148,4661,1,0,1,169,0,-1,0,1,6809.1,-681.1,64.88,2.8,9000,5,0,1,0,1);

-- ---------- Silithus, Feralas

-- Setis (14471): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417105);
DELETE FROM `creature` WHERE `guid` IN (417105) AND `id`=14471;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417105,14471,1,1377,2737,1,0,1,169,0,-1,0,0,-8097.5,1522.3,2.61,0,108000,0,0,1,0,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14471;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=14471 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14471,0,0,0,0,0,100,0,8000,12000,18000,25000,0,11,10887,0,0,0,0,0,2,0,0,0,0,0,0,0,'Setis - In Combat - Cast ''Crowd Pummel'''),
(14471,0,1,0,9,0,100,0,0,8,18000,22000,0,11,81500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Setis - Within 0-8 Range - Cast ''War Stomp''');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=14471;

-- Grubthor (14477): 4 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417106,417107,417108,417109);
DELETE FROM `creature` WHERE `guid` IN (417106,417107,417108,417109) AND `id`=14477;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417106,14477,1,1377,1377,1,0,1,169,0,-1,0,0,-7843.1,1627.8,3.47,3.5,28800,10,0,1,0,1),
(417107,14477,1,1377,1377,1,0,1,169,0,-1,0,0,-7642.8,1351.9,-0.07,4.8,28800,10,0,1,0,1),
(417108,14477,1,1377,1377,1,0,1,169,0,-1,0,0,-7843.1,1027.2,2.39,6.1,28800,10,0,1,0,1),
(417109,14477,1,1377,1377,1,0,1,169,0,-1,0,0,-7588.7,978.5,1.37,1.1,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417106,417107,417108,417109);
DELETE FROM `pool_template` WHERE `entry`=417017;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417017,1,'Rare: Grubthor (1 of 4)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417106,417017,0,'Grubthor - place 1'),
(0,417107,417017,0,'Grubthor - place 2'),
(0,417108,417017,0,'Grubthor - place 3'),
(0,417109,417017,0,'Grubthor - place 4');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14477;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=14477 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14477,0,0,0,0,0,100,0,6300,15800,10800,24200,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,'Grubthor - In Combat - Cast ''Trample''');

-- Prince Lakma (54533): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417110);
DELETE FROM `creature` WHERE `guid` IN (417110) AND `id`=54533;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417110,54533,1,1377,1377,1,0,1,169,0,-1,0,0,-6138.1,2179.8,117,1.4,28800,15,0,1,0,1);
DELETE FROM `creature_template_movement` WHERE `CreatureId`=54533;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`) VALUES (54533,1);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=54533;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=54533 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54533,0,0,0,1,0,100,0,500,1000,600000,600000,0,11,19514,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prince Lakma - Out of Combat - Cast ''Lightning Shield'''),
(54533,0,1,0,0,0,100,0,4000,6000,9000,13000,0,11,59963,0,0,0,0,0,2,0,0,0,0,0,0,0,'Prince Lakma - In Combat - Cast ''Lightning Breath'''),
(54533,0,2,0,2,0,100,0,0,40,20000,25000,0,11,81173,0,0,0,0,0,1,0,0,0,0,0,0,0,'Prince Lakma - Between 0-40% Health - Cast ''Frenzy''');

-- Mordei the Earthrender (43488): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417111);
DELETE FROM `creature` WHERE `guid` IN (417111) AND `id`=43488;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417111,43488,1,357,1119,1,0,1,169,0,-1,0,1,-3793.7,2022.3,75.79,0,28800,10,0,1,0,1);

-- Mushgog (11447): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417112,417113);
DELETE FROM `creature` WHERE `guid` IN (417112,417113) AND `id`=11447;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417112,11447,1,357,2519,1,0,1,169,0,-1,0,0,-5016.9,646.2,35.04,5.6,28800,10,0,1,0,1),
(417113,11447,1,357,2519,1,0,1,169,0,-1,0,0,-5257.9,590.6,58.79,0.6,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417112,417113);
DELETE FROM `pool_template` WHERE `entry`=417018;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417018,1,'Rare: Mushgog (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417112,417018,0,'Mushgog - place 1'),
(0,417113,417018,0,'Mushgog - place 2');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=11447;

-- Antilus the Soarer (5347): 2 documented places, one of them at a time
DELETE FROM `creature_addon` WHERE `guid` IN (417114,417115);
DELETE FROM `creature` WHERE `guid` IN (417114,417115) AND `id`=5347;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417114,5347,1,357,1106,1,0,1,169,0,-1,0,0,-5628.5,1716.5,86.09,0.7,28800,10,0,1,0,1),
(417115,5347,1,357,1106,1,0,1,169,0,-1,0,0,-5387.6,1674.8,51.03,2,28800,10,0,1,0,1);
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (417114,417115);
DELETE FROM `pool_template` WHERE `entry`=417019;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (417019,1,'Rare: Antilus the Soarer (1 of 2)');
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,417114,417019,0,'Antilus the Soarer - place 1'),
(0,417115,417019,0,'Antilus the Soarer - place 2');
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=5347 AND `source_type`=0 AND `id` IN (1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5347,0,1,0,0,0,100,0,5000,7000,12000,13000,0,11,81181,0,0,0,0,0,2,0,0,0,0,0,0,0,'Antilus the Soarer - In Combat - Cast ''Air Blast'''),
(5347,0,2,0,2,0,100,0,0,55,22000,27000,0,11,81179,0,0,0,0,0,1,0,0,0,0,0,0,0,'Antilus the Soarer - Between 0-55% Health - Cast ''Featherlight'''),
(5347,0,3,0,0,0,100,0,3000,11000,17000,19000,0,11,32914,0,0,0,0,0,2,0,0,0,0,0,0,0,'Antilus the Soarer - In Combat - Cast ''Wing Buffet''');

-- The Razza (11497): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417116);
DELETE FROM `creature` WHERE `guid` IN (417116) AND `id`=11497;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417116,11497,1,357,1137,1,0,1,169,0,-1,0,0,-4617,-406,139,2.8,28800,15,0,1,0,1);
DELETE FROM `creature_template_movement` WHERE `CreatureId`=11497;
INSERT INTO `creature_template_movement` (`CreatureId`,`GravityInitiallyDisabled`) VALUES (11497,1);
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=11497;

-- ---------- Terokkar Forest

-- Hawkbane (21724): one documented place
DELETE FROM `creature_addon` WHERE `guid` IN (417117);
DELETE FROM `creature` WHERE `guid` IN (417117) AND `id`=21724;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(417117,21724,530,3519,3977,1,0,1,169,0,-1,0,0,-3923.2,2968.5,359.19,4.9,28800,8,0,1,0,1);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=21724;
-- documented skills that were missing
DELETE FROM `smart_scripts` WHERE `entryorguid`=21724 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(21724,0,0,0,0,0,100,0,5000,9000,16000,19000,0,11,33912,0,0,0,0,0,2,0,0,0,0,0,0,0,'Hawkbane - In Combat - Cast ''Rip''');
-- not elite any more since 4.0.3a: melee damage like the other rares instead of the old elite value (estimate)
UPDATE `creature_template` SET `DamageModifier`=1 WHERE `entry`=21724;
