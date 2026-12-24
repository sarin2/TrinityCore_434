-- Warrior: Intervene reduces the threat of the protected unit
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_warr_intervene', 'spell_warr_intervene_threat');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(3411, 'spell_warr_intervene'),
(59667, 'spell_warr_intervene_threat');
