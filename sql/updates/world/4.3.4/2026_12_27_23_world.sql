-- Trial of the Crusader and Trial of the Champion: texts, spell scripts and gossip of the original encounters

-- Twin Val'kyr: messages to the single player (Touch of Light / Darkness, Empowered Light / Darkness)
DELETE FROM `creature_text` WHERE `CreatureID` IN (34496,34497) AND `GroupID` IN (9,10);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 34496,9,0,`Text1`,42,0,100,0,0,0,`ID`,0,'Eydis Darkbane - Touch of Darkness' FROM `broadcast_text` WHERE `ID`=35804;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 34496,10,0,`Text1`,42,0,100,0,0,0,`ID`,0,'Eydis Darkbane - Empowered Darkness' FROM `broadcast_text` WHERE `ID`=35850;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 34497,9,0,`Text1`,42,0,100,0,0,0,`ID`,0,'Fjola Lightbane - Touch of Light' FROM `broadcast_text` WHERE `ID`=35798;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 34497,10,0,`Text1`,42,0,100,0,0,0,`ID`,0,'Fjola Lightbane - Empowered Light' FROM `broadcast_text` WHERE `ID`=35851;

-- Twin Val'kyr: the touch hits a player with the essence of the other twin
DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_valkyr_touch';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(65950,'spell_valkyr_touch'),
(67296,'spell_valkyr_touch'),
(67297,'spell_valkyr_touch'),
(67298,'spell_valkyr_touch'),
(66001,'spell_valkyr_touch'),
(67281,'spell_valkyr_touch'),
(67282,'spell_valkyr_touch'),
(67283,'spell_valkyr_touch');

-- Highlord Tirion Fordring: official line at the end of the Trial of the Grand Crusader
DELETE FROM `creature_text` WHERE `CreatureID`=36095 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36095,1,0,`Text`,14,0,100,0,0,`SoundEntriesID`,`ID`,0,'Highlord Tirion Fordring - Trial of the Grand Crusader completed' FROM `broadcast_text` WHERE `ID`=36134;

-- Barrett Ramsey: answer to a raid that has not completed the normal Trial of the Crusader (official text without an official npc_text id in the data)
DELETE FROM `npc_text` WHERE `ID`=724007;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`Probability0`)
SELECT 724007,`Text`,`Text1`,`ID`,1 FROM `broadcast_text` WHERE `ID`=36084;
