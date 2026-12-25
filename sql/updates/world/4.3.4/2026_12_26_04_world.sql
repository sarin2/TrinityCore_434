-- Firelands: movement, scenes, texts and trash skills like in the original encounters (belongs to the changes of the Firelands scripts)

-- Shannox: he walks around the Molten Fields on the ring road instead of staying in front of the gate of Baleroc
DELETE FROM `waypoint_data` WHERE `id`=5369100;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `move_type`, `action`, `action_chance`, `wpguid`) VALUES
(5369100, 1, -55.52, -33.57, 57.42, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 2, -49.78, -10.95, 56.75, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 3, -41.94, 29.55, 56.56, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 4, -38.88, 52.18, 56.14, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 5, -26.26, 75.13, 56.73, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 6, -15.31, 91.48, 56.73, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 7, -8.70, 103.01, 56.20, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 8, -31.03, 196.49, 47.45, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 9, -55.45, 177.64, 45.96, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 10, -80.29, 173.96, 44.63, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 11, -108.78, 186.25, 46.04, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 12, -124.20, 192.92, 46.16, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 13, -142.92, 191.85, 46.26, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 14, -158.33, 181.86, 46.26, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 15, -188.77, 171.30, 46.70, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 16, -229.68, 180.51, 46.75, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 17, -252.64, 177.73, 46.43, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 18, -285.61, 156.29, 48.12, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 19, -296.88, 132.29, 45.26, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 20, -281.92, 113.42, 45.31, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 21, -296.02, 89.72, 44.94, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 22, -306.84, 58.58, 44.91, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 23, -325.54, 25.83, 45.08, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 24, -323.86, -2.22, 45.16, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 25, -321.91, -42.95, 46.26, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 26, -300.75, -76.26, 46.26, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 27, -289.79, -84.76, 45.62, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 28, -253.43, -66.28, 44.84, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 29, -227.24, -190.42, 54.42, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 30, -199.77, -225.39, 54.71, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 31, -186.44, -237.24, 55.80, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 32, -163.81, -237.05, 55.70, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 33, -145.30, -224.31, 57.18, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 34, -124.01, -208.98, 57.22, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 35, -118.20, -188.21, 57.18, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 36, -112.51, -162.24, 57.07, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 37, -108.32, -153.77, 57.20, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 38, -89.97, -132.20, 56.92, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 39, -72.03, -99.02, 56.81, NULL, 0, 0, 0, 0, 0, 100, 0),
(5369100, 40, -62.33, -59.30, 57.53, NULL, 0, 0, 0, 0, 0, 100, 0);

-- Shannox: two horn signals announce him while the raid is slaying the creatures of the Firelands
DELETE FROM `creature_text` WHERE `CreatureID`=53691 AND `GroupID` IN (10,11);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(53691, 10, 0, '|TInterface\\Icons\\inv_misc_horn_03.blp:20|tAs the creatures of the Firelands fall, a huntsman''s horn sounds in the distance.', 41, 0, 100, 0, 0, 6423, 52588, 3, 'Shannox - first horn'),
(53691, 11, 0, '|TInterface\\Icons\\inv_misc_horn_03.blp:20|tThe hunting horn sounds again, nearer and more urgently.', 41, 0, 100, 0, 0, 6423, 52589, 3, 'Shannox - second horn');

-- Baleroc: attack speed 2.5 s, the Inferno Strikes follow it directly and the Decimating Strikes through the slow of the blade
UPDATE `creature_template` SET `BaseAttackTime`=2500 WHERE `entry` IN (53494,53587,53588,53589);

-- Rageface: he cannot be controlled by a tank (dungeon journal), taunts have no effect on him
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|256 WHERE `entry` IN (53695,53981,54075,54076);

-- Ragnaros: complete the lines of the pull, the Splitting Blow, the Sons of Flame and of slain players
DELETE FROM `creature_text` WHERE `CreatureID`=52409 AND ((`GroupID`=1 AND `ID`=3) OR (`GroupID`=6 AND `ID`=2) OR (`GroupID`=7 AND `ID` IN (2,3)) OR (`GroupID`=18 AND `ID` IN (2,3)));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(52409, 1, 3, 'I will see you all burn.', 14, 0, 100, 0, 0, 24534, 52412, 0, 'Ragnaros - Aggro'),
(52409, 6, 2, 'Die!', 14, 0, 100, 0, 0, 24521, 52213, 0, 'Ragnaros - Splitting Blow'),
(52409, 7, 2, 'Come forth, my servants! Defend your master!', 14, 0, 100, 0, 0, 24513, 52207, 0, 'Ragnaros - Invoke Sons'),
(52409, 7, 3, 'Minions of fire! Purge the outsiders!', 14, 0, 100, 0, 0, 24514, 52208, 0, 'Ragnaros - Invoke Sons'),
(52409, 18, 2, 'Die, insect!', 14, 0, 100, 0, 0, 24531, 52204, 0, 'Ragnaros - Slay');

-- Lava Wielder: raises the lava at both sides of the corridor in front of Ragnaros
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (53545,53575,53616,53617,53619);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=99503 AND `SourceId`=0 AND `ElseGroup`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3 AND `ConditionValue2`=53585 AND `ConditionValue3`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 99503, 0, 0, 31, 0, 3, 53585, 0, 0, 0, 0, '', 'Raise Lava - Target Lava');
-- Lava Spawn: throws fireballs and splits when he is killed without being stunned
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_firelands_lava_spawn' WHERE `entry`=53622;
-- Molten Erupter: Molten Bolt; Kar the Everburning: Summon Lava Spawn and Soul Burn
-- Molten Spewer: Molten Volley (interval of the Molten Erupter, estimate)
-- Molten Erupter and Molten Spewer cannot leave the lava and use Molten Blast when nobody stands in melee range
-- Druids of the Flame: the cats leap, the others cast Sunfire, and Kneel to the Flame! until they are engaged
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (53545,53575,53616,53617,53619,53622);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(53575, 0, 0, 0, 0, 0, 100, 0, 5000, 5000, 17000, 17000, 0, 11, 99503, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lava Wielder - In Combat - Cast Raise Lava'),
(53616, 0, 0, 0, 0, 0, 100, 0, 8000, 8000, 16000, 16000, 0, 11, 99575, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Kar the Everburning - In Combat - Cast Summon Lava Spawn'),
(53616, 0, 1, 0, 0, 0, 100, 0, 10000, 15000, 18000, 24000, 0, 11, 99567, 0, 0, 0, 0, 0, 5, 40, 1, 0, 0, 0, 0, 0, 'Kar the Everburning - In Combat - Cast Soul Burn'),
(53617, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 15500, 15500, 0, 11, 99579, 0, 0, 0, 0, 0, 5, 100, 1, 0, 0, 0, 0, 0, 'Molten Erupter - In Combat - Cast Molten Bolt'),
(53617, 0, 1, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Molten Erupter - On Reset - Disable Combat Movement'),
(53617, 0, 2, 0, 9, 0, 100, 0, 2, 200, 2500, 2500, 0, 11, 99613, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Molten Erupter - Target Out Of Melee Range - Cast Molten Blast'),
(53545, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Molten Spewer - On Reset - Disable Combat Movement'),
(53545, 0, 1, 0, 9, 0, 100, 0, 2, 200, 2500, 2500, 0, 11, 99613, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Molten Spewer - Target Out Of Melee Range - Cast Molten Blast'),
(53545, 0, 2, 0, 0, 0, 100, 0, 8000, 12000, 15500, 15500, 0, 11, 99611, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Molten Spewer - In Combat - Cast Molten Volley'),
(53619, 0, 0, 0, 0, 0, 100, 0, 6000, 12000, 16000, 22000, 0, 11, 99629, 0, 0, 0, 0, 0, 5, 90, 1, 0, 0, 0, 0, 0, 'Druid of the Flame - In Combat - Cast Reckless Leap (cat form)'),
(53619, 0, 1, 0, 0, 0, 100, 0, 1000, 3000, 6000, 9000, 0, 11, 99626, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Druid of the Flame - In Combat - Cast Sunfire (night elf form)'),
(53619, 0, 2, 0, 34, 0, 100, 0, 16, 1004, 0, 0, 0, 11, 99646, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Druid of the Flame - On Jump Landing - Cast Reckless Leap (stun)'),
(53619, 0, 3, 0, 1, 0, 100, 0, 1000, 3000, 6000, 7000, 0, 11, 99705, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Druid of the Flame - Out Of Combat - Cast Kneel to the Flame! (night elf form)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,2,4) AND `SourceEntry`=53619 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 53619, 0, 0, 1, 1, 99574, 0, 0, 0, 0, 0, '', 'Druid of the Flame - Reckless Leap only in cat form'),
(22, 2, 53619, 0, 0, 1, 1, 99574, 0, 0, 1, 0, 0, '', 'Druid of the Flame - Sunfire only without cat form'),
(22, 4, 53619, 0, 0, 1, 1, 99574, 0, 0, 1, 0, 0, '', 'Druid of the Flame - Kneel to the Flame! only without cat form');
-- Kneel to the Flame! does not hurt players who kneel, sit or sleep
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry` IN (99705,100101) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 99705, 0, 0, 42, 0, 1, 0, 0, 0, 0, 0, '', 'Kneel to the Flame! - Target standing'),
(13, 1, 100101, 0, 0, 42, 0, 1, 0, 0, 0, 0, 0, '', 'Kneel to the Flame! - Target standing');

-- Lord Rhyolith: missing line for a crushed volcano, yells for the Spark of Rhyolith and the Superheated emote.
-- His texts are looked up by the current entry, so the damaged and the final model need them as well
DELETE FROM `creature_text` WHERE (`CreatureID` IN (52558, 54192, 54199) AND ((`GroupID` = 5 AND `ID` = 4) OR `GroupID` IN (10, 11))) OR (`CreatureID` = 53772 AND `GroupID` = 10);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(52558, 5, 4, 'Oh you little beasts...', 14, 0, 100, 0, 0, 24544, 0, 52237, 0, 'Lord Rhyolith - Obsidian Armor Weakened 5'),
(52558, 10, 0, '%s grows impatient and becomes |cff7115ff|Hspell:101304|h[Superheated]|h|r.', 41, 0, 100, 0, 0, 0, 0, 52974, 0, 'Lord Rhyolith - Announce Superheated'),
(52558, 11, 0, 'Succumb to living flame.', 14, 0, 100, 0, 0, 24551, 0, 52242, 0, 'Lord Rhyolith - Spark of Rhyolith 1'),
(52558, 11, 1, 'Sear the flesh from their tiny frames.', 14, 0, 100, 0, 0, 24562, 0, 52248, 0, 'Lord Rhyolith - Spark of Rhyolith 2'),
(54192, 5, 4, 'Oh you little beasts...', 14, 0, 100, 0, 0, 24544, 0, 52237, 0, 'Lord Rhyolith - Obsidian Armor Weakened 5'),
(54192, 10, 0, '%s grows impatient and becomes |cff7115ff|Hspell:101304|h[Superheated]|h|r.', 41, 0, 100, 0, 0, 0, 0, 52974, 0, 'Lord Rhyolith - Announce Superheated'),
(54192, 11, 0, 'Succumb to living flame.', 14, 0, 100, 0, 0, 24551, 0, 52242, 0, 'Lord Rhyolith - Spark of Rhyolith 1'),
(54192, 11, 1, 'Sear the flesh from their tiny frames.', 14, 0, 100, 0, 0, 24562, 0, 52248, 0, 'Lord Rhyolith - Spark of Rhyolith 2'),
(54199, 5, 4, 'Oh you little beasts...', 14, 0, 100, 0, 0, 24544, 0, 52237, 0, 'Lord Rhyolith - Obsidian Armor Weakened 5'),
(54199, 10, 0, '%s grows impatient and becomes |cff7115ff|Hspell:101304|h[Superheated]|h|r.', 41, 0, 100, 0, 0, 0, 0, 52974, 0, 'Lord Rhyolith - Announce Superheated'),
(54199, 11, 0, 'Succumb to living flame.', 14, 0, 100, 0, 0, 24551, 0, 52242, 0, 'Lord Rhyolith - Spark of Rhyolith 1'),
(54199, 11, 1, 'Sear the flesh from their tiny frames.', 14, 0, 100, 0, 0, 24562, 0, 52248, 0, 'Lord Rhyolith - Spark of Rhyolith 2'),
(53772, 10, 0, '%s grows impatient and becomes |cff7115ff|Hspell:101304|h[Superheated]|h|r.', 41, 0, 100, 0, 0, 0, 0, 52974, 0, 'Lord Rhyolith - Announce Superheated');

-- Alysrazor: missing emotes and yells of the encounter and of the scene with Majordomo Staghelm before the first attempt
DELETE FROM `creature_text` WHERE (`CreatureID` = 52530 AND `GroupID` = 15) OR `CreatureID` IN (53369, 53375, 53734, 53896, 54015);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(52530, 15, 0, 'Fiery Lava Worms erupt from the ground!', 41, 0, 100, 0, 0, 0, 0, 52586, 3, 'Alysrazor - announce Plump Lava Worms'),
(53369, 0, 0, 'We call upon you, Firelord!', 14, 0, 100, 0, 0, 24808, 0, 52328, 3, 'Blazing Talon Initiate - first and second wave'),
(53369, 1, 0, 'Behold His power!', 14, 0, 100, 0, 0, 24809, 0, 52329, 3, 'Blazing Talon Initiate - third wave'),
(53369, 2, 0, 'Witness the majesty of flame!', 14, 0, 100, 0, 0, 24811, 0, 52330, 3, 'Blazing Talon Initiate - fifth wave'),
(53375, 0, 0, '|TInterface\\Icons\\spell_shadow_rainoffire.blp:20|t Herald of the Burning End begins casting |cFFFF0000|Hspell:100761|h[Cataclysm]|h|r!', 41, 0, 100, 0, 0, 0, 0, 52767, 3, 'Herald of the Burning End - announce Cataclysm'),
(53375, 1, 0, 'None escape the rage of the Firelands!', 14, 0, 100, 0, 0, 24813, 0, 52331, 3, 'Herald of the Burning End - Cataclysm'),
(53734, 0, 0, 'Together we call upon the lord of fire!', 14, 0, 100, 0, 0, 24800, 0, 52327, 3, 'Blazing Talon Clawshaper - landed'),
(53896, 0, 0, 'Let the unbelievers perish in fire!', 14, 0, 100, 0, 0, 24799, 0, 52334, 3, 'Blazing Talon Initiate - fourth wave'),
(53896, 1, 0, 'Behold His power!', 14, 0, 100, 0, 0, 24809, 0, 52329, 3, 'Blazing Talon Initiate - sixth wave'),
(54015, 0, 0, 'What have we here - visitors to our kingdom in the Firelands?', 14, 0, 100, 0, 0, 24466, 0, 52658, 3, 'Majordomo Staghelm - Alysrazor intro 1'),
(54015, 1, 0, 'You mortals may remember Alysra, who spirited me to freedom in Mount Hyjal. She, too has been reborn. Born of flame!', 14, 0, 100, 0, 0, 24467, 0, 52659, 3, 'Majordomo Staghelm - Alysrazor intro 2'),
(54015, 2, 0, 'I wish I could watch her reduce your pitiful band to cinders, but I am needed elsewhere. Farewell!', 14, 0, 100, 0, 0, 24468, 0, 52660, 3, 'Majordomo Staghelm - Alysrazor intro 3');

-- Majordomo Staghelm runs the scene before the first attempt on Alysrazor
UPDATE `creature_template` SET `ScriptName` = 'npc_alysrazor_majordomo_staghelm' WHERE `entry` = 54015;

-- Smoldering Roots of Majordomo Staghelm throws the raid to the bunny in the arena which looks at him
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 2 AND `SourceEntry` = 100555;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 100555, 0, 0, 31, 0, 3, 47242, 335920, 0, 0, 0, '', 'Smoldering Roots - Target is General Purpose Bunny JMF (Look 2) in the arena of Alysrazor');

-- Blazing Talon Initiates and Clawshapers: same speed in all difficulties, the entries of the other difficulties only had the default values
UPDATE `creature_template` SET `speed_walk` = 1.44444, `speed_run` = 1.5873 WHERE `entry` IN (54047, 54048, 54049, 54055, 54063, 54064, 54065);

-- Remove Smoldering Roots (Alysrazor's arrival) must only reach players, otherwise every creature of the zone joins the fight
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=100561;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 100561, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Remove Smoldering Roots - Target is player');
