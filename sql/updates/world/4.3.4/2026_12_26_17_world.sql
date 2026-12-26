-- #883 Reins of the Raven Lord: Anzu could only be summoned with an item of a druid quest line that is not offered any more.
-- Since patch 4.0.1 he is a permanent boss of the heroic mode (place: the summoning point of event 14797).
DELETE FROM `creature` WHERE `guid`=469200;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `VerifiedBuild`) VALUES
(469200, 23035, 556, 3791, 3791, 2, 0, 1, 169, 0, -1, 0, 0, -78.3603, 288.525, 26.4832, 3.21359, 86400, 0, 0, 1, 0, 0, 1);
DELETE FROM `event_scripts` WHERE `id`=14797 AND `datalong`=23035;

-- #4625 Invincible's Reins, #4626 And I'll Form the Head!: since patch 4.0.3a the mounts are no guaranteed drops any more, about 1 % is reported
UPDATE `creature_loot_template` SET `Chance`=1 WHERE `Entry`=39168 AND `Item`=50818;
UPDATE `creature_loot_template` SET `Chance`=1 WHERE `Entry`=33955 AND `Item`=45693;

-- #5839 Dragonwrath: a loot group gives one item only and stops at the first entry with 100 %. The Eternal Embers (71141, 25 for quest 29135) stood behind
-- the Seething Cinders (69815, quest 29270) in the same group and never dropped, so the chain ended at its third quest. The same for Alysrazor's mount
-- Flametalon (71665, 10 player normal to 25 player heroic) and the rune 71716 of Shannox. The cinders were missing whenever a Living Ember was drawn.
-- Quest items and extra drops get their own roll now, chances and counts are unchanged.
UPDATE `creature_loot_template` SET `GroupId`=0 WHERE `Entry` IN (52498, 52530, 52558, 52559, 52560, 52561, 52571, 53494, 53576, 53577, 53578, 53587, 53588, 53589, 53691, 53798, 53799, 53856, 53857, 53858, 53979, 54044, 54045, 54046, 54079, 54080) AND `Item` IN (69815, 71141, 71665, 71716);
UPDATE `gameobject_loot_template` SET `GroupId`=0 WHERE `Entry` IN (40061, 40107) AND `Item` IN (69815, 71141);

-- #3496 A Brew-FAST Mount: the vendors sell the mounts of 2007 only to players who completed Brewfest Riding Rams that year
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup` IN (24468, 24510) AND `SourceEntry` IN (33976, 33977);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 24468, 33976, 0, 0, 8, 0, 11400, 0, 0, 0, 0, 0, '', 'Pol Amberstill - Brewfest Ram if quest 11400 is rewarded'),
(23, 24468, 33976, 0, 1, 8, 0, 11419, 0, 0, 0, 0, 0, '', 'Pol Amberstill - Brewfest Ram if quest 11419 is rewarded'),
(23, 24468, 33977, 0, 0, 8, 0, 11400, 0, 0, 0, 0, 0, '', 'Pol Amberstill - Swift Brewfest Ram if quest 11400 is rewarded'),
(23, 24468, 33977, 0, 1, 8, 0, 11419, 0, 0, 0, 0, 0, '', 'Pol Amberstill - Swift Brewfest Ram if quest 11419 is rewarded'),
(23, 24510, 33976, 0, 0, 8, 0, 11400, 0, 0, 0, 0, 0, '', 'Driz Tumblequick - Brewfest Ram if quest 11400 is rewarded'),
(23, 24510, 33976, 0, 1, 8, 0, 11419, 0, 0, 0, 0, 0, '', 'Driz Tumblequick - Brewfest Ram if quest 11419 is rewarded'),
(23, 24510, 33977, 0, 0, 8, 0, 11400, 0, 0, 0, 0, 0, '', 'Driz Tumblequick - Swift Brewfest Ram if quest 11400 is rewarded'),
(23, 24510, 33977, 0, 1, 8, 0, 11419, 0, 0, 0, 0, 0, '', 'Driz Tumblequick - Swift Brewfest Ram if quest 11419 is rewarded');

-- #3356 Winterspring Frostsaber: Rivern Frostwind sold the reins to everybody for 100 gold. He asks for the exalted reputation of the Wintersaber Trainers (589),
-- the item itself has no reputation requirement in the client data of 4.3.4
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=10618 AND `SourceEntry`=13086;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 10618, 13086, 0, 0, 5, 0, 589, 128, 0, 0, 0, 0, '', 'Rivern Frostwind - Reins of the Winterspring Frostsaber if exalted with the Wintersaber Trainers');

-- #2398, #4400, #5512: anniversaries of 2008 to 2010. Their criteria pointed to the game events 65 to 67, which are other events today
-- (Perry Gatner every 4 hours, Tirion's speech every hour): everybody online at that time got them at login. The anniversaries are over.
DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (9058, 12562, 16082);
DELETE FROM `disables` WHERE `sourceType`=4 AND `entry` IN (9058, 12562, 16082);
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(4, 9058, 0, '', '', 'Achievement: WoW''s 4th Anniversary (2008)'),
(4, 12562, 0, '', '', 'Achievement: WoW''s 5th Anniversary (2009)'),
(4, 16082, 0, '', '', 'Achievement: WoW''s 6th Anniversary (2010)');

-- #5863: the anniversary of patch 4.3 (holiday 467: 20 November, 14 days) had no game event
DELETE FROM `game_event` WHERE `eventEntry`=87;
INSERT INTO `game_event` (`eventEntry`, `start_time`, `end_time`, `occurence`, `length`, `holiday`, `holidayStage`, `description`, `world_event`, `announce`) VALUES
(87, '2016-11-20 00:01:00', '2030-12-31 14:00:00', 525600, 20160, 467, 0, 'WoW''s 7th Anniversary', 0, 2);

-- #6060: the present of 2010 was replaced by the one of 2011 (#6061, quest 29385) in patch 4.3, old presents come from the Stolen Present
DELETE FROM `game_event_gameobject_quest` WHERE `eventEntry`=52 AND `id`=187236 AND `quest`=28878;

-- #2085 to #2089: Stone Keeper's Shards, #3844 and #4316: emblems. Both currencies were removed in patch 4.0.1, some chests and bosses still had them
DELETE FROM `reference_loot_template` WHERE `Entry` IN (12024, 12025, 35034, 35038, 35040, 35045, 35049) AND `Item`=43228;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=10 AND `SourceGroup` IN (12024, 12025, 35034, 35038, 35040, 35045, 35049) AND `SourceEntry`=43228;
DELETE FROM `creature_loot_template` WHERE `Reference`=34349;
DELETE FROM `reference_loot_template` WHERE `Entry`=34349 AND `Item`=47241;
DELETE FROM `gameobject_loot_template` WHERE `Entry` IN (26955, 26956, 26959, 26960, 26961, 26962, 27078, 27079, 27080, 27081) AND `Item`=47241;
DELETE FROM `item_loot_template` WHERE `Entry` IN (45875, 45878) AND `Item`=47241;


-- #3356 Winterspring Frostsaber: quest 29032 had no source for the cubs, and the daily quests of the cub (29035, 29037 to 29040, 29051 to 29053)
-- gave no credit, had no feathers and no yeti hide and were all offered on the same day.
-- The cubs of the dens can be picked up (spell 97178 creates item 68638)
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI' WHERE `entry`=51681;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=51681;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(51681, 97178, 3, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=51681;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=51711 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (95967, 95968, 95994, 96060);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 51681, 97178, 0, 0, 9, 0, 29032, 0, 0, 0, 0, 0, '', 'Frostsaber Cub - spellclick requires quest 29032'),
(22, 1, 51711, 0, 0, 9, 0, 29038, 0, 0, 0, 0, 0, '', 'Snow-Covered Burrow - event 0 requires quest 29038'),
(22, 1, 51711, 0, 0, 29, 1, 51677, 10, 0, 0, 0, 0, '', 'Snow-Covered Burrow - event 0 requires a Winterspring Cub within 10 yards'),
(22, 1, 51711, 0, 1, 9, 0, 29039, 0, 0, 0, 0, 0, '', 'Snow-Covered Burrow - event 0 requires quest 29039'),
(22, 1, 51711, 0, 1, 29, 1, 51677, 10, 0, 0, 0, 0, '', 'Snow-Covered Burrow - event 0 requires a Winterspring Cub within 10 yards'),
(13, 1, 95967, 0, 0, 31, 0, 3, 51677, 0, 0, 0, 0, '', 'Feed Meat - target Winterspring Cub'),
(13, 1, 95968, 0, 0, 31, 0, 3, 51677, 0, 0, 0, 0, '', 'Feed Winterspring Cub - target Winterspring Cub'),
(13, 1, 95994, 0, 0, 31, 0, 3, 51677, 0, 0, 0, 0, '', 'Feed Winterspring Cub - target Winterspring Cub'),
(13, 1, 96060, 0, 0, 31, 0, 3, 51677, 0, 0, 0, 0, '', 'Winterspring Cat Toy - Signal Cub - target Winterspring Cub');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (51677, 51711);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (51677, 51681, 51711);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(51681, 0, 0, 0, 73, 0, 100, 0, 0, 0, 0, 0, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostsaber Cub - On Spellclick - Despawn'),
(51677, 0, 0, 1, 8, 0, 100, 0, 95968, 0, 0, 0, 0, 33, 51694, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Feed Winterspring Cub) - Quest Credit Shardtooth Meat'),
(51677, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Feed Winterspring Cub) - Say Line 0'),
(51677, 0, 2, 3, 8, 0, 100, 0, 95994, 0, 0, 0, 0, 33, 51700, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Feed Winterspring Cub) - Quest Credit Smoked Meat'),
(51677, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Feed Winterspring Cub) - Say Line 0'),
(51677, 0, 4, 5, 8, 0, 100, 0, 96060, 0, 0, 0, 0, 33, 51763, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Winterspring Cat Toy) - Quest Credit Toy'),
(51677, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 5, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Winterspring Cub - On Spellhit (Winterspring Cat Toy) - Play Emote 35'),
(51711, 0, 0, 1, 10, 0, 100, 0, 1, 8, 3000, 3000, 1, 33, 51711, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Snow-Covered Burrow - Player within 8 Yards - Quest Credit'),
(51711, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 51677, 15, 0, 0, 0, 0, 0, 'Snow-Covered Burrow - Player within 8 Yards - Say Line 1 (Winterspring Cub)'),
(51711, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 5, 35, 0, 0, 0, 0, 0, 19, 51677, 15, 0, 0, 0, 0, 0, 'Snow-Covered Burrow - Player within 8 Yards - Play Emote 35 (Winterspring Cub)'),
(51711, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 120, 0, 0, 0, 0, 20, 208192, 5, 0, 0, 0, 0, 0, 'Snow-Covered Burrow - Player within 8 Yards - Despawn Burrow for 2 Minutes'),
(51711, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 120, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Snow-Covered Burrow - Player within 8 Yards - Despawn for 2 Minutes');
DELETE FROM `creature_text` WHERE `CreatureID`=51677;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(51677, 0, 0, 'The %s''s strong jaws tear into the food.', 16, 0, 100, 0, 0, 0, 34521, 0, 'Winterspring Cub'),
(51677, 0, 1, 'The %s quickly finishes the food and glances around for more.', 16, 0, 100, 0, 0, 0, 34522, 0, 'Winterspring Cub'),
(51677, 0, 2, 'The %s devours the food.', 16, 0, 100, 0, 0, 0, 34519, 0, 'Winterspring Cub'),
(51677, 0, 3, 'The %s catches the food in its mouth and swallows it in one gulp.', 16, 0, 100, 0, 0, 0, 34520, 0, 'Winterspring Cub'),
(51677, 1, 0, '%s pounces on the snow-covered hare burrow.', 16, 0, 100, 0, 0, 0, 50766, 0, 'Winterspring Cub');
-- Feathers and hide for the toy, the creatures are the ones of creature_questitem (the chances are estimates)
DELETE FROM `creature_loot_template` WHERE `Item` IN (68662, 68663) AND `Entry` IN (7450, 7451, 7452, 7453, 7454, 7457, 7458, 7459, 7460, 10197);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(7450, 68662, 0, 50, 1, 1, 0, 1, 1, 'Ragged Owlbeast - Wildkin Feather'),
(7451, 68662, 0, 50, 1, 1, 0, 1, 1, 'Raging Owlbeast - Wildkin Feather'),
(7452, 68662, 0, 50, 1, 1, 0, 1, 1, 'Crazed Owlbeast - Wildkin Feather'),
(7453, 68662, 0, 50, 1, 1, 0, 1, 1, 'Moontouched Owlbeast - Wildkin Feather'),
(7454, 68662, 0, 50, 1, 1, 0, 1, 1, 'Berserk Owlbeast - Wildkin Feather'),
(7457, 68663, 0, 30, 1, 1, 0, 1, 1, 'Rogue Ice Thistle - Tough Yeti Hide'),
(7458, 68663, 0, 30, 1, 1, 0, 1, 1, 'Ice Thistle Yeti - Tough Yeti Hide'),
(7459, 68663, 0, 30, 1, 1, 0, 1, 1, 'Ice Thistle Matriarch - Tough Yeti Hide'),
(7460, 68663, 0, 30, 1, 1, 0, 1, 1, 'Ice Thistle Patriarch - Tough Yeti Hide'),
(10197, 68663, 0, 30, 1, 1, 0, 1, 1, 'Mezzir the Howler - Tough Yeti Hide');
-- One of the four daily quests is offered on a day (two sets of the same quests, the second one for Dwarves and Worgen)
DELETE FROM `quest_pool_template` WHERE `poolId` IN (388, 389);
INSERT INTO `quest_pool_template` (`poolId`, `numActive`, `description`) VALUES
(388, 1, 'Winterspring Cub - Daily Quests (1)'),
(389, 1, 'Winterspring Cub - Daily Quests (2)');
DELETE FROM `quest_pool_members` WHERE `questId` IN (29035, 29037, 29038, 29039, 29040, 29051, 29052, 29053);
INSERT INTO `quest_pool_members` (`questId`, `poolId`, `poolIndex`, `description`) VALUES
(29035, 388, 0, 'A Cub''s Cravings'),
(29037, 388, 1, '''Borrowing'' From the Winterfall'),
(29038, 388, 2, 'Hunting Practice'),
(29040, 388, 3, 'Cub''s First Toy'),
(29039, 389, 0, 'Hunting Practice'),
(29051, 389, 1, 'Cub''s First Toy'),
(29052, 389, 2, 'A Cub''s Cravings'),
(29053, 389, 3, '''Borrowing'' From the Winterfall');
-- #3356, #3357: only one of the daily quests can be done on a day, it takes 20 days (the two sets allowed two a day)
UPDATE `quest_template_addon` SET `ExclusiveGroup`=29035 WHERE `ID` IN (29035, 29037, 29038, 29039, 29040, 29051, 29052, 29053);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=13889 WHERE `ID` IN (13889, 13903, 13904, 13905, 13914, 13915, 13916, 13917);
-- #5767 Dormus: the title of the reward and the whole way to Dormus were missing.
-- The figurines of Uldum were not spawned, had no working click and the teleport had no destination, Dormus was not spawned.
-- 54 places from the player lists of 2011 (one figurine at a time, 1 of 20 is the real one, back after 8 hours: sources say 6-12 hours).
-- Dormus lives in phase 374 of the Steam Pools (area 5706), which spell 93269 "Dormus' Rage" (20 minutes) names. His place inside the area is an estimate.
DELETE FROM `achievement_reward` WHERE `ID`=5767;
INSERT INTO `achievement_reward` (`ID`, `TitleA`, `TitleH`, `ItemID`, `Sender`, `Subject`, `Text`, `MailTemplateID`) VALUES
(5767, 258, 258, 0, 0, NULL, NULL, 0);

DELETE FROM `creature` WHERE `guid` BETWEEN 469000 AND 469116;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `VerifiedBuild`) VALUES
(469000, 50409, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10671.83, 1066.65, 23.96, 0.000, 28800, 0, 0, 1, 0, 0, 1),
(469001, 50409, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10506.66, 942.78, 37.78, 2.399, 28800, 0, 0, 1, 0, 0, 1),
(469002, 50409, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10506.66, 918.00, 42.82, 4.798, 28800, 0, 0, 1, 0, 0, 1),
(469003, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10143.30, 868.45, 63.96, 0.914, 28800, 0, 0, 1, 0, 0, 1),
(469004, 50409, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10746.16, 856.07, 1.12, 3.313, 28800, 0, 0, 1, 0, 0, 1),
(469005, 50409, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10704.86, 818.90, 1.75, 5.712, 28800, 0, 0, 1, 0, 0, 1),
(469006, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10655.31, 670.25, 3.74, 1.828, 28800, 0, 0, 1, 0, 0, 1),
(469007, 50409, 1, 5034, 5673, 1, 0, 1, 169, 0, -1, 0, 0, -8871.52, 608.32, 150.58, 4.227, 28800, 0, 0, 1, 0, 0, 1),
(469008, 50409, 1, 5034, 5673, 1, 0, 1, 169, 0, -1, 0, 0, -8879.77, 595.93, 149.31, 0.343, 28800, 0, 0, 1, 0, 0, 1),
(469009, 50409, 1, 5034, 5670, 1, 0, 1, 169, 0, -1, 0, 0, -9061.46, 595.93, 149.70, 2.742, 28800, 0, 0, 1, 0, 0, 1),
(469010, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 558.77, 24.97, 5.141, 28800, 0, 0, 1, 0, 0, 1),
(469011, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10605.76, 558.77, 24.91, 1.257, 28800, 0, 0, 1, 0, 0, 1),
(469012, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 546.38, 26.82, 3.656, 28800, 0, 0, 1, 0, 0, 1),
(469013, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10820.48, 533.99, 12.46, 6.055, 28800, 0, 0, 1, 0, 0, 1),
(469014, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10894.81, 496.83, 4.59, 2.171, 28800, 0, 0, 1, 0, 0, 1),
(469015, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10886.55, 484.44, 12.44, 4.570, 28800, 0, 0, 1, 0, 0, 1),
(469016, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9887.29, 459.67, 47.29, 0.686, 28800, 0, 0, 1, 0, 0, 1),
(469017, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10498.41, 397.73, 49.05, 3.085, 28800, 0, 0, 1, 0, 0, 1),
(469018, 50409, 1, 5034, 5669, 1, 0, 1, 169, 0, -1, 0, 0, -9193.59, 385.34, 262.55, 5.484, 28800, 0, 0, 1, 0, 0, 1),
(469019, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10630.54, 385.34, 24.41, 1.600, 28800, 0, 0, 1, 0, 0, 1),
(469020, 50409, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10837.00, 385.34, 14.58, 3.999, 28800, 0, 0, 1, 0, 0, 1),
(469021, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9069.72, 372.95, 310.60, 0.115, 28800, 0, 0, 1, 0, 0, 1),
(469022, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9086.23, 360.57, 310.60, 2.514, 28800, 0, 0, 1, 0, 0, 1),
(469023, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9077.97, 348.18, 310.65, 4.913, 28800, 0, 0, 1, 0, 0, 1),
(469024, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -8912.81, 311.02, 349.06, 1.029, 28800, 0, 0, 1, 0, 0, 1),
(469025, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 88.04, 12.19, 3.428, 28800, 0, 0, 1, 0, 0, 1),
(469026, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10523.18, 75.65, 12.19, 5.827, 28800, 0, 0, 1, 0, 0, 1),
(469027, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10308.46, 63.27, 19.97, 1.943, 28800, 0, 0, 1, 0, 0, 1),
(469028, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10291.95, 50.88, 28.56, 4.342, 28800, 0, 0, 1, 0, 0, 1),
(469029, 50409, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9623.02, -35.83, 95.51, 0.458, 28800, 0, 0, 1, 0, 0, 1),
(469030, 50409, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9812.97, -35.83, 62.67, 2.857, 28800, 0, 0, 1, 0, 0, 1),
(469031, 50409, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9829.48, -35.83, 60.64, 5.256, 28800, 0, 0, 1, 0, 0, 1),
(469032, 50409, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9879.03, -35.83, 56.42, 1.372, 28800, 0, 0, 1, 0, 0, 1),
(469033, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10077.23, -85.38, 40.94, 3.771, 28800, 0, 0, 1, 0, 0, 1),
(469034, 50409, 1, 5034, 5647, 1, 0, 1, 169, 0, -1, 0, 0, -8681.57, -357.91, 187.38, 6.170, 28800, 0, 0, 1, 0, 0, 1),
(469035, 50409, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9854.26, -419.85, 122.08, 2.286, 28800, 0, 0, 1, 0, 0, 1),
(469036, 50409, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9879.03, -419.85, 123.47, 4.685, 28800, 0, 0, 1, 0, 0, 1),
(469037, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11200.36, -481.78, 115.69, 0.801, 28800, 0, 0, 1, 0, 0, 1),
(469038, 50409, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9953.36, -531.33, 124.20, 3.200, 28800, 0, 0, 1, 0, 0, 1),
(469039, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -11159.07, -593.27, 44.94, 5.599, 28800, 0, 0, 1, 0, 0, 1),
(469040, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11059.97, -667.60, 77.94, 1.715, 28800, 0, 0, 1, 0, 0, 1),
(469041, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11018.68, -679.98, 77.94, 4.114, 28800, 0, 0, 1, 0, 0, 1),
(469042, 50409, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9333.98, -692.37, 117.21, 0.230, 28800, 0, 0, 1, 0, 0, 1),
(469043, 50409, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -10118.52, -692.37, 36.98, 2.629, 28800, 0, 0, 1, 0, 0, 1),
(469044, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11010.42, -692.37, 77.94, 5.028, 28800, 0, 0, 1, 0, 0, 1),
(469045, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11315.98, -717.15, 121.01, 1.144, 28800, 0, 0, 1, 0, 0, 1),
(469046, 50409, 1, 5034, 5499, 1, 0, 1, 169, 0, -1, 0, 0, -10077.23, -766.70, 51.46, 3.543, 28800, 0, 0, 1, 0, 0, 1),
(469047, 50409, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -10944.36, -766.70, 76.13, 5.942, 28800, 0, 0, 1, 0, 0, 1),
(469048, 50409, 1, 5034, 5499, 1, 0, 1, 169, 0, -1, 0, 0, -10135.04, -779.08, 51.77, 2.058, 28800, 0, 0, 1, 0, 0, 1),
(469049, 50409, 1, 5034, 5644, 1, 0, 1, 169, 0, -1, 0, 0, -9185.33, -803.86, 136.70, 4.457, 28800, 0, 0, 1, 0, 0, 1),
(469050, 50409, 1, 5034, 5423, 1, 0, 1, 169, 0, -1, 0, 0, -9276.17, -1571.88, 65.79, 0.573, 28800, 0, 0, 1, 0, 0, 1),
(469051, 50409, 1, 5034, 5508, 1, 0, 1, 169, 0, -1, 0, 0, -10424.08, -1893.96, 84.45, 2.972, 28800, 0, 0, 1, 0, 0, 1),
(469052, 50409, 1, 5034, 5689, 1, 0, 1, 169, 0, -1, 0, 0, -9846.00, -2017.83, 15.31, 5.371, 28800, 0, 0, 1, 0, 0, 1),
(469053, 50409, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -11076.49, -2104.55, 174.28, 1.487, 28800, 0, 0, 1, 0, 0, 1),
(469054, 50410, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10671.83, 1066.65, 23.96, 0.000, 28800, 0, 0, 1, 0, 0, 1),
(469055, 50410, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10506.66, 942.78, 37.78, 2.399, 28800, 0, 0, 1, 0, 0, 1),
(469056, 50410, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10506.66, 918.00, 42.82, 4.798, 28800, 0, 0, 1, 0, 0, 1),
(469057, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10143.30, 868.45, 63.96, 0.914, 28800, 0, 0, 1, 0, 0, 1),
(469058, 50410, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10746.16, 856.07, 1.12, 3.313, 28800, 0, 0, 1, 0, 0, 1),
(469059, 50410, 1, 5034, 5602, 1, 0, 1, 169, 0, -1, 0, 0, -10704.86, 818.90, 1.75, 5.712, 28800, 0, 0, 1, 0, 0, 1),
(469060, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10655.31, 670.25, 3.74, 1.828, 28800, 0, 0, 1, 0, 0, 1),
(469061, 50410, 1, 5034, 5673, 1, 0, 1, 169, 0, -1, 0, 0, -8871.52, 608.32, 150.58, 4.227, 28800, 0, 0, 1, 0, 0, 1),
(469062, 50410, 1, 5034, 5673, 1, 0, 1, 169, 0, -1, 0, 0, -8879.77, 595.93, 149.31, 0.343, 28800, 0, 0, 1, 0, 0, 1),
(469063, 50410, 1, 5034, 5670, 1, 0, 1, 169, 0, -1, 0, 0, -9061.46, 595.93, 149.70, 2.742, 28800, 0, 0, 1, 0, 0, 1),
(469064, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 558.77, 24.97, 5.141, 28800, 0, 0, 1, 0, 0, 1),
(469065, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10605.76, 558.77, 24.91, 1.257, 28800, 0, 0, 1, 0, 0, 1),
(469066, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 546.38, 26.82, 3.656, 28800, 0, 0, 1, 0, 0, 1),
(469067, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10820.48, 533.99, 12.46, 6.055, 28800, 0, 0, 1, 0, 0, 1),
(469068, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10894.81, 496.83, 4.59, 2.171, 28800, 0, 0, 1, 0, 0, 1),
(469069, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10886.55, 484.44, 12.44, 4.570, 28800, 0, 0, 1, 0, 0, 1),
(469070, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9887.29, 459.67, 47.29, 0.686, 28800, 0, 0, 1, 0, 0, 1),
(469071, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10498.41, 397.73, 49.05, 3.085, 28800, 0, 0, 1, 0, 0, 1),
(469072, 50410, 1, 5034, 5669, 1, 0, 1, 169, 0, -1, 0, 0, -9193.59, 385.34, 262.55, 5.484, 28800, 0, 0, 1, 0, 0, 1),
(469073, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10630.54, 385.34, 24.41, 1.600, 28800, 0, 0, 1, 0, 0, 1),
(469074, 50410, 1, 5034, 5606, 1, 0, 1, 169, 0, -1, 0, 0, -10837.00, 385.34, 14.58, 3.999, 28800, 0, 0, 1, 0, 0, 1),
(469075, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9069.72, 372.95, 310.60, 0.115, 28800, 0, 0, 1, 0, 0, 1),
(469076, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9086.23, 360.57, 310.60, 2.514, 28800, 0, 0, 1, 0, 0, 1),
(469077, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -9077.97, 348.18, 310.65, 4.913, 28800, 0, 0, 1, 0, 0, 1),
(469078, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -8912.81, 311.02, 349.06, 1.029, 28800, 0, 0, 1, 0, 0, 1),
(469079, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10531.44, 88.04, 12.19, 3.428, 28800, 0, 0, 1, 0, 0, 1),
(469080, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10523.18, 75.65, 12.19, 5.827, 28800, 0, 0, 1, 0, 0, 1),
(469081, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10308.46, 63.27, 19.97, 1.943, 28800, 0, 0, 1, 0, 0, 1),
(469082, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10291.95, 50.88, 28.56, 4.342, 28800, 0, 0, 1, 0, 0, 1),
(469083, 50410, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9623.02, -35.83, 95.51, 0.458, 28800, 0, 0, 1, 0, 0, 1),
(469084, 50410, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9812.97, -35.83, 62.67, 2.857, 28800, 0, 0, 1, 0, 0, 1),
(469085, 50410, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9829.48, -35.83, 60.64, 5.256, 28800, 0, 0, 1, 0, 0, 1),
(469086, 50410, 1, 5034, 5465, 1, 0, 1, 169, 0, -1, 0, 0, -9879.03, -35.83, 56.42, 1.372, 28800, 0, 0, 1, 0, 0, 1),
(469087, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -10077.23, -85.38, 40.94, 3.771, 28800, 0, 0, 1, 0, 0, 1),
(469088, 50410, 1, 5034, 5647, 1, 0, 1, 169, 0, -1, 0, 0, -8681.57, -357.91, 187.38, 6.170, 28800, 0, 0, 1, 0, 0, 1),
(469089, 50410, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9854.26, -419.85, 122.08, 2.286, 28800, 0, 0, 1, 0, 0, 1),
(469090, 50410, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9879.03, -419.85, 123.47, 4.685, 28800, 0, 0, 1, 0, 0, 1),
(469091, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11200.36, -481.78, 115.69, 0.801, 28800, 0, 0, 1, 0, 0, 1),
(469092, 50410, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9953.36, -531.33, 124.20, 3.200, 28800, 0, 0, 1, 0, 0, 1),
(469093, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -11159.07, -593.27, 44.94, 5.599, 28800, 0, 0, 1, 0, 0, 1),
(469094, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11059.97, -667.60, 77.94, 1.715, 28800, 0, 0, 1, 0, 0, 1),
(469095, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11018.68, -679.98, 77.94, 4.114, 28800, 0, 0, 1, 0, 0, 1),
(469096, 50410, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -9333.98, -692.37, 117.21, 0.230, 28800, 0, 0, 1, 0, 0, 1),
(469097, 50410, 1, 5034, 5715, 1, 0, 1, 169, 0, -1, 0, 0, -10118.52, -692.37, 36.98, 2.629, 28800, 0, 0, 1, 0, 0, 1),
(469098, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11010.42, -692.37, 77.94, 5.028, 28800, 0, 0, 1, 0, 0, 1),
(469099, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -11315.98, -717.15, 121.01, 1.144, 28800, 0, 0, 1, 0, 0, 1),
(469100, 50410, 1, 5034, 5499, 1, 0, 1, 169, 0, -1, 0, 0, -10077.23, -766.70, 51.46, 3.543, 28800, 0, 0, 1, 0, 0, 1),
(469101, 50410, 1, 5034, 5663, 1, 0, 1, 169, 0, -1, 0, 0, -10944.36, -766.70, 76.13, 5.942, 28800, 0, 0, 1, 0, 0, 1),
(469102, 50410, 1, 5034, 5499, 1, 0, 1, 169, 0, -1, 0, 0, -10135.04, -779.08, 51.77, 2.058, 28800, 0, 0, 1, 0, 0, 1),
(469103, 50410, 1, 5034, 5644, 1, 0, 1, 169, 0, -1, 0, 0, -9185.33, -803.86, 136.70, 4.457, 28800, 0, 0, 1, 0, 0, 1),
(469104, 50410, 1, 5034, 5423, 1, 0, 1, 169, 0, -1, 0, 0, -9276.17, -1571.88, 65.79, 0.573, 28800, 0, 0, 1, 0, 0, 1),
(469105, 50410, 1, 5034, 5508, 1, 0, 1, 169, 0, -1, 0, 0, -10424.08, -1893.96, 84.45, 2.972, 28800, 0, 0, 1, 0, 0, 1),
(469106, 50410, 1, 5034, 5689, 1, 0, 1, 169, 0, -1, 0, 0, -9846.00, -2017.83, 15.31, 5.371, 28800, 0, 0, 1, 0, 0, 1),
(469107, 50410, 1, 5034, 5034, 1, 0, 1, 169, 0, -1, 0, 0, -11076.49, -2104.55, 174.28, 1.487, 28800, 0, 0, 1, 0, 0, 1),
(469108, 50245, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5700.00, 630.00, 163.23, 2.980, 300, 0, 0, 1, 0, 0, 1),
(469109, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5712.00, 618.00, 163.29, 1.100, 300, 5, 0, 1, 0, 1, 1),
(469110, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5716.00, 644.00, 163.30, 4.200, 300, 5, 0, 1, 0, 1, 1),
(469111, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5692.00, 646.00, 163.26, 5.600, 300, 5, 0, 1, 0, 1, 1),
(469112, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5688.00, 622.00, 162.30, 0.400, 300, 5, 0, 1, 0, 1, 1),
(469113, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5726.00, 632.00, 163.35, 3.000, 300, 5, 0, 1, 0, 1, 1),
(469114, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5742.00, 650.00, 163.31, 2.200, 300, 5, 0, 1, 0, 1, 1),
(469115, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5748.00, 622.00, 164.91, 0.700, 300, 5, 0, 1, 0, 1, 1),
(469116, 50249, 1, 357, 5706, 1, 0, 1, 374, 0, -1, 0, 0, -5764.00, 640.00, 163.44, 5.100, 300, 5, 0, 1, 0, 1, 1);

-- One pool for both kinds: the real ones have 5 % together (54 x 0.0926), else one of the fake ones appears.
-- No pools inside a pool: the core does not spawn anything if the same child pool is drawn again, the figurines would be gone after the first click.
DELETE FROM `pool_template` WHERE `entry` BETWEEN 469000 AND 469002;
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(469000, 1, 'Mysterious Camel Figurine - real or fake');
DELETE FROM `pool_members` WHERE (`type`=0 AND `spawnId` BETWEEN 469000 AND 469107) OR (`type`=2 AND `spawnId` IN (469001, 469002));
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`) VALUES
(0, 469000, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 1'),
(0, 469001, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 2'),
(0, 469002, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 3'),
(0, 469003, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 4'),
(0, 469004, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 5'),
(0, 469005, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 6'),
(0, 469006, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 7'),
(0, 469007, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 8'),
(0, 469008, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 9'),
(0, 469009, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 10'),
(0, 469010, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 11'),
(0, 469011, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 12'),
(0, 469012, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 13'),
(0, 469013, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 14'),
(0, 469014, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 15'),
(0, 469015, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 16'),
(0, 469016, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 17'),
(0, 469017, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 18'),
(0, 469018, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 19'),
(0, 469019, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 20'),
(0, 469020, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 21'),
(0, 469021, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 22'),
(0, 469022, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 23'),
(0, 469023, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 24'),
(0, 469024, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 25'),
(0, 469025, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 26'),
(0, 469026, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 27'),
(0, 469027, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 28'),
(0, 469028, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 29'),
(0, 469029, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 30'),
(0, 469030, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 31'),
(0, 469031, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 32'),
(0, 469032, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 33'),
(0, 469033, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 34'),
(0, 469034, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 35'),
(0, 469035, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 36'),
(0, 469036, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 37'),
(0, 469037, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 38'),
(0, 469038, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 39'),
(0, 469039, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 40'),
(0, 469040, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 41'),
(0, 469041, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 42'),
(0, 469042, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 43'),
(0, 469043, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 44'),
(0, 469044, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 45'),
(0, 469045, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 46'),
(0, 469046, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 47'),
(0, 469047, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 48'),
(0, 469048, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 49'),
(0, 469049, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 50'),
(0, 469050, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 51'),
(0, 469051, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 52'),
(0, 469052, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 53'),
(0, 469053, 469000, 0.0925926, 'Mysterious Camel Figurine (real) 54'),
(0, 469054, 469000, 0, 'Mysterious Camel Figurine (fake) 1'),
(0, 469055, 469000, 0, 'Mysterious Camel Figurine (fake) 2'),
(0, 469056, 469000, 0, 'Mysterious Camel Figurine (fake) 3'),
(0, 469057, 469000, 0, 'Mysterious Camel Figurine (fake) 4'),
(0, 469058, 469000, 0, 'Mysterious Camel Figurine (fake) 5'),
(0, 469059, 469000, 0, 'Mysterious Camel Figurine (fake) 6'),
(0, 469060, 469000, 0, 'Mysterious Camel Figurine (fake) 7'),
(0, 469061, 469000, 0, 'Mysterious Camel Figurine (fake) 8'),
(0, 469062, 469000, 0, 'Mysterious Camel Figurine (fake) 9'),
(0, 469063, 469000, 0, 'Mysterious Camel Figurine (fake) 10'),
(0, 469064, 469000, 0, 'Mysterious Camel Figurine (fake) 11'),
(0, 469065, 469000, 0, 'Mysterious Camel Figurine (fake) 12'),
(0, 469066, 469000, 0, 'Mysterious Camel Figurine (fake) 13'),
(0, 469067, 469000, 0, 'Mysterious Camel Figurine (fake) 14'),
(0, 469068, 469000, 0, 'Mysterious Camel Figurine (fake) 15'),
(0, 469069, 469000, 0, 'Mysterious Camel Figurine (fake) 16'),
(0, 469070, 469000, 0, 'Mysterious Camel Figurine (fake) 17'),
(0, 469071, 469000, 0, 'Mysterious Camel Figurine (fake) 18'),
(0, 469072, 469000, 0, 'Mysterious Camel Figurine (fake) 19'),
(0, 469073, 469000, 0, 'Mysterious Camel Figurine (fake) 20'),
(0, 469074, 469000, 0, 'Mysterious Camel Figurine (fake) 21'),
(0, 469075, 469000, 0, 'Mysterious Camel Figurine (fake) 22'),
(0, 469076, 469000, 0, 'Mysterious Camel Figurine (fake) 23'),
(0, 469077, 469000, 0, 'Mysterious Camel Figurine (fake) 24'),
(0, 469078, 469000, 0, 'Mysterious Camel Figurine (fake) 25'),
(0, 469079, 469000, 0, 'Mysterious Camel Figurine (fake) 26'),
(0, 469080, 469000, 0, 'Mysterious Camel Figurine (fake) 27'),
(0, 469081, 469000, 0, 'Mysterious Camel Figurine (fake) 28'),
(0, 469082, 469000, 0, 'Mysterious Camel Figurine (fake) 29'),
(0, 469083, 469000, 0, 'Mysterious Camel Figurine (fake) 30'),
(0, 469084, 469000, 0, 'Mysterious Camel Figurine (fake) 31'),
(0, 469085, 469000, 0, 'Mysterious Camel Figurine (fake) 32'),
(0, 469086, 469000, 0, 'Mysterious Camel Figurine (fake) 33'),
(0, 469087, 469000, 0, 'Mysterious Camel Figurine (fake) 34'),
(0, 469088, 469000, 0, 'Mysterious Camel Figurine (fake) 35'),
(0, 469089, 469000, 0, 'Mysterious Camel Figurine (fake) 36'),
(0, 469090, 469000, 0, 'Mysterious Camel Figurine (fake) 37'),
(0, 469091, 469000, 0, 'Mysterious Camel Figurine (fake) 38'),
(0, 469092, 469000, 0, 'Mysterious Camel Figurine (fake) 39'),
(0, 469093, 469000, 0, 'Mysterious Camel Figurine (fake) 40'),
(0, 469094, 469000, 0, 'Mysterious Camel Figurine (fake) 41'),
(0, 469095, 469000, 0, 'Mysterious Camel Figurine (fake) 42'),
(0, 469096, 469000, 0, 'Mysterious Camel Figurine (fake) 43'),
(0, 469097, 469000, 0, 'Mysterious Camel Figurine (fake) 44'),
(0, 469098, 469000, 0, 'Mysterious Camel Figurine (fake) 45'),
(0, 469099, 469000, 0, 'Mysterious Camel Figurine (fake) 46'),
(0, 469100, 469000, 0, 'Mysterious Camel Figurine (fake) 47'),
(0, 469101, 469000, 0, 'Mysterious Camel Figurine (fake) 48'),
(0, 469102, 469000, 0, 'Mysterious Camel Figurine (fake) 49'),
(0, 469103, 469000, 0, 'Mysterious Camel Figurine (fake) 50'),
(0, 469104, 469000, 0, 'Mysterious Camel Figurine (fake) 51'),
(0, 469105, 469000, 0, 'Mysterious Camel Figurine (fake) 52'),
(0, 469106, 469000, 0, 'Mysterious Camel Figurine (fake) 53'),
(0, 469107, 469000, 0, 'Mysterious Camel Figurine (fake) 54');

UPDATE `creature_template` SET `npcflag`=16777216, `AIName`='SmartAI' WHERE `entry`=50410;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=50245;
UPDATE `creature_template_addon` SET `auras`='93237' WHERE `entry`=50245;

-- Sandstorm (93473) stuns the player, not the figurine
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (50409, 50410);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(50409, 93473, 2, 0),
(50410, 94793, 0, 0);

DELETE FROM `spell_target_position` WHERE `ID`=93471 AND `EffectIndex`=0;
INSERT INTO `spell_target_position` (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`, `Orientation`, `VerifiedBuild`) VALUES
(93471, 0, 1, -5785, 622, 164.41, 0.095, 0);

DELETE FROM `smart_scripts` WHERE (`source_type`=0 AND `entryorguid` IN (50245, 50409, 50410)) OR (`source_type`=9 AND `entryorguid` IN (5040900, 5041000));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(50409, 0, 0, 1, 73, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Spellclick - Remove Npc Flag Spellclick'),
(50409, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 5040900, 2, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Spellclick (Link) - Run Script'),
(50409, 0, 2, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Respawn - Set Npc Flag Spellclick'),
(5040900, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 93472, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Cast Sandstorm (screen effect)'),
(5040900, 9, 1, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 11, 94966, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Cast Dormus See Aura Force Cast'),
(5040900, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 93471, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Cast Sandstorm (teleport)'),
(5040900, 9, 3, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Despawn'),
(50410, 0, 0, 1, 73, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Spellclick - Remove Npc Flag Spellclick'),
(50410, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 5041000, 2, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Spellclick (Link) - Run Script'),
(50410, 0, 2, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Respawn - Set Npc Flag Spellclick'),
(5041000, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 94799, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Cast Transform: Camel Dust Pile'),
(5041000, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 56, 67444, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Add Crumbled Statue Remnants'),
(5041000, 9, 2, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mysterious Camel Figurine - On Script - Despawn'),
(50245, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dormus the Camel-Hoarder - On Aggro - Say Line 0'),
(50245, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 9000, 13000, 0, 11, 93249, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Dormus the Camel-Hoarder - In Combat - Cast Camel Smash'),
(50245, 0, 2, 0, 0, 0, 100, 0, 10000, 14000, 15000, 20000, 0, 86, 93568, 2, 19, 50249, 50, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Dormus the Camel-Hoarder - In Combat - Closest Camel Casts Spit');

DELETE FROM `creature_text` WHERE `CreatureID`=50245;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(50245, 0, 0, 'You want take Dormus camels?  NO!  MY CAMELS!  DORMUS KILL YOU!!!', 14, 0, 100, 0, 0, 0, 0, 49998, 0, 'Dormus the Camel-Hoarder - Aggro');

DELETE FROM `phase_area` WHERE `AreaId`=5706 AND `PhaseId`=374;
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5706, 374, 'Steam Pools - Dormus the Camel-Hoarder');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=374 AND `SourceEntry`=5706;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 374, 5706, 0, 0, 1, 0, 93269, 0, 0, 0, 0, 0, '', 'Steam Pools - Dormus if the player has Dormus\' Rage');

-- The phase starts and ends with the aura (the original casts 82238, update phase shift)
DELETE FROM `spell_script_names` WHERE `spell_id`=93269;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(93269, 'spell_uldum_dormus_rage');
-- ------------------------------------------------------------------
-- 5364 "Don't Want No Zombies on My Lawn", 5365 "Bloom and Doom": Peacebloom vs. Ghouls (quests 28733, 28617, 28744, 28747, 28748, 28751)
-- The script zone_hillsbrad_foothills.cpp now has all levels and the endless mode, these are its missing bindings
-- ------------------------------------------------------------------
-- The daily quest was offered without the five quests before it
UPDATE `quest_template_addon` SET `PrevQuestID`=28748 WHERE `ID`=28751;

-- Plants: same values as the plants of the first levels (49193, 49200, 49618)
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `faction`=2263, `unit_flags`=256, `unit_flags2`=67174400 WHERE `entry` IN (49205,49207,49474);
-- Strangler Vine Seeds: same values as the Freezya Seeds (49604)
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=768, `unit_flags2`=67110912, `ScriptName`='npc_brazie_vehicle_notifier' WHERE `entry`=49560;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=49560;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (49560,92339,1,0);
-- Abomination and Warden Stillwater: same values as the zombies (49209, 49232), the walk speeds are estimates
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `faction`=2102, `unit_flags`=256, `unit_flags2`=67110912, `speed_walk`=0.4, `speed_run`=0.2857, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49694;
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `faction`=2102, `unit_flags`=256, `unit_flags2`=67110912, `speed_walk`=0.2, `speed_run`=0.2857, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49819;

DELETE FROM `creature_text` WHERE `CreatureID`=49819;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(49819,0,0,'Enough fooling around. It''s time for some hands-on management!',14,0,100,0,0,0,49986,0,'Warden Stillwater - Appears'),
(49819,1,0,'What?! No! This lawn... was... mine...',14,0,100,0,0,0,49987,0,'Warden Stillwater - Death');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (91704,91710,92157,92340,92767);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(91704,'spell_brazie_summon_plant'),
(91710,'spell_brazie_summon_plant'),
(92157,'spell_brazie_summon_plant'),
(92340,'spell_brazie_create_random_seed_sack'),
(92767,'spell_brazie_create_random_seed_sack');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (91704,91710,92157,92159,92340,92767);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=92084 AND `ElseGroup`=2;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=92084 AND `ElseGroup` IN (3,4,5);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,91704,0,0,31,0,3,49190,0,0,0,0,'','Plant Rocknut - Target Empty Spot'),
(13,2,91710,0,0,31,0,3,49190,0,0,0,0,'','Plant Strangler Vine - Target Empty Spot'),
(13,2,92157,0,0,31,0,3,49190,0,0,0,0,'','Plant Pumpkin Bomb - Target Empty Spot'),
(13,3,92159,0,0,31,0,3,49209,0,0,0,0,'','Pumpkin Explosion - Target Zombie'),
(13,3,92159,0,1,31,0,3,49232,0,0,0,0,'','Pumpkin Explosion - Target Ghoul'),
(13,3,92159,0,2,31,0,3,49694,0,0,0,0,'','Pumpkin Explosion - Target Abomination'),
(13,3,92159,0,3,31,0,3,49819,0,0,0,0,'','Pumpkin Explosion - Target Warden Stillwater'),
(13,1,92340,0,0,31,0,3,49176,0,0,0,0,'','Create Random Strangler Vine Seeds - Target Brazie the Botanist'),
(13,1,92767,0,0,31,0,3,49176,0,0,0,0,'','Create Warden Stillwater - Target Brazie the Botanist'),
(13,1,92084,0,2,31,0,3,49694,0,0,0,0,'','Plague Gas - Target Abomination'),
(13,2,92084,0,3,31,0,3,49205,0,0,0,0,'','Plague Gas - Target Rocknut'),
(13,2,92084,0,4,31,0,3,49207,0,0,0,0,'','Plague Gas - Target Strangler Vine'),
(13,2,92084,0,5,31,0,3,49474,0,0,0,0,'','Plague Gas - Target Pumpkin Bomb');

DELETE FROM `achievement_criteria_data` WHERE `criteria_id` IN (15941,16087,16088);
INSERT INTO `achievement_criteria_data` (`criteria_id`,`type`,`value1`,`value2`,`ScriptName`) VALUES
(15941,11,0,0,'achievement_bloom_and_doom_sunflowers_vines'),
(16087,11,0,0,'achievement_bloom_and_doom_no_rocknuts'),
(16088,11,0,0,'achievement_bloom_and_doom_sunflowers_rocknuts_pumpkins');
