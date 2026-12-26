-- Quests of the Horde starting zones and Orgrimmar whose objectives nothing in the world completed
-- Creature guid 473000, gameobject guids 472200 and 472201, waypoints 236300

-- ################ Durotar ################
-- 25187 Lost in the Floods
-- Thonk's Spyglass (item 52514, spell 73817) needs the spell focus object on top of the watchtower, which was missing, and nothing handled its script effect.
-- Every use now calls the next of the four telescopes. It flies to the person, the view of the player goes with it and the player stays on the tower.
-- The credit comes at the end of the look and only when the player has not cancelled it. Three hidden client auras remember whom the player saw last.
-- ESTIMATE: position of the focus object (centre of the platform), end points and speed of the telescopes
DELETE FROM `gameobject` WHERE `guid`=472200;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472200, 203084, 1, 0, 0, 1, 0, 1, 169, 0, -1, 387.95, -4585.69, 76.72, 0, 0, 0, 0, 1, 60, 255, 1, '', 0);
DELETE FROM `spell_scripts` WHERE `id`=73817;
INSERT INTO `spell_scripts` (`id`, `effIndex`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(73817, 0, 0, 15, 73741, 1, 1, 0, 0, 0, 0),
(73817, 0, 0, 15, 73763, 1, 1, 0, 0, 0, 0),
(73817, 0, 0, 15, 73764, 1, 1, 0, 0, 0, 0),
(73817, 0, 0, 15, 73765, 1, 1, 0, 0, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=73741 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=73763 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=73764 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=73765 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 73741, 0, 0, 1, 0, 94562, 0, 0, 1, 0, 0, '', 'Thonk''s Spyglass - telescope for Raggaran - first look'),
(17, 0, 73741, 0, 0, 1, 0, 83858, 0, 0, 1, 0, 0, '', 'Thonk''s Spyglass - telescope for Raggaran - first look'),
(17, 0, 73741, 0, 0, 1, 0, 68579, 0, 0, 1, 0, 0, '', 'Thonk''s Spyglass - telescope for Raggaran - first look'),
(17, 0, 73763, 0, 0, 1, 0, 94562, 0, 0, 0, 0, 0, '', 'Thonk''s Spyglass - telescope for the flooded hut of Tekla - after the look before'),
(17, 0, 73764, 0, 0, 1, 0, 83858, 0, 0, 0, 0, 0, '', 'Thonk''s Spyglass - telescope for Misha - after the look before'),
(17, 0, 73765, 0, 0, 1, 0, 68579, 0, 0, 0, 0, 0, '', 'Thonk''s Spyglass - telescope for Zen''Taji - after the look before');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39320, 39345, 39346, 39347);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39320 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39320, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3932000, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3932000 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3932000, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Disable Gravity'),
(3932000, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Can Fly'),
(3932000, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 6277, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Player: Cast ''Bind Sight'''),
(3932000, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 1, 0, 700, 0, 8, 0, 0, 0, 57.5, -4228.9, 42.0, 0, 'Durotar Watershed Telescope 01 - On Script - Fly to Raggaran'),
(3932000, 9, 4, 0, 0, 0, 100, 0, 11500, 11500, 0, 0, 0, 33, 39357, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Quest Credit ''Lost in the Floods'''),
(3932000, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 75, 94562, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Player: Remember this look'),
(3932000, 9, 6, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 01 - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39345 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39345, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3934500, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3934500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3934500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Disable Gravity'),
(3934500, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Can Fly'),
(3934500, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 6277, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Player: Cast ''Bind Sight'''),
(3934500, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 1, 0, 700, 0, 8, 0, 0, 0, 554.8, -4121.7, 30.0, 0, 'Durotar Watershed Telescope 02 - On Script - Fly to the flooded hut of Tekla'),
(3934500, 9, 4, 0, 0, 0, 100, 0, 11500, 11500, 0, 0, 0, 33, 39358, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Quest Credit ''Lost in the Floods'''),
(3934500, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 75, 83858, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Player: Remember this look'),
(3934500, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 94562, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Player: Forget the look before'),
(3934500, 9, 7, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 02 - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39346 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39346, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3934600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3934600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3934600, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Disable Gravity'),
(3934600, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Can Fly'),
(3934600, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 6277, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Player: Cast ''Bind Sight'''),
(3934600, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 1, 0, 700, 0, 8, 0, 0, 0, 718.2, -4265.8, 27.5, 0, 'Durotar Watershed Telescope 03 - On Script - Fly to Misha'),
(3934600, 9, 4, 0, 0, 0, 100, 0, 11500, 11500, 0, 0, 0, 33, 39359, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Quest Credit ''Lost in the Floods'''),
(3934600, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 75, 68579, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Player: Remember this look'),
(3934600, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 83858, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Player: Forget the look before'),
(3934600, 9, 7, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 03 - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=39347 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39347, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3934700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3934700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3934700, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Disable Gravity'),
(3934700, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Can Fly'),
(3934700, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 134, 6277, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Player: Cast ''Bind Sight'''),
(3934700, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 1, 0, 1, 0, 700, 0, 8, 0, 0, 0, 350.6, -3871.9, 28.5, 0, 'Durotar Watershed Telescope 04 - On Script - Fly to Zen''Taji'),
(3934700, 9, 4, 0, 0, 0, 100, 0, 11500, 11500, 0, 0, 0, 33, 39360, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Quest Credit ''Lost in the Floods'''),
(3934700, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 68579, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Player: Forget the look before'),
(3934700, 9, 6, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Durotar Watershed Telescope 04 - On Script - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=3932000 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=3932000 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=3934500 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=3934500 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=7 AND `SourceEntry`=3934500 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=3934600 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=3934600 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=7 AND `SourceEntry`=3934600 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=3934700 AND `SourceId`=9;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=3934700 AND `SourceId`=9;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 3932000, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 01 - only while the player still looks through the telescope'),
(22, 6, 3932000, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 01 - only while the player still looks through the telescope'),
(22, 5, 3934500, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 02 - only while the player still looks through the telescope'),
(22, 6, 3934500, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 02 - only while the player still looks through the telescope'),
(22, 7, 3934500, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 02 - only while the player still looks through the telescope'),
(22, 5, 3934600, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 03 - only while the player still looks through the telescope'),
(22, 6, 3934600, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 03 - only while the player still looks through the telescope'),
(22, 7, 3934600, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 03 - only while the player still looks through the telescope'),
(22, 5, 3934700, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 04 - only while the player still looks through the telescope'),
(22, 6, 3934700, 9, 0, 1, 1, 6277, 0, 0, 0, 0, 0, '', 'Durotar Watershed Telescope 04 - only while the player still looks through the telescope');

-- 25188 Watershed Patrol
-- The quests 25189, 25192, 25193 and 25195 give their credit by the reward spells 73750 to 73753. These spells were there, but without effect.
DELETE FROM `spelleffect_dbc` WHERE `SpellID` IN (73750, 73751, 73752, 73753);
INSERT INTO `spelleffect_dbc` (`Id`, `Effect`, `EffectChainAmplitude`, `EffectMiscValue`, `EffectImplicitTargetA`, `SpellID`, `EffectIndex`, `Comment`) VALUES
(162240, 90, 1, 39331, 25, 73750, 0, 'Durotar Watershed Quest Kill Credit 1'),
(162241, 90, 1, 39332, 25, 73751, 0, 'Durotar Watershed Quest Kill Credit 2'),
(162242, 90, 1, 39333, 25, 73752, 0, 'Durotar Watershed Quest Kill Credit 3'),
(162243, 90, 1, 39334, 25, 73753, 0, 'Durotar Watershed Quest Kill Credit 4');
-- These four quests can be done before Watershed Patrol. Thonk gives the credit for them when the quest is taken, and when somebody who took it earlier talks to him.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39323);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39323 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39323, 0, 0, 0, 19, 0, 100, 0, 25188, 0, 0, 0, 0, 85, 73750, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Quest ''Watershed Patrol'' Taken - Player: Quest Credit for Grandmatron Tekla'),
(39323, 0, 1, 0, 19, 0, 100, 0, 25188, 0, 0, 0, 0, 85, 73751, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Quest ''Watershed Patrol'' Taken - Player: Quest Credit for Raggaran'),
(39323, 0, 2, 0, 19, 0, 100, 0, 25188, 0, 0, 0, 0, 85, 73752, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Quest ''Watershed Patrol'' Taken - Player: Quest Credit for Misha Tor''kren'),
(39323, 0, 3, 0, 19, 0, 100, 0, 25188, 0, 0, 0, 0, 85, 73753, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Quest ''Watershed Patrol'' Taken - Player: Quest Credit for Zen''Taji'),
(39323, 0, 4, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 73750, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Gossip Hello - Player: Quest Credit for Grandmatron Tekla'),
(39323, 0, 5, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 73751, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Gossip Hello - Player: Quest Credit for Raggaran'),
(39323, 0, 6, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 73752, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Gossip Hello - Player: Quest Credit for Misha Tor''kren'),
(39323, 0, 7, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 73753, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Thonk - On Gossip Hello - Player: Quest Credit for Zen''Taji');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=7 AND `SourceEntry`=39323 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=8 AND `SourceEntry`=39323 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 39323, 0, 0, 8, 0, 25189, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25189 is rewarded'),
(22, 2, 39323, 0, 0, 8, 0, 25192, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25192 is rewarded'),
(22, 3, 39323, 0, 0, 8, 0, 25193, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25193 is rewarded'),
(22, 4, 39323, 0, 0, 8, 0, 25195, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25195 is rewarded'),
(22, 5, 39323, 0, 0, 8, 0, 25189, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25189 is rewarded'),
(22, 5, 39323, 0, 0, 9, 0, 25188, 0, 0, 0, 0, 0, '', 'Thonk - credit only while quest 25188 is taken'),
(22, 6, 39323, 0, 0, 8, 0, 25192, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25192 is rewarded'),
(22, 6, 39323, 0, 0, 9, 0, 25188, 0, 0, 0, 0, 0, '', 'Thonk - credit only while quest 25188 is taken'),
(22, 7, 39323, 0, 0, 8, 0, 25193, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25193 is rewarded'),
(22, 7, 39323, 0, 0, 9, 0, 25188, 0, 0, 0, 0, 0, '', 'Thonk - credit only while quest 25188 is taken'),
(22, 8, 39323, 0, 0, 8, 0, 25195, 0, 0, 0, 0, 0, '', 'Thonk - credit only when quest 25195 is rewarded'),
(22, 8, 39323, 0, 0, 9, 0, 25188, 0, 0, 0, 0, 0, '', 'Thonk - credit only while quest 25188 is taken');

-- 25189 Spirits Be Praised
-- The escort of Grandmatron Tekla was missing. She walks through the watershed, lets the player walk on water, hurts her ankle and flies the rest of the way to Raggaran.
-- Her second spawn (guid 310152) stood in the middle of the way of the escort: she would have been there twice.
-- She stays active on the way, so that she goes back to her hut when the player is suddenly far away (death, hearthstone, logout), and does not stand there until somebody passes by.
-- ESTIMATE: points of the way between the two known places of Tekla and Raggaran, height of the flight
DELETE FROM `creature` WHERE `guid`=310152 AND `id`=39325;
DELETE FROM `creature_addon` WHERE `guid`=310152;
UPDATE `creature` SET `spawntimesecs`=60 WHERE `guid`=309907 AND `id`=39325;
DELETE FROM `creature_text` WHERE `CreatureID`=39325;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39325, 0, 0, 'Let us be off then.  Take me to my grandson Raggaran.', 12, 0, 100, 0, 0, 0, 39456, 0, 'Grandmatron Tekla - quest 25189 taken'),
(39325, 1, 0, 'I''m tired of wading in water.  Let''s make this a little bit easier on ourselves, shall we?  Spirit of water, come to our aid!', 12, 0, 100, 0, 0, 0, 39452, 0, 'Grandmatron Tekla - at the water'),
(39325, 2, 0, 'There, isn''t that much better?', 12, 0, 100, 0, 0, 0, 39453, 0, 'Grandmatron Tekla - after Water Walking'),
(39325, 3, 0, 'No!  M-my ankle!  I''m not sure I can make it... after we''ve come so far...', 12, 0, 100, 0, 0, 0, 39457, 0, 'Grandmatron Tekla - after the water'),
(39325, 4, 0, 'Spirits of air!  Come to my aid!', 14, 0, 100, 0, 0, 0, 39458, 0, 'Grandmatron Tekla - before Air Spirit''s Boon'),
(39325, 5, 0, 'We can continue now, I think.  Let us press on.', 12, 0, 100, 0, 0, 0, 39459, 0, 'Grandmatron Tekla - in the air'),
(39325, 6, 0, 'Raggaran, I''m safe.', 12, 0, 100, 0, 0, 0, 39454, 0, 'Grandmatron Tekla - arrival');
DELETE FROM `creature_text` WHERE `CreatureID`=39326;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39326, 0, 0, 'Grandmatron... you''re alive!', 12, 0, 100, 0, 0, 0, 39455, 0, 'Raggaran - arrival of Grandmatron Tekla');
DELETE FROM `waypoints` WHERE `entry`=236300;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(236300, 1, 543.1, -4100.6, 15.3, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 2, 505.3, -4095.7, 20.4, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 3, 448.7, -4088.3, 19.3, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 4, 392.4, -4081.5, 20.5, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 5, 337.8, -4102.9, 22.9, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 6, 312.0, -4113.4, 20.6, NULL, 0, 7500, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 7, 247.6, -4139.5, 18.8, NULL, 0, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 8, 211.5, -4154.2, 22.7, NULL, 0, 13500, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 9, 190.0, -4163.0, 34.0, NULL, 7, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 10, 130.0, -4187.0, 42.0, NULL, 7, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 11, 80.0, -4207.5, 44.0, NULL, 7, 0, 0, 'Grandmatron Tekla - Spirits Be Praised'),
(236300, 12, 56.0, -4217.6, 35.6, NULL, 7, 0, 0, 'Grandmatron Tekla - Spirits Be Praised');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39325);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39325 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39325, 0, 0, 0, 19, 0, 100, 0, 25189, 0, 0, 0, 0, 80, 3932500, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Quest ''Spirits Be Praised'' Taken - Run Script'),
(39325, 0, 1, 0, 40, 0, 100, 0, 6, 236300, 0, 0, 0, 80, 3932501, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Waypoint 6 Reached - Run Script'),
(39325, 0, 2, 0, 40, 0, 100, 0, 8, 236300, 0, 0, 0, 80, 3932502, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Waypoint 8 Reached - Run Script'),
(39325, 0, 3, 0, 58, 0, 100, 0, 0, 236300, 0, 0, 0, 80, 3932503, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Path Ended - Run Script'),
(39325, 0, 4, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 48, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Respawn - Set Active Off');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3932500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3932500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Remove Quest Giver Flag'),
(3932500, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Set Active On'),
(3932500, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Store the player'),
(3932500, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 0'),
(3932500, 9, 4, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 53, 0, 236300, 0, 25189, 0, 1, 7, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Start Escort');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3932501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3932501, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 1'),
(3932501, 9, 1, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 11, 73887, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Cast ''Water Walking'''),
(3932501, 9, 2, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 2');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3932502 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3932502, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 3'),
(3932502, 9, 1, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Yell Line 4'),
(3932502, 9, 2, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 11, 73889, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Cast ''Air Spirit''s Boon'''),
(3932502, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Disable Gravity'),
(3932502, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Can Fly'),
(3932502, 9, 5, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 5');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3932503 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3932503, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 73889, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Remove ''Air Spirit''s Boon'''),
(3932503, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Enable Gravity'),
(3932503, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Cannot Fly'),
(3932503, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Say Line 6'),
(3932503, 9, 4, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 39326, 30, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Raggaran: Say Line 0'),
(3932503, 9, 5, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 41, 0, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Grandmatron Tekla - On Script - Despawn');

-- 25194 Unbidden Visitors
-- A Wayward Plainstrider that is beaten down to half of its health gives the credit and flees over the river. It cannot be killed before, players with strong weapons hit too hard.
DELETE FROM `smart_scripts` WHERE `entryorguid`=39337 AND `source_type`=0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39337, 0, 2, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Respawn - Set Invincibility Hp 1'),
(39337, 0, 3, 0, 2, 0, 100, 1, 0, 50, 0, 0, 0, 80, 3933700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - Between 0-50% Health - Run Script (No Repeat)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3933700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3933700, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 39336, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Quest Credit ''Unbidden Visitors'''),
(3933700, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Set Reactstate Passive'),
(3933700, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Disable Evade'),
(3933700, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Set Faction 35'),
(3933700, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Stop Combat'),
(3933700, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73757, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Cast ''Water Walk'''),
(3933700, 9, 6, 0, 0, 0, 100, 0, 200, 200, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Set Run On'),
(3933700, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 110, 8, 0, 'Wayward Plainstrider - On Script - Run to the other bank'),
(3933700, 9, 8, 0, 0, 0, 100, 0, 11000, 11000, 0, 0, 0, 41, 0, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wayward Plainstrider - On Script - Despawn');

-- ################ Echo Isles ################
-- 24626 Young and Vicious
-- Swiftclaw (37989) is hidden by the invisibility aura 49414. Nobody could see him: the detection aura 49416 was missing for the quest.
DELETE FROM `spell_area` WHERE `spell`=49416 AND `area`=4863 AND `quest_start`=24626;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 4863, 24626, 0, 0, 0, 2, 3, 8, 0);
-- The lasso gives the first credit and the player rides his own Swiftclaw (38002) to the raptor pens, where the second credit comes.
-- SIMPLIFICATION: the raptor is steered freely with the vehicle of the Bloodtalon Thrasher, he does not run on by himself
UPDATE `creature_template` SET `AIName`='SmartAI', `VehicleId`=664 WHERE `entry`=38002;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37989);
DELETE FROM `creature_text` WHERE `CreatureID`=38002;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38002, 0, 0, 'Swiftclaw isn''t stopping!  Steer him back to the raptor pens near Darkspear Hold.', 42, 0, 100, 0, 0, 0, 37757, 0, 'Swiftclaw - caught with the lasso');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37989 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37989, 0, 0, 1, 8, 0, 100, 0, 70927, 0, 3000, 3000, 0, 11, 70943, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Spellhit ''Raptor Rope'' - Quest Credit ''Young and Vicious'''),
(37989, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 70898, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Spellhit ''Raptor Rope'' - Player: Cast ''Summon Named Raptor'''),
(37989, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 500, 20, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Spellhit ''Raptor Rope'' - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=37989 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 37989, 0, 0, 9, 0, 24626, 0, 0, 0, 0, 0, '', 'Swiftclaw - can be caught only while quest 24626 is taken');
DELETE FROM `smart_scripts` WHERE `entryorguid`=38002 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38002, 0, 0, 1, 54, 0, 100, 512, 0, 0, 0, 0, 0, 134, 46598, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Just Summoned - Player: Cast ''Ride Vehicle'''),
(38002, 0, 1, 2, 61, 0, 100, 512, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Just Summoned - Remove Npc Flags'),
(38002, 0, 2, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Just Summoned - Whisper Line 0'),
(38002, 0, 3, 0, 75, 0, 100, 513, 309230, 0, 25, 1000, 0, 80, 3800200, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - At the Raptor Pens - Run Script (No Repeat)'),
(38002, 0, 4, 0, 28, 0, 100, 512, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Passenger Removed - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3800200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3800200, 9, 0, 0, 0, 0, 100, 512, 0, 0, 0, 0, 0, 11, 70941, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Script - Cast ''Raptor Submit Credit'''),
(3800200, 9, 1, 0, 0, 0, 100, 512, 1500, 1500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Swiftclaw - On Script - Despawn');

-- ################ Mulgore ################
-- 14491 The Restless Earth
-- The Drums of the Soothed Earth (spell 69453) calm an Agitated Earth Spirit or make it attack, then the drums can be tried again.
-- ESTIMATE: the drums work two times out of three
DELETE FROM `creature_text` WHERE `CreatureID`=36845;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(36845, 0, 0, 'The spirit is displeased and attacks!', 41, 0, 100, 0, 0, 0, 36715, 0, 'Agitated Earth Spirit - the drums failed');
DELETE FROM `smart_scripts` WHERE `entryorguid`=36845 AND `source_type`=0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36845, 0, 1, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Respawn - Set Event Phase 1'),
(36845, 0, 2, 0, 8, 1, 100, 0, 69453, 0, 0, 0, 0, 87, 3684500, 3684500, 3684501, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Spellhit ''Soothe Earth Spirit'' - Run Random Script (Phase 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3684500 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3684500, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Set Event Phase 2'),
(3684500, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 36872, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Quest Credit ''The Restless Earth'''),
(3684500, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Set Reactstate Passive'),
(3684500, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Set Faction 35'),
(3684500, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Stop Combat'),
(3684500, 9, 5, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 5, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Play Emote ''Bow'''),
(3684500, 9, 6, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3684501 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3684501, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Boss Emote Line 0'),
(3684501, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Agitated Earth Spirit - On Script - Start Attacking');

-- 24861 Last Rites, First Rites
-- The offering (item 50465, spell 71898) needs the spell focus object of Greatmother Hawkwind, which was missing. It stands at the credit marker of the quest.
DELETE FROM `gameobject` WHERE `guid`=472201;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(472201, 202139, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2904.75, -254.35, 59.82, 0, 0, 0, 0, 1, 60, 255, 1, '', 0);
-- The prayer of Chief Hawkwind asked for the text groups 0 to 3, his four lines are the groups 1 to 4
UPDATE `smart_scripts` SET `action_param1`=`id`+1 WHERE `entryorguid`=298100 AND `source_type`=9 AND `id` IN (0, 1, 2, 3) AND `action_type`=1;

-- ################ Deathknell ################
-- 24960 The Wakening
-- Nothing called Lilian Voss, Marshal Redpath and Valdred Moray: the old list 230700 of Caretaker Caice that does it was never started. Now the player calls them when he takes the quest.
-- Everybody has his own three. A person is only called when the player does not have him already, so that giving the quest up and taking it again does not double them.
-- Whoever still has the quest but none of the three, for example after a restart, gets them by talking to Caice.
DELETE FROM `smart_scripts` WHERE `entryorguid`=2307 AND `source_type`=0 AND `id` IN (1, 2, 3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2307, 0, 1, 0, 19, 0, 100, 0, 24960, 0, 0, 0, 0, 85, 91876, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Quest ''The Wakening'' Taken - Player: Cast ''Summon Valdred Moray'''),
(2307, 0, 2, 0, 19, 0, 100, 0, 24960, 0, 0, 0, 0, 85, 91874, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Quest ''The Wakening'' Taken - Player: Cast ''Summon Lilian Voss'''),
(2307, 0, 3, 0, 19, 0, 100, 0, 24960, 0, 0, 0, 0, 85, 91873, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Quest ''The Wakening'' Taken - Player: Cast ''Summon Marshal Redpath'''),
(2307, 0, 4, 5, 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 91876, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Gossip Hello - Player: Cast ''Summon Valdred Moray'''),
(2307, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 91874, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Gossip Hello - Player: Cast ''Summon Lilian Voss'''),
(2307, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 91873, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Caretaker Caice - On Gossip Hello - Player: Cast ''Summon Marshal Redpath''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=2307 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=2307 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=2307 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=2307 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 2307, 0, 0, 29, 0, 49231, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon Valdred Moray only when the player does not have this person'),
(22, 3, 2307, 0, 0, 29, 0, 38895, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon Lilian Voss only when the player does not have this person'),
(22, 4, 2307, 0, 0, 29, 0, 49230, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon Marshal Redpath only when the player does not have this person'),
(22, 5, 2307, 0, 0, 9, 0, 24960, 0, 0, 0, 0, 0, '', 'Caretaker Caice - summon the three again only while quest 24960 is taken'),
(22, 5, 2307, 0, 0, 29, 0, 49231, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon the three again only when the player has no Valdred Moray'),
(22, 5, 2307, 0, 0, 29, 0, 38895, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon the three again only when the player has no Lilian Voss'),
(22, 5, 2307, 0, 0, 29, 0, 49230, 100, 0, 1, 0, 0, '', 'Caretaker Caice - summon the three again only when the player has no Marshal Redpath');

-- ################ Orgrimmar ################
-- 28805 The Eye of the Storm
-- The Waters of Farseeing (207414) only darkened the screen. Now the player is taken to the Maelstrom, sees the flight over it (cinematic 173), gets the credit and comes back to Farseer Krogar.
-- The black screen (94687) is only for people with this quest or its Alliance counterpart 28826
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=94687 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 94687, 0, 0, 9, 1, 28805, 0, 0, 0, 0, 0, '', 'Waters of Farseeing - only while quest 28805 is taken'),
(17, 0, 94687, 0, 1, 47, 1, 28826, 10, 0, 0, 0, 0, '', 'Waters of Farseeing - only while quest 28826 is taken');
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=207414;
DELETE FROM `smart_scripts` WHERE `entryorguid`=207414 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(207414, 1, 0, 0, 64, 0, 100, 0, 1, 0, 0, 0, 0, 85, 94688, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing - On Gossip Hello - Player: Cast ''Timer Aura''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=207414 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 207414, 1, 0, 9, 0, 28805, 0, 0, 0, 0, 0, '', 'Waters of Farseeing - only while quest 28805 is taken');
-- When the timer aura (2 seconds) ends, the client spell 94689 teleports the player to the place at the Maelstrom
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=-94688 AND `spell_effect`=94689;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(-94688, 94689, 0, 'Waters of Farseeing - Teleport Player to the Maelstrom');
-- One marker at that place waits for the players and calls a helper for each of them, so that several players do not disturb each other.
-- The hidden client aura 97711 (one minute) keeps a player from starting the scene twice
DELETE FROM `creature` WHERE `guid`=473000;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(473000, 50054, 730, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 532.6, 843.9, 36.24, 3.6, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI', `flags_extra`=`flags_extra`|128 WHERE `entry`=50054;
DELETE FROM `smart_scripts` WHERE `entryorguid`=-473000 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-473000, 0, 0, 1, 10, 0, 100, 0, 1, 15, 0, 0, 1, 75, 97711, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - Out of Combat LoS - Player: Remember that the scene runs'),
(-473000, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - Out of Combat LoS - Store the player'),
(-473000, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 50054, 3, 60000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - Out of Combat LoS - Summon the helper'),
(-473000, 0, 3, 0, 17, 0, 100, 0, 50054, 0, 0, 0, 0, 100, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Summoned Unit - Send the player to the helper');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=-473000 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, -473000, 0, 0, 47, 0, 28805, 10, 0, 0, 0, 0, '', 'Waters of Farseeing - only for players who have quest 28805'),
(22, 1, -473000, 0, 0, 1, 0, 97711, 0, 0, 1, 0, 0, '', 'Waters of Farseeing - not again while the scene runs');
DELETE FROM `smart_scripts` WHERE `entryorguid`=50054 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(50054, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 5005400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5005400 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5005400, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 28, 94687, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Script - Player: Remove ''Waters of Farseeing'''),
(5005400, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 135, 173, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Script - Player: Play Cinematic 173'),
(5005400, 9, 2, 0, 0, 0, 100, 0, 35000, 35000, 0, 0, 0, 11, 93107, 2, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Script - Cast ''Kill Credit'''),
(5005400, 9, 3, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 28, 97711, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Script - Player: The scene is over'),
(5005400, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 62, 1, 0, 0, 0, 0, 0, 12, 1, 0, 0, 2044.6, -4387.6, 99.2, 5.5, 'Waters of Farseeing Kill Credit - On Script - Teleport the player back to Orgrimmar'),
(5005400, 9, 5, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing Kill Credit - On Script - Despawn');

-- ################ Southern Barrens ################
-- 24573 Honoring the Dead
-- The Funerary Totem (item 49880, spell 70476) looks for the nearest of the four dead, without conditions it found nobody. The four stood there alive and as trainers, although they died in the attack.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=70476 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70476, 0, 0, 31, 0, 3, 3703, 0, 0, 0, 0, '', 'Funeral Rites - target Krulmoo Fullmoon'),
(13, 1, 70476, 0, 1, 31, 0, 3, 6387, 0, 0, 0, 0, '', 'Funeral Rites - target Dranh'),
(13, 1, 70476, 0, 2, 31, 0, 3, 5944, 0, 0, 0, 0, '', 'Funeral Rites - target Yonada'),
(13, 1, 70476, 0, 3, 31, 0, 3, 10378, 0, 0, 0, 0, '', 'Funeral Rites - target Omusa Thunderhorn');
DELETE FROM `creature_addon` WHERE `guid` IN (299174, 299219, 299171, 299189);
INSERT INTO `creature_addon` (`guid`, `auras`) VALUES
(299174, '29266'),
(299219, '29266'),
(299171, '29266'),
(299189, '29266');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (3703, 6387, 5944, 10378);
DELETE FROM `smart_scripts` WHERE `entryorguid`=3703 AND `source_type`=0 AND `id` IN (10, 11, 12, 13, 14);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3703, 0, 10, 11, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo Fullmoon - On Respawn - Remove Npc Flags'),
(3703, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo Fullmoon - On Respawn - Set Flags Immune To Players & Immune To NPC''s'),
(3703, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo Fullmoon - On Respawn - Set Reactstate Passive'),
(3703, 0, 13, 0, 8, 0, 100, 0, 70476, 0, 0, 0, 0, 33, 37747, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo Fullmoon - On Spellhit ''Funeral Rites'' - Quest Credit ''Honoring the Dead'''),
(3703, 0, 14, 0, 8, 0, 100, 0, 70476, 0, 20000, 20000, 0, 11, 70479, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo Fullmoon - On Spellhit ''Funeral Rites'' - Cast ''Release Spirit''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=6387 AND `source_type`=0 AND `id` IN (10, 11, 12, 13, 14);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6387, 0, 10, 11, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh - On Respawn - Remove Npc Flags'),
(6387, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh - On Respawn - Set Flags Immune To Players & Immune To NPC''s'),
(6387, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh - On Respawn - Set Reactstate Passive'),
(6387, 0, 13, 0, 8, 0, 100, 0, 70476, 0, 0, 0, 0, 33, 37756, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dranh - On Spellhit ''Funeral Rites'' - Quest Credit ''Honoring the Dead'''),
(6387, 0, 14, 0, 8, 0, 100, 0, 70476, 0, 20000, 20000, 0, 11, 70480, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh - On Spellhit ''Funeral Rites'' - Cast ''Release Spirit''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=5944 AND `source_type`=0 AND `id` IN (10, 11, 12, 13, 14);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5944, 0, 10, 11, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada - On Respawn - Remove Npc Flags'),
(5944, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada - On Respawn - Set Flags Immune To Players & Immune To NPC''s'),
(5944, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada - On Respawn - Set Reactstate Passive'),
(5944, 0, 13, 0, 8, 0, 100, 0, 70476, 0, 0, 0, 0, 33, 37758, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Yonada - On Spellhit ''Funeral Rites'' - Quest Credit ''Honoring the Dead'''),
(5944, 0, 14, 0, 8, 0, 100, 0, 70476, 0, 20000, 20000, 0, 11, 70481, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada - On Spellhit ''Funeral Rites'' - Cast ''Release Spirit''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=10378 AND `source_type`=0 AND `id` IN (10, 11, 12, 13, 14);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10378, 0, 10, 11, 11, 0, 100, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa Thunderhorn - On Respawn - Remove Npc Flags'),
(10378, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa Thunderhorn - On Respawn - Set Flags Immune To Players & Immune To NPC''s'),
(10378, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa Thunderhorn - On Respawn - Set Reactstate Passive'),
(10378, 0, 13, 0, 8, 0, 100, 0, 70476, 0, 0, 0, 0, 33, 37759, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Omusa Thunderhorn - On Spellhit ''Funeral Rites'' - Quest Credit ''Honoring the Dead'''),
(10378, 0, 14, 0, 8, 0, 100, 0, 70476, 0, 20000, 20000, 0, 11, 70482, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa Thunderhorn - On Spellhit ''Funeral Rites'' - Cast ''Release Spirit''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37747, 37756, 37758, 37759);
UPDATE `creature_template_addon` SET `auras`='22650' WHERE `entry` IN (37747, 37756, 37758, 37759);
DELETE FROM `creature_text` WHERE `CreatureID`=37747;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37747, 0, 0, 'I ran to wake up the others when the attack hit. Were they able to escape? I tried to fight off the soldiers with a skinning knife...', 12, 0, 100, 0, 0, 0, 37319, 0, 'Krulmoo''s Spirit');
DELETE FROM `creature_text` WHERE `CreatureID`=37756;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37756, 0, 0, 'I can feel the embrace now of all living things, the Earthmother''s eternal peace. Thank you.', 12, 0, 100, 0, 0, 0, 37322, 0, 'Dranh''s Spirit');
DELETE FROM `creature_text` WHERE `CreatureID`=37758;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37758, 0, 0, 'Alliance - they''ve surrounded the camp! What are they doing here? Why are they attacking Taurajo? Get the children - run! RUN!', 12, 0, 100, 0, 0, 0, 37323, 0, 'Yonada''s Spirit');
DELETE FROM `creature_text` WHERE `CreatureID`=37759;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37759, 0, 0, 'No, stay with the others. Escort them north, away from the fighting. I will stay here with the wyverns and cover your escape. Go!', 12, 0, 100, 0, 0, 0, 37324, 0, 'Omusa''s Spirit'),
(37759, 1, 0, '...wait, it is over? I''ve been run through ... Ah. Of course. I understand now. I am expected elsewhere.', 12, 0, 100, 0, 0, 0, 37325, 0, 'Omusa''s Spirit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37747 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37747, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3774700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo''s Spirit - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3774700 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3774700, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo''s Spirit - On Script - Say Line 0'),
(3774700, 9, 1, 0, 0, 0, 100, 0, 12000, 12000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Krulmoo''s Spirit - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37756 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37756, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3775600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh''s Spirit - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3775600 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3775600, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh''s Spirit - On Script - Say Line 0'),
(3775600, 9, 1, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 5, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh''s Spirit - On Script - Play Emote ''Bow'''),
(3775600, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dranh''s Spirit - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37758 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37758, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3775800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada''s Spirit - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3775800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3775800, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 17, 431, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada''s Spirit - On Script - Set Emote State ''Cower'''),
(3775800, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada''s Spirit - On Script - Say Line 0'),
(3775800, 9, 2, 0, 0, 0, 100, 0, 12000, 12000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Yonada''s Spirit - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=37759 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37759, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3775900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Just Summoned - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=3775900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3775900, 9, 0, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Say Line 0'),
(3775900, 9, 1, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Say Line 1'),
(3775900, 9, 2, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 43, 0, 17699, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Mount a wyvern'),
(3775900, 9, 3, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Disable Gravity'),
(3775900, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 119, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Can Fly'),
(3775900, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 1, 0, 100, 0, 1, 0, 0, 0, 30, 45, 45, 0, 'Omusa''s Spirit - On Script - Fly away'),
(3775900, 9, 6, 0, 0, 0, 100, 0, 6500, 6500, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Omusa''s Spirit - On Script - Despawn');
