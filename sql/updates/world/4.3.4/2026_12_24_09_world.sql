-- Firelands and Dragon Soul: valor points and gold for boss kills

-- Valor points: 50 for each boss of the Firelands and 100 for each boss of the Dragon Soul, the raid size does not matter (points are stored with two decimals)
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (53691, 53979, 54079, 54080,
    53772, 53773, 53774, 53775,
    52498, 53576, 53577, 53578,
    52530, 54044, 54045, 54046,
    53494, 53587, 53588, 53589,
    52571, 53856, 53857, 53858,
    52409, 53797, 53798, 53799,
    55265, 57409, 57771, 57772,
    55308, 55309, 55310, 55311,
    55312, 55313, 55314, 55315,
    55689, 57462, 57955, 57956,
    55294, 56576, 56577, 56578,
    56427, 57699, 57847, 57848,
    53879, 58862, 58863, 58864,
    56173, 57969, 58000, 58001);
INSERT INTO `creature_onkill_reward` (`creature_id`, `CurrencyId1`, `CurrencyCount1`) VALUES
(53691, 396, 5000), -- Shannox, 10 normal
(53979, 396, 5000), -- Shannox, 25 normal
(54079, 396, 5000), -- Shannox, 10 heroic
(54080, 396, 5000), -- Shannox, 25 heroic
(53772, 396, 5000), -- Lord Rhyolith (phase two), 10 normal
(53773, 396, 5000), -- Lord Rhyolith (phase two), 25 normal
(53774, 396, 5000), -- Lord Rhyolith (phase two), 10 heroic
(53775, 396, 5000), -- Lord Rhyolith (phase two), 25 heroic
(52498, 396, 5000), -- Beth'tilac, 10 normal
(53576, 396, 5000), -- Beth'tilac, 25 normal
(53577, 396, 5000), -- Beth'tilac, 10 heroic
(53578, 396, 5000), -- Beth'tilac, 25 heroic
(52530, 396, 5000), -- Alysrazor, 10 normal
(54044, 396, 5000), -- Alysrazor, 25 normal
(54045, 396, 5000), -- Alysrazor, 10 heroic
(54046, 396, 5000), -- Alysrazor, 25 heroic
(53494, 396, 5000), -- Baleroc, 10 normal
(53587, 396, 5000), -- Baleroc, 25 normal
(53588, 396, 5000), -- Baleroc, 10 heroic
(53589, 396, 5000), -- Baleroc, 25 heroic
(52571, 396, 5000), -- Majordomo Staghelm, 10 normal
(53856, 396, 5000), -- Majordomo Staghelm, 25 normal
(53857, 396, 5000), -- Majordomo Staghelm, 10 heroic
(53858, 396, 5000), -- Majordomo Staghelm, 25 heroic
(52409, 396, 5000), -- Ragnaros, 10 normal
(53797, 396, 5000), -- Ragnaros, 25 normal
(53798, 396, 5000), -- Ragnaros, 10 heroic
(53799, 396, 5000), -- Ragnaros, 25 heroic
(55265, 396, 10000), -- Morchok, 10 normal
(57409, 396, 10000), -- Morchok, 25 normal
(57771, 396, 10000), -- Morchok, 10 heroic
(57772, 396, 10000), -- Morchok, 25 heroic
(55308, 396, 10000), -- Warlord Zon'ozz, 10 normal
(55309, 396, 10000), -- Warlord Zon'ozz, 25 normal
(55310, 396, 10000), -- Warlord Zon'ozz, 10 heroic
(55311, 396, 10000), -- Warlord Zon'ozz, 25 heroic
(55312, 396, 10000), -- Yor'sahj the Unsleeping, 10 normal
(55313, 396, 10000), -- Yor'sahj the Unsleeping, 25 normal
(55314, 396, 10000), -- Yor'sahj the Unsleeping, 10 heroic
(55315, 396, 10000), -- Yor'sahj the Unsleeping, 25 heroic
(55689, 396, 10000), -- Hagara the Stormbinder, 10 normal
(57462, 396, 10000), -- Hagara the Stormbinder, 25 normal
(57955, 396, 10000), -- Hagara the Stormbinder, 10 heroic
(57956, 396, 10000), -- Hagara the Stormbinder, 25 heroic
(55294, 396, 10000), -- Ultraxion, 10 normal
(56576, 396, 10000), -- Ultraxion, 25 normal
(56577, 396, 10000), -- Ultraxion, 10 heroic
(56578, 396, 10000), -- Ultraxion, 25 heroic
(56427, 396, 10000), -- Warmaster Blackhorn, 10 normal
(57699, 396, 10000), -- Warmaster Blackhorn, 25 normal
(57847, 396, 10000), -- Warmaster Blackhorn, 10 heroic
(57848, 396, 10000), -- Warmaster Blackhorn, 25 heroic
(53879, 396, 10000), -- Spine of Deathwing, 10 normal
(58862, 396, 10000), -- Spine of Deathwing, 25 normal
(58863, 396, 10000), -- Spine of Deathwing, 10 heroic
(58864, 396, 10000), -- Spine of Deathwing, 25 heroic
(56173, 396, 10000), -- Madness of Deathwing, 10 normal
(57969, 396, 10000), -- Madness of Deathwing, 25 normal
(58000, 396, 10000), -- Madness of Deathwing, 10 heroic
(58001, 396, 10000); -- Madness of Deathwing, 25 heroic

-- Gold of the bosses of the Dragon Soul who leave a corpse, the same amounts as in the other raids of the expansion
UPDATE `creature_template` SET `mingold` = 2500000, `maxgold` = 2500000 WHERE `entry` IN (55265, 57771, 55308, 55310, 55312, 55314, 55689, 57955, 56427, 57847);
UPDATE `creature_template` SET `mingold` = 6250000, `maxgold` = 6250000 WHERE `entry` IN (57409, 57772, 55309, 55311, 55313, 55315, 57462, 57956, 57699, 57848);

-- Ultraxion (Lesser Cache of the Aspects) and Spine of Deathwing (Greater Cache of the Aspects)
UPDATE `gameobject_template_addon` SET `mingold` = 2500000, `maxgold` = 2500000 WHERE `entry` IN (210161, 210162, 209895, 209896);
UPDATE `gameobject_template_addon` SET `mingold` = 6250000, `maxgold` = 6250000 WHERE `entry` IN (210163, 210160, 209897, 209894);

-- Madness of Deathwing (Elementium Fragment), a digit was missing for 10 players
UPDATE `gameobject_template_addon` SET `mingold` = 2200000, `maxgold` = 2800000 WHERE `entry` IN (210079, 210219);

-- Ragnaros, normal difficulty: his corpse cannot be looted, the Cache of the Fire Lord holds the gold
DELETE FROM `gameobject_template_addon` WHERE `entry` IN (208967, 209261);
INSERT INTO `gameobject_template_addon` (`entry`, `faction`, `flags`, `mingold`, `maxgold`) VALUES
(208967, 0, 0, 2200000, 2800000),
(209261, 0, 0, 30000000, 34000000);
