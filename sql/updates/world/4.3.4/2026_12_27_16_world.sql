-- Quests of the old world and of Outland whose giver never appeared: Blackrock, Mulgore, Desolace, Southern Barrens, Vashj'ir, Thousand Needles.
-- The persons, texts, spells and objects exist in the client and in the templates, but nobody was placed or nothing was scripted.
-- "ESTIMATE" marks what is not in the data and was chosen: exact places, times, numbers of attackers.

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Thousand Needles: the companions of the Grimtotem story fight only when somebody attacks them or their player
-- ---------------------------------------------------------------------------------------------------------------
-- They ran after every enemy in sight, far away from their player.
DELETE FROM smart_scripts WHERE entryorguid IN (45277,45278) AND source_type=0 AND id=1;
INSERT INTO smart_scripts (entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags,event_param1,event_param2,event_param3,event_param4,event_param5,action_type,action_param1,action_param2,action_param3,action_param4,action_param5,action_param6,target_type,target_param1,target_param2,target_param3,target_x,target_y,target_z,target_o,comment) VALUES
(45277,0,1,0,54,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Feralas Sentinel - Just summoned - defensive"),
(45278,0,1,0,54,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Freewind Brave - Just summoned - defensive");

-- ---------------------------------------------------------------------------------------------------------------
-- 2. The Lord of Blackrock (7784, Horde): Garrosh gives it since patch 4.0.3a, Thrall has left Orgrimmar
-- ---------------------------------------------------------------------------------------------------------------
DELETE FROM creature_queststarter WHERE quest=7784 AND id IN (4949,39605);
INSERT INTO creature_queststarter (id,quest) VALUES (39605,7784);
-- Overlord Runthak takes it, but he belonged to the event that hangs up the head of Nefarian (81). Nothing ever starts that event, so he was
-- never there. He stands in the Valley of Strength all the time, as Field Marshal Afrasiabi does in Stormwind.
DELETE FROM game_event_creature WHERE eventEntry=81 AND guid=310826;
-- His place on the quest map of the client. He stood where he makes his announcement.
UPDATE creature SET position_x=1568, position_y=-4405.87, position_z=16.21, orientation=3.31613 WHERE guid=310826 AND id=14392;
-- The announcement still used the ground of the old city: the head of Nefarian appeared 12 yards below the street. The new place is that of the
-- head which already belongs to the rebuilt city. The two walks are longer now, 20 seconds each (from the distance).
UPDATE smart_scripts SET target_x=1521.73, target_y=-4398.92, target_z=20.99 WHERE entryorguid=1439200 AND source_type=9 AND id=2 AND action_type=69;
UPDATE smart_scripts SET event_param1=20000, event_param2=20000, target_o=4.71711, comment="Overlord Runthak - On Script - Set Orientation 4,71711" WHERE entryorguid=1439200 AND source_type=9 AND id=3 AND action_type=66;
UPDATE smart_scripts SET target_x=1520.56, target_y=-4392.79, target_z=20.3804, target_o=4.85202 WHERE entryorguid=1439200 AND source_type=9 AND id=6 AND action_type=50;
UPDATE smart_scripts SET target_z=16.21 WHERE entryorguid=1439200 AND source_type=9 AND id=9 AND action_type=69;
UPDATE smart_scripts SET event_param1=20000, event_param2=20000 WHERE entryorguid=1439200 AND source_type=9 AND id=10 AND action_type=66;

-- ---------------------------------------------------------------------------------------------------------------
-- 3. New persons and creatures
-- ---------------------------------------------------------------------------------------------------------------
-- 744, 833, 861: the three moved to Camp Sungraze in patch 4.0.3a, the places come from the quest map of the client.
-- 833: the corners of the quest area at Red Rocks are places of Bristleback Interlopers, there was not a single one. Those in the
--      middle are an ESTIMATE.
-- 5421: Jinar'Zillen stands where the quest map of the client shows him.
-- 27442: Earthmender Duarn waits on the Stygian Bounty before Vashj'ir, the exact spot is an ESTIMATE.
-- 25002: the body lies at the road to Northwatch Hold. The raptor den was empty, the raptors in it are an ESTIMATE.
-- 25153: the survivor stands where the quest map of the client shows him.
-- 14410, 26589: Khan Shodo stands at the campfire of Shok'Thokar. Creatures cannot attack him, the cultists walk around him.
-- 5821, 5943: the two halves of the Gizelton caravan, see part 5.
DELETE FROM creature WHERE guid BETWEEN 474400 AND 474499;
INSERT INTO creature (guid,id,map,zoneId,areaId,spawnMask,phaseUseFlags,phaseMask,PhaseId,PhaseGroup,terrainSwapMap,modelid,equipment_id,position_x,position_y,position_z,orientation,spawntimesecs,wander_distance,currentwaypoint,curhealth,curmana,MovementType,npcflag,unit_flags,unit_flags2,ScriptName,VerifiedBuild) VALUES
(474400,2987,1,215,4835,1,0,1,169,0,-1,0,1,-808,-499,-32.28,0.9,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Eyahn Eagletalon
(474401,3233,1,215,4835,1,0,1,169,0,-1,0,1,-790,-495,-32.28,2.6,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Lorekeeper Raintotem
(474402,3052,1,215,4835,1,0,1,169,0,-1,0,1,-795,-504,-32.28,1.8,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Skorn Whitecloud
(474403,3232,1,215,225,1,0,1,169,0,-1,0,1,-1002,-1168,72.36,1.2,120,5,0,1,0,1,NULL,NULL,NULL,"",0), -- Bristleback Interloper
(474404,3232,1,215,225,1,0,1,169,0,-1,0,1,-959,-1120,62,2.5,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474405,3232,1,215,225,1,0,1,169,0,-1,0,1,-942,-1078,43.68,3.1,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474406,3232,1,215,225,1,0,1,169,0,-1,0,1,-942,-1058,37.84,3.6,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474407,3232,1,215,225,1,0,1,169,0,-1,0,1,-960,-1039,24.25,4,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474408,3232,1,215,225,1,0,1,169,0,-1,0,1,-986,-1031,17.33,4.6,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474409,3232,1,215,225,1,0,1,169,0,-1,0,1,-1012,-1037,15.9,0.9,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474410,3232,1,215,225,1,0,1,169,0,-1,0,1,-1039,-1049,18.91,5.2,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474411,3232,1,215,225,1,0,1,169,0,-1,0,1,-1063,-1062,21.72,5.8,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474412,3232,1,215,225,1,0,1,169,0,-1,0,1,-1089,-1090,25.49,0.3,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474413,3232,1,215,225,1,0,1,169,0,-1,0,1,-1102,-1130,40.93,1,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474414,3232,1,215,225,1,0,1,169,0,-1,0,1,-1050,-1100,32.84,2.2,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474415,3232,1,215,225,1,0,1,169,0,-1,0,1,-1000,-1110,44.41,4.4,120,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474416,11317,1,405,2408,1,0,1,169,0,-1,0,1,-1740,3224,5.06,1.2,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Jinar'Zillen
(474417,45460,0,5144,5144,1,0,1,169,0,-1,0,0,-6893,4266,5.06,2.8,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Earthmender Duarn
(474418,38878,1,4709,4709,1,0,1,169,0,-1,0,1,-1876.3,-3232.1,81.91,2.1,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Mangled Body
(474419,37083,1,4709,4709,1,0,1,169,0,-1,0,0,-1920,-3200,93.16,3.6,300,5,0,1,0,1,NULL,NULL,NULL,"",0), -- Terrortooth Runner
(474420,37083,1,4709,4709,1,0,1,169,0,-1,0,0,-1965,-3170,91.89,3.3,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474421,37083,1,4709,4709,1,0,1,169,0,-1,0,0,-1990,-3172,92.4,0.4,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474422,37083,1,4709,4709,1,0,1,169,0,-1,0,0,-2025,-3200,91.92,5.8,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474423,37083,1,4709,4709,1,0,1,169,0,-1,0,0,-2025,-3255,92.52,1.1,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474424,37084,1,4709,4709,1,0,1,169,0,-1,0,0,-1945,-3185,92.47,3.5,300,5,0,1,0,1,NULL,NULL,NULL,"",0), -- Terrortooth Scytheclaw
(474425,37084,1,4709,4709,1,0,1,169,0,-1,0,0,-2005,-3215,93.28,0.7,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474426,37084,1,4709,4709,1,0,1,169,0,-1,0,0,-2030,-3225,91.85,0.5,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474427,37084,1,4709,4709,1,0,1,169,0,-1,0,0,-2015,-3245,92.44,1.3,300,5,0,1,0,1,NULL,NULL,NULL,"",0),
(474428,36487,1,405,604,1,0,1,169,0,-1,0,1,-1736.4,942.4,91.56,2.4,300,0,0,1,0,0,NULL,512,NULL,"",0), -- Khan Shodo
(474430,11625,1,405,4804,1,0,1,169,0,-1,0,1,-672.1,1243.6,89.17,3.8,70,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Cork Gizelton
(474431,11564,1,405,4804,1,0,1,169,0,-1,0,0,-664,1246,89.17,3.8,60,0,0,1,0,0,NULL,NULL,NULL,"",0), -- his kodos
(474432,11564,1,405,4804,1,0,1,169,0,-1,0,0,-656,1254,89.93,3.8,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474433,11626,1,405,405,1,0,1,169,0,-1,0,0,-1808.3,2210.2,59.82,4.7,70,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Rigger Gizelton
(474434,11564,1,405,405,1,0,1,169,0,-1,0,0,-1810,2220,59.82,4.7,60,0,0,1,0,0,NULL,NULL,NULL,"",0), -- his kodos
(474435,11564,1,405,405,1,0,1,169,0,-1,0,0,-1810,2230,61.23,4.7,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474440,39218,1,4709,4856,1,0,1,170,0,-1,0,0,-4089,-2307,124.91,1.3,300,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Bael'dun Survivor
-- 25153: the rubble and the fires inside, the places are an ESTIMATE (floors where the garrison stands in the intact keep).
(474441,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4061,-2336.9,127.52,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0), -- Burning Debris
(474442,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4083.3,-2346,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474443,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4077.6,-2372.1,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474444,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4063.5,-2386.5,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474445,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4107,-2353.9,127.52,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474446,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4057.2,-2417.9,126.14,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474447,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4042.8,-2411.5,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474448,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4048.7,-2367.8,118.08,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474449,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4085,-2388.5,118.08,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474450,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4067.9,-2391.6,118.08,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474451,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4068.1,-2364.9,108.91,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474452,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4055.5,-2357.8,135.85,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474453,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4091.9,-2377.8,135.85,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474454,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4070.2,-2419.4,135.86,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474455,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4042.9,-2382.3,135.86,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474456,39238,1,4709,4872,1,0,1,170,0,-1,0,0,-4036,-2397.7,135.85,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474457,39207,1,4709,4872,1,0,1,170,0,-1,0,0,-4099.8,-2328.2,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0), -- the fires
(474458,39207,1,4709,4872,1,0,1,170,0,-1,0,0,-4072.5,-2337.9,128.02,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474459,39213,1,4709,4872,1,0,1,170,0,-1,0,0,-4095,-2349.4,127.52,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474460,39213,1,4709,4872,1,0,1,170,0,-1,0,0,-4068,-2374,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474461,39207,1,4709,4872,1,0,1,170,0,-1,0,0,-4070,-2416,126.13,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474462,39207,1,4709,4872,1,0,1,170,0,-1,0,0,-4070,-2395,126.36,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474463,39213,1,4709,4872,1,0,1,170,0,-1,0,0,-4082,-2390,118.08,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0),
(474464,39213,1,4709,4872,1,0,1,170,0,-1,0,0,-4060,-2413,135.85,0,60,0,0,1,0,0,NULL,NULL,NULL,"",0);

-- ---------------------------------------------------------------------------------------------------------------
-- 4. New objects
-- ---------------------------------------------------------------------------------------------------------------
-- 25002: ten of the twelve crates stand on the corners of the quest area in the client, two in the middle are an ESTIMATE.
-- 5421: one of seven traps was there. The other corners of the quest area are the places of the others, three more are an ESTIMATE.
-- 25153: the fire valves inside the burning keep, places are an ESTIMATE.
DELETE FROM gameobject WHERE guid BETWEEN 472710 AND 472739;
INSERT INTO gameobject (guid,id,map,zoneId,areaId,spawnMask,phaseUseFlags,phaseMask,PhaseId,PhaseGroup,terrainSwapMap,position_x,position_y,position_z,orientation,rotation0,rotation1,rotation2,rotation3,spawntimesecs,animprogress,state,ScriptName,VerifiedBuild) VALUES
(472710,202405,1,4709,4709,1,0,1,169,0,-1,-2032,-3267,92.04,0,0,0,0,1,120,255,1,"",0), -- Northwatch Supply Crate
(472711,202405,1,4709,4709,1,0,1,169,0,-1,-2021,-3261,92.64,0.5,0,0,0.247404,0.968912,120,255,1,"",0),
(472712,202405,1,4709,4709,1,0,1,169,0,-1,-1932,-3194,92.67,1,0,0,0.479426,0.877583,120,255,1,"",0),
(472713,202405,1,4709,4709,1,0,1,169,0,-1,-1954,-3160,92.61,1.5,0,0,0.681639,0.731689,120,255,1,"",0),
(472714,202405,1,4709,4709,1,0,1,169,0,-1,-1984,-3158,92.82,2,0,0,0.841471,0.540302,120,255,1,"",0),
(472715,202405,1,4709,4709,1,0,1,169,0,-1,-1998,-3166,93.16,2.5,0,0,0.948985,0.315322,120,255,1,"",0),
(472716,202405,1,4709,4709,1,0,1,169,0,-1,-2034,-3195,91.69,3,0,0,0.997495,0.070737,120,255,1,"",0),
(472717,202405,1,4709,4709,1,0,1,169,0,-1,-2040,-3211,91.64,0,0,0,0,1,120,255,1,"",0),
(472718,202405,1,4709,4709,1,0,1,169,0,-1,-2043,-3231,91.88,0.5,0,0,0.247404,0.968912,120,255,1,"",0),
(472719,202405,1,4709,4709,1,0,1,169,0,-1,-2042,-3259,91.82,1,0,0,0.479426,0.877583,120,255,1,"",0),
(472720,202405,1,4709,4709,1,0,1,169,0,-1,-2010,-3200,91.68,1.5,0,0,0.681639,0.731689,120,255,1,"",0),
(472721,202405,1,4709,4709,1,0,1,169,0,-1,-1970,-3180,91.87,2,0,0,0.841471,0.540302,120,255,1,"",0),
(472722,176582,1,405,598,1,0,1,169,0,-1,-1684,3321,-44.23,0,0,0,0,1,120,255,1,"",0), -- Shellfish Trap
(472723,176582,1,405,2324,1,0,1,169,0,-1,-1834,3425,-48.18,1,0,0,0.479426,0.877583,120,255,1,"",0),
(472724,176582,1,405,2324,1,0,1,169,0,-1,-2080,3426,-50.86,2,0,0,0.841471,0.540302,120,255,1,"",0),
(472725,176582,1,405,2324,1,0,1,169,0,-1,-2137,3422,-49.45,3,0,0,0.997495,0.070737,120,255,1,"",0),
(472726,176582,1,405,2324,1,0,1,169,0,-1,-2111,3341,-48.66,0.5,0,0,0.247404,0.968912,120,255,1,"",0),
(472727,176582,1,405,598,1,0,1,169,0,-1,-1975,3193,-66.42,1.5,0,0,0.681639,0.731689,120,255,1,"",0),
(472728,176582,1,405,2408,1,0,1,169,0,-1,-1760,3270,-19.56,2.5,0,0,0.948985,0.315322,120,255,1,"",0),
(472729,176582,1,405,598,1,0,1,169,0,-1,-1820,3210,-44.72,0,0,0,0,1,120,255,1,"",0),
(472730,176582,1,405,2324,1,0,1,169,0,-1,-1720,3340,-42.61,1,0,0,0.479426,0.877583,120,255,1,"",0),
(472731,202562,1,4709,4872,1,0,1,170,0,-1,-4086.1,-2322.5,126.13,0,0,0,0,1,60,255,1,"",0), -- Emergency Fire Valve
(472732,202562,1,4709,4872,1,0,1,170,0,-1,-4098,-2362,126.58,0,0,0,0,1,60,255,1,"",0),
(472733,202562,1,4709,4872,1,0,1,170,0,-1,-4048.3,-2401.3,126.13,0,0,0,0,1,60,255,1,"",0),
(472734,202562,1,4709,4872,1,0,1,170,0,-1,-4052,-2374,118.08,0,0,0,0,1,60,255,1,"",0),
(472735,202562,1,4709,4872,1,0,1,170,0,-1,-4075,-2362,108.91,0,0,0,0,1,60,255,1,"",0),
(472736,202562,1,4709,4872,1,0,1,170,0,-1,-4047.8,-2372.6,135.86,0,0,0,0,1,60,255,1,"",0);
-- Fish in a Bucket was a repeatable quest until patch 4.0.3a, since then it is done once.
UPDATE quest_template_addon SET SpecialFlags=0 WHERE ID=5421;

-- The Mangled Body: lies dead and tells what the player finds.
DELETE FROM creature_template_gossip WHERE CreatureID=38878;
INSERT INTO creature_template_gossip (CreatureID,MenuID,VerifiedBuild) VALUES (38878,11105,0);
UPDATE creature_template_addon SET auras="29266" WHERE entry=38878;

-- The Khans stand together in Shok'Thokar after the death of Agogridon, then Khan Shodo sends the player to Feralas.
UPDATE quest_template_addon SET PrevQuestID=14394 WHERE ID IN (14410,26589);
-- 14410 only leads to Feralas. Telaron Windflight gives Signs of Change (25447) to everybody, as Konu Runetotem does with the Horde (25210).
UPDATE quest_template_addon SET PrevQuestID=0 WHERE ID=25447;
-- Duarn sends the Horde to the Earthen Ring in Orgrimmar, as Toshe Chaosrender does with the Alliance (27443).
UPDATE quest_template_addon SET NextQuestID=27203,ExclusiveGroup=27722 WHERE ID=27442;

-- ---------------------------------------------------------------------------------------------------------------
-- 5. The Gizelton caravan (5821 Bodyguard for Hire, 5943 Gizelton Caravan)
-- ---------------------------------------------------------------------------------------------------------------
-- Until patch 5.0.4 the caravan went around Desolace all day and rested for ten minutes at both ends, where the brothers gave the quests.
-- Here one brother with two kodos waits at each of the two places, walks the dangerous part of the road with the player and comes
-- back to his place afterwards. The start, the places of the ambushes and the end are known, the points between them follow the ground.
-- The caravan cannot be attacked by creatures (flag of the templates), the attackers go for the player. The quest fails when the
-- player stays more than 60 yards behind. Number of attackers, the halt of 30 seconds and the minute until the return are an ESTIMATE.
-- The brothers come back ten seconds after their kodos, so that nobody can set out without them.
DELETE FROM waypoints WHERE entry IN (237250,237251);
INSERT INTO waypoints (entry,pointid,position_x,position_y,position_z,orientation,velocity,delay,smoothTransition,point_comment) VALUES
(237250,1,-696,1230,89.7,0,0,0,0,"Cork Gizelton"),
(237250,2,-728,1214,92.2,0,0,0,0,"Cork Gizelton"),
(237250,3,-760,1190,97.2,0,0,0,0,"Cork Gizelton"),
(237250,4,-792,1174,98.57,0,0,0,0,"Cork Gizelton - first ambush"),
(237250,5,-840,1182,99.7,0,0,0,0,"Cork Gizelton"),
(237250,6,-880,1174,97.9,0,0,0,0,"Cork Gizelton"),
(237250,7,-928,1182,92.44,0,0,0,0,"Cork Gizelton - second ambush"),
(237250,8,-968,1182,90.8,0,0,0,0,"Cork Gizelton"),
(237250,9,-1016,1182,90.6,0,0,0,0,"Cork Gizelton"),
(237250,10,-1056,1198,90.2,0,0,0,0,"Cork Gizelton"),
(237250,11,-1104,1190,89.74,0,0,0,0,"Cork Gizelton - third ambush"),
(237250,12,-1144,1206,92.2,0,0,0,0,"Cork Gizelton"),
(237250,13,-1184,1222,97.7,0,0,0,0,"Cork Gizelton"),
(237250,14,-1224,1206,103.2,0,0,0,0,"Cork Gizelton"),
(237250,15,-1264,1222,107.8,0,0,0,0,"Cork Gizelton"),
(237250,16,-1279,1231,108.7,0,0,0,0,"Cork Gizelton - past the Kolkar village"),
(237251,1,-1820,2175,61.8,0,0,0,0,"Rigger Gizelton"),
(237251,2,-1810,2150,62.4,0,0,0,0,"Rigger Gizelton"),
(237251,3,-1800,2110,63.6,0,0,0,0,"Rigger Gizelton"),
(237251,4,-1810,2075,63.2,0,0,0,0,"Rigger Gizelton - first ambush"),
(237251,5,-1820,2040,60.9,0,0,0,0,"Rigger Gizelton"),
(237251,6,-1800,2000,59.8,0,0,0,0,"Rigger Gizelton"),
(237251,7,-1800,1970,60.3,0,0,0,0,"Rigger Gizelton"),
(237251,8,-1790,1940,60.66,0,0,0,0,"Rigger Gizelton - second ambush"),
(237251,9,-1760,1920,59,0,0,0,0,"Rigger Gizelton"),
(237251,10,-1720,1900,60.2,0,0,0,0,"Rigger Gizelton"),
(237251,11,-1690,1870,59,0,0,0,0,"Rigger Gizelton"),
(237251,12,-1680,1850,58.93,0,0,0,0,"Rigger Gizelton - third ambush"),
(237251,13,-1650,1810,58.9,0,0,0,0,"Rigger Gizelton"),
(237251,14,-1620,1770,58.9,0,0,0,0,"Rigger Gizelton"),
(237251,15,-1600,1740,58.9,0,0,0,0,"Rigger Gizelton"),
(237251,16,-1560,1710,58.9,0,0,0,0,"Rigger Gizelton"),
(237251,17,-1520,1680,58.9,0,0,0,0,"Rigger Gizelton"),
(237251,18,-1483,1656,58.94,0,0,0,0,"Rigger Gizelton - past Mannoroc Coven");

DELETE FROM creature_text WHERE CreatureID IN (11625,11626) AND GroupID=0;
INSERT INTO creature_text (CreatureID,GroupID,ID,Text,Type,Language,Probability,Emote,Duration,Sound,SoundType,BroadcastTextId,TextRange,comment) VALUES
(11625,0,0,"I am looking for some bodyguards that would like to protect the Gizelton Caravan. We are stopped on the road east of Kormek's Hut, north of Kolkar Centaur Village.",14,0,100,0,0,0,0,7474,2,"Cork Gizelton - looks for bodyguards"),
(11626,0,0,"This is Rigger Gizelton asking for assistance escorting my caravan past Mannoroc Coven. I'm on the road east of Shadowprey village.",14,0,100,0,0,0,0,7475,2,"Rigger Gizelton - looks for bodyguards");

UPDATE creature_template SET AIName="SmartAI" WHERE entry IN (11625,11626,11564);
DELETE FROM smart_scripts WHERE source_type=0 AND entryorguid IN (11625,11626,11564);
DELETE FROM smart_scripts WHERE source_type=0 AND ((entryorguid IN (12976,12977,4677) AND id=4) OR (entryorguid=4684 AND id=3) OR (entryorguid=35591 AND id=1));
INSERT INTO smart_scripts (entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags,event_param1,event_param2,event_param3,event_param4,event_param5,action_type,action_param1,action_param2,action_param3,action_param4,action_param5,action_param6,target_type,target_param1,target_param2,target_param3,target_x,target_y,target_z,target_o,comment) VALUES
-- Phase 1: waits for a bodyguard and calls every ten minutes. Phase 2: on the way.
(11625,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - AI init - waits"),
(11625,0,1,25,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Respawn - waits"),
(11625,0,25,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Respawn - no longer active"),
(11625,0,2,0,1,1,100,0,15000,30000,600000,600000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Waiting - calls for bodyguards"),
(11625,0,3,4,19,0,100,0,5821,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - gives no quest on the way"),
(11625,0,4,5,61,0,100,0,5821,0,0,0,0,53,0,237250,0,5821,0,0,7,0,0,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - leads the caravan"),
(11625,0,5,6,61,0,100,0,5821,0,0,0,0,45,1,1,0,0,0,0,10,474431,11564,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - first kodo follows"),
(11625,0,6,23,61,0,100,0,5821,0,0,0,0,45,1,2,0,0,0,0,10,474432,11564,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - second kodo follows"),
(11625,0,23,26,61,0,100,0,5821,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - on the way"),
(11625,0,26,0,61,0,100,0,5821,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Quest 5821 accepted - stays active, so that he notices when he is left alone"),
(11625,0,7,8,40,0,100,0,4,237250,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - First ambush - halts"),
(11625,0,8,9,61,0,100,0,4,237250,0,0,0,12,12977,4,60000,0,0,0,8,0,0,0,-776,1158,95.32,2.5,"Cork Gizelton - First ambush - Kolkar Ambusher"),
(11625,0,9,10,61,0,100,0,4,237250,0,0,0,12,12977,4,60000,0,0,0,8,0,0,0,-808,1158,98.4,1.2,"Cork Gizelton - First ambush - Kolkar Ambusher"),
(11625,0,10,0,61,0,100,0,4,237250,0,0,0,12,12976,4,60000,0,0,0,8,0,0,0,-792,1198,101.1,4.7,"Cork Gizelton - First ambush - Kolkar Waylayer"),
(11625,0,11,12,40,0,100,0,7,237250,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Second ambush - halts"),
(11625,0,12,13,61,0,100,0,7,237250,0,0,0,12,12977,4,60000,0,0,0,8,0,0,0,-944,1166,92.79,0.8,"Cork Gizelton - Second ambush - Kolkar Ambusher"),
(11625,0,13,14,61,0,100,0,7,237250,0,0,0,12,12976,4,60000,0,0,0,8,0,0,0,-944,1198,93.07,5.5,"Cork Gizelton - Second ambush - Kolkar Waylayer"),
(11625,0,14,0,61,0,100,0,7,237250,0,0,0,12,12976,4,60000,0,0,0,8,0,0,0,-952,1182,90.56,0,"Cork Gizelton - Second ambush - Kolkar Waylayer"),
(11625,0,15,16,40,0,100,0,11,237250,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Third ambush - halts"),
(11625,0,16,17,61,0,100,0,11,237250,0,0,0,12,12977,4,60000,0,0,0,8,0,0,0,-1120,1174,92.53,0.8,"Cork Gizelton - Third ambush - Kolkar Ambusher"),
(11625,0,17,18,61,0,100,0,11,237250,0,0,0,12,12977,4,60000,0,0,0,8,0,0,0,-1120,1206,90.31,5.5,"Cork Gizelton - Third ambush - Kolkar Ambusher"),
(11625,0,18,0,61,0,100,0,11,237250,0,0,0,12,12976,4,60000,0,0,0,8,0,0,0,-1128,1190,89.84,0,"Cork Gizelton - Third ambush - Kolkar Waylayer"),
(11625,0,19,20,58,0,100,0,0,237250,0,0,0,45,1,9,0,0,0,0,10,474431,11564,0,0,0,0,0,"Cork Gizelton - Road ends - first kodo goes home"),
(11625,0,20,24,61,0,100,0,0,237250,0,0,0,45,1,9,0,0,0,0,10,474432,11564,0,0,0,0,0,"Cork Gizelton - Road ends - second kodo goes home"),
(11625,0,24,0,61,0,100,0,0,237250,0,0,0,41,8000,70,0,0,0,0,1,0,0,0,0,0,0,0,"Cork Gizelton - Road ends - goes home"),
(11625,0,21,22,6,0,100,0,0,0,0,0,0,45,1,8,0,0,0,0,10,474431,11564,0,0,0,0,0,"Cork Gizelton - Left alone or dead - first kodo goes home"),
(11625,0,22,0,61,0,100,0,0,0,0,0,0,45,1,8,0,0,0,0,10,474432,11564,0,0,0,0,0,"Cork Gizelton - Left alone or dead - second kodo goes home"),
(11626,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - AI init - waits"),
(11626,0,1,25,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Respawn - waits"),
(11626,0,25,0,61,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Respawn - no longer active"),
(11626,0,2,0,1,1,100,0,15000,30000,600000,600000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Waiting - calls for bodyguards"),
(11626,0,3,4,19,0,100,0,5943,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - gives no quest on the way"),
(11626,0,4,5,61,0,100,0,5943,0,0,0,0,53,0,237251,0,5943,0,0,7,0,0,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - leads the caravan"),
(11626,0,5,6,61,0,100,0,5943,0,0,0,0,45,1,1,0,0,0,0,10,474434,11564,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - first kodo follows"),
(11626,0,6,23,61,0,100,0,5943,0,0,0,0,45,1,2,0,0,0,0,10,474435,11564,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - second kodo follows"),
(11626,0,23,26,61,0,100,0,5943,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - on the way"),
(11626,0,26,0,61,0,100,0,5943,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Quest 5943 accepted - stays active, so that he notices when he is left alone"),
(11626,0,7,8,40,0,100,0,4,237251,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - First ambush - halts"),
(11626,0,8,9,61,0,100,0,4,237251,0,0,0,12,4684,4,60000,0,0,0,8,0,0,0,-1830,2060,62.23,0.6,"Rigger Gizelton - First ambush - Nether Sorceress"),
(11626,0,9,10,61,0,100,0,4,237251,0,0,0,12,35591,4,60000,0,0,0,8,0,0,0,-1820,2040,60.9,1.3,"Rigger Gizelton - First ambush - Lesser Infernal"),
(11626,0,10,0,61,0,100,0,4,237251,0,0,0,12,35591,4,60000,0,0,0,8,0,0,0,-1810,2050,64.07,1.6,"Rigger Gizelton - First ambush - Lesser Infernal"),
(11626,0,11,12,40,0,100,0,8,237251,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Second ambush - halts"),
(11626,0,12,13,61,0,100,0,8,237251,0,0,0,12,4677,4,60000,0,0,0,8,0,0,0,-1770,1930,59.12,2.7,"Rigger Gizelton - Second ambush - Doomwarder"),
(11626,0,13,14,61,0,100,0,8,237251,0,0,0,12,4684,4,60000,0,0,0,8,0,0,0,-1800,1920,60.73,1.1,"Rigger Gizelton - Second ambush - Nether Sorceress"),
(11626,0,14,0,61,0,100,0,8,237251,0,0,0,12,35591,4,60000,0,0,0,8,0,0,0,-1780,1910,60.41,1.9,"Rigger Gizelton - Second ambush - Lesser Infernal"),
(11626,0,15,16,40,0,100,0,12,237251,0,0,0,54,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Third ambush - halts"),
(11626,0,16,17,61,0,100,0,12,237251,0,0,0,12,4677,4,60000,0,0,0,8,0,0,0,-1660,1830,58.9,2.4,"Rigger Gizelton - Third ambush - Doomwarder"),
(11626,0,17,18,61,0,100,0,12,237251,0,0,0,12,35591,4,60000,0,0,0,8,0,0,0,-1680,1830,59.07,1.6,"Rigger Gizelton - Third ambush - Lesser Infernal"),
(11626,0,18,0,61,0,100,0,12,237251,0,0,0,12,4684,4,60000,0,0,0,8,0,0,0,-1670,1820,59.18,1.9,"Rigger Gizelton - Third ambush - Nether Sorceress"),
(11626,0,19,20,58,0,100,0,0,237251,0,0,0,45,1,9,0,0,0,0,10,474434,11564,0,0,0,0,0,"Rigger Gizelton - Road ends - first kodo goes home"),
(11626,0,20,24,61,0,100,0,0,237251,0,0,0,45,1,9,0,0,0,0,10,474435,11564,0,0,0,0,0,"Rigger Gizelton - Road ends - second kodo goes home"),
(11626,0,24,0,61,0,100,0,0,237251,0,0,0,41,8000,70,0,0,0,0,1,0,0,0,0,0,0,0,"Rigger Gizelton - Road ends - goes home"),
(11626,0,21,22,6,0,100,0,0,0,0,0,0,45,1,8,0,0,0,0,10,474434,11564,0,0,0,0,0,"Rigger Gizelton - Left alone or dead - first kodo goes home"),
(11626,0,22,0,61,0,100,0,0,0,0,0,0,45,1,8,0,0,0,0,10,474435,11564,0,0,0,0,0,"Rigger Gizelton - Left alone or dead - second kodo goes home"),
-- The kodos. Without a call they only stand, as those at Scrabblescrew's Camp do.
(11564,0,0,3,38,0,100,0,1,1,0,0,0,29,6,180,0,0,0,0,7,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 1 - follows as first"),
(11564,0,3,0,61,0,100,0,1,1,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 1 - stays active on the way"),
(11564,0,1,4,38,0,100,0,1,2,0,0,0,29,14,180,0,0,0,0,7,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 2 - follows as second"),
(11564,0,4,0,61,0,100,0,1,2,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 2 - stays active on the way"),
(11564,0,5,0,11,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Respawn - no longer active"),
(11564,0,2,0,38,0,100,0,1,9,0,0,0,41,8000,60,0,0,0,0,1,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 9 - goes home"),
(11564,0,6,0,38,0,100,0,1,8,0,0,0,41,0,60,0,0,0,0,1,0,0,0,0,0,0,0,"Gizelton Caravan Kodo - Data 1 8 - goes home at once, together with the brother"),
-- The attackers go for the nearest player. The Lesser Infernal is 35591, as in Mannoroc Coven; 4676 only has an invisible model since Cataclysm.
(12976,0,4,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,"Kolkar Waylayer - Just summoned - attacks"),
(12977,0,4,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,"Kolkar Ambusher - Just summoned - attacks"),
(35591,0,1,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,"Lesser Infernal - Just summoned - attacks"),
(4677,0,4,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,"Doomwarder - Just summoned - attacks"),
(4684,0,3,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,"Nether Sorceress - Just summoned - attacks");

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Bael'dun Rescue (25153): the burning keep
-- ---------------------------------------------------------------------------------------------------------------
-- The client has an aura for it: phase 170 in the keep and before it (73592). The Alliance sees the burning keep once Marley's Final
-- Flight (25120) is complete. The living garrison stays in the default phase for the Horde, which blows the keep up in its own story.
DELETE FROM spell_area WHERE spell=73592;
INSERT INTO spell_area (spell,area,quest_start,quest_end,aura_spell,racemask,gender,flags,quest_start_status,quest_end_status) VALUES
(73592,4856,25120,0,0,2098253,2,3,66,0),
(73592,4872,25120,0,0,2098253,2,3,66,0);
-- Marley Twinbraid, the Wounded Officer, Weezil Slipshadow and the kegs of Ol' Barkerstout stand in both phases (group 371 is 169 and 170),
-- so their quests (25151, 25163, 25174, 25175) go on as before.
UPDATE creature SET PhaseId=0,PhaseGroup=371 WHERE guid IN (470313,470314,470315) AND id IN (39220,38152,39188);
UPDATE gameobject SET PhaseId=0,PhaseGroup=371 WHERE guid IN (471949,471950) AND id=202567;

-- The rubble burns, a click digs it up (73679), then a survivor thanks and runs. Return of the rubble after a minute: ESTIMATE.
DELETE FROM npc_spellclick_spells WHERE npc_entry=39238;
INSERT INTO npc_spellclick_spells (npc_entry,spell_id,cast_flags,user_type) VALUES (39238,73679,1,0);
UPDATE creature_template SET npcflag=npcflag|16777216,AIName="SmartAI" WHERE entry=39238;
UPDATE creature_template SET AIName="SmartAI" WHERE entry=39219;
UPDATE creature_template_addon SET auras="73677" WHERE entry=39238;
-- The fires hurt everybody within 7 yards (73671 calls 73670), 52855 only makes them visible (ESTIMATE, taken from other fires).
UPDATE creature_template_addon SET auras="73671 52855" WHERE entry IN (39207,39213);
-- Nobody can attack the fires and the rubble (768), the fires cannot be selected either (33554432): the original flags of the templates.
UPDATE creature_template SET unit_flags=33555200 WHERE entry IN (39207,39213);
UPDATE creature_template SET unit_flags=768 WHERE entry=39238;
DELETE FROM conditions WHERE (SourceTypeOrReferenceId=18 AND SourceGroup=39238) OR (SourceTypeOrReferenceId=13 AND SourceEntry=73670);
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment) VALUES
(18,39238,73679,0,0,9,0,25153,0,0,0,0,0,"","Burning Debris - can be dug up while Bael'dun Rescue is taken"),
(13,1,73670,0,0,31,0,4,0,0,0,0,0,"","Bael'dun Hellfire - burns players only");
DELETE FROM creature_text WHERE CreatureID=39219 AND GroupID=0;
INSERT INTO creature_text (CreatureID,GroupID,ID,Text,Type,Language,Probability,Emote,Duration,Sound,SoundType,BroadcastTextId,TextRange,comment) VALUES
(39219,0,0,"This whole keep is going to collapse!",12,0,100,0,0,0,0,39274,0,"Bael'dun Survivor - rescued"),
(39219,0,1,"Thank you, thank you!",12,0,100,0,0,0,0,39275,0,"Bael'dun Survivor - rescued"),
(39219,0,2,"How could this have happened?",12,0,100,0,0,0,0,39276,0,"Bael'dun Survivor - rescued"),
(39219,0,3,"There are still others - search the barracks!",12,0,100,0,0,0,0,39277,0,"Bael'dun Survivor - rescued"),
(39219,0,4,"How could they have done this?",12,0,100,0,0,0,0,39278,0,"Bael'dun Survivor - rescued"),
(39219,0,5,"The roof over the mess hall collapsed. So many - dead!",12,0,100,0,0,0,0,39279,0,"Bael'dun Survivor - rescued"),
(39219,0,6,"This place is up crap creek an' I ain't got no shovel.",12,0,100,0,0,0,0,39280,0,"Bael'dun Survivor - rescued"),
(39219,0,7,"I thought I was done for! Thank you!",12,0,100,0,0,0,0,39281,0,"Bael'dun Survivor - rescued");
UPDATE gameobject_template SET AIName="SmartGameObjectAI" WHERE entry=202562;
DELETE FROM smart_scripts WHERE (entryorguid IN (39238,39219) AND source_type=0) OR (entryorguid=202562 AND source_type=1);
INSERT INTO smart_scripts (entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags,event_param1,event_param2,event_param3,event_param4,event_param5,action_type,action_param1,action_param2,action_param3,action_param4,action_param5,action_param6,target_type,target_param1,target_param2,target_param3,target_x,target_y,target_z,target_o,comment) VALUES
(39238,0,0,1,8,0,100,0,73679,0,0,0,0,33,39219,0,0,0,0,0,7,0,0,0,0,0,0,0,"Burning Debris - Dug up - credit"),
(39238,0,1,2,61,0,100,0,73679,0,0,0,0,12,39219,3,8000,0,0,0,1,0,0,0,0,0,0,0,"Burning Debris - Dug up - a survivor climbs out"),
(39238,0,2,0,61,0,100,0,73679,0,0,0,0,41,500,60,0,0,0,0,1,0,0,0,0,0,0,0,"Burning Debris - Dug up - is gone for a minute"),
(39219,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bael'dun Survivor - Just summoned - thanks"),
(39219,0,1,0,60,0,100,1,3000,3000,0,0,0,122,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bael'dun Survivor - After 3 seconds - runs away"),
-- An open valve lays the Emergency Fire Ward on the player (73668: 30 seconds, only inside the keep).
(202562,1,0,0,64,0,100,0,1,0,0,0,0,134,73668,2,0,0,0,0,7,0,0,0,0,0,0,0,"Emergency Fire Valve - Opened - Emergency Fire Ward on the player");
