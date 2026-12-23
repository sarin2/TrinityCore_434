-- Nether Protection: remove the spell phase, it is not used for damage taken and only causes a warning at startup
UPDATE `spell_proc` SET `SpellPhaseMask` = 0x0 WHERE `SpellId` = -30299;
