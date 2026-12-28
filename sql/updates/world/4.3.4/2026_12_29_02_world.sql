-- bl_c2: Ruins of Ahn'Qiraj (509) and Temple of Ahn'Qiraj (531)
-- General Rajaxx: each captain leads his six soldiers, they attack together
DELETE FROM `creature_formations` WHERE `leaderGUID` IN (144676, 144677, 144674, 144675, 144652, 144673, 144651);
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `FollowDistance`, `FollowAngle`, `groupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(144676, 144676, 0, 0, 3, -1, -1),
(144676, 144610, 0, 0, 3, -1, -1),
(144676, 144611, 0, 0, 3, -1, -1),
(144676, 144653, 0, 0, 3, -1, -1),
(144676, 144654, 0, 0, 3, -1, -1),
(144676, 144655, 0, 0, 3, -1, -1),
(144676, 144656, 0, 0, 3, -1, -1),
(144677, 144677, 0, 0, 3, -1, -1),
(144677, 144616, 0, 0, 3, -1, -1),
(144677, 144617, 0, 0, 3, -1, -1),
(144677, 144619, 0, 0, 3, -1, -1),
(144677, 144658, 0, 0, 3, -1, -1),
(144677, 144659, 0, 0, 3, -1, -1),
(144677, 144660, 0, 0, 3, -1, -1),
(144674, 144674, 0, 0, 3, -1, -1),
(144674, 144612, 0, 0, 3, -1, -1),
(144674, 144613, 0, 0, 3, -1, -1),
(144674, 144614, 0, 0, 3, -1, -1),
(144674, 144615, 0, 0, 3, -1, -1),
(144674, 144618, 0, 0, 3, -1, -1),
(144674, 144657, 0, 0, 3, -1, -1),
(144675, 144675, 0, 0, 3, -1, -1),
(144675, 144623, 0, 0, 3, -1, -1),
(144675, 144625, 0, 0, 3, -1, -1),
(144675, 144626, 0, 0, 3, -1, -1),
(144675, 144661, 0, 0, 3, -1, -1),
(144675, 144662, 0, 0, 3, -1, -1),
(144675, 144665, 0, 0, 3, -1, -1),
(144652, 144652, 0, 0, 3, -1, -1),
(144652, 144620, 0, 0, 3, -1, -1),
(144652, 144621, 0, 0, 3, -1, -1),
(144652, 144622, 0, 0, 3, -1, -1),
(144652, 144624, 0, 0, 3, -1, -1),
(144652, 144663, 0, 0, 3, -1, -1),
(144652, 144664, 0, 0, 3, -1, -1),
(144673, 144673, 0, 0, 3, -1, -1),
(144673, 144630, 0, 0, 3, -1, -1),
(144673, 144631, 0, 0, 3, -1, -1),
(144673, 144669, 0, 0, 3, -1, -1),
(144673, 144670, 0, 0, 3, -1, -1),
(144673, 144671, 0, 0, 3, -1, -1),
(144673, 144672, 0, 0, 3, -1, -1),
(144651, 144651, 0, 0, 3, -1, -1),
(144651, 144627, 0, 0, 3, -1, -1),
(144651, 144628, 0, 0, 3, -1, -1),
(144651, 144629, 0, 0, 3, -1, -1),
(144651, 144666, 0, 0, 3, -1, -1),
(144651, 144667, 0, 0, 3, -1, -1),
(144651, 144668, 0, 0, 3, -1, -1);
-- General Rajaxx: Lieutenant General Andorov and his four men come after the death of Kurinnaxx (they return after 15 minutes when they fell) and leave with the end of Rajaxx; the soldiers of the seven waves do not come back once he is dead
DELETE FROM `creature` WHERE `guid` BETWEEN 416200 AND 416204 AND `id` IN (15471, 15473);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `PhaseId`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `curhealth`, `npcflag`) VALUES
(416200, 15471, 509, 3429, 3429, 1, 169, 1, -8570, 1512, 33.99, 3.14, 900, 1, 1),
(416201, 15473, 509, 3429, 3429, 1, 169, 1, -8568, 1514, 33.38, 3.14, 900, 1, NULL),
(416202, 15473, 509, 3429, 3429, 1, 169, 1, -8568, 1510, 36.14, 3.14, 900, 1, NULL),
(416203, 15473, 509, 3429, 3429, 1, 169, 1, -8565, 1515, 33.33, 3.14, 900, 1, NULL),
(416204, 15473, 509, 3429, 3429, 1, 169, 1, -8565, 1509, 37.07, 3.14, 900, 1, NULL);
DELETE FROM `creature_formations` WHERE `leaderGUID` = 416200;
INSERT INTO `creature_formations` (`leaderGUID`, `memberGUID`, `FollowDistance`, `FollowAngle`, `groupAI`, `InversionPoint1`, `InversionPoint2`) VALUES
(416200, 416200, 0, 0, 515, -1, -1),
(416200, 416201, 3, 45, 515, -1, -1),
(416200, 416202, 3, 315, 515, -1, -1),
(416200, 416203, 6, 30, 515, -1, -1),
(416200, 416204, 6, 330, 515, -1, -1);
DELETE FROM `spawn_group_template` WHERE `groupId` IN (670, 671);
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(670, 'Ruins of Ahn''Qiraj - Lieutenant General Andorov and his men', 4),
(671, 'Ruins of Ahn''Qiraj - Soldiers of General Rajaxx', 4);
DELETE FROM `spawn_group` WHERE `groupId` IN (670, 671);
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(670, 0, 416200),
(670, 0, 416201),
(670, 0, 416202),
(670, 0, 416203),
(670, 0, 416204),
(671, 0, 144610),
(671, 0, 144611),
(671, 0, 144612),
(671, 0, 144613),
(671, 0, 144614),
(671, 0, 144615),
(671, 0, 144616),
(671, 0, 144617),
(671, 0, 144618),
(671, 0, 144619),
(671, 0, 144620),
(671, 0, 144621),
(671, 0, 144622),
(671, 0, 144623),
(671, 0, 144624),
(671, 0, 144625),
(671, 0, 144626),
(671, 0, 144627),
(671, 0, 144628),
(671, 0, 144629),
(671, 0, 144630),
(671, 0, 144631),
(671, 0, 144651),
(671, 0, 144652),
(671, 0, 144653),
(671, 0, 144654),
(671, 0, 144655),
(671, 0, 144656),
(671, 0, 144657),
(671, 0, 144658),
(671, 0, 144659),
(671, 0, 144660),
(671, 0, 144661),
(671, 0, 144662),
(671, 0, 144663),
(671, 0, 144664),
(671, 0, 144665),
(671, 0, 144666),
(671, 0, 144667),
(671, 0, 144668),
(671, 0, 144669),
(671, 0, 144670),
(671, 0, 144671),
(671, 0, 144672),
(671, 0, 144673),
(671, 0, 144674),
(671, 0, 144675),
(671, 0, 144676),
(671, 0, 144677);
DELETE FROM `instance_spawn_groups` WHERE `instanceMapId` = 509;
INSERT INTO `instance_spawn_groups` (`instanceMapId`, `bossStateId`, `bossStates`, `spawnGroupId`, `flags`) VALUES
(509, 0, 8, 670, 1),
(509, 1, 8, 670, 2),
(509, 1, 23, 671, 1);
-- Lieutenant General Andorov: his way from the entrance to the waiting place, and back
DELETE FROM `waypoint_data` WHERE `id` IN (1547100, 1547101);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `move_type`) VALUES
(1547100, 1, -8600, 1512, 33.25, 0),
(1547100, 2, -8640, 1518, 31.91, 0),
(1547100, 3, -8680, 1530, 31.91, 0),
(1547100, 4, -8706, 1537, 31.95, 0),
(1547100, 5, -8712, 1555, 31.94, 0),
(1547100, 6, -8725, 1568, 22.36, 0),
(1547100, 7, -8760, 1597, 21.56, 0),
(1547100, 8, -8790, 1624, 21.39, 0),
(1547100, 9, -8822, 1645, 19.74, 0),
(1547100, 10, -8850, 1648, 19.68, 0),
(1547100, 11, -8877, 1651, 21.39, 0),
(1547101, 1, -8906, 1599, 27.3, 1),
(1547101, 2, -8877, 1651, 21.39, 1),
(1547101, 3, -8850, 1648, 19.68, 1),
(1547101, 4, -8822, 1645, 19.74, 1),
(1547101, 5, -8790, 1624, 21.39, 1),
(1547101, 6, -8760, 1597, 21.56, 1),
(1547101, 7, -8725, 1568, 22.36, 1),
(1547101, 8, -8712, 1555, 31.94, 1),
(1547101, 9, -8706, 1537, 31.95, 1),
(1547101, 10, -8680, 1530, 31.91, 1),
(1547101, 11, -8640, 1518, 31.91, 1),
(1547101, 12, -8600, 1512, 33.25, 1),
(1547101, 13, -8570, 1512, 33.99, 1);
UPDATE `creature_template` SET `ScriptName` = 'npc_lieutenant_general_andorov' WHERE `entry` = 15471;
UPDATE `creature_template` SET `ScriptName` = 'npc_kaldorei_elite' WHERE `entry` = 15473;
-- Lieutenant General Andorov: his other lines
DELETE FROM `creature_text` WHERE `CreatureID` = 15471 AND `GroupID` BETWEEN 2 AND 6;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(15471, 2, 0, 'I lied...', 14, 0, 100, 0, 0, 0, 11477, 0, 'Lieutenant General Andorov - start of the battle, second line'),
(15471, 3, 0, 'Kill first, ask questions later... Incoming!', 14, 0, 100, 0, 0, 0, 11032, 0, 'Lieutenant General Andorov - first wave'),
(15471, 4, 0, 'Come get some!', 14, 0, 100, 0, 0, 0, 11478, 0, 'Lieutenant General Andorov - attacks'),
(15471, 5, 0, 'General Rajaxx has been owned. Chalk up another victory for Andorov.', 12, 0, 100, 0, 0, 0, 11055, 0, 'Lieutenant General Andorov - victory'),
(15471, 6, 0, 'My work here is done. I''ll be sure to let Mar''alith and the others at Cenarion Hold know that you helped me out a little. Be careful in here, you don''t have me holdin'' your hand past this point.', 12, 0, 100, 0, 0, 0, 11560, 0, 'Lieutenant General Andorov - leaves');
-- Lieutenant General Andorov: he sells his supplies after the battle, the text about them does not appear before
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 7048 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`) VALUES
(7048, 0, 1, 'I want to browse your goods', 3370, 3, 128);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 7048;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 7048, 8305, 0, 0, 13, 0, 1, 3, 2, 0, 0, 0, '', 'Lieutenant General Andorov - supplies only after the death of General Rajaxx');
-- Major Pakkon: he is worth as much reputation as the other captains
DELETE FROM `creature_onkill_reward` WHERE `creature_id` = 15388;
INSERT INTO `creature_onkill_reward` (`creature_id`, `RewOnKillRepFaction1`, `MaxStanding1`, `RewOnKillRepValue1`) VALUES
(15388, 609, 7, 10);
-- Moam: his other line, and the one with full mana with the text of the original
DELETE FROM `creature_text` WHERE `CreatureID` = 15340 AND `GroupID` IN (1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(15340, 1, 0, '%s bristles with energy.', 16, 0, 100, 0, 0, 0, 11473, 0, 'Moam - full mana'),
(15340, 2, 0, '%s drains your mana and turns to stone.', 16, 0, 100, 0, 0, 0, 11474, 0, 'Moam - stone form');
-- Ossirian the Unscarred: lines which are never heard in the original; the voices of two of them belong to his yell after the death of Kurinnaxx
DELETE FROM `creature_text` WHERE `CreatureID` = 15339 AND `GroupID` IN (0, 1);
UPDATE `creature_text` SET `Sound` = 8653 WHERE `CreatureID` = 15339 AND `GroupID` = 5;
-- The Prophet Skeram: one line at the pull and one for a killed player; the five others are his proclamation before the battle (played by the script as a voice, there is no official text for them)
DELETE FROM `creature_text` WHERE `CreatureID` = 15263 AND ((`GroupID` = 0 AND `ID` IN (1, 2)) OR (`GroupID` = 1 AND `ID` IN (1, 2)) OR (`GroupID` = 2 AND `ID` = 0));
-- Bug Trio and Ouro's place: groups which are spawned until the encounter is done, so that they are there again after a failed try
DELETE FROM `spawn_group_template` WHERE `groupId` IN (672, 673);
INSERT INTO `spawn_group_template` (`groupId`, `groupName`, `groupFlags`) VALUES
(672, 'Temple of Ahn''Qiraj - Bug Trio', 4),
(673, 'Temple of Ahn''Qiraj - Ouro', 4);
DELETE FROM `spawn_group` WHERE `groupId` IN (672, 673);
INSERT INTO `spawn_group` (`groupId`, `spawnType`, `spawnId`) VALUES
(672, 0, 87601),
(672, 0, 87602),
(672, 0, 87603),
(673, 0, 88073);
DELETE FROM `instance_spawn_groups` WHERE `instanceMapId` = 531 AND `spawnGroupId` IN (672, 673);
INSERT INTO `instance_spawn_groups` (`instanceMapId`, `bossStateId`, `bossStates`, `spawnGroupId`, `flags`) VALUES
(531, 6, 23, 672, 1),
(531, 8, 23, 673, 1);
-- Bug Trio: the script gives the credit when the last of the three dies, not the death of Vem
UPDATE `instance_encounters` SET `creditType` = 1, `creditEntry` = 72959 WHERE `entry` = 710;
-- Twin Emperors: lines with the official texts, voices of the client
DELETE FROM `creature_text` WHERE `CreatureID` IN (15275, 15276, 15963);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(15275, 0, 0, 'Your fate is sealed!', 14, 0, 100, 0, 0, 8662, 11455, 0, 'Emperor Vek''nilash - killed a player'),
(15275, 1, 0, 'Vek''lor, I feel your pain!', 14, 0, 100, 0, 0, 8660, 11454, 0, 'Emperor Vek''nilash - death'),
(15275, 2, 0, 'Where are your manners, brother. Let us properly welcome our guests.', 14, 0, 100, 0, 0, 0, 11706, 0, 'Emperor Vek''nilash - intro 1'),
(15275, 3, 0, 'Oh so much pain...', 14, 0, 100, 0, 0, 0, 11708, 0, 'Emperor Vek''nilash - intro 2'),
(15275, 4, 0, 'The feast of souls begins now...', 14, 0, 100, 0, 0, 0, 11710, 0, 'Emperor Vek''nilash - intro 3'),
(15276, 0, 0, 'You will not escape death!', 14, 0, 100, 0, 0, 8658, 11453, 0, 'Emperor Vek''lor - killed a player'),
(15276, 1, 0, 'My brother, no!', 14, 0, 100, 0, 0, 8659, 11452, 0, 'Emperor Vek''lor - death'),
(15276, 2, 0, 'Only flesh and bone. Mortals are such easy prey...', 14, 0, 100, 0, 0, 0, 11702, 0, 'Emperor Vek''lor - intro 1'),
(15276, 3, 0, 'There will be pain...', 14, 0, 100, 0, 0, 0, 11707, 0, 'Emperor Vek''lor - intro 2'),
(15276, 4, 0, 'Come, little ones.', 14, 0, 100, 0, 0, 0, 11709, 0, 'Emperor Vek''lor - intro 3'),
(15963, 0, 0, 'The massive floating eyeball in the center of the chamber turns its gaze upon you. You stand before a god.', 16, 0, 100, 0, 0, 0, 11700, 1, 'The Master''s Eye - a raid comes in');
DELETE FROM `areatrigger_scripts` WHERE `entry` = 4047;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(4047, 'at_twin_emperors_intro');
-- Twin Emperors: both die by a real kill now, the reputation for the battle stays at one of them
DELETE FROM `creature_onkill_reward` WHERE `creature_id` = 15276;
-- Emperor Vek'lor and the Eye of C'Thun are not the credit creatures of their encounters, so they would come back two hours after the victory
UPDATE `creature` SET `spawntimesecs` = 604800 WHERE `guid` IN (87560, 88077) AND `id` IN (15589, 15276);
DELETE FROM `linked_respawn` WHERE `guid` IN (87560, 88077) AND `linkType` = 0; -- linked to itself: never again, also when the raid lock is extended
INSERT INTO `linked_respawn` (`guid`, `linkedGuid`, `linkType`) VALUES
(87560, 87560, 0),
(88077, 88077, 0);
-- C'Thun: reputation with the Brood of Nozdormu
UPDATE `creature_onkill_reward` SET `RewOnKillRepFaction2` = 910, `MaxStanding2` = 7, `RewOnKillRepValue2` = 2500 WHERE `creature_id` = 15727;
-- Vekniss Drone: replaced half a minute after the death of the last one, not at once
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `id` = 15300 AND `map` = 531 AND `spawntimesecs` = 0;
-- Viscidus: only physical hits break him while he is frozen
DELETE FROM `spell_script_names` WHERE `spell_id` = 25937;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(25937, 'spell_viscidus_freeze');
DELETE FROM `spell_proc` WHERE `SpellId` = 25937;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `Chance`) VALUES
(25937, 1, 680, 1, 0, 100);
-- Spawn of Fankriss: goes berserk 20 seconds after it appeared, not by its health
UPDATE `smart_scripts` SET `event_type` = 60, `event_param1` = 20000, `event_param2` = 20000, `event_param3` = 0, `event_param4` = 0, `event_flags` = 1, `comment` = 'Spawn of Fankriss - 20 Seconds After Spawn - Cast ''Berserk'' (No Repeat)' WHERE `entryorguid` = 15630 AND `source_type` = 0 AND `id` = 0;
-- Anubisath Sentinel: emote when he passes his ability on
DELETE FROM `creature_text` WHERE `CreatureID` = 15264 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(15264, 0, 0, '%s shares his powers with his brethren.', 16, 0, 100, 0, 0, 0, 11692, 0, 'Anubisath Sentinel - death');
-- Shadow Storm of the Anubisath creatures: hits enemies between 25 and 45 yards only
DELETE FROM `spell_script_names` WHERE `spell_id` IN (14297, 26555) AND `ScriptName` = 'spell_anubisath_sentinel_shadow_storm';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(14297, 'spell_anubisath_sentinel_shadow_storm'),
(26555, 'spell_anubisath_sentinel_shadow_storm');
-- Anubisath Defender: one ability of each pair, chosen at the pull, and one kind of helpers, at most four at a time
DELETE FROM `smart_scripts` WHERE `entryorguid` = 15277 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(15277, 0, 0, 0, 4, 0, 100, 512, 0, 0, 0, 0, 0, 31, 1, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - On Aggro - Set Random Phase Between 1-8'),
(15277, 0, 1, 0, 0, 85, 100, 0, 10000, 10000, 10000, 10000, 0, 11, 26558, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Meteor'' (Phase 1, 3, 5 & 7)'),
(15277, 0, 2, 0, 0, 170, 100, 0, 10000, 10000, 20000, 20000, 0, 11, 26556, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Plague'' (Phase 2, 4, 6 & 8)'),
(15277, 0, 3, 0, 0, 51, 100, 0, 5000, 5000, 10000, 10000, 0, 11, 26555, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Shadow Storm'' (Phase 1, 2, 5 & 6)'),
(15277, 0, 4, 0, 0, 204, 100, 0, 5000, 5000, 7000, 7000, 0, 11, 26554, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Thunderclap'' (Phase 3, 4, 7 & 8)'),
(15277, 0, 5, 0, 0, 15, 100, 1, 0, 0, 500, 500, 0, 11, 19595, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Shadow and Frost Reflect'' (Phase 1, 2, 3 & 4) (No Repeat)'),
(15277, 0, 6, 0, 0, 240, 100, 1, 0, 0, 500, 500, 0, 11, 13022, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Cast ''Fire and Arcane Reflect'' (Phase 5, 6, 7 & 8) (No Repeat)'),
(15277, 0, 7, 8, 2, 105, 100, 1, 0, 10, 0, 0, 0, 11, 8269, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - Between 0-10% Health - Cast ''Enrage'' (Phase 1, 4, 6 & 7) (No Repeat)'),
(15277, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - Between 0-10% Health - Say Line 0'),
(15277, 0, 9, 0, 2, 150, 100, 1, 0, 10, 0, 0, 0, 11, 25698, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - Between 0-10% Health - Cast ''Explode'' (Phase 2, 3, 5 & 8) (No Repeat)'),
(15277, 0, 10, 0, 0, 153, 100, 0, 5000, 5000, 12000, 12000, 0, 12, 15538, 3, 40000, 1, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Summon Creature ''Anubisath Swarmguard'' (Phase 1, 4, 5 & 8)'),
(15277, 0, 11, 0, 0, 102, 100, 0, 5000, 5000, 12000, 12000, 0, 12, 15537, 3, 40000, 1, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 'Anubisath Defender - In Combat - Summon Creature ''Anubisath Warrior'' (Phase 2, 3, 6 & 7)');
-- Anubisath Guardian: his helpers stay for a limited time, so that there are never more than four
UPDATE `smart_scripts` SET `event_chance` = 100, `event_param1` = 5000, `event_param2` = 5000, `event_param3` = 12000, `event_param4` = 12000, `action_type` = 12, `action_param1` = 15538, `action_param2` = 3, `action_param3` = 40000, `action_param4` = 1, `target_type` = 6, `comment` = 'Anubisath Guardian - In Combat - Summon Creature ''Anubisath Swarmguard'' (Phase 1 & 3)' WHERE `entryorguid` = 15355 AND `source_type` = 0 AND `id` = 9;
UPDATE `smart_scripts` SET `event_chance` = 100, `event_param1` = 5000, `event_param2` = 5000, `event_param3` = 12000, `event_param4` = 12000, `action_type` = 12, `action_param1` = 15537, `action_param2` = 3, `action_param3` = 40000, `action_param4` = 1, `target_type` = 6, `comment` = 'Anubisath Guardian - In Combat - Summon Creature ''Anubisath Warrior'' (Phase 2 & 4)' WHERE `entryorguid` = 15355 AND `source_type` = 0 AND `id` = 10;
-- Scarab Coffers in the Ruins (9) and Large Scarab Coffers in the Temple (11): their loot and locks exist already
DELETE FROM `gameobject` WHERE `guid` BETWEEN 416200 AND 416219 AND `id` IN (180690, 180691);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(416200, 180691, 509, 1, 1, -8706, 1535, 31.92, 1.5795, 0, 0, 0.710177, 0.704023, 604800, 255, 1),
(416201, 180691, 509, 1, 1, -9076, 1500, 21.83, 2.1504, 0, 0, 0.879685, 0.475556, 604800, 255, 1),
(416202, 180691, 509, 1, 1, -8773, 2010, 22.32, 3.2092, 0, 0, 0.999429, -0.033797, 604800, 255, 1),
(416203, 180691, 509, 1, 1, -9004, 1990, 31.01, 6.1517, 0, 0, 0.065695, -0.997840, 604800, 255, 1),
(416204, 180691, 509, 1, 1, -9121, 2189, 22.78, 0.1231, 0, 0, 0.061511, 0.998106, 604800, 255, 1),
(416205, 180691, 509, 1, 1, -9518, 2010, 107.47, 1.1351, 0, 0, 0.537568, 0.843221, 604800, 255, 1),
(416206, 180691, 509, 1, 1, -9687, 1651, 21.4, 0.1163, 0, 0, 0.058117, 0.998310, 604800, 255, 1),
(416207, 180691, 509, 1, 1, -9555, 1598, 27.89, 5.0477, 0, 0, 0.579196, -0.815188, 604800, 255, 1),
(416208, 180691, 509, 1, 1, -9341, 1204, 21.39, 1.4443, 0, 0, 0.661000, 0.750386, 604800, 255, 1),
(416209, 180690, 531, 1, 1, -8556, 1985, -3.17, 3.3562, 0, 0, 0.994248, -0.107098, 604800, 255, 1),
(416210, 180690, 531, 1, 1, -8130, 1135, -88.85, 0.5379, 0, 0, 0.265719, 0.964050, 604800, 255, 1),
(416211, 180690, 531, 1, 1, -8583, 1294, -68.78, 2.3583, 0, 0, 0.924282, 0.381711, 604800, 255, 1),
(416212, 180690, 531, 1, 1, -8674, 1594, -78.03, 4.1382, 0, 0, 0.878395, -0.477936, 604800, 255, 1),
(416213, 180690, 531, 1, 1, -8881, 1352, -95.26, 2.4054, 0, 0, 0.933014, 0.359840, 604800, 255, 1),
(416214, 180690, 531, 1, 1, -9104, 1505, -99.66, 5.313, 0, 0, 0.466290, -0.884632, 604800, 255, 1),
(416215, 180690, 531, 1, 1, -9202, 1485, -95.32, 0.2355, 0, 0, 0.117478, 0.993075, 604800, 255, 1),
(416216, 180690, 531, 1, 1, -9241, 1571, -76.81, 5.8812, 0, 0, 0.199642, -0.979869, 604800, 255, 1),
(416217, 180690, 531, 1, 1, -9159, 1582, -79.22, 4.1443, 0, 0, 0.876933, -0.480613, 604800, 255, 1),
(416218, 180690, 531, 1, 1, -9202, 1963, -50.74, 6.069, 0, 0, 0.106888, -0.994271, 604800, 255, 1),
(416219, 180690, 531, 1, 1, -8922, 1832, -22.37, 1.3651, 0, 0, 0.630774, 0.775967, 604800, 255, 1);
-- Keys of the coffers at the bosses of the two raids (the Bug Trio leaves the loot of the last one, the Twin Emperors one key)
DELETE FROM `creature_loot_template` WHERE `Item` IN (76401, 76402) AND `Entry` IN (15348, 15341, 15340, 15370, 15369, 15339, 15263, 15516, 15510, 15509, 15299, 15517, 15511, 15543, 15544, 15276, 15727);
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(15348, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15341, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15340, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15370, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15369, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15339, 76401, 0, 100, 0, 0, 1, 0, 1, 1, 'Scarab Coffer Key'),
(15263, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15516, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15510, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15509, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15299, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15517, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15511, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15543, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15544, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15276, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key'),
(15727, 76402, 0, 100, 0, 0, 1, 0, 1, 1, 'Greater Scarab Coffer Key');
-- The Scarab Bag of the coffers needs no quest (there is none for it), so it never lay in them
UPDATE `gameobject_loot_template` SET `QuestRequired` = 0, `MaxCount` = 2 WHERE `Entry` = 17532 AND `Item` = 21156;
UPDATE `gameobject_loot_template` SET `QuestRequired` = 0 WHERE `Entry` = 17533 AND `Item` = 21156;
