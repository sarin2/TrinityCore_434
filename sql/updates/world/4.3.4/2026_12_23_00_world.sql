-- Limit the procs of Shield Mastery, Surge of Light, Primal Madness and Malfurion's Gift to the spells named in their tooltips
DELETE FROM `spell_proc` WHERE `SpellId` IN (-29598, -88687, -80316, -92363);
INSERT INTO `spell_proc` (`SpellId`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `SpellTypeMask`, `SpellPhaseMask`) VALUES
-- Shield Mastery: Shield Block
(-29598, 4, 0x1000, 0x0, 0x0, 0x0, 0x2),
-- Surge of Light: Smite, Heal, Flash Heal, Greater Heal, Binding Heal
(-88687, 6, 0x80 | 0x400 | 0x800 | 0x1000, 0x4, 0x0, 0x1 | 0x2, 0x2),
-- Primal Madness: Berserk (the bonus rage of Enrage is already granted by the spell modifier of the second effect)
(-80316, 7, 0x0, 0x0, 0x80000000, 0x0, 0x2),
-- Malfurion's Gift: heals done by Lifebloom
(-92363, 7, 0x0, 0x10, 0x0, 0x2, 0x2);
