-- Warmaster Blackhorn: Goriona bombs the engines of the Skyfire when the battle begins
UPDATE `creature_template` SET `ScriptName`='npc_blackhorn_engine_stalker' WHERE `entry`=57190;

-- Twilight Explosion (107583): only hits the engines, every engine has its own missile
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=107583;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 107583, 0, 0, 31, 0, 3, 57190, 0, 0, 0, 0, '', 'Dragon Soul - Spell 107583 targets creature 57190');

DELETE FROM `spell_script_names` WHERE `spell_id`=107583;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(107583, 'spell_blackhorn_twilight_explosion');

-- Goriona comes from far ahead of the ship, she and Blackhorn are visible from 400 yards
UPDATE `creature_template_addon` SET `visibilityDistanceType`=4 WHERE `entry` IN (56427, 56781);
