-- Tempest Keep: The Eye (map 550)

-- Kael'thas Sunstrider: the Infinity Blade frees mind controlled players
DELETE FROM `spell_script_names` WHERE `spell_id`=36478 AND `ScriptName`='spell_kael_magic_disruption';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(36478, 'spell_kael_magic_disruption');

-- Tempest Keep: the trash of the raid comes back after two hours, a few of them came back after five minutes
UPDATE `creature` SET `spawntimesecs`=7200 WHERE `map`=550 AND `id` BETWEEN 20031 AND 20052 AND `spawntimesecs`<>7200;

-- Novice Astromancer: Fireball and one of Rain of Fire, Blast Wave and Fire Shield (the times are estimated)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=20044;
DELETE FROM `smart_scripts` WHERE `entryorguid`=20044 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(20044, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 30, 1, 2, 3, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Novice Astromancer - On Aggro - Set Random Phase (1, 2, 3)'),
(20044, 0, 1, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 37111, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Novice Astromancer - In Combat - Cast ''Fireball'''),
(20044, 0, 2, 0, 0, 1, 100, 0, 7000, 12000, 15000, 20000, 0, 11, 37279, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Novice Astromancer - In Combat - Cast ''Rain of Fire'' (Phase 1)'),
(20044, 0, 3, 0, 9, 2, 100, 0, 0, 10, 12000, 16000, 0, 11, 38712, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Novice Astromancer - Within 0-10 Range - Cast ''Blast Wave'' (Phase 2)'),
(20044, 0, 4, 0, 0, 4, 100, 1, 0, 1000, 0, 0, 0, 11, 37282, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Novice Astromancer - In Combat - Cast ''Fire Shield'' (Phase 3) (No Repeat)');

-- Kael'thas Sunstrider: during Gravity Lapse the phoenixes are banished (40370)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=40370;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 40370, 0, 0, 31, 0, 3, 21362, 0, 0, 0, 0, '', 'Banish - Target Phoenix');
