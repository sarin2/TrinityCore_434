-- Goblin start zone Kezan (zone 4737): later stages of the zone and the quests which could not be completed

-- 1. Stages. Without a phase the city looks as at the beginning (phase 169).
DELETE FROM `phase_area` WHERE (`AreaId`, `PhaseId`) IN ((4765, 379), (4765, 380), (4765, 381), (4765, 382), (4737, 383), (4737, 384));
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(4765, 379, 'KTC Headquarters - Life of the Party'),
(4765, 380, 'KTC Headquarters - Pirate Party Crashers'),
(4765, 381, 'KTC Headquarters - The Uninvited Guest'),
(4765, 382, 'KTC Headquarters - A Bazillion Macaroons'),
(4737, 383, 'Kezan - Preparing the escape'),
(4737, 384, 'Kezan - 447 and Life Savings');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND (`SourceGroup`, `SourceEntry`) IN ((379, 4765), (380, 4765), (381, 4765), (382, 4765), (383, 4737), (384, 4737));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(26, 379, 4765, 0, 0, 47, 0, 14113, 8, 0, 0, 0, 0, '', 'Phase 379 in area 4765 - quest 14113 incomplete'),
(26, 380, 4765, 0, 0, 47, 0, 14113, 66, 0, 0, 0, 0, '', 'Phase 380 in area 4765 - quest 14113 complete or rewarded'),
(26, 380, 4765, 0, 0, 47, 0, 14115, 66, 0, 1, 0, 0, '', 'Phase 380 in area 4765 - quest 14115 not complete'),
(26, 379, 4765, 0, 1, 47, 0, 14153, 8, 0, 0, 0, 0, '', 'Phase 379 in area 4765 - quest 14153 incomplete'),
(26, 380, 4765, 0, 1, 47, 0, 14153, 66, 0, 0, 0, 0, '', 'Phase 380 in area 4765 - quest 14153 complete or rewarded'),
(26, 380, 4765, 0, 1, 47, 0, 14115, 66, 0, 1, 0, 0, '', 'Phase 380 in area 4765 - quest 14115 not complete'),
(26, 381, 4765, 0, 0, 47, 0, 14115, 66, 0, 0, 0, 0, '', 'Phase 381 in area 4765 - quest 14115 complete or rewarded'),
(26, 381, 4765, 0, 0, 47, 0, 14120, 74, 0, 1, 0, 0, '', 'Phase 381 in area 4765 - quest 14120 not taken'),
(26, 382, 4765, 0, 0, 47, 0, 14120, 10, 0, 0, 0, 0, '', 'Phase 382 in area 4765 - quest 14120 taken'),
(26, 383, 4737, 0, 0, 47, 0, 14120, 64, 0, 0, 0, 0, '', 'Phase 383 in area 4737 - quest 14120 rewarded'),
(26, 383, 4737, 0, 0, 47, 0, 14121, 64, 0, 1, 0, 0, '', 'Phase 383 in area 4737 - quest 14121 not rewarded'),
(26, 384, 4737, 0, 0, 47, 0, 14121, 64, 0, 0, 0, 0, '', 'Phase 384 in area 4737 - quest 14121 rewarded'),
(26, 383, 4737, 0, 1, 47, 0, 14120, 64, 0, 0, 0, 0, '', 'Phase 383 in area 4737 - quest 14120 rewarded'),
(26, 383, 4737, 0, 1, 47, 0, 14122, 64, 0, 1, 0, 0, '', 'Phase 383 in area 4737 - quest 14122 not rewarded'),
(26, 384, 4737, 0, 0, 47, 0, 14122, 64, 0, 0, 0, 0, '', 'Phase 384 in area 4737 - quest 14122 rewarded'),
(26, 383, 4737, 0, 2, 47, 0, 14120, 64, 0, 0, 0, 0, '', 'Phase 383 in area 4737 - quest 14120 rewarded'),
(26, 383, 4737, 0, 2, 47, 0, 14123, 64, 0, 1, 0, 0, '', 'Phase 383 in area 4737 - quest 14123 not rewarded'),
(26, 384, 4737, 0, 0, 47, 0, 14123, 64, 0, 0, 0, 0, '', 'Phase 384 in area 4737 - quest 14123 rewarded'),
(26, 383, 4737, 0, 3, 47, 0, 14120, 64, 0, 0, 0, 0, '', 'Phase 383 in area 4737 - quest 14120 rewarded'),
(26, 383, 4737, 0, 3, 47, 0, 14124, 64, 0, 1, 0, 0, '', 'Phase 383 in area 4737 - quest 14124 not rewarded'),
(26, 384, 4737, 0, 0, 47, 0, 14124, 64, 0, 0, 0, 0, '', 'Phase 384 in area 4737 - quest 14124 rewarded');

-- Trade Prince Gallywix waits upstairs in the headquarters, Megs Dreadshredder stays at her place while the city falls
DELETE FROM `creature` WHERE `guid` IN (399000, 399001);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(399000, 35222, 648, 4737, 4765, 1, 0, 1, 381, 0, -1, 0, 0, -8413, 1361, 117.3, 2.6, 300, 0, 0, 0, 0, 0, NULL, NULL, NULL, '', 0),
(399001, 34874, 648, 4737, 4765, 1, 0, 1, 383, 0, -1, 0, 0, -8435.33, 1316.88, 102.632, 0.959931, 300, 0, 0, 0, 0, 0, NULL, NULL, NULL, '', 0);

-- The only spirit healer of the zone, the mailbox, road signs, forges and the things to sabotage exist in every stage
UPDATE `creature` SET `phaseUseFlags`=1 WHERE `guid`=252873 AND `id`=39660;
UPDATE `gameobject` SET `phaseUseFlags`=1 WHERE `map`=648 AND `PhaseId`=169 AND `position_x`<-7500 AND `id` IN (201733, 201734, 201735, 202594, 203420, 203421, 203422, 203423, 203424, 203425, 203426, 204124, 204125, 207235, 207236, 207237, 207238, 207239, 207240, 207241, 207242, 207243, 207244, 207245, 207246, 207252, 207253, 207258, 207260, 207261, 207262, 207627);

-- The headquarters burn only after the gasbot exploded (quest invisibility 1, the same as the Claims Adjuster)
DELETE FROM `gameobject_addon` WHERE `guid` IN (SELECT `guid` FROM `gameobject` WHERE `map`=648 AND `PhaseId`=384 AND `id` IN (181886, 201745));
INSERT INTO `gameobject_addon` (`guid`, `parent_rotation0`, `parent_rotation1`, `parent_rotation2`, `parent_rotation3`, `invisibilityType`, `invisibilityValue`)
SELECT `guid`, 0, 0, 0, 1, 7, 1 FROM `gameobject` WHERE `map`=648 AND `PhaseId`=384 AND `id` IN (181886, 201745);

DELETE FROM `spell_area` WHERE (`spell`=49416 AND `area`=4765) OR (`spell`=75098 AND `area`=4768);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 4765, 14125, 0, 0, 0, 2, 3, 66, 0),
(75098, 4768, 14123, 0, 0, 0, 2, 3, 10, 0);

-- 2. Order of the quests: the party begins when everything is prepared, each player is sent by the partner
UPDATE `quest_template_addon` SET `PrevQuestID`=14071 WHERE `ID` IN (26711, 26712);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND (`SourceGroup`, `SourceEntry`) IN ((0, 14113), (0, 14153), (0, 26711), (0, 26712));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 14113, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, '', 'Life of the Party 14113 - gender'),
(19, 0, 14113, 0, 0, 8, 0, 14070, 0, 0, 0, 0, 0, '', 'Life of the Party 14113 - quest 14070 rewarded'),
(19, 0, 14113, 0, 0, 8, 0, 24520, 0, 0, 0, 0, 0, '', 'Life of the Party 14113 - quest 24520 rewarded'),
(19, 0, 14113, 0, 0, 8, 0, 14109, 0, 0, 0, 0, 0, '', 'Life of the Party 14113 - quest 14109 rewarded'),
(19, 0, 14153, 0, 0, 20, 0, 1, 0, 0, 0, 0, 0, '', 'Life of the Party 14153 - gender'),
(19, 0, 14153, 0, 0, 8, 0, 14070, 0, 0, 0, 0, 0, '', 'Life of the Party 14153 - quest 14070 rewarded'),
(19, 0, 14153, 0, 0, 8, 0, 24520, 0, 0, 0, 0, 0, '', 'Life of the Party 14153 - quest 24520 rewarded'),
(19, 0, 14153, 0, 0, 8, 0, 14110, 0, 0, 0, 0, 0, '', 'Life of the Party 14153 - quest 14110 rewarded'),
(19, 0, 26712, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, '', 'Off to the Bank 26712 - gender'),
(19, 0, 26711, 0, 0, 20, 0, 1, 0, 0, 0, 0, 0, '', 'Off to the Bank 26711 - gender');

-- 3. Vehicles and scripts
UPDATE `creature_template` SET `VehicleId`=448, `speed_run`=2, `ScriptName`='npc_kezan_hot_rod' WHERE `entry`=34840;
UPDATE `creature_template` SET `VehicleId`=592, `speed_run`=2, `ScriptName`='npc_kezan_sassys_hot_rod' WHERE `entry`=37676;
UPDATE `creature_template` SET `VehicleId`=476, `npcflag`=0, `ScriptName`='npc_kezan_bank_vault' WHERE `entry`=35486;
UPDATE `creature_template` SET `VehicleId`=579, `ScriptName`='npc_kezan_buccaneer' WHERE `entry`=37179;
UPDATE `creature_template` SET `VehicleId`=582, `ScriptName`='npc_kezan_buccaneer_kicker' WHERE `entry`=37213;
UPDATE `creature_template` SET `npcflag`=0, `ScriptName`='npc_kezan_homie' WHERE `entry` IN (34957, 34958, 34959);
UPDATE `creature_template` SET `npcflag`=0, `ScriptName`='npc_kezan_steamwheedle_shark' WHERE `entry`=37114;
UPDATE `creature_template` SET `npcflag`=0, `ScriptName`='npc_kezan_gasbot' WHERE `entry`=37598;
UPDATE `creature_template` SET `ScriptName`='npc_kezan_deathwing' WHERE `entry`=48572;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_kezan_partygoer' WHERE `entry` IN (35175, 35186);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_kezan_villa_mook' WHERE `entry`=35609;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_kezan_keensnout_potbelly' WHERE `entry`=35613;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (35186, 35609, 35613);

-- These creatures only give credit, they never offered the quests
DELETE FROM `creature_queststarter` WHERE (`id`, `quest`) IN ((34957, 14071), (34958, 14071), (34959, 14071), (35486, 14122), (37114, 24502), (37598, 14125));

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_kezan_kick_footbomb', 'spell_kezan_resignal_shredder', 'spell_kezan_vault_tool', 'spell_kezan_vault_interact', 'spell_kezan_mook_disguise', 'spell_kezan_kablooey_bombs', 'spell_kezan_gasbot_control_panel', 'spell_kezan_summon_sassys_hot_rod', 'spell_kezan_board_yacht', 'spell_kezan_life_savings_complete');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(70051, 'spell_kezan_kick_footbomb'),
(70062, 'spell_kezan_resignal_shredder'),
(67508, 'spell_kezan_vault_tool'),
(67522, 'spell_kezan_vault_tool'),
(67524, 'spell_kezan_vault_tool'),
(67525, 'spell_kezan_vault_tool'),
(67526, 'spell_kezan_vault_tool'),
(67555, 'spell_kezan_vault_interact'),
(75098, 'spell_kezan_mook_disguise'),
(67682, 'spell_kezan_kablooey_bombs'),
(70253, 'spell_kezan_gasbot_control_panel'),
(70319, 'spell_kezan_summon_sassys_hot_rod'),
(70389, 'spell_kezan_board_yacht'),
(92629, 'spell_kezan_board_yacht'),
(91847, 'spell_kezan_life_savings_complete');

-- 4. Texts
DELETE FROM `creature_text` WHERE `CreatureID` IN (35175, 35486, 37179, 37213);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT 35175, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment` FROM (SELECT * FROM `creature_text` WHERE `CreatureID`=35186) t;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT 35486, 0, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35566
UNION ALL SELECT 35486, 1, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35567
UNION ALL SELECT 35486, 2, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35568
UNION ALL SELECT 35486, 3, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35702
UNION ALL SELECT 35486, 4, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35704
UNION ALL SELECT 35486, 5, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35700
UNION ALL SELECT 35486, 6, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35577
UNION ALL SELECT 35486, 7, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35578
UNION ALL SELECT 35486, 8, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35579
UNION ALL SELECT 35486, 9, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Vault to Player' FROM `broadcast_text` WHERE `ID`=35576
UNION ALL SELECT 37179, 0, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Bilgewater Buccaneer to Player' FROM `broadcast_text` WHERE `ID`=36985
UNION ALL SELECT 37213, 0, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Bilgewater Buccaneer to Player' FROM `broadcast_text` WHERE `ID`=37050;

-- 5. The shredder on Kajaro Field can be entered with one of the footbomb quests. Coach Crosscheck sends the player back into it.
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216 WHERE `entry`=48526;
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=48526;
UPDATE `creature_addon` SET `auras`='' WHERE `guid`=252174;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=48526;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(48526, 70015, 1, 0),
(48526, 70075, 1, 0);

DELETE FROM `gossip_menu_option` WHERE (`MenuID`, `OptionID`) IN ((10547, 0), (10884, 0));
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`)
SELECT 10547, 0, 0, COALESCE(NULLIF(`Text`, ''), `Text1`), `ID`, 1, 1, 0, 0, 0, 0, '', 0, 0 FROM `broadcast_text` WHERE `ID`=37228
UNION ALL SELECT 10884, 0, 0, COALESCE(NULLIF(`Text`, ''), `Text1`), `ID`, 1, 1, 0, 0, 0, 0, '', 0, 0 FROM `broadcast_text` WHERE `ID`=36980;

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=34668 AND `id` IN (17, 18)) OR (`entryorguid`=37106 AND `id` IN (4, 5)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34668, 0, 17, 18, 62, 0, 100, 0, 10547, 0, 0, 0, 11, 70319, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Gossip Option 0 Selected - Invoker Cast 70319'),
(34668, 0, 18, 0, 61, 0, 100, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Gossip Option 0 Selected - Close Gossip'),
(37106, 0, 4, 5, 62, 0, 100, 0, 10884, 0, 0, 0, 11, 70062, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Coach Crosscheck - On Gossip Option 0 Selected - Invoker Cast 70062'),
(37106, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Coach Crosscheck - On Gossip Option 0 Selected - Close Gossip');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND (`SourceGroup`, `SourceEntry`) IN ((10547, 0), (10884, 0));
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND (`SourceGroup`, `SourceEntry`) IN ((48526, 70015), (48526, 70075));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10547, 0, 0, 0, 47, 0, 14126, 10, 0, 0, 0, 0, '', 'Sassy Hardwrench - drive to the yacht with quest Life Savings'),
(15, 10884, 0, 0, 0, 47, 0, 24502, 8, 0, 0, 0, 0, '', 'Coach Crosscheck - back into the game with quest Necessary Roughness'),
(15, 10884, 0, 0, 1, 47, 0, 24503, 8, 0, 0, 0, 0, '', 'Coach Crosscheck - back into the game with quest Fourth and Goal'),
(15, 10884, 0, 0, 2, 47, 0, 28414, 8, 0, 0, 0, 0, '', 'Coach Crosscheck - back into the game with quest Fourth and Goal'),
(18, 48526, 70015, 0, 0, 47, 0, 24502, 8, 0, 0, 0, 0, '', 'Bilgewater Buccaneer - quest Necessary Roughness taken'),
(18, 48526, 70075, 0, 0, 47, 0, 24503, 8, 0, 0, 0, 0, '', 'Bilgewater Buccaneer - quest Fourth and Goal taken'),
(18, 48526, 70075, 0, 1, 47, 0, 28414, 8, 0, 0, 0, 0, '', 'Bilgewater Buccaneer - quest Fourth and Goal taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (69993, 70015);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 69993, 0, 0, 31, 0, 3, 37114, 0, 0, 0, 0, '', 'Throw Footbomb - target Steamwheedle Shark'),
(13, 1, 70015, 0, 0, 31, 0, 3, 48526, 0, 0, 0, 0, '', 'Summon Bilgewater Buccaneer - at the shredder on the field');

-- The spare keys of the car are for players who had it already and lost its keys
UPDATE `quest_template_addon` SET `PrevQuestID`=14071, `SpecialFlags`=`SpecialFlags`|1 WHERE `ID`=28607;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND (`SourceGroup`, `SourceEntry`) IN ((0, 28607));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28607, 0, 0, 2, 0, 46856, 1, 0, 1, 0, 0, '', 'The Keys to the Hot Rod - keys not in the bags');

-- The dealers for the quest The New You: their options were never offered and led to a menu which does not exist
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID` IN (10620, 10622, 10624) AND `OptionID`=0;
UPDATE `smart_scripts` SET `link`=0, `event_param1`=10620, `action_type`=134, `action_param2`=2 WHERE `entryorguid`=35126 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `link`=0, `event_param1`=10622, `action_type`=134, `action_param2`=2 WHERE `entryorguid`=35128 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `link`=0, `event_param1`=10624, `action_type`=134, `action_param2`=2 WHERE `entryorguid`=35130 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35126, 35128, 35130) AND `source_type`=0 AND `id`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (10620, 10622, 10624) AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10620, 0, 0, 0, 47, 0, 14109, 8, 0, 0, 0, 0, '', 'Gappy Silvertooth - quest The New You taken'),
(15, 10620, 0, 0, 0, 2, 0, 47045, 1, 0, 1, 0, 0, '', 'Gappy Silvertooth - item not in the bags'),
(15, 10620, 0, 0, 1, 47, 0, 14110, 8, 0, 0, 0, 0, '', 'Gappy Silvertooth - quest The New You taken'),
(15, 10620, 0, 0, 1, 2, 0, 47045, 1, 0, 1, 0, 0, '', 'Gappy Silvertooth - item not in the bags'),
(15, 10622, 0, 0, 0, 47, 0, 14109, 8, 0, 0, 0, 0, '', 'Szabo - quest The New You taken'),
(15, 10622, 0, 0, 0, 2, 0, 47046, 1, 0, 1, 0, 0, '', 'Szabo - item not in the bags'),
(15, 10622, 0, 0, 1, 47, 0, 14110, 8, 0, 0, 0, 0, '', 'Szabo - quest The New You taken'),
(15, 10622, 0, 0, 1, 2, 0, 47046, 1, 0, 1, 0, 0, '', 'Szabo - item not in the bags'),
(15, 10624, 0, 0, 0, 47, 0, 14109, 8, 0, 0, 0, 0, '', 'Missa Spekkies - quest The New You taken'),
(15, 10624, 0, 0, 0, 2, 0, 47047, 1, 0, 1, 0, 0, '', 'Missa Spekkies - item not in the bags'),
(15, 10624, 0, 0, 1, 47, 0, 14110, 8, 0, 0, 0, 0, '', 'Missa Spekkies - quest The New You taken'),
(15, 10624, 0, 0, 1, 2, 0, 47047, 1, 0, 1, 0, 0, '', 'Missa Spekkies - item not in the bags');
