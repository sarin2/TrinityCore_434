-- Trial of the Champion: new scripts for the three challenges
-- Script names
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_toc5_grand_champion' WHERE `entry` IN (34657,34701,34702,34703,34705,35569,35570,35571,35572,35617);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_toc5_lesser_champion' WHERE `entry` IN (35314,35323,35325,35326,35327,35328,35329,35330,35331,35332);
-- The grand champions use the mount display, the separate vehicles are no longer summoned
UPDATE `creature_template` SET `ScriptName`='' WHERE `ScriptName`='generic_vehicleAI_toc5';

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_eadric_hammer_of_the_righteous','spell_paletress_reflective_shield','spell_black_knight_ghoul_explode');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66903,'spell_eadric_hammer_of_the_righteous'),
(67680,'spell_eadric_hammer_of_the_righteous'),
(66515,'spell_paletress_reflective_shield'),
(67751,'spell_black_knight_ghoul_explode');

-- Mounts of the players: friendly and usable
UPDATE `creature_template` SET `faction`=35, `unit_flags`=0 WHERE `entry` IN (35644,36558);

-- Fountain of Light: Lightrain, Desecration Stalker: Desecration
UPDATE `creature_template_addon` SET `auras`='67196' WHERE `entry`=35311;
UPDATE `creature_template_addon` SET `auras`='67782' WHERE `entry`=35614;

-- Death's Respite kills the announcer, the caught Hammer of the Righteous is thrown back at Eadric
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (66798,66905);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,66798,0,0,31,0,3,35004,0,0,0,0,'','Death''s Respite - Target Jaeren Sunsworn'),
(13,1,66798,0,1,31,0,3,35005,0,0,0,0,'','Death''s Respite - Target Arelas Brightstar'),
(13,7,66905,0,0,31,0,3,35119,0,0,0,0,'','Hammer of the Righteous - Target Eadric the Pure');
