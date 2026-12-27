-- Quests whose giver never appeared: Molten Front, Elemental Bonds, Stormwind, Wetlands, Hillsbrad, Deepholm, Darnassus, Tirisfal
-- Creature guids 473700-473799, gameobject guids 472630-472659, waypoint paths 237000-237099
-- Texts are taken from broadcast_text. Places from the map marks of the quests, measured on the floor; spots and times without a source are marked ESTIMATE
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 473700 AND 473799;
DELETE FROM `creature` WHERE `guid` BETWEEN 473700 AND 473799;
DELETE FROM `gameobject_addon` WHERE `guid` BETWEEN 472630 AND 472659;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 472630 AND 472659;

-- ################ Tirisfal Glades: 25046 A Daughter's Embrace ################
-- Lieutenant Sanders hangs at his noose and gives the quest, Lilian Voss walks along and the scene with her father plays. Only the credit at its end went to nobody: the list is started by the sight of her father, who is no player. It goes to the player whom she follows now.
UPDATE `smart_scripts` SET `target_type`=23 WHERE `entryorguid`=3903801 AND `source_type`=9 AND `id`=20 AND `action_type`=33 AND `action_param1`=39098;

-- ################ Wetlands: 25815 The Third Fleet, 25816 Cursed to Roam ################
-- First Mate Fitzsimmons stood nowhere. Place from the map mark of the quest (outside the Deepwater Tavern), direction ESTIMATE. His ghost is gone as soon as the Eye of Paleth is found (quest 25819).
DELETE FROM `creature` WHERE `guid` IN (473700);
DELETE FROM `creature_addon` WHERE `guid` IN (473700);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473700,1239,0,11,150,1,169,-3790.6,-836.0,-0.39,3.6,300,0,0,NULL); -- First Mate Fitzsimmons, Menethil Harbor
DELETE FROM `creature_addon` WHERE `guid` IN (473700);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473700,0,1,0,'49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=150 AND `quest_start`=0;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,150,0,25819,0,0,2,3,64,1);

-- ################ Darnassus: 28517 The Howling Oak, 26385 Breaking Waves of Change (worgen) ################
-- Genn Greymane was missing at the Howling Oak, so the first quest had no end and the second one no beginning. Place from the map mark of the quests, direction ESTIMATE. Later he lives in Stormwind: a worgen sees him here until he has taken care of the second quest.
DELETE FROM `creature` WHERE `guid` IN (473701);
DELETE FROM `creature_addon` WHERE `guid` IN (473701);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473701,48736,1,1657,5687,1,169,10316.7,2447.0,1330.43,4.0,120,0,0,NULL); -- Genn Greymane, Howling Oak
DELETE FROM `creature_addon` WHERE `guid` IN (473701);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473701,0,1,0,'49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=1657 AND `quest_start`=0;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,1657,0,26385,0,2097152,2,3,64,11);
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=1657 AND `quest_start`=28517;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,1657,28517,0,0,2097152,2,3,10,11);

-- ################ Deepholm: 27048 Underground Economy ################
-- Ricket stood nowhere and her bombs did nothing. Place from the map mark of the quest, direction ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (473702);
DELETE FROM `creature_addon` WHERE `guid` IN (473702);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473702,44968,646,5042,5293,1,169,1905.0,-79.3,-175.89,0.2,300,0,0,NULL); -- Ricket, Crumbling Depths
-- A bomb ticks for four seconds (ESTIMATE). Every crystal formation within 10 yards loses one chunk then, and the player is thrown back.
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49823;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49823 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49823,0,0,0,54,0,100,0,0,0,0,0,0,80,4982300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4982300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4982300,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Set Reactstate Passive'),
(4982300,9,1,0,0,0,100,0,0,0,0,0,0,11,92825,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Cast ''Bomb Ticking'''),
(4982300,9,2,0,0,0,100,0,1000,1000,0,0,0,11,92825,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Cast ''Bomb Ticking'''),
(4982300,9,3,0,0,0,100,0,1000,1000,0,0,0,11,92825,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Cast ''Bomb Ticking'''),
(4982300,9,4,0,0,0,100,0,1000,1000,0,0,0,11,92825,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Cast ''Bomb Ticking'''),
(4982300,9,5,0,0,0,100,0,1000,1000,0,0,0,11,92789,2,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Cast ''Crystal Formation Explosion'''),
(4982300,9,6,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,9,49824,0,10,0,0,0,0,'Ricket Ticker - Script - Set Data 1 1 On The Formations Near'),
(4982300,9,7,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,9,49865,0,10,0,0,0,0,'Ricket Ticker - Script - Set Data 1 1 On The Formations Near'),
(4982300,9,8,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,9,49866,0,10,0,0,0,0,'Ricket Ticker - Script - Set Data 1 1 On The Formations Near'),
(4982300,9,9,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,9,49867,0,10,0,0,0,0,'Ricket Ticker - Script - Set Data 1 1 On The Formations Near'),
(4982300,9,10,0,0,0,100,0,500,500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ricket Ticker - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49824;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49824 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49824,0,0,0,38,0,100,0,1,1,1000,1000,0,11,92791,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deep Alabaster Bunny - On Data Set 1 1 - Cast Crystal Summon');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92791 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,92791,0,0,31,0,3,49824,0,0,0,0,'','Crystal summon - only at its own formation');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49865;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49865 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49865,0,0,0,38,0,100,0,1,1,1000,1000,0,11,92817,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deep Celestite Bunny - On Data Set 1 1 - Cast Crystal Summon');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92817 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,92817,0,0,31,0,3,49865,0,0,0,0,'','Crystal summon - only at its own formation');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49866;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49866 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49866,0,0,0,38,0,100,0,1,1,1000,1000,0,11,92818,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deep Amethyst Bunny - On Data Set 1 1 - Cast Crystal Summon');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92818 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,92818,0,0,31,0,3,49866,0,0,0,0,'','Crystal summon - only at its own formation');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49867;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49867 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49867,0,0,0,38,0,100,0,1,1,1000,1000,0,11,92819,2,0,0,0,0,1,0,0,0,0,0,0,0,'Deep Garnet Bunny - On Data Set 1 1 - Cast Crystal Summon');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92819 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,92819,0,0,31,0,3,49867,0,0,0,0,'','Crystal summon - only at its own formation');

-- ################ Hillsbrad Foothills: 28604 Deception and Trickery ################
-- Lilith appeared nowhere. A player who has done Decimation gets the aura of the client in the Headland now: it calls Lilith, whom only this player sees, and makes the Stormpike dwarves peaceful. She leaves when the player leaves the Headland.
-- 28603 and 28604 belong together (warcraft.wiki.gg, list of the quests of the zone), 28605 needs both.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28603 WHERE `ID` IN (28603,28604);
DELETE FROM `spell_area` WHERE `spell`=91391 AND `area`=1680 AND `quest_start`=28566;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (91391,1680,28566,28605,0,0,2,3,64,11);
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=91391 AND `spell_effect`=91393;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES (91391,91393,0,'Summon Lilith Controller - calls Lilith');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=-91391 AND `spell_effect`=-91393;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES (-91391,-91393,0,'Summon Lilith Controller - ends the aura that called Lilith');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49035;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49035 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49035,0,0,1,54,0,100,0,0,0,0,0,0,29,2,45,0,0,0,0,23,0,0,0,0,0,0,0,'Lilith - On Just Summoned - Follow Summoner'),
(49035,0,1,2,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Just Summoned - Set Unit Flag Immune To Creatures'),
(49035,0,2,3,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Just Summoned - Set Run On'),
(49035,0,3,4,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Just Summoned - Set Active On'),
(49035,0,4,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Just Summoned - Set Event Phase 1'),
(49035,0,5,6,60,1,100,1,500,500,0,0,0,86,82819,2,23,0,0,0,9,49035,0,50,0,0,0,0,'Lilith - After 500 ms - Summoner Sends An Older Lilith Away'),
(49035,0,6,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - After 500 ms - Set Event Phase 2'),
(49035,0,7,0,8,2,100,0,82819,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Spellhit Of The Second Marker - Despawn'),
(49035,0,8,9,60,0,100,0,3000,3000,3000,3000,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - Every 3 Seconds - Count'),
(49035,0,9,0,61,0,100,0,0,0,0,0,0,86,82818,2,23,0,0,0,1,0,0,0,0,0,0,0,'Lilith - Every 3 Seconds - Summoner Casts The Marker'),
(49035,0,10,0,8,0,100,0,82818,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Lilith - On Spellhit Of The Marker - Reset Counter'),
(49035,0,11,0,77,0,100,0,1,3,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lilith - No Marker Three Times - Despawn');
-- The markers are spells of the client without any effect that nothing else uses. The first one tells Lilith that her player is still in the Headland, and Prince Anduin that his player has the quest at the files of Samuelson. The second one sends an older Lilith of the same player away.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=82818 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,82818,0,0,31,1,3,49035,0,0,0,0,'','Marker - Lilith'),
(17,0,82818,0,0,1,0,91391,0,0,0,0,0,'','Marker - only for a player in the Headland'),
(17,0,82818,0,1,31,1,3,44293,0,0,0,0,'','Marker - Prince Anduin'),
(17,0,82818,0,1,9,0,27064,0,0,0,0,0,'','Marker - only during quest 27064');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=82819 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,82819,0,0,31,1,3,49035,0,0,0,0,'','Second marker - Lilith'),
(17,0,82819,0,0,33,1,0,5,0,0,0,0,'','Second marker - only the own Lilith of the player');
-- The barrel: trainees within 12 yards who still stand come one after the other, drink, get sick and lie down for a minute (distance and times ESTIMATE)
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=49036;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49036 AND `source_type`=0 AND `id` IN (0,1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49036,0,0,3,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Water Barrel - On Just Summoned - Set Reactstate Passive'),
(49036,0,3,0,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Water Barrel - On Just Summoned - Set Unit Flags Immune To Players And Creatures'),
(49036,0,1,0,60,0,100,0,1500,1500,4000,4000,0,45,1,1,0,0,0,0,9,48912,0,12,0,0,0,0,'Water Barrel - On Update - Set Data 1 1 On Trainees Near'),
(49036,0,2,0,38,0,100,0,2,1,0,0,0,33,49037,0,0,0,0,0,23,0,0,0,0,0,0,0,'Water Barrel - On Data Set 2 1 - Quest Credit ''Deception and Trickery''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=48912;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48912 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48912,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - On Reset - Set Event Phase 1'),
(48912,0,1,2,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - On Data Set 1 1 - Set Event Phase 2'),
(48912,0,2,3,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,7,0,0,0,0,0,0,0,'Stormpike Trainee - On Data Set 1 1 - Set Data 2 1 On Water Barrel'),
(48912,0,3,0,61,0,100,0,0,0,0,0,0,80,4891200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - On Data Set 1 1 - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4891200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4891200,9,0,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Set Orientation To Water Barrel'),
(4891200,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Say Line 0'),
(4891200,9,2,0,0,0,100,0,1500,1500,0,0,0,5,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Play Emote Eat'),
(4891200,9,3,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Say Line 1'),
(4891200,9,4,0,0,0,100,0,3500,3500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Say Line 2'),
(4891200,9,5,0,0,0,100,0,500,500,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Set Stand State Kneel'),
(4891200,9,6,0,0,0,100,0,3500,3500,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Remove Stand State Kneel'),
(4891200,9,7,0,0,0,100,0,0,0,0,0,0,90,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Set Stand State Dead'),
(4891200,9,8,0,0,0,100,0,60000,60000,0,0,0,91,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Remove Stand State Dead'),
(4891200,9,9,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Set Event Phase 1');
DELETE FROM `creature_text` WHERE `CreatureID`=48912 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49140;
DELETE FROM `creature_text` WHERE `CreatureID`=48912 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49142;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,1,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49143;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,1,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49144;
DELETE FROM `creature_text` WHERE `CreatureID`=48912 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49145;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49146;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49147;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49148;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49156;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48912,2,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormpike Trainee' FROM `broadcast_text` WHERE `ID`=49157;
-- 28603 Infiltration: with Lilith beside the player the three instructors are peaceful, too. The player has to insult them as in the original (texts from the client data, the menu numbers are own ones).
-- Captain Crudbeard belonged to another faction than the two other instructors and attacked in spite of the disguise.
UPDATE `creature_template` SET `faction`=1534 WHERE `entry`=48924;
DELETE FROM `npc_text` WHERE `ID`=48922;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`Probability0`) SELECT 48922,`Text`,`Text1`,`ID`,1 FROM `broadcast_text` WHERE `ID`=49158;
DELETE FROM `gossip_menu` WHERE `MenuID`=48922;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (48922,48922);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=48922;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT 48922,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID`=49159;
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=48922;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`) VALUES (48922,48922);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=48922 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,48922,0,0,0,9,0,28603,0,0,0,0,0,'','Instructor Rufus - only during quest ''Infiltration''');
DELETE FROM `creature_text` WHERE `CreatureID`=48922 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48922,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Instructor Rufus' FROM `broadcast_text` WHERE `ID`=49160;
DELETE FROM `creature_text` WHERE `CreatureID`=48922 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48922,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Instructor Rufus' FROM `broadcast_text` WHERE `ID`=49161;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=48922;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48922 AND `source_type`=0 AND `id` IN (10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48922,0,10,11,62,0,100,0,48922,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Instructor Rufus - On Gossip Option 0 Selected - Close Gossip'),
(48922,0,11,0,61,0,100,0,0,0,0,0,0,80,4892200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - On Gossip Option 0 Selected - Run Script'),
(48922,0,12,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - On Reset - Restore Faction'),
(48922,0,13,0,1,0,100,0,10000,10000,10000,10000,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - Out Of Combat - Restore Faction If The Player Is Gone');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4892200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4892200,9,0,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Instructor Rufus - Script - Set Orientation To Invoker'),
(4892200,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - Script - Say Line 0'),
(4892200,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - Script - Say Line 1'),
(4892200,9,3,0,0,0,100,0,2000,2000,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Instructor Rufus - Script - Set Faction Hostile'),
(4892200,9,4,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Instructor Rufus - Script - Attack Invoker');
DELETE FROM `npc_text` WHERE `ID`=48923;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`Probability0`) SELECT 48923,`Text`,`Text1`,`ID`,1 FROM `broadcast_text` WHERE `ID`=49162;
DELETE FROM `gossip_menu` WHERE `MenuID`=48923;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (48923,48923);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=48923;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT 48923,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID`=49163;
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=48923;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`) VALUES (48923,48923);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=48923 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,48923,0,0,0,9,0,28603,0,0,0,0,0,'','Drill Sergeant Magnus - only during quest ''Infiltration''');
DELETE FROM `creature_text` WHERE `CreatureID`=48923 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48923,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Drill Sergeant Magnus' FROM `broadcast_text` WHERE `ID`=49164;
DELETE FROM `creature_text` WHERE `CreatureID`=48923 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48923,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Drill Sergeant Magnus' FROM `broadcast_text` WHERE `ID`=49007;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=48923;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48923 AND `source_type`=0 AND `id` IN (10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48923,0,10,11,62,0,100,0,48923,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Gossip Option 0 Selected - Close Gossip'),
(48923,0,11,0,61,0,100,0,0,0,0,0,0,80,4892300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Gossip Option 0 Selected - Run Script'),
(48923,0,12,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Reset - Restore Faction'),
(48923,0,13,0,1,0,100,0,10000,10000,10000,10000,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Out Of Combat - Restore Faction If The Player Is Gone');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4892300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4892300,9,0,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Script - Set Orientation To Invoker'),
(4892300,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Script - Say Line 0'),
(4892300,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Script - Say Line 1'),
(4892300,9,3,0,0,0,100,0,2000,2000,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Script - Set Faction Hostile'),
(4892300,9,4,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Script - Attack Invoker');
DELETE FROM `npc_text` WHERE `ID`=48924;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`Probability0`) SELECT 48924,`Text`,`Text1`,`ID`,1 FROM `broadcast_text` WHERE `ID`=49166;
DELETE FROM `gossip_menu` WHERE `MenuID`=48924;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (48924,48924);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=48924;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) SELECT 48924,0,0,IF(`Text`<>'',`Text`,`Text1`),`ID`,1,1 FROM `broadcast_text` WHERE `ID`=49165;
DELETE FROM `creature_template_gossip` WHERE `CreatureID`=48924;
INSERT INTO `creature_template_gossip` (`CreatureID`,`MenuID`) VALUES (48924,48924);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=48924 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,48924,0,0,0,9,0,28603,0,0,0,0,0,'','Captain Crudbeard - only during quest ''Infiltration''');
DELETE FROM `creature_text` WHERE `CreatureID`=48924 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48924,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Captain Crudbeard' FROM `broadcast_text` WHERE `ID`=49167;
DELETE FROM `creature_text` WHERE `CreatureID`=48924 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 48924,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Captain Crudbeard' FROM `broadcast_text` WHERE `ID`=49168;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=48924;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48924 AND `source_type`=0 AND `id` IN (10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48924,0,10,11,62,0,100,0,48924,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Crudbeard - On Gossip Option 0 Selected - Close Gossip'),
(48924,0,11,0,61,0,100,0,0,0,0,0,0,80,4892400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - On Gossip Option 0 Selected - Run Script'),
(48924,0,12,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - On Reset - Restore Faction'),
(48924,0,13,0,1,0,100,0,10000,10000,10000,10000,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - Out Of Combat - Restore Faction If The Player Is Gone');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4892400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4892400,9,0,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Crudbeard - Script - Set Orientation To Invoker'),
(4892400,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - Script - Say Line 0'),
(4892400,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - Script - Say Line 1'),
(4892400,9,3,0,0,0,100,0,2000,2000,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captain Crudbeard - Script - Set Faction Hostile'),
(4892400,9,4,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Crudbeard - Script - Attack Invoker');

-- ################ Stormwind: Prince Anduin and the Twilight's Hammer ################
-- Order of the quests as in the original (warcraft.wiki.gg): Rallying the Fleet leads to Peasant Problems and Unholy Cow, The Usual Suspects and Missing Parts lead to He's Holding Out on Us, Expert Opinion needs both ends. Before, a player could take only one of the two ways.
UPDATE `quest_template_addon` SET `PrevQuestID`=26977,`NextQuestID`=0,`ExclusiveGroup`=0 WHERE `ID`=26997;
UPDATE `quest_template_addon` SET `PrevQuestID`=26975,`NextQuestID`=0,`ExclusiveGroup`=0 WHERE `ID`=27044;
UPDATE `quest_template_addon` SET `PrevQuestID`=27044,`NextQuestID`=28807,`ExclusiveGroup`=-27060 WHERE `ID`=27060;
UPDATE `quest_template_addon` SET `PrevQuestID`=26997,`NextQuestID`=28807,`ExclusiveGroup`=-27060 WHERE `ID`=27064;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27064 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27064,0,0,8,0,27038,0,0,0,0,0,'','He''s Holding Out on Us - after Missing Parts');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=20 AND `SourceGroup`=0 AND `SourceEntry`=27064 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(20,0,27064,0,0,8,0,27038,0,0,0,0,0,'','He''s Holding Out on Us - after Missing Parts');
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45028;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45029;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45030;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=44987;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=44988;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=44989;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45004;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45005;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,8,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45006;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,9,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=45059;
DELETE FROM `creature_text` WHERE `CreatureID`=44293 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=44926;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44293,10,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Anduin Wrynn' FROM `broadcast_text` WHERE `ID`=44927;

-- ################ Stormwind: 26997 The Usual Suspects ################
-- The dock workers could not be asked: the spell of their click is not in the client. It is the spell "Interrogate" now. The line about the player ("harshly interrogates a cowering dock worker") is missing, it would need a script. A worker who was asked is left alone for a minute (ESTIMATE).
UPDATE `creature_template` SET `npcflag`=16777216,`unit_flags`=`unit_flags` & ~33554432 WHERE `entry`=29152;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=29152;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (29152,83577,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=29152 AND `SourceEntry`=83577 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,29152,83577,0,0,9,0,26997,0,0,0,0,0,'','Stormwind Dock Worker - click only during quest ''The Usual Suspects''');
DELETE FROM `creature_text` WHERE `CreatureID`=29152 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44915;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44912;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44914;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44913;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44908;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44910;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44911;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 29152,0,7,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Stormwind Dock Worker' FROM `broadcast_text` WHERE `ID`=44909;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=29152;
DELETE FROM `smart_scripts` WHERE `entryorguid`=29152 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29152,0,0,1,73,0,100,0,0,0,0,0,0,33,44827,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Dock Worker - On Spellclick - Quest Credit ''The Usual Suspects'''),
(29152,0,1,0,61,0,100,0,0,0,0,0,0,80,2915200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Stormwind Dock Worker - On Spellclick - Run Script'),
(29152,0,2,0,73,0,25,0,0,0,0,0,0,1,10,0,0,0,0,0,19,44293,40,0,0,0,0,0,'Stormwind Dock Worker - On Spellclick - Prince Anduin Says A Line');
DELETE FROM `smart_scripts` WHERE `entryorguid`=2915200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2915200,9,0,0,0,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormwind Dock Worker - Script - Remove Npc Flag Spellclick'),
(2915200,9,1,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Dock Worker - Script - Set Orientation To Invoker'),
(2915200,9,2,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormwind Dock Worker - Script - Say A Line'),
(2915200,9,3,0,0,0,100,0,0,0,0,0,0,5,431,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormwind Dock Worker - Script - Play Emote Cower'),
(2915200,9,4,0,0,0,100,0,60000,60000,0,0,0,82,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Stormwind Dock Worker - Script - Add Npc Flag Spellclick');

-- ################ Stormwind: 27044 Peasant Problems, 27060 Unholy Cow, 27064 He's Holding Out on Us, 28807 Expert Opinion ################
-- The prince who follows the player gives the credits now: at Farmer Wollerton, at the altar with the ambush and in front of Samuelson's files on the third floor.
DELETE FROM `smart_scripts` WHERE `entryorguid`=44293 AND `source_type`=0 AND `id` IN (5,6,7,8,9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44293,0,5,0,75,0,100,0,0,44807,10,1000,0,15,27044,0,0,0,0,0,23,0,0,0,0,0,0,0,'Anduin Wrynn - Within 10 Yards Of Farmer Wollerton - Quest Event ''Peasant Problems'''),
(44293,0,6,0,76,0,100,0,0,205190,12,2000,0,86,82818,2,23,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - Within 12 Yards Of Samuelson''s Files - Summoner Casts The Marker'),
(44293,0,9,0,8,0,100,0,82818,0,30000,30000,0,80,4429300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - On Spellhit Of The Marker - Run Script'),
(44293,0,7,8,19,0,100,0,28807,0,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - On Quest ''Expert Opinion'' Taken - Say Line 9'),
(44293,0,8,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - On Quest ''Expert Opinion'' Taken - Despawn In 5000 ms');
-- Marker spell 82818: conditions see Lilith above
DELETE FROM `smart_scripts` WHERE `entryorguid`=4429300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4429300,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Say Line 0'),
(4429300,9,1,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Stop Follow'),
(4429300,9,2,0,0,0,100,0,500,500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-8716.9,327.0,122.1,1.3,'Anduin Wrynn - Script - Move To The Files'),
(4429300,9,3,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Say Line 1'),
(4429300,9,4,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Say Line 2'),
(4429300,9,5,0,0,0,100,0,1000,1000,0,0,0,33,44921,0,0,0,0,0,23,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Quest Credit ''He''s Holding Out on Us'''),
(4429300,9,6,0,0,0,100,0,3000,3000,0,0,0,29,2,150,0,0,0,0,23,0,0,0,0,0,0,0,'Anduin Wrynn - Script - Follow Summoner');
DELETE FROM `creature_text` WHERE `CreatureID`=44807 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44807,0,0,IF(`Text`<>'',`Text`,`Text1`),16,0,100,0,0,0,0,`ID`,0,'Farmer Wollerton' FROM `broadcast_text` WHERE `ID`=44986;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44807;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44807 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44807,0,0,1,75,0,100,0,0,44293,10,120000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Farmer Wollerton - Prince Anduin Within 10 Yards - Say Line 0'),
(44807,0,1,2,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,19,44293,20,0,0,0,0,0,'Farmer Wollerton - Prince Anduin Within 10 Yards - Look At Him'),
(44807,0,2,3,61,0,100,0,0,0,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Farmer Wollerton - Prince Anduin Within 10 Yards - Kneel'),
(44807,0,3,0,61,0,100,0,0,0,0,0,0,67,1,15000,15000,0,0,100,1,0,0,0,0,0,0,0,'Farmer Wollerton - Prince Anduin Within 10 Yards - Create Timed Event'),
(44807,0,4,0,59,0,100,0,1,0,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Farmer Wollerton - On Timed Event 1 - Stand Up');
-- The ambush at the altar: three Twilight Strikers one after the other (times and places ESTIMATE). If it is not finished within three minutes, it is ready for the next player.
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=50253;
DELETE FROM `smart_scripts` WHERE `entryorguid`=50253 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50253,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - On Reset - Set Event Phase 1'),
(50253,0,1,0,10,0,100,0,1,15,2000,2000,1,33,44909,0,0,0,0,0,18,15,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Quest Credit ''Crime Scene Discovered'' For Everybody Near'),
(50253,0,2,3,10,1,100,0,1,15,2000,2000,1,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Set Event Phase 2'),
(50253,0,3,4,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Reset Counter'),
(50253,0,4,5,61,0,100,0,0,0,0,0,0,67,1,180000,180000,0,0,100,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Create Timed Event'),
(50253,0,5,13,61,0,100,0,0,0,0,0,0,80,5025300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Run Script'),
(50253,0,6,0,38,2,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - On Data Set 1 1 - Count A Dead Striker'),
(50253,0,7,8,77,2,100,0,1,3,0,0,0,1,8,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - 3 Dead - Prince Anduin Says Line 8'),
(50253,0,8,9,61,0,100,0,0,0,0,0,0,33,44910,0,0,0,0,0,18,60,0,0,0,0,0,0,'Twilight Hammer Cult Site - 3 Dead - Quest Credit ''Prince Anduin Protected'''),
(50253,0,9,10,61,0,100,0,0,0,0,0,0,28,83842,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - 3 Dead - Shield Of The Prince Ends'),
(50253,0,10,11,61,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - 3 Dead - Remove Timed Event'),
(50253,0,11,0,61,0,100,0,0,0,0,0,0,67,1,15000,15000,0,0,100,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - 3 Dead - Create Timed Event'),
(50253,0,12,14,59,0,100,0,1,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - On Timed Event 1 - Set Event Phase 1'),
(50253,0,13,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - Player In Sight - Set Active On'),
(50253,0,14,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Hammer Cult Site - On Timed Event 1 - Set Active Off');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=50253 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,50253,0,0,9,0,27060,0,0,0,0,0,'','Cult Site - only during quest ''Unholy Cow'''),
(22,2,50253,0,0,29,0,44293,40,0,0,0,0,'','Cult Site - only with Prince Anduin');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=50253 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,50253,0,0,9,0,27060,0,0,0,0,0,'','Cult Site - only during quest ''Unholy Cow'''),
(22,3,50253,0,0,29,0,44293,40,0,0,0,0,'','Cult Site - only with Prince Anduin');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5025300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5025300,9,0,0,0,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Says Line 3'),
(5025300,9,1,0,0,0,100,0,5000,5000,0,0,0,1,4,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Says Line 4'),
(5025300,9,2,0,0,0,100,0,8000,8000,0,0,0,1,5,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Says Line 5'),
(5025300,9,3,0,0,0,100,0,500,500,0,0,0,12,44808,4,60000,1,0,0,8,0,0,0,-8041,976,82.5,0,'Twilight Hammer Cult Site - Script - Summon Twilight Striker'),
(5025300,9,4,0,0,0,100,0,0,0,0,0,0,86,83842,2,19,44293,60,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Casts His Shield'),
(5025300,9,5,0,0,0,100,0,12000,12000,0,0,0,1,6,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Says Line 6'),
(5025300,9,6,0,0,0,100,0,0,0,0,0,0,12,44808,4,60000,1,0,0,8,0,0,0,-8056,977,81,0,'Twilight Hammer Cult Site - Script - Summon Twilight Striker'),
(5025300,9,7,0,0,0,100,0,12000,12000,0,0,0,1,7,0,0,0,0,0,19,44293,60,0,0,0,0,0,'Twilight Hammer Cult Site - Script - Prince Anduin Says Line 7'),
(5025300,9,8,0,0,0,100,0,0,0,0,0,0,12,44808,4,60000,1,0,0,8,0,0,0,-8057,962,80,0,'Twilight Hammer Cult Site - Script - Summon Twilight Striker');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44808;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44808 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44808,0,0,0,0,0,100,0,3000,4000,5000,7000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,'Twilight Striker - In Combat - Cast ''Sinister Strike'''),
(44808,0,1,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,50253,100,0,0,0,0,0,'Twilight Striker - On Just Died - Set Data 1 1 On Twilight Hammer Cult Site');

-- ################ Stormwind: 27072 The Old Barracks ################
-- Nobody was in the old barracks. Jack Bauden sits unconscious in his chair (the chair is there), the Crazed Cultists stand in the yard and in the building inside the area of the quest map. Their exact places and the time of their return are ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (473703);
DELETE FROM `creature_addon` WHERE `guid` IN (473703);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473703,50049,0,1519,5409,1,169,-8647.2,1076.7,105.7,3.6,60,0,0,NULL); -- Jack Bauden, tied to his chair
DELETE FROM `creature_addon` WHERE `guid` IN (473703);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473703,5,1,0,'');
DELETE FROM `creature` WHERE `guid` IN (473710,473711,473712,473713,473714,473715,473716,473717,473718,473719);
DELETE FROM `creature_addon` WHERE `guid` IN (473710,473711,473712,473713,473714,473715,473716,473717,473718,473719);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473710,44814,0,1519,5409,1,169,-8640,1050,99.5,2.6,90,0,0,NULL), -- Crazed Cultist
(473711,44814,0,1519,5409,1,169,-8646,998,99.0,1.6,90,0,0,NULL), -- Crazed Cultist
(473712,44814,0,1519,5409,1,169,-8630,993,99.5,2.9,90,0,0,NULL), -- Crazed Cultist
(473713,44814,0,1519,5409,1,169,-8660,1024,99.5,0.8,90,0,0,NULL), -- Crazed Cultist
(473714,44814,0,1519,5409,1,169,-8670,1037,99.5,5.6,90,0,0,NULL), -- Crazed Cultist
(473715,44814,0,1519,5409,1,169,-8680,1050,99.5,0.3,90,0,0,NULL), -- Crazed Cultist
(473716,44814,0,1519,5409,1,169,-8668,1052,99.5,1.7,90,0,0,NULL), -- Crazed Cultist
(473717,44814,0,1519,5409,1,169,-8660,1068,105.6,3.3,90,0,0,NULL), -- Crazed Cultist
(473718,44814,0,1519,5409,1,169,-8668,1076,105.6,0.2,90,0,0,NULL), -- Crazed Cultist
(473719,44814,0,1519,5409,1,169,-8680,1102,99.6,5.0,90,0,0,NULL); -- Crazed Cultist
DELETE FROM `creature_text` WHERE `CreatureID`=44814 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50441;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50442;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50443;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50444;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50445;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50446;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50447;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,7,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50448;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44814,0,8,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Crazed Cultist' FROM `broadcast_text` WHERE `ID`=50449;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44814;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44814 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44814,0,0,0,4,0,60,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Crazed Cultist - On Aggro - Say Line 0'),
(44814,0,1,0,0,0,100,0,4000,6000,12000,15000,0,11,84535,0,0,0,0,0,2,0,0,0,0,0,0,0,'Crazed Cultist - In Combat - Cast ''Zealotry''');
DELETE FROM `creature_text` WHERE `CreatureID`=44815 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50441;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50442;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50443;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50444;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50445;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50446;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50447;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,7,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50448;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44815,0,8,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Warped Cultist' FROM `broadcast_text` WHERE `ID`=50449;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44815;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44815 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44815,0,0,0,4,0,60,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warped Cultist - On Aggro - Say Line 0'),
(44815,0,1,0,0,0,100,0,4000,6000,12000,15000,0,11,84535,0,0,0,0,0,2,0,0,0,0,0,0,0,'Warped Cultist - In Combat - Cast ''Zealotry''');

-- ################ Stormwind: 27092 Cataclysm in the Catacombs ################
-- The Black Bishop and his cultists were missing under the cathedral. The bishop slides between the four corners of the room (dark bolts of the four bunnies). His death opens the shield before the explosives. Places inside the catacombs and times are ESTIMATE.
DELETE FROM `creature` WHERE `guid` IN (473720,473721,473722,473723,473724,473725,473726,473727,473728,473729,473730);
DELETE FROM `creature_addon` WHERE `guid` IN (473720,473721,473722,473723,473724,473725,473726,473727,473728,473729,473730);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473720,44816,0,1519,5704,1,169,-8482,840,72.05,2.6,120,0,0,NULL), -- The Black Bishop
(473721,44957,0,1519,5704,1,169,-8493,834,72.75,0,120,0,0,NULL), -- Black Bishop Teleport Bunny
(473722,44957,0,1519,5704,1,169,-8484,829,72.75,0,120,0,0,NULL), -- Black Bishop Teleport Bunny
(473723,44957,0,1519,5704,1,169,-8479,850,72.75,0,120,0,0,NULL), -- Black Bishop Teleport Bunny
(473724,44957,0,1519,5704,1,169,-8469,846,72.75,0,120,0,0,NULL), -- Black Bishop Teleport Bunny
(473725,44815,0,1519,5704,1,169,-8506,807,81.65,1.5,120,0,0,NULL), -- Warped Cultist
(473726,44815,0,1519,5704,1,169,-8482,796,81.65,3.1,120,0,0,NULL), -- Warped Cultist
(473727,44815,0,1519,5704,1,169,-8462,811,81.65,3.1,120,0,0,NULL), -- Warped Cultist
(473728,50135,0,1519,5704,1,169,-8498,811,81.65,4.0,120,0,0,NULL), -- Babbling Cultist
(473729,50135,0,1519,5704,1,169,-8474,803,81.65,1.0,120,0,0,NULL), -- Babbling Cultist
(473730,50135,0,1519,5704,1,169,-8458,819,81.65,4.7,120,0,0,NULL); -- Babbling Cultist
DELETE FROM `creature_text` WHERE `CreatureID`=50135 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49989;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,1,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49990;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,2,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49991;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,3,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49992;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,4,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49994;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,5,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49995;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,6,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49996;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 50135,0,7,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Babbling Cultist' FROM `broadcast_text` WHERE `ID`=49997;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=50135;
DELETE FROM `smart_scripts` WHERE `entryorguid`=50135 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(50135,0,0,0,1,0,100,0,10000,40000,45000,75000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Babbling Cultist - Out Of Combat - Say Line 0');
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45117;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45101;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45102;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45103;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45104;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45118;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45105;
DELETE FROM `creature_text` WHERE `CreatureID`=44816 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 44816,7,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'The Black Bishop' FROM `broadcast_text` WHERE `ID`=45113;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44816;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44816 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44816,0,0,1,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - On Aggro - Say Line 0'),
(44816,0,1,0,61,0,100,0,0,0,0,0,0,11,48168,2,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - On Aggro - Cast ''Inner Fire'''),
(44816,0,2,0,0,0,100,0,2000,3000,6000,8000,0,11,13860,0,0,0,0,0,2,0,0,0,0,0,0,0,'The Black Bishop - In Combat - Cast ''Mind Blast'''),
(44816,0,3,0,0,0,100,0,8000,10000,25000,30000,0,11,11974,2,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - In Combat - Cast ''Power Word: Shield'''),
(44816,0,4,5,0,0,100,0,12000,14000,14000,16000,0,45,1,1,0,0,0,0,9,44957,0,40,0,0,0,0,'The Black Bishop - In Combat - Diagonal Slide'),
(44816,0,5,0,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - In Combat - Say Line 1'),
(44816,0,6,0,2,0,100,1,0,60,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - At 60% Health - Say Line 2'),
(44816,0,7,0,2,0,100,1,0,40,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - At 40% Health - Say Line 3'),
(44816,0,8,0,2,0,100,1,0,20,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - At 20% Health - Say Line 4'),
(44816,0,9,0,5,0,100,0,5000,5000,1,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - On Killed Player - Say Line 5'),
(44816,0,10,11,6,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - On Just Died - Say Line 6'),
(44816,0,11,12,61,0,100,0,0,0,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Black Bishop - On Just Died - Say Line 7'),
(44816,0,12,0,61,0,100,0,0,0,0,0,0,9,0,0,0,0,0,0,20,205199,40,0,0,0,0,0,'The Black Bishop - On Just Died - Open The Shield');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=44957;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44957 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44957,0,0,0,38,0,40,0,1,1,0,0,0,11,83995,2,0,0,0,0,7,0,0,0,0,0,0,0,'Black Bishop Teleport Bunny - On Data Set 1 1 - Cast ''Diagonal Slide Effect''');

-- ################ The Smoke-Stained Locket: 29302 Unlocking the Secrets Within, 29303 Tragedy and Family, 29310 The Tipping Point, 29311 The Rest is History ################
-- Neither Rabine Saturna nor the two graves showed the memories of Leyara, so no quest of this chain could be finished. The visions are the original spells, persons, places and texts now; only the player who called them sees them. The order of the texts is the one of warcraft.wiki.gg, the times between them are ESTIMATE.
DELETE FROM `creature_text` WHERE `CreatureID`=11801 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11801,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Rabine Saturna' FROM `broadcast_text` WHERE `ID`=51837;
DELETE FROM `creature_text` WHERE `CreatureID`=11801 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11801,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Rabine Saturna' FROM `broadcast_text` WHERE `ID`=51838;
DELETE FROM `creature_text` WHERE `CreatureID`=11801 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11801,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Rabine Saturna' FROM `broadcast_text` WHERE `ID`=51839;
DELETE FROM `creature_text` WHERE `CreatureID`=11801 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 11801,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Rabine Saturna' FROM `broadcast_text` WHERE `ID`=51840;
DELETE FROM `creature_text` WHERE `CreatureID`=53288 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53288,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'General Rajaxx' FROM `broadcast_text` WHERE `ID`=11433;
DELETE FROM `creature_text` WHERE `CreatureID`=53289 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53289,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51842;
DELETE FROM `creature_text` WHERE `CreatureID`=53289 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53289,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51853;
DELETE FROM `creature_text` WHERE `CreatureID`=53289 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53289,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51854;
DELETE FROM `creature_text` WHERE `CreatureID`=53290 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53290,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Arch Druid Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51841;
DELETE FROM `creature_text` WHERE `CreatureID`=53290 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53290,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Arch Druid Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51843;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51844;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51845;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51847;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51849;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51851;
DELETE FROM `creature_text` WHERE `CreatureID`=53292 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53292,5,0,IF(`Text`<>'',`Text`,`Text1`),16,0,100,0,0,0,0,`ID`,0,'Leyara' FROM `broadcast_text` WHERE `ID`=51856;
DELETE FROM `creature_text` WHERE `CreatureID`=53293 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53293,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51846;
DELETE FROM `creature_text` WHERE `CreatureID`=53293 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53293,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51848;
DELETE FROM `creature_text` WHERE `CreatureID`=53293 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53293,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51850;
DELETE FROM `creature_text` WHERE `CreatureID`=53293 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53293,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Fandral Staghelm' FROM `broadcast_text` WHERE `ID`=51852;
-- Rabine Saturna calls the vision when the quest is taken, and again when a player talks to her whose vision was lost.
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=11801;
DELETE FROM `smart_scripts` WHERE `entryorguid`=11801 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11801,0,0,0,19,0,100,0,29302,0,0,0,0,134,98752,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rabine Saturna - On Quest ''Unlocking the Secrets Within'' Taken - Invoker Cast ''Locket A: Summon Controller'''),
(11801,0,1,0,64,0,100,0,0,0,0,0,0,134,98752,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rabine Saturna - On Gossip Hello - Invoker Cast ''Locket A: Summon Controller''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=11801 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,11801,0,0,47,0,29302,8,0,0,0,0,'','Rabine Saturna - only for a player with the open quest'),
(22,2,11801,0,0,29,0,53296,60,0,1,0,0,'','Rabine Saturna - only when no vision plays');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53296;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53296 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53296,0,0,0,54,0,100,0,0,0,0,0,0,80,5329600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Locket A Event Controller - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5329600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5329600,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,19,11801,60,0,0,0,0,0,'Locket A Event Controller - Script - Rabine Saturna Says Line 0'),
(5329600,9,1,0,0,0,100,0,6000,6000,0,0,0,86,98741,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket A Event Controller - Script - Summoner Casts ''Locket A: Summon Valstann'''),
(5329600,9,2,0,0,0,100,0,0,0,0,0,0,86,98742,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket A Event Controller - Script - Summoner Casts ''Locket A: Summon Rajaxx'''),
(5329600,9,3,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,11801,60,0,0,0,0,0,'Locket A Event Controller - Script - Rabine Saturna Says Line 1'),
(5329600,9,4,0,0,0,100,0,8000,8000,0,0,0,1,2,0,0,0,0,0,19,11801,60,0,0,0,0,0,'Locket A Event Controller - Script - Rabine Saturna Says Line 2'),
(5329600,9,5,0,0,0,100,0,14000,14000,0,0,0,1,3,0,0,0,0,0,19,11801,60,0,0,0,0,0,'Locket A Event Controller - Script - Rabine Saturna Says Line 3'),
(5329600,9,6,0,0,0,100,0,5000,5000,0,0,0,33,53296,0,0,0,0,0,23,0,0,0,0,0,0,0,'Locket A Event Controller - Script - Quest Credit ''Unlocking the Secrets Within'''),
(5329600,9,7,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Locket A Event Controller - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53286;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53286 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53286,0,0,0,54,0,100,0,0,0,0,0,0,80,5328600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5328600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5328600,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Set Reactstate Passive'),
(5328600,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Set Unit Flags Not Attackable And Immune'),
(5328600,9,2,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.77,'Valstann Staghelm - Script - Face General Rajaxx'),
(5328600,9,3,0,0,0,100,0,0,0,0,0,0,17,333,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Set Emote State Ready'),
(5328600,9,4,0,0,0,100,0,3000,3000,0,0,0,5,36,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Play Emote Attack'),
(5328600,9,5,0,0,0,100,0,6000,6000,0,0,0,5,36,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Play Emote Attack'),
(5328600,9,6,0,0,0,100,0,5000,5000,0,0,0,5,33,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Play Emote Wound'),
(5328600,9,7,0,0,0,100,0,3500,3500,0,0,0,5,33,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Play Emote Wound'),
(5328600,9,8,0,0,0,100,0,1000,1000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Remove Emote State'),
(5328600,9,9,0,0,0,100,0,0,0,0,0,0,90,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Set Stand State Dead'),
(5328600,9,10,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Valstann Staghelm - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53288;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53288 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53288,0,0,0,54,0,100,0,0,0,0,0,0,80,5328800,2,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5328800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5328800,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Set Reactstate Passive'),
(5328800,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Set Unit Flags Not Attackable And Immune'),
(5328800,9,2,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.63,'General Rajaxx - Script - Face Valstann'),
(5328800,9,3,0,0,0,100,0,0,0,0,0,0,17,333,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Set Emote State Ready'),
(5328800,9,4,0,0,0,100,0,6000,6000,0,0,0,5,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Play Emote Attack'),
(5328800,9,5,0,0,0,100,0,7500,7500,0,0,0,5,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Play Emote Attack'),
(5328800,9,6,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Say Line 0'),
(5328800,9,7,0,0,0,100,0,1500,1500,0,0,0,5,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Play Emote Attack'),
(5328800,9,8,0,0,0,100,0,3000,3000,0,0,0,5,15,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Play Emote Roar'),
(5328800,9,9,0,0,0,100,0,6500,6500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'General Rajaxx - Script - Despawn');
-- The option of the grave never appeared.
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12836 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12836 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12836,0,0,0,47,0,29303,8,0,0,0,0,'','Night Elf Grave - only for a player with the open quest 29303');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI',`ScriptName`='' WHERE `entry`=208790;
DELETE FROM `smart_scripts` WHERE `entryorguid`=208790 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(208790,1,0,1,62,0,100,0,12836,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Night Elf Grave - On Gossip Option 0 Selected - Close Gossip'),
(208790,1,1,0,61,0,100,0,0,0,0,0,0,134,98759,2,0,0,0,0,7,0,0,0,0,0,0,0,'Night Elf Grave - On Gossip Option 0 Selected - Invoker Cast The Vision');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53301;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53301 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53301,0,0,0,54,0,100,0,0,0,0,0,0,80,5330100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Locket B Event Controller - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5330100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5330100,9,0,0,0,0,100,0,1000,1000,0,0,0,86,98744,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket B Event Controller - Script - Summoner Casts ''Locket B: Summon Leyara'''),
(5330100,9,1,0,0,0,100,0,0,0,0,0,0,86,98745,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket B Event Controller - Script - Summoner Casts ''Locket B: Summon Fandral'''),
(5330100,9,2,0,0,0,100,0,13000,13000,0,0,0,86,98746,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket B Event Controller - Script - Summoner Casts ''Locket B: Summon Istaria'''),
(5330100,9,3,0,0,0,100,0,22000,22000,0,0,0,33,53301,0,0,0,0,0,23,0,0,0,0,0,0,0,'Locket B Event Controller - Script - Quest Credit ''Tragedy and Family'''),
(5330100,9,4,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Locket B Event Controller - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53289;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53289 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53289,0,0,0,54,0,100,0,0,0,0,0,0,80,5328900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5328900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5328900,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Set Reactstate Passive'),
(5328900,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Set Unit Flags Not Attackable And Immune'),
(5328900,9,2,0,0,0,100,0,8000,8000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Say Line 0'),
(5328900,9,3,0,0,0,100,0,8000,8000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Say Line 1'),
(5328900,9,4,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,19,53291,15,0,0,0,0,0,'Leyara (Locket B) - Script - Look At Istaria'),
(5328900,9,5,0,0,0,100,0,5500,5500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Say Line 2'),
(5328900,9,6,0,0,0,100,0,6000,6000,0,0,0,66,0,0,0,0,0,0,19,53290,15,0,0,0,0,0,'Leyara (Locket B) - Script - Look At Fandral'),
(5328900,9,7,0,0,0,100,0,11500,11500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket B) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53290;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53290 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53290,0,0,0,54,0,100,0,0,0,0,0,0,80,5329000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5329000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5329000,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Set Reactstate Passive'),
(5329000,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Set Unit Flags Not Attackable And Immune'),
(5329000,9,2,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Say Line 0'),
(5329000,9,3,0,0,0,100,0,24500,24500,0,0,0,66,0,0,0,0,0,0,19,53289,15,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Look At Leyara'),
(5329000,9,4,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Say Line 1'),
(5329000,9,5,0,0,0,100,0,12000,12000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Fandral Staghelm - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53291;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53291 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53291,0,0,0,54,0,100,0,0,0,0,0,0,80,5329100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Istaria - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5329100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5329100,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Istaria - Script - Set Reactstate Passive'),
(5329100,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Istaria - Script - Set Unit Flags Not Attackable And Immune'),
(5329100,9,2,0,0,0,100,0,26000,26000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Istaria - Script - Despawn');
-- The small gravestone stood nowhere. It stands where the client data place the vision of the controller; Leyara kneels before it. It also gives the last two quests of the chain to a player who has dropped them, because nobody else offers them.
DELETE FROM `gameobject` WHERE `guid` IN (472630);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472630,208791,1,616,5015,1,169,5215.26,-1252.22,1371.67,3.93,0,0,0.92330,-0.38407,120,255,1); -- Small Gravestone, Leyara's Sorrow
DELETE FROM `gameobject_queststarter` WHERE `id`=208791 AND `quest` IN (29310,29311);
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES (208791,29310),(208791,29311);
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12837 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12837 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12837,0,0,0,47,0,29310,8,0,0,0,0,'','Small Gravestone - only for a player with the open quest 29310');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI',`ScriptName`='' WHERE `entry`=208791;
DELETE FROM `smart_scripts` WHERE `entryorguid`=208791 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(208791,1,0,1,62,0,100,0,12837,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Small Gravestone - On Gossip Option 0 Selected - Close Gossip'),
(208791,1,1,0,61,0,100,0,0,0,0,0,0,134,98760,2,0,0,0,0,7,0,0,0,0,0,0,0,'Small Gravestone - On Gossip Option 0 Selected - Invoker Cast The Vision');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53302;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53302 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53302,0,0,0,54,0,100,0,0,0,0,0,0,80,5330200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Locket C Event Controller - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5330200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5330200,9,0,0,0,0,100,0,1000,1000,0,0,0,86,98747,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket C Event Controller - Script - Summoner Casts ''Locket C: Summon Leyara'''),
(5330200,9,1,0,0,0,100,0,13000,13000,0,0,0,86,98748,2,23,0,0,0,1,0,0,0,0,0,0,0,'Locket C Event Controller - Script - Summoner Casts ''Locket C: Summon Fandral'''),
(5330200,9,2,0,0,0,100,0,42000,42000,0,0,0,33,53302,0,0,0,0,0,23,0,0,0,0,0,0,0,'Locket C Event Controller - Script - Quest Credit ''The Tipping Point'''),
(5330200,9,3,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Locket C Event Controller - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53292;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53292 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53292,0,0,0,54,0,100,0,0,0,0,0,0,80,5329200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5329200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5329200,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Set Reactstate Passive'),
(5329200,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Set Unit Flags Not Attackable And Immune'),
(5329200,9,2,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0.93,'Leyara (Locket C) - Script - Face The Gravestone'),
(5329200,9,3,0,0,0,100,0,500,500,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Set Stand State Kneel'),
(5329200,9,4,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 0'),
(5329200,9,5,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 1'),
(5329200,9,6,0,0,0,100,0,11000,11000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Remove Stand State Kneel'),
(5329200,9,7,0,0,0,100,0,500,500,0,0,0,66,0,0,0,0,0,0,19,53293,30,0,0,0,0,0,'Leyara (Locket C) - Script - Look At Fandral'),
(5329200,9,8,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 2'),
(5329200,9,9,0,0,0,100,0,8500,8500,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 3'),
(5329200,9,10,0,0,0,100,0,8500,8500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 4'),
(5329200,9,11,0,0,0,100,0,12500,12500,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Say Line 5'),
(5329200,9,12,0,0,0,100,0,2000,2000,0,0,0,69,1,0,0,0,0,0,8,0,0,0,5211.0,-1239.5,1375.2,1.6,'Leyara (Locket C) - Script - Move Away'),
(5329200,9,13,0,0,0,100,0,7000,7000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leyara (Locket C) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53293;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53293 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53293,0,0,0,54,0,100,0,0,0,0,0,0,80,5329300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5329300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5329300,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Set Reactstate Passive'),
(5329300,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Set Unit Flags Not Attackable And Immune'),
(5329300,9,2,0,0,0,100,0,0,0,0,0,0,11,98821,2,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Cast ''Locket C: Transform Fandral'''),
(5329300,9,3,0,0,0,100,0,500,500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,5212.4,-1249.5,1372.5,4.7,'Fandral Staghelm (Locket C) - Script - Move To Leyara'),
(5329300,9,4,0,0,0,100,0,2000,2000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Say Line 0'),
(5329300,9,5,0,0,0,100,0,5500,5500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Say Line 1'),
(5329300,9,6,0,0,0,100,0,7500,7500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Say Line 2'),
(5329300,9,7,0,0,0,100,0,9000,9000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Say Line 3'),
(5329300,9,8,0,0,0,100,0,9500,9500,0,0,0,69,2,0,0,0,0,0,8,0,0,0,5211.0,-1239.0,1375.2,1.6,'Fandral Staghelm (Locket C) - Script - Move Away'),
(5329300,9,9,0,0,0,100,0,7000,7000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Fandral Staghelm (Locket C) - Script - Despawn');

-- ################ Elemental Bonds: 29335, 29327, 29336, 29328, 29337, 29338, 29330, 29331 ################
-- After The Nordrassil Summit none of the persons of this story stood anywhere. Persons, texts, visions and the places of the visions are the original ones. SIMPLIFIED: the flight in the vortex and the journeys with Aggra are jumps, the progress bar is counted without being shown, the enemies count for everybody near and not for each player alone. Numbers per kill as on warcraft.wiki.gg (normal 5%, elite 15%), exact spots and times ESTIMATE.
-- The invisible helpers of the events: nobody sees or attacks them.
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=33555200 WHERE `entry` IN (53525,53655,53824,53926,54181);
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29336,29327) ON DUPLICATE KEY UPDATE `PrevQuestID`=29327;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29328,29336) ON DUPLICATE KEY UPDATE `PrevQuestID`=29336;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29329,29337) ON DUPLICATE KEY UPDATE `PrevQuestID`=29337;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29338,29329) ON DUPLICATE KEY UPDATE `PrevQuestID`=29329;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29330,29338) ON DUPLICATE KEY UPDATE `PrevQuestID`=29338;
-- --- Mount Hyjal: Aggra takes the player to Uldum
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12985 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12985 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12985,0,0,0,47,0,29335,10,0,0,0,0,'','Aggra - during quest ''Into Slashing Winds'''),
(15,12985,0,0,1,47,0,29327,10,0,0,0,0,'','Aggra - during quest ''Elemental Bonds: Doubt''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=54312;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54312 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54312,0,0,1,62,0,100,0,12985,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - On Gossip Option 0 Selected - Close Gossip'),
(54312,0,1,0,61,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,-11693.0,-514.0,122.6,3.0,'Aggra - On Gossip Option 0 Selected - Teleport To The Bluff Of The South Wind');
-- Thrall 54313 waits at the summit only until the ceremony is over (quest 29326), the freed Thrall 54168 stands there from the last quest on.
UPDATE `spell_area` SET `quest_end`=29326,`quest_end_status`=11 WHERE `spell`=101196 AND `area`=5038 AND `quest_start`=0;
-- --- Uldum: Cyclonas and the Cloudtop Terrace
DELETE FROM `creature` WHERE `guid` IN (473731,473732,473733);
DELETE FROM `creature_addon` WHERE `guid` IN (473731,473732,473733);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473731,53524,1,5034,5824,1,169,-11700,-512.8,120.9,0.0,120,0,0,NULL), -- Cyclonas, Bluff of the South Wind
(473732,53519,1,5034,5784,1,169,-11229,317,630.3,3.27,120,0,0,NULL), -- Aggra, Cloudtop Terrace
(473733,53525,1,5034,5784,1,169,-11258,313,630.3,0,120,0,0,33555200); -- Event controller, Cloudtop Terrace
DELETE FROM `creature_addon` WHERE `guid` IN (473731,473732);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473731,0,1,0,'49415'),(473732,0,1,0,'49415');
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=5824 AND `quest_start`=29335;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,5824,29335,29336,0,0,2,3,74,11);
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=5784 AND `quest_start`=29327;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,5784,29327,29336,0,0,2,3,74,11);
-- Thrall is spawned three times on the terrace. The two copies stay hidden (another kind of quest invisibility that nothing detects there).
DELETE FROM `creature_addon` WHERE `guid` IN (299272,313334);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (299272,0,1,0,'99324 49415 49414'),(313334,0,1,0,'99324 49415 49414');
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12883 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12883 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12883,0,0,0,47,0,29327,10,0,0,0,0,'','Cyclonas - during quest ''Elemental Bonds: Doubt'''),
(15,12883,0,0,1,8,0,29327,0,0,0,0,0,'','Cyclonas - back to Aggra'),
(15,12883,0,0,1,8,0,29336,0,0,1,0,0,'','Cyclonas - back to Aggra');
DELETE FROM `creature_text` WHERE `CreatureID`=53524 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53524,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Cyclonas' FROM `broadcast_text` WHERE `ID`=52099;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53524;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53524 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53524,0,0,1,62,0,100,0,12883,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cyclonas - On Gossip Option 0 Selected - Close Gossip'),
(53524,0,1,0,61,0,100,0,0,0,0,0,0,80,5352400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Cyclonas - On Gossip Option 0 Selected - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5352400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5352400,9,0,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cyclonas - Script - Set Orientation To Invoker'),
(5352400,9,1,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cyclonas - Script - Say Line 0'),
(5352400,9,2,0,0,0,100,0,6000,6000,0,0,0,62,1,0,0,0,0,0,7,0,0,0,-11232,322,630.5,3.4,'Cyclonas - Script - Teleport To The Cloudtop Terrace');
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52100;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52102;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52104;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52106;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52108;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,5,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52110;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,6,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52112;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52752;
DELETE FROM `creature_text` WHERE `CreatureID`=53519 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53519,8,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52531;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52101;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52103;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,2,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52105;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,3,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52107;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,4,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52109;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52111;
DELETE FROM `creature_text` WHERE `CreatureID`=53518 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53518,6,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52113;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12938 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12938 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12938,0,0,0,47,0,29336,10,0,0,0,0,'','Aggra - during quest ''Into Coaxing Tides'''),
(15,12938,0,0,1,47,0,29328,10,0,0,0,0,'','Aggra - back during quest ''Elemental Bonds: Desire''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53519;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53519 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53519,0,0,0,10,0,100,0,1,20,60000,60000,1,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Player In Sight - Say Line 0'),
(53519,0,1,0,20,0,100,0,29327,0,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Quest ''Elemental Bonds: Doubt'' Rewarded - Say Line 8'),
(53519,0,2,3,62,0,100,0,12938,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - On Gossip Option 0 Selected - Close Gossip'),
(53519,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,-5838,5394,-1213.5,5.2,'Aggra - On Gossip Option 0 Selected - Teleport To The Abyssal Breach');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53519 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,53519,0,0,47,0,29327,8,0,0,0,0,'','Aggra - only for a player with the open quest ''Elemental Bonds: Doubt''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53516;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53516 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53516,0,0,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53525,200,0,0,0,0,0,'Essence of Doubt - On Just Died - Set Data 1 1 On Event Controller');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53530;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53530 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53530,0,0,0,6,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,53525,200,0,0,0,0,0,'Shadow of Doubt - On Just Died - Set Data 1 3 On Event Controller');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53525;
-- The script of a later stage replaces a talk that still runs: with fast kills the last stage would be lost otherwise. The three controllers stay active from the first kill until five minutes without a kill are over: otherwise their scripts and the five minutes would stand still while no player is near them.
DELETE FROM `smart_scripts` WHERE `entryorguid`=53525 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53525,0,0,1,38,0,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Count'),
(53525,0,1,15,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Reset Minutes'),
(53525,0,2,3,38,0,100,0,1,3,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53525,0,3,4,61,0,100,0,0,0,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53525,0,4,5,61,0,100,0,0,0,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53525,0,5,15,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Reset Minutes'),
(53525,0,6,0,77,0,100,0,1,1,0,0,0,80,5352500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 1 Counted - Run Script'),
(53525,0,7,0,77,0,100,0,1,7,0,0,0,80,5352501,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 7 Counted - Run Script'),
(53525,0,8,0,77,0,100,0,1,13,0,0,0,80,5352502,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 13 Counted - Run Script'),
(53525,0,9,0,77,0,100,0,1,20,0,0,0,80,5352503,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 20 Counted - Run Script'),
(53525,0,10,11,77,0,100,0,1,20,0,0,0,33,53518,0,0,0,0,0,18,250,0,0,0,0,0,0,'Event Controller - 20 Counted - Quest Credit For Everybody Near'),
(53525,0,11,0,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 20 Counted - Reset Counter'),
(53525,0,12,0,60,0,100,0,60000,60000,60000,60000,0,63,9,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - Every Minute - Count Minutes Without A Kill'),
(53525,0,13,14,77,0,100,0,9,5,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Reset Minutes'),
(53525,0,14,16,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53525,0,15,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Set Active On'),
(53525,0,16,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Set Active Off');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5352500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5352500,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 0'),
(5352500,9,1,0,0,0,100,0,12000,12000,0,0,0,1,1,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 1'),
(5352500,9,2,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 1'),
(5352500,9,3,0,0,0,100,0,5000,5000,0,0,0,1,2,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 2');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5352501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5352501,9,0,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 2'),
(5352501,9,1,0,0,0,100,0,12000,12000,0,0,0,1,3,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 3'),
(5352501,9,2,0,0,0,100,0,6000,6000,0,0,0,1,3,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 3'),
(5352501,9,3,0,0,0,100,0,4000,4000,0,0,0,1,4,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 4');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5352502 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5352502,9,0,0,0,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 4'),
(5352502,9,1,0,0,0,100,0,12000,12000,0,0,0,1,5,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 5');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5352503 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5352503,9,0,0,0,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 5'),
(5352503,9,1,0,0,0,100,0,2000,2000,0,0,0,45,2,1,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Set Data 2 1 On Thrall'),
(5352503,9,2,0,0,0,100,0,6000,6000,0,0,0,1,6,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 6'),
(5352503,9,3,0,0,0,100,0,12000,12000,0,0,0,1,7,0,0,0,0,0,19,53519,60,0,0,0,0,0,'Event Controller (Uldum) - Script - Aggra Says Line 7'),
(5352503,9,4,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,10,267030,53518,0,0,0,0,0,'Event Controller (Uldum) - Script - Thrall Says Line 6');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53518;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53518 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53518,0,0,0,38,0,100,0,2,1,0,0,0,80,5351800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall - On Data Set 2 1 - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5351800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5351800,9,0,0,0,0,100,0,0,0,0,0,0,69,1,0,1,0,0,0,8,0,0,0,-11233.5,316.6,630.4,0.1,'Thrall - Script - Move To Aggra'),
(5351800,9,1,0,0,0,100,0,5500,5500,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall - Script - Set Stand State Kneel'),
(5351800,9,2,0,0,0,100,0,21000,21000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall - Script - Remove Stand State Kneel'),
(5351800,9,3,0,0,0,100,0,500,500,0,0,0,41,0,20,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall - Script - Despawn');
-- --- Vashj'ir: Hydrius, the visions over the Abyssal Breach and the rescue of Aggra. A player who comes near Aggra there without the Sea Legs of Vashj'ir gets them, to breathe under water.
DELETE FROM `creature` WHERE `guid` IN (473734,473735,473736);
DELETE FROM `creature_addon` WHERE `guid` IN (473734,473735,473736);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473734,53677,0,5145,5047,1,169,-5842,5390,-1214.3,0.2,120,0,0,NULL), -- Hydrius, lip of the Abyssal Breach
(473735,53652,0,5145,5047,1,169,-5835.4,5388.5,-1213.1,6.06,120,0,0,NULL), -- Aggra, lip of the Abyssal Breach
(473736,53655,0,5145,5047,1,169,-5702,5364,-1210,0,120,0,0,33555200); -- Event controller, Abyssal Breach
DELETE FROM `creature_addon` WHERE `guid` IN (473734,473735);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473734,0,1,0,'49414'),(473735,0,1,0,'49415');
-- Hydrius waits until the player has spoken to him. Aggra waits until the next quest is done; as long as the current pulls her away (aura 99697 of the player) she is not at her place.
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5047 AND `quest_start`=29336;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49416,5047,29336,29336,0,0,2,3,74,11);
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=5047 AND `quest_start`=29336;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,5047,29336,29337,-99697,0,2,3,74,11);
-- A player who leaves the breach before the rescue, or gives the quest up, loses the mark of the rescue and can start again. The mark is not saved when the player logs out: after a restart of the server nobody would be in the vortex, and the mark would stop a new rescue for up to 20 minutes. As long as Aggra is still in the vortex, she marks her player again.
DELETE FROM `spell_custom_attr` WHERE `entry`=99697;
INSERT INTO `spell_custom_attr` (`entry`,`attributes`) VALUES (99697,16777216);
DELETE FROM `spell_area` WHERE `spell`=99697 AND `area`=5047 AND `quest_start`=29328;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (99697,5047,29328,29328,0,0,2,2,10,11);
-- The place for his farewell was on the wrong continent.
UPDATE `spell_target_position` SET `MapID`=0 WHERE `ID`=100313 AND `EffectIndex`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52545;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52548;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52550;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,3,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52189;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,4,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52190;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52191;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,6,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52286;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,7,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52192;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,8,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52193;
DELETE FROM `creature_text` WHERE `CreatureID`=53652 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53652,9,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52287;
DELETE FROM `creature_text` WHERE `CreatureID`=53677 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53677,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hydrius' FROM `broadcast_text` WHERE `ID`=52546;
DELETE FROM `creature_text` WHERE `CreatureID`=53677 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53677,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hydrius' FROM `broadcast_text` WHERE `ID`=52547;
DELETE FROM `creature_text` WHERE `CreatureID`=53870 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53870,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hydrius' FROM `broadcast_text` WHERE `ID`=52549;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52194;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,1,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52196;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,2,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52289;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52198;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,4,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52288;
DELETE FROM `creature_text` WHERE `CreatureID`=53670 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53670,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52200;
DELETE FROM `creature_text` WHERE `CreatureID`=53678 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53678,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Hydrius' FROM `broadcast_text` WHERE `ID`=52197;
DELETE FROM `creature_text` WHERE `CreatureID`=53678 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53678,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Hydrius' FROM `broadcast_text` WHERE `ID`=52199;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12930 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12930 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12930,0,0,0,47,0,29337,10,0,0,0,0,'','Aggra - during quest ''Into Constant Earth''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53652;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53652 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53652,0,0,0,10,0,100,0,1,20,60000,60000,1,80,5365200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Player In Sight - Run Script'),
(53652,0,1,0,19,0,100,0,29328,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Quest ''Elemental Bonds: Desire'' Taken - Say Line 2'),
(53652,0,4,0,10,0,100,0,1,30,1000,1000,1,134,73701,2,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - Player In Sight - Invoker Cast ''Sea Legs'''),
(53652,0,2,3,62,0,100,0,12930,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - On Gossip Option 0 Selected - Close Gossip'),
(53652,0,3,0,61,0,100,0,0,0,0,0,0,62,646,0,0,0,0,0,7,0,0,0,2370,182,182.3,6.1,'Aggra - On Gossip Option 0 Selected - Teleport To Therazane''s Throne');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53652 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,53652,0,0,47,0,29336,10,0,0,0,0,'','Aggra - only during quest ''Into Coaxing Tides''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=53652 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,53652,0,0,47,0,29336,74,0,0,0,0,'','Aggra - only for a player of this story'),
(22,5,53652,0,0,1,0,73701,0,0,1,0,0,'','Aggra - only for a player without the Sea Legs');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365200,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 0'),
(5365200,9,1,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,53677,60,0,0,0,0,0,'Aggra - Script - Hydrius Says Line 0'),
(5365200,9,2,0,0,0,100,0,10000,10000,0,0,0,1,1,0,0,0,0,0,19,53677,60,0,0,0,0,0,'Aggra - Script - Hydrius Says Line 1'),
(5365200,9,3,0,0,0,100,0,11000,11000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 1');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53870;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53870 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53870,0,0,0,54,0,100,0,0,0,0,0,0,80,5387000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5387000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5387000,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - Script - Say Line 0'),
(5387000,9,1,0,0,0,100,0,9000,9000,0,0,0,69,1,0,1,0,0,0,8,0,0,0,-5900,5398.6,-1200.9,2.9,'Hydrius - Script - Swim Away'),
(5387000,9,2,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53646;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53646 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53646,0,0,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53655,300,0,0,0,0,0,'Tides of Longing - On Just Died - Set Data 1 1 On Event Controller');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53647;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53647 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53647,0,0,0,6,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,53655,300,0,0,0,0,0,'Vortex of Longing - On Just Died - Set Data 1 3 On Event Controller');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99661 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99661,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99665 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99665,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99682 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99682,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99675 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99675,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99676 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99676,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99677 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99677,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99678 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99678,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99679 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99679,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99680 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99680,0,0,47,0,29328,10,0,0,0,0,'','Vision over the Abyssal Breach - only during quest ''Elemental Bonds: Desire''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99701 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99701,0,0,47,0,29328,8,0,0,0,0,'','Aggra in the vortex - only for a player with the open quest ''Elemental Bonds: Desire'''),
(17,0,99701,0,0,1,0,99697,1,0,1,0,0,'','Aggra in the vortex - not twice');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=99697 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,99697,0,0,47,0,29328,8,0,0,0,0,'','Aggra in the vortex - only for a player with the open quest ''Elemental Bonds: Desire'''),
(17,0,99697,0,0,1,0,99697,1,0,1,0,0,'','Aggra in the vortex - not twice');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53655;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53655 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53655,0,0,1,38,0,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Count'),
(53655,0,1,15,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Reset Minutes'),
(53655,0,2,3,38,0,100,0,1,3,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53655,0,3,4,61,0,100,0,0,0,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53655,0,4,5,61,0,100,0,0,0,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Count'),
(53655,0,5,15,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Elite Enemy Is Dead - Reset Minutes'),
(53655,0,6,0,77,0,100,0,1,1,0,0,0,80,5365500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 1 Counted - Run Script'),
(53655,0,7,0,77,0,100,0,1,10,0,0,0,80,5365501,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 10 Counted - Run Script'),
(53655,0,8,0,77,0,100,0,1,13,0,0,0,80,5365502,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 13 Counted - Run Script'),
(53655,0,9,0,77,0,100,0,1,20,0,0,0,80,5365503,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 20 Counted - Run Script'),
(53655,0,10,11,77,0,100,0,1,20,0,0,0,33,53655,0,0,0,0,0,18,250,0,0,0,0,0,0,'Event Controller - 20 Counted - Quest Credit For Everybody Near'),
(53655,0,11,0,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 20 Counted - Reset Counter'),
(53655,0,12,0,60,0,100,0,60000,60000,60000,60000,0,63,9,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - Every Minute - Count Minutes Without A Kill'),
(53655,0,13,14,77,0,100,0,9,5,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Reset Minutes'),
(53655,0,14,16,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53655,0,15,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - An Enemy Is Dead - Set Active On'),
(53655,0,16,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Set Active Off');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365500,9,0,0,0,0,100,0,0,0,0,0,0,86,99661,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99661 (Vision A)'),
(5365500,9,1,0,0,0,100,0,0,0,0,0,0,86,99665,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99665 (Vision A)'),
(5365500,9,2,0,0,0,100,0,0,0,0,0,0,86,99682,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99682 (Vision A)'),
(5365500,9,3,0,0,0,100,0,2000,2000,0,0,0,1,3,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 3'),
(5365500,9,4,0,0,0,100,0,9000,9000,0,0,0,1,4,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 4');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365501,9,0,0,0,0,100,0,0,0,0,0,0,86,99675,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99675 (Vision B)'),
(5365501,9,1,0,0,0,100,0,0,0,0,0,0,86,99676,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99676 (Vision B)'),
(5365501,9,2,0,0,0,100,0,2000,2000,0,0,0,1,5,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 5'),
(5365501,9,3,0,0,0,100,0,9000,9000,0,0,0,1,6,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 6');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365502 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365502,9,0,0,0,0,100,0,0,0,0,0,0,86,99677,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99677 (Vision C)'),
(5365502,9,1,0,0,0,100,0,0,0,0,0,0,86,99678,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99678 (Vision C)'),
(5365502,9,2,0,0,0,100,0,0,0,0,0,0,86,99679,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99679 (Vision C)'),
(5365502,9,3,0,0,0,100,0,0,0,0,0,0,86,99680,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99680 (Vision C)'),
(5365502,9,4,0,0,0,100,0,2000,2000,0,0,0,1,7,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 7'),
(5365502,9,5,0,0,0,100,0,7000,7000,0,0,0,1,8,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 8'),
(5365502,9,6,0,0,0,100,0,11000,11000,0,0,0,1,9,0,0,0,0,0,19,53652,250,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Aggra Says Line 9');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365503 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365503,9,0,0,0,0,100,0,0,0,0,0,0,86,99701,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99701 (Vision D)'),
(5365503,9,1,0,0,0,100,0,0,0,0,0,0,86,99697,2,18,250,0,0,1,0,0,0,0,0,0,0,'Event Controller (Vashj''ir) - Script - Players Near Cast 99697 (Vision D)');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53657;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53657 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53657,0,0,0,54,0,100,0,0,0,0,0,0,80,5365700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5365700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5365700,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Reactstate Passive'),
(5365700,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5365700,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Swim'),
(5365700,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.57,'Thrall (Vision) - Script - Set Orientation'),
(5365700,9,4,0,0,0,100,0,22000,22000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53660;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53660 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53660,0,0,0,54,0,100,0,0,0,0,0,0,80,5366000,2,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366000,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn (Vision) - Script - Set Reactstate Passive'),
(5366000,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366000,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn (Vision) - Script - Set Swim'),
(5366000,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.71,'King Varian Wrynn (Vision) - Script - Set Orientation'),
(5366000,9,4,0,0,0,100,0,22000,22000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53669;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53669 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53669,0,0,0,54,0,100,0,0,0,0,0,0,80,5366900,2,0,0,0,0,1,0,0,0,0,0,0,0,'Doomhammer (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366900,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Doomhammer (Vision) - Script - Set Reactstate Passive'),
(5366900,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Doomhammer (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366900,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Doomhammer (Vision) - Script - Set Swim'),
(5366900,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.71,'Doomhammer (Vision) - Script - Set Orientation'),
(5366900,9,4,0,0,0,100,0,22000,22000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Doomhammer (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53663;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53663 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53663,0,0,0,54,0,100,0,0,0,0,0,0,80,5366300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366300,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Reactstate Passive'),
(5366300,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366300,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Swim'),
(5366300,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.57,'Thrall (Vision) - Script - Set Orientation'),
(5366300,9,4,0,0,0,100,0,13000,13000,0,0,0,69,1,0,1,0,40,0,8,0,0,0,-5670.0,5355.0,-1210.0,0.0,'Thrall (Vision) - Script - Move'),
(5366300,9,5,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53664;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53664 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53664,0,0,0,54,0,100,0,0,0,0,0,0,80,5366400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366400,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Reactstate Passive'),
(5366400,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366400,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Swim'),
(5366400,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.71,'Aggra (Vision) - Script - Set Orientation'),
(5366400,9,4,0,0,0,100,0,13000,13000,0,0,0,69,1,0,1,0,40,0,8,0,0,0,-5670.0,5372.0,-1210.0,0.0,'Aggra (Vision) - Script - Move'),
(5366400,9,5,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53667;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53667 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53667,0,0,0,54,0,100,0,0,0,0,0,0,80,5366700,2,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366700,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Reactstate Passive'),
(5366700,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366700,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Set Swim'),
(5366700,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.57,'Thrall (Vision) - Script - Set Orientation'),
(5366700,9,4,0,0,0,100,0,28000,28000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53668;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53668 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53668,0,0,0,54,0,100,0,0,0,0,0,0,80,5366800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366800,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Reactstate Passive'),
(5366800,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366800,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Set Swim'),
(5366800,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.71,'Aggra (Vision) - Script - Set Orientation'),
(5366800,9,4,0,0,0,100,0,28000,28000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53665;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53665 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53665,0,0,0,54,0,100,0,0,0,0,0,0,80,5366500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366500,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Reactstate Passive'),
(5366500,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366500,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Swim'),
(5366500,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,1.57,'Orc Child (Vision) - Script - Set Orientation'),
(5366500,9,4,0,0,0,100,0,500,500,0,0,0,69,1,0,1,0,40,0,8,0,0,0,-5694.0,5355.0,-1210.0,1.57,'Orc Child (Vision) - Script - Move'),
(5366500,9,5,0,0,0,100,0,27500,27500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53666;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53666 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53666,0,0,0,54,0,100,0,0,0,0,0,0,80,5366600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5366600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5366600,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Reactstate Passive'),
(5366600,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5366600,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Set Swim'),
(5366600,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,4.71,'Orc Child (Vision) - Script - Set Orientation'),
(5366600,9,4,0,0,0,100,0,500,500,0,0,0,69,1,0,1,0,40,0,8,0,0,0,-5694.0,5372.0,-1210.0,4.71,'Orc Child (Vision) - Script - Move'),
(5366600,9,5,0,0,0,100,0,27500,27500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orc Child (Vision) - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53676;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53676 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53676,0,0,0,54,0,100,0,0,0,0,0,0,80,5367600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall in the vortex (Vision) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5367600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5367600,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall in the vortex (Vision) - Script - Set Reactstate Passive'),
(5367600,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall in the vortex (Vision) - Script - Set Unit Flags Not Attackable And Immune'),
(5367600,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall in the vortex (Vision) - Script - Set Swim'),
(5367600,9,3,0,0,0,100,0,200,200,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,3.0,'Thrall in the vortex (Vision) - Script - Set Orientation'),
(5367600,9,4,0,0,0,100,0,120000,120000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Thrall in the vortex (Vision) - Script - Despawn');
-- Aggra is pulled into the vortex. A player who talks to her there frees her; she and Hydrius swim back to the lip and talk. She stays active, so that this also works for a player who made the last kill far away.
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=53670;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53670;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53670 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53670,0,0,1,54,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Just Summoned - Set Active'),
(53670,0,1,0,61,0,100,0,0,0,0,0,0,80,5367000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Just Summoned - Run Script'),
(53670,0,2,3,34,0,100,0,8,1,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Vortex Reached - Say Line 2'),
(53670,0,3,0,61,0,100,0,0,0,0,0,0,82,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Vortex Reached - Add Npc Flag Gossip'),
(53670,0,4,5,64,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Gossip Hello - Remove Npc Flag Gossip'),
(53670,0,5,6,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - On Gossip Hello - Close Gossip'),
(53670,0,6,7,61,0,100,0,0,0,0,0,0,33,53670,0,0,0,0,0,23,0,0,0,0,0,0,0,'Aggra - On Gossip Hello - Quest Credit ''Elemental Bonds: Desire'''),
(53670,0,7,8,61,0,100,0,0,0,0,0,0,86,99703,2,23,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Gossip Hello - Summoner Calls Hydrius'),
(53670,0,8,0,61,0,100,0,0,0,0,0,0,80,5367001,2,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Gossip Hello - Run Script'),
(53670,0,9,10,60,0,100,1,1190000,1190000,0,0,0,28,99697,0,0,0,0,0,23,0,0,0,0,0,0,0,'Aggra - After 20 Minutes - Remove Aura ''Summon Aggra'' From Summoner'),
(53670,0,10,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - After 20 Minutes - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5367000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5367000,9,0,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Set Reactstate Passive'),
(5367000,9,1,0,0,0,100,0,0,0,0,0,0,18,770,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Set Unit Flags Not Attackable And Immune'),
(5367000,9,2,0,0,0,100,0,0,0,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Set Swim'),
(5367000,9,3,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 0'),
(5367000,9,4,0,0,0,100,0,1500,1500,0,0,0,69,1,0,1,0,140,0,8,0,0,0,-5738.0,5371.0,-1234.0,0.0,'Aggra - Script - Drift Into The Vortex'),
(5367000,9,5,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5367001 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5367001,9,0,0,0,0,100,0,0,0,0,0,0,69,2,0,1,0,90,0,8,0,0,0,-5835.4,5388.5,-1213.0,6.06,'Aggra - Script - Swim Back'),
(5367001,9,1,0,0,0,100,0,20000,20000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 3'),
(5367001,9,2,0,0,0,100,0,10000,10000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 4'),
(5367001,9,3,0,0,0,100,0,9000,9000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Say Line 5'),
(5367001,9,4,0,0,0,100,0,4000,4000,0,0,0,28,99697,0,0,0,0,0,23,0,0,0,0,0,0,0,'Aggra - Script - Remove Aura ''Summon Aggra'' From Summoner'),
(5367001,9,5,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - Script - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53678;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53678 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53678,0,0,0,54,0,100,0,0,0,0,0,0,80,5367800,2,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5367800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5367800,9,0,0,0,0,100,0,0,0,0,0,0,69,1,0,1,0,80,0,8,0,0,0,-5842.0,5390.5,-1213.8,0.2,'Hydrius - Script - Swim To The Lip'),
(5367800,9,1,0,0,0,100,0,14000,14000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - Script - Say Line 0'),
(5367800,9,2,0,0,0,100,0,21500,21500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - Script - Say Line 1'),
(5367800,9,3,0,0,0,100,0,7500,7500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hydrius - Script - Despawn');
-- --- Deepholm: Therazane. Everybody who has not finished the story of Deepholm is hated by her people. The original let the hand-in work at every stage of Deepholm (correction of 28.06.2011) and gave the Blessing of the Stonemother (friendly with Therazane) to everybody who needed it for the next quest. SIMPLIFIED: the blessing comes when the player enters Deepholm with the quest, and holds in Deepholm until Into Unrelenting Flame (29338) is handed in: longer would do harm, because a friend of Therazane cannot fight the Irestone Rumblers of Core of Our Troubles (26313).
DELETE FROM `spell_area` WHERE `spell`=100152 AND `area`=5042 AND `quest_start`=29337;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (100152,5042,29337,29338,0,0,2,3,74,11);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=100152 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,100152,0,0,5,0,1171,15,0,0,0,0,'','Blessing of the Stonemother - only for a player who is not yet friendly with Therazane (hated to neutral)');
-- Therazane stands there three times, one for each stage of Deepholm. A player sees and hears only one of them.
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=20;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,20,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52423;
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=21;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,21,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52424;
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=22;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,22,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52425;
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=23;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,23,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52426;
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=24;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,24,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52428;
DELETE FROM `creature_text` WHERE `CreatureID`=42465 AND `GroupID`=25;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 42465,25,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Therazane' FROM `broadcast_text` WHERE `ID`=52429;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53824;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53824 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53824,0,0,0,54,0,100,0,0,0,0,0,0,80,5382400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Therazane) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5382400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5382400,9,0,0,0,0,100,0,1500,1500,0,0,0,1,20,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 20'),
(5382400,9,1,0,0,0,100,0,0,0,0,0,0,1,20,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 20'),
(5382400,9,2,0,0,0,100,0,0,0,0,0,0,1,20,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 20'),
(5382400,9,3,0,0,0,100,0,8000,8000,0,0,0,1,21,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 21'),
(5382400,9,4,0,0,0,100,0,0,0,0,0,0,1,21,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 21'),
(5382400,9,5,0,0,0,100,0,0,0,0,0,0,1,21,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 21'),
(5382400,9,6,0,0,0,100,0,9000,9000,0,0,0,1,22,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 22'),
(5382400,9,7,0,0,0,100,0,0,0,0,0,0,1,22,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 22'),
(5382400,9,8,0,0,0,100,0,0,0,0,0,0,1,22,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 22'),
(5382400,9,9,0,0,0,100,0,13000,13000,0,0,0,1,23,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 23'),
(5382400,9,10,0,0,0,100,0,0,0,0,0,0,1,23,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 23'),
(5382400,9,11,0,0,0,100,0,0,0,0,0,0,1,23,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 23'),
(5382400,9,12,0,0,0,100,0,9000,9000,0,0,0,1,24,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 24'),
(5382400,9,13,0,0,0,100,0,0,0,0,0,0,1,24,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 24'),
(5382400,9,14,0,0,0,100,0,0,0,0,0,0,1,24,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 24'),
(5382400,9,15,0,0,0,100,0,6000,6000,0,0,0,1,25,0,0,0,0,0,10,355569,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 25'),
(5382400,9,16,0,0,0,100,0,0,0,0,0,0,1,25,0,0,0,0,0,10,356402,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 25'),
(5382400,9,17,0,0,0,100,0,0,0,0,0,0,1,25,0,0,0,0,0,10,357295,42465,0,0,0,0,0,'Event Controller (Therazane) - Script - Therazane Says Line 25'),
(5382400,9,18,0,0,0,100,0,5000,5000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Therazane) - Script - Despawn');
-- --- Deepholm: Aggra 53738 takes the player to the Firelands
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53738;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53738 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53738,0,3,0,62,0,100,0,12940,0,0,0,0,62,861,0,0,0,0,0,7,0,0,0,1454,340,52.2,2.6,'Aggra - On Gossip Option 0 Selected - Teleport To The Firelands');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=53738 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,53738,0,0,47,0,29338,10,0,0,0,0,'','Aggra - only during quest ''Into Unrelenting Flame''');
-- --- Molten Front: Aggra, her four totems and Thrall on Ragnaros' Reach. The places of the totems are the ones of the map notes on warcraft.wiki.gg.
-- Aggra 54014 is seen until the player has spoken to her, Aggra 53925 and Thrall from then on until the last quest is done.
DELETE FROM `creature` WHERE `guid` IN (473737,473738,473739,473740,473741,473742,473743,473744,473745,473746,473747,473748,473749,473750,473751,473752,473753,473754,473755,473756,473757,473758,473759,473760,473761,473762,473763,473764,473765,473766,473767,473768);
DELETE FROM `creature_addon` WHERE `guid` IN (473737,473738,473739,473740,473741,473742,473743,473744,473745,473746,473747,473748,473749,473750,473751,473752,473753,473754,473755,473756,473757,473758,473759,473760,473761,473762,473763,473764,473765,473766,473767,473768);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473737,54014,861,5733,5749,1,169,1450.1,343.17,51.7,3.8,120,0,0,NULL), -- Aggra, arrival in the Firelands
(473738,53925,861,5733,5749,1,169,1497.3,321.9,61.7,1.03,120,0,0,NULL), -- Aggra, Ragnaros' Reach
(473739,53905,861,5733,5749,1,169,1508.3,340.4,62.05,4.2,120,0,0,NULL), -- Thrall, Ragnaros' Reach
(473740,53916,861,5733,5749,1,169,1519.5,415.9,67.5,4.7,120,0,0,NULL), -- Aggra's Air Totem
(473741,53917,861,5733,5749,1,169,1567.1,336.2,62.1,3.1,120,0,0,NULL), -- Aggra's Water Totem
(473742,53918,861,5733,5749,1,169,1497.3,251.7,66.6,1.57,120,0,0,NULL), -- Aggra's Earth Totem
(473743,53915,861,5733,5749,1,169,1500.5,332.6,65.6,0.8,120,0,0,NULL), -- Aggra's Fire Totem
(473744,53926,861,5733,5749,1,169,1505,345,62.1,0,120,0,0,33555200), -- Event controller, Ragnaros' Reach
(473745,53928,861,5733,5749,1,169,1504,416,63.019999999999996,0.0,60,0,0,NULL), -- Seed of Fury
(473746,53928,861,5733,5749,1,169,1507,403,62.959999999999994,1.3,60,0,0,NULL), -- Seed of Fury
(473747,53928,861,5733,5749,1,169,1519.5,398,63.54,2.6,60,0,0,NULL), -- Seed of Fury
(473748,53928,861,5733,5749,1,169,1512,426,64.23,3.9,60,0,0,NULL), -- Seed of Fury
(473749,53928,861,5733,5749,1,169,1500,405,62.989999999999995,5.2,60,0,0,NULL), -- Seed of Fury
(473750,53928,861,5733,5749,1,169,1515,388,63.099999999999994,0.22,60,0,0,NULL), -- Seed of Fury
(473751,53928,861,5733,5749,1,169,1559,344,61.75,1.52,60,0,0,NULL), -- Seed of Fury
(473752,53928,861,5733,5749,1,169,1554,349,61.69,2.82,60,0,0,NULL), -- Seed of Fury
(473753,53928,861,5733,5749,1,169,1549,336,62.089999999999996,4.12,60,0,0,NULL), -- Seed of Fury
(473754,53928,861,5733,5749,1,169,1554,323.5,62.51,5.42,60,0,0,NULL), -- Seed of Fury
(473755,53928,861,5733,5749,1,169,1565,326,61.89,0.44,60,0,0,NULL), -- Seed of Fury
(473756,53928,861,5733,5749,1,169,1545,345,61.86,1.74,60,0,0,NULL), -- Seed of Fury
(473757,53928,861,5733,5749,1,169,1505,260,63.47,3.04,60,0,0,NULL), -- Seed of Fury
(473758,53928,861,5733,5749,1,169,1509,265,63.36,4.34,60,0,0,NULL), -- Seed of Fury
(473759,53928,861,5733,5749,1,169,1497,270,63.15,5.64,60,0,0,NULL), -- Seed of Fury
(473760,53928,861,5733,5749,1,169,1486,265,62.07,0.66,60,0,0,NULL), -- Seed of Fury
(473761,53928,861,5733,5749,1,169,1489.5,260,63.169999999999995,1.96,60,0,0,NULL), -- Seed of Fury
(473762,53928,861,5733,5749,1,169,1500,277,62.57,3.26,60,0,0,NULL), -- Seed of Fury
(473763,53928,861,5733,5749,1,169,1518.5,332.6,62.05,4.56,60,0,0,NULL), -- Seed of Fury
(473764,53928,861,5733,5749,1,169,1500.5,350,61.72,5.86,60,0,0,NULL), -- Seed of Fury
(473765,53928,861,5733,5749,1,169,1488,345,63.07,0.88,60,0,0,NULL), -- Seed of Fury
(473766,53928,861,5733,5749,1,169,1490,335,63.07,2.18,60,0,0,NULL), -- Seed of Fury
(473767,53928,861,5733,5749,1,169,1513,320,62.0,3.48,60,0,0,NULL), -- Seed of Fury
(473768,53928,861,5733,5749,1,169,1487,310,60.23,4.78,60,0,0,NULL); -- Seed of Fury
DELETE FROM `creature_addon` WHERE `guid` IN (473737,473738,473739,473740,473741,473742,473743);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473737,0,1,0,'60921'),(473738,0,1,0,'49415'),(473739,0,1,0,'49415'),(473740,0,1,0,'49415'),(473741,0,1,0,'49415'),(473742,0,1,0,'49415'),(473743,0,1,0,'49415');
DELETE FROM `spell_area` WHERE `spell`=101196 AND `area`=5749 AND `quest_start`=29338;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (101196,5749,29338,29338,0,0,2,3,10,11);
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=5749 AND `quest_start`=29338;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,5749,29338,29331,0,0,2,3,64,11);
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,0,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52597;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,1,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52598;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,2,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52599;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,3,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52600;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,4,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52604;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52611;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,6,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52613;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,7,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52622;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,8,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52630;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,9,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52631;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52773;
DELETE FROM `creature_text` WHERE `CreatureID`=53925 AND `GroupID`=11;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53925,11,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52792;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,0,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52601;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,1,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52602;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,2,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52603;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,3,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52605;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,4,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52606;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,5,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52607;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,6,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52608;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=7;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,7,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52609;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,8,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52610;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=9;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,9,0,IF(`Text`<>'',`Text`,`Text1`),14,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52612;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,10,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52673;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=11;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,11,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52621;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=12;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,12,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52623;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=13;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,13,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52624;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=14;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,14,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52625;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=15;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,15,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52626;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=16;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,16,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52627;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=17;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,17,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52628;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=18;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,18,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52629;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=19;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,19,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52632;
DELETE FROM `creature_text` WHERE `CreatureID`=53905 AND `GroupID`=20;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53905,20,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52633;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=12950 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12950 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12950,0,0,0,8,0,29330,0,0,0,0,0,'','Aggra - after quest ''Elemental Bonds: Fury''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53925;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53925 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53925,0,0,0,19,0,100,0,29330,0,0,0,0,45,9,1,0,0,0,0,19,53926,60,0,0,0,0,0,'Aggra - On Quest ''Elemental Bonds: Fury'' Taken - Set Data 9 1 On Event Controller'),
(53925,0,1,2,62,0,100,0,12950,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aggra - On Gossip Option 0 Selected - Close Gossip'),
(53925,0,2,0,61,0,100,0,0,0,0,0,0,1,11,0,0,0,0,0,1,0,0,0,0,0,0,0,'Aggra - On Gossip Option 0 Selected - Say Line 11');
-- The Vow (29331) opens by itself when Fury is finished with the button of the quest log. A player who turned it down or gave it up gets it from Aggra: nobody else has it.
DELETE FROM `creature_queststarter` WHERE `id`=53925 AND `quest`=29331;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (53925,29331);
-- A Seed of Fury counts for the totem next to it, and only while this totem is the current one.
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53928;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53928 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53928,0,0,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,53926,200,0,0,0,0,0,'Seed of Fury - On Just Died - Set Data 1 1 On Event Controller'),
(53928,0,1,0,6,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,19,53926,200,0,0,0,0,0,'Seed of Fury - On Just Died - Set Data 1 2 On Event Controller'),
(53928,0,2,0,6,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,53926,200,0,0,0,0,0,'Seed of Fury - On Just Died - Set Data 1 3 On Event Controller'),
(53928,0,3,0,6,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,19,53926,200,0,0,0,0,0,'Seed of Fury - On Just Died - Set Data 1 4 On Event Controller');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53928 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,53928,0,0,29,1,53916,40,0,0,0,0,'','Seed of Fury - only beside this totem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=53928 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,53928,0,0,29,1,53917,40,0,0,0,0,'','Seed of Fury - only beside this totem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=53928 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,53928,0,0,29,1,53918,40,0,0,0,0,'','Seed of Fury - only beside this totem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=53928 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,53928,0,0,29,1,53915,40,0,0,0,0,'','Seed of Fury - only beside this totem');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53926;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53926 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53926,0,0,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - On Reset - Set Event Phase 1'),
(53926,0,1,0,38,1,100,0,9,1,20000,20000,0,80,5392600,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Quest Taken - Run Script'),
(53926,0,2,0,38,2,100,0,9,1,0,0,0,1,1,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Quest Taken Later - Aggra Says Line 1'),
(53926,0,3,0,38,4,100,0,9,1,0,0,0,1,2,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Quest Taken Later - Aggra Says Line 2'),
(53926,0,4,0,38,8,100,0,9,1,0,0,0,1,3,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Quest Taken Later - Aggra Says Line 3'),
(53926,0,5,6,38,1,100,0,1,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 1 - Count'),
(53926,0,6,28,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 1 - Reset Minutes'),
(53926,0,7,8,38,2,100,0,1,2,0,0,0,63,2,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 2 - Count'),
(53926,0,8,28,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 2 - Reset Minutes'),
(53926,0,9,10,38,4,100,0,1,3,0,0,0,63,3,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 3 - Count'),
(53926,0,10,28,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 3 - Reset Minutes'),
(53926,0,11,12,38,8,100,0,1,4,0,0,0,63,4,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 4 - Count'),
(53926,0,12,28,61,0,100,0,0,0,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead At Totem 4 - Reset Minutes'),
(53926,0,13,14,77,0,100,0,1,5,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 1 Active - Set Event Phase 2'),
(53926,0,14,0,61,0,100,0,0,0,0,0,0,80,5392601,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 1 Active - Run Script'),
(53926,0,15,16,77,0,100,0,2,5,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 2 Active - Set Event Phase 3'),
(53926,0,16,0,61,0,100,0,0,0,0,0,0,80,5392602,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 2 Active - Run Script'),
(53926,0,17,18,77,0,100,0,3,5,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 3 Active - Set Event Phase 4'),
(53926,0,18,0,61,0,100,0,0,0,0,0,0,80,5392603,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 3 Active - Run Script'),
(53926,0,19,20,77,0,100,0,4,5,0,0,0,22,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 4 Active - Set Event Phase 5'),
(53926,0,20,0,61,0,100,0,0,0,0,0,0,80,5392604,2,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Totem 4 Active - Run Script'),
(53926,0,21,0,60,0,100,0,60000,60000,60000,60000,0,63,9,1,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - Every Minute - Count Minutes Without A Kill'),
(53926,0,22,23,77,0,100,0,9,5,0,0,0,63,9,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Reset Minutes'),
(53926,0,23,24,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53926,0,24,25,61,0,100,0,0,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53926,0,25,26,61,0,100,0,0,0,0,0,0,63,3,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53926,0,26,27,61,0,100,0,0,0,0,0,0,63,4,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53926,0,27,29,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Start Anew'),
(53926,0,28,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Seed Dead - Set Active On'),
(53926,0,29,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller - 5 Minutes Without A Kill - Set Active Off');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5392600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5392600,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 0'),
(5392600,9,1,0,0,0,100,0,2000,2000,0,0,0,1,0,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 0'),
(5392600,9,2,0,0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 1'),
(5392600,9,3,0,0,0,100,0,7000,7000,0,0,0,1,2,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 2'),
(5392600,9,4,0,0,0,100,0,5000,5000,0,0,0,1,4,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 4');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5392601 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5392601,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 1'),
(5392601,9,1,0,0,0,100,0,2000,2000,0,0,0,1,3,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 3'),
(5392601,9,2,0,0,0,100,0,6000,6000,0,0,0,1,4,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 4'),
(5392601,9,3,0,0,0,100,0,7000,7000,0,0,0,1,5,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 5');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5392602 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5392602,9,0,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 2'),
(5392602,9,1,0,0,0,100,0,2000,2000,0,0,0,1,6,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 6'),
(5392602,9,2,0,0,0,100,0,8000,8000,0,0,0,1,7,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 7');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5392603 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5392603,9,0,0,0,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 3'),
(5392603,9,1,0,0,0,100,0,2000,2000,0,0,0,1,8,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 8'),
(5392603,9,2,0,0,0,100,0,5000,5000,0,0,0,1,9,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 9'),
(5392603,9,3,0,0,0,100,0,4000,4000,0,0,0,1,5,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 5'),
(5392603,9,4,0,0,0,100,0,7000,7000,0,0,0,1,6,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 6');
-- The credit comes at the end of the talk, as in the original. The portal to Mount Hyjal stands there for two minutes.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI',`ScriptName`='' WHERE `entry`=209038;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5392604 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5392604,9,0,0,0,0,100,0,1500,1500,0,0,0,1,10,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 10'),
(5392604,9,1,0,0,0,100,0,3500,3500,0,0,0,1,11,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 11'),
(5392604,9,2,0,0,0,100,0,4000,4000,0,0,0,1,7,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 7'),
(5392604,9,3,0,0,0,100,0,4500,4500,0,0,0,1,12,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 12'),
(5392604,9,4,0,0,0,100,0,7000,7000,0,0,0,1,13,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 13'),
(5392604,9,5,0,0,0,100,0,8000,8000,0,0,0,1,14,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 14'),
(5392604,9,6,0,0,0,100,0,4000,4000,0,0,0,1,15,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 15'),
(5392604,9,7,0,0,0,100,0,5000,5000,0,0,0,1,16,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 16'),
(5392604,9,8,0,0,0,100,0,9000,9000,0,0,0,1,17,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 17'),
(5392604,9,9,0,0,0,100,0,5000,5000,0,0,0,1,18,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 18'),
(5392604,9,10,0,0,0,100,0,5000,5000,0,0,0,1,8,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 8'),
(5392604,9,11,0,0,0,100,0,4000,4000,0,0,0,1,9,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 9'),
(5392604,9,12,0,0,0,100,0,5000,5000,0,0,0,1,10,0,0,0,0,0,19,53925,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Aggra Says Line 10'),
(5392604,9,13,0,0,0,100,0,4000,4000,0,0,0,1,19,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 19'),
(5392604,9,14,0,0,0,100,0,5000,5000,0,0,0,1,20,0,0,0,0,0,19,53905,60,0,0,0,0,0,'Event Controller (Firelands) - Script - Thrall Says Line 20'),
(5392604,9,15,0,0,0,100,0,3000,3000,0,0,0,50,209038,120,0,0,0,0,8,0,0,0,1500.5,327.5,61.8,1.0,'Event Controller (Firelands) - Script - Summon Portal To Hyjal'),
(5392604,9,16,0,0,0,100,0,0,0,0,0,0,33,53926,0,0,0,0,0,18,100,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Quest Credit ''Elemental Bonds: Fury'''),
(5392604,9,17,0,0,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Reset Counter'),
(5392604,9,18,0,0,0,100,0,0,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Reset Counter'),
(5392604,9,19,0,0,0,100,0,0,0,0,0,0,63,3,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Reset Counter'),
(5392604,9,20,0,0,0,100,0,0,0,0,0,0,63,4,0,1,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Reset Counter'),
(5392604,9,21,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (Firelands) - Script - Set Event Phase 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=209038 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(209038,1,0,0,64,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,5336,-3485,1569.9,6.2,'Portal to Hyjal - On Gossip Hello - Teleport To Nordrassil');
-- --- Mount Hyjal: Thrall and Aggra under Nordrassil, the vow after the last quest
DELETE FROM `creature` WHERE `guid` IN (473769);
DELETE FROM `creature_addon` WHERE `guid` IN (473769);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473769,54168,1,616,5038,1,169,5351,-3486,1569.8,3.11,120,0,0,NULL); -- Thrall, Nordrassil
DELETE FROM `creature_addon` WHERE `guid` IN (473769);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473769,0,1,0,'49415');
DELETE FROM `spell_area` WHERE `spell`=49417 AND `area`=5038 AND `quest_start`=29331;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (49417,5038,29331,0,0,0,2,3,74,11);
DELETE FROM `creature_text` WHERE `CreatureID`=54168 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54168,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52802;
DELETE FROM `creature_text` WHERE `CreatureID`=54168 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54168,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52804;
DELETE FROM `creature_text` WHERE `CreatureID`=54168 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54168,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52805;
DELETE FROM `creature_text` WHERE `CreatureID`=54168 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54168,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Thrall' FROM `broadcast_text` WHERE `ID`=52806;
DELETE FROM `creature_text` WHERE `CreatureID`=54312 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54312,0,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52803;
DELETE FROM `creature_text` WHERE `CreatureID`=54312 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 54312,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Aggra' FROM `broadcast_text` WHERE `ID`=52807;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=54181;
DELETE FROM `smart_scripts` WHERE `entryorguid`=54181 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54181,0,0,0,54,0,100,0,0,0,0,0,0,80,5418100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (The Vow) - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5418100 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5418100,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,19,54168,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Thrall Says Line 0'),
(5418100,9,1,0,0,0,100,0,8000,8000,0,0,0,1,0,0,0,0,0,0,19,54312,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Aggra Says Line 0'),
(5418100,9,2,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,19,54168,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Thrall Says Line 1'),
(5418100,9,3,0,0,0,100,0,8000,8000,0,0,0,1,2,0,0,0,0,0,19,54168,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Thrall Says Line 2'),
(5418100,9,4,0,0,0,100,0,8000,8000,0,0,0,1,3,0,0,0,0,0,19,54168,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Thrall Says Line 3'),
(5418100,9,5,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,19,54312,60,0,0,0,0,0,'Event Controller (The Vow) - Script - Aggra Says Line 1'),
(5418100,9,6,0,0,0,100,0,9000,9000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Event Controller (The Vow) - Script - Despawn');

-- ################ Molten Front: Ricket and her four daily quests (29263, 29278, 29295, 29297), 29281, 29282 ################
-- Ricket stood nowhere on the Molten Front, so Well Armed (29282) could not be handed in and her daily quests could not be taken. The original has three Rickets, one per day. SIMPLIFIED: one Ricket (53196) gives all four quests, and a pool offers one of them per day, as described on warcraft.wiki.gg (Firelands Invasion). The spot beside Damek is an ESTIMATE from the quest markers.
DELETE FROM `creature` WHERE `guid` IN (473770);
DELETE FROM `creature_addon` WHERE `guid` IN (473770);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473770,53196,861,5733,5738,1,169,985.5,372.5,38.1,2.4,120,0,0,NULL); -- Ricket, Malfurion's Breach
DELETE FROM `creature_addon` WHERE `guid` IN (473770);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473770,0,1,0,'80852');
DELETE FROM `spell_area` WHERE `spell`=98538 AND `area`=5738 AND `quest_start`=29282;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (98538,5738,29282,0,0,0,2,3,74,11);
DELETE FROM `creature_queststarter` WHERE `id`=53196 AND `quest` IN (29295,29297);
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (53196,29295),(53196,29297);
-- Order of the quests: Druids of the Talon (29181) and The Shadow Wardens (29214) -> Additional Armaments (29281) -> Well Armed (29282) -> the daily quests.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29282,29281) ON DUPLICATE KEY UPDATE `PrevQuestID`=29281;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29263,29282) ON DUPLICATE KEY UPDATE `PrevQuestID`=29282;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29278,29282) ON DUPLICATE KEY UPDATE `PrevQuestID`=29282;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29295,29282) ON DUPLICATE KEY UPDATE `PrevQuestID`=29282;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (29297,29282) ON DUPLICATE KEY UPDATE `PrevQuestID`=29282;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=29281 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,29281,0,0,8,0,29181,0,0,0,0,0,'','Additional Armaments - after quest ''Druids of the Talon'''),
(19,0,29281,0,0,8,0,29214,0,0,0,0,0,'','Additional Armaments - after quest ''The Shadow Wardens''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=20 AND `SourceGroup`=0 AND `SourceEntry`=29281 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(20,0,29281,0,0,8,0,29181,0,0,0,0,0,'','Additional Armaments - after quest ''Druids of the Talon'''),
(20,0,29281,0,0,8,0,29214,0,0,0,0,0,'','Additional Armaments - after quest ''The Shadow Wardens''');
DELETE FROM `quest_pool_template` WHERE `poolId`=645031;
INSERT INTO `quest_pool_template` (`poolId`,`numActive`,`description`) VALUES (645031,1,'Molten Front - Ricket - Daily Quests');
DELETE FROM `quest_pool_members` WHERE `questId` IN (29263,29278,29295,29297);
INSERT INTO `quest_pool_members` (`questId`,`poolId`,`poolIndex`,`description`) VALUES
(29263,645031,0,'Ricket - A Bitter Pill'),
(29278,645031,1,'Ricket - Living Obsidium'),
(29295,645031,2,'Ricket - The Bigger They Are'),
(29297,645031,3,'Ricket - Bye Bye Burdy');
-- --- 29297 Bye Bye Burdy: the Druids of the Flame that fly over Wildflame Point in fire crow form fall when the spear hits them
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=52661;
-- The rows 0 to 5 of this druid belong to the quests of the Shadow Wardens and to the Dried Acorn and stay as they are.
DELETE FROM `smart_scripts` WHERE `entryorguid`=52661 AND `source_type`=0 AND `id` IN (10,11,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52661,0,10,11,8,0,100,0,98628,0,10000,10000,0,33,53251,0,0,0,0,0,7,0,0,0,0,0,0,0,'Druid of the Flame - On Spellhit ''Burd Sticker'' - Quest Credit ''Bye Bye Burdy'''),
(52661,0,11,12,61,0,100,0,0,0,0,0,0,11,98629,2,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - On Spellhit ''Burd Sticker'' - Cast ''Feather Burst'''),
(52661,0,12,0,61,0,100,0,0,0,0,0,0,11,98633,2,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - On Spellhit ''Burd Sticker'' - Cast ''Burd Sticker Impact''');
-- --- 29295 The Bigger They Are: an Obsidium Punisher breaks into chips when it dies. The number of chips is an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=52107;
DELETE FROM `smart_scripts` WHERE `entryorguid`=52107 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52107,0,0,0,6,0,100,0,0,0,0,0,0,11,98594,2,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidium Punisher - On Just Died - Cast ''Execution'' (Living Obsidium Chip)'),
(52107,0,1,0,6,0,100,0,0,0,0,0,0,11,98594,2,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidium Punisher - On Just Died - Cast ''Execution'' (Living Obsidium Chip)'),
(52107,0,2,0,6,0,100,0,0,0,0,0,0,11,98594,2,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidium Punisher - On Just Died - Cast ''Execution'' (Living Obsidium Chip)');
-- --- 29278 Living Obsidium: a player charges a Magnetic Stone, for a while meteors fall beside it and leave Obsidium Meteorites. Number and times of the meteors and the spots of the stones are ESTIMATES (spots of the creatures of the Magma Springs).
DELETE FROM `creature` WHERE `guid` IN (473777,473778,473779,473780,473781,473782);
DELETE FROM `creature_addon` WHERE `guid` IN (473777,473778,473779,473780,473781,473782);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473777,53373,861,5733,0,1,169,1258,338,22.56,0.0,60,0,0,NULL), -- Magnetic Stone, Magma Springs
(473778,53373,861,5733,0,1,169,1280,379,22.34,0.7,60,0,0,NULL), -- Magnetic Stone, Magma Springs
(473779,53373,861,5733,0,1,169,1336,307,22.66,1.4,60,0,0,NULL), -- Magnetic Stone, Magma Springs
(473780,53373,861,5733,0,1,169,1378,379,22.46,2.0999999999999996,60,0,0,NULL), -- Magnetic Stone, Magma Springs
(473781,53373,861,5733,0,1,169,1296,420,22.6,2.8,60,0,0,NULL), -- Magnetic Stone, Magma Springs
(473782,53373,861,5733,0,1,169,1345,275,22.09,3.5,60,0,0,NULL); -- Magnetic Stone, Magma Springs
DELETE FROM `creature_addon` WHERE `guid` IN (473777,473778,473779,473780,473781,473782);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473777,0,1,0,'99037'),(473778,0,1,0,'99037'),(473779,0,1,0,'99037'),(473780,0,1,0,'99037'),(473781,0,1,0,'99037'),(473782,0,1,0,'99037');
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=53373;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=53373;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (53373,98919,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=53373 AND `SourceEntry`=98919 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,53373,98919,0,0,9,0,29278,0,0,0,0,0,'','Magnetic Stone - only during quest ''Living Obsidium''');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53373;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53373 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53373,0,0,1,8,0,100,0,98919,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - On Spellhit ''Magnetic Charge'' - Remove Npc Flag Spellclick'),
(53373,0,1,0,61,0,100,0,0,0,0,0,0,80,5337300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - On Spellhit ''Magnetic Charge'' - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5337300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5337300,9,0,0,0,0,100,0,0,0,0,0,0,11,98891,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Magnetic Rod'''),
(5337300,9,1,0,0,0,100,0,1000,1000,0,0,0,11,98897,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Meteor Shower'''),
(5337300,9,2,0,0,0,100,0,3000,3000,0,0,0,11,98897,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Meteor Shower'''),
(5337300,9,3,0,0,0,100,0,3000,3000,0,0,0,11,98897,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Meteor Shower'''),
(5337300,9,4,0,0,0,100,0,3000,3000,0,0,0,11,98897,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Meteor Shower'''),
(5337300,9,5,0,0,0,100,0,3000,3000,0,0,0,11,98897,2,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Cast ''Meteor Shower'''),
(5337300,9,6,0,0,0,100,0,5000,5000,0,0,0,28,98891,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Remove Aura ''Magnetic Rod'''),
(5337300,9,7,0,0,0,100,0,15000,15000,0,0,0,82,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Magnetic Stone - Script - Add Npc Flag Spellclick');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53193;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53193 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53193,0,0,1,54,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - On Just Summoned - Set Unit Flags Not Selectable'),
(53193,0,1,0,61,0,100,0,0,0,0,0,0,80,5319300,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5319300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5319300,9,0,0,0,0,100,0,0,0,0,0,0,11,98525,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor Warning'''),
(5319300,9,1,0,0,0,100,0,2000,2000,0,0,0,11,98499,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor'''),
(5319300,9,2,0,0,0,100,0,4000,4000,0,0,0,11,98500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor Impact'''),
(5319300,9,3,0,0,0,100,0,0,0,0,0,0,11,98534,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor Burn'''),
(5319300,9,4,0,0,0,100,0,200,200,0,0,0,11,98508,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor Explosion'''),
(5319300,9,5,0,0,0,100,0,0,0,0,0,0,11,98529,2,0,0,0,0,1,0,0,0,0,0,0,0,'Meteor Bunny - Script - Cast ''Meteor Explosion''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=5 AND `SourceEntry`=98500 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,5,98500,0,0,32,0,16,0,0,0,0,0,'','Meteor Impact - only players are hit');
-- --- 29263 A Bitter Pill: the bubbles in the lava pools of the Magma Springs call the Subterranean Magma Worm. When it bites, a bomb that lies in front of it kills it. Times and spots are ESTIMATES (spots of the pools), the bomb counts within 20 yards of the worm.
DELETE FROM `creature` WHERE `guid` IN (473771,473772,473773,473774,473775,473776);
DELETE FROM `creature_addon` WHERE `guid` IN (473771,473772,473773,473774,473775,473776);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
(473771,53131,861,5733,0,1,169,1310,352,21.38,0.0,60,0,0,NULL), -- Lava Bubbles, Magma Springs
(473772,53131,861,5733,0,1,169,1312,390,21.48,1.0,60,0,0,NULL), -- Lava Bubbles, Magma Springs
(473773,53131,861,5733,0,1,169,1322,322,21.87,2.0,60,0,0,NULL), -- Lava Bubbles, Magma Springs
(473774,53131,861,5733,0,1,169,1290,278,22.32,3.0,60,0,0,NULL), -- Lava Bubbles, Magma Springs
(473775,53131,861,5733,0,1,169,1362,297,20.42,4.0,60,0,0,NULL), -- Lava Bubbles, Magma Springs
(473776,53131,861,5733,0,1,169,1334,414,20.52,5.0,60,0,0,NULL); -- Lava Bubbles, Magma Springs
DELETE FROM `creature_addon` WHERE `guid` IN (473771,473772,473773,473774,473775,473776);
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`,`emote`,`auras`) VALUES (473771,0,1,0,'98296'),(473772,0,1,0,'98296'),(473773,0,1,0,'98296'),(473774,0,1,0,'98296'),(473775,0,1,0,'98296'),(473776,0,1,0,'98296');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=53131 AND `SourceEntry`=76387 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,53131,76387,0,0,9,0,29263,0,0,0,0,0,'','Lava Bubbles - only during quest ''A Bitter Pill''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=98294 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,98294,0,0,31,0,3,53131,0,0,0,0,'','Summon Subterranean Magma Worm - at the Lava Bubbles');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53131;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53131 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53131,0,0,1,73,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lava Bubbles - On Spellclick - Remove Npc Flag Spellclick'),
(53131,0,1,2,61,0,100,0,0,0,0,0,0,11,98294,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lava Bubbles - On Spellclick - Cast ''Summon Subterranean Magma Worm'''),
(53131,0,2,0,61,0,100,0,0,0,0,0,0,41,500,90,0,0,0,0,1,0,0,0,0,0,0,0,'Lava Bubbles - On Spellclick - Despawn');
DELETE FROM `creature_text` WHERE `CreatureID`=53112 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53112,0,0,IF(`Text`<>'',`Text`,`Text1`),41,0,100,0,0,0,0,`ID`,0,'Subterranean Magma Worm' FROM `broadcast_text` WHERE `ID`=51710;
DELETE FROM `creature_text` WHERE `CreatureID`=53112 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53112,1,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Subterranean Magma Worm' FROM `broadcast_text` WHERE `ID`=51711;
DELETE FROM `creature_text` WHERE `CreatureID`=53112 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53112,2,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Subterranean Magma Worm' FROM `broadcast_text` WHERE `ID`=51712;
DELETE FROM `creature_text` WHERE `CreatureID`=53112 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) SELECT 53112,3,0,IF(`Text`<>'',`Text`,`Text1`),12,0,100,0,0,0,0,`ID`,0,'Subterranean Magma Worm' FROM `broadcast_text` WHERE `ID`=51713;
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=53112;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53112 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(53112,0,0,0,54,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - On Just Summoned - Disable Combat Movement'),
(53112,0,1,0,0,1,100,0,6000,9000,12000,16000,0,11,99336,0,0,0,0,0,2,0,0,0,0,0,0,0,'Subterranean Magma Worm - In Combat - Cast ''Lava Spew'''),
(53112,0,2,0,0,1,100,0,12000,15000,22000,26000,0,80,5311200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - In Combat - Run Script (Bite)'),
(53112,0,3,4,38,0,100,0,2,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Bomb Eaten - Set Event Phase 2'),
(53112,0,4,0,61,0,100,0,0,0,0,0,0,67,2,700,700,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Bomb Eaten - Create Timed Event 2'),
(53112,0,7,0,59,0,100,0,2,0,0,0,0,80,5311201,2,1,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - On Timed Event 2 Triggered - Run Script (Countdown)'),
(53112,0,5,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - On Reset - Set Event Phase 1'),
(53112,0,6,0,7,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - On Evade - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5311200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5311200,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Say Line 0'),
(5311200,9,1,0,0,0,100,0,0,0,0,0,0,11,98268,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Cast ''Burning Hunger'''),
(5311200,9,2,0,0,0,100,0,6700,6700,0,0,0,45,1,1,0,0,0,0,20,208546,20,0,0,0,0,0,'Subterranean Magma Worm - Script - Set Data 1 1 On The Bitter Pill');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5311201 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5311201,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Say Line 1'),
(5311201,9,1,0,0,0,100,0,1000,1000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Say Line 2'),
(5311201,9,2,0,0,0,100,0,1000,1000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Say Line 3'),
(5311201,9,3,0,0,0,100,0,1000,1000,0,0,0,11,98278,2,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Cast ''Bomb Explosion Wave'''),
(5311201,9,4,0,0,0,100,0,1500,1500,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Subterranean Magma Worm - Script - Kill Self');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=208546;
-- The bite itself (98283) removes a bomb that lies right in front of the worm, so the bomb answers just before the bite lands.
DELETE FROM `smart_scripts` WHERE `entryorguid`=208546 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(208546,1,0,1,38,0,100,0,1,1,0,0,0,45,2,1,0,0,0,0,19,53112,25,0,0,0,0,0,'The Bitter Pill - On Data Set 1 1 - Set Data 2 1 On Subterranean Magma Worm'),
(208546,1,1,0,61,0,100,0,0,0,0,0,0,67,1,500,500,0,0,0,1,0,0,0,0,0,0,0,'The Bitter Pill - On Data Set 1 1 - Create Timed Event 1'),
(208546,1,2,0,59,0,100,0,1,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'The Bitter Pill - On Timed Event 1 Triggered - Despawn');
