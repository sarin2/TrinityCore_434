-- Quest givers and quest enders which no player could see
-- They carry a quest invisibility aura (or stand in a phase) and nothing in their area let the players detect it.
-- The quest windows follow the quest chains and the points of interest of the quests, they are an approximation of the original ones.

-- Detection of the quest invisibility: spell, area, visible from quest_start to quest_end
DELETE FROM `spell_area` WHERE (`spell`, `area`) IN (
(80695, 94), (82809, 1519), (84760, 4411), (94683, 4411), (100616, 1519), (79772, 117), (98361, 33), (80695, 4716), (65051, 3177), (80695, 4690),
(80695, 4705), (88474, 1442), (88516, 1446), (88516, 5628), (85355, 2268), (90742, 2268), (80695, 2619), (84891, 2619), (84890, 5446), (80695, 657),
(80695, 4206), (60462, 4537), (60462, 4622), (60462, 4533), (60462, 4519), (63776, 4659), (80695, 2404), (80695, 4805), (68653, 4834), (83071, 4825),
(75974, 5012), (77790, 5056), (76503, 5057), (65051, 4953), (76318, 5057), (83081, 5144), (77040, 5054), (71498, 543), (80695, 976), (80695, 979),
(65051, 4989), (80695, 5019), (74862, 5013), (80695, 4996), (80695, 4990), (82809, 4990), (80695, 5087), (67471, 4990), (94997, 4861), (94997, 5017),
(92183, 5623), (97041, 5356), (101196, 5038), (82809, 4933), (80695, 5170), (80695, 5356), (94566, 97), (81010, 996), (81019, 44), (81080, 998),
(81080, 44), (84035, 5296), (84019, 5296), (83938, 5296), (83936, 5296), (98433, 5296), (65051, 5136), (91948, 5425), (80695, 5425), (80695, 5140),
(94554, 5437), (85002, 5439), (85001, 5437), (89699, 5437), (89700, 5437), (94703, 5155), (87015, 5484), (86835, 5483), (86836, 5483), (86837, 5484),
(88701, 5138), (88413, 5138), (88702, 5138), (81010, 5584), (88585, 5462), (94566, 5461), (94704, 1037), (94480, 1037), (95483, 5699), (94231, 5699),
(94765, 5142), (88957, 5488), (99696, 5143), (94767, 5143), (84595, 193), (88507, 190), (83850, 203), (84241, 5386), (84347, 5423), (89969, 5670),
(84685, 5434), (94566, 47), (87006, 5519), (87403, 5564), (80695, 1762), (90161, 5676), (67471, 2418), (94568, 2418), (100044, 5738), (98542, 5738),
(98539, 5738), (99150, 5749), (98605, 5746), (80695, 5796));
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(80695, 94, 0, 0, 0, 0, 2, 3, 64, 11), -- Raven Hill - Oliver Harris and Jitters
(82809, 1519, 0, 0, 0, 0, 2, 3, 64, 11), -- Stormwind Keep - Anduin Wrynn
(84760, 4411, 0, 27106, 0, 0, 2, 3, 64, 11), -- Stormwind Harbor - Fargo Flintlocke at the cannons
(94683, 4411, 27106, 0, 0, 0, 2, 3, 64, 11), -- Stormwind Harbor - Fargo Flintlocke and his seaplane
(100616, 1519, 0, 29412, 0, 0, 2, 3, 64, 11), -- Cathedral Square - Vin
(79772, 117, 0, 0, 0, 0, 2, 3, 64, 11), -- Grom'gol Base Camp - Nimboya
(98361, 33, 29267, 29267, 0, 0, 2, 3, 10, 10), -- Northern Stranglethorn - Panther Cub
(98361, 33, 29268, 29268, 0, 0, 2, 3, 10, 10), -- Northern Stranglethorn - Panther Cub
(80695, 4716, 0, 0, 0, 0, 2, 3, 64, 11), -- Bolyun's Camp - Bolyun and the vendors
(65051, 3177, 0, 0, 0, 0, 2, 3, 64, 11), -- Warsong Labor Camp - Gorka
(80695, 4690, 0, 0, 0, 0, 2, 3, 64, 11), -- Thunder Peak - Sabina Pilgrim
(80695, 4705, 0, 0, 0, 0, 2, 3, 64, 11), -- Raynewood Tower - Avrus Illwhisper
(88474, 1442, 0, 0, 0, 0, 2, 3, 64, 11), -- Firewatch Ridge - Zamael Lunthistle
(88516, 1446, 0, 0, 0, 0, 2, 3, 64, 11), -- Thorium Point - quest givers
(88516, 5628, 0, 0, 0, 0, 2, 3, 64, 11), -- Iron Summit - Mountain-Lord Rendan
(85355, 2268, 0, 0, 0, 0, 2, 3, 64, 11), -- Light's Hope Chapel - Rimblat Earthshatter
(90742, 2268, 0, 0, 0, 0, 2, 3, 64, 11), -- Light's Hope Chapel - Gek and Gertrude Nozzlerocket
(80695, 2619, 0, 0, 0, 0, 2, 3, 64, 11), -- Thondroril River - Fiona
(84891, 2619, 0, 0, 0, 0, 2, 3, 64, 11), -- Thondroril River - Gidwin Goldbraids
(84890, 5446, 0, 0, 0, 0, 2, 3, 64, 11), -- Death's Step - Tarenar Sunstrike
(80695, 657, 0, 0, 0, 0, 2, 3, 64, 11), -- The Harborage - Anchorite Avuun
(80695, 4206, 0, 12431, 0, 0, 2, 3, 64, 11), -- Conquest Hold - Conqueror Krenna and her guards until Gorgonna takes over
(60462, 4537, 13304, 13305, 0, 690, 2, 3, 64, 11), -- Valley of Lost Hope - Matthias Lehner
(60462, 4537, 13393, 13394, 0, 1101, 2, 3, 64, 11), -- Valley of Lost Hope - Matthias Lehner
(60462, 4622, 13305, 13348, 0, 690, 2, 3, 74, 11), -- First Legion Forward Camp - Matthias Lehner
(60462, 4622, 13394, 13396, 0, 1101, 2, 3, 74, 11), -- First Legion Forward Camp - Matthias Lehner
(60462, 4533, 13349, 13360, 0, 690, 2, 3, 64, 11), -- Sindragosa's Fall - Matthias Lehner
(60462, 4533, 13397, 13399, 0, 1101, 2, 3, 64, 11), -- Sindragosa's Fall - Matthias Lehner
(60462, 4519, 13360, 13362, 0, 690, 2, 3, 74, 11), -- The Court of Bones - Matthias Lehner
(60462, 4519, 13399, 13401, 0, 1101, 2, 3, 74, 11), -- The Court of Bones - Matthias Lehner
(63776, 4659, 0, 0, 0, 0, 2, 3, 64, 11), -- Lor'danel - quest givers
(80695, 2404, 0, 0, 0, 0, 2, 3, 64, 11), -- Tethris Aran - Furien
(80695, 4805, 0, 0, 0, 0, 2, 3, 64, 11), -- Karnum's Glade - Khan Leh'Prah
(68653, 4834, 0, 0, 0, 0, 2, 3, 64, 11), -- Ruins of Nordressa - Will Robotronic
(83071, 4825, 0, 0, 0, 0, 2, 3, 64, 11), -- Northern Rocketway Exchange - Sorata Firespinner
(75974, 5012, 0, 0, 0, 0, 2, 3, 64, 11), -- The Briny Cutter - Erunak Stonespeaker
(77790, 5056, 0, 0, 0, 0, 2, 3, 64, 11), -- The Immortal Coil - Erunak Stonespeaker
(76503, 5057, 0, 0, 0, 0, 2, 3, 64, 11), -- Smuggler's Scar - Mack Fearsen
(65051, 4953, 0, 25587, 0, 0, 2, 3, 64, 11), -- Kelp'thar Forest - Adarrah
(76318, 5057, 0, 0, 0, 0, 2, 3, 64, 11), -- Smuggler's Scar - Adarrah
(83081, 5144, 0, 0, 0, 0, 2, 3, 64, 11), -- Shimmering Expanse - Fiasco Sizzlegrin
(77040, 5054, 0, 0, 0, 0, 2, 3, 64, 11), -- The Skeletal Reef - Budd
(71498, 543, 0, 0, 0, 0, 2, 3, 64, 11), -- Golakka Hot Springs - Maximillian of Northshire
(80695, 976, 0, 0, 0, 0, 2, 3, 64, 11), -- Gadgetzan - Megs Dreadshredder and Kelsey Steelspark
(80695, 979, 0, 0, 0, 0, 2, 3, 64, 11), -- Sandsorrow Watch - Mazoga
(65051, 4989, 25372, 0, 0, 0, 2, 3, 74, 11), -- Grove of Aessina - Arch Druid Hamuul Runetotem
(80695, 5019, 0, 0, 0, 0, 2, 3, 64, 11), -- Sanctuary of Malorne - Arch Druid Hamuul Runetotem
(74862, 5013, 0, 0, 0, 0, 2, 3, 64, 11), -- Blackhorn's Penance - Tyrus Blackhorn
(80695, 4996, 25315, 25531, 0, 0, 2, 3, 74, 11), -- Doom's Vigil - Commander Jarod Shadowsong
(80695, 4990, 0, 25740, 0, 0, 2, 3, 64, 1), -- Shrine of Aviana - Thisalee Crow
(82809, 4990, 0, 25740, 0, 0, 2, 3, 64, 1), -- Shrine of Aviana - Thisalee Crow
(80695, 5087, 25740, 0, 0, 0, 2, 3, 74, 11), -- Sethria's Roost - Thisalee Crow
(67471, 4990, 25807, 0, 0, 0, 2, 3, 74, 11), -- Shrine of Aviana - Aviana
(67471, 4990, 25832, 0, 0, 0, 2, 3, 74, 11), -- Shrine of Aviana - Aviana
(94997, 4861, 0, 0, 0, 0, 2, 3, 64, 11), -- The Regrowth and The Scorched Plain - Tortolla and Niden
(94997, 5017, 0, 0, 0, 0, 2, 3, 64, 11), -- The Regrowth and The Scorched Plain - Tortolla and Niden
(92183, 5623, 0, 0, 0, 0, 2, 3, 64, 11), -- Mount Hyjal - Finkle Einhorn and Raz Skullcrusher
(97041, 5356, 0, 0, 0, 0, 2, 3, 64, 11), -- Orgrimmar - Ziradormi
(101196, 5038, 0, 0, 0, 0, 2, 3, 64, 11), -- Nordrassil - Thrall
(82809, 4933, 0, 26101, 0, 0, 2, 3, 64, 11), -- Krom'gar Fortress - Overlord Krom'gar
(80695, 5170, 0, 0, 0, 0, 2, 3, 64, 11), -- Orgrimmar - Sauranok the Mystic
(80695, 5356, 0, 0, 0, 0, 2, 3, 64, 11), -- Orgrimmar - Sauranok the Mystic
(94566, 97, 0, 26587, 0, 0, 2, 3, 64, 11), -- Alther's Mill - Messner
(81010, 996, 0, 26560, 0, 0, 2, 3, 64, 11), -- Render's Camp - Jorgensen
(81019, 44, 0, 26561, 0, 0, 2, 3, 64, 11), -- Render's Rock - Krakauer
(81080, 998, 0, 26562, 0, 0, 2, 3, 64, 11), -- Render's Rock - Danforth
(81080, 44, 0, 26562, 0, 0, 2, 3, 64, 11), -- Render's Rock - Danforth
(84035, 5296, 26752, 26827, 0, 0, 2, 3, 74, 11), -- Therazane's Throne - Earthcaller Torunscar
(84019, 5296, 0, 0, 0, 0, 2, 3, 64, 11), -- Therazane's Throne - Ruberick
(83938, 5296, 0, 26752, 0, 0, 2, 3, 64, 1), -- Therazane's Throne - Therazane on her throne
(83938, 5296, 26828, 26709, 0, 0, 2, 3, 64, 11), -- Therazane's Throne - Therazane on her throne
(83936, 5296, 26752, 26828, 0, 0, 2, 3, 74, 11), -- Therazane's Throne - Therazane and the stone lords during the audience
(98433, 5296, 29337, 29338, 0, 0, 2, 3, 74, 11), -- Therazane's Throne - Aggra
(65051, 5136, 26622, 26798, 0, 0, 2, 3, 66, 11), -- Dragonmaw Port - Garrosh Hellscream
(91948, 5425, 28598, 0, 0, 0, 2, 3, 64, 11), -- Twilight Shore - Fargo Flintlocke
(80695, 5425, 27514, 27516, 0, 0, 2, 3, 74, 11), -- Twilight Shore - Thordun Hammerblow at the crash site
(80695, 5140, 27516, 0, 0, 0, 2, 3, 64, 11), -- Highbank - Thordun Hammerblow
(94554, 5437, 0, 0, 0, 0, 2, 3, 64, 11), -- Ring of the Elements - Earthmender Duarn
(85002, 5439, 27301, 27303, 0, 0, 2, 3, 74, 11), -- Ruins of Drakgor - Earthcaller Yevaa
(85001, 5437, 27303, 0, 0, 0, 2, 3, 74, 11), -- Ring of the Elements - Earthcaller Yevaa
(89699, 5437, 0, 0, 0, 946, 2, 3, 64, 11), -- Ring of the Elements - Golluck Rockfist
(89700, 5437, 0, 0, 0, 2098253, 2, 3, 64, 11), -- Ring of the Elements - Lauriel Trueblade
(94703, 5155, 0, 0, 0, 0, 2, 3, 64, 11), -- Vermillion Redoubt - quest givers
(87015, 5484, 0, 0, 0, 0, 2, 3, 64, 11), -- Dunwald Holdout - Flynn Dunwald
(86835, 5483, 27644, 27647, 0, 0, 2, 3, 74, 1), -- Dunwald Ruins - Eoin Dunwald
(86836, 5483, 27647, 27650, 0, 0, 2, 3, 74, 11), -- Dunwald Ruins - Eoin Dunwald after Anything But Water
(86837, 5484, 27649, 27650, 0, 0, 2, 3, 74, 11), -- Dunwald Holdout - Eoin Dunwald
(88701, 5138, 0, 0, 0, 0, 2, 3, 64, 11), -- Bloodgulch - Narkrall Rakeclaw and Torth
(88413, 5138, 0, 0, 0, 0, 2, 3, 64, 11), -- Bloodgulch - Garona Halforcen
(88702, 5138, 28043, 28133, 0, 0, 2, 3, 74, 11), -- Bloodgulch - Zaela
(81010, 5584, 0, 0, 0, 0, 2, 3, 64, 11), -- Altar of Twilight - The Hammer of Twilight
(88585, 5462, 28097, 28092, 0, 0, 2, 3, 74, 11), -- Wyrm's Bend - Warlord Krogg
(94566, 5461, 28101, 28108, 0, 0, 2, 3, 74, 11), -- Dragonmaw Pass - Master Mathias Shaw
(94704, 1037, 28093, 28171, 0, 0, 2, 3, 74, 11), -- Grim Batol - Calen
(94704, 1037, 28109, 28171, 0, 0, 2, 3, 74, 11), -- Grim Batol - Calen
(94480, 1037, 28093, 28712, 0, 0, 2, 3, 64, 11), -- Grim Batol - Alexstrasza
(94480, 1037, 28109, 28712, 0, 0, 2, 3, 64, 11), -- Grim Batol - Alexstrasza
(95483, 5699, 28712, 28758, 0, 0, 2, 3, 74, 11), -- Circle of Life - Lirastrasza
(94231, 5699, 28712, 28758, 0, 0, 2, 3, 74, 11), -- Circle of Life - Calen
(94765, 5142, 0, 28407, 0, 0, 2, 3, 64, 1), -- Thundermar - Fanny Thundermar
(88957, 5488, 0, 28234, 0, 0, 2, 3, 64, 11), -- Gorshak War Camp - Bahrum Forgehammer
(99696, 5143, 0, 28655, 0, 0, 2, 3, 64, 1), -- Kirthaven - Kurdran Wildhammer and Grundy MacGraff
(99696, 5143, 28655, 0, 0, 0, 2, 3, 64, 11), -- Kirthaven - Kurdran Wildhammer and Grundy MacGraff
(94767, 5143, 28407, 28655, 0, 0, 2, 3, 74, 1), -- Kirthaven - Fanny Thundermar
(94767, 5143, 28655, 0, 0, 0, 2, 3, 64, 11), -- Kirthaven - Fanny Thundermar
(84595, 193, 0, 27144, 0, 946, 2, 3, 64, 11), -- Andorhal - Lady Sylvanas Windrunner
(88507, 190, 0, 26957, 0, 0, 2, 3, 64, 11), -- Mardenholde Keep - Del Gahrron
(83850, 203, 0, 26957, 0, 0, 2, 3, 64, 11), -- Mardenholde Keep - Del Gahrron
(84241, 5386, 0, 0, 0, 0, 2, 3, 64, 11), -- Forsaken Rear Guard - Admiral Hatchet and Warlord Torok
(84347, 5423, 0, 27179, 0, 0, 2, 3, 64, 11), -- Obelisk of the Stars - Sand Pygmy Corpse
(89969, 5670, 28273, 0, 0, 0, 2, 3, 74, 11), -- Vir'sar Oasis - Sullah
(84685, 5434, 0, 0, 0, 0, 2, 3, 64, 11), -- Forsaken Forward Command - Deathstalker Commander Belmont
(94566, 47, 0, 0, 0, 0, 2, 3, 64, 11), -- The Hinterlands - Tracker Yoro
(87006, 5519, 0, 27858, 0, 2098253, 2, 3, 64, 11), -- Rhea's Camp - Rhea
(87006, 5519, 0, 27898, 0, 946, 2, 3, 64, 11), -- Rhea's Camp - Rhea
(87403, 5564, 27827, 27829, 0, 0, 2, 3, 74, 11), -- Dragon's Mouth - Eric, Baelog and Olaf
(80695, 1762, 28362, 28364, 0, 0, 2, 3, 74, 11), -- Felpaw Village - Drizle
(90161, 5676, 0, 0, 0, 0, 2, 3, 64, 11), -- Irontree Clearing - Alton Redding
(67471, 2418, 0, 0, 0, 0, 2, 3, 64, 11), -- Morgan's Vigil - John J. Keeshan
(94568, 2418, 0, 0, 0, 0, 2, 3, 64, 11), -- Morgan's Vigil - Colonel Troteman
(100044, 5738, 0, 0, 0, 0, 2, 3, 64, 11), -- Malfurion's Breach - Avrilla
(98542, 5738, 0, 0, 0, 0, 2, 3, 64, 11), -- Malfurion's Breach - Tholo Whitehoof and Anren Shadowseeker
(98539, 5738, 29284, 0, 0, 0, 2, 3, 74, 11), -- Malfurion's Breach - Elderlimb
(99150, 5749, 0, 0, 0, 0, 2, 3, 64, 11), -- Ragnaros' Reach - Anren Shadowseeker
(98605, 5746, 0, 0, 0, 0, 2, 3, 64, 11), -- The Molten Flow - Anren Shadowseeker
(80695, 5796, 0, 0, 0, 0, 2, 3, 64, 11); -- End Time - Alurmi

-- Spawns with a quest invisibility aura (or a quest hub of its own) which were stored with a phase and an area of another place, so that they were never shown
UPDATE `creature` SET `PhaseId`=169, `areaId`=5425 WHERE `guid`=377889; -- Fargo Flintlocke
UPDATE `creature` SET `PhaseId`=169, `areaId`=5140 WHERE `guid`=377890; -- Thordun Hammerblow
UPDATE `creature` SET `PhaseId`=169, `areaId`=5483 WHERE `guid`=377893; -- Eoin Dunwald
UPDATE `creature` SET `PhaseId`=169, `areaId`=5484 WHERE `guid`=377895; -- Eoin Dunwald
UPDATE `creature` SET `PhaseId`=169, `areaId`=5437 WHERE `guid`=377897; -- Earthcaller Yevaa
UPDATE `creature` SET `PhaseId`=169, `areaId`=5437 WHERE `guid`=377913; -- Lauriel Trueblade
UPDATE `creature` SET `PhaseId`=169, `areaId`=5461 WHERE `guid`=377914; -- Master Mathias Shaw
UPDATE `creature` SET `PhaseId`=169, `areaId`=1037 WHERE `guid`=377918; -- Alexstrasza the Life-Binder
UPDATE `creature` SET `PhaseId`=169, `areaId`=1037 WHERE `guid`=377919; -- Calen
UPDATE `creature` SET `PhaseId`=169, `areaId`=5699 WHERE `guid`=377920; -- Lirastrasza
UPDATE `creature` SET `PhaseId`=169, `areaId`=5699 WHERE `guid`=377921; -- Calen
UPDATE `creature` SET `PhaseId`=169, `areaId`=5473 WHERE `guid`=383278; -- Master Mathias Shaw
UPDATE `creature` SET `PhaseId`=169, `areaId`=5471 WHERE `guid`=383330; -- Warlord Zaela
UPDATE `creature` SET `PhaseId`=169, `areaId`=5471 WHERE `guid`=383331; -- Lady Cozwynn
UPDATE `creature` SET `PhaseId`=169, `areaId`=5470 WHERE `guid`=383345; -- Kurdran Wildhammer
UPDATE `creature` SET `PhaseId`=169, `areaId`=5470 WHERE `guid`=383346; -- Cassius the White

-- Tortolla, Niden and their wardens stand in The Regrowth, which has only phase 194
UPDATE `creature` SET `PhaseId`=194, `areaId`=4861 WHERE `guid` IN (388014, 388181, 388182, 388183, 388187);

-- Shroud of Death (10848) hides a creature from everybody who is alive. Ghost Visual (22650) has the same look only.
UPDATE `creature_template_addon` SET `auras`='22650 49414' WHERE `entry` IN (32404, 32408, 32423, 32497); -- Matthias Lehner
UPDATE `creature_template_addon` SET `auras`='22650' WHERE `entry` IN (31237, 49240); -- Matthias Lehner, Captain Ironhill's Ghost

-- Thrall at Nordrassil was spawned twice at the same place
DELETE FROM `creature` WHERE `guid`=312960;

-- Phases of the quest areas
DELETE FROM `phase_area` WHERE (`AreaId`, `PhaseId`) IN (
(5136, 169), (5136, 229), (5136, 238), (5136, 247), (5336, 169), (5336, 229), (5336, 238), (5336, 247), (4828, 169), (4828, 236),
(5142, 169), (5142, 285), (5639, 169), (5639, 285), (5470, 169), (5470, 283), (5471, 169), (5471, 283), (5461, 169), (5461, 318),
(5461, 327), (5462, 169), (5462, 319), (5462, 327), (5143, 169), (5143, 170), (5291, 169), (5291, 237), (5297, 169), (5297, 252),
(5298, 169), (5298, 252), (5303, 169), (5303, 253), (5303, 254), (5303, 257), (4984, 169), (4984, 170), (4984, 171), (4991, 169),
(4991, 170), (4991, 171), (4994, 169), (4994, 170), (4994, 171), (4996, 169), (4996, 170), (4996, 171), (5781, 194), (5434, 169),
(5434, 274));
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5136, 169, 'Twilight Highlands - Dragonmaw Port - Default phase before Twilight Skies and after The Warchief Will be Pleased'),
(5136, 229, 'Twilight Highlands - Dragonmaw Port - Phase 229 from Twilight Skies to You Say You Want a Revolution'),
(5136, 238, 'Twilight Highlands - Dragonmaw Port - Phase 238 during the insurrection'),
(5136, 247, 'Twilight Highlands - Dragonmaw Port - Phase 247 after Death to Mor\'ghor'),
(5336, 169, 'Twilight Highlands - Dragonmaw Port - Default phase before Twilight Skies and after The Warchief Will be Pleased'),
(5336, 229, 'Twilight Highlands - Dragonmaw Port - Phase 229 from Twilight Skies to You Say You Want a Revolution'),
(5336, 238, 'Twilight Highlands - Dragonmaw Port - Phase 238 during the insurrection'),
(5336, 247, 'Twilight Highlands - Dragonmaw Port - Phase 247 after Death to Mor\'ghor'),
(4828, 169, 'Azshara - Southern Rocketway Terminus - Default phase'),
(4828, 236, 'Azshara - Southern Rocketway Terminus - Phase 236 during Twilight Skies'),
(5142, 169, 'Twilight Highlands - Thundermar - Default phase'),
(5142, 285, 'Twilight Highlands - Thundermar - Phase 285 during the attack of the Dragonmaw'),
(5639, 169, 'Twilight Highlands - Glopgut\'s Hollow - Default phase'),
(5639, 285, 'Twilight Highlands - Glopgut\'s Hollow - Phase 285 from Rescue at Glopgut\'s Hollow to The Bachelorette'),
(5470, 169, 'Twilight Highlands - Victor\'s Point - Default phase'),
(5470, 283, 'Twilight Highlands - Victor\'s Point - Phase 283'),
(5471, 169, 'Twilight Highlands - Crushblow - Default phase'),
(5471, 283, 'Twilight Highlands - Crushblow - Phase 283'),
(5461, 169, 'Twilight Highlands - Dragonmaw Pass - Default phase'),
(5461, 318, 'Twilight Highlands - Dragonmaw Pass - Phase 318 from Patchwork Command to If The Key Fits (Horde)'),
(5461, 327, 'Twilight Highlands - Dragonmaw Pass - Phase 327 from Mathias\' Command to If The Key Fits (Alliance)'),
(5462, 169, 'Twilight Highlands - Wyrm\'s Bend - Default phase'),
(5462, 319, 'Twilight Highlands - Wyrm\'s Bend - Phase 319 from Patchwork Command to If The Key Fits (Horde)'),
(5462, 327, 'Twilight Highlands - Wyrm\'s Bend - Phase 327 from Mathias\' Command to If The Key Fits (Alliance)'),
(5143, 169, 'Twilight Highlands - Kirthaven - Default phase'),
(5143, 170, 'Twilight Highlands - Kirthaven - Phase 170 during Wild, Wild, Wildhammer Wedding'),
(5291, 169, 'Deepholm - Default phase before The Very Earth Beneath Our Feet and after Imposing Confrontation'),
(5291, 237, 'Deepholm - Phase 237 from The Very Earth Beneath Our Feet to Rocky Relations'),
(5297, 169, 'Deepholm - The Stone March - Default phase'),
(5297, 252, 'Deepholm - The Stone March - Phase 252 from Our Part of the Bargain to Word In Stone'),
(5298, 169, 'Deepholm - The Stone March - Default phase'),
(5298, 252, 'Deepholm - The Stone March - Phase 252 from Our Part of the Bargain to Word In Stone'),
(5303, 169, 'Deepholm - Temple of Earth - Default phase before Word In Stone and after The Stone Throne'),
(5303, 253, 'Deepholm - Temple of Earth - Phase 253 from Word In Stone to Undying Twilight'),
(5303, 254, 'Deepholm - Temple of Earth - Phase 254 from Undying Twilight to The Binding'),
(5303, 257, 'Deepholm - Temple of Earth - Phase 257 after The Binding'),
(4984, 169, 'Mount Hyjal - Twilight Gauntlet - Default phase'),
(4984, 170, 'Mount Hyjal - Twilight Gauntlet - Phase 170 until Twilight Riot is rewarded'),
(4984, 171, 'Mount Hyjal - Twilight Gauntlet - Phase 171 after Twilight Riot'),
(4991, 169, 'Mount Hyjal - Darkwhisper Gorge - Default phase'),
(4991, 170, 'Mount Hyjal - Darkwhisper Gorge - Phase 170 until Twilight Riot is rewarded'),
(4991, 171, 'Mount Hyjal - Darkwhisper Gorge - Phase 171 after Twilight Riot'),
(4994, 169, 'Mount Hyjal - Forge of Supplication - Default phase'),
(4994, 170, 'Mount Hyjal - Forge of Supplication - Phase 170 until Twilight Riot is rewarded'),
(4994, 171, 'Mount Hyjal - Forge of Supplication - Phase 171 after Twilight Riot'),
(4996, 169, 'Mount Hyjal - Doom\'s Vigil - Default phase'),
(4996, 170, 'Mount Hyjal - Doom\'s Vigil - Phase 170 until Twilight Riot is rewarded'),
(4996, 171, 'Mount Hyjal - Doom\'s Vigil - Phase 171 after Twilight Riot'),
(5781, 194, 'Mount Hyjal - Nordune Ridge - Phase 194'),
(5434, 169, 'Ruins of Gilneas - Forsaken Forward Command - Default phase'),
(5434, 274, 'Ruins of Gilneas - Forsaken Forward Command - Phase 274');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND (`SourceGroup`, `SourceEntry`) IN (
(169, 5136), (229, 5136), (238, 5136), (247, 5136), (169, 5336), (229, 5336), (238, 5336), (247, 5336), (169, 4828), (236, 4828),
(169, 5142), (285, 5142), (285, 5639), (318, 5461), (327, 5461), (319, 5462), (327, 5462), (170, 5143), (169, 5291), (237, 5291),
(169, 5297), (252, 5297), (169, 5298), (252, 5298), (169, 5303), (253, 5303), (254, 5303), (257, 5303), (170, 4984), (171, 4984),
(170, 4991), (171, 4991), (170, 4994), (171, 4994), (170, 4996), (171, 4996));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 169, 5136, 0, 0, 47, 0, 26388, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5136 if quest 26388 is not taken'),
(26, 169, 5136, 0, 0, 47, 0, 26619, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5136 if quest 26619 is not taken'),
(26, 169, 5136, 0, 0, 47, 0, 26622, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5136 if quest 26622 is not taken'),
(26, 169, 5136, 0, 1, 47, 0, 26798, 64, 0, 0, 0, 0, '', 'Phase 169 in area 5136 if quest 26798 is rewarded'),
(26, 229, 5136, 0, 0, 47, 0, 26388, 74, 0, 0, 0, 0, '', 'Phase 229 in area 5136 if quest 26388 is taken or rewarded'),
(26, 229, 5136, 0, 0, 47, 0, 26619, 1, 0, 0, 0, 0, '', 'Phase 229 in area 5136 if quest 26619 is not taken'),
(26, 238, 5136, 0, 0, 47, 0, 26619, 74, 0, 0, 0, 0, '', 'Phase 238 in area 5136 if quest 26619 is taken or rewarded'),
(26, 238, 5136, 0, 0, 47, 0, 26622, 41, 0, 0, 0, 0, '', 'Phase 238 in area 5136 if quest 26622 is not complete'),
(26, 247, 5136, 0, 0, 47, 0, 26622, 66, 0, 0, 0, 0, '', 'Phase 247 in area 5136 if quest 26622 is complete or rewarded'),
(26, 247, 5136, 0, 0, 47, 0, 26798, 11, 0, 0, 0, 0, '', 'Phase 247 in area 5136 if quest 26798 is not rewarded'),
(26, 169, 5336, 0, 0, 47, 0, 26388, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5336 if quest 26388 is not taken'),
(26, 169, 5336, 0, 0, 47, 0, 26619, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5336 if quest 26619 is not taken'),
(26, 169, 5336, 0, 0, 47, 0, 26622, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5336 if quest 26622 is not taken'),
(26, 169, 5336, 0, 1, 47, 0, 26798, 64, 0, 0, 0, 0, '', 'Phase 169 in area 5336 if quest 26798 is rewarded'),
(26, 229, 5336, 0, 0, 47, 0, 26388, 74, 0, 0, 0, 0, '', 'Phase 229 in area 5336 if quest 26388 is taken or rewarded'),
(26, 229, 5336, 0, 0, 47, 0, 26619, 1, 0, 0, 0, 0, '', 'Phase 229 in area 5336 if quest 26619 is not taken'),
(26, 238, 5336, 0, 0, 47, 0, 26619, 74, 0, 0, 0, 0, '', 'Phase 238 in area 5336 if quest 26619 is taken or rewarded'),
(26, 238, 5336, 0, 0, 47, 0, 26622, 41, 0, 0, 0, 0, '', 'Phase 238 in area 5336 if quest 26622 is not complete'),
(26, 247, 5336, 0, 0, 47, 0, 26622, 66, 0, 0, 0, 0, '', 'Phase 247 in area 5336 if quest 26622 is complete or rewarded'),
(26, 247, 5336, 0, 0, 47, 0, 26798, 11, 0, 0, 0, 0, '', 'Phase 247 in area 5336 if quest 26798 is not rewarded'),
(26, 169, 4828, 0, 0, 47, 0, 28849, 1, 0, 0, 0, 0, '', 'Phase 169 in area 4828 if quest 28849 is not taken'),
(26, 169, 4828, 0, 0, 47, 0, 26372, 11, 0, 0, 0, 0, '', 'Phase 169 in area 4828 if quest 26372 is not rewarded'),
(26, 169, 4828, 0, 1, 47, 0, 26388, 64, 0, 0, 0, 0, '', 'Phase 169 in area 4828 if quest 26388 is rewarded'),
(26, 236, 4828, 0, 0, 47, 0, 28849, 74, 0, 0, 0, 0, '', 'Phase 236 in area 4828 if quest 28849 is taken or rewarded'),
(26, 236, 4828, 0, 0, 47, 0, 26388, 11, 0, 0, 0, 0, '', 'Phase 236 in area 4828 if quest 26388 is not rewarded'),
(26, 236, 4828, 0, 1, 47, 0, 26372, 64, 0, 0, 0, 0, '', 'Phase 236 in area 4828 if quest 26372 is rewarded'),
(26, 236, 4828, 0, 1, 47, 0, 26388, 11, 0, 0, 0, 0, '', 'Phase 236 in area 4828 if quest 26388 is not rewarded'),
(26, 169, 5142, 0, 0, 47, 0, 28244, 41, 0, 0, 0, 0, '', 'Phase 169 in area 5142 if quest 28244 is not complete'),
(26, 169, 5142, 0, 1, 47, 0, 28294, 74, 0, 0, 0, 0, '', 'Phase 169 in area 5142 if quest 28294 is taken or rewarded'),
(26, 285, 5142, 0, 0, 47, 0, 28244, 66, 0, 0, 0, 0, '', 'Phase 285 in area 5142 if quest 28244 is complete or rewarded'),
(26, 285, 5142, 0, 0, 47, 0, 28294, 1, 0, 0, 0, 0, '', 'Phase 285 in area 5142 if quest 28294 is not taken'),
(26, 285, 5639, 0, 0, 47, 0, 28377, 74, 0, 0, 0, 0, '', 'Phase 285 in area 5639 if quest 28377 is taken or rewarded'),
(26, 285, 5639, 0, 0, 47, 0, 28407, 11, 0, 0, 0, 0, '', 'Phase 285 in area 5639 if quest 28407 is not rewarded'),
(26, 318, 5461, 0, 0, 47, 0, 27576, 74, 0, 0, 0, 0, '', 'Phase 318 in area 5461 if quest 27576 is taken or rewarded'),
(26, 318, 5461, 0, 0, 47, 0, 28092, 11, 0, 0, 0, 0, '', 'Phase 318 in area 5461 if quest 28092 is not rewarded'),
(26, 327, 5461, 0, 0, 47, 0, 28101, 74, 0, 0, 0, 0, '', 'Phase 327 in area 5461 if quest 28101 is taken or rewarded'),
(26, 327, 5461, 0, 0, 47, 0, 28108, 11, 0, 0, 0, 0, '', 'Phase 327 in area 5461 if quest 28108 is not rewarded'),
(26, 319, 5462, 0, 0, 47, 0, 27576, 74, 0, 0, 0, 0, '', 'Phase 319 in area 5462 if quest 27576 is taken or rewarded'),
(26, 319, 5462, 0, 0, 47, 0, 28092, 11, 0, 0, 0, 0, '', 'Phase 319 in area 5462 if quest 28092 is not rewarded'),
(26, 327, 5462, 0, 0, 47, 0, 28101, 74, 0, 0, 0, 0, '', 'Phase 327 in area 5462 if quest 28101 is taken or rewarded'),
(26, 327, 5462, 0, 0, 47, 0, 28108, 11, 0, 0, 0, 0, '', 'Phase 327 in area 5462 if quest 28108 is not rewarded'),
(26, 170, 5143, 0, 0, 47, 0, 28655, 10, 0, 0, 0, 0, '', 'Phase 170 in area 5143 if quest 28655 is in progress or complete'),
(26, 169, 5291, 0, 0, 47, 0, 26326, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5291 if quest 26326 is not taken'),
(26, 169, 5291, 0, 1, 47, 0, 26328, 74, 0, 0, 0, 0, '', 'Phase 169 in area 5291 if quest 26328 is taken or rewarded'),
(26, 237, 5291, 0, 0, 47, 0, 26326, 74, 0, 0, 0, 0, '', 'Phase 237 in area 5291 if quest 26326 is taken or rewarded'),
(26, 237, 5291, 0, 0, 47, 0, 26328, 1, 0, 0, 0, 0, '', 'Phase 237 in area 5291 if quest 26328 is not taken'),
(26, 169, 5297, 0, 0, 47, 0, 26828, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5297 if quest 26828 is not taken'),
(26, 169, 5297, 0, 1, 47, 0, 26833, 64, 0, 0, 0, 0, '', 'Phase 169 in area 5297 if quest 26833 is rewarded'),
(26, 252, 5297, 0, 0, 47, 0, 26828, 74, 0, 0, 0, 0, '', 'Phase 252 in area 5297 if quest 26828 is taken or rewarded'),
(26, 252, 5297, 0, 0, 47, 0, 26833, 11, 0, 0, 0, 0, '', 'Phase 252 in area 5297 if quest 26833 is not rewarded'),
(26, 169, 5298, 0, 0, 47, 0, 26828, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5298 if quest 26828 is not taken'),
(26, 169, 5298, 0, 1, 47, 0, 26833, 64, 0, 0, 0, 0, '', 'Phase 169 in area 5298 if quest 26833 is rewarded'),
(26, 252, 5298, 0, 0, 47, 0, 26828, 74, 0, 0, 0, 0, '', 'Phase 252 in area 5298 if quest 26828 is taken or rewarded'),
(26, 252, 5298, 0, 0, 47, 0, 26833, 11, 0, 0, 0, 0, '', 'Phase 252 in area 5298 if quest 26833 is not rewarded'),
(26, 169, 5303, 0, 0, 47, 0, 26833, 1, 0, 0, 0, 0, '', 'Phase 169 in area 5303 if quest 26833 is not taken'),
(26, 169, 5303, 0, 1, 47, 0, 26709, 64, 0, 0, 0, 0, '', 'Phase 169 in area 5303 if quest 26709 is rewarded'),
(26, 253, 5303, 0, 0, 47, 0, 26833, 74, 0, 0, 0, 0, '', 'Phase 253 in area 5303 if quest 26833 is taken or rewarded'),
(26, 253, 5303, 0, 0, 47, 0, 26875, 1, 0, 0, 0, 0, '', 'Phase 253 in area 5303 if quest 26875 is not taken'),
(26, 254, 5303, 0, 0, 47, 0, 26875, 74, 0, 0, 0, 0, '', 'Phase 254 in area 5303 if quest 26875 is taken or rewarded'),
(26, 254, 5303, 0, 0, 47, 0, 26971, 41, 0, 0, 0, 0, '', 'Phase 254 in area 5303 if quest 26971 is not complete'),
(26, 257, 5303, 0, 0, 47, 0, 26971, 66, 0, 0, 0, 0, '', 'Phase 257 in area 5303 if quest 26971 is complete or rewarded'),
(26, 257, 5303, 0, 0, 47, 0, 26709, 11, 0, 0, 0, 0, '', 'Phase 257 in area 5303 if quest 26709 is not rewarded'),
(26, 170, 4984, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4984 if quest 25531 is not rewarded'),
(26, 171, 4984, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4984 if quest 25531 is rewarded'),
(26, 170, 4991, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4991 if quest 25531 is not rewarded'),
(26, 171, 4991, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4991 if quest 25531 is rewarded'),
(26, 170, 4994, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4994 if quest 25531 is not rewarded'),
(26, 171, 4994, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4994 if quest 25531 is rewarded'),
(26, 170, 4996, 0, 0, 47, 0, 25531, 11, 0, 0, 0, 0, '', 'Phase 170 in area 4996 if quest 25531 is not rewarded'),
(26, 171, 4996, 0, 0, 47, 0, 25531, 64, 0, 0, 0, 0, '', 'Phase 171 in area 4996 if quest 25531 is rewarded');
