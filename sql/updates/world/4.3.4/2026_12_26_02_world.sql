-- Silverpine Forest, part 3: the Forsaken Front, Ambermill, Pyrewood Village and the end of the campaign (zone 130), Horde only.
-- Positions are target positions of the original spells, quest markers of the client (quest_poi) or web map pins (rounded to about 5 yards);
-- the height is the ground height of the map. Everything else that is not taken from data is marked with "estimate".

-- ---------------------------------------------------------------------------
-- 1. Quest order
-- ---------------------------------------------------------------------------
-- Rise, Godfrey after the flight to the Forsaken Front, the tasks of the camp after the resurrection
UPDATE `quest_template_addon` SET `PrevQuestID`=27438 WHERE `ID`=27472;
UPDATE `quest_template_addon` SET `PrevQuestID`=27472 WHERE `ID` IN (27474,27475,27510);
-- Practical Vengeance and the item quest Ley Energies belong to the work for Dalar Dawnweaver
UPDATE `quest_template_addon` SET `PrevQuestID`=27476 WHERE `ID` IN (27480,27483);
-- Godfrey, Walden and Ashbury go with the player after Ambermill
-- 27542 has no objectives, Sylvanas only sends the player to the front with it
UPDATE `quest_template_addon` SET `PrevQuestID`=27518 WHERE `ID` IN (27542,27574);
UPDATE `quest_template_addon` SET `PrevQuestID`=27542 WHERE `ID` IN (27547,27548,27550);
UPDATE `quest_template_addon` SET `PrevQuestID`=27594 WHERE `ID`=27601;

-- ---------------------------------------------------------------------------
-- 2. Phases
-- ---------------------------------------------------------------------------
DELETE FROM `phase_area` WHERE `AreaId`=130 AND `PhaseId` IN (169,170,171,172,194,195,196,197,199,200);
DELETE FROM `phase_area` WHERE `AreaId`=233 AND `PhaseId` IN (169,198);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(130,169,'Silverpine Forest - Default phase'),
(130,170,'Silverpine Forest - Forsaken Front and 7th Legion after the resurrection of Godfrey'),
(130,171,'Silverpine Forest - Dimensional barrier of Ambermill'),
(130,172,'Silverpine Forest - Lorna Crowley in the camp of the Gilneas Liberation Front'),
(130,194,'Silverpine Forest - Forsaken Front before the resurrection of Godfrey'),
(130,195,'Silverpine Forest - Sylvanas and Cromush at the Forsaken Front'),
(130,196,'Silverpine Forest - Godfrey, Walden and Ashbury at the Forsaken Front'),
(130,197,'Silverpine Forest - The val''kyr at the Forsaken Front'),
(130,199,'Silverpine Forest - Pyrewood Village burns'),
(130,200,'Silverpine Forest - Sylvanas and Cromush at the Greymane Wall'),
(233,169,'Ambermill - Default phase'),
(233,198,'Ambermill - Pocket dimension');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=130 AND `SourceGroup` IN (170,171,172,194,195,196,197,199,200);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=233 AND `SourceGroup` IN (169,198);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,170,130,0,0,47,0,27472,66,0,0,0,0,'','Phase 170 if quest Rise, Godfrey is complete or rewarded'),
(26,171,130,0,0,47,0,27518,66,0,1,0,0,'','Phase 171 if quest Transdimensional Warfare: Chapter III is not complete or rewarded'),
(26,172,130,0,0,47,0,27472,66,0,0,0,0,'','Phase 172 if quest Rise, Godfrey is complete or rewarded'),
(26,172,130,0,0,47,0,27594,66,0,1,0,0,'','AND quest On Her Majestys Secret Service is not complete or rewarded'),
(26,194,130,0,0,47,0,27438,74,0,0,0,0,'','Phase 194 if quest The Great Escape is taken, complete or rewarded'),
(26,194,130,0,0,47,0,27472,1,0,0,0,0,'','AND quest Rise, Godfrey is not taken'),
(26,195,130,0,0,47,0,27472,66,0,0,0,0,'','Phase 195 if quest Rise, Godfrey is complete or rewarded'),
(26,195,130,0,0,47,0,27601,1,0,0,0,0,'','AND quest Cities in Dust is not taken'),
(26,195,130,0,1,47,0,27472,66,0,0,0,0,'','OR quest Rise, Godfrey is complete or rewarded'),
(26,195,130,0,1,47,0,27322,10,0,0,0,0,'','AND quest 27322, which ends at High Warlord Cromush, is still in the log'),
(26,195,130,0,2,47,0,27472,66,0,0,0,0,'','OR quest Rise, Godfrey is complete or rewarded'),
(26,195,130,0,2,47,0,27510,10,0,0,0,0,'','AND quest 27510, which ends at High Warlord Cromush, is still in the log'),
(26,196,130,0,0,47,0,27472,66,0,0,0,0,'','Phase 196 if quest Rise, Godfrey is complete or rewarded'),
(26,196,130,0,0,47,0,27518,64,0,1,0,0,'','AND quest Transdimensional Warfare: Chapter III is not rewarded'),
(26,197,130,0,0,47,0,27472,66,0,0,0,0,'','Phase 197 if quest Rise, Godfrey is complete or rewarded'),
(26,197,130,0,0,47,0,27601,66,0,1,0,0,'','AND quest Cities in Dust is not complete or rewarded'),
(26,197,130,0,1,47,0,27475,10,0,0,0,0,'','OR quest Unyielding Servitors is in the log'),
(26,199,130,0,0,47,0,27550,66,0,0,0,0,'','Phase 199 if quest Pyrewoods Fall is complete or rewarded'),
(26,200,130,0,0,47,0,27601,66,0,0,0,0,'','Phase 200 if quest Cities in Dust is complete or rewarded'),
(26,169,233,0,0,1,0,85361,0,0,1,0,0,'','Phase 169 if player has not aura Dimensional Shift'),
(26,198,233,0,0,1,0,85361,0,0,0,0,0,'','Phase 198 if player has aura Dimensional Shift');
-- The barrier around Ambermill vanishes with the archmage
UPDATE `gameobject` SET `PhaseId`=171 WHERE `guid`=209808;

-- ---------------------------------------------------------------------------
-- 3. Auras of the scenes and of the three companions
-- ---------------------------------------------------------------------------
DELETE FROM `spell_area` WHERE `spell` IN (85149,85516,85864);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`flags`,`quest_start_status`,`quest_end_status`) VALUES
(85149,5387,27472,0,0,0,2,3,8,0),
(85516,130,27518,27601,0,0,2,3,64,1),
(85516,130,27547,27601,0,0,2,3,74,1),
(85516,130,27547,27601,0,690,2,3,10,65),
(85516,130,27548,27601,0,0,2,3,74,1),
(85516,130,27548,27601,0,690,2,3,10,65),
(85516,130,27550,27601,0,0,2,3,74,1),
(85516,130,27550,27601,0,690,2,3,10,65),
(85516,130,27574,27601,0,0,2,3,74,1),
(85516,130,27574,27601,0,690,2,3,10,65),
(85516,130,27575,27601,0,0,2,3,74,1),
(85516,130,27575,27601,0,690,2,3,10,65),
(85516,130,27577,27601,0,0,2,3,74,1),
(85516,130,27577,27601,0,690,2,3,10,65),
(85516,130,27580,27601,0,0,2,3,74,1),
(85516,130,27580,27601,0,690,2,3,10,65),
(85516,130,27594,27601,0,0,2,3,74,1),
(85516,130,27594,27601,0,690,2,3,10,65),
(85864,130,27601,0,0,0,2,3,8,0),
(85864,4706,27601,0,0,0,2,3,8,0);
-- 85516: the three accompany the player from the end of Ambermill until Cities in Dust is taken. Who still has one of their quests then gets them back
-- after Cities in Dust, otherwise it could never be turned in
-- (Only the rows of the changed quest are looked at when a quest changes, therefore each of their quests needs a row for the time before it too;
-- the race mask of the Horde is only there because the key must differ)
-- They are given again after a login, a saved one would come without its creatures
DELETE FROM `spell_custom_attr` WHERE `entry` IN (85149,85516,85517,85518,85519,85864);
INSERT INTO `spell_custom_attr` (`entry`,`attributes`) VALUES
(85149,16777216),(85516,16777216),(85517,16777216),(85518,16777216),(85519,16777216),(85864,16777216);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (85149,85361,85516,85584,85864);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85149,'spell_silverpine_summon_forsaken_front_actors'),
(85361,'spell_silverpine_dimensional_shift'),
(85516,'spell_silverpine_front_line_master_aura'),
(85584,'spell_silverpine_execute'),
(85864,'spell_silverpine_summon_sylvanas_march');
DELETE FROM `spell_target_position` WHERE `ID` IN (85317,85318,85360,85864);
INSERT INTO `spell_target_position` (`ID`,`EffectIndex`,`MapID`,`PositionX`,`PositionY`,`PositionZ`,`Orientation`,`VerifiedBuild`) VALUES
(85317,0,0,290,376,-65,3.9,0), -- bottom of the Dalaran Crater next to the portal back (estimate)
(85318,0,0,453,1469,125.2,0.9,0), -- in front of Dalar Dawnweaver at the Sepulcher (estimate)
(85360,0,0,-120,798,66.2,1.9,0), -- town hall of Ambermill (the building is known from player reports, the place in it is an estimate)
(85864,0,0,-155,1270.5,51.5,3.05,0); -- place of Sylvanas at the Forsaken Front

-- ---------------------------------------------------------------------------
-- 4. Creature templates
-- ---------------------------------------------------------------------------
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_sylvanas_rise_godfrey' WHERE `entry` IN (45605);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_archmage_ataeric' WHERE `entry` IN (2120);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_daschla_ambermill' WHERE `entry` IN (45775);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_front_line_companion' WHERE `entry` IN (45878,45879,45880);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_cowering_trooper' WHERE `entry` IN (45910);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_pyrewood_torch_target' WHERE `entry` IN (45937,45938,45939);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_sean_dempsey' WHERE `entry` IN (45977);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_lorna_crowley' WHERE `entry` IN (45997);
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_silverpine_sylvanas_cities_in_dust' WHERE `entry` IN (46026);
DELETE FROM `smart_scripts` WHERE `entryorguid`=2120 AND `source_type`=0;
-- Invisible targets
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|128 WHERE `entry` IN (45764,45937,45938,45939);
UPDATE `creature_template` SET `npcflag`=1 WHERE `entry`=45910;
-- The val'kyr float
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (45583,45584,45585,45609,45610,45611,45625,45626,45627,45775,46032,46033,46034);
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES
(45583,0,1,0,NULL),(45584,0,1,0,NULL),(45585,0,1,0,NULL),(45609,0,1,0,NULL),(45610,0,1,0,NULL),(45611,0,1,0,NULL),(45625,0,1,0,NULL),
(45626,0,1,0,NULL),(45627,0,1,0,NULL),(45775,0,1,0,NULL),(46032,0,1,0,NULL),(46033,0,1,0,NULL),(46034,0,1,0,NULL);

-- Portals of Dalar Dawnweaver to the Dalaran Crater and back
UPDATE `creature_template` SET `npcflag`=16777216 WHERE `entry` IN (45731,45732);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (45731,45732);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(45731,85317,1,0),
(45732,85318,1,0);

-- Portal to Ambermill in Beren's Peril. Dimensional Shift can only be cast in Ambermill, therefore the aura is added before the player is sent there
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45752;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12054 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`) VALUES
(12054,0,0,'<Use the Ambermill Dimensional Portal.>',45818,1,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45752 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`action_type`,`action_param1`,`action_param2`,`target_type`,`comment`) VALUES
(45752,0,0,1,62,0,100,0,12054,0,72,0,0,7,'Ambermill Dimensional Portal - On Gossip Option 0 Selected - Close Gossip'),
(45752,0,1,2,61,0,100,0,0,0,75,85361,0,7,'Ambermill Dimensional Portal - On Gossip Option 0 Selected - Add Aura Dimensional Shift'),
(45752,0,2,0,61,0,100,0,0,0,134,85360,2,7,'Ambermill Dimensional Portal - On Gossip Option 0 Selected - Invoker Casts Portal to Ambermill');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=85600;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12054;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (45731,45732);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=45728 AND `SourceEntry`=61310;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=45896 AND `SourceEntry`=61505;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85600,0,0,31,0,3,45937,0,0,0,0,'','Throw Torch hits Pyrewood Torch Target (inn)'),
(13,1,85600,0,1,31,0,3,45938,0,0,0,0,'','Throw Torch hits Pyrewood Torch Target (chapel)'),
(13,1,85600,0,2,31,0,3,45939,0,0,0,0,'','Throw Torch hits Pyrewood Torch Target (town hall)'),
(15,12054,0,0,0,47,0,27513,10,0,0,0,0,'','Portal to Ambermill if quest Transdimensional Warfare: Chapter II is in the log'),
(15,12054,0,0,1,47,0,27513,64,0,0,0,0,'','OR quest Transdimensional Warfare: Chapter II is rewarded'),
(15,12054,0,0,1,47,0,27518,66,0,1,0,0,'','AND quest Transdimensional Warfare: Chapter III is not complete or rewarded'),
(18,45731,85317,0,0,8,0,27476,0,0,0,0,0,'','Portal to Dalaran Crater if quest Dalar Dawnweaver is rewarded'),
(18,45732,85318,0,0,6,0,67,0,0,0,0,0,'','Portal to the Sepulcher if player is Horde'),
(1,45728,61310,0,0,8,0,27476,0,0,0,0,0,'','Ley Energies only if quest Dalar Dawnweaver is rewarded'),
(1,45896,61505,0,0,8,0,27518,0,0,0,0,0,'','I Never Forget a Face only if quest Transdimensional Warfare: Chapter III is rewarded');
-- Quest items only for who needs them
UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE (`Entry`=45711 AND `Item`=61307) OR (`Entry`=47009 AND `Item`=61307) OR (`Entry`=45728 AND `Item`=61311) OR (`Entry`=45734 AND `Item`=61312)
 OR (`Entry` IN (45855,45995) AND `Item`=61510) OR (`Entry`=45896 AND `Item` IN (61506,61507,61508));

-- Relios the Relic Keeper
DELETE FROM `smart_scripts` WHERE `entryorguid`=45734 AND `source_type`=0 AND `id`=10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`action_type`,`action_param1`,`target_type`,`comment`) VALUES
(45734,0,10,0,4,0,100,0,1,0,2,'Relios the Relic Keeper - On Aggro - Say Line 0');

-- ---------------------------------------------------------------------------
-- 5. Texts (broadcast_text; who says which line of the idle talk, of the executions and of the troopers is an estimate)
-- ---------------------------------------------------------------------------
DELETE FROM `creature_text` WHERE `CreatureID` IN (2120,45605,45606,45612,45734,45775,45781,45878,45879,45880,45910,45977,45997,46026,46028,46031,46032,46033,46034,46035,46036);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(2120,0,0,'Minions, destroy the interloper! The shield must not come down!',14,0,100,0,0,0,0,45824,0,'Archmage Ataeric'),
(2120,1,0,'You will not succeed, monster!',14,0,100,0,0,0,0,45825,0,'Archmage Ataeric'),
(45605,0,0,'Rise, Lord Vincent Godfrey. Be reborn as an instrument of my vengeance!',12,0,100,25,0,0,0,45740,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45605,1,0,'You live to serve me, Godfrey. Together we will crush the worgen uprising and retake Gilneas for the Forsaken.',12,0,100,25,0,0,0,45742,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45605,2,0,'Yes, of course...',12,0,100,273,0,0,0,45744,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45605,3,0,'Prepare your men. The Gilneas Liberation Front amasses at the Greymane Wall. Soon their reinforcements from Stormwind will arrive. We haven''t a minute to waste.',12,0,100,1,0,0,0,45748,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45605,4,0,'Armor, weapons, whatever you may need, you will find at the supply depot behind me. Go now.',12,0,100,1,0,0,0,45750,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45605,5,0,'Once again you have impressed me, $n. Without your aid, we would have not made it this far. Walk with me...',12,0,100,1,0,0,0,45751,0,'Lady Sylvanas Windrunner, Rise, Godfrey'),
(45606,0,0,'I live again...',12,0,100,1,0,0,0,45741,0,'Lord Godfrey, Rise, Godfrey'),
(45606,1,0,'The irony of what I have become is not lost upon me, Lady Sylvanas.',12,0,100,1,0,0,0,45745,0,'Lord Godfrey, Rise, Godfrey'),
(45606,2,0,'Though as I have always said, better dead than worgen.',12,0,100,1,0,0,0,45746,0,'Lord Godfrey, Rise, Godfrey'),
(45606,3,0,'Or in this case, better undead than worgen.',12,0,100,1,0,0,0,45747,0,'Lord Godfrey, Rise, Godfrey'),
(45606,4,0,'As you wish, Banshee Queen.',12,0,100,273,0,0,0,45749,0,'Lord Godfrey, Rise, Godfrey'),
(45612,0,0,'For the Horde...',12,0,100,1,0,0,0,45743,0,'High Warlord Cromush, Rise, Godfrey'),
(45734,0,0,'You will have to pry the relics of the Dalaran archmages from my dead hands!',12,0,100,0,0,0,0,45807,0,'Relios the Relic Keeper'),
(45775,0,0,'The dimensional barrier is broken! TAKE THEM NOW! FOR THE BANSHEE QUEEN!',14,0,100,397,0,0,0,45843,0,'Daschla in Ambermill'),
(45775,1,0,'Rise, magi! Be reborn as Forsaken!',14,0,100,397,0,0,0,45844,0,'Daschla in Ambermill'),
(45781,0,0,'We will... never... give up!',12,0,100,0,0,0,0,45826,0,'Ambermill Mage'),
(45781,0,1,'The armies of the Alliance will march upon your bones!',12,0,100,0,0,0,0,45827,0,'Ambermill Mage'),
(45781,0,2,'Lordaeron belongs to the Alliance. You only delay the inevitable...',12,0,100,0,0,0,0,45828,0,'Ambermill Mage'),
(45781,0,3,'RUN! DO NOT LET THEM TURN YOU!',12,0,100,0,0,0,0,45829,0,'Ambermill Mage'),
(45878,0,0,'Crowley? I knew him. He was nothing more than a criminal before the curse took hold of our land. Now he''s a great worgen hero? Sickening...',12,0,100,1,0,0,0,46021,0,'Lord Godfrey, companion'),
(45878,0,1,'Bloodfang? When the attacks upon Gilneas first occurred, it was Bloodfang''s worgen that lead the charge. This monster and his pack have been terrorizing these lands for years.',12,0,100,5,0,0,0,46022,0,'Lord Godfrey, companion'),
(45878,0,2,'Just do as I say and this war will end without incident. Unless you count the death of every worgen in Lordaeron as an incident.',12,0,100,25,0,0,0,46023,0,'Lord Godfrey, companion'),
(45878,0,3,'Never did I dream that our "king" would betray us as he did. To think that he had been a worgen in secret while he ruled over us. Sickening...',12,0,100,1,0,0,0,46024,0,'Lord Godfrey, companion'),
(45878,0,4,'"It''s over, Godfrey..." That''s what he told me right before I jumped off of the cliff. NOTHING IS OVER, GREYMANE! I LIVE AGAIN!',12,0,100,1,0,0,0,46025,0,'Lord Godfrey, companion'),
(45878,0,5,'We used to burn the worgen when we killed them - to be sure that they were dead.',12,0,100,1,0,0,0,46026,0,'Lord Godfrey, companion'),
(45878,0,6,'Gilneas was an impossible dream. Only a man of true vision could have seen it through... but Greymane? Never...',12,0,100,274,0,0,0,46027,0,'Lord Godfrey, companion'),
(45878,0,7,'For pity''s sake, Ashbury, cover yourself. Your leg bones are popping out.',12,0,100,1,0,0,0,46028,0,'Lord Godfrey, companion'),
(45878,0,8,'Keep the conversations curt. I am in no mood for whining or rambling.',12,0,100,5,0,0,0,46036,0,'Lord Godfrey, companion'),
(45878,1,0,'This is a mercy killing.',12,0,100,0,0,0,0,45954,0,'Lord Godfrey, companion'),
(45878,1,1,'Cowards don''t get to return home.',12,0,100,0,0,0,0,45955,0,'Lord Godfrey, companion'),
(45878,1,2,'Worthless maggot.',12,0,100,0,0,0,0,45956,0,'Lord Godfrey, companion'),
(45878,1,3,'Get out of my sight before I execute you!',12,0,100,25,0,0,0,45952,0,'Lord Godfrey, companion'),
(45878,2,0,'Cowardly dog. Run back to your mommy and hide.',12,0,100,5,0,0,0,45947,0,'Lord Godfrey, companion'),
(45878,2,1,'The Dark Lady lets these mongrels live? Useless...',12,0,100,6,0,0,0,45948,0,'Lord Godfrey, companion'),
(45878,2,2,'I would have burned this whole place down with them in it...',12,0,100,273,0,0,0,45950,0,'Lord Godfrey, companion'),
(45878,2,3,'These cowering troopers should die in shame. This is an embarassment.',12,0,100,25,0,0,0,45951,0,'Lord Godfrey, companion'),
(45878,3,0,'Some people only want to watch the world burn. Others want to be the ones responsible for burning it...',12,0,100,11,0,0,0,45974,0,'Lord Godfrey, companion'),
(45878,3,1,'Through fire we purge this land of its impurities.',12,0,100,1,0,0,0,45975,0,'Lord Godfrey, companion'),
(45878,3,2,'Reduced to ashes... Soon nothing will be left of Gilneas or the worgen taint.',12,0,100,1,0,0,0,45976,0,'Lord Godfrey, companion'),
(45878,4,0,'Lorna, is that how you greet old friends? ',12,0,100,6,0,0,0,46073,0,'Lord Godfrey, companion'),
(45878,5,0,'My kingdom? My kingdom is no more.',12,0,100,6,0,0,0,46076,0,'Lord Godfrey, companion'),
(45878,6,0,'Your father and Greymane saw to that... No, Gilneas died when they allowed murderous beasts to reign free. Unchecked.',12,0,100,25,0,0,0,46077,0,'Lord Godfrey, companion'),
(45878,7,0,'Now lay down your arms and surrender. We are not here to kill you. Not yet.',12,0,100,1,0,0,0,46078,0,'Lord Godfrey, companion'),
(45878,8,0,'Quickly! We must head back to the Forsaken Front before we are discovered!',12,0,100,0,0,0,0,46084,0,'Lord Godfrey, companion'),
(45878,9,0,'HAH! Don''t you recognize us, Dempsey? It''s Godfrey. I have here Lord Walden and Baron Ashbury. We''ve "saved" you and this is the thanks that we get?',12,0,100,0,0,0,0,46043,0,'Lord Godfrey, companion'),
(45878,10,0,'You always were a spineless coward, Dempsey.',12,0,100,0,0,0,0,46053,0,'Lord Godfrey, companion'),
(45879,0,0,'This is undoubtedly Godfrey''s fault.',12,0,100,1,0,0,0,46034,0,'Lord Walden, companion'),
(45879,0,1,'I always loved Silverpine -- until the Lich King let loose his rampaging Scourge armies and turned the land into a massive rotting corpse pit. Now the sight of it boils my green blood.',12,0,100,1,0,0,0,46035,0,'Lord Walden, companion'),
(45879,0,2,'I''m losing my mind. Can''t keep my thoughts together...',12,0,100,1,0,0,0,46037,0,'Lord Walden, companion'),
(45879,0,3,'Rage is the only emotion I have left.',12,0,100,1,0,0,0,46038,0,'Lord Walden, companion'),
(45879,0,4,'I am more than Forsaken... more than a man... I am something new. Something... else.',12,0,100,1,0,0,0,46040,0,'Lord Walden, companion'),
(45879,1,0,'This is a mercy killing.',12,0,100,0,0,0,0,45954,0,'Lord Walden, companion'),
(45879,1,1,'Cowards don''t get to return home.',12,0,100,0,0,0,0,45955,0,'Lord Walden, companion'),
(45879,1,2,'Worthless maggot.',12,0,100,0,0,0,0,45956,0,'Lord Walden, companion'),
(45879,1,3,'Get out of my sight before I execute you!',12,0,100,25,0,0,0,45952,0,'Lord Walden, companion'),
(45879,2,0,'Cowardly dog. Run back to your mommy and hide.',12,0,100,5,0,0,0,45947,0,'Lord Walden, companion'),
(45879,2,1,'The Dark Lady lets these mongrels live? Useless...',12,0,100,6,0,0,0,45948,0,'Lord Walden, companion'),
(45879,2,2,'I would have burned this whole place down with them in it...',12,0,100,273,0,0,0,45950,0,'Lord Walden, companion'),
(45879,2,3,'These cowering troopers should die in shame. This is an embarassment.',12,0,100,25,0,0,0,45951,0,'Lord Walden, companion'),
(45880,0,0,'I feel slightly unhinged. I am not taking well to this... condition.',12,0,100,1,0,0,0,46020,0,'Baron Ashbury, companion'),
(45880,0,1,'I did not bring this wretched affliction upon myself, Godfrey. It was a "gift," remember? Now kindly enjoy the "gift" and shut up.',12,0,100,1,0,0,0,46029,0,'Baron Ashbury, companion'),
(45880,0,2,'They should have burned my damned corpse.',12,0,100,1,0,0,0,46030,0,'Baron Ashbury, companion'),
(45880,0,3,'Being Forsaken has its benefits. Let me see... I am able to practically live underwater. I can stay submerged 233%% longer than any fleshy mortal. Yes, count it, 233%%.',12,0,100,1,0,0,0,46031,0,'Baron Ashbury, companion'),
(45880,0,4,'Oh, and I am now able to shrug off mind controlling effects - BECAUSE I LACK A BRAIN!',12,0,100,5,0,0,0,46032,0,'Baron Ashbury, companion'),
(45880,0,5,'And perhaps the best part, I now have a hungering for the flesh of other humanoids. Cannibalizing their rotting corpses grants me power. Yes, DE-LI-CIOUS...',12,0,100,5,0,0,0,46033,0,'Baron Ashbury, companion'),
(45880,0,6,'Vengeance will be ours!',12,0,100,5,0,0,0,46039,0,'Baron Ashbury, companion'),
(45880,1,0,'This is a mercy killing.',12,0,100,0,0,0,0,45954,0,'Baron Ashbury, companion'),
(45880,1,1,'Cowards don''t get to return home.',12,0,100,0,0,0,0,45955,0,'Baron Ashbury, companion'),
(45880,1,2,'Worthless maggot.',12,0,100,0,0,0,0,45956,0,'Baron Ashbury, companion'),
(45880,1,3,'Get out of my sight before I execute you!',12,0,100,25,0,0,0,45952,0,'Baron Ashbury, companion'),
(45880,2,0,'Cowardly dog. Run back to your mommy and hide.',12,0,100,5,0,0,0,45947,0,'Baron Ashbury, companion'),
(45880,2,1,'The Dark Lady lets these mongrels live? Useless...',12,0,100,6,0,0,0,45948,0,'Baron Ashbury, companion'),
(45880,2,2,'I would have burned this whole place down with them in it...',12,0,100,273,0,0,0,45950,0,'Baron Ashbury, companion'),
(45880,2,3,'These cowering troopers should die in shame. This is an embarassment.',12,0,100,25,0,0,0,45951,0,'Baron Ashbury, companion'),
(45910,0,0,'Is it safe?',12,0,100,0,0,0,0,45937,0,'Cowering Trooper'),
(45910,0,1,'Are... are they all dead?',12,0,100,0,0,0,0,45938,0,'Cowering Trooper'),
(45910,0,2,'They struck from the shadows. We didn''t stand a chance.',12,0,100,0,0,0,0,45939,0,'Cowering Trooper'),
(45910,0,3,'I thought I was done for!',12,0,100,0,0,0,0,45940,0,'Cowering Trooper'),
(45910,0,4,'You must be the hero that everyone is talking about. Thank you.',12,0,100,0,0,0,0,45941,0,'Cowering Trooper'),
(45910,0,5,'They''re EVERYWHERE! WATCH OUT!',12,0,100,0,0,0,0,45943,0,'Cowering Trooper'),
(45910,0,6,'We overheard their orders... no survivors...',12,0,100,0,0,0,0,45944,0,'Cowering Trooper'),
(45910,0,7,'There were... too many!',12,0,100,0,0,0,0,45964,0,'Cowering Trooper'),
(45910,0,8,'They came out of nowhere!',12,0,100,0,0,0,0,45966,0,'Cowering Trooper'),
(45977,0,0,'Wha? What happened to me? WHO ARE YOU PEOPLE?',12,0,100,0,0,0,0,46041,0,'Sean Dempsey'),
(45977,1,0,'HELP! HELP! I''ve been captured by monsters!',12,0,100,0,0,0,0,46042,0,'Sean Dempsey'),
(45977,2,0,'You... You saved me? I''m a damned monster! YOU''RE A DAMNED MONSTER! LOOK AT YOURSELF!',12,0,100,0,0,0,0,46049,0,'Sean Dempsey'),
(45997,0,0,'Godfrey? So the rumors are true.',12,0,100,397,0,0,0,46074,0,'Commander Lorna Crowley'),
(45997,1,0,'You would betray your kingdom out of spite?',12,0,100,6,0,0,0,46075,0,'Commander Lorna Crowley'),
(45997,2,0,'HAH! You''ll have to kill me! DIE!',12,0,100,11,0,0,0,46079,0,'Commander Lorna Crowley'),
(45997,3,0,'%s falls unconscious.',16,0,100,0,0,0,0,46080,0,'Commander Lorna Crowley'),
(46026,0,0,'Onward, $n! We will beat back the Alliance dogs and secure Lordaeron for the Forsaken! For the Horde!',12,0,100,15,0,0,0,46139,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,1,0,'I will leave your cities in dust and your lives in ruin!',14,0,100,22,0,0,0,46141,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,2,0,'Lay down your arms and surrender!',14,0,100,22,0,0,0,46142,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,3,0,'Look at them, $p. They scurry like rats, veering headlong to their doom. Surely Crowley and Bloodfang can see the futility in this!',12,0,100,1,0,0,0,46143,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,4,0,'To the Greymane Wall! We will force their hand.',12,0,100,25,0,0,0,46144,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,5,0,'Crowley, your forces have fallen before my mighty army. You have lost!',14,0,100,22,0,0,0,46188,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,6,0,'You frivolously throw away the lives of your people while your own king sits atop his throne of lies, nary lifting a finger to help.',12,0,100,1,0,0,0,46190,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,7,0,'Is Gilneas worth the lives that have been lost? The lives that will be lost? You cannot win.',12,0,100,6,0,0,0,46191,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,8,0,'And your daughter? You could have saved her... You could have offered her your blood, yet you did not. Why?',12,0,100,6,0,0,0,46194,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,9,0,'Nothing, yet...',12,0,100,274,0,0,0,46196,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,10,0,'I now present you with a choice - a choice that I was never given.',12,0,100,1,0,0,0,46197,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,11,0,'I offer you the life of Lorna for your unconditional surrender.',12,0,100,1,0,0,0,46198,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,12,0,'Choose your next words wisely, Crowley. Deny me and she will serve me in undeath - forever.',12,0,100,1,0,0,0,46199,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,13,0,'Bring her, Godfrey!',14,0,100,22,0,0,0,46200,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,14,0,'Release her, Godfrey.',12,0,100,1,0,0,0,46206,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,15,0,'Now leave here, Crowley, and never return.',12,0,100,25,0,0,0,46208,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,16,0,'Lordaeron belongs to the Forsaken.',12,0,100,1,0,0,0,46209,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,17,0,'SOLDIERS OF THE HORDE! WE ARE VICTORIOUS! LORDAERON IS W...',14,0,100,22,0,0,0,46211,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,18,0,'%s dies.',16,0,100,0,0,0,0,46212,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,19,0,'I saw... only darkness.',12,0,100,1,0,0,0,46224,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,20,0,'And as I drifted towards nothingness, a brilliant light appeared, then another, and another... My dear val''kyr.',12,0,100,1,0,0,0,46225,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,21,0,'I know now - beyond a shadow of a doubt - that the val''kyr are our future.',12,0,100,1,0,0,0,46226,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46026,22,0,'We will never stop fighting for Lordaeron. Never...',12,0,100,1,0,0,0,46227,0,'Lady Sylvanas Windrunner, Cities in Dust'),
(46028,0,0,'Hello, old friend!',12,0,100,0,0,0,0,46202,0,'Lord Godfrey, Cities in Dust'),
(46028,1,0,'Of course, mistress.',12,0,100,0,0,0,0,46207,0,'Lord Godfrey, Cities in Dust'),
(46028,2,0,'Something that should have been done a long time ago, you filthy animal. ',12,0,100,1,0,0,0,46214,0,'Lord Godfrey, Cities in Dust'),
(46028,3,0,'Gilneas belongs to me, and so soon will the rest of Lordaeron!',12,0,100,1,0,0,0,46215,0,'Lord Godfrey, Cities in Dust'),
(46028,4,0,'NOW JOIN YOUR MISTRESS IN DEATH!',14,0,100,15,0,0,0,46216,0,'Lord Godfrey, Cities in Dust'),
(46028,5,0,'FALL BACK, BROTHERS! TO SHADOWFANG!',14,0,100,15,0,0,0,46217,0,'Lord Godfrey, Cities in Dust'),
(46028,6,0,'This land will quiver and shake in the wake of our destruction!',14,0,100,15,0,0,0,46218,0,'Lord Godfrey, Cities in Dust'),
(46031,0,0,'WHAT HAVE YOU DONE, GODFREY!',14,0,100,15,0,0,0,46213,0,'High Warlord Cromush, Cities in Dust'),
(46031,1,0,'Fix her... FIX HER!',14,0,100,15,0,0,0,46219,0,'High Warlord Cromush, Cities in Dust'),
(46032,0,0,'It is our sacred duty. The pact was sealed, the bargain made...',12,0,100,457,0,0,0,46222,0,'Arthura, Cities in Dust'),
(46033,0,0,'It will destroy us, sister...',12,0,100,457,0,0,0,46221,0,'Daschla, Cities in Dust'),
(46034,0,0,'We are bound to her, sisters...',12,0,100,457,0,0,0,46220,0,'Agatha, Cities in Dust'),
(46034,1,0,'Then let it be done.',12,0,100,457,0,0,0,46223,0,'Agatha, Cities in Dust'),
(46035,0,0,'We will die trying!',14,0,100,5,0,0,0,46193,0,'Packleader Ivar Bloodfang, Cities in Dust'),
(46035,1,0,'GODFREY! You deceitful maggot!',14,0,100,15,0,0,0,46203,0,'Packleader Ivar Bloodfang, Cities in Dust'),
(46035,2,0,'You can''t be serious, Crowley. You miserable bastard!',14,0,100,5,0,0,0,46205,0,'Packleader Ivar Bloodfang, Cities in Dust'),
(46036,0,0,'It''s not over, Sylvanas. Not yet.',12,0,100,396,0,0,0,46189,0,'Lord Darius Crowley, Cities in Dust'),
(46036,1,0,'LORNA? What... Where is she!? What have you done to her!?',14,0,100,5,0,0,0,46195,0,'Lord Darius Crowley, Cities in Dust'),
(46036,2,0,'Lorna... I... Release her. I will sound the retreat.',12,0,100,20,0,0,0,46204,0,'Lord Darius Crowley, Cities in Dust'),
(46036,3,0,'Forgive me, daughter...',12,0,100,1,0,0,0,46210,0,'Lord Darius Crowley, Cities in Dust');

-- ---------------------------------------------------------------------------
-- 6. Spawns
-- ---------------------------------------------------------------------------
-- Phase 194: the camp before the resurrection (places of the original actors, target positions of the spells 85150 to 85157; bodies likewise)
-- Phases 195 to 197: the camp after it. Phase 170: troops and enemies. Orientations, wander distances and respawn times are estimates.
DELETE FROM `creature` WHERE `guid` BETWEEN 402200 AND 402999;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(402200,45525,0,130,5387,1,194,1,-183,1275.6,46.33,3.1,120,0,0), -- Lady Sylvanas Windrunner, before the resurrection
(402201,45593,0,130,5387,1,194,1,-180.2,1280.6,45.88,3.4,120,0,0), -- High Warlord Cromush
(402202,45583,0,130,5387,1,194,0,-193.3,1282.4,42.85,4.2,120,0,0), -- Agatha
(402203,45584,0,130,5387,1,194,0,-194.4,1269.2,45.15,2.2,120,0,0), -- Daschla
(402204,45585,0,130,5387,1,194,0,-203.3,1275.5,43.25,0.0,120,0,0), -- Arthura
(402205,45576,0,130,5387,1,194,0,-198.6,1275.2,40.05,0.0,120,0,0), -- body of Lord Godfrey
(402206,45577,0,130,5387,1,194,0,-198.3,1272,40.86,0.0,120,0,0), -- body of Baron Ashbury
(402207,45578,0,130,5387,1,194,0,-197.4,1279.2,39.61,0.0,120,0,0), -- body of Lord Walden
(402208,45598,0,130,5387,1,194,1,-228,1340,37.29,2.6,120,0,0), -- Admiral Hatchet
(402209,45599,0,130,5387,1,194,0,-222,1343,36.65,2.6,120,0,0), -- Warlord Torok
(402210,45617,0,130,5387,1,195,1,-155,1270.5,51.33,3.05,120,0,0), -- Lady Sylvanas Windrunner, after the resurrection
(402211,45631,0,130,5387,1,195,1,-177,1281,46.44,3.0,120,0,0), -- High Warlord Cromush
(402212,45622,0,130,5387,1,196,0,-167,1269,49.34,0.0,120,0,0), -- Lord Godfrey
(402213,45623,0,130,5387,1,196,0,-169,1272.5,48.68,6.1,120,0,0), -- Baron Ashbury
(402214,45624,0,130,5387,1,196,0,-167.5,1276,48.24,5.8,120,0,0), -- Lord Walden
(402215,45626,0,130,5387,1,197,0,-146,1271,54.61,3.1,120,0,0), -- Daschla
(402216,45625,0,130,5387,1,197,0,-154,1278,53.01,3.4,120,0,0), -- Agatha
(402217,45627,0,130,5387,1,197,0,-154,1262.5,54.30,2.8,120,0,0), -- Arthura
(402218,45633,0,130,5387,1,170,1,-225,1333,37.73,2.6,120,0,0), -- Admiral Hatchet
(402219,45634,0,130,5387,1,170,0,-244,1348,38.54,2.6,120,0,0), -- Warlord Torok
(402220,45630,0,130,5387,1,170,1,-211,1356,35.25,2.6,120,0,0), -- Orc Sea Dog
(402221,45630,0,130,5387,1,170,1,-228,1340,37.29,2.6,120,0,0), -- Orc Sea Dog
(402222,45630,0,130,5387,1,170,1,-233,1344,37.82,2.6,120,0,0), -- Orc Sea Dog
(402223,45630,0,130,5387,1,170,1,-221,1352,35.99,2.6,120,0,0), -- Orc Sea Dog
(402224,45636,0,130,5387,1,170,0,-278,1331,38.89,2.9,300,0,0), -- Forsaken Catapult
(402225,45636,0,130,5387,1,170,0,-312,1340,35.53,2.9,300,0,0), -- Forsaken Catapult
(402226,45636,0,130,5387,1,170,0,-323,1306,38.44,2.9,300,0,0), -- Forsaken Catapult
(402227,45636,0,130,5387,1,170,0,-272,1256,46.26,2.9,300,0,0), -- Forsaken Catapult
(402228,45638,0,130,5387,1,170,0,-300,1340,37.10,2.9,120,0,0), -- Forsaken Trooper
(402229,45638,0,130,5387,1,170,0,-298,1314,38.83,2.9,120,0,0), -- Forsaken Trooper
(402230,45638,0,130,5387,1,170,0,-298,1276,43.96,2.9,120,0,0), -- Forsaken Trooper
(402231,45638,0,130,5387,1,170,0,-303,1328,37.06,2.9,120,0,0), -- Forsaken Trooper
(402232,45639,0,130,5387,1,170,0,-300,1346,36.72,2.9,120,0,0), -- Forsaken Trooper
(402233,45639,0,130,5387,1,170,0,-306,1323,37.94,2.9,120,0,0), -- Forsaken Trooper
(402234,45639,0,130,5387,1,170,0,-289,1285,43.13,2.9,120,0,0), -- Forsaken Trooper
(402235,45639,0,130,5387,1,170,0,-301,1284,43.32,2.9,120,0,0), -- Forsaken Trooper
(402236,45860,0,130,5456,1,170,1,-564,1382,31.52,3.26,120,5,1), -- Bloodfang Berserker
(402237,45860,0,130,5456,1,170,1,-429,1373,35.78,1.72,120,5,1), -- Bloodfang Berserker
(402238,45860,0,130,5456,1,170,1,-340,1356,35.33,4.65,120,5,1), -- Bloodfang Berserker
(402239,45860,0,130,5456,1,170,1,-564,1314,40.89,5.01,120,5,1), -- Bloodfang Berserker
(402240,45860,0,130,5387,1,170,1,-328,1306,39.10,4.06,120,5,1), -- Bloodfang Berserker
(402241,45860,0,130,5456,1,170,1,-519,1306,38.18,0.14,120,5,1), -- Bloodfang Berserker
(402242,45860,0,130,5456,1,170,1,-356,1272,45.55,1.51,120,5,1), -- Bloodfang Berserker
(402243,45861,0,130,5456,1,170,1,-508,1382,32.55,2.13,120,5,1), -- Worgen Commando
(402244,45861,0,130,5456,1,170,1,-552,1382,30.34,6.13,120,5,1), -- Worgen Commando
(402245,45861,0,130,5456,1,170,1,-340,1348,36.23,4.13,120,5,1), -- Worgen Commando
(402246,45861,0,130,5456,1,170,1,-508,1348,35.81,3.32,120,5,1), -- Worgen Commando
(402247,45861,0,130,5456,1,170,1,-547,1331,35.54,4.21,120,5,1), -- Worgen Commando
(402248,45861,0,130,5456,1,170,1,-379,1323,37.28,0.66,120,5,1), -- Worgen Commando
(402249,45861,0,130,5456,1,170,1,-340,1314,39.58,4.29,120,5,1), -- Worgen Commando
(402250,45861,0,130,5456,1,170,1,-435,1272,43.63,4.1,120,5,1), -- Worgen Commando
(402251,45861,0,130,5456,1,170,1,-351,1264,46.75,1.32,120,5,1), -- Worgen Commando
(402252,45883,0,130,204,1,170,1,-368,1634,18.71,2.25,60,4,1), -- 7th Legion Scout
(402253,45883,0,130,204,1,170,1,-396,1634,18.71,2.6,60,4,1), -- 7th Legion Scout
(402254,45883,0,130,204,1,170,1,-351,1625,18.71,6.0,60,4,1), -- 7th Legion Scout
(402255,45883,0,130,204,1,170,1,-334,1617,18.59,2.33,60,4,1), -- 7th Legion Scout
(402256,45883,0,130,204,1,170,1,-424,1600,18.67,0.17,60,4,1), -- 7th Legion Scout
(402257,45883,0,130,204,1,170,1,-362,1583,19.35,5.11,60,4,1), -- 7th Legion Scout
(402258,45883,0,130,204,1,170,1,-368,1583,18.75,5.43,60,4,1), -- 7th Legion Scout
(402259,45883,0,130,204,1,170,1,-396,1583,18.71,2.14,60,4,1), -- 7th Legion Scout
(402260,45883,0,130,204,1,170,1,-373,1575,18.73,4.56,60,4,1), -- 7th Legion Scout
(402261,45883,0,130,204,1,170,1,-418,1566,18.71,6.15,60,4,1), -- 7th Legion Scout
(402262,45883,0,130,5477,1,170,1,-351,1558,19.05,2.47,60,4,1), -- 7th Legion Scout
(402263,45883,0,130,204,1,170,1,-435,1550,19.00,4.17,60,4,1), -- 7th Legion Scout
(402264,45883,0,130,204,1,170,1,-435,1524,19.95,3.44,60,4,1), -- 7th Legion Scout
(402265,45883,0,130,5476,1,170,1,-396,1516,18.71,3.44,60,4,1), -- 7th Legion Scout
(402266,45883,0,130,204,1,170,1,-356,1499,19.45,3.38,60,4,1), -- 7th Legion Scout
(402267,45910,0,130,5478,1,170,1,-384,1617,18.75,5.3,60,0,0), -- Cowering Trooper
(402268,45910,0,130,204,1,170,1,-356,1608,18.71,5.78,60,0,0), -- Cowering Trooper
(402269,45910,0,130,204,1,170,1,-407,1608,19.95,5.85,60,0,0), -- Cowering Trooper
(402270,45910,0,130,204,1,170,1,-424,1600,18.67,0.81,60,0,0), -- Cowering Trooper
(402271,45910,0,130,204,1,170,1,-317,1583,19.69,5.37,60,0,0), -- Cowering Trooper
(402272,45910,0,130,204,1,170,1,-345,1575,20.05,0.73,60,0,0), -- Cowering Trooper
(402273,45910,0,130,204,1,170,1,-407,1575,18.71,0.97,60,0,0), -- Cowering Trooper
(402274,45910,0,130,204,1,170,1,-435,1566,20.15,0.94,60,0,0), -- Cowering Trooper
(402275,45910,0,130,204,1,170,1,-356,1533,19.05,0.54,60,0,0), -- Cowering Trooper
(402276,45910,0,130,204,1,170,1,-412,1508,20.14,2.76,60,0,0), -- Cowering Trooper
(402277,45910,0,130,204,1,170,1,-390,1499,20.75,0.65,60,0,0), -- Cowering Trooper
(402278,45910,0,130,204,1,170,1,-334,1491,19.65,2.74,60,0,0), -- Cowering Trooper
(402279,45910,0,130,204,1,170,1,-340,1491,18.65,5.59,60,0,0), -- Cowering Trooper
(402280,45910,0,130,204,1,170,1,-384,1482,19.08,2.58,60,0,0), -- Cowering Trooper
(402281,45910,0,130,204,1,170,1,-390,1449,19.05,0.5,60,0,0), -- Cowering Trooper
(402282,45910,0,130,204,1,170,1,-396,1449,19.05,4.76,60,0,0), -- Cowering Trooper
(402283,45937,0,130,5477,1,170,0,-340,1560,24.25,0,60,0,0), -- Pyrewood Torch Target 001, inn
(402284,45938,0,130,5476,1,170,0,-390,1510,18.75,0,60,0,0), -- Pyrewood Torch Target 002, chapel
(402285,45939,0,130,5478,1,170,0,-382,1609,18.75,0,60,0,0), -- Pyrewood Torch Target 003, town hall
(402286,45855,0,130,5481,1,170,1,-597,1760,30.16,3.28,90,4,1), -- Dwarven Infantry
(402287,45855,0,130,5481,1,170,1,-620,1751,31.18,1.16,90,4,1), -- Dwarven Infantry
(402288,45855,0,130,5481,1,170,1,-597,1743,27.57,2.13,90,4,1), -- Dwarven Infantry
(402289,45855,0,130,5481,1,170,1,-569,1726,19.31,1.61,90,4,1), -- Dwarven Infantry
(402290,45855,0,130,5481,1,170,1,-547,1718,19.33,3.53,90,4,1), -- Dwarven Infantry
(402291,45855,0,130,5481,1,170,1,-552,1676,14.30,5.79,90,4,1), -- Dwarven Infantry
(402292,45855,0,130,5456,1,170,1,-468,1667,15.08,1.17,90,4,1), -- Dwarven Infantry
(402293,45855,0,130,5456,1,170,1,-485,1667,14.22,2.75,90,4,1), -- Dwarven Infantry
(402294,45855,0,130,5456,1,170,1,-513,1667,14.22,1.69,90,4,1), -- Dwarven Infantry
(402295,45855,0,130,5481,1,170,1,-580,1667,14.39,3.96,90,4,1), -- Dwarven Infantry
(402296,45855,0,130,5481,1,170,1,-620,1667,30.28,5.57,90,4,1), -- Dwarven Infantry
(402297,45855,0,130,5456,1,170,1,-468,1659,13.90,1.36,90,4,1), -- Dwarven Infantry
(402298,45855,0,130,5456,1,170,1,-480,1659,14.06,0.87,90,4,1), -- Dwarven Infantry
(402299,45855,0,130,5456,1,170,1,-513,1659,15.74,2.15,90,4,1), -- Dwarven Infantry
(402300,45855,0,130,5481,1,170,1,-558,1659,13.65,3.43,90,4,1), -- Dwarven Infantry
(402301,45855,0,130,5481,1,170,1,-580,1659,13.96,2.82,90,4,1), -- Dwarven Infantry
(402302,45855,0,130,5481,1,170,1,-592,1659,18.65,3.85,90,4,1), -- Dwarven Infantry
(402303,45855,0,130,5481,1,170,1,-670,1642,31.17,1.44,90,4,1), -- Dwarven Infantry
(402304,45855,0,130,5481,1,170,1,-631,1634,31.29,3.29,90,4,1), -- Dwarven Infantry
(402305,45855,0,130,5481,1,170,1,-614,1617,29.95,0.9,90,4,1), -- Dwarven Infantry
(402306,45855,0,130,5481,1,170,1,-620,1617,30.75,3.68,90,4,1), -- Dwarven Infantry
(402307,45855,0,130,5481,1,170,1,-676,1608,28.85,1.9,90,4,1), -- Dwarven Infantry
(402308,45855,0,130,5456,1,170,1,-580,1583,19.80,5.08,90,4,1), -- Dwarven Infantry
(402309,45855,0,130,5456,1,170,1,-586,1575,20.16,3.15,90,4,1), -- Dwarven Infantry
(402310,45855,0,130,5456,1,170,1,-592,1575,20.67,0.33,90,4,1), -- Dwarven Infantry
(402311,45855,0,130,5456,1,170,1,-648,1575,26.47,3.89,90,4,1), -- Dwarven Infantry
(402312,45855,0,130,5456,1,170,1,-625,1566,23.32,2.02,90,4,1), -- Dwarven Infantry
(402313,45995,0,130,5481,1,170,1,-542,1674,14.36,3.1,60,0,0), -- General Marstone
(402314,45996,0,130,5480,1,170,1,-760,1466,29.41,2.91,120,4,1), -- Worgen Warbringer
(402315,45996,0,130,5480,1,170,1,-788,1440,34.31,0.57,120,4,1), -- Worgen Warbringer
(402316,45996,0,130,5480,1,170,1,-676,1424,28.75,4.19,120,4,1), -- Worgen Warbringer
(402317,45996,0,130,5480,1,170,1,-670,1415,29.30,1.7,120,4,1), -- Worgen Warbringer
(402318,45996,0,130,5480,1,170,1,-726,1415,30.33,0.32,120,4,1), -- Worgen Warbringer
(402319,45996,0,130,5480,1,170,1,-754,1415,35.00,2.85,120,4,1), -- Worgen Warbringer
(402320,45996,0,130,5480,1,170,1,-760,1415,35.26,1.05,120,4,1), -- Worgen Warbringer
(402321,45996,0,130,5480,1,170,1,-692,1407,29.13,2.96,120,4,1), -- Worgen Warbringer
(402322,45996,0,130,5480,1,170,1,-771,1407,33.85,1.13,120,4,1), -- Worgen Warbringer
(402323,45996,0,130,5456,1,170,1,-653,1398,28.79,1.38,120,4,1), -- Worgen Warbringer
(402324,45996,0,130,5480,1,170,1,-788,1398,33.94,0.85,120,4,1), -- Worgen Warbringer
(402325,45996,0,130,5480,1,170,1,-732,1390,32.80,1.13,120,4,1), -- Worgen Warbringer
(402326,45996,0,130,5480,1,170,1,-704,1373,32.41,5.41,120,4,1), -- Worgen Warbringer
(402327,45996,0,130,5480,1,170,1,-827,1373,34.42,1.0,120,4,1), -- Worgen Warbringer
(402328,45996,0,130,5480,1,170,1,-771,1365,35.59,2.28,120,4,1), -- Worgen Warbringer
(402329,45996,0,130,5480,1,170,1,-676,1356,32.19,3.62,120,4,1), -- Worgen Warbringer
(402330,45996,0,130,5480,1,170,1,-816,1356,34.08,1.07,120,4,1), -- Worgen Warbringer
(402331,45996,0,130,5456,1,170,1,-664,1348,31.81,1.08,120,4,1), -- Worgen Warbringer
(402332,45996,0,130,5480,1,170,1,-726,1348,34.16,1.72,120,4,1), -- Worgen Warbringer
(402333,45996,0,130,5480,1,170,1,-732,1348,33.61,5.54,120,4,1), -- Worgen Warbringer
(402334,45996,0,130,5480,1,170,1,-799,1340,33.96,5.5,120,4,1), -- Worgen Warbringer
(402335,45996,0,130,5480,1,170,1,-771,1323,34.03,4.06,120,4,1), -- Worgen Warbringer
(402336,45996,0,130,5480,1,170,1,-748,1306,33.94,0.43,120,4,1), -- Worgen Warbringer
(402337,45996,0,130,5480,1,170,1,-810,1306,33.43,1.31,120,4,1), -- Worgen Warbringer
(402338,45997,0,130,5480,1,172,1,-804,1335,33.73,0.3,60,0,0), -- Commander Lorna Crowley
(402339,1888,0,130,233,1,198,1,-194,995,65.75,4.55,60,4,1), -- Ambermill Watcher
(402340,1888,0,130,233,1,198,1,-172,978,64.99,1.78,60,4,1), -- Ambermill Watcher
(402341,1888,0,130,233,1,198,1,-155,953,65.03,0.72,60,4,1), -- Ambermill Watcher
(402342,1888,0,130,233,1,198,1,-160,945,64.96,2.01,60,4,1), -- Ambermill Watcher
(402343,1888,0,130,233,1,198,1,-183,920,66.75,5.74,60,4,1), -- Ambermill Watcher
(402344,1888,0,130,233,1,198,1,-99,894,64.64,1.15,60,4,1), -- Ambermill Watcher
(402345,1888,0,130,233,1,198,1,-160,886,62.72,5.15,60,4,1), -- Ambermill Watcher
(402346,1888,0,130,233,1,198,1,-60,878,67.24,0.27,60,4,1), -- Ambermill Watcher
(402347,1888,0,130,233,1,198,1,-54,869,65.83,4.02,60,4,1), -- Ambermill Watcher
(402348,1888,0,130,233,1,198,1,-116,869,62.30,4.74,60,4,1), -- Ambermill Watcher
(402349,1888,0,130,233,1,198,1,-88,861,63.59,0.17,60,4,1), -- Ambermill Watcher
(402350,1888,0,130,233,1,198,1,-71,852,64.24,2.8,60,4,1), -- Ambermill Watcher
(402351,1888,0,130,233,1,198,1,-166,844,60.30,5.77,60,4,1), -- Ambermill Watcher
(402352,1888,0,130,233,1,198,1,-172,844,60.82,5.81,60,4,1), -- Ambermill Watcher
(402353,1888,0,130,233,1,198,1,-48,836,65.44,3.66,60,4,1), -- Ambermill Watcher
(402354,1888,0,130,233,1,198,1,-116,827,63.88,1.28,60,4,1), -- Ambermill Watcher
(402355,1888,0,130,233,1,198,1,-127,819,65.10,2.4,60,4,1), -- Ambermill Watcher
(402356,1888,0,130,233,1,198,1,-82,810,66.25,1.72,60,4,1), -- Ambermill Watcher
(402357,1888,0,130,233,1,198,1,-228,810,73.97,3.97,60,4,1), -- Ambermill Watcher
(402358,1888,0,130,233,1,198,1,-110,785,66.07,1.33,60,4,1), -- Ambermill Watcher
(402359,1889,0,130,233,1,198,1,-104,1020,65.83,4.67,60,4,1), -- Ambermill Witchalok
(402360,1889,0,130,233,1,198,1,-116,1020,66.31,4.21,60,4,1), -- Ambermill Witchalok
(402361,1889,0,130,233,1,198,1,-71,995,67.57,2.79,60,4,1), -- Ambermill Witchalok
(402362,1889,0,130,233,1,198,1,-88,978,68.49,2.34,60,4,1), -- Ambermill Witchalok
(402363,1889,0,130,233,1,198,1,-71,962,67.53,5.25,60,4,1), -- Ambermill Witchalok
(402364,1889,0,130,233,1,198,1,-99,936,68.05,1.31,60,4,1), -- Ambermill Witchalok
(402365,1889,0,130,233,1,198,1,-82,928,68.63,3.42,60,4,1), -- Ambermill Witchalok
(402366,1913,0,130,233,1,198,1,-82,886,66.45,0.35,60,4,1), -- Ambermill Warder
(402367,1913,0,130,233,1,198,1,-88,878,65.19,0.27,60,4,1), -- Ambermill Warder
(402368,1913,0,130,233,1,198,1,-144,861,62.83,3.0,60,4,1), -- Ambermill Warder
(402369,1913,0,130,233,1,198,1,-132,844,62.46,1.45,60,4,1), -- Ambermill Warder
(402370,1913,0,130,233,1,198,1,-26,819,65.50,1.71,60,4,1), -- Ambermill Warder
(402371,1913,0,130,233,1,198,1,-32,819,65.45,1.77,60,4,1), -- Ambermill Warder
(402372,1913,0,130,233,1,198,1,-127,810,66.05,0.82,60,4,1), -- Ambermill Warder
(402373,1913,0,130,233,1,198,1,-160,794,64.85,2.81,60,4,1), -- Ambermill Warder
(402374,1914,0,130,233,1,198,1,-166,1020,65.56,1.85,60,4,1), -- Ambermill Magister
(402375,1914,0,130,233,1,198,1,-177,1020,65.34,5.67,60,4,1), -- Ambermill Magister
(402376,1914,0,130,233,1,198,1,-188,962,65.74,5.29,60,4,1), -- Ambermill Magister
(402377,1914,0,130,233,1,198,1,-160,953,64.99,2.96,60,4,1), -- Ambermill Magister
(402378,1914,0,130,233,1,198,1,-155,920,65.56,0.89,60,4,1), -- Ambermill Magister
(402379,1914,0,130,233,1,198,1,-188,886,65.08,5.97,60,4,1), -- Ambermill Magister
(402380,1914,0,130,233,1,198,1,-200,878,65.97,2.1,60,4,1), -- Ambermill Magister
(402381,1914,0,130,233,1,198,1,-65,852,64.90,0.07,60,4,1), -- Ambermill Magister
(402382,1914,0,130,233,1,198,1,-188,819,61.63,4.51,60,4,1), -- Ambermill Magister
(402383,2120,0,130,233,1,198,1,-137.3,1073,66.09,4.7,30,0,0), -- Archmage Ataeric
(402384,45764,0,130,233,1,198,0,-137.3,1073,74.09,0,60,0,0), -- Archmage Target, end of the beam
(402385,46124,0,130,5456,1,200,1,-704,1550,28.05,4.9,120,0,0), -- Lady Sylvanas Windrunner
(402386,46125,0,130,5456,1,200,1,-698,1545,28.01,4.4,120,0,0), -- High Warlord Cromush
(402387,45731,0,130,228,1,169,0,456,1466,125.08,1.5,120,0,0), -- Portal to Dalaran Crater
(402388,45732,0,267,279,1,169,0,295,382,-65.87,0,120,0,0); -- Portal to the Sepulcher
-- The three nobles lie dead on the ground
UPDATE `creature` SET `unit_flags`=768,`unit_flags2`=2049 WHERE `guid` IN (402205,402206,402207);
-- The scouts must not kill the troopers who hide in the houses
UPDATE `creature` SET `unit_flags`=512 WHERE `id`=45910 AND `guid` BETWEEN 402200 AND 402999;
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 402200 AND 402999;
INSERT INTO `creature_addon` (`guid`,`StandState`,`SheathState`) VALUES
(402205,7,1),
(402206,7,1),
(402207,7,1);

-- Phase 199: burning roofs of Pyrewood Village (roof heights of the map, choice of the houses is an estimate)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 242700 AND 242899;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(242700,205577,0,130,204,1,199,-340,1560,34.8,0,0,0,0,1,120,255,1),
(242701,205578,0,130,204,1,199,-334,1558,43.3,0,0,0,0,1,120,255,1),
(242702,205577,0,130,204,1,199,-390,1510,45.7,0,0,0,0,1,120,255,1),
(242703,205578,0,130,204,1,199,-390,1499,49.3,0,0,0,0,1,120,255,1),
(242704,205577,0,130,204,1,199,-384,1617,53.0,0,0,0,0,1,120,255,1),
(242705,205578,0,130,204,1,199,-382,1609,59.7,0,0,0,0,1,120,255,1),
(242706,205577,0,130,204,1,199,-407,1608,38.4,0,0,0,0,1,120,255,1),
(242707,205578,0,130,204,1,199,-435,1566,38.6,0,0,0,0,1,120,255,1),
(242708,205577,0,130,204,1,199,-356,1533,44.0,0,0,0,0,1,120,255,1),
(242709,205578,0,130,204,1,199,-362,1583,35.3,0,0,0,0,1,120,255,1),
(242710,205577,0,130,204,1,199,-323,1457,41.3,0,0,0,0,1,120,255,1),
(242711,205576,0,130,204,1,199,-340,1560,36,0,0,0,0,1,120,255,1),
(242712,205576,0,130,204,1,199,-390,1510,47,0,0,0,0,1,120,255,1),
(242713,205576,0,130,204,1,199,-382,1609,61,0,0,0,0,1,120,255,1);
