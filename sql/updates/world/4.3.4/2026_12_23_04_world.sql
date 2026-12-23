-- Instances: bosses that could not be attacked, broken quest links, encounter credits and access requirements
-- Creatures that were immune to players or not selectable and that no script ever unlocks
UPDATE `creature_template` SET `unit_flags` = 64 WHERE `entry` IN (
36658, -- Scourgelord Tyrannus (normal)
34564, -- Anub'arak (Trial of the Crusader, 10 normal)
26620, 31351, -- Drakkari Guardian, Risen Drakkari Bat Rider (heroic)
36725, 36892, 37007, -- Nerub'ar Broodkeeper, Ymirjar Deathbringer, Deathbound Ward
21943, -- Underbog Frenzy (heroic)
17377, 17380, 17398, 17429, -- Blood Furnace: Keli'dan, Broggok, Nascent Fel Orc, Fel Orc Neophyte
17848, 17862, 18092, 18093, 18096, -- Old Hillsbrad: Drake, Skarloc, Tarren Mill guards, Epoch Hunter
5649, 7267, 7797, 8130, -- Zul'Farrak: Blood Drinker, Ukorz Sandscalp, Ruuzlu, Sul'lithuz Hatchling
5709, -- Shade of Eranikus
11445, 11448, 11450); -- Dire Maul: Gordok Captain, Warlock, Reaver

UPDATE `creature_template` SET `unit_flags` = 0 WHERE `entry` IN (
29281, -- Svala
18797, -- Tortured Skeleton
20060, 20062, 20063, 20064, -- Kael'thas' advisors, their script handles the locked state
24882); -- Brutallus

-- Uldaman: the scripts only clear NOT_SELECTABLE, the immunities stayed
UPDATE `creature_template` SET `unit_flags` = 33554496 WHERE `entry` IN (2748, 4857, 10120);
UPDATE `creature_template` SET `unit_flags` = 33554432 WHERE `entry` IN (7076, 7077, 7309);

-- Archivum Console: Val'anyr, Hammer of Ancient Kings had no quest giver
DELETE FROM `gameobject_queststarter` WHERE `id` = 194555 AND `quest` = 13629;
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES
(194555, 13629);

-- The Stockade: Hogger and Lord Overheat were swapped
UPDATE `instance_encounters` SET `creditEntry` = 46254 WHERE `entry` = 1144;
UPDATE `instance_encounters` SET `creditEntry` = 46264 WHERE `entry` = 1145;

-- Stratholme: Lord Aurius Rivendare replaced Baron Rivendare
UPDATE `instance_encounters` SET `creditEntry` = 45412 WHERE `entry` = 484;
UPDATE `creature_template` SET `ScriptName` = 'boss_baron_rivendare', `mechanic_immune_mask` = 545329745 WHERE `entry` = 45412;

-- The Black Morass: quest 10285 is disabled and can not be completed anymore
UPDATE `access_requirement` SET `quest_done_A` = 0, `quest_done_H` = 0 WHERE `mapId` = 269;
