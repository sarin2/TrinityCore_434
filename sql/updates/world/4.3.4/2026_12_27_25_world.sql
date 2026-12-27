-- bl_w7: Naxxramas, first part (Arachnid, Plague and Construct Quarter). Idempotent, for database world.

-- Spells of 25 players that were not joined with their version for 10 players: Noth's Cripple and Curse of the Plaguebringer, Heigan's Decrepit Fever
DELETE FROM `spelldifficulty_dbc` WHERE `id` IN (29212,29213,29998);
INSERT INTO `spelldifficulty_dbc` (`id`,`spellid0`,`spellid1`,`spellid2`,`spellid3`) VALUES
(29212,29212,54814,0,0),
(29213,29213,54835,0,0),
(29998,29998,55011,0,0);

-- Maexxna: emote at her frenzy
DELETE FROM `creature_text` WHERE `CreatureID`=15952 AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(15952,3,0,'%s goes into a frenzy!',41,0,100,0,0,0,0,38630,3,'Maexxna EMOTE_FRENZY');

-- Noth: emote at the blink
DELETE FROM `creature_text` WHERE `CreatureID`=15954 AND `GroupID`=8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(15954,8,0,'%s blinks away!',41,0,100,0,0,0,0,32978,3,'Noth EMOTE_BLINK');

-- Heigan: the dance has always the same line, emote at his death
DELETE FROM `creature_text` WHERE `CreatureID`=15936 AND ((`GroupID`=2 AND `ID`=3) OR `GroupID` IN (6,7));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(15936,6,0,'The end is upon you.',14,0,100,0,0,8833,0,13049,0,'heigan SAY_DANCE'),
(15936,7,0,'%s takes his last breath.',16,0,100,0,0,0,0,13044,3,'Heigan EMOTE_DEATH');

-- Grobbulus: emotes of the spray and of the injection (only for the player who is hit)
DELETE FROM `creature_text` WHERE `CreatureID`=15931 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(15931,0,0,'%s sprays slime across the room!',41,0,100,0,0,0,0,32318,3,'Grobbulus EMOTE_SLIME_SPRAY'),
(15931,1,0,'%s injects you with a mutagen!',42,0,100,0,0,0,0,32319,0,'Grobbulus EMOTE_MUTATING_INJECTION');

-- Kel'Thuzad: official translation of his line after the first wing
UPDATE `creature_text` SET `BroadcastTextId`=12984 WHERE `CreatureID`=15990 AND `GroupID`=16 AND `ID`=0;

-- Sludge Belcher: throws up a Bile Sludge. A sludge splits once, its copy does not split again, all of them vanish when they leave combat
DELETE FROM `creature_text` WHERE `CreatureID`=16029 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(16029,0,0,'%s belches out a disgusting Bile Sludge!',16,0,100,0,0,0,0,12347,0,'Sludge Belcher EMOTE_BILE_SLUDGE');
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=16029 AND `id` IN (3,4,5)) OR (`entryorguid`=16142 AND `id` IN (0,1,2)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(16029,0,3,4,0,0,100,0,10000,14000,20000,30000,0,11,27889,2,0,0,0,0,1,0,0,0,0,0,0,0,'Sludge Belcher - In Combat - Cast ''Summon Bile Sludge'''),
(16029,0,4,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Sludge Belcher - Link - Say Emote 0'),
(16029,0,5,0,17,0,100,0,16142,0,0,0,0,45,1,1,0,0,0,0,7,0,0,0,0,0,0,0,'Sludge Belcher - On Summoned Bile Sludge - Set Data 1 1'),
(16142,0,0,0,2,1,100,7,0,15,0,0,0,11,27890,1,0,0,0,0,1,0,0,0,0,0,0,0,'Bile Sludge - Between 0-15% Health - Cast ''Clone'' (Phase 1, Normal Dungeon)'),
(16142,0,1,0,38,0,100,0,1,1,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bile Sludge - On Data Set 1 1 - Set Event Phase 1'),
(16142,0,2,0,7,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Bile Sludge - On Evade - Despawn');
