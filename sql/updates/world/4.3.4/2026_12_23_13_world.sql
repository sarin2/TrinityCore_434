-- Halls of Origination: Isiset and Setesh
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_isiset' WHERE `entry`=39587;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_isiset_mirror_image' WHERE `entry` IN (39720,39721,39722);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_isiset_celestial_familiar' WHERE `entry`=39795;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_isiset_spatial_flux' WHERE `entry`=48707;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_setesh' WHERE `entry`=39732;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_setesh_chaos_blast' WHERE `entry`=41041;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_setesh_reign_of_chaos' WHERE `entry`=41168;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_setesh_chaos_seed' WHERE `entry`=41126;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_setesh_chaos_portal' WHERE `entry`=41055;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_setesh_void_creature' WHERE `entry` IN (41148,41208,41212);

DELETE FROM `creature_text` WHERE `CreatureID` IN (39587,39732);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(39587,0,0,'Gaze to the heavens! What do you see?',14,0,100,0,0,18843,44772,0,'Isiset - SAY_AGGRO'),
(39587,1,0,'Bask in my radiance!',14,0,100,0,0,18845,44777,0,'Isiset - SAY_SUPERNOVA'),
(39587,2,0,'%s begins to channel a Supernova. Look away!',41,0,100,0,0,0,40960,0,'Isiset - EMOTE_SUPERNOVA'),
(39587,3,0,'The glimmer of your life, extinguished.',14,0,100,0,0,18846,44773,0,'Isiset - SAY_SLAY'),
(39587,3,1,'Insignificant!',14,0,100,0,0,18847,44774,0,'Isiset - SAY_SLAY'),
(39587,4,0,'Eons of darkness... by your hand.',14,0,100,0,0,18842,44775,0,'Isiset - SAY_DEATH'),
(39587,5,0,'My luster... wanes.',14,0,100,0,0,18844,44776,0,'Isiset - SAY_MIRROR_IMAGE'),
(39732,0,0,'Yes! Harness... your... hatred.',14,0,100,0,0,18552,44765,0,'Setesh - SAY_DEATH'),
(39732,1,0,'You fear that which you cannot control. But can you control your fear?',14,0,100,0,0,18553,44762,0,'Setesh - SAY_AGGRO'),
(39732,2,0,'Behold as infinite darkness befalls your world!',14,0,100,0,0,18554,44766,0,'Setesh - SAY_CHAOS_PORTAL'),
(39732,3,0,'Embrace the end!',14,0,100,0,0,18555,44763,0,'Setesh - SAY_SLAY'),
(39732,3,1,'Do you understand now?',14,0,100,0,0,18556,44764,0,'Setesh - SAY_SLAY');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_isiset_supernova','spell_isiset_arcane_barrage','spell_isiset_veil_of_sky','spell_isiset_call_of_sky','spell_setesh_chaos_blast');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(74137,'spell_isiset_supernova'),
(76670,'spell_isiset_supernova'),
(74374,'spell_isiset_arcane_barrage'),
(74133,'spell_isiset_veil_of_sky'),
(74372,'spell_isiset_veil_of_sky'),
(74373,'spell_isiset_veil_of_sky'),
(90755,'spell_isiset_call_of_sky'),
(76674,'spell_setesh_chaos_blast');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (76676,76784);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,76676,0,0,31,0,3,41041,0,0,0,0,'','Chaos Blast - Target Chaos Blast'),
(13,1,76784,0,0,31,0,3,41055,0,0,0,0,'','Channel Chaos Portal - Target Chaos Portal');
