-- Omor the Unscarred: emote of his Demonic Shield
DELETE FROM `creature_text` WHERE `CreatureID`=17308 AND `GroupID`=6;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17308, 6, 0, '%s grins malevolently.', 16, 0, 100, 0, 0, 0, 0, 14756, 0, 'Omor the Unscarred - Demonic Shield');

-- Hellfire Ramparts: the chest of Vazruden and Nazan appears after the fight
UPDATE `gameobject` SET `spawntimesecs`=-7200 WHERE `guid` IN (20496, 20499) AND `id` IN (185168, 185169);

-- Bonechewer Destroyer: the loss of threat belongs to normal mode only (patch 2.1.0)
UPDATE `smart_scripts` SET `event_flags`=514 WHERE `entryorguid`=17271 AND `source_type`=0 AND `id`=3;

-- Hellfire Ramparts: a patrolling Bonechewer Ravener tells a Bleeding Hollow Darkcaster to watch the ramparts (once, when players are near; the pair is an estimate)
DELETE FROM `creature_text` WHERE `CreatureID` IN (17264, 17269) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17264, 0, 0, 'You there!  Keep a close watch on these ramparts, intruders could approach at any time!', 14, 0, 100, 0, 0, 0, 0, 13695, 0, 'Bonechewer Ravener - on patrol'),
(17269, 0, 0, 'Yes sir!  I will not fail the Fel Horde!', 14, 0, 100, 0, 0, 0, 0, 13989, 0, 'Bleeding Hollow Darkcaster - answer to the patrol');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-202625 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-202625, 0, 0, 0, 25, 0, 100, 1, 0, 0, 0, 0, 0, 11, 18950, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bonechewer Ravener - On Reset - Cast ''Invisibility and Stealth Detection'' (No Repeat)'),
(-202625, 0, 1, 0, 0, 0, 100, 6, 8000, 12000, 20000, 25000, 0, 11, 30621, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Bonechewer Ravener - In Combat - Cast ''Kidney Shot'''),
(-202625, 0, 2, 0, 37, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bonechewer Ravener - On AI Init - Set Phase 1'),
(-202625, 0, 3, 0, 34, 1, 100, 0, 2, 5, 0, 0, 0, 1, 0, 5000, 0, 0, 0, 0, 21, 100, 0, 0, 0, 0, 0, 0, 'Bonechewer Ravener - On Reached Point 6 of the Patrol - Say Line 0 (Phase 1)'),
(-202625, 0, 4, 5, 52, 1, 100, 0, 0, 17264, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 10, 202635, 17269, 0, 0, 0, 0, 0, 'Bonechewer Ravener - On Text 0 Over - Say Line 0 (Bleeding Hollow Darkcaster) (Phase 1)'),
(-202625, 0, 5, 0, 61, 1, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bonechewer Ravener - On Text 0 Over - Set Phase 2 (Phase 1)');

-- The Blood Furnace: Broggok speaks at the lever, each Shadowmoon Channeler has the lines of the pull
DELETE FROM `creature_text` WHERE (`CreatureID`=17380 AND `GroupID`=1) OR (`CreatureID`=17653 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17380, 1, 0, 'Kill them!', 14, 0, 100, 0, 0, 0, 0, 15115, 0, 'Broggok - lever used'),
(17653, 0, 0, 'You mustn''t let him loose!', 14, 0, 100, 0, 0, 10166, 0, 17673, 0, 'Shadowmoon Channeler - aggro'),
(17653, 0, 1, 'Ignorant whelps!', 14, 0, 100, 0, 0, 10167, 0, 17674, 0, 'Shadowmoon Channeler - aggro'),
(17653, 0, 2, 'You fools! He''ll kill us all!', 14, 0, 100, 0, 0, 10168, 0, 17675, 0, 'Shadowmoon Channeler - aggro');

-- The Blood Furnace, cells of Broggok's room in the order of the event (normal: three orcs each, waves 2 and 3 are an estimate):
-- 1 back left 3 Nascent; 2 back right, heroic 2 Nascent and 1 Neophyte; 3 front left, heroic 3 Nascent and 1 Neophyte; 4 front right, heroic 1 Nascent and 3 Neophytes
DELETE FROM `creature` WHERE `id`=17398 AND `map`=542 AND `guid` IN (138130, 138137, 138138, 138139, 138140, 138142);
UPDATE `creature` SET `spawnMask`=1 WHERE `id`=17398 AND `map`=542 AND `guid` IN (138133, 138134, 138135);
DELETE FROM `creature` WHERE `guid` BETWEEN 415000 AND 415004;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(415000, 17429, 542, 3713, 3713, 2, 0, 1, 169, 0, -1, 0, 0, 409.226, 83.2983, 9.65786, 0.141552, 7200, 0, 0, 1, 0, 0),
(415001, 17429, 542, 3713, 3713, 2, 0, 1, 169, 0, -1, 0, 0, 503.042, 114.321, 9.65788, 3.14963, 7200, 0, 0, 1, 0, 0),
(415002, 17429, 542, 3713, 3713, 2, 0, 1, 169, 0, -1, 0, 0, 412.081, 112.626, 9.65613, 6.1865, 7200, 0, 0, 1, 0, 0),
(415003, 17429, 542, 3713, 3713, 2, 0, 1, 169, 0, -1, 0, 0, 412.462, 116.555, 9.65317, 6.1865, 7200, 0, 0, 1, 0, 0),
(415004, 17429, 542, 3713, 3713, 2, 0, 1, 169, 0, -1, 0, 0, 409.699, 113.048, 9.65731, 0.0185067, 7200, 0, 0, 1, 0, 0);

-- The Shattered Halls: Grand Warlock Nethekurse torments the converts, one group per torment
DELETE FROM `creature_text` WHERE (`CreatureID`=16807 AND `GroupID` IN (3, 7, 8)) OR `CreatureID`=17083;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16807, 3, 0, 'Beg for your pitiful life!', 14, 0, 100, 0, 0, 10259, 0, 14130, 0, 'Grand Warlock Nethekurse - torment, Lesser Shadow Fissure'),
(16807, 7, 0, 'Run, coward, run!', 14, 0, 100, 0, 0, 10260, 0, 14132, 0, 'Grand Warlock Nethekurse - torment, Death Coil'),
(16807, 8, 0, 'Your pain amuses me!', 14, 0, 100, 0, 0, 10261, 0, 14148, 0, 'Grand Warlock Nethekurse - torment, Shadow Sear'),
(17083, 0, 0, 'It hurt!', 14, 1, 100, 18, 0, 0, 0, 14140, 0, 'Fel Orc Convert - after a Death Coil'),
(17083, 0, 1, 'Aahhh!', 14, 1, 100, 18, 0, 0, 0, 14141, 0, 'Fel Orc Convert - after a Death Coil'),
(17083, 0, 2, 'No more scary!', 14, 1, 100, 18, 0, 0, 0, 14142, 0, 'Fel Orc Convert - after a Death Coil'),
(17083, 0, 3, 'Mommy!', 14, 1, 100, 18, 0, 0, 0, 14143, 0, 'Fel Orc Convert - after a Death Coil'),
(17083, 0, 4, 'No more!', 14, 1, 100, 18, 0, 0, 0, 14144, 0, 'Fel Orc Convert - after a Death Coil'),
(17083, 1, 0, 'Gakarah ma!', 12, 0, 100, 0, 0, 0, 0, 16354, 0, 'Fel Orc Convert - aggro'),
(17083, 2, 0, 'Pain!', 14, 1, 100, 18, 0, 0, 0, 14149, 0, 'Fel Orc Convert - after a Shadow Sear'),
(17083, 2, 1, 'It hurts!', 14, 1, 100, 18, 0, 0, 0, 14150, 0, 'Fel Orc Convert - after a Shadow Sear'),
(17083, 2, 2, 'Graaagggh!!', 14, 1, 100, 18, 0, 0, 0, 14151, 0, 'Fel Orc Convert - after a Shadow Sear'),
(17083, 2, 3, 'No more!!', 14, 1, 100, 18, 0, 0, 0, 14152, 0, 'Fel Orc Convert - after a Shadow Sear');

-- Shadow Sear only reaches the converts
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=30735;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 30735, 0, 0, 31, 0, 3, 17083, 0, 0, 0, 0, '', 'Shadow Sear - targets Fel Orc Convert');

-- The Shattered Halls, Gauntlet of Flame: the scout, the order of the Blood Guard (normal) or Porung (heroic) and the line of an archer
UPDATE `creature_template` SET `ScriptName`='npc_shattered_hand_scout' WHERE `entry`=17693;
DELETE FROM `creature_text` WHERE `CreatureID` IN (17427, 17461, 17693, 20923);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(17427, 0, 0, 'The blood is our power!', 12, 0, 100, 0, 0, 0, 0, 16700, 0, 'Shattered Hand Archer - aggro'),
(17693, 0, 0, 'Invaders have breached the defenses!', 14, 0, 100, 0, 0, 0, 0, 14309, 0, 'Shattered Hand Scout - alarm'),
(17461, 0, 0, 'Archers, form ranks! On my mark!', 14, 0, 100, 0, 0, 0, 0, 14310, 0, 'Shattered Hand Blood Guard - order to the archers'),
(17461, 1, 0, 'Ready!', 14, 0, 100, 0, 0, 0, 0, 14311, 0, 'Shattered Hand Blood Guard - order to the archers'),
(17461, 2, 0, 'Aim!', 14, 0, 100, 0, 0, 0, 0, 17910, 0, 'Shattered Hand Blood Guard - order to the archers'),
(17461, 3, 0, 'Fire!', 14, 0, 100, 0, 0, 0, 0, 17911, 0, 'Shattered Hand Blood Guard - order to the archers'),
(20923, 0, 0, 'Archers, form ranks! On my mark!', 14, 0, 100, 0, 0, 0, 0, 14310, 0, 'Blood Guard Porung - order to the archers'),
(20923, 1, 0, 'Ready!', 14, 0, 100, 0, 0, 0, 0, 14311, 0, 'Blood Guard Porung - order to the archers'),
(20923, 2, 0, 'Aim!', 14, 0, 100, 0, 0, 0, 0, 17910, 0, 'Blood Guard Porung - order to the archers'),
(20923, 3, 0, 'Fire!', 14, 0, 100, 0, 0, 0, 0, 17911, 0, 'Blood Guard Porung - order to the archers');

DELETE FROM `smart_scripts` WHERE `entryorguid`=17427 AND `source_type`=0 AND `id`=22;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(17427, 0, 22, 0, 4, 0, 50, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Shattered Hand Archer - On Aggro - Say Line 0');

DELETE FROM `spell_script_names` WHERE `ScriptName`='spell_shattered_halls_shoot_flame_arrow';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(30952, 'spell_shattered_halls_shoot_flame_arrow');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=30952;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 30952, 0, 0, 31, 0, 3, 17687, 0, 0, 0, 0, '', 'Shoot Flame Arrow - targets Flame Arrow');

-- Blood Guard only in normal mode (heroic has Porung), two archers in one line with him, the scout behind the first barricade (estimate) and the places of the flame arrows (estimate)
UPDATE `creature` SET `spawnMask`=1 WHERE `guid`=62921 AND `id`=17461;
UPDATE `creature` SET `position_x`=513.2, `position_y`=311.4 WHERE `guid`=62871 AND `id`=17427;
UPDATE `creature` SET `position_x`=513.2, `position_y`=320.4 WHERE `guid`=62872 AND `id`=17427;
DELETE FROM `creature` WHERE `guid`=62873 AND `id`=17427;
DELETE FROM `creature` WHERE `guid` BETWEEN 415010 AND 415034;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(415010, 17693, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 346, 316, 1.92, 3.14159, 7200, 0, 0, 1, 0, 0),
(415011, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 310, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415012, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 318, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415013, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 326, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415014, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 334, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415015, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 342, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415016, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 350, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415017, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 358, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415018, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 366, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415019, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 374, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415020, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 382, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415021, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 390, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415022, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 398, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415023, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 406, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415024, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 414, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415025, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 422, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415026, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 430, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415027, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 438, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415028, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 446, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415029, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 454, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415030, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 462, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415031, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 470, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415032, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 478, 312.5, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415033, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 486, 320, 1.95, 0, 7200, 0, 0, 1, 0, 0),
(415034, 17687, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 494, 316, 1.95, 0, 7200, 0, 0, 1, 0, 0);

-- The fires now come from the arrows
DELETE FROM `gameobject` WHERE `id`=181915 AND `guid` IN (4713, 4719, 4720, 4752);

-- The Shattered Halls: Warbringer O'mrogg roars at the combination of Fear and Burning Maul
DELETE FROM `creature_text` WHERE `CreatureID`=16809 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16809, 2, 0, '%s roars!', 16, 0, 100, 0, 0, 0, 0, 14029, 0, 'Warbringer O''mrogg - Fear and Burning Maul');

-- The Shattered Halls: Warchief Kargath Bladefist leaves his arena
DELETE FROM `creature_text` WHERE `CreatureID`=16808 AND `GroupID`=5;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16808, 5, 0, 'Cowards! You''ll never draw me into the shadows!', 14, 0, 100, 0, 0, 0, 0, 18367, 0, 'Warchief Kargath Bladefist - reset outside of the arena');

-- The Shattered Halls: Legionnaire with the lines for his companions
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_shattered_hand_legionnaire' WHERE `entry`=16700;
DELETE FROM `smart_scripts` WHERE `entryorguid`=16700 AND `source_type`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=16700;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(16700, 0, 0, 'Form up! Let''s make quick work of them!', 14, 0, 100, 0, 0, 0, 0, 16347, 0, 'Shattered Hand Legionnaire - players seen'),
(16700, 0, 1, 'Form ranks and make the intruders pay!', 14, 0, 100, 0, 0, 0, 0, 17461, 0, 'Shattered Hand Legionnaire - players seen'),
(16700, 0, 2, 'Gakarah ma!', 14, 0, 100, 0, 0, 0, 0, 16354, 0, 'Shattered Hand Legionnaire - players seen'),
(16700, 1, 0, 'Fighter down!', 14, 0, 100, 0, 0, 0, 0, 16356, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 1, 1, 'Replacement, quickly!', 14, 0, 100, 0, 0, 0, 0, 16357, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 1, 2, 'Next warrior, now!', 14, 0, 100, 0, 0, 0, 0, 16358, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 1, 3, 'Where''s my support?', 14, 0, 100, 0, 0, 0, 0, 16360, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 1, 4, 'Next warrior, step up!', 14, 0, 100, 0, 0, 0, 0, 16361, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 1, 5, 'Join the fight! Agrama-ka!', 14, 0, 100, 0, 0, 0, 0, 16362, 0, 'Shattered Hand Legionnaire - companion died'),
(16700, 2, 0, '%s goes into a rage after seeing a friend fall in battle!', 16, 0, 100, 0, 0, 0, 0, 1151, 0, 'Shattered Hand Legionnaire - first companion died');

-- Pack behind the entrance: two Savages and two Heathens around the Legionnaire
UPDATE `creature` SET `id`=16523, `position_x`=14.5, `position_y`=7 WHERE `guid`=57686 AND `map`=540;
UPDATE `creature` SET `id`=16523, `position_x`=21.5, `position_y`=7.8 WHERE `guid`=57687 AND `map`=540;
-- Pack behind Porung: Legionnaire, three Savages, Brawler, Reaver and Acolyte (places are an estimate)
UPDATE `creature` SET `id`=16523, `equipment_id`=1 WHERE `guid`=86427 AND `map`=540;
DELETE FROM `creature` WHERE `guid` BETWEEN 415041 AND 415047;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(415041, 17420, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 21.5, -4.4, -13.19, 3.1, 7200, 0, 0, 1, 0, 0),
(415042, 16700, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 519.2, 277, 1.92, 1.6, 7200, 0, 0, 1, 0, 0),
(415043, 16523, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 513.6, 273, 1.92, 1.6, 7200, 0, 0, 1, 0, 0),
(415044, 16523, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 524.8, 274, 1.92, 1.6, 7200, 0, 0, 1, 0, 0),
(415045, 16699, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 1, 517.2, 270.5, 1.93, 1.6, 7200, 0, 0, 1, 0, 0),
(415046, 16594, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 521.5, 268.5, 1.94, 1.6, 7200, 0, 0, 1, 0, 0);

-- The sewer: four groups of a Creeping Ooze with six Creeping Oozelings (places are an estimate)
DELETE FROM `creature` WHERE `guid` BETWEEN 415050 AND 415077;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(415050, 17356, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 134.5, 222.5, -43.34, 4.82, 7200, 0, 0, 1, 0, 0),
(415051, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 135.1, 227.1, -42.6, 4.82, 7200, 0, 0, 1, 0, 0),
(415052, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 133.1, 224.9, -44.99, 4.82, 7200, 0, 0, 1, 0, 0),
(415053, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 135.3, 225.1, -42.37, 4.82, 7200, 0, 0, 1, 0, 0),
(415054, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 133.7, 219.9, -44.3, 4.82, 7200, 0, 0, 1, 0, 0),
(415055, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 135.9, 220.1, -42.35, 4.82, 7200, 0, 0, 1, 0, 0),
(415056, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 133.9, 217.9, -44.28, 4.82, 7200, 0, 0, 1, 0, 0),
(415057, 17356, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 149.5, 195.8, -41.3, 5.55, 7200, 0, 0, 1, 0, 0),
(415058, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 145.4, 198.0, -43.5, 5.55, 7200, 0, 0, 1, 0, 0),
(415059, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 146.9, 196.6, -42.94, 5.55, 7200, 0, 0, 1, 0, 0),
(415060, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 148.4, 198.3, -41.07, 5.55, 7200, 0, 0, 1, 0, 0),
(415061, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 150.6, 193.3, -41.58, 5.55, 7200, 0, 0, 1, 0, 0),
(415062, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 152.1, 195.0, -40.0, 5.55, 7200, 0, 0, 1, 0, 0),
(415063, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 152.1, 192.0, -41.13, 5.55, 7200, 0, 0, 1, 0, 0),
(415064, 17356, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 167.0, 180.0, -39.0, 5.55, 7200, 0, 0, 1, 0, 0),
(415065, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 164.4, 183.8, -38.39, 5.55, 7200, 0, 0, 1, 0, 0),
(415066, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 164.4, 180.9, -39.79, 5.55, 7200, 0, 0, 1, 0, 0),
(415067, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 165.9, 182.5, -38.37, 5.55, 7200, 0, 0, 1, 0, 0),
(415068, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 168.1, 177.5, -39.89, 5.55, 7200, 0, 0, 1, 0, 0),
(415069, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 169.6, 179.1, -38.57, 5.55, 7200, 0, 0, 1, 0, 0),
(415070, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 169.6, 176.2, -40.19, 5.55, 7200, 0, 0, 1, 0, 0),
(415071, 17356, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 178.2, 202.0, -25.17, 1.35, 7200, 0, 0, 1, 0, 0),
(415072, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 176.1, 197.9, -27.68, 1.35, 7200, 0, 0, 1, 0, 0),
(415073, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 178.7, 199.3, -27.13, 1.35, 7200, 0, 0, 1, 0, 0),
(415074, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 176.6, 199.8, -25.36, 1.35, 7200, 0, 0, 1, 0, 0),
(415075, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 179.8, 204.2, -23.53, 1.35, 7200, 0, 0, 1, 0, 0),
(415076, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 177.7, 204.7, -23.2, 1.35, 7200, 0, 0, 1, 0, 0),
(415077, 17357, 540, 3714, 3714, 3, 0, 1, 169, 0, -1, 0, 0, 180.3, 206.1, -22.26, 1.35, 7200, 0, 0, 1, 0, 0);

-- The Shattered Halls: the Legionnaire behind the entrance stands in the middle of his pack
UPDATE `creature` SET `MovementType`=0 WHERE `guid`=57693 AND `map`=540;
-- The two packs with replacements fight together
DELETE FROM `creature_formations` WHERE `MemberGUID` IN (57693, 57686, 57687, 62864, 415041, 415042, 415043, 415044, 415045, 415046, 86423, 86427);
INSERT INTO `creature_formations` (`LeaderGUID`, `MemberGUID`, `FollowDistance`, `FollowAngle`, `GroupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(57693, 57693, 0, 0, 3, -1, -1),
(57693, 57686, 0, 0, 3, -1, -1),
(57693, 57687, 0, 0, 3, -1, -1),
(57693, 62864, 0, 0, 3, -1, -1),
(57693, 415041, 0, 0, 3, -1, -1),
(415042, 415042, 0, 0, 3, -1, -1),
(415042, 415043, 0, 0, 3, -1, -1),
(415042, 415044, 0, 0, 3, -1, -1),
(415042, 415045, 0, 0, 3, -1, -1),
(415042, 415046, 0, 0, 3, -1, -1),
(415042, 86423, 0, 0, 3, -1, -1),
(415042, 86427, 0, 0, 3, -1, -1);

-- The Shattered Halls: the new creatures stay dead after the death of their boss like their neighbours
DELETE FROM `linked_respawn` WHERE `guid`=62873 AND `linkType`=0;
DELETE FROM `linked_respawn` WHERE `guid` BETWEEN 415010 AND 415077 AND `linkType`=0;
INSERT INTO `linked_respawn` (`guid`, `linkedGuid`, `linkType`) VALUES
(415010, 34038, 0),
(415041, 57853, 0),
(415042, 34038, 0),
(415043, 34038, 0),
(415044, 34038, 0),
(415045, 34038, 0),
(415046, 34038, 0),
(415050, 57853, 0),
(415051, 57853, 0),
(415052, 57853, 0),
(415053, 57853, 0),
(415054, 57853, 0),
(415055, 57853, 0),
(415056, 57853, 0),
(415057, 57853, 0),
(415058, 57853, 0),
(415059, 57853, 0),
(415060, 57853, 0),
(415061, 57853, 0),
(415062, 57853, 0),
(415063, 57853, 0),
(415064, 57853, 0),
(415065, 57853, 0),
(415066, 57853, 0),
(415067, 57853, 0),
(415068, 57853, 0),
(415069, 57853, 0),
(415070, 57853, 0),
(415071, 57853, 0),
(415072, 57853, 0),
(415073, 57853, 0),
(415074, 57853, 0),
(415075, 57853, 0),
(415076, 57853, 0),
(415077, 57853, 0);
