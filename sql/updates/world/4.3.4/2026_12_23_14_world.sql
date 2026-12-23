-- Throne of the Tides: Mindbender Ghur'sha
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_mindbender_gursha' WHERE `entry`=40788;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_tott_erunak_stonespeaker' WHERE `entry`=40825;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_tott_mind_fog' WHERE `entry`=40861;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_tott_earth_shards' WHERE `entry`=45469;

-- Summoned by the script of Erunak
DELETE FROM `vehicle_template_accessory` WHERE `entry`=40825;

DELETE FROM `creature_text` WHERE `CreatureID`=40788;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(40788,0,0,'A new host must be found.',14,0,100,0,0,18860,50534,0,'Mindbender Ghur''sha - SAY_LEAVE_ERUNAK'),
(40788,0,1,'Too weak to serve.',14,0,100,0,0,18861,50535,0,'Mindbender Ghur''sha - SAY_LEAVE_ERUNAK'),
(40788,1,0,'Is. This. Reality?',14,0,100,0,0,18867,50543,0,'Mindbender Ghur''sha - SAY_MIND_FOG'),
(40788,2,0,'They are outside the cycle...',14,0,100,0,0,18863,50538,0,'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788,2,1,'There is only Ghur''sha.',14,0,100,0,0,18864,50540,0,'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788,2,2,'Give in...',14,0,100,0,0,18865,50541,0,'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788,2,3,'Who are your allies?',14,0,100,0,0,18866,50542,0,'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788,3,0,'Only your memory remains...',14,0,100,0,0,18862,50536,0,'Mindbender Ghur''sha - SAY_SLAY');

DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_gursha_absorb_magic';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(76307,'spell_gursha_absorb_magic'),
(91492,'spell_gursha_absorb_magic');
