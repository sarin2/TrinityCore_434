-- The story before Zul'Gurub (patch 4.1) in Northern Stranglethorn and the Cape of Stranglethorn, both sides.
-- Bwemba's Spirit, Fort Livingston / Bambala, Nesingwary, Grent Direhammer, Rebel Camp / Grom'gol,
-- the Digsite / Hardwrench Hideaway and Vol'jin in Booty Bay. The events, persons, spells and texts exist in the
-- client and in the templates, but nobody was placed and nothing was scripted.
-- "ESTIMATE" marks what is not in the data and was chosen: exact places, numbers of attackers, times.

-- ---------------------------------------------------------------------------------------------------------------
-- 1. Order of the quests
-- ---------------------------------------------------------------------------------------------------------------
-- The two introductions (29157, 29158) were optional, and nobody hands out 29158, so the Alliance could never begin.
UPDATE quest_template_addon SET PrevQuestID=0 WHERE ID IN (29100,29219);
-- The way to Fort Livingston and Bambala belongs to Bwemba's Spirit, which stays in the log during the whole story.
UPDATE quest_template_addon SET PrevQuestID=-29100 WHERE ID=29102;
UPDATE quest_template_addon SET PrevQuestID=-29219 WHERE ID=29220;
UPDATE quest_template_addon SET PrevQuestID=29103 WHERE ID=29104;
UPDATE quest_template_addon SET PrevQuestID=29104 WHERE ID=29105;
UPDATE quest_template_addon SET PrevQuestID=29115 WHERE ID=29118;
UPDATE quest_template_addon SET PrevQuestID=29121 WHERE ID=29124;
UPDATE quest_template_addon SET PrevQuestID=29131 WHERE ID=29133;
UPDATE quest_template_addon SET PrevQuestID=29151 WHERE ID=29152;
UPDATE quest_template_addon SET PrevQuestID=29221 WHERE ID=29222;
UPDATE quest_template_addon SET PrevQuestID=29222 WHERE ID=29223;
UPDATE quest_template_addon SET PrevQuestID=29227 WHERE ID=29229;
UPDATE quest_template_addon SET PrevQuestID=29232 WHERE ID=29233;
UPDATE quest_template_addon SET PrevQuestID=29235 WHERE ID=29236;
UPDATE quest_template_addon SET PrevQuestID=29238 WHERE ID=29250;
-- The panther cub gives its quest itself, nobody had it.
-- The Livingston Marshal, Kil'karil and Hemet Nesingwary only talk in this story: the regular persons do it (their doubles 52281, 52980
-- and 52294 are not placed), so the inn, the shop and all other quests stay. The doubles of Lieutenant Doren and Commander Aggro'gosh
-- are needed for the attack that only this phase sees, they also hold the other quests of the regular persons.
DELETE FROM creature_queststarter WHERE (id=44019 AND quest IN (29103,29105)) OR (id=42813 AND quest IN (29221,29223)) OR (id=715 AND quest IN (29114,29226)) OR (id=52410 AND quest IN (26735,26736,26737)) OR (id=52996 AND quest IN (26278,26279,26280,26281)) OR (id=52374 AND quest IN (29267,29268));
INSERT INTO creature_queststarter (id,quest) VALUES (44019,29103),(44019,29105),(42813,29221),(42813,29223),(715,29114),(715,29226),(52410,26735),(52410,26736),(52410,26737),(52996,26278),(52996,26279),(52996,26280),(52996,26281),(52374,29267),(52374,29268);
DELETE FROM creature_questender WHERE (id=44019 AND quest IN (29102,29103)) OR (id=42813 AND quest IN (29220,29221)) OR (id=715 AND quest IN (29105,29223)) OR (id=52410 AND quest IN (26735,26736,26737,26838,28699)) OR (id=52996 AND quest IN (26278,26279,26280,26281,26417,28688));
INSERT INTO creature_questender (id,quest) VALUES (44019,29102),(44019,29103),(42813,29220),(42813,29221),(715,29105),(715,29223),(52410,26735),(52410,26736),(52410,26737),(52410,26838),(52410,28699),(52996,26278),(52996,26279),(52996,26280),(52996,26281),(52996,26417),(52996,28688);

-- ---------------------------------------------------------------------------------------------------------------
-- 2. The troubled Stranglethorn: phase 424 while Bwemba's Spirit is in the log
-- ---------------------------------------------------------------------------------------------------------------
-- 165 Grent waits near the road, 166 Grent in the lair, 167 the dirt mound and the flares, 260 his grave, 168 a healed zombie who
-- remembers, 261 the zombies, 259 Vol'jin in Booty Bay. Only 424 is known from the client, the others are free phases (ESTIMATE).
-- The default phase stays active beside them, so the regular persons with their shops, flights and quests stay as well. The row for it
-- counts only during the story: without it everybody would keep the default phase in quests that show another world (See Raptor, Be Raptor).
DELETE FROM phase_area WHERE (AreaId=33 AND PhaseId IN (165,166,167,169,260,424)) OR (AreaId=5287 AND PhaseId IN (168,169,261,424)) OR (AreaId=35 AND PhaseId=259);
INSERT INTO phase_area (AreaId,PhaseId,Comment) VALUES
(33,169,"Northern Stranglethorn - Default phase"),
(33,424,"Northern Stranglethorn - before Zul'Gurub"),
(33,165,"Northern Stranglethorn - Grent Direhammer waits"),
(33,166,"Northern Stranglethorn - Grent Direhammer in Mauti's lair"),
(33,167,"Northern Stranglethorn - dirt mound and flares of Grent Direhammer"),
(5287,169,"The Cape of Stranglethorn - Default phase"),
(5287,424,"The Cape of Stranglethorn - before Zul'Gurub"),
(33,260,"Northern Stranglethorn - grave of Grent Direhammer"),
(5287,168,"The Cape of Stranglethorn - healed zombie remembers"),
(5287,261,"The Cape of Stranglethorn - zombies in the Digsite and in Hardwrench Hideaway"),
(35,259,"Booty Bay - Vol'jin with Baron Revilgaz");

-- ---------------------------------------------------------------------------------------------------------------
-- 3. Bwemba's spirit and Grent follow the player
-- ---------------------------------------------------------------------------------------------------------------
-- Bwemba (96591) comes in both zones while Bwemba's Spirit is in the log, Grent (96751) during The Hunter's Revenge.
DELETE FROM spell_area WHERE spell IN (96591,96751) AND area IN (33,5287);
INSERT INTO spell_area (spell,area,quest_start,quest_end,aura_spell,racemask,gender,flags,quest_start_status,quest_end_status) VALUES
(96591,33,29100,0,0,0,2,3,10,0),(96591,5287,29100,0,0,0,2,3,10,0),
(96591,33,29219,0,0,0,2,3,10,0),(96591,5287,29219,0,0,0,2,3,10,0),
(96751,33,29115,0,0,0,2,3,8,0),(96751,33,29227,0,0,0,2,3,8,0);
-- The panther cub beside Grent hides behind an invisibility that nobody could see through (98361 shows it, the reward
-- spell of Some Good Will Come takes it away again): visible from the visit to the dying Grent until it is taken along.
-- It asks for help after Grent has got his boots.
DELETE FROM spell_area WHERE spell=98361 AND area=33;
INSERT INTO spell_area (spell,area,quest_start,quest_end,aura_spell,racemask,gender,flags,quest_start_status,quest_end_status) VALUES
(98361,33,29213,29267,0,0,2,3,74,11),(98361,33,29231,29268,0,0,2,3,74,11);
UPDATE quest_template_addon SET PrevQuestID=29121 WHERE ID=29267;
UPDATE quest_template_addon SET PrevQuestID=29232 WHERE ID=29268;
-- The auras are not saved at logout: they are cast anew at the next login and bring the companion back.
DELETE FROM spell_custom_attr WHERE entry IN (96591,96751);
INSERT INTO spell_custom_attr (entry,attributes) VALUES (96591,16777216),(96751,16777216);
-- The bonfires, the sacks and the boots cast their spell on the player who uses them, but their own model stands in
-- the line of sight, so the cast failed from every side. The call that sends an older Bwemba away (97585) looks from the
-- ground below the player and reached nobody, so a second Bwemba stayed after a quick way out of the zone and back.
DELETE FROM disables WHERE sourceType=0 AND entry IN (96915,97365,97585,97739);
INSERT INTO disables (sourceType,entry,flags,params_0,params_1,comment) VALUES
(0,96915,64,'','',"Ignore LOS for Create Direhammer's Boots"),
(0,97365,64,'','','Ignore LOS for Summon Venoxis, Force Cast (Bonfire)'),
(0,97585,64,'','',"Ignore LOS for Bwemba's talk (sends an older spirit away)"),
(0,97739,64,'','','Ignore LOS for Summon Zanzil, Force Cast (Grain Sack, Sack of Spices)');

-- ---------------------------------------------------------------------------------------------------------------
-- 4. Persons
-- ---------------------------------------------------------------------------------------------------------------
UPDATE creature_template SET AIName='SmartAI',ScriptName='' WHERE entry IN (52234,52225,52978,52301,52390,52864,52411,52315,52313,52372,52410,52996,52406,53165,53166,53126,52753,53008,52604,53011,52870,53016,52911,52762,52767);
-- Persons of the story and pictures of the priests cannot be attacked.
UPDATE creature_template SET unit_flags=unit_flags|768 WHERE entry IN (52225,52234,52301,52313,52315,52346,52349,52371,52390,52410,52411,52646,52753,52762,52767,52864,52870,52911,52978,52996,53008,53016,53078,53180);
UPDATE creature_template SET unit_flags=unit_flags|33554432 WHERE entry IN (52349,52762,52911);
UPDATE creature_template SET flags_extra=flags_extra|128 WHERE entry IN (52762,52911);
-- A turned zombie counts through the credit of the quest, also for the group and for kills by pets.
UPDATE creature_template SET KillCredit1=52623 WHERE entry IN (52604,53011);
-- ESTIMATE: the templates of the defenders hold level 1, they fight against level 85.
UPDATE creature_template SET minlevel=85,maxlevel=85 WHERE entry IN (52404,53000);
-- The doubles of the flight masters and commanders belong to the same side as the regular persons (the templates say friendly to all).
UPDATE creature_template SET faction=12 WHERE entry IN (52410,52646,52753);
UPDATE creature_template SET faction=29 WHERE entry IN (52996,53008);
-- Thysta offers the flight as James Stillair does.
-- So does Colin Swifthammer: without the gossip flag the server does not answer when he is spoken to.
UPDATE creature_template SET npcflag=npcflag|1 WHERE entry IN (52646,53008);
-- Bwemba is a floating spirit.
DELETE FROM creature_template_movement WHERE CreatureId=52234;
INSERT INTO creature_template_movement (CreatureId,HoverInitiallyEnabled,GravityInitiallyDisabled,Random,InteractionPauseTimer) VALUES (52234,0,1,0,NULL);
-- Looks: spirit and floating (97625, 98145), poisoned and on the knees (96572), glowing eyes (97626), lying (stand state).
UPDATE creature_template_addon SET StandState=0,emote=0,auras='97625 98145' WHERE entry=52234;
UPDATE creature_template_addon SET StandState=8,emote=0,auras='96572' WHERE entry=52225;
UPDATE creature_template_addon SET StandState=8,emote=0,auras='96572' WHERE entry=52978;
UPDATE creature_template_addon SET StandState=7,emote=0,auras=NULL WHERE entry=52349;
UPDATE creature_template_addon SET StandState=3,emote=0,auras=NULL WHERE entry=52371;
UPDATE creature_template_addon SET StandState=0,emote=0,auras='97626' WHERE entry=52313;
UPDATE creature_template_addon SET StandState=0,emote=0,auras='97626' WHERE entry=52372;
UPDATE creature_template_addon SET StandState=0,emote=333,auras=NULL WHERE entry=52404;
UPDATE creature_template_addon SET StandState=0,emote=333,auras=NULL WHERE entry=53000;

-- Texts (all from the client data)
DELETE FROM creature_text WHERE CreatureID IN (52225,52234,52301,52315,52390,52411,52753,52767,52864,52870,52978,53008,53016);
INSERT INTO creature_text (CreatureID,GroupID,ID,Text,Type,Language,Probability,Emote,Duration,Sound,SoundType,BroadcastTextId,TextRange,comment)
SELECT n.c,n.g,n.i,IF(COALESCE(b.Text,'')='',b.Text1,b.Text),n.t,0,100,b.EmoteID1,0,b.SoundEntriesID,0,b.ID,n.r,n.m FROM broadcast_text b JOIN (
SELECT 52234 c,0 g,0 i,12 t,51575 b,5 r,"Bwemba" m UNION ALL
SELECT 52234,1,0,12,51576,5,"Bwemba" UNION ALL
SELECT 52234,2,0,12,51578,5,"Bwemba" UNION ALL
SELECT 52234,3,0,12,51580,5,"Bwemba" UNION ALL
SELECT 52234,4,0,12,51581,5,"Bwemba" UNION ALL
SELECT 52234,5,0,12,51406,5,"Bwemba" UNION ALL
SELECT 52234,6,0,12,51407,5,"Bwemba" UNION ALL
SELECT 52234,7,0,12,51408,5,"Bwemba" UNION ALL
SELECT 52234,8,0,12,51479,5,"Bwemba" UNION ALL
SELECT 52234,8,1,12,51480,5,"Bwemba" UNION ALL
SELECT 52234,9,0,12,51409,5,"Bwemba" UNION ALL
SELECT 52234,10,0,12,51410,5,"Bwemba" UNION ALL
SELECT 52234,11,0,12,51880,5,"Bwemba" UNION ALL
SELECT 52234,11,1,12,51881,5,"Bwemba" UNION ALL
SELECT 52234,12,0,12,51400,5,"Bwemba" UNION ALL
SELECT 52234,13,0,12,51540,5,"Bwemba" UNION ALL
SELECT 52234,14,0,12,51394,5,"Bwemba" UNION ALL
SELECT 52234,15,0,12,51395,5,"Bwemba" UNION ALL
SELECT 52234,16,0,12,51396,5,"Bwemba" UNION ALL
SELECT 52234,17,0,12,51364,5,"Bwemba" UNION ALL
SELECT 52234,18,0,12,51366,5,"Bwemba" UNION ALL
SELECT 52234,19,0,12,51610,5,"Bwemba" UNION ALL
SELECT 52234,20,0,12,51476,5,"Bwemba" UNION ALL
SELECT 52234,20,1,12,51477,5,"Bwemba" UNION ALL
SELECT 52234,20,2,12,51478,5,"Bwemba" UNION ALL
SELECT 52234,21,0,12,51399,5,"Bwemba" UNION ALL
SELECT 52234,21,1,12,51879,5,"Bwemba" UNION ALL
SELECT 52234,22,0,12,51877,5,"Bwemba" UNION ALL
SELECT 52234,22,1,12,51878,5,"Bwemba" UNION ALL
SELECT 52225,0,0,12,50960,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,1,12,50961,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,2,12,50962,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,3,12,50963,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,4,12,50964,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,5,12,50965,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52225,0,6,12,50966,0,"Fort Livingston Adventurer" UNION ALL
SELECT 52978,0,0,12,51863,0,"Injured Bambala Headhunter" UNION ALL
SELECT 52978,0,1,12,51864,0,"Injured Bambala Headhunter" UNION ALL
SELECT 52978,0,2,12,51865,0,"Injured Bambala Headhunter" UNION ALL
SELECT 52978,0,3,12,51866,0,"Injured Bambala Headhunter" UNION ALL
SELECT 52978,0,4,12,51867,0,"Injured Bambala Headhunter" UNION ALL
SELECT 52301,0,0,12,50986,5,"High Priest Venoxis" UNION ALL
SELECT 52301,1,0,12,50987,5,"High Priest Venoxis" UNION ALL
SELECT 52301,2,0,12,50988,5,"High Priest Venoxis" UNION ALL
SELECT 52390,0,0,12,51224,5,"High Priestess Kilnara" UNION ALL
SELECT 52390,1,0,12,51225,5,"High Priestess Kilnara" UNION ALL
SELECT 52864,0,0,12,51488,5,"Zanzil" UNION ALL
SELECT 52864,1,0,12,51489,5,"Zanzil" UNION ALL
SELECT 52411,0,0,12,51241,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,1,0,12,51242,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,2,0,12,51243,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,3,0,12,51244,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,4,0,12,51245,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,5,0,12,51246,0,"Bloodlord Mandokir" UNION ALL
SELECT 52411,6,0,12,51247,0,"Bloodlord Mandokir" UNION ALL
SELECT 52315,0,0,12,51038,5,"Grent Direhammer" UNION ALL
SELECT 52315,1,0,12,51039,5,"Grent Direhammer" UNION ALL
SELECT 52315,2,0,14,51007,5,"Grent Direhammer" UNION ALL
SELECT 52753,0,0,12,51733,0,"James Stillair" UNION ALL
SELECT 53008,0,0,12,51733,0,"Thysta" UNION ALL
SELECT 52870,0,0,12,51318,0,"Digsite Zombie Survivor" UNION ALL
SELECT 52870,0,1,12,51320,0,"Digsite Zombie Survivor" UNION ALL
SELECT 52870,0,2,12,51321,0,"Digsite Zombie Survivor" UNION ALL
SELECT 52870,0,3,12,51322,0,"Digsite Zombie Survivor" UNION ALL
SELECT 52870,0,4,12,51323,0,"Digsite Zombie Survivor" UNION ALL
SELECT 52870,0,5,12,51324,0,"Digsite Zombie Survivor" UNION ALL
SELECT 53016,0,0,12,51318,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 53016,0,1,12,51320,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 53016,0,2,12,51321,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 53016,0,3,12,51322,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 53016,0,4,12,51323,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 53016,0,5,12,51324,0,"Hardwrench Zombie Survivor" UNION ALL
SELECT 52767,0,0,12,51398,0,"Vol'jin" UNION ALL
SELECT 52767,1,0,12,51404,0,"Vol'jin" UNION ALL
SELECT 52767,2,0,12,51402,0,"Vol'jin" UNION ALL
SELECT 52767,3,0,12,51403,0,"Vol'jin" UNION ALL
SELECT 52767,4,0,12,51405,0,"Vol'jin") n ON n.b=b.ID;

-- Menus of Bwemba, James Stillair and Thysta (the menu of Thysta is not known: own number, text of Stillair)
DELETE FROM gossip_menu WHERE MenuID=53008;
INSERT INTO gossip_menu (MenuID,TextID,VerifiedBuild) VALUES (53008,17972,0);
DELETE FROM creature_template_gossip WHERE CreatureID=53008;
INSERT INTO creature_template_gossip (CreatureID,MenuID) VALUES (53008,53008);
DELETE FROM gossip_menu_option WHERE (MenuID=12745 AND OptionID IN (0,1)) OR (MenuID IN (12783,53008) AND OptionID IN (0,1));
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcflag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT n.m,n.o,0,b.Text,b.ID,1,1,0,0,0,0,'',0,0 FROM broadcast_text b JOIN (
SELECT 12745 m,0 o,50951 b UNION ALL SELECT 12745,1,51363 UNION ALL SELECT 12783,0,51386 UNION ALL SELECT 53008,0,51628) n ON n.b=b.ID;
-- A menu with an own option loses the standard ones: the usual flights of James Stillair and Thysta (text as for other flight masters)
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcflag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT n.m,1,2,b.Text,b.ID,4,8192,0,0,0,0,'',0,0 FROM broadcast_text b JOIN (SELECT 12783 m UNION ALL SELECT 53008) n WHERE b.ID=12271;

-- ---------------------------------------------------------------------------------------------------------------
-- 5. Events
-- ---------------------------------------------------------------------------------------------------------------
-- A companion asks every 3 seconds whether the player is still there (91590, needs the aura of the story) and near
-- (53364, 45 yards). It appears beside a player who is far ahead and leaves when he has left, logged out or finished.
DELETE FROM smart_scripts WHERE source_type=0 AND entryorguid IN (52225,52234,52301,52313,52315,52372,52390,52406,52410,52411,52604,52753,52762,52767,52864,52870,52911,52978,52996,53008,53011,53016,53126,53165,53166);
DELETE FROM smart_scripts WHERE source_type=9 AND entryorguid IN (5223400,5223401,5223402,5223403,5223404,5230100,5231500,5239000,5241000,5241100,5276700,5276701,5286400,5299600);
INSERT INTO smart_scripts (entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags,event_param1,event_param2,event_param3,event_param4,event_param5,action_type,action_param1,action_param2,action_param3,action_param4,action_param5,action_param6,target_type,target_param1,target_param2,target_param3,target_x,target_y,target_z,target_o,comment) VALUES
(52234,0,0,1,54,0,100,0,0,0,0,0,0,29,3,140,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - summoned - follows the player"),
(52234,0,1,2,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - summoned - stays awake when the player flies far ahead"),
(52234,0,2,0,61,0,100,0,0,0,0,0,0,86,97585,2,23,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - summoned - an older spirit of the same player leaves"),
(52234,0,3,0,60,0,100,1,1000,1000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - after 1 s - phase 1"),
(52234,0,4,0,8,1,100,0,97585,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - phase 1 - a new spirit has come - leaves"),
(52234,0,5,6,60,0,100,0,3000,3000,3000,3000,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - every 3 s - count for the presence of the player"),
(52234,0,6,7,61,0,100,0,0,0,0,0,0,63,2,1,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - every 3 s - count for the distance to the player"),
(52234,0,7,8,61,0,100,0,0,0,0,0,0,86,91590,2,23,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - every 3 s - sign of the player (needs his aura)"),
(52234,0,8,0,61,0,100,0,0,0,0,0,0,86,53364,2,23,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - every 3 s - sign of the player within 45 yards"),
(52234,0,9,0,8,0,100,0,91590,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - player is there - count anew"),
(52234,0,10,0,8,0,100,0,53364,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - player is near - count anew"),
(52234,0,11,0,77,0,100,0,1,2,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - player is gone or the story is over - leaves"),
(52234,0,12,13,77,0,100,0,2,2,0,0,0,11,102818,2,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - player is far away - appears beside the player"),
(52234,0,13,0,61,0,100,0,0,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - player is far away - count anew (he may still be flying)"),
(52234,0,14,15,62,0,100,0,12745,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"Bwemba - asked to heal - close the menu"),
(52234,0,15,16,61,0,100,0,0,0,0,0,0,5,51,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - asked to heal - cast emote"),
(52234,0,16,17,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,52225,15,0,0,0,0,0,"Bwemba - asked to heal - reaches the poisoned within 15 yards"),
(52234,0,17,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,11,52978,15,0,0,0,0,0,"Bwemba - asked to heal - reaches the poisoned within 15 yards"),
(52234,0,18,0,38,0,100,0,2,1,0,0,0,33,52307,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - somebody is healed - credit for Serpents and Poison"),
(52234,0,19,0,62,0,100,0,12745,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"Bwemba - asked about the serpents - close the menu"),
(52234,0,20,0,62,0,100,0,12745,1,0,0,0,80,5223400,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - asked about the serpents - answer (Fort Livingston)"),
(52234,0,21,0,62,0,100,0,12745,1,0,0,0,80,5223401,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - asked about the serpents - answer (Bambala)"),
(52234,0,22,0,8,0,100,1,91590,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - arrives at Fort Livingston - text"),
(52234,0,23,0,8,0,100,1,91590,0,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - arrives at Bambala - text"),
(52234,0,24,0,8,0,100,1,91590,0,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - arrives at Nesingwary's - text"),
(52234,0,25,0,8,0,100,1,91590,0,0,0,0,1,3,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - arrives at the Digsite - text"),
(52234,0,26,0,8,0,100,1,91590,0,0,0,0,1,4,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - arrives at Hardwrench Hideaway - text"),
(52234,0,27,0,8,0,100,0,91590,0,100000,160000,0,1,20,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - on the way - text about Venoxis"),
(52234,0,28,0,8,0,100,0,91590,0,100000,160000,0,1,22,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - on the way - text about the other emissary"),
(52234,0,29,0,8,0,100,0,91590,0,50000,80000,0,1,11,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - defence of the camp - text about Mandokir"),
(52234,0,30,0,8,0,100,0,91590,0,100000,160000,0,1,21,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - among the zombies - text"),
(52234,0,31,0,38,0,100,0,3,1,0,0,0,1,5,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Venoxis appears - text"),
(52234,0,32,0,38,0,100,0,3,2,0,0,0,1,6,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Venoxis is gone - text"),
(52234,0,33,0,38,0,100,0,4,1,0,0,0,80,5223402,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - Mauti is dead - looks at the body"),
(52234,0,34,0,38,0,100,0,4,2,0,0,0,80,5223403,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - Kilnara has spoken - answer"),
(52234,0,35,0,38,0,100,0,5,1,0,0,0,1,9,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Mandokir appears - text"),
(52234,0,36,0,38,0,100,0,5,2,0,0,0,1,10,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Mandokir has spoken - text"),
(52234,0,37,0,38,0,100,0,6,1,0,0,0,1,12,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Zanzil appears - text"),
(52234,0,38,0,38,0,100,0,6,2,0,0,0,1,13,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - Zanzil has spoken - text"),
(52234,0,39,0,8,0,100,1,91590,0,0,0,0,1,14,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - meets Vol'jin - text"),
(52234,0,40,0,8,0,100,1,91590,0,0,0,0,80,5223404,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - reports to Vol'jin"),
(5223400,9,0,0,0,0,100,0,0,0,0,0,0,1,17,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - asks the spirits"),
(5223400,9,1,0,0,0,100,0,5000,5000,0,0,0,1,18,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - bonfire in the camp"),
(5223401,9,0,0,0,0,100,0,0,0,0,0,0,1,17,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - asks the spirits"),
(5223401,9,1,0,0,0,100,0,5000,5000,0,0,0,1,19,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - bonfire at the serpent shrine"),
(5223402,9,0,0,0,0,100,0,1000,1000,0,0,0,5,16,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bwemba - bends over the body"),
(5223402,9,1,0,0,0,100,0,1500,1500,0,0,0,86,96933,34,23,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - High Priestess Kilnara appears"),
(5223402,9,2,0,0,0,100,0,500,500,0,0,0,33,52384,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - credit for Mauti"),
(5223402,9,3,0,0,0,100,0,2500,2500,0,0,0,86,96933,34,23,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - High Priestess Kilnara appears as soon as the player is near the body"),
(5223402,9,4,0,0,0,100,0,3000,3000,0,0,0,86,96933,34,23,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - High Priestess Kilnara appears as soon as the player is near the body"),
(5223402,9,5,0,0,0,100,0,3000,3000,0,0,0,86,96933,34,23,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - High Priestess Kilnara appears as soon as the player is near the body"),
(5223402,9,6,0,0,0,100,0,3000,3000,0,0,0,86,96933,34,23,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - High Priestess Kilnara appears as soon as the player is near the body"),
(5223403,9,0,0,0,0,100,0,1000,1000,0,0,0,1,7,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - recognizes Kilnara"),
(5223403,9,1,0,0,0,100,0,7000,7000,0,0,0,1,8,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - about Kilnara"),
(5223404,9,0,0,0,0,100,0,4000,4000,0,0,0,1,15,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - report"),
(5223404,9,1,0,0,0,100,0,6000,6000,0,0,0,1,16,0,0,0,0,0,23,0,0,0,0,0,0,0,"Bwemba - the source is Zul'Gurub"),
(52225,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - start - poisoned"),
(52225,0,1,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - returns - poisoned"),
(52225,0,2,3,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - healed"),
(52225,0,3,4,61,0,100,0,0,0,0,0,0,28,96572,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - the poison is gone"),
(52225,0,4,5,61,0,100,0,0,0,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - stands up"),
(52225,0,5,6,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,7,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - counts for the player"),
(52225,0,6,7,61,0,100,0,0,0,0,0,0,67,1,1200,1200,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - thanks soon"),
(52225,0,7,0,61,0,100,0,0,0,0,0,0,41,7000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - Bwemba heals - leaves"),
(52225,0,8,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Fort Livingston Adventurer - thanks"),
(52978,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - start - poisoned"),
(52978,0,1,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - returns - poisoned"),
(52978,0,2,3,38,1,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - healed"),
(52978,0,3,4,61,0,100,0,0,0,0,0,0,28,96572,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - the poison is gone"),
(52978,0,4,5,61,0,100,0,0,0,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - stands up"),
(52978,0,5,6,61,0,100,0,0,0,0,0,0,45,2,1,0,0,0,0,7,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - counts for the player"),
(52978,0,6,7,61,0,100,0,0,0,0,0,0,67,1,1200,1200,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - thanks soon"),
(52978,0,7,0,61,0,100,0,0,0,0,0,0,41,7000,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - Bwemba heals - leaves"),
(52978,0,8,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Injured Bambala Headhunter - thanks"),
(52301,0,0,0,54,0,100,0,0,0,0,0,0,80,5230100,2,0,0,0,0,1,0,0,0,0,0,0,0,"High Priest Venoxis - summoned - speaks"),
(5230100,9,0,0,0,0,100,0,500,500,0,0,0,45,3,1,0,0,0,0,19,52234,60,0,0,0,0,0,"High Priest Venoxis - Bwemba sees him"),
(5230100,9,1,0,0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priest Venoxis - text 1"),
(5230100,9,2,0,0,0,100,0,9000,9000,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priest Venoxis - text 2"),
(5230100,9,3,0,0,0,100,0,8000,8000,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priest Venoxis - text 3"),
(5230100,9,4,0,0,0,100,0,7000,7000,0,0,0,33,52678,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priest Venoxis - credit for Spirits Are With Us"),
(5230100,9,5,0,0,0,100,0,0,0,0,0,0,45,3,2,0,0,0,0,19,52234,60,0,0,0,0,0,"High Priest Venoxis - Bwemba answers"),
(5230100,9,6,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"High Priest Venoxis - vanishes"),
(52390,0,0,0,54,0,100,0,0,0,0,0,0,80,5239000,2,0,0,0,0,1,0,0,0,0,0,0,0,"High Priestess Kilnara - summoned - speaks"),
(5239000,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priestess Kilnara - text 1"),
(5239000,9,1,0,0,0,100,0,8000,8000,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,"High Priestess Kilnara - text 2"),
(5239000,9,2,0,0,0,100,0,6000,6000,0,0,0,45,4,2,0,0,0,0,19,52234,60,0,0,0,0,0,"High Priestess Kilnara - Bwemba answers"),
(5239000,9,3,0,0,0,100,0,1500,1500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"High Priestess Kilnara - vanishes"),
(52864,0,0,0,54,0,100,0,0,0,0,0,0,80,5286400,2,0,0,0,0,1,0,0,0,0,0,0,0,"Zanzil - summoned - speaks"),
(5286400,9,0,0,0,0,100,0,500,500,0,0,0,45,6,1,0,0,0,0,19,52234,60,0,0,0,0,0,"Zanzil - Bwemba sees him"),
(5286400,9,1,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,"Zanzil - text 1"),
(5286400,9,2,0,0,0,100,0,7000,7000,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,"Zanzil - text 2"),
(5286400,9,3,0,0,0,100,0,7000,7000,0,0,0,33,52882,0,0,0,0,0,23,0,0,0,0,0,0,0,"Zanzil - credit for Bad Supplies"),
(5286400,9,4,0,0,0,100,0,0,0,0,0,0,45,6,2,0,0,0,0,19,52234,60,0,0,0,0,0,"Zanzil - Bwemba answers"),
(5286400,9,5,0,0,0,100,0,1500,1500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Zanzil - vanishes"),
(52411,0,0,0,54,0,100,0,0,0,0,0,0,80,5241100,2,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - summoned - speaks"),
(5241100,9,0,0,0,0,100,0,1500,1500,0,0,0,45,5,1,0,0,0,0,11,52234,80,0,0,0,0,0,"Bloodlord Mandokir - Bwemba sees him"),
(5241100,9,1,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 1"),
(5241100,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 2"),
(5241100,9,3,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 3"),
(5241100,9,4,0,0,0,100,0,7000,7000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 4"),
(5241100,9,5,0,0,0,100,0,3000,3000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 5"),
(5241100,9,6,0,0,0,100,0,4000,4000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 6"),
(5241100,9,7,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - text 7"),
(5241100,9,8,0,0,0,100,0,3000,3000,0,0,0,45,5,2,0,0,0,0,11,52234,80,0,0,0,0,0,"Bloodlord Mandokir - Bwemba answers"),
(5241100,9,9,0,0,0,100,0,4000,4000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Bloodlord Mandokir - leaves"),
(52315,0,0,1,54,0,100,0,0,0,0,0,0,29,3,220,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - summoned - follows the player"),
(52315,0,1,0,61,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - summoned - stays awake when the player is far ahead"),
(52315,0,2,3,60,0,100,0,3000,3000,3000,3000,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - every 3 s - count for the presence of the player"),
(52315,0,3,4,61,0,100,0,0,0,0,0,0,63,2,1,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - every 3 s - count for the distance to the player"),
(52315,0,4,5,61,0,100,0,0,0,0,0,0,86,91590,2,23,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - every 3 s - sign of the player (needs his aura)"),
(52315,0,5,0,61,0,100,0,0,0,0,0,0,86,53364,2,23,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - every 3 s - sign of the player within 45 yards"),
(52315,0,6,0,8,0,100,0,91590,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - player is there - count anew"),
(52315,0,7,0,8,0,100,0,53364,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - player is near - count anew"),
(52315,0,8,0,77,0,100,0,1,2,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - player is gone or the story is over - leaves"),
(52315,0,9,10,77,0,100,0,2,2,0,0,0,11,102818,2,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - player is far away - appears beside the player"),
(52315,0,10,0,61,0,100,0,0,0,0,0,0,63,2,0,1,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - player is far away - count anew (he may still be flying)"),
(52315,0,11,0,75,0,100,1,0,52349,10,1000,0,80,5231500,2,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - beside the body of Mauti - looks at it"),
(5231500,9,0,0,0,0,100,0,0,0,0,0,0,69,1,0,0,2,0,0,19,52349,20,0,0,0,0,0,"Grent Direhammer - goes to the body"),
(5231500,9,1,0,0,0,100,0,2500,2500,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - text 1"),
(5231500,9,2,0,0,0,100,0,1000,1000,0,0,0,5,16,0,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - bends over the body"),
(5231500,9,3,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - text 2"),
(5231500,9,4,0,0,0,100,0,3500,3500,0,0,0,86,96747,2,23,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - the real Mauti leaps at him"),
(5231500,9,5,0,0,0,100,0,2000,2000,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - cry"),
(5231500,9,6,0,0,0,100,0,0,0,0,0,0,15,29115,0,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - The Hunter's Revenge is fulfilled (Alliance)"),
(5231500,9,7,0,0,0,100,0,0,0,0,0,0,15,29227,0,0,0,0,0,23,0,0,0,0,0,0,0,"Grent Direhammer - The Hunter's Revenge is fulfilled (Horde)"),
(5231500,9,8,0,0,0,100,0,200,200,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-11612,-894,69.3,0,"Grent Direhammer - is dragged away"),
(5231500,9,9,0,0,0,100,0,4500,4500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Grent Direhammer - gone"),
(52313,0,0,0,54,0,100,0,0,0,0,0,0,69,1,0,0,1,0,0,19,52315,60,0,0,0,0,0,"Mauti - summoned - leaps at Grent"),
(52313,0,1,0,60,0,100,1,2300,2300,0,0,0,69,2,0,0,0,0,0,8,0,0,0,-11612,-894,69.3,0,"Mauti - drags him away"),
(52313,0,2,0,60,0,100,1,6500,6500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Mauti - gone"),
(52372,0,0,0,6,0,100,0,0,0,0,0,0,45,4,1,0,0,0,0,11,52234,100,0,0,0,0,0,"Mauti - dies - the player's Bwemba looks at the body"),
(52410,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - start - ready"),
(52410,0,1,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - returns - ready"),
(52410,0,2,3,19,1,100,0,29131,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - quest taken - defence runs"),
(52410,0,3,0,61,0,100,0,0,0,0,0,0,80,5241000,2,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - quest taken - attack begins"),
(52410,0,4,5,10,1,100,0,1,25,5000,5000,1,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - somebody comes back who still has to defend the camp - defence runs"),
(52410,0,5,0,61,0,100,0,0,0,0,0,0,80,5241000,2,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - somebody comes back who still has to defend the camp - attack begins"),
(5241000,9,0,0,0,0,100,0,2000,2000,0,0,0,12,52411,3,60000,0,0,0,8,0,0,0,-11375,-215,75.4,0,"Lieutenant Doren - Bloodlord Mandokir appears"),
(5241000,9,1,0,0,0,100,0,0,0,0,0,0,12,53180,3,42000,0,0,0,8,0,0,0,-11373,-210,76.69,0,"Lieutenant Doren - his raptor appears"),
(5241000,9,2,0,0,0,100,0,4000,4000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 1"),
(5241000,9,3,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 2"),
(5241000,9,4,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 3"),
(5241000,9,5,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 4"),
(5241000,9,6,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 5"),
(5241000,9,7,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 6"),
(5241000,9,8,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 7"),
(5241000,9,9,0,0,0,100,0,20000,20000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - wave 8"),
(5241000,9,10,0,0,0,100,0,22000,22000,0,0,0,15,29131,0,0,0,0,0,18,80,0,0,0,0,0,0,"Lieutenant Doren - three minutes are over - all who are near have defended the camp"),
(5241000,9,11,0,0,0,100,0,1000,1000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Lieutenant Doren - ready again"),
(52753,0,0,1,62,0,100,0,12783,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"James Stillair - asked for the flight - close the menu"),
(52753,0,1,0,61,0,100,0,0,0,0,0,0,86,97506,2,7,0,0,0,7,0,0,0,0,0,0,0,"James Stillair - asked for the flight - flight"),
(52753,0,2,0,10,0,100,0,1,25,60000,60000,1,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"James Stillair - a defender of the camp comes near - text"),
(52996,0,0,0,37,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - start - ready"),
(52996,0,1,0,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - returns - ready"),
(52996,0,2,3,19,1,100,0,29235,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - quest taken - defence runs"),
(52996,0,3,0,61,0,100,0,0,0,0,0,0,80,5299600,2,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - quest taken - attack begins"),
(52996,0,4,5,10,1,100,0,1,25,5000,5000,1,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - somebody comes back who still has to defend the camp - defence runs"),
(52996,0,5,0,61,0,100,0,0,0,0,0,0,80,5299600,2,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - somebody comes back who still has to defend the camp - attack begins"),
(5299600,9,0,0,0,0,100,0,2000,2000,0,0,0,12,52411,3,60000,0,0,0,8,0,0,0,-12396,137,3.6,1.5,"Commander Aggro'gosh - Bloodlord Mandokir appears"),
(5299600,9,1,0,0,0,100,0,0,0,0,0,0,12,53180,3,42000,0,0,0,8,0,0,0,-12401,137,4.23,1.5,"Commander Aggro'gosh - his raptor appears"),
(5299600,9,2,0,0,0,100,0,4000,4000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 1"),
(5299600,9,3,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 2"),
(5299600,9,4,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 3"),
(5299600,9,5,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 4"),
(5299600,9,6,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 5"),
(5299600,9,7,0,0,0,100,0,22000,22000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 6"),
(5299600,9,8,0,0,0,100,0,22000,22000,0,0,0,107,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 7"),
(5299600,9,9,0,0,0,100,0,20000,20000,0,0,0,107,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - wave 8"),
(5299600,9,10,0,0,0,100,0,22000,22000,0,0,0,15,29235,0,0,0,0,0,18,80,0,0,0,0,0,0,"Commander Aggro'gosh - three minutes are over - all who are near have defended the camp"),
(5299600,9,11,0,0,0,100,0,1000,1000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Commander Aggro'gosh - ready again"),
(53008,0,0,1,62,0,100,0,53008,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"Thysta - asked for the flight - close the menu"),
(53008,0,1,0,61,0,100,0,0,0,0,0,0,86,98026,2,7,0,0,0,7,0,0,0,0,0,0,0,"Thysta - asked for the flight - flight"),
(53008,0,2,0,10,0,100,0,1,25,60000,60000,1,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,"Thysta - a defender of the camp comes near - text"),
(52406,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,70,0,0,0,0,0,0,"Gurubashi Bloodfury - summoned - attacks the nearest player"),
(52406,0,1,0,1,0,100,0,3000,3000,5000,5000,0,49,0,0,0,0,0,0,19,52404,70,0,0,0,0,0,"Gurubashi Bloodfury - out of combat - attacks the defenders of the Rebel Camp"),
(52406,0,2,0,1,0,100,0,3500,3500,5000,5000,0,49,0,0,0,0,0,0,19,53000,70,0,0,0,0,0,"Gurubashi Bloodfury - out of combat - attacks the defenders of Grom'gol"),
(53165,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,70,0,0,0,0,0,0,"Gurubashi War-Seeker - summoned - attacks the nearest player"),
(53165,0,1,0,1,0,100,0,3000,3000,5000,5000,0,49,0,0,0,0,0,0,19,52404,70,0,0,0,0,0,"Gurubashi War-Seeker - out of combat - attacks the defenders of the Rebel Camp"),
(53165,0,2,0,1,0,100,0,3500,3500,5000,5000,0,49,0,0,0,0,0,0,19,53000,70,0,0,0,0,0,"Gurubashi War-Seeker - out of combat - attacks the defenders of Grom'gol"),
(53166,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,70,0,0,0,0,0,0,"Gurubashi Soul-Seeker - summoned - attacks the nearest player"),
(53166,0,1,0,1,0,100,0,3000,3000,5000,5000,0,49,0,0,0,0,0,0,19,52404,70,0,0,0,0,0,"Gurubashi Soul-Seeker - out of combat - attacks the defenders of the Rebel Camp"),
(53166,0,2,0,1,0,100,0,3500,3500,5000,5000,0,49,0,0,0,0,0,0,19,53000,70,0,0,0,0,0,"Gurubashi Soul-Seeker - out of combat - attacks the defenders of Grom'gol"),
(53126,0,0,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,70,0,0,0,0,0,0,"Young Gurubashi Raptor - summoned - attacks the nearest player"),
(53126,0,1,0,1,0,100,0,3000,3000,5000,5000,0,49,0,0,0,0,0,0,19,52404,70,0,0,0,0,0,"Young Gurubashi Raptor - out of combat - attacks the defenders of the Rebel Camp"),
(53126,0,2,0,1,0,100,0,3500,3500,5000,5000,0,49,0,0,0,0,0,0,19,53000,70,0,0,0,0,0,"Young Gurubashi Raptor - out of combat - attacks the defenders of Grom'gol"),
(52604,0,0,1,6,0,100,0,0,0,0,0,0,12,52870,3,14000,0,0,0,1,0,0,0,0,0,0,0,"Digsite Zombie - dies - a survivor gets up"),
(52604,0,1,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,"Digsite Zombie - dies - the body is gone"),
(52870,0,0,0,54,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,0,1,0,0,0,0,0,0,0,"Digsite Zombie Survivor - summoned - speaks soon"),
(52870,0,1,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Digsite Zombie Survivor - speaks"),
(53011,0,0,1,6,0,100,0,0,0,0,0,0,12,53016,3,14000,0,0,0,1,0,0,0,0,0,0,0,"Hideaway Zombie - dies - a survivor gets up"),
(53011,0,1,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,"Hideaway Zombie - dies - the body is gone"),
(53016,0,0,0,54,0,100,0,0,0,0,0,0,67,1,1500,1500,0,0,0,1,0,0,0,0,0,0,0,"Hardwrench Zombie Survivor - summoned - speaks soon"),
(53016,0,1,0,59,0,100,0,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Hardwrench Zombie Survivor - speaks"),
(52911,0,0,0,60,0,100,0,2000,2000,3000,3000,0,33,52911,0,0,0,0,0,18,25,0,0,0,0,0,0,"Mauti's lair - every 3 s - all who come near have found the lair"),
(52762,0,0,0,60,0,100,0,2000,2000,3000,3000,0,33,52762,0,0,0,0,0,18,40,0,0,0,0,0,0,"Arrival of the flight - every 3 s - all who come near have arrived"),
(52767,0,0,1,20,0,100,0,29152,0,0,0,0,33,52930,0,0,0,0,0,7,0,0,0,0,0,0,0,"Vol'jin - Making Contact handed in (Alliance) - credit for Bwemba's Spirit"),
(52767,0,1,0,61,0,100,0,0,0,0,0,0,80,5276700,2,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - Making Contact handed in (Alliance) - speaks"),
(52767,0,2,3,20,0,100,0,29250,0,0,0,0,33,52930,0,0,0,0,0,7,0,0,0,0,0,0,0,"Vol'jin - Making Contact handed in (Horde) - credit for Bwemba's Spirit"),
(52767,0,3,0,61,0,100,0,0,0,0,0,0,80,5276701,2,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - Making Contact handed in (Horde) - speaks"),
(52767,0,4,0,10,0,100,0,1,15,5000,5000,1,33,52930,0,0,0,0,0,7,0,0,0,0,0,0,0,"Vol'jin - somebody who has already handed in Making Contact took Bwemba's Spirit again - credit"),
(5276700,9,0,0,0,0,100,0,1500,1500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - greets Bwemba"),
(5276700,9,1,0,0,0,100,0,16000,16000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - why he came himself"),
(5276700,9,2,0,0,0,100,0,10000,10000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - to Zul'Gurub"),
(5276700,9,3,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - has something to discuss here"),
(5276701,9,0,0,0,0,100,0,1500,1500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - greets Bwemba"),
(5276701,9,1,0,0,0,100,0,16000,16000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - why he came himself"),
(5276701,9,2,0,0,0,100,0,10000,10000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - to Zul'Gurub"),
(5276701,9,3,0,0,0,100,0,7000,7000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,"Vol'jin - has something to discuss here");

-- Attackers of the Rebel Camp and Grom'gol (ESTIMATE: eight waves of three in three minutes)
DELETE FROM creature_summon_groups WHERE summonerId IN (52410,52996) AND summonerType=0;
INSERT INTO creature_summon_groups (summonerId,summonerType,groupId,entry,position_x,position_y,position_z,orientation,summonType,summonTime) VALUES
(52410,0,1,52406,-11377,-247,65.2,0.8,4,40000),
(52410,0,1,53165,-11366,-236,62.6,0.8,4,40000),
(52410,0,1,53126,-11356,-226,69.04,0.6,4,40000),
(52410,0,2,53166,-11387,-257,62.5,0.8,4,40000),
(52410,0,2,52406,-11377,-247,65.2,0.8,4,40000),
(52410,0,2,53126,-11366,-236,62.6,0.8,4,40000),
(52996,0,1,52406,-12388,108,4.7,1.6,4,40000),
(52996,0,1,53165,-12388,123,3.6,1.6,4,40000),
(52996,0,1,53126,-12392,115,4.7,1.6,4,40000),
(52996,0,2,53166,-12388,108,4.7,1.6,4,40000),
(52996,0,2,52406,-12392,115,4.7,1.6,4,40000),
(52996,0,2,53126,-12388,123,3.6,1.6,4,40000);

-- Conditions
DELETE FROM conditions WHERE SourceTypeOrReferenceId=26 AND ((SourceGroup IN (169,424) AND SourceEntry IN (33,5287)) OR (SourceGroup IN (165,166,167,260) AND SourceEntry=33) OR (SourceGroup IN (168,261) AND SourceEntry=5287) OR (SourceGroup=259 AND SourceEntry=35));
DELETE FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry IN (29103,29105,29114,29221,29223,29226);
DELETE FROM conditions WHERE SourceTypeOrReferenceId=15 AND ((SourceGroup=12745 AND SourceEntry IN (0,1)) OR (SourceGroup IN (12783,53008) AND SourceEntry=0));
DELETE FROM conditions WHERE SourceTypeOrReferenceId=13 AND SourceEntry IN (96695,96906,96933,97585,97712);
DELETE FROM conditions WHERE SourceTypeOrReferenceId=17 AND SourceEntry IN (91590,96695,96915,97712);
DELETE FROM conditions WHERE SourceTypeOrReferenceId=22 AND SourceId=0 AND SourceEntry IN (52234,52410,52753,52767,52996,53008);
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment) VALUES
(26,424,33,0,0,47,0,29100,10,0,0,0,0,'',"Phase 424 while Bwemba's Spirit is in the log (Alliance)"),
(26,424,5287,0,0,47,0,29100,10,0,0,0,0,'',"Phase 424 while Bwemba's Spirit is in the log (Alliance)"),
(26,169,33,0,0,47,0,29100,10,0,0,0,0,'',"Default phase kept while Bwemba's Spirit is in the log (Alliance)"),
(26,169,5287,0,0,47,0,29100,10,0,0,0,0,'',"Default phase kept while Bwemba's Spirit is in the log (Alliance)"),
(26,165,33,0,0,47,0,29100,10,0,0,0,0,'',"Phase 165: story active (Alliance)"),
(26,165,33,0,0,47,0,29114,74,0,0,0,0,'',"Phase 165: Track the Tracker taken, ready or done"),
(26,165,33,0,0,47,0,29115,1,0,0,0,0,'',"Phase 165: The Hunter's Revenge not taken"),
(26,166,33,0,0,47,0,29100,10,0,0,0,0,'',"Phase 166: story active (Alliance)"),
(26,166,33,0,0,47,0,29115,64,0,0,0,0,'',"Phase 166: The Hunter's Revenge done"),
(26,166,33,0,0,47,0,29121,11,0,0,0,0,'',"Phase 166: Bury Me With Me Boots not done"),
(26,167,33,0,0,47,0,29100,10,0,0,0,0,'',"Phase 167: story active (Alliance)"),
(26,167,33,0,0,47,0,29115,64,0,0,0,0,'',"Phase 167: The Hunter's Revenge done"),
(26,167,33,0,0,47,0,29118,11,0,0,0,0,'',"Phase 167: Follow That Cat not done"),
(26,260,33,0,0,47,0,29100,10,0,0,0,0,'',"Phase 260: story active (Alliance)"),
(26,260,33,0,0,47,0,29121,64,0,0,0,0,'',"Phase 260: Bury Me With Me Boots done"),
(26,168,5287,0,0,47,0,29100,10,0,0,0,0,'',"Phase 168: story active (Alliance)"),
(26,168,5287,0,0,47,0,29151,66,0,0,0,0,'',"Phase 168: Bad Supplies ready or done"),
(26,261,5287,0,0,47,0,29100,10,0,0,0,0,'',"Phase 261: story active (Alliance)"),
(26,261,5287,0,0,47,0,29133,74,0,0,0,0,'',"Phase 261: the way to the Digsite or to Hardwrench Hideaway taken, ready or done"),
(26,261,5287,0,0,47,0,29151,11,0,0,0,0,'',"Phase 261: Bad Supplies not done"),
(26,259,35,0,0,47,0,29100,10,0,0,0,0,'',"Phase 259: story active (Alliance)"),
(26,259,35,0,0,47,0,29152,74,0,0,0,0,'',"Phase 259: Making Contact taken, ready or done"),
(26,424,33,0,1,47,0,29219,10,0,0,0,0,'',"Phase 424 while Bwemba's Spirit is in the log (Horde)"),
(26,424,5287,0,1,47,0,29219,10,0,0,0,0,'',"Phase 424 while Bwemba's Spirit is in the log (Horde)"),
(26,169,33,0,1,47,0,29219,10,0,0,0,0,'',"Default phase kept while Bwemba's Spirit is in the log (Horde)"),
(26,169,5287,0,1,47,0,29219,10,0,0,0,0,'',"Default phase kept while Bwemba's Spirit is in the log (Horde)"),
(26,165,33,0,1,47,0,29219,10,0,0,0,0,'',"Phase 165: story active (Horde)"),
(26,165,33,0,1,47,0,29226,74,0,0,0,0,'',"Phase 165: Track the Tracker taken, ready or done"),
(26,165,33,0,1,47,0,29227,1,0,0,0,0,'',"Phase 165: The Hunter's Revenge not taken"),
(26,166,33,0,1,47,0,29219,10,0,0,0,0,'',"Phase 166: story active (Horde)"),
(26,166,33,0,1,47,0,29227,64,0,0,0,0,'',"Phase 166: The Hunter's Revenge done"),
(26,166,33,0,1,47,0,29232,11,0,0,0,0,'',"Phase 166: Bury Me With Me Boots not done"),
(26,167,33,0,1,47,0,29219,10,0,0,0,0,'',"Phase 167: story active (Horde)"),
(26,167,33,0,1,47,0,29227,64,0,0,0,0,'',"Phase 167: The Hunter's Revenge done"),
(26,167,33,0,1,47,0,29229,11,0,0,0,0,'',"Phase 167: Follow That Cat not done"),
(26,260,33,0,1,47,0,29219,10,0,0,0,0,'',"Phase 260: story active (Horde)"),
(26,260,33,0,1,47,0,29232,64,0,0,0,0,'',"Phase 260: Bury Me With Me Boots done"),
(26,168,5287,0,1,47,0,29219,10,0,0,0,0,'',"Phase 168: story active (Horde)"),
(26,168,5287,0,1,47,0,29238,66,0,0,0,0,'',"Phase 168: Bad Supplies ready or done"),
(26,261,5287,0,1,47,0,29219,10,0,0,0,0,'',"Phase 261: story active (Horde)"),
(26,261,5287,0,1,47,0,29236,74,0,0,0,0,'',"Phase 261: the way to the Digsite or to Hardwrench Hideaway taken, ready or done"),
(26,261,5287,0,1,47,0,29238,11,0,0,0,0,'',"Phase 261: Bad Supplies not done"),
(26,259,35,0,1,47,0,29219,10,0,0,0,0,'',"Phase 259: story active (Horde)"),
(26,259,35,0,1,47,0,29250,74,0,0,0,0,'',"Phase 259: Making Contact taken, ready or done"),
(19,0,29103,0,0,47,0,29100,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(19,0,29105,0,0,47,0,29100,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(19,0,29114,0,0,47,0,29100,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(19,0,29221,0,0,47,0,29219,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(19,0,29223,0,0,47,0,29219,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(19,0,29226,0,0,47,0,29219,10,0,0,0,0,'',"Offered by a regular person: only while Bwemba's Spirit is in the log"),
(15,12745,0,0,0,47,0,29103,8,0,0,0,0,'',"Bwemba: heal the poisoned during Serpents and Poison"),
(15,12745,1,0,0,47,0,29104,8,0,0,0,0,'',"Bwemba: ask for help during Spirits Are With Us"),
(15,12745,0,0,1,47,0,29221,8,0,0,0,0,'',"Bwemba: heal the poisoned during Serpents and Poison"),
(15,12745,1,0,1,47,0,29222,8,0,0,0,0,'',"Bwemba: ask for help during Spirits Are With Us"),
(15,12783,0,0,0,47,0,29133,8,0,0,0,0,'',"James Stillair: flight during To the Digsite"),
(15,53008,0,0,0,47,0,29236,8,0,0,0,0,'',"Thysta: flight during To Hardwrench Hideaway"),
(13,1,97585,0,0,31,0,3,52234,0,0,0,0,'',"Bwemba's talk reaches Bwemba"),
(13,1,97585,0,0,33,0,1,5,0,0,0,0,'',"... and only the own one"),
(13,1,96695,0,0,31,0,5,208424,0,0,0,0,'',"Venoxis appears at the bonfire of Fort Livingston"),
(13,1,96695,0,1,31,0,5,208508,0,0,0,0,'',"Venoxis appears at the bonfire of the serpent shrine"),
(13,1,97712,0,0,31,0,5,208419,0,0,0,0,'',"Zanzil appears at the grain sack"),
(13,1,97712,0,1,31,0,5,208538,0,0,0,0,'',"Zanzil appears at the sack of spices"),
(13,1,96933,0,0,31,0,3,52911,0,0,0,0,'',"Kilnara appears in Mauti's lair"),
(13,1,96933,0,1,31,0,3,52372,0,0,0,0,'',"... or at the body of Mauti"),
(13,3,96906,0,0,31,0,3,52371,0,0,0,0,'',"The dirt mound appears where Grent lies"),
(17,0,96695,0,0,47,0,29104,8,0,0,0,0,'',"Bonfire only during Spirits Are With Us"),
(17,0,96695,0,1,47,0,29222,8,0,0,0,0,'',"Bonfire only during Spirits Are With Us"),
(17,0,97712,0,0,47,0,29151,8,0,0,0,0,'',"Food supplies only during Bad Supplies"),
(17,0,97712,0,0,1,0,97712,1,0,1,0,0,'',"... and one Zanzil at a time"),
(17,0,97712,0,1,47,0,29238,8,0,0,0,0,'',"Food supplies only during Bad Supplies"),
(17,0,97712,0,1,1,0,97712,1,0,1,0,0,'',"... and one Zanzil at a time"),
(17,0,96915,0,0,47,1,29121,8,0,0,0,0,'',"Direhammer's Boots only during Bury Me With Me Boots"),
(17,0,96915,0,0,2,1,68937,1,0,1,0,0,'',"... and only one pair"),
(17,0,96915,0,1,47,1,29232,8,0,0,0,0,'',"Direhammer's Boots only during Bury Me With Me Boots"),
(17,0,96915,0,1,2,1,68937,1,0,1,0,0,'',"... and only one pair"),
(17,0,91590,0,0,1,0,96591,1,0,0,0,0,'',"Companion stays: the player has the aura of Bwemba"),
(17,0,91590,0,0,31,1,3,52234,0,0,0,0,'',"... for Bwemba"),
(17,0,91590,0,1,1,0,96751,1,0,0,0,0,'',"Companion stays: the player has the aura of Grent"),
(17,0,91590,0,1,31,1,3,52315,0,0,0,0,'',"... for Grent"),
(22,21,52234,0,0,47,0,29104,8,0,0,0,0,'',"Bwemba - condition of event 20"),
(22,22,52234,0,0,47,0,29222,8,0,0,0,0,'',"Bwemba - condition of event 21"),
(22,23,52234,0,0,47,0,29102,10,0,0,0,0,'',"Bwemba - condition of event 22"),
(22,23,52234,0,0,29,1,44019,40,0,0,0,0,'',"Bwemba - condition of event 22"),
(22,24,52234,0,0,47,0,29220,10,0,0,0,0,'',"Bwemba - condition of event 23"),
(22,24,52234,0,0,29,1,42813,40,0,0,0,0,'',"Bwemba - condition of event 23"),
(22,25,52234,0,0,47,0,29105,10,0,0,0,0,'',"Bwemba - condition of event 24"),
(22,25,52234,0,0,29,1,715,35,0,0,0,0,'',"Bwemba - condition of event 24"),
(22,25,52234,0,1,47,0,29223,10,0,0,0,0,'',"Bwemba - condition of event 24"),
(22,25,52234,0,1,29,1,715,35,0,0,0,0,'',"Bwemba - condition of event 24"),
(22,26,52234,0,0,47,0,29133,10,0,0,0,0,'',"Bwemba - condition of event 25"),
(22,26,52234,0,0,29,1,52604,60,0,0,0,0,'',"Bwemba - condition of event 25"),
(22,27,52234,0,0,47,0,29236,10,0,0,0,0,'',"Bwemba - condition of event 26"),
(22,27,52234,0,0,29,1,53011,60,0,0,0,0,'',"Bwemba - condition of event 26"),
(22,28,52234,0,0,47,0,29105,10,0,0,0,0,'',"Bwemba - condition of event 27"),
(22,28,52234,0,1,47,0,29223,10,0,0,0,0,'',"Bwemba - condition of event 27"),
(22,28,52234,0,2,47,0,29114,10,0,0,0,0,'',"Bwemba - condition of event 27"),
(22,28,52234,0,3,47,0,29226,10,0,0,0,0,'',"Bwemba - condition of event 27"),
(22,29,52234,0,0,47,0,29124,10,0,0,0,0,'',"Bwemba - condition of event 28"),
(22,29,52234,0,1,47,0,29233,10,0,0,0,0,'',"Bwemba - condition of event 28"),
(22,30,52234,0,0,47,0,29131,8,0,0,0,0,'',"Bwemba - condition of event 29"),
(22,30,52234,0,0,29,1,52411,60,0,0,0,0,'',"Bwemba - condition of event 29"),
(22,30,52234,0,1,47,0,29235,8,0,0,0,0,'',"Bwemba - condition of event 29"),
(22,30,52234,0,1,29,1,52411,60,0,0,0,0,'',"Bwemba - condition of event 29"),
(22,31,52234,0,0,47,0,29150,8,0,0,0,0,'',"Bwemba - condition of event 30"),
(22,31,52234,0,1,47,0,29237,8,0,0,0,0,'',"Bwemba - condition of event 30"),
(22,40,52234,0,0,47,0,29152,10,0,0,0,0,'',"Bwemba - condition of event 39"),
(22,40,52234,0,0,29,1,52767,20,0,0,0,0,'',"Bwemba - condition of event 39"),
(22,40,52234,0,1,47,0,29250,10,0,0,0,0,'',"Bwemba - condition of event 39"),
(22,40,52234,0,1,29,1,52767,20,0,0,0,0,'',"Bwemba - condition of event 39"),
(22,41,52234,0,0,47,0,29152,64,0,0,0,0,'',"Bwemba - condition of event 40"),
(22,41,52234,0,0,29,1,52767,30,0,0,0,0,'',"Bwemba - condition of event 40"),
(22,41,52234,0,1,47,0,29250,64,0,0,0,0,'',"Bwemba - condition of event 40"),
(22,41,52234,0,1,29,1,52767,30,0,0,0,0,'',"Bwemba - condition of event 40"),
(22,5,52410,0,0,47,0,29131,8,0,0,0,0,'',"Lieutenant Doren - condition of event 4"),
(22,1,52753,0,0,47,0,29133,8,0,0,0,0,'',"James Stillair - condition of event 0"),
(22,3,52753,0,0,47,0,29131,64,0,0,0,0,'',"James Stillair - condition of event 2"),
(22,3,52753,0,0,47,0,29133,1,0,0,0,0,'',"James Stillair - condition of event 2"),
(22,5,52996,0,0,47,0,29235,8,0,0,0,0,'',"Commander Aggro'gosh - condition of event 4"),
(22,1,53008,0,0,47,0,29236,8,0,0,0,0,'',"Thysta - condition of event 0"),
(22,3,53008,0,0,47,0,29235,64,0,0,0,0,'',"Thysta - condition of event 2"),
(22,3,53008,0,0,47,0,29236,1,0,0,0,0,'',"Thysta - condition of event 2"),
(22,5,52767,0,0,47,0,29152,64,0,0,0,0,'',"Vol'jin - condition of event 4"),
(22,5,52767,0,0,47,0,29100,8,0,0,0,0,'',"Vol'jin - condition of event 4"),
(22,5,52767,0,1,47,0,29250,64,0,0,0,0,'',"Vol'jin - condition of event 4"),
(22,5,52767,0,1,47,0,29219,8,0,0,0,0,'',"Vol'jin - condition of event 4");

-- ---------------------------------------------------------------------------------------------------------------
-- 6. Places
-- ---------------------------------------------------------------------------------------------------------------
-- Only persons who have a double at the same place are hidden while the phase of the double is active (phaseUseFlags 2 = everywhere
-- except in this phase): Lieutenant Doren, James Stillair and a watchman of the Rebel Camp, Commander Aggro'gosh, Thysta, and
-- Colin Swifthammer from the moment when his double remembers. The doubles offer the same quests and flights.
UPDATE creature SET phaseUseFlags=2,PhaseId=424 WHERE guid IN (336818,336824,336816,338044,338112);
UPDATE creature SET phaseUseFlags=2,PhaseId=168 WHERE guid=335761;
UPDATE gameobject SET phaseUseFlags=2,PhaseId=424 WHERE guid=200367;
DELETE FROM creature WHERE guid BETWEEN 473600 AND 473699;
INSERT INTO creature (guid,id,map,zoneId,areaId,spawnMask,phaseUseFlags,phaseMask,PhaseId,PhaseGroup,terrainSwapMap,modelid,equipment_id,position_x,position_y,position_z,orientation,spawntimesecs,wander_distance,currentwaypoint,curhealth,curmana,MovementType,npcflag,unit_flags,unit_flags2,ScriptName,VerifiedBuild) VALUES
(473600,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12850,-450,13.63,1.2,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473601,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12870,-415,13.3,0.2,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473602,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12813,-428,14.01,3.1,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473603,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12820,-445,12.96,2,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473604,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12861,-428,13.13,0,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473605,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12812,-402,11.87,3.9,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473606,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12837,-392,13.0,4.7,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473607,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12862,-402,13.0,5.5,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473608,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12802,-393,13.08,3.9,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473609,52225,0,33,5320,1,0,1,424,0,-1,0,1,-12837,-464,15.34,1.6,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned adventurer (ESTIMATE)
(473610,52223,0,33,5320,1,0,1,424,0,-1,0,1,-12828,-420,12.97,0.8,120,0,0,1,0,0,NULL,NULL,NULL,'',0), -- guard (ESTIMATE)
(473611,52223,0,33,5320,1,0,1,424,0,-1,0,1,-12846,-420,12.98,2.4,120,0,0,1,0,0,NULL,NULL,NULL,'',0), -- guard (ESTIMATE)
(473612,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12878.0,-386.0,16.1,0.0,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473613,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12900.0,-430.0,17.05,1.7,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473614,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12790.0,-386.0,12.93,3.4,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473615,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12834.0,-364.0,18.27,5.1,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473616,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12790.0,-474.0,21.04,0.52,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473617,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12900.0,-408.0,13.37,2.22,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473618,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12856.0,-364.0,19.6,3.92,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473619,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12900.0,-452.0,26.07,5.62,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473620,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12812.0,-364.0,16.32,1.04,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473621,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12768.0,-430.0,17.88,2.74,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473622,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12768.0,-408.0,17.77,4.44,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473623,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12812.0,-496.0,25.97,6.14,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473624,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12768.0,-452.0,16.65,1.56,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473625,52224,0,33,5320,1,0,1,424,0,-1,0,0,-12900.0,-386.0,17.85,3.26,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473626,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12114,-847,46.69,5,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473627,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12097,-842,46.07,4,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473628,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12103,-862,46.08,0.8,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473629,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12108,-869,46.13,1.6,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473630,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12126,-835,43.27,5.5,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473631,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12128,-855,46.27,0.6,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473632,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12108,-827,42.36,4.7,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473633,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12136,-825,40.41,5.6,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473634,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12148,-853,45.34,0,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473635,52978,0,33,5317,1,0,1,424,0,-1,0,1,-12080,-825,43.88,4,45,0,0,1,0,0,NULL,NULL,NULL,'',0), -- poisoned headhunter (ESTIMATE)
(473636,52982,0,33,5317,1,0,1,424,0,-1,0,1,-12101,-846,46.58,0,120,0,0,1,0,0,NULL,NULL,NULL,'',0), -- headhunter on guard (ESTIMATE)
(473637,52982,0,33,5317,1,0,1,424,0,-1,0,1,-12124,-853,46.65,3.1,120,0,0,1,0,0,NULL,NULL,NULL,'',0), -- headhunter on guard (ESTIMATE)
(473638,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12150.0,-890.0,52.82,0.0,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473639,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12110.0,-910.0,44.02,1.7,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473640,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12070.0,-810.0,42.12,3.4,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473641,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12050.0,-850.0,43.68,5.1,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473642,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12090.0,-910.0,43.86,0.52,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473643,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12150.0,-810.0,38.51,2.22,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473644,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12050.0,-870.0,43.94,3.92,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473645,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12130.0,-910.0,43.39,5.62,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473646,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12170.0,-850.0,44.41,1.04,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473647,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12050.0,-830.0,44.89,2.74,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473648,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12170.0,-870.0,47.83,4.44,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473649,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12170.0,-830.0,42.14,6.14,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473650,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12070.0,-910.0,44.58,1.56,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473651,52224,0,33,5317,1,0,1,424,0,-1,0,0,-12050.0,-890.0,43.8,3.26,60,6,0,1,0,1,NULL,NULL,NULL,'',0), -- serpent (ESTIMATE)
(473652,52346,0,33,33,1,0,1,165,0,-1,0,0,-11611,-321,45.01,1.2,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Grent Direhammer waits on the hill (map point of the quest)
(473653,52349,0,33,101,1,0,1,424,0,-1,0,0,-11555,-875,68.35,4,300,0,0,1,0,0,NULL,NULL,NULL,'',0), -- the body of "Mauti?" above Kurzen's Compound (map point of the quest)
(473654,52911,0,33,33,1,0,1,424,0,-1,0,0,-12869,-1396,143.24,0,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- credit in Mauti's lair (between the known cub and the map point of Mauti)
(473655,52372,0,33,33,1,0,1,424,0,-1,0,0,-12886,-1391,143.36,3.4,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Mauti (map point of the quest)
(473656,52371,0,33,33,1,0,1,166,0,-1,0,0,-12839,-1376,141.86,3.6,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Grent Direhammer, dying (map point of the quest)
(473657,52378,0,33,33,1,0,1,260,0,-1,0,0,-12839,-1376,141.86,3.6,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- the grave of Grent (his reward spell 96906 finds no place for it)
(473658,52410,0,33,99,1,0,1,424,0,-1,0,1,-11296.9,-206.7,76,2.78,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Lieutenant Doren, place of the regular one
(473659,52753,0,33,99,1,0,1,424,0,-1,0,1,-11340.7,-218.7,75.3,2.16,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- James Stillair, place of the regular one
(473660,52404,0,33,99,1,0,1,424,0,-1,0,1,-11334,-204,75.12,3.4,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473661,52404,0,33,99,1,0,1,424,0,-1,0,1,-11356,-204,76.51,3.4,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473662,52404,0,33,99,1,0,1,424,0,-1,0,1,-11360,-215,75.13,3.4,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473663,52404,0,33,99,1,0,1,424,0,-1,0,1,-11334,-226,75.07,3.4,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473664,52996,0,33,117,1,0,1,424,0,-1,0,1,-12396.6,167.5,3,4.22,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Commander Aggro'gosh, place of the regular one
(473665,53008,0,33,117,1,0,1,424,0,-1,0,1,-12417.5,144.5,3.4,0.61,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Thysta, place of the regular one
(473666,53000,0,33,117,1,0,1,424,0,-1,0,1,-12388,173,2.7,0,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473667,53000,0,33,117,1,0,1,424,0,-1,0,1,-12383,154,2.63,0,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473668,53000,0,33,117,1,0,1,424,0,-1,0,1,-12396,149,2.85,4.7,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473669,53000,0,33,117,1,0,1,424,0,-1,0,1,-12404,161,3.2,4.7,30,0,0,1,0,0,NULL,NULL,NULL,'',0), -- defender (ESTIMATE)
(473670,52762,0,5287,5408,1,0,1,424,0,-1,0,0,-13610,-88,37.12,0,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- credit at the Digsite, beside the end of the flight (client path 2653)
(473671,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13628,-54,35.24,0.0,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473672,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13639,-59,35.56,2.1,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473673,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13644,-70,35.24,4.2,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473674,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13639,-81,35.24,0.02,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473675,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13654,-70,37.01,2.12,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473676,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13646,-88,35.7,4.22,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473677,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13628,-32,36.89,0.04,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473678,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13620,-45,36.35,2.14,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473679,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13666,-70,36.97,4.24,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473680,52604,0,5287,5408,1,0,1,261,0,-1,0,0,-13628,-44,35.66,0.06,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473681,52646,0,5287,5408,1,0,1,168,0,-1,0,0,-13601.3,-91,38.8,1.61,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Colin Swifthammer, place of the regular one
(473682,52762,0,5287,1739,1,0,1,424,0,-1,0,0,-13321,724,4.13,0,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- credit at Hardwrench Hideaway, near the end of the flight (client path 2246)
(473683,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13305,750,2.82,0.0,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473684,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13315,748,2.49,2.1,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473685,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13340,740,4.05,4.2,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473686,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13330,765,2.18,0.02,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473687,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13305,762,3.07,2.12,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473688,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13330,715,5.17,4.22,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473689,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13295,756,3.26,0.04,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473690,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13355,740,5.55,2.14,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473691,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13280,765,3.03,4.24,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473692,53011,0,5287,1739,1,0,1,261,0,-1,0,0,-13270,738,3.16,0.06,60,4,0,1,0,1,NULL,NULL,NULL,'',0), -- zombie (ESTIMATE)
(473693,53078,0,5287,1739,1,0,1,168,0,-1,0,0,-13298,733,3.75,3.9,60,0,0,1,0,0,NULL,NULL,NULL,'',0), -- Zombie Survivor (ESTIMATE)
(473694,52767,0,5287,35,1,0,1,259,0,-1,0,1,-14440.5,487.5,28.75,5.07,60,0,0,1,0,0,NULL,NULL,NULL,'',0); -- Vol'jin beside Baron Revilgaz (map point of the quest)
DELETE FROM gameobject WHERE guid BETWEEN 472600 AND 472629;
INSERT INTO gameobject (guid,id,map,zoneId,areaId,spawnMask,phaseUseFlags,phaseMask,PhaseId,PhaseGroup,terrainSwapMap,position_x,position_y,position_z,orientation,rotation0,rotation1,rotation2,rotation3,spawntimesecs,animprogress,state,ScriptName,VerifiedBuild) VALUES
(472600,208424,0,33,5320,1,0,1,424,0,-1,-12837.2,-427.3,13.32,0,0,0,0,1,30,255,1,'',0), -- Bonfire of Fort Livingston, place of the regular campfire
(472601,208508,0,33,5317,1,0,1,424,0,-1,-12106,-934,45.64,0,0,0,0,1,30,255,1,'',0), -- Bonfire at the serpent shrine (map point of the quest)
(472602,208365,0,33,101,1,0,1,167,0,-1,-11525,-879,68.54,0,0,0,0,1,30,255,1,'',0), -- Recently Disturbed Dirt Mound (map point of the quest)
(472603,208376,0,33,33,1,0,1,166,0,-1,-12839,-1386,143.81,0,0,0,0,1,30,255,1,'',0), -- Direhammer's Boots, a few yards from Grent (ESTIMATE)
(472604,208419,0,5287,5408,1,0,1,424,0,-1,-13625,-64,35.24,0,0,0,0,1,30,255,1,'',0), -- Grain Sack (map point of the quest)
(472605,208538,0,5287,1739,1,0,1,424,0,-1,-13333,755,2.2,0,0,0,0,1,30,255,1,'',0), -- Sack of Spices (map point of the quest)
(472606,208475,0,33,33,1,0,1,167,0,-1,-11530,-882,68.5,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472607,208475,0,33,33,1,0,1,167,0,-1,-11700,-870,34.57,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472608,208475,0,33,33,1,0,1,167,0,-1,-11825,-900,39.09,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472609,208475,0,33,33,1,0,1,167,0,-1,-12000,-900,34.22,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472610,208475,0,33,33,1,0,1,167,0,-1,-12250,-1050,63.34,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472611,208475,0,33,33,1,0,1,167,0,-1,-12450,-1080,97.98,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472612,208475,0,33,33,1,0,1,167,0,-1,-12600,-1100,157.38,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472613,208475,0,33,33,1,0,1,167,0,-1,-12921,-1247,127.38,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472614,208475,0,33,33,1,0,1,167,0,-1,-12963,-1330,79.8,0,0,0,0,1,30,255,1,'',0), -- flare of Grent on the way to the lair (ESTIMATE)
(472615,208475,0,33,33,1,0,1,167,0,-1,-12950,-1440,128.99,0,0,0,0,1,30,255,1,'',0); -- flare of Grent on the way to the lair (ESTIMATE)

-- ---------------------------------------------------------------------------------------------------------------
-- 7. The Lashtail Hatchling
-- ---------------------------------------------------------------------------------------------------------------
-- Favored Skull follows after I Think She's Hungry (the egg in the bag calls the hatchling, which gives the quest),
-- and the skull speaks only after Favored Skull.
UPDATE quest_template_addon SET PrevQuestID=26321 WHERE ID=26323;
UPDATE quest_template_addon SET PrevQuestID=26739 WHERE ID=26745;
UPDATE quest_template_addon SET PrevQuestID=26323 WHERE ID=26325;


-- ################ The Bloodsail attack on Booty Bay (26699, 26700) ################
-- It used phase 424, which the client calls "Stranglethorn - 4.1 - ZG Event". The attack gets a phase of its own, otherwise a player of the story before Zul'Gurub sees the raiders.
UPDATE `creature` SET `PhaseId`=262 WHERE `id` IN (43716,43726) AND `PhaseId`=424;
DELETE FROM `phase_area` WHERE `AreaId`=35 AND `PhaseId` IN (262,424);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(35,262,'Booty Bay - Bloodsail attack');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup` IN (262,424) AND `SourceEntry`=35;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,262,35,0,0,47,0,26699,8,0,0,0,0,'','Booty Bay - Bloodsail attack - quest 26699'),
(26,262,35,0,1,47,0,26700,8,0,0,0,0,'','Booty Bay - Bloodsail attack - quest 26700');
