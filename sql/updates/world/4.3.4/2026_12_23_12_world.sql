-- Hunter: Resistance is Futile, Posthaste, Noxious Stings (Wyvern Sting), Aspect of the Fox and One with Nature
-- Resistance is Futile!: the charge is used by the Kill Command script, other spells of the hunter must not drop it
DELETE FROM `spell_proc` WHERE `SpellId` = 82897;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(82897, 0, 9, 0, 2048, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_hun_hunters_mark', 'spell_hun_aspect_of_the_fox', 'spell_hun_wyvern_sting');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1130, 'spell_hun_hunters_mark'),
(88691, 'spell_hun_hunters_mark'),
(82661, 'spell_hun_aspect_of_the_fox'),
(19386, 'spell_hun_wyvern_sting');
