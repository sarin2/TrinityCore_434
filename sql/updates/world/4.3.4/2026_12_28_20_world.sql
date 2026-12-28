-- bl_c1: Molten Core (409) and Blackwing Lair (469)
-- Blackwing Lair: gates of Upper Blackrock Spire, Alterac Valley, the Black Temple and Naxxramas stood in for the real doors, each of them twice
DELETE FROM `gameobject` WHERE `map` = 469 AND `guid` IN (246, 247, 248, 249, 7226, 7227, 7228, 7229) AND `id` IN (175185, 180424, 181125, 185483);
DELETE FROM `gameobject_addon` WHERE `guid` IN (246, 247, 248, 249, 7226, 7227, 7228, 7229) AND NOT EXISTS (SELECT 1 FROM `gameobject` WHERE `gameobject`.`guid` = `gameobject_addon`.`guid`);
-- Blackwing Lair: the lever opens the cage of Chromaggus
UPDATE `gameobject_template` SET `ScriptName` = 'go_chromaggus_lever' WHERE `entry` = 179148;
-- Razorgore the Untamed: whoever attacks Grethok or his guards fights him too
DELETE FROM `creature_formations` WHERE `leaderGUID` = 84388;
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `FollowDistance`, `FollowAngle`, `groupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(84388, 84388, 0, 0, 3, -1, -1),
(84388, 84389, 0, 0, 3, -1, -1),
(84388, 84390, 0, 0, 3, -1, -1),
(84388, 84391, 0, 0, 3, -1, -1);
-- Razorgore the Untamed: Grethok raises the alarm when he is attacked, not when he dies
UPDATE `smart_scripts` SET `event_type` = 4, `comment` = 'Grethok the Controller - On Aggro - Say Line 0' WHERE `entryorguid` = 12557 AND `source_type` = 0 AND `id` = 4;
-- Razorgore the Untamed: he has loot (4 = no loot); before the last egg is broken his script does not let him die
UPDATE `creature_template` SET `StaticFlags` = `StaticFlags` & ~4 WHERE `entry` = 12435;
-- Razorgore the Untamed: Possess reaches only him, Explosion only players and eggs
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (19832, 20038);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 5, 19832, 0, 0, 31, 0, 3, 12435, 0, 0, 0, 0, '', 'Possess - target Razorgore the Untamed'),
(13, 1, 20038, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Explosion - target players'),
(13, 2, 20038, 0, 0, 31, 0, 5, 177807, 0, 0, 0, 0, '', 'Explosion - target Black Dragon Egg');
DELETE FROM `spell_script_names` WHERE `spell_id` = 19832 AND `ScriptName` = 'spell_razorgore_possess';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(19832, 'spell_razorgore_possess');
-- Nefarian: his lines each at their own moment (landing, Shadow Flame, 5 percent) instead of one of the three at random
UPDATE `creature_text` SET `GroupID` = 14, `ID` = 0 WHERE `CreatureID` = 11583 AND `GroupID` = 0 AND `ID` = 2;
UPDATE `creature_text` SET `GroupID` = 15, `ID` = 0 WHERE `CreatureID` = 11583 AND `GroupID` = 0 AND `ID` = 1;
-- Vaelastrasz the Corrupt: Lord Victor Nefarius mocks the raid and the Technicians run away when it enters the room (places are estimates)
DELETE FROM `creature_text` WHERE (`CreatureID` = 10162 AND `GroupID` = 15) OR (`CreatureID` = 13996 AND `GroupID` = 0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(10162, 15, 0, 'Get up, little red wyrm...and destroy them!', 14, 0, 100, 0, 0, 0, 9844, 0, 'Lord Victor Nefarius - before Vaelastrasz'),
(13996, 0, 0, 'Run! They are coming!', 14, 0, 100, 0, 0, 0, 9031, 0, 'Blackwing Technician - flees from the room of Vaelastrasz');
DELETE FROM `creature` WHERE `guid` BETWEEN 416000 AND 416005 AND `id` = 13996;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `curhealth`) VALUES
(416000, 13996, 469, 2677, 2677, 1, 169, 1, -7475.12, -1016.18, 408.75, 3.67, 604800, 15260),
(416001, 13996, 469, 2677, 2677, 1, 169, 1, -7481.18, -1012.68, 408.75, 4.71, 604800, 15260),
(416002, 13996, 469, 2677, 2677, 1, 169, 1, -7487.24, -1016.18, 408.75, 5.76, 604800, 15260),
(416003, 13996, 469, 2677, 2677, 1, 169, 1, -7487.24, -1023.18, 408.75, 0.52, 604800, 15260),
(416004, 13996, 469, 2677, 2677, 1, 169, 1, -7481.18, -1026.68, 408.75, 1.57, 604800, 15260),
(416005, 13996, 469, 2677, 2677, 1, 169, 1, -7475.12, -1023.18, 408.75, 2.62, 604800, 15260);
-- Vaelastrasz the Corrupt: the Burning Adrenaline of the tank explodes as well
DELETE FROM `spell_script_names` WHERE `spell_id` = 23620 AND `ScriptName` = 'spell_vael_burning_adrenaline';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(23620, 'spell_vael_burning_adrenaline');
-- Suppression Devices: slow the raid until Broodlord Lashlayer is dead, Disarm Trap switches one off for a while
UPDATE `gameobject_template` SET `ScriptName` = 'go_suppression_device' WHERE `entry` = 179784;
-- Room of Broodlord Lashlayer: the whelps come back after 30 seconds, the Death Talon Hatchers after 20 minutes
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `map` = 469 AND `id` IN (14022, 14023, 14024, 14025);
UPDATE `creature` SET `spawntimesecs` = 1200 WHERE `map` = 469 AND `id` = 12468;
-- Firemaw patrols through the lower laboratory, Ebonroc between his platform, the ramp and the upper laboratory (both routes are estimates)
DELETE FROM `waypoint_data` WHERE `id` IN (845720, 857800);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`) VALUES
(845720, 1, -7520.24, -1025.77, 449.09),
(845720, 2, -7534, -1012, 449.24),
(845720, 3, -7530, -998, 449.24),
(845720, 4, -7522, -984, 449.24),
(845720, 5, -7510, -998, 449.24),
(845720, 6, -7508, -1014, 448.91),
(857800, 1, -7358.19, -994.32, 477.35),
(857800, 2, -7372, -988, 477.17),
(857800, 3, -7391, -981.5, 476.6),
(857800, 4, -7402, -977, 473.9),
(857800, 5, -7407, -972, 469.6),
(857800, 6, -7411, -964, 466.2),
(857800, 7, -7418, -950, 464.9),
(857800, 8, -7424, -935, 465.3),
(857800, 9, -7418, -950, 464.9),
(857800, 10, -7411, -964, 466.2),
(857800, 11, -7407, -972, 469.6),
(857800, 12, -7402, -977, 473.9),
(857800, 13, -7391, -981.5, 476.6),
(857800, 14, -7372, -988, 477.17);
DELETE FROM `creature_addon` WHERE `guid` IN (84572, 85780);
INSERT INTO `creature_addon` (`guid`, `waypointPathId`, `SheathState`) VALUES
(84572, 845720, 1),
(85780, 857800, 1);
UPDATE `creature` SET `MovementType` = 2 WHERE `guid` IN (84572, 85780) AND `id` IN (11983, 14601);
-- Death Talon Wyrmguards and Overseers: an Elemental Shield with one weak school
DELETE FROM `smart_scripts` WHERE (`source_type` = 9 AND `entryorguid` BETWEEN 1246000 AND 1246004) OR (`source_type` = 0 AND ((`entryorguid` = 12460 AND `id` = 1) OR (`entryorguid` = 12461 AND `id` = 2)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(12460, 0, 1, 0, 25, 0, 100, 0, 0, 0, 0, 0, 88, 1246000, 1246004, 1, 'Death Talon Wyrmguard - On Reset - Run Random Script'),
(12461, 0, 2, 0, 25, 0, 100, 0, 0, 0, 0, 0, 88, 1246000, 1246004, 1, 'Death Talon Overseer - On Reset - Run Random Script'),
(1246000, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 11, 22277, 2, 1, 'Death Talon - Script - Cast ''Elemental Shield'' (weak to Fire)'),
(1246001, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 11, 22278, 2, 1, 'Death Talon - Script - Cast ''Elemental Shield'' (weak to Frost)'),
(1246002, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 11, 22279, 2, 1, 'Death Talon - Script - Cast ''Elemental Shield'' (weak to Shadow)'),
(1246003, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 11, 22280, 2, 1, 'Death Talon - Script - Cast ''Elemental Shield'' (weak to Nature)'),
(1246004, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 11, 22281, 2, 1, 'Death Talon - Script - Cast ''Elemental Shield'' (weak to Arcane)');
-- Trash of Blackwing Lair: Brood Power: Bronze is the one that stuns; timers of the Hatchers, Warlocks and Seethers
UPDATE `smart_scripts` SET `action_param1` = 22291 WHERE `entryorguid` = 14263 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param3` = 8000, `event_param4` = 11000 WHERE `entryorguid` = 12468 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_chance` = 100, `event_param1` = 5000, `event_param2` = 10000, `event_param3` = 10000, `event_param4` = 24000 WHERE `entryorguid` = 12459 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_chance` = 100, `event_param3` = 12000, `event_param4` = 22000 WHERE `entryorguid` = 12464 AND `source_type` = 0 AND `id` = 0;
-- Molten Core: Majordomo Executus, his lines after the last helper and after the defeat; his first line is heard in the whole raid
DELETE FROM `creature_text` WHERE `CreatureID` = 12018 AND `GroupID` IN (7, 8, 9, 10, 11);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(12018, 7, 0, 'You think you''ve won already? Perhaps you''ll need another lesson in pain!', 14, 0, 100, 0, 0, 0, 8545, 0, 'majordomo SAY_LAST_HELPER'),
(12018, 8, 0, 'Brashly, you have come to wrest the secrets of the Living Flame! You will soon regret the recklessness of your quest.', 12, 0, 100, 0, 0, 0, 7567, 0, 'majordomo SAY_DEFEAT_2'),
(12018, 9, 0, 'I go now to summon the lord whose house this is. Should you seek an audience with him, your paltry lives will surely be forfeit! Nevertheless, seek out his lair, if you dare!', 12, 0, 100, 0, 0, 0, 7568, 0, 'majordomo SAY_DEFEAT_3'),
(12018, 10, 0, 'Very well, $n.', 12, 0, 100, 0, 0, 0, 7649, 0, 'majordomo SAY_SUMMON_1'),
(12018, 11, 0, 'Impudent whelps! You''ve rushed headlong to your own deaths! See now, the master stirs!', 14, 0, 100, 0, 0, 0, 7655, 0, 'majordomo SAY_SUMMON_2');
UPDATE `creature_text` SET `TextRange` = 3 WHERE `CreatureID` = 12018 AND `GroupID` = 1;
-- The Cache of the Firelord remembers whether it was opened
UPDATE `gameobject_template` SET `ScriptName` = 'go_mc_cache_of_the_firelord' WHERE `entry` = 179703;
-- Ragnaros is not immune to fire any more (4.2.0)
UPDATE `creature_template` SET `spell_school_immune_mask` = 0 WHERE `entry` = 11502;
-- Core Hounds: packs of five that stand up again until all of them are down
DELETE FROM `creature_text` WHERE `CreatureID` = 11671;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(11671, 0, 0, '%s collapses and begins to smolder.', 16, 0, 100, 0, 0, 0, 7866, 0, 'Core Hound EMOTE_COLLAPSE'),
(11671, 1, 0, '%s reignites from the heat of another Core Hound!', 16, 0, 100, 0, 0, 0, 7867, 0, 'Core Hound EMOTE_REIGNITE');
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_mc_core_hound' WHERE `entry` = 11671;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 11671 AND `source_type` = 0;
DELETE FROM `creature_formations` WHERE `leaderGUID` IN (56629, 56634, 56639, 56644, 56650);
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `FollowDistance`, `FollowAngle`, `groupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(56629, 56629, 0, 0, 3, -1, -1),
(56629, 56630, 0, 0, 3, -1, -1),
(56629, 56631, 0, 0, 3, -1, -1),
(56629, 56632, 0, 0, 3, -1, -1),
(56629, 56633, 0, 0, 3, -1, -1),
(56634, 56634, 0, 0, 3, -1, -1),
(56634, 56635, 0, 0, 3, -1, -1),
(56634, 56636, 0, 0, 3, -1, -1),
(56634, 56637, 0, 0, 3, -1, -1),
(56634, 56638, 0, 0, 3, -1, -1),
(56639, 56639, 0, 0, 3, -1, -1),
(56639, 56640, 0, 0, 3, -1, -1),
(56639, 56641, 0, 0, 3, -1, -1),
(56639, 56642, 0, 0, 3, -1, -1),
(56639, 56643, 0, 0, 3, -1, -1),
(56644, 56644, 0, 0, 3, -1, -1),
(56644, 56646, 0, 0, 3, -1, -1),
(56644, 56647, 0, 0, 3, -1, -1),
(56644, 56648, 0, 0, 3, -1, -1),
(56644, 56649, 0, 0, 3, -1, -1),
(56650, 56650, 0, 0, 3, -1, -1),
(56650, 56651, 0, 0, 3, -1, -1),
(56650, 56652, 0, 0, 3, -1, -1),
(56650, 56653, 0, 0, 3, -1, -1),
(56650, 56654, 0, 0, 3, -1, -1);
-- Respawn of the trash: Giants and Destroyers stay dead, Ancient Core Hounds 18 minutes until Magmadar is dead, Lava Surgers 28 minutes until Garr is dead, Flame Imps 8 minutes
UPDATE `creature` SET `spawntimesecs` = 604800 WHERE `map` = 409 AND `id` IN (11658, 11659);
UPDATE `creature` SET `spawntimesecs` = 1080 WHERE `map` = 409 AND `id` = 11673;
UPDATE `creature` SET `spawntimesecs` = 1680 WHERE `map` = 409 AND `id` = 12101;
UPDATE `creature` SET `spawntimesecs` = 480 WHERE `map` = 409 AND `id` = 11669;
DELETE FROM `linked_respawn` WHERE `linkType` = 0 AND `guid` IN (SELECT `guid` FROM `creature` WHERE `map` = 409 AND `id` IN (11673, 12101));
INSERT INTO `linked_respawn` (`guid`, `linkedGuid`, `linkType`) SELECT `guid`, 56683, 0 FROM `creature` WHERE `map` = 409 AND `id` = 11673;
INSERT INTO `linked_respawn` (`guid`, `linkedGuid`, `linkType`) SELECT `guid`, 56609, 0 FROM `creature` WHERE `map` = 409 AND `id` = 12101;
-- Trash of Molten Core: timers; the Lava Surger charges the farthest player
UPDATE `smart_scripts` SET `event_param1` = 3300, `event_param2` = 3300 WHERE `entryorguid` = 11658 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 5000, `event_param2` = 10000, `event_param3` = 11000, `event_param4` = 15000 WHERE `entryorguid` = 11658 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param1` = 4000, `event_param2` = 4000 WHERE `entryorguid` = 11659 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param1` = 7000, `event_param2` = 7000, `event_param3` = 13000, `event_param4` = 17000 WHERE `entryorguid` = 11659 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param3` = 12000, `event_param4` = 18000 WHERE `entryorguid` = 11666 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param3` = 13500, `event_param4` = 16000 WHERE `entryorguid` = 11667 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param3` = 17000, `event_param4` = 19500 WHERE `entryorguid` = 11668 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `event_param3` = 11000, `event_param4` = 19000 WHERE `entryorguid` = 11673 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `event_param3` = 7000, `event_param4` = 14500, `target_type` = 28, `target_param1` = 40, `target_param2` = 1, `target_param3` = 1 WHERE `entryorguid` = 12101 AND `source_type` = 0 AND `id` = 0;
