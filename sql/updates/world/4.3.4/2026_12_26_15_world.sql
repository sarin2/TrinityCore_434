-- ---------------------------------------------------------------------------
-- Quest pairs that belong together were marked as alternatives (positive ExclusiveGroup): the player got only one of them and could never do the others.
-- Same giver, both with own objectives and with the same following quest, so the following quest needs all of them (negative group).
-- Not changed: real choices (Badlands Warden/Sentinel 27693, 27885), breadcrumbs and faction/class variants.
-- achievements: 4871, 4892, 4893, 4900, 4901, 4906, 4905, 4910, 4902, 4895, 4931, 4932, 4979, 4938, 4870, 4873, 5501, 4940, 4933, 4935, 4899, 4898, 4904, 4907, 4872
-- Not changed either: 24687 (24688 was never implemented) and 28603 (nobody offers 28604, so its partner alone has to be enough).
-- ---------------------------------------------------------------------------
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-`ExclusiveGroup` WHERE `ExclusiveGroup` IN (867,1120,24927,25019,25052,25237,25396,25422,25655,25796,25797,25866,26376,26410,26434,26563,26584,26657,26662,26697,26791,26924,27075,27084,27162,27341,27369,27384,27387,27408,27451,27528,27536,27598,27612,27617,27643,27646,27688,27689,27702,27703,27742,27761,27765,27803,27807,27810,27812,27932,28028,28054,28086,28090,28103,28125,28136,28157,28173,28177,28181,28196,28219,28221,28225,28246,28331,28357,28360,28387,28419,28423,28434,28593,28629);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-26832 WHERE `ID` IN (26829,26832);

-- ---------------------------------------------------------------------------
-- Broken links between quests
-- achievements: 37, 34, 1356, 4906, 940, 941
-- ---------------------------------------------------------------------------
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (13524);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (11504,583);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=11504,`NextQuestID`=0 WHERE `ID` IN (11573);
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=583,`NextQuestID`=0 WHERE `ID` IN (26340);

-- ---------------------------------------------------------------------------
-- Deepholm (zone 5042), loremaster needs 110 quests: objectives that nothing credited.
-- Positions of new spawns: quest markers of the client (quest_poi), height of the terrain.
-- achievements: 4871, 4875, 4983
-- ---------------------------------------------------------------------------
UPDATE `creature` SET `position_z`=24.4 WHERE `guid`=353647 AND `id`=42469;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42681,42682,43036,44207,42468,44282,43115,43116,43138,43170,43370,44839,43984,42900,43229,44930,44931,42716,44768,44889,44888,44890,43254,43258,44938,43649,42479,42781,44290,43954,43960);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (44282,43172,44938,43649,44290);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (43115,43984,42716);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~33555200 WHERE `entry` IN (43995);
UPDATE `creature_template` SET `faction`=7 WHERE `entry` IN (44049);
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry` IN (43952);
DELETE FROM `creature` WHERE `guid` BETWEEN 470000 AND 470015;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470000,44282,646,5042,5292,1,169,1927,84,-141,0,120,0,0), -- Crumbling Depths Entrance Credit
(470001,43116,646,5042,5294,1,169,1500,1310,29.77,4,120,0,0), -- Pebble
(470002,43116,646,5042,5294,1,169,1193.917,1485.083,39.43,1,120,0,0), -- Pebble
(470003,43116,646,5042,5294,1,169,1896.833,720.667,79.43,1,120,0,0), -- Pebble
(470004,43172,646,5042,5294,1,169,1196,1482.917,40.71,0,120,0,0), -- Pebble Crystal Event Credit
(470005,43442,646,5042,5300,1,169,1900,-440,174.76,1.5,120,0,0), -- Ruberick
(470006,44229,646,5042,5357,1,169,-52,615,223.91,0,180,8,1), -- Sundered Emerald Colossus
(470007,44229,646,5042,5357,1,169,360,1253,258.22,0,180,8,1), -- Sundered Emerald Colossus
(470008,44229,646,5042,5357,1,169,81,1387,223.31,0,180,8,1), -- Sundered Emerald Colossus
(470009,44229,646,5042,5357,1,169,-46,1394,212.64,0,180,8,1), -- Sundered Emerald Colossus
(470010,44229,646,5042,5357,1,169,-136,1055,221.34,0,180,8,1), -- Sundered Emerald Colossus
(470011,44229,646,5042,5357,1,169,-169,915,213.52,0,180,8,1), -- Sundered Emerald Colossus
(470012,44229,646,5042,5357,1,169,-178,668,216.81,0,180,8,1), -- Sundered Emerald Colossus
(470013,44938,646,5042,5328,1,169,546,-762,148.78,0,120,0,0), -- Eavesdropping Credit
(470014,43649,646,5042,5349,1,169,1017,1992,307.5,0,120,0,0), -- Close Escort Kill Credit
(470015,44290,646,5042,5357,1,169,-234,658,142.478,0,120,0,0); -- One With the Ground Kill Credit
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=42681 AND `id` IN (0,1)) OR (`entryorguid`=42682 AND `id` IN (0,1)) OR (`entryorguid`=43036 AND `id` IN (0)) OR (`entryorguid`=44207 AND `id` IN (0)) OR (`entryorguid`=42468 AND `id` IN (0)) OR (`entryorguid`=44282 AND `id` IN (0)) OR (`entryorguid`=43115 AND `id` IN (0,1)) OR (`entryorguid`=43116 AND `id` IN (0)) OR (`entryorguid`=43138 AND `id` IN (0)) OR (`entryorguid`=-352111 AND `id` IN (0)) OR (`entryorguid`=-352174 AND `id` IN (0)) OR (`entryorguid`=-352155 AND `id` IN (0)) OR (`entryorguid`=-352181 AND `id` IN (0)) OR (`entryorguid`=43370 AND `id` IN (0)) OR (`entryorguid`=44839 AND `id` IN (0)) OR (`entryorguid`=43984 AND `id` IN (0,1)) OR (`entryorguid`=42900 AND `id` IN (0,1)) OR (`entryorguid`=43229 AND `id` IN (0,1)) OR (`entryorguid`=44930 AND `id` IN (0)) OR (`entryorguid`=44931 AND `id` IN (0)) OR (`entryorguid`=42716 AND `id` IN (0)) OR (`entryorguid`=44768 AND `id` IN (0,1)) OR (`entryorguid`=44889 AND `id` IN (0)) OR (`entryorguid`=44888 AND `id` IN (0)) OR (`entryorguid`=44890 AND `id` IN (0)) OR (`entryorguid`=43254 AND `id` IN (0)) OR (`entryorguid`=43258 AND `id` IN (0)) OR (`entryorguid`=44938 AND `id` IN (0)) OR (`entryorguid`=43649 AND `id` IN (0)) OR (`entryorguid`=42479 AND `id` IN (0)) OR (`entryorguid`=42781 AND `id` IN (0)) OR (`entryorguid`=44290 AND `id` IN (0)) OR (`entryorguid`=43954 AND `id` IN (0)) OR (`entryorguid`=43960 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42681,0,0,1,8,0,100,0,79614,0,0,0,0,33,42758,0,0,0,0,0,7,0,0,0,0,0,0,0,'Slain Crew Member - On spell 79614 hit - quest credit 42758'),
(42681,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Slain Crew Member - On spell hit - despawn'),
(42682,0,0,1,8,0,100,0,79614,0,0,0,0,33,42758,0,0,0,0,0,7,0,0,0,0,0,0,0,'Slain Crew Member - On spell 79614 hit - quest credit 42758'),
(42682,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Slain Crew Member - On spell hit - despawn'),
(43036,0,0,0,8,0,100,0,80413,0,0,0,0,33,43036,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flint Oremantle - On spell 80413 hit - quest credit 43036'),
(44207,0,0,0,10,0,100,0,1,15,2000,2000,1,33,44207,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Take Him to the Earthcaller" Kill Credit - On player within 15 yd - quest credit 44207'),
(42468,0,0,0,64,0,100,0,0,0,0,0,0,33,44281,0,0,0,0,0,7,0,0,0,0,0,0,0,'Felsen the Enduring - On gossip hello - quest credit 44281'),
(44282,0,0,0,10,0,100,0,1,35,2000,2000,1,33,44282,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crumbling Depths Entrance Credit - On player within 35 yd - quest credit 44282'),
(43115,0,0,1,64,0,100,0,0,0,0,0,0,33,43115,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dormant Stonebound Elemental - On gossip hello - quest credit 43115'),
(43115,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dormant Stonebound Elemental - On gossip hello - despawn'),
(43116,0,0,0,19,0,100,0,26440,0,0,0,0,29,2,0,43172,43172,0,0,7,0,0,0,0,0,0,0,'Pebble - On quest Clingy accepted - follow the player to the crystal, credit there'),
(43138,0,0,0,8,0,100,0,80670,0,3000,3000,0,33,43138,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stonehearth Defender - On spell 80670 hit - quest credit 43138'),
(-352111,0,0,0,8,0,100,0,80675,0,0,0,0,33,43164,0,0,0,0,0,7,0,0,0,0,0,0,0,'?-352111 - Earthen Geomancer - On spell 80675 hit - quest credit 43164'),
(-352174,0,0,0,8,0,100,0,80675,0,0,0,0,33,43165,0,0,0,0,0,7,0,0,0,0,0,0,0,'?-352174 - Earthen Geomancer - On spell 80675 hit - quest credit 43165'),
(-352155,0,0,0,8,0,100,0,80675,0,0,0,0,33,43166,0,0,0,0,0,7,0,0,0,0,0,0,0,'?-352155 - Earthen Geomancer - On spell 80675 hit - quest credit 43166'),
(-352181,0,0,0,8,0,100,0,80675,0,0,0,0,33,43167,0,0,0,0,0,7,0,0,0,0,0,0,0,'?-352181 - Earthen Geomancer - On spell 80675 hit - quest credit 43167'),
(43370,0,0,0,10,0,100,0,1,15,2000,2000,1,33,43370,0,0,0,0,0,7,0,0,0,0,0,0,0,'Red Mist - On player within 15 yd - quest credit 43370'),
(44839,0,0,0,10,0,100,0,1,45,2000,2000,1,33,44839,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fly Over Kill Credit - On player within 45 yd - quest credit 44839'),
(43984,0,0,1,64,0,100,0,0,0,0,0,0,33,43984,0,0,0,0,0,7,0,0,0,0,0,0,0,'Deactivated War Construct - On gossip hello - quest credit 43984'),
(43984,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Deactivated War Construct - On gossip hello - despawn'),
(42900,0,0,1,8,0,100,0,80351,0,0,0,0,33,42900,0,0,0,0,0,7,0,0,0,0,0,0,0,'Quartz Rockling - On spell 80351 hit - quest credit 42900'),
(42900,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Quartz Rockling - On spell hit - despawn'),
(43229,0,0,1,8,0,100,0,80987,0,0,0,0,33,43229,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Earthen - On spell 80987 hit - quest credit 43229'),
(43229,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Earthen - On spell hit - despawn'),
(44930,0,0,0,8,0,100,0,83883,0,0,0,0,33,44930,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Gate Credit - On spell 83883 hit - quest credit 44930'),
(44931,0,0,0,8,0,100,0,83883,0,0,0,0,33,44931,0,0,0,0,0,7,0,0,0,0,0,0,0,'Elemental Gate Credit - On spell 83883 hit - quest credit 44931'),
(42716,0,0,0,64,0,100,0,0,0,0,0,0,33,43198,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormbeak - On gossip hello - quest credit 43198'),
(44768,0,0,1,8,0,100,0,83522,0,0,0,0,33,44772,0,0,0,0,0,7,0,0,0,0,0,0,0,'Enslaved Miner - On spell 83522 hit - quest credit 44772'),
(44768,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Enslaved Miner - On spell hit - despawn'),
(44889,0,0,0,10,0,100,0,1,8,2000,2000,1,134,83744,2,0,0,0,0,7,0,0,0,0,0,0,0,'Fire Ward Kill Credit - On player within 8 yd - quest credit 44889'),
(44888,0,0,0,10,0,100,0,1,8,2000,2000,1,134,83745,2,0,0,0,0,7,0,0,0,0,0,0,0,'Water Ward Kill Credit - On player within 8 yd - quest credit 44888'),
(44890,0,0,0,10,0,100,0,1,8,2000,2000,1,134,83746,2,0,0,0,0,7,0,0,0,0,0,0,0,'Air Ward Kill Credit - On player within 8 yd - quest credit 44890'),
(43254,0,0,0,6,0,100,0,0,0,0,0,0,33,45091,0,0,0,0,0,7,0,0,0,0,0,0,0,'Energized Geode - On death near Depleted Totem - quest credit 45091'),
(43258,0,0,0,6,0,100,0,0,0,0,0,0,33,45091,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lodestone Elemental - On death near Depleted Totem - quest credit 45091'),
(44938,0,0,0,10,0,100,0,1,30,2000,2000,1,33,44938,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eavesdropping Credit - On player within 30 yd - quest credit 44938'),
(43649,0,0,0,10,0,100,0,1,30,2000,2000,1,33,43649,0,0,0,0,0,7,0,0,0,0,0,0,0,'Close Escort Kill Credit - On player within 30 yd - quest credit 43649'),
(42479,0,0,0,8,0,100,0,79688,0,5000,5000,0,134,84008,2,0,0,0,0,7,0,0,0,0,0,0,0,'Servant of Therazane - On spell 79688 hit - quest credit 45083'),
(42781,0,0,0,8,0,100,0,79688,0,5000,5000,0,134,84008,2,0,0,0,0,7,0,0,0,0,0,0,0,'Servant of Therazane - On spell 79688 hit - quest credit 45083'),
(44290,0,0,0,10,0,100,0,1,12,2000,2000,1,33,44290,0,0,0,0,0,7,0,0,0,0,0,0,0,'One With the Ground Kill Credit - On player within 12 yd - quest credit 44290'),
(43954,0,0,0,8,0,100,0,82297,0,0,0,0,33,43978,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fungal Terror - On spellhit (catapult) - quest credit 43978 for the gunner'),
(43960,0,0,0,8,0,100,0,82297,0,0,0,0,33,43978,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stone Trogg Reinforcement - On spellhit (catapult) - quest credit 43978 for the gunner');
DELETE FROM `creature_loot_template` WHERE (`Item`=60297 AND `Entry` IN (43981)) OR (`Item`=60837 AND `Entry` IN (43123));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(43981,60297,100,1,1,0,1,1,'Jadecrest Basilisk - 바실리스크 고기 옆구리살'),
(43123,60837,100,1,1,0,1,1,'Living Blood - 불타는 심장');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=80670 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,80670,0,0,31,0,3,43138,0,0,'Spell 80670 - target Stonehearth Defender');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=80351 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,80351,0,0,31,0,3,42900,0,0,'Spell 80351 - target Quartz Rockling');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=83883 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,83883,0,0,31,0,3,44930,0,0,'Spell 83883 - target Twilight Gate Credit'),
(13,1,83883,0,1,31,0,3,44931,0,0,'Spell 83883 - target Elemental Gate Credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43254 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,43254,0,0,29,1,45088,30,0,0,'Energized Geode - only near Depleted Totem');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43258 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,43258,0,0,29,1,45088,30,0,0,'Lodestone Elemental - only near Depleted Totem');

-- ---------------------------------------------------------------------------
-- Mount Hyjal (zone 616), loremaster needs 115 quests: objectives that nothing credited.
-- Positions of new spawns: quest markers of the client, height of the terrain. Simplified events are named at each line.
-- achievements: 4870, 4875, 4983, 5859, 5866, 5879
-- ---------------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202996;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202902;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202927;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202928;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202929;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202930;
DELETE FROM `event_scripts` WHERE `id`=24603 AND `command`=10 AND `datalong`=40974;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (24603,1,10,40974,300000,0,3780,-3248,983.23,0);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203187;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203208;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202954;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=202955;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39659,39644,39737,39736,39730,39738,39640,39997,39998,40409,47459,41112,41300,41499,41602,39999);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (39644,39737,39736,39730,39738,39997,39998,40409,41499,39999);
UPDATE `creature_template` SET `faction`=7 WHERE `entry` IN (40491);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (39808,47459,41602);
UPDATE `creature_template` SET `lootid`=0 WHERE `entry` IN (41112);
UPDATE `creature_template` SET `unit_flags`=0,`faction`=2146 WHERE `entry` IN (39835);
DELETE FROM `creature` WHERE `guid` BETWEEN 470016 AND 470057;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470016,39436,1,616,4978,1,169,5535.633,-2501.633,1479.73,0,180,6,1), -- Twilight Proveditor
(470017,39436,1,616,4978,1,169,5551.833,-2414.633,1472.76,1.7,180,6,1), -- Twilight Proveditor
(470018,39436,1,616,4978,1,169,5507.433,-2329.433,1470.97,3.4,180,6,1), -- Twilight Proveditor
(470019,39436,1,616,4978,1,169,5441.433,-2309.633,1468.04,5.1,180,6,1), -- Twilight Proveditor
(470020,39436,1,616,4978,1,169,5487.633,-2434.433,1469.29,0.52,180,6,1), -- Twilight Proveditor
(470021,39436,1,616,616,1,169,5218.3,-2400.533,1451.41,2.22,180,6,1), -- Twilight Proveditor
(470022,39436,1,616,4978,1,169,5241.36,-2370.7,1433.02,3.92,180,6,1), -- Twilight Proveditor
(470023,39436,1,616,4978,1,169,5330.5,-2327.333,1470.41,5.62,180,6,1), -- Twilight Proveditor
(470024,39436,1,616,4980,1,169,5193.04,-2382.83,1428.14,1.04,180,6,1), -- Twilight Proveditor
(470025,39436,1,616,616,1,169,5194.9,-2402.333,1441.58,2.74,180,6,1), -- Twilight Proveditor
(470026,39436,1,616,4978,1,169,5106.5,-2369.367,1418.09,4.44,180,6,1), -- Twilight Proveditor
(470027,39436,1,616,4978,1,169,5106.5,-2311.167,1400.96,6.14,180,6,1), -- Twilight Proveditor
(470028,39436,1,616,4999,1,169,5090.3,-2314.167,1405.26,1.56,180,6,1), -- Twilight Proveditor
(470029,39436,1,616,4978,1,169,5083.7,-2341.167,1410.65,3.26,180,6,1), -- Twilight Proveditor
(470030,39640,1,616,4999,1,169,5034,-2081,1274.6,1,120,0,0), -- Kristoff Manheim
(470031,39808,1,616,4988,1,169,5183,-2080,1281.43,0,120,0,0), -- Kristoff Manheim (Quest Credit)
(470032,47459,1,616,4861,1,194,4666,-2407,757.5,0,120,0,0), -- Guardian Flag Tracker
(470033,47459,1,616,4861,1,194,4728,-2425,799.5,0,120,0,0), -- Guardian Flag Tracker
(470034,41602,1,616,5017,1,169,4461,-3717,658.936,0,120,0,0), -- Child of Tortolla Trained
(470035,41602,1,616,5017,1,169,4497,-3737,660.552,0,120,0,0), -- Child of Tortolla Trained
(470036,41602,1,616,5017,1,169,4550,-3728,674.195,0,120,0,0), -- Child of Tortolla Trained
(470037,39835,1,616,4861,1,194,4555.5,-2561.6,1123.5,0,180,6,1), -- Twilight Knight Rider
(470038,39835,1,616,4861,1,194,4576.5,-2561.6,1123.31,1.7,180,6,1), -- Twilight Knight Rider
(470039,39835,1,616,4861,1,194,4595.1,-2552,1124.27,3.4,180,6,1), -- Twilight Knight Rider
(470040,39835,1,616,4861,1,194,4609.5,-2524.4,1121.74,5.1,180,6,1), -- Twilight Knight Rider
(470041,39835,1,616,4861,1,194,4599.9,-2503.4,828.076,0.52,180,6,1), -- Twilight Knight Rider
(470042,39835,1,616,4861,1,194,4590.9,-2493.8,1123.96,2.22,180,6,1), -- Twilight Knight Rider
(470043,39835,1,616,4861,1,194,4572.3,-2480,1130.04,3.92,180,6,1), -- Twilight Knight Rider
(470044,39835,1,616,4861,1,194,4557.9,-2480,1131.47,5.62,180,6,1), -- Twilight Knight Rider
(470045,39835,1,616,4861,1,194,4539.3,-2491.4,1131.76,1.04,180,6,1), -- Twilight Knight Rider
(470046,39835,1,616,4861,1,194,4527.9,-2510,1137.11,2.74,180,6,1), -- Twilight Knight Rider
(470047,39835,1,616,4861,1,194,4527.9,-2524.4,1133.99,4.44,180,6,1), -- Twilight Knight Rider
(470048,39835,1,616,4861,1,194,4530.3,-2545.4,1126.38,6.14,180,6,1), -- Twilight Knight Rider
(470049,40561,1,616,5022,1,194,4645.9,-1844.833,1350.84,0,180,6,1), -- Deep Corruptor
(470050,40561,1,616,5018,1,194,4708.9,-1817.233,1280.26,1.7,180,6,1), -- Deep Corruptor
(470051,40561,1,616,5018,1,194,4774.3,-1806.433,1207.35,3.4,180,6,1), -- Deep Corruptor
(470052,40561,1,616,5018,1,194,4778.5,-1712.233,1176.51,5.1,180,6,1), -- Deep Corruptor
(470053,40561,1,616,5018,1,194,4746.7,-1705.633,1177.18,0.52,180,6,1), -- Deep Corruptor
(470054,40561,1,616,5018,1,194,4719.7,-1718.233,1171.52,2.22,180,6,1), -- Deep Corruptor
(470055,40561,1,616,5018,1,194,4622.5,-1772.833,1182.26,3.92,180,6,1), -- Deep Corruptor
(470056,40561,1,616,5018,1,194,4584.7,-1871.833,1156.04,5.62,180,6,1), -- Deep Corruptor
(470057,40561,1,616,5018,1,194,4603.3,-1983.433,1179.63,1.04,180,6,1); -- Deep Corruptor
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=39659 AND `id` IN (0)) OR (`entryorguid`=39644 AND `id` IN (0,1)) OR (`entryorguid`=39737 AND `id` IN (0)) OR (`entryorguid`=39736 AND `id` IN (0)) OR (`entryorguid`=39730 AND `id` IN (0)) OR (`entryorguid`=39738 AND `id` IN (0)) OR (`entryorguid`=39640 AND `id` IN (0)) OR (`entryorguid`=39997 AND `id` IN (0,1)) OR (`entryorguid`=39998 AND `id` IN (0,1)) OR (`entryorguid`=39974 AND `id` IN (4,5,6)) OR (`entryorguid`=40409 AND `id` IN (0,1,2)) OR (`entryorguid`=47459 AND `id` IN (0,1)) OR (`entryorguid`=41112 AND `id` IN (0,1)) OR (`entryorguid`=41300 AND `id` IN (0)) OR (`entryorguid`=41499 AND `id` IN (0,1)) OR (`entryorguid`=41602 AND `id` IN (0,1,2)) OR (`entryorguid`=39999 AND `id` IN (0,1)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=202996 AND `id` IN (0)) OR (`entryorguid`=202902 AND `id` IN (0,1,2)) OR (`entryorguid`=202927 AND `id` IN (0,1,2)) OR (`entryorguid`=202928 AND `id` IN (0,1,2)) OR (`entryorguid`=202929 AND `id` IN (0,1,2)) OR (`entryorguid`=202930 AND `id` IN (0,1,2)) OR (`entryorguid`=203187 AND `id` IN (0)) OR (`entryorguid`=203208 AND `id` IN (0)) OR (`entryorguid`=202954 AND `id` IN (0)) OR (`entryorguid`=202955 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39659,0,0,0,8,0,100,0,74142,0,2000,2000,0,33,39673,0,0,0,0,0,7,0,0,0,0,0,0,0,'Spawn of Smolderos - On spell 74142 hit - quest credit 39673'),
(39644,0,0,1,64,0,100,0,0,0,0,0,0,134,74260,2,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Servitor - On gossip hello - quest credit 39719'),
(39644,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Servitor - On gossip hello - despawn'),
(39737,0,0,0,64,0,100,0,0,0,0,0,0,134,74288,2,0,0,0,0,7,0,0,0,0,0,0,0,'Crucible of Earth - On gossip hello - quest credit 39741'),
(39736,0,0,0,64,0,100,0,0,0,0,0,0,33,39739,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crucible of Air - On gossip hello - quest credit 39739'),
(39730,0,0,0,64,0,100,0,0,0,0,0,0,134,74287,2,0,0,0,0,7,0,0,0,0,0,0,0,'Crucible of Fire - On gossip hello - quest credit 39727'),
(39738,0,0,0,64,0,100,0,0,0,0,0,0,134,74292,2,0,0,0,0,7,0,0,0,0,0,0,0,'Crucible of Water - On gossip hello - quest credit 39740'),
(202996,1,0,0,64,0,100,0,0,0,0,0,0,33,40618,0,0,0,0,0,7,0,0,0,0,0,0,0,'Initiation Podium - On use - quest credit 40618'),
(39640,0,0,0,19,0,100,0,25332,0,0,0,0,29,2,0,39808,39808,0,0,7,0,0,0,0,0,0,0,'Kristoff Manheim - On quest 25332 accepted - follow the player to the goal, credit 39808 there'),
(39997,0,0,1,64,0,100,0,0,0,0,0,0,56,53060,1,0,0,0,0,7,0,0,0,0,0,0,0,'Panicked Bunny - On click - add item 53060'),
(39997,0,1,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Panicked Bunny - On click - despawn'),
(39998,0,0,1,64,0,100,0,0,0,0,0,0,56,53060,1,0,0,0,0,7,0,0,0,0,0,0,0,'Terrified Squirrel - On click - add item 53060'),
(39998,0,1,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Terrified Squirrel - On click - despawn'),
(39974,0,4,5,8,0,100,0,74763,0,0,0,0,33,40099,0,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Inferno Lord - On Bileberry Brew - quest credit 40099'),
(39974,0,5,6,61,0,100,0,0,0,0,0,0,12,40093,1,90000,0,0,0,1,0,0,0,0,0,0,0,'Twilight Inferno Lord - On Bileberry Brew - summon Subjugated Inferno Lord'),
(39974,0,6,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Twilight Inferno Lord - On Bileberry Brew - despawn'),
(40409,0,0,1,64,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gromm''ko - On click - set hostile faction'),
(40409,0,1,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gromm''ko - On click - attack player'),
(40409,0,2,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gromm''ko - On reset - restore faction'),
(202902,1,0,1,64,0,100,0,0,0,0,0,0,33,40461,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flameward - On use - quest credit Flameward Activated'),
(202902,1,1,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Flameward - On use - create timed event'),
(202902,1,2,0,59,0,100,0,1,0,0,0,0,33,40462,0,0,0,0,0,18,40,0,0,0,0,0,0,'Flameward - After 60 s - quest credit Flameward Defended to the players around'),
(202927,1,0,1,64,0,100,0,0,0,0,0,0,33,40461,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flameward - On use - quest credit Flameward Activated'),
(202927,1,1,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Flameward - On use - create timed event'),
(202927,1,2,0,59,0,100,0,1,0,0,0,0,33,40462,0,0,0,0,0,18,40,0,0,0,0,0,0,'Flameward - After 60 s - quest credit Flameward Defended to the players around'),
(202928,1,0,1,64,0,100,0,0,0,0,0,0,33,40461,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flameward - On use - quest credit Flameward Activated'),
(202928,1,1,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Flameward - On use - create timed event'),
(202928,1,2,0,59,0,100,0,1,0,0,0,0,33,40462,0,0,0,0,0,18,40,0,0,0,0,0,0,'Flameward - After 60 s - quest credit Flameward Defended to the players around'),
(202929,1,0,1,64,0,100,0,0,0,0,0,0,33,40461,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flameward - On use - quest credit Flameward Activated'),
(202929,1,1,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Flameward - On use - create timed event'),
(202929,1,2,0,59,0,100,0,1,0,0,0,0,33,40462,0,0,0,0,0,18,40,0,0,0,0,0,0,'Flameward - After 60 s - quest credit Flameward Defended to the players around'),
(202930,1,0,1,64,0,100,0,0,0,0,0,0,33,40461,0,0,0,0,0,7,0,0,0,0,0,0,0,'Flameward - On use - quest credit Flameward Activated'),
(202930,1,1,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Flameward - On use - create timed event'),
(202930,1,2,0,59,0,100,0,1,0,0,0,0,33,40462,0,0,0,0,0,18,40,0,0,0,0,0,0,'Flameward - After 60 s - quest credit Flameward Defended to the players around'),
(47459,0,0,0,10,0,100,0,1,12,2000,2000,1,33,47459,0,0,0,0,0,7,0,0,0,0,0,0,0,'Guardian Flag Tracker - On player within 12 yd - quest credit 47459'),
(47459,0,1,0,10,0,100,0,1,12,2000,2000,1,33,47459,0,0,0,0,0,7,0,0,0,0,0,0,0,'Guardian Flag Tracker - On player within 12 yd - quest credit 47459'),
(203187,1,0,0,64,0,100,0,0,0,0,0,0,12,41112,1,120000,0,1,0,1,0,0,0,0,0,0,0,'Harpy Signal Fire - On use - summon Marion Wormwing'),
(41112,0,0,1,6,0,100,0,0,0,0,0,0,33,41169,0,0,0,0,0,7,0,0,0,0,0,0,0,'Marion Wormwing - On death - quest credit captured'),
(41112,0,1,0,61,0,100,0,0,0,0,0,0,33,41170,0,0,0,0,0,7,0,0,0,0,0,0,0,'Marion Wormwing - On death - quest credit interrogated'),
(203208,1,0,0,64,0,40,0,0,0,0,0,0,33,41218,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadow Cloak Generator - On use - 40 % chance to unveil Aviana''s Egg (quest credit)'),
(41300,0,0,0,8,0,100,0,77394,0,0,0,0,33,41310,0,0,0,0,0,7,0,0,0,0,0,0,0,'Aviana''s Egg - On spell 77394 hit - quest credit 41310'),
(41499,0,0,1,64,0,100,0,0,0,0,0,0,33,41510,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lost Warden - On gossip hello - quest credit 41510'),
(41499,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lost Warden - On gossip hello - despawn'),
(41602,0,0,0,10,0,100,0,1,15,2000,2000,1,33,41602,0,0,0,0,0,7,0,0,0,0,0,0,0,'Child of Tortolla Trained - On player within 15 yd - quest credit 41602'),
(41602,0,1,0,10,0,100,0,1,15,2000,2000,1,33,41602,0,0,0,0,0,7,0,0,0,0,0,0,0,'Child of Tortolla Trained - On player within 15 yd - quest credit 41602'),
(41602,0,2,0,10,0,100,0,1,15,2000,2000,1,33,41602,0,0,0,0,0,7,0,0,0,0,0,0,0,'Child of Tortolla Trained - On player within 15 yd - quest credit 41602'),
(202954,1,0,0,64,0,100,0,0,0,0,0,0,134,75615,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rod of Subjugation - On use - quest credit 40544'),
(202955,1,0,0,64,0,100,0,0,0,0,0,0,134,75616,2,0,0,0,0,7,0,0,0,0,0,0,0,'Rod of Subjugation - On use - quest credit 40545'),
(39999,0,0,1,64,0,100,0,0,0,0,0,0,33,40031,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Fawn - On gossip hello - quest credit 40031'),
(39999,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Fawn - On gossip hello - despawn');
DELETE FROM `creature_loot_template` WHERE (`Item`=52568 AND `Entry` IN (39437,39843)) OR (`Item`=54745 AND `Entry` IN (40340));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(39437,52568,100,1,1,0,2,4,'Twilight Hunter - 황혼의 보급품'),
(39843,52568,100,1,1,0,2,4,'Twilight Stormcaller - 황혼의 보급품'),
(40340,54745,100,1,1,0,1,1,'Nemesis - 네메시스 껍질 조각');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=74142 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,74142,0,0,31,0,3,39659,0,0,'Spell 74142 - target Spawn of Smolderos');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=77394 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,77394,0,0,31,0,3,41300,0,0,'Spell 77394 - target Aviana''s Egg');

-- ---------------------------------------------------------------------------
-- Azshara (zone 16, Horde), loremaster needs 100 quests: missing characters, item sources and quest credits.
-- Positions: markers of the client.
-- achievements: 4927, 5448, 5546, 5547
-- ---------------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=195683;
DELETE FROM `event_scripts` WHERE `id`=22429 AND `command`=8 AND `datalong`=35526;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (22429,1,8,35526,0,0,0,0,0,0);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28496);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35257,35488,35487,35489,35567,35762,36722,36025,36297,36618,36756,36843,36922,36953,36952,36951,36887,35526,36061,35171,36509,35162);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (35488,35487,35489);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (35567,36722,36297,36618,36756,35526,36061,36509,35162);
UPDATE `creature_template` SET `KillCredit1`=35628 WHERE `entry` IN (6200,6201,6202);
UPDATE `creature_template` SET `lootid`=35111 WHERE `entry` IN (35111);
DELETE FROM `creature` WHERE `guid` BETWEEN 470089 AND 470109;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470089,35488,1,16,1234,1,169,2583,-5238,107.96,0,120,0,0), -- West Survey Marker Kill Credit
(470090,35487,1,16,1234,1,169,2744,-5293,114.9,0,120,0,0), -- North Survey Marker Kill Credit
(470091,35489,1,16,1234,1,169,2628,-5440,115.04,0,120,0,0), -- East Survey Marker Kill Credit
(470092,35567,1,16,1234,1,169,2628,-5440,115.04,0,120,0,0), -- Spirit of Kalytha
(470093,36334,1,16,4801,1,169,4838,-6445,19.84,1.6,120,0,0), -- Image of Archmage Xylem
(470094,36335,1,16,4799,1,169,4515,-5191,304.15,0,120,0,0), -- Image of Archmage Xylem
(470095,36336,1,16,5333,1,169,4606,-6803,211.97,0,120,0,0), -- Image of Archmage Xylem
(470096,36337,1,16,4800,1,169,4397,-5086,335.53,0,120,0,0), -- Image of Archmage Xylem
(470097,36361,1,16,4799,1,169,4517,-5189,304.15,0,120,0,0), -- Image of Archmage Xylem
(470098,36361,1,16,5333,1,169,4608,-6801,212.32,0,120,0,0), -- Image of Archmage Xylem
(470099,36361,1,16,4800,1,169,4399,-5084,335.6,0,120,0,0), -- Image of Archmage Xylem
(470100,36361,1,16,4801,1,169,4934,-6458,160.73,0,120,0,0), -- Image of Archmage Xylem
(470101,36297,1,16,16,1,169,2628,-6004,100.58,1,120,0,0), -- Gormungan
(470102,36407,1,16,1256,1,169,2267,-5569,34.039,0,120,0,0), -- Bingham Gadgetspring
(470103,36618,1,16,16,1,169,4293,-5086,296.8,0,120,0,0), -- Ungarl
(470104,36500,1,16,4829,1,169,2583,-5702,109.85,0,120,0,0), -- Subject Nine
(470105,36785,1,16,3137,1,169,2602,-4170,158.72,4,120,0,0), -- Bombardier Captain Smooks
(470106,36745,1,16,1221,1,169,3730,-5265,84.29,0,120,0,0), -- Captain Tork
(470107,36921,1,16,1228,1,169,3398,-5655,5.75,0,120,0,0), -- Sergeant Hort
(470108,36822,1,16,1221,1,169,3548,-5358,104.01,0,120,0,0), -- Lord Kassarus
(470109,36676,1,16,2497,1,169,4641,-7044,113.38,0,120,0,0); -- Azuregos
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270000 AND 270001;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270000,201578,1,16,4821,1,169,3530,-6713,97.308,0,0,1,30,100,1), -- Wrenchmen Recruitment Poster
(270001,203755,1,16,4821,1,169,3512,-6713,97.309,0,0,1,30,100,1); -- Wrenchmen Recruitment Poster
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=35257 AND `id` IN (0,1)) OR (`entryorguid`=35488 AND `id` IN (0)) OR (`entryorguid`=35487 AND `id` IN (0)) OR (`entryorguid`=35489 AND `id` IN (0)) OR (`entryorguid`=35567 AND `id` IN (0)) OR (`entryorguid`=35762 AND `id` IN (0,1)) OR (`entryorguid`=36722 AND `id` IN (0,1)) OR (`entryorguid`=36025 AND `id` IN (0,1)) OR (`entryorguid`=36297 AND `id` IN (0,1,2)) OR (`entryorguid`=36618 AND `id` IN (0)) OR (`entryorguid`=36756 AND `id` IN (0,1)) OR (`entryorguid`=36843 AND `id` IN (0)) OR (`entryorguid`=36922 AND `id` IN (0,1)) OR (`entryorguid`=36953 AND `id` IN (0)) OR (`entryorguid`=36952 AND `id` IN (0)) OR (`entryorguid`=36951 AND `id` IN (0)) OR (`entryorguid`=36887 AND `id` IN (0)) OR (`entryorguid`=35526 AND `id` IN (0)) OR (`entryorguid`=36061 AND `id` IN (0,1)) OR (`entryorguid`=35171 AND `id` IN (0)) OR (`entryorguid`=36509 AND `id` IN (0,1)) OR (`entryorguid`=35162 AND `id` IN (0,1)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=195683 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35257,0,0,1,8,0,100,0,67362,0,0,0,0,33,35375,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mountainfoot Miner - On spell 67362 hit - quest credit 35375'),
(35257,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mountainfoot Miner - On spell hit - despawn'),
(35488,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67586,2,0,0,0,0,7,0,0,0,0,0,0,0,'West Survey Marker Kill Credit - On player within 15 yd - quest credit 35488'),
(35487,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67585,2,0,0,0,0,7,0,0,0,0,0,0,0,'North Survey Marker Kill Credit - On player within 15 yd - quest credit 35487'),
(35489,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67587,2,0,0,0,0,7,0,0,0,0,0,0,0,'East Survey Marker Kill Credit - On player within 15 yd - quest credit 35489'),
(35567,0,0,0,64,0,100,0,0,0,0,0,0,134,67776,2,0,0,0,0,7,0,0,0,0,0,0,0,'Spirit of Kalytha - On gossip hello - quest credit 35593'),
(35762,0,0,0,54,0,100,0,0,0,0,0,0,56,49036,1,0,0,0,0,23,0,0,0,0,0,0,0,'Arcane Charge - On summoned next to Balboa - add Animate Basalt to the summoner'),
(35762,0,1,0,54,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arcane Charge - On summoned - despawn after 3 s'),
(36722,0,0,1,64,0,100,0,0,0,0,0,0,33,36722,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bilgewater Laborer - On gossip hello - quest credit 36722'),
(36722,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bilgewater Laborer - On gossip hello - despawn'),
(36025,0,0,1,8,0,100,0,68283,0,0,0,0,33,36025,0,0,0,0,0,7,0,0,0,0,0,0,0,'Secret Lab Fires - On spell 68283 hit - quest credit 36025'),
(36025,0,1,0,61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - On spell hit - despawn'),
(36297,0,0,0,64,0,100,0,0,0,0,0,0,134,68656,2,0,0,0,0,7,0,0,0,0,0,0,0,'Gormungan - On gossip hello - quest credit 36333'),
(36618,0,0,0,64,0,100,0,0,0,0,0,0,134,69064,2,0,0,0,0,7,0,0,0,0,0,0,0,'Ungarl - On gossip hello - quest credit 36625'),
(36756,0,0,1,64,0,100,0,0,0,0,0,0,56,49599,1,0,0,0,0,7,0,0,0,0,0,0,0,'Dead Soldier - On click - add item 49599'),
(36756,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dead Soldier - On click - despawn'),
(36843,0,0,0,10,0,100,0,1,6,180000,180000,1,33,36843,0,0,0,0,0,7,0,0,0,0,0,0,0,'Runestone Bunny - On player within 6 yd - quest credit 36843'),
(36922,0,0,1,8,0,100,0,69624,0,0,0,0,33,36922,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wounded Soldier - On spell 69624 hit - quest credit 36922'),
(36922,0,1,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Soldier - On spell hit - despawn'),
(36953,0,0,0,8,0,100,0,69648,0,0,0,0,33,36953,0,0,0,0,0,7,0,0,0,0,0,0,0,'Real Estate Bunny (Pagoda) - On spell 69648 hit - quest credit 36953'),
(36952,0,0,0,8,0,100,0,69648,0,0,0,0,33,36952,0,0,0,0,0,7,0,0,0,0,0,0,0,'Real Estate Bunny (Tower) - On spell 69648 hit - quest credit 36952'),
(36951,0,0,0,8,0,100,0,69648,0,0,0,0,33,36951,0,0,0,0,0,7,0,0,0,0,0,0,0,'Real Estate Bunny (Vista) - On spell 69648 hit - quest credit 36951'),
(36887,0,0,0,10,0,100,0,1,30,2000,2000,1,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,'Talrendis Point Bomb Target - On player within 30 yd - quest credit 36906'),
(35526,0,0,0,64,0,100,0,0,0,0,0,0,56,48780,1,0,0,0,0,7,0,0,0,0,0,0,0,'Clubnik''s Dozer - On click - add item 48780'),
(36297,0,1,0,64,0,100,0,0,0,0,0,0,134,68705,2,0,0,0,0,7,0,0,0,0,0,0,0,'Gormungan - On gossip hello - quest credit 36420'),
(36061,0,0,1,64,0,100,0,0,0,0,0,0,33,36061,0,0,0,0,0,7,0,0,0,0,0,0,0,'Research Intern - On gossip hello - quest credit 36061'),
(36061,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - On gossip hello - despawn'),
(35171,0,0,0,10,0,100,0,1,6,15000,15000,1,33,35171,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arcane Detonation Bunny - On player within 6 yd - quest credit 35171'),
(36509,0,0,1,64,0,100,0,0,0,0,0,0,134,68836,2,0,0,0,0,7,0,0,0,0,0,0,0,'Experimental Raptor - On gossip hello - quest credit 36534'),
(36509,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Experimental Raptor - On gossip hello - despawn'),
(35162,0,0,1,64,0,100,0,0,0,0,0,0,56,47050,1,0,0,0,0,7,0,0,0,0,0,0,0,'Azshara Sapling - On click - add item 47050'),
(35162,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Azshara Sapling - On click - despawn'),
(195683,1,0,0,64,0,100,0,0,0,0,0,0,134,68379,2,0,0,0,0,7,0,0,0,0,0,0,0,'Reactor Control Console - On use - quest credit 36096'),
(36297,0,2,0,64,0,100,0,0,0,0,0,0,33,36438,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gormungan - On gossip hello - quest credit 36438');
DELETE FROM `creature_loot_template` WHERE (`Item`=49068 AND `Entry` IN (6375,6377)) OR (`Item`=49172 AND `Entry` IN (36131)) OR (`Item`=49230 AND `Entry` IN (36407)) OR (`Item`=47050 AND `Entry` IN (35111));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(6375,49068,100,1,1,0,8,14,'Thunderhead Hippogryph - 온전한 천둥뿔 히포그리프 깃털'),
(6377,49068,100,1,1,0,8,14,'Thunderhead Stagwing - 온전한 천둥뿔 히포그리프 깃털'),
(36131,49172,90,1,1,0,1,3,'Vile Splash - 끓어 오르는 작은 물방울'),
(36407,49230,100,1,1,0,1,1,'Bingham Gadgetspring - 거인용 설사제'),
(35111,47050,100,1,1,0,2,3,'Runaway Shredder - 아즈샤라 목재');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=67586 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,67586,0,0,31,0,4,0,0,0,'Spell 67586 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=67585 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,67585,0,0,31,0,4,0,0,0,'Spell 67585 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=67587 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,67587,0,0,31,0,4,0,0,0,'Spell 67587 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=35762 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,35762,0,0,29,1,35759,25,0,0,'Arcane Charge - only next to Balboa');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68283 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68283,0,0,31,0,3,36025,0,0,'Spell 68283 - target Secret Lab Fires');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=69064 AND `SourceGroup`=7;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,69064,0,0,31,0,4,0,0,0,'Spell 69064 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=69624 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,69624,0,0,31,0,3,36922,0,0,'Spell 69624 - target Wounded Soldier');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=69648 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,69648,0,0,31,0,3,36953,0,0,'Spell 69648 - target Real Estate Bunny (Pagoda)'),
(13,2,69648,0,1,31,0,3,36952,0,0,'Spell 69648 - target Real Estate Bunny (Tower)'),
(13,2,69648,0,2,31,0,3,36951,0,0,'Spell 69648 - target Real Estate Bunny (Vista)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68379 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68379,0,0,31,0,4,0,0,0,'Spell 68379 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68007 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,68007,0,0,31,0,3,35526,0,0,'Spell 68007 - target Clubnik''s Dozer');

-- ---------------------------------------------------------------------------
-- Thousand Needles (zone 400), loremaster needs 60 quests: missing characters, item sources and quest credits.
-- achievements: 4938
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=24689 AND `command`=8 AND `datalong`=41242;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (24689,1,8,41242,0,0,0,0,0,0);
DELETE FROM `event_scripts` WHERE `id`=24689 AND `command`=17 AND `datalong`=55979;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (24689,1,17,55979,1,0,0,0,0,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39898,40358,40726,40727,40958,41463,41460,47423,47424,47425,47426,47446,47481,47486,47718);
UPDATE `creature_template` SET `lootid`=41199 WHERE `entry` IN (41199);
UPDATE `creature_template` SET `lootid`=41196 WHERE `entry` IN (41196);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (41463,41460,47446,47481,47486,47718);
UPDATE `creature_template` SET `lootid`=41100 WHERE `entry` IN (41100);
UPDATE `creature_template` SET `lootid`=41099 WHERE `entry` IN (41099);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256 WHERE `entry` IN (40869);
DELETE FROM `creature` WHERE `guid` BETWEEN 470110 AND 470132;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470110,40707,1,400,5046,1,169,-6052.75,-4007.183,0.2,0,120,5,1), -- Southsea Rowboat
(470111,40707,1,400,5046,1,169,-5991.15,-3923.983,0.2,0,120,5,1), -- Southsea Rowboat
(470112,40707,1,400,5046,1,169,-5967.95,-3831.183,0.2,0,120,5,1), -- Southsea Rowboat
(470113,40707,1,400,5046,1,169,-6001.55,-3739.983,0.2,0,120,5,1), -- Southsea Rowboat
(470114,40707,1,400,5025,1,169,-6096.75,-3678.383,0.2,0,120,5,1), -- Southsea Rowboat
(470115,40707,1,400,5025,1,169,-6189.55,-3669.583,0.2,0,120,5,1), -- Southsea Rowboat
(470116,40707,1,400,5025,1,169,-6243.95,-3691.983,0.2,0,120,5,1), -- Southsea Rowboat
(470117,40707,1,400,5025,1,169,-6289.55,-3763.183,0.2,0,120,5,1), -- Southsea Rowboat
(470118,40707,1,400,5048,1,169,-6303.95,-3843.183,0.2,0,120,5,1), -- Southsea Rowboat
(470119,40707,1,400,5048,1,169,-6275.95,-3900.783,0.2,0,120,5,1), -- Southsea Rowboat
(470120,40707,1,400,5048,1,169,-6222.35,-3966.383,0.2,0,120,5,1), -- Southsea Rowboat
(470121,40707,1,400,5048,1,169,-6137.55,-4015.183,0.2,0,120,5,1), -- Southsea Rowboat
(470122,40591,1,400,5048,1,169,-6110,-3869,6.348,3,120,0,0), -- Drag Master Miglen
(470123,41334,1,400,5027,1,169,-5301,-4380,92.52,0,120,0,0), -- Whrrrl
(470124,41463,1,400,484,1,169,-5438,-2424,90.32,0,120,0,0), -- Captured Feralas Sentinel
(470125,41460,1,400,484,1,169,-5435,-2421,90.24,0,120,0,0), -- Captured Freewind Brave
(470126,47630,1,400,5590,1,169,-5667.067,-1900.933,88.14,0,180,6,1), -- Twilight Jailer
(470127,47630,1,400,5590,1,169,-5610.067,-1779.133,86.63,1.7,180,6,1), -- Twilight Jailer
(470128,47630,1,400,5590,1,169,-5612.467,-1664.533,89.06,3.4,180,6,1), -- Twilight Jailer
(470129,47630,1,400,5590,1,169,-5663.467,-1642.933,101.46,5.1,180,6,1), -- Twilight Jailer
(470130,47630,1,400,5590,1,169,-5673.667,-1663.333,98.18,0.52,180,6,1), -- Twilight Jailer
(470131,47630,1,400,5590,1,169,-5686.267,-1737.133,89.89,2.22,180,6,1), -- Twilight Jailer
(470132,47745,1,400,5589,1,169,-5802,-2640,89.11,1,120,0,0); -- Magatha Grimtotem
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270002 AND 270016;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270002,203009,1,400,5048,1,169,-6149.07,-3837.87,6.751,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270003,203009,1,400,5048,1,169,-6145.985,-3832.489,6.821,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270004,203009,1,400,5048,1,169,-6131.135,-3863.752,6.375,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270005,203009,1,400,5048,1,169,-6147.393,-3864.233,6.375,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270006,203009,1,400,5048,1,169,-6125.889,-3849.629,6.278,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270007,203009,1,400,5048,1,169,-6150.182,-3830.893,26.36,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270008,203009,1,400,5048,1,169,-6129.01,-3867.979,6.375,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270009,203009,1,400,5048,1,169,-6118.941,-3843.405,15.763,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270010,203009,1,400,5048,1,169,-6157.772,-3826.073,16.071,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270011,203009,1,400,5048,1,169,-6144.089,-3819.757,26.131,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270012,203009,1,400,5048,1,169,-6149.442,-3822.531,6.56,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270013,203009,1,400,5048,1,169,-6116.512,-3862.891,6.375,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270014,203009,1,400,5048,1,169,-6126.24,-3824.334,15.333,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270015,203009,1,400,5048,1,169,-6170.156,-3831.319,19.034,0,0,1,60,100,1), -- Pirate Accuracy Increasing Fire
(270016,203009,1,400,5048,1,169,-6126.881,-3875.144,6.348,0,0,1,60,100,1); -- Pirate Accuracy Increasing Fire
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=39898 AND `id` IN (0)) OR (`entryorguid`=40358 AND `id` IN (0)) OR (`entryorguid`=40726 AND `id` IN (0)) OR (`entryorguid`=40727 AND `id` IN (0)) OR (`entryorguid`=40958 AND `id` IN (0)) OR (`entryorguid`=41463 AND `id` IN (0)) OR (`entryorguid`=41460 AND `id` IN (0)) OR (`entryorguid`=47423 AND `id` IN (0)) OR (`entryorguid`=47424 AND `id` IN (0)) OR (`entryorguid`=47425 AND `id` IN (0)) OR (`entryorguid`=47426 AND `id` IN (0)) OR (`entryorguid`=47446 AND `id` IN (0,1)) OR (`entryorguid`=47481 AND `id` IN (0,1)) OR (`entryorguid`=47486 AND `id` IN (0,1)) OR (`entryorguid`=47718 AND `id` IN (0)) OR (`entryorguid`=41131 AND `id` IN (4)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39898,0,0,0,64,0,100,0,0,0,0,0,0,33,39897,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shyn - On gossip hello - quest credit 39897'),
(40358,0,0,0,64,0,100,0,0,0,0,0,0,33,39897,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dyslix Silvergrub - On gossip hello - quest credit 39897'),
(40726,0,0,0,64,0,100,0,0,0,0,0,0,33,40726,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mazzer Stripscrew - On gossip hello - quest credit 40726'),
(40727,0,0,0,64,0,100,0,0,0,0,0,0,33,40727,0,0,0,0,0,7,0,0,0,0,0,0,0,'Griznak - On gossip hello - quest credit 40727'),
(40958,0,0,0,6,0,100,0,0,0,0,0,0,12,41058,1,120000,0,0,0,1,0,0,0,0,0,0,0,'Tony Two-Tusk - On death - summon Spirit of Tony Two-Tusk'),
(41463,0,0,0,64,0,100,0,0,0,0,0,0,134,77583,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captured Feralas Sentinel - On click - rescue spell of the quest'),
(41460,0,0,0,64,0,100,0,0,0,0,0,0,134,77584,2,0,0,0,0,7,0,0,0,0,0,0,0,'Captured Freewind Brave - On click - rescue spell of the quest'),
(47423,0,0,0,8,0,100,0,88452,0,0,0,0,33,47423,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Freezing the Pipes" Bunny 1 - On spell 88452 hit - quest credit 47423'),
(47424,0,0,0,8,0,100,0,88452,0,0,0,0,33,47424,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Freezing the Pipes" Bunny 2 - On spell 88452 hit - quest credit 47424'),
(47425,0,0,0,8,0,100,0,88452,0,0,0,0,33,47425,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Freezing the Pipes" Bunny 3 - On spell 88452 hit - quest credit 47425'),
(47426,0,0,0,8,0,100,0,88452,0,0,0,0,33,47426,0,0,0,0,0,7,0,0,0,0,0,0,0,'"Freezing the Pipes" Bunny 4 - On spell 88452 hit - quest credit 47426'),
(47446,0,0,1,64,0,100,0,0,0,0,0,0,33,47446,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dead Employee - On gossip hello - quest credit 47446'),
(47446,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dead Employee - On gossip hello - despawn'),
(47481,0,0,1,64,0,100,0,0,0,0,0,0,33,47481,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highperch Prideling - On gossip hello - quest credit 47481'),
(47481,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Highperch Prideling - On gossip hello - despawn'),
(47486,0,0,0,64,0,100,0,0,0,0,0,0,33,47486,0,0,0,0,0,7,0,0,0,0,0,0,0,'Heartrazor - On gossip hello - quest credit 47486'),
(47486,0,1,0,64,0,100,0,0,0,0,0,0,33,47503,0,0,0,0,0,7,0,0,0,0,0,0,0,'Heartrazor - On gossip hello - quest credit 47503'),
(47718,0,0,0,64,0,100,0,0,0,0,0,0,33,47718,0,0,0,0,0,7,0,0,0,0,0,0,0,'Magatha Grimtotem - On gossip hello - quest credit 47718'),
(41131,0,4,0,8,0,100,0,76873,0,0,0,0,33,41130,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mad Magus Tirth - On spell 76873 hit - quest credit 41130');
DELETE FROM `creature_loot_template` WHERE (`Item`=55808 AND `Entry` IN (41199)) OR (`Item`=55807 AND `Entry` IN (41196)) OR (`Item`=55226 AND `Entry` IN (48130,48131,48137,41100,41099,48155));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(41199,55808,100,1,1,0,1,1,'Trackmaster Zherin - 호드의 제안서'),
(41196,55807,100,1,1,0,1,1,'Kravel Koalbeard - 얼라이언스의 제안서'),
(48130,55226,100,1,1,0,1,1,'Scorpid Cliffcrawler - 생물 시체'),
(48131,55226,100,1,1,0,1,1,'Needlespine Cobra - 생물 시체'),
(48137,55226,100,1,1,0,1,1,'Monstrous Macaw - 생물 시체'),
(41100,55226,100,1,1,0,1,1,'Scorpid Reaver - 생물 시체'),
(41099,55226,100,1,1,0,1,1,'Saltstone Crystalhide - 생물 시체'),
(48155,55226,100,1,1,0,1,1,'Saltspray Gull - 생물 시체');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=88452 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,88452,0,0,31,0,3,47423,0,0,'Spell 88452 - target "Freezing the Pipes" Bunny 1'),
(13,1,88452,0,1,31,0,3,47424,0,0,'Spell 88452 - target "Freezing the Pipes" Bunny 2'),
(13,1,88452,0,2,31,0,3,47425,0,0,'Spell 88452 - target "Freezing the Pipes" Bunny 3'),
(13,1,88452,0,3,31,0,3,47426,0,0,'Spell 88452 - target "Freezing the Pipes" Bunny 4');

-- ---------------------------------------------------------------------------
-- Darkshore (zone 148, Alliance), loremaster needs 90 quests: missing characters, item sources and quest credits.
-- achievements: 4928
-- ---------------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=195006;
DELETE FROM `event_scripts` WHERE `id`=25433 AND `command`=10 AND `datalong`=34485;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (25433,1,10,34485,300000,0,4601,402,19.19,0);
DELETE FROM `event_scripts` WHERE `id`=21674 AND `command`=10 AND `datalong`=34331;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (21674,1,10,34331,300000,0,4811,103,42.19,0);
DELETE FROM `event_scripts` WHERE `id`=21678 AND `command`=8 AND `datalong`=34349;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (21678,1,8,34349,0,0,0,0,0,0);
DELETE FROM `creature_queststarter` WHERE `id`=32912 AND `quest`=26379;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (32912,26379);
DELETE FROM `creature_queststarter` WHERE `id`=32912 AND `quest`=26379;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (32912,26379);
DELETE FROM `creature_questender` WHERE `id`=33107 AND `quest`=26379;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (33107,26379);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (33056,33093,32911,33095,33094,32975,33024,34367,34410,34396,34411);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (33093,32911,33095,33094,32975,33024,34306);
UPDATE `creature_template` SET `lootid`=33313 WHERE `entry` IN (33313);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (34410,34411);
DELETE FROM `creature` WHERE `guid` BETWEEN 470133 AND 470144;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470133,33093,1,148,452,1,169,7366,135,11.73,0,120,0,0), -- Cerellean Whiteclaw
(470134,32911,1,148,452,1,169,7456,165,2.84,0,120,0,0), -- Gershala Nightwhisper
(470135,33095,1,148,452,1,169,7296,243,-1.46,0,120,0,0), -- Shaldyn
(470136,33094,1,148,452,1,169,7439,106,0.43,0,120,0,0), -- Volcor
(470137,32959,1,148,4659,1,169,7384,-224,8.8,3,120,0,0), -- Cerellean Whiteclaw
(470138,33166,1,148,2077,1,169,5768,-164,13.87,0,120,0,0), -- Thessera
(470139,34398,1,148,2077,1,169,5839,-221,1.42,0,120,0,0), -- Nightmare Guardian
(470140,34410,1,148,449,1,169,4567,406,20.36,0,120,0,0), -- Darkshore Intelligence Credit 1
(470141,34422,1,148,448,1,169,4988,91,53.13,4,120,0,0), -- Malfurion Stormrage
(470142,34422,1,148,5312,1,169,4571,871,31.22,0,120,0,0), -- Malfurion Stormrage
(470143,34411,1,148,449,1,169,4534,428,21.46,0,120,0,0); -- Darkshore Intelligence Credit 2
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=33056 AND `id` IN (0,1)) OR (`entryorguid`=33093 AND `id` IN (0,1)) OR (`entryorguid`=32911 AND `id` IN (0,1)) OR (`entryorguid`=33095 AND `id` IN (0,1)) OR (`entryorguid`=33094 AND `id` IN (0,1)) OR (`entryorguid`=32890 AND `id` IN (1,2)) OR (`entryorguid`=32975 AND `id` IN (0)) OR (`entryorguid`=33024 AND `id` IN (0,1)) OR (`entryorguid`=34009 AND `id` IN (1)) OR (`entryorguid`=34367 AND `id` IN (0)) OR (`entryorguid`=34306 AND `id` IN (1)) OR (`entryorguid`=34410 AND `id` IN (0)) OR (`entryorguid`=34423 AND `id` IN (5,6,7,8)) OR (`entryorguid`=2165 AND `id` IN (2)) OR (`entryorguid`=2237 AND `id` IN (2)) OR (`entryorguid`=34396 AND `id` IN (0)) OR (`entryorguid`=33127 AND `id` IN (1)) OR (`entryorguid`=34411 AND `id` IN (0)) OR (`entryorguid`=34415 AND `id` IN (3)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=195006 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33056,0,0,1,8,0,100,0,62624,0,0,0,0,33,33056,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shatterspear Supplies Credit Bunny - On spell 62624 hit - quest credit 33056'),
(33056,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shatterspear Supplies Credit Bunny - On spell hit - despawn'),
(33093,0,0,1,64,0,100,0,0,0,0,0,0,33,33093,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cerellean Whiteclaw - On gossip hello - quest credit 33093'),
(33093,0,1,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cerellean Whiteclaw - On gossip hello - despawn'),
(32911,0,0,1,64,0,100,0,0,0,0,0,0,33,32911,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gershala Nightwhisper - On gossip hello - quest credit 32911'),
(32911,0,1,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gershala Nightwhisper - On gossip hello - despawn'),
(33095,0,0,1,64,0,100,0,0,0,0,0,0,33,33095,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shaldyn - On gossip hello - quest credit 33095'),
(33095,0,1,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Shaldyn - On gossip hello - despawn'),
(33094,0,0,1,64,0,100,0,0,0,0,0,0,33,33094,0,0,0,0,0,7,0,0,0,0,0,0,0,'Volcor - On gossip hello - quest credit 33094'),
(33094,0,1,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Volcor - On gossip hello - despawn'),
(32890,0,1,2,8,0,100,0,62517,0,0,0,0,33,32937,0,0,0,0,0,7,0,0,0,0,0,0,0,'Enraged Tidal Spirit - On spell 62517 hit - quest credit 32937'),
(32890,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Enraged Tidal Spirit - On spell hit - despawn'),
(32975,0,0,0,64,0,100,0,0,0,0,0,0,56,44911,1,0,0,0,0,7,0,0,0,0,0,0,0,'Decomposing Thistle Bear - On click - add item 44911'),
(33024,0,0,1,64,0,100,0,0,0,0,0,0,33,33024,0,0,0,0,0,7,0,0,0,0,0,0,0,'Uncorrupted Thistle Bear - On gossip hello - quest credit 33024'),
(33024,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Uncorrupted Thistle Bear - On gossip hello - despawn'),
(195006,1,0,0,64,0,100,0,0,0,0,0,0,33,32852,0,0,0,0,0,7,0,0,0,0,0,0,0,'Decoy Bot Control Console - On use - quest credit 32852'),
(34009,0,1,0,54,0,100,0,0,0,0,0,0,33,34010,0,0,0,0,0,23,0,0,0,0,0,0,0,'Withered Ent - On summoned - quest credit 34010 for the summoner'),
(34367,0,0,0,54,0,100,0,0,0,0,0,0,33,34371,0,0,0,0,0,23,0,0,0,0,0,0,0,'Energized Soothing Totem - On summoned - quest credit 34371 for the summoner'),
(34306,0,1,0,64,0,100,0,0,0,0,0,0,56,46355,1,0,0,0,0,7,0,0,0,0,0,0,0,'Darkshore Wisp - On click - add item 46355'),
(34410,0,0,0,10,0,100,0,1,25,2000,2000,1,134,65449,2,0,0,0,0,7,0,0,0,0,0,0,0,'Darkshore Intelligence Credit 1 - On player within 25 yd - quest credit 34410'),
(34423,0,5,6,2,0,100,0,0,25,120000,120000,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warlord Wrathspine - At 25 % health - set friendly faction'),
(34423,0,6,7,61,0,100,0,0,0,0,0,0,24,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warlord Wrathspine - At low health - stop the fight'),
(34423,0,7,0,61,0,100,0,0,0,0,0,0,67,1,120000,120000,0,0,0,1,0,0,0,0,0,0,0,'Warlord Wrathspine - At low health - create timed event'),
(34423,0,8,0,59,0,100,0,1,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warlord Wrathspine - After 2 min - restore faction'),
(2165,0,2,0,8,0,100,0,65188,0,3000,3000,0,33,34373,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grizzled Thistle Bear - On spell 65188 hit - quest credit 34373'),
(2237,0,2,0,8,0,100,0,65188,0,3000,3000,0,33,34373,0,0,0,0,0,7,0,0,0,0,0,0,0,'Moonstalker Sire - On spell 65188 hit - quest credit 34373'),
(34396,0,0,0,8,0,100,0,65188,0,3000,3000,0,33,34373,0,0,0,0,0,7,0,0,0,0,0,0,0,'Whitetail Doe - On spell 65188 hit - quest credit 34373'),
(33127,0,1,0,8,0,100,0,65188,0,3000,3000,0,33,34373,0,0,0,0,0,7,0,0,0,0,0,0,0,'Moonstalker - On spell 65188 hit - quest credit 34373'),
(34411,0,0,0,10,0,100,0,1,20,2000,2000,1,134,65463,2,0,0,0,0,7,0,0,0,0,0,0,0,'Darkshore Intelligence Credit 2 - On player within 20 yd - quest credit 34411'),
(34415,0,3,0,6,0,100,0,0,0,0,0,0,134,94981,2,0,0,0,0,7,0,0,0,0,0,0,0,'Darkscale Priestess - On death - quest credit 51314');
DELETE FROM `creature_loot_template` WHERE (`Item`=44969 AND `Entry` IN (33127)) OR (`Item`=45027 AND `Entry` IN (33313)) OR (`Item`=45885 AND `Entry` IN (33978)) OR (`Item`=46695 AND `Entry` IN (34398));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(33127,44969,60,1,1,0,1,1,'Moonstalker - 달표범 수염'),
(33313,45027,60,1,1,0,1,1,'Mottled Doe - 점박이 암사슴 털뭉치'),
(33978,45885,60,1,1,0,1,1,'Hungry Thistle Bear - 엉겅퀴곰 모피'),
(34398,46695,100,1,1,0,1,1,'Nightmare Guardian - 에메랄드 두루마리');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=62624 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,62624,0,0,31,0,3,33056,0,0,'Spell 62624 - target Shatterspear Supplies Credit Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=64306 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,64306,0,0,31,0,3,33206,0,0,'Spell 64306 - target Darkscale Scout');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=34367 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,34367,0,0,29,1,24042,40,0,0,'Energized Soothing Totem - only near Generic Trigger LAB - OLD');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65449 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,65449,0,0,31,0,4,0,0,0,'Spell 65449 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65463 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,65463,0,0,31,0,4,0,0,0,'Spell 65463 - targets players');

-- ---------------------------------------------------------------------------
-- Ashenvale (zone 331, Horde), loremaster needs 62 quests: missing characters, item sources and quest credits.
-- achievements: 4976
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8582,33266,34329,34424,34138,34132);
UPDATE `creature_template` SET `lootid`=33760 WHERE `entry` IN (33760);
UPDATE `creature_template` SET `lootid`=52161 WHERE `entry` IN (52161);
UPDATE `creature_template` SET `lootid`=883 WHERE `entry` IN (883);
DELETE FROM `creature` WHERE `guid` BETWEEN 470145 AND 470160;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470145,8582,1,17,1703,1,169,1237,-2251,92.04,1.2,120,0,0), -- Kadrak
(470146,33837,1,331,431,1,169,2285,-2545,98.43,3,120,0,0), -- Kadrak
(470147,34206,1,331,437,1,169,2447,-3537,92.17,0,120,0,0), -- Kaldorei Assassin
(470148,33889,1,331,430,1,169,2610,-3061,156.34,0,120,0,0), -- Krokk
(470149,34512,1,331,4690,1,169,2501,-1304,135.13,0,120,0,0), -- Stikwad
(470150,33302,1,331,422,1,169,1425,-2000,96.39,0,120,0,0), -- Captain Elendilad
(470151,34603,1,331,4715,1,169,2176.333,-902.178,96.44,0,180,6,1), -- Ashenvale Assassin
(470152,34603,1,331,420,1,169,2200.333,-891.978,97.37,1.7,180,6,1), -- Ashenvale Assassin
(470153,34603,1,331,420,1,169,2225.533,-872.178,99.3,3.4,180,6,1), -- Ashenvale Assassin
(470154,34603,1,331,420,1,169,2233.333,-851.778,101.96,5.1,180,6,1), -- Ashenvale Assassin
(470155,34603,1,331,1276,1,169,2226.733,-587.178,104.03,0.52,180,6,1), -- Ashenvale Assassin
(470156,34603,1,331,1276,1,169,2091.133,-568.578,103.36,2.22,180,6,1), -- Ashenvale Assassin
(470157,34603,1,331,1276,1,169,2020.333,-585.978,101.66,3.92,180,6,1), -- Ashenvale Assassin
(470158,34603,1,331,1276,1,169,2005.333,-682.578,101.6,5.62,180,6,1), -- Ashenvale Assassin
(470159,34603,1,331,1276,1,169,2047.933,-802.578,100.07,1.04,180,6,1), -- Ashenvale Assassin
(470160,33977,1,331,433,1,169,2457,-2463,180.17,2,120,0,0); -- Durak
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270017 AND 270039;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270017,194566,1,331,433,1,169,2491.28,-2497.34,111.647,0,0,1,60,100,1), -- Fresh Rubble
(270018,194566,1,331,2457,1,169,2480.555,-2513.879,109.597,0,0,1,60,100,1), -- Fresh Rubble
(270019,194566,1,331,433,1,169,2490.435,-2487.652,114.123,0,0,1,60,100,1), -- Fresh Rubble
(270020,194566,1,331,2457,1,169,2471.297,-2524.713,110.476,0,0,1,60,100,1), -- Fresh Rubble
(270021,194566,1,331,2457,1,169,2497.391,-2522.239,109.439,0,0,1,60,100,1), -- Fresh Rubble
(270022,194566,1,331,2457,1,169,2453.728,-2505.183,109.812,0,0,1,60,100,1), -- Fresh Rubble
(270023,194566,1,331,433,1,169,2479.74,-2470.609,109.512,0,0,1,60,100,1), -- Fresh Rubble
(270024,194566,1,331,433,1,169,2459.429,-2481.075,114.544,0,0,1,60,100,1), -- Fresh Rubble
(270025,194566,1,331,2457,1,169,2514.368,-2516.133,109.037,0,0,1,60,100,1), -- Fresh Rubble
(270026,194566,1,331,433,1,169,2439.571,-2490.537,109.003,0,0,1,60,100,1), -- Fresh Rubble
(270027,194566,1,331,433,1,169,2501.488,-2463.991,107.229,0,0,1,60,100,1), -- Fresh Rubble
(270028,194566,1,331,2457,1,169,2434.268,-2501.131,109.85,0,0,1,60,100,1), -- Fresh Rubble
(270029,194566,1,331,431,1,169,2431.57,-2517.664,109.83,0,0,1,60,100,1), -- Fresh Rubble
(270030,194566,1,331,2457,1,169,2531.784,-2502.849,109.01,0,0,1,60,100,1), -- Fresh Rubble
(270031,194612,1,331,430,1,169,2780.444,-3000.089,152.25,0,0,1,60,100,1), -- Ritual Gem
(270032,194612,1,331,429,1,169,2880.044,-2893.889,201.48,1.7,0.75128,0.65998,60,100,1), -- Ritual Gem
(270033,194612,1,331,429,1,169,2905.244,-2851.889,209.34,3.4,0.99166,-0.12884,60,100,1), -- Ritual Gem
(270034,194612,1,331,429,1,169,2908.244,-2844.089,209.13,5.1,0.55768,-0.83005,60,100,1), -- Ritual Gem
(270035,194612,1,331,429,1,169,2906.444,-2817.689,208.18,0.52,0.25708,0.96639,60,100,1), -- Ritual Gem
(270036,194612,1,331,429,1,169,2880.644,-2820.089,204.78,2.22,0.8957,0.44466,60,100,1), -- Ritual Gem
(270037,194612,1,331,430,1,169,2784.644,-2883.089,151.37,3.92,0.92521,-0.37945,60,100,1), -- Ritual Gem
(270038,194612,1,331,430,1,169,2766.644,-2906.489,148.54,5.62,0.32555,-0.94553,60,100,1), -- Ritual Gem
(270039,194612,1,331,430,1,169,2757.644,-2931.689,143.71,1.04,0.49688,0.86782,60,100,1); -- Ritual Gem
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=8582 AND `id` IN (0)) OR (`entryorguid`=33266 AND `id` IN (0,1)) OR (`entryorguid`=34295 AND `id` IN (4)) OR (`entryorguid`=34329 AND `id` IN (0)) OR (`entryorguid`=34424 AND `id` IN (0)) OR (`entryorguid`=34138 AND `id` IN (0)) OR (`entryorguid`=6087 AND `id` IN (1)) OR (`entryorguid`=34132 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8582,0,0,0,64,0,100,0,0,0,0,0,0,134,62890,2,0,0,0,0,7,0,0,0,0,0,0,0,'Kadrak - On gossip hello - quest credit 33374'),
(33266,0,0,1,8,0,100,0,62644,0,0,0,0,33,33266,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - On spell 62644 hit - quest credit 33266'),
(33266,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - On spell hit - despawn'),
(34295,0,4,0,6,0,100,0,0,0,0,0,0,33,34333,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lord Magmathar - On death - quest credit 34333'),
(34329,0,0,0,10,0,100,0,1,8,2000,2000,1,33,34329,0,0,0,0,0,7,0,0,0,0,0,0,0,'Zoram''gar Lighthouse Bunny - On player within 8 yd - quest credit 34329'),
(34424,0,0,0,8,0,100,0,65433,0,0,0,0,33,34424,0,0,0,0,0,7,0,0,0,0,0,0,0,'Broken-down Wagon Bunny - On spell 65433 hit - quest credit 34424'),
(34138,0,0,0,8,0,100,0,64605,0,3000,3000,0,33,34138,0,0,0,0,0,7,0,0,0,0,0,0,0,'Ashenvale Oak Bunny - On spell 64605 hit - quest credit 34138'),
(6087,0,1,0,6,0,100,0,0,0,0,0,0,134,65530,2,0,0,0,0,7,0,0,0,0,0,0,0,'Astranaar Sentinel - On death - quest credit 34494'),
(34132,0,0,0,6,0,100,0,0,0,0,0,0,134,65537,2,0,0,0,0,7,0,0,0,0,0,0,0,'Astranaar Thrower - On death - quest credit 34492');
DELETE FROM `creature_loot_template` WHERE (`Item`=60638 AND `Entry` IN (33760)) OR (`Item`=46147 AND `Entry` IN (34206)) OR (`Item`=46741 AND `Entry` IN (12921,3750,3743,52161)) OR (`Item`=45477 AND `Entry` IN (17300)) OR (`Item`=45476 AND `Entry` IN (6072)) OR (`Item`=45071 AND `Entry` IN (3928)) OR (`Item`=46392 AND `Entry` IN (883,3816));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(33760,60638,100,1,1,0,1,1,'Durak - 듀락의 머리장식'),
(34206,46147,100,1,1,0,1,1,'Kaldorei Assassin - 칼도레이 암살자의 머리카락'),
(12921,46741,60,1,1,0,1,1,'Enraged Foulweald - 펄볼그 귀'),
(3750,46741,60,1,1,0,1,1,'Foulweald Totemic - 펄볼그 귀'),
(3743,46741,60,1,1,0,1,1,'Foulweald Warrior - 펄볼그 귀'),
(52161,46741,60,1,1,0,1,1,'Foulweald Pathfinder - 펄볼그 귀'),
(17300,45477,100,1,1,0,1,1,'Gorgannon - 고르간논의 불타는 칼날'),
(6072,45476,100,1,1,0,1,1,'Diathorus the Seeker - 수색자의 지옥창'),
(3928,45071,60,1,1,0,1,1,'Rotting Slime - 천연 기름'),
(883,46392,60,1,1,0,1,1,'Deer - 사슴 고기 스테이크'),
(3816,46392,60,1,1,0,1,1,'Wild Buck - 사슴 고기 스테이크');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65433 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,65433,0,0,31,0,3,34424,0,0,'Spell 65433 - target Broken-down Wagon Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=64605 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,64605,0,0,31,0,3,34138,0,0,'Spell 64605 - target Ashenvale Oak Bunny');

-- ---------------------------------------------------------------------------
-- The Cape of Stranglethorn (zone 5287), loremaster needs 60 quests: missing item sources, vendors, objects, enemies and quest credits.
-- achievements: 4905
-- ---------------------------------------------------------------------------
DELETE FROM `npc_vendor` WHERE `entry`=2664 AND `item`=59036;
INSERT INTO `npc_vendor` (`entry`,`slot`,`item`,`maxcount`,`incrtime`,`ExtendedCost`,`type`,`PlayerConditionID`) VALUES (2664,0,59036,0,0,0,1,0);
DELETE FROM `npc_vendor` WHERE `entry`=2491 AND `item`=59037;
INSERT INTO `npc_vendor` (`entry`,`slot`,`item`,`maxcount`,`incrtime`,`ExtendedCost`,`type`,`PlayerConditionID`) VALUES (2491,0,59037,0,0,0,1,0);
DELETE FROM `npc_vendor` WHERE `entry`=2663 AND `item`=59148;
INSERT INTO `npc_vendor` (`entry`,`slot`,`item`,`maxcount`,`incrtime`,`ExtendedCost`,`type`,`PlayerConditionID`) VALUES (2663,0,59148,0,0,0,1,0);
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204454;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204455;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204456;
DELETE FROM `phase_area` WHERE `AreaId`=35 AND `PhaseId` IN (169,424);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (35,169,'Booty Bay - Bloodsail attack - Default phase'),(35,424,'Booty Bay - Bloodsail attack');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43110,43203,43204,43205,43661);
UPDATE `creature_template` SET `npcflag`=`npcflag`|128 WHERE `entry` IN (2491);
DELETE FROM `creature` WHERE `guid` BETWEEN 470161 AND 470194;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470161,43553,0,5339,297,1,169,-14630.667,-382.067,8.21,0,180,6,1), -- Ninja
(470162,43553,0,5339,297,1,169,-14598.267,-365.867,7.91,1.7,180,6,1), -- Ninja
(470163,43553,0,5339,297,1,169,-14594.067,-340.067,8.71,3.4,180,6,1), -- Ninja
(470164,43553,0,5339,297,1,169,-14578.467,-231.467,13.47,5.1,180,6,1), -- Ninja
(470165,43553,0,5339,297,1,169,-14706.267,-185.267,7.78,0.52,180,6,1), -- Ninja
(470166,43553,0,5339,297,1,169,-14733.267,-202.667,5.95,2.22,180,6,1), -- Ninja
(470167,43553,0,5339,297,1,169,-14741.067,-211.667,5.4,3.92,180,6,1), -- Ninja
(470168,43553,0,5339,297,1,169,-14759.667,-250.067,5.54,5.62,180,6,1), -- Ninja
(470169,43553,0,5339,297,1,169,-14782.467,-299.867,25.692,1.04,180,6,1), -- Ninja
(470170,43553,0,5339,297,1,169,-14775.267,-338.267,11.52,2.74,180,6,1), -- Ninja
(470171,43553,0,5339,297,1,169,-14737.467,-374.267,8.24,4.44,180,6,1), -- Ninja
(470172,43553,0,5339,297,1,169,-14699.067,-378.467,9.13,6.14,180,6,1), -- Ninja
(470173,43716,0,5339,35,1,424,-14425.2,456.51,15.522,0,180,0,0), -- Brashtide Raider
(470174,43716,0,5339,35,1,424,-14421.275,438.467,9.859,0,180,0,0), -- Brashtide Raider
(470175,43716,0,5339,35,1,424,-14366.025,424.897,7.543,0,180,0,0), -- Brashtide Raider
(470176,43716,0,5339,35,1,424,-14342.483,451.743,7.734,0,180,0,0), -- Brashtide Raider
(470177,43716,0,5339,35,1,424,-14392.869,414.512,22.928,0,180,0,0), -- Brashtide Raider
(470178,43716,0,5339,35,1,424,-14435.812,461.736,4.077,0,180,0,0), -- Brashtide Raider
(470179,43716,0,5339,35,1,424,-14424.12,426.599,21.953,0,180,0,0), -- Brashtide Raider
(470180,43716,0,5339,35,1,424,-14406.321,408.82,27.92,0,180,0,0), -- Brashtide Raider
(470181,43716,0,5339,35,1,424,-14440.022,481.822,15.373,0,180,0,0), -- Brashtide Raider
(470182,43716,0,5339,35,1,424,-14440.849,437.159,20.609,0,180,0,0), -- Brashtide Raider
(470183,43716,0,5339,35,1,424,-14447.452,446.771,20.573,0,180,0,0), -- Brashtide Raider
(470184,43716,0,5339,35,1,424,-14415.202,520.831,5.205,0,180,0,0), -- Brashtide Raider
(470185,43726,0,5339,35,1,424,-14429.2,456.513,15.522,0,180,0,0), -- Bloodsail Corsair
(470186,43726,0,5339,35,1,424,-14418.327,435.763,9.859,0,180,0,0), -- Bloodsail Corsair
(470187,43726,0,5339,35,1,424,-14366.372,428.882,7.543,0,180,0,0), -- Bloodsail Corsair
(470188,43726,0,5339,35,1,424,-14344.919,448.571,7.734,0,180,0,0), -- Bloodsail Corsair
(470189,43726,0,5339,35,1,424,-14388.93,415.207,22.928,0,180,0,0), -- Bloodsail Corsair
(470190,43726,0,5339,35,1,424,-14439.186,463.885,4.077,0,180,0,0), -- Bloodsail Corsair
(470191,43726,0,5339,35,1,424,-14400.083,411.106,8.035,0,180,0,0), -- Bloodsail Corsair
(470192,43726,0,5339,35,1,424,-14422.676,426.442,21.953,0,180,0,0), -- Bloodsail Corsair
(470193,43726,0,5339,35,1,424,-14441.78,452.865,3.8,0,180,0,0), -- Bloodsail Corsair
(470194,43726,0,5339,35,1,424,-14430.352,429.184,15.662,0,180,0,0); -- Bloodsail Corsair
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270040 AND 270040;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270040,204587,0,5339,35,1,169,-14334,430,7.6,0,0,1,30,100,1); -- Narkk's Handbombs
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=43110 AND `id` IN (0,1,2)) OR (`entryorguid`=43203 AND `id` IN (0)) OR (`entryorguid`=43204 AND `id` IN (0)) OR (`entryorguid`=43205 AND `id` IN (0)) OR (`entryorguid`=43659 AND `id` IN (2)) OR (`entryorguid`=43660 AND `id` IN (2)) OR (`entryorguid`=43661 AND `id` IN (0)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=204454 AND `id` IN (0)) OR (`entryorguid`=204455 AND `id` IN (0)) OR (`entryorguid`=204456 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43110,0,0,1,54,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Gurubashi Arena Challenger - On summoned - set hostile faction'),
(43110,0,1,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Gurubashi Arena Challenger - On summoned - attack the summoner'),
(43110,0,2,0,6,0,100,0,0,0,0,0,0,33,43120,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gurubashi Arena Challenger - On death - quest credit 43120'),
(43203,0,0,0,64,0,100,0,0,0,0,0,0,33,43203,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gmurgl - On gossip hello - quest credit 43203'),
(43204,0,0,0,64,0,100,0,0,0,0,0,0,33,43204,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgus - On gossip hello - quest credit 43204'),
(43205,0,0,0,64,0,100,0,0,0,0,0,0,33,43205,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captain Bartholomew Softbeard - On gossip hello - quest credit 43205'),
(43659,0,2,0,64,0,100,0,0,0,0,0,0,33,43666,0,0,0,0,0,7,0,0,0,0,0,0,0,'Long John Copper - On gossip hello - quest credit 43666'),
(43660,0,2,0,64,0,100,0,0,0,0,0,0,33,43667,0,0,0,0,0,7,0,0,0,0,0,0,0,'Enormous Shawn Stooker - On gossip hello - quest credit 43667'),
(43661,0,0,0,64,0,100,0,0,0,0,0,0,33,43668,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wailing Mary Smitts - On gossip hello - quest credit 43668'),
(204454,1,0,0,64,0,100,0,0,0,0,0,0,33,43623,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grog Barrel - On use - quest credit 43623'),
(204455,1,0,0,64,0,100,0,0,0,0,0,0,33,43631,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gunpowder Barrel - On use - quest credit 43631'),
(204456,1,0,0,64,0,100,0,0,0,0,0,0,33,43632,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cannonball Crate - On use - quest credit 43632');
DELETE FROM `creature_loot_template` WHERE (`Item`=58812 AND `Entry` IN (681,682,772,1085)) OR (`Item`=58813 AND `Entry` IN (1713)) OR (`Item`=58880 AND `Entry` IN (1551,1550)) OR (`Item`=58901 AND `Entry` IN (1489,1490,1491,2535));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(681,58812,100,1,1,0,1,1,'Young Stranglethorn Tiger - 부드러운 암호랑이 모피'),
(682,58812,100,1,1,0,1,1,'Stranglethorn Tiger - 부드러운 암호랑이 모피'),
(772,58812,100,1,1,0,1,1,'Stranglethorn Tigress - 부드러운 암호랑이 모피'),
(1085,58812,100,1,1,0,1,1,'Elder Stranglethorn Tiger - 부드러운 암호랑이 모피'),
(1713,58813,70,1,1,0,1,1,'Elder Shadowmaw Panther - 보들보들한 표범 모피'),
(1551,58880,50,1,1,0,1,1,'Ironjaw Basilisk - 새시의 비밀 재료'),
(1550,58880,50,1,1,0,1,1,'Thrashtail Basilisk - 새시의 비밀 재료'),
(1489,58901,30,1,1,0,1,1,'Zanzil Hunter - 잔질의 조제식'),
(1490,58901,30,1,1,0,1,1,'Zanzil Witch Doctor - 잔질의 조제식'),
(1491,58901,30,1,1,0,1,1,'Zanzil Naga - 잔질의 조제식'),
(2535,58901,30,1,1,0,1,1,'Maury "Club Foot" Wilkins - 잔질의 조제식');
DELETE FROM `gameobject_loot_template` WHERE (`Item`=59145 AND `Entry` IN (1853));
INSERT INTO `gameobject_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(1853,59145,100,1,1,0,1,1,'Bloodsail Orders - 붉은해적단 명령서');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=2664 AND `SourceEntry`=59036;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(23,2664,59036,0,0,9,0,26600,0,0,0,'Kelsey Yance - sells 5등급 고기 상자 during quest 26600');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=2491 AND `SourceEntry`=59037;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(23,2491,59037,0,0,9,0,26600,0,0,0,'Whiskey Slim - sells 퍼플리버보스 포트 포도주 상자 during quest 26600');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=2663 AND `SourceEntry`=59148;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(23,2663,59148,0,0,9,0,26630,0,0,0,'Narkk - sells 특대 해적 모자 during quest 26630');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=424 AND `SourceEntry`=35;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(26,424,35,0,0,47,0,26699,8,0,0,'Booty Bay - Bloodsail attack - quest 26699'),
(26,424,35,0,1,47,0,26700,8,0,0,'Booty Bay - Bloodsail attack - quest 26700');

-- ---------------------------------------------------------------------------
-- Desolace (zone 405), loremaster needs 55 quests: missing characters, item sources and quest credits.
-- achievements: 4930
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=22225 AND `command`=10 AND `datalong`=35647;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (22225,1,10,35647,300000,0,-347,1763,122.29,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (36141,35581,35381,51139,35367,35366,35363,36227,90);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~33554432 WHERE `entry` IN (35591);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (35367,35366);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (36227);
DELETE FROM `creature` WHERE `guid` BETWEEN 470195 AND 470200;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470195,36410,1,405,2404,1,169,174,1795,86.33,3,120,0,0), -- Officer Jankie
(470196,36163,1,405,4797,1,169,-880,957,94.11,2,120,0,0), -- Khan Kammah
(470197,36206,1,405,598,1,169,-1741,3316,0,0,300,0,0), -- Blubbergut
(470198,35367,1,405,603,1,169,-237,717,90.64,0,120,0,0), -- Elune Temple Bunny
(470199,35366,1,405,603,1,169,-96,792,125.28,0,120,0,0), -- Elune Sanctuary Bunny
(470200,36398,1,405,604,1,169,-1567,984,90.44,1,120,0,0); -- Khan Leh'Prah
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=35773 AND `id` IN (2)) OR (`entryorguid`=36141 AND `id` IN (0)) OR (`entryorguid`=35581 AND `id` IN (0)) OR (`entryorguid`=35381 AND `id` IN (0)) OR (`entryorguid`=51139 AND `id` IN (0)) OR (`entryorguid`=35367 AND `id` IN (0)) OR (`entryorguid`=35366 AND `id` IN (0)) OR (`entryorguid`=35363 AND `id` IN (0)) OR (`entryorguid`=36227 AND `id` IN (0)) OR (`entryorguid`=35606 AND `id` IN (4)) OR (`entryorguid`=35605 AND `id` IN (3)) OR (`entryorguid`=90 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35773,0,2,0,64,0,100,0,0,0,0,0,0,33,35779,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cenarion Researcher Korrah - On gossip hello - quest credit 35779'),
(36141,0,0,0,10,0,100,0,1,12,2000,2000,1,134,68414,2,0,0,0,0,7,0,0,0,0,0,0,0,'Spear of Kolkar Bunny - On player within 12 yd - quest credit 36142'),
(35581,0,0,0,8,0,100,0,67733,0,0,0,0,33,35581,0,0,0,0,0,7,0,0,0,0,0,0,0,'Elune''s Brazier Bunny - On spell 67733 hit - quest credit 35581'),
(35381,0,0,0,8,0,100,0,67402,0,0,0,0,33,35381,0,0,0,0,0,7,0,0,0,0,0,0,0,'Cup of Elune Bunny - On spell 67402 hit - quest credit 35381'),
(51139,0,0,0,54,0,100,0,0,0,0,0,0,33,35751,0,0,0,0,0,23,0,0,0,0,0,0,0,'Swoop Egg - On summoned - quest credit 35751 for the summoner'),
(35367,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67343,2,0,0,0,0,7,0,0,0,0,0,0,0,'Elune Temple Bunny - On player within 15 yd - quest credit 35367'),
(35366,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67344,2,0,0,0,0,7,0,0,0,0,0,0,0,'Elune Sanctuary Bunny - On player within 15 yd - quest credit 35366'),
(35363,0,0,0,10,0,100,0,1,15,2000,2000,1,134,67342,2,0,0,0,0,7,0,0,0,0,0,0,0,'Elune Cathedral Bunny - On player within 15 yd - quest credit 35363'),
(36227,0,0,0,64,0,100,0,0,0,0,0,0,33,36232,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grimfeather - On gossip hello - quest credit 36232'),
(35606,0,4,0,6,0,100,0,0,0,0,0,0,134,68570,2,0,0,0,0,7,0,0,0,0,0,0,0,'Slitherblade Siren - On death - quest credit 36228'),
(35605,0,3,0,6,0,100,0,0,0,0,0,0,33,36229,0,0,0,0,0,7,0,0,0,0,0,0,0,'Slitherblade Invader - On death - quest credit 36229'),
(90,0,0,0,6,0,100,0,0,0,0,0,0,33,36230,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sea Giant - On death - quest credit 36230');
DELETE FROM `creature_loot_template` WHERE (`Item`=38567 AND `Entry` IN (4654,4655,4656,4659,4658,4657)) OR (`Item`=49195 AND `Entry` IN (4700,4701,4702)) OR (`Item`=48857 AND `Entry` IN (4670,4671,4672,4673,4674,4675)) OR (`Item`=49008 AND `Entry` IN (4663,4664,4665,4666,4667)) OR (`Item`=49010 AND `Entry` IN (4663,4664,4665,4666)) OR (`Item`=49203 AND `Entry` IN (4663,4664,4665,4666)) OR (`Item`=49220 AND `Entry` IN (35591)) OR (`Item`=49026 AND `Entry` IN (4696,4697,4699)) OR (`Item`=49030 AND `Entry` IN (4728)) OR (`Item`=49032 AND `Entry` IN (4692)) OR (`Item`=49222 AND `Entry` IN (11563,11562,12347)) OR (`Item`=49056 AND `Entry` IN (4711)) OR (`Item`=49058 AND `Entry` IN (4712)) OR (`Item`=49060 AND `Entry` IN (4713));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(4654,38567,15,0,1,0,1,1,'Maraudine Scout - 마라우돈 죄수 목록'),
(4655,38567,15,0,1,0,1,1,'Maraudine Wrangler - 마라우돈 죄수 목록'),
(4656,38567,15,0,1,0,1,1,'Maraudine Mauler - 마라우돈 죄수 목록'),
(4659,38567,15,0,1,0,1,1,'Maraudine Marauder - 마라우돈 죄수 목록'),
(4658,38567,15,0,1,0,1,1,'Maraudine Stormer - 마라우돈 죄수 목록'),
(4657,38567,15,0,1,0,1,1,'Maraudine Windchaser - 마라우돈 죄수 목록'),
(4700,49195,50,1,1,0,1,1,'Aged Kodo - 속이 빈 코도 뿔'),
(4701,49195,50,1,1,0,1,1,'Dying Kodo - 속이 빈 코도 뿔'),
(4702,49195,50,1,1,0,1,1,'Ancient Kodo - 속이 빈 코도 뿔'),
(4670,48857,60,1,1,0,1,1,'Hatefury Rogue - 사티로스 살덩이'),
(4671,48857,60,1,1,0,1,1,'Hatefury Trickster - 사티로스 살덩이'),
(4672,48857,60,1,1,0,1,1,'Hatefury Felsworn - 사티로스 살덩이'),
(4673,48857,60,1,1,0,1,1,'Hatefury Betrayer - 사티로스 살덩이'),
(4674,48857,60,1,1,0,1,1,'Hatefury Shadowstalker - 사티로스 살덩이'),
(4675,48857,60,1,1,0,1,1,'Hatefury Hellcaller - 사티로스 살덩이'),
(4663,49008,70,1,1,0,1,1,'Burning Blade Augur - 불타는 칼날단 귀걸이'),
(4664,49008,70,1,1,0,1,1,'Burning Blade Reaver - 불타는 칼날단 귀걸이'),
(4665,49008,70,1,1,0,1,1,'Burning Blade Adept - 불타는 칼날단 귀걸이'),
(4666,49008,70,1,1,0,1,1,'Burning Blade Felsworn - 불타는 칼날단 귀걸이'),
(4667,49008,70,1,1,0,1,1,'Burning Blade Shadowmage - 불타는 칼날단 귀걸이'),
(4663,49010,8,0,1,0,1,1,'Burning Blade Augur - 불타는 칼날단 귀걸이'),
(4664,49010,8,0,1,0,1,1,'Burning Blade Reaver - 불타는 칼날단 귀걸이'),
(4665,49010,8,0,1,0,1,1,'Burning Blade Adept - 불타는 칼날단 귀걸이'),
(4666,49010,8,0,1,0,1,1,'Burning Blade Felsworn - 불타는 칼날단 귀걸이'),
(4663,49203,8,0,1,0,1,1,'Burning Blade Augur - 불타는 칼날단 귀걸이'),
(4664,49203,8,0,1,0,1,1,'Burning Blade Reaver - 불타는 칼날단 귀걸이'),
(4665,49203,8,0,1,0,1,1,'Burning Blade Adept - 불타는 칼날단 귀걸이'),
(4666,49203,8,0,1,0,1,1,'Burning Blade Felsworn - 불타는 칼날단 귀걸이'),
(35591,49220,15,0,1,0,1,1,'Lesser Infernal - 지옥의 마력 핵'),
(4696,49026,60,1,1,0,1,1,'Scorpashi Snapper - 전갈 꼬리'),
(4697,49026,60,1,1,0,1,1,'Scorpashi Lasher - 전갈 꼬리'),
(4699,49026,60,1,1,0,1,1,'Scorpashi Venomlash - 전갈 꼬리'),
(4728,49030,60,1,1,0,1,1,'Gritjaw Basilisk - 늙은 바실리스크 꼬리'),
(4692,49032,70,1,1,0,1,1,'Dread Swoop - 공포의 독수리 깃털'),
(11563,49222,50,1,1,0,1,1,'Drysnap Pincer - 부드러운 마크루라 꼬리'),
(11562,49222,50,1,1,0,1,1,'Drysnap Crawler - 부드러운 마크루라 꼬리'),
(12347,49222,50,1,1,0,1,1,'Enraged Reef Crawler - 부드러운 마크루라 꼬리'),
(4711,49056,60,1,1,0,1,1,'Slitherblade Naga - 뱀갈퀴 뼈'),
(4712,49058,80,1,1,0,1,1,'Slitherblade Sorceress - 뱀갈퀴 비늘'),
(4713,49060,40,1,1,0,1,1,'Slitherblade Warrior - 뱀갈퀴 지느러미');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68414 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68414,0,0,31,0,4,0,0,0,'Spell 68414 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=67733 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,67733,0,0,31,0,3,35581,0,0,'Spell 67733 - target Elune''s Brazier Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=67402 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,67402,0,0,31,0,3,35381,0,0,'Spell 67402 - target Cup of Elune Bunny');

-- ---------------------------------------------------------------------------
-- Eastern Plaguelands (zone 139), loremaster needs 70 quests: the stops of the caravan, missing enemies, item sources and quest credits.
-- achievements: 4892, 5442
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45574,45451,45500,45400,45475,45486,45487,45488,46102,46103,45940);
UPDATE `creature_template` SET `lootid`=45650 WHERE `entry` IN (45650);
UPDATE `creature_template` SET `lootid`=45655 WHERE `entry` IN (45655);
UPDATE `creature_template` SET `lootid`=45657 WHERE `entry` IN (45657);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (46102,46103,45940);
DELETE FROM `creature` WHERE `guid` BETWEEN 470201 AND 470220;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470201,45417,0,139,2263,1,169,1861,-3700,158.71,2,120,0,0), -- Fiona
(470202,45417,0,139,5448,1,169,2277,-4451,111.83,2,120,0,0), -- Fiona
(470203,45417,0,139,2271,1,169,2574,-4803,106.09,2,120,0,0), -- Fiona
(470204,45417,0,139,2275,1,169,3162,-4325,132.45,2,120,0,0), -- Fiona
(470205,45417,0,139,2277,1,169,3134,-3399,139.71,2,120,0,0), -- Fiona
(470206,45729,0,139,2271,1,169,2568,-4800,106.09,3,120,0,0), -- Tarenar Sunstrike
(470207,45729,0,139,2275,1,169,3155,-4322,131.02,3,120,0,0), -- Tarenar Sunstrike
(470208,45729,0,139,2277,1,169,3131,-3395,140,3,120,0,0), -- Tarenar Sunstrike
(470209,45574,0,139,5448,1,169,2305,-4445,109.6,1,120,0,0), -- Vex'tul
(470210,45431,0,139,2268,1,169,2281,-5346,88.12,2,120,0,0), -- Gidwin Goldbraids
(470211,45730,0,139,2277,1,169,3001,-3431,146.18,2,120,0,0), -- Gidwin Goldbraids
(470212,45400,0,139,2263,1,169,1857,-3703,158.91,1,120,0,0), -- Fiona's Caravan
(470213,45400,0,139,2271,1,169,2577,-4809,106.09,1,120,0,0), -- Fiona's Caravan
(470214,46095,0,139,2266,1,169,1751,-5417,81.04,0,180,0,0), -- Rohan the Assassin
(470215,46093,0,139,2266,1,169,1600,-5307,73.71,0,180,0,0), -- Mataus the Wrathcaster
(470216,46094,0,139,2266,1,169,1623,-5288,73.71,0,180,0,0), -- Huntsman Leopold
(470217,46092,0,139,2266,1,169,1604,-5302,73.71,0,180,0,0), -- Scarlet Commander Marjhan
(470218,46102,0,139,2266,1,169,1745,-5456,81.04,0,120,0,0), -- Hall of Arms Credit
(470219,46103,0,139,2266,1,169,1796,-5426,81.04,0,120,0,0), -- Library Wing Credit
(470220,45940,0,139,2277,1,169,3008,-3438,148.62,0,120,0,0); -- GFR Credit
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=45574 AND `id` IN (0,1)) OR (`entryorguid`=45451 AND `id` IN (0)) OR (`entryorguid`=45500 AND `id` IN (0)) OR (`entryorguid`=45400 AND `id` IN (0,1,2,3)) OR (`entryorguid`=45475 AND `id` IN (0,1)) OR (`entryorguid`=45486 AND `id` IN (0)) OR (`entryorguid`=45487 AND `id` IN (0)) OR (`entryorguid`=45488 AND `id` IN (0)) OR (`entryorguid`=46102 AND `id` IN (0)) OR (`entryorguid`=46103 AND `id` IN (0)) OR (`entryorguid`=17878 AND `id` IN (2,3)) OR (`entryorguid`=45940 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45574,0,0,0,19,0,100,0,27449,0,0,0,0,12,45579,1,180000,0,1,0,8,0,0,0,2301,-4452,112.6,1,'Vex''tul - On quest ''Honor and Strength'' accepted - summon Mossflayer Rogue'),
(45574,0,1,0,64,0,100,0,0,0,0,0,0,12,45579,1,180000,0,1,0,8,0,0,0,2301,-4452,112.6,1,'Vex''tul - On gossip hello - summon Mossflayer Rogue again'),
(45451,0,0,0,64,0,100,0,0,0,0,0,0,33,45501,0,0,0,0,0,7,0,0,0,0,0,0,0,'Argus Highbeacon - On gossip hello - quest credit 45501'),
(45500,0,0,0,64,0,100,0,0,0,0,0,0,33,45501,0,0,0,0,0,7,0,0,0,0,0,0,0,'Urk Gagbaz - On gossip hello - quest credit 45501'),
(45400,0,0,1,64,0,100,0,0,0,0,0,0,33,45400,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fiona''s Caravan - On click with quest 27448 - quest credit 45400'),
(45400,0,1,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,2274,-4446,112.8,1,'Fiona''s Caravan - On click - bring the player to the destination'),
(45400,0,2,3,64,0,100,0,0,0,0,0,0,33,45400,0,0,0,0,0,7,0,0,0,0,0,0,0,'Fiona''s Caravan - On click with quest 27489 - quest credit 45400'),
(45400,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,3157,-4327,132.6,1,'Fiona''s Caravan - On click - bring the player to Northpass Tower'),
(45475,0,0,1,8,0,100,0,84973,0,0,0,0,33,45475,0,0,0,0,0,7,0,0,0,0,0,0,0,'Plague Disseminator - On spell 84973 hit - quest credit 45475'),
(45475,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Plague Disseminator - On spell hit - despawn'),
(45486,0,0,0,8,0,100,0,84964,0,0,0,0,33,45486,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller SE - On spell 84964 hit - quest credit 45486'),
(45487,0,0,0,8,0,100,0,84964,0,0,0,0,33,45487,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller NE - On spell 84964 hit - quest credit 45487'),
(45488,0,0,0,8,0,100,0,84964,0,0,0,0,33,45488,0,0,0,0,0,7,0,0,0,0,0,0,0,'Necropolis Flower Controller W - On spell 84964 hit - quest credit 45488'),
(46102,0,0,0,10,0,100,0,1,12,2000,2000,1,33,46102,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hall of Arms Credit - On player within 12 yd - quest credit 46102'),
(46103,0,0,0,10,0,100,0,1,12,2000,2000,1,33,46103,0,0,0,0,0,7,0,0,0,0,0,0,0,'Library Wing Credit - On player within 12 yd - quest credit 46103'),
(17878,0,2,0,6,0,50,0,0,0,0,0,0,33,45845,0,0,0,0,0,7,0,0,0,0,0,0,0,'Scourge Siege Engineer - On death - quest credit Gidwins location'),
(17878,0,3,0,6,0,50,0,0,0,0,0,0,33,45846,0,0,0,0,0,7,0,0,0,0,0,0,0,'Scourge Siege Engineer - On death - quest credit Gidwins captor'),
(45940,0,0,0,10,0,100,0,1,12,2000,2000,1,33,45940,0,0,0,0,0,7,0,0,0,0,0,0,0,'GFR Credit - On player within 12 yd - quest credit 45940');
DELETE FROM `creature_loot_template` WHERE (`Item`=60986 AND `Entry` IN (8596,8597,8598)) OR (`Item`=60983 AND `Entry` IN (8555,8556,8557,8558)) OR (`Item`=61313 AND `Entry` IN (8560,8561,8562)) OR (`Item`=61315 AND `Entry` IN (10822)) OR (`Item`=61372 AND `Entry` IN (8524,8545,8523,8525)) OR (`Item`=61037 AND `Entry` IN (45443,45444,8547,8526)) OR (`Item`=61292 AND `Entry` IN (45650)) OR (`Item`=61293 AND `Entry` IN (45655)) OR (`Item`=61294 AND `Entry` IN (45657)) OR (`Item`=61280 AND `Entry` IN (8551,8526,8548)) OR (`Item`=61281 AND `Entry` IN (8551,8526,8548));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(8596,60986,60,1,1,0,1,1,'Plaguehound Runt - 역병사냥개 피'),
(8597,60986,60,1,1,0,1,1,'Plaguehound - 역병사냥개 피'),
(8598,60986,60,1,1,0,1,1,'Frenzied Plaguehound - 역병사냥개 피'),
(8555,60983,60,1,1,0,1,1,'Crypt Stalker - 지하 담즙'),
(8556,60983,60,1,1,0,1,1,'Crypt Walker - 지하 담즙'),
(8557,60983,60,1,1,0,1,1,'Crypt Horror - 지하 담즙'),
(8558,60983,60,1,1,0,1,1,'Crypt Slayer - 지하 담즙'),
(8560,61313,100,1,1,0,1,2,'Mossflayer Scout - 이끼껍질 눈썹'),
(8561,61313,100,1,1,0,1,2,'Mossflayer Shadowhunter - 이끼껍질 눈썹'),
(8562,61313,100,1,1,0,1,2,'Mossflayer Cannibal - 이끼껍질 눈썹'),
(10822,61315,100,1,1,0,1,1,'Warlord Thresh''jin - 장군 트레쉬진의 유해'),
(8524,61372,70,1,1,0,1,1,'Cursed Mage - 냄새나는 해골'),
(8545,61372,70,1,1,0,1,1,'Stitched Golem - 냄새나는 해골'),
(8523,61372,70,1,1,0,1,1,'Scourge Soldier - 냄새나는 해골'),
(8525,61372,70,1,1,0,1,1,'Scourge Warder - 냄새나는 해골'),
(45443,61037,60,1,1,0,1,1,'Death''s Step Putrifier - 역병 연무기 제어 룬'),
(45444,61037,60,1,1,0,1,1,'Death''s Step Miscreation - 역병 연무기 제어 룬'),
(8547,61037,60,1,1,0,1,1,'Death Cultist - 역병 연무기 제어 룬'),
(8526,61037,60,1,1,0,1,1,'Dark Caster - 역병 연무기 제어 룬'),
(45650,61292,60,1,1,0,1,1,'Plague Puffer - 역병 복어'),
(45655,61293,60,1,1,0,1,1,'Infectis Incher - 오염성 달팽이'),
(45657,61294,60,1,1,0,1,1,'Infectis Scuttler - 오염성 게'),
(8551,61280,25,1,1,0,1,1,'Dark Summoner - 죽음의 이교도 쓰개'),
(8526,61280,25,1,1,0,1,1,'Dark Caster - 죽음의 이교도 쓰개'),
(8548,61280,25,1,1,0,1,1,'Vile Tutor - 죽음의 이교도 쓰개'),
(8551,61281,25,1,1,0,1,1,'Dark Summoner - 죽음의 이교도 로브'),
(8526,61281,25,1,1,0,1,1,'Dark Caster - 죽음의 이교도 로브'),
(8548,61281,25,1,1,0,1,1,'Vile Tutor - 죽음의 이교도 로브');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=45574 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,2,45574,0,0,47,0,27449,8,0,0,'Vex''tul - only while the quest is active and no rogue is there'),
(22,2,45574,0,0,29,1,45579,60,0,1,'Vex''tul - only while the quest is active and no rogue is there');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=45400 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,45400,0,0,47,0,27448,8,0,0,'Fiona''s Caravan - only with quest 27448');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=45400 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,3,45400,0,0,47,0,27489,8,0,0,'Fiona''s Caravan - only with quest 27489');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=84973 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,84973,0,0,31,0,3,45475,0,0,'Spell 84973 - target Plague Disseminator');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=84964 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,84964,0,0,31,0,3,45486,0,0,'Spell 84964 - target Necropolis Flower Controller SE'),
(13,1,84964,0,1,31,0,3,45487,0,0,'Spell 84964 - target Necropolis Flower Controller NE'),
(13,1,84964,0,2,31,0,3,45488,0,0,'Spell 84964 - target Necropolis Flower Controller W');

-- ---------------------------------------------------------------------------
-- Western Plaguelands (zone 28), loremaster needs 45 quests: item sources, missing enemies of the battle for Andorhal and quest credits.
-- achievements: 4893
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44360,44902,44451,44622,44623,44624,44625);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (44902);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256 WHERE `entry` IN (44481);
DELETE FROM `creature` WHERE `guid` BETWEEN 470221 AND 470263;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470221,1783,0,28,5427,1,169,1065,-1893,32.6,0,30,0,0), -- Skeletal Flayer
(470222,1783,0,28,5427,1,169,1057,-1893,32.6,0,30,0,0), -- Skeletal Flayer
(470223,1783,0,28,5427,1,169,1064,-1900,32.6,0,30,0,0), -- Skeletal Flayer
(470224,1783,0,28,5427,1,169,1058,-1900,32.6,0,30,0,0), -- Skeletal Flayer
(470225,45239,0,28,193,1,169,1373.756,-1516.778,58.6,0,120,6,1), -- Lesser Val'kyr
(470226,45239,0,28,193,1,169,1470.956,-1493.378,55.8,1.7,120,6,1), -- Lesser Val'kyr
(470227,45239,0,28,193,1,169,1472.156,-1454.378,59.19,3.4,120,6,1), -- Lesser Val'kyr
(470228,45239,0,28,193,1,169,1472.756,-1415.978,65.16,5.1,120,6,1), -- Lesser Val'kyr
(470229,45239,0,28,193,1,169,1467.356,-1412.978,65.13,0.52,120,6,1), -- Lesser Val'kyr
(470230,45239,0,28,193,1,169,1356.956,-1389.578,50.42,2.22,120,6,1), -- Lesser Val'kyr
(470231,45239,0,28,193,1,169,1303.556,-1398.578,48.94,3.92,120,6,1), -- Lesser Val'kyr
(470232,45239,0,28,193,1,169,1319.756,-1498.178,58.78,5.62,120,6,1), -- Lesser Val'kyr
(470233,45239,0,28,193,1,169,1325.756,-1501.178,58.8,1.04,120,6,1), -- Lesser Val'kyr
(470234,45240,0,28,193,1,169,1403.273,-1504.255,56.35,0,90,6,1), -- Forsaken Trooper
(470235,45240,0,28,193,1,169,1444.073,-1502.455,55.82,1.7,90,6,1), -- Forsaken Trooper
(470236,45240,0,28,193,1,169,1444.673,-1468.255,55.55,3.4,90,6,1), -- Forsaken Trooper
(470237,45240,0,28,193,1,169,1438.073,-1391.455,59.95,5.1,90,6,1), -- Forsaken Trooper
(470238,45240,0,28,193,1,169,1437.473,-1390.255,59.58,0.52,90,6,1), -- Forsaken Trooper
(470239,45240,0,28,193,1,169,1396.073,-1388.455,55.47,2.22,90,6,1), -- Forsaken Trooper
(470240,45240,0,28,193,1,169,1318.073,-1387.255,46.17,3.92,90,6,1), -- Forsaken Trooper
(470241,45240,0,28,193,1,169,1316.873,-1387.255,46.2,5.62,90,6,1), -- Forsaken Trooper
(470242,45240,0,28,193,1,169,1318.073,-1423.855,47.88,1.04,90,6,1), -- Forsaken Trooper
(470243,45240,0,28,193,1,169,1321.073,-1473.655,58.04,2.74,90,6,1), -- Forsaken Trooper
(470244,45240,0,28,193,1,169,1322.273,-1474.855,58.94,4.44,90,6,1), -- Forsaken Trooper
(470245,44449,0,28,193,1,169,1358.6,-1622.76,58.64,0,180,6,1), -- Deathguard War-Captain
(470246,44449,0,28,193,1,169,1416.2,-1615.56,67.87,1.7,180,6,1), -- Deathguard War-Captain
(470247,44449,0,28,193,1,169,1496.6,-1541.76,59.6,3.4,180,6,1), -- Deathguard War-Captain
(470248,44449,0,28,193,1,169,1499.6,-1499.16,55.67,5.1,180,6,1), -- Deathguard War-Captain
(470249,44449,0,28,193,1,169,1349,-1562.76,59.52,0.52,180,6,1), -- Deathguard War-Captain
(470250,44450,0,28,193,1,169,1474.12,-1423.4,65.08,0,180,6,1), -- Andorhal Force-Commander
(470251,44450,0,28,193,1,169,1387.72,-1383.2,55.58,1.7,180,6,1), -- Andorhal Force-Commander
(470252,44450,0,28,193,1,169,1340.92,-1392.8,48.5,3.4,180,6,1), -- Andorhal Force-Commander
(470253,44450,0,28,193,1,169,1325.92,-1406.6,47.05,5.1,180,6,1), -- Andorhal Force-Commander
(470254,44450,0,28,193,1,169,1340.32,-1409,47.66,0.52,180,6,1), -- Andorhal Force-Commander
(470255,45101,0,28,193,1,169,1424.314,-1700.429,69.22,0,60,6,1), -- Frightened Provincial Minuteman
(470256,45101,0,28,193,1,169,1459.114,-1686.629,69.16,1.7,60,6,1), -- Frightened Provincial Minuteman
(470257,45101,0,28,193,1,169,1460.314,-1647.029,69.21,3.4,60,6,1), -- Frightened Provincial Minuteman
(470258,45101,0,28,193,1,169,1449.514,-1591.829,67.49,5.1,60,6,1), -- Frightened Provincial Minuteman
(470259,45101,0,28,193,1,169,1397.314,-1600.229,62,0.52,60,6,1), -- Frightened Provincial Minuteman
(470260,45101,0,28,193,1,169,1390.714,-1606.829,64.25,2.22,60,6,1), -- Frightened Provincial Minuteman
(470261,45101,0,28,193,1,169,1360.714,-1644.029,61.53,3.92,60,6,1), -- Frightened Provincial Minuteman
(470262,44458,0,28,5367,1,169,1859,-1761,59.93,1,120,0,0), -- Del Gahrron
(470263,45235,0,28,193,1,169,1300,-1321,61.07,0,180,0,0); -- Aradne
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=44360 AND `id` IN (0)) OR (`entryorguid`=44328 AND `id` IN (1)) OR (`entryorguid`=45101 AND `id` IN (1,2)) OR (`entryorguid`=44433 AND `id` IN (1)) OR (`entryorguid`=1824 AND `id` IN (1)) OR (`entryorguid`=1822 AND `id` IN (2)) OR (`entryorguid`=44482 AND `id` IN (2)) OR (`entryorguid`=1817 AND `id` IN (1)) OR (`entryorguid`=44902 AND `id` IN (0,1)) OR (`entryorguid`=44451 AND `id` IN (0)) OR (`entryorguid`=45166 AND `id` IN (1,2,3,4)) OR (`entryorguid`=44622 AND `id` IN (0)) OR (`entryorguid`=44623 AND `id` IN (0)) OR (`entryorguid`=44624 AND `id` IN (0)) OR (`entryorguid`=44625 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44360,0,0,0,8,0,100,0,83108,0,10000,10000,0,134,83109,2,0,0,0,0,7,0,0,0,0,0,0,0,'Scourge Bone Animus Bunny - On spell 83108 hit - quest credit 44360'),
(44328,0,1,0,6,0,100,0,0,0,0,0,0,33,44448,0,0,0,0,0,7,0,0,0,0,0,0,0,'Andorhal Defender - On death - quest credit 44448'),
(45101,0,1,0,6,0,100,0,0,0,0,0,0,33,45102,0,0,0,0,0,7,0,0,0,0,0,0,0,'Frightened Provincial Minuteman - On death - quest credit 45102'),
(45101,0,2,0,6,0,100,0,0,0,0,0,0,33,45103,0,0,0,0,0,7,0,0,0,0,0,0,0,'Frightened Provincial Minuteman - On death - quest credit 45103'),
(44433,0,1,0,6,0,100,0,0,0,0,0,0,33,45089,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alliance Laborer - On death - quest credit 45089'),
(1824,0,1,0,6,0,100,0,0,0,0,0,0,33,44777,0,0,0,0,0,7,0,0,0,0,0,0,0,'Plague Lurker - On death - quest credit 44777'),
(1822,0,2,0,6,0,100,0,0,0,0,0,0,33,44777,0,0,0,0,0,7,0,0,0,0,0,0,0,'Venom Mist Lurker - On death - quest credit 44777'),
(44482,0,2,0,6,0,100,0,0,0,0,0,0,33,44777,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hulking Plaguebear - On death - quest credit 44777'),
(1817,0,1,0,6,0,100,0,0,0,0,0,0,33,44777,0,0,0,0,0,7,0,0,0,0,0,0,0,'Diseased Wolf - On death - quest credit 44777'),
(44902,0,0,1,64,0,100,0,0,0,0,0,0,33,44902,0,0,0,0,0,7,0,0,0,0,0,0,0,'Captive Plaguebear - On gossip hello - quest credit 44902'),
(44902,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captive Plaguebear - On gossip hello - despawn'),
(44451,0,0,0,64,0,100,0,0,0,0,0,0,33,45111,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lady Sylvanas Windrunner - On gossip hello - quest credit 45111'),
(45166,0,1,0,8,0,100,0,84375,0,20000,20000,0,33,45166,0,0,0,0,0,7,0,0,0,0,0,0,0,'Withdrawn Soul - On spell 84375 hit - quest credit 45166'),
(45166,0,2,3,8,0,40,0,84375,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Withdrawn Soul - On spell hit - turn hostile (40 %)'),
(45166,0,3,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Withdrawn Soul - On spell hit - attack player'),
(45166,0,4,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Withdrawn Soul - On reset - restore faction'),
(44622,0,0,0,8,0,100,0,83230,0,0,0,0,33,44622,0,0,0,0,0,7,0,0,0,0,0,0,0,'Who Needs Cauldrons: Windmill Credit - On spell 83230 hit - quest credit 44622'),
(44623,0,0,0,8,0,100,0,83230,0,0,0,0,33,44623,0,0,0,0,0,7,0,0,0,0,0,0,0,'Who Needs Cauldrons: Silo Credit - On spell 83230 hit - quest credit 44623'),
(44624,0,0,0,8,0,100,0,83230,0,0,0,0,33,44624,0,0,0,0,0,7,0,0,0,0,0,0,0,'Who Needs Cauldrons: Ranch House Credit - On spell 83230 hit - quest credit 44624'),
(44625,0,0,0,8,0,100,0,83230,0,0,0,0,33,44625,0,0,0,0,0,7,0,0,0,0,0,0,0,'Who Needs Cauldrons: Barn Credit - On spell 83230 hit - quest credit 44625');
DELETE FROM `creature_loot_template` WHERE (`Item`=60760 AND `Entry` IN (1824)) OR (`Item`=60761 AND `Entry` IN (1822)) OR (`Item`=60763 AND `Entry` IN (1817)) OR (`Item`=60679 AND `Entry` IN (1815)) OR (`Item`=60863 AND `Entry` IN (1783)) OR (`Item`=60864 AND `Entry` IN (1783));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(1824,60760,60,1,1,0,1,1,'Plague Lurker - 돌연변이 늑대거미 견본'),
(1822,60761,60,1,1,0,1,1,'Venom Mist Lurker - 독안개 늑대거미 견본'),
(1817,60763,60,1,1,0,1,1,'Diseased Wolf - 병에 걸린 늑대 견본'),
(1815,60679,100,1,1,0,2,4,'Diseased Black Bear - 역병 덩굴'),
(1783,60863,80,1,1,0,1,1,'Skeletal Flayer - 세월에 낡은 가슴보호갑'),
(1783,60864,80,1,1,0,1,1,'Skeletal Flayer - 녹슨 검');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=83108 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,83108,0,0,31,0,3,44360,0,0,'Spell 83108 - target Scourge Bone Animus Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=83109 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,83109,0,0,31,0,4,0,0,0,'Spell 83109 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=83230 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,83230,0,0,31,0,3,44622,0,0,'Spell 83230 - target Who Needs Cauldrons: Windmill Credit'),
(13,1,83230,0,1,31,0,3,44623,0,0,'Spell 83230 - target Who Needs Cauldrons: Silo Credit'),
(13,1,83230,0,2,31,0,3,44624,0,0,'Spell 83230 - target Who Needs Cauldrons: Ranch House Credit'),
(13,1,83230,0,3,31,0,3,44625,0,0,'Spell 83230 - target Who Needs Cauldrons: Barn Credit');

-- ---------------------------------------------------------------------------
-- Badlands (zone 3), loremaster needs 35 quests: item sources, missing characters and the three tales about Deathwing.
-- achievements: 4900
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46339,46398,2785,2920,46855,47021,46856,47024,46857,47022,46654,46829);
UPDATE `creature_template` SET `faction`=35 WHERE `entry` IN (46829);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (46829);
DELETE FROM `creature` WHERE `guid` BETWEEN 470264 AND 470284;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470264,46339,0,3,5526,1,169,-6852,-3470,228.6,1,120,0,0), -- Warden's Game Controller
(470265,46398,0,3,5526,1,169,-6852,-3473,235.76,1,120,0,0), -- Sentinel's Pawn
(470266,46855,0,3,5564,1,169,-7002,-2534,241.81,1,120,0,0), -- Eric "The Swift"
(470267,46856,0,3,5564,1,169,-7004,-2536,241.81,1,120,0,0), -- Baelog
(470268,46857,0,3,5564,1,169,-7006,-2534,241.81,1,120,0,0), -- Olaf
(470269,47021,0,3,5564,1,169,-7050,-2500,251.58,5,120,0,0), -- Amakkar
(470270,47024,0,3,5564,1,169,-7047,-2497,248.73,5,120,0,0), -- Jurrix Whitemane
(470271,47022,0,3,5564,1,169,-7053,-2497,248.85,5,120,0,0), -- Gargal
(470272,47011,0,3,5565,1,169,-6733,-2482,288.808,4,120,0,0), -- Amakkar
(470273,47018,0,3,5565,1,169,-6730,-2480,304.243,4,120,0,0), -- Jurrix Whitemane
(470274,47013,0,3,5565,1,169,-6736,-2480,272.88,4,120,0,0), -- Gargal
(470275,46829,0,3,5519,1,169,-7016.556,-3925.978,263.99,0,90,0,0), -- Nyxondra's Egg
(470276,46829,0,3,5519,1,169,-7015.356,-3925.978,263.99,1.7,90,0,0), -- Nyxondra's Egg
(470277,46829,0,3,5519,1,169,-7014.156,-3925.978,263.99,3.4,90,0,0), -- Nyxondra's Egg
(470278,46829,0,3,5519,1,169,-7014.156,-3924.778,263.99,5.1,90,0,0), -- Nyxondra's Egg
(470279,46829,0,3,5519,1,169,-7014.156,-3922.978,263.99,0.52,90,0,0), -- Nyxondra's Egg
(470280,46829,0,3,5519,1,169,-7015.956,-3921.778,263.99,2.22,90,0,0), -- Nyxondra's Egg
(470281,46829,0,3,5519,1,169,-7017.756,-3922.978,263.99,3.92,90,0,0), -- Nyxondra's Egg
(470282,46829,0,3,5519,1,169,-7017.756,-3924.178,263.99,5.62,90,0,0), -- Nyxondra's Egg
(470283,46829,0,3,5519,1,169,-7017.156,-3925.378,263.99,1.04,90,0,0), -- Nyxondra's Egg
(470284,46655,0,3,339,1,169,-6961,-3969,264.35,1,120,0,0); -- Rheastrasza
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270041 AND 270042;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270041,206374,0,3,3,1,169,-6945,-3445,198.911,0,0,1,30,100,1), -- Trove of the Watchers
(270042,206504,0,3,5592,1,169,-6474,-2481,324.94,0,0,1,30,100,1); -- Rhea's Final Note
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=46339 AND `id` IN (0)) OR (`entryorguid`=46398 AND `id` IN (0)) OR (`entryorguid`=2785 AND `id` IN (0)) OR (`entryorguid`=2920 AND `id` IN (0)) OR (`entryorguid`=4618 AND `id` IN (3)) OR (`entryorguid`=46855 AND `id` IN (0,1)) OR (`entryorguid`=47021 AND `id` IN (0,1)) OR (`entryorguid`=46856 AND `id` IN (0,1)) OR (`entryorguid`=47024 AND `id` IN (0,1)) OR (`entryorguid`=46857 AND `id` IN (0,1)) OR (`entryorguid`=47022 AND `id` IN (0,1)) OR (`entryorguid`=46654 AND `id` IN (0,1)) OR (`entryorguid`=46829 AND `id` IN (0,1)));
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND ((`entryorguid`=278563 AND `id` IN (0,1,2,3,4,5,6,7,8,9,10)) OR (`entryorguid`=292064 AND `id` IN (0,1,2)) OR (`entryorguid`=461865 AND `id` IN (0,1,2,3)) OR (`entryorguid`=4665498 AND `id` IN (0)) OR (`entryorguid`=4665470 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46339,0,0,0,64,0,100,0,0,0,0,0,0,33,46339,0,0,0,0,0,7,0,0,0,0,0,0,0,'Warden''s Game Controller - On gossip hello - quest credit 46339'),
(46398,0,0,0,64,0,100,0,0,0,0,0,0,33,46398,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sentinel''s Pawn - On gossip hello - quest credit 46398'),
(2785,0,0,0,19,0,100,0,27713,0,0,0,0,80,278563,2,0,0,0,0,1,0,0,0,0,0,0,0,'Theldurin the Lost - On quest 27713 accepted - run script'),
(278563,9,0,0,0,0,100,0,2000,2000,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,1,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,2,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,3,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,4,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,5,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,6,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,7,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,8,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,9,0,0,0,100,0,2500,2500,0,0,0,33,46467,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46467'),
(278563,9,10,0,0,0,100,0,2500,2500,0,0,0,33,46471,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 278563 - Theldurin the Lost - quest credit 46471'),
(2920,0,0,0,19,0,100,0,27714,0,0,0,0,80,292064,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lucien Tosselwrench - On quest 27714 accepted - run script'),
(292064,9,0,0,0,0,100,0,2000,2000,0,0,0,33,47080,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 292064 - Lucien Tosselwrench - quest credit 47080'),
(292064,9,1,0,0,0,100,0,6000,6000,0,0,0,33,47097,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 292064 - Lucien Tosselwrench - quest credit 47097'),
(292064,9,2,0,0,0,100,0,6000,6000,0,0,0,33,47103,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 292064 - Lucien Tosselwrench - quest credit 47103'),
(4618,0,3,0,19,0,100,0,27715,0,0,0,0,80,461865,2,0,0,0,0,1,0,0,0,0,0,0,0,'Martek the Exiled - On quest 27715 accepted - run script'),
(461865,9,0,0,0,0,100,0,2000,2000,0,0,0,33,47123,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 461865 - Martek the Exiled - quest credit 47123'),
(461865,9,1,0,0,0,100,0,6000,6000,0,0,0,33,47178,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 461865 - Martek the Exiled - quest credit 47178'),
(461865,9,2,0,0,0,100,0,6000,6000,0,0,0,33,47179,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 461865 - Martek the Exiled - quest credit 47179'),
(461865,9,3,0,0,0,100,0,6000,6000,0,0,0,33,46471,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 461865 - Martek the Exiled - quest credit 46471'),
(46855,0,0,0,64,0,100,0,0,0,0,0,0,33,46862,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eric "The Swift" - On gossip hello - quest credit 46862'),
(46855,0,1,0,64,0,100,0,0,0,0,0,0,33,46863,0,0,0,0,0,7,0,0,0,0,0,0,0,'Eric "The Swift" - On gossip hello - quest credit 46863'),
(47021,0,0,0,64,0,100,0,0,0,0,0,0,33,46862,0,0,0,0,0,7,0,0,0,0,0,0,0,'Amakkar - On gossip hello - quest credit 46862'),
(47021,0,1,0,64,0,100,0,0,0,0,0,0,33,46863,0,0,0,0,0,7,0,0,0,0,0,0,0,'Amakkar - On gossip hello - quest credit 46863'),
(46856,0,0,0,64,0,100,0,0,0,0,0,0,33,46864,0,0,0,0,0,7,0,0,0,0,0,0,0,'Baelog - On gossip hello - quest credit 46864'),
(46856,0,1,0,64,0,100,0,0,0,0,0,0,33,46865,0,0,0,0,0,7,0,0,0,0,0,0,0,'Baelog - On gossip hello - quest credit 46865'),
(47024,0,0,0,64,0,100,0,0,0,0,0,0,33,46864,0,0,0,0,0,7,0,0,0,0,0,0,0,'Jurrix Whitemane - On gossip hello - quest credit 46864'),
(47024,0,1,0,64,0,100,0,0,0,0,0,0,33,46865,0,0,0,0,0,7,0,0,0,0,0,0,0,'Jurrix Whitemane - On gossip hello - quest credit 46865'),
(46857,0,0,0,64,0,100,0,0,0,0,0,0,33,46866,0,0,0,0,0,7,0,0,0,0,0,0,0,'Olaf - On gossip hello - quest credit 46866'),
(46857,0,1,0,64,0,100,0,0,0,0,0,0,33,46867,0,0,0,0,0,7,0,0,0,0,0,0,0,'Olaf - On gossip hello - quest credit 46867'),
(47022,0,0,0,64,0,100,0,0,0,0,0,0,33,46866,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gargal - On gossip hello - quest credit 46866'),
(47022,0,1,0,64,0,100,0,0,0,0,0,0,33,46867,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gargal - On gossip hello - quest credit 46867'),
(46654,0,0,0,19,0,100,0,27898,0,0,0,0,80,4665498,2,0,0,0,0,1,0,0,0,0,0,0,0,'Rhea - On quest 27898 accepted - run script'),
(4665498,9,0,0,0,0,100,0,2000,2000,0,0,0,33,46654,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 4665498 - Rhea - quest credit 46654'),
(46654,0,1,0,19,0,100,0,27770,0,0,0,0,80,4665470,2,0,0,0,0,1,0,0,0,0,0,0,0,'Rhea - On quest 27770 accepted - run script'),
(4665470,9,0,0,0,0,100,0,2000,2000,0,0,0,33,46658,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 4665470 - Rhea - quest credit 46658'),
(46829,0,0,1,64,0,100,0,0,0,0,0,0,56,62393,1,0,0,0,0,7,0,0,0,0,0,0,0,'Nyxondra''s Egg - On click - add item 62393'),
(46829,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Nyxondra''s Egg - On click - despawn');
DELETE FROM `creature_loot_template` WHERE (`Item`=62390 AND `Entry` IN (2725)) OR (`Item`=62650 AND `Entry` IN (2743,2739,2740,2742));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(2725,62390,80,1,1,0,1,1,'Scalding Whelp - 끓어오르는 새끼비룡 시체'),
(2743,62650,60,1,1,0,1,2,'Shadowforge Warrior - 검은무쇠 머리카락'),
(2739,62650,60,1,1,0,1,2,'Shadowforge Tunneler - 검은무쇠 머리카락'),
(2740,62650,60,1,1,0,1,2,'Shadowforge Darkweaver - 검은무쇠 머리카락'),
(2742,62650,60,1,1,0,1,2,'Shadowforge Chanter - 검은무쇠 머리카락');

-- ---------------------------------------------------------------------------
-- Stonetalon Mountains (zone 406), loremaster needs 55 (Alliance) and 40 (Horde) quests: quest credits, item sources and missing characters.
-- achievements: 4936, 4980
-- ---------------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203431;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203148;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203154;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203155;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203156;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203157;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203158;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203159;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203160;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203161;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203162;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=203163;
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (42029,41989,41528,41283);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42029,41989,41360,40957,41528,41009,34938,41283,41314,41315,41316,41317);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (41009);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~33554432 WHERE `entry` IN (41283);
DELETE FROM `creature` WHERE `guid` BETWEEN 470285 AND 470301;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470285,42106,1,406,4936,1,169,2061,1212,427.53,2,120,0,0), -- Overlord Krom'gar
(470286,42017,1,406,461,1,169,1113.457,-6.371,0.98,0,45,6,1), -- Gnome Wing Commander
(470287,42017,1,406,461,1,169,1132.057,52.429,3.52,1.7,45,6,1), -- Gnome Wing Commander
(470288,42017,1,406,461,1,169,1076.257,146.629,4.54,3.4,45,6,1), -- Gnome Wing Commander
(470289,42017,1,406,461,1,169,1030.657,191.029,21.05,5.1,45,6,1), -- Gnome Wing Commander
(470290,42017,1,406,5118,1,169,977.965,161.512,143.88,0.52,45,6,1), -- Gnome Wing Commander
(470291,42017,1,406,5118,1,169,968.857,116.629,20.35,2.22,45,6,1), -- Gnome Wing Commander
(470292,42017,1,406,461,1,169,1062.457,5.629,8.59,3.92,45,6,1), -- Gnome Wing Commander
(470293,37135,1,4709,4985,1,169,-455,-972,96.19,3,120,0,0), -- Nura Pathfinder
(470294,41009,1,406,461,1,169,1008,-423,-0.1,0,120,0,0), -- Krom'gar Hot Air Balloon
(470295,42034,1,406,4934,1,169,1751.686,746.657,135.6,0,90,6,1), -- Alliance Spy
(470296,42034,1,406,4934,1,169,1758.286,767.657,132.86,1.7,90,6,1), -- Alliance Spy
(470297,42034,1,406,4934,1,169,1747.486,806.057,131.04,3.4,90,6,1), -- Alliance Spy
(470298,42034,1,406,4934,1,169,1708.486,842.657,123.79,5.1,90,6,1), -- Alliance Spy
(470299,42034,1,406,4934,1,169,1674.286,805.457,129.01,0.52,90,6,1), -- Alliance Spy
(470300,42034,1,406,4934,1,169,1656.286,769.457,132.43,2.22,90,6,1), -- Alliance Spy
(470301,42034,1,406,4934,1,169,1678.486,758.057,132.5,3.92,90,6,1); -- Alliance Spy
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=42029 AND `id` IN (0)) OR (`entryorguid`=11917 AND `id` IN (3,4)) OR (`entryorguid`=11918 AND `id` IN (1,2)) OR (`entryorguid`=11915 AND `id` IN (1,2)) OR (`entryorguid`=41989 AND `id` IN (0,1)) OR (`entryorguid`=41360 AND `id` IN (0)) OR (`entryorguid`=40957 AND `id` IN (0,1)) OR (`entryorguid`=41528 AND `id` IN (0,1)) OR (`entryorguid`=41009 AND `id` IN (0)) OR (`entryorguid`=34938 AND `id` IN (0)) OR (`entryorguid`=34931 AND `id` IN (4)) OR (`entryorguid`=34932 AND `id` IN (2)) OR (`entryorguid`=41283 AND `id` IN (0,1)) OR (`entryorguid`=41314 AND `id` IN (0)) OR (`entryorguid`=41315 AND `id` IN (0)) OR (`entryorguid`=41316 AND `id` IN (0)) OR (`entryorguid`=41317 AND `id` IN (0)));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=203431 AND `id` IN (0,1)) OR (`entryorguid`=203148 AND `id` IN (0)) OR (`entryorguid`=203154 AND `id` IN (0)) OR (`entryorguid`=203155 AND `id` IN (0)) OR (`entryorguid`=203156 AND `id` IN (0)) OR (`entryorguid`=203157 AND `id` IN (0)) OR (`entryorguid`=203158 AND `id` IN (0)) OR (`entryorguid`=203159 AND `id` IN (0)) OR (`entryorguid`=203160 AND `id` IN (0)) OR (`entryorguid`=203161 AND `id` IN (0)) OR (`entryorguid`=203162 AND `id` IN (0)) OR (`entryorguid`=203163 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42029,0,0,0,64,0,100,0,0,0,0,0,0,33,42030,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rope Ladder - On gossip hello - quest credit 42030'),
(203431,1,0,1,64,0,100,0,0,0,0,0,0,33,41936,0,0,0,0,0,7,0,0,0,0,0,0,0,'Northwatch Tent - On use - quest credit 41936'),
(203431,1,1,0,61,0,100,0,0,0,0,0,0,41,1000,45,0,0,0,0,1,0,0,0,0,0,0,0,'Northwatch Tent - On use - despawn'),
(11917,0,3,4,8,0,100,0,78315,0,0,0,0,33,42024,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boulderslide Geomancer - On spell 78315 hit - quest credit 42024'),
(11917,0,4,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Boulderslide Geomancer - On spell hit - despawn'),
(11918,0,1,2,8,0,100,0,78315,0,0,0,0,33,42024,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boulderslide Stonepounder - On spell 78315 hit - quest credit 42024'),
(11918,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Boulderslide Stonepounder - On spell hit - despawn'),
(11915,0,1,2,8,0,100,0,78315,0,0,0,0,33,42024,0,0,0,0,0,7,0,0,0,0,0,0,0,'Boulderslide Rock Keeper - On spell 78315 hit - quest credit 42024'),
(11915,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Boulderslide Rock Keeper - On spell hit - despawn'),
(41989,0,0,1,64,0,100,0,0,0,0,0,0,134,78269,2,0,0,0,0,7,0,0,0,0,0,0,0,'Frightened Peon - On gossip hello - quest credit 41989'),
(41989,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frightened Peon - On gossip hello - despawn'),
(41360,0,0,0,8,0,100,0,78336,0,30000,30000,0,33,41360,0,0,0,0,0,7,0,0,0,0,0,0,0,'Krom''gar Marauder - On spell 78336 hit - quest credit 41360'),
(40957,0,0,1,8,0,100,0,65308,0,0,0,0,33,40957,0,0,0,0,0,7,0,0,0,0,0,0,0,'Warsong Stockpile - On spell 65308 hit - quest credit 40957'),
(40957,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warsong Stockpile - On spell hit - despawn'),
(41528,0,0,1,64,0,100,0,0,0,0,0,0,33,41528,0,0,0,0,0,7,0,0,0,0,0,0,0,'Helpless Young Druid - On gossip hello - quest credit 41528'),
(41528,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Helpless Young Druid - On gossip hello - despawn'),
(203148,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203154,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203155,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203156,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203157,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203158,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203159,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203160,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203161,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203162,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(203163,1,0,0,64,0,100,0,0,0,0,0,0,33,41070,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horde Cage - On use - quest credit 41070'),
(41009,0,0,0,10,0,100,0,1,20,2000,2000,1,33,41009,0,0,0,0,0,7,0,0,0,0,0,0,0,'Krom''gar Hot Air Balloon - On player within 20 yd - quest credit 41009'),
(34938,0,0,0,6,0,100,0,0,0,0,0,0,33,41232,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highborne Citizen - On death near Highborne Citizen - quest credit 41232'),
(34931,0,4,0,6,0,100,0,0,0,0,0,0,33,41232,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highborne Charlatan - On death near Highborne Charlatan - quest credit 41232'),
(34932,0,2,0,6,0,100,0,0,0,0,0,0,33,41232,0,0,0,0,0,7,0,0,0,0,0,0,0,'Highborne Sorcerer - On death near Highborne Sorcerer - quest credit 41232'),
(41283,0,0,1,64,0,100,0,0,0,0,0,0,134,77408,2,0,0,0,0,7,0,0,0,0,0,0,0,'Frightened Miner - On gossip hello - quest credit 41283'),
(41283,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frightened Miner - On gossip hello - despawn'),
(41314,0,0,0,8,0,100,0,77416,0,0,0,0,33,41314,0,0,0,0,0,7,0,0,0,0,0,0,0,'Support Clamp Trigger 01 - On spell 77416 hit - quest credit 41314'),
(41315,0,0,0,8,0,100,0,77416,0,0,0,0,33,41315,0,0,0,0,0,7,0,0,0,0,0,0,0,'Support Clamp Trigger 02 - On spell 77416 hit - quest credit 41315'),
(41316,0,0,0,8,0,100,0,77416,0,0,0,0,33,41316,0,0,0,0,0,7,0,0,0,0,0,0,0,'Support Clamp Trigger 03 - On spell 77416 hit - quest credit 41316'),
(41317,0,0,0,8,0,100,0,77416,0,0,0,0,33,41317,0,0,0,0,0,7,0,0,0,0,0,0,0,'Support Clamp Trigger 04 - On spell 77416 hit - quest credit 41317');
DELETE FROM `creature_loot_template` WHERE (`Item`=56796 AND `Entry` IN (4008)) OR (`Item`=56042 AND `Entry` IN (11917,11918,11915));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(4008,56796,100,1,1,0,1,1,'Cliff Stormer - 천둥절벽도마뱀 심장'),
(11917,56042,60,1,1,0,1,1,'Boulderslide Geomancer - 구릉바위 치즈'),
(11918,56042,60,1,1,0,1,1,'Boulderslide Stonepounder - 구릉바위 치즈'),
(11915,56042,60,1,1,0,1,1,'Boulderslide Rock Keeper - 구릉바위 치즈');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65308 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,65308,0,0,31,0,3,40957,0,0,'Spell 65308 - target Warsong Stockpile');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=34938 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,34938,0,0,29,1,34938,5,0,0,'Highborne Citizen - only near Highborne Citizen');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=34931 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,5,34931,0,0,29,1,34931,5,0,0,'Highborne Charlatan - only near Highborne Charlatan');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=34932 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,3,34932,0,0,29,1,34932,5,0,0,'Highborne Sorcerer - only near Highborne Sorcerer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=77416 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,77416,0,0,31,0,3,41314,0,0,'Spell 77416 - target Support Clamp Trigger 01'),
(13,1,77416,0,1,31,0,3,41315,0,0,'Spell 77416 - target Support Clamp Trigger 02'),
(13,1,77416,0,2,31,0,3,41316,0,0,'Spell 77416 - target Support Clamp Trigger 03'),
(13,1,77416,0,3,31,0,3,41317,0,0,'Spell 77416 - target Support Clamp Trigger 04');

-- ---------------------------------------------------------------------------
-- Northern Stranglethorn (zone 33), loremaster needs 50 quests: missing characters of the Rebel Camp, item sources and quest credits.
-- achievements: 4906
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (43919,43920,43921,42772,43977);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43919,43920,43921,42812,42772,43977);
UPDATE `creature_template` SET `unit_flags`=0,`npcflag`=`npcflag`|1 WHERE `entry` IN (43977);
DELETE FROM `creature` WHERE `guid` BETWEEN 470302 AND 470309;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470302,43884,0,5339,99,1,169,-11305,-189,75.63,2,120,0,0), -- Osborn Obnoticus
(470303,43885,0,5339,99,1,169,-11299,-211,76.22,2,120,0,0), -- Emerine Junis
(470304,43886,0,5339,99,1,169,-11345,-223,75.68,2,120,0,0), -- Berrin Burnquill
(470305,42790,0,5339,117,1,169,-12345,167,3.05,1,120,0,0), -- Bloodlord Mandokir
(470306,42790,0,5339,99,1,169,-11308,-191,75.57,1,120,0,0), -- Bloodlord Mandokir
(470307,43921,0,5339,101,1,169,-11583,-582,27.96,0,120,0,0), -- Berrin Burnquill
(470308,43920,0,5339,101,1,169,-11577,-575,27.96,0,120,0,0), -- Emerine Junis
(470309,43919,0,5339,101,1,169,-11589,-575,27.96,0,120,0,0); -- Osborn Obnoticus
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=43919 AND `id` IN (0,1)) OR (`entryorguid`=43920 AND `id` IN (0,1)) OR (`entryorguid`=43921 AND `id` IN (0,1)) OR (`entryorguid`=689 AND `id` IN (1,2,3,4,5)) OR (`entryorguid`=4457 AND `id` IN (3,4,5,6,7)) OR (`entryorguid`=4458 AND `id` IN (2,3,4,5,6)) OR (`entryorguid`=4460 AND `id` IN (3,4,5,6,7)) OR (`entryorguid`=4461 AND `id` IN (1,2,3,4,5)) OR (`entryorguid`=42812 AND `id` IN (0)) OR (`entryorguid`=42772 AND `id` IN (0,1)) OR (`entryorguid`=43977 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43919,0,0,1,64,0,100,0,0,0,0,0,0,33,43919,0,0,0,0,0,7,0,0,0,0,0,0,0,'Osborn Obnoticus - On gossip hello - quest credit 43919'),
(43919,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Osborn Obnoticus - On gossip hello - despawn'),
(43920,0,0,1,64,0,100,0,0,0,0,0,0,33,43920,0,0,0,0,0,7,0,0,0,0,0,0,0,'Emerine Junis - On gossip hello - quest credit 43920'),
(43920,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Emerine Junis - On gossip hello - despawn'),
(43921,0,0,1,64,0,100,0,0,0,0,0,0,33,43921,0,0,0,0,0,7,0,0,0,0,0,0,0,'Berrin Burnquill - On gossip hello - quest credit 43921'),
(43921,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Berrin Burnquill - On gossip hello - despawn'),
(689,0,1,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crystal Spine Basilisk - On death - quest credit 42742'),
(689,0,2,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crystal Spine Basilisk - On death - quest credit 42742'),
(689,0,3,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crystal Spine Basilisk - On death - quest credit 42742'),
(689,0,4,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crystal Spine Basilisk - On death - quest credit 42742'),
(689,0,5,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Crystal Spine Basilisk - On death - quest credit 42742'),
(4457,0,3,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Forager - On death - quest credit 42742'),
(4457,0,4,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Forager - On death - quest credit 42742'),
(4457,0,5,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Forager - On death - quest credit 42742'),
(4457,0,6,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Forager - On death - quest credit 42742'),
(4457,0,7,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Forager - On death - quest credit 42742'),
(4458,0,2,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Hunter - On death - quest credit 42742'),
(4458,0,3,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Hunter - On death - quest credit 42742'),
(4458,0,4,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Hunter - On death - quest credit 42742'),
(4458,0,5,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Hunter - On death - quest credit 42742'),
(4458,0,6,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Hunter - On death - quest credit 42742'),
(4460,0,3,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Coldbringer - On death - quest credit 42742'),
(4460,0,4,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Coldbringer - On death - quest credit 42742'),
(4460,0,5,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Coldbringer - On death - quest credit 42742'),
(4460,0,6,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Coldbringer - On death - quest credit 42742'),
(4460,0,7,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Coldbringer - On death - quest credit 42742'),
(4461,0,1,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Warrior - On death - quest credit 42742'),
(4461,0,2,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Warrior - On death - quest credit 42742'),
(4461,0,3,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Warrior - On death - quest credit 42742'),
(4461,0,4,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Warrior - On death - quest credit 42742'),
(4461,0,5,0,6,0,100,0,0,0,0,0,0,33,42742,0,0,0,0,0,7,0,0,0,0,0,0,0,'Murkgill Warrior - On death - quest credit 42742'),
(42812,0,0,0,64,0,100,0,0,0,0,0,0,33,42840,0,0,0,0,0,7,0,0,0,0,0,0,0,'Priestess Hu''rala - On gossip hello - quest credit 42840'),
(42772,0,0,1,64,0,100,0,0,0,0,0,0,56,58171,1,0,0,0,0,7,0,0,0,0,0,0,0,'Zuuldaian Fetish - On click - add item 58171'),
(42772,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuuldaian Fetish - On click - despawn'),
(43977,0,0,1,64,0,100,0,0,0,0,0,0,56,60291,1,0,0,0,0,7,0,0,0,0,0,0,0,'Tkashi Fetish - On click - add item 60291'),
(43977,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tkashi Fetish - On click - despawn');
DELETE FROM `creature_loot_template` WHERE (`Item`=60274 AND `Entry` IN (4457,4458,4460,4461)) OR (`Item`=60213 AND `Entry` IN (689)) OR (`Item`=58490 AND `Entry` IN (4260)) OR (`Item`=58491 AND `Entry` IN (4260)) OR (`Item`=60270 AND `Entry` IN (587,588,595,597,660,671,694,697,699,701,702)) OR (`Item`=60271 AND `Entry` IN (587,588,595,597,660,671,694,697,699,701,702)) OR (`Item`=60272 AND `Entry` IN (587,588,595,597,660,671,694,697,699,701,702));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(4457,60274,60,1,1,0,1,1,'Murkgill Forager - 바다 소금'),
(4458,60274,60,1,1,0,1,1,'Murkgill Hunter - 바다 소금'),
(4460,60274,60,1,1,0,1,1,'Murkgill Coldbringer - 바다 소금'),
(4461,60274,60,1,1,0,1,1,'Murkgill Warrior - 바다 소금'),
(689,60213,70,1,1,0,1,1,'Crystal Spine Basilisk - 수정가시바실리스크 피'),
(4260,58490,100,1,1,0,1,1,'Venture Co. Shredder - 열린 모쉬오그 노획물'),
(4260,58491,40,0,1,0,1,1,'Venture Co. Shredder - 손상된 모쉬오그 손'),
(587,60270,25,1,1,0,1,1,'Bloodscalp Warrior - 출칼루의 상징'),
(588,60270,25,1,1,0,1,1,'Bloodscalp Scout - 출칼루의 상징'),
(595,60270,25,1,1,0,1,1,'Bloodscalp Hunter - 출칼루의 상징'),
(597,60270,25,1,1,0,1,1,'Bloodscalp Berserker - 출칼루의 상징'),
(660,60270,25,1,1,0,1,1,'Bloodscalp Witch Doctor - 출칼루의 상징'),
(671,60270,25,1,1,0,1,1,'Bloodscalp Headhunter - 출칼루의 상징'),
(694,60270,25,1,1,0,1,1,'Bloodscalp Axe Thrower - 출칼루의 상징'),
(697,60270,25,1,1,0,1,1,'Bloodscalp Shaman - 출칼루의 상징'),
(699,60270,25,1,1,0,1,1,'Bloodscalp Beastmaster - 출칼루의 상징'),
(701,60270,25,1,1,0,1,1,'Bloodscalp Mystic - 출칼루의 상징'),
(702,60270,25,1,1,0,1,1,'Bloodscalp Scavenger - 출칼루의 상징'),
(587,60271,25,1,1,0,1,1,'Bloodscalp Warrior - 마함바의 상징'),
(588,60271,25,1,1,0,1,1,'Bloodscalp Scout - 마함바의 상징'),
(595,60271,25,1,1,0,1,1,'Bloodscalp Hunter - 마함바의 상징'),
(597,60271,25,1,1,0,1,1,'Bloodscalp Berserker - 마함바의 상징'),
(660,60271,25,1,1,0,1,1,'Bloodscalp Witch Doctor - 마함바의 상징'),
(671,60271,25,1,1,0,1,1,'Bloodscalp Headhunter - 마함바의 상징'),
(694,60271,25,1,1,0,1,1,'Bloodscalp Axe Thrower - 마함바의 상징'),
(697,60271,25,1,1,0,1,1,'Bloodscalp Shaman - 마함바의 상징'),
(699,60271,25,1,1,0,1,1,'Bloodscalp Beastmaster - 마함바의 상징'),
(701,60271,25,1,1,0,1,1,'Bloodscalp Mystic - 마함바의 상징'),
(702,60271,25,1,1,0,1,1,'Bloodscalp Scavenger - 마함바의 상징'),
(587,60272,25,1,1,0,1,1,'Bloodscalp Warrior - 포게얀의 상징'),
(588,60272,25,1,1,0,1,1,'Bloodscalp Scout - 포게얀의 상징'),
(595,60272,25,1,1,0,1,1,'Bloodscalp Hunter - 포게얀의 상징'),
(597,60272,25,1,1,0,1,1,'Bloodscalp Berserker - 포게얀의 상징'),
(660,60272,25,1,1,0,1,1,'Bloodscalp Witch Doctor - 포게얀의 상징'),
(671,60272,25,1,1,0,1,1,'Bloodscalp Headhunter - 포게얀의 상징'),
(694,60272,25,1,1,0,1,1,'Bloodscalp Axe Thrower - 포게얀의 상징'),
(697,60272,25,1,1,0,1,1,'Bloodscalp Shaman - 포게얀의 상징'),
(699,60272,25,1,1,0,1,1,'Bloodscalp Beastmaster - 포게얀의 상징'),
(701,60272,25,1,1,0,1,1,'Bloodscalp Mystic - 포게얀의 상징'),
(702,60272,25,1,1,0,1,1,'Bloodscalp Scavenger - 포게얀의 상징');

-- ---------------------------------------------------------------------------
-- Southern Barrens (zone 4709), loremaster needs 50 (Alliance) and 40 (Horde) quests: missing characters, item sources and quest credits.
-- achievements: 4937, 4981
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=22771 AND `command`=10 AND `datalong`=37513;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (22771,1,10,37513,300000,0,-1856,-1827,90.55,0);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~33554432 WHERE `entry` IN (37977);
UPDATE `creature_template` SET `lootid`=37738 WHERE `entry` IN (37738);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (37843);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37843,37091,39155,38805,38818,38820,38872,39315);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256 WHERE `entry` IN (37513);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (38872);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|33554432,`flags_extra`=`flags_extra`|128 WHERE `entry` IN (39315);
DELETE FROM `creature` WHERE `guid` BETWEEN 470310 AND 470325;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470310,37837,1,4709,4853,1,169,-3241,-1725,92.4,2,120,0,0), -- Warlord Bloodhilt
(470311,37153,1,4709,4985,1,169,-618,-1435,156.57,1,120,0,0), -- Holgom
(470312,37843,1,4709,4853,1,169,-3180,-1681,93.76,0,120,0,0), -- Gar'dul Top of Tower Quest Credit
(470313,39220,1,4709,4856,1,169,-4093,-2312,125.01,1,120,0,0), -- Wounded Bael'dun Officer
(470314,38152,1,4709,4856,1,169,-4098,-2370,126.225,1,120,0,0), -- Weezil Slipshadow
(470315,39188,1,4709,4856,1,169,-4077,-2294,124.86,2,120,0,0), -- Marley Twinbraid
(470316,3454,1,4709,4847,1,169,-1993,-3731,5.36,2,120,0,0), -- Cannoneer Smythe
(470317,38872,1,4709,4845,1,169,-2102,-2582,93.5,1,120,0,0), -- Ambassador Gaines
(470318,39315,1,4709,4709,1,169,-3484.075,-1625.675,97.383,0,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470319,39315,1,4709,4709,1,169,-3467.275,-1624.875,97.939,1,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470320,39315,1,4709,4709,1,169,-3460.075,-1611.275,97.188,2,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470321,39315,1,4709,4709,1,169,-3457.675,-1599.275,97.188,3,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470322,39315,1,4709,4709,1,169,-3484.875,-1588.875,95.089,4,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470323,39315,1,4709,4709,1,169,-3566.475,-1570.475,105.572,5,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470324,39315,1,4709,4709,1,169,-3580.075,-1621.675,102.521,6,120,0,0), -- Frazzlecraz Explosive Kill Credit
(470325,39315,1,4709,4709,1,169,-3566.475,-1624.875,102.521,7,120,0,0); -- Frazzlecraz Explosive Kill Credit
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=37977 AND `id` IN (2,3)) OR (`entryorguid`=37922 AND `id` IN (2,3)) OR (`entryorguid`=37923 AND `id` IN (2,3)) OR (`entryorguid`=37925 AND `id` IN (2,3)) OR (`entryorguid`=37843 AND `id` IN (0)) OR (`entryorguid`=37811 AND `id` IN (2)) OR (`entryorguid`=37090 AND `id` IN (2)) OR (`entryorguid`=37091 AND `id` IN (0)) OR (`entryorguid`=39155 AND `id` IN (0)) OR (`entryorguid`=38805 AND `id` IN (0,1)) OR (`entryorguid`=38818 AND `id` IN (0)) OR (`entryorguid`=38820 AND `id` IN (0)) OR (`entryorguid`=37743 AND `id` IN (4,5)) OR (`entryorguid`=38872 AND `id` IN (0,1)) OR (`entryorguid`=39315 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37977,0,2,3,8,0,100,0,70885,0,0,0,0,97,20,8,0,0,0,0,7,0,0,0,0,0,0,0,'Wildhammer Mercenary - On spell ''Hook Shot'' hit - jump to player'),
(37977,0,3,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wildhammer Mercenary - On spell hit - attack player'),
(37922,0,2,3,8,0,100,0,70813,0,0,0,0,56,49945,1,0,0,0,0,7,0,0,0,0,0,0,0,'Desolation Raider - On spell 70813 hit - add item 49945'),
(37922,0,3,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Desolation Raider - On spell hit - despawn'),
(37923,0,2,3,8,0,100,0,70813,0,0,0,0,56,49945,1,0,0,0,0,7,0,0,0,0,0,0,0,'Triumph Vanguard - On spell 70813 hit - add item 49945'),
(37923,0,3,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Triumph Vanguard - On spell hit - despawn'),
(37925,0,2,3,8,0,100,0,70813,0,0,0,0,56,49945,1,0,0,0,0,7,0,0,0,0,0,0,0,'Sapper Specialist - On spell 70813 hit - add item 49945'),
(37925,0,3,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sapper Specialist - On spell hit - despawn'),
(37843,0,0,0,10,0,100,0,1,14,2000,2000,1,134,70584,2,0,0,0,0,7,0,0,0,0,0,0,0,'Gar''dul Top of Tower Quest Credit - On player within 14 yd - quest credit 37843'),
(37811,0,2,0,62,0,100,0,10938,0,0,0,0,134,70615,2,0,0,0,0,7,0,0,0,0,0,0,0,'Warlord Gar''dul - On Gossip Option 0 Selected - quest credit ''Relieved of command'''),
(37090,0,2,0,8,0,100,0,70458,0,20000,20000,0,33,37726,0,0,0,0,0,7,0,0,0,0,0,0,0,'Deviate Terrortooth - On spell 70458 hit - quest credit 37726'),
(37091,0,0,0,8,0,100,0,70458,0,20000,20000,0,33,37726,0,0,0,0,0,7,0,0,0,0,0,0,0,'Deviate Plainstrider - On spell 70458 hit - quest credit 37726'),
(39155,0,0,0,64,0,100,0,0,0,0,0,0,134,73591,2,0,0,0,0,7,0,0,0,0,0,0,0,'Marley Twinbraid - On gossip hello - quest credit 39187'),
(38805,0,0,1,8,0,100,0,72925,0,0,0,0,33,38805,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wounded Defender - On spell 72925 hit - quest credit 38805'),
(38805,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Defender - On spell hit - despawn'),
(38818,0,0,0,8,0,100,0,72940,0,60000,60000,0,33,38818,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rageroar Catapult - On spell 72940 hit - quest credit 38818'),
(38820,0,0,0,8,0,100,0,72940,0,60000,60000,0,33,38820,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rageroar Blade Thrower - On spell 72940 hit - quest credit 38820'),
(37743,0,4,5,8,0,100,0,73387,0,0,0,0,33,39050,0,0,0,0,0,7,0,0,0,0,0,0,0,'Taurajo Looter - On spell 73387 hit - quest credit 39050'),
(37743,0,5,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Taurajo Looter - On spell hit - despawn'),
(38872,0,0,1,64,0,100,0,0,0,0,0,0,134,73118,2,0,0,0,0,7,0,0,0,0,0,0,0,'Ambassador Gaines - On gossip hello - quest credit 38872'),
(38872,0,1,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ambassador Gaines - On gossip hello - despawn'),
(39315,0,0,0,10,0,100,0,1,6,60000,60000,1,33,39315,0,0,0,0,0,7,0,0,0,0,0,0,0,'Frazzlecraz Explosive Kill Credit - On player within 6 yd - quest credit 39315');
DELETE FROM `creature_loot_template` WHERE (`Item`=49875 AND `Entry` IN (37738)) OR (`Item`=52198 AND `Entry` IN (3240));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(37738,49875,100,1,1,0,1,1,'Enervated Adder - 무력한 살무사'),
(3240,52198,60,1,1,0,1,1,'Stormsnout - 신선한 폭풍주둥이도마뱀 스테이크');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=70615 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,70615,0,0,31,0,4,0,0,0,'Spell 70615 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=72940 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,72940,0,0,31,0,3,38818,0,0,'Spell 72940 - target Rageroar Catapult'),
(13,1,72940,0,1,31,0,3,38820,0,0,'Spell 72940 - target Rageroar Blade Thrower');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=73118 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,73118,0,0,31,0,4,0,0,0,'Spell 73118 - targets players');

-- ---------------------------------------------------------------------------
-- Hillsbrad Foothills (zone 267), loremaster needs 50 quests: missing characters, item sources and quest credits.
-- achievements: 4895
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (47444,47443,47442);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47444,47443,47442,47872,48862,48864,48865,48867);
UPDATE `creature_template` SET `lootid`=47203 WHERE `entry` IN (47203);
DELETE FROM `creature` WHERE `guid` BETWEEN 470326 AND 470333;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470326,47444,0,267,285,1,169,-578,423,79.87,4,120,0,0), -- Dumass
(470327,47443,0,267,285,1,169,-575,423,80.26,4,120,0,0), -- Kingslayer Orkus
(470328,47442,0,267,285,1,169,-572,423,80.38,4,120,0,0), -- Johnny Awesome
(470329,48218,0,267,896,1,169,-1252,432,3.47,1,120,0,0), -- Kingslayer Orkus
(470330,48470,0,267,896,1,169,-1256,430,5,1,120,0,0), -- Kingslayer Orkus
(470331,47869,0,267,286,1,169,-444,-111,54.15,1,120,0,0), -- Johnny Awesome
(470332,48021,0,267,286,1,169,-345,-5,52.68,1,120,0,0), -- Johnny Awesome
(470333,48503,0,267,896,1,169,-1260,432,11,1,120,0,0); -- Kingslayer Orkus
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270043 AND 270043;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270043,207143,0,267,896,1,169,-1337,552,101.12,0,0,1,30,100,1); -- Alliance Battle Plans
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=48269 AND `id` IN (3)) OR (`entryorguid`=48741 AND `id` IN (3,4)) OR (`entryorguid`=48742 AND `id` IN (3,4)) OR (`entryorguid`=47444 AND `id` IN (0)) OR (`entryorguid`=47443 AND `id` IN (0)) OR (`entryorguid`=47442 AND `id` IN (0)) OR (`entryorguid`=2374 AND `id` IN (1)) OR (`entryorguid`=2375 AND `id` IN (1)) OR (`entryorguid`=2377 AND `id` IN (1)) OR (`entryorguid`=47872 AND `id` IN (0,1)) OR (`entryorguid`=48187 AND `id` IN (3,4)) OR (`entryorguid`=48862 AND `id` IN (0)) OR (`entryorguid`=48864 AND `id` IN (0)) OR (`entryorguid`=48865 AND `id` IN (0)) OR (`entryorguid`=48867 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48269,0,3,0,8,0,100,0,89824,0,60000,60000,0,33,48269,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dark Ranger - On spell 89824 hit - quest credit 48269'),
(48741,0,3,4,8,0,100,0,90976,0,0,0,0,33,48752,0,0,0,0,0,7,0,0,0,0,0,0,0,'SI:7 Operative - On spell 90976 hit - quest credit 48752'),
(48741,0,4,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Operative - On spell hit - despawn'),
(48742,0,3,4,8,0,100,0,90976,0,0,0,0,33,48752,0,0,0,0,0,7,0,0,0,0,0,0,0,'SI:7 Assassin - On spell 90976 hit - quest credit 48752'),
(48742,0,4,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'SI:7 Assassin - On spell hit - despawn'),
(47444,0,0,0,64,0,100,0,0,0,0,0,0,33,47444,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dumass - On gossip hello - quest credit 47444'),
(47443,0,0,0,64,0,100,0,0,0,0,0,0,33,47443,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kingslayer Orkus - On gossip hello - quest credit 47443'),
(47442,0,0,0,64,0,100,0,0,0,0,0,0,33,47442,0,0,0,0,0,7,0,0,0,0,0,0,0,'Johnny Awesome - On gossip hello - quest credit 47442'),
(2374,0,1,0,6,0,100,0,0,0,0,0,0,33,47752,0,0,0,0,0,7,0,0,0,0,0,0,0,'Torn Fin Muckdweller - On death - quest credit 47752'),
(2375,0,1,0,6,0,100,0,0,0,0,0,0,33,47752,0,0,0,0,0,7,0,0,0,0,0,0,0,'Torn Fin Coastrunner - On death - quest credit 47752'),
(2377,0,1,0,6,0,100,0,0,0,0,0,0,33,47752,0,0,0,0,0,7,0,0,0,0,0,0,0,'Torn Fin Tidehunter - On death - quest credit 47752'),
(47872,0,0,1,8,0,100,0,89089,0,0,0,0,33,47872,0,0,0,0,0,7,0,0,0,0,0,0,0,'Human Seedling - On spell 89089 hit - quest credit 47872'),
(47872,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Human Seedling - On spell hit - despawn'),
(48187,0,3,4,8,0,100,0,90679,0,0,0,0,33,48684,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hill Fawn - On spell 90679 hit - quest credit 48684'),
(48187,0,4,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hill Fawn - On spell hit - despawn'),
(48862,0,0,0,8,0,100,0,91085,0,0,0,0,33,48862,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sofera''s Naze Credit - On spell 91085 hit - quest credit 48862'),
(48864,0,0,0,8,0,100,0,91085,0,0,0,0,33,48864,0,0,0,0,0,7,0,0,0,0,0,0,0,'Corrahn''s Dagger Credit - On spell 91085 hit - quest credit 48864'),
(48865,0,0,0,8,0,100,0,91085,0,0,0,0,33,48865,0,0,0,0,0,7,0,0,0,0,0,0,0,'The Headland Credit - On spell 91085 hit - quest credit 48865'),
(48867,0,0,0,8,0,100,0,91085,0,0,0,0,33,48867,0,0,0,0,0,7,0,0,0,0,0,0,0,'Gavin''s Naze Credit - On spell 91085 hit - quest credit 48867');
DELETE FROM `creature_loot_template` WHERE (`Item`=63029 AND `Entry` IN (47203)) OR (`Item`=63686 AND `Entry` IN (2368,2369,2370,2371));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(47203,63029,100,1,1,0,2,4,'Creeper Egg - 광산거미 알'),
(2368,63686,15,0,1,0,1,1,'Daggerspine Shorestalker - 비수가시 공격 계획서'),
(2369,63686,15,0,1,0,1,1,'Daggerspine Shorehunter - 비수가시 공격 계획서'),
(2370,63686,15,0,1,0,1,1,'Daggerspine Screamer - 비수가시 공격 계획서'),
(2371,63686,15,0,1,0,1,1,'Daggerspine Siren - 비수가시 공격 계획서');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=90679 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,90679,0,0,31,0,3,48187,0,0,'Spell 90679 - target Hill Fawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=91085 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,91085,0,0,31,0,3,48862,0,0,'Spell 91085 - target Sofera''s Naze Credit'),
(13,1,91085,0,1,31,0,3,48864,0,0,'Spell 91085 - target Corrahn''s Dagger Credit'),
(13,1,91085,0,2,31,0,3,48865,0,0,'Spell 91085 - target The Headland Credit'),
(13,1,91085,0,3,31,0,3,48867,0,0,'Spell 91085 - target Gavin''s Naze Credit');

-- ---------------------------------------------------------------------------
-- Winterspring (zone 618), loremaster needs 58 quests: missing characters, item sources and quest credits.
-- achievements: 4940
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=9571 AND `command`=10 AND `datalong`=15623;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (9571,1,10,15623,300000,0,6745,-5147,731.21,0);
DELETE FROM `creature_questender` WHERE `id`=9298 AND `quest`=28462;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (9298,28462);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (49233);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (49233,49177,50291);
DELETE FROM `creature` WHERE `guid` BETWEEN 470334 AND 470336;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470334,48658,1,618,2251,1,169,6544,-4111,663.51,1,120,0,0), -- Kaldorei Spirit
(470335,48659,1,618,2251,1,169,6539,-4116,664.71,1,120,0,0), -- Quel'dorei Spirit
(470336,48660,1,618,2251,1,169,6536,-4109,662.95,1,120,0,0); -- Sin'dorei Spirit
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=49233 AND `id` IN (0,1)) OR (`entryorguid`=49177 AND `id` IN (0)) OR (`entryorguid`=50291 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49233,0,0,1,64,0,100,0,0,0,0,0,0,56,64662,1,0,0,0,0,7,0,0,0,0,0,0,0,'Solid Ice - On click - add item 64662'),
(49233,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Solid Ice - On click - despawn'),
(49177,0,0,0,8,0,100,0,91647,0,60000,60000,0,33,49177,0,0,0,0,0,7,0,0,0,0,0,0,0,'Winterfall Earth Totem - On spell 91647 hit - quest credit 49177'),
(50291,0,0,1,8,0,100,0,93392,0,0,0,0,134,93394,2,0,0,0,0,7,0,0,0,0,0,0,0,'Arcane Tesseract - On spell 93392 hit - quest credit 50291'),
(50291,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arcane Tesseract - On spell hit - despawn');
DELETE FROM `creature_loot_template` WHERE (`Item`=64353 AND `Entry` IN (7438,7439,7440,7441,7442,10916)) OR (`Item`=21145 AND `Entry` IN (15623));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(7438,64353,15,0,1,0,1,1,'Winterfall Ursa - 빈 화주 시험관'),
(7439,64353,15,0,1,0,1,1,'Winterfall Shaman - 빈 화주 시험관'),
(7440,64353,15,0,1,0,1,1,'Winterfall Den Watcher - 빈 화주 시험관'),
(7441,64353,15,0,1,0,1,1,'Winterfall Totemic - 빈 화주 시험관'),
(7442,64353,15,0,1,0,1,1,'Winterfall Pathfinder - 빈 화주 시험관'),
(10916,64353,15,0,1,0,1,1,'Winterfall Runner - 빈 화주 시험관'),
(15623,21145,100,1,1,0,1,1,'Xandivious - 잔디비어스의 정수');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=93392 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,93392,0,0,31,0,3,50291,0,0,'Spell 93392 - target Arcane Tesseract');

-- ---------------------------------------------------------------------------
-- Twilight Highlands (zone 4922), loremaster needs 120 (Alliance) and 95 (Horde) quests: quest credits, missing characters and item sources.
-- achievements: 4873, 5501
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (49143,45508,45506);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (49143,45508,45506,45708,45503,46609,47605,47855,47874,46848,47539);
DELETE FROM `creature` WHERE `guid` BETWEEN 470337 AND 470346;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470337,45708,0,4922,5155,1,169,-3064,-3979,266.98,1,120,0,0), -- Lirastrasza
(470338,46273,0,4922,5473,1,169,-4974,-4455,334.39,0,180,0,0), -- Debilitated Apexar
(470339,46270,0,4922,5473,1,169,-5020,-4782,328.42,0,180,0,0), -- Debilitated Aetharon
(470340,46272,0,4922,5563,1,169,-4344,-4160,328.98,0,180,0,0), -- Debilitated Edemantus
(470341,47611,0,4922,5462,1,327,-4032,-3978,181.16,2,120,0,0), -- Highbank Lieutenant
(470342,47611,0,4922,5462,1,327,-4007,-3978,178.92,2,120,0,0), -- Highbank Lieutenant
(470343,47374,0,4922,5462,1,327,-4002,-3978,178.34,2,120,0,0), -- Patch
(470344,47374,0,4922,1037,1,169,-4141,-3614,211.68,2,120,0,0), -- Patch
(470345,46513,0,38,38,1,169,-5196,-4238,296.9,2,120,0,0), -- Initiate Goldmine
(470346,46513,0,4922,4922,1,169,-5445,-4430,304,2,120,0,0); -- Initiate Goldmine
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=49143 AND `id` IN (0,1)) OR (`entryorguid`=45508 AND `id` IN (0,1)) OR (`entryorguid`=45506 AND `id` IN (0,1)) OR (`entryorguid`=45708 AND `id` IN (0)) OR (`entryorguid`=45503 AND `id` IN (0,1)) OR (`entryorguid`=46609 AND `id` IN (0,1)) OR (`entryorguid`=47605 AND `id` IN (0)) OR (`entryorguid`=47855 AND `id` IN (0)) OR (`entryorguid`=47874 AND `id` IN (0)) OR (`entryorguid`=46848 AND `id` IN (0)) OR (`entryorguid`=47539 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49143,0,0,1,64,0,100,0,0,0,0,0,0,56,64585,1,0,0,0,0,7,0,0,0,0,0,0,0,'Cannon Powder Barrel - On click - add item 64585'),
(49143,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cannon Powder Barrel - On click - despawn'),
(45508,0,0,1,64,0,100,0,0,0,0,0,0,56,61317,1,0,0,0,0,7,0,0,0,0,0,0,0,'Vermillion Egg - On click - add item 61317'),
(45508,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vermillion Egg - On click - despawn'),
(45506,0,0,1,64,0,100,0,0,0,0,0,0,56,61317,1,0,0,0,0,7,0,0,0,0,0,0,0,'Vermillion Egg - On click - add item 61317'),
(45506,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vermillion Egg - On click - despawn'),
(45708,0,0,0,10,0,100,0,1,20,2000,2000,1,33,45708,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lirastrasza - On player within 20 yd - quest credit 45708'),
(45503,0,0,1,8,0,100,0,85389,0,0,0,0,33,45503,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vermillion Sentinel - On spell 85389 hit - quest credit 45503'),
(45503,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vermillion Sentinel - On spell hit - despawn'),
(46609,0,0,1,64,0,100,0,0,0,0,0,0,33,46609,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dunwald Victim - On gossip hello - quest credit 46609'),
(46609,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Dunwald Victim - On gossip hello - despawn'),
(47605,0,0,0,64,0,100,0,0,0,0,0,0,33,47605,0,0,0,0,0,7,0,0,0,0,0,0,0,'Calen - On gossip hello - quest credit 47605'),
(47855,0,0,0,8,0,100,0,89008,0,5000,5000,0,33,47855,0,0,0,0,0,7,0,0,0,0,0,0,0,'Obsidian Hatchling Controller - On spell 89008 hit - quest credit 47855'),
(47874,0,0,0,10,0,100,0,1,20,2000,2000,1,33,47874,0,0,0,0,0,7,0,0,0,0,0,0,0,'Obsidian Lair Pathing Credit - On player within 20 yd - quest credit 47874'),
(46848,0,0,0,54,0,100,0,0,0,0,0,0,33,46819,0,0,0,0,0,23,0,0,0,0,0,0,0,'"Water of Life" Speech Controller Bunny - On summoned - quest credit 46819 for the summoner'),
(47539,0,0,0,10,0,100,0,1,20,2000,2000,1,134,88652,2,0,0,0,0,7,0,0,0,0,0,0,0,'Dragonmaw Gate Controller - On player within 20 yd - quest credit 47539');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89008 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,89008,0,0,31,0,3,47855,0,0,'Spell 89008 - target Obsidian Hatchling Controller');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=88652 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,88652,0,0,31,0,4,0,0,0,'Spell 88652 - targets players');

-- ---------------------------------------------------------------------------
-- Northern Barrens (zone 17), loremaster needs 70 quests: quest credits, missing characters and enemies.
-- achievements: 4933
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (34962,34963,34964,34631);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34962,34963,34964,34578,34258,34631,52171,34285,34831,44058);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (52171,34285);
DELETE FROM `creature` WHERE `guid` BETWEEN 470347 AND 470352;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470347,34964,1,17,17,1,169,-1089,-2697,118.02,0,120,0,0), -- Red Raptor Quest Credit
(470348,34962,1,17,17,1,169,-1122,-2578,125.74,0,120,0,0), -- Yellow Raptor Quest Credit
(470349,34963,1,17,17,1,169,-1084,-2617,91.87,0,120,0,0), -- Blue Raptor Quest Credit
(470350,34631,1,17,17,1,169,-1480,-3296,210.87,0,120,0,0), -- Tonga Runetotem's Quest Marker
(470351,34635,1,17,388,1,169,-1156,-2956,93.58,0,180,0,0), -- Kurak
(470352,34828,1,17,17,1,169,-638,-3382,91.77,1,120,0,0); -- Kala'ma
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=34962 AND `id` IN (0)) OR (`entryorguid`=34963 AND `id` IN (0)) OR (`entryorguid`=34964 AND `id` IN (0)) OR (`entryorguid`=34578 AND `id` IN (0,1)) OR (`entryorguid`=34258 AND `id` IN (0)) OR (`entryorguid`=34631 AND `id` IN (0)) OR (`entryorguid`=52171 AND `id` IN (0,1)) OR (`entryorguid`=34285 AND `id` IN (0,1)) OR (`entryorguid`=34831 AND `id` IN (0)) OR (`entryorguid`=44058 AND `id` IN (0)) OR (`entryorguid`=3442 AND `id` IN (2)));
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND ((`entryorguid`=344250 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34962,0,0,0,8,0,100,0,5316,0,0,0,0,33,34962,0,0,0,0,0,7,0,0,0,0,0,0,0,'Yellow Raptor Quest Credit - On spell 5316 hit - quest credit 34962'),
(34963,0,0,0,8,0,100,0,5316,0,0,0,0,33,34963,0,0,0,0,0,7,0,0,0,0,0,0,0,'Blue Raptor Quest Credit - On spell 5316 hit - quest credit 34963'),
(34964,0,0,0,8,0,100,0,5316,0,0,0,0,33,34964,0,0,0,0,0,7,0,0,0,0,0,0,0,'Red Raptor Quest Credit - On spell 5316 hit - quest credit 34964'),
(34578,0,0,0,64,0,100,0,0,0,0,0,0,33,52445,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rocco Whipshank - On gossip hello - quest credit 52445'),
(34578,0,1,0,64,0,100,0,0,0,0,0,0,33,52303,0,0,0,0,0,7,0,0,0,0,0,0,0,'Rocco Whipshank - On gossip hello - quest credit 52303'),
(34258,0,0,0,64,0,100,0,0,0,0,0,0,33,53613,0,0,0,0,0,7,0,0,0,0,0,0,0,'Halga Bloodeye - On gossip hello - quest credit 53613'),
(34631,0,0,0,10,0,100,0,1,20,2000,2000,1,33,34631,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tonga Runetotem''s Quest Marker - On player within 20 yd - quest credit 34631'),
(52171,0,0,1,64,0,100,0,0,0,0,0,0,33,52166,0,0,0,0,0,7,0,0,0,0,0,0,0,'Muddy Tracks - On gossip hello - quest credit 52166'),
(52171,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Muddy Tracks - On gossip hello - despawn'),
(34285,0,0,1,64,0,100,0,0,0,0,0,0,33,34285,0,0,0,0,0,7,0,0,0,0,0,0,0,'Trapped Wolf - On gossip hello - quest credit 34285'),
(34285,0,1,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Trapped Wolf - On gossip hello - despawn'),
(34831,0,0,0,54,0,100,0,0,0,0,0,0,56,46851,1,0,0,0,0,23,0,0,0,0,0,0,0,'Waptor Twap - On summoned - add item 46851 to the summoner'),
(44058,0,0,0,64,0,100,0,0,0,0,0,0,33,44054,0,0,0,0,0,7,0,0,0,0,0,0,0,'Horton Hornblower - On gossip hello - quest credit 44054'),
(3442,0,2,0,19,0,100,0,29094,0,0,0,0,80,344250,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sputtervalve - On quest ''The Short Way Home'' accepted - run script'),
(344250,9,0,0,0,0,100,0,3000,3000,0,0,0,33,52360,0,0,0,0,0,7,0,0,0,0,0,0,0,'List 344250 - Sputtervalve - quest credit 52360'),
(344250,9,1,0,0,0,100,0,1000,1000,0,0,0,62,1,0,0,0,0,0,7,0,0,0,58,-1548,92.3,3.6,'List 344250 - Sputtervalve - bring the player to Darsok''s Outpost');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=5316 AND `SourceGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,5316,0,0,31,0,3,34962,0,0,'Spell 5316 - target Yellow Raptor Quest Credit'),
(13,2,5316,0,1,31,0,3,34963,0,0,'Spell 5316 - target Blue Raptor Quest Credit'),
(13,2,5316,0,2,31,0,3,34964,0,0,'Spell 5316 - target Red Raptor Quest Credit');

-- ---------------------------------------------------------------------------
-- Blasted Lands (zone 4), loremaster needs 35 quests: missing characters and item source.
-- achievements: 4909
-- ---------------------------------------------------------------------------
DELETE FROM `creature` WHERE `guid` BETWEEN 470353 AND 470354;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470353,41173,0,8,8,1,169,-10648,-3103,24.401,0,300,0,0), -- Chief Prospector Hondo
(470354,42348,0,4,4,1,169,-12271,-2920,97.58,1,120,0,0); -- Elijah Dawnflight
DELETE FROM `gameobject_loot_template` WHERE (`Item`=10753 AND `Entry` IN (29600));
INSERT INTO `gameobject_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(29600,10753,100,1,1,0,1,1,'Head of Grol - 그롤의 아뮬렛');

-- ---------------------------------------------------------------------------
-- Redridge Mountains (zone 44), loremaster needs 40 quests: Bravo Company at its camps and item sources.
-- achievements: 4902
-- ---------------------------------------------------------------------------
DELETE FROM `creature` WHERE `guid` BETWEEN 470355 AND 470359 OR `guid` BETWEEN 471100 AND 471106;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470355,43458,0,44,5326,1,169,-9463,-2829,65.38,1,120,0,0), -- John J. Keeshan
(470356,43459,0,44,5326,1,169,-9466,-2826,65.38,1,120,0,0), -- Messner
(470357,43462,0,44,5326,1,169,-9466,-2829,65.38,1,120,0,0), -- Danforth
(470358,43611,0,44,5324,1,169,-9636,-3475,122.06,1,120,0,0), -- John J. Keeshan
(470359,43508,0,44,44,1,169,-9676,-2842,52.01,1,120,0,0), -- Brubaker
(471100,43300,0,44,97,1,169,-9228.4,-2701.96,89.2,5.88,120,0,0), -- Messner, freed
(471101,43305,0,44,996,1,169,-8714.95,-2344.81,156.4,5.32,120,0,0), -- Jorgensen, freed
(471102,43303,0,44,998,1,169,-8693.86,-2149.69,158.57,4.78,120,0,0), -- Krakauer, freed
(471103,43302,0,44,998,1,169,-8805.8,-2204.3,131.65,2.53,120,0,0), -- Danforth, freed
(471104,43461,0,44,5326,1,169,-9460,-2826,65.38,1,120,0,0), -- Krakauer
(471105,43460,0,44,5326,1,169,-9460,-2832,65.38,1,120,0,0), -- Jorgensen
(471106,43607,0,44,5324,1,169,-9633,-3478,122.06,1,120,0,0); -- Danforth
-- The freed men of Bravo Company follow the player in the original. Here each of them waits beside his cage, he is only seen between his liberation and the next one
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 471100 AND 471103;
INSERT INTO `creature_addon` (`guid`,`auras`) VALUES (471100,'49415'),(471101,'49415'),(471102,'49415'),(471103,'82358');
DELETE FROM `spell_area` WHERE (`spell`=49417 AND `area` IN (97,996,998)) OR (`spell`=94567 AND `area`=998);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49417,97,26587,26560,0,0,2,3,64,11),
(49417,996,26560,26561,0,0,2,3,64,11),
(49417,998,26561,26562,0,0,2,3,64,11),
(94567,998,26562,26563,0,0,2,3,64,11);
UPDATE `quest_template_addon` SET `PrevQuestID`=26587 WHERE `ID`=26560;
UPDATE `quest_template_addon` SET `PrevQuestID`=26560 WHERE `ID`=26561;
UPDATE `quest_template_addon` SET `PrevQuestID`=26561 WHERE `ID`=26562;
UPDATE `quest_template_addon` SET `PrevQuestID`=26562 WHERE `ID`=26563;
DELETE FROM `creature_loot_template` WHERE (`Item`=59522 AND `Entry` IN (703)) OR (`Item`=58952 AND `Entry` IN (615,4463,4462));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(703,59522,100,1,1,0,1,1,'General Fangore - 일갈라의 열쇠'),
(615,58952,50,1,1,0,1,1,'Blackrock Tracker - 검은바위 망원경'),
(4463,58952,50,1,1,0,1,1,'Blackrock Summoner - 검은바위 망원경'),
(4462,58952,50,1,1,0,1,1,'Blackrock Hunter - 검은바위 망원경');

-- ---------------------------------------------------------------------------
-- Searing Gorge (zone 51), loremaster needs 35 quests: Lunk, Dig-Boss Dinwhisker and item sources.
-- achievements: 4910
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (47278);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47278);
DELETE FROM `creature` WHERE `guid` BETWEEN 470360 AND 470362;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470360,47429,0,51,5628,1,169,-7110,-1212,308.65,1,120,0,0), -- Lunk
(470361,47429,0,51,1446,1,169,-6487,-1193,183.212,1,120,0,0), -- Lunk
(470362,47271,0,51,246,1,169,-6768,-1493,181.69,0,300,0,0); -- Dig-Boss Dinwhisker
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=47278 AND `id` IN (0,1)) OR (`entryorguid`=5840 AND `id` IN (1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47278,0,0,1,64,0,100,0,0,0,0,0,0,56,62934,1,0,0,0,0,7,0,0,0,0,0,0,0,'Ash Chicken - On click - add item 62934'),
(47278,0,1,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Ash Chicken - On click - despawn'),
(5840,0,1,0,6,0,100,0,0,0,0,0,0,33,47381,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dark Iron Steamsmith - On death - quest credit 47381');
DELETE FROM `creature_loot_template` WHERE (`Item`=62914 AND `Entry` IN (9318)) OR (`Item`=62806 AND `Entry` IN (47271)) OR (`Item`=62933 AND `Entry` IN (5840));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(9318,62914,70,1,1,0,1,1,'Incendosaur - 불꽃 모래주머니'),
(47271,62806,100,1,1,0,1,1,'Dig-Boss Dinwhisker - 어두운 잿불'),
(5840,62933,3,0,1,0,1,1,'Dark Iron Steamsmith - 하녀 필라클렌처의 베개');

-- ---------------------------------------------------------------------------
-- Un'Goro Crater (zone 490), loremaster needs 41 quests: item sources and quest credits.
-- achievements: 4939
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `lootid`=38205 WHERE `entry` IN (38205);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (10541,38238,38239,38240);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (38238,38239,38240);
DELETE FROM `creature` WHERE `guid` BETWEEN 470363 AND 470365;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470363,38238,1,490,543,1,169,-7431,-818,-272.83,0,120,0,0), -- Damsel by the Shore
(470364,38239,1,490,543,1,169,-7200,-346,-224.86,0,120,0,0), -- Damsel in the Cliffs
(470365,38240,1,490,4884,1,169,-6522,-549,-269.05,0,120,0,0); -- Damsel of the North
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=10541 AND `id` IN (0)) OR (`entryorguid`=38238 AND `id` IN (0)) OR (`entryorguid`=38239 AND `id` IN (0)) OR (`entryorguid`=38240 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10541,0,0,0,8,0,100,0,16378,0,0,0,0,33,10541,0,0,0,0,0,7,0,0,0,0,0,0,0,'Krakle''s Thermometer - On spell 16378 hit - quest credit 10541'),
(38238,0,0,0,64,0,100,0,0,0,0,0,0,33,38238,0,0,0,0,0,7,0,0,0,0,0,0,0,'Damsel by the Shore - On gossip hello - quest credit 38238'),
(38239,0,0,0,64,0,100,0,0,0,0,0,0,33,38239,0,0,0,0,0,7,0,0,0,0,0,0,0,'Damsel in the Cliffs - On gossip hello - quest credit 38239'),
(38240,0,0,0,64,0,100,0,0,0,0,0,0,33,38240,0,0,0,0,0,7,0,0,0,0,0,0,0,'Damsel of the North - On gossip hello - quest credit 38240');
DELETE FROM `creature_loot_template` WHERE (`Item`=50253 AND `Entry` IN (38205)) OR (`Item`=50371 AND `Entry` IN (6551,6552,6553,6554,6555));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(38205,50253,100,1,1,0,1,1,'Newborn Bloodpetal - 운고로 덩굴손 씨앗'),
(6551,50371,100,1,1,0,6,10,'Gorishi Wasp - 실리시드 다리'),
(6552,50371,100,1,1,0,6,10,'Gorishi Worker - 실리시드 다리'),
(6553,50371,100,1,1,0,6,10,'Gorishi Reaver - 실리시드 다리'),
(6554,50371,100,1,1,0,6,10,'Gorishi Stinger - 실리시드 다리'),
(6555,50371,100,1,1,0,6,10,'Gorishi Tunneler - 실리시드 다리');

-- ---------------------------------------------------------------------------
-- Felwood (zone 361), loremaster needs 55 quests: quest credits, item source and missing enemies.
-- achievements: 4931
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (48077,48457,48317,48454);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (48457,47842,48331);
DELETE FROM `creature` WHERE `guid` BETWEEN 470366 AND 470375;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470366,48352,1,361,5676,1,169,6335,-1578,445.19,0,300,0,0), -- Grolvitar the Everburning
(470367,48311,1,361,5676,1,169,6594.978,-1554.044,483.28,0,90,6,1), -- Talonbranch Prowler
(470368,48311,1,361,5676,1,169,6635.778,-1547.444,478.12,1.7,90,6,1), -- Talonbranch Prowler
(470369,48311,1,361,5676,1,169,6687.378,-1516.244,475.2,3.4,90,6,1), -- Talonbranch Prowler
(470370,48311,1,361,5676,1,169,6637.578,-1360.844,461.01,5.1,90,6,1), -- Talonbranch Prowler
(470371,48311,1,361,5676,1,169,6620.178,-1312.844,454.09,0.52,90,6,1), -- Talonbranch Prowler
(470372,48311,1,361,5676,1,169,6545.778,-1364.444,439.05,2.22,90,6,1), -- Talonbranch Prowler
(470373,48311,1,361,5676,1,169,6528.978,-1413.644,437.71,3.92,90,6,1), -- Talonbranch Prowler
(470374,48311,1,361,5676,1,169,6516.378,-1471.244,439.76,5.62,90,6,1), -- Talonbranch Prowler
(470375,48311,1,361,5676,1,169,6519.978,-1501.244,436.87,1.04,90,6,1); -- Talonbranch Prowler
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=48077 AND `id` IN (0)) OR (`entryorguid`=48457 AND `id` IN (0,1)) OR (`entryorguid`=48317 AND `id` IN (0)) OR (`entryorguid`=47842 AND `id` IN (2,3,4)) OR (`entryorguid`=48454 AND `id` IN (0,1)) OR (`entryorguid`=48331 AND `id` IN (2,3)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48077,0,0,0,8,0,100,0,89406,0,0,0,0,33,48077,0,0,0,0,0,7,0,0,0,0,0,0,0,'Irontree Woods Island - On spell 89406 hit - quest credit 48077'),
(48457,0,0,1,64,0,100,0,0,0,0,0,0,33,48457,0,0,0,0,0,7,0,0,0,0,0,0,0,'Tainted Squirrel - On gossip hello - quest credit 48457'),
(48457,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tainted Squirrel - On gossip hello - despawn'),
(48317,0,0,0,8,0,100,0,89892,0,60000,60000,0,33,48317,0,0,0,0,0,7,0,0,0,0,0,0,0,'Oil Gusher - On spell 89892 hit - quest credit 48317'),
(47842,0,2,3,64,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Navarax - On click - set hostile faction'),
(47842,0,3,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Arch Druid Navarax - On click - attack player'),
(47842,0,4,0,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Arch Druid Navarax - On reset - restore faction'),
(48454,0,0,1,8,0,100,0,90156,0,0,0,0,33,48454,0,0,0,0,0,7,0,0,0,0,0,0,0,'Talonbranch Wisp - On spell 90156 hit - quest credit 48454'),
(48454,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Talonbranch Wisp - On spell hit - despawn'),
(48331,0,2,3,64,0,100,0,0,0,0,0,0,33,48331,0,0,0,0,0,7,0,0,0,0,0,0,0,'Panicking Worker - On gossip hello - quest credit 48331'),
(48331,0,3,0,61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Panicking Worker - On gossip hello - despawn');
DELETE FROM `creature_loot_template` WHERE (`Item`=63695 AND `Entry` IN (9462));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(9462,63695,100,1,1,0,1,1,'Chieftain Bloodmaw - 드리즐의 열쇠');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89406 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,89406,0,0,31,0,3,48077,0,0,'Spell 89406 - target Irontree Woods Island');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89892 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,89892,0,0,31,0,3,48317,0,0,'Spell 89892 - target Oil Gusher');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=90156 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,90156,0,0,31,0,3,48454,0,0,'Spell 90156 - target Talonbranch Wisp');

-- ---------------------------------------------------------------------------
-- The Hinterlands (zone 47), loremaster needs 30 quests: item sources, quest credits and missing enemies.
-- achievements: 4897
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (42689);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42689,43067,43068,43069,42704);
DELETE FROM `creature` WHERE `guid` BETWEEN 470376 AND 470386;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470376,43541,0,47,350,1,169,288.345,-2854.236,114.06,0,90,6,1), -- Deathstalker Invader
(470377,43541,0,47,350,1,169,310.545,-2850.636,114.33,1.7,90,6,1), -- Deathstalker Invader
(470378,43541,0,47,350,1,169,326.145,-2834.436,118.29,3.4,90,6,1), -- Deathstalker Invader
(470379,43541,0,47,350,1,169,328.724,-2752.25,112.487,5.1,90,6,1), -- Deathstalker Invader
(470380,43541,0,47,350,1,169,278.745,-2724.036,100.7,0.52,90,6,1), -- Deathstalker Invader
(470381,43541,0,47,350,1,169,189.345,-2733.636,120.53,2.22,90,6,1), -- Deathstalker Invader
(470382,43541,0,47,350,1,169,185.145,-2750.436,116.49,3.92,90,6,1), -- Deathstalker Invader
(470383,43541,0,47,350,1,169,185.745,-2812.836,114.49,5.62,90,6,1), -- Deathstalker Invader
(470384,43541,0,47,350,1,169,186.345,-2835.036,107.93,1.04,90,6,1), -- Deathstalker Invader
(470385,43541,0,47,350,1,169,207.945,-2850.636,109.59,2.74,90,6,1), -- Deathstalker Invader
(470386,43541,0,47,350,1,169,229.545,-2853.636,110.61,4.44,90,6,1); -- Deathstalker Invader
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=42689 AND `id` IN (0,1)) OR (`entryorguid`=43067 AND `id` IN (0)) OR (`entryorguid`=43068 AND `id` IN (0)) OR (`entryorguid`=43069 AND `id` IN (0)) OR (`entryorguid`=42704 AND `id` IN (0)) OR (`entryorguid`=2657 AND `id` IN (1)) OR (`entryorguid`=42536 AND `id` IN (3)) OR (`entryorguid`=42555 AND `id` IN (4)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42689,0,0,1,64,0,100,0,0,0,0,0,0,56,58120,1,0,0,0,0,7,0,0,0,0,0,0,0,'Skittering Spiderling - On click - add item 58120'),
(42689,0,1,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Skittering Spiderling - On click - despawn'),
(43067,0,0,0,8,0,100,0,80469,0,0,0,0,33,43067,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadra''Alor Northwest Altar Bunny - On spell 80469 hit - quest credit 43067'),
(43068,0,0,0,8,0,100,0,80469,0,0,0,0,33,43068,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadra''Alor Southwest Altar Bunny - On spell 80469 hit - quest credit 43068'),
(43069,0,0,0,8,0,100,0,80469,0,0,0,0,33,43069,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadra''Alor East Altar Bunny - On spell 80469 hit - quest credit 43069'),
(42704,0,0,0,8,0,100,0,79513,0,60000,60000,0,33,42704,0,0,0,0,0,7,0,0,0,0,0,0,0,'Jintha''Alor Tiki Mask Fire Bunny - On spell 79513 hit - quest credit 42704'),
(2657,0,1,0,8,0,100,0,80782,0,60000,60000,0,33,43236,0,0,0,0,0,7,0,0,0,0,0,0,0,'Trained Razorbeak - On spell 80782 hit - quest credit 43236'),
(42536,0,3,0,8,0,100,0,79402,0,60000,60000,0,33,42597,0,0,0,0,0,7,0,0,0,0,0,0,0,'Revantusk Stalker - On spell 79402 hit - quest credit 42597'),
(42555,0,4,0,8,0,100,0,79402,0,60000,60000,0,33,42597,0,0,0,0,0,7,0,0,0,0,0,0,0,'Revantusk Hexxer - On spell 79402 hit - quest credit 42597');
DELETE FROM `creature_loot_template` WHERE (`Item`=58228 AND `Entry` IN (2644,2645,2646,2647,4465,42879));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(2644,58228,40,1,1,0,1,1,'Vilebranch Hideskinner - 거미 우상'),
(2645,58228,40,1,1,0,1,1,'Vilebranch Shadow Hunter - 거미 우상'),
(2646,58228,40,1,1,0,1,1,'Vilebranch Blood Drinker - 거미 우상'),
(2647,58228,40,1,1,0,1,1,'Vilebranch Soul Eater - 거미 우상'),
(4465,58228,40,1,1,0,1,1,'Vilebranch Warrior - 거미 우상'),
(42879,58228,40,1,1,0,1,1,'Spawn of Shadra - 거미 우상');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=80469 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,80469,0,0,31,0,3,43067,0,0,'Spell 80469 - target Shadra''Alor Northwest Altar Bunny'),
(13,1,80469,0,1,31,0,3,43068,0,0,'Spell 80469 - target Shadra''Alor Southwest Altar Bunny'),
(13,1,80469,0,2,31,0,3,43069,0,0,'Spell 80469 - target Shadra''Alor East Altar Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=79513 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,79513,0,0,31,0,3,42704,0,0,'Spell 79513 - target Jintha''Alor Tiki Mask Fire Bunny');

-- ---------------------------------------------------------------------------
-- Feralas (zone 357), loremaster needs 40 (Alliance) and 45 (Horde) quests: item source, quest credits and a missing character.
-- achievements: 4932, 4979
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39834,45115);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (45115);
DELETE FROM `creature` WHERE `guid` BETWEEN 470387 AND 470388;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470387,45115,1,357,3217,1,169,-3690,1093,132.07,0,120,0,0), -- Twilight Sermon Completion Credit
(470388,40131,1,357,5036,1,169,-5278,859,158.56,1,120,0,0); -- Sensiria
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=40079 AND `id` IN (1,2)) OR (`entryorguid`=39834 AND `id` IN (0)) OR (`entryorguid`=5278 AND `id` IN (1,2)) OR (`entryorguid`=45115 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40079,0,1,2,8,0,100,0,74738,0,0,0,0,33,40079,0,0,0,0,0,7,0,0,0,0,0,0,0,'Feralas Wisp - On spell 74738 hit - quest credit 40079'),
(40079,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Feralas Wisp - On spell hit - despawn'),
(39834,0,0,0,8,0,100,0,74409,0,0,0,0,33,39834,0,0,0,0,0,7,0,0,0,0,0,0,0,'Dream Portal Bunny - On spell 74409 hit - quest credit 39834'),
(5278,0,1,2,8,0,100,0,80989,0,0,0,0,33,43345,0,0,0,0,0,7,0,0,0,0,0,0,0,'Sprite Darter - On spell 80989 hit - quest credit 43345'),
(5278,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sprite Darter - On spell hit - despawn'),
(45115,0,0,0,10,0,100,0,1,25,2000,2000,1,134,84217,2,0,0,0,0,7,0,0,0,0,0,0,0,'Twilight Sermon Completion Credit - On player within 25 yd - quest credit 45115');
DELETE FROM `creature_loot_template` WHERE (`Item`=52832 AND `Entry` IN (5240));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(5240,52832,60,1,1,0,1,1,'Gordunni Warlock - 골두니 수정구');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=74409 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,74409,0,0,31,0,3,39834,0,0,'Spell 74409 - target Dream Portal Bunny');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=84217 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,84217,0,0,31,0,4,0,0,0,'Spell 84217 - targets players');

-- ---------------------------------------------------------------------------
-- Blade's Edge Mountains (zone 3522), loremaster needs 86 quests on the Horde side: credit of the poisoned kegs.
-- achievements: 1193
-- ---------------------------------------------------------------------------
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=185206;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=185213;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=185214;
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND ((`entryorguid`=185206 AND `id` IN (0)) OR (`entryorguid`=185213 AND `id` IN (0)) OR (`entryorguid`=185214 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(185206,1,0,0,64,0,100,0,0,0,0,0,0,134,38996,2,0,0,0,0,7,0,0,0,0,0,0,0,'Green Spot Grog Keg - On use - quest credit 22356'),
(185213,1,0,0,64,0,100,0,0,0,0,0,0,134,38997,2,0,0,0,0,7,0,0,0,0,0,0,0,'Ripe Moonshine Keg - On use - quest credit 22367'),
(185214,1,0,0,64,0,100,0,0,0,0,0,0,134,38998,2,0,0,0,0,7,0,0,0,0,0,0,0,'Fermented Seed Beer Keg - On use - quest credit 22368');

-- ---------------------------------------------------------------------------
-- Terokkar Forest (zone 3519), loremaster needs 68 quests on the Horde side: Reanimated Exarch and the big bone worm never appeared.
-- achievements: 1271, 1272
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=14444 AND `command`=10 AND `datalong`=22452;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (14444,1,10,22452,300000,0,-3361,5158,-34.8,0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=22105 AND `id` IN (4)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(22105,0,4,0,8,0,100,0,39246,0,0,0,0,12,22038,4,120000,0,0,0,1,0,0,0,0,0,0,0,'Decrepit Clefthoof - On spellhit (Fumping) - summon Hai''shulud');

-- ---------------------------------------------------------------------------
-- The Storm Peaks (zone 67), loremaster needs 100 quests: the credit of 'Slaves of the Stormforged' uses the wrong creature.
-- achievements: 38
-- ---------------------------------------------------------------------------
UPDATE `smart_scripts` SET `action_param1`=51933 WHERE `entryorguid`=29384 AND `source_type`=0 AND `id`=3 AND `action_type`=33 AND `action_param1`=29962;

-- ---------------------------------------------------------------------------
-- Sholazar Basin (zone 3711), margin: Hadrius Harlowe did not react to the punch of 'The Taste Test', his script was overwritten by the general one of stable masters.
-- achievements: 39
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `ScriptName`='npc_jungle_punch_target' WHERE `entry`=28047;

-- ---------------------------------------------------------------------------
-- Duskwood (zone 10, 45 quests) and Westfall (zone 40, 35 quests): missing characters, enemies and quest credits.
-- achievements: 4907, 4903
-- ---------------------------------------------------------------------------
DELETE FROM `event_scripts` WHERE `id`=25759 AND `command`=10 AND `datalong`=315;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (25759,1,10,315,300000,0,-10372,-1252,35.84,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (43814,43925,42680);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (42680);
DELETE FROM `creature` WHERE `guid` BETWEEN 470389 AND 470391;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470389,43861,0,10,94,1,169,-10762,338,37.9,1,120,0,0), -- Sven Yorgen
(470390,43862,0,10,42,1,169,-10553,-1169,27.89,0,300,0,0), -- Stitches
(470391,42680,0,40,20,1,169,-11013,1475,44.4,0,120,0,0); -- Shadowy Figure
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=43814 AND `id` IN (0)) OR (`entryorguid`=43925 AND `id` IN (0)) OR (`entryorguid`=42680 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43814,0,0,0,8,0,100,0,82058,0,0,0,0,33,43860,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lurking Worgen - On spell 82058 hit - quest credit 43860'),
(43925,0,0,0,54,0,100,0,0,0,0,0,0,33,43930,0,0,0,0,0,23,0,0,0,0,0,0,0,'Soothing Incense Cloud - On summoned - quest credit 43930 for the summoner'),
(42680,0,0,0,10,0,100,0,1,15,2000,2000,1,33,42680,0,0,0,0,0,7,0,0,0,0,0,0,0,'Shadowy Figure - On player within 15 yd - quest credit 42680');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=82058 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,82058,0,0,31,0,3,43814,0,0,'Spell 82058 - target Lurking Worgen');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=43925 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,43925,0,0,29,1,43923,10,0,0,'Soothing Incense Cloud - only near Forlorn Spirit');

-- ---------------------------------------------------------------------------
-- Uldum (zone 5034), loremaster needs 105 quests: conversation, bomb bots, survivors under the sand and the start of the scarab quest.
-- achievements: 4872
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47715,46888,45715);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (46888);
DELETE FROM `creature` WHERE `guid` BETWEEN 470392 AND 470401;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470392,45715,1,5034,5465,1,169,-9637.36,-194.08,97.72,0,90,0,0), -- Orsis Survivor
(470393,45715,1,5034,5465,1,169,-9508.36,-95.08,94.8,1.7,90,0,0), -- Orsis Survivor
(470394,45715,1,5034,5465,1,169,-9738.16,81.92,77.3,3.4,90,0,0), -- Orsis Survivor
(470395,45715,1,5034,5465,1,169,-9801.16,87.92,67.69,5.1,90,0,0), -- Orsis Survivor
(470396,45715,1,5034,5465,1,169,-9846.76,81.32,64.17,0.52,90,0,0), -- Orsis Survivor
(470397,45715,1,5034,5465,1,169,-9888.16,47.72,63.91,2.22,90,0,0), -- Orsis Survivor
(470398,45715,1,5034,5465,1,169,-9899.56,25.52,59.07,3.92,90,0,0), -- Orsis Survivor
(470399,45715,1,5034,5465,1,169,-9878.56,-23.68,54.85,5.62,90,0,0), -- Orsis Survivor
(470400,45715,1,5034,5465,1,169,-9819.16,-88.48,71.2,1.04,90,0,0), -- Orsis Survivor
(470401,45715,1,5034,5465,1,169,-9771.76,-140.08,84.08,2.74,90,0,0); -- Orsis Survivor
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=47715 AND `id` IN (0)) OR (`entryorguid`=46888 AND `id` IN (0,1)) OR (`entryorguid`=45715 AND `id` IN (0,1)) OR (`entryorguid`=46126 AND `id` IN (3)) OR (`entryorguid`=46127 AND `id` IN (2)) OR (`entryorguid`=46128 AND `id` IN (2)) OR (`entryorguid`=46129 AND `id` IN (1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47715,0,0,0,64,0,100,0,0,0,0,0,0,134,89163,2,0,0,0,0,7,0,0,0,0,0,0,0,'Sun Priest Asaris - On gossip hello - quest credit 47933'),
(46888,0,0,1,64,0,100,0,0,0,0,0,0,33,46888,0,0,0,0,0,7,0,0,0,0,0,0,0,'Unstable Bomb Bot - On gossip hello - quest credit 46888'),
(46888,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Unstable Bomb Bot - On gossip hello - despawn'),
(45715,0,0,1,73,0,100,0,0,0,0,0,0,33,45715,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orsis Survivor - On spellclick - quest credit 45715'),
(45715,0,1,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Orsis Survivor - On spellclick - despawn'),
(46126,0,3,0,6,0,100,0,0,0,0,0,0,11,85968,2,0,0,0,0,1,0,0,0,0,0,0,0,'Turquoise Scarab - On death - offer quest 27627 to the players nearby'),
(46127,0,2,0,6,0,100,0,0,0,0,0,0,11,85968,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sapphire Scarab - On death - offer quest 27627 to the players nearby'),
(46128,0,2,0,6,0,100,0,0,0,0,0,0,11,85968,2,0,0,0,0,1,0,0,0,0,0,0,0,'Emerald Scarab - On death - offer quest 27627 to the players nearby'),
(46129,0,1,0,6,0,100,0,0,0,0,0,0,11,85968,2,0,0,0,0,1,0,0,0,0,0,0,0,'Amethyst Scarab - On death - offer quest 27627 to the players nearby');

-- ---------------------------------------------------------------------------
-- Nagrand (zone 3518): 9927 could only be taken by the Alliance and 9928 only by the Horde, which closed the Horde chain from 9931 to 10172; both follow either 'Diplomatic Measures'.
-- achievements: 1273, 1192
-- ---------------------------------------------------------------------------
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (9927,9928);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (9927,9928);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,9927,0,0,8,0,10107,0,0,0,'Nagrand - after Diplomatic Measures'),
(19,0,9927,0,1,8,0,10108,0,0,0,'Nagrand - after Diplomatic Measures'),
(19,0,9928,0,0,8,0,10107,0,0,0,'Nagrand - after Diplomatic Measures'),
(19,0,9928,0,1,8,0,10108,0,0,0,'Nagrand - after Diplomatic Measures');

-- ---------------------------------------------------------------------------
-- Molten Front and the Firelands invasion of Mount Hyjal: people that were not spawned, dailies that nothing credited, scripts of zone_molten_front.cpp.
-- Sources: warcraft.wiki.gg (Fireside Chat, King of the Spider-Hill, Call the Flock, The Protectors of Hyjal, The Mysterious Seed, Fire in the Skies), spells and markers of the client.
-- Estimates: heights of the birds, places of the six guests at Sethria's Roost and of three firelords, one quest credit by reaching the Forlorn Spire (29205).
-- achievements: 5870, 5872, 5867, 5864, 5865, 5862, 5874, 5859, 5866, 5879
-- ---------------------------------------------------------------------------
DELETE FROM `creature_questender` WHERE `id`=52491 AND `quest`=29289;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (52491,29289);
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12976,12980) AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`) VALUES
(12976,0,0,'Commander Shadowsong, what are the Marks of the World Tree?',52935,1,1,0),
(12980,0,0,'What more can you tell me about these fire hawks?',52943,1,1,0);
DELETE FROM `creature_questender` WHERE `id`=40997 AND `quest`=29181;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (40997,29181);
DELETE FROM `spell_area` WHERE `spell`=96543 AND `area`=5087;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES (96543,5087,29128,0,0,0,2,3,10,0);
DELETE FROM `areatrigger_scripts` WHERE `entry`=6927;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6927,'at_molten_front_widows_clutch_top');
DELETE FROM `spell_script_names` WHERE `spell_id`=97959 AND `ScriptName`='spell_molten_front_entangling_web';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (97959,'spell_molten_front_entangling_web');
DELETE FROM `spell_script_names` WHERE `spell_id`=97243 AND `ScriptName`='spell_firelands_elite_special_attack';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (97243,'spell_firelands_elite_special_attack');
DELETE FROM `spell_script_names` WHERE `spell_id`=97240 AND `ScriptName`='spell_call_the_flock';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (97240,'spell_call_the_flock');
DELETE FROM `spell_script_names` WHERE `spell_id`=99587 AND `ScriptName`='spell_fire_hawk_fire_seeds';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (99587,'spell_fire_hawk_fire_seeds');
DELETE FROM `spell_script_names` WHERE `spell_id`=99589 AND `ScriptName`='spell_fire_hawk_fire_seeds_damage';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (99589,'spell_fire_hawk_fire_seeds_damage');
DELETE FROM `spell_script_names` WHERE `spell_id`=99707 AND `ScriptName`='spell_fire_hawk_fire_blast';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (99707,'spell_fire_hawk_fire_blast');
DELETE FROM `spell_script_names` WHERE `spell_id`=99674 AND `ScriptName`='spell_fire_hawk_return_to_furnace';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (99674,'spell_fire_hawk_return_to_furnace');
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=53297;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (53297,98757,1,0);
DELETE FROM `areatrigger_scripts` WHERE `entry`=6902;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6902,'SmartTrigger');
UPDATE `quest_template_addon` SET `PrevQuestID`=29214 WHERE `ID` IN (29245);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (29205,29159,29160,29189,29192,29210,29211,29264,29265,29274,29287,29288,29289,29290,29293,29296);
UPDATE `creature_template` SET `ScriptName`='npc_molten_front_fireside_chat' WHERE `entry` IN (52134,52135,52444,52669,52824,52921,52986,53259);
UPDATE `creature_template` SET `ScriptName`='npc_cinderweb_spinner_molten_front' WHERE `entry` IN (52981);
UPDATE `creature_template` SET `ScriptName`='npc_molten_behemoth' WHERE `entry` IN (52552);
UPDATE `creature_template` SET `ScriptName`='npc_wings_of_aviana_call_the_flock',`VehicleId`=1610 WHERE `entry` IN (52597);
UPDATE `creature_template` SET `ScriptName`='npc_call_the_flock_bird' WHERE `entry` IN (52594,52595,52596);
UPDATE `creature_template` SET `ScriptName`='npc_trained_fire_hawk',`VehicleId`=1650 WHERE `entry` IN (53300);
UPDATE `creature_template` SET `ScriptName`='npc_fire_in_the_skies_firelord' WHERE `entry` IN (54252,54253,54254,54255,54256,54257);
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry` IN (53297);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (52661,52122,53084,53012,53217);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128,`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (53084,53012,53218);
UPDATE `creature_template` SET `npcflag`=`npcflag`|1 WHERE `entry` IN (53217);
DELETE FROM `creature` WHERE `guid` BETWEEN 470402 AND 470469;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470402,52986,1,616,5019,1,425,4426,-2098,1205.83,2.2,120,0,0), -- Dorda'en Nightweaver
(470403,52921,861,5733,5742,1,169,1194,147,60.07,2.5,120,0,0), -- Deldren Ravenelm
(470404,52494,861,5733,5742,1,169,1168,162,60.3,2.2,120,0,0), -- Marin Bladewing
(470405,53259,861,5733,5745,1,169,1254,525,60.06,3.6,120,0,0), -- Arthorn Windsong
(470406,52492,861,5733,5745,1,169,1255,502,60.64,2.6,120,0,0), -- Choluna
(470407,52491,861,5733,5745,1,169,1256,523,59.42,3.5,120,0,0), -- Morthis Whisperwing
(470408,53297,861,5733,5745,1,169,1259,529,51.6,3.8,120,0,0), -- Trained Fire Hawk
(470409,52823,861,5733,5740,1,169,1309,246,31.04,1.5,120,0,0), -- Theresa Barkskin
(470410,53073,1,616,5019,1,425,4448.95,-2084.03,1206,3,120,0,0), -- Captain Soren Moonfall
(470411,52233,1,616,5087,1,169,3861,-2272,1159.26,0,120,0,0), -- Linken
(470412,52261,1,616,5087,1,169,3866,-2279,1159.27,1.05,120,0,0), -- Hemet Nesingwary
(470413,52244,1,616,5087,1,169,3871,-2274,1159.26,2.1,120,0,0), -- Nat Pagle
(470414,52265,1,616,5087,1,169,3867,-2269,1159.26,3.15,120,0,0), -- Chromie
(470415,52238,1,616,5087,1,169,3876,-2276,1159.26,4.2,120,0,0), -- Mankrik
(470416,53427,1,616,5087,1,169,3861,-2278,1159.27,5.25,120,0,0), -- Thassarian
(470417,52595,1,616,5013,1,194,4982.985,-1843.205,1331.95,0,45,0,0), -- Alpine Songbird
(470418,52595,1,616,4989,1,194,5243.935,-1685.105,1371.73,1.3,45,0,0), -- Alpine Songbird
(470419,52595,1,616,5016,1,194,5275.385,-1490.455,1375.56,2.6,45,0,0), -- Alpine Songbird
(470420,52595,1,616,5016,1,194,5276.235,-1451.355,1374.41,3.9,45,0,0), -- Alpine Songbird
(470421,52595,1,616,5016,1,194,5263.485,-1418.205,1384.17,5.2,45,0,0), -- Alpine Songbird
(470422,52595,1,616,4861,1,194,5189.535,-1290.705,1376.26,0.22,45,0,0), -- Alpine Songbird
(470423,52595,1,616,4861,1,194,5073.935,-1323.855,1366.44,1.52,45,0,0), -- Alpine Songbird
(470424,52595,1,616,4861,1,194,5065.435,-1328.105,1367.81,2.82,45,0,0), -- Alpine Songbird
(470425,52595,1,616,4861,1,194,4900.535,-1526.155,1344.66,4.12,45,0,0), -- Alpine Songbird
(470426,52595,1,616,4861,1,194,4917.535,-1629.855,1333.42,5.42,45,0,0), -- Alpine Songbird
(470427,52595,1,616,5022,1,194,5054.94,-1660.82,1338.65,0.44,45,0,0), -- Alpine Songbird
(470428,52595,1,616,5022,1,194,5177.74,-1586.42,1434.01,1.74,45,0,0), -- Alpine Songbird
(470429,52595,1,616,5016,1,194,5192.54,-1494.82,1359.26,3.04,45,0,0), -- Alpine Songbird
(470430,52595,1,616,5016,1,194,5192.94,-1476.42,1360.03,4.34,45,0,0), -- Alpine Songbird
(470431,52595,1,616,4861,1,194,5186.94,-1460.82,1360.11,5.64,45,0,0), -- Alpine Songbird
(470432,52595,1,616,4861,1,194,5152.14,-1400.82,1364.15,0.66,45,0,0), -- Alpine Songbird
(470433,52595,1,616,4861,1,194,5097.74,-1416.42,1350.72,1.96,45,0,0), -- Alpine Songbird
(470434,52595,1,616,4861,1,194,5093.74,-1418.42,1350.38,3.26,45,0,0), -- Alpine Songbird
(470435,52596,1,616,4989,1,194,5103.333,-1664.333,1362.74,0,45,0,0), -- Forest Owl
(470436,52596,1,616,4989,1,194,5205.333,-1657.533,1406.81,1.3,45,0,0), -- Forest Owl
(470437,52596,1,616,4861,1,194,5189.5,-1290.7,1387.26,2.6,45,0,0), -- Forest Owl
(470438,52596,1,616,4861,1,194,5046.383,-1336.233,1383.06,3.9,45,0,0), -- Forest Owl
(470439,52596,1,616,4861,1,194,4989.433,-1399.133,1361.51,5.2,45,0,0), -- Forest Owl
(470440,52596,1,616,4861,1,194,4940.133,-1456.933,1350.35,0.22,45,0,0), -- Forest Owl
(470441,52596,1,616,4861,1,194,4889.983,-1521.533,1358.17,1.52,45,0,0), -- Forest Owl
(470442,52596,1,616,4861,1,194,4869.583,-1615.033,1335.37,2.82,45,0,0), -- Forest Owl
(470443,52596,1,616,5022,1,194,4936.733,-1637.133,1346.47,4.12,45,0,0), -- Forest Owl
(470444,52594,1,616,4989,1,194,5068.96,-1727.14,1383.63,0,45,0,0), -- Goldwing Hawk
(470445,52594,1,616,5016,1,194,5214.31,-1484.89,1409.18,1.3,45,0,0), -- Goldwing Hawk
(470446,52594,1,616,4861,1,194,5145.46,-1373.54,1408.57,2.6,45,0,0), -- Goldwing Hawk
(470447,52594,1,616,4861,1,194,4997.56,-1526.54,1383.13,3.9,45,0,0), -- Goldwing Hawk
(470448,52594,1,616,5022,1,194,5030.71,-1620.89,1387.36,5.2,45,0,0), -- Goldwing Hawk
(470449,54252,861,5733,5811,1,169,793,-500,149.1,1.2,300,0,0), -- Ragepyre
(470450,54253,861,5733,5807,1,169,852,-300,189.73,2.2,300,0,0), -- Blazefury
(470451,54257,861,5733,5811,1,169,900,-420,152.19,0.6,300,0,0), -- Singeslayer
(470452,53084,861,5733,5738,1,169,983,294,45.94,0,120,0,0), -- Summon Lashling Kill Credit
(470453,53012,861,5733,5742,1,169,1168.167,188.417,63.28,0,120,0,0), -- Forlorn Spire Assault Credit
(470454,53217,861,5733,5738,1,169,1065.53,421.75,41.51,0.9,120,0,0), -- Windcaller Voramus
(470455,53218,861,5733,5745,1,169,1122.5,476.917,57.32,0,120,0,0), -- Furnace Assault Credit
(470456,52504,861,5733,5739,1,169,1120.367,298.633,15.77,0,180,6,1), -- Charred Soldier
(470457,52504,861,5733,5739,1,169,1138.967,302.233,16.51,1.7,180,6,1), -- Charred Soldier
(470458,52504,861,5733,5739,1,169,1171.967,334.633,17.45,3.4,180,6,1), -- Charred Soldier
(470459,52504,861,5733,5739,1,169,1182.767,359.233,17.3,5.1,180,6,1), -- Charred Soldier
(470460,52504,861,5733,5739,1,169,1158.167,395.833,16.57,0.52,180,6,1), -- Charred Soldier
(470461,52504,861,5733,5739,1,169,1124.567,391.033,17.08,2.22,180,6,1), -- Charred Soldier
(470462,52504,861,5733,5739,1,169,1104.767,358.033,21.67,3.92,180,6,1), -- Charred Soldier
(470463,52504,861,5733,5739,1,169,1099.367,320.833,22.26,5.62,180,6,1), -- Charred Soldier
(470464,52503,861,5733,5739,1,169,1127.471,318.404,16.7,0,180,6,1), -- Charred Vanquisher
(470465,52503,861,5733,5739,1,169,1149.521,330.654,16.76,1.7,180,6,1), -- Charred Vanquisher
(470466,52503,861,5733,5739,1,169,1163.871,353.754,16.5,3.4,180,6,1), -- Charred Vanquisher
(470467,52503,861,5733,5739,1,169,1149.521,375.104,16.5,5.1,180,6,1), -- Charred Vanquisher
(470468,52503,861,5733,5739,1,169,1121.521,366.004,18.37,0.52,180,6,1), -- Charred Vanquisher
(470469,52503,861,5733,5739,1,169,1115.221,331.354,20.46,2.22,180,6,1); -- Charred Vanquisher
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=52661 AND `id` IN (0)) OR (`entryorguid`=52122 AND `id` IN (0)) OR (`entryorguid`=53084 AND `id` IN (0)) OR (`entryorguid`=53012 AND `id` IN (0)) OR (`entryorguid`=53217 AND `id` IN (0)));
DELETE FROM `smart_scripts` WHERE `source_type`=2 AND ((`entryorguid`=6902 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52661,0,0,0,6,0,100,0,0,0,0,0,0,50,208535,120,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - On death - drop the Dried Acorn'),
(52122,0,0,0,6,0,100,0,0,0,0,0,0,50,208535,120,0,0,0,0,1,0,0,0,0,0,0,0,'Druid of the Flame - On death - drop the Dried Acorn'),
(53084,0,0,0,10,0,100,0,1,6,2000,2000,1,33,53084,0,0,0,0,0,7,0,0,0,0,0,0,0,'Summon Lashling Kill Credit - On player within 6 yd - quest credit 53084'),
(53012,0,0,0,10,0,100,0,1,12,2000,2000,1,134,98041,2,0,0,0,0,7,0,0,0,0,0,0,0,'Forlorn Spire Assault Credit - On player within 12 yd - quest credit 53012'),
(6902,2,0,0,46,0,100,0,0,0,0,0,0,134,100334,2,0,0,0,0,7,0,0,0,0,0,0,0,'Areatrigger 6902 - On trigger - quest credit 53886'),
(53217,0,0,0,64,0,100,0,0,0,0,0,0,29,2,0,53218,53218,0,0,7,0,0,0,0,0,0,0,'Windcaller Voramus - On click - follow the player through the Furnace, credit 53218 at its end');
DELETE FROM `creature_loot_template` WHERE (`Item`=69722 AND `Entry` IN (52503,52504));
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(52503,69722,60,1,1,0,1,1,'Charred Vanquisher - ?69722'),
(52504,69722,60,1,1,0,1,1,'Charred Soldier - ?69722');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=53297;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(18,53297,98757,0,0,47,0,29290,8,0,0,'Trained Fire Hawk - only with quest 29290');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=52661 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,52661,0,0,47,0,29214,64,0,0,'Druid of the Flame - Dried Acorn only before quest 29245'),
(22,1,52661,0,0,47,0,29245,1,0,0,'Druid of the Flame - Dried Acorn only before quest 29245');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=52122 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,52122,0,0,47,0,29214,64,0,0,'Druid of the Flame - Dried Acorn only before quest 29245'),
(22,1,52122,0,0,47,0,29245,1,0,0,'Druid of the Flame - Dried Acorn only before quest 29245');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29205;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29205,0,0,43,0,29204,0,0,0,'Quest 29205 - daily quest 29204 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29159;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29159,0,0,43,0,29205,0,0,0,'Quest 29159 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29160;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29160,0,0,43,0,29205,0,0,0,'Quest 29160 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29189;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29189,0,0,43,0,29205,0,0,0,'Quest 29189 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29192;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29192,0,0,43,0,29205,0,0,0,'Quest 29192 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29210;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29210,0,0,43,0,29205,0,0,0,'Quest 29210 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29211;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29211,0,0,43,0,29205,0,0,0,'Quest 29211 - daily quest 29205 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29264;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29264,0,0,43,0,29206,0,0,0,'Quest 29264 - daily quest 29206 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29265;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29265,0,0,43,0,29264,0,0,0,'Quest 29265 - daily quest 29264 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29274;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29274,0,0,43,0,29265,0,0,0,'Quest 29274 - daily quest 29265 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29287;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29287,0,0,43,0,29274,0,0,0,'Quest 29287 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29288;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29288,0,0,43,0,29274,0,0,0,'Quest 29288 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29289;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29289,0,0,43,0,29274,0,0,0,'Quest 29289 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29290;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29290,0,0,43,0,29274,0,0,0,'Quest 29290 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29293;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29293,0,0,43,0,29274,0,0,0,'Quest 29293 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=29296;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(19,0,29296,0,0,43,0,29274,0,0,0,'Quest 29296 - daily quest 29274 done today');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=98041 AND `SourceGroup`=3;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,98041,0,0,31,0,4,0,0,0,'Spell 98041 - targets players');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=53217 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,1,53217,0,0,47,0,29206,8,0,0,'Windcaller Voramus - only with quest 29206');

-- ---------------------------------------------------------------------------
-- Rewards that the client promises, but that had no row. Subject = title of the achievement (client data), the official letters are not known and stay empty.
-- Sender of 5859: Theresa Barkskin (warcraft.wiki.gg, Legacy of Leyara), the other senders are estimates.
-- 5860: item 69838 needs world_hotfixes.sql (hotfixes database).
-- achievements: 5859, 5866, 5879, 5449, 5860
-- ---------------------------------------------------------------------------
DELETE FROM `achievement_reward` WHERE `ID` IN (5449,5859,5860,5866,5879);
INSERT INTO `achievement_reward` (`ID`,`TitleA`,`TitleH`,`ItemID`,`Sender`,`Subject`,`Text`,`MailTemplateID`) VALUES
(5449,0,0,60869,44945,'Rock Lover','',0),
(5859,0,0,69854,52825,'Legacy of Leyara','',0),
(5860,0,0,69838,40578,'The ''Unbeatable?'' Pterodactyl: BEATEN.','',0),
(5866,0,0,69213,52135,'The Molten Front Offensive','',0),
(5879,276,276,0,0,'','',0);
DELETE FROM `achievement_reward_locale` WHERE `ID` IN (5449,5859,5860,5866) AND `Locale`='koKR';
INSERT INTO `achievement_reward_locale` (`ID`,`Locale`,`Subject`,`Text`) VALUES
(5449,'koKR','돌돌아, 사랑해!',''),
(5859,'koKR','레이아라의 유산',''),
(5860,'koKR','나는 기수다',''),
(5866,'koKR','녹아내린 전초지 대공습','');

-- ---------------------------------------------------------------------------
-- Jousting on Aviana's Guardians in the Flamewake under Mount Hyjal: quests 25544, 25560 and the daily 29177.
-- The lancers and the eggs were spawned in phases 192 and 191 that no area gave to a player, the guardians could not be mounted.
-- Vehicle 765: one seat, rider controls, flap controls (UiLocomotionType 1), not used by any other creature. Estimate, the original id of the guardians is not known.
-- achievements: 5860, 4959
-- ---------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId` IN (4861,5020,5022,5050) AND `PhaseId` IN (191,192);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(4861,191,'Mount Hyjal - Firelands Eggs - quest 25560'),
(4861,192,'Mount Hyjal - Twilight Lancers - quests 25544 and 29177'),
(5020,191,'Mount Hyjal - Firelands Eggs - quest 25560'),
(5020,192,'Mount Hyjal - Twilight Lancers - quests 25544 and 29177'),
(5022,191,'Mount Hyjal - Firelands Eggs - quest 25560'),
(5022,192,'Mount Hyjal - Twilight Lancers - quests 25544 and 29177'),
(5050,191,'Mount Hyjal - Firelands Eggs - quest 25560'),
(5050,192,'Mount Hyjal - Twilight Lancers - quests 25544 and 29177');
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (40720,40723);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (40720,46598,1,0),(40723,46598,1,0);
UPDATE `creature_template` SET `ScriptName`='npc_twilight_firebird_joust' WHERE `entry` IN (40650);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_avianas_guardian_joust' WHERE `entry` IN (40720,40723);
UPDATE `creature_template` SET `VehicleId`=765,`npcflag`=`npcflag`|16777216,`spell1`=74183 WHERE `entry` IN (40720,40723);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_firelands_egg_joust' WHERE `entry` IN (40762);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=40762;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (191,192) AND `SourceEntry` IN (4861,5020,5022,5050);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(26,191,4861,0,0,47,0,25560,8,0,0,'Firelands Eggs - quest 25560'),
(26,192,4861,0,0,47,0,25544,8,0,0,'Twilight Lancers - quest 25544'),
(26,192,4861,0,1,47,0,29177,8,0,0,'Twilight Lancers - quest 29177'),
(26,191,5020,0,0,47,0,25560,8,0,0,'Firelands Eggs - quest 25560'),
(26,192,5020,0,0,47,0,25544,8,0,0,'Twilight Lancers - quest 25544'),
(26,192,5020,0,1,47,0,29177,8,0,0,'Twilight Lancers - quest 29177'),
(26,191,5022,0,0,47,0,25560,8,0,0,'Firelands Eggs - quest 25560'),
(26,192,5022,0,0,47,0,25544,8,0,0,'Twilight Lancers - quest 25544'),
(26,192,5022,0,1,47,0,29177,8,0,0,'Twilight Lancers - quest 29177'),
(26,191,5050,0,0,47,0,25560,8,0,0,'Firelands Eggs - quest 25560'),
(26,192,5050,0,0,47,0,25544,8,0,0,'Twilight Lancers - quest 25544'),
(26,192,5050,0,1,47,0,29177,8,0,0,'Twilight Lancers - quest 29177');

-- ---------------------------------------------------------------------------
-- Item 69838 (Chirping Box) holds the jouster that was not chosen in quest 25560: only the one that the player does not know yet.
-- achievements: 5860
-- ---------------------------------------------------------------------------
DELETE FROM `item_loot_template` WHERE `Entry`=69838;
INSERT INTO `item_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(69838,65661,0,100,0,1,0,1,1,'Chirping Box - Blue Mini Jouster'),
(69838,65662,0,100,0,1,0,1,1,'Chirping Box - Gold Mini Jouster');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=5 AND `SourceGroup`=69838;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(5,69838,65661,0,0,25,0,78683,0,0,1,'Chirping Box - Blue Mini Jouster only when unknown'),
(5,69838,65662,0,0,25,0,78685,0,0,1,'Chirping Box - Gold Mini Jouster only when unknown');

-- ---------------------------------------------------------------------------
-- The Sword in the Skull: the chain of Quel'Delar could not be finished, the battle of Thalorien Dawnseeker and the cleansing in the Sunwell did not exist.
-- Scripts: EasternKingdoms/zone_isle_of_queldanas.cpp. Sources: warcraft.wiki.gg (Thalorien Dawnseeker (quest), The Purification of Quel'Delar), broadcast_text, spells 70193, 70265, 70477, 70548, 70746.
-- Estimates: places of the people around the Sunwell and of the battle, times.
-- The purification quests could be taken without the blessing of Thalorien and without the sword: they need 24535 or 24563 now.
-- achievements: 4596
-- ---------------------------------------------------------------------------
-- A Victory For The Sunreavers for blood elf priests had no giver, the three other versions start at Myralion Sunblaze
DELETE FROM `creature_queststarter` WHERE `quest`=24798;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (36642,24798);
DELETE FROM `creature_queststarter` WHERE `id`=37527 AND `quest`=24596;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (37527,24596);
DELETE FROM `spell_script_names` WHERE `spell_id`=70477 AND `ScriptName`='spell_item_cleanse_quel_delar';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (70477,'spell_item_cleanse_quel_delar');
DELETE FROM `spell_script_names` WHERE `spell_id`=70548 AND `ScriptName`='spell_item_cleanse_quel_delar';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (70548,'spell_item_cleanse_quel_delar');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=37552 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`) VALUES (37552,0,0,'Examine the remains.',37149,1,1,0);
DELETE FROM `creature_text` WHERE `CreatureID`=37205;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37205,t.g,0,IF(b.`Text`='',b.`Text1`,b.`Text`),12,0,100,t.e,0,b.`SoundEntriesID`,b.`ID`,0,t.c FROM `broadcast_text` b JOIN (
SELECT 37154 AS i,0 AS g,1 AS e,'Thalorien - Defend the Sunwell' AS c
UNION ALL SELECT 37155 AS i,1 AS g,1 AS e,'Thalorien - Withdraw' AS c
UNION ALL SELECT 37156 AS i,2 AS g,1 AS e,'Thalorien - Make my stand here' AS c
UNION ALL SELECT 37157 AS i,3 AS g,1 AS e,'Thalorien - Great honor' AS c
UNION ALL SELECT 37158 AS i,4 AS g,1 AS e,'Thalorien - You, stranger' AS c
UNION ALL SELECT 37159 AS i,5 AS g,5 AS e,'Thalorien - Listen well' AS c
UNION ALL SELECT 37196 AS i,6 AS g,1 AS e,'Thalorien - Was not meant to survive' AS c
UNION ALL SELECT 37197 AS i,7 AS g,6 AS e,'Thalorien - Why' AS c
UNION ALL SELECT 37198 AS i,8 AS g,5 AS e,'Thalorien - Quel Delar' AS c
UNION ALL SELECT 37199 AS i,9 AS g,1 AS e,'Thalorien - Blessing' AS c) t ON t.i=b.`ID`;
DELETE FROM `creature_text` WHERE `CreatureID`=37542;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37542,t.g,0,IF(b.`Text`='',b.`Text1`,b.`Text`),12,0,100,t.e,0,b.`SoundEntriesID`,b.`ID`,0,t.c FROM `broadcast_text` b JOIN (
SELECT 37160 AS i,0 AS g,1 AS e,'Morlen - Intro' AS c
UNION ALL SELECT 37301 AS i,1 AS g,1 AS e,'Morlen - Ghouls' AS c
UNION ALL SELECT 37302 AS i,2 AS g,1 AS e,'Morlen - Crypt raiders' AS c
UNION ALL SELECT 37167 AS i,3 AS g,1 AS e,'Morlen - Fight' AS c) t ON t.i=b.`ID`;
DELETE FROM `creature_text` WHERE `CreatureID`=37764;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37764,t.g,0,IF(b.`Text`='',b.`Text1`,b.`Text`),12,0,100,t.e,0,b.`SoundEntriesID`,b.`ID`,0,t.c FROM `broadcast_text` b JOIN (
SELECT 37442 AS i,0 AS g,1 AS e,'Lorthemar - We shall see' AS c
UNION ALL SELECT 37449 AS i,1 AS g,1 AS e,'Lorthemar - It is indeed Quel Delar' AS c
UNION ALL SELECT 37388 AS i,2 AS g,1 AS e,'Lorthemar - Thanks' AS c
UNION ALL SELECT 37450 AS i,3 AS g,1 AS e,'Lorthemar - Hero' AS c) t ON t.i=b.`ID`;
DELETE FROM `creature_text` WHERE `CreatureID`=37763;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37763,t.g,0,IF(b.`Text`='',b.`Text1`,b.`Text`),12,0,100,t.e,0,b.`SoundEntriesID`,b.`ID`,0,t.c FROM `broadcast_text` b JOIN (
SELECT 37444 AS i,0 AS g,1 AS e,'Rommath - Look at it' AS c
UNION ALL SELECT 37451 AS i,1 AS g,1 AS e,'Rommath - The regent speaks truly' AS c
UNION ALL SELECT 37456 AS i,2 AS g,1 AS e,'Rommath - Reclaim the sword' AS c
UNION ALL SELECT 37432 AS i,3 AS g,1 AS e,'Rommath - Guards' AS c
UNION ALL SELECT 37433 AS i,4 AS g,1 AS e,'Rommath - Captain is correct' AS c
UNION ALL SELECT 37434 AS i,5 AS g,1 AS e,'Rommath - Take the sword' AS c) t ON t.i=b.`ID`;
DELETE FROM `creature_text` WHERE `CreatureID`=37765;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37765,t.g,0,IF(b.`Text`='',b.`Text1`,b.`Text`),12,0,100,t.e,0,b.`SoundEntriesID`,b.`ID`,0,t.c FROM `broadcast_text` b JOIN (
SELECT 37455 AS i,0 AS g,1 AS e,'Auric - Rally' AS c
UNION ALL SELECT 37431 AS i,1 AS g,1 AS e,'Auric - Call off your men' AS c
UNION ALL SELECT 37440 AS i,2 AS g,1 AS e,'Auric - Carry the sword' AS c) t ON t.i=b.`ID`;
UPDATE `creature_template_gossip` SET `MenuID`=10963 WHERE `CreatureID`=37523 AND `MenuID`=37523;
UPDATE `gossip_menu_option` SET `OptionType`=1,`OptionNpcflag`=1 WHERE `MenuID`=10963 AND `OptionID`=0;
DELETE FROM `spell_area` WHERE `spell`=70193 AND `area`=4075;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(70193,4075,24553,0,0,0,2,3,10,0),
(70193,4075,24595,0,0,0,2,3,10,0),
(70193,4075,24564,0,0,0,2,3,10,0),
(70193,4075,24594,0,0,0,2,3,10,0),
(70193,4075,24596,0,0,0,2,3,10,0),
(70193,4075,24598,0,0,0,2,3,10,0);
UPDATE `quest_template_addon` SET `PrevQuestID`=24535 WHERE `ID` IN (24553,24595);
UPDATE `quest_template_addon` SET `PrevQuestID`=24563 WHERE `ID` IN (24564,24594,24596,24598);
UPDATE `creature_template` SET `ScriptName`='npc_thalorien_dawnseekers_remains' WHERE `entry` IN (37552);
UPDATE `creature_template` SET `ScriptName`='npc_thalorien_dawnseeker' WHERE `entry` IN (37205);
UPDATE `creature_template` SET `ScriptName`='npc_lorthemar_theron_quel_delar' WHERE `entry` IN (37764);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37523);
DELETE FROM `creature` WHERE `guid` BETWEEN 470470 AND 470478;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470470,37523,530,4080,4094,1,169,12563.5,-6779.5,15.07,0.07,120,0,0), -- Warden of the Sunwell
(470471,37523,530,4080,4094,1,169,12563.5,-6787,15.07,0.07,120,0,0), -- Warden of the Sunwell
(470472,37764,580,4075,4075,1,180,1707.6,612.2,27.8,1.99,120,0,0), -- Lor'themar Theron
(470473,37763,580,4075,4075,1,180,1711.8,614.6,27.8,2.3,120,0,0), -- Grand Magister Rommath
(470474,37765,580,4075,4075,1,180,1684.7,614.4,28.06,0.7,120,0,0), -- Captain Auric Sunchaser
(470475,37781,580,4075,4075,1,180,1704.2,610.4,28,1.85,120,0,0), -- Sunwell Honor Guard
(470476,37781,580,4075,4075,1,180,1714.6,618,28,2.6,120,0,0), -- Sunwell Honor Guard
(470477,37781,580,4075,4075,1,180,1682.9,637.7,28,5.72,120,0,0), -- Sunwell Honor Guard
(470478,37781,580,4075,4075,1,180,1681.4,618.2,28,0.5,120,0,0); -- Sunwell Honor Guard
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270044 AND 270046;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270044,201796,580,4075,4075,1,180,1698.9,627.9,28.2,0,0,1,30,100,1), -- Sunwell Spell Focus
(270045,201797,580,4075,4075,1,180,1680.6,634.4,28,0,0,1,30,100,1), -- Portal to Dalaran
(270046,201797,580,4075,4075,1,180,1716.2,621.4,28,2.8,0.98545,0.16997,30,100,1); -- Portal to Dalaran
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=37523 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37523,0,0,1,62,0,100,0,10963,0,0,0,0,134,70746,2,0,0,0,0,7,0,0,0,0,0,0,0,'Warden of the Sunwell - On gossip select - teleport to the Sunwell'),
(37523,0,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Warden of the Sunwell - Close gossip');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=37552 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(15,37552,0,0,0,47,0,24535,8,0,0,'Thalorien Dawnseekers Remains - only with quest 24535'),
(15,37552,0,0,1,47,0,24563,8,0,0,'Thalorien Dawnseekers Remains - only with quest 24563');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10963;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(14,10963,15240,0,0,47,0,24553,10,0,0,'Warden of the Sunwell - quest 24553'),
(14,10963,15240,0,1,47,0,24595,10,0,0,'Warden of the Sunwell - quest 24595'),
(14,10963,15240,0,2,47,0,24564,10,0,0,'Warden of the Sunwell - quest 24564'),
(14,10963,15240,0,3,47,0,24594,10,0,0,'Warden of the Sunwell - quest 24594'),
(14,10963,15240,0,4,47,0,24596,10,0,0,'Warden of the Sunwell - quest 24596'),
(14,10963,15240,0,5,47,0,24598,10,0,0,'Warden of the Sunwell - quest 24598'),
(14,10963,15239,0,0,47,0,24553,10,0,1,'Warden of the Sunwell - no quest'),
(14,10963,15239,0,0,47,0,24595,10,0,1,'Warden of the Sunwell - no quest'),
(14,10963,15239,0,0,47,0,24564,10,0,1,'Warden of the Sunwell - no quest'),
(14,10963,15239,0,0,47,0,24594,10,0,1,'Warden of the Sunwell - no quest'),
(14,10963,15239,0,0,47,0,24596,10,0,1,'Warden of the Sunwell - no quest'),
(14,10963,15239,0,0,47,0,24598,10,0,1,'Warden of the Sunwell - no quest');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10963 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(15,10963,0,0,0,47,0,24553,10,0,0,'Warden of the Sunwell - quest 24553'),
(15,10963,0,0,1,47,0,24595,10,0,0,'Warden of the Sunwell - quest 24595'),
(15,10963,0,0,2,47,0,24564,10,0,0,'Warden of the Sunwell - quest 24564'),
(15,10963,0,0,3,47,0,24594,10,0,0,'Warden of the Sunwell - quest 24594'),
(15,10963,0,0,4,47,0,24596,10,0,0,'Warden of the Sunwell - quest 24596'),
(15,10963,0,0,5,47,0,24598,10,0,0,'Warden of the Sunwell - quest 24598');

-- ---------------------------------------------------------------------------
-- A Fine Spell of Fire, Frost and Shadow: the trials of Archmage Xylem in Azshara (quests 14300, 24478, 24479) did not exist.
-- Script: Kalimdor/zone_azshara.cpp. Sources: quest texts and quest_poi, spells 66190, 66212, 66222, 66731, 66743, 66748, 68189, 68233, 68242, 68648 to 68651, 68694 to 68699, 69862, 69863, 69883, objects 195345 to 201597, warcraft.wiki.gg (The Trial of Fire, Frost, Shadow).
-- Estimates: places of the runes, orbs, eyes and portals inside the areas of quest_poi, periods.
-- achievements: 5448, 5546, 5547
-- ---------------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `spell_id`=68694 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68694,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_script_names` WHERE `spell_id`=68695 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68695,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_script_names` WHERE `spell_id`=68696 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68696,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_script_names` WHERE `spell_id`=69883 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69883,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_script_names` WHERE `spell_id`=69888 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69888,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_script_names` WHERE `spell_id`=68651 AND `ScriptName`='spell_azshara_trial_cancel_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68651,'spell_azshara_trial_cancel_aura');
DELETE FROM `spell_target_position` WHERE `ID`=68698 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`VerifiedBuild`) VALUES (68698,0,1,4516,-5195,304.3,0); -- Fire Portal
DELETE FROM `spell_target_position` WHERE `ID`=68697 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`VerifiedBuild`) VALUES (68697,0,1,4604,-6799,212.8,0); -- Frost Portal
DELETE FROM `spell_target_position` WHERE `ID`=68699 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`VerifiedBuild`) VALUES (68699,0,1,4394,-5088,335.7,0); -- Shadow Portal
DELETE FROM `spell_target_position` WHERE `ID`=66827 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`VerifiedBuild`) VALUES (66827,0,1,3985.3,-4786.5,270.6,0); -- Arcane Portal to the tower of Archmage Xylem
DELETE FROM `spell_script_names` WHERE `spell_id`=66190 AND `ScriptName`='spell_azshara_pillar_of_flame';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (66190,'spell_azshara_pillar_of_flame');
DELETE FROM `spell_script_names` WHERE `spell_id`=66212 AND `ScriptName`='spell_azshara_trial_progress';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (66212,'spell_azshara_trial_progress');
DELETE FROM `spell_script_names` WHERE `spell_id`=66731 AND `ScriptName`='spell_azshara_frostburn';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (66731,'spell_azshara_frostburn');
DELETE FROM `spell_script_names` WHERE `spell_id`=68189 AND `ScriptName`='spell_azshara_trial_progress';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68189,'spell_azshara_trial_progress');
DELETE FROM `spell_script_names` WHERE `spell_id`=69863 AND `ScriptName`='spell_azshara_under_the_shadow';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69863,'spell_azshara_under_the_shadow');
DELETE FROM `spell_script_names` WHERE `spell_id`=69862 AND `ScriptName`='spell_azshara_trial_progress';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69862,'spell_azshara_trial_progress');
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_azshara_fire_pillar_controller' WHERE `entry` IN (34774);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_azshara_eye_of_frost' WHERE `entry` IN (35064);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35076);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_azshara_weeping_soul' WHERE `entry` IN (35913);
DELETE FROM `creature` WHERE `guid` BETWEEN 470479 AND 470499;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470479,34774,1,16,4799,1,169,4521.5,-5219.5,304.15,0,120,0,0), -- Fire Pillar Controller Bunny
(470480,34773,1,16,4799,1,169,4505,-5203,304.15,0,120,0,0), -- Fire Pillar Bunny
(470481,34773,1,16,4799,1,169,4505,-5214,304.15,0,120,0,0), -- Fire Pillar Bunny
(470482,34773,1,16,4799,1,169,4505,-5225,304.15,0,120,0,0), -- Fire Pillar Bunny
(470483,34773,1,16,4799,1,169,4505,-5236,304.15,0,120,0,0), -- Fire Pillar Bunny
(470484,34773,1,16,4799,1,169,4516,-5203,304.15,0,120,0,0), -- Fire Pillar Bunny
(470485,34773,1,16,4799,1,169,4516,-5214,304.15,0,120,0,0), -- Fire Pillar Bunny
(470486,34773,1,16,4799,1,169,4516,-5225,304.15,0,120,0,0), -- Fire Pillar Bunny
(470487,34773,1,16,4799,1,169,4516,-5236,304.19,0,120,0,0), -- Fire Pillar Bunny
(470488,34773,1,16,4799,1,169,4527,-5203,304.15,0,120,0,0), -- Fire Pillar Bunny
(470489,34773,1,16,4799,1,169,4527,-5214,304.15,0,120,0,0), -- Fire Pillar Bunny
(470490,34773,1,16,4799,1,169,4527,-5225,304.15,0,120,0,0), -- Fire Pillar Bunny
(470491,34773,1,16,4799,1,169,4527,-5236,304.19,0,120,0,0), -- Fire Pillar Bunny
(470492,34773,1,16,4799,1,169,4538,-5203,304.15,0,120,0,0), -- Fire Pillar Bunny
(470493,34773,1,16,4799,1,169,4538,-5214,304.15,0,120,0,0), -- Fire Pillar Bunny
(470494,34773,1,16,4799,1,169,4538,-5225,304.15,0,120,0,0), -- Fire Pillar Bunny
(470495,34773,1,16,4799,1,169,4538,-5236,304.15,0,120,0,0), -- Fire Pillar Bunny
(470496,35064,1,16,5333,1,169,4611,-6790,213.62,0,120,0,0), -- Eye of Frost
(470497,35064,1,16,5333,1,169,4633,-6764,215.97,0,120,0,0), -- Eye of Frost
(470498,35064,1,16,5333,1,169,4638,-6796,216.65,0,120,0,0), -- Eye of Frost
(470499,35064,1,16,5333,1,169,4607,-6764,214.72,0,120,0,0); -- Eye of Frost
DELETE FROM `gameobject` WHERE `guid` BETWEEN 270047 AND 270122;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(270047,196460,1,16,4801,1,169,4930,-6464,160.63,0,0,1,30,100,1), -- Fire Portal Stone
(270048,196459,1,16,4801,1,169,4941,-6462,160.62,0,0,1,30,100,1), -- Frost Portal Stone
(270049,196461,1,16,4801,1,169,4944,-6468,161.1,0,0,1,30,100,1), -- Shadow Portal Stone
(270050,195678,1,16,4801,1,169,4937.4,-6471.6,161.7,0,0,1,30,100,1), -- Burning Determination
(270051,195680,1,16,4801,1,169,4937.4,-6471.6,161.7,0,0,1,30,100,1), -- Icy Morality
(270052,195364,1,16,4801,1,169,4937.4,-6471.6,161.7,0,0,1,30,100,1), -- Grim Intention
(270053,195681,1,16,4799,1,169,4521.2,-5184.2,305,0,0,1,30,100,1), -- Waning Sanity
(270054,195681,1,16,5333,1,169,4599.9,-6798,213.3,0,0,1,30,100,1), -- Waning Sanity
(270055,195681,1,16,4800,1,169,4401.9,-5092,337,0,0,1,30,100,1), -- Waning Sanity
(270056,195651,1,16,5333,1,169,4598,-6803,212.95,0,0,1,30,100,1), -- Essence of Ice
(270057,195651,1,16,5333,1,169,4594,-6794,213.18,0,0,1,30,100,1), -- Essence of Ice
(270058,195651,1,16,5333,1,169,4607,-6803,212.67,0,0,1,30,100,1), -- Essence of Ice
(270059,195651,1,16,5333,1,169,4603,-6794,213.76,0,0,1,30,100,1), -- Essence of Ice
(270060,195651,1,16,5333,1,169,4607,-6785,213.39,0,0,1,30,100,1), -- Essence of Ice
(270061,195651,1,16,5333,1,169,4603,-6776,214.33,0,0,1,30,100,1), -- Essence of Ice
(270062,195651,1,16,5333,1,169,4607,-6767,215.13,0,0,1,30,100,1), -- Essence of Ice
(270063,195651,1,16,5333,1,169,4603,-6758,211.5,0,0,1,30,100,1), -- Essence of Ice
(270064,195651,1,16,5333,1,169,4616,-6803,213.04,0,0,1,30,100,1), -- Essence of Ice
(270065,195651,1,16,5333,1,169,4612,-6794,213.56,0,0,1,30,100,1), -- Essence of Ice
(270066,195651,1,16,5333,1,169,4616,-6785,214.77,0,0,1,30,100,1), -- Essence of Ice
(270067,195651,1,16,5333,1,169,4612,-6776,215.9,0,0,1,30,100,1), -- Essence of Ice
(270068,195651,1,16,5333,1,169,4616,-6767,216.34,0,0,1,30,100,1), -- Essence of Ice
(270069,195651,1,16,5333,1,169,4612,-6758,215.44,0,0,1,30,100,1), -- Essence of Ice
(270070,195651,1,16,5333,1,169,4616,-6749,215.08,0,0,1,30,100,1), -- Essence of Ice
(270071,195651,1,16,5333,1,169,4621,-6812,211.54,0,0,1,30,100,1), -- Essence of Ice
(270072,195651,1,16,5333,1,169,4625,-6803,214.73,0,0,1,30,100,1), -- Essence of Ice
(270073,195651,1,16,5333,1,169,4621,-6794,214.28,0,0,1,30,100,1), -- Essence of Ice
(270074,195651,1,16,5333,1,169,4625,-6785,214.94,0,0,1,30,100,1), -- Essence of Ice
(270075,195651,1,16,5333,1,169,4621,-6776,215.9,0,0,1,30,100,1), -- Essence of Ice
(270076,195651,1,16,5333,1,169,4625,-6767,215.24,0,0,1,30,100,1), -- Essence of Ice
(270077,195651,1,16,5333,1,169,4621,-6758,216.33,0,0,1,30,100,1), -- Essence of Ice
(270078,195651,1,16,5333,1,169,4625,-6749,216.28,0,0,1,30,100,1), -- Essence of Ice
(270079,195651,1,16,5333,1,169,4630,-6812,213.64,0,0,1,30,100,1), -- Essence of Ice
(270080,195651,1,16,5333,1,169,4634,-6803,216.21,0,0,1,30,100,1), -- Essence of Ice
(270081,195651,1,16,5333,1,169,4630,-6794,214.94,0,0,1,30,100,1), -- Essence of Ice
(270082,195651,1,16,5333,1,169,4634,-6785,215.96,0,0,1,30,100,1), -- Essence of Ice
(270083,195651,1,16,5333,1,169,4630,-6776,215.49,0,0,1,30,100,1), -- Essence of Ice
(270084,195651,1,16,5333,1,169,4634,-6767,216.08,0,0,1,30,100,1), -- Essence of Ice
(270085,195651,1,16,5333,1,169,4630,-6758,216.05,0,0,1,30,100,1), -- Essence of Ice
(270086,195651,1,16,5333,1,169,4634,-6749,211.91,0,0,1,30,100,1), -- Essence of Ice
(270087,195651,1,16,5333,1,169,4643,-6803,217.58,0,0,1,30,100,1), -- Essence of Ice
(270088,195651,1,16,5333,1,169,4639,-6794,216.91,0,0,1,30,100,1), -- Essence of Ice
(270089,195651,1,16,5333,1,169,4643,-6785,217.34,0,0,1,30,100,1), -- Essence of Ice
(270090,195651,1,16,5333,1,169,4639,-6776,215.39,0,0,1,30,100,1), -- Essence of Ice
(270091,195651,1,16,5333,1,169,4643,-6767,216.41,0,0,1,30,100,1), -- Essence of Ice
(270092,195651,1,16,5333,1,169,4639,-6758,214.94,0,0,1,30,100,1), -- Essence of Ice
(270093,195651,1,16,5333,1,169,4652,-6803,216.84,0,0,1,30,100,1), -- Essence of Ice
(270094,195651,1,16,5333,1,169,4652,-6785,218.75,0,0,1,30,100,1), -- Essence of Ice
(270095,195651,1,16,5333,1,169,4648,-6776,216.89,0,0,1,30,100,1), -- Essence of Ice
(270096,195651,1,16,5333,1,169,4652,-6767,214.75,0,0,1,30,100,1), -- Essence of Ice
(270097,195651,1,16,5333,1,169,4661,-6803,206.96,0,0,1,30,100,1), -- Essence of Ice
(270098,195651,1,16,5333,1,169,4657,-6794,219.28,0,0,1,30,100,1), -- Essence of Ice
(270099,195651,1,16,5333,1,169,4661,-6785,217.99,0,0,1,30,100,1), -- Essence of Ice
(270100,195651,1,16,5333,1,169,4657,-6776,215.82,0,0,1,30,100,1), -- Essence of Ice
(270101,195345,1,16,5333,1,169,4620,-6782,214.53,0,0,1,5,100,1), -- Frost Rune
(270102,195345,1,16,5333,1,169,4622,-6799,213.64,0,0,1,5,100,1), -- Frost Rune
(270103,195345,1,16,5333,1,169,4601,-6780,212.39,0,0,1,5,100,1), -- Frost Rune
(270104,195345,1,16,5333,1,169,4648,-6784,217.28,0,0,1,5,100,1), -- Frost Rune
(270105,195345,1,16,5333,1,169,4642,-6774,214.91,0,0,1,5,100,1), -- Frost Rune
(270106,195345,1,16,5333,1,169,4622,-6756,215.61,0,0,1,5,100,1), -- Frost Rune
(270107,195345,1,16,5333,1,169,4640,-6756,212.48,0,0,1,5,100,1), -- Frost Rune
(270108,195345,1,16,5333,1,169,4628,-6810,213.24,0,0,1,5,100,1), -- Frost Rune
(270109,195345,1,16,5333,1,169,4600,-6796,212.57,0,0,1,5,100,1), -- Frost Rune
(270110,201597,1,16,4800,1,169,4358,-5080,335.5,0,0,1,30,100,1), -- Touch to Begin
(270111,195663,1,16,4800,1,169,4342,-5050,335.5,0,0,1,30,100,1), -- Portal of Weeping Souls
(270112,195663,1,16,4800,1,169,4333,-5100,335.49,0,0,1,30,100,1), -- Portal of Weeping Souls
(270113,195663,1,16,4800,1,169,4384,-5108,335.5,0,0,1,30,100,1), -- Portal of Weeping Souls
(270114,195663,1,16,4800,1,169,4372,-5062,335.62,0,0,1,30,100,1), -- Portal of Weeping Souls
(270115,195661,1,16,4800,1,169,4350,-5062,335.5,0,0,1,30,100,1), -- Shadow Rune
(270116,195661,1,16,4800,1,169,4366,-5070,335.38,0,0,1,30,100,1), -- Shadow Rune
(270117,195661,1,16,4800,1,169,4346,-5080,335.5,0,0,1,30,100,1), -- Shadow Rune
(270118,195661,1,16,4800,1,169,4340,-5092,335.5,0,0,1,30,100,1), -- Shadow Rune
(270119,195661,1,16,4800,1,169,4352,-5100,335.5,0,0,1,30,100,1), -- Shadow Rune
(270120,195661,1,16,4800,1,169,4368,-5098,335.5,0,0,1,30,100,1), -- Shadow Rune
(270121,195661,1,16,4800,1,169,4376,-5086,335.39,0,0,1,30,100,1), -- Shadow Rune
(270122,195661,1,16,4800,1,169,4362,-5112,335.5,0,0,1,30,100,1); -- Shadow Rune
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=35076 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35076,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frost Burst Bunny - On summoned - react passive'),
(35076,0,1,0,61,0,100,0,0,0,0,0,0,11,66743,0,0,0,0,0,1,0,0,0,0,0,0,0,'Frost Burst Bunny - On summoned - cast Frost Burst');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=3 AND `SourceEntry`=66190;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,66190,0,0,31,0,4,0,0,0,'Spell 66190 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=66212;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,66212,0,0,31,0,4,0,0,0,'Spell 66212 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=68189;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68189,0,0,31,0,4,0,0,0,'Spell 68189 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=66743;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,66743,0,0,31,0,4,0,0,0,'Spell 66743 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=68242 AND `SourceGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68242,0,0,31,0,3,35913,0,0,'Spell 68242 - target Weeping Soul');
DELETE FROM `gameobject_addon` WHERE `guid`=270050;
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES (270050,8,1000);
DELETE FROM `gameobject_addon` WHERE `guid`=270051;
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES (270051,9,1000);
DELETE FROM `gameobject_addon` WHERE `guid`=270052;
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES (270052,7,1000);

-- ---------------------------------------------------------------------------
-- Joy Ride: nobody cast the credit of the Rocketway (spell 92686).
-- The Bilgewater Rocket-jockeys teleport to the stations (as before), the way between the two ends of the Rocketway counts now.
-- Script: Kalimdor/zone_azshara.cpp.
-- achievements: 5454
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_bilgewater_rocket_jockey' WHERE `entry` IN (43217);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43217 AND `source_type`=0; -- replaced by the script

-- ---------------------------------------------------------------------------
-- Bounce: the trampoline of the Whistling Grove did nothing.
-- The place is the Soft Target of the quest The Bears Up There, spell 95531 casts the counter 95529 (3.5 s) on the player, 79024 throws him up.
-- Estimates: period of 3 s, radius of 4 yards.
-- achievements: 5483
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (40242);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=40242 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40242,0,0,1,60,0,100,0,1000,1000,3000,3000,0,11,79024,2,0,0,0,0,18,4,0,0,0,0,0,0,'Soft Target - Every 3 s - Trampoline Bounce on the players'),
(40242,0,1,0,61,0,100,0,0,0,0,0,0,11,95531,2,0,0,0,0,18,4,0,0,0,0,0,0,'Soft Target - Every 3 s - counter of the achievement on the players');

-- ---------------------------------------------------------------------------
-- E'ko Madness: the creatures of Winterspring never left their E'ko.
-- The charm spells are negative spells with the attribute that a dead caster may cast them: the killed creature casts them on its killer.
-- Estimate: chance of 20 % (chance of the E'ko items in creature_loot_template).
-- achievements: 5443
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (7430,7447,7449,7457);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=7438 AND `id` IN (1)) OR (`entryorguid`=7439 AND `id` IN (6)) OR (`entryorguid`=7440 AND `id` IN (1)) OR (`entryorguid`=7441 AND `id` IN (3)) OR (`entryorguid`=7442 AND `id` IN (3)) OR (`entryorguid`=10738 AND `id` IN (3)) OR (`entryorguid`=10916 AND `id` IN (1)) OR (`entryorguid`=7450 AND `id` IN (1)) OR (`entryorguid`=7451 AND `id` IN (1)) OR (`entryorguid`=7452 AND `id` IN (2)) OR (`entryorguid`=7453 AND `id` IN (2)) OR (`entryorguid`=7454 AND `id` IN (2)) OR (`entryorguid`=49245 AND `id` IN (1)) OR (`entryorguid`=7443 AND `id` IN (1)) OR (`entryorguid`=7444 AND `id` IN (1)) OR (`entryorguid`=7445 AND `id` IN (1)) OR (`entryorguid`=7446 AND `id` IN (1)) OR (`entryorguid`=7428 AND `id` IN (4)) OR (`entryorguid`=7429 AND `id` IN (1)) OR (`entryorguid`=7430 AND `id` IN (0)) OR (`entryorguid`=7431 AND `id` IN (1)) OR (`entryorguid`=7432 AND `id` IN (4)) OR (`entryorguid`=7433 AND `id` IN (3)) OR (`entryorguid`=7434 AND `id` IN (4)) OR (`entryorguid`=7447 AND `id` IN (0)) OR (`entryorguid`=7448 AND `id` IN (2)) OR (`entryorguid`=7449 AND `id` IN (0)) OR (`entryorguid`=7457 AND `id` IN (0)) OR (`entryorguid`=7458 AND `id` IN (2)) OR (`entryorguid`=7459 AND `id` IN (2)) OR (`entryorguid`=7460 AND `id` IN (2)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7438,0,1,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Ursa - On death - cast the E''ko charm on the players'),
(7439,0,6,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Shaman - On death - cast the E''ko charm on the players'),
(7440,0,1,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Den Watcher - On death - cast the E''ko charm on the players'),
(7441,0,3,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Totemic - On death - cast the E''ko charm on the players'),
(7442,0,3,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Pathfinder - On death - cast the E''ko charm on the players'),
(10738,0,3,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'High Chief Winterfall - On death - cast the E''ko charm on the players'),
(10916,0,1,0,6,0,20,0,0,0,0,0,0,11,91082,2,0,0,0,0,27,0,0,0,0,0,0,0,'Winterfall Runner - On death - cast the E''ko charm on the players'),
(7450,0,1,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Ragged Owlbeast - On death - cast the E''ko charm on the players'),
(7451,0,1,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Raging Owlbeast - On death - cast the E''ko charm on the players'),
(7452,0,2,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Crazed Owlbeast - On death - cast the E''ko charm on the players'),
(7453,0,2,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Moontouched Owlbeast - On death - cast the E''ko charm on the players'),
(7454,0,2,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Berserk Owlbeast - On death - cast the E''ko charm on the players'),
(49245,0,1,0,6,0,20,0,0,0,0,0,0,11,91991,2,0,0,0,0,27,0,0,0,0,0,0,0,'Rampaging Owlbeast - On death - cast the E''ko charm on the players'),
(7443,0,1,0,6,0,20,0,0,0,0,0,0,11,91992,2,0,0,0,0,27,0,0,0,0,0,0,0,'Shardtooth Mauler - On death - cast the E''ko charm on the players'),
(7444,0,1,0,6,0,20,0,0,0,0,0,0,11,91992,2,0,0,0,0,27,0,0,0,0,0,0,0,'Shardtooth Bear - On death - cast the E''ko charm on the players'),
(7445,0,1,0,6,0,20,0,0,0,0,0,0,11,91992,2,0,0,0,0,27,0,0,0,0,0,0,0,'Elder Shardtooth - On death - cast the E''ko charm on the players'),
(7446,0,1,0,6,0,20,0,0,0,0,0,0,11,91992,2,0,0,0,0,27,0,0,0,0,0,0,0,'Rabid Shardtooth - On death - cast the E''ko charm on the players'),
(7428,0,4,0,6,0,20,0,0,0,0,0,0,11,93150,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostmaul Giant - On death - cast the E''ko charm on the players'),
(7429,0,1,0,6,0,20,0,0,0,0,0,0,11,93150,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostmaul Preserver - On death - cast the E''ko charm on the players'),
(7430,0,0,0,6,0,20,0,0,0,0,0,0,11,93157,2,0,0,0,0,27,0,0,0,0,0,0,0,'Young Frostsaber - On death - cast the E''ko charm on the players'),
(7431,0,1,0,6,0,20,0,0,0,0,0,0,11,93157,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostsaber - On death - cast the E''ko charm on the players'),
(7432,0,4,0,6,0,20,0,0,0,0,0,0,11,93157,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostsaber Stalker - On death - cast the E''ko charm on the players'),
(7433,0,3,0,6,0,20,0,0,0,0,0,0,11,93157,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostsaber Huntress - On death - cast the E''ko charm on the players'),
(7434,0,4,0,6,0,20,0,0,0,0,0,0,11,93157,2,0,0,0,0,27,0,0,0,0,0,0,0,'Frostsaber Pride Watcher - On death - cast the E''ko charm on the players'),
(7447,0,0,0,6,0,20,0,0,0,0,0,0,11,93164,2,0,0,0,0,27,0,0,0,0,0,0,0,'Fledgling Chillwind - On death - cast the E''ko charm on the players'),
(7448,0,2,0,6,0,20,0,0,0,0,0,0,11,93164,2,0,0,0,0,27,0,0,0,0,0,0,0,'Chillwind Chimaera - On death - cast the E''ko charm on the players'),
(7449,0,0,0,6,0,20,0,0,0,0,0,0,11,93164,2,0,0,0,0,27,0,0,0,0,0,0,0,'Chillwind Ravager - On death - cast the E''ko charm on the players'),
(7457,0,0,0,6,0,20,0,0,0,0,0,0,11,93165,2,0,0,0,0,27,0,0,0,0,0,0,0,'Rogue Ice Thistle - On death - cast the E''ko charm on the players'),
(7458,0,2,0,6,0,20,0,0,0,0,0,0,11,93165,2,0,0,0,0,27,0,0,0,0,0,0,0,'Ice Thistle Yeti - On death - cast the E''ko charm on the players'),
(7459,0,2,0,6,0,20,0,0,0,0,0,0,11,93165,2,0,0,0,0,27,0,0,0,0,0,0,0,'Ice Thistle Matriarch - On death - cast the E''ko charm on the players'),
(7460,0,2,0,6,0,20,0,0,0,0,0,0,11,93165,2,0,0,0,0,27,0,0,0,0,0,0,0,'Ice Thistle Patriarch - On death - cast the E''ko charm on the players');

-- ---------------------------------------------------------------------------
-- Full Caravan: Fiona and Beezil Linkspanner could not be recruited.
-- Fiona: spell 94998 (reward of the quests 27369 and 27372) had no effect and never reached the player.
-- Beezil Linkspanner: his texts 16957 and 16958 and broadcast text 46119 existed without a gossip option, spell 85811 was missing (not in the client). Source: warcraft.wiki.gg (Full Caravan): talk to him after Gathering Some Grub(s).
-- achievements: 5442
-- ---------------------------------------------------------------------------
UPDATE `spell_dbc` SET `CastingTimeIndex`=1,`RangeIndex`=13 WHERE `Id`=94998;
DELETE FROM `spell_dbc` WHERE `Id`=85811;
INSERT INTO `spell_dbc` (`Id`,`Attributes`,`AttributesEx`,`AttributesEx2`,`AttributesEx3`,`AttributesEx4`,`AttributesEx5`,`AttributesEx6`,`AttributesEx7`,`AttributesEx8`,`AttributesEx9`,`AttributesEx10`,`CastingTimeIndex`,`DurationIndex`,`RangeIndex`,`SchoolMask`,`SpellAuraOptionsId`,`SpellCastingRequirementsId`,`SpellCategoriesId`,`SpellClassOptionsId`,`SpellEquippedItemsId`,`SpellInterruptsId`,`SpellLevelsId`,`SpellTargetRestrictionsId`,`SpellName`) VALUES
(85811,256,0,0,0,0,0,0,0,0,0,0,1,0,13,0,0,0,0,0,0,0,0,0,'(Serverside/Non-DB2) Recruit Beezil Linkspanner');
DELETE FROM `spelleffect_dbc` WHERE `Id` IN (162210,162211);
INSERT INTO `spelleffect_dbc` (`Id`,`Effect`,`EffectMiscValue`,`EffectImplicitTargetA`,`SpellID`,`EffectIndex`,`Comment`) VALUES
(162210,3,0,25,94998,0,'Achievement Check - Full Caravan'),
(162211,16,27563,25,85811,0,'Recruit Beezil Linkspanner - quest flag 27563');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12081 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`) VALUES (12081,0,0,'You know, if you\'re looking for a place to hide out, you\'re free to join us in our caravan.',46119,1,1,12082);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46022);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=46022 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46022,0,0,0,62,0,100,0,12081,0,0,0,0,134,85811,2,0,0,0,0,7,0,0,0,0,0,0,0,'Beezil Linkspanner - On gossip select - Beezil Linkspanner joins the caravan');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12081 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(15,12081,0,0,0,8,0,27456,0,0,0,'Beezil Linkspanner - after quest 27456'),
(15,12081,0,0,0,8,0,27563,0,0,1,'Beezil Linkspanner - not recruited yet');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=12081;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(14,12081,16956,0,0,8,0,27563,0,0,1,'Beezil Linkspanner - not recruited yet'),
(14,12081,16958,0,0,8,0,27563,0,0,0,'Beezil Linkspanner - recruited');

-- ---------------------------------------------------------------------------
-- Help the Bombardier!: the daily quest Fire From the Sky (28736) had no quest giver.
-- The artillery, the infantry and spell 91122 work since 2026_12_25_18; a group of nine infantrymen and their elite stand inside the 8 yards of one shell.
-- Place: quest_poi of 28736. Assumption: the daily comes after the quest 28497 of the same name.
-- achievements: 5317
-- ---------------------------------------------------------------------------
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=48699 AND `SourceEntry`=90800 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=28736;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES (18,48699,90800,0,1,9,0,28736,0,0,0,'Confiscated Artillery - daily quest Fire From the Sky taken');
UPDATE `quest_template_addon` SET `PrevQuestID`=28497 WHERE `ID` IN (28736);
DELETE FROM `creature` WHERE `guid` BETWEEN 470500 AND 470500;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470500,49523,1,5034,5034,1,169,-8323,-43,226.9,2.8,120,0,0); -- Weathered Nomad

-- ---------------------------------------------------------------------------
-- Skyshattered: the six Dragonmaw races had no first quest and no race (a race was complete as soon as it was accepted).
-- Earning Your Wings... (11063) is started by Ja'y Nosliw (warcraft.wiki.gg). Script: Outland/zone_shadowmoon_valley.cpp, spells 40890 to 40945 and 41064, targets 23356 to 23361.
-- Estimates: way, speed, rate of the projectiles. A distance of more than 100 yards or the death of the player fails the quest.
-- achievements: 1638
-- ---------------------------------------------------------------------------
DELETE FROM `creature_queststarter` WHERE `id`=22433 AND `quest`=11063;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (22433,11063);
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`|2 WHERE `ID` IN (11064,11067,11068,11069,11070,11071);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_dragonmaw_racer' WHERE `entry` IN (23340,23342,23344,23345,23346,23348);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_dragonmaw_race_target',`unit_flags`=`unit_flags`|33554432 WHERE `entry` IN (23356,23357,23358,23359,23360,23361);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=40905;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,40905,0,0,31,0,4,0,0,0,'Spell 40905 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=40900;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,40900,0,0,31,0,4,0,0,0,'Spell 40900 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=40929;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,40929,0,0,31,0,4,0,0,0,'Spell 40929 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=40931;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,40931,0,0,31,0,4,0,0,0,'Spell 40931 - players only');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=7 AND `SourceEntry`=41064;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,7,41064,0,0,31,0,4,0,0,0,'Spell 41064 - players only');

-- ---------------------------------------------------------------------------
-- King of the Mountain: Skullcrusher the Mountain could not be fought (his spawns of phase 327 were not visible in area 5584, nobody gave the credit 46967).
-- Script: EasternKingdoms/zone_twilight_highlands.cpp. Source: warcraft.wiki.gg (Skullcrusher the Mountain). The Horde gets its own phase with Zaela and Garona, the known spawns are those of the Alliance.
-- Simplified: no horn and no Cho'gall, the damage of the allies is an estimate.
-- achievements: 5320, 5321
-- ---------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId`=5584 AND `PhaseId` IN (169,327);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (5584,169,'Twilight Highlands - Altar of Twilight - Phase 327 during Skullcrusher the Mountain (Alliance) - Default phase'),(5584,327,'Twilight Highlands - Altar of Twilight - Phase 327 during Skullcrusher the Mountain (Alliance)');
DELETE FROM `phase_area` WHERE `AreaId`=5584 AND `PhaseId` IN (328);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (5584,328,'Twilight Highlands - Altar of Twilight - Phase 328 during Skullcrusher the Mountain (Horde)');
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_skullcrusher_the_mountain' WHERE `entry` IN (46732);
DELETE FROM `creature` WHERE `guid` BETWEEN 470501 AND 470507;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(470501,46732,0,4922,5584,1,328,-5248,-4830,444.4,1.8,120,0,0), -- Skullcrusher the Mountain
(470502,46897,0,4922,5584,1,328,-5242,-4834,444.9,2.6,120,0,0), -- Warlord Zaela
(470503,46893,0,4922,5584,1,328,-5253,-4825,444.9,5.5,120,0,0), -- Garona Halforcen
(470504,50635,0,4922,5584,1,328,-5269,-4825,446,0,120,0,0), -- Altar of Flame
(470505,50636,0,4922,5584,1,328,-5232,-4847,446,0,120,0,0), -- Altar of Frost
(470506,50638,0,4922,5584,1,328,-5249,-4807,446,0,120,0,0), -- Altar of Earth
(470507,50643,0,4922,5584,1,328,-5259,-4849,446,0,120,0,0); -- Altar of Air
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=327 AND `SourceEntry`=5584;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(26,327,5584,0,0,47,0,27787,8,0,0,'Twilight Highlands - Altar of Twilight - Phase 327 during Skullcrusher the Mountain (Alliance) - quest 27787');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=328 AND `SourceEntry`=5584;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(26,328,5584,0,0,47,0,27788,8,0,0,'Twilight Highlands - Altar of Twilight - Phase 328 during Skullcrusher the Mountain (Horde) - quest 27788');

-- ---------------------------------------------------------------------------
-- Visions of Vashj'ir Past: Kvaldir Bonesnapper (quest 25860) could not be attacked by players (unit_flags 256).
-- achievements: 5452
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256 WHERE `entry` IN (42057);

-- ---------------------------------------------------------------------------
-- Fungalophobia: Glop had no script, nobody threw a Boomshroom or gave the aura 95540, which the achievement asks for.
-- Script: Maelstrom/zone_deepholm.cpp. Sources: warcraft.wiki.gg (Fungalmancer Glop), spells 81304, 81319, 81320, 95540, creature_text 43372.
-- Estimates: 8 s until the explosion, one Boomshroom every 7 to 9 s. The spawns 356368 and 356370 were exact copies of 355798 and 355858 (two bosses at one place).
-- Not made: Fungal Horrors (43502).
-- achievements: 5445
-- ---------------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `spell_id`=81319 AND `ScriptName`='spell_glop_boomshroom_explosion';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (81319,'spell_glop_boomshroom_explosion');
DELETE FROM `creature` WHERE (`guid`=356368 AND `id`=43372) OR (`guid`=356370 AND `id`=43503);
DELETE FROM `creature_addon` WHERE `guid` IN (356368,356370);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_fungalmancer_glop' WHERE `entry` IN (43372);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_glop_boomshroom' WHERE `entry` IN (43501);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=81319;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,81319,0,0,31,0,4,0,0,0,'Spell 81319 - players only');

-- ---------------------------------------------------------------------------
-- Avengers of Hyjal: only Ragnaros gave reputation (spell 101620, 800 in heroic mode by spell difficulty 3913). The other six bosses and the trash gave none.
-- Source: warcraft.wiki.gg (Avengers of Hyjal): Beth'tilac, Shannox, Alysrazor and Lord Rhyolith 250 (heroic 500), Baleroc and Majordomo Staghelm 400 (heroic 800).
-- Trash stops at the end of Friendly, Molten Lords, Ancient Core Hounds, Flamewaker Subjugators and Unstable Magma at the end of Honored. Guides give 5 to 50 for one trash mob: 10 and 50 are estimates.
-- achievements: 5827
-- ---------------------------------------------------------------------------
INSERT INTO `creature_onkill_reward` (`creature_id`,`RewOnKillRepFaction1`,`MaxStanding1`,`RewOnKillRepValue1`) VALUES
(52498,1204,7,250),
(53576,1204,7,250),
(53577,1204,7,500),
(53578,1204,7,500),
(53691,1204,7,250),
(53979,1204,7,250),
(54079,1204,7,500),
(54080,1204,7,500),
(52530,1204,7,250),
(54044,1204,7,250),
(54045,1204,7,500),
(54046,1204,7,500),
(53772,1204,7,250),
(53773,1204,7,250),
(53774,1204,7,500),
(53775,1204,7,500),
(53494,1204,7,400),
(53587,1204,7,400),
(53588,1204,7,800),
(53589,1204,7,800),
(52571,1204,7,400),
(53856,1204,7,400),
(53857,1204,7,800),
(53858,1204,7,800),
(53115,1204,5,50),
(54149,1204,5,50),
(53134,1204,5,50),
(54152,1204,5,50),
(53188,1204,5,50),
(54526,1204,5,50),
(53901,1204,5,50),
(54527,1204,5,50),
(53094,1204,4,10),
(54150,1204,4,10),
(53095,1204,4,10),
(54538,1204,4,10),
(53102,1204,4,10),
(53116,1204,4,10),
(54562,1204,4,10),
(53119,1204,4,10),
(54963,1204,4,10),
(53120,1204,4,10),
(54964,1204,4,10),
(53121,1204,4,10),
(54965,1204,4,10),
(53127,1204,4,10),
(54153,1204,4,10),
(53128,1204,4,10),
(54154,1204,4,10),
(53129,1204,4,10),
(53130,1204,4,10),
(53141,1204,4,10),
(54160,1204,4,10),
(53167,1204,4,10),
(54966,1204,4,10),
(53185,1204,4,10),
(54166,1204,4,10),
(53187,1204,4,10),
(54525,1204,4,10),
(53206,1204,4,10),
(54992,1204,4,10),
(53209,1204,4,10),
(53222,1204,4,10),
(54536,1204,4,10),
(53223,1204,4,10),
(54535,1204,4,10),
(53224,1204,4,10),
(54165,1204,4,10),
(53244,1204,4,10),
(54537,1204,4,10),
(53575,1204,4,10),
(53902,1204,4,10),
(53616,1204,4,10),
(54461,1204,4,10),
(53635,1204,4,10),
(53636,1204,4,10),
(53640,1204,4,10),
(53778,1204,4,10),
(53642,1204,4,10),
(53643,1204,4,10),
(53648,1204,4,10),
(53732,1204,4,10),
(54967,1204,4,10),
(53786,1204,4,10),
(54056,1204,4,10),
(53793,1204,4,10),
(53973,1204,4,10),
(54073,1204,4,10),
(54164,1204,4,10),
(54143,1204,4,10),
(54196,1204,4,10),
(54161,1204,4,10),
(54162,1204,4,10) AS `new`
ON DUPLICATE KEY UPDATE `RewOnKillRepFaction1`=`new`.`RewOnKillRepFaction1`,`MaxStanding1`=`new`.`MaxStanding1`,`RewOnKillRepValue1`=`new`.`RewOnKillRepValue1`;

-- ---------------------------------------------------------------------------
-- Stood in the Fire: every death gave the achievement. Since patch 4.3 it asks for a death to Deathwing in Dragon Soul (warcraft.wiki.gg). Script: DragonSoul/instance_dragon_soul.cpp.
-- achievements: 5518
-- ---------------------------------------------------------------------------
DELETE FROM `achievement_criteria_data` WHERE `criteria_id`=18672;
INSERT INTO `achievement_criteria_data` (`criteria_id`,`type`,`value1`,`value2`,`ScriptName`) VALUES (18672,11,0,0,'achievement_stood_in_the_fire');

-- ---------------------------------------------------------------------------
-- Ice Mammoth and Grand Ice Mammoth: Lillehoff sold only the mammoths of the Horde (44080, 44086), the Alliance could not get 43958 and 43961.
-- Source: item data (reputation 1119 revered and exalted, Alliance only), warcraft.wiki.gg, and the empty slots 10 and 16 in the list of the vendor.
-- achievements: 2082, 2083
-- ---------------------------------------------------------------------------
DELETE FROM `npc_vendor` WHERE `entry`=32540 AND `item` IN (43958,43961);
INSERT INTO `npc_vendor` (`entry`,`slot`,`item`,`maxcount`,`incrtime`,`ExtendedCost`,`type`,`PlayerConditionID`,`VerifiedBuild`) VALUES (32540,10,43958,0,0,0,1,0,0),(32540,16,43961,0,0,0,1,0,0);

-- ---------------------------------------------------------------------------
-- The Only Homes We Have (27804): no fire of Firebeard's Patrol could be put out, the quest was impossible.
-- Honorable Bearing (27806) needs it together with Welcome Relief (27803) since the group of the two quests is right.
-- The Wildhammer Water Bucket (62508, spell 87250) removes the fire aura 87252 around the target place, 98 of the 129 bunnies burn.
-- Estimate: the fire is back after two minutes.
-- achievements: 4873
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=46849;
DELETE FROM `smart_scripts` WHERE `entryorguid`=46849 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46849,0,0,1,8,0,100,0,87250,0,0,0,0,33,46849,0,0,0,0,0,7,0,0,0,0,0,0,0,'Firebeard\'s Patrol Fire Bunny - On spell 87250 hit - quest credit 46849'),
(46849,0,1,0,61,0,100,0,0,0,0,0,0,41,500,120,0,0,0,0,1,0,0,0,0,0,0,0,'Firebeard\'s Patrol Fire Bunny - On spell hit - despawn, back after 120 s');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=87250;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,87250,0,0,31,0,3,46849,0,0,'Extinguish Fire - target Firebeard\'s Patrol Fire Bunny'),
(13,1,87250,0,0,1,0,87252,0,0,0,'Extinguish Fire - target burns');

-- ---------------------------------------------------------------------------
-- The Cape of Stranglethorn (zone 5287), loremaster needs 60 quests: the Bloodsail officers refused to talk because the reward spell of 26624 did not change the standing.
-- achievements: 4905
-- ---------------------------------------------------------------------------
DELETE FROM `spell_script_names` WHERE `spell_id`=81310;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(81310,'spell_cape_of_stranglethorn_getting_in_with_the_bloodsail');
UPDATE `creature_template` SET `ScriptName`='npc_cape_of_stranglethorn_baron_revilgaz' WHERE `entry`=2496;
-- The work on board begins after the first day as a pirate, the player becomes an enemy again when the report (26665) has been handed in
UPDATE `quest_template_addon` SET `PrevQuestID`=26631 WHERE `ID` IN (26634,26635);
UPDATE `quest_template_addon` SET `PrevQuestID`=26644 WHERE `ID` IN (26647,26648);
UPDATE `quest_template_addon` SET `PrevQuestID`=26649 WHERE `ID`=26650;
UPDATE `quest_template_addon` SET `PrevQuestID`=26650 WHERE `ID` IN (26662,26663,26664);
