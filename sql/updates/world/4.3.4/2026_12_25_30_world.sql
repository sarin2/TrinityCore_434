-- Tol Barad: add the missing battle announcements (bases, win/loss, preparations)
-- DEBUG Announcer (43679): groups 7 to 26 as listed in BattlefieldTB.h, groups 1 to 6 (spires) are in 2026_12_25_29_world.sql
-- Texts from broadcast_text, type and range as for the spires and in Wintergrasp (15214)
-- Group 23 (vehicle warning) is defined in BattlefieldTB.h, but no script sends it yet
DELETE FROM `creature_text` WHERE `CreatureID`=43679 AND `GroupID` BETWEEN 7 AND 26;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(43679, 7, 0, 'The Alliance has gained control of the Ironclad Garrison!', 41, 0, 100, 0, 0, 0, 45463, 2, 'Tol Barad - Ironclad Garrison gained by the Alliance'),
(43679, 8, 0, 'The Alliance has lost control of the Ironclad Garrison!', 41, 0, 100, 0, 0, 0, 45462, 2, 'Tol Barad - Ironclad Garrison lost by the Alliance'),
(43679, 9, 0, 'The Horde has taken the Ironclad Garrison!', 41, 0, 100, 0, 0, 0, 45464, 2, 'Tol Barad - Ironclad Garrison gained by the Horde'),
(43679, 10, 0, 'The Horde has lost the Ironclad Garrison!', 41, 0, 100, 0, 0, 0, 45465, 2, 'Tol Barad - Ironclad Garrison lost by the Horde'),
(43679, 11, 0, 'The Alliance has gained control of Warden\'s Vigil!', 41, 0, 100, 0, 0, 0, 45471, 2, 'Tol Barad - Warden\'s Vigil gained by the Alliance'),
(43679, 12, 0, 'The Alliance has lost control of Warden\'s Vigil!', 41, 0, 100, 0, 0, 0, 45470, 2, 'Tol Barad - Warden\'s Vigil lost by the Alliance'),
(43679, 13, 0, 'The Horde has taken Warden\'s Vigil!', 41, 0, 100, 0, 0, 0, 45472, 2, 'Tol Barad - Warden\'s Vigil gained by the Horde'),
(43679, 14, 0, 'The Horde has lost Warden\'s Vigil!', 41, 0, 100, 0, 0, 0, 45473, 2, 'Tol Barad - Warden\'s Vigil lost by the Horde'),
(43679, 15, 0, 'The Alliance has gained control of the Slagworks!', 41, 0, 100, 0, 0, 0, 45467, 2, 'Tol Barad - Slagworks gained by the Alliance'),
(43679, 16, 0, 'The Alliance has lost control of the Slagworks!', 41, 0, 100, 0, 0, 0, 45466, 2, 'Tol Barad - Slagworks lost by the Alliance'),
(43679, 17, 0, 'The Horde has taken the Slagworks!', 41, 0, 100, 0, 0, 0, 45468, 2, 'Tol Barad - Slagworks gained by the Horde'),
(43679, 18, 0, 'The Horde has lost the Slagworks!', 41, 0, 100, 0, 0, 0, 45469, 2, 'Tol Barad - Slagworks lost by the Horde'),
(43679, 19, 0, 'The Alliance has successfully defended Tol Barad!', 41, 0, 100, 0, 0, 0, 45174, 2, 'Tol Barad - defended by the Alliance'),
(43679, 20, 0, 'The Horde has successfully defended Tol Barad!', 41, 0, 100, 0, 0, 0, 45188, 2, 'Tol Barad - defended by the Horde'),
(43679, 21, 0, 'The Alliance has successfully taken Tol Barad!', 41, 0, 100, 0, 0, 0, 45189, 2, 'Tol Barad - captured by the Alliance'),
(43679, 22, 0, 'The Horde has successfully taken Tol Barad!', 41, 0, 100, 0, 0, 0, 45190, 2, 'Tol Barad - captured by the Horde'),
(43679, 23, 0, 'Warning: This vehicle is not permitted to operate outside of Tol Barad. Turn back now.', 41, 0, 100, 0, 0, 0, 45526, 2, 'Tol Barad - vehicle outside of the battlefield'),
(43679, 24, 0, 'Preparations for Tol Barad will begin in 5 minutes!', 41, 0, 100, 0, 0, 0, 50887, 2, 'Tol Barad - preparations in 5 minutes'),
(43679, 25, 0, 'Preparations for Tol Barad will begin in 2 minutes!', 41, 0, 100, 0, 0, 0, 50888, 2, 'Tol Barad - preparations in 2 minutes'),
(43679, 26, 0, 'Preparations for Tol Barad will begin in 1 minute!', 41, 0, 100, 0, 0, 0, 50889, 2, 'Tol Barad - preparations in 1 minute');
