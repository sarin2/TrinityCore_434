-- Warlock: Nether Protection, Demonic Rebirth, Impending Doom, Cremation, Hand of Gul'dan, Aura of Foreboding, Dark Intent and guardians
DELETE FROM `spell_proc` WHERE `SpellId` IN (-30299, -85103, -85106, 85767, 85768, 88448);
INSERT INTO `spell_proc` (`SpellId`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `Chance`, `Charges`) VALUES
-- Nether Protection: any absorbed damage, also from triggered spells
(-30299, 0, 0x0, 0x0, 0x0, 0xA22A8, 0x0, 0x2, 0x400, 0x2, 100, 0),
-- Cremation: Hand of Gul'dan
(-85103, 5, 0x200000, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0),
-- Impending Doom: Shadow Bolt, Hand of Gul'dan, Incinerate, Soul Fire
(-85106, 5, 0x1 | 0x200000, 0x40 | 0x80, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0),
-- Dark Intent: critical periodic damage and healing
(85767, 0, 0x0, 0x0, 0x0, 0x40000, 0x1 | 0x2, 0x2, 0x2, 0x0, 100, 0),
(85768, 0, 0x0, 0x0, 0x0, 0x40000, 0x1 | 0x2, 0x2, 0x2, 0x0, 100, 0),
-- Demonic Rebirth: consumed by the summon spell it made faster
(88448, 5, 0x20000000, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x8, 0, 1);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_warl_cremation', 'spell_warl_dark_intent', 'spell_warl_dark_intent_caster', 'spell_warl_dark_intent_target', 'spell_warl_impending_doom', 'spell_warl_nether_protection');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-30299, 'spell_warl_nether_protection'),
(80398, 'spell_warl_dark_intent'),
(85767, 'spell_warl_dark_intent_target'),
(85768, 'spell_warl_dark_intent_caster'),
(-85106, 'spell_warl_impending_doom'),
(89603, 'spell_warl_cremation');

UPDATE `creature_template` SET `ScriptName` = 'npc_pet_warlock_infernal' WHERE `entry` = 89;
UPDATE `creature_template` SET `ScriptName` = 'npc_pet_warlock_doomguard' WHERE `entry` = 11859;
UPDATE `creature_template` SET `ScriptName` = 'npc_pet_warlock_hand_of_guldan' WHERE `entry` = 46157;
UPDATE `creature_template` SET `ScriptName` = 'npc_pet_warlock_guardian' WHERE `entry` = 50675;
