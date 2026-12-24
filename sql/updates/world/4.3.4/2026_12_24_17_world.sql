-- Dancing Rune Weapon: let the weapon repeat Outbreak
-- SpellTypeMask 5: damage, or neither damage nor healing (the script lets only Outbreak pass)
UPDATE `spell_proc` SET `SpellTypeMask`= 5 WHERE `SpellId`= 49028;
