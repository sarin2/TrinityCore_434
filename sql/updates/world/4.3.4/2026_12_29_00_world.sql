-- Blackrock Depths and Blackrock Spire: events like the original
-- Ring of Law: High Justice Grimstone walks a little faster, his lines come in the rhythm of the original
UPDATE `creature_template` SET `speed_walk`=1.14286 WHERE `entry`=10096;

-- The Seven: Doom'rel fights last, the credit of the encounter comes with his death
UPDATE `instance_encounters` SET `creditEntry`=9039 WHERE `entry`=243;

-- Doom'rel answers the challenge, Magmus warns when the doors of his hall open
DELETE FROM `creature_text` WHERE `CreatureID` IN (9039,9938) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(9039,0,0,'You have challenged the Seven, and now you will die!',14,0,100,0,0,0,0,4894,0,'Doom''rel SAY_CHALLENGED'),
(9938,0,0,'Emperor Thaurissan does not wish to be disturbed! Turn back now or face your doom, weak mortals!',14,0,100,0,0,0,0,5430,0,'Magmus SAY_DOORS_OPEN');

-- Gloom'rel: options with the text of the client instead of hard coded English text (the script shows them)
DELETE FROM `gossip_menu_option` WHERE `MenuID`=1945 AND `OptionID` IN (0,1);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(1945,0,0,'Gloom''rel, tell me your secrets!',4897,1,1,0,0,0,0,NULL,0,15595),
(1945,1,0,'I have paid your price, Gloom''rel.  Now, teach me your secrets!',4900,1,1,0,0,0,0,NULL,0,15595);

-- Ironhand Guardians: the statues spit fire only while Magmus fights
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=8982 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,8982,0,0,13,1,6,1,0,0,0,0,'','Ironhand Guardian - Gout of Flame only while Magmus fights');

-- Bael'Gar: his spawns are gone after a wipe
DELETE FROM `smart_scripts` WHERE `entryorguid`=9016 AND `source_type`=0 AND `id`=5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9016,0,5,0,7,0,100,512,0,0,0,0,0,41,0,0,0,0,0,0,11,9436,100,0,0,0,0,0,'Bael''Gar - On Evade - Despawn Spawn of Bael''Gar');

-- Lord Victor Nefarius in the arena of the Spire: own script (the one of the template belongs to Blackwing Lair)
UPDATE `creature` SET `ScriptName`='npc_victor_nefarius_stadium' WHERE `guid`=137967 AND `id`=10162;

-- The first group of the arena is summoned by the event
DELETE FROM `creature` WHERE `guid` IN (20,21,22,23) AND `map`=229 AND `id` IN (10442,10447);

-- Lines of the arena
DELETE FROM `creature_text` WHERE (`CreatureID`=10162 AND ((`GroupID`=2 AND `ID` IN (1,2)) OR `GroupID` IN (16,17))) OR (`CreatureID`=10429 AND ((`GroupID`=0 AND `ID` IN (1,2)) OR `GroupID`=3));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(10162,2,1,'Concentrate your attacks upon the healer!',14,0,100,0,0,0,0,5671,0,'Lord Victor Nefarius SAY_NEFARIUS_WAVE'),
(10162,2,2,'Sssplendid... Then let us watch as my children tear these mortals to pieces.',12,0,100,0,0,0,0,5663,0,'Lord Victor Nefarius SAY_NEFARIUS_WAVE'),
(10162,16,0,'%s paces back and forth in anticipation of the battle.',16,0,100,0,0,0,0,5721,0,'Lord Victor Nefarius EMOTE_NEFARIUS_PACES'),
(10162,17,0,'Do not consume the entire corpse just yet, children! Save room for dessert!',14,0,100,0,0,0,0,5716,0,'Lord Victor Nefarius SAY_NEFARIUS_PLAYER_DEAD'),
(10429,0,1,'Defilers!',14,0,100,0,0,0,0,5678,0,'Rend Blackhand SAY_REND_WAVE_DEAD'),
(10429,0,2,'Sire, let me join the fray! I shall tear their spines out with my bare hands!',14,0,100,0,0,0,0,5672,0,'Rend Blackhand SAY_REND_WAVE_DEAD'),
(10429,3,0,'WOOT!',14,0,100,0,0,0,0,5712,0,'Rend Blackhand SAY_REND_PLAYER_DEAD'),
(10429,3,1,'Consider yourself lucky, mortal. At least your corpse is still somewhat presentable.',14,0,100,0,0,0,0,5715,0,'Rend Blackhand SAY_REND_PLAYER_DEAD');

-- The Rookery: Father Flame starts the event of Solakar Flamewreath
UPDATE `gameobject_template` SET `ScriptName`='go_father_flame' WHERE `entry`=175245;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10264;
DELETE FROM `smart_scripts` WHERE `entryorguid`=10264 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10264,0,0,0,0,0,100,0,8000,12000,14000,18000,0,11,16727,0,0,0,0,0,1,0,0,0,0,0,0,0,'Solakar Flamewreath - In Combat - Cast ''War Stomp''');
DELETE FROM `creature_text` WHERE `CreatureID` IN (10683,10264) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(10683,0,0,'Intruders are destroying our eggs!  Stop!!',14,0,100,0,0,0,0,5538,0,'Rookery Hatcher SAY_HATCHER_INTRUDERS'),
(10264,0,0,'I am here!  Now, puny little worms, you will pay for your intrusion!',14,0,100,0,0,0,0,5547,0,'Solakar Flamewreath SAY_SOLAKAR_SPAWN');

-- General Drakkisath: his death ends Upper Blackrock Spire (330) for the dungeon finder
UPDATE `instance_encounters` SET `lastEncounterDungeon`=330 WHERE `entry`=280;

-- Pyroguard Emberseer gives no reputation with the Hydraxian Waterlords any more
DELETE FROM `creature_onkill_reward` WHERE `creature_id`=9816;

-- Gizrul the Slavener belongs to the dungeon once Halycon is dead (he was a summon that vanished after five minutes)
DELETE FROM `spawn_group_template` WHERE `groupId`=675;
INSERT INTO `spawn_group_template` (`groupId`,`groupName`,`groupFlags`) VALUES
(675,'Blackrock Spire - Gizrul the Slavener',4);
DELETE FROM `creature` WHERE `guid`=416400;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`curhealth`,`curmana`,`VerifiedBuild`) VALUES
(416400,10268,229,1583,1583,1,1,169,0,-167.9561,-411.7844,76.23057,1.53589,1000000,1,0,0);
DELETE FROM `spawn_group` WHERE `groupId`=675 AND `spawnType`=0 AND `spawnId`=416400;
INSERT INTO `spawn_group` (`groupId`,`spawnType`,`spawnId`) VALUES (675,0,416400);
DELETE FROM `instance_spawn_groups` WHERE `instanceMapId`=229 AND `bossStateId`=7 AND `spawnGroupId`=675;
INSERT INTO `instance_spawn_groups` (`instanceMapId`,`bossStateId`,`bossStates`,`spawnGroupId`,`flags`) VALUES (229,7,8,675,1);

-- Rend Blackhand waits longer behind the arena before he comes back on Gyth (Gyth fights about 95 seconds after the last group)
UPDATE `waypoint_data` SET `delay`=71000 WHERE `id`=1379680 AND `point`=6;

-- Rookery Hatchers run from egg to egg and hatch them
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_rookery_hatcher' WHERE `entry`=10683;
DELETE FROM `smart_scripts` WHERE `entryorguid`=10683 AND `source_type`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=15746;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,15746,0,0,31,0,5,175124,0,0,0,0,'','Hatch Rookery Egg - Rookery Egg');

-- Blackhand Incarcerators: a group, so that Pyroguard Emberseer can call all of them back after a wipe
DELETE FROM `spawn_group_template` WHERE `groupId`=676;
INSERT INTO `spawn_group_template` (`groupId`,`groupName`,`groupFlags`) VALUES
(676,'Blackrock Spire - Blackhand Incarcerators',0);
DELETE FROM `spawn_group` WHERE `spawnType`=0 AND `spawnId` BETWEEN 137920 AND 137926;
INSERT INTO `spawn_group` (`groupId`,`spawnType`,`spawnId`) VALUES
(676,0,137920),
(676,0,137921),
(676,0,137922),
(676,0,137923),
(676,0,137924),
(676,0,137925),
(676,0,137926);

-- The Seven of the Summoners' Tomb: a group, so that all of them can be called back after a wipe or a restart, also when their bodies are gone
DELETE FROM `spawn_group_template` WHERE `groupId`=679;
INSERT INTO `spawn_group_template` (`groupId`,`groupName`,`groupFlags`) VALUES
(679,'Blackrock Depths - The Seven',0);
DELETE FROM `spawn_group` WHERE `spawnType`=0 AND `spawnId` BETWEEN 91020 AND 91026;
INSERT INTO `spawn_group` (`groupId`,`spawnType`,`spawnId`) VALUES
(679,0,91020),
(679,0,91021),
(679,0,91022),
(679,0,91023),
(679,0,91024),
(679,0,91025),
(679,0,91026);
