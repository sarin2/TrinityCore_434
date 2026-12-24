-- Shaman: Spirit Link Totem, Totem of Tranquil Mind and Seasoned Winds
-- Totem of Tranquil Mind: reduced casting pushback for the raid
UPDATE `creature_template` SET `spell1`=87717 WHERE `entry`=47069;
-- Spirit Link Totem: reduced damage taken for the raid, periodic redistribution of health
UPDATE `creature_template` SET `spell1`=98007, `spell2`=98017 WHERE `entry`=53006;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_sha_spirit_link', 'spell_sha_spirit_link_transfer', 'spell_sha_wind_shear');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(98020, 'spell_sha_spirit_link'),
(98021, 'spell_sha_spirit_link_transfer'),
(57994, 'spell_sha_wind_shear');
