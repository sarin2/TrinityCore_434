-- Priest: Train of Thought, Sin and Punishment, Shadowy Apparition
DELETE FROM `spell_proc` WHERE `SpellId` IN (92295, 92297, -87099, -78202);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(92295, 0, 6, 0x00001080, 0x00000000, 0x00000000, 0x0, 0x3, 0x1, 0x0, 0x0, 0x0, 0, 50, 0, 0), -- Train of Thought (Rank 1): Greater Heal, Smite
(92297, 0, 6, 0x00001080, 0x00000000, 0x00000000, 0x0, 0x3, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0), -- Train of Thought (Rank 2): Greater Heal, Smite
(-87099, 0, 6, 0x00000000, 0x00000000, 0x00000040, 0x0, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0), -- Sin and Punishment: Mind Flay (critical)
(-78202, 0, 6, 0x00008000, 0x00000000, 0x00000000, 0x0, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0); -- Shadowy Apparition: Shadow Word: Pain

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_pri_shadowy_apparition', 'spell_pri_sin_and_punishment', 'spell_pri_train_of_thought');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-78202, 'spell_pri_shadowy_apparition'),
(-87099, 'spell_pri_sin_and_punishment'),
(-92295, 'spell_pri_train_of_thought');

UPDATE `creature_template` SET `ScriptName` = 'npc_pet_pri_shadowy_apparition' WHERE `entry` = 46954;
