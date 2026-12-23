-- Rogue: Smoke Bomb, Redirect and Vile Poisons (Fan of Knives)
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_rog_fan_of_knives', 'spell_rog_redirect', 'spell_rog_smoke_bomb');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(51723, 'spell_rog_fan_of_knives'),
(73981, 'spell_rog_redirect'),
(76577, 'spell_rog_smoke_bomb');
