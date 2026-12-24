-- Base stats of the guardians which inherit the stats of their owner and the hit chance script of the Spirit Wolves
-- Treant, Spirit Wolf and Infernal: health and armor of the creature, the other stats as for the Risen Ghoul (26125) which shares them on level 85.
-- The armor of Treants and Spirit Wolves is 11092 and 12310 on level 85, the strength of the Infernal is 331
DELETE FROM `pet_levelstats` WHERE `creature_entry` IN (89, 1964, 29264);
INSERT INTO `pet_levelstats` (`creature_entry`, `level`, `hp`, `mana`, `armor`, `str`, `agi`, `sta`, `inte`, `spi`)
SELECT `ct`.`entry`, `ghoul`.`level`, CEIL(`hp`.`Warrior` * `ct`.`HealthModifier`), 0,
ROUND(`cls`.`basearmor` * CASE `ct`.`entry` WHEN 1964 THEN 11092 / 10419 WHEN 29264 THEN 12310 / 10419 ELSE 1 END),
ROUND(`ghoul`.`str` * CASE `ct`.`entry` WHEN 89 THEN 331 / 476 ELSE 1 END),
`ghoul`.`agi`, `ghoul`.`sta`, `ghoul`.`inte`, `ghoul`.`spi`
FROM `pet_levelstats` `ghoul`
JOIN `creature_template` `ct` ON `ct`.`entry` IN (89, 1964, 29264)
JOIN `gt_npc_total_hp_exp2` `hp` ON `hp`.`Level` = `ghoul`.`level`
JOIN `creature_classlevelstats` `cls` ON `cls`.`level` = `ghoul`.`level` AND `cls`.`class` = 1
WHERE `ghoul`.`creature_entry` = 26125;

-- Shadowfiend: had no armor
UPDATE `pet_levelstats` `pls` JOIN `creature_classlevelstats` `cls` ON `cls`.`level` = `pls`.`level` AND `cls`.`class` = 2 SET `pls`.`armor` = `cls`.`basearmor` WHERE `pls`.`creature_entry` = 19668 AND `pls`.`armor` = 0;

-- 61783 - Feral Spirit Pet Scaling 04
DELETE FROM `spell_script_names` WHERE `spell_id` = 61783;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(61783, 'spell_sha_pet_scaling_04');

-- 711 - Infernal: the value of the summon effect (50 and one more per level) is the level of the Infernal and not its health
UPDATE `summon_properties_parameters` SET `ParamType` = 5 WHERE `RecID` = 711;
