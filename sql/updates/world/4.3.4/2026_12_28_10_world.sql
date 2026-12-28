-- The Mechanar, The Botanica and The Arcatraz: quests, prison, helpers, spells and loot like the original
-- The Arcatraz: a prisoner who evades makes the whole scene of Warden Mellichar start again
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Blazing Trickster - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20905 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 7;
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Phase-Hunter - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20906 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 7;
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Akkiris Lightning-Waker - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20908 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 7;
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Sulfuron Magma-Thrower - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20909 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 7;
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Twilight Drakonaar - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20910 AND `source_type` = 0 AND `id` = 3 AND `event_type` = 7;
UPDATE `smart_scripts` SET `action_param1` = 3, `action_param2` = 2, `action_param3` = 1, `comment` = 'Blackwing Drakonaar - On Evade - Set Boss State 3 to 2 (Fail) (No Repeat)' WHERE `entryorguid` = 20911 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 7;

-- The Arcatraz: the targets of Mellichar's beams at the first two cells were 40 yards away from him, the beams reach 35 yards. They stand on the same line, 6 yards nearer
UPDATE `creature` SET `position_x` = 473.470, `position_y` = -151.566, `position_z` = 53.536 WHERE `guid` = 79583 AND `id` = 21436;
UPDATE `creature` SET `position_x` = 418.156, `position_y` = -151.465, `position_z` = 53.196 WHERE `guid` = 79582 AND `id` = 21437;

-- Quests of Tempest Keep: hostile bosses and creatures cannot give quests. The first quest of every chain comes at the entrance, the following ones at the next area triggers or after the hand-in
-- (which trigger belongs to which of the following quests is an estimate by its place)
DELETE FROM `creature_queststarter` WHERE `quest` IN (29657, 29658, 29659, 29660, 29667, 29669, 29674, 29675, 29681);
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6959, 6961, 6962, 6963, 6967, 6968);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6959, 'SmartTrigger'),
(6961, 'SmartTrigger'),
(6962, 'SmartTrigger'),
(6963, 'SmartTrigger'),
(6967, 'SmartTrigger'),
(6968, 'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `source_type` = 2 AND `entryorguid` IN (6959, 6961, 6962, 6963, 6967, 6968);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6959, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29657, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''With Great Power, Comes Great Responsibility'''),
(6961, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29660, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Saving the Botanica'''),
(6962, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29667, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Culling the Herd'''),
(6962, 2, 1, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29669, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''A Most Somber Task'''),
(6963, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29667, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Culling the Herd'''),
(6963, 2, 1, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29669, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''A Most Somber Task'''),
(6967, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29675, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Hey There Dalliah'''),
(6968, 2, 0, 0, 46, 0, 100, 0, 0, 0, 0, 0, 0, 7, 29681, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Areatrigger - On Trigger - Add Quest ''Maximum Security Breakout''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` IN (6959, 6961, 6962, 6963, 6967, 6968) AND `SourceId` = 2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 6959, 2, 0, 14, 0, 29657, 0, 0, 0, 0, 0, '', 'Area trigger 6959 - only without the quest With Great Power, Comes Great Responsibility'),
(22, 1, 6959, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6959 - from level 67'),
(22, 1, 6961, 2, 0, 14, 0, 29660, 0, 0, 0, 0, 0, '', 'Area trigger 6961 - only without the quest Saving the Botanica'),
(22, 1, 6961, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6961 - from level 67'),
(22, 1, 6962, 2, 0, 14, 0, 29667, 0, 0, 0, 0, 0, '', 'Area trigger 6962 - only without the quest Culling the Herd'),
(22, 1, 6962, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6962 - from level 67'),
(22, 1, 6962, 2, 0, 8, 0, 29660, 0, 0, 0, 0, 0, '', 'Area trigger 6962 - after the quest Saving the Botanica'),
(22, 2, 6962, 2, 0, 14, 0, 29669, 0, 0, 0, 0, 0, '', 'Area trigger 6962 - only without the quest A Most Somber Task'),
(22, 2, 6962, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6962 - from level 67'),
(22, 2, 6962, 2, 0, 8, 0, 29667, 0, 0, 0, 0, 0, '', 'Area trigger 6962 - after the quest Culling the Herd'),
(22, 1, 6963, 2, 0, 14, 0, 29667, 0, 0, 0, 0, 0, '', 'Area trigger 6963 - only without the quest Culling the Herd'),
(22, 1, 6963, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6963 - from level 67'),
(22, 1, 6963, 2, 0, 8, 0, 29660, 0, 0, 0, 0, 0, '', 'Area trigger 6963 - after the quest Saving the Botanica'),
(22, 2, 6963, 2, 0, 14, 0, 29669, 0, 0, 0, 0, 0, '', 'Area trigger 6963 - only without the quest A Most Somber Task'),
(22, 2, 6963, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6963 - from level 67'),
(22, 2, 6963, 2, 0, 8, 0, 29667, 0, 0, 0, 0, 0, '', 'Area trigger 6963 - after the quest Culling the Herd'),
(22, 1, 6967, 2, 0, 14, 0, 29675, 0, 0, 0, 0, 0, '', 'Area trigger 6967 - only without the quest Hey There Dalliah'),
(22, 1, 6967, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6967 - from level 67'),
(22, 1, 6967, 2, 0, 8, 0, 29674, 0, 0, 0, 0, 0, '', 'Area trigger 6967 - after the quest Unbound Darkness'),
(22, 1, 6968, 2, 0, 14, 0, 29681, 0, 0, 0, 0, 0, '', 'Area trigger 6968 - only without the quest Maximum Security Breakout'),
(22, 1, 6968, 2, 0, 27, 0, 67, 3, 0, 0, 0, 0, '', 'Area trigger 6968 - from level 67'),
(22, 1, 6968, 2, 0, 8, 0, 29675, 0, 0, 0, 0, 0, '', 'Area trigger 6968 - after the quest Hey There Dalliah');

-- Quest items: Blinding Fury in the Cache of the Legion, Rapidly Evolving Frond of Laj
DELETE FROM `gameobject_loot_template` WHERE `Entry` IN (20529, 20530) AND `Item` = 72663;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(20529, 72663, 0, 100, 1, 0, 1, 0, 1, 1, 'Cache of the Legion - Blinding Fury'),
(20530, 72663, 0, 100, 1, 0, 1, 0, 1, 1, 'Cache of the Legion (heroic) - Blinding Fury');
DELETE FROM `gameobject_questitem` WHERE `GameObjectEntry` = 184849 AND `ItemId` = 72663;
INSERT INTO `gameobject_questitem` (`GameObjectEntry`, `Idx`, `ItemId`, `VerifiedBuild`) VALUES
(184849, 0, 72663, 0);
DELETE FROM `creature_loot_template` WHERE `Entry` IN (17980, 21559) AND `Item` = 72706;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(17980, 72706, 0, 100, 1, 0, 1, 0, 1, 1, 'Laj - Rapidly Evolving Frond'),
(21559, 72706, 0, 100, 1, 0, 1, 0, 1, 1, 'Laj (heroic) - Rapidly Evolving Frond');

-- The Mechanar: the heroic Cache of the Legion was never spawned although the key drops
DELETE FROM `gameobject` WHERE `guid` = 415600;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(415600, 184849, 554, 3849, 3849, 2, 0, 1, 169, 0, -1, 225.442, 83.4075, 0.002621, 4.74591, 0, 0, 0.695157, -0.718858, 10800, 100, 1, '', 0);

-- The Botanica: Ancestral Life reaches the treants of Warp Splinter
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 34742;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 34742, 0, 0, 31, 0, 3, 19949, 0, 0, 0, 0, '', 'Ancestral Life - targets Sapling'),
(13, 1, 34742, 0, 1, 31, 0, 3, 21567, 0, 0, 0, 0, '', 'Ancestral Life - targets Sapling (heroic)');

-- The Botanica: the helpers of Laj had no spells. The times of both are estimates
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (19919, 19920);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(19919, 0, 0, 0, 0, 0, 100, 1, 1000, 2000, 0, 0, 0, 11, 35361, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Thorn Lasher - In Combat - Cast ''Thorns'' (No Repeat)'),
(19920, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 9000, 13000, 0, 11, 35507, 0, 0, 0, 0, 0, 5, 30, 1, 0, 0, 0, 0, 0, 'Thorn Flayer - In Combat - Cast ''Mind Flay''');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (19919, 19920);

-- Tempest Keep: helpers that can come without limit give no experience and no reputation
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 64 WHERE `entry` IN (19919, 19920, 19949, 19953, 19958, 19962, 19964, 19969, 20078, 20083, 20405, 20481, 21062, 21466, 21467, 21534, 21535, 21538, 21550, 21553, 21557, 21566, 21567, 21568, 21569, 21579, 21580, 21583, 21599, 21600);
DELETE FROM `creature_onkill_reward` WHERE `creature_id` IN (19919, 19920, 19949, 19953, 19958, 19962, 19964, 19969, 20078, 20083, 20405, 20481, 21062, 21466, 21467, 21534, 21535, 21538, 21550, 21553, 21557, 21566, 21567, 21568, 21569, 21579, 21580, 21583, 21599, 21600);

-- The Arcatraz: the heroic portal led to map 522 (number turned round)
UPDATE `gameobject_template` SET `Data0` = 552 WHERE `entry` = 184214;

-- The Arcatraz: the Warder Corpses are dead bodies in heroic mode as well
UPDATE `creature_template_addon` SET `StandState` = 0, `PvPFlags` = 0, `auras` = '31261' WHERE `entry` = 21623;

-- The Arcatraz: Eredar Soul-Eater, Gargantuan Abyssal and Arcatraz Defender had no spells. The spells are from the client, all times are estimates
UPDATE `creature_template_addon` SET `auras` = '36784' WHERE `entry` IN (20879, 21595);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (20857, 20879, 20898);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (20857, 20879, 20898);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(20857, 0, 0, 0, 0, 0, 100, 0, 3000, 5000, 6000, 9000, 0, 11, 36601, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Arcatraz Defender - In Combat - Cast ''Flaming Weapon'''),
(20879, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 12000, 18000, 0, 11, 36786, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eredar Soul-Eater - In Combat - Cast ''Soul Chill'''),
(20879, 0, 1, 2, 0, 0, 100, 0, 9000, 13000, 20000, 26000, 0, 11, 36778, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Eredar Soul-Eater - In Combat - Cast ''Soul Steal'''),
(20879, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 36782, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Eredar Soul-Eater - In Combat - Cast ''Soul Steal'' on himself'),
(20898, 0, 0, 0, 0, 0, 100, 1, 1000, 2000, 0, 0, 0, 11, 38855, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Gargantuan Abyssal - In Combat - Cast ''Fire Shield'' (No Repeat)'),
(20898, 0, 1, 0, 0, 0, 100, 2, 8000, 12000, 15000, 20000, 0, 11, 36837, 0, 0, 0, 0, 0, 5, 50, 1, 0, 0, 0, 0, 0, 'Gargantuan Abyssal - In Combat - Cast ''Meteor'' (Normal Dungeon)'),
(20898, 0, 2, 0, 0, 0, 100, 4, 8000, 12000, 15000, 20000, 0, 11, 38903, 0, 0, 0, 0, 0, 5, 50, 1, 0, 0, 0, 0, 0, 'Gargantuan Abyssal - In Combat - Cast ''Meteor'' (Heroic Dungeon)');
