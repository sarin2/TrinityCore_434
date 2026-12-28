-- Slash and Burn (25608): the drakes in front of the Gates of Sothann take the player into the air. The spells of the client (75638 calls 40025) were there, the drake had neither a seat nor skills.
UPDATE `creature_template` SET `VehicleId` = 681, `spell1` = 75637, `spell2` = 75668, `spell3` = 76460, `AIName` = '', `ScriptName` = 'npc_mh_emerald_drake' WHERE `entry` = 40025;
UPDATE `creature_template` SET `npcflag` = `npcflag` | 0x1000000 WHERE `entry` = 40934;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 40934;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(40934, 75638, 3, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 40934;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(18, 40934, 75638, 0, 0, 9, 0, 25608, 0, 0, 0, 'Emerald Drake - Ride only with Slash and Burn in the log');
DELETE FROM `spell_script_names` WHERE `spell_id` = 75668;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(75668, 'spell_mh_aerial_swipe');

-- Nine Twilight Stormwakers for five kills of every player: they come back after a minute (estimate)
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 40573;
