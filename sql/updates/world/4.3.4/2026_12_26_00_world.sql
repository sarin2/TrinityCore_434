-- Silverpine Forest (1): Forsaken High Command, Forsaken Rear Guard and Fenris Isle, quests 26964 to 27099 (Horde)
-- Positions marked (P) are map markers of the quests or target positions of their spells, (E) are estimates.

-- Phases: who is at the High Command
DELETE FROM `phase_area` WHERE `AreaId`=130 AND `PhaseId` IN (169,179,180,181);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(130,169,'Silverpine Forest - Default phase'),
(130,179,'Silverpine Forest - Lady Sylvanas at the Forsaken High Command'),
(130,180,'Silverpine Forest - Visit of the Warchief'),
(130,181,'Silverpine Forest - High Warlord Cromush at the Forsaken High Command');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=130 AND `SourceGroup` IN (179,180,181);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,179,130,0,0,47,0,27098,66,0,1,0,0,'','Silverpine Forest - phase 179: quest 27098 not complete/rewarded'),
(26,179,130,0,0,1,0,84164,1,0,1,0,0,'','Silverpine Forest - phase 179: not on the ride to the Sepulcher'),
(26,180,130,0,0,47,0,26965,10,0,0,0,0,'','Silverpine Forest - phase 180: quest 26965 complete/in progress'),
(26,181,130,0,0,47,0,26965,66,0,0,0,0,'','Silverpine Forest - phase 181: quest 26965 complete/rewarded'),
(26,181,130,0,0,47,0,27098,66,0,1,0,0,'','Silverpine Forest - phase 181: quest 27098 not complete/rewarded');

-- Spawns
DELETE FROM `creature` WHERE `guid` BETWEEN 401300 AND 401699;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`ScriptName`) VALUES
(401300,44365,0,130,5369,1,179,1381.35,1040.73,54.4,3.6,120,'npc_silverpine_sylvanas_high_command'), -- Lady Sylvanas Windrunner (P)
(401301,44640,0,130,5369,1,181,1386,1044,54.3,3.9,120,''), -- High Warlord Cromush (E)
(401302,44778,0,130,5369,1,169,1409,1066,60.6,3.87,120,''), -- Apothecary Witherbloom (P)
(401303,44784,0,130,5369,1,169,1431,1087,60.6,3.88,120,''), -- High Apothecary Shana T'veen (P)
(401304,44789,0,130,5369,1,169,1415,1010,52.8,2.4,120,''), -- Deathstalker Commander Belmont (P)
(401305,44825,0,130,5369,1,169,1423,1018,52.7,2.64,120,''), -- Bat Handler Maggotbreath (P)
(401306,44609,0,130,5369,1,169,1360,1037,56,0.1,120,''), -- Daschla (E)
(401307,44610,0,130,5369,1,169,1366,1023,56,1.2,120,''); -- Arthura (E)

DELETE FROM `creature_addon` WHERE `guid` IN (401306,401307);
INSERT INTO `creature_addon` (`guid`,`AnimTier`,`VisFlags`,`SheathState`,`visibilityDistanceType`,`auras`) VALUES
(401306,3,1,1,3,'83988'),
(401307,3,1,1,3,'83988');

-- The three val'kyr wait at the High Command until Agatha is sent to Fenris Isle. Agatha herself comes with the quest.
DELETE FROM `spell_area` WHERE (`spell`=83989 AND `area`=5369) OR (`spell`=83982 AND `area`=130);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(83989,5369,0,27097,0,0,2,3,64,1),
(83982,130,27097,27099,0,0,2,3,74,11);

-- Order of the quests
UPDATE `quest_template_addon` SET `PrevQuestID`=26965 WHERE `ID` IN (26989,26992,26995);
UPDATE `quest_template_addon` SET `PrevQuestID`=26998 WHERE `ID`=27039;
UPDATE `quest_template_addon` SET `PrevQuestID`=27065 WHERE `ID` IN (27073,27082);
UPDATE `quest_template_addon` SET `PrevQuestID`=27069 WHERE `ID`=27095;
UPDATE `quest_template_addon` SET `PrevQuestID`=27096 WHERE `ID`=27097;

-- Quest items: "Clean" Beast Guts from healthy beasts, Diseased Organ from rabid ones (chances are estimates)
DELETE FROM `creature_loot_template` WHERE (`Entry` IN (1765,1778) AND `Item`=60742) OR (`Entry` IN (1766,1797) AND `Item`=60793);
INSERT INTO `creature_loot_template` (`Entry`,`Item`,`Reference`,`Chance`,`QuestRequired`,`IsCurrency`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(1765,60742,0,75,1,0,1,0,1,1,'Worg - "Clean" Beast Guts'),
(1778,60742,0,75,1,0,1,0,1,1,'Ferocious Grizzled Bear - "Clean" Beast Guts'),
(1766,60793,0,75,1,0,1,0,1,1,'Rabid Worg - Diseased Organ'),
(1797,60793,0,75,1,0,1,0,1,1,'Giant Rabid Bear - Diseased Organ');

-- Scripts and vehicles. The vehicle ids are estimates: unused records of the client next to those of neighbouring creatures
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_grand_executor_mortuus' WHERE `entry`=44615;
UPDATE `creature_template` SET `VehicleId`=1051,`spell1`=83573,`spell2`=83594,`ScriptName`='npc_silverpine_forsaken_bat' WHERE `entry`=44821;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44825,44916,44917);
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_deathstalker_rane_yorick' WHERE `entry`=44882;
UPDATE `creature_template` SET `VehicleId`=1055,`ScriptName`='npc_silverpine_cottage_armoire' WHERE `entry`=44893;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_orc_sea_pup' WHERE `entry`=44914;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_mutant_bush_chicken' WHERE `entry`=44935;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_webbed_victim' WHERE `entry`=44941;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_orc_sea_dog' WHERE `entry`=44942;
UPDATE `creature_template` SET `ScriptName`='npc_silverpine_agatha' WHERE `entry`=44951;
UPDATE `creature_template` SET `VehicleId`=1076,`ScriptName`='npc_silverpine_forsaken_warhorse' WHERE `entry`=45041;
UPDATE `creature_template` SET `VehicleId`=1077 WHERE `entry`=45057;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=205143;
UPDATE `gameobject_template` SET `ScriptName`='go_silverpine_sea_dog_crate' WHERE `entry`=205165;

DELETE FROM `spell_script_names` WHERE `spell_id`=83903;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(83903,'spell_silverpine_bush_chicken_explosion');

-- Gossip: the bat, Yorick in the outhouse, another sea pup
-- The menu of Maggotbreath is shared with other flight masters, he gets one of his own
DELETE FROM `gossip_menu` WHERE `MenuID`=44825;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES
(44825,7778,0);
UPDATE `creature_template_gossip` SET `MenuID`=44825 WHERE `CreatureID`=44825;

DELETE FROM `gossip_menu_option` WHERE `MenuID`=44825 OR (`MenuID` IN (11897,11901) AND `OptionID`=0);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(44825,0,2,'Show me where I can fly.',12271,4,8192,0,0,0,0,'',0,0),
(44825,1,0,'I need to take a bat to the Dawning Isles.',44905,1,1,0,0,0,0,'',0,0),
(11897,0,0,'Yorick, you in there? I''m ready to do this! Let''s go!',44940,1,1,0,0,0,0,'',0,0),
(11901,0,0,'I seem to have misplaced my sea pup, admiral. Do you have another that you could lend to me?',45023,1,1,0,0,0,0,'',0,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND ((`SourceGroup`=44825 AND `SourceEntry`=1) OR (`SourceGroup` IN (11897,11901) AND `SourceEntry`=0));
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=83902;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,44825,1,0,0,47,0,26998,8,0,0,0,0,'','Bat Handler Maggotbreath - bat to the Dawning Isles: quest 26998 in progress'),
(15,11897,0,0,0,47,0,27045,8,0,0,0,0,'','Abandoned Outhouse - call Yorick: quest 27045 in progress'),
(15,11901,0,0,0,47,0,27069,8,0,0,0,0,'','Admiral Hatchet - another sea pup: quest 27069 in progress'),
(15,11901,0,0,0,1,0,83839,0,0,1,0,0,'','Admiral Hatchet - another sea pup: no sea pup'),
(17,0,83902,0,0,31,1,3,44367,0,0,0,0,'','Release Diseased Mutant Bush Chicken - target Forest Ettin');

DELETE FROM `smart_scripts` WHERE (`entryorguid` IN (44825,-321910) AND `source_type`=0) OR (`entryorguid`=205143 AND `source_type`=1) OR (`entryorguid`=4491600 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44825,0,0,1,62,0,100,0,44825,1,0,0,0,33,44825,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bat Handler Maggotbreath - On Gossip Option Selected - Quest Credit'),
(44825,0,1,2,61,0,100,0,0,0,0,0,0,134,83584,2,0,0,0,0,7,0,0,0,0,0,0,0,'Bat Handler Maggotbreath - Linked - Invoker Casts Summon Forsaken Bat'),
(44825,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Bat Handler Maggotbreath - Linked - Close Gossip'),
(205143,1,0,1,62,0,100,0,11897,0,0,0,0,134,83751,2,0,0,0,0,7,0,0,0,0,0,0,0,'Abandoned Outhouse - On Gossip Option Selected - Invoker Casts Summon Deathstalker Yorick'),
(205143,1,1,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Abandoned Outhouse - Linked - Close Gossip'),
(-321910,0,0,0,19,0,100,0,27069,0,0,0,0,134,83839,2,0,0,0,0,7,0,0,0,0,0,0,0,'Admiral Hatchet - On Quest Accepted - Invoker Casts Orc Sea Pup'),
(-321910,0,1,2,62,0,100,0,11901,0,0,0,0,134,83839,2,0,0,0,0,7,0,0,0,0,0,0,0,'Admiral Hatchet - On Gossip Option Selected - Invoker Casts Orc Sea Pup'),
(-321910,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Admiral Hatchet - Linked - Close Gossip'),
(-321910,0,3,0,1,0,100,0,30000,60000,180000,240000,0,80,4491600,0,0,0,0,0,1,0,0,0,0,0,0,0,'Admiral Hatchet - Out of Combat - Run Script'),
(4491600,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Admiral Hatchet - On Script - Say Line 0'),
(4491600,9,1,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,19,44917,10,0,0,0,0,0,'Admiral Hatchet - On Script - Say Line 0 (Warlord Torok)'),
(4491600,9,2,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Admiral Hatchet - On Script - Say Line 1'),
(4491600,9,3,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,44917,10,0,0,0,0,0,'Admiral Hatchet - On Script - Say Line 1 (Warlord Torok)');

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (44629,44640,44882,44883,44884,44914,44942,44951,44958,44959,44960,44961,44962,44963,44964,44965,44989,44990,44996,45051);
DELETE FROM `creature_text` WHERE `CreatureID` IN (44365,44916,44917) AND `GroupID`<20;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(44365,0,0,'Where is that ogre-headed buffoon?',12,1,100,6,0,20459,44695,0,'Lady Sylvanas Windrunner - The Warchief Cometh, waiting'),
(44365,1,0,'Ah, speak of the devil...',12,1,100,1,0,20460,44696,0,'Lady Sylvanas Windrunner - The Warchief Cometh, Garrosh arrives'),
(44365,2,0,'Warchief, so glad you could make it.',12,1,100,1,0,20461,44701,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,3,0,'With the death of the Lich King, many of the more intelligent Scourge became... unemployed. Those ''fiends,'' as you so delicately put it, are called val''kyr. They are under my command now...',12,1,100,0,0,20462,44702,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,4,0,'...and they are part of the reason that I asked to see you.',12,1,100,1,0,20463,44703,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,5,0,'Very well, Warchief. I have solved the plight of the Forsaken!',12,1,100,5,0,20464,44705,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,6,0,'As a race, we Forsaken are unable to procreate.',12,1,100,274,0,20465,44706,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,7,0,'With the aid of the val''kyr, we are now able to take the corpses of the fallen and create new Forsaken.',12,1,100,0,0,20466,44707,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,8,0,'Agatha, show the Warchief!',12,1,100,22,0,20467,44709,0,'Lady Sylvanas Windrunner - The Warchief Cometh, order to Agatha'),
(44365,9,0,'Warchief, without these new Forsaken my people would die out... Our hold upon Gilneas and northern Lordaeron would crumble.',12,1,100,0,0,20468,44715,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44365,10,0,'Isn''t it obvious, Warchief? I serve the Horde.',12,1,100,66,0,20469,44718,0,'Lady Sylvanas Windrunner - The Warchief Cometh'),
(44629,0,0,'This better be important, Sylvanas. You know how I detest this place and its foul stench. Why have you called for me?',12,1,100,0,0,20496,44699,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,1,0,'And more importantly, what are those Scourge fiends doing here?',12,1,100,0,0,20497,44700,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,2,0,'Get on with it, Sylvanas.',12,1,100,1,0,20498,44704,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,3,0,'What you have done here, Sylvanas... it goes against the laws of nature. Disgusting is the only word I have to describe it.',12,1,100,0,0,20499,44714,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,4,0,'Have you given any thought to what this means, Sylvanas?',12,1,100,6,0,20500,44716,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,5,0,'What difference is there between you and the Lich King now?',12,1,100,6,0,20501,44717,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,6,0,'Watch your clever mouth, bitch.',12,1,100,397,0,20502,44719,0,'Garrosh Hellscream - The Warchief Cometh'),
(44629,7,0,'Cromush, you stay behind and make sure the Banshee Queen is well "guarded." I will be expecting a full report when next we meet.',12,1,100,0,0,20503,44720,0,'Garrosh Hellscream - The Warchief Cometh, order to Cromush'),
(44629,8,0,'Remember, Sylvanas, eventually we all have to stand before our maker and face judgment. Your day may come sooner than others''....',12,1,100,0,0,20504,44721,0,'Garrosh Hellscream - The Warchief Cometh, farewell'),
(44640,0,0,'ABBERATION!',14,1,100,5,0,0,44713,0,'High Warlord Cromush - The Warchief Cometh, sees the raised dead'),
(44882,0,0,'We haven''t got much time. Crowley will be arriving shortly. Let''s go!',12,0,100,5,0,0,44951,0,'Deathstalker Rane Yorick - Waiting to Exsanguinate, start'),
(44882,1,0,'This way, $n. We will take them by surprise.',12,0,100,457,0,0,45193,0,'Deathstalker Rane Yorick - Waiting to Exsanguinate, leads the way'),
(44882,2,0,'THERE! Hide in the armoire! I''ll hide in the shadows next to you.',12,0,100,25,0,0,44955,0,'Deathstalker Rane Yorick - Waiting to Exsanguinate, hide'),
(44882,3,0,'I live... and die... for the Banshee Queen.',12,0,100,0,0,0,44971,0,'Deathstalker Rane Yorick - Waiting to Exsanguinate, last words'),
(44883,0,0,'Have you given any more thought to my proposal, Ivar?',12,0,100,6,0,0,44957,0,'Lord Darius Crowley - Waiting to Exsanguinate'),
(44883,1,0,'If we''re to win this war we will need your help. Our packs must unite! The Forsaken will destroy us otherwise.',12,0,100,396,0,0,44960,0,'Lord Darius Crowley - Waiting to Exsanguinate'),
(44883,2,0,'You are the alpha male, Ivar. The rest of the ferals in Silverpine will do as you command.',12,0,100,397,0,0,44961,0,'Lord Darius Crowley - Waiting to Exsanguinate'),
(44883,3,0,'But...',12,0,100,1,0,0,44963,0,'Lord Darius Crowley - Waiting to Exsanguinate'),
(44883,4,0,'So you will help?',12,0,100,6,0,0,44965,0,'Lord Darius Crowley - Waiting to Exsanguinate'),
(44884,0,0,'Why trust you now, Crowley? You abandoned us. Left us to die.',12,0,100,6,0,0,44959,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,1,0,'I don''t care about your war, Crowley.',12,0,100,274,0,0,44962,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,2,0,'I have seen firsthand what the Forsaken are capable of doing. It is true. They hunt us... slaughter the defenseless.',12,0,100,1,0,0,44964,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,3,0,'Aye, I will gather my pack... we...',12,0,100,1,0,0,44966,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,4,0,'%s sniffs at the air.',16,0,100,479,0,0,44967,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,5,0,'It would appear that we are being watched, Crowley. You have grown soft... Likely Greymane''s fault.',12,0,100,1,0,0,44968,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,6,0,'Treacherous little pup!',12,0,100,15,0,0,44969,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate, finds Yorick'),
(44884,7,0,'What say you now, spy?',12,0,100,0,0,0,44970,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,8,0,'I was hoping you''d say that...',12,0,100,0,0,0,44972,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44884,9,0,'I will prepare the pack. It will take some time to gather them all, but we will join... for now.',12,0,100,1,0,0,44973,0,'Packleader Ivar Bloodfang - Waiting to Exsanguinate'),
(44914,0,0,'Where to going, captain?',12,0,100,66,0,0,44990,0,'Orc Sea Pup - Steel Thunder, start'),
(44914,1,0,'Dis not so bad. Maybe little heavy, but me ok.',12,1,7.69,0,0,0,44991,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,1,'OOF! Maybe trow little softer, captain?',12,1,7.69,0,0,0,44992,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,2,'Heavy... no can see notin.',12,1,7.69,0,0,0,44993,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,3,'Maybe captain carry one box too?',12,1,7.69,0,0,0,44994,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,4,'Ugh... dese boxes too heavy. Dey might fall!',12,1,7.69,0,0,0,44995,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,5,'Dis giving me a hernia. Captain, what is hernia?',12,1,7.69,0,0,0,44997,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,6,'ME NO SIGN UP FOR DIS! WAIT! Yes, me did sign up for dis.',12,1,7.69,0,0,0,44998,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,7,'Please, captain, I can put box down?',12,1,7.69,0,0,0,44999,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,8,'CAN NO SEE! WHERE TO GO!? WHAT DOING?!',12,1,7.69,0,0,0,45000,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,9,'Please... Kill... Me...',12,1,7.69,0,0,0,45001,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,10,'Dis hurt so bad. Like da time poop came out sideways.',12,1,7.69,0,0,0,45002,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,11,'NO MORE! DIS IS MAXI... MAXIMO... ME... DIS TOO MUCH!',12,1,7.69,0,0,0,45003,0,'Orc Sea Pup - Steel Thunder, crate'),
(44914,1,12,'Where to put? Dey falling! HELP!',12,1,7.69,0,0,0,45025,0,'Orc Sea Pup - Steel Thunder, crate'),
(44916,0,0,'Who''s not drunk, Torok?',12,1,100,0,0,0,45018,0,'Admiral Hatchet - talk with Torok'),
(44916,1,0,'Yes.',12,1,100,0,0,0,45020,0,'Admiral Hatchet - talk with Torok'),
(44917,0,0,'Including me?',12,1,100,6,0,0,45019,0,'Warlord Torok - talk with Hatchet'),
(44917,1,0,'<hic!> Well... Let''s see... By my count, nobody. The whole crew''s drunk out of their gourds, admiral... ''cept the sea pups... <hic!>',12,1,100,0,0,0,45021,0,'Warlord Torok - talk with Hatchet'),
(44942,0,0,'Welcome to the party, $g pal:lady;!',12,1,25,5,0,0,45077,0,'Orc Sea Dog - Lost in the Darkness, freed'),
(44942,0,1,'Thank you, friend. Let''s kill us some overgrown... spiders. Sounded better in my head.',12,1,25,5,0,0,45078,0,'Orc Sea Dog - Lost in the Darkness, freed'),
(44942,0,2,'We gotta find the matriarch of this operation and end her!',12,1,25,5,0,0,45079,0,'Orc Sea Dog - Lost in the Darkness, freed'),
(44942,0,3,'I need a drink!',12,1,25,5,0,0,45080,0,'Orc Sea Dog - Lost in the Darkness, freed'),
(44951,0,0,'Your soul is mine.',12,0,16.67,457,0,0,45087,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,0,1,'Rise, Forsaken!',12,0,16.67,457,0,0,45088,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,0,2,'You serve the Banshee Queen now, mortal.',12,0,16.67,457,0,0,45089,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,0,3,'Death is only the beginning.',12,0,16.67,457,0,0,45090,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,0,4,'Bow before your new master!',12,0,16.67,0,0,0,45114,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,0,5,'Rise and destroy our enemies!',12,0,16.67,0,0,0,45115,0,'Agatha - Rise, Forsaken, raises a human'),
(44951,1,0,'Waste no time, $n. We mustn''t keep the Banshee Queen waiting.',12,0,12.5,0,0,0,45092,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,1,'Different master, same insatiable thirst for power.',12,0,12.5,0,0,0,45093,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,2,'I sense doom in your future, $n.',12,0,12.5,0,0,0,45094,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,3,'The warmth of this place sickens me.',12,0,12.5,0,0,0,45095,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,4,'I long for the frozen wastes of Northrend.',12,0,12.5,0,0,0,45096,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,5,'Do you feel it, $n? The darkness surrounds us.',12,0,12.5,0,0,0,45097,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,6,'Life is meaningless. It is in the afterlife that we are truly tested.',12,0,12.5,0,0,0,45098,0,'Agatha - Rise, Forsaken, on the way'),
(44951,1,7,'Through me the Banshee Queen sees all...',12,0,12.5,0,0,0,45099,0,'Agatha - Rise, Forsaken, on the way'),
(44951,2,0,'Run...',12,0,100,457,0,0,45184,0,'Agatha - No Escape'),
(44951,3,0,'RUN!',14,0,100,457,0,0,45185,0,'Agatha - No Escape'),
(44989,0,0,'The Forsaken have broken through your defenses, magistrate.',12,0,100,396,0,0,45161,0,'Lord Darius Crowley - No Escape'),
(44989,1,0,'You are out of time.',12,0,100,274,0,0,45162,0,'Lord Darius Crowley - No Escape'),
(44989,2,0,'A decision must be made!',12,0,100,5,0,0,45163,0,'Lord Darius Crowley - No Escape'),
(44989,3,0,'Die in battle and be raised as a servant of the Forsaken or...',12,0,100,396,0,0,45164,0,'Lord Darius Crowley - No Escape'),
(44989,4,0,'Help us destroy the Forsaken and retake Lordaeron for the Alliance!',12,0,100,5,0,0,45166,0,'Lord Darius Crowley - No Escape'),
(44990,0,0,'Drink in my blood and be reborn as worgen, immune to the depravity of the Forsaken.$B',12,0,100,396,0,0,45165,0,'Packleader Ivar Bloodfang - No Escape'),
(44996,0,0,'We would rather die than be turned into worgen, but seeing as how even death provides no relief from the atrocities of this war...',12,0,100,1,0,0,45167,0,'Magistrate Henry Maleb - No Escape'),
(44996,1,0,'We choose vengeance!',14,0,100,5,0,0,45168,0,'Magistrate Henry Maleb - No Escape'),
(44958,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44958,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44959,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44960,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44961,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44962,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44963,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44964,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,0,'I am Forsaken.',12,1,14.29,66,0,0,45106,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,1,'For the glory of the Dark Lady!',12,1,14.29,15,0,0,45107,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,2,'Wha... What has happened?',12,1,14.29,6,0,0,45108,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,3,'I am eternal... I am death.',12,1,14.29,273,0,0,45109,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,4,'At your command.',12,1,14.29,66,0,0,45110,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,5,'I LIVE!',12,1,14.29,15,0,0,45111,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(44965,0,6,'What have you done to me!?',12,1,14.29,5,0,0,45112,0,'Forsaken Trooper - Rise, Forsaken, raised'),
(45051,0,0,'I have not always been the Banshee Queen, $n.',12,0,100,274,0,20470,45201,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,1,0,'And my people have not always been the Forsaken.',12,0,100,396,0,20471,45202,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,2,0,'Long ago this land comprised the northern kingdoms of Lordaeron, ruled by King Terenas Menethil.',12,0,100,396,0,20472,45203,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,3,0,'Terenas had a son named Arthas.',12,0,100,396,0,20473,45204,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,4,0,'Arthas... even saying his name makes my body quiver in rage.',12,0,100,396,0,20474,45205,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,5,0,'This man-child, Arthas, took for himself a cursed blade known as Frostmourne.',12,0,100,396,0,20475,45206,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,6,0,'Through Frostmourne, Arthas killed his own father and razed this land along with every living creature in it!',12,0,100,396,0,20476,45207,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,7,0,'My own death came at the hands of Arthas when he and his armies sacked my homeland, Quel''Thalas, and murdered my people.',12,0,100,1,0,20477,45208,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,8,0,'In his vast cruelty, Arthas severed my spirit from my body and raised me as a banshee to serve in his Scourge army.',12,0,100,1,0,20478,45209,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,9,0,'A similar fate befell all that would die to the Scourge war machine.',12,0,100,5,0,20479,45210,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,10,0,'In death, they were reborn as mindless undead.',12,0,100,1,0,20480,45217,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,11,0,'But Arthas was not invincible! With each passing day his power waned - his grip over the will of the damned loosening.',12,0,100,5,0,20481,45218,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,12,0,'It was when Arthas was at his weakest that I struck!',12,0,100,1,0,20482,45219,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,13,0,'And though the hour of his atonement had come, the worm managed to escape his fate, returning to the frozen wastes of Northrend.',12,0,100,1,0,20483,45220,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,14,0,'With Arthas gone, so too was the control he held over the undead masses of Lordaeron. After recovering my body, I freed the remaining Scourge that were left behind.',12,0,100,1,0,20484,45221,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,15,0,'From the cruelty and mercilessness of Arthas, the man who would be the Lich King, the Forsaken were born.',12,0,100,1,0,20485,45222,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,16,0,'Our goal... Our sole purpose was to destroy the Lich King. We threw our lot in with the Horde and began our journey towards redemption.',12,0,100,1,0,20486,45223,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,17,0,'Now the Lich King is dead and we have returned. ',12,0,100,1,0,20487,45224,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,18,0,'The people who called this land their home in life, do so in death as well.',12,0,100,1,0,20488,45225,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,19,0,'But the Alliance does not recognize our rights. They claim this land is their own while attempting to invalidate the claims of the founders of this kingdom.',12,0,100,1,0,20489,45226,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,20,0,'I will never allow it... Never!',12,0,100,274,0,20490,45227,0,'Lady Sylvanas Windrunner - Lordaeron'),
(45051,21,0,'Lordaeron belongs to the Forsaken - always and forever.$B',12,0,100,5,0,20491,45228,0,'Lady Sylvanas Windrunner - Lordaeron');
