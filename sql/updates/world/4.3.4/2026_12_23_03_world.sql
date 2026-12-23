-- Mage: Piercing Chill, Reactive Barrier, Cauterize and Ritual of Refreshment
DELETE FROM `spell_proc` WHERE `SpellId` IN (-83156, 83156, 83157, -86303, 86303, 86304);
INSERT INTO `spell_proc` (`SpellId`, `SpellFamilyName`, `SpellFamilyMask0`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `Chance`, `Cooldown`) VALUES
(-83156, 3, 0x20, 0x10000, 0x1, 0x2, 0x2, 100, 0), -- Piercing Chill: Frostbolt critical hits
(-86303, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 3000); -- Reactive Barrier: the row existed for rank 1 only

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_mage_piercing_chill', 'spell_mage_piercing_chill_triggered', 'spell_mage_reactive_barrier', 'spell_mage_cauterize', 'spell_mage_ritual_of_refreshment');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-83156, 'spell_mage_piercing_chill'),
(83154, 'spell_mage_piercing_chill_triggered'),
(-86303, 'spell_mage_reactive_barrier'),
(-86948, 'spell_mage_cauterize'),
(43987, 'spell_mage_ritual_of_refreshment');
