-- Silverpine Forest: the Sepulcher and the Ruins of Gilneas (quests 27180 to 27438)
-- Scripts: src/server/scripts/EasternKingdoms/SilverpineForest/silverpine_forest_sepulcher.cpp

-- ---------------------------------------------------------------------------------------------------------------------------
-- Phases. 169 is the normal world, 274 the war in the Ruins of Gilneas. The story characters have a phase of their own for each
-- place, so that nobody is seen twice and nobody is missing after a quest was abandoned
-- ---------------------------------------------------------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId`=130 AND `PhaseId` IN (169,187,188,190,191);
DELETE FROM `phase_area` WHERE `AreaId`=4706 AND `PhaseId` IN (169,274,187,188,189,192,193);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(130,169,'Silverpine Forest - Default phase'),
(130,187,'Silverpine Forest - Lady Sylvanas Windrunner at the Sepulcher'),
(130,188,'Silverpine Forest - Admiral Hatchet and Warlord Torok at the Sepulcher'),
(130,190,'Silverpine Forest - Master Forteski at the Deep Elem Mine'),
(130,191,'Silverpine Forest - Reinforcements from Fenris in Lordamere Lake'),
(4706,169,'Ruins of Gilneas - Default phase'),
(4706,274,'Ruins of Gilneas - Phase 274'),
(4706,187,'Ruins of Gilneas - Deathstalker Commander Belmont in Emberstone Village'),
(4706,188,'Ruins of Gilneas - Gilneas Liberation Front on the road to Tempest''s Reach'),
(4706,189,'Ruins of Gilneas - Forsaken Forward Command before its fall'),
(4706,192,'Ruins of Gilneas - Deathstalker Commander Belmont at the corpse of Lord Godfrey'),
(4706,193,'Ruins of Gilneas - Corpse of Lord Godfrey');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=130 AND `SourceGroup` IN (187,188,190,191);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=4706 AND `SourceGroup` IN (274,187,188,189,192,193);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,187,130,0,0,47,0,27098,74,0,0,0,0,'','Silverpine Forest - phase 187: quest 27098 in progress/complete/rewarded'),
(26,187,130,0,0,47,0,27438,1,0,0,0,0,'','Silverpine Forest - phase 187: quest 27438 not taken'),
(26,188,130,0,0,47,0,27098,74,0,0,0,0,'','Silverpine Forest - phase 188: quest 27098 in progress/complete/rewarded'),
(26,190,130,0,0,47,0,27194,74,0,0,0,0,'','Silverpine Forest - phase 190: quest 27194 in progress/complete/rewarded'),
(26,190,130,0,0,47,0,27195,33,0,0,0,0,'','Silverpine Forest - phase 190: quest 27195 not taken or failed'),
(26,191,130,0,0,47,0,27232,8,0,0,0,0,'','Silverpine Forest - phase 191: quest 27232 in progress'),
(26,274,4706,0,0,47,0,27290,74,0,0,0,0,'','Ruins of Gilneas - phase 274: quest 27290 in progress/complete/rewarded'),
(26,274,4706,0,0,47,0,30093,10,0,1,0,0,'','Ruins of Gilneas - phase 274: quest 30093 (infiltration, legendary daggers) not active'),
(26,187,4706,0,0,47,0,27405,74,0,0,0,0,'','Ruins of Gilneas - phase 187: quest 27405 in progress/complete/rewarded'),
(26,187,4706,0,0,47,0,27406,1,0,0,0,0,'','Ruins of Gilneas - phase 187: quest 27406 not taken'),
(26,188,4706,0,0,47,0,27405,64,0,0,0,0,'','Ruins of Gilneas - phase 188: quest 27405 rewarded'),
(26,188,4706,0,0,47,0,27438,1,0,0,0,0,'','Ruins of Gilneas - phase 188: quest 27438 not taken'),
(26,188,4706,0,1,47,0,27423,8,0,0,0,0,'','Ruins of Gilneas - phase 188: quest 27423 in progress'),
(26,189,4706,0,0,47,0,27405,1,0,0,0,0,'','Ruins of Gilneas - phase 189: quest 27405 not taken'),
(26,192,4706,0,0,47,0,27406,66,0,0,0,0,'','Ruins of Gilneas - phase 192: quest 27406 complete/rewarded'),
(26,192,4706,0,0,47,0,27438,1,0,0,0,0,'','Ruins of Gilneas - phase 192: quest 27438 not taken'),
(26,193,4706,0,0,47,0,27406,74,0,0,0,0,'','Ruins of Gilneas - phase 193: quest 27406 in progress/complete/rewarded'),
(26,193,4706,0,0,47,0,27438,1,0,0,0,0,'','Ruins of Gilneas - phase 193: quest 27438 not taken');

-- ---------------------------------------------------------------------------------------------------------------------------
-- Quests: order of the story, missing givers and enders, spells which are cast when a quest is accepted
-- ---------------------------------------------------------------------------------------------------------------------------
UPDATE `quest_template_addon` SET `PrevQuestID`=27098 WHERE `ID` IN (27180,27226,27231);
UPDATE `quest_template_addon` SET `PrevQuestID`=27194 WHERE `ID`=27195;
UPDATE `quest_template_addon` SET `PrevQuestID`=27195, `SourceSpellID`=84695 WHERE `ID`=27290;
-- both quests are needed for 27349, the positive group allowed only one of them
UPDATE `quest_template_addon` SET `PrevQuestID`=27342, `ExclusiveGroup`=-27333 WHERE `ID` IN (27333,27345);
UPDATE `quest_template_addon` SET `PrevQuestID`=27360 WHERE `ID`=27364;
UPDATE `quest_template_addon` SET `PrevQuestID`=27405 WHERE `ID`=27423;
UPDATE `quest_template_addon` SET `PrevQuestID`=27406, `SourceSpellID`=85073 WHERE `ID`=27438;

DELETE FROM `creature_queststarter` WHERE (`id`=44365 AND `quest`=27181) OR (`id`=45315 AND `quest`=27345) OR (`id`=45474 AND `quest`=27423);
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES
(44365,27181),
(45315,27345),
(45474,27423);

DELETE FROM `creature_questender` WHERE `id`=45315 AND `quest`=27345;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES
(45315,27345);

-- Dreadwatch Outpost
DELETE FROM `areatrigger_involvedrelation` WHERE `id`=6246;
INSERT INTO `areatrigger_involvedrelation` (`id`,`quest`) VALUES
(6246,27349);

-- The transmission of Lorna Crowley (27423) starts on the road behind Emberstone Village
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6257,6258,6259);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES
(6257,'at_silverpine_gilneas_resistance'),
(6258,'at_silverpine_gilneas_resistance'),
(6259,'at_silverpine_gilneas_resistance');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_silverpine_collect_insignia','spell_silverpine_volatile_ale','spell_silverpine_gilneas_telescope','spell_silverpine_gilneas_companions');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84379,'spell_silverpine_collect_insignia'),
(84514,'spell_silverpine_volatile_ale'),
(84936,'spell_silverpine_gilneas_telescope'),
(84943,'spell_silverpine_gilneas_companions');

-- Belmont and Arthura accompany the player during 27406
DELETE FROM `spell_area` WHERE `spell`=84943 AND `area`=4706;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(84943,4706,27406,0,0,0,2,3,8,0);

-- ---------------------------------------------------------------------------------------------------------------------------
-- Clickable creatures and vehicles
-- ---------------------------------------------------------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry` IN (45197,45263);
-- spell 84379 (pickpocket effect) refuses targets without such a loot table, the script of the spell hands out the insignia
UPDATE `creature_template` SET `pickpocketloot`=45197 WHERE `entry`=45197;
DELETE FROM `pickpocketing_loot_template` WHERE `Entry`=45197 AND `Item`=60862;
INSERT INTO `pickpocketing_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(45197,60862,0,100,1,1,0,1,1,'Veteran Forsaken Trooper - Forsaken Insignia');
-- estimate: cannonball of the Emberstone Cannon, same blast radius as the target marker of the vehicle
UPDATE `creature_template` SET `spell1`=72013, `unit_flags`=256, `ScriptName`='npc_silverpine_horde_cannon' WHERE `entry`=45263;
-- estimate: vehicles of the client data with the seats of a val'kyr, 1119 has a second seat for the corpse
UPDATE `creature_template` SET `VehicleId`=1100, `ScriptName`='npc_silverpine_arthura_to_gilneas' WHERE `entry`=45318;
UPDATE `creature_template` SET `VehicleId`=1119, `ScriptName`='npc_silverpine_arthura_great_escape' WHERE `entry`=45555;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_master_forteski' WHERE `entry`=45228;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_hillsbrad_worgen_swimmer' WHERE `entry`=45270;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_gilneas_companion' WHERE `entry` IN (45473,45474);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45389,45481,45483);

DELETE FROM `vehicle_template_accessory` WHERE `entry`=45555;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(45555,45556,1,1,'Arthura - Lord Godfrey',8,0);

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (45197,45263,44369,45555);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(45197,84379,1,0),
(45263,46598,1,0),
(44369,85036,3,0),
(45555,46598,1,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (45197,45263,44369);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,45197,84379,0,0,47,0,27180,8,0,0,0,0,'','Veteran Forsaken Trooper - spellclick if quest 27180 is in progress'),
(18,45263,46598,0,0,47,0,27232,8,0,0,0,0,'','Horde Cannon - spellclick if quest 27232 is in progress'),
(18,44369,85036,0,0,47,0,27406,8,0,0,0,0,'','Lord Godfrey - spellclick if quest 27406 is in progress');

-- ---------------------------------------------------------------------------------------------------------------------------
-- Creatures
-- ---------------------------------------------------------------------------------------------------------------------------
-- Belmont, his deathstalkers, Onslaught and Arthura leave when the Forward Command falls (27405)
UPDATE `creature` SET `PhaseId`=189 WHERE `guid` IN (341238,341239,341242,341248,341259,341274);

DELETE FROM `creature` WHERE `guid` BETWEEN 401700 AND 402199;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`npcflag`) VALUES
(401700,44365,0,130,228,1,187,1,501,1565,128.32,0.3,120,0,0,NULL), -- Lady Sylvanas Windrunner (P, orientation estimate)
(401701,44916,0,130,228,1,188,1,497,1503,128.07,1.9,120,0,0,NULL), -- Admiral Hatchet (P, orientation estimate)
(401702,44917,0,130,228,1,188,0,493,1528,130.35,1.5,120,0,0,NULL), -- Warlord Torok (P, orientation estimate)
(401703,45228,0,130,213,1,190,1,369,1103,106.28,4.9,120,0,0,NULL), -- Master Forteski (P, orientation estimate)
(401704,45312,0,4706,5441,1,187,1,-1165,1144,24.29,3.6,120,0,0,NULL), -- Deathstalker Commander Belmont in Emberstone Village (P, orientation estimate)
(401705,45389,0,4706,5444,1,274,0,-1249,1375,27.76,4.4,120,0,0,NULL), -- Captain Rutsak (P, orientation estimate)
(401706,45405,0,4706,5435,1,274,1,-1527,1589,26.55,0.9,60,0,0,NULL), -- Master Sergeant Pietro Zaren (P, orientation estimate)
(401707,44369,0,4706,5436,1,193,0,-2121,932,1.16,0.4,120,0,0,16777216), -- Lord Godfrey, corpse (P, orientation estimate)
(401708,45474,0,4706,5436,1,192,1,-2125,928,0.82,0.8,120,0,0,NULL), -- Deathstalker Commander Belmont at the corpse (P, orientation estimate)
(401709,45473,0,4706,5436,1,192,0,-2130,934,1.2,0.1,120,0,0,NULL), -- Arthura at the corpse (estimate)
(401710,44640,0,130,228,1,187,0,504,1569,128.36,3.6,120,0,0,NULL), -- High Warlord Cromush beside Sylvanas (estimate)
(401720,45270,0,130,1338,1,191,0,656,770,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401721,45270,0,130,1338,1,191,0,668,790,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401722,45270,0,130,1338,1,191,0,680,772,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401723,45270,0,130,1338,1,191,0,692,796,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401724,45270,0,130,1338,1,191,0,700,775,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401725,45270,0,130,1338,1,191,0,708,800,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401726,45270,0,130,1338,1,191,0,720,785,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401727,45270,0,130,1338,1,191,0,730,805,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401728,45270,0,130,1338,1,191,0,738,790,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401729,45270,0,130,1338,1,191,0,748,812,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401730,45270,0,130,1338,1,191,0,758,828,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401731,45270,0,130,1338,1,191,0,766,845,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401732,45270,0,130,1338,1,191,0,772,866,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401733,45270,0,130,1338,1,191,0,764,882,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401734,45270,0,130,1338,1,191,0,752,858,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401735,45270,0,130,1338,1,191,0,740,836,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401736,45270,0,130,1338,1,191,0,728,828,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401737,45270,0,130,1338,1,191,0,716,824,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401738,45270,0,130,1338,1,191,0,704,820,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401739,45270,0,130,1338,1,191,0,694,826,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401740,45270,0,130,1338,1,191,0,682,812,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401741,45270,0,130,1338,1,191,0,672,816,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401742,45270,0,130,1338,1,191,0,662,808,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401743,45270,0,130,1338,1,191,0,650,796,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401744,45270,0,130,1338,1,191,0,642,812,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401745,45270,0,130,1338,1,191,0,646,830,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401746,45270,0,130,1338,1,191,0,656,838,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401747,45270,0,130,1338,1,191,0,668,840,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401748,45270,0,130,1338,1,191,0,680,842,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401749,45270,0,130,1338,1,191,0,692,850,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401750,45270,0,130,1338,1,191,0,652,858,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401751,45270,0,130,1338,1,191,0,664,862,32.9,1.6,5,0,0,NULL), -- Hillsbrad Worgen in the lake (area of the map marker, estimate)
(401760,45403,0,4706,4706,1,274,1,-1228,2037,9.69,2.2,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401761,45403,0,4706,4706,1,274,1,-1236,2031,9.46,3.2,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401762,45403,0,4706,4706,1,274,1,-1225,2030,7.79,2.4,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401763,45403,0,4706,4706,1,274,1,-1240,2040,11.22,5.1,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401764,45403,0,4706,4706,1,274,1,-1232,2044,9.43,0.1,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401765,45403,0,4706,4706,1,274,1,-1324,2104,5.65,2.8,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401766,45403,0,4706,4706,1,274,1,-1316,2118,5.64,2.7,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401767,45403,0,4706,4706,1,274,1,-1327,2124,5.65,0.9,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401768,45403,0,4706,4706,1,274,1,-1332,2110,5.65,3.4,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401769,45403,0,4706,4706,1,274,1,-1318,2108,5.63,4.9,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401770,45403,0,4706,4706,1,274,1,-1310,2114,5.65,0.2,60,0,0,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401771,45403,0,4706,5435,1,274,1,-1438,1505,20.63,0.5,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401772,45403,0,4706,5435,1,274,1,-1420,1510,20.92,4.3,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401773,45403,0,4706,5435,1,274,1,-1391,1508,20.78,0.6,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401774,45403,0,4706,5435,1,274,1,-1405,1520,20.49,3.2,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401775,45403,0,4706,5435,1,274,1,-1415,1560,20.50,3.0,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401776,45403,0,4706,5435,1,274,1,-1425,1600,20.51,4.2,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401777,45403,0,4706,5435,1,274,1,-1425,1640,20.77,5.0,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401778,45403,0,4706,5435,1,274,1,-1440,1656,20.51,0.3,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401779,45403,0,4706,5435,1,274,1,-1455,1680,23.99,3.4,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401780,45403,0,4706,5435,1,274,1,-1465,1692,20.77,1.6,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401781,45403,0,4706,5435,1,274,1,-1480,1700,20.77,0.2,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401782,45403,0,4706,5435,1,274,1,-1475,1650,20.51,4.1,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401783,45403,0,4706,5435,1,274,1,-1490,1640,20.39,0.5,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401784,45403,0,4706,5435,1,274,1,-1500,1625,20.51,1.8,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401785,45403,0,4706,5435,1,274,1,-1510,1605,20.51,1.4,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401786,45403,0,4706,5435,1,274,1,-1540,1612,20.51,5.5,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401787,45403,0,4706,5435,1,274,1,-1555,1640,20.50,4.6,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401788,45403,0,4706,5435,1,274,1,-1569,1616,20.64,1.9,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401789,45403,0,4706,5435,1,274,1,-1577,1649,20.52,2.6,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401790,45403,0,4706,5435,1,274,1,-1592,1700,20.97,1.8,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401791,45403,0,4706,5435,1,274,1,-1592,1726,20.77,6.1,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401792,45403,0,4706,5435,1,274,1,-1560,1700,20.50,2.9,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401793,45403,0,4706,5435,1,274,1,-1530,1680,21.04,4.2,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401794,45403,0,4706,5435,1,274,1,-1500,1720,20.76,5.1,60,3,1,NULL), -- 7th Legion Submariner (areas of the map markers, estimate)
(401800,45481,0,4706,4706,1,188,1,-1252,1105,37.34,5.9,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401801,45483,0,4706,4706,1,188,0,-1262,1112,36.93,5.9,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401802,45481,0,4706,4706,1,188,1,-1276,1100,38.57,6.0,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401803,45499,0,4706,4706,1,188,0,-1284,1090,38.61,5.9,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401804,45481,0,4706,4706,1,188,1,-1323,1096,34.05,5.8,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401805,45483,0,4706,4706,1,188,0,-1330,1104,36.02,5.8,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401806,45481,0,4706,4706,1,188,1,-1371,1097,31.71,5.9,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401807,45499,0,4706,4706,1,188,0,-1378,1088,30.74,6.0,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401808,45481,0,4706,4706,1,188,1,-1437,1078,29.23,6.0,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401809,45483,0,4706,4706,1,188,0,-1446,1068,29.67,6.0,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401810,45481,0,4706,4706,1,188,1,-1481,1058,25.88,6.1,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401811,45499,0,4706,4706,1,188,0,-1488,1066,26.93,6.0,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401812,45481,0,4706,4706,1,188,1,-1524,1051,23.76,5.8,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401813,45483,0,4706,4706,1,188,0,-1530,1042,23.51,6.0,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401814,45481,0,4706,4706,1,188,1,-1572,1054,22.86,5.8,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401815,45499,0,4706,4706,1,188,0,-1580,1063,23.58,6.0,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401816,45481,0,4706,4706,1,188,1,-1620,1054,21.04,5.7,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401817,45483,0,4706,4706,1,188,0,-1626,1046,24.65,6.0,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401818,45481,0,4706,4706,1,188,1,-1660,1036,44.94,5.9,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401819,45499,0,4706,4706,1,188,0,-1677,1020,58.22,6.2,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401820,45481,0,4706,4706,1,188,1,-1690,1010,62.38,5.7,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401821,45483,0,4706,4706,1,188,0,-1720,997,65.64,6.0,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401822,45481,0,4706,4706,1,188,1,-1748,983,70.07,5.9,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401823,45499,0,4706,4706,1,188,0,-1757,975,73.20,6.0,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401824,45481,0,4706,4706,1,188,1,-1794,937,84.50,5.9,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401825,45483,0,4706,4706,1,188,0,-1802,944,74.70,5.6,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401826,45481,0,4706,4706,1,188,1,-1848,947,76.00,6.2,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401827,45499,0,4706,4706,1,188,0,-1856,956,75.61,5.6,60,4,1,NULL), -- Gilnean Warhound on the road to Tempest's Reach (estimate)
(401828,45481,0,4706,5436,1,188,1,-1919,946,75.73,6.1,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401829,45483,0,4706,5436,1,188,0,-1926,938,76.22,6.0,60,4,1,NULL), -- Worgen Battlemage on the road to Tempest's Reach (estimate)
(401830,45481,0,4706,5436,1,188,1,-1983,945,61.76,6.1,60,4,1,NULL), -- Bloodfang Scout on the road to Tempest's Reach (estimate)
(401831,45499,0,4706,5436,1,188,0,-1976,936,60.39,5.7,60,4,1,NULL); -- Gilnean Warhound on the road to Tempest's Reach (estimate)

-- The phases decide who is seen, the quest invisibility of the templates (auras 84240, 84684, 84710) is not used for these spawns
DELETE FROM `creature_addon` WHERE `guid` IN (341238,341274) OR `guid` BETWEEN 401700 AND 402199;
INSERT INTO `creature_addon` (`guid`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(341238,1,0,''),
(341274,1,3,''),
(401701,0,0,'83847'),
(401702,1,0,''),
(401704,1,0,''),
(401707,1,0,'29266');

-- ---------------------------------------------------------------------------------------------------------------------------
-- Texts
-- ---------------------------------------------------------------------------------------------------------------------------
DELETE FROM `creature_text` WHERE `CreatureID` IN (45196,45228,45236,45473,45481,45483,45555,45557) OR (`CreatureID`=45474 AND `GroupID` IN (20,21));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(45196,0,0,'AAAAAAAAAALLLLLLLLLLEEEEEEEEE!!! ARRRRRRRRGGGHHHH!',12,0,0,0,0,0,0,45437,0,'Orc Sea Dog - roused'),
(45196,0,1,'Crush and clobber! Bobber slobber!',12,0,0,0,0,0,0,45438,0,'Orc Sea Dog - roused'),
(45196,0,2,'HELL OF A KICK TO THAT ALE!',12,0,0,0,0,0,0,45439,0,'Orc Sea Dog - roused'),
(45196,0,3,'My power has returned!',12,0,0,0,0,0,0,45440,0,'Orc Sea Dog - roused'),
(45196,0,4,'ORC NEEDS PEANUTS!',12,0,0,0,0,0,0,45441,0,'Orc Sea Dog - roused'),
(45196,0,5,'I may or may not have pissed myself.',12,0,0,0,0,0,0,45442,0,'Orc Sea Dog - roused'),
(45228,0,0,'Ready then? Let''s get a move on! Try and keep up, $n.',12,0,100,0,0,0,0,45386,0,'Master Forteski - start'),
(45228,1,0,'Onward, brothers and sisters!',14,0,100,0,0,0,0,45387,0,'Master Forteski - start'),
(45228,2,0,'What''s this then?',12,0,100,0,0,0,0,45388,0,'Master Forteski - end of the mine'),
(45228,3,0,'BOMB! IT''S A TRAP! RUN!',14,0,100,0,0,0,0,45391,0,'Master Forteski - bomb'),
(45228,4,0,'Remember this day as the day that Forteski saved your hide. Now run! Get back to Sylvanas!',14,0,100,0,0,0,0,45394,0,'Master Forteski - last words'),
(45236,0,0,'Your doom!',14,0,100,0,0,0,0,45389,0,'Packleader Ivar Bloodfang - trap'),
(45473,0,0,'We mustn''t fail the Banshee Queen.',12,0,0,0,0,0,0,45645,0,'Arthura - on the way'),
(45473,0,1,'Mine is not to question why.',12,0,0,0,0,0,0,45646,0,'Arthura - on the way'),
(45473,0,2,'Death to all that would oppose the Forsaken!',12,0,0,0,0,0,0,45647,0,'Arthura - on the way'),
(45473,0,3,'This Godfrey must be quite an extraordinary individual. The mistress has sacrificed much for his return.',12,0,0,0,0,0,0,45648,0,'Arthura - on the way'),
(45473,0,4,'Mortals... They never cease to amaze me.',12,0,0,0,0,0,0,45649,0,'Arthura - on the way'),
(45473,0,5,'These pathetic pups cannot hope to withstand the might of the Forsaken.',12,0,0,0,0,0,0,45650,0,'Arthura - on the way'),
(45473,0,6,'The Banshee Queen sees all.',12,0,0,0,0,0,0,45651,0,'Arthura - on the way'),
(45473,0,7,'There were two others that were already recovered. Godfrey is the final piece.',12,0,0,0,0,0,0,45652,0,'Arthura - on the way'),
(45474,20,0,'Godfrey spent his life defending Gilneas. When the worgen curse spread across Gilneas he turned his attention towards thwarting the worgen assault.',12,0,0,0,0,0,0,45653,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,1,'I am told that Godfrey snapped when he learned of his king''s affliction. Could you imagine the sense of betrayal he must have felt? His own king one of the very beasts that he spent his existence killing?',12,0,0,0,0,0,0,45654,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,2,'Godfrey will be our ace in the hole. With his knowledge of Gilneas and of the worgen, we cannot fail.',12,0,0,0,0,0,0,45655,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,3,'My men recovered the corpses of two of Godfrey''s lieutenants: Baron Ashbury and Lord Walden.',12,0,0,0,0,0,0,45656,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,4,'With Godfrey on our side, we will crush this uprising!',12,0,0,0,0,0,0,45657,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,5,'The Alliance will never recover from the blow that we are about to deal them!',12,0,0,0,0,0,0,45658,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,6,'I am more alive now than I ever was as a human. THIS is life, $n. This is living!',12,0,0,0,0,0,0,45659,0,'Deathstalker Commander Belmont - on the way'),
(45474,20,7,'Let them come! All will fall before the Dark Lady''s war machine!',12,0,0,0,0,0,0,45660,0,'Deathstalker Commander Belmont - on the way'),
(45474,21,0,'%s coats his weapons in wolfsbane oil.',16,0,100,0,0,0,0,45661,0,'Deathstalker Commander Belmont - wolfsbane oil'),
(45481,0,0,'I think I see them! HERE! HERE!',14,0,0,0,0,0,0,45639,0,'Bloodfang Scout - aggro'),
(45481,0,1,'I can smell you!',14,0,0,0,0,0,0,45640,0,'Bloodfang Scout - aggro'),
(45481,0,2,'We were hoping you wouldn''t surrender peacefully!',14,0,0,0,0,0,0,45641,0,'Bloodfang Scout - aggro'),
(45481,0,3,'We''re coming for you!',14,0,0,0,0,0,0,45642,0,'Bloodfang Scout - aggro'),
(45481,0,4,'NO ESCAPE!',14,0,0,0,0,0,0,45643,0,'Bloodfang Scout - aggro'),
(45481,0,5,'We will find you, monster!',14,0,0,0,0,0,0,45644,0,'Bloodfang Scout - aggro'),
(45481,0,6,'Now, brothers! Attack the $r!',14,0,0,0,0,0,0,45708,0,'Bloodfang Scout - aggro'),
(45483,0,0,'I think I see them! HERE! HERE!',14,0,0,0,0,0,0,45639,0,'Worgen Battlemage - aggro'),
(45483,0,1,'I can smell you!',14,0,0,0,0,0,0,45640,0,'Worgen Battlemage - aggro'),
(45483,0,2,'We were hoping you wouldn''t surrender peacefully!',14,0,0,0,0,0,0,45641,0,'Worgen Battlemage - aggro'),
(45483,0,3,'We''re coming for you!',14,0,0,0,0,0,0,45642,0,'Worgen Battlemage - aggro'),
(45483,0,4,'NO ESCAPE!',14,0,0,0,0,0,0,45643,0,'Worgen Battlemage - aggro'),
(45483,0,5,'We will find you, monster!',14,0,0,0,0,0,0,45644,0,'Worgen Battlemage - aggro'),
(45483,0,6,'Now, brothers! Attack the $r!',14,0,0,0,0,0,0,45708,0,'Worgen Battlemage - aggro'),
(45555,0,0,'What about you, Belmont? How will you get back?',12,0,100,0,0,0,0,45701,0,'Arthura - farewell'),
(45555,1,0,'So be it. Farewell, Belmont.',12,0,100,0,0,0,0,45706,0,'Arthura - farewell'),
(45555,2,0,'Oh my... hang on tight!',12,0,100,0,0,0,0,45707,0,'Arthura - under fire'),
(45557,0,0,'I''ll be fine, Arthura. The worgen lost our scent. It''s doubtful that they even know we''re here.',12,0,100,0,0,0,0,45702,0,'Deathstalker Commander Belmont - farewell'),
(45557,1,0,'I''ll probably make it back to the Forsaken Front before you two, er, three.',12,0,100,0,0,0,0,45703,0,'Deathstalker Commander Belmont - farewell'),
(45557,2,0,'Now move out! You must not keep the Banshee Queen waiting.',12,0,100,0,0,0,0,45704,0,'Deathstalker Commander Belmont - farewell');

-- ---------------------------------------------------------------------------------------------------------------------------
-- SmartAI
-- ---------------------------------------------------------------------------------------------------------------------------
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45389,45481,45483) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45389,0,0,0,20,0,100,0,27360,0,0,0,134,84870,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Rutsak - On Quest ''Vengeance for Our Soldiers'' Rewarded - Invoker Cast ''Quest Start: Zaren'''),
(45481,0,0,0,4,0,25,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bloodfang Scout - On Aggro - Say Line 0'),
(45483,0,0,0,4,0,25,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Worgen Battlemage - On Aggro - Say Line 0'),
(45483,0,1,0,0,0,100,0,0,0,3400,4700,11,85083,64,0,0,0,0,2,0,0,0,0,0,0,0,'Worgen Battlemage - In Combat - Cast ''Fireball''');
