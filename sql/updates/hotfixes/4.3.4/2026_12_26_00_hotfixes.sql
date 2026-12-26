-- Hotfixes database (not world): 979, 284: the Worgen masks 49215 and 49216 are used by the client data (items, achievement criteria, spells 97115 and 97116), but their item data came only from the hotfix server
-- Values of the goblin masks 49210 and 49212, names: criteria texts of the client
DELETE FROM `item_sparse` WHERE `ID` IN (49215, 49216);
INSERT INTO `item_sparse` (`ID`, `Quality`, `Flags1`, `Flags2`, `PriceRandomValue`, `PriceVariance`, `BuyCount`, `BuyPrice`, `SellPrice`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `MaxCount`, `Stackable`, `SpellID1`, `SpellCooldown1`, `SpellCooldown2`, `SpellCooldown3`, `SpellCooldown4`, `SpellCooldown5`, `SpellCategoryCooldown1`, `SpellCategoryCooldown2`, `SpellCategoryCooldown3`, `SpellCategoryCooldown4`, `SpellCategoryCooldown5`, `Bonding`, `Display`, `Material`, `HolidayID`, `VerifiedBuild`) VALUES
(49215, 1, 65536, 8192, 1, 1, 1, 5, 1, -1, -1, 1, 1, 1, 97115, -1, -1, -1, -1, -1, 1000, -1, -1, -1, -1, 1, 'Worgen Female Mask', 2, 324, 15595),
(49216, 1, 65536, 8192, 1, 1, 1, 5, 1, -1, -1, 1, 1, 1, 97116, -1, -1, -1, -1, -1, 1000, -1, -1, -1, -1, 1, 'Worgen Male Mask', 2, 324, 15595);
DELETE FROM `item_sparse_locale` WHERE `ID` IN (49215, 49216) AND `locale`='koKR';
INSERT INTO `item_sparse_locale` (`ID`, `locale`, `Display_lang`, `VerifiedBuild`) VALUES
(49215, 'koKR', '여자 늑대인간 가면', 15595),
(49216, 'koKR', '남자 늑대인간 가면', 15595);

-- Hotfixes database (not world): 5860 The 'Unbeatable?' Pterodactyl: BEATEN. rewards item 69838 (Chirping Box). The client knows the item (Item.dbc), its data came only from the hotfix server
-- Name: reward text of the achievement (client data) and warcraft.wiki.gg/wiki/Chirping_Box. Flags1 4 = can be opened, 131072 = as the two jousters 65661 and 65662. The contents are in world.item_loot_template
DELETE FROM `item_sparse` WHERE `ID`=69838;
INSERT INTO `item_sparse` (`ID`, `Quality`, `Flags1`, `Flags2`, `PriceRandomValue`, `PriceVariance`, `BuyCount`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `Stackable`, `SpellCooldown1`, `SpellCooldown2`, `SpellCooldown3`, `SpellCooldown4`, `SpellCooldown5`, `SpellCategoryCooldown1`, `SpellCategoryCooldown2`, `SpellCategoryCooldown3`, `SpellCategoryCooldown4`, `SpellCategoryCooldown5`, `Bonding`, `Display`, `Material`, `VerifiedBuild`) VALUES
(69838, 1, 131076, 8192, 1, 1, 1, -1, -1, 1, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 'Chirping Box', 4, 15595);
DELETE FROM `item_sparse_locale` WHERE `ID`=69838 AND `locale`='koKR';
INSERT INTO `item_sparse_locale` (`ID`, `locale`, `Display_lang`, `VerifiedBuild`) VALUES
(69838, 'koKR', '짹짹거리는 상자', 15595);
