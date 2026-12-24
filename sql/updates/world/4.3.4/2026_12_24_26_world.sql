-- Gilneas after the shore broke: quests 14397 to 14434

-- Phases: one step follows the other without gap and overlap
DELETE FROM `spell_area` WHERE `area` IN (4714,4755,4787) AND `spell` IN (68483,69077,69484,69485,69486,70695,70696);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(68483,4714,14386,24438,0,0,2,3,64,11), -- Phase 183: Duskhaven, until the exodus
(69077,4714,14465,24438,0,0,2,3,74,11), -- Phase 184: people inside Greymane Manor
(69484,4787,24438,24438,0,0,2,3,10,10), -- Phase 186: the crash site, on arrival with the carriage
(69484,4714,24438,24904,0,0,2,3,64,1), -- Phase 186: from the crash to the Livery Outpost
(69485,4714,24904,24902,0,0,2,3,74,1), -- Phase 187: the battle for Gilneas City
(70696,4714,24902,24920,0,0,2,3,74,1), -- Phase 190: the city after the battle
(69486,4714,24920,24680,0,0,2,3,74,1), -- Phase 188: the evacuation to Aderic's Repose
(70695,4714,24680,0,0,0,2,3,74,0), -- Phase 189: Keel Harbor
-- Gilneas City is a zone of its own and needs the same steps
(68483,4755,14386,24438,0,0,2,3,64,11),
(69484,4755,24438,24904,0,0,2,3,64,1),
(69485,4755,24904,24902,0,0,2,3,74,1),
(70696,4755,24902,24920,0,0,2,3,74,1),
(69486,4755,24920,24680,0,0,2,3,74,1),
(70695,4755,24680,0,0,0,2,3,74,0);

-- Terrain: the second quake (reward spell 68954 of quest 14466) changes the land once more
DELETE FROM `terrain_swap_defaults` WHERE `MapId`=654 AND `TerrainSwapMap`=656;
INSERT INTO `terrain_swap_defaults` (`MapId`,`TerrainSwapMap`,`Comment`) VALUES
(654,656,'Gilneas - after the second quake');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceGroup`=0 AND `SourceEntry` IN (655,656);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,0,655,0,0,8,0,14386,0,0,0,0,0,'','Gilneas - Terrain Swap 655 - active when rewarded quest 14386'),
(25,0,655,0,0,8,0,14466,0,0,1,0,0,'','Gilneas - Terrain Swap 655 - inactive when rewarded quest 14466'),
(25,0,656,0,0,8,0,14466,0,0,0,0,0,'','Gilneas - Terrain Swap 656 - active when rewarded quest 14466');

-- Creatures and objects which stand twice at the same point in the same phase
DELETE FROM `creature` WHERE `map`=654 AND `guid` IN (
255860,255861,255864,255938,255939,255940,255941,255942,255943,255944,255945,255946,255958,256087,256314,256316,256318,256355,256375,256437,256472,
256593,256594,256595,256596,256603,256605,256606,256607,256610,256680,256681,256691,256839,256840,256879,256913,256916,256917,256919,256927,256936,
256941,256942,256943,256944,256945,256946,256953,256963,256966,256971,256975,256979,256980,256982,256984,256985,256987,256988,256989,256992,256995,
257009,257012,257016,257019,257023,257024,257044,257050,257085,257086,257185,257189,257196,257205,257217,257222,257232,257234,257235,257237,257243,
257245,257247,257248,257256,257263,257267,257268,257269,257271,257280,257281,257282,257298,257301,257304,257322,257326,257327,257331,257332,257335,
257341,257346,257347,257351,257355,257357,257375,257378,257388,257394,257395,257604,257631,257636,257642,257643,257736,257740,257741,257742,257743,
257744,257750,257752,257941,257942,257943,257946,257948,257949,257950,257951,257952,257953,257954,257955,257956,257957,257958,257959,257960,257961,
257962,257964,257966,257967,257968,257969,257970,257972,257973,257974,257975,257978,257990,257992,257994,257996,258001,258006,258009,258020,258021,
258022,258025,258026,258027,258029,258030,258031,258034,258037,258040,258050,258051,258052,258054,258055,258056,258060,258066,258069,258080,258083,
258084,258085,258106,258109,258110,258112,258113,258114,258116,258122,258124,258126,258130,258135,258138,258156,258158,258160,258166,258174,258175,
258178,258179,258180,258182,258183,258185,258188,258189,258190,258194,258195,258198,258199,258200,258201,258207,258208,258214,258217,258218,258221,
258224,258231,258232,258238,258241,258246,258248,258249,258250,258252,258253,258255,258410,258513,258548,258550,258579,258637,258642,258646);
DELETE FROM `creature_addon` WHERE `guid` IN (
255860,255861,255864,255938,255939,255940,255941,255942,255943,255944,255945,255946,255958,256087,256314,256316,256318,256355,256375,256437,256472,
256593,256594,256595,256596,256603,256605,256606,256607,256610,256680,256681,256691,256839,256840,256879,256913,256916,256917,256919,256927,256936,
256941,256942,256943,256944,256945,256946,256953,256963,256966,256971,256975,256979,256980,256982,256984,256985,256987,256988,256989,256992,256995,
257009,257012,257016,257019,257023,257024,257044,257050,257085,257086,257185,257189,257196,257205,257217,257222,257232,257234,257235,257237,257243,
257245,257247,257248,257256,257263,257267,257268,257269,257271,257280,257281,257282,257298,257301,257304,257322,257326,257327,257331,257332,257335,
257341,257346,257347,257351,257355,257357,257375,257378,257388,257394,257395,257604,257631,257636,257642,257643,257736,257740,257741,257742,257743,
257744,257750,257752,257941,257942,257943,257946,257948,257949,257950,257951,257952,257953,257954,257955,257956,257957,257958,257959,257960,257961,
257962,257964,257966,257967,257968,257969,257970,257972,257973,257974,257975,257978,257990,257992,257994,257996,258001,258006,258009,258020,258021,
258022,258025,258026,258027,258029,258030,258031,258034,258037,258040,258050,258051,258052,258054,258055,258056,258060,258066,258069,258080,258083,
258084,258085,258106,258109,258110,258112,258113,258114,258116,258122,258124,258126,258130,258135,258138,258156,258158,258160,258166,258174,258175,
258178,258179,258180,258182,258183,258185,258188,258189,258190,258194,258195,258198,258199,258200,258201,258207,258208,258214,258217,258218,258221,
258224,258231,258232,258238,258241,258246,258248,258249,258250,258252,258253,258255,258410,258513,258548,258550,258579,258637,258642,258646);
DELETE FROM `gameobject` WHERE `map`=654 AND `guid` IN (
236392,236460,236461,236464,236484,236489,236490,236491,236533,236560,236561,236562,236563,236564,236570,236638,236639,236676,236677,236678,236679,
236683,236704,236705,236706,236707,236708);

-- Everything of these chapters came back only after two hours, so that one player could block the next one
UPDATE `creature` SET `spawntimesecs`=60 WHERE `map`=654 AND `PhaseId` IN (183,184,186,187,188,189,190) AND `spawntimesecs`=7200;
UPDATE `gameobject` SET `spawntimesecs`=30 WHERE `map`=654 AND `PhaseId` IN (183,184,186,187,188) AND `spawntimesecs`=7200;

-- The three tasks of the evacuation run side by side, all three are needed for Greymane Manor
UPDATE `quest_template_addon` SET `PrevQuestID`=14397 WHERE `ID` IN (14398,14403,14406);
UPDATE `quest_template_addon` SET `NextQuestID`=0, `ExclusiveGroup`=0 WHERE `ID` IN (14400,14401,14404,14406,14416);
UPDATE `quest_template_addon` SET `PrevQuestID`=14400 WHERE `ID`=14401;
UPDATE `quest_template_addon` SET `PrevQuestID`=14403 WHERE `ID` IN (14404,14412);
UPDATE `quest_template_addon` SET `PrevQuestID`=14406 WHERE `ID`=14416;
UPDATE `quest_template_addon` SET `PrevQuestID`=14401, `NextQuestID`=14465, `ExclusiveGroup`=-14402 WHERE `ID`=14402;
UPDATE `quest_template_addon` SET `PrevQuestID`=14404, `NextQuestID`=14465, `ExclusiveGroup`=-14402 WHERE `ID`=14405;
UPDATE `quest_template_addon` SET `PrevQuestID`=14416, `NextQuestID`=14465, `ExclusiveGroup`=-14402 WHERE `ID`=14463;
UPDATE `quest_template_addon` SET `PrevQuestID`=14466 WHERE `ID`=14467;
UPDATE `quest_template_addon` SET `PrevQuestID`=14467 WHERE `ID`=24438;

-- Quest 14400: the clothes were spawned only in the phase of an earlier chapter
DELETE FROM `gameobject` WHERE `guid`=241600;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(241600,196472,654,4714,4806,1,0,1,183,0,-1,-2116.14,2431.93,13.0241,3.25506,0,0,-0.998391,0.0567021,60,255,1,'',0);

-- Quest 14401: Grandma Wahl and her cat stood there twice, the second Grandma Wahl is called by the script
DELETE FROM `creature` WHERE `guid` IN (255957,255958);
DELETE FROM `creature_addon` WHERE `guid` IN (255957,255958);
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid` IN (255956,255872);
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_lucius_the_cruel', `unit_flags`=`unit_flags`&~0x100 WHERE `entry`=36461; -- was immune to players
UPDATE `creature` SET `unit_flags`=NULL WHERE `guid`=255956;

-- Quest 14416: mountain horses
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_mountain_horse' WHERE `entry`=36540;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_roped_horse' WHERE `entry`=36555;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `id`=36540 AND `map`=654;
DELETE FROM `spell_script_names` WHERE `spell_id`=68903;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68903,'spell_gilneas_round_up_horse');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=36540;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36540,94654,0,0,9,0,14416,0,0,0,0,0,'','Mountain Horse - ride only while The Hungry Ettin is active');

-- Quest 24438: the carriage below the manor
DELETE FROM `creature` WHERE `guid`=399600;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(399600,44928,654,4714,4817,1,0,1,184,0,-1,-1678,2499,97.5,4.2,60);
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_waiting_carriage' WHERE `entry`=44928;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_carriage_harness' WHERE `entry`=43336;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=44928;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(44928,95844,1,0); -- harmless marker aura, the script does the boarding
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=44928;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=44928;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,44928,95844,0,0,28,0,24438,0,0,0,0,0,'','Stagecoach Carriage - board only while Exodus is active');

-- Quest 24468: survivors in the marsh
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_crash_survivor', `npcflag`=`npcflag`|16777216 WHERE `entry`=37067;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=37067;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(37067,95844,1,0); -- harmless marker aura, the script does the rescue
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=37067;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,37067,95844,0,0,9,0,24468,0,0,0,0,0,'','Crash Survivor - rescue only while Stranded at the Marsh is active');

-- Order of the quests in Stormglen
UPDATE `quest_template_addon` SET `PrevQuestID`=24472 WHERE `ID`=24483;
UPDATE `quest_template_addon` SET `PrevQuestID`=24483 WHERE `ID`=24495;
UPDATE `quest_template_addon` SET `PrevQuestID`=24495 WHERE `ID`=24578;

-- Quest 24616: the trap of the Dark Scout on the road north of the mill
DELETE FROM `creature` WHERE `guid`=399601;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`ScriptName`) VALUES
(399601,35374,654,4714,4730,1,0,1,186,0,-1,-2238,1429,-22.9,0,60,'npc_gilneas_dark_scout_trap');
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_dark_scout', `minlevel`=9, `maxlevel`=9 WHERE `entry`=37953;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (70794,70797);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70794,'spell_gilneas_dark_scout_freezing_trap'),
(70797,'spell_gilneas_belysras_talisman');

-- Order of the quests in Tal'doren
UPDATE `quest_template_addon` SET `PrevQuestID`=24617 WHERE `ID`=24628;
UPDATE `quest_template_addon` SET `PrevQuestID`=24627 WHERE `ID`=24646;

-- Quest 24646: the horn calls Tobias and his trackers
DELETE FROM `spell_script_names` WHERE `spell_id`=71061;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(71061,'spell_gilneas_horn_of_taldoren');

-- Quest 24592: Lord Walden stood twice in his cellar
DELETE FROM `creature` WHERE `guid`=256386 AND `id`=37733;
DELETE FROM `creature_addon` WHERE `guid`=256386;

-- Order of the quests at the Livery Outpost, all four are needed before the battle
UPDATE `quest_template_addon` SET `PrevQuestID`=24592 WHERE `ID`=24677;
UPDATE `quest_template_addon` SET `PrevQuestID`=24677 WHERE `ID` IN (24674,24675);
UPDATE `quest_template_addon` SET `PrevQuestID`=24575 WHERE `ID`=24676;

-- Gossip options which were never shown (option type 0)
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `OptionID`=0 AND `MenuID` IN (11061,11079,12609,12693);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceEntry`=0 AND `SourceGroup` IN (11061,11079,12609,12693);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11061,0,0,0,9,0,24904,0,0,0,0,0,'','Krennan Aranas - battle for Gilneas City while quest 24904 is active'),
(15,11079,0,0,0,28,0,24677,0,0,0,0,0,'','Lord Hewell - horse while quest 24677 is not turned in'),
(15,12609,0,0,0,8,0,14434,0,0,0,0,0,'','Admiral Nightwind - departure for those who turned in quest 14434 and are still here'),
(15,12693,0,0,0,9,0,24902,0,0,0,0,0,'','Lorna Crowley - hunt for Sylvanas while quest 24902 is active');

-- Quest 24677: the ride to the Livery Outpost
UPDATE `creature_template` SET `npcflag`=1, `ScriptName`='npc_gilneas_lord_hewell' WHERE `entry`=38764;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_stout_mountain_horse' WHERE `entry`=38765;

-- Quest 24575: freed villagers thank the player and leave
UPDATE `gameobject_template` SET `ScriptName`='go_gilneas_ball_and_chain' WHERE `entry`=201775;

-- Quest 24904: the battle for Gilneas City
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_battle_liam' WHERE `entry`=38218;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_battle_militia' WHERE `entry`=38221;
UPDATE `creature_template` SET `npcflag`=1, `ScriptName`='npc_gilneas_krennan_battle' WHERE `entry`=38553;
UPDATE `creature` SET `PhaseId`=187 WHERE `guid`=256580 AND `id`=38553; -- he sends the player into the battle, which is phase 187
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=38424; -- the cannons could not be clicked
UPDATE `creature` SET `spawntimesecs`=300 WHERE `map`=654 AND `PhaseId`=187 AND `id` IN (38192,38210,38420,38331);
DELETE FROM `creature` WHERE `guid` IN (257032,257053,257109) AND `id` IN (38469,38470,38474); -- the last scene calls them
DELETE FROM `creature_addon` WHERE `guid` IN (257032,257053,257109);

-- Quest 24902: the hunt for Sylvanas, Lorna in the city after the battle
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_lorna_hunt' WHERE `entry`=38611;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_tobias_hunt' WHERE `entry`=38507;
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`|2 WHERE `ID`=24902;
DELETE FROM `creature` WHERE `guid` IN (399602,399603);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(399602,38611,654,4755,4758,1,0,1,190,0,-1,-1664.0,1590.0,23.13,0.9,60),
(399603,38539,654,4755,4758,1,0,1,188,0,-1,-1644.9,1645.4,21.5,1.6,60);

-- Quest 24920: the captured bat
UPDATE `creature_template` SET `VehicleId`=641, `ScriptName`='npc_gilneas_captured_riding_bat' WHERE `entry`=38540;
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=38615;

-- Quest 24678 was repeatable, which never counts as done for the next quest
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`&~1 WHERE `ID`=24678;
DELETE FROM `spell_script_names` WHERE `spell_id`=70631;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70631,'spell_gilneas_swing_torch');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=70631;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70631,0,0,31,0,3,37889,0,0,0,0,'','Swing Torch - Graveyard Rat'),
(13,1,70631,0,1,31,0,3,37891,0,0,0,0,'','Swing Torch - Underground Spider'),
(13,1,70631,0,2,31,0,3,37892,0,0,0,0,'','Swing Torch - Putrescent Maggot');

-- Quest 24681: the glaive throwers stood in the phase before
UPDATE `creature` SET `PhaseId`=189 WHERE `guid` IN (257249,257251) AND `id`=38150;
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=38150;
UPDATE `creature_template` SET `VehicleId`=447, `ScriptName`='npc_gilneas_glaive_thrower' WHERE `entry`=37927;

-- Quest 26706: the raid on the gunship
UPDATE `quest_template_addon` SET `PrevQuestID`=24681 WHERE `ID`=26706;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_lorna_keel_harbor' WHERE `entry`=43727;
UPDATE `creature_template` SET `npcflag`=16777216, `ScriptName`='npc_gilneas_waiting_hippogryph' WHERE `entry`=43747;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_raid_hippogryph' WHERE `entry`=43751;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43747;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(43747,95844,1,0);

-- Mounts and machines can only be used while their quest is active
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (38615,38150,43747,38424,38377);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,38615,72472,0,0,9,0,24920,0,0,0,0,0,'','Captured Riding Bat - quest 24920 active'),
(18,38150,71238,0,0,9,0,24681,0,0,0,0,0,'','Glaive Thrower - quest 24681 active'),
(18,43747,95844,0,0,9,0,26706,0,0,0,0,0,'','Hippogryph - quest 26706 active'),
(18,38424,43671,0,0,9,0,24904,0,0,0,0,0,'','Emberstone Cannon - quest 24904 active'),
(18,38377,69434,0,0,9,0,24904,0,0,0,0,0,'','Damaged Catapult - quest 24904 active');

-- Quest 14434: the crossing to Teldrassil, only when the fate of Gilneas is decided
UPDATE `quest_template_addon` SET `PrevQuestID`=26706 WHERE `ID`=14434;
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_admiral_nightwind' WHERE `entry`=36616;

-- Quest 24679: the farewell of Liam at the tomb of Aderic
DELETE FROM `spell_script_names` WHERE `spell_id`=72853;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(72853,'spell_gilneas_blessed_offerings');
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_funeral_lorna' WHERE `entry`=38612;
DELETE FROM `creature_text` WHERE `CreatureID`=38612 AND `GroupID`=0 AND `ID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(38612,0,0,'You were a true man of the people, Liam. Unlike any Royal I ever met. We''ll make them pay for this.',12,0,100,1,0,0,44223,0,'Lorna Crowley - farewell of Liam');

-- Quest 24681: eight outriders are asked for, three were there; all of them ride
DELETE FROM `creature` WHERE `guid` IN (399604,399605,399606,399607,399608,399609,399610);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(399604,37938,654,4714,4725,1,0,1,189,0,-1,-1238.17,2466.91,63.00,4.59,60,4,1),
(399605,37938,654,4714,4725,1,0,1,189,0,-1,-1252.57,2461.70,63.00,3.12,60,4,1),
(399606,37938,654,4714,4725,1,0,1,189,0,-1,-1353.78,2493.72,78.99,5.22,60,4,1),
(399607,37938,654,4714,4725,1,0,1,189,0,-1,-1263.77,2521.72,73.08,3.27,60,4,1),
(399608,37938,654,4714,4725,1,0,1,189,0,-1,-1137.06,2556.75,71.49,1.47,60,4,1),
(399609,37938,654,4714,4725,1,0,1,189,0,-1,-1103.99,2520.79,66.83,3.51,60,4,1),
(399610,37938,654,4714,4725,1,0,1,189,0,-1,-1112.98,2410.10,55.74,1.33,60,4,1);
DELETE FROM `creature_addon` WHERE `guid` IN (258417,258616,258621,399604,399605,399606,399607,399608,399609,399610);
INSERT INTO `creature_addon` (`guid`,`mount`,`SheathState`) VALUES
(258417,14574,1),
(258616,14574,1),
(258621,14574,1),
(399604,14574,1),
(399605,14574,1),
(399606,14574,1),
(399607,14574,1),
(399608,14574,1),
(399609,14574,1),
(399610,14574,1);
UPDATE `creature` SET `spawntimesecs`=30 WHERE `map`=654 AND `PhaseId`=189 AND `id` IN (37916,37938,37939,38150);

-- Quest 24593: Lorna, Godfrey and Greymane meet Crowley in Tal'doren, they stood in one place and never left
UPDATE `creature_template` SET `ScriptName`='npc_gilneas_taldoren_lorna' WHERE `entry`=38768;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (72774,72775,72776);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(72774,'spell_gilneas_summon_taldoren_guest'),
(72775,'spell_gilneas_summon_taldoren_guest'),
(72776,'spell_gilneas_summon_taldoren_guest');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry` IN (72774,72775,72776);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,72774,0,0,31,0,3,37195,0,0,0,0,'','Summon Lorna - near Lord Darius Crowley'),
(13,1,72775,0,0,31,0,3,37195,0,0,0,0,'','Summon Godfrey - near Lord Darius Crowley'),
(13,1,72776,0,0,31,0,3,37195,0,0,0,0,'','Summon Greymane - near Lord Darius Crowley');

-- Quest 24678: up to ninety rats bite at once, a level 12 character lived for two or three seconds (value estimated)
UPDATE `creature_template` SET `DamageModifier`=0.2 WHERE `entry` IN (37889,37891,37892);

-- Quest 14395: nobody could click the drowning watchmen, the script and the click spell were there already
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=36440;

-- Quest 14467: Greymane shows the end of Duskhaven, the telescope beside him was only a decoration without the cinematic
UPDATE `gameobject` SET `id`=197334 WHERE `guid`=236518 AND `id`=197338;
UPDATE `gameobject_template_addon` SET `flags`=16 WHERE `entry`=197334;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=69257;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,69257,0,0,31,0,5,197334,0,0,0,0,'','Gilneas telescope - opens King Greymane''s Telescope');
UPDATE `quest_template` SET `RewardNextQuest`=14467 WHERE `ID`=14466;
UPDATE `quest_template` SET `RewardNextQuest`=24438 WHERE `ID`=14467;

-- Quest 24628: the moonleaf could never drop, its loot row had no loot mode
UPDATE `gameobject_loot_template` SET `LootMode`=1 WHERE `Entry`=27783 AND `Item`=50017 AND `LootMode`=0;

-- Quest 26706: level 12 is only reached with nearly all side quests, others had no way on and could not leave Gilneas
UPDATE `quest_template` SET `MinLevel`=10 WHERE `ID`=26706;

-- There was no spirit healer in all of Gilneas, whoever died out of reach could not come back
DELETE FROM `creature` WHERE `guid` BETWEEN 399611 AND 399621;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`) VALUES
(399611,6491,654,4714,4786,1,1,1,0,0,-1,-1889.67,2324.45,39.86,3.93,60), -- graveyard 1494
(399612,6491,654,4714,4793,1,1,1,0,0,-1,-1915.62,2573.78,1.69,3.93,60), -- graveyard 1495
(399613,6491,654,4755,0,1,1,1,0,0,-1,-1387.89,1372.14,36.29,3.93,60), -- graveyard 1692
(399614,6491,654,4755,0,1,1,1,0,0,-1,-1761.56,1412.76,21.19,3.93,60), -- graveyard 1693
(399615,6491,654,4755,0,1,1,1,0,0,-1,-1763.41,1660.10,21.63,3.93,60), -- graveyard 1694
(399616,6491,654,4755,0,1,1,1,0,0,-1,-1559.54,1598.16,28.40,3.93,60), -- graveyard 1695
(399617,6491,654,4714,0,1,1,1,0,0,-1,-2495.00,1470.09,17.11,3.93,60), -- graveyard 1696
(399618,6491,654,4714,0,1,1,1,0,0,-1,-2159.65,1674.23,-37.79,3.93,60), -- graveyard 1697
(399619,6491,654,4714,0,1,1,1,0,0,-1,-1949.29,969.66,77.31,3.93,60), -- graveyard 1698
(399620,6491,654,4714,0,1,1,1,0,0,-1,-1703.61,1856.21,15.11,3.93,60), -- graveyard 1699
(399621,6491,654,4714,0,1,1,1,0,0,-1,-2225.07,1846.37,14.16,3.93,60); -- graveyard 1866
