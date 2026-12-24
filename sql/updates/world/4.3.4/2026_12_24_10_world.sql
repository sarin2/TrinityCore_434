-- Outdoor quest and loot creatures which could not die
-- StaticFlags 0x8 (CREATURE_STATIC_FLAG_UNKILLABLE) keeps a creature at 1 health for good. The death of these creatures gives the quest credit or the loot
-- and nothing else ends the fight. Creatures which surrender by script (Hogger, Lump, Simmer, Churn, Kirgaraak, ...) keep the flag.

-- Eastern Kingdoms: Grand Magus Doane, Flamekin Spitter, Flamekin Torcher, Flamekin Rager, Scourge Siege Engineer, Ongo'longo, Darkmaster Gandling, Hearthglen Trainee, Jammal'an the Prophet, Archduke Calcinder, Chiseled Golem
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (397, 9776, 9778, 9779, 17878, 42815, 44323, 45162, 46656, 47462, 48037);

-- Kalimdor: Laughing Sister, Bough of Corruption, Runaway Shredder, Rejuvenated Thunder Lizard, Tiki Target, Ghislania, Gaur Icehorn, Griswold Hanniston, Tony Two-Tusk, Sethria, Twilight Skymaster Richtofen
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (4054, 34521, 35111, 35412, 38038, 39351, 39352, 39353, 40958, 41255, 47510);

-- Outland: Mogor (Ring of Blood), Vagath
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (18069, 23152);

-- Northrend: Storm Tempest, Prophet of Akali, Overthane Balargarde
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (26045, 29028, 31016);

-- The Lost Isles and Deepholm: Trade Prince Gallywix, High Priestess Lorthuna, Doomshroom
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (39582, 42914, 43388);
