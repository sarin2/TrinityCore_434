-- Quests inside the classic dungeons whose giver stood nowhere: Blackfathom Deeps, Gnomeregan, Razorfen Downs, Zul'Farrak, Uldaman, Blackrock Depths, Stratholme, Scholomance, Dire Maul
-- Creature guids 473200-473399 (used: 473200-473249), no gameobjects. waypoint_data 105061 is a number fixed in the script of Kirtonos
-- Places: the client knows a map point for the hand-in of nearly every one of these quests (quest_poi, objective -1). The persons stand at these points, a few yards apart, on the measured floor.
-- The exact spot and all orientations are ESTIMATES. Where no map point exists the line says so.
-- All persons are immune to players and monsters (unit_flags 768), because monsters fight a few yards away.

-- ################ Two sides in one dungeon ################
-- Alliance and Horde send different persons to the same spot. Only the own side sees them: phase 171 for the Alliance, phase 170 for the Horde (Blackfathom Deeps already has phase 170).
DELETE FROM `phase_area` WHERE (`AreaId`=719 AND `PhaseId`=171) OR (`AreaId` IN (1337,1584,2557) AND `PhaseId` IN (169,170,171));
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(719,171,'Blackfathom Deeps - Phase 171: people of the Alliance'),
(1337,169,'Uldaman - Default phase'),
(1337,170,'Uldaman - Phase 170: people of the Horde'),
(1337,171,'Uldaman - Phase 171: people of the Alliance'),
(1584,169,'Blackrock Depths - Default phase'),
(1584,170,'Blackrock Depths - Phase 170: people of the Horde'),
(1584,171,'Blackrock Depths - Phase 171: people of the Alliance'),
(2557,169,'Dire Maul - Default phase'),
(2557,170,'Dire Maul - Phase 170: people of the Horde'),
(2557,171,'Dire Maul - Phase 171: people of the Alliance');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceId`=0 AND ((`SourceGroup`=171 AND `SourceEntry`=719) OR (`SourceGroup` IN (170,171) AND `SourceEntry` IN (1337,1584,2557)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,171,719,0,0,6,0,469,0,0,0,0,0,'','Blackfathom Deeps - phase 171 for the Alliance'),
(26,170,1337,0,0,6,0,67,0,0,0,0,0,'','Uldaman - phase 170 for the Horde'),
(26,171,1337,0,0,6,0,469,0,0,0,0,0,'','Uldaman - phase 171 for the Alliance'),
(26,170,1584,0,0,6,0,67,0,0,0,0,0,'','Blackrock Depths - phase 170 for the Horde'),
(26,171,1584,0,0,6,0,469,0,0,0,0,0,'','Blackrock Depths - phase 171 for the Alliance'),
(26,170,2557,0,0,6,0,67,0,0,0,0,0,'','Dire Maul - phase 170 for the Horde'),
(26,171,2557,0,0,6,0,469,0,0,0,0,0,'','Dire Maul - phase 171 for the Alliance');

-- ################ Persons ################
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 473200 AND 473399;
DELETE FROM `creature` WHERE `guid` BETWEEN 473200 AND 473399;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
-- Blackfathom Deeps, just inside the entrance. Alliance:
(473200,33260,48,719,719,1,171,-162,76,-40.05,1.2,300,0,0,768), -- Sentinel Aluwyn: 26883, takes 26897 and 26898
(473201,33256,48,719,719,1,171,-159,79,-39.3,1.25,300,0,0,768), -- Ashelan Northwood: 26881, takes 26882
(473202,33258,48,719,719,1,171,-160,73.5,-39.4,1.25,300,0,0,768), -- Relwyn Shadestar: 26884
(473203,33261,48,719,719,1,171,-165,74,-40.2,1.15,300,0,0,768), -- Sentinel-trainee Issara: 26885
-- Horde:
(473204,44375,48,719,719,1,170,-159.5,75,-39.6,1.25,300,0,0,768), -- Zeya: 26892
-- Moonshrine Ruins, both sides:
(473205,44387,48,719,719,1,169,-728,29,-30.4,5.2,300,0,0,768), -- Flaming Eradicator: 26899
-- Gnomeregan. The members of the G-Team wait on the way:
(473206,44556,90,721,721,1,169,-350.5,7.5,-152.8,5.8,300,0,0,768), -- Murd Doc: 26939, above the Hall of Gears
(473207,44560,90,721,721,1,169,-447,199,-207.9,4.71,300,0,0,768), -- B.E Barechus: 26941, west hallway of the Hall of Gears
(473208,44561,90,721,721,1,169,-580,561,-273.1,5.0,300,0,0,768), -- Face: 26942, floor of the Launch Bay
(473209,44563,90,721,721,1,169,-472,641,-327.2,2.7,300,0,0,768), -- Hann Ibal: takes 26942, Tinkers' Court
-- Razorfen Downs, entrance:
(473210,44837,129,722,722,1,169,2569,1093,49.6,0.64,300,0,0,768), -- Koristrasza: 27009, 27024, 27029
-- Zul'Farrak, entrance:
(473211,40712,209,1176,1176,1,169,1237,833,8.9,2.79,300,0,0,768), -- Mazoga's Spirit: 27068, 27071, takes 25556
(473212,7407,209,1176,1176,1,169,1234,826.5,8.9,2.51,300,0,0,768), -- Chief Engineer Bilgewhizzle: 27070
(473213,44929,209,1176,1176,1,169,1231.5,822.5,8.9,2.34,300,0,0,768), -- Tran'rek: 27076
-- Uldaman, Hall of the Keepers behind the entrance. Alliance:
(473214,46234,70,1337,1337,1,171,-227,70.5,-46,4.71,300,0,0,768), -- Lead Prospector Durdin: 27672, 27677
(473215,46233,70,1337,1337,1,171,-230.5,69,-46,4.86,300,0,0,768), -- Olga Runesworn: 27676
(473216,46247,70,1337,1337,1,171,-223.5,69,-46,4.56,300,0,0,768), -- Kand Sandseeker: 27673
-- Horde:
(473217,46236,70,1337,1337,1,170,-227,70.5,-46,4.71,300,0,0,768), -- High Examiner Tae'thelan Bloodwatcher: 27679, 27680
(473218,46235,70,1337,1337,1,170,-230.5,69,-46,4.86,300,0,0,768), -- Lidia Sunglow: 27681
(473219,46241,70,1337,1337,1,170,-223.5,69,-46,4.56,300,0,0,768), -- Aoren Sunglow: 27682
-- Blackrock Depths, cave behind the entrance, both sides:
(473220,45850,230,1584,1584,1,169,423,10,-71.1,0.62,300,0,0,768), -- Maxwort Uberglint: 27596
(473221,45849,230,1584,1584,1,169,438,-4,-70.7,1.1,300,0,0,768), -- Tinkee Steamboil: 27603
-- Alliance:
(473222,45892,230,1584,1584,1,171,453,10.5,-71.1,1.4,300,0,0,768), -- Jalinda Sprig: 27565. No map point, she stands beside Morgan
(473247,45903,230,1584,1584,1,171,449,8,-70.8,1.3,300,0,0,768), -- Morgan: takes 28068 of the Adventure Boards
(473223,45891,230,1584,1584,1,171,486,14,-70.35,2.54,300,0,0,768), -- Oralius: 27568. No map point: "in this little cave", beside the Shadowforge Gate
(473224,45898,230,1584,1584,1,171,454,-101,-61.6,1.93,300,0,0,768), -- Kevin Dawson: 27567
(473225,45894,230,1584,1584,1,171,555,-56,-61.1,3,300,0,0,768), -- Prospector Seymour: 27569, outside of the East Garrison
(473226,45888,230,1584,1584,1,171,838.5,-130,-54.1,0.8,300,0,0,768), -- Mayara Brightwing: 27571, before the Grim Guzzler
(473227,45899,230,1584,1584,1,171,970.5,-196,-61.8,3.9,300,0,0,768), -- Mountaineer Orfus: 27573, before the chamber of Flamelash
(473228,45890,230,1584,1584,1,171,1270.5,-306,-78.15,1.78,300,0,0,768), -- Marshal Maxwell: 27578, behind the Summoners' Tomb
-- Horde:
(473229,45821,230,1584,1584,1,170,461.5,11.6,-71.1,1.77,300,0,0,768), -- Thal'trak Proudtusk: 27579. Place from the coordinates of an old quest guide (36.3, 77.3)
(473248,45823,230,1584,1584,1,170,458,14.4,-71.2,1.77,300,0,0,768), -- High Executioner Nuzrak: takes 28069 of the Adventure Board
(473230,45839,230,1584,1584,1,170,486,14,-70.35,2.54,300,0,0,768), -- Galamav the Marksman: 27582. No map point: Razal'blade is "beyond this gate and to the right"
(473231,45818,230,1584,1584,1,170,454,-101,-61.6,1.93,300,0,0,768), -- Lexlort: 27581
(473232,45820,230,1584,1584,1,170,555,-56,-61.1,3,300,0,0,768), -- Razal'blade: 27585
(473233,45817,230,1584,1584,1,170,838.5,-130,-54.1,0.8,300,0,0,768), -- Hierophant Theodora Mulvadania: 27589
(473234,45824,230,1584,1584,1,170,970.5,-196,-61.8,3.9,300,0,0,768), -- Thunderheart: 27591
(473235,45840,230,1584,1584,1,170,1270.5,-306,-78.15,1.78,300,0,0,768), -- Warlord Goretooth: 27593
-- Stratholme, service entrance, between the other members of the Brotherhood of the Light:
(473236,45206,329,2017,2017,1,169,3684,-3641.5,139.95,3.15,300,0,0,768), -- Crusade Commander Korfax: 27228
-- Scholomance, landing below the entrance:
(473237,45107,289,2057,2057,1,169,196,104,128.4,1.11,300,0,0,768), -- Eva Sarkhoff: 27146, 27147
(473238,45108,289,2057,2057,1,169,196,100.5,128.4,1.24,300,0,0,768), -- Lucien Sarkhoff: 27148
(473239,45109,289,2057,2057,1,169,204,104,128.4,2.03,300,0,0,768), -- Weldon Barov: 27143, 27145
(473240,45110,289,2057,2057,1,169,204,100.5,128.4,1.9,300,0,0,768), -- Alexi Barov: 27140, 27142
-- Dire Maul, Warpwood Quarter:
(473241,44969,429,2557,2557,1,169,45,-190.5,-4.1,1.5,300,0,0,768), -- Furgus Warpwood: 27103, 27104, 27105, takes 27129 and 27130
(473242,44971,429,2557,2557,1,169,56.5,-160.5,-2.7,2.49,300,0,0,768), -- "Ambassador" Dagg'thol: 27107, 27108
-- Dire Maul, Capital Gardens:
(473243,44991,429,2557,2557,1,169,43,176,-3.5,4.18,300,0,0,768), -- Estulan: 27112, 27113, takes 27131 and 27132
(473244,44999,429,2557,2557,1,169,19,191,-3.5,5.12,300,0,0,768), -- Shen'dralar Watcher: 27109
-- Dire Maul, Gordok Commons. One for each side:
(473245,45040,429,2557,2557,1,171,267,-26,-2.6,2.65,300,0,0,768), -- Druid of the Talon: 27125, takes 27133
(473246,45052,429,2557,2557,1,170,267,-26,-2.6,2.65,300,0,0,768); -- Stonemaul Ogre: 27128, takes 27134

-- ################ Entry quests that locked the dungeon quests ################
-- 26939 The G-Team (from level 24) and 27009 The Coldbringer (from level 40) could only be taken after one of their entry quests (26943 Home Sweet Gnome, 26944 Exploring Gnomeregan;
-- 27062, 27063 Looming Threat), which begin two levels later. Entry quests only lead to the person: they are breadcrumbs now, not a requirement. 26941 and 26942 hang on 26939.
UPDATE `quest_template_addon` SET `NextQuestID`=0, `BreadcrumbForQuestId`=26939 WHERE `ID` IN (26943,26944);
UPDATE `quest_template_addon` SET `NextQuestID`=0, `BreadcrumbForQuestId`=27009 WHERE `ID` IN (27062,27063);

-- ################ Quest items that nobody carried ################
-- The client names the carriers (creature_questitem), the loot rows were missing.
-- 27029 Cure the Scourge: Withered Tusk (60756) from the undead quilboar. Chance 80% is an ESTIMATE (the same as for other collecting quests of the old dungeons); 66 carriers for 20 tusks.
DELETE FROM `creature_loot_template` WHERE `Item`=60756 AND `Entry` IN (7327,7328,7329,7332,7333,7334,7335,7337);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(7327,60756,0,80,1,0,1,0,1,1,'Withered Warrior - Withered Tusk'),
(7328,60756,0,80,1,0,1,0,1,1,'Withered Reaver - Withered Tusk'),
(7329,60756,0,80,1,0,1,0,1,1,'Withered Quilguard - Withered Tusk'),
(7332,60756,0,80,1,0,1,0,1,1,'Withered Spearhide - Withered Tusk'),
(7333,60756,0,80,1,0,1,0,1,1,'Withered Battle Boar - Withered Tusk'),
(7334,60756,0,80,1,0,1,0,1,1,'Battle Boar Horror - Withered Tusk'),
(7335,60756,0,80,1,0,1,0,1,1,'Death''s Head Geomancer - Withered Tusk'),
(7337,60756,0,80,1,0,1,0,1,1,'Death''s Head Necromancer - Withered Tusk');
-- 27673 It's What's Inside That Counts, 27682 We Require More Minerals: the two power cores
DELETE FROM `creature_loot_template` WHERE (`Entry`=7023 AND `Item`=62053) OR (`Entry`=7206 AND `Item`=62055);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(7023,62053,0,100,1,0,1,0,1,1,'Obsidian Sentinel - Obsidian Power Core'),
(7206,62055,0,100,1,0,1,0,1,1,'Ancient Stone Keeper - Titan Power Core');

-- ################ 27140 Alexi's Gambit ################
-- The device of the quest (item 12368, spell 17045) puts a trap (176110) into the viewing room that did nothing: it has no radius and never fires.
-- Its spell 18110 is named "student transform": the students become weak skeletons (their spell 18115). The trap now tells the students to change.
-- With the older device of the same kind (Dawn's Gambit) all students of the room, who are neutral before, became hostile: they get the faction of the other creatures of the Scholomance (233).
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=176110;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10475;
DELETE FROM `smart_scripts` WHERE (`entryorguid`=176110 AND `source_type`=1 AND `id`=0) OR (`entryorguid`=10475 AND `source_type`=0 AND `id` IN (0,1));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(176110,1,0,0,60,0,100,1,1000,1000,0,0,0,45,1,1,0,0,0,0,11,10475,100,0,0,0,0,0,'Dawn''s Gambit Trap - After 1 sec - Set Data 1 1 (Scholomance Student) (No Repeat)'),
(10475,0,0,1,38,0,100,0,1,1,0,0,0,11,18115,2,0,0,0,0,1,0,0,0,0,0,0,0,'Scholomance Student - On Data Set 1 1 - Cast ''Viewing Room Student Transform - Effect'''),
(10475,0,1,0,61,0,100,0,0,0,0,0,0,2,233,0,0,0,0,0,1,0,0,0,0,0,0,0,'Scholomance Student - On Data Set 1 1 - Set Faction 233');

-- ################ 27107 Pusillin The Thief ################
-- His first talk ("Do you want to play a game, stinky?") and the first stretch of the chase were skipped, because he started one step too far.
UPDATE `smart_scripts` SET `action_param1`=0, `comment`='Pusillin - On Respawn - Set Event Phase 0 (No Repeat) (Normal Dungeon)' WHERE `entryorguid`=14354 AND `source_type`=0 AND `id`=0 AND `action_type`=22;

-- ################ 27147 Kirtonos the Herald ################
-- The brazier calls him, but he stayed in the air for ever and nobody could attack him: his script flies the path 105061 and lands at its last point (the 14th), and this path was missing.
-- The points are the ones of the original database update for this script (January 2013).
DELETE FROM `waypoint_data` WHERE `id`=105061;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`velocity`,`delay`,`smoothTransition`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(105061,1,316.7087,71.26834,104.5843,NULL,0,0,0,1,0,100,0),
(105061,2,321.1605,72.80973,104.6676,NULL,0,0,0,1,0,100,0),
(105061,3,332.3713,77.98991,105.8621,NULL,0,0,0,1,0,100,0),
(105061,4,333.3254,86.60159,106.6399,NULL,0,0,0,1,0,100,0),
(105061,5,334.1263,101.6836,106.8343,NULL,0,0,0,1,0,100,0),
(105061,6,331.0458,114.5935,106.3621,NULL,0,0,0,1,0,100,0),
(105061,7,329.5439,126.7019,106.1399,NULL,0,0,0,1,0,100,0),
(105061,8,335.2471,136.546,105.7232,NULL,0,0,0,1,0,100,0),
(105061,9,343.21,139.9459,107.6399,NULL,0,0,0,1,0,100,0),
(105061,10,364.3288,140.9012,109.9454,NULL,0,0,0,1,0,100,0),
(105061,11,362.676,115.6384,110.3065,NULL,0,0,0,1,0,100,0),
(105061,12,341.7896,91.9439,107.1676,NULL,0,0,0,1,0,100,0),
(105061,13,313.4945,93.45945,104.0565,NULL,0,0,0,1,0,100,0),
(105061,14,306.3839,93.61675,104.0565,NULL,0,0,0,1,0,100,0);
-- The Brazier of the Herald (175564) cannot be selected (flag 16) and nothing ever changed that, so no player could call him; in 4.x a click on the brazier calls him.
-- Without the flag for good he could be called again and again. A hidden marker beside the brazier therefore clears the flag only while no living Kirtonos is there and he was not killed yet.
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(473249,15214,289,2057,2057,1,169,325.122,93.6436,101.637,3.16,300,0,0); -- Invisible Stalker
DELETE FROM `smart_scripts` WHERE `entryorguid`=-473249 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-473249,0,0,0,60,0,100,0,1000,1000,2000,2000,0,106,16,0,0,0,0,0,20,175564,10,0,0,0,0,0,'Invisible Stalker - Every 2 sec - Remove Flag Not Selectable from Brazier of the Herald (Kirtonos not there and not killed)'),
(-473249,0,1,0,60,0,100,0,1000,1000,2000,2000,0,105,16,0,0,0,0,0,20,175564,10,0,0,0,0,0,'Invisible Stalker - Every 2 sec - Add Flag Not Selectable to Brazier of the Herald (Kirtonos there)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=-473249 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,-473249,0,0,29,1,10506,150,0,1,0,0,'','Brazier of the Herald - can be used while no living Kirtonos is near'),
(22,1,-473249,0,0,13,1,7,3,2,1,0,0,'','Brazier of the Herald - can be used while the boss state of Kirtonos is not done'),
(22,2,-473249,0,0,29,1,10506,150,0,0,0,0,'','Brazier of the Herald - cannot be used while a living Kirtonos is near');
