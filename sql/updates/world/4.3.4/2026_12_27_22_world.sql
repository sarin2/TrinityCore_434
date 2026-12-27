-- Quests of the start zones (level 1 to about 12)

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Dun Morogh, New Tinkertown
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Missing in Action (26284): the cages opened, but nobody got the credit (the spell that should give it needs the cage as its target), and the freed
-- demolitionist stood in the open cage without a word. His six thanks were there without use. The way he leaves is an ESTIMATE.
DELETE FROM `smart_scripts` WHERE `entryorguid`=204019 AND `source_type`=1 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(204019,1,1,2,70,0,100,0,2,0,0,0,0,33,42645,0,0,0,0,0,7,0,0,0,0,0,0,0,'Makeshift Cage - On Gameobject State Changed - Quest Credit ''Missing in Action''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42645;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42645 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42645,0,0,0,38,0,100,0,1,1,0,0,0,80,4264500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Data Set 1 1 (Cage Opened) - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4264500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4264500,9,0,0,0,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Script - Remove Npc Flag Questgiver'),
(4264500,9,1,0,0,0,100,0,1000,1000,0,0,0,66,0,0,0,0,0,0,21,15,0,0,0,0,0,0,'Captured Demolitionist - On Script - Turn To The Player'),
(4264500,9,2,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Script - Say Line 0'),
(4264500,9,3,0,0,0,100,0,0,0,0,0,0,5,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Script - Play Emote 4'),
(4264500,9,4,0,0,0,100,0,3500,3500,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Script - Set Run On'),
(4264500,9,5,0,0,0,100,0,0,0,0,0,0,114,0,0,0,0,0,0,1,0,0,0,0,-15,0,0,'Captured Demolitionist - On Script - Run Away'),
(4264500,9,6,0,0,0,100,0,4000,4000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Demolitionist - On Script - Despawn');

-- Striking Back (26094): nobody could board the Repaired Bomber, it was only scenery. A click starts the flight over the lines of the Dark Iron dwarves now
-- (the flight path of the client is there); the player can fly as often as he needs while he has the quest.
UPDATE `creature_template` SET `npcflag`=1, `AIName`='SmartAI' WHERE `entry`=42092;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42092 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42092,0,0,1,64,0,100,0,0,0,0,0,0,52,2203,0,0,0,0,0,7,0,0,0,0,0,0,0,'Repaired Bomber - On Gossip Hello - Activate Taxi Path ''Striking Back'''),
(42092,0,1,0,61,0,100,0,0,0,0,0,0,80,4209200,2,0,0,0,0,1,0,0,0,0,0,0,0,'Repaired Bomber - On Gossip Hello - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4209200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4209200,9,0,0,0,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Repaired Bomber - On Script - Close Gossip');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=42092 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,42092,0,0,9,0,26094,0,0,0,0,0,'','Repaired Bomber - the flight only with the quest Striking Back');

-- Down with Crushcog! (26364): when Razlo Crushcog fell while the High Tinker still fired his cannon (the usual case), the victory was never played: no credit, and
-- the event stood still for minutes. The end of the battle, won or not, may break off the shot now.
UPDATE `smart_scripts` SET `action_param3`=1 WHERE `entryorguid`=42849 AND `source_type`=0 AND `id` IN (3,5) AND `action_type`=80;

-- The Lost Pilot (26854): Pilot Hammerfoot offered it only to those who came with the call of the hero's board. The call and Reinforcements for Loch Modan
-- are two optional ways to him; they are no longer offered to somebody who has the quest already.
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=26854 AND `PrevQuestID`=28567;
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId`=26854 WHERE `ID` IN (28567,26131);

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Shadowglen, Teldrassil
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Teldrassil: The Refusal of the Aspects (929) waited for a quest of older versions (928) that nobody can take any more. Today 28731 leads to it, and it leads
-- to 7383.
UPDATE `quest_template_addon` SET `PrevQuestID`=28731 WHERE `ID`=929;
UPDATE `quest_template_addon` SET `PrevQuestID`=929 WHERE `ID`=7383;

-- Mist (938): the wounded sabercat followed, but nothing happened when she reached Sentinel Arynia: the running walk blocked the scene of the arrival. It may break
-- the walk off now. The time limit of nine minutes named another quest (928).
UPDATE `smart_scripts` SET `action_param3`=1 WHERE `entryorguid`=3568 AND `source_type`=0 AND `id`=1 AND `action_type`=80;
-- Nobody noticed when the player gave the quest up: she followed him on for nine minutes and nobody else could take the quest, the same when he logged out, and she did
-- not follow him any more when he came back. She counts every ten seconds now while she is on the way and turns to her player again. As long as he is there and has the
-- quest the count begins again twice a minute. When it gets to six (30 to 60 seconds after he is gone) she goes back to her place.
DELETE FROM `smart_scripts` WHERE `entryorguid`=3568 AND `source_type`=0 AND `id` IN (5,6,7);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3568,0,5,7,60,1,100,0,10000,10000,10000,10000,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Update - Count (Phase 1, On The Way)'),
(3568,0,6,0,77,0,100,0,1,6,0,0,0,41,0,10,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Counter - Despawn, Back After 10 Seconds (Player Gone Or Quest Given Up)'),
(3568,0,7,0,61,1,100,0,0,0,0,0,0,29,0,0,0,0,0,0,12,0,0,0,0,0,0,0,'Mist - On Update - Follow The Stored Target Again (Phase 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=356800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(356800,9,0,0,0,0,100,0,0,0,0,0,0,64,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mist - On Script - Store Target'),
(356800,9,1,0,0,0,100,0,0,0,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Remove Immune To PC & NPC'),
(356800,9,2,0,0,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Set React Defensive'),
(356800,9,3,0,0,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Remove Npc Flag Questgiver'),
(356800,9,4,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mist - On Script - Start Follow'),
(356800,9,5,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Set Event Phase 1 (On The Way)'),
(356800,9,6,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,7,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,8,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,9,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,10,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,11,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,12,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,13,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,14,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,15,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,16,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,17,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,18,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,19,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,20,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,21,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,22,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,23,0,0,0,100,0,30000,30000,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Count Begins Again (Player Has The Quest)'),
(356800,9,24,0,0,0,100,0,0,0,0,0,0,6,938,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mist - On Script - Quest Failed (After Nine Minutes)'),
(356800,9,25,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mist - On Script - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=356800 AND `SourceId`=9;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,7,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,8,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,9,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,10,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,11,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,12,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,13,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,14,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,15,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,16,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,17,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,18,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,19,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,20,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,21,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,22,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,23,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist'),
(22,24,356800,9,0,9,0,938,0,0,0,0,0,'','Mist - the count begins again only while the player has the quest Mist');

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Azuremyst Isle
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Tree's Company (9531): Geezle came to the cove, but the meeting never took place, because his script had been taken out of the program
UPDATE `creature_template` SET `ScriptName`='npc_geezle' WHERE `entry`=17318;
-- The flag of the naga that he takes away came back only 45 seconds after the end of the meeting, the next player looked for it in vain. ESTIMATE: 65 seconds, about the
-- length of the meeting.
UPDATE `gameobject` SET `spawntimesecs`=65 WHERE `id`=181694 AND `guid`=22188;

-- A Hearty Thanks! (9612): the Draenei Youngling offers the quest to somebody who healed him with the Gift of the Naaru during a fight, but players could not cast helpful
-- spells on him. The Injured Draenei of the crash site has the same flag.
UPDATE `creature_template` SET `type_flags`=`type_flags`|4096 WHERE `entry`=17587;
-- A clock that struck once a minute forgot the healing and took the quest away again, sometimes one second after the bird was dead. The minute begins with the healing
-- and once more with the death of the bird now.
DELETE FROM `smart_scripts` WHERE `entryorguid`=17587 AND `source_type`=0 AND `id` IN (0,3);
UPDATE `smart_scripts` SET `action_type`=80,`action_param1`=1758700,`action_param2`=2,`action_param3`=1,`comment`='Draenei Youngling - On Spellhit ''Gift of the Naaru'' - Run Script (Healed)' WHERE `entryorguid`=17587 AND `source_type`=0 AND `id` IN (1,5,6,7,8,9,10) AND `event_type`=8;
UPDATE `smart_scripts` SET `action_type`=80,`action_param1`=1758701,`action_param2`=2,`action_param3`=1,`comment`='Draenei Youngling - On Data Set 1 1 - Run Script (Offer The Quest, Phase 1)' WHERE `entryorguid`=17587 AND `source_type`=0 AND `id`=2 AND `event_type`=38;
DELETE FROM `smart_scripts` WHERE `entryorguid`=1758700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1758700,9,0,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Draenei Youngling - On Script - Set Event Phase 1'),
(1758700,9,1,0,0,0,100,0,60000,60000,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Draenei Youngling - On Script - Set Event Phase 0');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1758701 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1758701,9,0,0,0,0,100,0,0,0,0,0,0,81,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Draenei Youngling - On Script - Set Npc Flag Questgiver'),
(1758701,9,1,0,0,0,100,0,60000,60000,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Draenei Youngling - On Script - Remove Npc Flags'),
(1758701,9,2,0,0,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Draenei Youngling - On Script - Set Event Phase 0');

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Durotar
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Lazy Peons (25134): the peons neither slept nor woke up. They sleep (the blackjack only works on a sleeping one), wake up when they are hit, thank the player,
-- walk to their pile of wood and chop for a while. After that they go back to their place and fall asleep again (the length of the work is an ESTIMATE).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10556;
DELETE FROM `smart_scripts` WHERE `entryorguid`=10556 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10556,0,0,0,11,0,100,0,0,0,0,0,0,11,17743,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Respawn - Cast ''Peon Sleeping'''),
(10556,0,1,0,1,1,100,0,20000,20000,30000,30000,0,11,17743,2,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - Out of Combat - Cast ''Peon Sleeping'' (Phase 1)'),
(10556,0,2,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Reset - Set Event Phase 1'),
(10556,0,3,0,8,1,100,0,19938,0,0,0,0,80,1055600,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Spellhit ''Awaken Peon'' - Run Script (Phase 1)'),
(10556,0,4,5,34,0,100,0,8,1,0,0,0,66,0,0,0,0,0,0,20,175784,20,0,0,0,0,0,'Lazy Peon - On Reached Point 1 - Face the Lumber Pile'),
(10556,0,5,0,61,0,100,0,0,0,0,0,0,17,234,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Link - Set Emote State Chop Wood');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1055600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1055600,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Script - Set Event Phase 2'),
(1055600,9,1,0,0,0,100,0,0,0,0,0,0,28,17743,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Script - Remove ''Peon Sleeping'''),
(1055600,9,2,0,0,0,100,0,0,0,0,0,0,33,10556,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lazy Peon - On Script - Quest Credit ''Lazy Peons'''),
(1055600,9,3,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lazy Peon - On Script - Say Line 0'),
(1055600,9,4,0,0,0,100,0,1500,1500,0,0,0,59,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Script - Set Run Off'),
(1055600,9,5,0,0,0,100,0,0,0,0,0,0,69,1,0,0,2,0,0,20,175784,20,0,0,0,0,0,'Lazy Peon - On Script - Move to the Lumber Pile'),
(1055600,9,6,0,0,0,100,0,90000,90000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Script - Set Emote State None'),
(1055600,9,7,0,0,0,100,0,1000,1000,0,0,0,24,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lazy Peon - On Script - Evade');

-- Lost in the Floods (25187): Thonk's spyglass did nothing. It shows the four people in the flooded land one after the other now.
UPDATE `creature_template` SET `ScriptName`='npc_durotar_watershed_telescope' WHERE `entry` IN (39320,39345,39346,39347);
DELETE FROM `spell_script_names` WHERE `spell_id`=73817;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(73817,'spell_durotar_thonks_spyglass');

-- Thunder Down Under (25236): the drowned thunder lizards could not be tied to the rope. A click with the quest in the log ties one, a hulking laborer appears at the
-- edge of the canyon and pulls it out of the water. The places of the laborers are ESTIMATES on the edge above the lizards (the spell reaches 40 yards),
-- so are the speed of the lift and the time until the next lizard lies there.
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry`=39464;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=39464;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(39464,73945,1,0);
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=18 AND `SourceGroup`=39464) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry`=73945);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,39464,73945,0,0,9,0,25236,0,0,0,0,0,'','Drowned Thunder Lizard - Click only with quest 25236 in the log'),
(13,1,73945,0,0,31,0,3,24021,0,0,0,0,'','Attach Tether - Laborer appears at the nearest marker on the edge');
DELETE FROM `creature` WHERE `guid` BETWEEN 474820 AND 474839;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474820,24021,1,14,0,1,0,1,169,0,-1,0,0,824,-4080,19.88,0,120,0,0,1,0,0),
(474821,24021,1,14,0,1,0,1,169,0,-1,0,0,968,-4200,22.73,0,120,0,0,1,0,0),
(474822,24021,1,14,0,1,0,1,169,0,-1,0,0,944,-4288,20.26,0,120,0,0,1,0,0),
(474823,24021,1,14,0,1,0,1,169,0,-1,0,0,736,-4024,30.35,0,120,0,0,1,0,0),
(474824,24021,1,14,0,1,0,1,169,0,-1,0,0,840,-4016,21.94,0,120,0,0,1,0,0),
(474825,24021,1,14,0,1,0,1,169,0,-1,0,0,752,-4104,24.27,0,120,0,0,1,0,0),
(474826,24021,1,14,0,1,0,1,169,0,-1,0,0,928,-4016,18.84,0,120,0,0,1,0,0),
(474827,24021,1,14,0,1,0,1,169,0,-1,0,0,968,-4104,19.89,0,120,0,0,1,0,0),
(474828,24021,1,14,0,1,0,1,169,0,-1,0,0,856,-4056,28.59,0,120,0,0,1,0,0),
(474829,24021,1,14,0,1,0,1,169,0,-1,0,0,976,-4056,24.89,0,120,0,0,1,0,0),
(474830,24021,1,14,0,1,0,1,169,0,-1,0,0,808,-4056,24.6,0,120,0,0,1,0,0),
(474831,24021,1,14,0,1,0,1,169,0,-1,0,0,896,-4160,17.91,0,120,0,0,1,0,0),
(474832,24021,1,14,0,1,0,1,169,0,-1,0,0,936,-4128,24.36,0,120,0,0,1,0,0),
(474833,24021,1,14,0,1,0,1,169,0,-1,0,0,888,-4000,14.8,0,120,0,0,1,0,0),
(474834,24021,1,14,0,1,0,1,169,0,-1,0,0,936,-4072,-4.29,0,120,0,0,1,0,0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39464 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39464,0,0,0,0,0,100,0,4000,7000,22000,25000,0,11,73958,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - In Combat - Cast ''Lightning Discharge'''),
(39464,0,1,0,73,0,100,0,0,0,0,0,0,80,3946400,2,0,0,0,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - On Spellclick - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3946400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3946400,9,0,0,0,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - On Script - Remove Npc Flag Spellclick'),
(3946400,9,1,0,0,0,100,0,500,500,0,0,0,86,73951,2,19,39465,50,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - On Script - Laborer: Cast ''Drowned Thunder Lizard - Effect'' on Self'),
(3946400,9,3,0,0,0,100,0,1500,1500,0,0,0,60,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - On Script - Disable Gravity'),
(3946400,9,4,0,0,0,100,0,0,0,0,0,0,69,1,0,1,0,40,0,1,0,0,0,0,0,28,0,'Drowned Thunder Lizard - On Script - Lifted out of the Water'),
(3946400,9,5,0,0,0,100,0,7000,7000,0,0,0,41,500,0,0,0,0,0,19,39465,50,0,0,0,0,0,'Drowned Thunder Lizard - On Script - Laborer: Despawn'),
(3946400,9,6,0,0,0,100,0,0,0,0,0,0,41,0,45,0,0,0,0,1,0,0,0,0,0,0,0,'Drowned Thunder Lizard - On Script - Despawn');

-- Saving the Young (24623): the Bloodtalon Whistle did nothing, so the story of the Echo Isles ended here. The hatchlings hear it now, answer with one of the lines of the
-- original and run after the player. The time for which they follow is an ESTIMATE.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=39157;
DELETE FROM `smart_scripts` WHERE `entryorguid`=39157 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39157,0,0,1,8,0,100,1,70874,0,0,0,0,33,39157,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lost Bloodtalon Hatchling - On Spellhit ''Bloodtalon Whistle'' - Quest Credit ''Saving the Young'' (No Repeat)'),
(39157,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lost Bloodtalon Hatchling - On Spellhit ''Bloodtalon Whistle'' - Emote Line 0'),
(39157,0,2,3,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lost Bloodtalon Hatchling - On Spellhit ''Bloodtalon Whistle'' - Set Run'),
(39157,0,3,4,61,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Lost Bloodtalon Hatchling - On Spellhit ''Bloodtalon Whistle'' - Follow the Player'),
(39157,0,4,0,61,0,100,0,0,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lost Bloodtalon Hatchling - On Spellhit ''Bloodtalon Whistle'' - Despawn after 20 Seconds');
DELETE FROM `creature_text` WHERE `CreatureID`=39157;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(39157,0,0,'%s bobbles after you happily.',16,0,100,0,0,0,37732,0,'Lost Bloodtalon Hatchling'),
(39157,0,1,'%s yips in appreciation.',16,0,100,0,0,0,37760,0,'Lost Bloodtalon Hatchling'),
(39157,0,2,'%s bounces up and down.',16,0,100,0,0,0,37761,0,'Lost Bloodtalon Hatchling'),
(39157,0,3,'%s lets out a little screech.',16,0,100,0,0,0,37762,0,'Lost Bloodtalon Hatchling'),
(39157,0,4,'%s waves its horn at you.',16,0,100,0,0,0,37763,0,'Lost Bloodtalon Hatchling'),
(39157,0,5,'%s skips after you.',16,0,100,0,0,0,37764,0,'Lost Bloodtalon Hatchling'),
(39157,0,6,'%s almost falls on his face in excitement.',16,0,100,0,0,0,37765,0,'Lost Bloodtalon Hatchling'),
(39157,0,7,'%s taps his little claws on the ground as he runs to you.',16,0,100,0,0,0,37766,0,'Lost Bloodtalon Hatchling');

-- Territorial Fetish (24813): the fetish belongs on a flag of the Spitescale; without the target it could be placed anywhere. A flag that has one is not used again for a
-- minute (ESTIMATE).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (70874,72070);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70874,0,0,31,0,3,39157,0,0,0,0,'','Bloodtalon Whistle - Heard by the Lost Bloodtalon Hatchlings'),
(13,1,72070,0,0,31,0,3,38560,0,0,0,0,'','Place Territorial Fetish - On the flags of the Spitescale');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38560;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38560 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38560,0,0,0,8,0,100,0,72070,0,0,0,0,41,1000,60,0,0,0,0,1,0,0,0,0,0,0,0,'Spitescale Flag Bunny - On Spellhit ''Place Territorial Fetish'' - Despawn for a Minute');

-- An Ancient Enemy (24814): the fight against Zar'jira could be won, but it was Vol'jin alone who fought. He even called out a line of Vanira, for which there is no male text
-- (an empty line), Vanira and Zuni stood in the back, the fires were only a number, Zuni did not die, and Vanira did not bring anybody back to Darkspear Hold (her
-- menu had no effect). Now the witch freezes Vanira and Zuni and draws power from Vol'jin (Deluge of Shadow, Frozen Torrent), the fires can be used while she does it,
-- at the end Zuni runs to the fires and is killed. The order of the lines is that of the original; the moments (60 and 15 percent, the seconds), the prison of ice and
-- the healing of Vanira are ESTIMATES. If nobody stamps out the fires, she stops after 60 seconds (ESTIMATE).
DELETE FROM `creature_text` WHERE (`CreatureID`=38225 AND `GroupID` IN (2,5,6)) OR (`CreatureID`=38306 AND `GroupID` IN (1,4,5,6)) OR `CreatureID` IN (38437,38423);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(38225,5,0,'I been waitin'' a long time for a chance to avenge my father. A great weight has been lifted from my shoulders.',12,0,100,1,0,0,0,38833,0,'Vol''jin'),
(38225,6,0,'I must be returnin'' ta Darkspear Hold. Please meet me there once Vanira is done with her healin'' of the boy.',12,0,100,1,0,0,0,38834,0,'Vol''jin'),
(38306,1,0,'What is this?! Release me!',14,0,100,0,0,0,0,38822,0,'Zar''jira'),
(38306,1,1,'You were a fool to touch my fires! When Vol''jin falls, you know who dies next!',14,0,100,0,0,0,0,38821,0,'Zar''jira'),
(38306,4,0,'You are weak Vol''jin, like your father was weak. Today I will finish what I started long ago - the Darkspear shall be wiped from existence!',14,0,100,0,0,0,0,38294,0,'Zar''jira'),
(38306,5,0,'Leave the fire alone, pesky trolls! Just give up and die.',14,0,100,0,0,0,0,38819,0,'Zar''jira'),
(38306,6,0,'Not so fast, little troll!',14,0,100,0,0,0,0,39045,0,'Zar''jira'),
(38437,0,0,'Take care of her spirits! We be handlin'' Zar''jira.',14,0,100,0,0,0,0,38826,0,'Vanira'),
(38437,1,0,'ZUNI! NOOOO!',14,0,100,0,0,0,0,39044,0,'Vanira'),
(38437,2,0,'I''m afraid there''s nothin'' I can do for our brother... her power tore away at his soul.',12,0,100,0,0,0,0,38835,0,'Vanira'),
(38437,3,0,'I''ll send some watchers ta get his body so we can offer a proper farewell... I wish I could do more.',12,0,100,0,0,0,0,38836,0,'Vanira'),
(38437,4,0,'Vol''jin rushed off in eagerness, but I can take us back to safety. Just give me the word when ya ready, mon.',12,0,100,1,0,0,0,38837,0,'Vanira'),
(38423,0,0,'I''ll get the fires dis time!',14,0,100,0,0,0,0,39043,0,'Zuni');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38437,38423,38966);
-- The fires can only be used while the witch draws power from them.
UPDATE `gameobject_template_addon` SET `flags`=16 WHERE `entry` IN (202215,202216,202217);
-- One click counted twice (use and report of the use).
UPDATE `smart_scripts` SET `event_param1`=1 WHERE `entryorguid` IN (202215,202216,202217) AND `source_type`=1 AND `id`=0 AND `event_type`=64;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38306 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38306,0,0,1,38,0,100,0,1,1,0,0,0,19,832,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Data Set 1 1 - Remove Unit Flags'),
(38306,0,1,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,38225,150,0,0,0,0,0,'Zar''jira - On Data Set 1 1 - Start Attacking'),
(38306,0,2,0,0,0,100,0,4000,4000,14000,16000,0,12,38302,4,30000,0,0,0,1,0,0,0,6,5,0.3,0,'Zar''jira - In Combat - Summon Creature ''Manifestation of the Sea Witch'''),
(38306,0,3,0,0,0,100,0,4000,4000,14000,16000,0,12,38302,4,30000,0,0,0,1,0,0,0,-6,5,0.3,0,'Zar''jira - In Combat - Summon Creature ''Manifestation of the Sea Witch'''),
(38306,0,4,0,0,0,100,1,5000,5000,0,0,0,45,1,1,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - In Combat - Set Data 1 1 (Vanira) (No Repeat)'),
(38306,0,5,0,2,0,100,1,0,60,0,0,0,80,3830600,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - Between 0-60% Health - Run Script (No Repeat)'),
(38306,0,6,0,0,1,100,0,3000,3000,4000,4000,0,86,11986,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - In Combat - Cast ''Healing Wave'' (Phase 1)'),
(38306,0,7,0,38,1,100,0,2,1,0,0,0,63,1,1,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Data Set 2 1 - Increase Counter 1 (Phase 1)'),
(38306,0,8,0,77,1,100,0,1,1,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Counter 1 Reached 1 - Say Line 5 (Phase 1)'),
(38306,0,9,0,77,1,100,0,1,3,0,0,0,80,3830601,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Counter 1 Reached 3 - Run Script (Phase 1)'),
(38306,0,10,0,59,1,100,0,1,0,0,0,0,80,3830601,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Timed Event 1 - Run Script (Phase 1)'),
(38306,0,11,0,2,0,100,1,0,15,0,0,0,80,3830602,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - Between 0-15% Health - Run Script (No Repeat)'),
(38306,0,12,13,6,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Just Died - Say Line 3'),
(38306,0,13,14,61,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,19,38225,150,0,0,0,0,0,'Zar''jira - On Just Died - Set Data 1 2 (Vol''jin)'),
(38306,0,14,15,61,0,100,0,0,0,0,0,0,45,1,4,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - On Just Died - Set Data 1 4 (Vanira)'),
(38306,0,15,0,61,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202215,0,60,0,0,0,0,'Zar''jira - On Just Died - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,16,17,25,0,100,0,0,0,0,0,0,18,832,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Reset - Set Unit Flags'),
(38306,0,17,18,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Reset - Set Event Phase 0'),
(38306,0,18,0,61,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Reset - Reset Counter 1'),
(38306,0,19,20,7,0,100,0,0,0,0,0,0,45,1,9,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - On Evade - Set Data 1 9 (Vanira)'),
(38306,0,20,21,61,0,100,0,0,0,0,0,0,45,1,9,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Evade - Set Data 1 9 (Zuni)'),
(38306,0,21,0,61,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202215,0,60,0,0,0,0,'Zar''jira - On Evade - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,22,0,6,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202216,0,60,0,0,0,0,'Zar''jira - On Just Died - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,23,0,6,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202217,0,60,0,0,0,0,'Zar''jira - On Just Died - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,24,0,7,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202216,0,60,0,0,0,0,'Zar''jira - On Evade - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,25,0,7,0,100,0,0,0,0,0,0,105,16,0,0,0,0,0,13,202217,0,60,0,0,0,0,'Zar''jira - On Evade - Add Not Selectable Flag (Naga Brazier)'),
(38306,0,26,0,6,0,100,0,0,0,0,0,0,41,50000,30,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Just Died - Despawn In 50000 ms, Respawn In 30 s');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3830600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3830600,9,0,0,0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Set Event Phase 1'),
(3830600,9,1,0,0,0,100,0,0,0,0,0,0,63,1,0,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Reset Counter 1'),
(3830600,9,2,0,0,0,100,0,0,0,0,0,0,11,72045,1,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Cast ''Frozen Torrent'''),
(3830600,9,3,0,0,0,100,0,500,500,0,0,0,45,1,2,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 2 (Vanira)'),
(3830600,9,4,0,0,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 2 (Zuni)'),
(3830600,9,5,0,0,0,100,0,1500,1500,0,0,0,11,72044,1,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Cast ''Deluge of Shadow'''),
(3830600,9,6,0,0,0,100,0,0,0,0,0,0,106,16,0,0,0,0,0,13,202215,0,60,0,0,0,0,'Zar''jira - On Script - Remove Not Selectable Flag (Naga Brazier)'),
(3830600,9,7,0,0,0,100,0,0,0,0,0,0,106,16,0,0,0,0,0,13,202216,0,60,0,0,0,0,'Zar''jira - On Script - Remove Not Selectable Flag (Naga Brazier)'),
(3830600,9,8,0,0,0,100,0,0,0,0,0,0,106,16,0,0,0,0,0,13,202217,0,60,0,0,0,0,'Zar''jira - On Script - Remove Not Selectable Flag (Naga Brazier)'),
(3830600,9,9,0,0,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Create Timed Event 1'),
(3830600,9,10,0,0,0,100,0,500,500,0,0,0,45,1,3,0,0,0,0,19,38225,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 3 (Vol''jin)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3830601 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3830601,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Set Event Phase 2'),
(3830601,9,1,0,0,0,100,0,0,0,0,0,0,92,0,72044,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Interrupt Spell ''Deluge of Shadow'''),
(3830601,9,2,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Say Line 1'),
(3830601,9,3,0,0,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 3 (Vanira)'),
(3830601,9,4,0,0,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 3 (Zuni)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3830602 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3830602,9,0,0,0,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Set Event Phase 3'),
(3830602,9,1,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Say Line 2'),
(3830602,9,2,0,0,0,100,0,0,0,0,0,0,45,1,3,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 3 (Zuni)'),
(3830602,9,3,0,0,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,19,38437,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 2 (Vanira)'),
(3830602,9,4,0,0,0,100,0,0,0,0,0,0,11,72044,1,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Cast ''Deluge of Shadow'''),
(3830602,9,5,0,0,0,100,0,500,500,0,0,0,45,1,5,0,0,0,0,19,38225,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 5 (Vol''jin)'),
(3830602,9,6,0,0,0,100,0,1500,1500,0,0,0,45,1,4,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 4 (Zuni)'),
(3830602,9,7,0,0,0,100,0,2500,2500,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Say Line 6'),
(3830602,9,8,0,0,0,100,0,500,500,0,0,0,11,72045,1,0,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Cast ''Frozen Torrent'''),
(3830602,9,9,0,0,0,100,0,1500,1500,0,0,0,51,0,0,0,0,0,0,19,38423,150,0,0,0,0,0,'Zar''jira - On Script - Kill Zuni'),
(3830602,9,10,0,0,0,100,0,0,0,0,0,0,92,0,72045,1,0,0,0,1,0,0,0,0,0,0,0,'Zar''jira - On Script - Interrupt Spell ''Frozen Torrent'''),
(3830602,9,11,0,0,0,100,0,1000,1000,0,0,0,45,1,6,0,0,0,0,19,38225,150,0,0,0,0,0,'Zar''jira - On Script - Set Data 1 6 (Vol''jin)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (72044,72045);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,72044,0,0,31,0,3,38225,0,0,0,0,'','Deluge of Shadow - target must be Vol''jin'),
(13,1,72045,0,0,31,0,3,38423,0,0,0,0,'','Frozen Torrent - target must be Zuni'),
(13,1,72045,0,1,31,0,3,38437,0,0,0,0,'','Frozen Torrent - target can be Vanira');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38225 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38225,0,0,1,62,0,100,0,11020,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Close Gossip'),
(38225,0,1,2,61,0,100,0,0,0,0,0,0,11,73589,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Cast ''Vol''jin Dialogue Credit'''),
(38225,0,2,3,61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Remove Npc Flag Gossip'),
(38225,0,3,0,61,0,100,0,0,0,0,0,0,80,3822500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Run Script'),
(38225,0,4,10,38,0,100,0,1,2,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Data Set 1 2 - Set Home Position'),
(38225,0,5,0,38,0,100,0,1,3,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Data Set 1 3 - Say Line 3'),
(38225,0,6,0,38,0,100,0,1,5,0,0,0,11,47854,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Data Set 1 5 - Cast ''Prison of Ice'''),
(38225,0,7,8,25,0,100,0,0,0,0,0,0,82,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Reset - Add Npc Flag Gossip'),
(38225,0,8,0,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Reset - Restore Faction'),
(38225,0,9,0,38,0,100,0,1,6,0,0,0,28,47854,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Data Set 1 6 - Remove Aura ''Prison of Ice'''),
(38225,0,10,0,61,0,100,0,0,0,0,0,0,80,3822501,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Data Set 1 2 - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3822500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3822500,9,0,0,0,0,100,0,500,500,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 0'),
(3822500,9,1,0,0,0,100,0,9000,9000,0,0,0,1,4,0,0,0,0,0,19,38306,100,0,0,0,0,0,'Vol''jin - On Script - Say Line 4 (Zar''jira)'),
(3822500,9,2,0,0,0,100,0,9000,9000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 1'),
(3822500,9,3,0,0,0,100,0,5000,5000,0,0,0,45,1,1,0,0,0,0,19,38306,100,0,0,0,0,0,'Vol''jin - On Script - Set Data 1 1 (Zar''jira)'),
(3822500,9,4,0,0,0,100,0,200,200,0,0,0,2,495,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Set Faction'),
(3822500,9,5,0,0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,38306,100,0,0,0,0,0,'Vol''jin - On Script - Start Attacking'),
(3822500,9,6,0,0,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,19,38437,60,0,0,0,0,0,'Vol''jin - On Script - Set Data 1 5 (Vanira)'),
(3822500,9,7,0,0,0,100,0,0,0,0,0,0,45,1,5,0,0,0,0,19,38423,60,0,0,0,0,0,'Vol''jin - On Script - Set Data 1 5 (Zuni)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3822501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3822501,9,0,0,0,0,100,0,0,0,0,0,0,11,73534,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Cast ''Sea Witch Kill Credit'''),
(3822501,9,1,0,0,0,100,0,0,0,0,0,0,28,47854,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Remove Aura ''Prison of Ice'''),
(3822501,9,2,0,0,0,100,0,2500,2500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 4'),
(3822501,9,3,0,0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 5'),
(3822501,9,4,0,0,0,100,0,8000,8000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 6'),
(3822501,9,5,0,0,0,100,0,6000,6000,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Set Run On'),
(3822501,9,6,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-776,-5633,15.5,0,'Vol''jin - On Script - Move To Position'),
(3822501,9,7,0,0,0,100,0,9000,9000,0,0,0,41,0,60,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Despawn, Respawn In 60 s');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38437 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38437,0,0,1,38,0,100,0,1,5,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 5 - Set Event Phase 1'),
(38437,0,1,2,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 5 - Set Run On'),
(38437,0,2,0,61,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-721,-5595,25.6,0,'Vanira - On Data Set 1 5 - Move To Position'),
(38437,0,3,0,60,1,100,0,8000,9000,7000,9000,0,11,71985,0,0,0,0,0,19,38225,40,0,0,0,0,0,'Vanira - On Update - Cast ''Lesser Healing Wave'' (Phase 1)'),
(38437,0,4,0,38,0,100,0,1,1,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 1 - Say Line 0'),
(38437,0,5,6,38,0,100,0,1,2,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 2 - Set Event Phase 2'),
(38437,0,6,0,61,0,100,0,0,0,0,0,0,11,47854,3,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 2 - Cast ''Prison of Ice'''),
(38437,0,7,8,38,0,100,0,1,3,0,0,0,28,47854,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 3 - Remove Aura ''Prison of Ice'''),
(38437,0,8,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 3 - Set Event Phase 1'),
(38437,0,9,0,38,0,100,0,1,4,0,0,0,80,3843700,2,1,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 4 - Run Script'),
(38437,0,10,0,38,0,100,0,1,9,0,0,0,41,0,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Data Set 1 9 - Despawn, Respawn In 2 s'),
(38437,0,11,12,62,0,100,0,11107,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vanira - On Gossip Option 0 Selected - Close Gossip'),
(38437,0,12,0,61,0,100,0,0,0,0,0,0,11,73334,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vanira - On Gossip Option 0 Selected - Cast ''Vanira''s Call'''),
(38437,0,13,0,34,0,100,0,8,1,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Point 1 Reached - Set Home Position');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3843700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3843700,9,0,0,0,0,100,0,0,0,0,0,0,28,47854,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Remove Aura ''Prison of Ice'''),
(3843700,9,1,0,0,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Set Event Phase 0'),
(3843700,9,2,0,0,0,100,0,1000,1000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Say Line 1'),
(3843700,9,3,0,0,0,100,0,0,0,0,0,0,69,2,0,0,2,0,0,19,38423,60,1,0,0,0,0,'Vanira - On Script - Move To Zuni'),
(3843700,9,4,0,0,0,100,0,4000,4000,0,0,0,90,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Set Flag Standstate Kneel'),
(3843700,9,5,0,0,0,100,0,28000,28000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Say Line 2'),
(3843700,9,6,0,0,0,100,0,7000,7000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Say Line 3'),
(3843700,9,7,0,0,0,100,0,8000,8000,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Remove Flag Standstate Kneel'),
(3843700,9,8,0,0,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Say Line 4'),
(3843700,9,9,0,0,0,100,0,5000,5000,0,0,0,41,0,35,0,0,0,0,19,38423,60,1,0,0,0,0,'Vanira - On Script - Despawn, Respawn In 35 s (Zuni)'),
(3843700,9,10,0,0,0,100,0,30000,30000,0,0,0,41,0,2,0,0,0,0,1,0,0,0,0,0,0,0,'Vanira - On Script - Despawn, Respawn In 2 s');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38423 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38423,0,0,1,38,0,100,0,1,5,0,0,0,2,495,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 5 - Set Faction'),
(38423,0,1,2,61,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 5 - Set Invincibility Hp 1'),
(38423,0,2,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,38306,100,0,0,0,0,0,'Zuni - On Data Set 1 5 - Start Attacking'),
(38423,0,3,0,38,0,100,0,1,2,0,0,0,11,47854,3,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 2 - Cast ''Prison of Ice'''),
(38423,0,4,0,38,0,100,0,1,3,0,0,0,28,47854,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 3 - Remove Aura ''Prison of Ice'''),
(38423,0,5,0,38,0,100,0,1,4,0,0,0,80,3842300,2,1,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 4 - Run Script'),
(38423,0,6,0,38,0,100,0,1,9,0,0,0,41,0,2,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Data Set 1 9 - Despawn, Respawn In 2 s'),
(38423,0,7,0,7,0,100,0,0,0,0,0,0,41,1000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Evade - Despawn, Respawn In 2 s');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3842300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3842300,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Say Line 0'),
(3842300,9,1,0,0,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Remove Invincibility'),
(3842300,9,2,0,0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Set React State Passive'),
(3842300,9,3,0,0,0,100,0,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Stop Auto Attack'),
(3842300,9,4,0,0,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Stop Combat Movement'),
(3842300,9,5,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Zuni - On Script - Set Run On'),
(3842300,9,6,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,-706.5,-5580.5,25.6,0,'Zuni - On Script - Move To Position');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=38437 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND ((`SourceGroup`=11107 AND `SourceEntry`=0) OR (`SourceGroup`=11126 AND `SourceEntry`=0));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,10,38437,0,0,29,1,38423,60,1,0,0,0,'','Vanira - run the script of the farewell only if Zuni is dead'),
(15,11107,0,0,0,28,0,24814,0,0,0,0,0,'','Vanira - show option 0 if quest 24814 is complete'),
(15,11107,0,0,1,8,0,24814,0,0,0,0,0,'','Vanira - show option 0 if quest 24814 is rewarded'),
(15,11126,0,0,0,8,0,24814,0,0,0,0,0,'','Vol''jin - show option 0 if quest 24814 is rewarded');

-- The talk of Vol'jin with the vision of Thrall after An Ancient Enemy (24814) was missing completely, and so was the option to see it again. The vision appears at the
-- marker in front of Vol'jin; the pauses between the lines are ESTIMATES.
DELETE FROM `creature_text` WHERE `CreatureID` IN (38966,38939);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(38966,0,0,'Tha Sea Witch is dead, our home is reclaimed, but our future still be uncertain.',12,0,100,1,0,0,0,38876,0,'Vol''jin'),
(38966,1,0,'I''ve no love for Garrosh, dat much is sure, but leavin'' tha Horde is not a decision I be takin'' lightly.',12,0,100,1,0,0,0,38878,0,'Vol''jin'),
(38966,2,0,'Dere''s only one with tha answers I seek. Ya can stay and watch if ya like.',12,0,100,1,0,0,0,38877,0,'Vol''jin'),
(38966,3,0,'Thrall!  I am glad ya be well.  Dere were rumors otherwise.',12,0,100,1,0,0,0,38880,0,'Vol''jin'),
(38966,4,0,'I must beg ya council, my friend.  I can''t be standin'' by Garrosh while he be turnin'' our people against each other for tha sake of war.  My respect for you does not extend to dis new Horde... I am tinkin'' of leadin'' my people away.',12,0,100,1,0,0,0,38882,0,'Vol''jin'),
(38966,5,0,'I understand, brotha. I will tink on this and be troublin'' ya no furtha. You have a world to be savin''.',12,0,100,1,0,0,0,38885,0,'Vol''jin'),
(38966,6,0,'Ya be strong and proud, youngblood.  Tha Darkspear will be honored ta have you fight beside d''em.',12,0,100,1,0,0,0,38887,0,'Vol''jin'),
(38966,7,0,'Dese be dark times, but our people will be stayin'' with tha Horde for tha good of all.',12,0,100,1,0,0,0,38889,0,'Vol''jin'),
(38966,8,0,'Thrall''s words be true. Dey always be. The Horde is much more den a few old, stubborn leaders and a handful of heroes from Northrend. The people be cryin'' Garrosh''s name... at least for now.',12,0,100,1,0,0,0,38890,0,'Vol''jin'),
(38966,9,0,'Still, I be hopin'' Thrall will return to us one day. Tha future right now be lookin'' very grim... and very bloody.',12,0,100,1,0,0,0,43777,0,'Vol''jin'),
(38966,10,0,'Go now. Make tha Darkspear proud. Dere are many wars ahead of us, an'' I''m sure ya be havin'' a part to play in all of dem.',12,0,100,1,0,0,0,43778,0,'Vol''jin'),
(38939,0,0,'Vol''jin.  It''s good to see you, brother.',12,0,100,1,0,0,0,42871,0,'Vision of Thrall'),
(38939,1,0,'Indeed.  Someone did try to kill me, but that is not my greatest concern at this moment.  The world itself calls for my aid.',12,0,100,1,0,0,0,38879,0,'Vision of Thrall'),
(38939,2,0,'Vol''jin, I chose Garrosh because he has the strength to lead our people in these trying times.',12,0,100,1,0,0,0,38881,0,'Vision of Thrall'),
(38939,3,0,'For all my supposed wisdom, there have been moments that I''ve barely been able to hold the Horde together. The Wrath Gate and Undercity displayed that clearly enough.',12,0,100,1,0,0,0,38883,0,'Vision of Thrall'),
(38939,4,0,'The Horde cries for a hero of old. An orc of true blood that will bow to no human and bear no betrayal. A warrior that will make our people proud again. Garrosh can be that hero.',12,0,100,1,0,0,0,38884,0,'Vision of Thrall'),
(38939,5,0,'I did not make this decision lightly, Vol''jin. I know our alliances will suffer for it. I know the Horde will be irreversibly changed. But I made this choice with confidence that Garrosh is exactly what the Horde needs.',12,0,100,1,0,0,0,43775,0,'Vision of Thrall'),
(38939,6,0,'I''m trusting you and the other leaders to not let this divide our people. You are stronger than that.',12,0,100,1,0,0,0,43776,0,'Vision of Thrall'),
(38939,7,0,'Throm''ka, old friend.',12,0,100,2,0,0,0,38888,0,'Vision of Thrall');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11126 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` SELECT 11126,o.`OptionID`,o.`OptionIcon`,o.`OptionText`,o.`OptionBroadcastTextID`,o.`OptionType`,o.`OptionNpcFlag`,o.`ActionMenuID`,o.`ActionPoiID`,o.`BoxCoded`,o.`BoxMoney`,o.`BoxText`,o.`BoxBroadcastTextID`,o.`VerifiedBuild` FROM `gossip_menu_option` o WHERE o.`MenuID`=11127 AND o.`OptionID`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=38966 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38966,0,0,0,20,0,100,0,24814,0,0,0,0,80,3896600,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Quest ''An Ancient Enemy'' Finished - Run Script'),
(38966,0,1,2,62,0,100,0,11126,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Close Gossip'),
(38966,0,2,0,61,0,100,0,0,0,0,0,0,80,3896600,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Gossip Option 0 Selected - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3896600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3896600,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 0'),
(3896600,9,1,0,0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 1'),
(3896600,9,2,0,0,0,100,0,7000,7000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 2'),
(3896600,9,3,0,0,0,100,0,5000,5000,0,0,0,12,38939,3,98000,0,0,0,8,0,0,0,-1322.48,-5608.93,25.0355,0.8378,'Vol''jin - On Script - Summon Creature ''Vision of Thrall'''),
(3896600,9,4,0,0,0,100,0,0,0,0,0,0,86,73158,2,19,38939,30,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Cast ''Vol''jin''s Vision Smoke'' (Vision of Thrall)'),
(3896600,9,5,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 0 (Vision of Thrall)'),
(3896600,9,6,0,0,0,100,0,5000,5000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 3'),
(3896600,9,7,0,0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 1 (Vision of Thrall)'),
(3896600,9,8,0,0,0,100,0,9000,9000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 4'),
(3896600,9,9,0,0,0,100,0,13000,13000,0,0,0,1,2,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 2 (Vision of Thrall)'),
(3896600,9,10,0,0,0,100,0,8000,8000,0,0,0,1,3,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 3 (Vision of Thrall)'),
(3896600,9,11,0,0,0,100,0,11000,11000,0,0,0,1,4,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 4 (Vision of Thrall)'),
(3896600,9,12,0,0,0,100,0,12000,12000,0,0,0,1,5,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 5 (Vision of Thrall)'),
(3896600,9,13,0,0,0,100,0,13000,13000,0,0,0,1,6,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 6 (Vision of Thrall)'),
(3896600,9,14,0,0,0,100,0,8000,8000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 5'),
(3896600,9,15,0,0,0,100,0,7000,7000,0,0,0,1,7,0,0,0,0,0,19,38939,30,0,0,0,0,0,'Vol''jin - On Script - Say Line 7 (Vision of Thrall)'),
(3896600,9,16,0,0,0,100,0,6000,6000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 6'),
(3896600,9,17,0,0,0,100,0,7000,7000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 7'),
(3896600,9,18,0,0,0,100,0,7000,7000,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 8'),
(3896600,9,19,0,0,0,100,0,11000,11000,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 9'),
(3896600,9,20,0,0,0,100,0,8000,8000,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Vol''jin - On Script - Say Line 10');

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Mulgore
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Wildmane Cleansing (24524): the Wildmane Water Well was missing, so its totem could not be used, and nobody came to Thunder Bluff with the story of Mulgore.
-- The places of the well and of its light are those of the data of older versions; the two other wells stand at the same places in both.
DELETE FROM `gameobject` WHERE `guid` IN (472790,472791);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(472790,2909,1,215,398,1,0,1,169,0,-1,-753.649,-149.057,-29.6249,3.14159,0,0,1,0.00000126759,300,255,1),
(472791,2904,1,215,398,1,0,1,169,0,-1,-753.256,-149.158,-29.0568,3.08918,0,0,0.999657,0.0262031,300,255,1);

-- Rite of Vision (20441): the Water of Vision calls a wolf spirit that carries the player to Camp Sungraze. The wolf was no vehicle and had no script, it only stood there.
-- Vehicle 552 is the one next to those of the eagle spirit (550) and of the other creatures of the same patch, has the same seat as the eagle and belongs to nobody else.
-- The way across the plains and the speed are ESTIMATES.
UPDATE `creature_template` SET `AIName`='SmartAI',`VehicleId`=552,`unit_flags`=33554432,`speed_run`=2.5 WHERE `entry`=36834;
DELETE FROM `smart_scripts` WHERE `entryorguid`=36834 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36834,0,0,1,27,0,100,0,0,0,0,0,0,11,69324,2,0,0,0,0,1,0,0,0,0,0,0,0,'Wolf Spirit - On Passenger Boarded - Cast ''Spirit Form'' on Self'),
(36834,0,1,0,61,0,100,0,0,0,0,0,0,53,1,36834,0,0,0,0,1,0,0,0,0,0,0,0,'Wolf Spirit - On Passenger Boarded - Run to Camp Sungraze'),
(36834,0,2,3,58,0,100,0,0,36834,0,0,0,11,50630,2,0,0,0,0,1,0,0,0,0,0,0,0,'Wolf Spirit - On Path Ended - Cast ''Eject All Passengers'''),
(36834,0,3,0,61,0,100,0,0,0,0,0,0,41,1500,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wolf Spirit - On Path Ended - Despawn'),
(36834,0,4,0,28,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wolf Spirit - On Passenger Removed - Despawn');
DELETE FROM `waypoints` WHERE `entry`=36834;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(36834,1,-2211.901,-406.324,-8.035,'Wolf Spirit'),
(36834,2,-2187.901,-406.389,-4.526,'Wolf Spirit'),
(36834,3,-2148.101,-402.38,-2.923,'Wolf Spirit'),
(36834,4,-2108.271,-398.786,-9.125,'Wolf Spirit'),
(36834,5,-2088.294,-397.818,-13.916,'Wolf Spirit'),
(36834,6,-2048.357,-395.588,-13.916,'Wolf Spirit'),
(36834,7,-2032.389,-394.578,-4.691,'Wolf Spirit'),
(36834,8,-1992.469,-392.053,-3.65,'Wolf Spirit'),
(36834,9,-1960.0,-390.0,-3.585,'Wolf Spirit'),
(36834,10,-1920.084,-392.603,-1.954,'Wolf Spirit'),
(36834,11,-1880.168,-395.206,-7.17,'Wolf Spirit'),
(36834,12,-1840.253,-397.809,-8.383,'Wolf Spirit'),
(36834,13,-1800.485,-402.109,-11.544,'Wolf Spirit'),
(36834,14,-1760.674,-405.792,-13.206,'Wolf Spirit'),
(36834,15,-1720.692,-407.005,-17.217,'Wolf Spirit'),
(36834,16,-1680.762,-409.356,-22.595,'Wolf Spirit'),
(36834,17,-1640.831,-411.708,-28.421,'Wolf Spirit'),
(36834,18,-1600.901,-414.059,-38.069,'Wolf Spirit'),
(36834,19,-1560.97,-416.41,-41.323,'Wolf Spirit'),
(36834,20,-1521.04,-418.761,-45.14,'Wolf Spirit'),
(36834,21,-1480.099,-421.99,-45.823,'Wolf Spirit'),
(36834,22,-1440.298,-425.97,-47.03,'Wolf Spirit'),
(36834,23,-1400.497,-429.95,-48.668,'Wolf Spirit'),
(36834,24,-1360.696,-433.93,-49.885,'Wolf Spirit'),
(36834,25,-1320.895,-437.91,-52.107,'Wolf Spirit'),
(36834,26,-1281.094,-441.891,-50.089,'Wolf Spirit'),
(36834,27,-1241.204,-444.512,-49.643,'Wolf Spirit'),
(36834,28,-1201.223,-445.773,-43.015,'Wolf Spirit'),
(36834,29,-1161.243,-447.035,-36.598,'Wolf Spirit'),
(36834,30,-1133.256,-447.918,-37.515,'Wolf Spirit'),
(36834,31,-1093.38,-445.52,-28.105,'Wolf Spirit'),
(36834,32,-1053.775,-450.667,-32.875,'Wolf Spirit'),
(36834,33,-1014.695,-459.195,-40.775,'Wolf Spirit'),
(36834,34,-970.917,-463.273,-47.759,'Wolf Spirit'),
(36834,35,-931.047,-466.498,-44.066,'Wolf Spirit'),
(36834,36,-891.34,-470.577,-37.913,'Wolf Spirit'),
(36834,37,-848.676,-481.312,-31.32,'Wolf Spirit'),
(36834,38,-807.0,-489.5,-31.9,'Wolf Spirit');

-- The Demon Scarred Cloak (770): the wolf Ghost Howl, who carries the cloak that starts the quest, was missing. He roams the plains north of Thunder Bluff.
-- The place and the way are those of the data of older versions; he comes back after 5 minutes like the other animals of this zone with a name (ESTIMATE).
DELETE FROM `creature` WHERE `guid`=474840;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseUseFlags`,`phaseMask`,`PhaseId`,`PhaseGroup`,`terrainSwapMap`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(474840,3056,1,215,215,1,0,1,169,0,-1,0,0,-758.331,132.167,2.77833,6.16915,300,0,0,1,0,2);
DELETE FROM `creature_addon` WHERE `guid`=474840;
INSERT INTO `creature_addon` (`guid`,`waypointPathId`) VALUES
(474840,237325);
DELETE FROM `waypoint_data` WHERE `id`=237325;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`) VALUES
(237325,1,-758.331,132.167,2.77833),
(237325,2,-779.039,138.003,-3.39281),
(237325,3,-801.73,140.724,-8.18451),
(237325,4,-817.906,137.464,-10.6107),
(237325,5,-830.672,150.509,-10.049),
(237325,6,-824.121,172.511,-10.2011),
(237325,7,-824.765,186.873,-9.98871),
(237325,8,-831.983,206.749,-9.48999),
(237325,9,-844.891,227.419,-3.09247),
(237325,10,-857.643,244.088,8.02225),
(237325,11,-872.992,266.185,19.1681),
(237325,12,-882.134,276.547,22.0825),
(237325,13,-889.801,296.096,23.3952),
(237325,14,-902.935,328.538,23.2227),
(237325,15,-911.667,347.622,22.7623),
(237325,16,-920.617,366.61,17.7281),
(237325,17,-929.676,385.545,15.6721),
(237325,18,-939.391,404.154,17.81),
(237325,19,-952.278,430.415,22.445),
(237325,20,-962.798,448.574,27.8895),
(237325,21,-974.157,466.224,33.3872),
(237325,22,-986.256,481.866,36.9113),
(237325,23,-1009.33,498.011,39.3174),
(237325,24,-1028.78,505.895,38.9738),
(237325,25,-1050.18,512.74,37.6667),
(237325,26,-1067.73,514.1,36.464),
(237325,27,-1088.43,510.596,33.6737),
(237325,28,-1109.12,506.993,31.1725),
(237325,29,-1136.63,501.823,24.1533),
(237325,30,-1156.81,493.641,17.2383),
(237325,31,-1171.16,480.67,11.4534),
(237325,32,-1185.96,465.781,6.86526),
(237325,33,-1207.32,447.693,5.38923),
(237325,34,-1218,433.971,4.80097),
(237325,35,-1233.59,412.767,3.49479),
(237325,36,-1231.27,384.682,-1.09937),
(237325,37,-1215.84,369.726,-1.82196),
(237325,38,-1195.58,360.879,4.17312),
(237325,39,-1176.72,351.738,10.6938),
(237325,40,-1156.65,345.599,15.7258),
(237325,41,-1130.64,342.17,22.5894),
(237325,42,-1102.56,342.3,31.5151),
(237325,43,-1080.75,344.271,37.1855),
(237325,44,-1064.6,353.161,35.4317),
(237325,45,-1040.97,368.182,32.0226),
(237325,46,-1023.56,379.915,27.8226),
(237325,47,-1006.35,391.956,24.1773),
(237325,48,-988.706,402.576,20.7179),
(237325,49,-969.884,398.737,17.4093),
(237325,50,-954.82,383.869,18.1765),
(237325,51,-940.533,364.391,19.0925),
(237325,52,-930.116,346.158,23.0264),
(237325,53,-914.62,322.843,27.8011),
(237325,54,-907.517,307.24,28.4644),
(237325,55,-899.405,286.196,28.6649),
(237325,56,-883.98,262.895,23.5318),
(237325,57,-875.789,248.851,16.681),
(237325,58,-872.647,221.03,3.03563),
(237325,59,-869.937,200.206,-4.58467),
(237325,60,-865.188,175.769,-11.7553),
(237325,61,-856.971,158.444,-10.8236),
(237325,62,-840.617,142.701,-10.2134),
(237325,63,-819.318,131.755,-10.5982),
(237325,64,-794.494,124.538,-8.37794),
(237325,65,-769.619,126.573,-4.2534),
(237325,66,-751.691,122.151,0.485237),
(237325,67,-727.577,116.422,5.93297),
(237325,68,-701.034,114.986,7.78627);

-- The Venture Co. (764) and Supervisor Fizsprocket (765) were replaced by 26179 and 26180 with patch 4.0.3a. The same person offered both versions; who took
-- both could hand in only one, because the clipboard exists once. The other old quests of this zone are switched off in the same way.
DELETE FROM `disables` WHERE `sourceType`=1 AND `entry` IN (764,765);
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(1,764,0,'','','Deprecated quest: The Venture Co.'),
(1,765,0,'','','Deprecated quest: Supervisor Fizsprocket');

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Tirisfal Glades
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Planting the Seed of Fear (24999): the menacing look that frightens the tadpoles was given only at the moment of accepting. Who died or logged out in between lost
-- it and could not go on. The zone gives it now as long as the quest is in the log, and takes it away when the quest is given up.
DELETE FROM `spell_area` WHERE `spell`=73134;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(73134,85,24999,0,0,0,2,3,10,0),
(73134,164,24999,0,0,0,2,3,10,0),
(73134,168,24999,0,0,0,2,3,10,0),
(73134,169,24999,0,0,0,2,3,10,0);

-- Beyond the Graves (25089) and Recruitment (26800): Darnell came only for the second quest and played the scene of the first one, he ran down to Deathknell and did not
-- follow to the corpses, so that nobody could carry them. He leads the way on the first quest now and follows on the second one.
UPDATE `conditions` SET `NegativeCondition`=0,`Comment`='Darnell - Leads to Deathknell during quest 25089' WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=49337 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=25089;
-- Darnell belongs to the two quests now: he comes when one of them is taken, comes back when the player has died or logged in again, and leaves with the hand-in or when
-- the quest is given up. Before he was gone for good after a death, and at the hand-in Saltain sent away the Darnell who stood nearest to him, whoever had called him.
DELETE FROM `smart_scripts` WHERE (`entryorguid`=2307 AND `source_type`=0 AND `id`=20) OR (`entryorguid`=1740 AND `source_type`=0 AND `id` IN (0,2)) OR (`entryorguid`=174001 AND `source_type`=9) OR (`entryorguid`=174000 AND `source_type`=9 AND `id`=0);
DELETE FROM `spell_area` WHERE `spell`=91938;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(91938,85,25089,0,0,0,2,3,10,0),
(91938,154,25089,0,0,0,2,3,10,0),
(91938,155,25089,0,0,0,2,3,10,0),
(91938,2117,25089,0,0,0,2,3,10,0),
(91938,5692,25089,0,0,0,2,3,10,0),
(91938,85,26800,0,0,0,2,3,10,0),
(91938,154,26800,0,0,0,2,3,10,0),
(91938,155,26800,0,0,0,2,3,10,0),
(91938,2117,26800,0,0,0,2,3,10,0),
(91938,5692,26800,0,0,0,2,3,10,0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (91938,73306) AND `ScriptName`='spell_tirisfal_quest_companion';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(91938,'spell_tirisfal_quest_companion'),
(73306,'spell_tirisfal_quest_companion');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4933701 AND `source_type`=9 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4933701,9,3,0,0,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Darnell - On Script - Follow the Player');
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_deathknell_scarlet_corpse' WHERE `entry`=49340;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49340 AND `source_type`=0;

-- Ever So Lonely (24974): the murloc on the leash stayed on the beach. It follows the player now, and Sedrick notices it as soon as the player stands before him (5 yards,
-- ESTIMATE). The murloc that was caught stays with him after the quest: Speckle or Sparky. Both stood in his room all the time, one inside the other. Five minutes are an
-- ESTIMATE.
DELETE FROM `smart_scripts` WHERE `entryorguid`=3892300 AND `source_type`=9 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3892300,9,4,0,0,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Captured Vile Fin Puddlejumper - On Script - Follow the Player');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3907800 AND `source_type`=9 AND `id` IN (4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3907800,9,4,0,0,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Captured Vile Fin Minor Oracle - On Script - Follow the Player');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38923 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38923,0,1,0,75,0,100,1,0,38925,5,0,0,80,3892301,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Vile Fin Puddlejumper - Near Sedrick Calston - Run Script (No Repeat)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39078 AND `source_type`=0 AND `id` IN (1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39078,0,1,0,75,0,100,1,0,38925,5,0,0,80,3907801,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Vile Fin Minor Oracle - Near Sedrick Calston - Run Script (No Repeat)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3892301 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3892301,9,0,0,0,0,100,0,0,0,0,0,0,33,38887,0,0,0,0,0,23,0,0,0,0,0,0,0,'Captured Vile Fin Puddlejumper - On Script - Quest Credit ''Ever So Lonely'''),
(3892301,9,1,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,38925,10,0,0,0,0,0,'Captured Vile Fin Puddlejumper - On Script - Set Data 1 1 (Sedrick Calston)'),
(3892301,9,2,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Vile Fin Puddlejumper - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3907801 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3907801,9,0,0,0,0,100,0,0,0,0,0,0,33,38887,0,0,0,0,0,23,0,0,0,0,0,0,0,'Captured Vile Fin Minor Oracle - On Script - Quest Credit ''Ever So Lonely'''),
(3907801,9,1,0,0,0,100,0,0,0,0,0,0,45,1,2,0,0,0,0,19,38925,10,0,0,0,0,0,'Captured Vile Fin Minor Oracle - On Script - Set Data 1 2 (Sedrick Calston)'),
(3907801,9,2,0,0,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Vile Fin Minor Oracle - On Script - Despawn');
DELETE FROM `creature` WHERE `id` IN (39079,39080);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38925 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38925,0,0,0,38,0,100,0,1,1,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sedrick Calston - On Data Set 1 1 - Set Event Phase 1'),
(38925,0,1,0,38,0,100,0,1,2,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sedrick Calston - On Data Set 1 2 - Set Event Phase 2'),
(38925,0,2,0,20,1,100,0,24974,0,0,0,0,12,39079,3,300000,0,0,0,8,0,0,0,2224.11,1010.95,44.4258,2.49,'Sedrick Calston - On Quest ''Ever So Lonely'' Finished - Summon Creature ''Speckle'' (Phase 1)'),
(38925,0,3,0,20,2,100,0,24974,0,0,0,0,12,39080,3,300000,0,0,0,8,0,0,0,2224.11,1010.95,44.4258,2.49,'Sedrick Calston - On Quest ''Ever So Lonely'' Finished - Summon Creature ''Sparky'' (Phase 2)');

-- A Daughter's Embrace (25046): Lilian Voss stayed beside Lieutenant Sanders, so that she never met her father. She follows the player now.
DELETE FROM `smart_scripts` WHERE `entryorguid`=3903800 AND `source_type`=9 AND `id` IN (2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3903800,9,2,0,0,0,100,0,0,0,0,0,0,29,2,0,0,0,0,0,23,0,0,0,0,0,0,0,'Lilian Voss - On Script - Follow the Player');
-- She comes back when the player went on to the next area or was revived, as in the original; without that the quest could not be done any more after her death. She is the
-- "one-woman killing machine" of the story: health and damage are an ESTIMATE.
DELETE FROM `spell_area` WHERE `spell`=73306;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(73306,85,25046,0,0,0,2,3,8,0),
(73306,152,25046,0,0,0,2,3,8,0),
(73306,459,25046,0,0,0,2,3,8,0),
(73306,812,25046,0,0,0,2,3,8,0),
(73306,4918,25046,0,0,0,2,3,8,0),
(73306,4920,25046,0,0,0,2,3,8,0),
(73306,4921,25046,0,0,0,2,3,8,0);
UPDATE `creature_template` SET `AIName`='' WHERE `entry`=13158;
DELETE FROM `smart_scripts` WHERE `entryorguid`=13158 AND `source_type`=0;
UPDATE `creature_template` SET `HealthModifier`=10,`DamageModifier`=5 WHERE `entry`=39038;
DELETE FROM `smart_scripts` WHERE `entryorguid`=39038 AND `source_type`=0 AND `id` IN (5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39038,0,5,0,6,0,100,0,0,0,0,0,0,28,73306,0,0,0,0,0,23,0,0,0,0,0,0,0,'Lilian Voss - On Just Died - Remove Aura ''Summon Lilian Voss (Guardian)'' from the Player');

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Eversong Woods
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Unexpected Results (8488): the ambush did not start when the quest was accepted in the moment in which Apprentice Mirveda ended her words about the soil samples,
-- because her first scene still counted as running. The quest could not be done then.
UPDATE `smart_scripts` SET `action_param3`=1 WHERE `entryorguid`=15402 AND `source_type`=0 AND `id`=2 AND `action_type`=80;

-- ------------------------------------------------------------------------------------------------------------------------------------------------
-- Single quests outside of the start zones
-- ------------------------------------------------------------------------------------------------------------------------------------------------

-- Triage (6622, 6624): the wounded soldiers of the Alliance thanked the doctor without a word, those of the Horde knew one line. All of them have the lines of the
-- original now; half of them complain while they lie there (ESTIMATE).
DELETE FROM `creature_text` WHERE `CreatureID` IN (12923,12924,12925,12936,12937,12938);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(12923,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12923,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12923,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12923,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12923,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12923,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12923,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12923,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12923,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12923,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12923,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded'),
(12924,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12924,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12924,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12924,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12924,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12924,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12924,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12924,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12924,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12924,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12924,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded'),
(12925,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12925,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12925,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12925,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12925,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12925,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12925,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12925,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12925,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12925,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12925,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded'),
(12936,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12936,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12936,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12936,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12936,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12936,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12936,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12936,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12936,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12936,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12936,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded'),
(12937,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12937,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12937,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12937,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12937,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12937,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12937,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12937,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12937,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12937,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12937,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded'),
(12938,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,0,8355,0,'Patient - saved'),
(12938,0,1,'HOORAY! I AM SAVED!',12,0,100,0,0,0,0,8359,0,'Patient - saved'),
(12938,0,2,'The good doctor saves the day! HOORAY!',12,0,100,0,0,0,0,8362,0,'Patient - saved'),
(12938,1,0,'Heeellp meee... ri... ribss... bro... broken.',12,0,100,0,0,0,0,8352,0,'Patient - wounded'),
(12938,1,1,'Dying... See the light... gloriouss...',12,0,100,0,0,0,0,8353,0,'Patient - wounded'),
(12938,1,2,'I... I think I see Blue...',12,0,100,0,0,0,0,8354,0,'Patient - wounded'),
(12938,1,3,'My entrails are leaking out! HELP!',12,0,100,0,0,0,0,8356,0,'Patient - wounded'),
(12938,1,4,'I''m not gonna make it... death comes...',12,0,100,0,0,0,0,8357,0,'Patient - wounded'),
(12938,1,5,'Goodbye, cruel world... I''m leavin'' you today... goodbye... goodbye... goodbye...',12,0,100,0,0,0,0,8358,0,'Patient - wounded'),
(12938,1,6,'Brain encaved... mortar... bas... hed... leaking... dyin... g...',12,0,100,0,0,0,0,8360,0,'Patient - wounded'),
(12938,1,7,'Sweet, sweet embrace... take me...',12,0,100,0,0,0,0,8361,0,'Patient - wounded');

-- The barkers of the Brewfest (11293, 11294, 11407, 11408): the borrowed ram was asked for in one quest of each side only. It is lent for all four quests, and the
-- hints of the time say that a player may leave it when all four places are done.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (4769,4770,4772,4774,4801,4802,4803,4804) AND `SourceId`=2 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,4769,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4770,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4772,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4774,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4801,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4802,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4803,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram'),
(22,1,4804,2,1,1,0,43883,0,0,0,0,0,'','Barker of the Brewfest - the player rides the borrowed ram');

-- Swift Discipline (9066): the two apprentices ignored the rod for 15 seconds after a hit, so a second player at the same place got no credit.
UPDATE `smart_scripts` SET `event_param3`=0, `event_param4`=0 WHERE `entryorguid` IN (15941,15945) AND `source_type`=0 AND `id`=0;

-- The Grasp Weakens (25006): Shadow Priestess Malia was away for five minutes after her ritual. She is back in Brill soon now (time ESTIMATE).
UPDATE `smart_scripts` SET `action_param2`=20 WHERE `entryorguid`=3911701 AND `source_type`=9 AND `id`=16 AND `action_type`=41;

-- Northshire, the second set of quests (29078 to 29083): the texts are made for a recruit who is not a human ("we don't see many of your kind here"). The set was
-- locked to death knights, and Fear No Evil (29082) to warriors who had finished a quest of the death knights, so that no visitor of another race got anything there.
UPDATE `quest_template_addon` SET `AllowableClasses`=0 WHERE `ID` IN (29078,29079,29080,29081,29082,29083);

-- Replenishing the Healing Crystals (9369): the set for visitors who are not draenei starts with this quest. It asked for You Survived! (9279), which is for draenei only.
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=9369;

-- Recruitment (26800): 21 corpses lie around, six are needed, and each one was away for five minutes after it had been carried off. Two minutes now (ESTIMATE).
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id`=49340;

-- Unexpected Results (8488): the three attackers leave after three minutes. When the player had gone away or did not beat them, Mirveda never became a quest giver again
-- until the server was started again. Now the quest fails after that time and she can be asked again.
-- Her fight goes on when nobody is near any more, otherwise the next player would have to wait beside her until the time is over.
DELETE FROM `smart_scripts` WHERE `entryorguid`=15402 AND `source_type`=0 AND `id` IN (9,10);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(15402,0,9,10,59,1,100,0,1,0,0,0,0,6,8488,0,0,0,0,0,12,1,0,0,0,0,0,0,'Apprentice Mirveda - On Timed Event 1 Triggered - Fail Quest Unexpected Results (Phase 1)'),
(15402,0,10,0,61,1,100,0,0,0,0,0,0,80,1540202,2,0,0,0,0,1,0,0,0,0,0,0,0,'Apprentice Mirveda - On Timed Event 1 Triggered - Run Script (Phase 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1540201 AND `source_type`=9 AND `id` IN (5,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1540201,9,5,0,0,0,100,0,0,0,0,0,0,67,1,182000,182000,0,0,0,1,0,0,0,0,0,0,0,'Apprentice Mirveda - Script 2 - Create Timed Event 1'),
(1540201,9,6,0,0,0,100,0,0,0,0,0,0,48,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Apprentice Mirveda - Script 2 - Set Active');
DELETE FROM `smart_scripts` WHERE `entryorguid`=1540202 AND `source_type`=9 AND `id` IN (4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1540202,9,4,0,0,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Apprentice Mirveda - Script 3 - Remove Timed Event 1'),
(1540202,9,5,0,0,0,100,0,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Apprentice Mirveda - Script 3 - Set Inactive');

-- Loss Reduction (25179): nobody offered it. The wounded grunts on the beach east of Razor Hill offer it themselves when Tiragarde Keep is done (From Bad to Worse, 25173).
-- A grunt who is spoken to stands up, thanks the player, follows him until he has recovered and goes back to Razor Hill. The 20 seconds of the way together, the way he
-- leaves and the 60 seconds until the next one lies there are ESTIMATES. In the original the grunts carried no mark over their heads, here they do.
UPDATE `creature_template` SET `npcflag`=3 WHERE `entry`=39270;
UPDATE `quest_template_addon` SET `PrevQuestID`=25173 WHERE `ID`=25179;
DELETE FROM `creature_queststarter` WHERE `id`=39270 AND `quest`=25179;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (39270,25179);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=39270 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,39270,0,0,9,0,25179,0,0,0,0,0,'','Injured Razor Hill Grunt - rescued only with the quest Loss Reduction');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39270 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39270,0,0,0,1,1,100,0,2000,5000,6000,25000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Out of Combat - Say Line 0 (Phase 1)'),
(39270,0,1,0,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Reset - Set Event Phase 1'),
(39270,0,2,0,64,1,100,0,0,0,0,0,0,80,3927000,2,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Gossip Hello - Run Script (Phase 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3927000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3927000,9,0,0,0,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Close Gossip'),
(3927000,9,1,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Set Event Phase 2'),
(3927000,9,2,0,0,0,100,0,0,0,0,0,0,83,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Remove Npc Flags Gossip & Questgiver'),
(3927000,9,3,0,0,0,100,0,0,0,0,0,0,33,39270,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Quest Credit ''Loss Reduction'''),
(3927000,9,4,0,0,0,100,0,0,0,0,0,0,28,75511,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Remove Aura ''Permanent Feign Death (Drowned Anim)'''),
(3927000,9,5,0,0,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Set Immune To NPC'),
(3927000,9,6,0,0,0,100,0,1500,1500,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Say Line 1 (Thanks)'),
(3927000,9,7,0,0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Set Run On'),
(3927000,9,8,0,0,0,100,0,500,500,0,0,0,29,2,180,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Follow the Player'),
(3927000,9,9,0,0,0,100,0,20000,20000,0,0,0,29,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Stop Follow'),
(3927000,9,10,0,0,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Say Line 2 (Farewell)'),
(3927000,9,11,0,0,0,100,0,2500,2500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,274.986,-4709.3,17.8506,0,'Injured Razor Hill Grunt - On Script - Run to Razor Hill'),
(3927000,9,12,0,0,0,100,0,8000,8000,0,0,0,41,0,60,0,0,0,0,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Script - Despawn, Respawn After 60 Seconds');
DELETE FROM `creature_text` WHERE `CreatureID`=39270 AND `GroupID` IN (1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(39270,1,0,'Thank you, $r... I was close to death.  May I stay by your side for a moment?',12,1,100,0,0,0,0,39299,0,'Injured Razor Hill Grunt - rescued'),
(39270,1,1,'I was supposed to die in battle... ah well, another day.  I will follow you until I recover.',12,1,100,0,0,0,0,39300,0,'Injured Razor Hill Grunt - rescued'),
(39270,1,2,'You''ve saved my life, $c.  Protect me for a few more moments while I recover.',12,1,100,0,0,0,0,39301,0,'Injured Razor Hill Grunt - rescued'),
(39270,1,3,'For the Warchief!  You lead, I will follow.',12,1,100,0,0,0,0,39302,0,'Injured Razor Hill Grunt - rescued'),
(39270,2,0,'I feel much better now.  For the Horde!',12,1,100,0,0,0,0,39303,0,'Injured Razor Hill Grunt - farewell'),
(39270,2,1,'Thank you again.  I will return to Razor Hill now.',12,1,100,0,0,0,0,39304,0,'Injured Razor Hill Grunt - farewell'),
(39270,2,2,'It was an honor to watch you fight, $n.',12,1,100,0,0,0,0,39305,0,'Injured Razor Hill Grunt - farewell'),
(39270,2,3,'You fight well.  I will leave you now.  Lok''tar ogar!',12,1,100,0,0,0,0,39306,0,'Injured Razor Hill Grunt - farewell');

-- The Haunted Mills (25030): Dargol's Skull starts the quest, but it only dropped for somebody who had the quest already.
UPDATE `creature_loot_template` SET `QuestRequired`=0 WHERE `Entry`=1658 AND `Item`=3082;

-- The cave of the Bael'dun diggers in Mulgore was filled twice: nineteen corpses lay exactly in others and there were sixteen Agitated Earth Spirits more. The second set goes.
-- Two mountaineers at the airfield of Ironforge stood in each other.
DELETE FROM `creature` WHERE `guid` BETWEEN 366199 AND 366233 AND `id` IN (36845,36869,36870);
DELETE FROM `creature` WHERE `guid`=307430 AND `id`=727;
