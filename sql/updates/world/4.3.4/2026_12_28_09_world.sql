-- Dragon Soul: Madness of Deathwing and the temple

-- Position of the Blistering Tentacles on the limbs of Deathwing. The server put all of them into the origin of the limb, which is up to 34 yards away from the place
-- where the client shows them, so nobody could reach them. Taken from the attachments of the client models (scale 6 and 10) and VehicleSeat.dbc
DELETE FROM `vehicle_seat_addon` WHERE `SeatEntry` IN (10430,10431,10432,10433,10434,10435,10436,10437,10438,10439,10440,10441,10691,10692,10693,10694,10695,10696);
INSERT INTO `vehicle_seat_addon` (`SeatEntry`, `SeatOffsetX`, `SeatOffsetY`, `SeatOffsetZ`) VALUES
(10430, 1.08, -1.04, -6.29),
(10431, 1.98, 0.76, -7.38),
(10432, -2.02, -3.74, -7),
(10433, -3.97, -3.74, -6.31),
(10434, -2.06, 3.46, -7.5),
(10435, -0.31, -1.95, -10.19),
(10436, 28.06, -10.8, 5.9),
(10437, 23.39, 10.64, 2.97),
(10438, 24.84, 12.15, 4.28),
(10439, 32.32, -8.3, 3.66),
(10440, 31.26, -8.79, 6.61),
(10441, 32.32, -8.3, 3.66),
(10691, 22.06, -9.3, 6.87),
(10692, 28.63, 12.14, 4.89),
(10693, 31.34, 7.14, 2.61),
(10694, 23.86, -11.3, 6.58),
(10695, 16.55, -7.3, 7.03),
(10696, 25.44, 5.89, 4.18);

-- The Elementium Bolt leaves the mouth of Deathwing
UPDATE `vehicle_seat_addon` SET `SeatOffsetX`=53.03, `SeatOffsetY`=-4.52, `SeatOffsetZ`=148.66 WHERE `SeatEntry`=10472;

-- Lifebinder Resurrection: the Crimson Lifebinder resurrects Tyrygosa and the vendors of the temple
DELETE FROM `spell_script_names` WHERE `spell_id`=109655;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(109655, 'spell_dragon_soul_lifebinder_resurrection');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=109655;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `Comment`) VALUES
(13, 1, 109655, 0, 0, 31, 0, 3, 58036, 0, 'Lifebinder Resurrection - Target Demestrasz'),
(13, 1, 109655, 0, 0, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Demestrasz lies dead'),
(13, 1, 109655, 0, 1, 31, 0, 3, 57682, 0, 'Lifebinder Resurrection - Target Tyrygosa'),
(13, 1, 109655, 0, 1, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Tyrygosa lies dead'),
(13, 1, 109655, 0, 2, 31, 0, 3, 27943, 0, 'Lifebinder Resurrection - Target Dalormi'),
(13, 1, 109655, 0, 2, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Dalormi lies dead'),
(13, 1, 109655, 0, 3, 31, 0, 3, 27940, 0, 'Lifebinder Resurrection - Target Lethecus'),
(13, 1, 109655, 0, 3, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Lethecus lies dead'),
(13, 1, 109655, 0, 4, 31, 0, 3, 27938, 0, 'Lifebinder Resurrection - Target Trizormu'),
(13, 1, 109655, 0, 4, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Trizormu lies dead'),
(13, 1, 109655, 0, 5, 31, 0, 3, 27935, 0, 'Lifebinder Resurrection - Target Ferithos'),
(13, 1, 109655, 0, 5, 42, 0, 0, 7, 0, 'Lifebinder Resurrection - Target Ferithos lies dead');
