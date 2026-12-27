-- bl_w8: Naxxramas (military quarter, Sapphiron, Kel'Thuzad), Onyxia's Lair, Eye of Eternity, Obsidian Sanctum, Vault of Archavon

-- Instructor Razuvious: one more line when he is taunted
DELETE FROM `creature_text` WHERE `CreatureID`=16061 AND ((`GroupID`=0 AND `ID`=3) OR (`GroupID`=2 AND `ID`=5));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(16061,2,5,'Show me what you''ve got!',14,0,50,0,0,8854,0,13074,3,'Razuvious SAY_TAUNTED #6');

-- The Four Horsemen: their lines in the fight are said, not yelled
UPDATE `creature_text` SET `Type`=12 WHERE `CreatureID` IN (16063,16064,16065,30549) AND `GroupID` IN (2,3,4);

-- Sartharion: three lines (a fourth one is rare) with the breath, one line with every wall of lava, none with a lava strike
DELETE FROM `creature_text` WHERE `CreatureID`=28860 AND `GroupID` IN (2,7);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(28860,2,0,'Such flammable little insects....',14,0,30,0,0,14099,0,31363,0,'sartharion SAY_SARTHARION_BREATH_1'),
(28860,2,1,'Your charred bones will litter the floor!',14,0,30,0,0,14100,0,31904,0,'sartharion SAY_SARTHARION_BREATH_2'),
(28860,2,2,'How much heat can you take?',14,0,30,0,0,14101,0,31905,0,'sartharion SAY_SARTHARION_BREATH_3'),
(28860,2,3,'Burn, you miserable wretches!',14,0,10,0,0,14098,0,31907,0,'sartharion SAY_SARTHARION_BREATH_4'),
(28860,7,0,'All will be reduced to ash!',14,0,100,0,0,14102,0,31906,0,'sartharion SAY_SARTHARION_TSUNAMI');

-- Tenebron and Vesperon: the first emote at a portal tells about the portal
UPDATE `creature_text` SET `Text`='%s begins to open a Twilight Portal!', `BroadcastTextId`=32554 WHERE `CreatureID` IN (30449,30452) AND `GroupID`=6 AND `ID`=0;

-- Emalon: Overcharge reaches the Tempest Minions only
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=64218;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,64218,0,0,31,0,3,33998,0,0,0,0,'','Emalon - Overcharge - Target Tempest Minion');

-- Koralon: emote of Meteor Fists
DELETE FROM `creature_text` WHERE `CreatureID`=35013 AND `GroupID`=0 AND `ID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35013,0,0,'%s casts Meteor Fists!',41,0,100,0,0,0,0,36412,0,'Koralon EMOTE_METEOR_FISTS');

-- Vault of Archavon: abilities of the Tempest Warders (times estimated)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34015 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=34015;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34015,0,0,0,0,0,100,0,5000,8000,12000,16000,0,11,64363,0,0,0,0,0,2,0,0,0,0,0,0,0,'Tempest Warder - In Combat - Cast ''Shock'''),
(34015,0,1,0,2,0,100,1,0,50,0,0,0,11,64379,0,0,0,0,0,1,0,0,0,0,0,0,0,'Tempest Warder - Between 0-50% Health - Cast ''Overcharge'' (No Repeat)');

-- Obsidian Sanctum: abilities of the four dragonkin groups and their Flame Orb (intervals estimated, the orb lives 25 seconds and hits hard, so it is kept rare)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (30453,30680,30681,30682,30702) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (30453,30680,30681,30682,30702);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(30453,0,0,0,0,0,100,2,5000,8000,20000,30000,0,11,39647,0,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Sanctum Guardian - In Combat - Cast ''Curse of Mending'' (10)'),
(30453,0,1,0,0,0,100,4,5000,8000,20000,30000,0,11,58948,0,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Sanctum Guardian - In Combat - Cast ''Curse of Mending'' (25)'),
(30453,0,2,0,0,0,100,2,8000,12000,20000,22000,0,11,57728,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyx Sanctum Guardian - In Combat - Cast ''Shockwave'' (10)'),
(30453,0,3,0,0,0,100,4,8000,12000,20000,22000,0,11,58947,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyx Sanctum Guardian - In Combat - Cast ''Shockwave'' (25)'),
(30453,0,4,0,0,0,100,0,10000,15000,30000,40000,0,11,53801,32,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Sanctum Guardian - In Combat - Cast ''Frenzy'''),
(30680,0,0,0,4,0,100,0,0,0,0,0,0,11,57742,2,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Brood General - On Aggro - Cast ''Avenging Fury'''),
(30680,0,1,0,0,0,100,0,4000,7000,8000,12000,0,11,13737,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyx Brood General - In Combat - Cast ''Mortal Strike'''),
(30680,0,2,0,0,0,100,2,10000,15000,35000,45000,0,11,57733,0,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Brood General - In Combat - Cast ''Draconic Rage'' (10)'),
(30680,0,3,0,0,0,100,4,10000,15000,35000,45000,0,11,58942,0,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Brood General - In Combat - Cast ''Draconic Rage'' (25)'),
(30681,0,0,0,0,0,100,0,3000,6000,9000,12000,0,11,58940,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyx Blaze Mistress - In Combat - Cast ''Flame Shock'''),
(30681,0,1,0,0,0,100,0,8000,12000,60000,75000,0,11,57753,0,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Blaze Mistress - In Combat - Cast ''Conjure Flame Orb'''),
(30681,0,2,0,8,0,100,0,57753,0,0,0,0,11,57752,2,0,0,0,0,1,0,0,0,0,0,0,0,'Onyx Blaze Mistress - On Spellhit ''Conjure Flame Orb'' - Cast ''Summon Flame Orb'''),
(30681,0,3,0,0,0,100,2,14000,18000,18000,24000,0,11,57757,0,0,0,0,0,5,0,0,0,0,0,0,0,'Onyx Blaze Mistress - In Combat - Cast ''Rain of Fire'' (10)'),
(30681,0,4,0,0,0,100,4,14000,18000,18000,24000,0,11,58936,0,0,0,0,0,5,0,0,0,0,0,0,0,'Onyx Blaze Mistress - In Combat - Cast ''Rain of Fire'' (25)'),
(30702,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Flame Orb - On Just Summoned - Set Reactstate Passive'),
(30702,0,1,0,54,0,100,0,0,0,0,0,0,11,55928,2,0,0,0,0,1,0,0,0,0,0,0,0,'Flame Orb - On Just Summoned - Cast ''Flame Sphere Visual'''),
(30702,0,2,0,54,0,100,2,0,0,0,0,0,11,57750,2,0,0,0,0,1,0,0,0,0,0,0,0,'Flame Orb - On Just Summoned - Cast ''Flame Orb Periodic'' (10)'),
(30702,0,3,0,54,0,100,4,0,0,0,0,0,11,58937,2,0,0,0,0,1,0,0,0,0,0,0,0,'Flame Orb - On Just Summoned - Cast ''Flame Orb Periodic'' (25)'),
(30682,0,0,0,0,0,100,0,4000,6000,6000,9000,0,11,57759,0,0,0,0,0,2,0,0,0,0,0,0,0,'Onyx Flight Captain - In Combat - Cast ''Hammer Drop'''),
(30682,0,1,0,13,0,100,0,8000,12000,0,0,0,11,58953,0,0,0,0,0,7,0,0,0,0,0,0,0,'Onyx Flight Captain - On Victim Casting - Cast ''Pummel''');
-- the general has his Devotion Aura with 25 players too
UPDATE `creature_template_addon` SET `auras`='58944' WHERE `entry`=30999;
-- the Flame Orb floats
DELETE FROM `creature_template_movement` WHERE `CreatureId`=30702;
INSERT INTO `creature_template_movement` (`CreatureId`,`HoverInitiallyEnabled`,`GravityInitiallyDisabled`,`Random`,`InteractionPauseTimer`) VALUES
(30702,NULL,1,0,NULL);
-- the party buffs of the general would also reach the drakes and Sartharion, who have the same faction
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (57742,57733,58942);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,57742,0,0,31,0,3,30680,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,3,57742,0,1,31,0,3,30681,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,3,57742,0,2,31,0,3,30682,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,57733,0,0,31,0,3,30680,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,57733,0,1,31,0,3,30681,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,57733,0,2,31,0,3,30682,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,58942,0,0,31,0,3,30680,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,58942,0,1,31,0,3,30681,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group'),
(13,1,58942,0,2,31,0,3,30682,0,0,0,0,'','Onyx Brood General: his buffs reach the companions of his group');
