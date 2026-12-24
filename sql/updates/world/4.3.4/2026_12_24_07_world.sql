-- Druid: Nature's Ward, Feral Aggression, Rend and Tear, Feral Swiftness and Primal Madness
-- Script links
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_dru_faerie_fire_feral', 'spell_dru_natures_ward', 'spell_dru_primal_madness', 'spell_dru_shred');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(16857, 'spell_dru_faerie_fire_feral'),
(-33881, 'spell_dru_natures_ward'),
(80879, 'spell_dru_primal_madness'),
(80886, 'spell_dru_primal_madness'),
(5221, 'spell_dru_shred');

-- Nature's Ward: every damaging attack can trigger it, not only critical strikes
DELETE FROM `spell_proc` WHERE `SpellId` = -33881;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-33881, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 6000, 0);

-- Feral Swiftness: these rows were always skipped because the spell is a talent, the dodge bonus is applied with the shapeshift now
DELETE FROM `spell_learn_spell` WHERE (`entry` = 17002 AND `SpellID` = 24867) OR (`entry` = 24866 AND `SpellID` = 24864);
