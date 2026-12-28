-- Auchindoun: Mana-Tombs (map 557), Auchenai Crypts (map 558), Sethekk Halls (map 556), Shadow Labyrinth (map 555)

-- Ambassador Hellmaw: his immunity to banishing effects kept away the banish of the Cabal Ritualists. The script gives it back with his release
UPDATE `creature_template` SET `mechanic_immune_mask`=`mechanic_immune_mask` & ~131072 WHERE `entry` IN (18731, 20636);

-- Ambassador Hellmaw: once around his room after the release, then up and down the western passage to the entrance hall (nodes of the passage are estimates from the floor)
DELETE FROM `script_waypoint` WHERE `entry`=18731;
DELETE FROM `waypoint_data` WHERE `id` IN (415400, 415401);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `move_type`, `action`, `action_chance`, `wpguid`) VALUES
(415400, 1, -157.366, 2.177, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 2, -172.266, -18.28, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 3, -171.051, -38.748, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 4, -170.718, -59.436, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 5, -156.659, -72.118, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 6, -142.292, -59.423, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 7, -141.779, -38.972, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 8, -142.922, -18.95, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415400, 9, -156.8, 20.7, 8.073, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 1, -156.9, 27, 8.1, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 2, -156, 38, 7.4, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 3, -151, 49, 6.2, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 4, -143, 57, 5.3, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 5, -131, 62, 4.3, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 6, -118, 64, 3.4, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 7, -106, 63, 3.1, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 8, -118, 64, 3.4, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 9, -131, 62, 4.3, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 10, -143, 57, 5.3, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 11, -151, 49, 6.2, NULL, 0, 0, 0, 0, 0, 100, 0),
(415401, 12, -156, 38, 7.4, NULL, 0, 0, 0, 0, 0, 100, 0);

-- Blackheart the Inciter: line at the start of every Incite Chaos
DELETE FROM `creature_text` WHERE `CreatureID`=18667 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(18667, 10, 0, 'Time for fun!', 14, 0, 100, 0, 0, 10487, 16433, 0, 'Blackheart the Inciter SAY_INCITE_CHAOS');

-- Murmur: the Suppression Blast before the pull hits the Cabal of his hall
DELETE FROM `spell_script_names` WHERE `spell_id`=33332;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(33332, 'spell_murmur_suppression_blast');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=33332;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 33332, 0, 0, 31, 0, 3, 18632, 0, 0, 0, 0, '', 'Suppression Blast - Target Cabal Executioner'),
(13, 1, 33332, 0, 1, 31, 0, 3, 18634, 0, 0, 0, 0, '', 'Suppression Blast - Target Cabal Summoner'),
(13, 1, 33332, 0, 2, 31, 0, 3, 18639, 0, 0, 0, 0, '', 'Suppression Blast - Target Cabal Spellbinder');

-- Shadow Labyrinth: five places in Murmur's hall belong to either a Cabal Summoner or a Cabal Spellbinder (like the Auchenai pairs of the Auchenai Crypts)
DELETE FROM `pool_members` WHERE `type`=0 AND `spawnId` IN (66847, 66849, 66851, 66854, 66855, 66883, 66886, 66888, 66892, 66893);
DELETE FROM `pool_template` WHERE `entry` BETWEEN 415400 AND 415404;
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(415400, 1, 'Shadow Labyrinth - Group 1'),
(415401, 1, 'Shadow Labyrinth - Group 2'),
(415402, 1, 'Shadow Labyrinth - Group 3'),
(415403, 1, 'Shadow Labyrinth - Group 4'),
(415404, 1, 'Shadow Labyrinth - Group 5');
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`) VALUES
(0, 66847, 415400, 0, 'Cabal Summoner'),
(0, 66883, 415400, 0, 'Cabal Spellbinder'),
(0, 66849, 415401, 0, 'Cabal Summoner'),
(0, 66886, 415401, 0, 'Cabal Spellbinder'),
(0, 66851, 415402, 0, 'Cabal Summoner'),
(0, 66888, 415402, 0, 'Cabal Spellbinder'),
(0, 66854, 415403, 0, 'Cabal Summoner'),
(0, 66892, 415403, 0, 'Cabal Spellbinder'),
(0, 66855, 415404, 0, 'Cabal Summoner'),
(0, 66893, 415404, 0, 'Cabal Spellbinder');

-- Mana-Tombs, Tavarok: boss script instead of SmartAI
DELETE FROM `smart_scripts` WHERE `entryorguid`=18343 AND `source_type`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='boss_tavarok' WHERE `entry`=18343;

-- Mana-Tombs, Nexus-Prince Shaffar: his three Ethereal Beacons are summoned by the script at the places of these spawns
DELETE FROM `creature` WHERE `guid` IN (91131, 91132, 91133) AND `id`=18431;
DELETE FROM `creature_addon` WHERE `guid` IN (91131, 91132, 91133);
DELETE FROM `linked_respawn` WHERE `guid` IN (91131, 91132, 91133) AND `linkType`=0;

-- Sethekk Halls, Anzu: lines for the pull and for his death (official text, no sound known)
DELETE FROM `creature_text` WHERE `CreatureID`=23035 AND `GroupID` IN (2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(23035, 2, 0, 'Pain will be the price for your insolence! You cannot stop me from claiming the Emerald Dream as my own!', 14, 0, 100, 0, 0, 0, 0, 20799, 0, 'Anzu - Aggro'),
(23035, 3, 0, 'No! How can this be?', 14, 0, 100, 0, 0, 0, 0, 20797, 0, 'Anzu - Death');

-- Sethekk Halls, Sethekk Prophet: a Sethekk Spirit rises from the body for 10 seconds (duration of spell 32692), creeps to the players and each of his blows bursts (24051 -> 24050); he can not be harmed
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=18325 AND `id`=1) OR `entryorguid`=18703);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18325, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 11, 32692, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sethekk Prophet - On Just Died - Cast ''Summon Arakkoa Spirit'''),
(18703, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 18, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sethekk Spirit - On Just Summoned - Set Flag Non Attackable'),
(18703, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 38, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Sethekk Spirit - On Just Summoned - Set In Combat With Zone');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=18703;
UPDATE `creature_template_addon` SET `auras`='24051' WHERE `entry` IN (18703, 20700);

-- Sethekk Halls, Time-Lost Controller: Charming Totem (32764, 30 seconds); the times are estimates. It charms a player as soon as it stands (35120, until the totem is gone) and gives no experience
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=18327 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18327, 0, 1, 0, 0, 0, 100, 0, 8000, 12000, 30000, 35000, 0, 11, 32764, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Time-Lost Controller - In Combat - Cast ''Summon Charming Totem''');
UPDATE `creature_template` SET `ScriptName`='npc_charming_totem' WHERE `entry`=20343;
UPDATE `creature_template` SET `ExperienceModifier`=0 WHERE `entry` IN (20343, 20687);

-- Mana-Tombs, Shaffar's Stasis Chamber: Yor comes only as long as he has not been killed in this instance (also after a restart)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=185522 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 185522, 1, 0, 13, 1, 3, 3, 2, 1, 0, 0, '', 'Shaffar''s Stasis Chamber - Summon Yor only if his boss state is not DONE');

-- Creatures that come without limit during a boss fight give no experience, as in the original data (StaticFlags 0x2): Ethereal Apprentice and Beacon, Stolen Soul, Void Traveler
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry` IN (18430, 18431, 18441, 19226, 20253, 20254, 20305, 20664);
