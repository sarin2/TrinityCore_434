-- Elites and quest targets that could never be attacked

-- Elites and quest targets that players could never attack: the flags that make them immune were never removed
-- Taken off after the introduction, as for the other summoned opponents
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=34980 AND `id` IN (4,5)) OR (`entryorguid`=18707 AND `id` IN (3,4)) OR (`entryorguid`=24790 AND `id` IN (4,5)) OR (`entryorguid`=24796 AND `id` IN (1,2)) OR (`entryorguid`=31242 AND `id`=18) OR (`entryorguid`=47679 AND `id` IN (3,4)) OR (`entryorguid`=42334 AND `id` IN (4,5)) OR (`entryorguid`=8400 AND `id` IN (1,2,3)) OR (`entryorguid`=8391 AND `id`=2));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid`=148498;
DELETE FROM `smart_scripts` WHERE `source_type`=9 AND `entryorguid`=839100;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34980,0,4,5,1,0,100,1,4000,4000,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Drottinn Hrothgar - Out of Combat - Remove Flags Immune To Players & Immune To NPC''s (No Repeat)'),
(34980,0,5,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Drottinn Hrothgar - Out of Combat - Attack Start (No Repeat)'),
(18707,0,3,4,1,0,100,1,3000,3000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Torgos - Out of Combat - Remove Flag Immune To Players (No Repeat)'),
(18707,0,4,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Torgos - Out of Combat - Attack Start (No Repeat)'),
(24790,0,4,5,1,0,100,1,2000,2000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Black Conrad''s Ghost - Out of Combat - Remove Flag Immune To Players (No Repeat)'),
(24790,0,5,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Black Conrad''s Ghost - Out of Combat - Attack Start (No Repeat)'),
(24796,0,1,2,1,0,100,1,2000,2000,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Spectral Sailor - Out of Combat - Remove Flag Immune To Players (No Repeat)'),
(24796,0,2,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,40,0,0,0,0,0,0,'Spectral Sailor - Out of Combat - Attack Start (No Repeat)'),
(47679,0,3,4,8,0,100,0,89297,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Winna Hazzard - On Spellhit ''Show Eartag'' - Remove Flag Immune To Players'),
(47679,0,4,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Winna Hazzard - On Spellhit ''Show Eartag'' - Attack Start'),
(42334,0,4,5,8,0,100,0,78985,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Marl Wormthorn - On Spellhit ''Break Marl''s Trance'' - Remove Flags Immune To Players & Immune To NPC''s'),
(42334,0,5,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Marl Wormthorn - On Spellhit ''Break Marl''s Trance'' - Attack Start'),
(148498,1,0,1,62,0,100,0,1282,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Altar of Suntara - On Gossip Option 0 Selected - Close Gossip'),
(148498,1,1,0,61,0,100,0,0,0,0,0,12,8391,6,60000,0,0,0,8,0,0,0,-6469.5,-1249,180.6,2.55,'Altar of Suntara - On Gossip Option 0 Selected - Summon Creature ''Lathoric the Black'''),
(8391,0,2,0,1,0,100,1,500,500,0,0,80,839100,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lathoric the Black - Out of Combat - Run Script (No Repeat)'),
(839100,9,0,0,0,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lathoric the Black - On Script - Say Line 0'),
(839100,9,1,0,0,0,100,0,4000,4000,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lathoric the Black - On Script - Say Line 1'),
(839100,9,2,0,0,0,100,0,2000,2000,0,0,45,1,1,0,0,0,0,19,8400,60,0,0,0,0,0,'Lathoric the Black - On Script - Set Data 1 1'),
(839100,9,3,0,0,0,100,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Lathoric the Black - On Script - Set Faction 14'),
(839100,9,4,0,0,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Lathoric the Black - On Script - Attack Start'),
(8400,0,1,2,38,0,100,0,1,1,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidion - On Data Set 1 1 - Remove Flag Immune To Players'),
(8400,0,2,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,21,60,0,0,0,0,0,0,'Obsidion - On Data Set 1 1 - Attack Start'),
(8400,0,3,0,4,0,100,0,0,0,0,0,91,7,0,0,0,0,0,1,0,0,0,0,0,0,0,'Obsidion - On Aggro - Remove Flag Standstate Dead'),
(31242,0,18,16,61,0,100,512,0,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sigrid Iceborn - On Data Set 1 1 - Remove Flags Immune To Players & Immune To NPC''s (No Repeat)');
UPDATE `smart_scripts` SET `link`=18 WHERE `source_type`=0 AND `entryorguid`=31242 AND `id`=15;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=148498;
-- The altar only calls Lathoric for players on the quest, and only once at a time
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup`=1282 AND `SourceEntry`=0) OR (`SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,2) AND `SourceEntry`=148498 AND `SourceId`=1) OR (`SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (78985,89297));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,1282,0,0,0,9,0,28056,0,0,0,0,0,'','Altar of Suntara - Show gossip option if quest ''Rise, Obsidion'' is taken'),
(22,1,148498,1,0,29,1,8391,60,0,1,0,0,'','Altar of Suntara - Summon only if Lathoric the Black is not near'),
(13,1,78985,0,0,31,0,3,42334,0,0,0,0,'','Break Marl''s Trance - Target Marl Wormthorn'),
(13,1,89297,0,0,31,0,3,47679,0,0,0,0,'','Show Eartag - Target Winna Hazzard');
-- Patrol of the Pit of Saron with loot and combat script, and the target of 'Grimaxe's Demise'
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~768 WHERE `entry` IN (36896,42010);
-- Gearmaster Mechazod started the fight against himself
UPDATE `smart_scripts` SET `target_type`=21,`target_param1`=60 WHERE `source_type`=9 AND `entryorguid`=2583400 AND `id`=8 AND `action_type`=49;
-- The proto-drake of Sigrid Iceborn flies its path; on foot it never arrived and she never took part in the fight
UPDATE `creature_template_movement` SET `GravityInitiallyDisabled`=1 WHERE `CreatureId`=30159;
