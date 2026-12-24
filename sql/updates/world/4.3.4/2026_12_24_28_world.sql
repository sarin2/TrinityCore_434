-- Gossip options that were imported with option type 0 and option npcflag 0 are never shown to a player.
-- The icon of an option tells its purpose. Rows whose text already exists as a visible row of the same menu stay hidden.

-- Vendors, innkeepers, flight masters, battlemasters and other services
-- Vendor
UPDATE `gossip_menu_option` SET `OptionType`=3, `OptionNpcflag`=128 WHERE (`MenuID`, `OptionID`) IN (
(24, 1), (698, 0), (980, 0), (1262, 0), (1293, 2), (1297, 2), (1624, 0), (1721, 0), (1964, 0),
(2242, 0), (3501, 0), (3625, 0), (4090, 0), (4283, 0), (4305, 0), (4325, 0), (4341, 0), (4359, 0),
(4845, 0), (5541, 0), (5542, 0), (6059, 1), (6083, 0), (6085, 0), (6086, 0), (6087, 0), (6183, 0),
(6527, 0), (6917, 2), (6924, 0), (7046, 0), (7290, 1), (7396, 0), (7448, 0), (7471, 1), (7497, 1),
(7628, 0), (7817, 1), (7820, 1), (7869, 1), (7869, 3), (7948, 1), (8031, 0), (8035, 0), (8058, 1),
(8094, 0), (8124, 0), (8243, 0), (8386, 0), (8629, 0), (8659, 0), (8760, 1), (8912, 1), (8950, 0),
(9112, 1), (9633, 0), (9706, 0), (9755, 0), (10123, 0), (10209, 0), (10257, 0), (10358, 1), (10437, 1),
(10526, 0), (10903, 0), (11097, 0), (11099, 0), (11143, 0), (11159, 0), (11253, 0), (11275, 0), (11361, 0),
(11520, 1), (11522, 1), (11646, 0), (11731, 0), (11743, 1), (11778, 0), (11801, 0), (11934, 1), (11936, 1),
(12015, 0), (12017, 0), (12019, 0), (12022, 0), (12033, 1), (12034, 2), (12040, 1), (12056, 0), (12106, 1),
(12260, 0), (12439, 0), (12439, 1), (12443, 1), (12449, 0), (12591, 0), (12675, 0), (12677, 2), (12726, 0),
(12759, 0), (12761, 0), (12823, 0), (12835, 3), (12838, 1), (12842, 1), (12850, 1), (12952, 0));
-- Flight master
UPDATE `gossip_menu_option` SET `OptionType`=4, `OptionNpcflag`=8192 WHERE (`MenuID`, `OptionID`) IN (
(7470, 0), (10861, 1), (11304, 0), (11373, 0), (11719, 0), (11885, 0), (12370, 1), (13045, 0), (13046, 0),
(13047, 0));
-- Spirit healer
UPDATE `gossip_menu_option` SET `OptionType`=6, `OptionNpcflag`=16384 WHERE (`MenuID`, `OptionID`) IN (
(9800, 0));
-- Innkeeper
UPDATE `gossip_menu_option` SET `OptionType`=8, `OptionNpcflag`=65536 WHERE (`MenuID`, `OptionID`) IN (
(1293, 1), (1297, 1), (6059, 0), (7290, 0), (7497, 0), (7869, 0), (7869, 2), (7948, 0), (8912, 0),
(9112, 0), (10805, 0), (11048, 0), (11520, 0), (11522, 0), (11538, 0), (11569, 0), (11822, 0), (12003, 0),
(12025, 0), (12040, 0), (12101, 2), (12433, 0), (12596, 0), (12677, 1));
-- Banker
UPDATE `gossip_menu_option` SET `OptionType`=9, `OptionNpcflag`=131072 WHERE (`MenuID`, `OptionID`) IN (
(2404, 0), (7812, 0), (10358, 0), (11201, 0), (11248, 0));
-- Petitioner
UPDATE `gossip_menu_option` SET `OptionType`=10, `OptionNpcflag`=262144 WHERE (`MenuID`, `OptionID`) IN (
(708, 0), (1626, 1), (5108, 0), (5461, 1), (5462, 1), (7440, 0), (7484, 0), (9838, 1));
-- Tabard designer
UPDATE `gossip_menu_option` SET `OptionType`=11, `OptionNpcflag`=524288 WHERE (`MenuID`, `OptionID`) IN (
(708, 1), (1626, 0), (5108, 1), (5461, 0), (5462, 0), (7440, 1), (7484, 1), (9838, 0));
-- Battlemaster
UPDATE `gossip_menu_option` SET `OptionType`=12, `OptionNpcflag`=1048576 WHERE (`MenuID`, `OptionID`) IN (
(6484, 0), (6508, 0), (8073, 0), (8075, 0), (8076, 0), (8077, 0), (9983, 0), (10602, 0), (10606, 0),
(11781, 0));
-- Stable master
UPDATE `gossip_menu_option` SET `OptionType`=14, `OptionNpcflag`=4194304 WHERE (`MenuID`, `OptionID`) IN (
(12106, 0));

-- Hallow's End: these rows have the condition and the scripts of 'Trick or Treat!', but an import replaced their text with the text of another option
UPDATE `gossip_menu_option` SET `OptionIcon`=0, `OptionText`='Trick or Treat!', `OptionBroadcastTextID`=10693, `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=0 WHERE (`MenuID`, `OptionID`) IN (
(342, 0), (345, 0), (349, 0), (441, 0), (1290, 0), (1293, 0), (1294, 0), (1296, 0), (1297, 0),
(1581, 0), (6525, 0), (7288, 0), (7468, 0), (7481, 0));
DELETE FROM `gossip_menu_option` WHERE `MenuID`=1293 AND `OptionID`=3;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `VerifiedBuild`) VALUES
(1293, 3, 0, 'What can I do at an inn?', 4308, 1, 1, 1221, 0);
-- The innkeepers that use one of these menus without the script
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2808, 40898, 40968, 41491, 43699, 43945, 44019, 44177, 44235, 44237, 44334, 49599, 49686);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (2808, 40898, 40968, 41491, 43699, 43945, 44019, 44177, 44235, 44237, 44334, 49599, 49686);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_param1`, `event_param2`, `action_type`, `action_param1`, `target_type`, `comment`) VALUES
(2808, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Vikki Lonsav - On Gossip Option 0 Selected - Close Gossip'),
(2808, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Vikki Lonsav - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(40898, 0, 0, 1, 62, 1581, 0, 72, 0, 7, 'Alithia Fallowmere - On Gossip Option 0 Selected - Close Gossip'),
(40898, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Alithia Fallowmere - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(40968, 0, 0, 1, 62, 1581, 0, 72, 0, 7, 'Andoril - On Gossip Option 0 Selected - Close Gossip'),
(40968, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Andoril - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(41491, 0, 0, 1, 62, 1581, 0, 72, 0, 7, 'Valos Shadowrest - On Gossip Option 0 Selected - Close Gossip'),
(41491, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Valos Shadowrest - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(43699, 0, 0, 1, 62, 345, 0, 72, 0, 7, 'Innkeeper Keirnan - On Gossip Option 0 Selected - Close Gossip'),
(43699, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Innkeeper Keirnan - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(43945, 0, 0, 1, 62, 349, 0, 72, 0, 7, 'Innkeeper Kritzle - On Gossip Option 0 Selected - Close Gossip'),
(43945, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Innkeeper Kritzle - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(44019, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Livingston Marshal - On Gossip Option 0 Selected - Close Gossip'),
(44019, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Livingston Marshal - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(44177, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Innkeeper Bernice - On Gossip Option 0 Selected - Close Gossip'),
(44177, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Innkeeper Bernice - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(44235, 0, 0, 1, 62, 345, 0, 72, 0, 7, 'Thaegra Tillstone - On Gossip Option 0 Selected - Close Gossip'),
(44235, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Thaegra Tillstone - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(44237, 0, 0, 1, 62, 345, 0, 72, 0, 7, 'Maegan Tillman - On Gossip Option 0 Selected - Close Gossip'),
(44237, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Maegan Tillman - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(44334, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Donna Berrymore - On Gossip Option 0 Selected - Close Gossip'),
(44334, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Donna Berrymore - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(49599, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Ben Mora - On Gossip Option 0 Selected - Close Gossip'),
(49599, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Ben Mora - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\''),
(49686, 0, 0, 1, 62, 342, 0, 72, 0, 7, 'Innkeeper Teresa - On Gossip Option 0 Selected - Close Gossip'),
(49686, 0, 1, 0, 61, 0, 0, 85, 24751, 7, 'Innkeeper Teresa - On Gossip Option 0 Selected - Invoker Cast \'Trick or Treat\'');
UPDATE `smart_scripts` SET `event_param1`=1581 WHERE `entryorguid`=19495 AND `source_type`=0 AND `event_type`=62 AND `event_param1`=1293;

-- Rows of innkeepers whose text does not fit to what they do. The other rows with the right text are visible already
UPDATE `gossip_menu_option` SET `OptionIcon`=5, `OptionText`='Make this inn your home.', `OptionBroadcastTextID`=2822 WHERE (`MenuID`, `OptionID`) IN (
(1290, 2), (2890, 1), (7481, 1), (9733, 1), (10139, 1), (10201, 1), (10202, 1));
UPDATE `gossip_menu_option` SET `OptionIcon`=0, `OptionText`='What can I do at an inn?', `OptionBroadcastTextID`=4308 WHERE (`MenuID`, `OptionID`) IN ((1294, 2), (7468, 2));
-- Innkeeper
UPDATE `gossip_menu_option` SET `OptionType`=8, `OptionNpcflag`=65536 WHERE (`MenuID`, `OptionID`) IN (
(1291, 1), (9868, 0));
-- Vendor
UPDATE `gossip_menu_option` SET `OptionType`=3, `OptionNpcflag`=128 WHERE (`MenuID`, `OptionID`) IN (
(1291, 2), (5241, 2), (9868, 1));
UPDATE `gossip_menu_option` SET `ActionMenuID`=0 WHERE `MenuID`=1291 AND `OptionID`=1;
-- Armorer (type 15) is a type without an implementation, these two blacksmiths are vendors
UPDATE `gossip_menu_option` SET `OptionType`=3, `OptionNpcflag`=128 WHERE `MenuID`=9848 AND `OptionID`=0;

-- Profession trainers of the start zones: training of the professions that the player already knows
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12180 AND `OptionID` IN (2, 5);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `VerifiedBuild`) VALUES
(12180, 2, 3, 'Train me in Enchanting.', 47111, 5, 16, 0),
(12180, 5, 3, 'Train me in Inscription.', 47113, 5, 16, 0);
-- Trainer
UPDATE `gossip_menu_option` SET `OptionType`=5, `OptionNpcflag`=16 WHERE (`MenuID`, `OptionID`) IN (
(12180, 0), (12180, 1), (12180, 3), (12180, 4), (12180, 6), (12180, 7), (12180, 8), (12180, 9), (12180, 10),
(12185, 1), (12185, 3), (12185, 7), (12185, 8), (12185, 9), (12185, 10), (12186, 0), (12186, 1), (12186, 3),
(12186, 4), (12186, 7), (12186, 8), (12186, 9), (12186, 10), (12188, 7), (12188, 9), (12189, 7), (12189, 9),
(12190, 7), (12191, 4), (12191, 7), (12191, 9), (12192, 0), (12192, 4), (12192, 7), (12192, 8), (12192, 9),
(12193, 10), (12195, 7), (12195, 8), (12195, 9), (12196, 7), (12196, 8), (12196, 9), (12197, 7), (12197, 8),
(12197, 9), (12198, 9), (12199, 7), (12199, 9));
UPDATE `gossip_menu_option` SET `ActionMenuID`=12186 WHERE `MenuID`=12191 AND `OptionID`=15;
DELETE FROM `creature_trainer` WHERE `MenuID` BETWEEN 12180 AND 12199 AND `OptionID`<11 AND `CreatureID` IN (45286, 47384, 47396, 47400, 47418, 47419, 47420, 47421, 47431, 48619, 50247);
INSERT INTO `creature_trainer` (`CreatureID`, `TrainerID`, `MenuID`, `OptionID`) SELECT DISTINCT `t`.`CreatureID`, CASE `o`.`OptionID` WHEN 0 THEN 122 WHEN 1 THEN 80 WHEN 2 THEN 51 WHEN 3 THEN 102 WHEN 4 THEN 388 WHEN 5 THEN 63 WHEN 6 THEN 48 WHEN 7 THEN 103 WHEN 8 THEN 389 WHEN 9 THEN 390 WHEN 10 THEN 117 END, `o`.`MenuID`, `o`.`OptionID`
FROM `creature_trainer` `t` JOIN `gossip_menu_option` `o` ON `o`.`MenuID` BETWEEN 12180 AND 12199 AND `o`.`OptionID`<11 AND `o`.`OptionType`=5 WHERE `t`.`MenuID`=12191;

-- KTC Train-a-Tron Deluxe
-- Sub menus
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE (`MenuID`, `OptionID`) IN (
(12002, 1), (12002, 2));
-- Trainer
UPDATE `gossip_menu_option` SET `OptionType`=5, `OptionNpcflag`=16 WHERE (`MenuID`, `OptionID`) IN (
(12045, 0), (12045, 1), (12045, 2), (12045, 3), (12045, 4), (12045, 5), (12045, 6), (12045, 7), (12045, 8),
(12045, 9), (12045, 10), (12046, 0), (12046, 1), (12046, 2));
DELETE FROM `creature_trainer` WHERE `CreatureID`=49885 AND `MenuID` IN (12045, 12046);
INSERT INTO `creature_trainer` (`CreatureID`, `TrainerID`, `MenuID`, `OptionID`) VALUES
(49885, 122, 12045, 0), -- Alchemy
(49885, 80, 12045, 1), -- Blacksmithing
(49885, 51, 12045, 2), -- Enchanting
(49885, 102, 12045, 3), -- Engineering
(49885, 388, 12045, 4), -- Herbalism
(49885, 63, 12045, 5), -- Inscription
(49885, 48, 12045, 6), -- Jewelcrafting
(49885, 103, 12045, 7), -- Leatherworking
(49885, 389, 12045, 8), -- Mining
(49885, 390, 12045, 9), -- Skinning
(49885, 117, 12045, 10), -- Tailoring
(49885, 136, 12046, 0), -- Cooking
(49885, 107, 12046, 1), -- First Aid
(49885, 10, 12046, 2); -- Fishing

-- Class trainers: talent reset. The core shows this option only to players of the class of the trainer and sends the confirmation itself
-- Unlearn talents
UPDATE `gossip_menu_option` SET `OptionType`=16, `OptionNpcflag`=16 WHERE (`MenuID`, `OptionID`) IN (
(2304, 1), (4105, 1), (4553, 1), (4555, 1), (4556, 1), (4557, 1), (9580, 1), (10027, 1), (11154, 1),
(11169, 1), (11172, 1), (11174, 1), (11217, 1), (11265, 1), (11266, 1), (11268, 1), (11766, 1), (11824, 1),
(11875, 1), (11877, 1), (11878, 1), (11879, 1), (11912, 1), (11913, 1), (11932, 1), (12010, 1), (12048, 1),
(12052, 1), (12151, 1), (12233, 1), (12341, 1), (12344, 1), (12516, 1), (12521, 1), (12522, 1), (12527, 1),
(12537, 1), (12539, 1), (12540, 1), (12580, 1), (12606, 1), (12714, 1), (12716, 1), (12746, 1), (12755, 1),
(12821, 1), (12920, 1), (12927, 1));

-- Dialogues, directions of guards and information
-- Gossip
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE (`MenuID`, `OptionID`) IN (
(1141, 0), (1161, 0), (1186, 0), (3285, 0), (3285, 1), (3285, 2), (3285, 3), (3285, 4), (3285, 5),
(3329, 4), (3329, 5), (3331, 0), (3331, 1), (3331, 2), (3331, 3), (3331, 4), (3331, 5), (3558, 0),
(3558, 1), (3558, 2), (3558, 3), (3558, 4), (3558, 5), (3558, 6), (3558, 7), (3558, 8), (3558, 9),
(3558, 10), (3558, 11), (3558, 12), (3864, 2), (5667, 1), (7667, 14), (7999, 0), (8357, 8), (8403, 9),
(8403, 10), (8403, 12), (8763, 0), (8851, 1), (8851, 2), (8851, 3), (9855, 0), (9860, 0), (10502, 4),
(10641, 0), (10642, 0), (10643, 0), (10644, 0), (10645, 0), (10646, 0), (10767, 14), (10894, 0), (10895, 0),
(10896, 0), (10941, 1), (10978, 0), (10979, 0), (10980, 0), (10980, 1), (10981, 0), (10984, 1), (10989, 0),
(11024, 0), (11025, 0), (11026, 0), (11027, 0), (11036, 1), (11039, 0), (11041, 0), (11043, 0), (11055, 0),
(11056, 0), (11057, 0), (11058, 0), (11059, 0), (11060, 0), (11144, 0), (11238, 0), (11324, 0), (11324, 1),
(11541, 0), (11544, 0), (11551, 0), (11795, 0), (11809, 0), (11969, 0), (11969, 1), (11969, 2), (11969, 3),
(11969, 4), (11969, 5), (11969, 6), (11969, 7), (11976, 0), (11976, 1), (11976, 2), (11976, 3), (11976, 4),
(11976, 5), (11976, 6), (11976, 7), (11977, 0), (11977, 1), (11977, 2), (11977, 3), (11978, 0), (11978, 1),
(11978, 2), (11978, 3), (12012, 1), (12014, 1), (12015, 1), (12034, 0), (12094, 1), (12554, 0), (12555, 0),
(12556, 0), (12557, 0), (12558, 0), (12559, 0), (12560, 0), (12790, 0), (12799, 0), (12799, 4), (12833, 0),
(12977, 0));
-- Answers that exist but were not linked
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=7453 WHERE `MenuID`=7452 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=7454 WHERE `MenuID`=7452 AND `OptionID`=1;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=7456 WHERE `MenuID`=7452 AND `OptionID`=2;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=7457 WHERE `MenuID`=7452 AND `OptionID`=3;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=10539 WHERE `MenuID`=10537 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=10538 WHERE `MenuID`=10539 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1, `ActionMenuID`=10959 WHERE `MenuID`=10958 AND `OptionID`=0;

-- Conditions
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND (`SourceGroup`, `SourceEntry`) IN (
(7452, 0), (7452, 1), (7452, 2), (7452, 3), (10537, 0), (10539, 0), (12180, 0), (12180, 1), (12180, 2),
(12180, 3), (12180, 4), (12180, 5), (12180, 6), (12180, 7), (12180, 8), (12180, 9), (12180, 10), (12185, 1),
(12185, 3), (12185, 7), (12185, 8), (12185, 9), (12185, 10), (12186, 0), (12186, 1), (12186, 3), (12186, 4),
(12186, 7), (12186, 8), (12186, 9), (12186, 10), (12188, 7), (12188, 9), (12189, 7), (12189, 9), (12190, 7),
(12191, 4), (12191, 7), (12191, 9), (12192, 0), (12192, 4), (12192, 7), (12192, 8), (12192, 9), (12193, 10),
(12195, 7), (12195, 8), (12195, 9), (12196, 7), (12196, 8), (12196, 9), (12197, 7), (12197, 8), (12197, 9),
(12198, 9), (12199, 7), (12199, 9));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 12180, 0, 0, 0, 7, 0, 171, 1, 0, 0, 'Show gossip option if player knows Alchemy'),
(15, 12180, 1, 0, 0, 7, 0, 164, 1, 0, 0, 'Show gossip option if player knows Blacksmithing'),
(15, 12180, 2, 0, 0, 7, 0, 333, 1, 0, 0, 'Show gossip option if player knows Enchanting'),
(15, 12180, 3, 0, 0, 7, 0, 202, 1, 0, 0, 'Show gossip option if player knows Engineering'),
(15, 12180, 4, 0, 0, 7, 0, 182, 1, 0, 0, 'Show gossip option if player knows Herbalism'),
(15, 12180, 5, 0, 0, 7, 0, 773, 1, 0, 0, 'Show gossip option if player knows Inscription'),
(15, 12180, 6, 0, 0, 7, 0, 755, 1, 0, 0, 'Show gossip option if player knows Jewelcrafting'),
(15, 12180, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12180, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12180, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12180, 10, 0, 0, 7, 0, 197, 1, 0, 0, 'Show gossip option if player knows Tailoring'),
(15, 12185, 1, 0, 0, 7, 0, 164, 1, 0, 0, 'Show gossip option if player knows Blacksmithing'),
(15, 12185, 3, 0, 0, 7, 0, 202, 1, 0, 0, 'Show gossip option if player knows Engineering'),
(15, 12185, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12185, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12185, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12185, 10, 0, 0, 7, 0, 197, 1, 0, 0, 'Show gossip option if player knows Tailoring'),
(15, 12186, 0, 0, 0, 7, 0, 171, 1, 0, 0, 'Show gossip option if player knows Alchemy'),
(15, 12186, 1, 0, 0, 7, 0, 164, 1, 0, 0, 'Show gossip option if player knows Blacksmithing'),
(15, 12186, 3, 0, 0, 7, 0, 202, 1, 0, 0, 'Show gossip option if player knows Engineering'),
(15, 12186, 4, 0, 0, 7, 0, 182, 1, 0, 0, 'Show gossip option if player knows Herbalism'),
(15, 12186, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12186, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12186, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12186, 10, 0, 0, 7, 0, 197, 1, 0, 0, 'Show gossip option if player knows Tailoring'),
(15, 12188, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12188, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12189, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12189, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12190, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12191, 4, 0, 0, 7, 0, 182, 1, 0, 0, 'Show gossip option if player knows Herbalism'),
(15, 12191, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12191, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12192, 0, 0, 0, 7, 0, 171, 1, 0, 0, 'Show gossip option if player knows Alchemy'),
(15, 12192, 4, 0, 0, 7, 0, 182, 1, 0, 0, 'Show gossip option if player knows Herbalism'),
(15, 12192, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12192, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12192, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12193, 10, 0, 0, 7, 0, 197, 1, 0, 0, 'Show gossip option if player knows Tailoring'),
(15, 12195, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12195, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12195, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12196, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12196, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12196, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12197, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12197, 8, 0, 0, 7, 0, 186, 1, 0, 0, 'Show gossip option if player knows Mining'),
(15, 12197, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12198, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 12199, 7, 0, 0, 7, 0, 165, 1, 0, 0, 'Show gossip option if player knows Leatherworking'),
(15, 12199, 9, 0, 0, 7, 0, 393, 1, 0, 0, 'Show gossip option if player knows Skinning'),
(15, 7452, 0, 0, 0, 9, 0, 9648, 0, 0, 0, 'Show gossip option if quest \'Mac\'Aree Mushroom Menagerie\' is taken'),
(15, 7452, 1, 0, 0, 9, 0, 9648, 0, 0, 0, 'Show gossip option if quest \'Mac\'Aree Mushroom Menagerie\' is taken'),
(15, 7452, 2, 0, 0, 9, 0, 9648, 0, 0, 0, 'Show gossip option if quest \'Mac\'Aree Mushroom Menagerie\' is taken'),
(15, 7452, 3, 0, 0, 9, 0, 9648, 0, 0, 0, 'Show gossip option if quest \'Mac\'Aree Mushroom Menagerie\' is taken'),
(15, 10537, 0, 0, 0, 47, 0, 26482, 10, 0, 0, 'Show gossip option if quest \'True Power of the Rod\' is in the quest log'),
(15, 10539, 0, 0, 0, 47, 0, 26482, 10, 0, 0, 'Show gossip option if quest \'True Power of the Rod\' is in the quest log');
