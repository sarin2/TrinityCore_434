-- 10271 Getting Down to Business (Netherstorm, both factions): using the Essence Gatherer (69825, spell 98592) on the drakes and dragons of the Celestial Ridge gave no credit.
-- The item itself is in the hotfixes database. A dragon gives two charges (it had the double drop rate before 4.3). The pause of 30 seconds for each creature is an estimate
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (18877, 20332);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=18877 AND `id`=1) OR (`entryorguid`=20332 AND `id` IN (2, 3)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(18877, 0, 1, 0, 8, 0, 100, 0, 98592, 0, 30000, 30000, 0, 33, 53236, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Nether Drake - On Spellhit ''Gather Netherwing Essence'' - Quest Credit ''Getting Down to Business'''),
(20332, 0, 2, 3, 8, 0, 100, 0, 98592, 0, 30000, 30000, 0, 33, 53236, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Nether Dragon - On Spellhit ''Gather Netherwing Essence'' - Quest Credit ''Getting Down to Business'''),
(20332, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 53236, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Nether Dragon - On Spellhit ''Gather Netherwing Essence'' - Second Credit ''Getting Down to Business''');

-- 98592 only works on these creatures in the area of the Celestial Ridge (spell text)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=98592;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(17, 0, 98592, 0, 0, 23, 0, 3737, 0, 0, 0, 'Gather Netherwing Essence - only on the Celestial Ridge'),
(17, 0, 98592, 0, 0, 31, 1, 3, 18877, 0, 0, 'Gather Netherwing Essence - target Nether Drake'),
(17, 0, 98592, 0, 1, 23, 0, 3737, 0, 0, 0, 'Gather Netherwing Essence - only on the Celestial Ridge'),
(17, 0, 98592, 0, 1, 31, 1, 3, 20332, 0, 0, 'Gather Netherwing Essence - target Nether Dragon');

-- 10271: the Image of Wind Trader Marid (20518) disappears after a minute. Who had handed in 10270 but not taken 10271 (or gave it up) could not call him any more
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=8062 AND `SourceEntry`=0 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(15, 8062, 0, 0, 1, 8, 0, 10270, 0, 0, 0, 'Ethereal Teleport Pad - Show Gossip option if A Not-So-Modest Proposal is rewarded'),
(15, 8062, 0, 0, 1, 47, 0, 10271, 74, 0, 1, 'Ethereal Teleport Pad - and Getting Down to Business is not complete, taken or rewarded'),
(15, 8062, 0, 0, 1, 29, 1, 20518, 200, 0, 1, 'Ethereal Teleport Pad - and the Image of Wind Trader Marid is not already spawned');

-- These creatures are used by a click (npc_spellclick_spells), but had no click flag, so the client never offered the click:
-- 26245 Gunship Down, 26791 Sprout No More and 26792 Fungal Monstrosities (Deepholm) and 25909 / 25989 Capture the Crab (Vashj'ir) could not be finished,
-- 11956 Finding the Phylactery (Borean Tundra) had no horse to ride
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry` IN (26191, 41520, 43032, 43048, 44126);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup` IN (41520, 43032, 43048, 44126);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(18, 43032, 80393, 0, 0, 47, 0, 26245, 8, 0, 0, 'Slain Cannoneer - click only while ''Gunship Down'' is in progress'),
(18, 43048, 80446, 0, 0, 47, 0, 26245, 8, 0, 0, 'Captain Skullshatter - click only while ''Gunship Down'' is in progress'),
(18, 44126, 82535, 0, 0, 47, 0, 26791, 8, 0, 0, 'War Guardian - click only while ''Sprout No More'' is in progress'),
(18, 44126, 82535, 0, 1, 47, 0, 26792, 8, 0, 0, 'War Guardian - click only while ''Fungal Monstrosities'' is in progress'),
(18, 41520, 77684, 0, 0, 47, 0, 25909, 8, 0, 0, 'Deepseeker Crab - click only while ''Capture the Crab'' is in progress'),
(18, 41520, 77684, 0, 1, 47, 0, 25989, 8, 0, 0, 'Deepseeker Crab - click only while ''Capture the Crab'' is in progress');

-- 11956: the summoned horse ran off without the player. Now the player sits up and steers it to the phylactery
DELETE FROM `smart_scripts` WHERE `entryorguid`=28182 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(28182, 0, 4, 0, 60, 0, 100, 1, 500, 500, 0, 0, 0, 86, 46598, 2, 23, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dusk - After 0.5 s - Summoner Casts ''Ride Vehicle''');

-- Let the Fires Come! in Brill: the only water barrel is up to 84 yards away from the burning houses, one player alone lost against the clock
-- more often than not. A second one in front of the inn like in the other villages, place is an ESTIMATE
DELETE FROM `gameobject` WHERE `guid`=471648;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(471648, 186234, 0, 85, 159, 1, 0, 169, 0, -1, 2264.2, 298, 33.6, 0, 0, 0, 0, 1, 2, 255, 1);
DELETE FROM `game_event_gameobject` WHERE `guid`=471648;
INSERT INTO `game_event_gameobject` (`eventEntry`, `guid`) VALUES (12, 471648);

-- 27118 A Broken Trap (Dire Maul): the trap waited for the quest 1193 of the time before 4.0, so Guard Slip'kik never walked into the repaired trap
UPDATE `smart_scripts` SET `event_param1`=27118 WHERE `entryorguid`=179485 AND `source_type`=1 AND `id`=0 AND `event_type`=20 AND `event_param1`=1193;
