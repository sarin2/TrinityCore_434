-- Instances: missing, swapped and ungrouped boss loot
-- Loot of raid difficulties that dropped nothing, and one item count per kill instead of independent rolls
DELETE FROM `reference_loot_template` WHERE `Entry` IN (433240, 433241, 523630, 558690, 552650, 552651, 297110);
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(433240, 59330, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59485, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59486, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59487, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59490, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59494, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59495, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59497, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59498, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59499, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59500, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 59501, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433240, 63680, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (normal)'),
(433241, 65090, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65123, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65124, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65125, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65126, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65127, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65128, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65129, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65130, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65131, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65132, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 65145, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(433241, 68600, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (heroic)'),
(523630, 70245, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70247, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70250, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70252, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70255, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70257, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70260, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70262, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70265, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70267, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70270, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70272, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70275, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70277, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70279, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70281, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70284, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70286, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70289, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70291, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70295, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70297, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70299, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70301, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70304, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70306, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70309, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70311, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70314, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70316, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70319, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70320, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70321, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70322, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70323, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70324, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70325, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70326, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70327, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70328, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70329, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70330, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70331, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70332, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70333, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70334, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70335, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70336, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70337, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70338, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70339, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70340, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70341, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70342, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70343, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70344, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70345, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70346, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70347, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70348, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70349, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70350, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70351, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70352, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70354, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70356, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70358, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70359, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70360, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70361, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70362, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70363, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70364, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70365, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70366, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70367, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70368, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70369, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70370, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70371, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70372, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70373, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70374, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70375, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70376, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70377, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70378, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70379, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70380, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70381, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70382, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70383, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70384, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70385, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70386, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70387, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70388, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70389, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70390, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70391, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70392, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70393, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70394, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70395, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70396, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70397, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70398, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70399, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70400, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70401, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70402, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70403, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70404, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70942, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70943, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70947, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70949, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70952, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 70953, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71046, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71048, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71050, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71052, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71059, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71061, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71064, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71066, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71069, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71071, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71092, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71094, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71097, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71099, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71102, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71104, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71107, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71109, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71271, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71273, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71276, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71278, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71281, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71283, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71286, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71288, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71292, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71294, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71297, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71299, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71302, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(523630, 71304, 0, 0, 0, 1, 1, 1, 1, 'Occu''thar'),
(558690, 73479, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73481, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73485, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73487, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73488, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73489, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73491, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73492, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73493, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73494, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73495, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73496, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73497, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73498, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73503, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73505, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73507, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73509, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73511, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73514, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73516, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73518, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73519, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73520, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73521, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73522, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73524, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73526, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73528, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73529, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73530, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73531, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73532, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73533, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73534, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73535, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73536, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73537, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73538, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73539, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73542, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73544, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73547, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73549, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73550, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73551, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73552, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73553, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73554, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73555, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73557, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73559, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73561, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73562, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73563, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73564, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73565, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73566, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73568, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73570, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73574, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73576, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73581, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73583, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73585, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73586, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73587, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73588, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73589, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73590, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73591, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73592, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73593, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73597, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73599, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73600, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73601, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73602, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73605, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73607, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73608, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73609, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73610, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73613, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73615, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73617, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73619, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73621, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73622, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73623, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73625, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73626, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73627, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73628, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73629, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73630, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73631, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73632, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73633, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73634, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73635, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73636, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73637, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73638, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73639, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73640, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73641, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73643, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73644, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73645, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73646, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73647, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 73648, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76212, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76214, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76341, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76343, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76346, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76348, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76357, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76359, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76749, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76751, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76757, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76759, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76766, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76768, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76875, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76877, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76975, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76977, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76985, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76986, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76989, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 76991, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77004, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77006, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77009, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77011, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77014, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77016, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77018, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77020, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77024, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77026, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77029, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77031, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77036, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77038, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77041, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(558690, 77043, 0, 0, 0, 1, 1, 1, 1, 'Alizabal'),
(552650, 77207, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77208, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77209, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77210, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77211, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77212, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77214, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77228, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77229, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77230, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77231, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77232, 0, 1, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77261, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77262, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77263, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77265, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77266, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77267, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77268, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77269, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77270, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552650, 77271, 0, 0, 0, 1, 1, 1, 1, 'Morchok (normal)'),
(552651, 77999, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78000, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78001, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78002, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78003, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78361, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78362, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78363, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78364, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78365, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78366, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78367, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78368, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78370, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78371, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78372, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78373, 0, 0, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78489, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78490, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78491, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78492, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(552651, 78493, 0, 1, 0, 1, 1, 1, 1, 'Morchok (heroic)'),
(297110, 55249, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55250, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55251, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55252, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55253, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55254, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55255, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55256, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55258, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)'),
(297110, 55259, 0, 0, 0, 1, 1, 1, 1, 'Neptulon''s Cache (normal)');

DELETE FROM `creature_loot_template` WHERE `Entry` IN (43324, 50131, 50132, 50133, 52363, 54229, 55869, 57270, 55265, 57409, 57771, 57772, 53773);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(43324, 64314, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall'),
(43324, 64315, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall'),
(43324, 64316, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall'),
(43324, 433240, 433240, 100, 0, 1, 0, 2, 2, 'Cho''gall'),
(50131, 64314, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (1)'),
(50131, 64315, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (1)'),
(50131, 64316, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (1)'),
(50131, 433240, 433240, 100, 0, 1, 0, 5, 5, 'Cho''gall (1)'),
(50132, 65087, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (2)'),
(50132, 65088, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (2)'),
(50132, 65089, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (2)'),
(50132, 433241, 433241, 100, 0, 1, 0, 2, 2, 'Cho''gall (2)'),
(50133, 65087, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (3)'),
(50133, 65088, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (3)'),
(50133, 65089, 0, 0, 0, 1, 1, 1, 1, 'Cho''gall (3)'),
(50133, 433241, 433241, 100, 0, 1, 0, 5, 5, 'Cho''gall (3)'),
(52363, 523630, 523630, 100, 0, 1, 0, 2, 2, 'Occu''thar'),
(54229, 523630, 523630, 100, 0, 1, 0, 6, 6, 'Occu''thar (1)'),
(55869, 558690, 558690, 100, 0, 1, 0, 2, 2, 'Alizabal'),
(57270, 558690, 558690, 100, 0, 1, 0, 6, 6, 'Alizabal (1)'),
(55265, 552650, 552650, 100, 0, 1, 0, 2, 2, 'Morchok'),
(55265, 71998, 0, 75, 0, 1, 0, 1, 1, 'Morchok'),
(55265, 77952, 0, 80, 0, 1, 0, 1, 1, 'Morchok'),
(57409, 552650, 552650, 100, 0, 1, 0, 5, 5, 'Morchok (1)'),
(57409, 71998, 0, 75, 0, 1, 0, 1, 1, 'Morchok (1)'),
(57409, 77952, 0, 80, 0, 1, 0, 1, 1, 'Morchok (1)'),
(57771, 552651, 552651, 100, 0, 1, 0, 2, 2, 'Morchok (2)'),
(57771, 71998, 0, 75, 0, 1, 0, 1, 1, 'Morchok (2)'),
(57771, 77952, 0, 80, 0, 1, 0, 1, 1, 'Morchok (2)'),
(57772, 552651, 552651, 100, 0, 1, 0, 5, 5, 'Morchok (3)'),
(57772, 71998, 0, 75, 0, 1, 0, 1, 1, 'Morchok (3)'),
(57772, 77952, 0, 80, 0, 1, 0, 1, 1, 'Morchok (3)'),
(53773, 69237, 0, 45, 0, 1, 0, 1, 2, 'Lord Rhyolith (1)'),
(53773, 525580, 525580, 100, 0, 1, 0, 5, 5, 'Lord Rhyolith (1)');

UPDATE `creature_template` SET `lootid` = `entry` WHERE `entry` IN (50131, 50132, 50133, 53773, 54229, 57270, 57409, 57771, 57772);
UPDATE `gameobject_loot_template` SET `Item` = 297110, `Reference` = 297110 WHERE `Entry` = 29711 AND `Reference` = 448190;

-- Bosses that rolled every item on its own (0 to several items per kill) and normal bosses that also dropped the heroic items
DELETE FROM `creature_loot_template` WHERE `Entry` = 39425 AND `Item` IN (56407, 56408, 56409, 56410, 56411);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39425 AND `Item` IN (55886, 55887, 55888, 55889, 55890); -- Temple Guardian Anhuur
DELETE FROM `creature_loot_template` WHERE `Entry` = 39428 AND `Item` IN (56422, 56423, 56424, 56425, 56426);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39428 AND `Item` IN (56093, 56094, 56095, 56096, 56097); -- Earthrager Ptah
DELETE FROM `creature_loot_template` WHERE `Entry` = 39587 AND `Item` IN (56412, 56413, 56414, 56415, 56416);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39587 AND `Item` IN (55992, 55993, 55994, 55995, 55996); -- Isiset
DELETE FROM `creature_loot_template` WHERE `Entry` = 39731 AND `Item` IN (56417, 56418, 56419, 56421);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39731 AND `Item` IN (55997, 55998, 55999, 56000); -- Ammunae
DELETE FROM `creature_loot_template` WHERE `Entry` = 39732 AND `Item` IN (57871, 57872, 57873, 57874, 57875);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39732 AND `Item` IN (57861, 57862, 57863, 57864, 57865); -- Setesh
DELETE FROM `creature_loot_template` WHERE `Entry` = 39788 AND `Item` IN (57866, 57867, 57868, 57869, 57870);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 39788 AND `Item` IN (57855, 57856, 57857, 57858, 57860); -- Anraphet
DELETE FROM `creature_loot_template` WHERE `Entry` = 40788 AND `Item` IN (56276, 56277, 56278, 56280);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 40788 AND `Item` IN (55229, 55235, 55236, 55237); -- Mindbender Ghur''sha
DELETE FROM `creature_loot_template` WHERE `Entry` = 43873 AND `Item` IN (56361, 56362, 56363, 56364, 56365);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 43873 AND `Item` IN (55835, 55838, 55839, 55840, 55841); -- Altairus
DELETE FROM `creature_loot_template` WHERE `Entry` = 43875 AND `Item` IN (56366, 56367, 56368, 56369, 56370, 56371, 56373, 56374, 56375, 56376);
DELETE FROM `creature_loot_template` WHERE `Entry` = 43878 AND `Item` IN (56356, 56357, 56358, 56359, 56360);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 43878 AND `Item` IN (55830, 55831, 55832, 55833, 55834); -- Grand Vizier Ertan
DELETE FROM `creature_loot_template` WHERE `Entry` = 46963 AND `Item` IN (63450, 63452, 63453, 63454, 63455);
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 46963 AND `Item` IN (1292, 3230, 6341, 6642); -- Lord Walden
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50005 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150); -- Poseidus
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50009 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67138, 67139, 67140, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 69843); -- Mobus
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50056 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150, 69842); -- Garr
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50061 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150, 69876); -- Xariona
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50063 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150, 69877); -- Akma''hat
UPDATE `creature_loot_template` SET `Chance` = 0, `GroupId` = 1 WHERE `Entry` = 50089 AND `Item` IN (67129, 67130, 67131, 67132, 67133, 67134, 67135, 67136, 67137, 67138, 67139, 67140, 67141, 67142, 67143, 67144, 67145, 67146, 67147, 67148, 67149, 67150, 69844); -- Julak-Doom

DELETE FROM `reference_loot_template` WHERE `Entry` = 438750;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(438750, 55842, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55844, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55845, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55846, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55847, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55848, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55849, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55850, 0, 0, 0, 1, 1, 1, 1, 'Asaad'),
(438750, 55851, 0, 0, 0, 1, 1, 1, 1, 'Asaad');
DELETE FROM `creature_loot_template` WHERE `Entry` = 43875 AND `Item` IN (438750, 55842, 55844, 55845, 55846, 55847, 55848, 55849, 55850, 55851);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(43875, 438750, 438750, 100, 0, 1, 0, 2, 2, 'Asaad');

DELETE FROM `reference_loot_template` WHERE `Entry` = 522580;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(522580, 69630, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek'),
(522580, 69631, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek'),
(522580, 69632, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek'),
(522580, 69633, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek'),
(522580, 69634, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek'),
(522580, 69635, 0, 0, 0, 1, 1, 1, 1, 'Gri''lek');
DELETE FROM `creature_loot_template` WHERE `Entry` = 52258 AND `Item` IN (522580, 69630, 69631, 69632, 69633, 69634, 69635);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52258, 522580, 522580, 100, 0, 1, 0, 2, 2, 'Gri''lek');

DELETE FROM `reference_loot_template` WHERE `Entry` = 522690;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(522690, 69630, 0, 0, 0, 1, 1, 1, 1, 'Renataki'),
(522690, 69631, 0, 0, 0, 1, 1, 1, 1, 'Renataki'),
(522690, 69632, 0, 0, 0, 1, 1, 1, 1, 'Renataki'),
(522690, 69633, 0, 0, 0, 1, 1, 1, 1, 'Renataki'),
(522690, 69638, 0, 0, 0, 1, 1, 1, 1, 'Renataki'),
(522690, 69639, 0, 0, 0, 1, 1, 1, 1, 'Renataki');
DELETE FROM `creature_loot_template` WHERE `Entry` = 52269 AND `Item` IN (522690, 69630, 69631, 69632, 69633, 69638, 69639);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52269, 522690, 522690, 100, 0, 1, 0, 2, 2, 'Renataki');

DELETE FROM `reference_loot_template` WHERE `Entry` = 522710;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(522710, 69630, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah'),
(522710, 69631, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah'),
(522710, 69632, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah'),
(522710, 69633, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah'),
(522710, 69636, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah'),
(522710, 69637, 0, 0, 0, 1, 1, 1, 1, 'Hazza''rah');
DELETE FROM `creature_loot_template` WHERE `Entry` = 52271 AND `Item` IN (522710, 69630, 69631, 69632, 69633, 69636, 69637);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52271, 522710, 522710, 100, 0, 1, 0, 2, 2, 'Hazza''rah');

DELETE FROM `reference_loot_template` WHERE `Entry` = 522860;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(522860, 69630, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay'),
(522860, 69631, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay'),
(522860, 69632, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay'),
(522860, 69633, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay'),
(522860, 69640, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay'),
(522860, 69641, 0, 0, 0, 1, 1, 1, 1, 'Wushoolay');
DELETE FROM `creature_loot_template` WHERE `Entry` = 52286 AND `Item` IN (522860, 69630, 69631, 69632, 69633, 69640, 69641);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52286, 522860, 522860, 100, 0, 1, 0, 2, 2, 'Wushoolay');

DELETE FROM `reference_loot_template` WHERE `Entry` = 541230;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(541230, 72798, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72799, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72800, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72801, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72802, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72803, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72804, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72805, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72806, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72810, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas'),
(541230, 72811, 0, 0, 0, 1, 1, 1, 1, 'Echo of Sylvanas');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54123 AND `Item` IN (541230, 72798, 72799, 72800, 72801, 72802, 72803, 72804, 72805, 72806, 72810, 72811);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54123, 541230, 541230, 100, 0, 1, 0, 2, 2, 'Echo of Sylvanas');

DELETE FROM `reference_loot_template` WHERE `Entry` = 544310;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(544310, 72798, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72799, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72800, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72801, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72802, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72803, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72804, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72805, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72806, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72814, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine'),
(544310, 72815, 0, 0, 0, 1, 1, 1, 1, 'Echo of Baine');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54431 AND `Item` IN (544310, 72798, 72799, 72800, 72801, 72802, 72803, 72804, 72805, 72806, 72814, 72815);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54431, 544310, 544310, 100, 0, 1, 0, 2, 2, 'Echo of Baine');

DELETE FROM `reference_loot_template` WHERE `Entry` = 544320;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(544320, 72816, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72817, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72818, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72819, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72820, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72821, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72822, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72823, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72824, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72825, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72826, 0, 0, 0, 1, 1, 1, 1, 'Murozond'),
(544320, 72897, 0, 0, 0, 1, 1, 1, 1, 'Murozond');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54432 AND `Item` IN (544320, 72816, 72817, 72818, 72819, 72820, 72821, 72822, 72823, 72824, 72825, 72826, 72897);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54432, 544320, 544320, 100, 0, 1, 0, 3, 3, 'Murozond');

DELETE FROM `reference_loot_template` WHERE `Entry` = 545440;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(545440, 72798, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72799, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72800, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72801, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72802, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72803, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72804, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72805, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72806, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72812, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande'),
(545440, 72813, 0, 0, 0, 1, 1, 1, 1, 'Echo of Tyrande');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54544 AND `Item` IN (545440, 72798, 72799, 72800, 72801, 72802, 72803, 72804, 72805, 72806, 72812, 72813);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54544, 545440, 545440, 100, 0, 1, 0, 2, 2, 'Echo of Tyrande');

DELETE FROM `reference_loot_template` WHERE `Entry` = 545900;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(545900, 72849, 0, 0, 0, 1, 1, 1, 1, 'Arcurion'),
(545900, 72850, 0, 0, 0, 1, 1, 1, 1, 'Arcurion'),
(545900, 72851, 0, 0, 0, 1, 1, 1, 1, 'Arcurion'),
(545900, 72853, 0, 0, 0, 1, 1, 1, 1, 'Arcurion'),
(545900, 72854, 0, 0, 0, 1, 1, 1, 1, 'Arcurion'),
(545900, 76150, 0, 0, 0, 1, 1, 1, 1, 'Arcurion');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54590 AND `Item` IN (545900, 72849, 72850, 72851, 72853, 72854, 76150);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54590, 545900, 545900, 100, 0, 1, 0, 2, 2, 'Arcurion');

DELETE FROM `reference_loot_template` WHERE `Entry` = 548530;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(548530, 72833, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara'),
(548530, 72834, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara'),
(548530, 72835, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara'),
(548530, 72836, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara'),
(548530, 72837, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara'),
(548530, 72838, 0, 0, 0, 1, 1, 1, 1, 'Queen Azshara');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54853 AND `Item` IN (548530, 72833, 72834, 72835, 72836, 72837, 72838);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54853, 548530, 548530, 100, 0, 1, 0, 2, 2, 'Queen Azshara');

DELETE FROM `reference_loot_template` WHERE `Entry` = 549380;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(549380, 72861, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72862, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72863, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72864, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72865, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72866, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72867, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72868, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72869, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72870, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72900, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus'),
(549380, 72901, 0, 0, 0, 1, 1, 1, 1, 'Archbishop Benedictus');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54938 AND `Item` IN (549380, 72861, 72862, 72863, 72864, 72865, 72866, 72867, 72868, 72869, 72870, 72900, 72901);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54938, 549380, 549380, 100, 0, 1, 0, 4, 4, 'Archbishop Benedictus');

DELETE FROM `reference_loot_template` WHERE `Entry` = 549680;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(549680, 72855, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer'),
(549680, 72856, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer'),
(549680, 72857, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer'),
(549680, 72859, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer'),
(549680, 72860, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer'),
(549680, 76151, 0, 0, 0, 1, 1, 1, 1, 'Asira Dawnslayer');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54968 AND `Item` IN (549680, 72855, 72856, 72857, 72859, 72860, 76151);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54968, 549680, 549680, 100, 0, 1, 0, 2, 2, 'Asira Dawnslayer');

DELETE FROM `reference_loot_template` WHERE `Entry` = 549690;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(549690, 72839, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72840, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72841, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72842, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72843, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72844, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72845, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72846, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72847, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72848, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72898, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth'),
(549690, 72899, 0, 0, 0, 1, 1, 1, 1, 'Mannoroth');
DELETE FROM `creature_loot_template` WHERE `Entry` = 54969 AND `Item` IN (549690, 72839, 72840, 72841, 72842, 72843, 72844, 72845, 72846, 72847, 72848, 72898, 72899);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(54969, 549690, 549690, 100, 0, 1, 0, 3, 3, 'Mannoroth');

DELETE FROM `reference_loot_template` WHERE `Entry` = 550850;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(550850, 72827, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn'),
(550850, 72828, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn'),
(550850, 72829, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn'),
(550850, 72830, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn'),
(550850, 72831, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn'),
(550850, 72832, 0, 0, 0, 1, 1, 1, 1, 'Peroth''arn');
DELETE FROM `creature_loot_template` WHERE `Entry` = 55085 AND `Item` IN (550850, 72827, 72828, 72829, 72830, 72831, 72832);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(55085, 550850, 550850, 100, 0, 1, 0, 2, 2, 'Peroth''arn');

-- Mindbender Ghur'sha (1) had no loot
DELETE FROM `creature_loot_template` WHERE `Entry` = 49082;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(49082, 56278, 0, 0, 0, 1, 1, 1, 1, 'Mindbender Ghur''sha (1)'),
(49082, 56277, 0, 0, 0, 1, 1, 1, 1, 'Mindbender Ghur''sha (1)'),
(49082, 56276, 0, 0, 0, 1, 1, 1, 1, 'Mindbender Ghur''sha (1)'),
(49082, 56280, 0, 0, 0, 1, 1, 1, 1, 'Mindbender Ghur''sha (1)');
UPDATE `creature_template` SET `lootid` = 49082 WHERE `entry` = 49082;

-- Heart of Wind (Al'Akir): the 10 heroic and 25 normal chests had each other's loot
UPDATE `gameobject_template` SET `Data1` = 36330 WHERE `entry` = 207893;
UPDATE `gameobject_template` SET `Data1` = 35880 WHERE `entry` = 207892;

-- Ulduar: Rare Cache of Winter (Hodir defeated within 3 minutes) was never spawned
DELETE FROM `gameobject` WHERE `guid` IN (239801, 239802);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(239801, 194200, 603, 4273, 4273, 1, 0, 1, 169, 0, -1, 1972.9, -200.4, 432.687, -0.90757, 0, 0, -0.438371, 0.898794, -604800, 255, 1, '', 0),
(239802, 194201, 603, 4273, 4273, 2, 0, 1, 169, 0, -1, 1972.9, -200.4, 432.687, -0.90757, 0, 0, -0.438371, 0.898794, -604800, 255, 1, '', 0);
