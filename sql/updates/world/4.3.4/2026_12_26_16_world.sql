-- Achievements of the cluster "general": professions, fishing, cooking, pets, mounts, tabards

-- Fishing dailies of the cities (5476, 5477, 5847, 5848, 5849, 5850 and the metas 5851, 5852)
-- The wanted fish had no row in any fishing table, so these dailies could not be finished. The areas are those of the markers of the quests (quest_poi_points).
-- Quest rows do not suppress the normal catch of the zone. ESTIMATE: chances (50 % for five or more, 40 % for two to four, 25 % for one fish), as the existing quest rows with 20 to 50 %
DELETE FROM `fishing_loot_template` WHERE `Item` IN (58503, 58787, 58856, 58899, 58945, 58946, 58951, 69931, 69932, 69933, 69912, 69914, 69987, 69934, 69956, 69964, 69967, 69901, 69905, 69909);
INSERT INTO `fishing_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(5314, 58503, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 26414'),
(5346, 58503, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 26414'),
(5316, 58787, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 26420'),
(1617, 58856, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 26488'),
(61, 58899, 0, 40, 1, 0, 1, 0, 1, 1, 'Quest 26536'),
(5332, 58945, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 26556'),
(5171, 58946, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 26557'),
(814, 58951, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 26588'),
(815, 58951, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 26588'),
(212, 69931, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29342'),
(1537, 69932, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29343'),
(1537, 69933, 0, 40, 1, 0, 1, 0, 1, 1, 'Quest 29344'),
(1657, 69912, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29323'),
(1657, 69914, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29324'),
(702, 69987, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29359'),
(2322, 69987, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29359'),
(5345, 69934, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29345'),
(1638, 69934, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29345'),
(1640, 69956, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29346'),
(1638, 69956, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29346'),
(223, 69964, 0, 40, 1, 0, 1, 0, 1, 1, 'Quest 29348'),
(223, 69967, 0, 40, 1, 0, 1, 0, 1, 1, 'Quest 29348'),
(1497, 69901, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29317'),
(810, 69905, 0, 50, 1, 0, 1, 0, 1, 1, 'Quest 29319'),
(162, 69909, 0, 25, 1, 0, 1, 0, 1, 1, 'Quest 29320');

-- 26420 Diggin' For Worms, 26557 A Staggering Effort, 29320 Like Pike?: the fish only bites while the bait of the quest is on the line (auras of the items 58788, 58949, 69907)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=3 AND ((`SourceGroup`=5316 AND `SourceEntry`=58787) OR (`SourceGroup`=5171 AND `SourceEntry`=58946) OR (`SourceGroup`=162 AND `SourceEntry`=69909));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(3, 5316, 58787, 0, 0, 1, 0, 80534, 0, 0, 0, 0, 0, '', 'Fishing - Crystal Bass only with the aura of the Overgrown Earthworm'),
(3, 5171, 58946, 0, 0, 1, 0, 80868, 0, 0, 0, 0, 0, '', 'Fishing - Sandy Carp only with the aura of the Stag Eye'),
(3, 162, 69909, 0, 0, 1, 0, 99315, 0, 0, 0, 0, 0, '', 'Fishing - Pike of Brightwater Lake only with the aura of the Corpse Worm');

-- 5474, 5841, 5847, 5848: 26177 Feeling Crabby?, 29325 A Slippery Snack, 29352 A Fowl Shortage: the animals are spawned, but could not be picked up
-- 5474, 5475, 5844, 5849, 5850: 26177, 26226 Crawfish Creole, 29333 Escargot A Go-Go, 29349 Craving Crayfish, 29322 Time for Slime: a click makes the animal cast the second spell on the player,
-- which creates the item after 500 ms. The animal despawned 1 ms after the click and so broke off its own spell: no item. It now leaves after 1 second and cannot be clicked again until then.
-- The spells of the Baby Octopus and the Dun Morogh Chicken are instant, there the animal may leave at once
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `AIName`='SmartAI' WHERE `entry` IN (42339, 53522, 53568);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (42339, 53522, 53568);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(42339, 78974, 1, 0),
(42339, 78975, 2, 0),
(53522, 99339, 1, 0),
(53522, 99340, 2, 0),
(53568, 99486, 1, 0),
(53568, 99487, 2, 0);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (42339, 42548, 53517, 53522, 53526, 53561, 53568);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42339, 0, 0, 1, 8, 0, 100, 512, 78974, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Canal Crab - On spell hit of the pick up spell - Despawn in 1 second'),
(42339, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Canal Crab - Linked - Remove the click flag'),
(42548, 0, 0, 1, 8, 0, 100, 512, 79276, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Muddy Crawfish - On spell hit of the pick up spell - Despawn in 1 second'),
(42548, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Muddy Crawfish - Linked - Remove the click flag'),
(53517, 0, 0, 1, 8, 0, 100, 512, 99325, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Squirming Slime Mold - On spell hit of the pick up spell - Despawn in 1 second'),
(53517, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Squirming Slime Mold - Linked - Remove the click flag'),
(53526, 0, 0, 1, 8, 0, 100, 512, 99356, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Brightwater Snail - On spell hit of the pick up spell - Despawn in 1 second'),
(53526, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Brightwater Snail - Linked - Remove the click flag'),
(53561, 0, 0, 1, 8, 0, 100, 512, 99471, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stonebull Crayfish - On spell hit of the pick up spell - Despawn in 1 second'),
(53561, 0, 1, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stonebull Crayfish - Linked - Remove the click flag'),
(53522, 0, 0, 0, 8, 0, 100, 512, 99339, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Baby Octopus - On spell hit of the pick up spell - Despawn'),
(53568, 0, 0, 0, 8, 0, 100, 512, 99486, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dun Morogh Chicken - On spell hit of the pick up spell - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (42339, 53522, 53568);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 42339, 78974, 0, 0, 8, 0, 26177, 0, 0, 1, 0, 0, '', 'Canal Crab - Click only while quest 26177 is not rewarded'),
(18, 42339, 78974, 0, 0, 9, 0, 26177, 0, 0, 0, 0, 0, '', 'Canal Crab - Click only with quest 26177'),
(18, 42339, 78975, 0, 0, 8, 0, 26177, 0, 0, 1, 0, 0, '', 'Canal Crab - Click only while quest 26177 is not rewarded'),
(18, 42339, 78975, 0, 0, 9, 0, 26177, 0, 0, 0, 0, 0, '', 'Canal Crab - Click only with quest 26177'),
(18, 53522, 99339, 0, 0, 8, 0, 29325, 0, 0, 1, 0, 0, '', 'Baby Octopus - Click only while quest 29325 is not rewarded'),
(18, 53522, 99339, 0, 0, 9, 0, 29325, 0, 0, 0, 0, 0, '', 'Baby Octopus - Click only with quest 29325'),
(18, 53522, 99340, 0, 0, 8, 0, 29325, 0, 0, 1, 0, 0, '', 'Baby Octopus - Click only while quest 29325 is not rewarded'),
(18, 53522, 99340, 0, 0, 9, 0, 29325, 0, 0, 0, 0, 0, '', 'Baby Octopus - Click only with quest 29325'),
(18, 53568, 99486, 0, 0, 8, 0, 29352, 0, 0, 1, 0, 0, '', 'Dun Morogh Chicken - Click only while quest 29352 is not rewarded'),
(18, 53568, 99486, 0, 0, 9, 0, 29352, 0, 0, 0, 0, 0, '', 'Dun Morogh Chicken - Click only with quest 29352'),
(18, 53568, 99487, 0, 0, 8, 0, 29352, 0, 0, 1, 0, 0, '', 'Dun Morogh Chicken - Click only while quest 29352 is not rewarded'),
(18, 53568, 99487, 0, 0, 9, 0, 29352, 0, 0, 0, 0, 0, '', 'Dun Morogh Chicken - Click only with quest 29352');

-- 5847: 29344 Fish fer Squirky. The feeding spell 99431 had no allowed target and Squirky gave no credit 53543
-- 5850: 29361 Moat Monster!. Spell 99511 summons at a Moat Monster Spawn Loc 53591, spell 99508 hits the Moat Monster 53590, both without a target entry
-- 5477: 26572 A Golden Opportunity. Spell 80962 kills the Golden Stonefish 43331 around the player, without the entry it hit nothing or everything
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (99431, 99511, 99508, 80962);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 99431, 0, 0, 31, 0, 3, 53544, 0, 0, 0, 0, '', 'Feed Squirky - targets Squirky'),
(13, 1, 99511, 0, 0, 31, 0, 3, 53591, 0, 0, 0, 0, '', 'Alliance Decoy - summon at a Moat Monster Spawn Loc'),
(13, 1, 99508, 0, 0, 31, 0, 3, 53590, 0, 0, 0, 0, '', 'Toss Frog - targets the Moat Monster'),
(13, 1, 80962, 0, 0, 31, 0, 3, 43331, 0, 0, 0, 0, '', 'Catch Golden Stonefish - targets Golden Stonefish');

-- 5841, 5842, 5477 (too easy): the items of 29351 A Round for the Guards, 29318 Ribs for the Sentinels and 26572 A Golden Opportunity gave their credit or fillet with every unit as target
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry` IN (99479, 99307, 80948);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 99479, 0, 0, 31, 1, 3, 5595, 0, 0, 0, 0, '', 'Ironforge Rations - only on an Ironforge Guard'),
(17, 0, 99307, 0, 0, 31, 1, 3, 4262, 0, 0, 0, 0, '', 'Ribs for the Sentinels - only on a Darnassus Sentinel'),
(17, 0, 80948, 0, 0, 31, 1, 3, 39464, 0, 0, 0, 0, '', 'Fillet Knife - only on a Drowned Thunder Lizard');

-- 5847: 29347 Live Bait: the Crayfish Attack trigger in Helm's Bed Lake puts the crayfish (99424, credit 53612) on a player who wears the bait 99435 and swims, Cook Ghilm takes them (credit 53551).
-- 5841: 29356 I Need to Cask a Favor: Daryl Riknussun takes the cask (aura 99491, credit 53574). Both cooks take the aura away with the cancel spell of the client data (99451, 99493).
-- 29344 and 29361: credits for the fed Squirky and the fed Moat Monster. ESTIMATE: distances (90 yd around the trigger in the lake, 8 yd around the cooks)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (53544, 53553, 53590, 1355, 5159);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (53544, 53553, 53590, 1355, 5159);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(53544, 0, 0, 0, 8, 0, 100, 512, 99431, 0, 0, 0, 0, 33, 53543, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Squirky - On spell hit \'Feed Squirky\' - Quest credit \'Fish fer Squirky\''),
(53590, 0, 0, 0, 8, 0, 100, 512, 99508, 0, 0, 0, 0, 11, 99513, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Moat Monster - On spell hit \'Toss Frog\' - Cast the credit spell'),
(53553, 0, 0, 0, 10, 0, 100, 0, 1, 90, 1000, 1000, 1, 11, 99424, 34, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Crayfish Attack - Player with bait in the water - Cast \'Catch Crayfish\''),
(1355, 0, 0, 1, 10, 0, 100, 0, 1, 8, 1000, 1000, 1, 33, 53551, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Cook Ghilm - Player with crayfish within 8 yd - Quest credit \'Live Bait\''),
(1355, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 99451, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Cook Ghilm - Linked - Cast \'Cancel Catch Crayfish\''),
(5159, 0, 0, 1, 10, 0, 100, 0, 1, 8, 1000, 1000, 1, 33, 53574, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Daryl Riknussun - Player with the cask within 8 yd - Quest credit \'I Need to Cask a Favor\''),
(5159, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 99493, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Daryl Riknussun - Linked - Cast \'Cancel Deliver Beer\'');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceId`=0 AND `SourceEntry` IN (53553, 1355, 5159);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 53553, 0, 0, 1, 0, 99435, 0, 0, 0, 0, 0, '', 'Crayfish Attack - Invoker has \'Grimnur\'s Bait\''),
(22, 1, 53553, 0, 0, 40, 0, 0, 0, 0, 0, 0, 0, '', 'Crayfish Attack - Invoker is in water'),
(22, 1, 53553, 0, 0, 9, 0, 29347, 0, 0, 0, 0, 0, '', 'Crayfish Attack - Invoker has quest 29347'),
(22, 1, 1355, 0, 0, 1, 0, 99424, 0, 0, 0, 0, 0, '', 'Cook Ghilm - Invoker has caught crayfish'),
(22, 1, 1355, 0, 0, 9, 0, 29347, 0, 0, 0, 0, 0, '', 'Cook Ghilm - Invoker has quest 29347'),
(22, 1, 5159, 0, 0, 1, 0, 99491, 0, 0, 0, 0, 0, '', 'Daryl Riknussun - Invoker carries the cask'),
(22, 1, 5159, 0, 0, 9, 0, 29356, 0, 0, 0, 0, 0, '', 'Daryl Riknussun - Invoker has quest 29356');

-- 5850: 29361 Moat Monster!: the Moat Monster Feeding Kit 69999 (openable) was empty, and the spell focus 1725 both spells ask for did not exist.
-- The template is the row of the client cache (Ruins of Lordaeron Moat). ESTIMATE: positions, one focus above each of the nine spawned trigger creatures 53591 at the water surface (z 52.2)
DELETE FROM `item_loot_template` WHERE `Entry`=69999;
INSERT INTO `item_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(69999, 69998, 0, 100, 0, 0, 1, 0, 1, 1, 'Moat Monster Feeding Kit - Alliance Decoy Kit'),
(69999, 69995, 0, 100, 0, 0, 1, 0, 1, 1, 'Moat Monster Feeding Kit - Bloated Frog');
DELETE FROM `gameobject_template` WHERE `entry`=208879;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data3`, `Data6`, `AIName`, `ScriptName`, `VerifiedBuild`) VALUES
(208879, 8, 2770, 'Ruins of Lordaeron Moat', '', '', '', 0.5, 1725, 10, 1, -1, '', '', 0);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 271020 AND 271028;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(271020, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1739.43, 272.99, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271021, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1750.8, 263.8, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271022, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1766.2, 263.6, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271023, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1761.28, 258.24, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271024, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1757.59, 249.02, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271025, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1757.5, 228.17, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271026, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1750.78, 211.32, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271027, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1763.92, 216.32, 52.2, 0, 0, 0, 0, 1, 300, 255, 1),
(271028, 208879, 0, 0, 0, 1, 0, 1, 169, 0, -1, 1738.07, 202.3, 52.2, 0, 0, 0, 0, 1, 300, 255, 1);

-- 5847: 29350 The Gnomish Bait-o-Matic: the Rat Traps of the Deeprun Tram were not spawned (positions of a sniffed 4.x world database)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 271000 AND 271017;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(271000, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -18.8099, 28.2515, -4.2974, 0, 0, 0, 0, 1, 120, 255, 1),
(271001, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -81.3202, 22.3011, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271002, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -77.9571, 45.4724, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271003, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -63.6921, -15.5929, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271004, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 9.7271, -23.8436, -13.8634, 0, 0, 0, 0, 1, 120, 255, 1),
(271005, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 21.2457, 17.0886, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271006, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -0.5995, 33.5891, -13.8634, 0, 0, 0, 0, 1, 120, 255, 1),
(271007, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 37.1682, 44.6562, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271008, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -55.1646, -37.4373, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271009, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 21.6501, -15.2516, -4.2974, 0, 0, 0, 0, 1, 120, 255, 1),
(271010, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -65.4945, -11.3181, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271011, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -25.8131, -24.3896, -4.2974, 0, 0, 0, 0, 1, 120, 255, 1),
(271012, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 16.4415, 46.0751, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271013, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -80.1594, -5.485, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271014, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -62.2987, 0.4385, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271015, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, -18.2265, -5.1971, -4.2974, 0, 0, 0, 0, 1, 120, 255, 1),
(271016, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 40.0194, -25.9875, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1),
(271017, 208864, 369, 0, 0, 1, 0, 1, 169, 0, -1, 14.7183, -37.3092, -4.2973, 0, 0, 0, 0, 1, 120, 255, 1);

-- 5475: 26235 Even Thieves Get Hungry: the Orgrimmar Thief was not spawned
-- ESTIMATE: positions in the middle of the marker rings of the quest (quest_poi_points), heights from the navigation mesh, respawn 2 minutes
DELETE FROM `creature` WHERE `guid` BETWEEN 471000 AND 471011;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(471000, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1697, -4343, 21.4, 0, 120, 8, 0, 1, 0, 1),
(471001, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2077, -4813, 27.9, 0, 120, 8, 0, 1, 0, 1),
(471002, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2029, -4653, 29, 0, 120, 8, 0, 1, 0, 1),
(471003, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1767, -4532, 25.8, 0, 120, 8, 0, 1, 0, 1),
(471004, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1952, -4405, 24.5, 0, 120, 8, 0, 1, 0, 1),
(471005, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1797, -4304, -25.3, 0, 120, 8, 0, 1, 0, 1),
(471006, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1824, -4380, -26.4, 0, 120, 8, 0, 1, 0, 1),
(471007, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1507, -4374, 22.7, 0, 120, 8, 0, 1, 0, 1),
(471008, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1954, -4230, 37.5, 0, 120, 8, 0, 1, 0, 1),
(471009, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2447, -4857, 137.8, 0, 120, 8, 0, 1, 0, 1),
(471010, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2340, -4765, 123.9, 0, 120, 8, 0, 1, 0, 1),
(471011, 42594, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2225, -4603, 91.1, 0, 120, 8, 0, 1, 0, 1);

-- 5474, 5476, 5477, 5841, 5842, 5850 (too easy): one of the five dailies is offered per day in every other city.
-- Four cities had no pool at all, Stormwind (369) offered five and Undercity (368) two fishing dailies per day
UPDATE `quest_pool_template` SET `numActive`=1, `description`='Armand Cromwell <Fishing Trainer> - Daily Quests' WHERE `poolId`=368;
UPDATE `quest_pool_template` SET `numActive`=1, `description`='Catherine Leland <Fishing Supplies> - Daily Quests' WHERE `poolId`=369;
DELETE FROM `quest_pool_template` WHERE `poolId` IN (384, 385, 386, 387);
INSERT INTO `quest_pool_template` (`poolId`, `numActive`, `description`) VALUES
(384, 1, 'Robby Flay <Head Chef> - Daily Quests'),
(385, 1, 'Razgar <Master Angler> - Daily Quests'),
(386, 1, 'Daryl Riknussun <Cooking Trainer> - Daily Quests'),
(387, 1, 'Alegorn <Cooking Trainer> - Daily Quests');
DELETE FROM `quest_pool_members` WHERE `questId` IN (26153, 26177, 26183, 26190, 26192, 26543, 26556, 26557, 26572, 26588, 29351, 29352, 29353, 29355, 29356, 29313, 29314, 29316, 29318, 29357);
INSERT INTO `quest_pool_members` (`questId`, `poolId`, `poolIndex`, `description`) VALUES
(26153, 384, 0, 'Penny\'s Pumpkin Pancakes'),
(26177, 384, 1, 'Feeling Crabby?'),
(26183, 384, 2, 'The King\'s Cider'),
(26190, 384, 3, 'A Fisherman\'s Feast'),
(26192, 384, 4, 'Orphans Like Cookies Too!'),
(26543, 385, 0, 'Clammy Hands'),
(26556, 385, 1, 'No Dumping Allowed'),
(26557, 385, 2, 'A Staggering Effort'),
(26572, 385, 3, 'A Golden Opportunity'),
(26588, 385, 4, 'A Furious Catch'),
(29351, 386, 0, 'A Round for the Guards'),
(29352, 386, 1, 'A Fowl Shortage'),
(29353, 386, 2, 'Keepin\' the Haggis Flowin\''),
(29355, 386, 3, 'Can\'t Get Enough Spice Bread'),
(29356, 386, 4, 'I Need to Cask a Favor'),
(29313, 387, 0, 'The Secret to Perfect Kimchi'),
(29314, 387, 1, 'Remembering the Ancestors'),
(29316, 387, 2, 'Back to Basics'),
(29318, 387, 3, 'Ribs for the Sentinels'),
(29357, 387, 4, 'Spice Bread Aplenty');

-- 5475 (too easy): 26234 is the troll version of 26233 Stealing From Our Own. It stood in no pool, so trolls got it every day beside the daily of the pool. Same index as 26233: both come on the same day
DELETE FROM `quest_pool_members` WHERE `questId`=26234;
INSERT INTO `quest_pool_members` (`questId`, `poolId`, `poolIndex`, `description`) VALUES
(26234, 361, 4, 'Stealing From Our Own');

-- 1257 The Scavenger (part of 1516): Bloodsail Wreckage was not spawned anywhere
-- Positions of the coast of Stranglethorn from the reference database AzerothCore, checked against the terrain (sea level 0, ground 2 to 16 yd below)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 271030 AND 271046;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(271030, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14726, 353.928, 0, -2.9671, 0, 0, -0.996195, 0.087156, 3600, 255, 1),
(271031, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12749.4, 343.818, 0, -2.5831, 0, 0, -0.961262, 0.275636, 3600, 255, 1),
(271032, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12968.7, 489.778, 0, -1.1345, 0, 0, -0.537298, 0.843393, 3600, 255, 1),
(271033, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13693.8, 670.814, 0, 0.1396, 0, 0, 0.069756, 0.997564, 3600, 255, 1),
(271034, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13952.5, 695.664, 0, -1.0821, 0, 0, -0.515036, 0.857168, 3600, 255, 1),
(271035, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13059.8, 506.689, 0, 1.6755, 0, 0, 0.743146, 0.669129, 3600, 255, 1),
(271036, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12771.4, 378.642, 0, -0.5236, 0, 0, -0.258819, 0.965926, 3600, 255, 1),
(271037, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12727.5, 39.1558, 0, -0.3316, 0, 0, -0.165047, 0.986286, 3600, 255, 1),
(271038, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14424.6, 465.557, 0, 3.1241, 0, 0, 0.999962, 0.008726, 3600, 255, 1),
(271039, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12829.6, 440.834, 0, 2.7576, 0, 0, 0.981627, 0.190809, 3600, 255, 1),
(271040, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13779.9, 703.536, 0, 2.4085, 0, 0, 0.93358, 0.35837, 3600, 255, 1),
(271041, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13290.2, 651.097, 0, -2.7402, 0, 0, -0.979925, 0.199366, 3600, 255, 1),
(271042, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14012.5, 599.186, 0, 3.0718, 0, 0, 0.999391, 0.034899, 3600, 255, 1),
(271043, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12679.1, 154.718, 0, -2.9671, 0, 0, -0.996195, 0.087156, 3600, 255, 1),
(271044, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14347.4, 54.1188, 0, -0.2443, 0, 0, -0.121869, 0.992546, 3600, 255, 1),
(271045, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14401.4, 438.454, 0, -1.2915, 0, 0, -0.601814, 0.798637, 3600, 255, 1),
(271046, 180901, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13721.4, -320.596, 0, 3.0368, 0, 0, 0.998629, 0.052352, 3600, 255, 1);

-- 306 Master Angler of Azeroth (part of 1516): the crew of the Stranglethorn Fishing Extravaganza and the Schools of Tastyfish were not spawned
-- Positions from the reference database AzerothCore, checked against the terrain
DELETE FROM `gameobject` WHERE `guid` BETWEEN 271050 AND 271101;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(271050, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12304.6, 351.361, 0, 1.0647, 0, 0, 0.507538, 0.861629, 180, 255, 1),
(271051, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12382.8, 332.3, 0, 2.1817, 0, 0, 0.88701, 0.461749, 180, 255, 1),
(271052, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12571.5, 78.6718, 0, -0.8727, 0, 0, -0.422618, 0.906308, 180, 255, 1),
(271053, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12538.4, 10.3704, 0, -2.042, 0, 0, -0.852641, 0.522497, 180, 255, 1),
(271054, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12674.2, -12.4252, 0, -2.1467, 0, 0, -0.878816, 0.477161, 180, 255, 1),
(271055, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12717.3, 180.569, 0, 1.1345, 0, 0, 0.537298, 0.843393, 180, 255, 1),
(271056, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12773.2, 374.574, 0, 0.2443, 0, 0, 0.121869, 0.992546, 180, 255, 1),
(271057, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12819.8, 481.249, 0, 1.6406, 0, 0, 0.731354, 0.681998, 180, 255, 1),
(271058, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13118.1, 479.772, 0, -0.6283, 0, 0, -0.309017, 0.951056, 180, 255, 1),
(271059, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13054.4, 498.112, 0, 2.1817, 0, 0, 0.88701, 0.461749, 180, 255, 1),
(271060, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13303.2, 630.419, 0, -0.8552, 0, 0, -0.414694, 0.909961, 180, 255, 1),
(271061, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13413.9, 779.54, 0, -1.7802, 0, 0, -0.777147, 0.629319, 180, 255, 1),
(271062, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13568.4, 760.592, 0, -1.1345, 0, 0, -0.537298, 0.843393, 180, 255, 1),
(271063, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13546.6, 805.318, 0, -0.0698, 0, 0, -0.034899, 0.999391, 180, 255, 1),
(271064, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14022.5, 589.767, 0, 2.7227, 0, 0, 0.978147, 0.207913, 180, 255, 1),
(271065, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14481.6, 59.4952, 0, -0.1745, 0, 0, -0.087156, 0.996195, 180, 255, 1),
(271066, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14658.5, 199.432, 0, -2.6878, 0, 0, -0.97437, 0.22495, 180, 255, 1),
(271067, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14779.9, 503.113, 0, 2.3911, 0, 0, 0.930417, 0.366502, 180, 255, 1),
(271068, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14748.5, 568.119, 0, -0.5934, 0, 0, -0.292372, 0.956305, 180, 255, 1),
(271069, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12111.2, 383.494, 0, -1.4486, 0, 0, -0.662619, 0.748957, 180, 255, 1),
(271070, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13243, 562.016, 0, -2.9322, 0, 0, -0.994522, 0.10453, 180, 255, 1),
(271071, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13291.1, 658.304, 0, 1.0821, 0, 0, 0.515036, 0.857168, 180, 255, 1),
(271072, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12966.7, 487.359, 0, 0.4887, 0, 0, 0.241922, 0.970296, 180, 255, 1),
(271073, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13640.6, 619.701, 0, 2.5482, 0, 0, 0.956305, 0.292372, 180, 255, 1),
(271074, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13983.8, 633.474, 0, -2.1642, 0, 0, -0.882948, 0.469471, 180, 255, 1),
(271075, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14256.9, -44.8341, 0, 0.3142, 0, 0, 0.156434, 0.987688, 180, 255, 1),
(271076, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14208.8, -84.284, 0, 1.309, 0, 0, 0.608763, 0.793352, 180, 255, 1),
(271077, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13748, -397.276, 0, 2.1817, 0, 0, 0.88701, 0.461749, 180, 255, 1),
(271078, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14145, -102.518, 0, 2.7053, 0, 0, 0.976296, 0.21644, 180, 255, 1),
(271079, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14288.2, 20.8866, 0, 0.0175, 0, 0, 0.008726, 0.999962, 180, 255, 1),
(271080, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14725.3, 279.19, 0, -3.002, 0, 0, -0.997564, 0.069755, 180, 255, 1),
(271081, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14751.1, 450.965, 0, 2.8973, 0, 0, 0.992546, 0.121868, 180, 255, 1),
(271082, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14676.9, 551.697, 0, -2.6005, 0, 0, -0.96363, 0.267239, 180, 255, 1),
(271083, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -14344.7, 53.7308, 0, 1.7628, 0, 0, 0.771624, 0.636079, 180, 255, 1),
(271084, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13828.8, 705.368, 0, 2.4784, 0, 0, 0.945519, 0.325567, 180, 255, 1),
(271085, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13681.3, 662.986, 0, -1.0297, 0, 0, -0.492422, 0.870357, 180, 255, 1),
(271086, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13648.4, 641.196, 0, 0.5585, 0, 0, 0.275637, 0.961262, 180, 255, 1),
(271087, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13648.2, 551.393, 0, -0.6109, 0, 0, -0.300706, 0.953717, 180, 255, 1),
(271088, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13562, 630.335, 0, 3.0194, 0, 0, 0.998135, 0.061048, 180, 255, 1),
(271089, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -13264.1, 580.541, 0, -0.7679, 0, 0, -0.374607, 0.927184, 180, 255, 1),
(271090, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12869.3, 482.93, 0, 0.384, 0, 0, 0.190809, 0.981627, 180, 255, 1),
(271091, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12681.6, 153.839, 0, 3.0892, 0, 0, 0.999657, 0.026178, 180, 255, 1),
(271092, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12723.1, 199.981, 0, -1.0996, 0, 0, -0.5225, 0.852639, 180, 255, 1),
(271093, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12711.1, -21.5854, 0, 1.0472, 0, 0, 0.500001, 0.866025, 180, 255, 1),
(271094, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12340.5, 305.54, 0, 0.3665, 0, 0, 0.182235, 0.983255, 180, 255, 1),
(271095, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12089.9, 433.639, 0, 0.5934, 0, 0, 0.292372, 0.956305, 180, 255, 1),
(271096, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12006.2, 637.413, 0, -0.4712, 0, 0, -0.233445, 0.97237, 180, 255, 1),
(271097, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -11965.9, 747.412, 0, -2.6355, 0, 0, -0.968148, 0.250379, 180, 255, 1),
(271098, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -11957.8, 831.91, 0, 1.6232, 0, 0, 0.725376, 0.688353, 180, 255, 1),
(271099, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -11862.1, 874.626, 0, -0.384, 0, 0, -0.190809, 0.981627, 180, 255, 1),
(271100, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -11756.1, 989.75, 0, -2.9671, 0, 0, -0.996195, 0.087156, 180, 255, 1),
(271101, 180248, 0, 0, 0, 1, 0, 1, 169, 0, -1, -12029.2, 526.407, 0, -1.7802, 0, 0, -0.777147, 0.629319, 180, 255, 1);
DELETE FROM `game_event_gameobject` WHERE `guid` BETWEEN 271050 AND 271101;
INSERT INTO `game_event_gameobject` (`eventEntry`, `guid`) VALUES
(15, 271050),
(15, 271051),
(15, 271052),
(15, 271053),
(15, 271054),
(15, 271055),
(15, 271056),
(15, 271057),
(15, 271058),
(15, 271059),
(15, 271060),
(15, 271061),
(15, 271062),
(15, 271063),
(15, 271064),
(15, 271065),
(15, 271066),
(15, 271067),
(15, 271068),
(15, 271069),
(15, 271070),
(15, 271071),
(15, 271072),
(15, 271073),
(15, 271074),
(15, 271075),
(15, 271076),
(15, 271077),
(15, 271078),
(15, 271079),
(15, 271080),
(15, 271081),
(15, 271082),
(15, 271083),
(15, 271084),
(15, 271085),
(15, 271086),
(15, 271087),
(15, 271088),
(15, 271089),
(15, 271090),
(15, 271091),
(15, 271092),
(15, 271093),
(15, 271094),
(15, 271095),
(15, 271096),
(15, 271097),
(15, 271098),
(15, 271099),
(15, 271100),
(15, 271101);
DELETE FROM `creature` WHERE `guid` BETWEEN 471020 AND 471022;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(471020, 15077, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -14438.5, 474.107, 15.9379, 3.9834, 300, 0, 0, 1, 0, 0),
(471021, 15078, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -14436.5, 472.915, 15.3351, 3.3859, 300, 0, 0, 1, 0, 0),
(471022, 15079, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -14438.8, 476.682, 15.2708, 3.6961, 300, 0, 0, 1, 0, 0);
DELETE FROM `game_event_creature` WHERE `guid` BETWEEN 471020 AND 471022;
INSERT INTO `game_event_creature` (`eventEntry`, `guid`) VALUES
(62, 471020),
(62, 471021),
(62, 471022);

-- Times: Holidays.dbc 301 is Sunday 14:00 for two hours, 424 is Saturday 14:00 for one hour. The rows had 22:00 and 21:00, and the crew (62) followed the holiday 376, the Darkmoon Faire.
-- The crew comes one hour earlier and stays one hour longer ("I will remain for another hour", broadcast_text 10609), as the reference database has it. Elder Clearwater likewise (38222 "bring it to me within the hour")
UPDATE `game_event` SET `start_time`='2016-10-30 14:00:00', `length`=120 WHERE `eventEntry`=15;
UPDATE `game_event` SET `start_time`='2016-10-30 13:00:00', `length`=240, `holiday`=0, `holidayStage`=0 WHERE `eventEntry`=62;
UPDATE `game_event` SET `start_time`='2016-10-29 13:00:00', `length`=180 WHERE `eventEntry`=63;
UPDATE `game_event` SET `start_time`='2016-10-29 14:00:00', `length`=60 WHERE `eventEntry`=64;

-- The Blacktip Shark is caught only while the derby runs (event 64), not during the whole stay of Elder Clearwater (63)
UPDATE `conditions` SET `ConditionValue1`=64 WHERE `SourceTypeOrReferenceId`=4 AND `SourceEntry`=50289 AND `ConditionTypeOrReference`=12 AND `ConditionValue1`=63;

-- 306 (too easy): only the first one wins (broadcast_text 10600 "We already have all our winners", 38219 "$n has won"). The winner starts a helper event, which closes the winner quest and opens the consolation quest.
-- The core reads the length of an event started by a script in seconds and that of the table in minutes: 14400 is four hours after the win. (Event 87 belongs to the anniversary of 5863)
DELETE FROM `game_event` WHERE `eventEntry` IN (88, 89);
INSERT INTO `game_event` (`eventEntry`, `start_time`, `end_time`, `occurence`, `length`, `holiday`, `holidayStage`, `description`, `world_event`, `announce`) VALUES
(88, '2016-10-29 13:00:00', '2016-10-29 13:00:00', 5184000, 14400, 0, 0, 'Kalu\'ak Fishing Derby - Winner found', 0, 0),
(89, '2016-10-30 13:00:00', '2016-10-30 13:00:00', 5184000, 14400, 0, 0, 'Stranglethorn Fishing Extravaganza - Winner found', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (8193, 24803, 24806);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 8193, 0, 0, 12, 0, 89, 0, 0, 1, 0, 0, '', 'Master Angler - only until a winner is found'),
(19, 0, 24803, 0, 0, 12, 0, 88, 0, 0, 1, 0, 0, '', 'Kalu\'ak Fishing Derby - only until a winner is found'),
(19, 0, 24806, 0, 0, 12, 0, 88, 0, 0, 0, 0, 0, '', 'Better Luck Next Time - only after a winner is found');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (15077, 38294);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (15077, 38294);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(15077, 0, 0, 0, 68, 0, 100, 0, 15, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Riggle Bassbait - On event \'Fishing Pools\' start - Say line 0'),
(15077, 0, 1, 0, 69, 0, 100, 0, 15, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Riggle Bassbait - On event \'Fishing Pools\' end - Say line 1'),
(15077, 0, 2, 0, 20, 0, 100, 0, 8193, 0, 0, 0, 0, 112, 89, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Riggle Bassbait - On quest \'Master Angler\' rewarded - Start event \'Winner found\''),
(38294, 0, 0, 0, 68, 0, 100, 0, 64, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Elder Clearwater - On event \'Fishing Pools\' start - Say line 0'),
(38294, 0, 1, 0, 69, 0, 100, 0, 64, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Elder Clearwater - On event \'Fishing Pools\' end - Say line 1'),
(38294, 0, 2, 3, 20, 0, 100, 0, 24803, 0, 0, 0, 0, 112, 88, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Elder Clearwater - On quest \'Kalu\'ak Fishing Derby\' rewarded - Start event \'Winner found\''),
(38294, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Elder Clearwater - Linked - Say line 2');
DELETE FROM `creature_text` WHERE `CreatureID` IN (15077, 38294);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT 15077, 0, 0, `Text`, 14, 0, 100, 0, 0, 0, 0, `ID`, 2, 'Riggle Bassbait' FROM `broadcast_text` WHERE `ID`=10608
UNION ALL SELECT 15077, 1, 0, `Text`, 14, 0, 100, 0, 0, 0, 0, `ID`, 2, 'Riggle Bassbait' FROM `broadcast_text` WHERE `ID`=10609
UNION ALL SELECT 38294, 0, 0, `Text`, 14, 0, 100, 0, 0, 0, 0, `ID`, 2, 'Elder Clearwater' FROM `broadcast_text` WHERE `ID`=38218
UNION ALL SELECT 38294, 1, 0, `Text`, 14, 0, 100, 0, 0, 0, 0, `ID`, 2, 'Elder Clearwater' FROM `broadcast_text` WHERE `ID`=38222
UNION ALL SELECT 38294, 2, 0, `Text`, 14, 0, 100, 0, 0, 0, 0, `ID`, 2, 'Elder Clearwater' FROM `broadcast_text` WHERE `ID`=38219;

-- 5479 The Limnologist's sea list needs Winter Squid 13755: no source at all. It is caught at the same coasts as the Raw Summer Bass 13756 (squid in winter, bass in summer)
-- SIMPLIFICATION: the server has no seasons for fish, both bite the whole year. ESTIMATE: same order as the reference database of a later 4.x client (15 and 20 %)
DELETE FROM `reference_loot_template` WHERE `Entry` IN (11009, 11105) AND `Item`=13755;
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(11009, 13755, 0, 15, 0, 0, 1, 1, 1, 1, 'Winter Squid'),
(11105, 13755, 0, 20, 0, 0, 1, 1, 1, 1, 'Winter Squid');

-- 5478 The Limnologist, 5479 The Oceanographer, 5473 The Cataclysmically Delicious (30 of 32), 5472: the zones of Cataclysm had no fishing loot at all,
-- the open water gave the fish of the starting zones. Striped Lurker and Lavascale Catfish are only caught in open water, so 5478 (42 of 42) was impossible.
-- Which fish bites where and the shares of Sharptooth and Striped Lurker: item pages and fishing guides of 4.x. ESTIMATE: the other shares. Sea or inland water: liquid type of the terrain files per area
DELETE FROM `reference_loot_template` WHERE `Entry` IN (11120, 11121, 11122, 11123, 11124, 11125);
INSERT INTO `reference_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(11120, 53063, 0, 0, 0, 0, 1, 1, 1, 1, 'Mount Hyjal - Mountain Trout'),
(11120, 53062, 0, 14, 0, 0, 1, 1, 1, 1, 'Mount Hyjal - Sharptooth'),
(11120, 53067, 0, 9, 0, 0, 1, 1, 1, 1, 'Mount Hyjal - Striped Lurker'),
(11121, 53064, 0, 0, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland - Highland Guppy'),
(11121, 53062, 0, 2, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland - Sharptooth'),
(11121, 53067, 0, 1.4, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland - Striped Lurker'),
(11122, 53065, 0, 0, 0, 0, 1, 1, 1, 1, 'Deepholm - Albino Cavefish'),
(11122, 53062, 0, 43, 0, 0, 1, 1, 1, 1, 'Deepholm - Sharptooth'),
(11122, 53068, 0, 8, 0, 0, 1, 1, 1, 1, 'Deepholm - Lavascale Catfish'),
(11123, 53066, 0, 0, 0, 0, 1, 1, 1, 1, 'Uldum, inland - Blackbelly Mudfish'),
(11123, 53062, 0, 24, 0, 0, 1, 1, 1, 1, 'Uldum, inland - Sharptooth'),
(11123, 53068, 0, 8, 0, 0, 1, 1, 1, 1, 'Uldum, inland - Lavascale Catfish'),
(11124, 53069, 0, 0, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, coast - Murglesnout'),
(11124, 53071, 0, 20, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, coast - Algaefin Rockfish'),
(11124, 53072, 0, 15, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, coast - Deepsea Sagefish'),
(11125, 53069, 0, 0, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir - Murglesnout'),
(11125, 53070, 0, 25, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir - Fathom Eel'),
(11125, 53072, 0, 15, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir - Deepsea Sagefish');
DELETE FROM `fishing_loot_template` WHERE `Entry` IN (616, 4815, 4922, 5000, 5034, 5042, 5095, 5143, 5144, 5145, 5146, 5155, 5353, 5389, 5466, 5467, 5472, 5473, 5498, 5499, 5500, 5505, 5527, 5563, 5585, 5586, 5642, 5666, 5668, 5670, 5673, 5715, 5716);
INSERT INTO `fishing_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(616, 11120, 11120, 100, 0, 0, 1, 1, 1, 1, 'Mount Hyjal'),
(4815, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(4922, 11124, 11124, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, coast'),
(5000, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5034, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5042, 11122, 11122, 100, 0, 0, 1, 1, 1, 1, 'Deepholm'),
(5095, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5143, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5144, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5145, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5146, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5155, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5353, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5389, 11125, 11125, 100, 0, 0, 1, 1, 1, 1, 'Uldum coast, Tol Barad, Vashj\'ir'),
(5466, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5467, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5472, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5473, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5498, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5499, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5500, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5505, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5527, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5563, 11121, 11121, 100, 0, 0, 1, 1, 1, 1, 'Twilight Highlands, inland'),
(5585, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5586, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5642, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5666, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5668, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5670, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5673, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5715, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland'),
(5716, 11123, 11123, 100, 0, 0, 1, 1, 1, 1, 'Uldum, inland');
-- Skill at which no junk is caught any more (fishing guides of 4.x)
DELETE FROM `skill_fishing_base_level` WHERE `entry` IN (616, 4922, 5042, 5034, 5095, 5389, 5146, 4815, 5144, 5145);
INSERT INTO `skill_fishing_base_level` (`entry`, `skill`) VALUES
(616, 575),
(4922, 650),
(5042, 550),
(5034, 650),
(5095, 675),
(5389, 675),
(5146, 575),
(4815, 575),
(5144, 575),
(5145, 575);

-- The Algaefin Rockfish School 202781 gave Linen Cloth instead of its fish. Repaired like the five other schools of Cataclysm
DELETE FROM `gameobject_loot_template` WHERE `Entry`=28565;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(28565, 53071, 0, 90, 0, 0, 1, 1, 1, 1, 'Algaefin Rockfish School - Algaefin Rockfish'),
(28565, 52326, 0, 9.98, 0, 0, 1, 1, 1, 1, 'Algaefin Rockfish School - Volatile Water'),
(28565, 46109, 0, 0.01, 0, 0, 1, 1, 1, 1, 'Algaefin Rockfish School - Sea Turtle'),
(28565, 22739, 0, 0.01, 0, 0, 1, 1, 1, 1, 'Algaefin Rockfish School - Tome of Polymorph: Turtle');

-- 5749 Vial of the Sands: the recipe 67538 had no source. It comes out of the Canopic Jar 64657 (Tol'vir archaeology), which was empty
-- ESTIMATE: 10 % (guides say between 5 and 10 %). Only alchemists find the recipe. The Mummified Organ is always in the jar: in one loot group with the recipe the jar would be empty for one in ten players without alchemy (the condition is checked after the roll)
DELETE FROM `item_loot_template` WHERE `Entry`=64657;
INSERT INTO `item_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(64657, 67538, 0, 10, 0, 0, 1, 0, 1, 1, 'Canopic Jar - Recipe: Vial of the Sands'),
(64657, 67540, 0, 100, 0, 0, 1, 0, 1, 1, 'Canopic Jar - Mummified Organ');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=5 AND `SourceGroup`=64657;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(5, 64657, 67538, 0, 0, 7, 0, 171, 1, 0, 0, 0, 0, '', 'Canopic Jar - Recipe: Vial of the Sands only for alchemists');

-- 5511 and the relics: the vrykul finds held the gloves 36054 (number of the loot entry) instead of the Vrykul Rune Stick 64395 (ResearchBranch 27 of the client data)
UPDATE `gameobject_loot_template` SET `Item`=64395 WHERE `Entry`=36054 AND `Item`=36054;

-- 1956 Higher Learning: each of the eight places in Dalaran holds one of four or five books, but the books never changed until the next restart of the server
-- A book now leaves after three hours (spawntimesecs of its rows, 10800) and its pool puts out another one. The active state keeps this going while nobody is in Dalaran.
-- No forced respawn time in the despawn action: the pool already rolls when the book leaves, a saved respawn time would make it roll again and put a second book on the same place
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (192708, 192706, 192871, 192905, 192710, 192886, 192869, 192880, 192895, 192713, 192889, 192890, 192894, 192884, 192866, 192891, 192872, 192881, 192709, 192883, 192651, 192888, 192711, 192653, 192887, 192652, 192865, 192874, 192868, 192870, 192885, 192867, 192882, 192707, 192896);
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `entryorguid` IN (192708, 192706, 192871, 192905, 192710, 192886, 192869, 192880, 192895, 192713, 192889, 192890, 192894, 192884, 192866, 192891, 192872, 192881, 192709, 192883, 192651, 192888, 192711, 192653, 192887, 192652, 192865, 192874, 192868, 192870, 192885, 192867, 192882, 192707, 192896);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(192708, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192708, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192706, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192706, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192871, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192871, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192905, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192905, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192710, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192710, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192886, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192886, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192869, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192869, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192880, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192880, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192895, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192895, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192713, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192713, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192889, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192889, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192890, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192890, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192894, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192894, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192884, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192884, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192866, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192866, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192891, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192891, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192872, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192872, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192881, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192881, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192709, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192709, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192883, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192883, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192651, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192651, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192888, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192888, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192711, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192711, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192653, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192653, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192887, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192887, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192652, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192652, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192865, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192865, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192874, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192874, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192868, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192868, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192870, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192870, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192885, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192885, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192867, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192867, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192882, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192882, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192707, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192707, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book'),
(192896, 1, 0, 0, 63, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - On create - Set active'),
(192896, 1, 1, 0, 60, 0, 100, 1, 10800000, 10800000, 10800000, 10800000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dalaran book - After 3 hours - Despawn, the pool puts out another book');

-- 5876 Petting Zoo, 5877 Menagerie, 5875 Littlest Pet Shop: the promised companions 71140, 71387 and 54810 had no reward row.
-- 5449 Rock Lover (companion 60869) and 5866 The Molten Front Offensive (mount 69213) count here too, their rows are in the file of the cluster "world"
-- An item is only sent with a sender. Breanni 28951 sends those of 1250, 2516 and 5876 (warcraft.wiki.gg). ESTIMATE: Breanni for 5875 and 5877. The original letters are not known: the subject is the title of the achievement (client data), the letter stays empty
DELETE FROM `achievement_reward` WHERE `ID` IN (5875, 5876, 5877);
INSERT INTO `achievement_reward` (`ID`, `TitleA`, `TitleH`, `ItemID`, `Sender`, `Subject`, `Text`, `MailTemplateID`) VALUES
(5875, 0, 0, 54810, 28951, 'Littlest Pet Shop', '', 0),
(5876, 0, 0, 71140, 28951, 'Petting Zoo', '', 0),
(5877, 0, 0, 71387, 28951, 'Menagerie', '', 0);
DELETE FROM `achievement_reward_locale` WHERE `ID` IN (5875, 5876, 5877) AND `Locale`='koKR';
INSERT INTO `achievement_reward_locale` (`ID`, `Locale`, `Subject`, `Text`) VALUES
(5875, 'koKR', '가장 작은 애완동물 상점', ''),
(5876, 'koKR', '아담한 동물원', ''),
(5877, 'koKR', '동물원', '');

-- 2141, 2142, 2143, 2536, 2537 (mounts): the mounts of Zul'Gurub were missing in the loot: Armored Razzashi Raptor 68823 (Bloodlord Mandokir), Swift Zulian Panther 68824 (High Priestess Kilnara). ESTIMATE: 1 %
DELETE FROM `creature_loot_template` WHERE (`Entry`=52151 AND `Item`=68823) OR (`Entry`=52059 AND `Item`=68824);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52151, 68823, 0, 1, 0, 0, 1, 0, 1, 1, 'Bloodlord Mandokir - Armored Razzashi Raptor'),
(52059, 68824, 0, 1, 0, 0, 1, 0, 1, 1, 'High Priestess Kilnara - Swift Zulian Panther');

-- 5755 and 621, 1020, 1021: the quartermasters of the Wildhammer Clan and the Dragonmaw Clan sold nothing, not even their tabards 65908 and 65909
-- Stock: all items of the client data (Item-sparse) that ask for the reputation 1174 and 1172 and have a gold price
DELETE FROM `npc_vendor` WHERE `entry` IN (49386, 49387);
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`) VALUES
(49386, 1, 65908, 0, 0, 0, 1, 0, 0),
(49386, 2, 62423, 0, 0, 0, 1, 0, 0),
(49386, 3, 62424, 0, 0, 0, 1, 0, 0),
(49386, 4, 62425, 0, 0, 0, 1, 0, 0),
(49386, 5, 62426, 0, 0, 0, 1, 0, 0),
(49386, 6, 62422, 0, 0, 0, 1, 0, 0),
(49386, 7, 62427, 0, 0, 0, 1, 0, 0),
(49386, 8, 62428, 0, 0, 0, 1, 0, 0),
(49386, 9, 62429, 0, 0, 0, 1, 0, 0),
(49386, 10, 62430, 0, 0, 0, 1, 0, 0),
(49386, 11, 62431, 0, 0, 0, 1, 0, 0),
(49386, 12, 62432, 0, 0, 0, 1, 0, 0),
(49386, 13, 62433, 0, 0, 0, 1, 0, 0),
(49386, 14, 62434, 0, 0, 0, 1, 0, 0),
(49387, 1, 65909, 0, 0, 0, 1, 0, 0),
(49387, 2, 62404, 0, 0, 0, 1, 0, 0),
(49387, 3, 62405, 0, 0, 0, 1, 0, 0),
(49387, 4, 62406, 0, 0, 0, 1, 0, 0),
(49387, 5, 62407, 0, 0, 0, 1, 0, 0),
(49387, 6, 62368, 0, 0, 0, 1, 0, 0),
(49387, 7, 62408, 0, 0, 0, 1, 0, 0),
(49387, 8, 62409, 0, 0, 0, 1, 0, 0),
(49387, 9, 62410, 0, 0, 0, 1, 0, 0),
(49387, 10, 62415, 0, 0, 0, 1, 0, 0),
(49387, 11, 62416, 0, 0, 0, 1, 0, 0),
(49387, 12, 62417, 0, 0, 0, 1, 0, 0),
(49387, 13, 62418, 0, 0, 0, 1, 0, 0),
(49387, 14, 62420, 0, 0, 0, 1, 0, 0);

-- 5753 The Cataclysmically Delicious food list (all 48 are needed): Gilnean White 58276 and Tropical Sunfruit 58278 were only sold by Lizzy "Lemons" 49519 in the Horde port, so Alliance players could not finish it.
-- The two innkeepers of Highbank had the vendor flag and the menu, but no stock. Stock: warcraft.wiki.gg (Innkeeper Teresa, Innkeeper Francis)
DELETE FROM `npc_vendor` WHERE `entry` IN (49686, 49688);
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`) VALUES
(49686, 1, 58276, 0, 0, 0, 1, 0, 0),
(49686, 2, 58258, 0, 0, 0, 1, 0, 0),
(49686, 3, 58259, 0, 0, 0, 1, 0, 0),
(49686, 4, 58275, 0, 0, 0, 1, 0, 0),
(49686, 5, 58260, 0, 0, 0, 1, 0, 0),
(49686, 6, 58261, 0, 0, 0, 1, 0, 0),
(49686, 7, 58274, 0, 0, 0, 1, 0, 0),
(49686, 8, 58256, 0, 0, 0, 1, 0, 0),
(49686, 9, 58257, 0, 0, 0, 1, 0, 0),
(49688, 1, 58278, 0, 0, 0, 1, 0, 0),
(49688, 2, 58264, 0, 0, 0, 1, 0, 0),
(49688, 3, 58265, 0, 0, 0, 1, 0, 0),
(49688, 4, 58280, 0, 0, 0, 1, 0, 0),
(49688, 5, 58268, 0, 0, 0, 1, 0, 0),
(49688, 6, 58269, 0, 0, 0, 1, 0, 0),
(49688, 7, 58274, 0, 0, 0, 1, 0, 0),
(49688, 8, 58256, 0, 0, 0, 1, 0, 0),
(49688, 9, 58257, 0, 0, 0, 1, 0, 0);

-- 5471 The recipe achievement of 200 dishes: the two robot vendors of the Gizelton Caravan (removed only in patch 5.0.4) were not spawned. They alone sell Big Bear Steak, Lean Venison and Lean Wolf Steak
-- and carry recipes that otherwise only the vendors of the other faction have. Without them and without trade between the factions an Alliance player found 201 and a Horde player exactly the 200 recipes needed, now 206 and 204 (counted by script)
-- ESTIMATE: they stand at the two stops of the caravan (warcraft.wiki.gg: Desolace 60.4, 38.2 and 40.5, 79.3), the journey between the stops is not made. Heights from the terrain file
DELETE FROM `creature` WHERE `guid` BETWEEN 471030 AND 471031;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(471030, 12245, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -693.1, 1517.9, 90.71, 3.9, 300, 0, 0, 1, 0, 0),
(471031, 12246, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -1925.3, 2412.5, 60.69, 0.9, 300, 0, 0, 1, 0, 0);

-- 5875 Menagerie, 150 companions (also 5877 and 5876): without trade between the factions an Alliance player found 144 and a Horde player 140 companions (counted by script), now 154 and 150. Sources of patch 4.3.4 that were missing:
-- 5875 Worg Pup: guaranteed drop of Quartermaster Zigris since patch 4.0.6. Smolderweb Egg: drop of Mother Smolderweb since 4.0.6 (ESTIMATE of the chance: like the Worg Carrier)
DELETE FROM `creature_loot_template` WHERE (`Entry`=9736 AND `Item`=12264) OR (`Entry`=10596 AND `Item`=68673);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(9736, 12264, 0, 100, 0, 0, 1, 0, 1, 1, 'Quartermaster Zigris - Worg Carrier'),
(10596, 68673, 0, 100, 0, 0, 1, 0, 1, 1, 'Mother Smolderweb - Smolderweb Egg');
-- 5875 Ancona Chicken: "Plucky" Johnson 41135 is spawned and has the gossip option, but it was no vendor option and his list was empty
UPDATE `gossip_menu_option` SET `OptionType`=3, `OptionNpcflag`=128 WHERE `MenuID`=11460 AND `OptionID`=0;
DELETE FROM `npc_vendor` WHERE `entry`=41135 AND `item`=11023;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`) VALUES
(41135, 0, 11023, 0, 0, 0, 1, 0, 0);
-- 1956 and 5875 Kirin Tor Familiar: the reward book 43824 of Higher Learning brings the reader to Archmage Vargoth, but his menu 8025 never led to the talk 21255/21256 whose answer casts 61457 (SmartAI of guid 98174 exists)
DELETE FROM `gossip_menu_option` WHERE `MenuID`=8025 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(8025, 0, 0, 'I have a book that might interest you.  Would you like to take a look?', 33039, 1, 1, 21256, 0, 0, 0, NULL, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceEntry`=0 AND `SourceGroup` IN (8025, 21256);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 8025, 0, 0, 0, 4, 0, 4395, 0, 0, 0, 0, 0, '', 'Archmage Vargoth - Show the book: only in Dalaran'),
(15, 8025, 0, 0, 0, 2, 0, 43824, 1, 1, 0, 0, 0, '', 'Archmage Vargoth - Show the book: player has The Schools of Arcane Magic - Mastery'),
(15, 8025, 0, 0, 0, 2, 0, 44738, 1, 1, 1, 0, 0, '', 'Archmage Vargoth - Show the book: player has no Kirin Tor Familiar item'),
(15, 8025, 0, 0, 0, 25, 0, 61472, 0, 0, 1, 0, 0, '', 'Archmage Vargoth - Show the book: player has not learned Kirin Tor Familiar'),
(15, 21256, 0, 0, 0, 2, 0, 44738, 1, 1, 1, 0, 0, '', 'Archmage Vargoth - Thank you: player has no Kirin Tor Familiar item'),
(15, 21256, 0, 0, 0, 25, 0, 61472, 0, 0, 1, 0, 0, '', 'Archmage Vargoth - Thank you: player has not learned Kirin Tor Familiar');
DELETE FROM `smart_scripts` WHERE `entryorguid`=-98174 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-98174, 0, 0, 1, 62, 0, 100, 0, 21256, 0, 0, 0, 0, 11, 61457, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Archmage Vargoth - On Gossip Option 0 Selected - Cast ''Kirin Tor Familiar'''),
(-98174, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Archmage Vargoth - On Gossip Option 0 Selected - Close Gossip');
-- 5875 Mr. Grubbs: the Hidden Stash 61387 of the Eastern Plaguelands was always empty. ESTIMATE: 4 % for the companion ("rarely"), 50 silver to 1 gold 50 silver of money. In the original it needs the aura of Fiona's Lucky Charm 85612; the giver of that quest (27555, Fiona's Caravan 45400) is not spawned here, so the drop stays without this condition
DELETE FROM `item_loot_template` WHERE `Entry`=61387;
INSERT INTO `item_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(61387, 66076, 0, 4, 0, 0, 1, 0, 1, 1, 'Hidden Stash - Mr. Grubbs');
DELETE FROM `item_template_addon` WHERE `Id`=61387;
INSERT INTO `item_template_addon` (`Id`, `FlagsCu`, `FoodType`, `MinMoneyLoot`, `MaxMoneyLoot`, `SpellPPMChance`) VALUES
(61387, 0, 0, 5000, 15000, 0);
-- 5875 Lumpy: Lump of Coal, about 3 % of the Stolen Presents (patch 4.3.0)
DELETE FROM `item_loot_template` WHERE `Entry`=73792 AND `Item`=73797;
INSERT INTO `item_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(73792, 73797, 0, 3, 0, 0, 1, 1, 1, 1, 'Stolen Present - Lump of Coal');
-- 5875 Lunar Lantern (Alliance) and Festival Lantern (Horde): Valadar Starsong, 50 Coins of Ancestry (patch 4.3.0)
DELETE FROM `npc_vendor` WHERE `entry`=15864 AND `item` IN (74610, 74611);
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`) VALUES
(15864, 0, 74610, 0, 0, 3691, 1, 0, 0),
(15864, 0, 74611, 0, 0, 3691, 1, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=15864 AND `SourceEntry` IN (74610, 74611);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 15864, 74610, 0, 0, 6, 0, 469, 0, 0, 0, 0, 0, '', 'Valadar Starsong - Lunar Lantern: Alliance only'),
(23, 15864, 74611, 0, 0, 6, 0, 67, 0, 0, 0, 0, 0, '', 'Valadar Starsong - Festival Lantern: Horde only');
-- 5875 Feline Familiar: Dorothy and Chub, 150 Tricky Treats (patch 4.2.2). 2026_12_26_13_world.sql writes the whole lists of these two vendors, so THIS FILE MUST RUN AFTER 2026_12_26_13_world.sql
DELETE FROM `npc_vendor` WHERE `entry` IN (53728, 53757) AND `item`=70908;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `PlayerConditionID`, `VerifiedBuild`) VALUES
(53728, 0, 70908, 0, 0, 3545, 1, 0, 0),
(53757, 0, 70908, 0, 0, 3545, 1, 0, 0);
-- 5875 Ravasaur Hatchling: the Ravasaur Matriarch's Nest 202082 has its loot but was not spawned (the three nests of the same kind are). Places from warcraft.wiki.gg, one of them at a time, heights from the terrain file,
-- respawn time like the other nests
DELETE FROM `gameobject` WHERE `guid` BETWEEN 271200 AND 271203;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(271200, 202082, 1, 490, 1942, 1, 0, 1, 169, 0, -1, -7525.6, -1797.7, -272.25, 0, 0, 0, 0, 1, 300, 255, 1),
(271201, 202082, 1, 490, 1942, 1, 0, 1, 169, 0, -1, -7577.4, -1768.1, -273.16, 0, 0, 0, 0, 1, 300, 255, 1),
(271202, 202082, 1, 490, 1942, 1, 0, 1, 169, 0, -1, -7476.3, -2016, -272.21, 0, 0, 0, 0, 1, 300, 255, 1),
(271203, 202082, 1, 490, 1942, 1, 0, 1, 169, 0, -1, -7774.7, -1760.7, -272.03, 0, 0, 0, 0, 1, 300, 255, 1);
DELETE FROM `pool_template` WHERE `entry`=471000;
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(471000, 1, 'Un''Goro Crater - Ravasaur Matriarch''s Nest');
DELETE FROM `pool_members` WHERE `type`=1 AND `spawnId` BETWEEN 271200 AND 271203;
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`) VALUES
(1, 271200, 471000, 0, 'Ravasaur Matriarch''s Nest (1 out of 4)'),
(1, 271201, 471000, 0, 'Ravasaur Matriarch''s Nest (1 out of 4)'),
(1, 271202, 471000, 0, 'Ravasaur Matriarch''s Nest (1 out of 4)'),
(1, 271203, 471000, 0, 'Ravasaur Matriarch''s Nest (1 out of 4)');
