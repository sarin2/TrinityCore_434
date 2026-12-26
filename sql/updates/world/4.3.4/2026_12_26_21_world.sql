-- Quest stories behind the zone quest achievements of these zones:
-- 4870 Mount Hyjal, 4925 Ashenvale, 4938 Thousand Needles, 4900 Badlands, 4936 Stonetalon Mountains, 4930 Desolace.
-- 4871 Deepholm. Checked without need of a repair: 4869/4982 Vashj'ir, 1190 Zangarmarsh.
-- Applied after the earlier repairs (2026_12_26_15_world.sql).

-- ---------------------------------------------------------------------------
-- 4870 Mount Hyjal (Alliance and Horde)
-- ---------------------------------------------------------------------------
-- 25272/25273 Lycanthoth the Corruptor, 25279/25280 The Shrine Reclaimed: Lycanthoth had the script row of Captain Saynna Stormrunner (40139 still has it),
-- nobody called the Spirit of Lo'Gosh / Goldrinn, so the quest had no ender. Original spells: 74077 (Horde) and 74078 (Alliance), personal summon for 5 minutes.
-- Everybody who has a part in the kill casts them, a condition lets only the one of the own quest pass. Places: quest_poi of 25272 and 25273.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=39446;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39446,0,0,1,6,0,100,0,0,0,0,0,0,86,74077,2,27,0,0,0,1,0,0,0,0,0,0,0,'Lycanthoth - On death - loot recipients cast ''Summon Spirit of Lo''Gosh'''),
(39446,0,1,0,61,0,100,0,0,0,0,0,0,86,74078,2,27,0,0,0,1,0,0,0,0,0,0,0,'Lycanthoth - On death - loot recipients cast ''Summon Spirit of Goldrinn''');
DELETE FROM `spell_target_position` WHERE `ID` IN (74077,74078,74351);
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`Orientation`,`VerifiedBuild`) VALUES
(74077,0,1,5136,-2309,1279.14,3.9,0), -- Summon Spirit of Lo'Gosh
(74078,0,1,5136,-2305,1279.11,3.9,0), -- Summon Spirit of Goldrinn
(74351,0,1,5046.6,-2090,1274.88,0.9,0); -- Kristoff Following, beside his chains
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry` IN (74077,74078);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,74077,0,0,47,0,25272,10,0,0,0,0,'','Summon Spirit of Lo''Gosh - quest 25272 is taken or complete'),
(17,0,74078,0,0,47,0,25273,10,0,0,0,0,'','Summon Spirit of Goldrinn - quest 25273 is taken or complete');

-- 25328 Gar'gol's Gotta Go, 25332 Get Me Outta Here!: Kristoff hangs as passenger on his chains (39789, vehicle_template_accessory) and is invisible,
-- nobody could see him: the detection "Chained Kristoff" 74360 was given to nobody. A second, equally invisible Kristoff (470030) is not needed.
-- On accept the original spell 74368 makes the player summon his own Kristoff (39797) and removes the detection of the chained one; to try again the quest is abandoned.
-- A part of the cave counts as area 4999 on the server, 74360 works only in 4988, so 49416 does the same there (he is the only one with this invisibility type there).
DELETE FROM `creature_addon` WHERE `guid`=470030;
DELETE FROM `creature` WHERE `guid`=470030 AND `id`=39640;
DELETE FROM `spell_area` WHERE (`spell`=74360 AND `area`=4988) OR (`spell`=49416 AND `area`=4999 AND `quest_end`=25332);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(74360,4988,0,25332,0,0,2,3,64,1),
(49416,4999,0,25332,0,0,2,3,64,1);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39640,39797);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (39640,39797);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39640,0,0,0,19,0,100,0,25332,0,0,0,0,11,74368,2,0,0,0,0,7,0,0,0,0,0,0,0,'Kristoff Manheim - On quest 25332 accepted - cast ''Force Player Summon Kristoff'''),
(39797,0,0,0,54,0,100,0,0,0,0,0,0,29,2,180,39808,0,0,0,7,0,0,0,0,0,0,0,'Kristoff Manheim - Just summoned - follow the player to the way out (39808)'),
(39797,0,1,0,65,0,100,0,0,0,0,0,0,33,39808,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kristoff Manheim - Follow completed - quest credit (the credit of the follow action itself would count for 39797, not for 39808)');
UPDATE `quest_template_addon` SET `PrevQuestID`=25328 WHERE `ID`=25332;

-- Training of the Twilight recruits: nearly all of it stands in phase 170, which is over as soon as 25531 Twilight Riot is handed in. The way there (25601 Head of the Class) was open
-- from the first minute, so a player could lose 25276, 25291 and all quests of the camp for ever. Order as in the original (warcraft.wiki.gg, Head of the Class):
-- 25276 > one of 25223, 25224, 25330 > 25291 > lessons of Mylva, Devoran and Ortell > one of 25310, 25311 > 25314 > 25601.
UPDATE `quest_template_addon` SET `PrevQuestID`=25276 WHERE `ID` IN (25223,25224,25330,25291);
UPDATE `quest_template_addon` SET `PrevQuestID`=25291 WHERE `ID` IN (25294,25296);
UPDATE `quest_template_addon` SET `PrevQuestID`=25494 WHERE `ID`=25496;
UPDATE `quest_template_addon` SET `PrevQuestID`=25499 WHERE `ID`=25299;
UPDATE `quest_template_addon` SET `PrevQuestID`=25299 WHERE `ID`=25309;
UPDATE `quest_template_addon` SET `PrevQuestID`=25309 WHERE `ID` IN (25310,25311);
UPDATE `quest_template_addon` SET `PrevQuestID`=25308 WHERE `ID`=25314;
UPDATE `quest_template_addon` SET `PrevQuestID`=25314 WHERE `ID`=25601;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (25291,25310,25311,25314);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25291,0,0,8,0,25223,0,0,0,0,0,'','Twilight Training - Trial By Fire rewarded OR'),
(19,0,25291,0,1,8,0,25224,0,0,0,0,0,'','Twilight Training - In Bloom rewarded OR'),
(19,0,25291,0,2,8,0,25330,0,0,0,0,0,'','Twilight Training - Waste of Flesh rewarded'),
(19,0,25310,0,0,8,0,25496,0,0,0,0,0,'','The Greater of Two Evils - Grudge Match rewarded AND'),
(19,0,25310,0,0,8,0,25308,0,0,0,0,0,'','The Greater of Two Evils - Seeds of Discord rewarded'),
(19,0,25311,0,0,8,0,25496,0,0,0,0,0,'','Twilight Territory - Grudge Match rewarded AND'),
(19,0,25311,0,0,8,0,25308,0,0,0,0,0,'','Twilight Territory - Seeds of Discord rewarded'),
(19,0,25314,0,0,8,0,25310,0,0,0,0,0,'','Speech Writing for Dummies - The Greater of Two Evils rewarded OR'),
(19,0,25314,0,1,8,0,25311,0,0,0,0,0,'','Speech Writing for Dummies - Twilight Territory rewarded');

-- 29326 The Nordrassil Summit (needed by 29437 The Fallen Guardian): Aggra had no spawn. Place: quest_poi. The ceremony itself is not shown, Thrall gives the credit by talking.
DELETE FROM `creature` WHERE `guid`=471600;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471600,54312,1,616,5038,1,169,5343,-3486,1569.77,3.57,120,0,0); -- Aggra

-- 29437 The Fallen Guardian: Alysra (54314) had no spawn. Place: quest_poi. She is shown only while the quest runs (general quest invisibility 49414, seen with 49416),
-- so she is not beside the Alysra of the earlier story. Her own gossip option starts the fight. The cover from her deep breath is left out, the breath is a common one (estimate).
DELETE FROM `creature_addon` WHERE `guid`=471601;
DELETE FROM `creature` WHERE `guid`=471601;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471601,54314,1,616,5625,1,169,5644,-3013,1560.71,2.9,120,0,0); -- Alysra
INSERT INTO `creature_addon` (`guid`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(471601,1,4,'49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5625 AND `quest_start`=29437;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49416,5625,29437,0,0,0,2,3,10,11);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=54314;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=12990 AND `OptionID`=0; -- type 0 is never shown
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=54314;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(54314,0,0,1,62,0,100,0,12990,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alysra - On gossip option selected - close gossip'),
(54314,0,1,2,61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alysra - On gossip option selected - no gossip any more'),
(54314,0,2,3,61,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alysra - On gossip option selected - hostile'),
(54314,0,3,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Alysra - On gossip option selected - attack the player'),
(54314,0,4,0,0,0,100,0,6000,8000,12000,16000,0,11,81068,0,0,0,0,0,2,0,0,0,0,0,0,0,'Alysra - In combat - cast ''Acid Breath'''),
(54314,0,5,6,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alysra - On reset - friendly again'),
(54314,0,6,0,61,0,100,0,0,0,0,0,0,82,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Alysra - On reset - gossip again');

-- 25272, 25273: the reward spell 87332 puts the player on the spirit (39622: vehicle 1227 without a way out). There is no ride back to the shrine, so he would sit there until the
-- spirit is gone. The Spirit of Goldrinn has no vehicle, there only the endless aura 87338 stayed on the player. Both sides walk back.
UPDATE `creature_template` SET `VehicleId`=0 WHERE `entry`=39622;
UPDATE `quest_template` SET `RewardSpell`=0 WHERE `ID` IN (25272,25273) AND `RewardSpell`=87332;

-- ---------------------------------------------------------------------------
-- 4925 Ashenvale (Alliance); for the Horde (4976) nothing changes, it still sees 34608
-- ---------------------------------------------------------------------------
-- 13985 Clear the Shrine: Bolyun freed of his chains (34599) had no spawn. He takes the place of the chained Bolyun (3698) as soon as 13982 In a Bind is rewarded.
-- Original auras "Bolyun's Camp: invisibility 01/02" (65709 on 3698, 65710 on 34599) and "see invisibility 01/02" (65714, 65715) instead of the general detection 80695.
DELETE FROM `spell_area` WHERE `area`=4716 AND `spell` IN (80695,65714,65715);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(65714,4716,0,13982,0,0,2,3,64,11), -- the chained one until 13982 is rewarded
(65715,4716,13982,0,0,0,2,3,64,11); -- the free one after that
-- The two others of the camp are chained with the same aura 65709: Alenndaar Lapidaar (8308, hunter trainer) and Harlown Darkweave (6731). Their free versions (34600, 34601) had no
-- spawn either, without them both would be gone for the player for ever.
DELETE FROM `creature_addon` WHERE `guid` IN (471626,471627);
DELETE FROM `creature` WHERE `guid` IN (471626,471627);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471626,34600,1,331,4716,1,169,2373.12,661.411,153.254,4.90438,120,0,0), -- Alenndaar Lapidaar, place of 8308
(471627,34601,1,331,4716,1,169,2365,648.994,152.894,0.174533,120,0,0); -- Harlown Darkweave, place of 6731
INSERT INTO `creature_addon` (`guid`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(471626,1,0,'65710'),
(471627,1,0,'65710');
DELETE FROM `creature_trainer` WHERE `CreatureID`=34600;
INSERT INTO `creature_trainer` (`CreatureID`,`TrainerID`,`MenuID`,`OptionID`) VALUES
(34600,40,4092,0); -- as 8308
-- 13924 All's Well: the same for Avrus Illwhisper (34335, 65316) and Avrus the Redeemed (34358, 65317), who had no spawn; original detections 65315 and 65314.
DELETE FROM `spell_area` WHERE `area`=4705 AND `spell` IN (80695,65314,65315);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(65315,4705,0,13922,0,0,2,3,64,11), -- the satyr until 13922 is rewarded
(65314,4705,13922,0,0,0,2,3,64,11); -- the redeemed one after that
-- 13985, 13987 The Last Stand: Big Baobob with the quests (34604) had no spawn, there was only the one who thanks for the rescue (34608).
-- 34604 has the original aura "The Last Stand: invisibility 01" (65733) and is seen with 65732 until 13987 is rewarded; then the Alliance sees 34608. The Horde sees 34608 as before.
DELETE FROM `spell_area` WHERE `area`=416 AND `spell` IN (65732,65715);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(65732,416,0,13987,0,2098253,2,3,64,11),
(65715,416,13987,0,0,2098253,2,3,64,11),
(65715,416,0,0,0,946,2,3,64,11);
DELETE FROM `creature_addon` WHERE `guid` IN (269554,471602,471603,471604);
DELETE FROM `creature` WHERE `guid` BETWEEN 471602 AND 471604;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471602,34599,1,331,4716,1,169,2365.24,663.365,153.307,5.53269,120,0,0), -- Bolyun, place of 3698
(471603,34358,1,331,4705,1,169,2368.18,-1705.85,152.961,6.21337,120,0,0), -- Avrus the Redeemed, place of 34335
(471604,34604,1,331,416,1,169,2640.52,418.394,74.3014,5.63741,120,0,0); -- Big Baobob, place of 34608
INSERT INTO `creature_addon` (`guid`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(269554,1,3,'65710'),
(471602,1,0,'65710'),
(471603,1,0,'65317'),
(471604,1,3,'65733');
-- 13976 Three Friends of the Forest only leads to Bolyun; who has done 13982 before handing it in can still do so.
DELETE FROM `creature_questender` WHERE `id`=34599 AND `quest`=13976;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (34599,13976);
UPDATE `quest_template_addon` SET `PrevQuestID`=13982 WHERE `ID`=13985; -- "you have defeated one of their most powerful"
UPDATE `quest_template_addon` SET `PrevQuestID`=13922 WHERE `ID`=13924; -- the moonstones of 13922
-- 13987 The Last Stand: nobody had to be slain, the Demonic Invaders (34609) had no spawn. They stand on the quest_poi around the shrine, in phase 170, which the player has only
-- while the quest runs. The original waves which attack Big Baobob are not shown; number and respawn time (20 s) are estimates.
DELETE FROM `phase_area` WHERE `AreaId`=416 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(416,169,'Shrine of Aessina - default phase'),
(416,170,'Shrine of Aessina - Demonic Invaders while quest 13987 is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=416;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,416,0,0,47,0,13987,10,0,0,0,0,'','Shrine of Aessina - phase 170: quest 13987 is taken');
DELETE FROM `creature` WHERE `guid` BETWEEN 471605 AND 471621;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471605,34609,1,331,416,1,170,2667,370,66.53,2.07,20,8,1),
(471606,34609,1,331,416,1,170,2680,378,67.95,2.34,20,8,1),
(471607,34609,1,331,416,1,170,2690,395,66.32,2.70,20,8,1),
(471608,34609,1,331,416,1,170,2688,427,65.73,3.32,20,8,1),
(471609,34609,1,331,416,1,170,2654,469,65.27,4.45,20,8,1),
(471610,34609,1,331,416,1,170,2628,471,66.4,4.95,20,8,1),
(471611,34609,1,331,416,1,170,2607,471,65.78,5.28,20,8,1),
(471612,34609,1,331,416,1,170,2592,455,66.04,5.64,20,8,1),
(471613,34609,1,331,416,1,170,2588,436,66.49,5.96,20,8,1),
(471614,34609,1,331,416,1,170,2590,418,67.44,0.01,20,8,1),
(471615,34609,1,331,416,1,170,2606,394,67.96,0.62,20,8,1),
(471616,34609,1,331,416,1,170,2637,369,67.35,1.50,20,8,1),
(471617,34609,1,331,416,1,170,2660,440,70.88,3.98,20,8,1),
(471618,34609,1,331,416,1,170,2610,430,72.93,5.92,20,8,1),
(471619,34609,1,331,416,1,170,2620,450,73.18,5.29,20,8,1),
(471620,34609,1,331,416,1,170,2650,385,72.8,1.85,20,8,1),
(471621,34609,1,331,416,1,170,2670,410,71.9,2.86,20,8,1);
-- 13928 Recover the Fallen: the corpses (34426, with the sparkle 82781) could not be picked up, the item had no source. A click gives the corpse.
-- (Originally they appear by 82824 where a Warsong grunt has slain a Laughing Sister; the lying corpses are a stand-in of the data.)
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI' WHERE `entry`=34426;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=34426;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(34426,82781,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=34426;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,34426,82781,0,0,47,0,13928,8,0,0,0,0,'','Laughing Sister - click only while quest 13928 is in progress');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34426;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34426,0,0,1,73,0,100,0,0,0,0,0,0,56,46543,1,0,0,0,0,7,0,0,0,0,0,0,0,'Laughing Sister - On click - add item ''Laughing Sister''s Corpse'''),
(34426,0,1,0,61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Laughing Sister - On click - despawn');
-- 13935 Defend the Tree!: the credit 32856 "Warsong Invader" was given by nobody; the Horde soldiers at Raynewood are the Warsong Vanguards. The Shade of Shadumbra, whose power
-- the player may use, is not built, the soldiers are slain by the player himself.
UPDATE `creature_template` SET `KillCredit1`=32856 WHERE `entry`=34366;
-- 13849 Astranaar's Burning!, 13853 Return Fire: fires, wind riders and hellions are invisible (64573), the original detection "Astranaar's Burning!: see invisibility 01" (64572)
-- was given to nobody. The Alliance sees the attack until 13853 is rewarded (its reward spell 64578 ended it).
DELETE FROM `spell_area` WHERE `spell`=64572 AND `area` IN (415,4691);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(64572,415,0,13853,0,2098253,2,3,64,11),
(64572,4691,0,13853,0,2098253,2,3,64,11);
-- 13849: the water of the bucket (64558) had no effect on the fires.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34123,34160);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid` IN (34123,34160) OR (`entryorguid`=34132 AND `id` BETWEEN 1 AND 4));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34123,0,0,1,8,0,100,0,64558,0,0,0,0,33,34123,0,0,0,0,0,7,0,0,0,0,0,0,0,'Astranaar''s Burning! Fire Bunny - On spellhit ''Throw Bucket of Water'' - quest credit'),
(34123,0,1,0,61,0,100,0,0,0,0,0,0,41,200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Astranaar''s Burning! Fire Bunny - On spellhit ''Throw Bucket of Water'' - the fire is out'),
(34160,0,0,0,6,0,100,0,0,0,0,0,0,51,0,0,0,0,0,0,19,34163,8,0,0,0,0,0,'Watch Wind Rider - On death - the rider dies with it'),
(34132,0,1,2,73,0,100,0,0,0,0,0,0,11,65556,2,0,0,0,0,19,34160,150,0,0,0,0,0,'Astranaar Thrower - On click - shoot at the nearest Watch Wind Rider'),
(34132,0,2,3,61,0,100,0,0,0,0,0,0,51,0,0,0,0,0,0,19,34160,150,0,0,0,0,0,'Astranaar Thrower - On click - the Watch Wind Rider falls'),
(34132,0,3,0,61,0,100,0,0,0,0,0,0,33,34176,0,0,0,0,0,7,0,0,0,0,0,0,0,'Astranaar Thrower - On click - quest credit ''Return Fire''');
-- 13853: the credit 34176 was given by nobody. Stand-in for the ride on an Astranaar Thrower, whose spells are not known: a click on a thrower shoots down the nearest wind rider
-- within 150 yards. Who can reach the riders with his own weapons gets the credit for the kill as well.
UPDATE `creature_template` SET `KillCredit1`=34176 WHERE `entry`=34160;
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=34132;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=34132;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(34132,64578,0,0); -- a spell without effect of its own
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=34132;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,34132,64578,0,0,47,0,13853,8,0,0,0,0,'','Astranaar Thrower - click only while quest 13853 is in progress AND'),
(18,34132,64578,0,0,29,1,34160,150,0,0,0,0,'','Astranaar Thrower - click only when a Watch Wind Rider is within 150 yards');

-- ---------------------------------------------------------------------------
-- 4938 Thousand Needles (Alliance and Horde)
-- ---------------------------------------------------------------------------
-- 25589 A Little Payback: Rugfizzle had no spawn. Place: quest_poi on the deck of the speedbarge, beside his colleague Griznak.
-- (The other listed quests need nothing: the Feralas Sentinel / Freewind Brave is summoned by the spell_area rows 84657/84658 of Darkcloud Pinnacle.)
DELETE FROM `creature` WHERE `guid`=471622;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471622,40595,1,400,5041,1,169,-6130.5,-3874,6.2,0.6,120,0,0); -- Rugfizzle
-- 28140 The Elder Crone (both factions): Magatha in the cage is invisible (88837) and nobody could see her. She is seen while the quest runs.
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5590 AND `quest_start`=28140;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49416,5590,28140,0,0,0,2,3,10,11);

-- ---------------------------------------------------------------------------
-- 4900 Badlands (Alliance and Horde)
-- ---------------------------------------------------------------------------
-- Rhea (46654) is gone for ever when Rheastrasza's Gift (27858 Alliance, 27898 Horde) is handed in (spell_area 87006). The Horde had no order for the way there: NextQuestID of its
-- quests names the Alliance quests, so 27894 to 27898 were open from the first minute and 27764, 27770, 27771, 27769, 27890 and everything after them could be lost for ever.
-- Order as in the original (warcraft.wiki.gg, Badlands storyline).
UPDATE `quest_template_addon` SET `NextQuestID`=27894 WHERE `ID` IN (27891,27892,27893);
UPDATE `quest_template_addon` SET `NextQuestID`=27895 WHERE `ID`=27894;
UPDATE `quest_template_addon` SET `NextQuestID`=27896 WHERE `ID`=27895;
UPDATE `quest_template_addon` SET `NextQuestID`=27897 WHERE `ID`=27896;
UPDATE `quest_template_addon` SET `NextQuestID`=27898 WHERE `ID`=27897;
UPDATE `quest_template_addon` SET `PrevQuestID`=27764 WHERE `ID` IN (27765,27766); -- samples for Rhea after A Strange Request
UPDATE `quest_template_addon` SET `PrevQuestID`=27789 WHERE `ID` IN (27791,27881); -- the digs after Troggish Troubles
UPDATE `quest_template_addon` SET `PrevQuestID`=27794 WHERE `ID`=27826; -- Into the Dragon's Mouth after Return to Blam
UPDATE `quest_template_addon` SET `PrevQuestID`=27888 WHERE `ID`=27889; -- New Kargath after Return to Blam
UPDATE `quest_template_addon` SET `PrevQuestID`=27827 WHERE `ID` IN (27828,27834,27835); -- the three dwarves
UPDATE `quest_template_addon` SET `PrevQuestID`=27890 WHERE `ID` IN (27891,27892,27893); -- the Bad Dogs
-- 27859 The Egg Lives On tells the end of the story, it was offered from the first minute. 27930 Devastation can be refused, so the quest before it opens the way.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry`=27859;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27859,0,0,8,0,27858,0,0,0,0,0,'','The Egg Lives On - Rheastrasza''s Gift (Alliance) rewarded OR'),
(19,0,27859,0,1,8,0,27898,0,0,0,0,0,'','The Egg Lives On - Rheastrasza''s Gift (Horde) rewarded');

-- ---------------------------------------------------------------------------
-- 4936 Stonetalon Mountains (Alliance)
-- ---------------------------------------------------------------------------
-- 25846 to 25851: the Grimtotem and their chieftain Grundig Darkcloud attacked the envoy, so nobody could hand in or take a quest there.
-- The original spell 77521 "Force Reaction: Grimtotem slightly friendly" was given to nobody. It runs from 25846 taken until 25851 (the way back) is rewarded.
DELETE FROM `spell_area` WHERE `spell`=77521 AND `area`=406;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(77521,406,25846,25851,0,0,2,3,74,11);
UPDATE `quest_template_addon` SET `PrevQuestID`=25846 WHERE `ID`=25847; -- Grundig has to get the envoy's crates first
-- 25847 Grimtotem Supremacy: the thrown weapon crate (77526) had no effect. Each Grimtotem counts once a minute.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (11910,11911,11912,11913) AND `id`=100;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11910,0,100,0,8,0,100,0,77526,0,60000,60000,0,33,41351,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grimtotem Ruffian - On spellhit ''Throw Alliance Weapon Crate'' - quest credit ''Grimtotem Bodyguard'''),
(11911,0,100,0,8,0,100,0,77526,0,60000,60000,0,33,41351,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grimtotem Mercenary - On spellhit ''Throw Alliance Weapon Crate'' - quest credit ''Grimtotem Bodyguard'''),
(11912,0,100,0,8,0,100,0,77526,0,60000,60000,0,33,41351,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grimtotem Brute - On spellhit ''Throw Alliance Weapon Crate'' - quest credit ''Grimtotem Bodyguard'''),
(11913,0,100,0,8,0,100,0,77526,0,60000,60000,0,33,41351,0,0,0,0,0,7,0,0,0,0,0,0,0,'Grimtotem Sorcerer - On spellhit ''Throw Alliance Weapon Crate'' - quest credit ''Grimtotem Bodyguard''');

-- ---------------------------------------------------------------------------
-- 4930 Desolace (Alliance and Horde)
-- ---------------------------------------------------------------------------
-- 14260 Going Deep: the Slitherblade Charm (68167) gave the credit, but no disguise, so Priestess Valishj attacked. The disguises exist: 68086 (myrmidon) and 68165 (sorceress),
-- both make the naga friendly. The gender decides (the first one is refused for women, the second one for everybody else).
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=68167;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(68167,68086,1,'Naga Disguise - myrmidon (men)'),
(68167,68165,1,'Naga Disguise - sorceress (women)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry` IN (68086,68165,68175);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,68086,0,0,20,0,1,0,0,1,0,0,'','Naga Disguise, myrmidon - everybody who is not a woman'),
(17,0,68165,0,0,20,0,1,0,0,0,0,0,'','Naga Disguise, sorceress - women'),
(17,0,68175,0,0,1,0,68086,0,0,0,0,0,'','Minion Kill Credit - with disguise 68086 OR'),
(17,0,68175,0,1,1,0,68165,0,0,0,0,0,'','Minion Kill Credit - with disguise 68165');
-- 14264 Wetter Than Wet: the Servants of Neptulon gave no credit. Original spell 68175, cast by everybody who has a part in the kill; the disguise is needed (condition above).
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=35842 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35842,0,4,0,6,0,100,0,0,0,0,0,0,86,68175,2,27,0,0,0,1,0,0,0,0,0,0,0,'Servant of Neptulon - On death - loot recipients cast ''Minion Kill Credit''');
-- 14292, 14284, 14301: Lord Hydronis had no spawn (place: quest_poi on Ranazjar Isle), and Priestess Valishj could not be fought. The original ride on Hydronis is not built:
-- with his gossip option he calls her and fights at the player's side. Everybody within 60 yards gets the credit. Distance and despawn time are estimates.
DELETE FROM `creature` WHERE `guid`=471623;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471623,35902,1,405,2406,1,169,210,2926,21.79,0.35,120,0,0); -- Lord Hydronis
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35902;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=10703 AND `OptionID`=0; -- type 0 is never shown
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid`=35902 OR (`entryorguid`=35898 AND `id` IN (3,4)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35902,0,0,1,62,0,100,0,10703,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lord Hydronis - On gossip option selected - close gossip'),
(35902,0,1,2,61,0,100,0,0,0,0,0,0,12,35898,4,60000,0,0,0,8,0,0,0,250,2941,10.02,3.6,'Lord Hydronis - On gossip option selected - summon Priestess Valishj'),
(35902,0,2,3,61,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Hydronis - On gossip option selected - defends himself (he is passive otherwise)'),
(35902,0,3,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,35898,80,0,0,0,0,0,'Lord Hydronis - On gossip option selected - attack Priestess Valishj'),
(35898,0,3,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Valishj - Just summoned - attack Lord Hydronis'),
(35898,0,4,0,6,0,100,0,0,0,0,0,0,33,35898,0,0,0,0,0,17,0,60,0,0,0,0,0,'Valishj - On death - quest credit for the players nearby');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10703;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10703,0,0,0,47,0,14284,8,0,0,0,0,'','Lord Hydronis - option while quest 14284 is in progress AND'),
(15,10703,0,0,0,29,0,35898,80,0,1,0,0,'','Lord Hydronis - option while Valishj is not there');
-- 14393 Into the Fray!: the enemies of the quest (36414, 36412, 36413) had no spawn, the same people stand on the quest_poi with their first entries, which had no credit.
UPDATE `creature_template` SET `KillCredit1`=36414 WHERE `entry`=35452; -- Burning Blade Warlock
UPDATE `creature_template` SET `KillCredit1`=36412 WHERE `entry`=35454; -- Doomguard Invader
UPDATE `creature_template` SET `KillCredit1`=36413 WHERE `entry`=35453; -- Priestess Than'darissa
-- 14394 Death to Agogridon: Agogridon (36442) and Khan Leh'Prah at the place of the fight (36444) had no spawn. Places: quest_poi in Shadowbreak Ravine. Both are there only while
-- the quest runs (phase 170); the other khans are not shown.
DELETE FROM `phase_area` WHERE `AreaId`=2198 AND `PhaseId` IN (169,170);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(2198,169,'Shadowbreak Ravine - default phase'),
(2198,170,'Shadowbreak Ravine - Agogridon and Khan Leh''Prah while quest 14394 is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=170 AND `SourceEntry`=2198;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,2198,0,0,47,0,14394,10,0,0,0,0,'','Shadowbreak Ravine - phase 170: quest 14394 is taken');
DELETE FROM `creature` WHERE `guid` IN (471624,471625);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(471624,36442,1,405,2198,1,170,-1963,546,166.4,2.6,120,0,0), -- Agogridon
(471625,36444,1,405,2198,1,170,-2010,576,155.26,5.7,120,0,0); -- Khan Leh'Prah

-- ---------------------------------------------------------------------------
-- 4871 Deepholm (Alliance and Horde)
-- ---------------------------------------------------------------------------
-- 26583 Wrath of the Fungalmancer: Ruberick (43442, spawn 470005 of 2026_12_26_15_world.sql) has the general quest invisibility 49414 and nobody could see him. He is seen from 26584 on.
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5300 AND `quest_start`=26584;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49416,5300,26584,26583,0,0,2,3,64,11);
-- 26829 The Stone March, 26832 Therazane's Mercy: 26833 Word In Stone was open as soon as 26831 The Twilight Flight was done, and handing it in ends phase 252 with Therazane (44025),
-- so both could be lost for ever. All three have to be done first, as in the original.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-26829 WHERE `ID` IN (26829,26831,26832);
-- 26577 Rocky Upheaval: 26659 Resonating Blow and 26584 Shaken and Stirred stood in one group, so the way to Gorsik (26577 to 26579) was open only after his third quest 26584.
-- The way is 26657 and 26658, 26659, 26577, 26578 and 26579, 26584, 26583 and 26585, 26750 At the Stonemother's Call: only the last pair opens 26750, so nothing is skipped.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=0,`NextQuestID`=0 WHERE `ID` IN (26584,26659);
UPDATE `quest_template_addon` SET `NextQuestID`=26659 WHERE `ID` IN (26657,26658);
-- 26440 Clingy (holds back 26441 and what follows): Pebble reached the crystal, but the credit of the follow action counted for his own entry 43116 instead of 43172
-- (SmartAI::StopFollow). The credit is given when the follow is completed.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=43116 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43116,0,1,0,65,0,100,0,0,0,0,0,0,33,43172,0,0,0,0,0,7,0,0,0,0,0,0,0,'Pebble - Follow completed - quest credit ''Clingy''');
-- One of the three Pebbles (470002 of 2026_12_26_15_world.sql) stands beside the crystal, whoever took the quest there was done at once. He is shown only when the quest is complete,
-- the others stay where the way begins. Nobody else in this area has the invisibility 49414.
DELETE FROM `creature_addon` WHERE `guid`=470002;
INSERT INTO `creature_addon` (`guid`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(470002,1,0,'49414');
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=5294 AND `quest_start`=26440;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(49416,5294,26440,0,0,0,2,3,66,11);
