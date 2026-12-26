-- Lord Marrowgar: Bone Spike Graveyard inside the heroic Bone Storm (1 sec cast) uses the script of the normal one
DELETE FROM `spell_script_names` WHERE `spell_id` IN (73142,73143,73144,73145) AND `ScriptName`='spell_marrowgar_bone_spike_graveyard';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(73142,'spell_marrowgar_bone_spike_graveyard'),
(73143,'spell_marrowgar_bone_spike_graveyard'),
(73144,'spell_marrowgar_bone_spike_graveyard'),
(73145,'spell_marrowgar_bone_spike_graveyard');

-- Icecrown Citadel, Deathbringer Saurfang: lines of the scene on the Alliance side after his death
UPDATE `creature_text` SET `Text`='Blood and thunder, my son.', `Language`=1, `BroadcastTextId`=37528 WHERE `CreatureID`=37187 AND `GroupID`=8 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=37542 WHERE `CreatureID`=37188 AND `GroupID`=0 AND `ID`=0;
DELETE FROM `creature_text` WHERE (`CreatureID`=37187 AND `GroupID`=19) OR (`CreatureID`=37188 AND `GroupID`=2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37187, 19, 0, '%s nods.', 16, 0, 100, 273, 0, 0, 37531, 0, 'High Overlord Saurfang - outro Alliance, nod'),
(37188, 2, 0, '%s wipes her tears away and smiles at King Varian Wrynn.', 16, 0, 100, 0, 0, 0, 37544, 0, 'Lady Jaina Proudmoore - outro Alliance, smile');

-- Icecrown Citadel, Rampart of Skulls: one Spire Frostwyrm on the way of each faction, it waits for its call in the script
DELETE FROM `creature` WHERE `guid` IN (45827,45830);
DELETE FROM `smart_scripts` WHERE `entryorguid`=37230 AND `source_type`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_spire_frostwyrm' WHERE `entry`=37230;

-- Icecrown Citadel, Rampart of Skulls: missing soldiers of the second fight (Kor'kron Defender and Invoker for the Horde, the enemies of the Alliance)
DELETE FROM `creature` WHERE `guid` BETWEEN 411000 AND 411005;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`ScriptName`,`VerifiedBuild`) VALUES
(411000,37032,631,4812,4812,15,0,1,169,0,-1,0,1,-538.5,2139.5,200.05,1.4,86400,0,0,1,0,0,NULL,NULL,NULL,'',0),
(411001,37033,631,4812,4812,15,0,1,169,0,-1,0,1,-541,2130,200.05,1.4,86400,0,0,1,0,0,NULL,NULL,NULL,'',0),
(411002,37029,631,4812,4812,15,0,1,169,0,-1,0,1,-530.5,2298.5,200.05,4.6,86400,0,0,1,0,0,NULL,NULL,NULL,'',0),
(411003,37034,631,4812,4812,15,0,1,169,0,-1,0,1,-538.7,2300.8,200.05,4.3,86400,0,0,1,0,0,NULL,NULL,NULL,'',0),
(411004,37146,631,4812,4812,15,0,1,169,0,-1,0,1,-525,2301,200.05,4.5,86400,0,0,1,0,0,NULL,NULL,NULL,'',0),
(411005,37149,631,4812,4812,15,0,1,169,0,-1,0,1,-545,2301.5,200.05,4.9,86400,0,0,1,0,0,NULL,NULL,NULL,'',0);

-- Icecrown Citadel, Rampart of Skulls: lines of the own guards
DELETE FROM `creature_text` WHERE `CreatureID` IN (37030,37027,37033,37026,37032,36998);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37030,0,0,'Thank the spirits for you, brothers and sisters. The Skybreaker has already left. Quickly now, to Orgrim''s Hammer! If you leave soon, you may be able to catch them.',12,0,100,0,0,0,37734,0,'Kor''kron Primalist - first group dead'),
(37027,0,0,'Thank goodness you arrived when you did, heroes. Orgrim''s Hammer has already left. Quickly now, to the Skybreaker! If you leave soon, you may be able to catch them.',12,0,100,0,0,0,36976,0,'Skybreaker Hierophant - first group dead'),
(37033,0,0,'This should be helpin'' ya!',12,0,100,0,0,0,37735,0,'Kor''kron Invoker - battle standard'),
(37026,0,0,'This ought to help!',12,0,100,0,0,0,36981,0,'Skybreaker Sorcerer - battle standard'),
(37032,0,0,'Aka''Magosh, brave warriors. The alliance is in great number here.',12,0,100,0,0,0,37736,0,'Kor''kron Defender - second group dead'),
(37032,1,0,'Captain Saurfang will be pleased to see you aboard Orgrim''s Hammer. Make haste, we will secure the area until you are ready for take-off.',12,0,100,0,0,0,37737,0,'Kor''kron Defender - second group dead 2'),
(36998,0,0,'You have my thanks. We were outnumbered until you arrived. ',12,0,100,0,0,0,36995,0,'Skybreaker Protector - second group dead'),
(36998,1,0,'Captain Muradin is waiting aboard the Skybreaker. We''ll secure the area until you are ready for take off.',12,0,100,0,0,0,36996,0,'Skybreaker Protector - second group dead 2');

-- Icecrown Citadel, Rampart of Skulls: the battle standard comes with its line when the raid joins the second fight, the Invoker plants the one of the Kor'kron
UPDATE `smart_scripts` SET `action_param1`=69811 WHERE `entryorguid`=37033 AND `source_type`=0 AND `id`=2 AND `link`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-411001 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=37026 AND `source_type`=0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-411001,0,0,0,0,0,100,0,0,0,3000,4000,0,11,69869,0,0,0,0,0,2,0,0,0,0,0,0,0,'Kor''kron Invoker - In Combat - Cast ''Frostfire Bolt'''),
(-411001,0,1,0,0,0,100,0,30000,30000,180000,180000,0,11,69904,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Invoker - In Combat - Cast ''Blink'''),
(-411001,0,2,3,26,0,100,1,1,25,0,0,1,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Invoker - Friendly player in range - Say Line 0 (No Repeat)'),
(-411001,0,3,0,61,0,100,0,0,0,0,0,0,11,69811,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Invoker - Link - Cast ''Summon Kor''kron Battle Standard'''),
(37026,0,2,3,26,0,100,1,1,25,0,0,1,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Sorcerer - Friendly player in range - Say Line 0 (No Repeat)'),
(37026,0,3,0,61,0,100,0,0,0,0,0,0,11,69810,2,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Sorcerer - Link - Cast ''Summon Skybreaker Battle Standard''');

-- Icecrown Citadel, Rampart of Skulls: the soldiers do not fight each other before the raid is there
UPDATE `creature_template` SET `ScriptName`='npc_rampart_of_skulls_soldier' WHERE `entry` IN (36998,37003,37004,37016,37017,37021,37026,37027,37028,37029,37030,37031,37032,37033,37034,37035,37144,37146,37148,37149);
