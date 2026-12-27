-- Quests outside the zone quest achievements: jewelcrafting dailies, Molten Front and Hyjal dailies, battlegrounds, Death Knight start, world events, Outland, Northrend, Tol Barad
-- Creature guids 474100-474399, gameobject guids 472450-472549, spawn groups 574-589, waypoint paths 236800-236999
-- Texts are taken from broadcast_text. Places measured on the floor; spots and times without a source are marked ESTIMATE
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 474100 AND 474399;
DELETE FROM `creature` WHERE `guid` BETWEEN 474100 AND 474399;
DELETE FROM `gameobject_addon` WHERE `guid` BETWEEN 472450 AND 472549;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472450 AND 472549;

-- ################ Jewelcrafting dailies ################
-- The client has one credit spell for each cut (94033, 94035, 94036). Nothing cast them: cutting the gem does it now.
-- 25157 and 25159: Stardust No. 2 counts for every humanoid or player who does not glitter yet.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (73227,73243,73274,73667) AND `spell_effect` IN (94033,94035,94036,94040);
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(73227,94033,0,'Solid Zephyrite - credit for the daily quests 25105 and 25158'),
(73243,94035,0,'Timeless Nightstone - credit for the daily quests 25154 and 25160'),
(73274,94036,0,'Jagged Jasper - credit for the daily quests 25155 and 25161'),
(73667,94040,0,'Stardust No. 2 - credit for the daily quests 25157 and 25159');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=73667 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73667,0,0,24,1,7,0,0,0,0,0,'','Stardust No. 2 - on a humanoid'),
(17,0,73667,0,0,1,1,73667,0,0,1,0,0,'','Stardust No. 2 - who does not glitter yet'),
(17,0,73667,0,1,32,1,16,0,0,0,0,0,'','Stardust No. 2 - or on a player'),
(17,0,73667,0,1,1,1,73667,0,0,1,0,0,'','Stardust No. 2 - who does not glitter yet');

-- ################ Alterac Valley ################
-- 7081, 7082: pulling a banner of the enemy (or the neutral one at Snowfall) out of a graveyard. 7101, 7102: the same at a tower. Taking back a contested place is a defence and does not count.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry` IN (178364,178365,180418,178925,178943);
DELETE FROM `smart_scripts` WHERE `entryorguid`=178364 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(178364,1,0,0,8,0,100,0,0,0,0,0,0,33,13756,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde graveyard banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=178365 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(178365,1,0,0,8,0,100,0,0,0,0,0,0,33,13756,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance graveyard banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180418 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180418,1,0,0,8,0,100,0,0,0,0,0,0,33,13756,0,0,0,0,0,7,0,0,0,0,0,0,0,'Snowfall graveyard banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=178925 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(178925,1,0,0,8,0,100,0,0,0,0,0,0,33,13778,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance tower banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=178943 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(178943,1,0,0,8,0,100,0,0,0,0,0,0,33,13778,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde tower banner - pulled out - quest credit');
-- 7122, 7124: a mine changes hands when its leader dies.
UPDATE `creature_template` SET `KillCredit1`=13796 WHERE `entry` IN (11657,11677,13078,13079,13086,13088) AND `KillCredit1`=0;

-- ################ Arathi Basin ################
-- 8105, 8120: every base has its own neutral banner. The banners of the two sides are the same objects at all five bases, there the area of the player tells which base it is.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry` IN (180087,180088,180089,180090,180091,180058,180059,180060,180061);
DELETE FROM `smart_scripts` WHERE `entryorguid`=180087 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180087,1,0,0,8,0,100,0,0,0,0,0,0,33,15001,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stables banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180088 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180088,1,0,0,8,0,100,0,0,0,0,0,0,33,15002,0,0,0,0,0,7,0,0,0,0,0,0,0,'Blacksmith banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180089 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180089,1,0,0,8,0,100,0,0,0,0,0,0,33,15003,0,0,0,0,0,7,0,0,0,0,0,0,0,'Farm banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180090 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180090,1,0,0,8,0,100,0,0,0,0,0,0,33,15004,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lumber Mill banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180091 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180091,1,0,0,8,0,100,0,0,0,0,0,0,33,15005,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gold Mine banner - pulled out - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180058 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180058,1,0,0,8,0,100,0,0,0,0,0,0,33,15001,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance banner - pulled out at the Stables - quest credit'),
(180058,1,1,0,8,0,100,0,0,0,0,0,0,33,15002,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance banner - pulled out at the Blacksmith - quest credit'),
(180058,1,2,0,8,0,100,0,0,0,0,0,0,33,15003,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance banner - pulled out at the Farm - quest credit'),
(180058,1,3,0,8,0,100,0,0,0,0,0,0,33,15004,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance banner - pulled out at the Lumber Mill - quest credit'),
(180058,1,4,0,8,0,100,0,0,0,0,0,0,33,15005,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance banner - pulled out at the Gold Mine - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=180058 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=180058 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=180058 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=180058 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=180058 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,180058,1,0,23,0,3424,0,0,0,0,0,'','Alliance banner - only at the Stables'),
(22,2,180058,1,0,23,0,3421,0,0,0,0,0,'','Alliance banner - only at the Blacksmith'),
(22,3,180058,1,0,23,0,3420,0,0,0,0,0,'','Alliance banner - only at the Farm'),
(22,4,180058,1,0,23,0,3422,0,0,0,0,0,'','Alliance banner - only at the Lumber Mill'),
(22,5,180058,1,0,23,0,3423,0,0,0,0,0,'','Alliance banner - only at the Gold Mine');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180059 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180059,1,0,0,8,0,100,0,0,0,0,0,0,33,15001,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Stables - quest credit'),
(180059,1,1,0,8,0,100,0,0,0,0,0,0,33,15002,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Blacksmith - quest credit'),
(180059,1,2,0,8,0,100,0,0,0,0,0,0,33,15003,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Farm - quest credit'),
(180059,1,3,0,8,0,100,0,0,0,0,0,0,33,15004,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Lumber Mill - quest credit'),
(180059,1,4,0,8,0,100,0,0,0,0,0,0,33,15005,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Gold Mine - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=180059 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=180059 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=180059 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=180059 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=180059 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,180059,1,0,23,0,3424,0,0,0,0,0,'','Contested banner - only at the Stables'),
(22,2,180059,1,0,23,0,3421,0,0,0,0,0,'','Contested banner - only at the Blacksmith'),
(22,3,180059,1,0,23,0,3420,0,0,0,0,0,'','Contested banner - only at the Farm'),
(22,4,180059,1,0,23,0,3422,0,0,0,0,0,'','Contested banner - only at the Lumber Mill'),
(22,5,180059,1,0,23,0,3423,0,0,0,0,0,'','Contested banner - only at the Gold Mine');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180060 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180060,1,0,0,8,0,100,0,0,0,0,0,0,33,15001,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde banner - pulled out at the Stables - quest credit'),
(180060,1,1,0,8,0,100,0,0,0,0,0,0,33,15002,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde banner - pulled out at the Blacksmith - quest credit'),
(180060,1,2,0,8,0,100,0,0,0,0,0,0,33,15003,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde banner - pulled out at the Farm - quest credit'),
(180060,1,3,0,8,0,100,0,0,0,0,0,0,33,15004,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde banner - pulled out at the Lumber Mill - quest credit'),
(180060,1,4,0,8,0,100,0,0,0,0,0,0,33,15005,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde banner - pulled out at the Gold Mine - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=180060 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=180060 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=180060 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=180060 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=180060 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,180060,1,0,23,0,3424,0,0,0,0,0,'','Horde banner - only at the Stables'),
(22,2,180060,1,0,23,0,3421,0,0,0,0,0,'','Horde banner - only at the Blacksmith'),
(22,3,180060,1,0,23,0,3420,0,0,0,0,0,'','Horde banner - only at the Farm'),
(22,4,180060,1,0,23,0,3422,0,0,0,0,0,'','Horde banner - only at the Lumber Mill'),
(22,5,180060,1,0,23,0,3423,0,0,0,0,0,'','Horde banner - only at the Gold Mine');
DELETE FROM `smart_scripts` WHERE `entryorguid`=180061 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(180061,1,0,0,8,0,100,0,0,0,0,0,0,33,15001,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Stables - quest credit'),
(180061,1,1,0,8,0,100,0,0,0,0,0,0,33,15002,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Blacksmith - quest credit'),
(180061,1,2,0,8,0,100,0,0,0,0,0,0,33,15003,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Farm - quest credit'),
(180061,1,3,0,8,0,100,0,0,0,0,0,0,33,15004,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Lumber Mill - quest credit'),
(180061,1,4,0,8,0,100,0,0,0,0,0,0,33,15005,0,0,0,0,0,7,0,0,0,0,0,0,0,'Contested banner - pulled out at the Gold Mine - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=180061 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=180061 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=180061 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=180061 AND `SourceId`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=180061 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,180061,1,0,23,0,3424,0,0,0,0,0,'','Contested banner - only at the Stables'),
(22,2,180061,1,0,23,0,3421,0,0,0,0,0,'','Contested banner - only at the Blacksmith'),
(22,3,180061,1,0,23,0,3420,0,0,0,0,0,'','Contested banner - only at the Farm'),
(22,4,180061,1,0,23,0,3422,0,0,0,0,0,'','Contested banner - only at the Lumber Mill'),
(22,5,180061,1,0,23,0,3423,0,0,0,0,0,'','Contested banner - only at the Gold Mine');

-- ################ Death Knights: 28649 and 28650 A Special Surprise ################
-- The worgen and the goblin among the prisoners were missing. They speak like the other ten prisoners. Places near the map points of the quests (ESTIMATE).
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474100,49355,609,4298,4352,1,171,1331.9,-5760.4,137.66,3.1,360,0,0,768), -- Lord Harford, worgen
(474101,49356,609,4298,4352,1,171,1326.6,-5739.9,137.58,4.71,360,0,0,768); -- Gally Lumpstain, goblin
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`auras`) VALUES (474100,8,1,''),(474101,8,1,'');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (49355,49356);
DELETE FROM `creature_text` WHERE `CreatureID`=49355 AND `GroupID` IN (0,1,2,3,4,5,6,7,8,9);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49368;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49369;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49370;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49371;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49372;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49374;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49375;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49376;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,8,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49377;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49355,9,0,IF(`Text`<>'',`Text`,`Text1`),16,0,100,0,0,0,0,`ID`,0,'Lord Harford - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49378;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49355 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49355,0,0,1,10,0,100,1,1,5,0,0,1,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lord Harford - The death knight comes near - remember him'),
(49355,0,1,0,61,0,100,0,0,0,0,0,0,80,4935500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Harford - Linked - speak');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=49355 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,49355,0,0,9,0,28649,0,0,0,0,0,'','Lord Harford - only for the quest');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4935500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4935500,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,1,0,0,0,100,0,7000,7000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Harford - Script - stand up'),
(4935500,9,2,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,3,0,0,0,100,0,7000,7000,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,4,0,0,0,100,0,7000,7000,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,5,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,6,0,0,0,100,0,7000,7000,0,0,0,1,5,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,7,0,0,0,100,0,7000,7000,0,0,0,1,6,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,8,0,0,0,100,0,7000,7000,0,0,0,1,0,0,0,0,0,0,19,29053,85,0,0,0,0,0,'Lord Harford - Script - Knight Commander Plaguefist grows impatient'),
(4935500,9,9,0,0,0,100,0,7000,7000,0,0,0,1,7,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,10,0,0,0,100,0,0,0,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Harford - Script - kneel'),
(4935500,9,11,0,0,0,100,0,0,0,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Harford - Script - can be struck down'),
(4935500,9,12,0,0,0,100,0,15000,15000,0,0,0,1,8,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - speak'),
(4935500,9,13,0,0,0,100,0,15000,15000,0,0,0,1,9,0,0,0,0,0,12,1,0,0,0,0,0,0,'Lord Harford - Script - dies'),
(4935500,9,14,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Harford - Script - dies');
DELETE FROM `creature_text` WHERE `CreatureID`=49356 AND `GroupID` IN (0,1,2,3,4,5,6,7,8,9);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49380;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49381;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49382;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49383;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49384;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49385;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49386;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49387;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,8,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49388;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 49356,9,0,IF(`Text`<>'',`Text`,`Text1`),16,0,100,0,0,0,0,`ID`,0,'Gally Lumpstain - A Special Surprise' FROM `broadcast_text` WHERE `ID`=49389;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49356 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49356,0,0,1,10,0,100,1,1,5,0,0,1,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gally Lumpstain - The death knight comes near - remember him'),
(49356,0,1,0,61,0,100,0,0,0,0,0,0,80,4935600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Gally Lumpstain - Linked - speak');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=49356 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,49356,0,0,9,0,28650,0,0,0,0,0,'','Gally Lumpstain - only for the quest');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4935600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4935600,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,1,0,0,0,100,0,7000,7000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gally Lumpstain - Script - stand up'),
(4935600,9,2,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,3,0,0,0,100,0,7000,7000,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,4,0,0,0,100,0,7000,7000,0,0,0,1,3,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,5,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,6,0,0,0,100,0,7000,7000,0,0,0,1,5,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,7,0,0,0,100,0,7000,7000,0,0,0,1,6,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,8,0,0,0,100,0,7000,7000,0,0,0,1,0,0,0,0,0,0,19,29053,85,0,0,0,0,0,'Gally Lumpstain - Script - Knight Commander Plaguefist grows impatient'),
(4935600,9,9,0,0,0,100,0,7000,7000,0,0,0,1,7,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,10,0,0,0,100,0,0,0,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gally Lumpstain - Script - kneel'),
(4935600,9,11,0,0,0,100,0,0,0,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gally Lumpstain - Script - can be struck down'),
(4935600,9,12,0,0,0,100,0,15000,15000,0,0,0,1,8,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - speak'),
(4935600,9,13,0,0,0,100,0,15000,15000,0,0,0,1,9,0,0,0,0,0,12,1,0,0,0,0,0,0,'Gally Lumpstain - Script - dies'),
(4935600,9,14,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gally Lumpstain - Script - dies');

-- ################ Mount Hyjal, the Regrowth: 29125 Between the Trees, 29164 Perfecting Your Howl, 29247 Treating the Wounds ################
-- 29125: who comes near a Spirit of Malorne catches it.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (52176);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52176 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52176,0,0,1,10,0,100,1,0,8,0,0,1,33,52176,0,0,0,0,0,7,0,0,0,0,0,0,0,'Spirit of Malorne - A player comes near - quest credit'),
(52176,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Malorne - Linked - vanish'),
(52176,0,2,0,25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spirit of Malorne - Reset - does not attack');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=52176 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,52176,0,0,9,0,29125,0,0,0,0,0,'','Spirit of Malorne - only for quest 29125');
-- They roam between the trees and come back after a minute (ESTIMATE).
UPDATE `creature` SET `wander_distance`=25, `spawntimesecs`=60 WHERE `id`=52176 AND `map`=1;
-- 29164: the Fang of the Wolf howls at the nearest dead invader. Every corpse counts once.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=97605 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,97605,0,0,31,0,3,52219,0,0,0,0,'','Fang of the Wolf - corpse of a Flame Terror'),
(13,1,97605,0,0,36,0,0,0,0,1,0,0,'','Fang of the Wolf - the invader is dead'),
(13,1,97605,0,1,31,0,3,52791,0,0,0,0,'','Fang of the Wolf - corpse of a Charred Flamewaker'),
(13,1,97605,0,1,36,0,0,0,0,1,0,0,'','Fang of the Wolf - the invader is dead'),
(13,1,97605,0,2,31,0,3,52794,0,0,0,0,'','Fang of the Wolf - corpse of a Brimstone Destroyer'),
(13,1,97605,0,2,36,0,0,0,0,1,0,0,'','Fang of the Wolf - the invader is dead'),
(13,1,97605,0,3,31,0,3,52289,0,0,0,0,'','Fang of the Wolf - corpse of a Fiery Behemoth'),
(13,1,97605,0,3,36,0,0,0,0,1,0,0,'','Fang of the Wolf - the invader is dead');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (52289);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52219 AND `source_type`=0 AND `id` IN (5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52219,0,5,0,8,0,100,1,97605,0,0,0,0,33,52819,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flame Terror - Dead, hit by ''Howl of the Wolf'' - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52791 AND `source_type`=0 AND `id` IN (5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52791,0,5,0,8,0,100,1,97605,0,0,0,0,33,52819,0,0,0,0,0,7,0,0,0,0,0,0,0,'Charred Flamewaker - Dead, hit by ''Howl of the Wolf'' - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52794 AND `source_type`=0 AND `id` IN (5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52794,0,5,0,8,0,100,1,97605,0,0,0,0,33,52819,0,0,0,0,0,7,0,0,0,0,0,0,0,'Brimstone Destroyer - Dead, hit by ''Howl of the Wolf'' - quest credit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52289 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52289,0,5,0,8,0,100,1,97605,0,0,0,0,33,52819,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fiery Behemoth - Dead, hit by ''Howl of the Wolf'' - quest credit');
-- 29247: the Fiery Behemoths did not exist. They roam Sethria's Roost together with its other inhabitants, only for players who have won the Regrowth back.
DELETE FROM `phase_area` WHERE `AreaId`=5087 AND `PhaseId` IN (169,425);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(5087,169,'Mount Hyjal - Sethria''s Roost - Default phase'),
(5087,425,'Mount Hyjal - Sethria''s Roost - Phase 425: daily quests of the Firelands invasion');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=425 AND `SourceEntry`=5087 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,425,5087,0,0,47,0,29198,64,0,0,0,0,'','Phase 425 in area 5087 if quest 29198 is rewarded');
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474110,52289,1,616,5087,1,425,4100,-2270,1130,3.4,180,10,1,NULL), -- Fiery Behemoth
(474111,52289,1,616,5087,1,425,4075,-2219,1141.83,2.6,180,10,1,NULL), -- Fiery Behemoth
(474112,52289,1,616,5087,1,425,4019,-2193,1131.55,3,180,10,1,NULL), -- Fiery Behemoth
(474113,52289,1,616,5087,1,425,3922,-2195,1122.14,3.3,180,10,1,NULL), -- Fiery Behemoth
(474114,52289,1,616,5087,1,425,3737,-2241,1130.82,3.1,180,10,1,NULL), -- Fiery Behemoth
(474115,52289,1,616,5087,1,425,3492,-2263,973.28,3.2,180,10,1,NULL), -- Fiery Behemoth
(474116,52289,1,616,5087,1,425,3445,-2290,971.07,3.9,180,10,1,NULL), -- Fiery Behemoth
(474117,52289,1,616,5087,1,425,3406,-2353,964.04,4.4,180,10,1,NULL), -- Fiery Behemoth
(474118,52289,1,616,5087,1,425,3403,-2413,964.93,4.8,180,10,1,NULL), -- Fiery Behemoth
(474119,52289,1,616,5087,1,425,3412,-2482,967.57,1.6,180,10,1,NULL); -- Fiery Behemoth
-- A quest item: every player with the quest finds his own, in a group too.
UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE `Entry`=52289 AND `Item`=69677;

-- ################ Mount Hyjal: 29390 and 29391 Guardians of Hyjal: Call of the Ancients ################
-- The four ancients are helped with the last quest of each chain: Return from the Firelands, The Ancients are With Us, An Ancient Reborn, Aessina's Miracle.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (39432,39433,40289,41308,39858);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39433 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39433,0,0,0,20,0,100,0,25611,0,0,0,0,33,53935,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ian Duran - Quest 25611 rewarded - credit for the quests 29390 and 29391');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39432 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39432,0,0,0,20,0,100,0,25612,0,0,0,0,33,53935,0,0,0,0,0,7,0,0,0,0,0,0,0,'Takrik Ragehowl - Quest 25612 rewarded - credit for the quests 29390 and 29391');
DELETE FROM `smart_scripts` WHERE `entryorguid`=40289 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40289,0,0,0,20,0,100,0,25653,0,0,0,0,33,53936,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ysera - Quest 25653 rewarded - credit for the quests 29390 and 29391');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41308 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41308,0,0,0,20,0,100,0,25807,0,0,0,0,33,53937,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aviana - Quest 25807 rewarded - credit for the quests 29390 and 29391');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39858 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39858,0,0,0,20,0,100,0,25372,0,0,0,0,33,53924,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arch Druid Hamuul Runetotem - Quest 25372 rewarded - credit for the quests 29390 and 29391');
-- Only for players who have none of these chains behind them, otherwise the quest could not be finished.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=29390 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=29391 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,29390,0,0,8,0,25611,0,0,1,0,0,'','Quest 29390 - only while quest 25611 is not rewarded'),
(19,0,29390,0,0,8,0,25612,0,0,1,0,0,'','Quest 29390 - only while quest 25612 is not rewarded'),
(19,0,29390,0,0,8,0,25653,0,0,1,0,0,'','Quest 29390 - only while quest 25653 is not rewarded'),
(19,0,29390,0,0,8,0,25807,0,0,1,0,0,'','Quest 29390 - only while quest 25807 is not rewarded'),
(19,0,29390,0,0,8,0,25372,0,0,1,0,0,'','Quest 29390 - only while quest 25372 is not rewarded'),
(19,0,29391,0,0,8,0,25611,0,0,1,0,0,'','Quest 29391 - only while quest 25611 is not rewarded'),
(19,0,29391,0,0,8,0,25612,0,0,1,0,0,'','Quest 29391 - only while quest 25612 is not rewarded'),
(19,0,29391,0,0,8,0,25653,0,0,1,0,0,'','Quest 29391 - only while quest 25653 is not rewarded'),
(19,0,29391,0,0,8,0,25807,0,0,1,0,0,'','Quest 29391 - only while quest 25807 is not rewarded'),
(19,0,29391,0,0,8,0,25372,0,0,1,0,0,'','Quest 29391 - only while quest 25372 is not rewarded');

-- ################ Molten Front: 29143 Wisp Away ################
-- Rayne Feathersong gives the wisp when the quest is taken and again when it was lost. At a fire portal it needs half a minute; Firekin come out and attack it.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (52467,53083);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52467 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52467,0,0,0,19,0,100,0,29143,0,0,0,0,134,98151,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rayne Feathersong - Quest 29143 taken - ''Summon Wisp'''),
(52467,0,1,2,62,0,100,0,12791,0,0,0,0,134,98151,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rayne Feathersong - Gossip option, wisp lost - ''Summon Wisp'''),
(52467,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rayne Feathersong - Linked - close gossip');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12791 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12791,0,0,0,9,0,29143,0,0,0,0,0,'','Rayne Feathersong - new wisp only during quest 29143'),
(15,12791,0,0,0,29,0,53083,8,0,1,0,0,'','Rayne Feathersong - new wisp only without a wisp');
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12791 AND `OptionID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=53083 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53083,0,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Hyjal Wisp - begins to close a portal' FROM `broadcast_text` WHERE `ID`=52995;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53083,1,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Hyjal Wisp - calls for aid' FROM `broadcast_text` WHERE `ID`=52996;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53083,2,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Hyjal Wisp - weakened' FROM `broadcast_text` WHERE `ID`=52997;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53083,3,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Hyjal Wisp - slain' FROM `broadcast_text` WHERE `ID`=52998;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53083 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53083,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hyjal Wisp - Summoned - does not fight'),
(53083,0,1,5,61,0,100,0,0,0,0,0,0,29,2,1,0,0,0,0,7,0,0,0,0,0,0,0,'Hyjal Wisp - Linked - follow the player'),
(53083,0,5,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hyjal Wisp - Linked - stays with its work when a fight ends'),
(53083,0,2,0,75,0,100,1,0,52531,12,1000,0,80,5308300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hyjal Wisp - At a fire portal - close it'),
(53083,0,3,0,2,0,100,1,0,50,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Hyjal Wisp - At half health - boss emote'),
(53083,0,4,0,6,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,'Hyjal Wisp - Dead - boss emote'),
(53083,0,6,0,60,0,100,257,1800000,1800000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hyjal Wisp - After half an hour (ESTIMATE, its summoning has no end) - leave');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5308300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5308300,9,0,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Hyjal Wisp - Script - no longer follow'),
(5308300,9,1,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,19,52531,20,0,0,0,1.5,0,'Hyjal Wisp - Script - fly to the portal'),
(5308300,9,2,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Hyjal Wisp - Script - boss emote'),
(5308300,9,3,0,0,0,100,0,3000,3000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,4,3,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,4,0,0,0,100,0,5000,5000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,-4,3,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,5,0,0,0,100,0,5000,5000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,3,-4,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,6,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,'Hyjal Wisp - Script - boss emote'),
(5308300,9,7,0,0,0,100,0,5000,5000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,-3,-4,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,8,0,0,0,100,0,5000,5000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,4,0,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,9,0,0,0,100,0,5000,5000,0,0,0,12,53092,4,15000,1,0,0,1,0,0,0,0,4,0,0,'Hyjal Wisp - Script - a Firekin comes out of the portal'),
(5308300,9,10,0,0,0,100,0,5000,5000,0,0,0,33,52531,0,0,0,0,0,23,0,0,0,0,0,0,0,'Hyjal Wisp - Script - quest credit for its owner'),
(5308300,9,11,0,0,0,100,0,0,0,0,0,0,41,500,60,0,0,0,0,19,52531,20,0,0,0,0,0,'Hyjal Wisp - Script - the portal closes for a minute'),
(5308300,9,12,0,0,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hyjal Wisp - Script - its work is done');

-- ################ Molten Front: 29192 The Wardens are Watching ################
-- The Shadow Warden joins the player. When a Druid of the Flame is down to half of his health she sets a trap; who is lured onto it is captured.
-- She fights on the way, cannot fall and returns to the player after 8 seconds of a fight, otherwise she stays behind at the first enemy. The times are ESTIMATE. Her summoning has no end of its own, so she leaves after half an hour.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (52494,52804);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52494 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52494,0,0,0,19,0,100,0,29192,0,0,0,0,134,97561,2,0,0,0,0,7,0,0,0,0,0,0,0,'Marin Bladewing - Quest 29192 taken - ''Summon Shadow Warden'''),
(52494,0,1,0,64,0,100,0,0,0,0,0,0,134,97561,2,0,0,0,0,7,0,0,0,0,0,0,0,'Marin Bladewing - Addressed, warden lost - ''Summon Shadow Warden''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=52494 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,52494,0,0,9,0,29192,0,0,0,0,0,'','Marin Bladewing - only during quest 29192'),
(22,2,52494,0,0,29,0,52804,8,0,1,0,0,'','Marin Bladewing - only without a warden');
DELETE FROM `creature_text` WHERE `CreatureID`=52804 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - joins the player' FROM `broadcast_text` WHERE `ID`=51525;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - joins the player' FROM `broadcast_text` WHERE `ID`=51526;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - joins the player' FROM `broadcast_text` WHERE `ID`=51527;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - joins the player' FROM `broadcast_text` WHERE `ID`=51528;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - joins the player' FROM `broadcast_text` WHERE `ID`=51529;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - trap set' FROM `broadcast_text` WHERE `ID`=51427;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - druid captured' FROM `broadcast_text` WHERE `ID`=51422;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,2,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - druid captured' FROM `broadcast_text` WHERE `ID`=51481;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,2,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - druid captured' FROM `broadcast_text` WHERE `ID`=51492;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 52804,2,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Shadow Warden - druid captured' FROM `broadcast_text` WHERE `ID`=51493;
DELETE FROM `smart_scripts` WHERE `entryorguid`=52804 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52804,0,0,1,54,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - Summoned - defends herself only'),
(52804,0,1,2,61,0,100,0,0,0,0,0,0,29,2,1,0,0,0,0,7,0,0,0,0,0,0,0,'Shadow Warden - Linked - follow the player'),
(52804,0,2,8,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadow Warden - Linked - speak'),
(52804,0,8,0,61,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - Linked - does not fall on the way'),
(52804,0,9,0,0,0,100,0,8000,8000,8000,8000,0,24,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - In combat for a while - back to the player'),
(52804,0,10,0,60,0,100,257,1800000,1800000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - After half an hour - leave'),
(52804,0,3,4,38,0,100,0,1,1,20000,20000,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,'Shadow Warden - A druid is weak - speak'),
(52804,0,4,0,61,0,100,0,0,0,0,0,0,85,97564,2,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - Linked - ''Warden Chain Trap'''),
(52804,0,5,6,38,0,100,1,2,2,0,0,0,33,52815,0,0,0,0,0,23,0,0,0,0,0,0,0,'Shadow Warden - Druid captured - quest credit for her owner'),
(52804,0,6,7,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Shadow Warden - Linked - speak'),
(52804,0,7,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shadow Warden - Linked - leave');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=97565 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,97565,0,0,31,0,3,52122,0,0,0,0,'','Chain Trap - catches a Druid of the Flame'),
(13,1,97565,0,1,31,0,3,52661,0,0,0,0,'','Chain Trap - catches a Druid of the Flame');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52122 AND `source_type`=0 AND `id` IN (1,2,3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52122,0,1,2,2,0,100,0,0,50,20000,20000,0,45,1,1,0,0,0,0,19,52804,40,0,0,0,0,0,'Druid of the Flame - Below half health - tell the Shadow Warden'),
(52122,0,2,0,61,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Linked - must be caught alive'),
(52122,0,3,4,8,0,100,1,97565,0,0,0,0,45,2,2,0,0,0,0,19,52804,40,0,0,0,0,0,'Druid of the Flame - Hit by ''Chain Trap'' - tell the Shadow Warden'),
(52122,0,4,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Linked - is led away'),
(52122,0,5,0,25,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Reset - can be killed again');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=52122 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,52122,0,0,29,1,52804,40,0,0,0,0,'','Druid of the Flame - only while a Shadow Warden is near');
DELETE FROM `smart_scripts` WHERE `entryorguid`=52661 AND `source_type`=0 AND `id` IN (1,2,3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52661,0,1,2,2,0,100,0,0,50,20000,20000,0,45,1,1,0,0,0,0,19,52804,40,0,0,0,0,0,'Druid of the Flame - Below half health - tell the Shadow Warden'),
(52661,0,2,0,61,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Linked - must be caught alive'),
(52661,0,3,4,8,0,100,1,97565,0,0,0,0,45,2,2,0,0,0,0,19,52804,40,0,0,0,0,0,'Druid of the Flame - Hit by ''Chain Trap'' - tell the Shadow Warden'),
(52661,0,4,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Linked - is led away'),
(52661,0,5,0,25,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - Reset - can be killed again');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=52661 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,52661,0,0,29,1,52804,40,0,0,0,0,'','Druid of the Flame - only while a Shadow Warden is near');

-- ################ Molten Front: 29211 Solar Core Destruction ################
-- The Solar Core stood nowhere. Place: map point of the quest, beside the bunny the druids channel at. The blast throws the player to the rocks north of it (ESTIMATE of the exact spot).
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472450,208474,861,5733,5744,1,169,1403,90,68.84,3.1,0.99978,0.02079,120,100,1); -- Solar Core
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474125,52908,861,5733,5743,1,169,1397,149,62.63,4.7,120,0,0,33555200); -- Landing place of the blast
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry` IN (208474);
DELETE FROM `smart_scripts` WHERE `entryorguid`=208474 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(208474,1,0,0,64,0,100,0,1,0,0,0,0,134,97820,2,0,0,0,0,7,0,0,0,0,0,0,0,'Solar Core - Used - ''Solar Core Detonation'' with the quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=208474 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,208474,1,0,9,0,29211,0,0,0,0,0,'','Solar Core - only during quest 29211');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=97820 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=4 AND `SourceEntry`=97820 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,97820,0,0,31,0,3,52908,474125,0,0,0,'','Solar Core Detonation - landing place'),
(13,4,97820,0,0,31,0,3,53662,0,0,0,0,'','Solar Core Detonation - effect at the core');

-- ################ Molten Front: 29273 How Hot ################
-- The thermometer has no target of its own, the credit depends on the pool the player stands at. The three credit creatures mark the pools (map points of the quest).
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474126,53190,861,5733,5748,1,169,1465,678,90.93,0,120,0,0,NULL), -- Northwestern pool
(474127,53191,861,5733,5748,1,169,1452,567,77.41,0,120,0,0,NULL), -- Northeastern pool
(474128,53192,861,5733,5748,1,169,1372,658,133.65,0,120,0,0,NULL); -- Central pool
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=98511 AND `spell_effect` IN (98514,98515,98516);
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(98511,98514,0,'Tholo''s Thermometer - credit for the northwestern pool'),
(98511,98515,0,'Tholo''s Thermometer - credit for the northeastern pool'),
(98511,98516,0,'Tholo''s Thermometer - credit for the central pool');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=98514 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=98515 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=98516 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,98514,0,0,29,0,53190,25,0,0,0,0,'','How Hot - only at the northwestern pool'),
(17,0,98515,0,0,29,0,53191,25,0,0,0,0,'','How Hot - only at the northeastern pool'),
(17,0,98516,0,0,29,0,53192,25,0,0,0,0,'','How Hot - only at the central pool');

-- ################ Molten Front: 29293 Singed Wings ################
-- The injured druids are treated with a right click. Seven more of them lie around the peak (ESTIMATE of the places).
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=53243;
UPDATE `creature_template_addon` SET `StandState`=3 WHERE `entry`=53243;
-- The druids carry the general quest invisibility; nothing let the player see them.
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5748 AND `quest_start`=29293;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,5748,29293,0,0,0,2,3,10,11);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `id`=53243;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=53243;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (53243,98662,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=53243 AND `SourceEntry`=98662 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,53243,98662,0,0,9,0,29293,0,0,0,0,0,'','Injured Druid of the Talon - click only during quest 29293');
DELETE FROM `creature_text` WHERE `CreatureID`=53243 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51794;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51795;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51796;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51798;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51799;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51800;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53243,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Injured Druid of the Talon - healed' FROM `broadcast_text` WHERE `ID`=51801;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53243 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53243,0,0,1,8,0,100,1,98662,0,0,0,0,33,53243,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Druid of the Talon - Hit by ''Treat Druid'' - quest credit'),
(53243,0,1,2,61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Druid of the Talon - Linked - no more click'),
(53243,0,2,3,61,0,100,0,0,0,0,0,0,91,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Druid of the Talon - Linked - stand up'),
(53243,0,3,4,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Druid of the Talon - Linked - speak'),
(53243,0,4,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Druid of the Talon - Linked - leave'),
(53243,0,5,6,11,0,100,0,0,0,0,0,0,82,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Druid of the Talon - Respawn - can be clicked'),
(53243,0,6,0,61,0,100,0,0,0,0,0,0,90,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Druid of the Talon - Linked - lies on the ground');
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474130,53243,861,5733,5748,1,169,1360,570,83.72,1,60,0,0,768), -- Injured Druid of the Talon
(474131,53243,861,5733,5748,1,169,1387,597,106.58,2,60,0,0,768), -- Injured Druid of the Talon
(474132,53243,861,5733,5748,1,169,1410,655,124.11,3,60,0,0,768), -- Injured Druid of the Talon
(474133,53243,861,5733,5748,1,169,1441,606,94.76,4,60,0,0,768), -- Injured Druid of the Talon
(474134,53243,861,5733,5748,1,169,1485,650,87.43,1,60,0,0,768), -- Injured Druid of the Talon
(474135,53243,861,5733,5748,1,169,1435,700,107.82,2,60,0,0,768), -- Injured Druid of the Talon
(474136,53243,861,5733,5748,1,169,1366,722,90.33,3,60,0,0,768); -- Injured Druid of the Talon

-- ################ Molten Front: 29299 Some Like It Hot ################
-- Avrilla lends the Crimson Lasher. Emberspit Scorpions spit a pool in front of them and leave one when they die, the lasher drinks it up.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (52489,53132,53240);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52489 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52489,0,0,0,19,0,100,0,29299,0,0,0,0,134,98298,2,0,0,0,0,7,0,0,0,0,0,0,0,'Avrilla - Quest 29299 taken - summon the Crimson Lasher'),
(52489,0,1,0,64,0,100,0,0,0,0,0,0,134,98298,2,0,0,0,0,7,0,0,0,0,0,0,0,'Avrilla - Addressed, lasher lost - summon the Crimson Lasher');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=52489 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,52489,0,0,9,0,29299,0,0,0,0,0,'','Avrilla - only during quest 29299'),
(22,2,52489,0,0,29,0,53132,8,0,1,0,0,'','Avrilla - only without a lasher');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53132 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53132,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crimson Lasher - Summoned - nobody attacks it'),
(53132,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crimson Lasher - Linked - does not fight'),
(53132,0,2,0,61,0,100,0,0,0,0,0,0,29,2,1,0,0,0,0,7,0,0,0,0,0,0,0,'Crimson Lasher - Linked - follow the player'),
(53132,0,3,0,75,0,100,0,0,53256,10,4000,0,80,5313200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Crimson Lasher - An ember pool is near - drink'),
(53132,0,4,0,60,0,100,257,1800000,1800000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crimson Lasher - After half an hour (ESTIMATE, its summoning has no end) - leave');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5313200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5313200,9,0,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,19,53256,20,0,0,0,0,0,'Crimson Lasher - Script - go to the pool'),
(5313200,9,1,0,0,0,100,0,2000,2000,0,0,0,33,53263,0,0,0,0,0,23,0,0,0,0,0,0,0,'Crimson Lasher - Script - quest credit for its owner'),
(5313200,9,2,0,0,0,100,0,0,0,0,0,0,41,100,0,0,0,0,0,19,53256,10,0,0,0,0,0,'Crimson Lasher - Script - the pool is empty'),
(5313200,9,3,0,0,0,100,0,0,0,0,0,0,29,2,1,0,0,0,0,23,0,0,0,0,0,0,0,'Crimson Lasher - Script - follow the player again');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53240 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53240,0,0,0,0,0,100,0,3000,6000,9000,12000,0,11,98714,0,0,0,0,0,2,0,0,0,0,0,0,0,'Emberspit Scorpion - In combat - ''Ember Pool'''),
(53240,0,1,0,6,0,100,0,0,0,0,0,0,12,53256,3,30000,0,0,0,1,0,0,0,0,0,0,0,'Emberspit Scorpion - Dead - leaves an ember pool');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53240 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,53240,0,0,29,1,53256,15,0,1,0,0,'','Emberspit Scorpion - only without another pool');

-- ################ Alterac Valley: 7161 and 7162 Proving Grounds ################
-- The banners in the two caverns were missing. Deep inside Wildpaw Cavern and Icewing Cavern (floor measured, ESTIMATE of the exact spot).
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472451,179025,30,2597,3337,1,169,-1670,-428,48.3,0.3,0.14944,0.98877,60,100,1), -- Frostwolf Banner, Wildpaw Cavern
(472452,179024,30,2597,3058,1,169,36,2,-4.1,1.2,0.56464,0.82534,60,100,1); -- Stormpike Banner, Icewing Cavern

-- ################ Tol Barad Peninsula: 28065 and 28721 Walk A Mile In Their Shoes ################
-- Switched off by a hotfix in March 2011 and taken out of the achievement of the dailies. The two commanders no longer offer a quest that cannot be finished.
DELETE FROM `creature_queststarter` WHERE (`id`=47240 AND `quest`=28065) OR (`id`=48358 AND `quest`=28721);

-- ################ Skettis: 11085 Escape from Skettis ################
-- The prisoner stood in a hut without a cage and never moved. He waits in the cage now and walks over the bridge and down the ramp to the ground. Two Skettis Wing Guards attack on the way.
UPDATE `creature` SET `position_x`=-4106.62, `position_y`=3029.94, `position_z`=344.877, `orientation`=0.8274, `areaId`=3679, `spawntimesecs`=60 WHERE `guid`=52391 AND `id`=23383;
DELETE FROM `waypoints` WHERE `entry`=236800;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(236800,1,-4108.06,3031.46,344.879,NULL,0,0,0,'Skyguard Prisoner'),
(236800,2,-4110.58,3034.34,344.121,NULL,0,0,0,'Skyguard Prisoner'),
(236800,3,-4116.37,3033.79,344.083,NULL,0,0,0,'Skyguard Prisoner'),
(236800,4,-4122.83,3027.09,344.149,NULL,0,0,0,'Skyguard Prisoner'),
(236800,5,-4126.33,3027.21,344.158,NULL,0,0,0,'Skyguard Prisoner'),
(236800,6,-4128.94,3026.88,344.021,NULL,0,0,0,'Skyguard Prisoner'),
(236800,7,-4135.6,3028.52,339.992,NULL,0,0,0,'Skyguard Prisoner'),
(236800,8,-4144.75,3030.27,337.474,NULL,0,0,0,'Skyguard Prisoner'),
(236800,9,-4157.26,3032.66,337.446,NULL,0,0,0,'Skyguard Prisoner'),
(236800,10,-4171.01,3035.29,342.801,NULL,0,0,0,'Skyguard Prisoner'),
(236800,11,-4172.98,3035.67,343.267,NULL,0,0,0,'Skyguard Prisoner'),
(236800,12,-4175.09,3039.7,343.64,NULL,0,0,0,'Skyguard Prisoner'),
(236800,13,-4176.68,3049.94,344.072,NULL,0,0,0,'Skyguard Prisoner'),
(236800,14,-4182.15,3056.03,344.146,NULL,0,0,0,'Skyguard Prisoner'),
(236800,15,-4185.25,3060.86,344.157,NULL,0,0,0,'Skyguard Prisoner'),
(236800,16,-4184.97,3062.4,344.152,NULL,0,0,0,'Skyguard Prisoner'),
(236800,17,-4183.71,3065.44,342.625,NULL,0,0,0,'Skyguard Prisoner'),
(236800,18,-4181.35,3071.13,336.977,NULL,0,0,0,'Skyguard Prisoner'),
(236800,19,-4179.91,3079.19,329.741,NULL,0,0,0,'Skyguard Prisoner'),
(236800,20,-4178.71,3085.91,325.563,NULL,0,0,0,'Skyguard Prisoner'),
(236800,21,-4178.18,3088.9,324.177,NULL,0,0,0,'Skyguard Prisoner'),
(236800,22,-4175.07,3094.67,323.426,NULL,0,0,0,'Skyguard Prisoner');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (23383);
DELETE FROM `creature_text` WHERE `CreatureID`=23383 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23383,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Skyguard Prisoner - set free' FROM `broadcast_text` WHERE `ID`=21481;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23383,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Skyguard Prisoner - on the way' FROM `broadcast_text` WHERE `ID`=21484;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23383,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Skyguard Prisoner - safe' FROM `broadcast_text` WHERE `ID`=21485;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23383 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23383,0,0,9,19,0,100,0,11085,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Quest 11085 taken - nobody else can take it until he is back in the cage'),
(23383,0,9,1,61,0,100,0,0,0,0,0,0,53,0,236800,0,11085,0,1,7,0,0,0,0,0,0,0,'Skyguard Prisoner - Linked - start the way'),
(23383,0,1,0,61,0,100,0,0,0,0,0,0,9,0,0,0,0,0,0,15,185952,10,0,0,0,0,0,'Skyguard Prisoner - Linked - open the cage'),
(23383,0,2,3,40,0,100,0,1,236800,0,0,0,54,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Point 1 - pause'),
(23383,0,3,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Linked - speak'),
(23383,0,4,5,40,0,100,0,9,236800,0,0,0,12,21644,4,60000,1,0,0,1,0,0,0,-9,-2.5,2,0,'Skyguard Prisoner - Point 9 - a Skettis Wing Guard attacks'),
(23383,0,5,0,61,0,100,0,0,0,0,0,0,12,21644,4,60000,1,0,0,1,0,0,0,-9,0.5,2,0,'Skyguard Prisoner - Linked - a second one'),
(23383,0,6,0,40,0,100,0,12,236800,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Point 12 - speak'),
(23383,0,7,8,40,0,100,0,22,236800,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Point 22 - speak'),
(23383,0,8,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skyguard Prisoner - Linked - leave');

-- ################ Shadowmoon Valley: 11097 and 11101 The Deadliest Trap Ever Laid ################
-- Taking the quest gives the signal: the commander runs to his place, defenders come, and the Dragonmaw attack in waves for about a minute and a half. If the commander falls, he can be asked again after he has returned.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (23434,23452,23440,23441);
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (23440,23441);
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES (23440,0,1,0,NULL),(23441,0,1,0,NULL);
DELETE FROM `creature_text` WHERE `CreatureID`=23440 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23440,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=21656;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23440,0,1,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=21655;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23440,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1937;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23440,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1939;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23440,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1938;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23440 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23440,0,0,0,0,0,100,0,1000,1000,3500,3500,0,11,41440,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Shoot'''),
(23440,0,1,0,0,0,100,0,6000,6000,12000,12000,0,11,38370,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Aimed Shot'''),
(23440,0,2,0,0,0,100,0,8000,8000,15000,15000,0,11,41448,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Multi-Shot'''),
(23440,0,3,0,0,0,100,1,500,500,0,0,0,79,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - keeps his distance'),
(23440,0,4,0,4,0,30,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - Attack - speak');
DELETE FROM `creature_text` WHERE `CreatureID`=23441 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23441,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=21656;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23441,0,1,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=21655;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23441,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1937;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23441,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1939;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23441,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dragonmaw Skybreaker - attack' FROM `broadcast_text` WHERE `ID`=1938;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23441 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23441,0,0,0,0,0,100,0,1000,1000,3500,3500,0,11,41440,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Shoot'''),
(23441,0,1,0,0,0,100,0,6000,6000,12000,12000,0,11,38370,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Aimed Shot'''),
(23441,0,2,0,0,0,100,0,8000,8000,15000,15000,0,11,41448,0,0,0,0,0,2,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - ''Multi-Shot'''),
(23441,0,3,0,0,0,100,1,500,500,0,0,0,79,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - In combat - keeps his distance'),
(23441,0,4,0,4,0,30,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonmaw Skybreaker - Attack - speak');
DELETE FROM `creature_summon_groups` WHERE `summonerId` IN (23434,23452) AND `summonerType`=0 AND `groupId`=1;
INSERT INTO `creature_summon_groups` (`summonerId`,`summonerType`,`groupId`,`entry`,`position_x`,`position_y`,`position_z`,`orientation`,`summonType`,`summonTime`) VALUES
(23434,0,1,23435,-4083.84,1071.03,31.9116,5.2559,4,60000),
(23434,0,1,23435,-4083.11,1075.08,32.5654,5.2559,4,60000),
(23434,0,1,23435,-4079.09,1073.98,31.8,5.2559,4,60000),
(23434,0,1,23435,-4077.84,1078.41,32.7097,5.2559,4,60000),
(23434,0,1,23435,-4075.08,1078.48,32.4796,5.2559,4,60000),
(23434,0,1,23435,-4072.8,1082.43,33.3564,5.2559,4,60000),
(23434,0,1,23435,-4068.49,1082.18,33.0106,5.2559,4,60000),
(23434,0,1,23435,-4067.44,1085.14,33.8085,5.2559,4,60000),
(23452,0,1,23453,-3042.54,832.879,-9.42804,2.5463,4,60000),
(23452,0,1,23453,-3048.65,830.045,-10.5551,2.5463,4,60000),
(23452,0,1,23453,-3049.29,824.519,-10.5041,2.5463,4,60000),
(23452,0,1,23453,-3052.54,823.895,-10.5332,2.5463,4,60000),
(23452,0,1,23453,-3052.79,819.289,-10.477,2.5463,4,60000),
(23452,0,1,23453,-3044.22,836.612,-9.52011,2.5463,4,60000),
(23452,0,1,23453,-3057.13,815.938,-10.112,2.5463,4,60000);
DELETE FROM `creature_text` WHERE `CreatureID`=23434 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23434,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Commander Hobb - attack begins' FROM `broadcast_text` WHERE `ID`=21632;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23434,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Commander Hobb - victory' FROM `broadcast_text` WHERE `ID`=21663;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23434 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23434,0,0,0,19,0,100,0,11097,0,0,0,0,80,2343400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Quest 11097 taken - defence'),
(23434,0,1,0,64,0,100,0,0,0,0,0,0,80,2343400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Addressed again after a defeat - defence'),
(23434,0,2,0,4,0,100,0,0,0,0,0,0,39,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Attacked - calls for help'),
(23434,0,3,0,0,0,100,0,1000,1000,2000,2000,0,11,41440,0,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Hobb - In combat - ''Shoot'''),
(23434,0,4,0,0,0,100,0,6000,6000,12000,12000,0,11,38370,0,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Hobb - In combat - ''Aimed Shot'''),
(23434,0,5,0,0,0,100,0,8000,8000,15000,15000,0,11,41448,0,0,0,0,0,2,0,0,0,0,0,0,0,'Commander Hobb - In combat - ''Multi-Shot''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=23434 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,23434,0,0,9,0,11097,0,0,0,0,0,'','Commander Hobb - only for a player with the quest');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2343400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2343400,9,0,0,0,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - no longer to be addressed'),
(2343400,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - yell'),
(2343400,9,2,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - run'),
(2343400,9,3,0,0,0,100,0,1000,1000,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-4085,1096,38.54,5.3,'Commander Hobb - Script - run to the place of the fight'),
(2343400,9,4,0,0,0,100,0,0,0,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - defenders come'),
(2343400,9,5,0,0,0,100,0,7000,7000,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - this is his place now'),
(2343400,9,6,0,0,0,100,0,1000,1000,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4087,1067,44,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,7,0,0,0,100,0,100,100,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4076,1071,48,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,8,0,0,0,100,0,100,100,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4078,1083,41,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,9,0,0,0,100,0,100,100,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4058,1085,50,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,10,0,0,0,100,0,100,100,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4066,1095,52,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,11,0,0,0,100,0,100,100,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4051,1099,47,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,12,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4076,1071,48,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,13,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4087,1067,44,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,14,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4051,1099,47,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,15,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4066,1095,52,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,16,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4058,1085,50,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,17,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4076,1071,48,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,18,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4087,1067,44,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,19,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4051,1099,47,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,20,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4076,1071,48,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,21,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4078,1083,41,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,22,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4051,1099,47,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,23,0,0,0,100,0,5500,5500,0,0,0,12,23440,4,30000,1,0,0,8,0,0,0,-4087,1067,44,1.7,'Commander Hobb - Script - Dragonmaw Skybreaker'),
(2343400,9,24,0,0,0,100,0,10000,10000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - yell'),
(2343400,9,25,0,0,0,100,0,0,0,0,0,0,15,11097,0,0,0,0,0,18,100,0,0,0,0,0,0,'Commander Hobb - Script - quest credit for everybody near'),
(2343400,9,26,0,0,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,11,23440,100,0,0,0,0,0,'Commander Hobb - Script - the last attackers flee'),
(2343400,9,27,0,0,0,100,0,5000,5000,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-4106.57,1126.79,43.644,5.65,'Commander Hobb - Script - back to the camp'),
(2343400,9,28,0,0,0,100,0,8000,8000,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - this is his place again'),
(2343400,9,29,0,0,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Hobb - Script - can be addressed again');
DELETE FROM `creature_text` WHERE `CreatureID`=23452 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23452,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Commander Arcus - attack begins' FROM `broadcast_text` WHERE `ID`=21685;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 23452,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Commander Arcus - victory' FROM `broadcast_text` WHERE `ID`=21728;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23452 AND `source_type`=0 AND `id` IN (3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23452,0,3,0,19,0,100,0,11101,0,0,0,0,80,2345200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Quest 11101 taken - defence'),
(23452,0,4,0,64,0,100,0,0,0,0,0,0,80,2345200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Addressed again after a defeat - defence'),
(23452,0,5,0,4,0,100,0,0,0,0,0,0,39,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Attacked - calls for help');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=23452 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,23452,0,0,9,0,11101,0,0,0,0,0,'','Commander Arcus - only for a player with the quest');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2345200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2345200,9,0,0,0,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - no longer to be addressed'),
(2345200,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - yell'),
(2345200,9,2,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - run'),
(2345200,9,3,0,0,0,100,0,1000,1000,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-3057,826,-10.47,2.5,'Commander Arcus - Script - run to the place of the fight'),
(2345200,9,4,0,0,0,100,0,0,0,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - defenders come'),
(2345200,9,5,0,0,0,100,0,7000,7000,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - this is his place now'),
(2345200,9,6,0,0,0,100,0,1000,1000,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3077,828,14,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,7,0,0,0,100,0,100,100,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3072,822,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,8,0,0,0,100,0,100,100,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3078,832,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,9,0,0,0,100,0,100,100,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3082,850,9,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,10,0,0,0,100,0,100,100,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3070,854,1.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,11,0,0,0,100,0,100,100,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3055,854,7.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,12,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3072,822,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,13,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3077,828,14,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,14,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3055,854,7.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,15,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3070,854,1.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,16,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3082,850,9,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,17,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3072,822,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,18,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3077,828,14,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,19,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3055,854,7.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,20,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3072,822,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,21,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3078,832,2.3,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,22,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3055,854,7.6,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,23,0,0,0,100,0,5500,5500,0,0,0,12,23441,4,30000,1,0,0,8,0,0,0,-3077,828,14,1.7,'Commander Arcus - Script - Dragonmaw Skybreaker'),
(2345200,9,24,0,0,0,100,0,10000,10000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - yell'),
(2345200,9,25,0,0,0,100,0,0,0,0,0,0,15,11101,0,0,0,0,0,18,100,0,0,0,0,0,0,'Commander Arcus - Script - quest credit for everybody near'),
(2345200,9,26,0,0,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,11,23441,100,0,0,0,0,0,'Commander Arcus - Script - the last attackers flee'),
(2345200,9,27,0,0,0,100,0,5000,5000,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-3023.1,793.828,-8.8214,2.639,'Commander Arcus - Script - back to the camp'),
(2345200,9,28,0,0,0,100,0,8000,8000,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - this is his place again'),
(2345200,9,29,0,0,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Arcus - Script - can be addressed again');

-- ################ Icecrown: 13284 and 13301 Assault by Ground ################
-- The squad leader sets out when the quest is taken, five soldiers follow. Vrykul ambush them four times. At the gate every soldier who is still alive gives one credit to the players around him.
DELETE FROM `waypoints` WHERE `entry`=236801;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(236801,1,7267.47,1513.11,321.101,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,2,7262.08,1522.13,322.781,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,3,7258.2,1528.03,324.766,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,4,7258.9,1536.19,327.97,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,5,7259.69,1545.47,332.991,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,6,7261.28,1552.23,336.939,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,7,7262.56,1560.25,340.868,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,8,7261.44,1569.5,344.573,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,9,7256.04,1577.16,350.38,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,10,7245.87,1583.33,358.627,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,11,7235.4,1582.46,365.785,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,12,7227.5,1580.62,370.843,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,13,7223.12,1584.65,374.247,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,14,7220.19,1589.6,377.672,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,15,7221.28,1597.79,379.132,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,16,7231.53,1599.71,380.835,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,17,7244.61,1604.73,382.654,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,18,7254.52,1610.92,383.888,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,19,7263.68,1612.56,382.778,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,20,7276.39,1611.02,383.531,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,21,7288.75,1607.65,389.084,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,22,7301.3,1610.83,396.176,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,23,7312.62,1613.75,401.043,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,24,7325.46,1619.44,408.955,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,25,7336.22,1624.36,416.786,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,26,7344.82,1632.38,425.037,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,27,7344.28,1642.79,429.96,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,28,7344.28,1642.79,429.96,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,29,7332.73,1644.65,431.505,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,30,7320.07,1646.6,432.943,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,31,7308.4,1648.01,433.642,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,32,7297.06,1650.87,434.887,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,33,7286.66,1655.95,435.096,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,34,7276.17,1655.57,434.651,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,35,7263.66,1652.5,434.152,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,36,7250.86,1653.05,434.345,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,37,7239.87,1661.84,439.529,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,38,7227.71,1668.63,447.967,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,39,7215.83,1677.98,458.037,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,40,7207.03,1685.58,464.554,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,41,7198.43,1693.49,469.207,NULL,0,0,0,'Skybreaker Squad Leader'),
(236801,42,7189.35,1702.63,473.235,NULL,0,0,0,'Skybreaker Squad Leader');
DELETE FROM `waypoints` WHERE `entry`=236802;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`point_comment`) VALUES
(236802,1,7503.93,1790.99,357.285,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,2,7502.61,1800.28,356.863,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,3,7500.47,1817.72,355.487,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,4,7491.7,1825.33,360.781,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,5,7482.51,1834.36,369.439,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,6,7472.07,1839.38,377.258,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,7,7459.39,1840.83,387.083,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,8,7445.41,1839.45,397.161,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,9,7435.62,1845.03,403.664,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,10,7425.28,1845.93,411.936,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,11,7414.68,1845.89,419.947,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,12,7408.84,1838.55,424.703,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,13,7404.26,1825.32,428.076,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,14,7396.14,1817,430.819,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,15,7383.08,1803.63,435.749,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,16,7371.49,1791.86,440.379,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,17,7358.52,1781.96,445.676,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,18,7345.37,1772.43,451.143,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,19,7341.18,1759.16,452.72,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,20,7335.7,1748.92,454.544,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,21,7326.92,1732.49,456.744,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,22,7317.86,1725.23,460.711,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,23,7305.95,1720.51,466.371,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,24,7284.95,1720.43,471.162,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,25,7268.57,1720.36,474.854,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,26,7250,1718.9,475.005,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,27,7233.69,1717.44,472.978,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,28,7216.94,1709.8,473.315,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,29,7201.11,1705.87,472.483,NULL,0,0,0,'Kor''kron Squad Leader'),
(236802,30,7193.72,1711.64,474.572,NULL,0,0,0,'Kor''kron Squad Leader');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (31737,31833,31701,31832);
DELETE FROM `creature_text` WHERE `CreatureID`=31737 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32400;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,0,1,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32403;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,0,2,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32397;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,0,3,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32399;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,0,4,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32404;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - at the gate' FROM `broadcast_text` WHERE `ID`=32353;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31737,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Skybreaker Squad Leader - sets out' FROM `broadcast_text` WHERE `ID`=32351;
DELETE FROM `creature_text` WHERE `CreatureID`=31833 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31833,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Kor''kron Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32413;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31833,0,1,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Kor''kron Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32407;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31833,0,2,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Kor''kron Squad Leader - ambush' FROM `broadcast_text` WHERE `ID`=32405;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31833,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Kor''kron Squad Leader - at the gate' FROM `broadcast_text` WHERE `ID`=32412;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 31833,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Kor''kron Squad Leader - sets out' FROM `broadcast_text` WHERE `ID`=32409;
DELETE FROM `smart_scripts` WHERE `entryorguid`=31701 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(31701,0,0,0,38,0,100,0,1,1,0,0,0,29,3,150,0,0,0,0,7,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader sets out - follow him'),
(31701,0,1,0,38,0,100,0,1,2,0,0,0,29,3,210,0,0,0,0,7,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader sets out - follow him'),
(31701,0,2,0,38,0,100,0,1,3,0,0,0,29,6,160,0,0,0,0,7,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader sets out - follow him'),
(31701,0,3,0,38,0,100,0,1,4,0,0,0,29,6,200,0,0,0,0,7,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader sets out - follow him'),
(31701,0,4,0,38,0,100,0,1,5,0,0,0,29,8,180,0,0,0,0,7,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader sets out - follow him'),
(31701,0,5,6,38,0,100,0,2,1,0,0,0,85,59677,2,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Infantry - At the gate - quest credit'),
(31701,0,6,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Infantry - Linked - takes his post'),
(31701,0,7,0,38,0,100,0,3,1,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Infantry - The leader is dead - withdraw'),
(31701,0,8,0,0,0,100,0,3000,3000,6000,6000,0,11,29426,0,0,0,0,0,2,0,0,0,0,0,0,0,'Skybreaker Infantry - In combat - ''Heroic Strike''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=31832 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(31832,0,0,0,38,0,100,0,1,1,0,0,0,29,3,150,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader sets out - follow him'),
(31832,0,1,0,38,0,100,0,1,2,0,0,0,29,3,210,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader sets out - follow him'),
(31832,0,2,0,38,0,100,0,1,3,0,0,0,29,6,160,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader sets out - follow him'),
(31832,0,3,0,38,0,100,0,1,4,0,0,0,29,6,200,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader sets out - follow him'),
(31832,0,4,0,38,0,100,0,1,5,0,0,0,29,8,180,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader sets out - follow him'),
(31832,0,5,6,38,0,100,0,2,1,0,0,0,85,59764,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Infantry - At the gate - quest credit'),
(31832,0,6,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Infantry - Linked - takes his post'),
(31832,0,7,0,38,0,100,0,3,1,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Infantry - The leader is dead - withdraw'),
(31832,0,8,0,0,0,100,0,3000,3000,6000,6000,0,11,29426,0,0,0,0,0,2,0,0,0,0,0,0,0,'Kor''kron Infantry - In combat - ''Heroic Strike''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=31737 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(31737,0,40,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - Appears - waits for a player'),
(31737,0,0,1,19,1,100,0,13284,0,0,0,0,53,1,236801,0,13284,0,2,7,0,0,0,0,0,0,0,'Skybreaker Squad Leader - Quest 13284 taken - set out'),
(31737,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,124407,31701,0,0,0,0,0,'Skybreaker Squad Leader - the squad follows'),
(31737,0,2,3,61,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,10,124408,31701,0,0,0,0,0,'Skybreaker Squad Leader - the squad follows'),
(31737,0,3,4,61,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,10,124409,31701,0,0,0,0,0,'Skybreaker Squad Leader - the squad follows'),
(31737,0,4,5,61,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,10,124410,31701,0,0,0,0,0,'Skybreaker Squad Leader - the squad follows'),
(31737,0,5,41,61,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,10,124411,31701,0,0,0,0,0,'Skybreaker Squad Leader - the squad follows'),
(31737,0,41,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - Linked - on the way, who takes the quest now does not turn him back'),
(31737,0,6,0,40,0,100,0,3,236801,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - Sets out - speak'),
(31737,0,7,8,40,0,100,0,13,236801,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7214,1591.2,380.7,6.1,'Skybreaker Squad Leader - Point 13 - ambush'),
(31737,0,8,9,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7225.5,1603,379.47,3.8,'Skybreaker Squad Leader - Point 13 - ambush'),
(31737,0,9,10,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7228.9,1597.9,380.28,3.7,'Skybreaker Squad Leader - Point 13 - ambush'),
(31737,0,10,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7235.4,1599.8,380.97,3.4,'Skybreaker Squad Leader - Point 13 - ambush'),
(31737,0,11,12,40,0,100,0,25,236801,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7352,1654.8,432.78,4.6,'Skybreaker Squad Leader - Point 25 - ambush'),
(31737,0,12,13,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7343.97,1656.06,433.3,4.5,'Skybreaker Squad Leader - Point 25 - ambush'),
(31737,0,13,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7335.12,1648.5,431.61,5.57,'Skybreaker Squad Leader - Point 25 - ambush'),
(31737,0,14,15,40,0,100,0,31,236801,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7279,1658,434.72,0,'Skybreaker Squad Leader - Point 31 - ambush'),
(31737,0,15,16,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7273,1652,434.72,0,'Skybreaker Squad Leader - Point 31 - ambush'),
(31737,0,16,17,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7270,1656,434.8,0,'Skybreaker Squad Leader - Point 31 - ambush'),
(31737,0,17,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7276,1651,435.05,0,'Skybreaker Squad Leader - Point 31 - ambush'),
(31737,0,18,19,40,0,100,0,37,236801,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7204,1689,466.73,5.5,'Skybreaker Squad Leader - Point 37 - ambush'),
(31737,0,19,20,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7201,1684,466.82,5.5,'Skybreaker Squad Leader - Point 37 - ambush'),
(31737,0,20,21,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7196,1692,469.42,5.5,'Skybreaker Squad Leader - Point 37 - ambush'),
(31737,0,21,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7207,1691,466.32,5.5,'Skybreaker Squad Leader - Point 37 - ambush'),
(31737,0,22,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - Attacked - yell'),
(31737,0,23,24,40,0,100,0,42,236801,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - At the gate - speak'),
(31737,0,24,25,61,0,100,0,0,0,0,0,0,85,59677,2,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - At the gate - quest credit'),
(31737,0,25,26,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,124407,31701,0,0,0,0,0,'Skybreaker Squad Leader - at the gate - the squad takes its post'),
(31737,0,26,27,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,124408,31701,0,0,0,0,0,'Skybreaker Squad Leader - at the gate - the squad takes its post'),
(31737,0,27,28,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,124409,31701,0,0,0,0,0,'Skybreaker Squad Leader - at the gate - the squad takes its post'),
(31737,0,28,29,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,124410,31701,0,0,0,0,0,'Skybreaker Squad Leader - at the gate - the squad takes its post'),
(31737,0,29,30,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,124411,31701,0,0,0,0,0,'Skybreaker Squad Leader - at the gate - the squad takes its post'),
(31737,0,30,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skybreaker Squad Leader - At the gate - leaves'),
(31737,0,31,32,6,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,124407,31701,0,0,0,0,0,'Skybreaker Squad Leader - Dead - the squad withdraws'),
(31737,0,32,33,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,124408,31701,0,0,0,0,0,'Skybreaker Squad Leader - Dead - the squad withdraws'),
(31737,0,33,34,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,124409,31701,0,0,0,0,0,'Skybreaker Squad Leader - Dead - the squad withdraws'),
(31737,0,34,35,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,124410,31701,0,0,0,0,0,'Skybreaker Squad Leader - Dead - the squad withdraws'),
(31737,0,35,0,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,124411,31701,0,0,0,0,0,'Skybreaker Squad Leader - Dead - the squad withdraws');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-122312 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-122312,0,40,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Appears - waits for a player'),
(-122312,0,0,1,19,1,100,0,13301,0,0,0,0,53,1,236802,0,13301,0,2,7,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Quest 13301 taken - set out'),
(-122312,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,122296,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122312,0,2,3,61,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,10,122297,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122312,0,3,4,61,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,10,122298,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122312,0,4,5,61,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,10,122299,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122312,0,5,41,61,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,10,122300,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122312,0,41,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Linked - on the way, who takes the quest now does not turn him back'),
(-122312,0,6,0,40,0,100,0,3,236802,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Sets out - speak'),
(-122312,0,7,8,40,0,100,0,7,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.68,1857.33,412.63,5.9,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122312,0,8,9,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7416.69,1851.82,417.24,5.89,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122312,0,9,10,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.9,1844.2,415.36,0.33,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122312,0,10,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7426.77,1847.52,410.5,0,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122312,0,11,12,40,0,100,0,16,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1776,450.13,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122312,0,12,13,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7343,1776,452.42,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122312,0,13,14,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1769,450.2,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122312,0,14,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7341,1770,452.76,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122312,0,15,16,40,0,100,0,22,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1722,473.94,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122312,0,16,17,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1715,473.47,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122312,0,17,18,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1721,473.62,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122312,0,18,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1716,471.85,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122312,0,19,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Attacked - yell'),
(-122312,0,20,21,40,0,100,0,30,236802,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - speak'),
(-122312,0,21,22,61,0,100,0,0,0,0,0,0,85,59764,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - quest credit'),
(-122312,0,22,23,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122296,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122312,0,23,24,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122297,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122312,0,24,25,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122298,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122312,0,25,26,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122299,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122312,0,26,27,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122300,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122312,0,27,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - leaves'),
(-122312,0,28,29,6,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122296,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122312,0,29,30,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122297,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122312,0,30,31,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122298,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122312,0,31,32,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122299,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122312,0,32,0,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122300,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-122313 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-122313,0,40,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Appears - waits for a player'),
(-122313,0,0,1,19,1,100,0,13301,0,0,0,0,53,1,236802,0,13301,0,2,7,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Quest 13301 taken - set out'),
(-122313,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,122301,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122313,0,2,3,61,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,10,122302,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122313,0,3,4,61,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,10,122303,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122313,0,4,5,61,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,10,122304,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122313,0,5,41,61,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,10,122305,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122313,0,41,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Linked - on the way, who takes the quest now does not turn him back'),
(-122313,0,6,0,40,0,100,0,3,236802,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Sets out - speak'),
(-122313,0,7,8,40,0,100,0,7,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.68,1857.33,412.63,5.9,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122313,0,8,9,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7416.69,1851.82,417.24,5.89,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122313,0,9,10,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.9,1844.2,415.36,0.33,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122313,0,10,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7426.77,1847.52,410.5,0,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122313,0,11,12,40,0,100,0,16,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1776,450.13,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122313,0,12,13,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7343,1776,452.42,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122313,0,13,14,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1769,450.2,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122313,0,14,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7341,1770,452.76,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122313,0,15,16,40,0,100,0,22,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1722,473.94,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122313,0,16,17,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1715,473.47,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122313,0,17,18,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1721,473.62,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122313,0,18,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1716,471.85,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122313,0,19,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Attacked - yell'),
(-122313,0,20,21,40,0,100,0,30,236802,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - speak'),
(-122313,0,21,22,61,0,100,0,0,0,0,0,0,85,59764,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - quest credit'),
(-122313,0,22,23,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122301,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122313,0,23,24,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122302,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122313,0,24,25,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122303,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122313,0,25,26,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122304,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122313,0,26,27,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122305,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122313,0,27,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - leaves'),
(-122313,0,28,29,6,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122301,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122313,0,29,30,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122302,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122313,0,30,31,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122303,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122313,0,31,32,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122304,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122313,0,32,0,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122305,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-122314 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-122314,0,40,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Appears - waits for a player'),
(-122314,0,0,1,19,1,100,0,13301,0,0,0,0,53,1,236802,0,13301,0,2,7,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Quest 13301 taken - set out'),
(-122314,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,122306,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122314,0,2,3,61,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,10,122307,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122314,0,3,4,61,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,10,122308,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122314,0,4,5,61,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,10,122309,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122314,0,5,41,61,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,10,122310,31832,0,0,0,0,0,'Kor''kron Squad Leader - the squad follows'),
(-122314,0,41,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Linked - on the way, who takes the quest now does not turn him back'),
(-122314,0,6,0,40,0,100,0,3,236802,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Sets out - speak'),
(-122314,0,7,8,40,0,100,0,7,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.68,1857.33,412.63,5.9,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122314,0,8,9,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7416.69,1851.82,417.24,5.89,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122314,0,9,10,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7421.9,1844.2,415.36,0.33,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122314,0,10,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7426.77,1847.52,410.5,0,'Kor''kron Squad Leader - Point 7 - ambush'),
(-122314,0,11,12,40,0,100,0,16,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1776,450.13,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122314,0,12,13,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7343,1776,452.42,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122314,0,13,14,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7348,1769,450.2,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122314,0,14,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7341,1770,452.76,0.7,'Kor''kron Squad Leader - Point 16 - ambush'),
(-122314,0,15,16,40,0,100,0,22,236802,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1722,473.94,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122314,0,16,17,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7247,1715,473.47,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122314,0,17,18,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1721,473.62,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122314,0,18,0,61,0,100,0,0,0,0,0,0,12,31746,4,60000,0,0,0,8,0,0,0,7243,1716,471.85,0,'Kor''kron Squad Leader - Point 22 - ambush'),
(-122314,0,19,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - Attacked - yell'),
(-122314,0,20,21,40,0,100,0,30,236802,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - speak'),
(-122314,0,21,22,61,0,100,0,0,0,0,0,0,85,59764,2,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - quest credit'),
(-122314,0,22,23,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122306,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122314,0,23,24,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122307,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122314,0,24,25,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122308,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122314,0,25,26,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122309,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122314,0,26,27,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,10,122310,31832,0,0,0,0,0,'Kor''kron Squad Leader - at the gate - the squad takes its post'),
(-122314,0,27,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Kor''kron Squad Leader - At the gate - leaves'),
(-122314,0,28,29,6,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122306,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122314,0,29,30,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122307,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122314,0,30,31,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122308,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122314,0,31,32,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122309,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws'),
(-122314,0,32,0,61,0,100,0,0,0,0,0,0,45,3,1,0,0,0,0,10,122310,31832,0,0,0,0,0,'Kor''kron Squad Leader - Dead - the squad withdraws');
-- A new squad is ready after two minutes (ESTIMATE).
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id` IN (31701,31832,31737,31833) AND `map`=571;

-- ################ Hallow's End: 29399 and 29425 Shopping Around, 29415 Missing Heirlooms ################
-- The persons who take these quests back were missing. They are there during Hallow's End only.
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) SELECT 474140,54021,0,1519,5150,1,169,-8531.5,609,102.88,0.64,120,NULL FROM (SELECT 1 `n`) `one` WHERE NOT EXISTS (SELECT 1 FROM (SELECT `guid` FROM `creature` WHERE `id`=54021) `c`); -- Hudson Barnes, Shady Lady
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) SELECT 474141,54146,1,1637,5167,1,169,1927,-4516,29.28,6.22,120,NULL FROM (SELECT 1 `n`) `one` WHERE NOT EXISTS (SELECT 1 FROM (SELECT `guid` FROM `creature` WHERE `id`=54146) `c`); -- Delian Sunshade, Droffers and Son Salvage
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`unit_flags`) SELECT 474142,54142,1,14,374,1,169,1487.9,-4997.3,17.87,2.6,120,NULL FROM (SELECT 1 `n`) `one` WHERE NOT EXISTS (SELECT 1 FROM (SELECT `guid` FROM `creature` WHERE `id`=54142) `c`); -- Hired Courier, cabin of the goblin ship
DELETE FROM `game_event_creature` WHERE `guid` IN (474140,474141,474142);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) SELECT 12,`guid` FROM `creature` WHERE `guid` IN (474140,474141,474142);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`auras`) SELECT `guid`,7,1,'' FROM `creature` WHERE `guid`=474142;
-- The client has an area trigger for each of the three places.
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6920;
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES (6920,29415);
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6914,6922);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6914,'SmartTrigger'),(6922,'SmartTrigger');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (54021,54146);
DELETE FROM `creature_text` WHERE `CreatureID`=54021 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54021,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - Shopping Around' FROM `broadcast_text` WHERE `ID`=52661;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54021,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - Shopping Around' FROM `broadcast_text` WHERE `ID`=52662;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54021,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - Shopping Around' FROM `broadcast_text` WHERE `ID`=52666;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54021,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hudson Barnes - Shopping Around' FROM `broadcast_text` WHERE `ID`=52670;
DELETE FROM `creature_text` WHERE `CreatureID`=53991 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53991,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Quincy Cutler - Shopping Around' FROM `broadcast_text` WHERE `ID`=52663;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53991,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Quincy Cutler - Shopping Around' FROM `broadcast_text` WHERE `ID`=52664;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53991,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Quincy Cutler - Shopping Around' FROM `broadcast_text` WHERE `ID`=52665;
DELETE FROM `creature_text` WHERE `CreatureID`=54146 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54146,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - Shopping Around' FROM `broadcast_text` WHERE `ID`=52777;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54146,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - Shopping Around' FROM `broadcast_text` WHERE `ID`=52781;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54146,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - Shopping Around' FROM `broadcast_text` WHERE `ID`=52782;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54146,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Delian Sunshade - Shopping Around' FROM `broadcast_text` WHERE `ID`=52783;
DELETE FROM `creature_text` WHERE `CreatureID`=6986 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 6986,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dran Droffers - Shopping Around' FROM `broadcast_text` WHERE `ID`=52778;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 6986,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dran Droffers - Shopping Around' FROM `broadcast_text` WHERE `ID`=52779;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 6986,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Dran Droffers - Shopping Around' FROM `broadcast_text` WHERE `ID`=52780;
DELETE FROM `smart_scripts` WHERE `entryorguid`=6914 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6914,2,0,1,46,0,100,0,6914,0,0,0,0,33,54022,0,0,0,0,0,7,0,0,0,0,0,0,0,'Area trigger - Quest 29399 - credit'),
(6914,2,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,474140,54021,0,0,0,0,0,'Area trigger - Linked - the talk begins');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6914 AND `SourceId` IN (0,2);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6914,2,0,9,0,29399,0,0,0,0,0,'','Area trigger - only during quest 29399');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54021 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54021,0,0,0,38,0,100,0,1,1,45000,45000,0,80,5402100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Player enters - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5402100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5402100,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,1,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,2,0,0,0,100,0,5500,5500,0,0,0,1,0,0,0,0,0,0,19,53991,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,3,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,19,53991,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,4,0,0,0,100,0,5500,5500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,5,0,0,0,100,0,5500,5500,0,0,0,1,2,0,0,0,0,0,19,53991,20,0,0,0,0,0,'Hudson Barnes - Script - talk'),
(5402100,9,6,0,0,0,100,0,5500,5500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hudson Barnes - Script - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6922 AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(6922,2,0,1,46,0,100,0,6922,0,0,0,0,33,54022,0,0,0,0,0,7,0,0,0,0,0,0,0,'Area trigger - Quest 29425 - credit'),
(6922,2,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,474141,54146,0,0,0,0,0,'Area trigger - Linked - the talk begins');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=6922 AND `SourceId` IN (0,2);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6922,2,0,9,0,29425,0,0,0,0,0,'','Area trigger - only during quest 29425');
DELETE FROM `smart_scripts` WHERE `entryorguid`=54146 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54146,0,0,0,38,0,100,0,1,1,45000,45000,0,80,5414600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Player enters - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5414600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5414600,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,1,0,0,0,100,0,5500,5500,0,0,0,1,0,0,0,0,0,0,19,6986,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,2,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,19,6986,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,3,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,4,0,0,0,100,0,5500,5500,0,0,0,1,2,0,0,0,0,0,19,6986,20,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,5,0,0,0,100,0,5500,5500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk'),
(5414600,9,6,0,0,0,100,0,5500,5500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Delian Sunshade - Script - talk');

-- ################ Deepholm: 29329 Elemental Bonds: Patience ################
-- Aggra takes the player to the Staidridge and waits there. Thrall stands there, frozen. Ten kills (a Corestone of Patience counts three times) set him free; everybody near gets the credit.
-- Simplified: the walk along the Path of Earth is a jump, the progress bar is counted without being shown. Numbers and exact spots are ESTIMATE.
-- Order of the chain: Into Constant Earth (29337) comes first. The way to the Firelands is offered again to a player who has spoken with Aggra already and came back.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29329,29337) ON DUPLICATE KEY UPDATE `PrevQuestID`=29337;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(474150,53738,646,5042,5797,1,169,1229,-215,21.12,2.8,120,0,0,NULL), -- Aggra, Staidridge
(474151,53736,646,5042,5797,1,169,1221,-212,21.77,6,120,0,0,NULL), -- Thrall, frozen
(474152,53744,646,5042,5797,1,169,1224,-214,21.79,0,120,0,0,33555200); -- Event controller
-- Aggra and Thrall at the Staidridge are seen from the start of the quest until the next one is taken (quest invisibility, the general aura and its detection).
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`auras`) VALUES (474150,0,1,'49414'),(474151,0,1,'16245 49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5797 AND `quest_start`=29329;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,5797,29329,29338,0,0,2,3,74,11);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12940 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12940,0,0,0,47,0,29338,10,0,0,0,0,'','Show gossip option during quest ''Into Unrelenting Flame'', also when it is complete'),
(15,12940,0,0,1,9,0,29329,0,0,0,0,0,'','Show gossip option if quest ''Elemental Bonds: Patience'' is taken');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53738 AND `source_type`=0 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53738,0,2,0,62,0,100,0,12940,0,0,0,0,62,646,0,0,0,0,0,7,0,0,0,1232,-205,19.54,4.2,'Aggra - Gossip option 0 selected - to the Staidridge');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=53738 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,53738,0,0,9,0,29329,0,0,0,0,0,'','Aggra - only during quest ''Elemental Bonds: Patience''');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (53739,53894,53744);
DELETE FROM `creature_text` WHERE `CreatureID`=53738 AND `GroupID` IN (0,1,2,3,4,5,6,7);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52579;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52300;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52302;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,3,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52303;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52305;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52306;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52308;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53738,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52311;
DELETE FROM `creature_text` WHERE `CreatureID`=53736 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53736,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52301;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53736,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52309;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53736,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52310;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53736,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall - Elemental Bonds: Patience' FROM `broadcast_text` WHERE `ID`=52312;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53739 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53739,0,0,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53744,150,0,0,0,0,0,'Element of Patience - Dead - counts');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53894 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53894,0,0,1,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53744,150,0,0,0,0,0,'Corestone of Patience - Dead - counts'),
(53894,0,1,2,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53744,150,0,0,0,0,0,'Corestone of Patience - Linked - counts'),
(53894,0,2,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53744,150,0,0,0,0,0,'Corestone of Patience - Linked - counts');
DELETE FROM `smart_scripts` WHERE `entryorguid`=53744 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53744,0,0,0,38,0,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event controller - An element is dead - count'),
(53744,0,1,0,77,0,100,0,1,1,0,0,0,80,5374400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event controller - 1 dead - talk'),
(53744,0,2,0,77,0,100,0,1,4,0,0,0,80,5374401,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event controller - 4 dead - talk'),
(53744,0,3,0,77,0,100,0,1,7,0,0,0,80,5374402,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event controller - 7 dead - talk'),
(53744,0,4,0,77,0,100,0,1,10,0,0,0,80,5374403,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event controller - 10 dead - talk'),
(53744,0,5,0,77,0,100,0,1,10,0,0,0,33,53744,0,0,0,0,0,18,100,0,0,0,0,0,0,'Event controller - 10 dead - quest credit for everybody near'),
(53744,0,6,0,77,0,100,0,1,10,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event controller - 10 dead - count anew');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5374400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5374400,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374400,9,1,0,0,0,100,0,5000,5000,0,0,0,1,0,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374400,9,2,0,0,0,100,0,5000,5000,0,0,0,1,2,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5374401 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5374401,9,0,0,0,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374401,9,1,0,0,0,100,0,5000,5000,0,0,0,1,0,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374401,9,2,0,0,0,100,0,5000,5000,0,0,0,1,4,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5374402 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5374402,9,0,0,0,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374402,9,1,0,0,0,100,0,5000,5000,0,0,0,1,0,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374402,9,2,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5374403 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5374403,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374403,9,1,0,0,0,100,0,5000,5000,0,0,0,1,2,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374403,9,2,0,0,0,100,0,5000,5000,0,0,0,1,7,0,0,0,0,0,19,53738,40,0,0,0,0,0,'Event controller - Script - talk'),
(5374403,9,3,0,0,0,100,0,5000,5000,0,0,0,1,3,0,0,0,0,0,19,53736,40,0,0,0,0,0,'Event controller - Script - talk');

-- ################ Shadowfang Keep: 27344 A Well-Earned Reward, 27395 A Marksman's Weapon, 27355 A Boon for the Powerful, 27402 Token of Power ################
-- Lord Godfrey did not drop the two quest items, neither in the normal nor in the heroic dungeon.
DELETE FROM `creature_loot_template` WHERE `Entry` IN (46964,49712) AND `Item` IN (60877,60882);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(46964,60877,0,100,1,0,1,0,1,1,'Lord Godfrey - Godfrey''s Crystal Scope'),
(46964,60882,0,100,1,0,1,0,1,1,'Lord Godfrey - Tenebrous Orb'),
(49712,60877,0,100,1,0,1,0,1,1,'Lord Godfrey (heroic) - Godfrey''s Crystal Scope'),
(49712,60882,0,100,1,0,1,0,1,1,'Lord Godfrey (heroic) - Tenebrous Orb');
-- The other bosses drop the quest items of the remaining classes in the normal dungeon only, the same items are given in the heroic one.
DELETE FROM `creature_loot_template` WHERE (`Entry`=49709 AND `Item` IN (60878,60885)) OR (`Entry`=49710 AND `Item` IN (60879,60880)) OR (`Entry`=49711 AND `Item` IN (60876,60881));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(49709,60878,0,100,1,0,1,0,1,1,'Baron Silverlaine (heroic) - quest item'),
(49709,60885,0,100,1,0,1,0,1,1,'Baron Silverlaine (heroic) - quest item'),
(49710,60879,0,100,1,0,1,0,1,1,'Commander Springvale (heroic) - quest item'),
(49710,60880,0,100,1,0,1,0,1,1,'Commander Springvale (heroic) - quest item'),
(49711,60876,0,100,1,0,1,0,1,1,'Lord Walden (heroic) - quest item'),
(49711,60881,0,100,1,0,1,0,1,1,'Lord Walden (heroic) - quest item');
