-- Chains of Ice: immobilize the target with Chilblains, attack power bonus of the glyph
DELETE FROM `spell_script_names` WHERE `ScriptName`= 'spell_dk_chains_of_ice';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(45524, 'spell_dk_chains_of_ice');
