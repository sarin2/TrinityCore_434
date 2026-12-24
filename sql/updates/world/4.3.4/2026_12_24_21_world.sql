-- Class training quests of the starting zones which nothing gave the credit for

-- Healers (10072, 14009, 24766, 24784, 26200, 27066, 27067): the wounded creatures did not react to Flash Heal and Rejuvenation
-- Darkspear Trolls (24640, 24752, 24760, 24772, 24778, 26274): the Tiki Targets did not react to the practiced ability
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38038, 42501, 44857, 45199, 47057, 48305);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38038, 42501, 44857, 45199, 47057, 48305) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42501, 0, 0, 0, 8, 0, 100, 0, 2061, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Infantry - On Spellhit \'Flash Heal\' - Quest Credit \'Spell Practice Credit\''),
(44857, 0, 0, 0, 8, 0, 100, 0, 2061, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Outrunner - On Spellhit \'Flash Heal\' - Quest Credit \'Spell Practice Credit\''),
(45199, 0, 0, 0, 8, 0, 100, 0, 2061, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Brave - On Spellhit \'Flash Heal\' - Quest Credit \'Spell Practice Credit\''),
(45199, 0, 1, 0, 8, 0, 100, 0, 774, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Brave - On Spellhit \'Rejuvenation\' - Quest Credit \'Spell Practice Credit\''),
(47057, 0, 0, 0, 8, 0, 100, 0, 2061, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Darkspear Watcher - On Spellhit \'Flash Heal\' - Quest Credit \'Spell Practice Credit\''),
(47057, 0, 1, 0, 8, 0, 100, 0, 774, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Wounded Darkspear Watcher - On Spellhit \'Rejuvenation\' - Quest Credit \'Spell Practice Credit\''),
(48305, 0, 0, 0, 8, 0, 100, 0, 2061, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Injured Employee - On Spellhit \'Flash Heal\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 0, 0, 8, 0, 100, 0, 100, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Charge\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 1, 0, 8, 0, 100, 0, 348, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Immolate\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 2, 0, 8, 0, 100, 0, 2098, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Eviscerate\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 3, 0, 8, 0, 100, 0, 5143, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Arcane Missiles\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 4, 0, 8, 0, 100, 0, 56641, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Steady Shot\' - Quest Credit \'Spell Practice Credit\''),
(38038, 0, 5, 0, 8, 0, 100, 0, 73899, 0, 0, 0, 0, 33, 44175, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Spellhit \'Primal Strike\' - Quest Credit \'Spell Practice Credit\'');

-- Aiding the Injured (26970): the Injured Draenei were immune to players and could not be healed, the credit comes from npc_injured_draenei
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~256 WHERE `entry`=16971;

-- Arcane Missiles (26940): offered by Aggra in the Maelstrom (45006) instead of the mage trainer Rhyanda in Aldrassil (43006)
DELETE FROM `creature_queststarter` WHERE `quest`=26940;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(43006, 26940);

-- Proving Pit (24642, 24754, 24762, 24768, 24774, 24780, 24786, 26276): the jailor gave no credit and never released the scout
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38142, 39062);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38142, 39062) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39062, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Reset - Set Event Phase 1'),
(39062, 0, 1, 2, 62, 0, 100, 0, 10974, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Gossip Option 1 Selected - Close Gossip'),
(39062, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 39062, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Quest Credit \'Darkspear Jailor\''),
(39062, 0, 3, 4, 62, 1, 100, 0, 10974, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Gossip Option 1 Selected - Say Line 0 (Phase 1)'),
(39062, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Set Event Phase 2'),
(39062, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 2000, 2000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Create Timed Event 1'),
(39062, 0, 6, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 69, 1, 0, 0, 2, 0, 0, 20, 201968, 30, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Timed Event 1 - Move to \'Darkspear Cage\''),
(39062, 0, 7, 8, 34, 0, 100, 0, 8, 1, 0, 0, 0, 5, 69, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Reached Point 1 - Play Emote 69'),
(39062, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 20, 201968, 15, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Activate \'Darkspear Cage\''),
(39062, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 38142, 15, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Set Data 1 1 \'Captive Spitescale Scout\''),
(39062, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 2, 1500, 1500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Link - Create Timed Event 2'),
(39062, 0, 11, 0, 59, 0, 100, 0, 2, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, -1159.28, -5530.03, 11.9796, 0, 'Darkspear Jailor - On Timed Event 2 - Move Home (spawn 309082)'),
(39062, 0, 12, 0, 59, 0, 100, 0, 2, 0, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, -1143.19, -5429.96, 13.9773, 0, 'Darkspear Jailor - On Timed Event 2 - Move Home (spawn 309155)'),
(39062, 0, 13, 0, 34, 0, 100, 0, 8, 2, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Reached Point 2 - Set Orientation Home Position'),
(39062, 0, 14, 0, 64, 2, 100, 0, 0, 0, 0, 0, 0, 98, 10973, 15252, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Gossip Hello - Send Gossip Menu 10973 (Phase 2)'),
(39062, 0, 15, 0, 38, 0, 100, 0, 1, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Jailor - On Data Set 1 0 - Set Event Phase 1'),
(38142, 0, 0, 1, 11, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Respawn - Set Flag Immune To Players'),
(38142, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 20, 201968, 15, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Link - Reset \'Darkspear Cage\''),
(38142, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 0, 0, 0, 0, 0, 19, 39062, 30, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Link - Set Data 1 0 \'Darkspear Jailor\''),
(38142, 0, 3, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Data Set 1 1 - Set Run Off'),
(38142, 0, 4, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -1149.03, -5526.18, 8.10457, 0, 'Captive Spitescale Scout - On Data Set 1 1 - Move into the Pit (spawn 309093)'),
(38142, 0, 5, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -1142.49, -5415.59, 10.59766, 0, 'Captive Spitescale Scout - On Data Set 1 1 - Move into the Pit (spawn 309164)'),
(38142, 0, 6, 7, 34, 0, 100, 0, 8, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Reached Point 1 - Say Line 0'),
(38142, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Link - Remove Flag Immune To Players'),
(38142, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Link - Set Run On'),
(38142, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 100000, 100000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Link - Create Timed Event 1'),
(38142, 0, 10, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 41, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Timed Event 1 - Despawn and Respawn (nobody fought it)'),
(38142, 0, 11, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 74, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Aggro - Remove Timed Event 1'),
(38142, 0, 12, 0, 0, 0, 100, 1, 2000, 4000, 0, 0, 0, 11, 15089, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - In Combat - Cast \'Frost Shock\' (No Repeat)'),
(38142, 0, 13, 0, 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Evade - Despawn and Respawn'),
(38142, 0, 14, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 41, 10000, 7, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Death - Despawn and Respawn');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (38142, 39062) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 12, 39062, 0, 0, 31, 1, 3, 39062, 309082, 0, 0, 0, '', 'Darkspear Jailor - Move Home only for spawn 309082'),
(22, 13, 39062, 0, 0, 31, 1, 3, 39062, 309155, 0, 0, 0, '', 'Darkspear Jailor - Move Home only for spawn 309155'),
(22, 5, 38142, 0, 0, 31, 1, 3, 38142, 309093, 0, 0, 0, '', 'Captive Spitescale Scout - Move into the Pit only for spawn 309093'),
(22, 6, 38142, 0, 0, 31, 1, 3, 38142, 309164, 0, 0, 0, '', 'Captive Spitescale Scout - Move into the Pit only for spawn 309164');

DELETE FROM `creature_text` WHERE `CreatureID` IN (38142, 39062);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39062, 0, 0, 'Get in the pit and show us your stuff, $G boy:girl;.', 12, 0, 100, 0, 0, 0, 37886, 0, 'Darkspear Jailor - Proving Pit'),
(38142, 0, 0, 'They sssend you to your death, youngling.', 12, 0, 100, 0, 0, 0, 39091, 0, 'Captive Spitescale Scout - Proving Pit'),
(38142, 0, 1, 'I sshal ssslaughter you, Darksspear runt! ', 12, 0, 100, 0, 0, 0, 39089, 0, 'Captive Spitescale Scout - Proving Pit'),
(38142, 0, 2, 'The Sssea Witch will kill you all.', 12, 0, 100, 0, 0, 0, 39090, 0, 'Captive Spitescale Scout - Proving Pit'),
(38142, 0, 3, 'I sshal tasste your blood, landling.', 12, 0, 100, 0, 0, 0, 39092, 0, 'Captive Spitescale Scout - Proving Pit');
