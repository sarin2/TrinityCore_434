-- Hotfixes database (not world): 10271 Getting Down to Business: the client knows the item 69825 (Item.db2) and its spell 98592, its data came only from the hotfix server.
-- Without it nobody could take the quest and 10272 to 10274 and 10281 stayed closed. Values as the similar quest item 29101, Korean name from the quest text, English name from the quest objective
DELETE FROM `item_sparse` WHERE `ID`=69825;
INSERT INTO `item_sparse` (`ID`, `Quality`, `Flags1`, `Flags2`, `PriceRandomValue`, `PriceVariance`, `BuyCount`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `MaxCount`, `Stackable`, `SpellID1`, `SpellCooldown1`, `SpellCooldown2`, `SpellCooldown3`, `SpellCooldown4`, `SpellCooldown5`, `SpellCategoryCooldown1`, `SpellCategoryCooldown2`, `SpellCategoryCooldown3`, `SpellCategoryCooldown4`, `SpellCategoryCooldown5`, `Bonding`, `Display`, `VerifiedBuild`) VALUES
(69825, 1, 64, 8192, 1, 1, 1, -1, -1, 1, 1, 1, 98592, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 'Essence Gatherer', 15595);
DELETE FROM `item_sparse_locale` WHERE `ID`=69825 AND `locale`='koKR';
INSERT INTO `item_sparse_locale` (`ID`, `locale`, `Display_lang`, `VerifiedBuild`) VALUES
(69825, 'koKR', '정수 채집기', 15595);
