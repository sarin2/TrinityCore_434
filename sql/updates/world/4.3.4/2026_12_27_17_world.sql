-- Icecrown Citadel, Plagueworks and Crimson Hall

-- Professor Putricide: emotes for Vile Gas during Rotface, Volatile Experiment and the end of the mutation
DELETE FROM `creature_text` WHERE `CreatureID`=36678 AND `GroupID` IN (14,15,16);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36678,14,0,`Text`,41,0,100,0,0,0,0,`ID`,3,'Professor Putricide - EMOTE_PUTRICIDE_VILE_GAS' FROM `broadcast_text` WHERE `ID`=38977;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36678,15,0,`Text`,41,0,100,0,0,0,0,`ID`,0,'Professor Putricide - EMOTE_VOLATILE_EXPERIMENT' FROM `broadcast_text` WHERE `ID`=38663;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36678,16,0,`Text`,42,0,100,0,0,0,0,`ID`,0,'Professor Putricide - EMOTE_MUTATION_REMOVED' FROM `broadcast_text` WHERE `ID`=38249;

-- Big Ooze: emotes while it grows
DELETE FROM `creature_text` WHERE `CreatureID`=36899 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36899,0,0,'%s grows more unstable!',16,0,100,0,0,0,0,36950,0,'Big Ooze - EMOTE_BIG_OOZE_UNSTABLE'),
(36899,1,0,'%s is growing volatile!',16,0,100,0,0,0,0,36952,0,'Big Ooze - EMOTE_BIG_OOZE_VOLATILE'),
(36899,2,0,'%s can barely maintain its form!',16,0,100,0,0,0,0,36956,0,'Big Ooze - EMOTE_BIG_OOZE_CRITICAL');

-- Blood-Queen Lana'thel: "Know my hunger!" opens the bites, the lines of the pact and of the air phase belong together
DELETE FROM `creature_text` WHERE `CreatureID`=37955 AND `GroupID` IN (1,6,7);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37955,1,0,'Know my hunger!',14,0,100,0,0,16784,0,38058,0,'Blood-Queen Lana''thel - SAY_VAMPIRIC_BITE'),
(37955,6,0,'Just a taste...',14,0,100,0,0,16783,0,38053,0,'Blood-Queen Lana''thel - SAY_PACT_OF_THE_DARKFALLEN'),
(37955,7,0,'Here it comes...',14,0,100,0,0,16788,0,38063,0,'Blood-Queen Lana''thel - SAY_AIR_PHASE'),
(37955,7,1,'Can you handle this?',14,0,100,0,0,16787,0,38062,0,'Blood-Queen Lana''thel - SAY_AIR_PHASE');

-- Crimson Hall and Plagueworks trash without any ability: the spells of the original, the intervals are estimates
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37038,37571,37595,37663,37664,37666,36934);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (37038,37571,37595,37663,37664,37666,36934);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
-- Vengeful Fleshreaper: the leap triggers Devour Humanoid while it still moves, which ends the channel, so it is cast again after the landing
(37038,0,0,0,0,0,100,0,3000,8000,10000,15000,0,11,71164,0,0,0,0,0,6,30,1,0,0,0,0,0,'Vengeful Fleshreaper - In Combat - Cast ''Leaping Face Maul'''),
(37038,0,1,0,34,0,100,0,16,1004,0,0,0,11,71163,0,0,0,0,0,25,8,1,0,0,0,0,0,'Vengeful Fleshreaper - On Jump Landed - Cast ''Devour Humanoid'''),
-- Darkfallen Advisor: the shrouds protect the others of the pack
(37571,0,0,0,0,0,100,0,5000,8000,9000,12000,0,11,72057,0,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Advisor - In Combat - Cast ''Lich Slap'''),
(37571,0,1,0,74,0,100,0,0,90,40,18000,22000,11,72065,0,0,0,0,0,7,0,0,0,0,0,0,0,'Darkfallen Advisor - On Friendly Between 0-90% Health - Cast ''Shroud of Protection'''),
(37571,0,2,0,74,0,100,0,0,50,40,18000,22000,11,72066,0,0,0,0,0,7,0,0,0,0,0,0,0,'Darkfallen Advisor - On Friendly Between 0-50% Health - Cast ''Shroud of Spell Warding'''),
-- Darkfallen Blood Knight
(37595,0,0,0,4,0,100,0,0,0,0,0,0,11,71736,32,0,0,0,0,1,0,0,0,0,0,0,0,'Darkfallen Blood Knight - On Aggro - Cast ''Vampiric Aura'''),
(37595,0,1,0,0,0,100,0,2500,3500,45000,50000,0,11,70299,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkfallen Blood Knight - In Combat - Cast ''Siphon Essence'' (near an orb)'),
(37595,0,2,0,0,0,100,0,8000,11000,30000,32000,0,11,70450,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkfallen Blood Knight - In Combat - Cast ''Blood Mirror'''),
(37595,0,3,0,0,0,100,0,4000,6000,6000,9000,0,11,70437,0,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Blood Knight - In Combat - Cast ''Unholy Strike'''),
-- Darkfallen Noble
(37663,0,0,0,0,0,100,0,0,1000,3000,4000,0,11,72960,64,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Noble - In Combat - Cast ''Shadow Bolt'''),
(37663,0,1,0,0,0,100,0,7000,10000,15000,20000,0,11,70645,0,0,0,0,0,6,30,1,0,0,0,0,0,'Darkfallen Noble - In Combat - Cast ''Chains of Shadow'''),
-- Darkfallen Archmage
(37664,0,0,0,0,0,100,0,0,1000,4000,5000,0,11,70409,64,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Archmage - In Combat - Cast ''Fireball'''),
(37664,0,1,0,0,0,100,0,2500,3500,45000,50000,0,11,70299,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkfallen Archmage - In Combat - Cast ''Siphon Essence'' (near an orb)'),
(37664,0,2,0,0,0,100,0,6000,9000,20000,25000,0,11,70410,0,0,0,0,0,6,30,1,0,0,0,0,0,'Darkfallen Archmage - In Combat - Cast ''Polymorph: Spider'''),
(37664,0,3,0,0,0,100,0,10000,14000,18000,22000,0,11,70408,32,0,0,0,0,5,50,1,0,0,0,0,0,'Darkfallen Archmage - In Combat - Cast ''Amplify Magic'''),
(37664,0,4,0,9,0,100,0,0,8,12000,16000,0,11,70407,0,0,0,0,0,1,0,0,0,0,0,0,0,'Darkfallen Archmage - Within 8 Range - Cast ''Blast Wave'''),
(37664,0,5,0,6,0,100,0,0,0,0,0,0,106,16,0,0,0,0,0,20,201741,40,0,0,0,0,0,'Darkfallen Archmage - On Death - Make the Empowering Blood Orb usable'),
-- Darkfallen Tactician: the sap goes on the tank
(37666,0,0,0,0,0,100,0,5000,8000,15000,20000,0,11,70431,0,0,0,0,0,6,40,1,0,0,0,0,0,'Darkfallen Tactician - In Combat - Cast ''Shadowstep'''),
(37666,0,1,0,0,0,100,0,7000,10000,15000,20000,0,11,70432,0,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Tactician - In Combat - Cast ''Blood Sap'''),
(37666,0,2,0,0,0,100,0,3000,5000,6000,9000,0,11,70437,0,0,0,0,0,2,0,0,0,0,0,0,0,'Darkfallen Tactician - In Combat - Cast ''Unholy Strike'''),
-- Empowering Orb Controller Stalker: a finished channel empowers the Darkfallen, the first player who clicks the orb uses it up
(36934,0,0,0,8,0,100,0,70293,0,0,0,0,11,70304,2,0,0,0,0,7,0,0,0,0,0,0,0,'Empowering Orb Controller Stalker - On Spellhit ''Orb Controller - Active'' - Cast ''Empowered Blood'''),
(36934,0,1,2,8,0,100,0,70227,0,0,0,0,41,0,0,0,0,0,0,20,201741,20,0,0,0,0,0,'Empowering Orb Controller Stalker - On Spellhit ''Empowered Blood'' - Despawn the used orb'),
(36934,0,2,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,19,38463,20,0,0,0,0,0,'Empowering Orb Controller Stalker - On Link - Despawn the visual of the orb');

-- Siphon Essence only near an orb (event ids 1 of both creatures)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (37595,37664) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,37595,0,0,29,1,38463,40,0,0,0,0,'','Darkfallen Blood Knight - Siphon Essence only near an orb'),
(22,2,37595,0,0,29,1,37664,40,0,1,0,0,'','Darkfallen Blood Knight - Siphon Essence only without a living Darkfallen Archmage'),
(22,2,37664,0,0,29,1,38463,40,0,0,0,0,'','Darkfallen Archmage - Siphon Essence only near an orb');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (70299,70293,70227);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70299,0,0,31,0,3,38463,0,0,0,0,'','Siphon Essence - target Empowering Orb Visual Stalker'),
(13,1,70293,0,0,31,0,3,36934,0,0,0,0,'','Orb Controller - Active - target Empowering Orb Controller Stalker'),
(13,2,70227,0,0,31,0,3,36934,0,0,0,0,'','Empowered Blood - target Empowering Orb Controller Stalker');
-- The immunity would remove the root of Siphon Essence and end the channel
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=72065;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,72065,0,0,1,1,70299,1,0,1,0,0,'','Shroud of Protection - not on a target with Siphon Essence');

-- Empowered Blood of the players has a hidden second half: free spells, attack speed, size (cast by the orb, so linked on hit)
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=70227 AND `spell_effect`=70232;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(70227,70232,1,'Empowered Blood');

-- Darkfallen Blood Knight: Blood Mirror
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_icc_darkfallen_blood_mirror','spell_icc_geist_alarm');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70450,'spell_icc_darkfallen_blood_mirror'),
(70739,'spell_icc_geist_alarm'),
(70740,'spell_icc_geist_alarm');

-- Geist Alarm: lines of the ambush
DELETE FROM `creature_text` WHERE `CreatureID`=37038;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 37038,0,`ID`-38562,`Text`,14,0,100,0,0,`SoundEntriesID`,0,`ID`,0,'Vengeful Fleshreaper - SAY_GEIST_ALARM' FROM `broadcast_text` WHERE `ID` IN (38562,38563,38564);

-- Insects in front of the laboratory
UPDATE `creature_template` SET `ScriptName`='npc_putricides_trap' WHERE `entry`=38879;
DELETE FROM `spell_script_names` WHERE `spell_id`=70475;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (70475,'spell_putricide_giant_insect_swarm');
DELETE FROM `areatrigger_scripts` WHERE `entry`=5647;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (5647,'at_icc_putricide_trap');
DELETE FROM `creature_text` WHERE `CreatureID`=36678 AND `GroupID`=17;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36678,17,0,`Text`,14,0,100,0,0,`SoundEntriesID`,0,`ID`,3,'Professor Putricide - SAY_AIRLOCK' FROM `broadcast_text` WHERE `ID`=38535;
