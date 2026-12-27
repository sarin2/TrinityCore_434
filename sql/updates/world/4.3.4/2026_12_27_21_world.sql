-- The story of a new death knight (Plaguelands: The Scarlet Enclave)

-- Grand Theft Palomino (12680): "Deliver Stolen Horse" chose anybody who stood near Salanar (the horse itself, an initiate), so Salanar never
-- answered and the player stayed on the horse. The spell has to reach Salanar, and it can only be used close to him.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=52264;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=52264;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,52264,0,0,31,0,3,28653,0,0,0,0,'','Deliver Stolen Horse - target Salanar the Horseman');

-- Massacre At Light's Point (12701): the Inconspicuous Mine Car appeared, but the player was never put into it. The only spell with this kind of
-- summon (52462 Hide In Mine Car) gets the riding spell as its value, not a seat number.
DELETE FROM `summon_properties_parameters` WHERE `RecID`=493;
INSERT INTO `summon_properties_parameters` (`RecID`,`ParamType`) VALUES (493,4);

-- An End To All Things... (12779): giver and ender were the Lich King at the top of Acherus, who is not there any more in the third chapter, so nobody could go
-- on after The Scarlet Apocalypse. It is the Lich King of Death's Breach who stands there in this chapter and the next one.
DELETE FROM `creature_queststarter` WHERE `quest`=12779;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (29110,12779);
DELETE FROM `creature_questender` WHERE `quest`=12779;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (29110,12779);

-- Where Kings Walk (13188) and Warchief's Blessing (13189): the portals of the Ebon Hold did nothing, their teleports had no destination.
-- Orgrimmar is the place of an earlier version of this database, Stormwind is the road before the city gate (ESTIMATE, the exact spot is not known).
DELETE FROM `spell_target_position` WHERE `ID` IN (58419,58421);
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`Orientation`,`VerifiedBuild`) VALUES
(58419,0,1,1333.43,-4375.6,26.2046,0.139626,0),
(58421,0,0,-9060,434,93.06,0.63,0);

-- the racial forms of A Special Surprise need A Cry For Vengeance! (12738); they could be taken long before it
UPDATE `quest_template_addon` SET `PrevQuestID`=12738 WHERE `ID` IN (12739,12742,12743,12744,12745,12746,12747,12748,12749,12750,28649,28650);

-- goblin and worgen death knights never saw Highlord Darion Mograine in the free Acherus (phase of chapter 5) and could not go on with Taking Back Acherus (13165);
-- the race masks of the chapter and of the walk through the capital know the two races now
UPDATE `spell_area` SET `racemask`=946 WHERE `spell` IN (58354,58551) AND `racemask`=690;
UPDATE `spell_area` SET `racemask`=2098253 WHERE `spell` IN (58354,58530) AND `racemask`=1101;

-- Taking Back Acherus (13165) can also be taken from Highlord Darion Mograine in the free Acherus. A character who had walked through the gate without the quest
-- saw nobody there and could not come back; the chapter opens with the reward of The Light of Dawn (12801) now
UPDATE `spell_area` SET `quest_start`=12801, `quest_start_status`=64 WHERE `spell`=58354 AND `area`=4281 AND `quest_start`=13165;
DELETE FROM `creature_queststarter` WHERE `id`=31084 AND `quest`=13165;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (31084,13165);

-- Where Kings Walk (13188) and Warchief's Blessing (13189): the walk through the capital. The aura held everywhere on the continent of the Ebon Hold and got lost
-- on the way to the other one; it belongs to the city and to the time of the quest
DELETE FROM `spell_area` WHERE `spell` IN (58530,58551);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(58530,1519,13188,13188,0,2098253,2,3,74,11),
(58551,1637,13189,13189,0,946,2,3,74,11);

-- the guards answer the walk with rotten fruit, spit and shouts (chances and pauses are ESTIMATES), their texts were there without use
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (58533,58552);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,58533,0,0,31,0,3,68,0,0,0,0,'','the walk through the capital reaches Stormwind City Guard'),
(13,1,58533,0,1,31,0,3,1756,0,0,0,0,'','the walk through the capital reaches Stormwind Royal Guard'),
(13,1,58533,0,2,31,0,3,1976,0,0,0,0,'','the walk through the capital reaches Stormwind City Patroller'),
(13,1,58552,0,0,31,0,3,3296,0,0,0,0,'','the walk through the capital reaches Orgrimmar Grunt'),
(13,1,58552,0,1,31,0,3,14304,0,0,0,0,'','the walk through the capital reaches Kor''kron Elite');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (68,1756,1976,3296,14304) AND `id` BETWEEN 20 AND 26;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(68,0,20,0,8,0,25,0,58533,0,15000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - On the walk of a death knight - Say Line 5'),
(68,0,21,22,8,0,12,0,58533,0,20000,40000,0,11,58509,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - On the walk of a death knight - Throw a rotten apple'),
(68,0,22,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - Linked - Say Line 2'),
(68,0,23,24,8,0,12,0,58533,0,20000,40000,0,11,58513,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - On the walk of a death knight - Throw a rotten banana'),
(68,0,24,0,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - Linked - Say Line 3'),
(68,0,25,26,8,0,12,0,58533,0,20000,40000,0,11,58520,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - On the walk of a death knight - Spit'),
(68,0,26,0,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Guard - Linked - Say Line 4'),
(1756,0,20,0,8,0,25,0,58533,0,15000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - On the walk of a death knight - Say Line 5'),
(1756,0,21,22,8,0,12,0,58533,0,20000,40000,0,11,58509,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - On the walk of a death knight - Throw a rotten apple'),
(1756,0,22,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - Linked - Say Line 2'),
(1756,0,23,24,8,0,12,0,58533,0,20000,40000,0,11,58513,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - On the walk of a death knight - Throw a rotten banana'),
(1756,0,24,0,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - Linked - Say Line 3'),
(1756,0,25,26,8,0,12,0,58533,0,20000,40000,0,11,58520,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - On the walk of a death knight - Spit'),
(1756,0,26,0,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind Royal Guard - Linked - Say Line 4'),
(1976,0,20,0,8,0,25,0,58533,0,15000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - On the walk of a death knight - Say Line 5'),
(1976,0,21,22,8,0,12,0,58533,0,20000,40000,0,11,58509,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - On the walk of a death knight - Throw a rotten apple'),
(1976,0,22,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - Linked - Say Line 2'),
(1976,0,23,24,8,0,12,0,58533,0,20000,40000,0,11,58513,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - On the walk of a death knight - Throw a rotten banana'),
(1976,0,24,0,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - Linked - Say Line 3'),
(1976,0,25,26,8,0,12,0,58533,0,20000,40000,0,11,58520,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - On the walk of a death knight - Spit'),
(1976,0,26,0,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Stormwind City Patroller - Linked - Say Line 4'),
(3296,0,20,0,8,0,25,0,58552,0,15000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - On the walk of a death knight - Say Line 5'),
(3296,0,21,22,8,0,12,0,58552,0,20000,40000,0,11,58509,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - On the walk of a death knight - Throw a rotten apple'),
(3296,0,22,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - Linked - Say Line 2'),
(3296,0,23,24,8,0,12,0,58552,0,20000,40000,0,11,58513,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - On the walk of a death knight - Throw a rotten banana'),
(3296,0,24,0,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - Linked - Say Line 3'),
(3296,0,25,26,8,0,12,0,58552,0,20000,40000,0,11,58520,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - On the walk of a death knight - Spit'),
(3296,0,26,0,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orgrimmar Grunt - Linked - Say Line 4'),
(14304,0,20,0,8,0,25,0,58552,0,15000,30000,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - On the walk of a death knight - Say Line 5'),
(14304,0,21,22,8,0,12,0,58552,0,20000,40000,0,11,58509,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - On the walk of a death knight - Throw a rotten apple'),
(14304,0,22,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - Linked - Say Line 2'),
(14304,0,23,24,8,0,12,0,58552,0,20000,40000,0,11,58513,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - On the walk of a death knight - Throw a rotten banana'),
(14304,0,24,0,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - Linked - Say Line 3'),
(14304,0,25,26,8,0,12,0,58552,0,20000,40000,0,11,58520,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - On the walk of a death knight - Spit'),
(14304,0,26,0,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,'Kor''kron Elite - Linked - Say Line 4');
-- they greet the death knight when the quest is rewarded, not while they spit on him (ESTIMATE)
UPDATE `conditions` SET `ConditionTypeOrReference`=8, `Comment`='Only Run script if quest is rewarded' WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (68,1756,1976,3296,14304) AND `ConditionTypeOrReference`=28 AND `ConditionValue1` IN (13188,13189);

-- the ruler speaks to the city when the letter is handed in (pauses are ESTIMATES)
DELETE FROM `creature_text` WHERE `CreatureID` IN (29611,39605,31099);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(29611,0,0,'People of Stormwind! Citizens of the Alliance! Your king speaks!',14,0,100,5,0,0,31675,2,'King Varian Wrynn - the letter of a death knight'),
(29611,1,0,'Today marks the first of many defeats for the Scourge! Death knights, once in service of the Lich King, have broken free of his grasp and formed a new alliance against his tyranny!',14,0,100,1,0,0,31676,2,'King Varian Wrynn - the letter of a death knight'),
(29611,2,0,'You will welcome these former heroes of the Alliance and treat them with the respect that you would give to any ally of Stormwind!',14,0,100,1,0,0,31677,2,'King Varian Wrynn - the letter of a death knight'),
(29611,3,0,'Glory to the Alliance!',14,0,100,5,0,0,31678,2,'King Varian Wrynn - the letter of a death knight'),
(39605,0,0,'Horde, hear the call of your Warchief!',14,0,100,5,0,0,31687,2,'Garrosh Hellscream - the letter of a death knight'),
(39605,1,0,'Today marks the first of many defeats for the Scourge! Death knights, once in service of the Lich King, have broken free of his grasp and formed a new alliance against his tyranny!',14,0,100,1,0,0,31688,2,'Garrosh Hellscream - the letter of a death knight'),
(39605,2,0,'You will welcome these former heroes of the Horde and treat them with the respect that you would give to any ally of Orgrimmar!',14,0,100,1,0,0,31689,2,'Garrosh Hellscream - the letter of a death knight'),
(39605,3,0,'For the Horde!',14,0,100,5,0,0,31690,2,'Garrosh Hellscream - the letter of a death knight'),
(31099,0,0,'Death knight come play?',14,0,20,0,0,0,31640,1,'Patchwerk - in the Ebon Hold'),
(31099,0,1,'Why you want hurt Patchwerk?',14,0,20,0,0,0,31641,1,'Patchwerk - in the Ebon Hold'),
(31099,0,2,'Lich King say Patchwerk "on loan" from Naxxramas. Loan make Patchwerk ANGRY!',14,0,20,0,0,0,31642,1,'Patchwerk - in the Ebon Hold'),
(31099,0,3,'Come play with Patchwerk! Patchwerk lonely!',14,0,20,0,0,0,31643,1,'Patchwerk - in the Ebon Hold'),
(31099,0,4,'Patchwerk miss Naxxramas. Maybe kill you all fast so Patchwerk go home?',14,0,20,0,0,0,31644,1,'Patchwerk - in the Ebon Hold'),
(31099,1,0,'No more play?',14,0,100,0,0,0,28241,1,'Patchwerk - killed someone'),
(31099,2,0,'What... happen to-',14,0,100,0,0,0,13070,1,'Patchwerk - dies');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=31099 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE (`source_type`=0 AND `entryorguid`=31099) OR (`source_type`=0 AND `entryorguid` IN (29611,39605) AND `id`=10) OR (`source_type`=9 AND `entryorguid` IN (2961100,3960500));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29611,0,10,0,20,0,100,0,13188,0,0,0,0,80,2961100,2,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - Quest rewarded - Speech to the city'),
(2961100,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - On Script - Say Line 0'),
(2961100,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - On Script - Say Line 1'),
(2961100,9,2,0,0,0,100,0,11000,11000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - On Script - Say Line 2'),
(2961100,9,3,0,0,0,100,0,9000,9000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'King Varian Wrynn - On Script - Say Line 3'),
(39605,0,10,0,20,0,100,0,13189,0,0,0,0,80,3960500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Garrosh Hellscream - Quest rewarded - Speech to the city'),
(3960500,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Garrosh Hellscream - On Script - Say Line 0'),
(3960500,9,1,0,0,0,100,0,5000,5000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Garrosh Hellscream - On Script - Say Line 1'),
(3960500,9,2,0,0,0,100,0,11000,11000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Garrosh Hellscream - On Script - Say Line 2'),
(3960500,9,3,0,0,0,100,0,9000,9000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Garrosh Hellscream - On Script - Say Line 3'),
(31099,0,0,0,60,0,100,0,8000,20000,40000,70000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Patchwerk - From time to time - Say Line 0'),
(31099,0,1,0,5,0,100,0,5000,5000,0,31094,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Patchwerk - Killed a Knight of the Ebon Blade - Say Line 1'),
(31099,0,2,0,6,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Patchwerk - Dies - Say Line 2'),
(31099,0,3,0,0,0,100,0,5000,8000,6000,9000,0,11,58412,0,0,0,0,0,2,0,0,0,0,0,0,0,'Patchwerk - In Combat - Cast ''Hateful Strike''');

-- The Light of Dawn (12801): the script leads the siege with a countdown, one battle for everybody and the scene. His own option of the gossip menu starts it
DELETE FROM `script_waypoint` WHERE `entry`=29173;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=9795 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,9795,0,0,0,47,0,12801,8,0,0,0,0,'','Highlord Darion Mograine - the siege is started with The Light of Dawn in the log');
-- Apocalypse of the Lich King hits the defenders of the chapel
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=53210;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,53210,0,0,31,0,3,29174,0,0,0,0,'','Apocalypse hits Defender of the Light'),
(13,1,53210,0,1,31,0,3,29176,0,0,0,0,'','Apocalypse hits Korfax, Champion of the Light'),
(13,1,53210,0,2,31,0,3,29177,0,0,0,0,'','Apocalypse hits Commander Eligor Dawnbringer'),
(13,1,53210,0,3,31,0,3,29178,0,0,0,0,'','Apocalypse hits Lord Maxwell Tyrosus'),
(13,1,53210,0,4,31,0,3,29179,0,0,0,0,'','Apocalypse hits Leonid Barthalomew the Revered'),
(13,1,53210,0,5,31,0,3,29180,0,0,0,0,'','Apocalypse hits Duke Nicholas Zverenhoff'),
(13,1,53210,0,6,31,0,3,29181,0,0,0,0,'','Apocalypse hits Rayne'),
(13,1,53210,0,7,31,0,3,29182,0,0,0,0,'','Apocalypse hits Rimblat Earthshatter');

-- descriptions of the scene that nobody ever said, and the lines that were missing (who of the two captains says which one is an ESTIMATE)
DELETE FROM `creature_text` WHERE `CreatureID` IN (29173,29175,29183,29227,29228) AND `GroupID` BETWEEN 68 AND 85 AND `BroadcastTextId`=0;
DELETE FROM `creature_text` WHERE (`CreatureID`=29173 AND `GroupID` IN (86,87)) OR (`CreatureID`=29173 AND `GroupID`=8 AND `ID`=16) OR (`CreatureID` IN (29199,29200,29204) AND `GroupID`=0) OR (`CreatureID` BETWEEN 29176 AND 29182 AND `GroupID`=10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(29173,8,16,'Rise, minions! Destroy them!',14,0,100,0,0,0,29726,0,'Highlord Darion Mograine - The Light of Dawn'),
(29173,86,0,'Death knights of Acherus, hear your master''s call! The siege of Light''s Hope is underway! We rally at the mill!',14,0,100,0,0,0,29693,2,'Highlord Darion Mograine - The Light of Dawn'),
(29173,87,0,'My father once told me that life is meaningless... That it is in death that we are truly tested. I sense that the siege of Light''s Hope will give meaning to his words. We strike soon, $n. Stand ready.',12,0,100,1,0,0,29692,0,'Highlord Darion Mograine - The Light of Dawn'),
(29204,0,0,'Fool! You''ve led us into a trap! I won''t die here, Mograine!',14,0,100,0,0,0,29757,0,'Orbaz Bloodbane - The Light of Dawn'),
(29199,0,0,'My powers are fading, Highlord!',12,0,100,0,0,0,29747,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,1,'What is happening? What is this?',12,0,100,0,0,0,29749,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,2,'We are being consumed by the Light!',12,0,100,0,0,0,29750,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,3,'It is decimating our armies!',12,0,100,0,0,0,29751,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,4,'What should we do, Highlord?',12,0,100,0,0,0,29752,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,5,'Can''t... focus...',12,0,100,0,0,0,29753,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,6,'It is overwhelming... cannot fight...',12,0,100,0,0,0,29754,0,'Koltira Deathweaver - The Light of Dawn'),
(29199,0,7,'D... Dying...',12,0,100,0,0,0,29755,0,'Koltira Deathweaver - The Light of Dawn'),
(29200,0,0,'My powers are fading, Highlord!',12,0,100,0,0,0,29747,0,'Thassarian - The Light of Dawn'),
(29200,0,1,'What is happening? What is this?',12,0,100,0,0,0,29749,0,'Thassarian - The Light of Dawn'),
(29200,0,2,'We are being consumed by the Light!',12,0,100,0,0,0,29750,0,'Thassarian - The Light of Dawn'),
(29200,0,3,'It is decimating our armies!',12,0,100,0,0,0,29751,0,'Thassarian - The Light of Dawn'),
(29200,0,4,'What should we do, Highlord?',12,0,100,0,0,0,29752,0,'Thassarian - The Light of Dawn'),
(29200,0,5,'Can''t... focus...',12,0,100,0,0,0,29753,0,'Thassarian - The Light of Dawn'),
(29200,0,6,'It is overwhelming... cannot fight...',12,0,100,0,0,0,29754,0,'Thassarian - The Light of Dawn'),
(29200,0,7,'D... Dying...',12,0,100,0,0,0,29755,0,'Thassarian - The Light of Dawn'),
(29176,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Korfax, Champion of the Light - The Light of Dawn'),
(29177,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Commander Eligor Dawnbringer - The Light of Dawn'),
(29178,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Lord Maxwell Tyrosus - The Light of Dawn'),
(29179,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Leonid Barthalomew the Revered - The Light of Dawn'),
(29180,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Duke Nicholas Zverenhoff - The Light of Dawn'),
(29181,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Rayne - The Light of Dawn'),
(29182,10,0,'%s falls unconscious.',41,0,100,0,0,0,29725,0,'Rimblat Earthshatter - The Light of Dawn');
-- the calls before the battle are heard in the whole enclave
UPDATE `creature_text` SET `TextRange`=2 WHERE `CreatureID`=29173 AND `GroupID` BETWEEN 0 AND 5;

-- the named defenders do not die, they fall unconscious
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` BETWEEN 29176 AND 29182 AND `id` BETWEEN 10 AND 17;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` BETWEEN 29176 AND 29182 AND `ScriptName`='';
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(29176,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Just Summoned - Set Invincibility at 1 health'),
(29176,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Linked - Disable Evade'),
(29176,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29176,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Linked - Set Reactstate Passive'),
(29176,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Linked - Add Aura ''Permanent Feign Death'''),
(29176,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29176,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Korfax, Champion of the Light - Linked - Stop Combat'),
(29177,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Just Summoned - Set Invincibility at 1 health'),
(29177,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Linked - Disable Evade'),
(29177,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29177,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Linked - Set Reactstate Passive'),
(29177,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Linked - Add Aura ''Permanent Feign Death'''),
(29177,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29177,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Commander Eligor Dawnbringer - Linked - Stop Combat'),
(29178,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Just Summoned - Set Invincibility at 1 health'),
(29178,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Linked - Disable Evade'),
(29178,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29178,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Linked - Set Reactstate Passive'),
(29178,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Linked - Add Aura ''Permanent Feign Death'''),
(29178,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29178,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lord Maxwell Tyrosus - Linked - Stop Combat'),
(29179,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Just Summoned - Set Invincibility at 1 health'),
(29179,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Linked - Disable Evade'),
(29179,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29179,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Linked - Set Reactstate Passive'),
(29179,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Linked - Add Aura ''Permanent Feign Death'''),
(29179,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29179,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Leonid Barthalomew the Revered - Linked - Stop Combat'),
(29180,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Just Summoned - Set Invincibility at 1 health'),
(29180,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Linked - Disable Evade'),
(29180,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29180,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Linked - Set Reactstate Passive'),
(29180,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Linked - Add Aura ''Permanent Feign Death'''),
(29180,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29180,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Duke Nicholas Zverenhoff - Linked - Stop Combat'),
(29181,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Just Summoned - Set Invincibility at 1 health'),
(29181,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Linked - Disable Evade'),
(29181,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29181,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Linked - Set Reactstate Passive'),
(29181,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Linked - Add Aura ''Permanent Feign Death'''),
(29181,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29181,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rayne - Linked - Stop Combat'),
(29182,0,10,11,54,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Just Summoned - Set Invincibility at 1 health'),
(29182,0,11,0,61,0,100,0,0,0,0,0,0,117,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Linked - Disable Evade'),
(29182,0,12,13,2,0,100,1,0,1,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Between 0-1% Health - Say Line 10 (No Repeat)'),
(29182,0,13,14,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Linked - Set Reactstate Passive'),
(29182,0,14,15,61,0,100,0,0,0,0,0,0,75,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Linked - Add Aura ''Permanent Feign Death'''),
(29182,0,15,16,61,0,100,0,0,0,0,0,0,18,33555200,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Linked - Set Flags Immune To Players & NPC''s & Not Selectable'),
(29182,0,16,0,61,0,100,0,0,0,0,0,0,27,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Rimblat Earthshatter - Linked - Stop Combat');

-- ---------------------------------------------------------------------------
-- Quest 12727 "Bloody Breakout": Koltira Deathweaver and High Inquisitor Valroth
-- ---------------------------------------------------------------------------
-- Koltira's first line and the calls of the High Inquisitor from the upper floor were missing.
DELETE FROM `creature_text` WHERE `CreatureID` = 28912 AND (`GroupID` = 10 OR (`GroupID` = 6 AND `ID` IN (1, 2)));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(28912, 6, 1, 'Stand your ground! Use my anti-magic barrier to dampen their spells!', 12, 0, 100, 0, 0, 0, 0, 29224, 0, 'Koltira Deathweaver SAY_BREAKOUT_STAY_INSIDE'),
(28912, 6, 2, 'Death grip! Use your powers, death knight! Pull them in!', 12, 0, 100, 0, 0, 0, 0, 29226, 0, 'Koltira Deathweaver SAY_BREAKOUT_STAY_INSIDE'),
(28912, 10, 0, 'Damn the Crusade! I think my ribs are broken and I might be bleeding internally.', 12, 0, 100, 0, 0, 0, 0, 29197, 0, 'Koltira Deathweaver SAY_BREAKOUT_START');

DELETE FROM `creature_text` WHERE `CreatureID` = 29011;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(29011, 0, 0, 'Acolytes, chain them all up! Prepare them for questioning!', 14, 0, 100, 0, 0, 0, 0, 29202, 0, 'High Inquisitor Valroth - upstairs YELL_UPSTAIRS_CHAIN_THEM'),
(29011, 1, 0, 'Scourge filth! By the Light be cleansed!', 14, 0, 100, 0, 0, 0, 0, 29214, 0, 'High Inquisitor Valroth - upstairs YELL_UPSTAIRS_BE_CLEANSED'),
(29011, 2, 0, 'The Crusade will purge your kind from this world!', 14, 0, 100, 0, 0, 0, 0, 29215, 0, 'High Inquisitor Valroth - upstairs YELL_UPSTAIRS_PURGE');

-- ---------------------------------------------------------------------------
-- Order of the quests
-- ---------------------------------------------------------------------------
-- "Gothik the Harvester" follows all four quests of the camp, only two of them were bound to it.
UPDATE `quest_template_addon` SET `NextQuestID` = 12697, `ExclusiveGroup` = -12733 WHERE `ID` IN (12678, 12679, 12687, 12733);
-- Prince Valanar sends the player to Gothik with it; Gothik offered and took it himself.
DELETE FROM `creature_queststarter` WHERE `quest` = 12697;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(28377, 12697);
-- "The Plaguebringer's Request" belongs to the second chapter.
UPDATE `quest_template_addon` SET `PrevQuestID` = 12706 WHERE `ID` = 12716;
-- "Behind Scarlet Lines" follows the three quests of the crypt.
-- "The Plaguebringer's Request" is no member of the group, because "Noth's Special Brew" follows it alone.
UPDATE `quest_template_addon` SET `NextQuestID` = 12723, `ExclusiveGroup` = -12720 WHERE `ID` IN (12720, 12722);
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `ExclusiveGroup` = 0 WHERE `ID` = 12716;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 12723;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 12723, 0, 0, 8, 0, 12716, 0, 0, 0, 0, 0, '', 'Behind Scarlet Lines - quest The Plaguebringer''s Request must be rewarded');
-- "Brothers In Death" follows "Behind Scarlet Lines".
UPDATE `quest_template_addon` SET `PrevQuestID` = 12723 WHERE `ID` = 12725;
-- "Ambush At The Overlook" follows both chains of the tavern.
UPDATE `quest_template_addon` SET `NextQuestID` = 12754, `ExclusiveGroup` = -12724 WHERE `ID` IN (12724, 12751);
-- "The Light of Dawn" follows "The Lich King's Command".
UPDATE `quest_template_addon` SET `PrevQuestID` = 12800 WHERE `ID` = 12801;

-- ---------------------------------------------------------------------------
-- Citizens, captains and peasants, Gothik, the deathcharger, Orbaz Bloodbane
-- ---------------------------------------------------------------------------
-- Citizens beg for mercy and cower or fight back, the Lich King whispers to the death knight.
-- ESTIMATE: four of five citizens cower, the Lich King comments on every second one; which whisper belongs to which case for the ones without a source.
DELETE FROM `creature_text` WHERE `CreatureID` = 28576 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 28577 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 28941 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 28942 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 28765 AND `GroupID` IN (0, 1);
DELETE FROM `creature_text` WHERE `CreatureID` = 28611 AND `GroupID` IN (1);
DELETE FROM `creature_text` WHERE `CreatureID` = 28557 AND `GroupID` IN (1);
DELETE FROM `creature_text` WHERE `CreatureID` = 28658 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID` = 28782 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID` = 28919 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID` = 28914 AND `GroupID` IN (5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(28576, 0, 0, 'P... Please don''t...', 12, 0, 100, 0, 0, 0, 0, 28763, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 1, 'No! Please! I... I have children! I... I...', 12, 0, 100, 0, 0, 0, 0, 28764, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 2, 'Spare my life! I will leave this place forever! Please!', 12, 0, 100, 0, 0, 0, 0, 28765, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 3, 'May the Light take mercy on your soul, death knight.', 12, 0, 100, 0, 0, 0, 0, 28766, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 4, 'Have mercy, $g sir:madam;!', 12, 0, 100, 0, 0, 0, 0, 28767, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 5, 'You make my children orphans on this day, fiend!', 12, 0, 100, 0, 0, 0, 0, 28769, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 0, 6, 'Why?', 12, 0, 100, 0, 0, 0, 0, 28770, 0, 'Citizen of Havenshire - begs for mercy'),
(28576, 1, 0, 'You''re not taking me without a fight!', 12, 0, 100, 0, 0, 0, 0, 28787, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 1, 'I won''t go down that easy!', 12, 0, 100, 0, 0, 0, 0, 28788, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 2, 'Die Scourge dog! DIE!', 12, 0, 100, 0, 0, 0, 0, 28789, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 3, 'Come then, death knight!', 12, 0, 100, 0, 0, 0, 0, 28790, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 4, 'Is this the best the Scourge can do?', 12, 0, 100, 0, 0, 0, 0, 28791, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 5, 'You may take my life, but you won''t take my freedom!', 12, 0, 100, 0, 0, 0, 0, 28792, 0, 'Citizen of Havenshire - fights back'),
(28576, 1, 6, 'DIE!', 12, 0, 100, 0, 0, 0, 0, 28793, 0, 'Citizen of Havenshire - fights back'),
(28576, 2, 0, 'I almost... made it...', 12, 0, 100, 0, 0, 0, 0, 28768, 0, 'Citizen of Havenshire - dies on the run'),
(28577, 0, 0, 'P... Please don''t...', 12, 0, 100, 0, 0, 0, 0, 28763, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 1, 'No! Please! I... I have children! I... I...', 12, 0, 100, 0, 0, 0, 0, 28764, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 2, 'Spare my life! I will leave this place forever! Please!', 12, 0, 100, 0, 0, 0, 0, 28765, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 3, 'May the Light take mercy on your soul, death knight.', 12, 0, 100, 0, 0, 0, 0, 28766, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 4, 'Have mercy, $g sir:madam;!', 12, 0, 100, 0, 0, 0, 0, 28767, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 5, 'You make my children orphans on this day, fiend!', 12, 0, 100, 0, 0, 0, 0, 28769, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 0, 6, 'Why?', 12, 0, 100, 0, 0, 0, 0, 28770, 0, 'Citizen of Havenshire - begs for mercy'),
(28577, 1, 0, 'You''re not taking me without a fight!', 12, 0, 100, 0, 0, 0, 0, 28787, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 1, 'I won''t go down that easy!', 12, 0, 100, 0, 0, 0, 0, 28788, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 2, 'Die Scourge dog! DIE!', 12, 0, 100, 0, 0, 0, 0, 28789, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 3, 'Come then, death knight!', 12, 0, 100, 0, 0, 0, 0, 28790, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 4, 'Is this the best the Scourge can do?', 12, 0, 100, 0, 0, 0, 0, 28791, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 5, 'You may take my life, but you won''t take my freedom!', 12, 0, 100, 0, 0, 0, 0, 28792, 0, 'Citizen of Havenshire - fights back'),
(28577, 1, 6, 'DIE!', 12, 0, 100, 0, 0, 0, 0, 28793, 0, 'Citizen of Havenshire - fights back'),
(28577, 2, 0, 'I almost... made it...', 12, 0, 100, 0, 0, 0, 0, 28768, 0, 'Citizen of Havenshire - dies on the run'),
(28941, 0, 0, 'P... Please don''t...', 12, 0, 100, 0, 0, 0, 0, 28763, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 1, 'No! Please! I... I have children! I... I...', 12, 0, 100, 0, 0, 0, 0, 28764, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 2, 'Spare my life! I will leave this place forever! Please!', 12, 0, 100, 0, 0, 0, 0, 28765, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 3, 'May the Light take mercy on your soul, death knight.', 12, 0, 100, 0, 0, 0, 0, 28766, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 4, 'Have mercy, $g sir:madam;!', 12, 0, 100, 0, 0, 0, 0, 28767, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 5, 'You make my children orphans on this day, fiend!', 12, 0, 100, 0, 0, 0, 0, 28769, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 0, 6, 'Why?', 12, 0, 100, 0, 0, 0, 0, 28770, 0, 'Citizen of New Avalon - begs for mercy'),
(28941, 1, 0, 'You''re not taking me without a fight!', 12, 0, 100, 0, 0, 0, 0, 28787, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 1, 'I won''t go down that easy!', 12, 0, 100, 0, 0, 0, 0, 28788, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 2, 'Die Scourge dog! DIE!', 12, 0, 100, 0, 0, 0, 0, 28789, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 3, 'Come then, death knight!', 12, 0, 100, 0, 0, 0, 0, 28790, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 4, 'Is this the best the Scourge can do?', 12, 0, 100, 0, 0, 0, 0, 28791, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 5, 'You may take my life, but you won''t take my freedom!', 12, 0, 100, 0, 0, 0, 0, 28792, 0, 'Citizen of New Avalon - fights back'),
(28941, 1, 6, 'DIE!', 12, 0, 100, 0, 0, 0, 0, 28793, 0, 'Citizen of New Avalon - fights back'),
(28941, 2, 0, 'I almost... made it...', 12, 0, 100, 0, 0, 0, 0, 28768, 0, 'Citizen of New Avalon - dies on the run'),
(28942, 0, 0, 'P... Please don''t...', 12, 0, 100, 0, 0, 0, 0, 28763, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 1, 'No! Please! I... I have children! I... I...', 12, 0, 100, 0, 0, 0, 0, 28764, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 2, 'Spare my life! I will leave this place forever! Please!', 12, 0, 100, 0, 0, 0, 0, 28765, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 3, 'May the Light take mercy on your soul, death knight.', 12, 0, 100, 0, 0, 0, 0, 28766, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 4, 'Have mercy, $g sir:madam;!', 12, 0, 100, 0, 0, 0, 0, 28767, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 5, 'You make my children orphans on this day, fiend!', 12, 0, 100, 0, 0, 0, 0, 28769, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 0, 6, 'Why?', 12, 0, 100, 0, 0, 0, 0, 28770, 0, 'Citizen of New Avalon - begs for mercy'),
(28942, 1, 0, 'You''re not taking me without a fight!', 12, 0, 100, 0, 0, 0, 0, 28787, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 1, 'I won''t go down that easy!', 12, 0, 100, 0, 0, 0, 0, 28788, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 2, 'Die Scourge dog! DIE!', 12, 0, 100, 0, 0, 0, 0, 28789, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 3, 'Come then, death knight!', 12, 0, 100, 0, 0, 0, 0, 28790, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 4, 'Is this the best the Scourge can do?', 12, 0, 100, 0, 0, 0, 0, 28791, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 5, 'You may take my life, but you won''t take my freedom!', 12, 0, 100, 0, 0, 0, 0, 28792, 0, 'Citizen of New Avalon - fights back'),
(28942, 1, 6, 'DIE!', 12, 0, 100, 0, 0, 0, 0, 28793, 0, 'Citizen of New Avalon - fights back'),
(28942, 2, 0, 'I almost... made it...', 12, 0, 100, 0, 0, 0, 0, 28768, 0, 'Citizen of New Avalon - dies on the run'),
(28765, 0, 0, 'No mercy.', 15, 0, 100, 0, 0, 0, 0, 28771, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 1, 'Mercy is for the weak.', 15, 0, 100, 0, 0, 0, 0, 28773, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 2, 'End it.', 15, 0, 100, 0, 0, 0, 0, 28774, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 3, 'Finish it.', 15, 0, 100, 0, 0, 0, 0, 28775, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 4, 'No survivors.', 15, 0, 100, 0, 0, 0, 0, 28776, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 5, 'Show it the meaning of terror.', 15, 0, 100, 0, 0, 0, 0, 28782, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 6, 'End its miserable life.', 15, 0, 100, 0, 0, 0, 0, 28783, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 7, 'Give in to the darkness, death knight.', 15, 0, 100, 0, 0, 0, 0, 28784, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 0, 8, 'Living or dead, you will serve me.', 15, 0, 100, 0, 0, 0, 0, 28786, 0, 'The Lich King - whispers when a citizen cowers'),
(28765, 1, 0, 'Kill or be killed, $n.', 15, 0, 100, 0, 0, 0, 0, 28777, 0, 'The Lich King - whispers when a citizen fights back'),
(28765, 1, 1, 'Do not hesitate.', 15, 0, 100, 0, 0, 0, 0, 28778, 0, 'The Lich King - whispers when a citizen fights back'),
(28765, 1, 2, 'Harness your rage and focus!', 15, 0, 100, 0, 0, 0, 0, 28779, 0, 'The Lich King - whispers when a citizen fights back'),
(28765, 1, 3, 'Strike it down!', 15, 0, 100, 0, 0, 0, 0, 28780, 0, 'The Lich King - whispers when a citizen fights back'),
(28765, 1, 4, 'Do you think it would hesitate to kill you? A monster like you?', 15, 0, 100, 0, 0, 0, 0, 28785, 0, 'The Lich King - whispers when a citizen fights back'),
(28611, 1, 0, 'Faster, brother! I don''t know how much longer we can hold these Scourge monsters back!', 12, 0, 100, 0, 0, 0, 0, 28609, 0, 'Scarlet Captain - drives on a peasant'),
(28611, 1, 1, 'Double your efforts! Get this wood piled up and ready for shipment to New Avalon!', 12, 0, 100, 0, 0, 0, 0, 28610, 0, 'Scarlet Captain - drives on a peasant'),
(28611, 1, 2, 'The horns of war have sounded! We haven''t much time! Quicken your pace!', 12, 0, 100, 0, 0, 0, 0, 28615, 0, 'Scarlet Captain - drives on a peasant'),
(28611, 1, 3, 'Havenshire will soon be overrun with Scourge. We must hurry!', 12, 0, 100, 0, 0, 0, 0, 28616, 0, 'Scarlet Captain - drives on a peasant'),
(28557, 1, 0, 'I''m workin'' as fast as I can, cap''n!', 12, 0, 100, 0, 0, 0, 0, 28611, 0, 'Scarlet Peasant - answers a captain'),
(28557, 1, 1, 'I can''t keep this pace up, sir! If the Scourge don''t get me, exhaustion will!', 12, 0, 100, 0, 0, 0, 0, 28612, 0, 'Scarlet Peasant - answers a captain'),
(28557, 1, 2, 'I''m on it!', 12, 0, 100, 0, 0, 0, 0, 28613, 0, 'Scarlet Peasant - answers a captain'),
(28557, 1, 3, 'Got another pile ready to go! Outta my way!', 12, 0, 100, 0, 0, 0, 0, 28614, 0, 'Scarlet Peasant - answers a captain'),
(28658, 0, 0, 'GHOUL! PIT! NOW!', 12, 0, 100, 0, 0, 0, 0, 28940, 0, 'Gothik the Harvester SAY_GOTHIK_PIT'),
(28658, 0, 1, 'Get in that pit before I turn you into a pile of ash and feces!', 12, 0, 100, 0, 0, 0, 0, 28941, 0, 'Gothik the Harvester SAY_GOTHIK_PIT'),
(28658, 0, 2, 'Back you mindless wretch! Back to the pit!', 12, 0, 100, 0, 0, 0, 0, 28942, 0, 'Gothik the Harvester SAY_GOTHIK_PIT'),
(28658, 0, 3, 'The pit calls, minion. Go to it. NOW!', 12, 0, 100, 0, 0, 0, 0, 28943, 0, 'Gothik the Harvester SAY_GOTHIK_PIT'),
(28782, 0, 0, '%s rears up, beckoning you to ride it.', 16, 0, 100, 0, 0, 0, 0, 29069, 0, 'Acherus Deathcharger EMOTE_DEATHCHARGER_REARS_UP'),
(28919, 0, 0, 'My task is done!', 12, 0, 100, 0, 0, 0, 0, 29070, 0, 'Noth the Plaguebringer - throws the cauldron to its stand'),
(28914, 5, 0, 'Up here, $n. You weren''t followed, were you?', 12, 0, 100, 0, 0, 0, 0, 29178, 0, 'Orbaz Bloodbane - calls the player up the stairs');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (28576, 28577, 28919, 28941, 28942);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (28576, 28577, 28919, 28941, 28942);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (28611, 28914) AND `id` = 10;
DELETE FROM `smart_scripts` WHERE `source_type` = 9 AND `entryorguid` IN (2857600, 2857601, 2857700, 2857701, 2861110, 2894100, 2894101, 2894200, 2894201);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(28576,0,0,0,4,0,100,0,0,0,0,0,0,87,2857600,2857600,2857600,2857600,2857601,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Aggro - Run Random Script'),
(28576,0,1,0,6,0,10,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Death - Say Line 2'),
(2857600,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 0'),
(2857600,9,1,0,0,0,100,0,0,0,0,0,0,11,52716,2,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Cast ''Terrified'''),
(2857600,9,2,0,0,0,50,0,1500,1500,0,0,0,1,0,0,0,0,0,0,10,128581,28765,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 0 (The Lich King)'),
(2857601,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 1'),
(2857601,9,1,0,0,0,50,0,1500,1500,0,0,0,1,1,0,0,0,0,0,10,128581,28765,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 1 (The Lich King)'),
(28577,0,0,0,4,0,100,0,0,0,0,0,0,87,2857700,2857700,2857700,2857700,2857701,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Aggro - Run Random Script'),
(28577,0,1,0,6,0,10,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Death - Say Line 2'),
(2857700,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 0'),
(2857700,9,1,0,0,0,100,0,0,0,0,0,0,11,52716,2,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Cast ''Terrified'''),
(2857700,9,2,0,0,0,50,0,1500,1500,0,0,0,1,0,0,0,0,0,0,10,128581,28765,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 0 (The Lich King)'),
(2857701,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 1'),
(2857701,9,1,0,0,0,50,0,1500,1500,0,0,0,1,1,0,0,0,0,0,10,128581,28765,0,0,0,0,0,'Citizen of Havenshire - On Script - Say Line 1 (The Lich King)'),
(28941,0,0,0,4,0,100,0,0,0,0,0,0,87,2894100,2894100,2894100,2894100,2894101,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Aggro - Run Random Script'),
(28941,0,1,0,6,0,10,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Death - Say Line 2'),
(2894100,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 0'),
(2894100,9,1,0,0,0,100,0,0,0,0,0,0,11,52716,2,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Cast ''Terrified'''),
(2894100,9,2,0,0,0,50,0,1500,1500,0,0,0,1,0,0,0,0,0,0,10,129882,28765,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 0 (The Lich King)'),
(2894101,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 1'),
(2894101,9,1,0,0,0,50,0,1500,1500,0,0,0,1,1,0,0,0,0,0,10,129882,28765,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 1 (The Lich King)'),
(28942,0,0,0,4,0,100,0,0,0,0,0,0,87,2894200,2894200,2894200,2894200,2894201,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Aggro - Run Random Script'),
(28942,0,1,0,6,0,10,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Death - Say Line 2'),
(2894200,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 0'),
(2894200,9,1,0,0,0,100,0,0,0,0,0,0,11,52716,2,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Cast ''Terrified'''),
(2894200,9,2,0,0,0,50,0,1500,1500,0,0,0,1,0,0,0,0,0,0,10,129882,28765,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 0 (The Lich King)'),
(2894201,9,0,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 1'),
(2894201,9,1,0,0,0,50,0,1500,1500,0,0,0,1,1,0,0,0,0,0,10,129882,28765,0,0,0,0,0,'Citizen of New Avalon - On Script - Say Line 1 (The Lich King)'),
(28611,0,10,0,75,0,100,0,0,28557,8,45000,0,80,2861110,0,0,0,0,0,1,0,0,0,0,0,0,0,'Scarlet Captain - Within 8 Yards of a Scarlet Peasant - Run Script'),
(2861110,9,0,0,0,0,100,0,0,0,0,0,0,127,0,6000,0,0,0,0,1,0,0,0,0,0,0,0,'Scarlet Captain - On Script - Pause Movement'),
(2861110,9,1,0,0,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,19,28557,20,0,0,0,0,0,'Scarlet Captain - On Script - Set Orientation Closest Creature ''Scarlet Peasant'''),
(2861110,9,2,0,0,0,100,0,500,500,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Scarlet Captain - On Script - Say Line 1'),
(2861110,9,3,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,19,28557,20,0,0,0,0,0,'Scarlet Captain - On Script - Say Line 1 (Scarlet Peasant)'),
(28919,0,0,1,20,0,100,0,12716,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Noth the Plaguebringer - On Quest ''The Plaguebringer''s Request'' Rewarded - Say Line 0'),
(28919,0,1,0,61,0,100,0,0,0,0,0,0,11,52706,0,0,0,0,0,1,0,0,0,0,0,0,0,'Noth the Plaguebringer - Linked - Cast ''Create Plague Cauldron'''),
(28914,0,10,0,10,0,100,0,1,20,60000,60000,1,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,'Orbaz Bloodbane - Within 0-20 Range Out of Combat LoS - Say Line 5');

-- Orbaz Bloodbane calls only the ones who bring "Behind Scarlet Lines" to him.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 28914 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 28914, 0, 0, 47, 0, 12723, 10, 0, 0, 0, 0, '', 'Orbaz Bloodbane calls the player who has quest Behind Scarlet Lines');

-- ---------------------------------------------------------------------------
-- Quest 12711 "Abandoned Mail": the opened letter comes to the player with "News From The North"
-- ---------------------------------------------------------------------------
UPDATE `quest_template_addon` SET `RewardMailTemplateID` = 236 WHERE `ID` = 12711;
DELETE FROM `mail_loot_template` WHERE `Entry` = 236;
INSERT INTO `mail_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(236, 39317, 0, 100, 0, 1, 0, 1, 1, 'Abandoned Mail - News From The North');

-- ---------------------------------------------------------------------------
-- Quest 12687 "Into the Realm of Shadows"
-- ---------------------------------------------------------------------------
-- The realm of shadows ends with the ride: the aura came back at the next border of an area while the quest was complete,
-- and Salanar could not be seen from inside.
UPDATE `spell_area` SET `quest_start_status` = 8, `quest_end_status` = 8 WHERE `spell` = 52693 AND `area` = 4298;
