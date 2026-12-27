-- Quests whose giver never appeared: Hallow's End, Midsummer Fire Festival, Brewfest, Un'Goro Crater, Ironforge, Alterac Valley.
-- Holiday persons and objects are there only while their event runs. A place or time without a source is marked with ESTIMATE.

-- ################ Hallow's End: 8311 Hallow's End Treats for Jesper! ################
-- Jesper stands on the holiday ground in front of Stormwind, where the quest map shows him. The exact spot is an ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (474500);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474500,15310,0,12,12,1,169,-9098.4,436.6,93.41,4.2,120,NULL); -- Jesper
DELETE FROM `game_event_creature` WHERE `guid` IN (474500);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (12,474500);

-- ################ Hallow's End: 11242 and 11403 Free at Last! ################
-- Sir Thomas shows himself in the Scarlet Monastery graveyard when the Headless Horseman is dead. The spot beside the grave is an ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (474501);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474501,23904,189,796,796,1,169,1768,1350,17.6,5.3,120,NULL); -- Sir Thomas
DELETE FROM `game_event_creature` WHERE `guid` IN (474501);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (12,474501);
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (23904);
DELETE FROM `smart_scripts` WHERE `entryorguid`=23904 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23904,0,0,0,11,0,100,0,0,0,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sir Thomas - On Respawn - not to be seen'),
(23904,0,1,0,60,0,100,1,2000,2000,2000,2000,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sir Thomas - Headless Horseman is dead - appears');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=23904 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,23904,0,0,13,1,8,3,2,0,0,0,'','Sir Thomas - only when the Headless Horseman is dead');

-- ################ Hallow's End: 28975 Candy Bucket, the Krazzworks ################
-- The place comes from the data of the bucket itself.
DELETE FROM `gameobject` WHERE `guid` IN (472740);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472740,208152,0,4922,5136,1,169,-4086.5,-6409.46,39.998,1.79769,0,0,0.782608,0.622514,300,255,1); -- Candy Bucket
DELETE FROM `game_event_gameobject` WHERE `guid` IN (472740);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (12,472740);

-- ################ Hallow's End: the stolen crate, 29392 to 29411 (Alliance) and 29415 to 29428 (Horde) ################
-- Anson Hastings and Hudson Barnes / Delian Sunshade stand where the quest map shows them, exact spots and facings are an ESTIMATE.
-- Sanath Lim-yo, Maxim the Sly and the crate in the Ruins of Lordaeron have known places. The places in the catacombs of Stormwind are an ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (474502,474503,474504,474505,474506,474507,474508,474509,474510,474511);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474502,53949,0,1519,5148,1,169,-8870.5,679.5,97.9,5.9,120,NULL), -- Anson Hastings, Gilded Rose
(474503,53950,0,1519,4411,1,169,-8514,1305.5,6.1,1.2,120,NULL), -- Hired Courier, dead in the cabin of his ship
(474504,54118,0,1519,5150,1,169,-8385,591.5,97.78,0.1,120,NULL), -- Hudson Barnes, Golden Keg
(474505,54170,1,1637,5168,1,169,1909,-4755,38.92,6.2,120,NULL), -- Delian Sunshade, the Wyvern's Tail
(474506,53966,0,1519,4411,1,169,-8514.7,1307.5,6.1,0,120,33555200), -- spider summoner in the cabin
(474507,53966,1,14,374,1,169,1470.1,-5008.9,12.6,0,120,33555200), -- spider summoner on the pier of the goblin ship
(474508,54072,0,1519,5704,1,169,-8502.8,762.8,72.03,2.0,120,768), -- Sanath Lim-yo, catacombs
(474509,54205,0,1519,5704,1,169,-8506.8,762.6,72.03,0.8,120,768), -- Ren Quickhand, dead
(474510,54072,0,85,153,1,169,1584.16,62.7448,62.6198,4.76475,120,768), -- Sanath Lim-yo, Ruins of Lordaeron
(474511,54169,0,85,153,1,169,1583.46,59.1944,62.6198,1.71042,120,768); -- Maxim the Sly, dead
DELETE FROM `game_event_creature` WHERE `guid` IN (474502,474503,474504,474505,474506,474507,474508,474509,474510,474511);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (12,474502),(12,474503),(12,474504),(12,474505),(12,474506),(12,474507),(12,474508),(12,474509),(12,474510),(12,474511);
DELETE FROM `creature_addon` WHERE `guid` IN (474503,474509,474511);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`auras`) VALUES (474503,7,1,''),(474509,7,1,'29266 100600'),(474511,7,1,'29266 100600');
DELETE FROM `gameobject` WHERE `guid` IN (472741,472742);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472741,209072,0,1519,5704,1,169,-8504.6,764.4,72.03,1.0,0,0,0.479426,0.877583,120,255,1), -- Stolen Crate, catacombs
(472742,209094,0,85,153,1,169,1584.25,61.2153,62.5365,6.26573,0,0,0.008728,-0.999962,120,255,1); -- Stolen Crate, Ruins of Lordaeron
DELETE FROM `game_event_gameobject` WHERE `guid` IN (472741,472742);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (12,472741),(12,472742);
-- 29392: the client has an area trigger in the cabin.
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6911;
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES (6911,29392);
-- 29398 and 29416 Fencing the Goods: spiders run from the ship to the auction house, only a player with the quest sees them. The auctioneer is asked there, the talk gives the credit.
-- Simplified: on the Horde side the spiders start on the pier, not in the cabin. How often a spider starts and its way are an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (8719,53965,53966,54148);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|768 WHERE `entry` IN (53965,54148);
DELETE FROM `creature_template_addon` WHERE `entry` IN (53965,54148);
INSERT INTO `creature_template_addon` (`entry`,`SheathState`,`auras`) VALUES (53965,1,'100512'),(54148,1,'100512');
DELETE FROM `spell_area` WHERE `spell`=100618;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (100618,1519,29398,0,0,0,2,3,8,0),(100618,14,29416,0,0,0,2,3,8,0),(100618,1637,29416,0,0,0,2,3,8,0);
DELETE FROM `spell_target_position` WHERE `ID`=100760;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`Orientation`,`VerifiedBuild`) VALUES (100760,0,1,1470.1,-5008.9,12.6,3.1,0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=-474506 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-474506,0,0,0,10,0,100,0,1,14,4000,4000,1,11,100504,2,0,0,0,0,1,0,0,0,0,0,0,0,'Spider Summoner - Player with quest 29398 near - calls a spider');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-474506 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,-474506,0,0,9,0,29398,0,0,0,0,0,'','Spider Summoner - only during quest 29398');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-474507 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-474507,0,0,0,10,0,100,0,1,30,4000,4000,1,11,100760,2,0,0,0,0,1,0,0,0,0,0,0,0,'Spider Summoner - Player with quest 29416 near - calls a spider');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-474507 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,-474507,0,0,9,0,29416,0,0,0,0,0,'','Spider Summoner - only during quest 29416');
DELETE FROM `waypoints` WHERE `entry` IN (237280,237281);
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(237280,1,-8509.6,1336.8,6.3,'Eerie Spider'),
(237280,2,-8501.2,1344.0,6.1,'Eerie Spider'),
(237280,3,-8498.5,1344.0,5.0,'Eerie Spider'),
(237280,4,-8485.3,1332.4,5.5,'Eerie Spider'),
(237280,5,-8479,1305,5.3,'Eerie Spider'),
(237280,6,-8480.0,1258.7,5.5,'Eerie Spider'),
(237280,7,-8480.0,1200.0,5.7,'Eerie Spider'),
(237280,8,-8478,1163,18.3,'Eerie Spider'),
(237280,9,-8512,1120,18.1,'Eerie Spider'),
(237280,10,-8533.3,1077.7,19.0,'Eerie Spider'),
(237280,11,-8565.7,1119.2,19.6,'Eerie Spider'),
(237280,12,-8587.6,1107.6,24.0,'Eerie Spider'),
(237280,13,-8585.7,1074,36.4,'Eerie Spider'),
(237280,14,-8565.3,1045.3,52.9,'Eerie Spider'),
(237280,15,-8548.8,1034.1,59.6,'Eerie Spider'),
(237280,16,-8522.7,1002.7,59.6,'Eerie Spider'),
(237280,17,-8500.9,1001.5,61.4,'Eerie Spider'),
(237280,18,-8488.1,986.3,72.6,'Eerie Spider'),
(237280,19,-8476,990.5,79.3,'Eerie Spider'),
(237280,20,-8471.2,983.6,79.2,'Eerie Spider'),
(237280,21,-8489.3,967.7,96.1,'Eerie Spider'),
(237280,22,-8503.6,960,96.1,'Eerie Spider'),
(237280,23,-8493.6,896,99.8,'Eerie Spider'),
(237280,24,-8538.5,898.3,101,'Eerie Spider'),
(237280,25,-8567.2,891.6,100.6,'Eerie Spider'),
(237280,26,-8608,853.3,97,'Eerie Spider'),
(237280,27,-8656,773.1,97.3,'Eerie Spider'),
(237280,28,-8665.5,741.6,97.6,'Eerie Spider'),
(237280,29,-8701.5,718,97.6,'Eerie Spider'),
(237280,30,-8718.3,732.4,98.4,'Eerie Spider'),
(237280,31,-8740.4,714.8,99.6,'Eerie Spider'),
(237280,32,-8734.1,704,99.2,'Eerie Spider'),
(237280,33,-8773.5,671.5,103.7,'Eerie Spider'),
(237280,34,-8811.6,680.9,99.4,'Eerie Spider'),
(237280,35,-8846.8,666,98.1,'Eerie Spider'),
(237280,36,-8841.6,647.6,98.2,'Eerie Spider'),
(237280,37,-8816,658,99.6,'Eerie Spider');
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(237281,1,1439.5,-5007.9,11.8,'Eerie Spider'),
(237281,2,1433.5,-4950.8,11.8,'Eerie Spider'),
(237281,3,1427.7,-4946.8,13.3,'Eerie Spider'),
(237281,4,1428.5,-4909.5,12.0,'Eerie Spider'),
(237281,5,1418.7,-4906.7,11.6,'Eerie Spider'),
(237281,6,1418.7,-4885.3,11.7,'Eerie Spider'),
(237281,7,1408.0,-4874.7,12.8,'Eerie Spider'),
(237281,8,1398.0,-4818.9,23.2,'Eerie Spider'),
(237281,9,1376.0,-4800.0,26.1,'Eerie Spider'),
(237281,10,1376.0,-4714.7,28.6,'Eerie Spider'),
(237281,11,1360.0,-4693.3,28.4,'Eerie Spider'),
(237281,12,1362.0,-4673.3,28.1,'Eerie Spider'),
(237281,13,1333.3,-4650.7,24.1,'Eerie Spider'),
(237281,14,1337.9,-4567.7,32.2,'Eerie Spider'),
(237281,15,1325.7,-4545.1,26.4,'Eerie Spider'),
(237281,16,1325.9,-4525.6,26.0,'Eerie Spider'),
(237281,17,1376.0,-4480.0,30.1,'Eerie Spider'),
(237281,18,1370.7,-4442.0,30.0,'Eerie Spider'),
(237281,19,1383.2,-4400.1,30.6,'Eerie Spider'),
(237281,20,1373.3,-4392.7,29.6,'Eerie Spider'),
(237281,21,1372.8,-4377.5,26.1,'Eerie Spider'),
(237281,22,1382.1,-4366.4,26.1,'Eerie Spider'),
(237281,23,1420.8,-4365.6,25.6,'Eerie Spider'),
(237281,24,1436.5,-4416.0,25.6,'Eerie Spider'),
(237281,25,1444.8,-4422.5,25.6,'Eerie Spider'),
(237281,26,1492.9,-4421.2,24.1,'Eerie Spider'),
(237281,27,1495.6,-4432.3,25.2,'Eerie Spider'),
(237281,28,1535.2,-4423.2,21.0,'Eerie Spider'),
(237281,29,1600.0,-4426.7,14.4,'Eerie Spider'),
(237281,30,1604.9,-4418.8,14.8,'Eerie Spider'),
(237281,31,1614.3,-4419.9,16.0,'Eerie Spider'),
(237281,32,1634.0,-4444.0,17.3,'Eerie Spider');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53965 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53965,0,0,0,54,0,100,0,0,0,0,0,0,53,1,237280,0,0,0,0,1,0,0,0,0,0,0,0,'Eerie Spider - Just Summoned - runs to the auction house'),
(53965,0,1,0,58,0,100,0,37,237280,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Eerie Spider - End of the way - gone after a moment');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54148 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54148,0,0,0,54,0,100,0,0,0,0,0,0,53,1,237281,0,0,0,0,1,0,0,0,0,0,0,0,'Eerie Spider - Just Summoned - runs to the auction house'),
(54148,0,1,0,58,0,100,0,32,237281,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Eerie Spider - End of the way - gone after a moment');
-- The auctioneers. A line reminds the player to ask as soon as the auction house is entered.
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12941 AND `OptionID`=1;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12949 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`VerifiedBuild`) SELECT 12949,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1,0 FROM `broadcast_text` WHERE `ID`=52757;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12941 AND `SourceEntry`=1 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12941,1,0,0,9,0,29398,0,0,0,0,0,'','Auctioneer Fitch - question only during quest 29398');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12949 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12949,0,0,0,9,0,29416,0,0,0,0,0,'','Auctioneer Drezmit - question only during quest 29416');
DELETE FROM `creature_text` WHERE `CreatureID`=8719 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 8719,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Fitch - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52638;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 8719,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Fitch - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52639;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 8719,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Fitch - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52640;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 8719,3,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Auctioneer Fitch - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52732;
DELETE FROM `creature_text` WHERE `CreatureID`=44866 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44866,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Drezmit - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52759;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44866,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Drezmit - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52760;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44866,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Auctioneer Drezmit - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52761;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44866,3,0,IF(`Text`<>'',`Text`,`Text1`),42,0,100,0,0,0,0,`ID`,0,'Auctioneer Drezmit - Fencing the Goods' FROM `broadcast_text` WHERE `ID`=52755;
DELETE FROM `smart_scripts` WHERE `entryorguid`=8719 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8719,0,0,1,62,0,100,0,12941,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Auctioneer Fitch - Gossip - closed'),
(8719,0,1,2,61,0,100,0,0,0,0,0,0,85,100529,2,0,0,0,0,7,0,0,0,0,0,0,0,'Auctioneer Fitch - Linked - credit for quest 29398'),
(8719,0,2,0,61,0,100,0,0,0,0,0,0,80,871900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Fitch - Linked - answers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=871900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(871900,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Fitch - Script - answer'),
(871900,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Fitch - Script - answer'),
(871900,9,2,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Fitch - Script - answer');
DELETE FROM `smart_scripts` WHERE `entryorguid`=44866 AND `source_type`=0 AND `id` IN (1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44866,0,1,2,62,0,100,0,12949,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Auctioneer Drezmit - Gossip - closed'),
(44866,0,2,3,61,0,100,0,0,0,0,0,0,85,100529,2,0,0,0,0,7,0,0,0,0,0,0,0,'Auctioneer Drezmit - Linked - credit for quest 29416'),
(44866,0,3,0,61,0,100,0,0,0,0,0,0,80,4486600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Drezmit - Linked - answers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4486600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4486600,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Drezmit - Script - answer'),
(4486600,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Drezmit - Script - answer'),
(4486600,9,2,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Auctioneer Drezmit - Script - answer');
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6912,6921,6916,6924);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6912,'SmartTrigger'),(6921,'SmartTrigger'),(6916,'SmartTrigger'),(6924,'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6912 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6912,2,0,0,46,0,100,0,6912,0,0,0,0,1,3,0,0,0,0,0,10,314059,8719,0,0,0,0,0,'Area trigger - Quest 29398 - reminds the player to ask the auctioneer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6912 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6912,2,0,9,0,29398,0,0,0,0,0,'','Area trigger - only during quest 29398');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6921 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6921,2,0,0,46,0,100,0,6921,0,0,0,0,1,3,0,0,0,0,0,10,287254,44866,0,0,0,0,0,'Area trigger - Quest 29416 - reminds the player to ask the auctioneer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6921 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6921,2,0,9,0,29416,0,0,0,0,0,'','Area trigger - only during quest 29416');
-- 29402 and 29426 Taking Precautions: Blood Nettle did not exist. It grows north of Stormwind and in the Valley of Wisdom, where the quest map shows it. Spots, number and respawn time are an ESTIMATE.
DELETE FROM `gameobject_template` WHERE `entry`=209059;
INSERT INTO `gameobject_template` (`entry`,`type`,`displayId`,`name`,`IconName`,`castBarCaption`,`unk1`,`size`,`Data0`,`Data1`,`Data3`,`AIName`,`ScriptName`,`VerifiedBuild`) VALUES (209059,3,10249,'Blood Nettle','GatherHerbs','','',1,1702,39847,1,'','',0);
DELETE FROM `gameobject_questitem` WHERE `GameObjectEntry`=209059;
INSERT INTO `gameobject_questitem` (`GameObjectEntry`,`Idx`,`ItemId`,`VerifiedBuild`) VALUES (209059,0,71035,0);
DELETE FROM `gameobject_loot_template` WHERE `Entry`=39847;
INSERT INTO `gameobject_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES (39847,71035,0,100,1,0,1,0,1,1,'Blood Nettle');
DELETE FROM `gameobject` WHERE `guid` IN (472760,472761,472762,472763,472764,472765,472766,472767,472768,472769,472770,472771,472772,472773,472774,472775,472776,472777,472778,472779);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472760,209059,0,1519,5316,1,169,-8190,640,69.48,0.0,0,0,0.0,1.0,60,255,1), -- Blood Nettle, north of Stormwind
(472761,209059,0,1519,5397,1,169,-8080,740,67.49,1.7,0,0,0.75128,0.659983,60,255,1), -- Blood Nettle, north of Stormwind
(472762,209059,0,1519,5397,1,169,-8100,800,67.41,3.4,0,0,0.991665,-0.128844,60,255,1), -- Blood Nettle, north of Stormwind
(472763,209059,0,1519,5397,1,169,-8160,820,66.12,5.1,0,0,0.557684,-0.830054,60,255,1), -- Blood Nettle, north of Stormwind
(472764,209059,0,1519,5397,1,169,-8200,770,71.64,0.52,0,0,0.257081,0.96639,60,255,1), -- Blood Nettle, north of Stormwind
(472765,209059,0,1519,5316,1,169,-8240,720,68.0,2.22,0,0,0.895699,0.444662,60,255,1), -- Blood Nettle, north of Stormwind
(472766,209059,0,1519,5398,1,169,-8120,880,70.21,3.92,0,0,0.925212,-0.379452,60,255,1), -- Blood Nettle, north of Stormwind
(472767,209059,0,1519,5398,1,169,-8170,920,71.59,5.62,0,0,0.325549,-0.945525,60,255,1), -- Blood Nettle, north of Stormwind
(472768,209059,0,1519,5398,1,169,-8070,900,70.75,1.04,0,0,0.49688,0.867819,60,255,1), -- Blood Nettle, north of Stormwind
(472769,209059,0,1519,5316,1,169,-8270,690,73.81,2.74,0,0,0.979908,0.19945,60,255,1), -- Blood Nettle, north of Stormwind
(472770,209059,1,1637,5171,1,169,1930,-4350,23.77,0.0,0,0,0.0,1.0,60,255,1), -- Blood Nettle, Valley of Wisdom
(472771,209059,1,1637,5171,1,169,1880,-4312,23.58,1.7,0,0,0.75128,0.659983,60,255,1), -- Blood Nettle, Valley of Wisdom
(472772,209059,1,1637,5171,1,169,1905,-4300,23.73,3.4,0,0,0.991665,-0.128844,60,255,1), -- Blood Nettle, Valley of Wisdom
(472773,209059,1,1637,5171,1,169,1935,-4303,24.3,5.1,0,0,0.557684,-0.830054,60,255,1), -- Blood Nettle, Valley of Wisdom
(472774,209059,1,1637,5171,1,169,1955,-4352,23.79,0.52,0,0,0.257081,0.96639,60,255,1), -- Blood Nettle, Valley of Wisdom
(472775,209059,1,1637,5171,1,169,1893,-4350,23.98,2.22,0,0,0.895699,0.444662,60,255,1), -- Blood Nettle, Valley of Wisdom
(472776,209059,1,1637,5171,1,169,1915,-4225,37.26,3.92,0,0,0.925212,-0.379452,60,255,1), -- Blood Nettle, Valley of Wisdom
(472777,209059,1,1637,5171,1,169,1902,-4195,37.27,5.62,0,0,0.325549,-0.945525,60,255,1), -- Blood Nettle, Valley of Wisdom
(472778,209059,1,1637,5171,1,169,1968,-4222,37.09,1.04,0,0,0.49688,0.867819,60,255,1), -- Blood Nettle, Valley of Wisdom
(472779,209059,1,1637,5171,1,169,1988,-4240,37.27,2.74,0,0,0.979908,0.19945,60,255,1); -- Blood Nettle, Valley of Wisdom
DELETE FROM `game_event_gameobject` WHERE `guid` IN (472760,472761,472762,472763,472764,472765,472766,472767,472768,472769,472770,472771,472772,472773,472774,472775,472776,472777,472778,472779);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (12,472760),(12,472761),(12,472762),(12,472763),(12,472764),(12,472765),(12,472766),(12,472767),(12,472768),(12,472769),(12,472770),(12,472771),(12,472772),(12,472773),(12,472774),(12,472775),(12,472776),(12,472777),(12,472778),(12,472779);
-- 29403 and 29427 The Collector's Agent: Sanath notices the player and frees a voidwalker for every player with the quest, then he flees and comes back for the next player.
-- The voidwalker of the original has the level of the player. Here it has level 10, the lowest level of the quest. Townspeople and guards leave it to the player. Times are an ESTIMATE.
UPDATE `creature_template` SET `minlevel`=10, `maxlevel`=10, `faction`=14, `unit_flags`=512, `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=54114;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54114 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54114,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Unleashed Void - Just Summoned - attacks');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (54072);
DELETE FROM `creature_text` WHERE `CreatureID`=54072 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54072,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sanath Lim-yo - The Collector''s Agent' FROM `broadcast_text` WHERE `ID`=52710;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54072,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sanath Lim-yo - The Collector''s Agent' FROM `broadcast_text` WHERE `ID`=52711;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54072,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Sanath Lim-yo - The Collector''s Agent' FROM `broadcast_text` WHERE `ID`=52717;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-474508 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-474508,0,0,0,38,0,100,0,1,1,0,0,0,80,5407200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Player of quest 29403 comes - talk'),
(-474508,0,1,0,10,0,100,0,1,18,4000,4000,1,80,5407200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Player of quest 29403 is near - talk');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=-474508 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,-474508,0,0,9,0,29403,0,0,0,0,0,'','Sanath Lim-yo - only during quest 29403');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6916 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6916,2,0,0,46,0,100,0,6916,0,0,0,0,45,1,1,0,0,0,0,10,474508,54072,0,0,0,0,0,'Area trigger - Quest 29403 - Sanath Lim-yo notices the player');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6916 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6916,2,0,9,0,29403,0,0,0,0,0,'','Area trigger - only during quest 29403');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=100668 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,100668,0,0,9,0,29403,0,0,0,0,0,'','Unleashed Void - only for a player with quest 29403');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5407200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5407200,9,0,0,0,0,100,0,200,200,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - talk to the thief'),
(5407200,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - notices the player'),
(5407200,9,2,0,0,0,100,0,4500,4500,0,0,0,5,16,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - opens the crate'),
(5407200,9,3,0,0,0,100,0,1000,1000,0,0,0,86,100668,2,18,20,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - a voidwalker for every player'),
(5407200,9,4,0,0,0,100,0,2000,2000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - surprised'),
(5407200,9,5,0,0,0,100,0,3000,3000,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - flees'),
(5407200,9,6,0,0,0,100,0,22000,22000,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - back for the next player');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-474510 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-474510,0,0,0,38,0,100,0,1,1,0,0,0,80,5407201,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Player of quest 29427 comes - talk'),
(-474510,0,1,0,10,0,100,0,1,18,4000,4000,1,80,5407201,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Player of quest 29427 is near - talk');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=-474510 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,-474510,0,0,9,0,29427,0,0,0,0,0,'','Sanath Lim-yo - only during quest 29427');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6924 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6924,2,0,0,46,0,100,0,6924,0,0,0,0,45,1,1,0,0,0,0,10,474510,54072,0,0,0,0,0,'Area trigger - Quest 29427 - Sanath Lim-yo notices the player');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6924 AND `SourceId`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6924,2,0,9,0,29427,0,0,0,0,0,'','Area trigger - only during quest 29427');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=100789 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,100789,0,0,9,0,29427,0,0,0,0,0,'','Unleashed Void - only for a player with quest 29427');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5407201 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5407201,9,0,0,0,0,100,0,200,200,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - talk to the thief'),
(5407201,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - notices the player'),
(5407201,9,2,0,0,0,100,0,4500,4500,0,0,0,5,16,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - opens the crate'),
(5407201,9,3,0,0,0,100,0,1000,1000,0,0,0,86,100789,2,18,20,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - a voidwalker for every player'),
(5407201,9,4,0,0,0,100,0,2000,2000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - surprised'),
(5407201,9,5,0,0,0,100,0,3000,3000,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - flees'),
(5407201,9,6,0,0,0,100,0,22000,22000,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sanath Lim-yo - Script - back for the next player');
-- 29411 and 29428 What Now?: the player chooses who gets the crate. Either way the spell goes wrong and the crate stays for The Creepy Crate (29413, 29429), which had no giver.
-- What Now? can be done only once, so the crate is there again for a player who left without it and comes back to one of the four persons.
-- The lines and their order are known, the times, ways and the place of the crate are an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (53949,54118,54141,54170);
DELETE FROM `creature_text` WHERE `CreatureID`=53949 AND `GroupID` IN (0,1,2,3,4,5,6);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52730;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52731;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52718;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52720;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52721;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52723;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53949,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anson Hastings - What Now?' FROM `broadcast_text` WHERE `ID`=52751;
DELETE FROM `creature_text` WHERE `CreatureID`=54118 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54118,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - What Now?' FROM `broadcast_text` WHERE `ID`=52753;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54118,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - What Now?' FROM `broadcast_text` WHERE `ID`=52719;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54118,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - What Now?' FROM `broadcast_text` WHERE `ID`=52722;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54118,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - What Now?' FROM `broadcast_text` WHERE `ID`=52750;
DELETE FROM `creature_text` WHERE `CreatureID`=54141 AND `GroupID` IN (0,1,2,3,4,5);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52817;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52813;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52814;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52815;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52816;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54141,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Edgar Goodwin - What Now?' FROM `broadcast_text` WHERE `ID`=52751;
DELETE FROM `creature_text` WHERE `CreatureID`=54170 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54170,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - What Now?' FROM `broadcast_text` WHERE `ID`=52809;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54170,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - What Now?' FROM `broadcast_text` WHERE `ID`=52810;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54170,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - What Now?' FROM `broadcast_text` WHERE `ID`=52811;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54170,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - What Now?' FROM `broadcast_text` WHERE `ID`=52812;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53949 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53949,0,0,0,20,0,100,0,29411,0,0,0,0,80,5394900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Quest 29411 rewarded - spell of transformation'),
(53949,0,1,0,54,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-8381.6,592,97.78,0,'Anson Hastings - Just Summoned - walks to the table'),
(53949,0,2,0,10,1,100,0,1,12,5000,5000,1,50,209076,180,0,0,0,0,8,0,0,0,-8871.6,677.4,97.9,0.6,'Anson Hastings - Player without The Creepy Crate is near - the crate is there again'),
(53949,0,3,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Reset - no scene runs');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53949 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,53949,0,0,31,1,3,53949,474502,0,0,0,'','Anson Hastings - only at the usual place, not as the guest at the table');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=53949 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,53949,0,0,8,0,29411,0,0,0,0,0,'','Anson Hastings - the crate was handed over'),
(22,3,53949,0,0,8,0,29413,0,0,1,0,0,'','Anson Hastings - The Creepy Crate is not done'),
(22,3,53949,0,0,30,1,209076,15,0,1,0,0,'','Anson Hastings - no crate stands there'),
(22,3,53949,0,0,31,1,3,53949,474502,0,0,0,'','Anson Hastings - only at the usual place');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5394900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5394900,9,0,0,0,0,100,0,100,100,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - the scene takes care of the crate'),
(5394900,9,1,0,0,0,100,0,100,100,0,0,0,41,0,0,0,0,0,0,20,209076,15,0,0,0,0,0,'Anson Hastings - Script - an older crate is gone'),
(5394900,9,2,0,0,0,100,0,100,100,0,0,0,50,209076,180,0,0,0,0,8,0,0,0,-8871.6,677.4,97.9,0.6,'Anson Hastings - Script - the crate stands beside him'),
(5394900,9,3,0,0,0,100,0,200,200,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - talk'),
(5394900,9,4,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - talk'),
(5394900,9,5,0,0,0,100,0,4500,4500,0,0,0,11,100671,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - spell of transformation'),
(5394900,9,6,0,0,0,100,0,15100,15100,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - lies dead'),
(5394900,9,7,0,0,0,100,0,6000,6000,0,0,0,28,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - the next player may come'),
(5394900,9,8,0,0,0,100,0,500,500,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-8870.5,679.5,97.9,0,'Anson Hastings - Script - back to the place'),
(5394900,9,9,0,0,0,100,0,4000,4000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,-8870.5,679.5,97.9,5.9,'Anson Hastings - Script - back to the place'),
(5394900,9,10,0,0,0,100,0,500,500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anson Hastings - Script - scene over');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54141 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54141,0,0,0,20,0,100,0,29428,0,0,0,0,80,5414100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Quest 29428 rewarded - spell of transformation'),
(54141,0,1,0,54,0,100,0,0,0,0,0,0,69,1,0,1,0,0,0,8,0,0,0,1911.8,-4755.6,38.93,0,'Edgar Goodwin - Just Summoned - walks to the table'),
(54141,0,2,0,10,1,100,0,1,12,5000,5000,1,50,209095,180,0,0,0,0,8,0,0,0,1584.6,-4453.6,16.05,0.4,'Edgar Goodwin - Player without The Creepy Crate is near - the crate is there again'),
(54141,0,3,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Reset - no scene runs');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=54141 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,54141,0,0,31,1,3,54141,362089,0,0,0,'','Edgar Goodwin - only at the usual place, not as the guest at the table');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=54141 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,54141,0,0,8,0,29428,0,0,0,0,0,'','Edgar Goodwin - the crate was handed over'),
(22,3,54141,0,0,8,0,29429,0,0,1,0,0,'','Edgar Goodwin - The Creepy Crate is not done'),
(22,3,54141,0,0,30,1,209095,15,0,1,0,0,'','Edgar Goodwin - no crate stands there'),
(22,3,54141,0,0,31,1,3,54141,362089,0,0,0,'','Edgar Goodwin - only at the usual place');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5414100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5414100,9,0,0,0,0,100,0,100,100,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - the scene takes care of the crate'),
(5414100,9,1,0,0,0,100,0,100,100,0,0,0,41,0,0,0,0,0,0,20,209095,15,0,0,0,0,0,'Edgar Goodwin - Script - an older crate is gone'),
(5414100,9,2,0,0,0,100,0,100,100,0,0,0,50,209095,180,0,0,0,0,8,0,0,0,1584.6,-4453.6,16.05,0.4,'Edgar Goodwin - Script - the crate stands beside him'),
(5414100,9,3,0,0,0,100,0,200,200,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - talk'),
(5414100,9,4,0,0,0,100,0,7000,7000,0,0,0,11,100792,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - spell of transformation'),
(5414100,9,5,0,0,0,100,0,15100,15100,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - lies dead'),
(5414100,9,6,0,0,0,100,0,6000,6000,0,0,0,28,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - the next player may come'),
(5414100,9,7,0,0,0,100,0,500,500,0,0,0,69,2,0,0,0,0,0,8,0,0,0,1586.82,-4452.78,16.13,0,'Edgar Goodwin - Script - back to the place'),
(5414100,9,8,0,0,0,100,0,4000,4000,0,0,0,66,0,0,0,0,0,0,8,0,0,0,1586.82,-4452.78,16.13,4.1,'Edgar Goodwin - Script - back to the place'),
(5414100,9,9,0,0,0,100,0,500,500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Edgar Goodwin - Script - scene over');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54118 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54118,0,0,0,20,0,100,0,29411,0,0,0,0,80,5411800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Quest 29411 rewarded - the exchange'),
(54118,0,1,0,10,1,100,0,1,12,5000,5000,1,50,209076,180,0,0,0,0,8,0,0,0,-8385,594.6,97.78,5.5,'Hudson Barnes - Player without The Creepy Crate is near - the crate is there again'),
(54118,0,2,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Reset - no scene runs');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=54118 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,54118,0,0,8,0,29411,0,0,0,0,0,'','Hudson Barnes - the crate was handed over'),
(22,2,54118,0,0,8,0,29413,0,0,1,0,0,'','Hudson Barnes - The Creepy Crate is not done'),
(22,2,54118,0,0,30,1,209076,15,0,1,0,0,'','Hudson Barnes - no crate stands there'),
(22,2,54118,0,0,31,1,3,54118,474504,0,0,0,'','Hudson Barnes - only at the usual place');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5411800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5411800,9,0,0,0,0,100,0,100,100,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - the scene takes care of the crate'),
(5411800,9,1,0,0,0,100,0,100,100,0,0,0,41,0,0,0,0,0,0,20,209076,15,0,0,0,0,0,'Hudson Barnes - Script - an older crate is gone'),
(5411800,9,2,0,0,0,100,0,100,100,0,0,0,50,209076,180,0,0,0,0,8,0,0,0,-8385,594.6,97.78,5.5,'Hudson Barnes - Script - the crate stands beside him'),
(5411800,9,3,0,0,0,100,0,200,200,0,0,0,12,53949,3,90000,0,0,0,8,0,0,0,-8372,591,97,3.1,'Hudson Barnes - Script - Anson Hastings comes in'),
(5411800,9,4,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,5,0,0,0,100,0,6000,6000,0,0,0,1,2,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,6,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,7,0,0,0,100,0,6500,6500,0,0,0,1,3,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,8,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,9,0,0,0,100,0,7500,7500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,10,0,0,0,100,0,5500,5500,0,0,0,1,5,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,11,0,0,0,100,0,4500,4500,0,0,0,86,100671,0,19,53949,20,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - Anson Hastings casts the spell of transformation'),
(5411800,9,12,0,0,0,100,0,3100,3100,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,13,0,0,0,100,0,4000,4000,0,0,0,1,6,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5411800,9,14,0,0,0,100,0,4500,4500,0,0,0,51,0,0,0,0,0,0,19,53949,20,0,0,0,0,0,'Hudson Barnes - Script - Anson Hastings dies'),
(5411800,9,15,0,0,0,100,0,500,500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - scene over');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54170 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54170,0,0,0,20,0,100,0,29428,0,0,0,0,80,5417000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Quest 29428 rewarded - the exchange'),
(54170,0,1,0,10,1,100,0,1,12,5000,5000,1,50,209095,180,0,0,0,0,8,0,0,0,1907.6,-4753.4,38.92,0.4,'Delian Sunshade - Player without The Creepy Crate is near - the crate is there again'),
(54170,0,2,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Reset - no scene runs');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=54170 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,54170,0,0,8,0,29428,0,0,0,0,0,'','Delian Sunshade - the crate was handed over'),
(22,2,54170,0,0,8,0,29429,0,0,1,0,0,'','Delian Sunshade - The Creepy Crate is not done'),
(22,2,54170,0,0,30,1,209095,15,0,1,0,0,'','Delian Sunshade - no crate stands there'),
(22,2,54170,0,0,31,1,3,54170,474505,0,0,0,'','Delian Sunshade - only at the usual place');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5417000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5417000,9,0,0,0,0,100,0,100,100,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - the scene takes care of the crate'),
(5417000,9,1,0,0,0,100,0,100,100,0,0,0,41,0,0,0,0,0,0,20,209095,15,0,0,0,0,0,'Delian Sunshade - Script - an older crate is gone'),
(5417000,9,2,0,0,0,100,0,100,100,0,0,0,50,209095,180,0,0,0,0,8,0,0,0,1907.6,-4753.4,38.92,0.4,'Delian Sunshade - Script - the crate stands beside him'),
(5417000,9,3,0,0,0,100,0,200,200,0,0,0,12,54141,3,90000,0,0,0,8,0,0,0,1916,-4753.6,38.93,3.5,'Delian Sunshade - Script - Edgar Goodwin comes in'),
(5417000,9,4,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,5,0,0,0,100,0,6500,6500,0,0,0,1,1,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,6,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,7,0,0,0,100,0,5000,5000,0,0,0,1,2,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,8,0,0,0,100,0,6500,6500,0,0,0,1,3,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,9,0,0,0,100,0,6500,6500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,10,0,0,0,100,0,5500,5500,0,0,0,1,4,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,11,0,0,0,100,0,4500,4500,0,0,0,86,100792,0,19,54141,20,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - Edgar Goodwin casts the spell of transformation'),
(5417000,9,12,0,0,0,100,0,3100,3100,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,13,0,0,0,100,0,4000,4000,0,0,0,1,5,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5417000,9,14,0,0,0,100,0,4500,4500,0,0,0,51,0,0,0,0,0,0,19,54141,20,0,0,0,0,0,'Delian Sunshade - Script - Edgar Goodwin dies'),
(5417000,9,15,0,0,0,100,0,500,500,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - scene over');
DELETE FROM `gameobject_queststarter` WHERE `id` IN (209076,209095) AND `quest` IN (29413,29429);
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES (209076,29413),(209095,29429);
UPDATE `quest_template_addon` SET `PrevQuestID`=29411 WHERE `ID`=29413;
UPDATE `quest_template_addon` SET `PrevQuestID`=29428 WHERE `ID`=29429;

-- ################ Midsummer Fire Festival: the bonfires of 2011, 28923, 28925, 28928 to 28933 and the quests for desecrating them ################
-- The places are known from maps to a few yards, height, facing and the place of the keeper beside the fire are an ESTIMATE. Which fire object belongs to which zone follows from their order and faction (ESTIMATE).
DELETE FROM `creature` WHERE `guid` IN (474520,474521,474522,474523,474524,474525,474526,474527);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474520,51575,1,16,4821,1,169,3413.5,-6682,52.7,0.0,300,NULL), -- Azshara, Bilgewater Harbor (Horde)
(474521,51585,0,3,5564,1,169,-6995.8,-2479.8,241.9,4.1,300,NULL), -- Badlands, Dragon's Mouth (Alliance)
(474522,51588,1,406,464,1,169,1404.2,984.6,149.9,3.61,300,NULL), -- Stonetalon Mountains (Alliance)
(474523,51602,0,8,5458,1,169,-9765.6,-3843.1,22.7,2.16,300,NULL), -- Swamp of Sorrows, Bogpaddle (Alliance)
(474524,51603,0,4,1437,1,169,-10919.2,-2876.5,12.1,3.46,300,NULL), -- Blasted Lands, Dreadmaul Hold (Horde)
(474525,51604,0,28,813,1,169,1737.7,-834.8,60.2,2.41,300,NULL), -- Western Plaguelands, the Bulwark (Horde)
(474526,51606,1,490,1942,1,169,-7517.2,-1662.4,-281.0,4.17,300,NULL), -- Un'Goro Crater (Alliance)
(474527,51607,1,490,490,1,169,-7589.4,-1553.6,-271.5,3.74,300,NULL); -- Un'Goro Crater (Horde)
DELETE FROM `game_event_creature` WHERE `guid` IN (474520,474521,474522,474523,474524,474525,474526,474527);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (1,474520),(1,474521),(1,474522),(1,474523),(1,474524),(1,474525),(1,474526),(1,474527);
DELETE FROM `gameobject` WHERE `guid` IN (472743,472744,472745,472746,472747,472748,472749,472750,472751,472752,472753,472754,472755,472756,472757,472758);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472743,207991,1,16,4821,1,169,3420,-6682,52.7,0.0,0,0,0.0,1.0,300,255,1), -- Azshara, Bilgewater Harbor (Horde)
(472744,207984,0,3,5564,1,169,-6999.8,-2485.5,241.92,0.0,0,0,0.0,1.0,300,255,1), -- Badlands, Dragon's Mouth (Alliance)
(472745,207987,1,406,464,1,169,1398.2,981.6,150.38,0.0,0,0,0.0,1.0,300,255,1), -- Stonetalon Mountains (Alliance)
(472746,207988,0,8,5458,1,169,-9769.6,-3837.1,22.73,0.0,0,0,0.0,1.0,300,255,1), -- Swamp of Sorrows, Bogpaddle (Alliance)
(472747,207989,0,4,1437,1,169,-10925.2,-2878.5,11.12,0.0,0,0,0.0,1.0,300,255,1), -- Blasted Lands, Dreadmaul Hold (Horde)
(472748,207990,0,28,813,1,169,1732.7,-830.3,60.25,0.0,0,0,0.0,1.0,300,255,1), -- Western Plaguelands, the Bulwark (Horde)
(472749,207993,1,490,1942,1,169,-7520.7,-1668.2,-281.07,0.0,0,0,0.0,1.0,300,255,1), -- Un'Goro Crater (Alliance)
(472750,207992,1,490,490,1,169,-7594.7,-1557.2,-271.07,0.0,0,0,0.0,1.0,300,255,1), -- Un'Goro Crater (Horde)
(472751,181288,1,16,4821,1,169,3420,-6682,52.7,0.0,0,0,0.0,1.0,300,255,1), -- Azshara, Bilgewater Harbor (Horde), the logs
(472752,181288,0,3,5564,1,169,-6999.8,-2485.5,241.92,0.0,0,0,0.0,1.0,300,255,1), -- Badlands, Dragon's Mouth (Alliance), the logs
(472753,181288,1,406,464,1,169,1398.2,981.6,150.38,0.0,0,0,0.0,1.0,300,255,1), -- Stonetalon Mountains (Alliance), the logs
(472754,181288,0,8,5458,1,169,-9769.6,-3837.1,22.73,0.0,0,0,0.0,1.0,300,255,1), -- Swamp of Sorrows, Bogpaddle (Alliance), the logs
(472755,181288,0,4,1437,1,169,-10925.2,-2878.5,11.12,0.0,0,0,0.0,1.0,300,255,1), -- Blasted Lands, Dreadmaul Hold (Horde), the logs
(472756,181288,0,28,813,1,169,1732.7,-830.3,60.25,0.0,0,0,0.0,1.0,300,255,1), -- Western Plaguelands, the Bulwark (Horde), the logs
(472757,181288,1,490,1942,1,169,-7520.7,-1668.2,-281.07,0.0,0,0,0.0,1.0,300,255,1), -- Un'Goro Crater (Alliance), the logs
(472758,181288,1,490,490,1,169,-7594.7,-1557.2,-271.07,0.0,0,0,0.0,1.0,300,255,1); -- Un'Goro Crater (Horde), the logs
DELETE FROM `game_event_gameobject` WHERE `guid` IN (472743,472744,472745,472746,472747,472748,472749,472750,472751,472752,472753,472754,472755,472756,472757,472758);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (1,472743),(1,472744),(1,472745),(1,472746),(1,472747),(1,472748),(1,472749),(1,472750),(1,472751),(1,472752),(1,472753),(1,472754),(1,472755),(1,472756),(1,472757),(1,472758);
DELETE FROM `creature_template_gossip` WHERE `CreatureID` IN (51604,51607);
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`,`VerifiedBuild`) VALUES (51604,9278,0),(51607,9278,0);

-- ################ Brewfest: 29396 and 29397 A New Supplier of Souvenirs ################
-- The persons of both sides were exchanged, so nobody could take the quests: 29396 belongs to the Horde in Durotar, 29397 to the Alliance in Dun Morogh.
DELETE FROM `game_event_creature_quest` WHERE `quest` IN (29396,29397);
INSERT INTO `game_event_creature_quest` (`eventEntry`,`id`,`quest`) VALUES
(24,24510,29396), -- Driz Tumblequick
(24,24468,29397); -- Pol Amberstill
DELETE FROM `creature_questender` WHERE `quest` IN (29396,29397);
INSERT INTO `creature_questender` (`id`,`quest`) VALUES
(24495,29396), -- Blix Fixwidget
(23710,29397); -- Belbi Quikswitch

-- ################ Every year again ################
-- Quests of a holiday can be done once in every year when this table names their holiday. The quests of Cataclysm were missing, so they could be done once and never again:
-- bonfires of the Midsummer Fire Festival, candy buckets of Hallow's End, elders of the Lunar Festival, Children's Week, Day of the Dead, Brewfest and one gift of Winter Veil.
DELETE FROM `game_event_seasonal_questrelation` WHERE `questId` BETWEEN 28910 AND 28933 OR `questId` BETWEEN 28943 AND 29020 OR `questId` IN (29030,29031,29036);
INSERT INTO `game_event_seasonal_questrelation` (`questId`,`eventEntry`) SELECT `ID`,1 FROM `quest_template` WHERE (`ID` BETWEEN 28910 AND 28933 OR `ID` BETWEEN 28943 AND 28950 OR `ID` IN (29030,29031,29036)) AND `LogTitle` IN ('Honor the Flame','Desecrate this Fire!');
INSERT INTO `game_event_seasonal_questrelation` (`questId`,`eventEntry`) SELECT `ID`,12 FROM `quest_template` WHERE `ID` BETWEEN 28951 AND 29020 AND `LogTitle`='Candy Bucket';
-- 12286, the candy bucket of Goldshire, was a quest of Love is in the Air, 13952 of the Day of the Dead one of Children's Week
DELETE FROM `game_event_seasonal_questrelation` WHERE `questId` BETWEEN 29734 AND 29742 OR `questId` IN (12286,13952,27841,27846,28879,28880,29093,29106,29107,29117,29119,29146,29167,29176,29190,29191,29385,29396,29397);
INSERT INTO `game_event_seasonal_questrelation` (`questId`,`eventEntry`) VALUES
(29734,7),(29735,7),(29736,7),(29737,7),(29738,7),(29739,7),(29740,7),(29741,7),(29742,7), -- Lunar Festival, elders of Cataclysm
(28879,10),(28880,10),(29093,10),(29106,10),(29107,10),(29117,10),(29119,10),(29146,10),(29167,10),(29176,10),(29190,10),(29191,10), -- Children's Week in Stormwind and Orgrimmar
(12286,12), -- Hallow's End
(29396,24),(29397,24), -- Brewfest
(13952,51),(27841,51),(27846,51), -- Day of the Dead
(29385,52); -- Winter Veil: Gifts

-- ################ Un'Goro Crater: 24694 The Shaper's Terrace ################
-- The Un'Goro Examinant appears at Marshal's Stand after Crystals of Power and the three quests of the pylons. The exact spot is an ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (474512);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474512,38504,1,490,4882,1,181,-7489.6,-1512.2,-266.45,2.4,120,NULL); -- Un'Goro Examinant
DELETE FROM `phase_area` WHERE `AreaId`=4882 AND `PhaseId` IN (169,181);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (4882,169,'Marshal''s Stand - Default phase'),(4882,181,'Marshal''s Stand - Un''Goro Examinant is there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=181 AND `SourceEntry`=4882 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,181,4882,0,0,8,0,24720,0,0,0,0,0,'','UnGoro Examinant - after quest 24720'),
(26,181,4882,0,0,8,0,24721,0,0,0,0,0,'','UnGoro Examinant - after quest 24721'),
(26,181,4882,0,0,8,0,24722,0,0,0,0,0,'','UnGoro Examinant - after quest 24722'),
(26,181,4882,0,0,8,0,24723,0,0,0,0,0,'','UnGoro Examinant - after quest 24723');
-- She and Nablya send the player to the terrace and back.
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11037 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11037 AND `OptionID`=1;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11036 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11037 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11037,0,0,0,9,0,24694,0,0,0,0,0,'','The Shaper''s Terrace - first journey, quest 24694 taken'),
(15,11037,0,0,1,28,0,24694,0,0,0,0,0,'','The Shaper''s Terrace - first journey, quest 24694 not handed in');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11037 AND `SourceEntry`=1 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11037,1,0,0,8,0,24694,0,0,0,0,0,'','The Shaper''s Terrace - again after quest 24694');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (38502,38504);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38504 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38504,0,0,1,62,0,100,0,11037,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Un''Goro Examinant - Gossip - closed'),
(38504,0,1,0,61,0,100,0,0,0,0,0,0,85,72159,2,0,0,0,0,7,0,0,0,0,0,0,0,'Un''Goro Examinant - Linked - to the Shaper''s Terrace'),
(38504,0,2,3,62,0,100,0,11037,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Un''Goro Examinant - Gossip - closed'),
(38504,0,3,0,61,0,100,0,0,0,0,0,0,85,72159,2,0,0,0,0,7,0,0,0,0,0,0,0,'Un''Goro Examinant - Linked - to the Shaper''s Terrace');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38502 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38502,0,0,1,62,0,100,0,11036,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Nablya - Gossip - closed'),
(38502,0,1,0,61,0,100,0,0,0,0,0,0,85,72161,2,0,0,0,0,7,0,0,0,0,0,0,0,'Nablya - Linked - to Marshal''s Stand');

-- ################ Ironforge: 8229 Could I get a Fishing Flier? ################
-- Barrus stands on the point of the quest map and all year, like Grinkle, who has the same task in Orgrimmar. The facing is an ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (474513);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474513,15119,0,1537,5719,1,169,-4965,-936,501.66,0.2,300,NULL); -- Barrus

-- ################ Alterac Valley: 6826, 6827, 6941, 6943, 7001 and 7002 ################
-- Six persons who were never in the valley: four wing commanders, the stable master and the wolf rider commander of the Frostwolves. The places are known.
DELETE FROM `creature` WHERE `guid` IN (474530,474531,474532,474533,474534,474535);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) VALUES
(474530,13180,30,2597,2958,1,169,320.486,-502.645,71.2321,5.93412,7200,NULL), -- Wing Commander Jeztor
(474531,13181,30,2597,2597,1,169,674.469,-144.534,63.7354,5.61996,7200,NULL), -- Wing Commander Mulverick
(474532,13439,30,2597,2597,1,169,-1219.25,-353.167,57.7513,4.4855,7200,NULL), -- Wing Commander Vipore
(474533,13437,30,2597,2597,1,169,-1302.78,-268.607,92.0258,1.40027,7200,NULL), -- Wing Commander Ichman
(474534,13616,30,2597,2597,1,169,-1244.96,-637.999,52.6366,1.91986,300,NULL), -- Frostwolf Stable Master, back after five minutes like the one of the Stormpikes
(474535,13441,30,2597,2597,1,169,-1248.79,-636.018,52.6348,0.959931,300,NULL); -- Frostwolf Wolf Rider Commander
-- Wing Commander Ichman made himself invisible as soon as nobody fought him, so no player could see him and take the quest.
DELETE FROM `smart_scripts` WHERE `entryorguid`=13437 AND `source_type`=0 AND `id` IN (0,1);
-- 7001 Empty Stables (and its twin 7027 of the Alliance, which could not be completed either): the animal is tame when the muzzle has worked for its full time, follows the player and is taken over by the stable master.
-- Seconds and distances are an ESTIMATE, a tame animal without its master is gone after ten minutes. Later a wild animal stands at its place again. Everybody has to bring an own animal.
DELETE FROM `smart_scripts` WHERE `entryorguid`=10981 AND `source_type`=0 AND `id` BETWEEN 1 AND 15;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10981,0,1,2,8,0,100,0,21794,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Frostwolf - On Spellhit - remembers the player'),
(10981,0,2,0,61,0,100,0,0,0,0,0,0,67,1,14500,14500,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - tame after the full time'),
(10981,0,3,4,59,0,100,0,1,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Tamed - friendly'),
(10981,0,4,5,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - passive'),
(10981,0,5,6,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - fight ends'),
(10981,0,6,7,61,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Frostwolf - Linked - follows the player'),
(10981,0,7,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - time limit begins'),
(10981,0,8,0,60,1,100,0,600000,600000,600000,600000,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Time is up - gone'),
(10981,0,9,10,75,1,100,0,0,13616,10,1000,0,15,7001,0,0,0,0,0,12,1,0,0,0,0,0,0,'Frostwolf - Stable master is near - credit for quest 7001'),
(10981,0,10,11,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Frostwolf - Linked - follows no longer'),
(10981,0,11,12,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - time limit ends'),
(10981,0,12,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - goes into the stable'),
(10981,0,13,14,11,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Frostwolf - Respawn - follows nobody'),
(10981,0,14,15,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - wild again'),
(10981,0,15,0,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frostwolf - Linked - no time limit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=10981 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,10981,0,0,34,1,0,240,0,1,0,0,'','Frostwolf - a tame animal cannot be taken over by another player');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=10981 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,10981,0,0,1,1,21794,0,0,0,0,0,'','Frostwolf - only when the taming was not broken off');
DELETE FROM `smart_scripts` WHERE `entryorguid`=10990 AND `source_type`=0 AND `id` BETWEEN 2 AND 16;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10990,0,2,3,8,0,100,0,21866,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alterac Ram - On Spellhit - remembers the player'),
(10990,0,3,0,61,0,100,0,0,0,0,0,0,67,1,14500,14500,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - tame after the full time'),
(10990,0,4,5,59,0,100,0,1,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Tamed - friendly'),
(10990,0,5,6,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - passive'),
(10990,0,6,7,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - fight ends'),
(10990,0,7,8,61,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Alterac Ram - Linked - follows the player'),
(10990,0,8,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - time limit begins'),
(10990,0,9,0,60,1,100,0,600000,600000,600000,600000,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Time is up - gone'),
(10990,0,10,11,75,1,100,0,0,13617,10,1000,0,15,7027,0,0,0,0,0,12,1,0,0,0,0,0,0,'Alterac Ram - Stable master is near - credit for quest 7027'),
(10990,0,11,12,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Alterac Ram - Linked - follows no longer'),
(10990,0,12,13,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - time limit ends'),
(10990,0,13,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - goes into the stable'),
(10990,0,14,15,11,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Alterac Ram - Respawn - follows nobody'),
(10990,0,15,16,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - wild again'),
(10990,0,16,0,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alterac Ram - Linked - no time limit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=10990 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,10990,0,0,34,1,0,240,0,1,0,0,'','Alterac Ram - a tame animal cannot be taken over by another player');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=10990 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,10990,0,0,1,1,21866,0,0,0,0,0,'','Alterac Ram - only when the taming was not broken off');
