-- Firelands: the floor of Alysrazor's arena and the platform of Ragnaros have no navigation mesh
DELETE FROM `disables` WHERE `sourceType`=7 AND `entry`=720;
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(7, 720, 0, '', '', 'Disable mmaps - Firelands');
