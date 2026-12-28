-- Special rare creatures of Cataclysm: places, pools, respawn times and skills like in the original
-- Skarr and Karkin: one of the two at one of two places on the floating rocks at Fireplume Peak, one timer (2-12 hours)
DELETE FROM `creature` WHERE `guid`=416850;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416850,50815,861,5733,5748,1,0,1,169,0,-1,1287.7,540.8,67.96,3.1,25200,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416851;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416851,50815,861,5733,5740,1,0,1,169,0,-1,1425.9,495.6,73.89,3.1,25200,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416852;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416852,50959,861,5733,5748,1,0,1,169,0,-1,1287.7,540.8,67.96,3.1,25200,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416853;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416853,50959,861,5733,5740,1,0,1,169,0,-1,1425.9,495.6,73.89,3.1,25200,0,1,0,0);
DELETE FROM `pool_template` WHERE `entry`=416300;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416300,1,'Molten Front - Skarr / Karkin (1 of 4)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416850,416851,416852,416853);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416850,416300,0,'Skarr - west rock'),
(0,416851,416300,0,'Skarr - east rock'),
(0,416852,416300,0,'Karkin - west rock'),
(0,416853,416300,0,'Karkin - east rock');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50815;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50815;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50815,0,0,0,0,0,100,0,0,0,3300,3800,0,11,21402,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skarr - In Combat - Cast ''Fireball'''),
(50815,0,1,0,31,0,100,0,21402,0,0,0,0,11,100093,2,0,0,0,0,1,0,0,0,0,0,0,0,'Skarr - On Target Hit By ''Fireball'' - Cast ''Fire It Up!'''),
(50815,0,2,0,8,0,100,0,1515,0,0,0,0,11,100095,1,0,0,0,0,1,0,0,0,0,0,0,0,'Skarr - On Spellhit ''Tame Beast'' - Cast ''Fieroclast Barrage''');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50959;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50959;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50959,0,0,0,0,0,100,0,0,0,3300,3800,0,11,21402,0,0,0,0,0,2,0,0,0,0,0,0,0,'Karkin - In Combat - Cast ''Fireball'''),
(50959,0,1,0,31,0,100,0,21402,0,0,0,0,11,100093,2,0,0,0,0,1,0,0,0,0,0,0,0,'Karkin - On Target Hit By ''Fireball'' - Cast ''Fire It Up!'''),
(50959,0,2,0,8,0,100,0,1515,0,0,0,0,11,100095,1,0,0,0,0,1,0,0,0,0,0,0,0,'Karkin - On Spellhit ''Tame Beast'' - Cast ''Fieroclast Barrage''');

-- Deth'tilac behind the Forlorn Spire (6-17 hours)
DELETE FROM `creature` WHERE `guid`=416854;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416854,54322,861,5733,5742,1,0,1,169,0,-1,1138.5,124.4,72.75,1.2,41400,8,1,0,1);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_dethtilac' WHERE `entry`=54322;

-- Kirix runs to and fro very fast south of Fireplume Peak (6-17 hours)
DELETE FROM `creature` WHERE `guid`=416855;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416855,54323,861,5733,5745,1,0,1,169,0,-1,1154.4,633.6,61.96,5.9,41400,0,1,0,2);
DELETE FROM `waypoint_data` WHERE `id`=543230;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(543230,0,1154.4,633.6,61.96,0,14,0,0,1,0,100,0),
(543230,1,1222.7,612.1,59.44,0,14,0,0,1,0,100,0),
(543230,2,1262.6,566.9,59.51,0,14,0,0,1,0,100,0),
(543230,3,1256.0,505.1,61.01,0,14,0,0,1,0,100,0),
(543230,4,1262.6,566.9,59.51,0,14,0,0,1,0,100,0),
(543230,5,1222.7,612.1,59.44,0,14,0,0,1,0,100,0),
(543230,6,1154.4,633.6,61.96,0,14,0,0,1,0,100,0),
(543230,7,1118.57,568.37,60.57,0,14,0,0,1,0,100,0);
DELETE FROM `creature_addon` WHERE `guid`=416855;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`cyclicSplinePathId`,`AnimTier`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES (416855,543230,0,0,1,3,NULL);
UPDATE `creature_template` SET `lootid`=54323 WHERE `entry`=54323;
DELETE FROM `creature_loot_template` WHERE `Entry`=54323 AND `Item`=68055;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES (54323,68055,0,100,0,0,1,0,1,1,NULL);
UPDATE `creature_template` SET `mechanic_immune_mask`=550189951 WHERE `entry` IN (54321,54323);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54323;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54323;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54323,0,0,0,25,0,100,0,0,0,0,0,0,11,101491,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kirix - On Reset - Cast ''Toxic Presence'''),
(54323,0,1,0,4,0,100,0,0,0,0,0,0,11,101319,2,0,0,0,0,2,0,0,0,0,0,0,0,'Kirix - On Aggro - Cast ''Bouncing Charge'''),
(54323,0,2,0,0,0,100,0,1500,2000,10000,12000,0,11,101302,0,0,0,0,0,2,0,0,0,0,0,0,0,'Kirix - In Combat - Cast ''Magmatoxin'''),
(54323,0,3,0,0,0,100,0,500,500,9000,11000,0,11,101340,32,0,0,0,0,2,0,0,0,0,0,0,0,'Kirix - In Combat - Cast ''Suffocating Prey'''),
(54323,0,4,0,9,0,100,0,0,8,2500,3000,0,11,101575,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kirix - Within 0-8 Range - Cast ''Brimstone Cloud''');

-- Anthriss at the north eastern corner of the Magma Springs (6-17 hours)
DELETE FROM `creature` WHERE `guid`=416857;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416857,54338,861,5733,5740,1,0,1,169,0,-1,1371.9,314.7,22.46,3.9,41400,5,1,0,1);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54338;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54338;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54338,0,0,0,25,0,100,0,0,0,0,0,0,11,101489,2,0,0,0,0,1,0,0,0,0,0,0,0,'Anthriss - On Reset - Cast ''Web Master'''),
(54338,0,1,0,0,0,100,0,3000,5000,12000,15000,0,11,101413,0,0,0,0,0,2,0,0,0,0,0,0,0,'Anthriss - In Combat - Cast ''Searing Webs'''),
(54338,0,2,0,8,0,100,0,1515,0,0,0,0,11,101413,1,0,0,0,0,7,0,0,0,0,0,0,0,'Anthriss - On Spellhit ''Tame Beast'' - Cast ''Searing Webs''');

-- Ankha and Magria: one of the two walks and runs through the Regrowth, one timer (6-17 hours)
UPDATE `creature` SET `spawntimesecs`=41400, `MovementType`=2 WHERE `guid`=387904;
DELETE FROM `creature` WHERE `guid`=416856;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416856,54319,1,616,4861,1,0,1,425,0,-1,4746.58,-2232.58,1194.41,2.2386,41400,0,1,0,2);
DELETE FROM `waypoint_data` WHERE `id`=543180;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(543180,0,4746.6,-2232.6,1194.23,0,0,0,0,0,0,100,0),
(543180,1,4719.2,-2179.7,1195.93,0,0,0,0,1,0,100,0),
(543180,2,4724.9,-2153.8,1205.19,0,0,0,0,1,0,100,0),
(543180,3,4740.6,-2084.0,1221.81,0,0,0,0,0,0,100,0),
(543180,4,4724.9,-2153.8,1205.19,0,0,0,0,0,0,100,0),
(543180,5,4719.2,-2179.7,1195.93,0,0,0,0,1,0,100,0),
(543180,6,4746.6,-2232.6,1194.23,0,0,0,0,1,0,100,0),
(543180,7,4734.9,-2304.8,1187.1,0,0,0,0,0,0,100,0),
(543180,8,4709.5,-2376.2,1170.95,0,0,0,0,1,0,100,0),
(543180,9,4693.1,-2454.5,1153.1,0,0,0,0,1,0,100,0),
(543180,10,4672.6,-2525.6,1144.94,0,0,0,0,0,0,100,0),
(543180,11,4693.1,-2454.5,1153.1,0,0,0,0,0,0,100,0),
(543180,12,4709.5,-2376.2,1170.95,0,0,0,0,1,0,100,0),
(543180,13,4734.9,-2304.8,1187.1,0,0,0,0,1,0,100,0);
DELETE FROM `waypoint_data` WHERE `id`=543190;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(543190,0,4746.6,-2232.6,1194.23,0,0,0,0,0,0,100,0),
(543190,1,4719.2,-2179.7,1195.93,0,0,0,0,1,0,100,0),
(543190,2,4724.9,-2153.8,1205.19,0,0,0,0,1,0,100,0),
(543190,3,4740.6,-2084.0,1221.81,0,0,0,0,0,0,100,0),
(543190,4,4724.9,-2153.8,1205.19,0,0,0,0,0,0,100,0),
(543190,5,4719.2,-2179.7,1195.93,0,0,0,0,1,0,100,0),
(543190,6,4746.6,-2232.6,1194.23,0,0,0,0,1,0,100,0),
(543190,7,4734.9,-2304.8,1187.1,0,0,0,0,0,0,100,0),
(543190,8,4709.5,-2376.2,1170.95,0,0,0,0,1,0,100,0),
(543190,9,4693.1,-2454.5,1153.1,0,0,0,0,1,0,100,0),
(543190,10,4672.6,-2525.6,1144.94,0,0,0,0,0,0,100,0),
(543190,11,4693.1,-2454.5,1153.1,0,0,0,0,0,0,100,0),
(543190,12,4709.5,-2376.2,1170.95,0,0,0,0,1,0,100,0),
(543190,13,4734.9,-2304.8,1187.1,0,0,0,0,1,0,100,0);
DELETE FROM `creature_addon` WHERE `guid`=387904;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`cyclicSplinePathId`,`AnimTier`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES (387904,543180,0,0,1,0,'101630');
DELETE FROM `creature_addon` WHERE `guid`=416856;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`cyclicSplinePathId`,`AnimTier`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES (416856,543190,0,0,1,0,'101630');
DELETE FROM `pool_template` WHERE `entry`=416301;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416301,1,'Mount Hyjal, The Regrowth - Ankha / Magria (1 of 2)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (387904,416856);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,387904,416301,0,'Ankha'),
(0,416856,416301,0,'Magria');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54318;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54318;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54318,0,0,0,0,0,100,0,2000,3000,5000,7000,0,11,101631,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ankha - In Combat - Cast ''Spirit Claw''');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54319;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54319;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54319,0,0,0,0,0,100,0,2000,3000,5000,7000,0,11,101631,0,0,0,0,0,2,0,0,0,0,0,0,0,'Magria - In Combat - Cast ''Spirit Claw''');

-- Ban'thalos (6-18 hours) and Terrorpene (6-12 hours)
UPDATE `creature` SET `spawntimesecs`=43200 WHERE `guid`=387849;
UPDATE `creature` SET `spawntimesecs`=32400 WHERE `guid`=389234;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54320;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54320;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54320,0,0,0,0,0,100,0,2000,4000,9000,12000,0,11,101632,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ban''thalos - In Combat - Cast ''Harsh Moonlight''');

-- Solix and Skitterflame live on their energy; Skitterflame stands in the small lava pool south west of Fireplume Peak
UPDATE `creature` SET `position_x`=1318, `position_y`=694, `position_z`=87.05, `wander_distance`=0, `MovementType`=0 WHERE `guid`=475022;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_solix', `BaseAttackTime`=3000, `speed_run`=1 WHERE `entry`=54321;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_skitterflame' WHERE `entry`=54324;
DELETE FROM `spell_script_names` WHERE `spell_id`=101357 AND `ScriptName`='spell_molten_front_energy_loss';
DELETE FROM `spell_script_names` WHERE `spell_id`=101512 AND `ScriptName`='spell_molten_front_energy_loss';
DELETE FROM `spell_script_names` WHERE `spell_id`=101477 AND `ScriptName`='spell_molten_front_energy_loss';
DELETE FROM `spell_script_names` WHERE `spell_id`=101413 AND `ScriptName`='spell_anthriss_searing_webs';
DELETE FROM `spell_script_names` WHERE `spell_id`=101631 AND `ScriptName`='spell_regrowth_spirit_claw';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (101357,'spell_molten_front_energy_loss'), (101512,'spell_molten_front_energy_loss'), (101477,'spell_molten_front_energy_loss'), (101413,'spell_anthriss_searing_webs'), (101631,'spell_regrowth_spirit_claw');

-- Madexx: one of the five colours at one of seven places in Uldum (12-25 hours)
DELETE FROM `creature` WHERE `guid`=416858;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416858,50154,1,5034,0,1,0,1,169,0,-1,-8458.6,-296.0,211.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416859;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416859,51401,1,5034,0,1,0,1,169,0,-1,-8458.6,-296.0,211.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416860;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416860,51402,1,5034,0,1,0,1,169,0,-1,-8458.6,-296.0,211.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416861;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416861,51403,1,5034,0,1,0,1,169,0,-1,-8458.6,-296.0,211.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416862;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416862,51404,1,5034,0,1,0,1,169,0,-1,-8458.6,-296.0,211.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416863;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416863,50154,1,5034,0,1,0,1,169,0,-1,-8937.6,-320.7,149.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416864;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416864,51401,1,5034,0,1,0,1,169,0,-1,-8937.6,-320.7,149.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416865;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416865,51402,1,5034,0,1,0,1,169,0,-1,-8937.6,-320.7,149.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416866;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416866,51403,1,5034,0,1,0,1,169,0,-1,-8937.6,-320.7,149.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416867;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416867,51404,1,5034,0,1,0,1,169,0,-1,-8937.6,-320.7,149.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416868;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416868,50154,1,5034,0,1,0,1,169,0,-1,-8772.4,-518.9,178.7,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416869;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416869,51401,1,5034,0,1,0,1,169,0,-1,-8772.4,-518.9,178.7,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416870;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416870,51402,1,5034,0,1,0,1,169,0,-1,-8772.4,-518.9,178.7,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416871;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416871,51403,1,5034,0,1,0,1,169,0,-1,-8772.4,-518.9,178.7,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416872;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416872,51404,1,5034,0,1,0,1,169,0,-1,-8772.4,-518.9,178.7,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416873;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416873,50154,1,5034,0,1,0,1,169,0,-1,-8945.8,-642.8,155.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416874;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416874,51401,1,5034,0,1,0,1,169,0,-1,-8945.8,-642.8,155.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416875;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416875,51402,1,5034,0,1,0,1,169,0,-1,-8945.8,-642.8,155.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416876;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416876,51403,1,5034,0,1,0,1,169,0,-1,-8945.8,-642.8,155.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416877;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416877,51404,1,5034,0,1,0,1,169,0,-1,-8945.8,-642.8,155.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416878;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416878,50154,1,5034,0,1,0,1,169,0,-1,-8871.5,-673.8,170.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416879;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416879,51401,1,5034,0,1,0,1,169,0,-1,-8871.5,-673.8,170.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416880;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416880,51402,1,5034,0,1,0,1,169,0,-1,-8871.5,-673.8,170.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416881;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416881,51403,1,5034,0,1,0,1,169,0,-1,-8871.5,-673.8,170.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416882;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416882,51404,1,5034,0,1,0,1,169,0,-1,-8871.5,-673.8,170.6,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416883;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416883,50154,1,5034,0,1,0,1,169,0,-1,-9020.2,-667.6,147.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416884;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416884,51401,1,5034,0,1,0,1,169,0,-1,-9020.2,-667.6,147.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416885;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416885,51402,1,5034,0,1,0,1,169,0,-1,-9020.2,-667.6,147.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416886;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416886,51403,1,5034,0,1,0,1,169,0,-1,-9020.2,-667.6,147.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416887;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416887,51404,1,5034,0,1,0,1,169,0,-1,-9020.2,-667.6,147.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416888;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416888,50154,1,5034,0,1,0,1,169,0,-1,-8830.2,-878.2,169.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416889;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416889,51401,1,5034,0,1,0,1,169,0,-1,-8830.2,-878.2,169.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416890;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416890,51402,1,5034,0,1,0,1,169,0,-1,-8830.2,-878.2,169.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416891;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416891,51403,1,5034,0,1,0,1,169,0,-1,-8830.2,-878.2,169.3,2.0,66600,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416892;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416892,51404,1,5034,0,1,0,1,169,0,-1,-8830.2,-878.2,169.3,2.0,66600,10,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416302;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416302,1,'Uldum - Madexx (1 of 35)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416858,416859,416860,416861,416862,416863,416864,416865,416866,416867,416868,416869,416870,416871,416872,416873,416874,416875,416876,416877,416878,416879,416880,416881,416882,416883,416884,416885,416886,416887,416888,416889,416890,416891,416892);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416858,416302,0,'Madexx 50154 - place 1'),
(0,416859,416302,0,'Madexx 51401 - place 1'),
(0,416860,416302,0,'Madexx 51402 - place 1'),
(0,416861,416302,0,'Madexx 51403 - place 1'),
(0,416862,416302,0,'Madexx 51404 - place 1'),
(0,416863,416302,0,'Madexx 50154 - place 2'),
(0,416864,416302,0,'Madexx 51401 - place 2'),
(0,416865,416302,0,'Madexx 51402 - place 2'),
(0,416866,416302,0,'Madexx 51403 - place 2'),
(0,416867,416302,0,'Madexx 51404 - place 2'),
(0,416868,416302,0,'Madexx 50154 - place 3'),
(0,416869,416302,0,'Madexx 51401 - place 3'),
(0,416870,416302,0,'Madexx 51402 - place 3'),
(0,416871,416302,0,'Madexx 51403 - place 3'),
(0,416872,416302,0,'Madexx 51404 - place 3'),
(0,416873,416302,0,'Madexx 50154 - place 4'),
(0,416874,416302,0,'Madexx 51401 - place 4'),
(0,416875,416302,0,'Madexx 51402 - place 4'),
(0,416876,416302,0,'Madexx 51403 - place 4'),
(0,416877,416302,0,'Madexx 51404 - place 4'),
(0,416878,416302,0,'Madexx 50154 - place 5'),
(0,416879,416302,0,'Madexx 51401 - place 5'),
(0,416880,416302,0,'Madexx 51402 - place 5'),
(0,416881,416302,0,'Madexx 51403 - place 5'),
(0,416882,416302,0,'Madexx 51404 - place 5'),
(0,416883,416302,0,'Madexx 50154 - place 6'),
(0,416884,416302,0,'Madexx 51401 - place 6'),
(0,416885,416302,0,'Madexx 51402 - place 6'),
(0,416886,416302,0,'Madexx 51403 - place 6'),
(0,416887,416302,0,'Madexx 51404 - place 6'),
(0,416888,416302,0,'Madexx 50154 - place 7'),
(0,416889,416302,0,'Madexx 51401 - place 7'),
(0,416890,416302,0,'Madexx 51402 - place 7'),
(0,416891,416302,0,'Madexx 51403 - place 7'),
(0,416892,416302,0,'Madexx 51404 - place 7');
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid` IN (50154,51401,51402,51403,51404) AND `source_type`=0 AND `id`=3 AND `action_param1`=79607;

-- Golgarok: one of three places in Deepholm (more than 5 hours)
UPDATE `creature` SET `spawntimesecs`=28800 WHERE `guid`=351547;
DELETE FROM `creature` WHERE `guid`=416893;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416893,50059,646,5042,5357,1,0,1,169,0,-1,184.6,1369.1,222.14,2.0,28800,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416894;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416894,50059,646,5042,5357,1,0,1,169,0,-1,7.8,1114.1,220.1,2.0,28800,10,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416303;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416303,1,'Deepholm - Golgarok (1 of 3)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (351547,416893,416894);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,351547,416303,0,'Golgarok - known place'),
(0,416893,416303,0,'Golgarok - place 1'),
(0,416894,416303,0,'Golgarok - place 2');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50059;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50059;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50059,0,0,0,0,0,100,0,3000,5000,10000,14000,0,11,80117,0,0,0,0,0,2,0,0,0,0,0,0,0,'Golgarok - In Combat - Cast ''Earth Spike'''),
(50059,0,1,0,9,0,100,0,0,5,9000,12000,0,11,80182,0,0,0,0,0,2,0,0,0,0,0,0,0,'Golgarok - Within 0-5 Range - Cast ''Uppercut'''),
(50059,0,2,0,0,0,100,0,9000,12000,16000,20000,0,11,86699,0,0,0,0,0,2,0,0,0,0,0,0,0,'Golgarok - In Combat - Cast ''Shockwave'''),
(50059,0,3,0,0,0,100,0,16000,20000,28000,34000,0,11,86861,0,0,0,0,0,2,0,0,0,0,0,0,0,'Golgarok - In Combat - Cast ''Earthquake''');

-- Terborus: one of two places in the Scoured Reach of Deepholm (more than 6 hours)
DELETE FROM `creature` WHERE `guid`=416895;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416895,50060,646,5042,5292,1,0,1,169,0,-1,1939,277.7,-107.95,2.0,36000,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416896;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416896,50060,646,5042,5292,1,0,1,169,0,-1,1952.6,257.3,-108.5,2.0,36000,5,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416304;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416304,1,'Deepholm - Terborus (1 of 2)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416895,416896);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416895,416304,0,'Terborus - place 1'),
(0,416896,416304,0,'Terborus - place 2');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50060;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50060;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50060,0,0,0,4,0,100,0,0,0,0,0,0,11,79927,32,0,0,0,0,1,0,0,0,0,0,0,0,'Terborus - On Aggro - Cast ''Earth Shield'''),
(50060,0,1,0,0,0,100,0,20000,25000,20000,30000,0,11,79927,32,0,0,0,0,1,0,0,0,0,0,0,0,'Terborus - In Combat - Cast ''Earth Shield'''),
(50060,0,2,0,0,0,100,0,4000,6000,45000,48000,0,11,32738,0,0,0,0,0,2,0,0,0,0,0,0,0,'Terborus - In Combat - Cast ''Bore''');

-- Jadefang in Deepholm (6-14 hours)
UPDATE `creature` SET `spawntimesecs`=43200 WHERE `guid`=354920;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=49822;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=49822;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49822,0,0,0,0,0,100,0,3000,5000,10000,14000,0,11,86571,0,0,0,0,0,2,0,0,0,0,0,0,0,'Jadefang - In Combat - Cast ''Shale Flurry''');

-- Cyrus the Black: one of four places in Uldum
DELETE FROM `creature` WHERE `guid`=416897;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416897,50064,1,5034,0,1,0,1,169,0,-1,-11448.1,-1163.1,4.11,2.0,28800,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416898;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416898,50064,1,5034,0,1,0,1,169,0,-1,-10568.6,-1181.7,48.22,2.0,28800,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416899;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416899,50064,1,5034,0,1,0,1,169,0,-1,-10845.3,-1683.4,10.17,2.0,28800,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416900;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416900,50064,1,5034,0,1,0,1,169,0,-1,-11076.5,-1955.9,3.9,2.0,28800,5,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416305;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416305,1,'Uldum - Cyrus the Black (1 of 4)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416897,416898,416899,416900);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416897,416305,0,'Cyrus the Black - place 1'),
(0,416898,416305,0,'Cyrus the Black - place 2'),
(0,416899,416305,0,'Cyrus the Black - place 3'),
(0,416900,416305,0,'Cyrus the Black - place 4');

-- Armagedillo in Uldum (3-5 hours)
UPDATE `creature` SET `spawntimesecs`=14400 WHERE `guid`=475054;
UPDATE `smart_scripts` SET `action_param2`=0 WHERE `entryorguid`=50065 AND `source_type`=0 AND `action_type`=11 AND `action_param1` IN (93590,93592,93598);

-- Karoma: one of seven places in the Twilight Highlands (6-12 hours)
UPDATE `creature` SET `spawntimesecs`=32400 WHERE `guid`=381514;
DELETE FROM `creature` WHERE `guid`=416901;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416901,50138,0,4922,0,1,0,1,169,0,-1,-4778.1,-5041.3,154.01,2.0,32400,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416902;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416902,50138,0,4922,0,1,0,1,169,0,-1,-4813.3,-5304.8,111.39,2.0,32400,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416903;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416903,50138,0,4922,0,1,0,1,169,0,-1,-4391.5,-5515.7,59.76,2.0,32400,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416904;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416904,50138,0,4922,0,1,0,1,169,0,-1,-3674.5,-5568.4,32.09,2.0,32400,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416905;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416905,50138,0,4922,0,1,0,1,169,0,-1,-3463.7,-5578.9,14.08,2.0,32400,10,1,0,1);
DELETE FROM `creature` WHERE `guid`=416906;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416906,50138,0,4922,0,1,0,1,169,0,-1,-4286.1,-5874.1,28.81,2.0,32400,10,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416306;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416306,1,'Twilight Highlands - Karoma (1 of 7)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (381514,416901,416902,416903,416904,416905,416906);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,381514,416306,0,'Karoma - known place'),
(0,416901,416306,0,'Karoma - place 1'),
(0,416902,416306,0,'Karoma - place 2'),
(0,416903,416306,0,'Karoma - place 3'),
(0,416904,416306,0,'Karoma - place 4'),
(0,416905,416306,0,'Karoma - place 5'),
(0,416906,416306,0,'Karoma - place 6');

-- Sambas: one of five places in the Twilight Highlands (8-12 hours)
UPDATE `creature` SET `spawntimesecs`=36000 WHERE `guid`=381666;
DELETE FROM `creature` WHERE `guid`=416907;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416907,50159,0,4922,0,1,0,1,169,0,-1,-3519.9,-4661.8,127.78,2.0,36000,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416908;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416908,50159,0,4922,0,1,0,1,169,0,-1,-3200.1,-4835.7,125.19,2.0,36000,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416909;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416909,50159,0,4922,0,1,0,1,169,0,-1,-2957.6,-5009.7,143.3,2.0,36000,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416910;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416910,50159,0,4922,0,1,0,1,169,0,-1,-3034.9,-6053.3,91.87,2.0,36000,0,1,0,0);
DELETE FROM `pool_template` WHERE `entry`=416307;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416307,1,'Twilight Highlands - Sambas (1 of 5)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (381666,416907,416908,416909,416910);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,381666,416307,0,'Sambas - known place'),
(0,416907,416307,0,'Sambas - place 1'),
(0,416908,416307,0,'Sambas - place 2'),
(0,416909,416307,0,'Sambas - place 3'),
(0,416910,416307,0,'Sambas - place 4');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50138;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50138;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50138,0,0,0,4,0,100,0,0,0,0,0,0,11,3149,0,0,0,0,0,1,0,0,0,0,0,0,0,'Karoma - On Aggro - Cast ''Furious Howl'''),
(50138,0,1,0,0,0,100,0,20000,24000,20000,24000,0,11,3149,0,0,0,0,0,1,0,0,0,0,0,0,0,'Karoma - In Combat - Cast ''Furious Howl'''),
(50138,0,2,0,9,0,100,0,8,40,9000,12000,0,11,75002,0,0,0,0,0,2,0,0,0,0,0,0,0,'Karoma - Within 8-40 Range - Cast ''Leaping Rush''');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50159;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50159;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50159,0,0,0,4,0,100,0,0,0,0,0,0,11,3149,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sambas - On Aggro - Cast ''Furious Howl'''),
(50159,0,1,0,0,0,100,0,20000,24000,20000,24000,0,11,3149,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sambas - In Combat - Cast ''Furious Howl'''),
(50159,0,2,0,9,0,100,0,8,40,9000,12000,0,11,75002,0,0,0,0,0,2,0,0,0,0,0,0,0,'Sambas - Within 8-40 Range - Cast ''Leaping Rush''');

-- Overlord Sunderfury and Tarvus the Vile in the Twilight Highlands
UPDATE `creature` SET `spawntimesecs`=28800 WHERE `guid` IN (378957,378610);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50085;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50085;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50085,0,0,0,4,0,100,0,0,0,0,0,0,28,78198,0,0,0,0,0,1,0,0,0,0,0,0,0,'Overlord Sunderfury - On Aggro - Remove Aura ''Twilight Channeling'''),
(50085,0,1,0,0,0,100,0,2000,3000,8000,11000,0,11,77703,0,0,0,0,0,2,0,0,0,0,0,0,0,'Overlord Sunderfury - In Combat - Cast ''Magma Burst'''),
(50085,0,2,0,0,0,100,0,7000,9000,14000,18000,0,11,80819,0,0,0,0,0,2,0,0,0,0,0,0,0,'Overlord Sunderfury - In Combat - Cast ''Burning Hatred''');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50086;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50086;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50086,0,0,0,0,0,100,0,3000,5000,6000,8000,0,11,84867,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tarvus the Vile - In Combat - Cast ''Sundering Swipe''');

-- Lady La-La: one of two places in the Clutch, Shok'sharak: one of three places in the Scalding Chasm
DELETE FROM `creature` WHERE `guid`=416911;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416911,49913,0,4815,5059,1,0,1,169,0,-1,-5472.6,3496.1,-87.5,2.0,28800,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416912;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416912,49913,0,4815,5059,1,0,1,169,0,-1,-5341.8,3384.0,-133.3,2.0,28800,0,1,0,0);
DELETE FROM `pool_template` WHERE `entry`=416308;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416308,1,'Vashj''ir - Lady La-La (1 of 2)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416911,416912);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416911,416308,0,'Lady La-La - place 1'),
(0,416912,416308,0,'Lady La-La - place 2');
DELETE FROM `creature` WHERE `guid`=416913;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416913,50050,0,5145,5103,1,0,1,169,0,-1,-5786.4,6530.0,-1099.4,2.0,28800,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416914;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416914,50050,0,5145,5103,1,0,1,169,0,-1,-5645.2,6309.9,-1079.7,2.0,28800,5,1,0,1);
DELETE FROM `creature` WHERE `guid`=416915;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416915,50050,0,5145,5103,1,0,1,169,0,-1,-5846.2,6285.5,-1108.2,2.0,28800,5,1,0,1);
DELETE FROM `pool_template` WHERE `entry`=416309;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416309,1,'Vashj''ir - Shok''sharak (1 of 3)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416913,416914,416915);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416913,416309,0,'Shok''sharak - place 1'),
(0,416914,416309,0,'Shok''sharak - place 2'),
(0,416915,416309,0,'Shok''sharak - place 3');

-- Ghostcrawler walks a large round through the Abandoned Reef and vanishes again and again, also in the fight (about 8 hours)
DELETE FROM `creature` WHERE `guid`=416916;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416916,50051,0,5145,5135,1,0,1,169,0,-1,-7161.1,7736.2,-918.51,5.97,28800,0,1,0,2);
DELETE FROM `waypoint_data` WHERE `id`=500510;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(500510,0,-7161.1,7736.2,-918.51,0,0,0,0,0,0,100,0),
(500510,1,-7142.1,7730.1,-914.37,0,0,0,0,0,0,100,0),
(500510,2,-7132.6,7727.0,-913.12,0,0,0,0,0,0,100,0),
(500510,3,-7121.1,7723.4,-908.91,0,0,0,0,0,0,100,0),
(500510,4,-7104.0,7717.9,-908.38,0,0,0,0,0,0,100,0),
(500510,5,-7102.1,7717.3,-908.71,0,0,0,0,0,0,100,0),
(500510,6,-7100.2,7716.6,-905.06,0,0,0,0,0,0,100,0),
(500510,7,-7098.3,7716.0,-903.3,0,0,0,0,0,0,100,0),
(500510,8,-7096.4,7715.4,-905.76,0,0,0,0,0,0,100,0),
(500510,9,-7094.5,7714.8,-909.91,0,0,0,0,0,0,100,0),
(500510,10,-7081.2,7710.5,-910.41,0,0,0,0,0,0,100,0),
(500510,11,-7060.3,7703.8,-905.5,0,0,0,0,0,0,100,0),
(500510,12,-7041.2,7697.7,-905.92,0,0,0,0,0,0,100,0),
(500510,13,-7026.0,7692.8,-906.15,0,0,0,0,0,0,100,0),
(500510,14,-7008.9,7687.3,-902.57,0,0,0,0,0,0,100,0),
(500510,15,-6993.7,7671.5,-894.31,0,0,0,0,0,0,100,0),
(500510,16,-6975.7,7652.8,-894.33,0,0,0,0,0,0,100,0),
(500510,17,-6974.3,7651.3,-897.29,0,0,0,0,0,0,100,0),
(500510,18,-6972.9,7649.9,-903.28,0,0,0,0,0,0,100,0),
(500510,19,-6966.0,7642.7,-904.12,0,0,0,0,0,0,100,0),
(500510,20,-6964.6,7641.3,-906.38,0,0,0,0,0,0,100,0),
(500510,21,-6963.2,7639.8,-914.76,0,0,0,0,0,0,100,0),
(500510,22,-6961.8,7638.4,-919.3,0,0,0,0,0,0,100,0),
(500510,23,-6941.1,7616.8,-931.64,0,0,0,0,0,0,100,0),
(500510,24,-6939.7,7615.4,-928.54,0,0,0,0,0,0,100,0),
(500510,25,-6936.9,7612.5,-915.07,0,0,0,0,0,0,100,0),
(500510,26,-6932.8,7608.2,-915.28,0,0,0,0,0,0,100,0),
(500510,27,-6913.4,7588.1,-894.65,0,0,0,0,0,0,100,0),
(500510,28,-6903.7,7578.0,-890.93,0,0,0,0,0,0,100,0),
(500510,29,-6884.3,7557.9,-885.46,0,0,0,0,0,0,100,0),
(500510,30,-6874.6,7547.8,-882.27,0,0,0,0,0,0,100,0),
(500510,31,-6867.7,7540.6,-879.62,0,0,0,0,0,0,100,0),
(500510,32,-6856.4,7536.5,-877.05,0,0,0,0,0,0,100,0),
(500510,33,-6845.2,7532.4,-875.17,0,0,0,0,0,0,100,0),
(500510,34,-6833.9,7528.4,-874.57,0,0,0,0,0,0,100,0),
(500510,35,-6826.4,7525.6,-874.1,0,0,0,0,0,0,100,0),
(500510,36,-6818.9,7522.9,-873.83,0,0,0,0,0,0,100,0),
(500510,37,-6796.4,7514.8,-865.45,0,0,0,0,0,0,100,0),
(500510,38,-6766.4,7503.9,-873.83,0,0,0,0,0,0,100,0),
(500510,39,-6760.8,7501.9,-874.82,0,0,0,0,0,0,100,0),
(500510,40,-6758.9,7501.2,-872.21,0,0,0,0,0,0,100,0),
(500510,41,-6757.0,7500.5,-872.67,0,0,0,0,0,0,100,0),
(500510,42,-6753.3,7499.1,-876.75,0,0,0,0,0,0,100,0),
(500510,43,-6736.4,7493.0,-882.75,0,0,0,0,0,0,100,0),
(500510,44,-6730.7,7491.0,-874.91,0,0,0,0,0,0,100,0),
(500510,45,-6727.0,7489.6,-871.82,0,0,0,0,0,0,100,0),
(500510,46,-6725.1,7488.9,-871.97,0,0,0,0,0,0,100,0),
(500510,47,-6723.2,7488.3,-867.82,0,0,0,0,0,0,100,0),
(500510,48,-6712.0,7484.2,-863.62,0,0,0,0,0,0,100,0),
(500510,49,-6710.1,7483.5,-863.1,0,0,0,0,0,0,100,0),
(500510,50,-6698.1,7483.5,-861.95,0,0,0,0,0,0,100,0),
(500510,51,-6684.1,7483.5,-861.23,0,0,0,0,0,0,100,0),
(500510,52,-6654.1,7483.5,-854.59,0,0,0,0,0,0,100,0),
(500510,53,-6630.1,7483.5,-849.21,0,0,0,0,0,0,100,0),
(500510,54,-6618.2,7483.5,-847.48,0,0,0,0,0,0,100,0),
(500510,55,-6592.2,7483.5,-841.95,0,0,0,0,0,0,100,0),
(500510,56,-6578.2,7483.5,-841.59,0,0,0,0,0,0,100,0),
(500510,57,-6568.2,7483.5,-841.73,0,0,0,0,0,0,100,0),
(500510,58,-6536.2,7483.5,-834.27,0,0,0,0,0,0,100,0),
(500510,59,-6514.2,7483.5,-831.05,0,0,0,0,0,0,100,0),
(500510,60,-6500.1,7483.5,-830.64,0,0,0,0,0,0,100,0),
(500510,61,-6480.1,7483.5,-827.21,0,0,0,0,0,0,100,0),
(500510,62,-6462.0,7483.5,-825.33,0,0,0,0,0,0,100,0),
(500510,63,-6454.0,7483.5,-823.42,0,0,0,0,0,0,100,0),
(500510,64,-6440.0,7483.5,-824.11,0,0,0,0,0,0,100,0),
(500510,65,-6422.0,7483.5,-821.51,0,0,0,0,0,0,100,0),
(500510,66,-6403.9,7483.5,-844.69,0,0,0,0,0,0,100,0),
(500510,67,-6395.9,7483.5,-852.72,0,0,0,0,0,0,100,0),
(500510,68,-6385.9,7483.5,-853.88,0,0,0,0,0,0,100,0),
(500510,69,-6373.9,7483.5,-853.64,0,0,0,0,0,0,100,0),
(500510,70,-6357.8,7483.5,-854.13,0,0,0,0,0,0,100,0),
(500510,71,-6347.8,7483.5,-853.41,0,0,0,0,0,0,100,0),
(500510,72,-6339.8,7483.5,-854.63,0,0,0,0,0,0,100,0),
(500510,73,-6329.8,7483.5,-853.97,0,0,0,0,0,0,100,0),
(500510,74,-6321.8,7483.5,-854.99,0,0,0,0,0,0,100,0),
(500510,75,-6293.7,7483.5,-855.0,0,0,0,0,0,0,100,0),
(500510,76,-6291.7,7483.5,-855.32,0,0,0,0,0,0,100,0),
(500510,77,-6314.9,7467.9,-849.83,0,0,0,0,0,0,100,0),
(500510,78,-6324.9,7461.2,-848.34,0,0,0,0,0,0,100,0),
(500510,79,-6326.5,7460.1,-841.84,0,0,0,0,0,0,100,0),
(500510,80,-6328.2,7459.0,-841.84,0,0,0,0,0,0,100,0),
(500510,81,-6329.9,7457.8,-838.71,0,0,0,0,0,0,100,0),
(500510,82,-6331.5,7456.7,-847.34,0,0,0,0,0,0,100,0),
(500510,83,-6333.2,7455.6,-841.59,0,0,0,0,0,0,100,0),
(500510,84,-6334.8,7454.5,-846.77,0,0,0,0,0,0,100,0),
(500510,85,-6341.5,7450.0,-844.74,0,0,0,0,0,0,100,0),
(500510,86,-6348.1,7445.6,-844.78,0,0,0,0,0,0,100,0),
(500510,87,-6351.4,7443.4,-846.11,0,0,0,0,0,0,100,0),
(500510,88,-6356.4,7440.0,-844.23,0,0,0,0,0,0,100,0),
(500510,89,-6374.6,7427.7,-839.82,0,0,0,0,0,0,100,0),
(500510,90,-6387.9,7418.8,-838.67,0,0,0,0,0,0,100,0),
(500510,91,-6391.2,7416.6,-835.51,0,0,0,0,0,0,100,0),
(500510,92,-6396.2,7413.2,-835.22,0,0,0,0,0,0,100,0),
(500510,93,-6402.8,7408.8,-828.81,0,0,0,0,0,0,100,0),
(500510,94,-6412.8,7402.1,-825.37,0,0,0,0,0,0,100,0),
(500510,95,-6419.4,7397.6,-824.16,0,0,0,0,0,0,100,0),
(500510,96,-6422.8,7395.4,-823.83,0,0,0,0,0,0,100,0),
(500510,97,-6424.4,7394.3,-826.46,0,0,0,0,0,0,100,0),
(500510,98,-6431.1,7389.8,-829.25,0,0,0,0,0,0,100,0),
(500510,99,-6436.0,7386.5,-834.53,0,0,0,0,0,0,100,0),
(500510,100,-6441.0,7383.1,-839.82,0,0,0,0,0,0,100,0),
(500510,101,-6449.3,7377.6,-841.76,0,0,0,0,0,0,100,0),
(500510,102,-6454.3,7374.2,-846.91,0,0,0,0,0,0,100,0),
(500510,103,-6479.2,7357.5,-845.7,0,0,0,0,0,0,100,0),
(500510,104,-6505.7,7339.6,-834.66,0,0,0,0,0,0,100,0),
(500510,105,-6515.7,7332.9,-832.0,0,0,0,0,0,0,100,0),
(500510,106,-6520.6,7329.6,-832.74,0,0,0,0,0,0,100,0),
(500510,107,-6525.6,7326.2,-830.6,0,0,0,0,0,0,100,0),
(500510,108,-6528.9,7324.0,-830.7,0,0,0,0,0,0,100,0),
(500510,109,-6533.9,7320.7,-826.86,0,0,0,0,0,0,100,0),
(500510,110,-6542.2,7315.1,-828.59,0,0,0,0,0,0,100,0),
(500510,111,-6550.5,7309.5,-829.71,0,0,0,0,0,0,100,0),
(500510,112,-6553.8,7307.3,-832.68,0,0,0,0,0,0,100,0),
(500510,113,-6557.1,7305.1,-830.97,0,0,0,0,0,0,100,0),
(500510,114,-6565.4,7299.5,-833.02,0,0,0,0,0,0,100,0),
(500510,115,-6570.4,7296.1,-838.74,0,0,0,0,0,0,100,0),
(500510,116,-6577.0,7291.7,-840.55,0,0,0,0,0,0,100,0),
(500510,117,-6587.0,7285.0,-841.59,0,0,0,0,0,0,100,0),
(500510,118,-6596.9,7278.3,-842.17,0,0,0,0,0,0,100,0),
(500510,119,-6606.9,7271.6,-842.12,0,0,0,0,0,0,100,0),
(500510,120,-6620.6,7268.6,-845.02,0,0,0,0,0,0,100,0),
(500510,121,-6628.4,7266.8,-844.08,0,0,0,0,0,0,100,0),
(500510,122,-6646.0,7262.9,-843.16,0,0,0,0,0,0,100,0),
(500510,123,-6651.9,7261.6,-843.59,0,0,0,0,0,0,100,0),
(500510,124,-6667.5,7258.1,-840.96,0,0,0,0,0,0,100,0),
(500510,125,-6673.4,7256.8,-840.76,0,0,0,0,0,0,100,0),
(500510,126,-6698.8,7251.2,-835.24,0,0,0,0,0,0,100,0),
(500510,127,-6724.3,7245.5,-829.01,0,0,0,0,0,0,100,0),
(500510,128,-6728.2,7244.7,-830.19,0,0,0,0,0,0,100,0),
(500510,129,-6734.0,7243.3,-828.81,0,0,0,0,0,0,100,0),
(500510,130,-6753.6,7239.0,-831.94,0,0,0,0,0,0,100,0),
(500510,131,-6762.8,7242.9,-831.06,0,0,0,0,0,0,100,0),
(500510,132,-6772.1,7246.8,-832.6,0,0,0,0,0,0,100,0),
(500510,133,-6781.3,7250.7,-832.07,0,0,0,0,0,0,100,0),
(500510,134,-6785.0,7252.3,-830.11,0,0,0,0,0,0,100,0),
(500510,135,-6786.9,7253.1,-832.55,0,0,0,0,0,0,100,0),
(500510,136,-6794.3,7256.2,-834.37,0,0,0,0,0,0,100,0),
(500510,137,-6807.2,7261.6,-830.95,0,0,0,0,0,0,100,0),
(500510,138,-6823.9,7268.7,-832.32,0,0,0,0,0,0,100,0),
(500510,139,-6829.4,7271.0,-831.56,0,0,0,0,0,0,100,0),
(500510,140,-6849.7,7279.6,-837.86,0,0,0,0,0,0,100,0),
(500510,141,-6855.3,7281.9,-840.63,0,0,0,0,0,0,100,0),
(500510,142,-6868.2,7287.4,-842.36,0,0,0,0,0,0,100,0),
(500510,143,-6894.1,7298.3,-848.38,0,0,0,0,0,0,100,0),
(500510,144,-6916.3,7307.7,-856.2,0,0,0,0,0,0,100,0),
(500510,145,-6927.4,7312.4,-857.27,0,0,0,0,0,0,100,0),
(500510,146,-6926.7,7306.4,-857.55,0,0,0,0,0,0,100,0),
(500510,147,-6926.5,7304.5,-855.19,0,0,0,0,0,0,100,0),
(500510,148,-6926.0,7300.5,-855.44,0,0,0,0,0,0,100,0),
(500510,149,-6925.8,7298.5,-856.94,0,0,0,0,0,0,100,0),
(500510,150,-6922.2,7266.7,-853.8,0,0,0,0,0,0,100,0),
(500510,151,-6919.9,7246.8,-852.38,0,0,0,0,0,0,100,0),
(500510,152,-6917.8,7229.0,-855.84,0,0,0,0,0,0,100,0),
(500510,153,-6916.5,7217.0,-859.35,0,0,0,0,0,0,100,0),
(500510,154,-6916.0,7213.1,-859.32,0,0,0,0,0,0,100,0),
(500510,155,-6915.6,7209.1,-857.42,0,0,0,0,0,0,100,0),
(500510,156,-6914.6,7201.2,-859.45,0,0,0,0,0,0,100,0),
(500510,157,-6914.2,7197.2,-857.79,0,0,0,0,0,0,100,0),
(500510,158,-6912.4,7181.3,-860.35,0,0,0,0,0,0,100,0),
(500510,159,-6911.0,7169.4,-865.02,0,0,0,0,0,0,100,0),
(500510,160,-6910.1,7161.4,-867.48,0,0,0,0,0,0,100,0),
(500510,161,-6909.4,7155.5,-869.85,0,0,0,0,0,0,100,0),
(500510,162,-6905.8,7123.7,-867.89,0,0,0,0,0,0,100,0),
(500510,163,-6903.9,7107.8,-866.06,0,0,0,0,0,0,100,0),
(500510,164,-6901.4,7085.9,-858.96,0,0,0,0,0,0,100,0),
(500510,165,-6900.3,7076.0,-856.37,0,0,0,0,0,0,100,0),
(500510,166,-6918.3,7074.3,-859.6,0,0,0,0,0,0,100,0),
(500510,167,-6924.2,7073.7,-862.75,0,0,0,0,0,0,100,0),
(500510,168,-6932.2,7072.9,-868.68,0,0,0,0,0,0,100,0),
(500510,169,-6944.2,7071.8,-874.77,0,0,0,0,0,0,100,0),
(500510,170,-6960.1,7070.3,-876.3,0,0,0,0,0,0,100,0),
(500510,171,-6992.0,7067.2,-875.27,0,0,0,0,0,0,100,0),
(500510,172,-7016.0,7064.9,-873.67,0,0,0,0,0,0,100,0),
(500510,173,-7024.0,7064.2,-874.96,0,0,0,0,0,0,100,0),
(500510,174,-7033.9,7063.2,-878.64,0,0,0,0,0,0,100,0),
(500510,175,-7039.9,7062.7,-879.36,0,0,0,0,0,0,100,0),
(500510,176,-7051.9,7061.5,-881.97,0,0,0,0,0,0,100,0),
(500510,177,-7061.9,7060.6,-881.72,0,0,0,0,0,0,100,0),
(500510,178,-7071.8,7059.6,-884.06,0,0,0,0,0,0,100,0),
(500510,179,-7083.8,7058.5,-885.97,0,0,0,0,0,0,100,0),
(500510,180,-7087.8,7058.1,-890.24,0,0,0,0,0,0,100,0),
(500510,181,-7091.8,7057.7,-891.75,0,0,0,0,0,0,100,0),
(500510,182,-7099.8,7056.9,-891.3,0,0,0,0,0,0,100,0),
(500510,183,-7103.7,7056.6,-894.41,0,0,0,0,0,0,100,0),
(500510,184,-7115.7,7055.4,-895.88,0,0,0,0,0,0,100,0),
(500510,185,-7119.7,7055.0,-899.21,0,0,0,0,0,0,100,0),
(500510,186,-7129.7,7054.1,-899.93,0,0,0,0,0,0,100,0),
(500510,187,-7139.6,7053.1,-903.93,0,0,0,0,0,0,100,0),
(500510,188,-7145.6,7052.6,-904.81,0,0,0,0,0,0,100,0),
(500510,189,-7155.6,7051.6,-905.81,0,0,0,0,0,0,100,0),
(500510,190,-7146.1,7073.5,-913.32,0,0,0,0,0,0,100,0),
(500510,191,-7141.3,7084.5,-917.04,0,0,0,0,0,0,100,0),
(500510,192,-7134.9,7099.1,-916.15,0,0,0,0,0,0,100,0),
(500510,193,-7131.7,7106.4,-914.52,0,0,0,0,0,0,100,0),
(500510,194,-7119.8,7133.8,-901.2,0,0,0,0,0,0,100,0),
(500510,195,-7115.8,7142.9,-898.59,0,0,0,0,0,0,100,0),
(500510,196,-7107.1,7163.0,-901.34,0,0,0,0,0,0,100,0),
(500510,197,-7099.1,7181.3,-898.4,0,0,0,0,0,0,100,0),
(500510,198,-7089.6,7203.2,-896.77,0,0,0,0,0,0,100,0),
(500510,199,-7086.4,7210.5,-893.67,0,0,0,0,0,0,100,0),
(500510,200,-7081.6,7221.5,-893.91,0,0,0,0,0,0,100,0),
(500510,201,-7074.4,7237.9,-896.38,0,0,0,0,0,0,100,0),
(500510,202,-7064.9,7259.8,-897.05,0,0,0,0,0,0,100,0),
(500510,203,-7063.3,7263.5,-896.14,0,0,0,0,0,0,100,0),
(500510,204,-7071.2,7272.5,-896.7,0,0,0,0,0,0,100,0),
(500510,205,-7077.8,7280.1,-900.61,0,0,0,0,0,0,100,0),
(500510,206,-7089.6,7293.6,-905.8,0,0,0,0,0,0,100,0),
(500510,207,-7093.5,7298.1,-908.36,0,0,0,0,0,0,100,0),
(500510,208,-7104.1,7310.2,-914.7,0,0,0,0,0,0,100,0),
(500510,209,-7110.6,7317.7,-917.11,0,0,0,0,0,0,100,0),
(500510,210,-7114.6,7322.2,-921.39,0,0,0,0,0,0,100,0),
(500510,211,-7129.0,7338.8,-920.94,0,0,0,0,0,0,100,0),
(500510,212,-7146.1,7358.3,-914.6,0,0,0,0,0,0,100,0),
(500510,213,-7155.3,7368.9,-916.89,0,0,0,0,0,0,100,0),
(500510,214,-7163.2,7377.9,-920.72,0,0,0,0,0,0,100,0),
(500510,215,-7177.7,7394.4,-920.03,0,0,0,0,0,0,100,0),
(500510,216,-7190.8,7409.5,-918.5,0,0,0,0,0,0,100,0),
(500510,217,-7204.0,7424.5,-913.98,0,0,0,0,0,0,100,0),
(500510,218,-7219.7,7442.6,-914.18,0,0,0,0,0,0,100,0),
(500510,219,-7228.9,7453.1,-915.61,0,0,0,0,0,0,100,0),
(500510,220,-7240.8,7466.7,-916.0,0,0,0,0,0,0,100,0),
(500510,221,-7253.9,7481.7,-918.19,0,0,0,0,0,0,100,0),
(500510,222,-7265.8,7495.3,-922.08,0,0,0,0,0,0,100,0),
(500510,223,-7269.7,7499.8,-922.76,0,0,0,0,0,0,100,0),
(500510,224,-7261.3,7518.0,-921.14,0,0,0,0,0,0,100,0),
(500510,225,-7249.7,7543.4,-928.1,0,0,0,0,0,0,100,0),
(500510,226,-7244.6,7554.4,-927.36,0,0,0,0,0,0,100,0),
(500510,227,-7242.1,7559.8,-926.84,0,0,0,0,0,0,100,0),
(500510,228,-7234.6,7576.2,-930.66,0,0,0,0,0,0,100,0),
(500510,229,-7222.1,7603.5,-929.82,0,0,0,0,0,0,100,0),
(500510,230,-7214.6,7619.8,-925.36,0,0,0,0,0,0,100,0),
(500510,231,-7202.0,7647.1,-923.71,0,0,0,0,0,0,100,0),
(500510,232,-7194.5,7663.5,-922.27,0,0,0,0,0,0,100,0),
(500510,233,-7186.2,7681.6,-916.88,0,0,0,0,0,0,100,0),
(500510,234,-7179.5,7696.2,-913.76,0,0,0,0,0,0,100,0),
(500510,235,-7166.1,7725.3,-915.37,0,0,0,0,0,0,100,0);
DELETE FROM `creature_addon` WHERE `guid`=416916;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`cyclicSplinePathId`,`AnimTier`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES (416916,500510,0,0,1,0,NULL);
UPDATE `creature_template` SET `lootid`=50051 WHERE `entry`=50051;
DELETE FROM `creature_loot_template` WHERE `Entry`=50051 AND `Item`=68055;
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES (50051,68055,0,100,0,0,1,0,1,1,NULL);
UPDATE `creature_template` SET `mechanic_immune_mask`=5184 WHERE `entry`=50051;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50051;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50051;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50051,0,0,0,0,0,100,0,5000,8000,14000,16000,0,11,93082,0,0,0,0,0,2,0,0,0,0,0,0,0,'Ghostcrawler - In Combat - Cast ''Nerfbat'''),
(50051,0,1,0,2,0,100,512,0,55,15000,18000,0,11,19615,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ghostcrawler - Between 0-55% Health - Cast ''Frenzy'''),
(50051,0,2,3,60,0,100,0,15000,30000,20000,35000,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ghostcrawler - On Update - Set Visibility Off'),
(50051,0,3,0,61,0,100,0,0,0,0,0,0,67,1,4000,6000,0,0,100,1,0,0,0,0,0,0,0,'Ghostcrawler - On Update - Create Timed Event'),
(50051,0,4,0,59,0,100,0,1,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ghostcrawler - On Timed Event 1 Triggered - Set Visibility On'),
(50051,0,5,0,6,0,100,0,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ghostcrawler - On Just Died - Set Visibility On'),
(50051,0,6,0,25,0,100,0,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ghostcrawler - On Reset - Set Visibility On');

-- Burgy Blackheart at Diane's Fancy, Captain Florence on The Intrepid, Captain Foulwind on The Iron Reaper
DELETE FROM `creature` WHERE `guid`=416917;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416917,50052,0,5144,5144,1,0,1,169,0,-1,-7013.1,3945.8,-467.4,2.0,28800,0,1,0,0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=50052;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=50052;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50052,0,0,0,0,0,100,0,3000,5000,6000,9000,0,11,75361,0,0,0,0,0,2,0,0,0,0,0,0,0,'Burgy Blackheart - In Combat - Cast ''Swashbuckling Slice'''),
(50052,0,1,0,9,0,100,0,8,30,6000,8000,0,11,75380,0,0,0,0,0,2,0,0,0,0,0,0,0,'Burgy Blackheart - Within 8-30 Range - Cast ''Parrrley!'''),
(50052,0,2,0,9,0,100,0,0,5,14000,18000,0,11,79414,0,0,0,0,0,2,0,0,0,0,0,0,0,'Burgy Blackheart - Within 0-5 Range - Cast ''Brittle Touch''');
DELETE FROM `creature` WHERE `guid`=416918;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416918,51071,0,5144,4955,1,0,1,169,0,-1,-7131.0,4006.5,15.7,2.6,28800,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416919;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416919,51079,0,5144,5144,1,0,1,169,0,-1,-6934.9,4114.3,10.66,2.6,28800,0,1,0,0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=51071;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=51071;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(51071,0,0,0,0,0,100,0,2000,4000,5000,7000,0,11,60195,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Florence - In Combat - Cast ''Sinister Strike'''),
(51071,0,1,0,0,0,100,0,6000,8000,9000,12000,0,11,60850,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Florence - In Combat - Cast ''Mutilate'''),
(51071,0,2,0,0,0,100,0,10000,12000,15000,18000,0,11,3583,2,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Florence - In Combat - Cast ''Deadly Poison'''),
(51071,0,3,0,9,0,100,0,10,40,12000,15000,0,11,66060,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Florence - Within 10-40 Range - Cast ''Sprint'''),
(51071,0,4,0,21,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,1,0,0,0,-7131.0,4006.5,15.7,2.6,'Captain Florence - On Reached Home - Teleport to the Deck');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=51079;
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=51079;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(51079,0,0,0,0,0,100,0,2000,4000,5000,7000,0,11,60195,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Foulwind - In Combat - Cast ''Sinister Strike'''),
(51079,0,1,0,0,0,100,0,6000,8000,9000,12000,0,11,60850,0,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Foulwind - In Combat - Cast ''Mutilate'''),
(51079,0,2,0,0,0,100,0,10000,12000,15000,18000,0,11,3583,2,0,0,0,0,2,0,0,0,0,0,0,0,'Captain Foulwind - In Combat - Cast ''Deadly Poison'''),
(51079,0,3,0,9,0,100,0,10,40,12000,15000,0,11,66060,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Foulwind - Within 10-40 Range - Cast ''Sprint'''),
(51079,0,4,0,21,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,1,0,0,0,-6934.9,4114.3,10.66,2.6,'Captain Foulwind - On Reached Home - Teleport to the Deck');

-- Aeonaxx and Blood Seeker: one timer (6-22 hours) for both, six places round the Temple of Earth, Aeonaxx in 6 of 100 cases
DELETE FROM `creature` WHERE `guid`=416920;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416920,3868,646,5042,5291,1,0,1,0,0,-1,1184.2,889.7,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416921;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416921,3868,646,5042,5291,1,0,1,0,0,-1,1333.8,808,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416922;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416922,3868,646,5042,5335,1,0,1,0,0,-1,755.8,876,0,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416923;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416923,3868,646,5042,5291,1,0,1,0,0,-1,858,655,175,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416924;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416924,3868,646,5042,5291,1,0,1,0,0,-1,619.8,410.3,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416925;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416925,3868,646,5042,5291,1,0,1,0,0,-1,1340.6,420.5,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416926;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416926,50062,646,5042,5291,1,0,1,0,0,-1,1184.2,889.7,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416927;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416927,50062,646,5042,5291,1,0,1,0,0,-1,1333.8,808,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416928;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416928,50062,646,5042,5335,1,0,1,0,0,-1,755.8,876,0,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416929;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416929,50062,646,5042,5291,1,0,1,0,0,-1,858,655,175,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416930;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416930,50062,646,5042,5291,1,0,1,0,0,-1,619.8,410.3,100,0,50400,0,1,0,0);
DELETE FROM `creature` WHERE `guid`=416931;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`curhealth`,`curmana`,`MovementType`) VALUES (416931,50062,646,5042,5291,1,0,1,0,0,-1,1340.6,420.5,100,0,50400,0,1,0,0);
UPDATE `creature` SET `phaseUseFlags`=1 WHERE `guid` BETWEEN 416920 AND 416931;
DELETE FROM `pool_template` WHERE `entry`=416310;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416310,1,'Deepholm - Aeonaxx or Blood Seeker (1 of 12)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (416920,416921,416922,416923,416924,416925,416926,416927,416928,416929,416930,416931);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,416920,416310,0,'Blood Seeker - place NW1'),
(0,416921,416310,0,'Blood Seeker - place NW2'),
(0,416922,416310,0,'Blood Seeker - place SW1'),
(0,416923,416310,0,'Blood Seeker - place SW2'),
(0,416924,416310,0,'Blood Seeker - place SE1'),
(0,416925,416310,0,'Blood Seeker - place NE1'),
(0,416926,416310,1,'Aeonaxx - place NW1'),
(0,416927,416310,1,'Aeonaxx - place NW2'),
(0,416928,416310,1,'Aeonaxx - place SW1'),
(0,416929,416310,1,'Aeonaxx - place SW2'),
(0,416930,416310,1,'Aeonaxx - place SE1'),
(0,416931,416310,1,'Aeonaxx - place NE1');

-- He can be mounted. The vehicle has a seat on the back of a dragon from which the passenger can fight
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_deepholm_aeonaxx', `VehicleId`=1521 WHERE `entry`=50062;
DELETE FROM `spell_script_names` WHERE `spell_id`=94654 AND `ScriptName`='spell_deepholm_ride_aeonaxx';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (94654,'spell_deepholm_ride_aeonaxx');

-- 51236 is the hostile form of the fight, the loot stands on 50062. Its flags "no loot", "no experience" and "sessile" (0x106) would keep the changed creature from flying and from being looted
UPDATE `creature_template` SET `lootid`=50062, `StaticFlags`=`StaticFlags`&~0x106 WHERE `entry`=51236;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_deepholm_young_stone_drake', `minlevel`=85, `maxlevel`=85, `flags_extra`=`flags_extra`|64 WHERE `entry`=44038;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_deepholm_blood_seeker', `minlevel`=15, `maxlevel`=15, `flags_extra`=`flags_extra`|64 WHERE `entry`=3868;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=3868;

-- Blood Seeker leaves after seconds also when nobody is in Deepholm: script of the map
DELETE FROM `world_map_template` WHERE `mapID`=646;
INSERT INTO `world_map_template` (`mapID`,`ScriptName`) VALUES (646,'world_map_deepholm');
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (3868,44038,50062,51236);
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES (3868,0,1,0,NULL), (44038,0,1,0,NULL), (50062,0,1,0,NULL), (51236,0,1,0,NULL);
DELETE FROM `creature_text` WHERE `CreatureID`=50062 AND `GroupID`=0 AND `ID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES (50062,0,0,'Kill Aeonaxx before his whelps overwhelm you!',42,0,100,0,0,0,0,50654,0,'Aeonaxx - to his rider');

-- Way of his flight in the fight (read by the script): known places of the years 2010 to 2012, heights chosen free of rocks
DELETE FROM `waypoint_data` WHERE `id`=500620;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(500620,0,1184.2,889.7,70.0,0,0,0,0,1,0,100,0),
(500620,1,1228.1,944.3,70.0,0,0,0,0,1,0,100,0),
(500620,2,1263.3,1027.1,70.0,0,0,0,0,1,0,100,0),
(500620,3,1291.9,1129.0,110.0,0,0,0,0,1,0,100,0),
(500620,4,1316.1,1240.9,150.0,0,0,0,0,1,0,100,0),
(500620,5,1337.9,1353.8,190.0,0,0,0,0,1,0,100,0),
(500620,6,1359.4,1458.7,230.0,0,0,0,0,1,0,100,0),
(500620,7,1382.6,1546.4,270.0,0,0,0,0,1,0,100,0),
(500620,8,1409.7,1608.0,290.0,0,0,0,0,1,0,100,0),
(500620,9,1495.5,1617.9,310.0,0,0,0,0,1,0,100,0),
(500620,10,1558.7,1563.1,290.0,0,0,0,0,1,0,100,0),
(500620,11,1624.5,1482.1,290.0,0,0,0,0,1,0,100,0),
(500620,12,1685.4,1387.3,290.0,0,0,0,0,1,0,100,0),
(500620,13,1733.8,1291.2,290.0,0,0,0,0,1,0,100,0),
(500620,14,1762.2,1205.9,250.0,0,0,0,0,1,0,100,0),
(500620,15,1764.2,1117.6,210.0,0,0,0,0,1,0,100,0),
(500620,16,1743.2,1023.5,170.0,0,0,0,0,1,0,100,0),
(500620,17,1711.0,929.7,170.0,0,0,0,0,1,0,100,0),
(500620,18,1679.4,842.3,170.0,0,0,0,0,1,0,100,0),
(500620,19,1660.2,767.3,130.0,0,0,0,0,1,0,100,0),
(500620,20,1647.6,680.3,90.0,0,0,0,0,1,0,100,0),
(500620,21,1653.4,604.1,70.0,0,0,0,0,1,0,100,0),
(500620,22,1710.1,523.3,70.0,0,0,0,0,1,0,100,0),
(500620,23,1775.8,430.7,70.0,0,0,0,0,1,0,100,0),
(500620,24,1800.2,349.5,70.0,0,0,0,0,1,0,100,0),
(500620,25,1820.0,249.1,90.0,0,0,0,0,1,0,100,0),
(500620,26,1833.7,144.3,110.0,0,0,0,0,1,0,100,0),
(500620,27,1839.9,50.3,150.0,0,0,0,0,1,0,100,0),
(500620,28,1837.0,-18.1,190.0,0,0,0,0,1,0,100,0),
(500620,29,1803.0,-89.5,230.0,0,0,0,0,1,0,100,0),
(500620,30,1775.8,-160.9,270.0,0,0,0,0,1,0,100,0),
(500620,31,1738.5,-264.8,310.0,0,0,0,0,1,0,100,0),
(500620,32,1707.8,-375.1,350.0,0,0,0,0,1,0,100,0),
(500620,33,1707.8,-487.3,350.0,0,0,0,0,1,0,100,0),
(500620,34,1682.1,-548.8,350.0,0,0,0,0,1,0,100,0),
(500620,35,1640.7,-623.5,370.0,0,0,0,0,1,0,100,0),
(500620,36,1588.4,-701.2,350.0,0,0,0,0,1,0,100,0),
(500620,37,1529.9,-771.5,350.0,0,0,0,0,1,0,100,0),
(500620,38,1469.8,-823.9,350.0,0,0,0,0,1,0,100,0),
(500620,39,1377.7,-872.1,350.0,0,0,0,0,1,0,100,0),
(500620,40,1275.9,-897.8,350.0,0,0,0,0,1,0,100,0),
(500620,41,1170.6,-895.3,350.0,0,0,0,0,1,0,100,0),
(500620,42,1097.8,-868.6,350.0,0,0,0,0,1,0,100,0),
(500620,43,1035.9,-794.9,350.0,0,0,0,0,1,0,100,0),
(500620,44,975.4,-711.3,350.0,0,0,0,0,1,0,100,0),
(500620,45,861.2,-696.2,350.0,0,0,0,0,1,0,100,0),
(500620,46,792.0,-643.1,310.0,0,0,0,0,1,0,100,0),
(500620,47,735.4,-609.7,270.0,0,0,0,0,1,0,100,0),
(500620,48,633.4,-589.3,270.0,0,0,0,0,1,0,100,0),
(500620,49,642,-526,270.0,0,0,0,0,1,0,100,0),
(500620,50,676,-478,270.0,0,0,0,0,1,0,100,0),
(500620,51,640,-420,230.0,0,0,0,0,1,0,100,0),
(500620,52,640,-330,190.0,0,0,0,0,1,0,100,0),
(500620,53,655,-235,150.0,0,0,0,0,1,0,100,0),
(500620,54,703.3,-156.9,110.0,0,0,0,0,1,0,100,0),
(500620,55,728.6,-79.3,70.0,0,0,0,0,1,0,100,0),
(500620,56,788.2,22.0,70.0,0,0,0,0,1,0,100,0),
(500620,57,830.6,114.5,70.0,0,0,0,0,1,0,100,0),
(500620,58,821.3,209.0,70.0,0,0,0,0,1,0,100,0),
(500620,59,788.0,308.9,50.0,0,0,0,0,1,0,100,0),
(500620,60,742.2,379.7,50.0,0,0,0,0,1,0,100,0),
(500620,61,619.8,410.3,50.0,0,0,0,0,1,0,100,0),
(500620,62,641.4,461.0,50.0,0,0,0,0,1,0,100,0),
(500620,63,705.5,534.7,50.0,0,0,0,0,1,0,100,0),
(500620,64,776.1,612.4,50.0,0,0,0,0,1,0,100,0),
(500620,65,817.0,675.5,50.0,0,0,0,0,1,0,100,0),
(500620,66,810.2,757.1,50.0,0,0,0,0,1,0,100,0),
(500620,67,742.2,818.3,50.0,0,0,0,0,1,0,100,0),
(500620,68,769.4,859.1,50.0,0,0,0,0,1,0,100,0),
(500620,69,823.5,866.7,50.0,0,0,0,0,1,0,100,0),
(500620,70,908.6,860.2,50.0,0,0,0,0,1,0,100,0),
(500620,71,1008.1,852.8,70.0,0,0,0,0,1,0,100,0),
(500620,72,1105.5,858.2,90.0,0,0,0,0,1,0,100,0);

-- Rares that came back after minutes: 8 hours in Outland like the other rares there, 3-6 hours in Northrend (ESTIMATE of the middle)
UPDATE `creature` SET `spawntimesecs`=28800 WHERE `id` IN (18680,18681,18685,18686,18690);
UPDATE `creature` SET `spawntimesecs`=16200 WHERE `id` IN (32495,32517);

-- Bog Lurker: one at a time
DELETE FROM `pool_template` WHERE `entry`=416311;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (416311,1,'Zangarmarsh - Bog Lurker (1 of 3)');
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (86744,86745,86746);
INSERT INTO `pool_members` (`type`,`spawnId`,`poolSpawnId`,`chance`,`description`) VALUES
(0,86744,416311,0,'Bog Lurker - place 1'),
(0,86745,416311,0,'Bog Lurker - place 2'),
(0,86746,416311,0,'Bog Lurker - place 3');

-- Four rares that stood far away from their places: Pokey Thornmantle above the battleboar pens south of Camp Narache, Mogh the Dead in the Ruins of Zul'Mamwe, Sagepaw west of Thelsamar
UPDATE `creature` SET `areaId`=220, `position_x`=-3409.7, `position_y`=-139.3, `position_z`=96.9, `orientation`=4.5 WHERE `guid`=475024;
UPDATE `creature` SET `areaId`=103, `position_x`=-13044.8, `position_y`=-814.7, `position_z`=70.9, `orientation`=0 WHERE `guid`=475039;
UPDATE `creature` SET `areaId`=38, `position_x`=-5282.2, `position_y`=-2694.4, `position_z`=345, `orientation`=0 WHERE `guid`=475019;

-- Marus patrols from his cave through the Rotting Orchard (three known places, way between them ESTIMATE)
UPDATE `creature` SET `areaId`=10, `position_x`=-11217.9, `position_y`=-873.1, `position_z`=79.3, `orientation`=0.7, `wander_distance`=0, `MovementType`=2 WHERE `guid`=475000;
DELETE FROM `creature_addon` WHERE `guid`=475000;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`,`cyclicSplinePathId`,`AnimTier`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES (475000,457710,0,0,1,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=457710;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(457710,0,-11217.9,-873.1,79.3,0,0,60000,0,0,0,100,0),
(457710,1,-11113.5,-748.9,57.8,0,0,0,0,0,0,100,0),
(457710,2,-11019.9,-846.1,61,0,0,0,0,0,0,100,0);
