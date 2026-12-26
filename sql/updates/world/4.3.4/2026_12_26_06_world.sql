-- Throne of the Tides, Blackrock Caverns, The Stonecore, The Vortex Pinnacle, Grim Batol and Lost City of the Tol'vir: texts, trash skills and scenes like in the original encounters (belongs to the changes of the scripts of these dungeons)

-- Throne of the Tides and Blackrock Caverns
-- Lady Naz'jar: second line for a killed player
DELETE FROM `creature_text` WHERE `CreatureID`=40586 AND `GroupID`=1 AND `ID`=1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(40586, 1, 1, 'The Abyss awaits!', 14, 0, 100, 0, 0, 18888, 0, 50508, 0, 'Lady Naz''jar - Slay');

-- Lady Naz'jar and the gauntlet: leftover spawns on the summon positions of the add phases (the scripts summon these creatures)
DELETE FROM `creature` WHERE `guid` IN (255013, 255015) AND `id`=41139;
DELETE FROM `creature` WHERE `guid` IN (255058, 255059, 255062, 255063) AND `id`=44404;
DELETE FROM `creature_addon` WHERE `guid` IN (255013, 255015, 255058, 255059, 255062, 255063);

-- Mindbender Ghur'sha: lines for a killed player and for her death
DELETE FROM `creature_text` WHERE `CreatureID`=40788 AND `GroupID` IN (0, 2, 3, 4);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(40788, 0, 0, 'A new host must be found.', 14, 0, 100, 0, 0, 18860, 0, 50534, 0, 'Mindbender Ghur''sha - SAY_LEAVE_ERUNAK'),
(40788, 2, 0, 'There is only Ghur''sha.', 14, 0, 100, 0, 0, 18864, 0, 50540, 0, 'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788, 2, 1, 'Give in...', 14, 0, 100, 0, 0, 18865, 0, 50541, 0, 'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788, 2, 2, 'Who are your allies?', 14, 0, 100, 0, 0, 18866, 0, 50542, 0, 'Mindbender Ghur''sha - SAY_ENSLAVE'),
(40788, 3, 0, 'Only your memory remains...', 14, 0, 100, 0, 0, 18862, 0, 50536, 0, 'Mindbender Ghur''sha - SAY_SLAY'),
(40788, 3, 1, 'Too weak to serve.', 14, 0, 100, 0, 0, 18861, 0, 50535, 0, 'Mindbender Ghur''sha - SAY_SLAY'),
(40788, 4, 0, 'They are outside the cycle...', 14, 0, 100, 0, 0, 18863, 0, 50538, 0, 'Mindbender Ghur''sha - SAY_DEATH');

-- She does not cast Unrelenting Agony at her spawn (snapshot of a fight)
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=40788 AND `auras`='76339';

-- Neptulon: lines for his own health, for a dead player and for his death
DELETE FROM `creature_text` WHERE `CreatureID`=40792 AND `GroupID` IN (9, 10, 11, 12);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(40792, 9, 0, 'I grow... weary...', 14, 0, 100, 0, 0, 19473, 0, 44267, 0, 'Neptulon - Health below 50%'),
(40792, 10, 0, 'Fools! Make yourselves useful...', 14, 0, 100, 0, 0, 19474, 0, 44268, 0, 'Neptulon - Health below 25%'),
(40792, 11, 0, 'You are unworthy of my domain...', 14, 0, 100, 0, 0, 19480, 0, 44274, 0, 'Neptulon - Player died'),
(40792, 11, 1, 'My attention... was wasted on you...', 14, 0, 100, 0, 0, 19481, 0, 44275, 0, 'Neptulon - Player died'),
(40792, 12, 0, 'Your kind... cannot be... trusted.', 14, 0, 100, 0, 0, 19479, 0, 44273, 0, 'Neptulon - Death');

-- Naz'jar Invader: Bubble Shield
DELETE FROM `spell_script_names` WHERE `spell_id`=76790;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(76790, 'spell_tott_bubble_shield');

DELETE FROM `smart_scripts` WHERE `entryorguid`=39616 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `target_param1`, `target_param2`, `comment`) VALUES
(39616, 0, 2, 0, 0, 0, 100, 0, 8000, 12000, 25000, 30000, 11, 76790, 0, 1, 0, 0, 'Naz''jar Invader - In Combat - Cast ''Bubble Shield''');

-- Naz'jar Invader of the last wave in the corridor: same abilities as the first ones
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=40584;
DELETE FROM `smart_scripts` WHERE `entryorguid`=40584 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `target_param1`, `target_param2`, `comment`) VALUES
(40584, 0, 0, 0, 0, 0, 100, 0, 5000, 7000, 5000, 7000, 11, 76807, 0, 2, 0, 0, 'Naz''jar Invader - In Combat - Cast ''Lacerate'''),
(40584, 0, 1, 0, 0, 0, 100, 0, 8000, 12000, 25000, 30000, 11, 76790, 0, 1, 0, 0, 'Naz''jar Invader - In Combat - Cast ''Bubble Shield''');

-- Finkle Einhorn runs to Raz on heroic, too; 18902 is the death line of Obsidius
UPDATE `creature` SET `spawnMask`=3 WHERE `guid`=396569 AND `id`=49476;
UPDATE `creature_text` SET `Sound`=0 WHERE `CreatureID`=49476 AND `GroupID`=0 AND `ID`=0;

-- Karsh Steelbender: the lava pools of the Bound Flames burn, no Bound Flames in the hall of Corla
DELETE FROM `spell_script_names` WHERE `spell_id`=93499;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(93499, 'spell_karsh_bound_flames');
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=50423;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=50423;
DELETE FROM `smart_scripts` WHERE `entryorguid`=50423 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `target_param1`, `target_param2`, `comment`) VALUES
(50423, 0, 0, 0, 60, 0, 100, 0, 0, 0, 120000, 120000, 11, 93519, 2, 1, 0, 0, 'Lava Pool - On Update - Cast ''Lava Pool''');

-- Blackrock Caverns: abilities of the trash
UPDATE `creature_template` SET `ScriptName`='npc_brc_twilight_zealot' WHERE `entry`=39990;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39987, 40019, 40021, 40084);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (76686, 93674);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(76686, 'spell_brc_shadow_prison'),
(93674, 'spell_brc_shadow_prison');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (39987, 40019, 40021, 40084) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=39994 AND `source_type`=0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `target_param1`, `target_param2`, `comment`) VALUES
(39987, 0, 0, 0, 0, 0, 100, 0, 3000, 7000, 16000, 19000, 11, 76524, 0, 1, 0, 0, 'Evolved Twilight Zealot - In Combat - Cast ''Grievous Whirl'''),
(39987, 0, 1, 0, 0, 0, 100, 0, 5000, 12000, 14000, 17000, 11, 82362, 0, 2, 0, 0, 'Evolved Twilight Zealot - In Combat - Cast ''Shadow Strike'''),
(39987, 0, 2, 0, 0, 0, 100, 0, 6000, 13000, 14000, 17000, 11, 76522, 0, 5, 60, 1, 'Evolved Twilight Zealot - In Combat - Cast ''Force Blast'''),
(39987, 0, 3, 0, 0, 0, 100, 0, 4000, 9000, 10000, 11000, 11, 76561, 0, 2, 0, 0, 'Evolved Twilight Zealot - In Combat - Cast ''Gravity Strike'''),
(39994, 0, 1, 0, 0, 0, 100, 0, 3000, 5000, 12000, 15000, 11, 76618, 0, 5, 40, 1, 'Conflagration - In Combat - Cast ''Immolate'''),
(39994, 0, 2, 0, 0, 0, 100, 0, 6000, 8000, 11000, 13000, 11, 76617, 0, 1, 0, 0, 'Conflagration - In Combat - Cast ''Heat Exhaustion'''),
(40019, 0, 0, 0, 0, 0, 100, 0, 3000, 6000, 14000, 18000, 11, 76688, 0, 2, 0, 0, 'Twilight Obsidian Borer - In Combat - Cast ''Bore'''),
(40019, 0, 1, 0, 0, 0, 100, 0, 9000, 14000, 20000, 25000, 11, 76686, 0, 5, 40, 1, 'Twilight Obsidian Borer - In Combat - Cast ''Shadow Prison'''),
(40021, 0, 0, 0, 0, 0, 100, 0, 1000, 3000, 5000, 7000, 11, 76719, 0, 2, 0, 0, 'Incendiary Spark - In Combat - Cast ''Fireball'''),
(40084, 0, 0, 0, 0, 0, 100, 0, 3000, 6000, 8000, 11000, 11, 76622, 0, 2, 0, 0, 'Bellows Slave - In Combat - Cast ''Sunder Armor''');

-- Conflagration: Burning Heat melts only the Quicksilver, without a condition it transforms players and bosses, too
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=82301 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 82301, 0, 0, 31, 0, 3, 40004, 0, 0, 0, 0, '', 'Burning Heat - Target Quicksilver');

-- The Stonecore and The Vortex Pinnacle
-- Millhouse Manastorm: the line about the prison belongs to his flights, not to the last group
UPDATE `creature_text` SET `GroupID`=0, `ID`=5 WHERE `CreatureID`=43391 AND `GroupID`=1 AND `ID`=3;

-- Lines without a broadcast text were shown in English on every client
UPDATE `creature_text` SET `BroadcastTextId`=46234 WHERE `CreatureID`=43391 AND `GroupID`=0 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=46235 WHERE `CreatureID`=43391 AND `GroupID`=0 AND `ID`=2;
UPDATE `creature_text` SET `BroadcastTextId`=46238 WHERE `CreatureID`=43391 AND `GroupID`=0 AND `ID`=3;
UPDATE `creature_text` SET `BroadcastTextId`=46239 WHERE `CreatureID`=43391 AND `GroupID`=0 AND `ID`=4;
UPDATE `creature_text` SET `BroadcastTextId`=46240 WHERE `CreatureID`=43391 AND `GroupID`=0 AND `ID`=5;
UPDATE `creature_text` SET `BroadcastTextId`=46241 WHERE `CreatureID`=43391 AND `GroupID`=1 AND `ID`=1;
UPDATE `creature_text` SET `BroadcastTextId`=46242 WHERE `CreatureID`=43391 AND `GroupID`=1 AND `ID`=2;
UPDATE `creature_text` SET `BroadcastTextId`=46247 WHERE `CreatureID`=42188 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46010 WHERE `CreatureID`=42188 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46249 WHERE `CreatureID`=42188 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=10677 WHERE `CreatureID`=42188 AND `GroupID`=3 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46250 WHERE `CreatureID`=42188 AND `GroupID`=4 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46255 WHERE `CreatureID`=42333 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46253 WHERE `CreatureID`=42333 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=46251 WHERE `CreatureID`=42333 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49573 WHERE `CreatureID`=43875 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49575 WHERE `CreatureID`=43875 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=47804 WHERE `CreatureID`=43875 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49576 WHERE `CreatureID`=43875 AND `GroupID`=3 AND `ID`=0;

-- Lines of Ozruk, High Priestess Azil, Grand Vizier Ertan and Asaad for a killed player
DELETE FROM `creature_text` WHERE (`CreatureID`=42188 AND `GroupID`=5) OR (`CreatureID`=42333 AND `GroupID`=3) OR (`CreatureID`=43878 AND `GroupID`=2) OR (`CreatureID`=43875 AND `GroupID`=4);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42188, 5, 0, 'The cycle is complete.', 14, 0, 100, 0, 0, 21920, 0, 46248, 0, 'Ozruk - SAY_SLAY'),
(42333, 3, 0, 'A sacrifice for you, master.', 14, 0, 100, 0, 0, 21635, 0, 46254, 0, 'High Priestess Azil - SAY_SLAY'),
(43878, 2, 0, 'Ravaged!', 14, 0, 100, 0, 0, 20877, 0, 49571, 0, 'Grand Vizier Ertan - SAY_SLAY'),
(43875, 4, 0, 'BACK to the earth with you!', 14, 0, 100, 0, 0, 20868, 0, 49574, 0, 'Asaad - SAY_SLAY');

-- Grim Batol and Lost City of the Tol'vir
-- General Umbriss: "Vermin, your dinner awaits!" is spoken when a player dies, not when the troggs come
DELETE FROM `creature_text` WHERE `CreatureID`=39625 AND ((`GroupID`=2 AND `ID`=1) OR (`GroupID`=3 AND `ID`=1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39625, 3, 1, 'Vermin, your dinner awaits!', 14, 0, 100, 0, 0, 18531, 0, 47785, 0, 'General Umbriss - Slay');

-- Grim Batol: free red drakes on the terrace bring the players back after a wipe, as soon as Forgemaster Throngus is dead
UPDATE `creature_template` SET `ScriptName`='npc_grim_batol_battered_red_drake_return' WHERE `entry`=48523;

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=48523 AND `spell_id`=80343;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(48523, 80343, 1, 1);

DELETE FROM `creature_text` WHERE `CreatureID`=48523 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(48523, 0, 0, 'Champions, hold on while I fly you back to Khardros'' Anvil!', 15, 0, 100, 0, 0, 0, 0, 50676, 0, 'Battered Red Drake - Forgemaster Throngus dead'),
(48523, 1, 0, 'Champions, hold on while I fly you back to the Scarred Terrace!', 15, 0, 100, 0, 0, 0, 0, 50689, 0, 'Battered Red Drake - Drahga Shadowburner dead');

DELETE FROM `creature` WHERE `guid` BETWEEN 339780 AND 339784 AND `id`=48523;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(339780, 48523, 670, 4950, 4950, 3, 0, 1, 169, 0, -1, 0, 0, -440.726, -335.562, 268.816, 3.12414, 30, 0, 0, 1, 0, 0),
(339781, 48523, 670, 4950, 4950, 3, 0, 1, 169, 0, -1, 0, 0, -443.129, -350.766, 267.607, 2.58309, 30, 0, 0, 1, 0, 0),
(339782, 48523, 670, 4950, 4950, 3, 0, 1, 169, 0, -1, 0, 0, -436.038, -371.021, 269.048, 2.60054, 30, 0, 0, 1, 0, 0),
(339783, 48523, 670, 4950, 4950, 3, 0, 1, 169, 0, -1, 0, 0, -450.401, -387.391, 268.959, 1.15192, 30, 0, 0, 1, 0, 0),
(339784, 48523, 670, 4950, 4950, 3, 0, 1, 169, 0, -1, 0, 0, -435.717, -387.115, 267.796, 1.93731, 30, 0, 0, 1, 0, 0);

DELETE FROM `spawn_group_template` WHERE `groupId`=465;
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(465, 'Grim Batol - Battered Red Drakes (return after a wipe)', 4);

DELETE FROM `spawn_group` WHERE `groupId`=465;
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(465, 0, 339780),
(465, 0, 339781),
(465, 0, 339782),
(465, 0, 339783),
(465, 0, 339784);

DELETE FROM `instance_spawn_groups` WHERE `instanceMapId`=670 AND `spawnGroupId`=465;
INSERT INTO `instance_spawn_groups` (`instanceMapId`, `bossStateId`, `bossStates`, `spawnGroupId`, `flags`) VALUES
(670, 1, 8, 465, 1);

DELETE FROM `script_spline_chain_meta` WHERE `entry`=48523;
INSERT INTO `script_spline_chain_meta` (`entry`, `chainId`, `splineId`, `expectedDuration`, `msUntilNext`, `velocity`) VALUES
(48523, 1, 0, 26559, 0, 21),
(48523, 2, 0, 19273, 0, 21),
(48523, 3, 0, 4894, 0, 21),
(48523, 4, 0, 6880, 0, 21);

DELETE FROM `script_spline_chain_waypoints` WHERE `entry`=48523;
INSERT INTO `script_spline_chain_waypoints` (`entry`, `chainId`, `splineId`, `wpId`, `x`, `y`, `z`) VALUES
(48523, 1, 0, 0, -440.7, -335.6, 273),
(48523, 1, 0, 1, -455, -338, 281),
(48523, 1, 0, 2, -505, -344, 287),
(48523, 1, 0, 3, -580, -352, 288),
(48523, 1, 0, 4, -645, -372, 288),
(48523, 1, 0, 5, -682, -404, 288),
(48523, 1, 0, 6, -688, -436, 286),
(48523, 1, 0, 7, -666, -450, 283),
(48523, 1, 0, 8, -642, -462, 283),
(48523, 1, 0, 9, -622, -453, 283),
(48523, 1, 0, 10, -608, -450, 283),
(48523, 1, 0, 11, -594, -462, 284),
(48523, 1, 0, 12, -576, -488, 286),
(48523, 1, 0, 13, -560, -522, 287),
(48523, 1, 0, 14, -561, -556, 286),
(48523, 1, 0, 15, -578, -580, 284),
(48523, 1, 0, 16, -598, -594, 279),
(48523, 2, 0, 0, -440.7, -335.6, 273),
(48523, 2, 0, 1, -429, -336, 279),
(48523, 2, 0, 2, -412, -362, 281),
(48523, 2, 0, 3, -400, -388, 281),
(48523, 2, 0, 4, -389, -431, 281),
(48523, 2, 0, 5, -406, -483, 281),
(48523, 2, 0, 6, -400, -527, 281),
(48523, 2, 0, 7, -377, -570, 281),
(48523, 2, 0, 8, -371, -622, 281),
(48523, 2, 0, 9, -389, -666, 278),
(48523, 2, 0, 10, -418, -692, 271),
(48523, 3, 0, 0, -598, -594, 279),
(48523, 3, 0, 1, -578, -580, 285),
(48523, 3, 0, 2, -561, -556, 291),
(48523, 3, 0, 3, -558, -532, 298),
(48523, 3, 0, 4, -556, -510, 302),
(48523, 4, 0, 0, -418, -692, 271),
(48523, 4, 0, 1, -405, -683, 277),
(48523, 4, 0, 2, -389, -666, 284),
(48523, 4, 0, 3, -371, -622, 296),
(48523, 4, 0, 4, -377, -570, 310);

-- Twilight Wyrmcaller: he calls his Twilight Drake when he is attacked, the drake flies in and arrives about twelve seconds later
DELETE FROM `creature_text` WHERE `CreatureID`=39873 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39873, 0, 0, '%s calls a Twilight Drake to aid him!', 41, 0, 100, 0, 0, 0, 0, 49548, 0, 'Twilight Wyrmcaller - Calls the drake');

DELETE FROM `smart_scripts` WHERE `entryorguid`=39873 AND `source_type`=0 AND `id` IN (0, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `target_type`, `target_param1`, `target_param2`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39873, 0, 0, 2, 4, 0, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 'Twilight Wyrmcaller - On Aggro - Say Line 0'),
(39873, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 12, 41095, 4, 120000, 0, 1, 0, 0, -112, 45, 31, 0, 'Twilight Wyrmcaller - On Link - Summon Twilight Drake'),
(39873, 0, 3, 0, 7, 0, 100, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 19, 41095, 125, 0, 0, 0, 0, 'Twilight Wyrmcaller - On Evade - Despawn Twilight Drake');

DELETE FROM `smart_scripts` WHERE `entryorguid`=41095 AND `source_type`=0 AND `id` IN (1, 2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `target_type`, `target_param1`, `target_param2`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41095, 0, 1, 2, 54, 0, 100, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 'Twilight Drake - On Just Summoned - Set React State Passive'),
(41095, 0, 2, 5, 61, 0, 100, 0, 0, 0, 0, 0, 69, 1, 0, 1, 0, 23, 0, 0, 0, 0, 0, 0, 'Twilight Drake - On Link - Fly to the Twilight Wyrmcaller'),
(41095, 0, 3, 4, 34, 0, 100, 0, 8, 1, 0, 0, 8, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 'Twilight Drake - On Point 1 Reached - Set React State Aggressive'),
(41095, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 21, 50, 0, 0, 0, 0, 0, 'Twilight Drake - On Link - Attack the closest player'),
(41095, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 2, 2146, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 'Twilight Drake - On Link - Set the faction of the Twilight Wyrmcaller');

-- Lockmaw: the lines of Augh when he joins the fight
DELETE FROM `creature_text` WHERE `CreatureID`=45379 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(45379, 0, 0, 'Bwagauugh!!! Augh feed you to da crocs!!!', 12, 0, 100, 53, 0, 0, 0, 45544, 0, 'Augh - Joins the fight for the first time'),
(45379, 1, 0, 'Gwaaaaaaaaaaaahhh!!!', 12, 0, 100, 53, 0, 0, 0, 45530, 0, 'Augh - Joins the fight again');

-- High Prophet Barim (heroic): the phoenix or another fire patch, not both at once. With his mark (aura 91196) the phoenix leaves no second patch on the same spot
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=91196 AND `SourceId`=0 AND `ConditionTypeOrReference`=31 AND `ConditionTarget`=0 AND `ConditionValue1`=3 AND `ConditionValue2` IN (48906, 48907) AND `ConditionValue3`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 91196, 0, 0, 31, 0, 3, 48906, 0, 0, 0, 0, '', 'Blaze of the Heavens - Target Blaze of the Heavens (phoenix)'),
(13, 2, 91196, 0, 1, 31, 0, 3, 48907, 0, 0, 0, 0, '', 'Blaze of the Heavens - Target Blaze of the Heavens (fire patch)');

-- Grim Batol: the captured red drakes fly as fast as in the original, the bombing ride lasts 89 seconds instead of 137 and the drake reaches the end of its way out (path length divided by the recorded duration)
UPDATE `script_spline_chain_meta` SET `velocity`=20 WHERE `entry`=39294 AND `chainId`=1 AND `splineId`=0;
UPDATE `script_spline_chain_meta` SET `velocity`=27.4 WHERE `entry`=39294 AND `chainId`=2 AND `splineId`=0;

-- Grim Batol: Twilight Wyrmcaller, the first Feed Pet waits until his drake has landed (12 to 14 seconds after the pull); before that the cast was always refused
UPDATE `smart_scripts` SET `event_param1`=15000, `event_param2`=18000 WHERE `entryorguid`=39873 AND `source_type`=0 AND `id`=1 AND `link`=0;

