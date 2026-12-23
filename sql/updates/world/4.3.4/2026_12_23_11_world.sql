-- Karazhan: Chess Event
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_echo_of_medivh' WHERE `entry`=16816;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37146, `spell2`=30284, `spell3`=37406, `spell4`=37414 WHERE `entry`=17211;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37146, `spell2`=30284, `spell3`=37413, `spell4`=37416 WHERE `entry`=17469;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37151, `spell2`=30284, `spell3`=37427, `spell4`=37432 WHERE `entry`=21160;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37151, `spell2`=30284, `spell3`=37428, `spell4`=37434 WHERE `entry`=21726;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37144, `spell2`=30284, `spell3`=37453, `spell4`=37498 WHERE `entry`=21664;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37144, `spell2`=30284, `spell3`=37454, `spell4`=37502 WHERE `entry`=21748;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37152, `spell2`=30284, `spell3`=37455, `spell4`=37459 WHERE `entry`=21682;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37152, `spell2`=30284, `spell3`=37456, `spell4`=37461 WHERE `entry`=21747;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37148, `spell2`=30284, `spell3`=37462, `spell4`=37465 WHERE `entry`=21683;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37148, `spell2`=30284, `spell3`=37463, `spell4`=37469 WHERE `entry`=21750;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37153, `spell2`=30284, `spell3`=37471, `spell4`=37474 WHERE `entry`=21684;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_chess_piece', `RegenHealth`=0, `spell1`=37153, `spell2`=30284, `spell3`=37472, `spell4`=37476 WHERE `entry`=21752;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_karazhan_control_piece','spell_karazhan_chess_move','spell_karazhan_chess_change_facing','spell_karazhan_chess_burning_flames');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(30019,'spell_karazhan_control_piece'),
(37144,'spell_karazhan_chess_move'),
(37146,'spell_karazhan_chess_move'),
(37148,'spell_karazhan_chess_move'),
(37151,'spell_karazhan_chess_move'),
(37152,'spell_karazhan_chess_move'),
(37153,'spell_karazhan_chess_move'),
(30284,'spell_karazhan_chess_change_facing'),
(39384,'spell_karazhan_chess_burning_flames');

DELETE FROM `creature_text` WHERE `CreatureID`=16816;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(16816,0,0,'Echo of Medivh cheats!',16,0,100,0,0,0,21910,0,'Echo of Medivh - EMOTE_MEDIVH_CHEATS');

DELETE FROM `gossip_menu_option` WHERE `MenuID`=8362;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`VerifiedBuild`) VALUES
(8362,0,0,'Control Orc Necrolyte',19367,1,1,0);

-- Echo of Medivh: text before and after the event
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=8404;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,8404,10506,0,0,13,0,9,3,1,1,0,0,'','Echo of Medivh - Show text if the Chess Event is not done'),
(14,8404,10718,0,0,13,0,9,3,1,0,0,0,'','Echo of Medivh - Show text if the Chess Event is done');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (37406,37413,37427,37428,37453,37454,37459,37461,37465,37469,37471,37472,37474,37476,37498,37502,39334,39335);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,37406,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37406,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37406,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37406,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37406,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37406,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37413,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37413,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37413,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37413,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37413,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37413,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37427,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37427,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37427,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37427,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37427,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37427,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37428,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37428,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37428,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37428,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37428,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37428,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37453,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37453,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37453,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37453,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37453,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37453,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37454,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37454,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37454,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37454,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37454,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37454,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37459,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37459,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37459,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37459,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37459,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37459,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37461,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37461,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37461,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37461,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37461,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37461,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37465,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37465,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37465,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37465,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37465,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37465,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37469,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37469,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37469,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37469,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37469,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37469,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37471,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37472,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37472,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37472,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37472,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37472,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37472,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37474,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37476,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37476,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37476,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37476,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37476,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37476,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37498,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37498,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37498,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37498,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37498,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37498,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,37502,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37502,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37502,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37502,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37502,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,37502,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39334,0,0,31,0,3,17469,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39334,0,1,31,0,3,21726,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39334,0,2,31,0,3,21747,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39334,0,3,31,0,3,21748,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39334,0,4,31,0,3,21750,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39334,0,5,31,0,3,21752,0,0,0,0,'','Karazhan - Chess Event - Target orc pieces'),
(13,1,39335,0,0,31,0,3,17211,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39335,0,1,31,0,3,21160,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39335,0,2,31,0,3,21664,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39335,0,3,31,0,3,21682,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39335,0,4,31,0,3,21683,0,0,0,0,'','Karazhan - Chess Event - Target human pieces'),
(13,1,39335,0,5,31,0,3,21684,0,0,0,0,'','Karazhan - Chess Event - Target human pieces');
