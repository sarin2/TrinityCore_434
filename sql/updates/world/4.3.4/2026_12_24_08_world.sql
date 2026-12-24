-- Bosses and boss adds which could not die
-- StaticFlags 0x8 (CREATURE_STATIC_FLAG_UNKILLABLE) keeps a creature at 1 health for good. These creatures are meant to be killed by damage,
-- their scripts wait for the death to finish the encounter or to go on with it.

-- Classic: Scarlet Commander Mograine, High Inquisitor Whitemane, Reanimated Corpse (Scholomance), Gyth, Core Hound (Molten Core), Viscidus, Apothecary Hummel
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (3976, 3977, 10481, 10339, 11671, 15299, 36296);

-- The Burning Crusade, dungeons: Nazan, Captain Skarloc, Epoch Hunter, Arcatraz prisoners, Priestess Delrissa, Pure Energy (Vexallus)
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (17536, 18432, 17862, 20521, 18096, 20531, 20905, 21589, 20908, 21617, 20909, 21616, 24560, 25560, 24745);
-- The Burning Crusade, raids: Romulo, Julianne, Arcane Anomaly and Mana Warp (Karazhan), Al'ar, Kael'thas Sunstrider with his advisors and phoenix, Lady Sacrolash, Grand Warlock Alythess
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (17533, 17534, 16488, 16530, 19514, 19622, 20060, 20062, 20063, 20064, 21362, 25165, 25166);

-- Wrath of the Lich King, dungeons: Skarvald, Dalronn, Frost Tomb (Keleseth), images of Grand Magus Telestra, Mage-Lord Urom, Anub'arak, Drakkari Elemental, Chrono-Lord Epoch, The Black Knight
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (24200, 31679, 24201, 31656, 23965, 31672, 26928, 30511, 26929, 30512, 26930, 30513, 27655, 31560, 29120, 31610, 29573, 31367, 26532, 31215, 35451, 35490);
-- Onyxia, Malygos
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (10184, 36538, 28859, 31734);
-- Ulduar: Assembly of Iron, Freya's Snaplasher, Storm Lasher and Ancient Water Spirit, Hodir's Flash Freeze, Feral Defender (Auriaya), Yogg-Saron
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (32867, 33693, 32927, 33692, 32857, 33694, 32916, 33400, 32919, 33401, 33202, 33398, 32926, 33352, 32938, 33353, 34035, 34171, 33288, 33955);
-- Trial of the Crusader: Anub'arak
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (34564, 34566, 35615, 35616);
-- Icecrown Citadel: Lady Deathwhisper, The Lich King, Blood Prince Council with its hidden controller (shares the damage of the princes), Blistering Zombie (Valithria), the four captains
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (36855, 38106, 38296, 38297, 36597, 39166, 39167, 39168, 37970, 38401, 38784, 38785, 37972, 38399, 38769, 38770, 37973, 38400, 38771, 38772,
    38008, 38641, 38773, 38774, 37934, 38170, 38723, 38733, 37122, 38298, 37123, 38299, 37124, 38303, 37125, 38304);

-- Cataclysm, dungeons: Foe Reaper 5000, Helix Gearbreaker, Drahga Shadowburner, Skyfall Star, images of Isiset
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (43778, 48941, 47296, 48940, 40319, 48784, 45932, 45933, 39720, 39721, 39722);
-- Blackwing Descent: Magmaw, Onyxia (Nefarian's End)
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` IN (41570, 51101, 51102, 51103, 41270, 51116, 51117, 51118);
-- Firelands: Riplimb, 25 heroic only (the other difficulties do not have the flag)
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~8 WHERE `entry` = 54078;
