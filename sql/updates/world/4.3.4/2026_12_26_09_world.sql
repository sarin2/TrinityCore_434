-- Achievements of the Cataclysm dungeons and raids
-- The conditions are decided by the scripts of the encounters (C++), this file adds the data they need

-- World states of achievement criteria. States without a row belong to the whole realm, so that one instance would decide the achievement of another one
DELETE FROM `world_state` WHERE `ID` IN (5620, 5718, 5743, 5846, 5861, 5926, 5936, 5937, 5938, 5939, 5940, 5983, 5984, 5985, 5986, 5987, 6002, 6044, 6112, 6131, 6205, 6218, 6221, 6222, 6223, 6224, 6225, 6234, 6241, 6258, 6259, 6260, 6261, 6269);
INSERT INTO `world_state` (`ID`, `DefaultValue`, `MapIDs`, `AreaIDs`, `ScriptName`, `Comment`) VALUES
(5718, 0, '36', NULL, '', 'Deadmines - Foe Reaper 5000 - Prototype Prodigy (5368)'),
(5743, 0, '36', NULL, '', 'Deadmines - Vanessa VanCleef - Vigorous VanCleef Vindicator (5371)'),
(5846, 0, '568', NULL, '', 'Zul''Aman - Daakara - Ring Out! (5760)'),
(5861, 0, '568', NULL, '', 'Zul''Aman - Halazzi - Tunnel Vision (5750)'),
(5620, 0, '671', NULL, '', 'The Bastion of Twilight - Sinestra - I Can''t Hear You Over the Sound of How Awesome I Am (5313)'),
(5926, 0, '720', NULL, '', 'Firelands - Druid of the Flame - Only the Penitent... (5799)'),
(5936, 0, '720', NULL, '', 'Firelands - Alysrazor - Do a Barrel Roll! - Fiery Tornado (5813)'),
(5937, 0, '720', NULL, '', 'Firelands - Beth''tilac - Death from Above (5821)'),
(5938, 0, '720', NULL, '', 'Firelands - Alysrazor - Do a Barrel Roll! - Brushfire (5813)'),
(5939, 0, '720', NULL, '', 'Firelands - Alysrazor - Do a Barrel Roll! - Lava Spew (5813)'),
(5940, 0, '720', NULL, '', 'Firelands - Alysrazor - Do a Barrel Roll! - Incendiary Cloud (5813)'),
(5983, 0, '720', NULL, '', 'Firelands - Shannox - Bucket List - The Flame Breach (5829)'),
(5984, 0, '720', NULL, '', 'Firelands - Shannox - Bucket List - Beth''tilac''s Lair (5829)'),
(5985, 0, '720', NULL, '', 'Firelands - Shannox - Bucket List - The Shatterstone (5829)'),
(5986, 0, '720', NULL, '', 'Firelands - Shannox - Bucket List - Path of Corruption (5829)'),
(5987, 0, '720', NULL, '', 'Firelands - Shannox - Bucket List - The Ridge of Ancient Flame (5829)'),
(6002, 0, '720', NULL, '', 'Firelands - Ragnaros - Ragnar-O''s (5855)'),
(6044, 0, '938', NULL, '', 'End Time - Echo of Tyrande - Moon Guard (5995)'),
(6225, 0, '938', NULL, '', 'End Time - Echo of Sylvanas - Severed Ties (6130)'),
(6112, 0, '939', NULL, '', 'Well of Eternity - Mannoroth - That''s Not Canon! (6070)'),
(6241, 0, '939', NULL, '', 'Well of Eternity - Peroth''arn - Lazy Eye (6127)'),
(6131, 0, '967', NULL, '', 'Dragon Soul - Ultraxion - Minutes to Midnight (6084)'),
(6205, 0, '967', NULL, '', 'Dragon Soul - Warmaster Blackhorn - Deck Defender (6105)'),
(6218, 0, '967', NULL, '', 'Dragon Soul - Warlord Zon''ozz - Ping Pong Champion (6128)'),
(6221, 0, '967', NULL, '', 'Dragon Soul - Yor''sahj the Unsleeping - Taste the Rainbow! - Black and Yellow (6129)'),
(6222, 0, '967', NULL, '', 'Dragon Soul - Yor''sahj the Unsleeping - Taste the Rainbow! - Red and Green (6129)'),
(6223, 0, '967', NULL, '', 'Dragon Soul - Yor''sahj the Unsleeping - Taste the Rainbow! - Black and Blue (6129)'),
(6224, 0, '967', NULL, '', 'Dragon Soul - Yor''sahj the Unsleeping - Taste the Rainbow! - Purple and Yellow (6129)'),
(6234, 0, '967', NULL, '', 'Dragon Soul - Spine of Deathwing - Maybe He''ll Get Dizzy... (6133)'),
(6258, 0, '967', NULL, '', 'Dragon Soul - Madness of Deathwing - Chromatic Champion - Alexstrasza (6180)'),
(6259, 0, '967', NULL, '', 'Dragon Soul - Madness of Deathwing - Chromatic Champion - Nozdormu (6180)'),
(6260, 0, '967', NULL, '', 'Dragon Soul - Madness of Deathwing - Chromatic Champion - Ysera (6180)'),
(6261, 0, '967', NULL, '', 'Dragon Soul - Madness of Deathwing - Chromatic Champion - Kalecgos (6180)'),
(6269, 0, '967', NULL, '', 'Dragon Soul - Morchok - Don''t Stand So Close to Me (6174)');

-- Credit spells of achievements, they search the whole map (radius 50000) and are meant for players only:
-- 5369 (95647), 5370 (95650), 5371 (95654), 5310 (94148), 5304 (94119), 5761 (97905 - 97916), 5799 (99763), 5995 (102491)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (95647, 95650, 95654, 94148, 94119, 97905, 97906, 97907, 97908, 97909, 97910, 97911, 97912, 97913, 97914, 97915, 97916, 99763, 102491);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 95647, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Ripsnarl Achievement Aura - Target Players'),
(13, 1, 95650, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Cookie Achievement Aura - Target Players'),
(13, 1, 95654, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Vanessa Achievement Spell - Target Players'),
(13, 1, 94148, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Achievement Failed (Maloriak) - Target Players'),
(13, 1, 94119, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Stay Chill Achievement Credit - Target Players'),
(13, 1, 97905, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Melissa Achievement Aura - Target Players'),
(13, 1, 97906, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Mawago Achievement Aura - Target Players'),
(13, 1, 97907, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Tyllan Achievement Aura - Target Players'),
(13, 1, 97908, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Micah Achievement Aura - Target Players'),
(13, 1, 97909, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Arinoth Achievement Aura - Target Players'),
(13, 1, 97910, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Kaldrick Achievement Aura - Target Players'),
(13, 1, 97911, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Lenzo Achievement Aura - Target Players'),
(13, 1, 97912, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Melasong Achievement Aura - Target Players'),
(13, 1, 97913, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Harald Achievement Aura - Target Players'),
(13, 1, 97914, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Relissa Achievement Aura - Target Players'),
(13, 1, 97915, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Eulinda Achievement Aura - Target Players'),
(13, 1, 97916, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Rosa Achievement Aura - Target Players'),
(13, 1, 99763, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Achievement Check (Fandral''s Flame) - Target Players'),
(13, 1, 102491, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Tyrande Achievement Tracker - Target Players');

-- 5370: Cookie's food removes the achievement aura with the second stack of Nauseated
-- 5813: the avoidable attacks of the encounter with Alysrazor (all difficulties)
-- 5799: Kneel to the Flame! spares players who are sitting or kneeling
-- 5995: the healer fails on the way to Tyrande, not in the fight against her. The spells of the fight do not matter anymore
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_cookie_nauseated', 'spell_alysrazor_avoidable_attack', 'spell_firelands_kneel_to_the_flame', 'spell_echo_of_tyrande_moon_guard', 'spell_echo_of_tyrande_achievement_tracker');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(89732, 'spell_cookie_nauseated'),
(92066, 'spell_cookie_nauseated'),
(98885, 'spell_alysrazor_avoidable_attack'),
(100715, 'spell_alysrazor_avoidable_attack'),
(100716, 'spell_alysrazor_avoidable_attack'),
(100717, 'spell_alysrazor_avoidable_attack'),
(99336, 'spell_alysrazor_avoidable_attack'),
(100725, 'spell_alysrazor_avoidable_attack'),
(100726, 'spell_alysrazor_avoidable_attack'),
(100727, 'spell_alysrazor_avoidable_attack'),
(99427, 'spell_alysrazor_avoidable_attack'),
(100729, 'spell_alysrazor_avoidable_attack'),
(100730, 'spell_alysrazor_avoidable_attack'),
(100731, 'spell_alysrazor_avoidable_attack'),
(99816, 'spell_alysrazor_avoidable_attack'),
(100733, 'spell_alysrazor_avoidable_attack'),
(100734, 'spell_alysrazor_avoidable_attack'),
(100735, 'spell_alysrazor_avoidable_attack'),
(99705, 'spell_firelands_kneel_to_the_flame'),
(100101, 'spell_firelands_kneel_to_the_flame'),
(102491, 'spell_echo_of_tyrande_achievement_tracker');

-- 5761 (Hex Mess): Forest Frogs of Zul'Aman
-- 5765 (Here, Kitty Kitty...): Temple Rats of Zul'Gurub, the first one can be caught, the second one has been dropped by a player
-- 5799 (Only the Penitent...): the druids and the two flames in front of Sulfuron Keep
UPDATE `creature_template` SET `ScriptName`='npc_zulaman_forest_frog' WHERE `entry`=24396;
UPDATE `creature_template` SET `ScriptName`='npc_kilnara_temple_rat' WHERE `entry`=53088;
UPDATE `creature_template` SET `ScriptName`='npc_kilnara_dropped_temple_rat' WHERE `entry`=53108;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_firelands_druid_of_the_flame' WHERE `entry`=53619;
DELETE FROM `smart_scripts` WHERE `entryorguid`=53619 AND `source_type`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=53619 AND `SourceId`=0;
UPDATE `creature_template` SET `ScriptName`='npc_firelands_fandrals_flame' WHERE `entry`=53696;

-- 5799: Fandral's Flame was not spawned. Estimate: positions on the forecourt to the left and to the right of the druids
DELETE FROM `creature` WHERE `guid` IN (464000, 464001);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`) VALUES
(464000, 53696, 720, 5723, 5769, 15, 0, 1, 169, 0, 505, -28, 84.03, 4.71239, 7200),
(464001, 53696, 720, 5723, 5769, 15, 0, 1, 169, 0, 505, -95, 84.03, 1.5708, 7200);

-- 5367 (Rat Pack): twenty rats are needed in the fight against Helix, but only nine existed and they never came back. The positions are those of
-- the nine rats in front of the wall which the Lumbering Oaf rams: they appear with every Oaf Smash. Estimate: they stay for 15 seconds
DELETE FROM `creature` WHERE `id`=51462 AND `guid` BETWEEN 376202 AND 376210;
DELETE FROM `creature_summon_groups` WHERE `summonerId`=47297 AND `summonerType`=0 AND `groupId`=0;
INSERT INTO `creature_summon_groups` (`summonerId`, `summonerType`, `groupId`, `entry`, `position_x`, `position_y`, `position_z`, `orientation`, `summonType`, `summonTime`) VALUES
(47297, 0, 0, 51462, -291.012, -482.49, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -290.448, -484.328, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -288.988, -483.201, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -293.786, -483.819, 49.1596, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -286.944, -482.965, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -288.165, -484.811, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -289.672, -487.222, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -291.99, -486.26, 49.8879, 3.52556, 3, 15000),
(47297, 0, 0, 51462, -290.905, -486.493, 49.8879, 3.52556, 3, 15000);
