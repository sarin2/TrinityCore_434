-- Quest objectives of Tanaris (achievement 4935) and Desolace (achievement 4930) that nobody could finish
-- Creature guids 472100-472114, gameobject guids 471760-471773. The repairs were played in a simulator without forcing the credit; quest items from corpses could not be looted there, and nothing was seen in a real client yet

-- ################ Desolace, achievement 4930 ################
-- The ritual spells of these quests need a spell focus object near the place. The objects exist as templates (server only, never sent to a client) but were not spawned, so every ritual was refused.
-- 14193 and 14360 (melons at the Cup of Elune, spell 67402): focus 195441. 14213, 14358, 14217, 14359 (flesh at the brazier, spell 67733): focus 195501. 14219 and 14357 (sabers at the Handmaiden, spell 67785): focus 195520.
-- 14227 and 14364 (skulls for Nazargen, spell 67829): focus 195534. 6134 (Ghost Magnet, spell 19588): focus 177748. Positions: the target bunnies 35381, 35581, 35620, the summon point of event 22225 and the middle of the quest area of 6134. The core wants the player within 5 yards of the object, so the one of the Handmaiden stands at the foot of the statue (top 102.8, ground 94.9)
DELETE FROM `gameobject` WHERE `guid` IN (471760, 471761, 471762, 471763, 471764);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471760, 195441, 1, 0, 0, 1, 0, 1, 169, 0, -1, -90.03, 771.56, 134.8, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471761, 195501, 1, 0, 0, 1, 0, 1, 169, 0, -1, -242.208, 693.026, 104.51, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471762, 195520, 1, 0, 0, 1, 0, 1, 169, 0, -1, -345.641, 821.896, 94.93, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471763, 195534, 1, 0, 0, 1, 0, 1, 169, 0, -1, -347, 1763, 138.37, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471764, 177748, 1, 0, 0, 1, 0, 1, 169, 0, -1, -2282, 1351, 63.59, 0, 0, 0, 0, 1, 120, 255, 1, '', 0);

-- 14219 and 14357: the second spell of the ritual looks for the Handmaiden bunny and had no target
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=67786 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 67786, 0, 0, 31, 0, 3, 35620, 0, 0, 0, 0, '', 'Spell 67786 - target Elune''s Handmaiden Bunny');
-- The bunny is on the head of the statue, and the statue itself hid it from everybody who stands on the ground: no line of sight is asked for
DELETE FROM `disables` WHERE `sourceType`=0 AND `entry`=67786;
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(0, 67786, 64, '', '', 'Offer Satyr Sabers - ignore LOS (the target is on top of the statue)');

-- 14227 and 14364: Nazargen was summoned 16 yards under the floor of the ritual place
DELETE FROM `event_scripts` WHERE `id`=22225;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(22225, 1, 10, 35647, 300000, 0, -347, 1763, 138.46, 0);

-- 14195 (find the Palace of Elune): the credit bunny in the palace had no script
-- ESTIMATE: range 25 yards (the whole hall), without line of sight because of the pillars
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35382, 35384, 35386);
DELETE FROM `smart_scripts` WHERE `entryorguid`=35382 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35382, 0, 0, 0, 1, 0, 100, 0, 2000, 2000, 2000, 2000, 0, 33, 35382, 0, 0, 0, 0, 0, 18, 25, 0, 0, 0, 0, 0, 0, 'Elune Palace Bunny - Every 2 s - quest credit 35382 for players within 25 yd');

-- 14196 (Firestarter): the Disciples of Elune were not spawned and the vortex of the Vortex Gem did not grow. Quest text: 7 disciples have to die in the presence of the firestorm, the last one makes it a Seething Vortex (credit 35392)
-- The disciples are ghosts (invisibility 67406); who has finished 14195 sees them in Sargeron through the detection aura 67404 ("the newly revealed ghosts of Elune's disciples")
-- ESTIMATE: the 12 places (floor of the ruin inside the quest area), respawn 2 minutes, reach of the vortex 40 yards
DELETE FROM `creature` WHERE `guid` IN (472103, 472104, 472105, 472106, 472107, 472108, 472109, 472110, 472111, 472112, 472113, 472114);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472103, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -28, 686, 91.37, 1.2, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472104, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -20, 700, 91.37, 1.6, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472105, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -20, 720, 91.37, 4.7, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472106, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -20, 740, 91.48, 1.6, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472107, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 700, 92.8, 3.1, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472108, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 740, 92.11, 4.7, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472109, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 760, 91.98, 1.6, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472110, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 780, 91.37, 4.7, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472111, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 800, 91.37, 1.6, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472112, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 0, 820, 91.67, 3.1, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472113, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -20, 840, 91.7, 4.7, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0),
(472114, 35384, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -20, 860, 92.15, 1.6, 120, 4, 0, 1, 0, 1, NULL, NULL, NULL, '', 0);
UPDATE `creature_template_addon` SET `auras`='67406' WHERE `entry`=35384;
DELETE FROM `spell_area` WHERE `spell`=67404 AND `area`=603;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(67404, 603, 14195, 0, 0, 0, 2, 3, 64, 11);
-- A ghost that a player cannot see must not attack that player: the disciples only defend themselves and attack enemies who have the detection aura
DELETE FROM `smart_scripts` WHERE `entryorguid`=35384 AND `source_type`=0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=35386 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35384, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 35386, 40, 0, 0, 0, 0, 0, 'Disciple of Elune - On death - the spirit feeds the nearest vortex'),
(35384, 0, 1, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Disciple of Elune - On reset - defensive'),
(35384, 0, 2, 0, 10, 0, 100, 0, 0, 10, 1000, 1000, 1, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Disciple of Elune - Enemy player who sees the ghosts within 10 yards - attack'),
(35386, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67409, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - Just summoned - Wispy Vortex aura'),
(35386, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - Just summoned - follow the summoner'),
(35386, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - Just summoned - passive'),
(35386, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - Just summoned - cannot be attacked'),
(35386, 0, 4, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - Disciple died - count'),
(35386, 0, 5, 0, 77, 0, 100, 0, 1, 1, 0, 0, 0, 11, 67412, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 1 disciples dead - the vortex grows'),
(35386, 0, 6, 0, 77, 0, 100, 0, 1, 2, 0, 0, 0, 11, 67421, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 2 disciples dead - the vortex grows'),
(35386, 0, 7, 0, 77, 0, 100, 0, 1, 3, 0, 0, 0, 11, 67422, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 3 disciples dead - the vortex grows'),
(35386, 0, 8, 0, 77, 0, 100, 0, 1, 4, 0, 0, 0, 11, 67423, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 4 disciples dead - the vortex grows'),
(35386, 0, 9, 0, 77, 0, 100, 0, 1, 5, 0, 0, 0, 11, 67425, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 5 disciples dead - the vortex grows'),
(35386, 0, 10, 11, 77, 0, 100, 0, 1, 7, 0, 0, 0, 33, 35392, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 7 disciples dead - quest credit Seething Vortex'),
(35386, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 36, 35392, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 7 disciples dead - becomes a Seething Vortex'),
(35386, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 10000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wispy Vortex - 7 disciples dead - despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=35384 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 35384, 0, 0, 1, 0, 67404, 0, 0, 0, 0, 0, '', 'Disciple of Elune - attacks only players who see the ghosts');

-- ################ Tanaris, achievement 4935 ################
-- Megs Dreadshredder and Kelsey Steelspark were missing at Lost Rigger Cove, Kelsey also at the camp near Land's End Beach: 8 quests of the Horde (24927, 24928, 24947, 24949, 24950, 25103, 25534, 25541) and 15 of the Alliance (25052-25054, 25060-25063, 25065, 25121, 25166, 26886, 26887, 26889, 28881, 25420) had no giver or no ender
-- Places from the quest map points of 24947, 25121 and 25061, floor heights checked. Like the same persons in Gadgetzan (38534, 38535) nobody can attack them
DELETE FROM `creature` WHERE `guid` IN (472100, 472101, 472102);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(472100, 38703, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -7958, -5242, 1.45, 2.2, 300, 0, 0, 1, 0, 0, NULL, 768, NULL, '', 0),
(472101, 38704, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -7945, -5270, 0.77, 1.6, 300, 0, 0, 1, 0, 0, NULL, 768, NULL, '', 0),
(472102, 39059, 1, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -9758, -3672, 10.86, 0.9, 300, 0, 0, 1, 0, 0, NULL, 768, NULL, '', 0);
-- 24928, 25534, 25541 (Horde) and 25053, 26886, 26887 (Alliance): three separate tasks before Captain Dreadbeard. The positive exclusive group let a player take only one of them and offered two of them before the loot quest they talk about
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-24928 WHERE `ID` IN (24928, 25534, 25541);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-25053 WHERE `ID` IN (25053, 26886, 26887);
UPDATE `quest_template_addon` SET `PrevQuestID`=24949 WHERE `ID` IN (25534, 25541);
UPDATE `quest_template_addon` SET `PrevQuestID`=25054 WHERE `ID` IN (26886, 26887);

-- 24928 and 25053 (To The Ground!): the flaming rum (item 51547, spell 72520) looks for one of the three building bunnies, which were not named as targets and gave no credit
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38660, 38662, 38665);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38660 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38662 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38665 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38660, 0, 0, 0, 8, 0, 100, 0, 72520, 0, 0, 0, 0, 33, 38660, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Rigger Building 01 Bunny - On spell 72520 - quest credit'),
(38662, 0, 0, 0, 8, 0, 100, 0, 72520, 0, 0, 0, 0, 33, 38662, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Rigger Building 02 Bunny - On spell 72520 - quest credit'),
(38665, 0, 0, 0, 8, 0, 100, 0, 72520, 0, 0, 0, 0, 33, 38665, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Rigger Building 03 Bunny - On spell 72520 - quest credit');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=2 AND `SourceEntry`=72520 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 72520, 0, 0, 31, 0, 3, 38660, 0, 0, 0, 0, '', 'Spell 72520 - target Lost Rigger Building 01 Bunny'),
(13, 2, 72520, 0, 1, 31, 0, 3, 38662, 0, 0, 0, 0, '', 'Spell 72520 - target Lost Rigger Building 02 Bunny'),
(13, 2, 72520, 0, 2, 31, 0, 3, 38665, 0, 0, 0, 0, '', 'Spell 72520 - target Lost Rigger Building 03 Bunny');

-- 24910 and 25050 (Rocket Rescue): the survivors in Steamwheedle Port gave no credit. STAND-IN: the balloon flight (vehicle 40505) needs a weapon seat without control, which this core does not give an action bar. The player reaches the survivors on foot and hands over the life rocket by a click; the blockaders are killed by hand
UPDATE `creature_template` SET `AIName`='SmartAI', `npcflag`=16777216 WHERE `entry`=38571;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=38571;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(38571, 72337, 1, 0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38571 AND `source_type`=0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38571, 0, 0, 1, 73, 0, 100, 0, 0, 0, 0, 0, 0, 33, 38576, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Survivor - On click - quest credit 38576'),
(38571, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Survivor - On click - no second click'),
(38571, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 3000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Steamwheedle Survivor - On click - flies home');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=38571 AND `SourceEntry`=72337 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 38571, 72337, 0, 0, 9, 0, 24910, 0, 0, 0, 0, 0, '', 'Steamwheedle Survivor - click only with quest 24910'),
(18, 38571, 72337, 0, 1, 9, 0, 25050, 0, 0, 0, 0, 0, '', 'Steamwheedle Survivor - click only with quest 25050');

-- 24951 (A Great Idea): the bait (spell 72661, 38718) attracted no swarmer. Now the nearest Hazzali Swarmer runs to it, is tied up (spell 72678: the player summons 38739) and follows the player; at the bunny 38742 beside Zeke the credit comes
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (38718, 38739, 38706);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38718 AND `source_type`=0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5451 AND `source_type`=0 AND `id` IN (2, 3, 4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38739 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38706 AND `source_type`=0 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=3870600 AND `source_type`=9 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38718, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 5451, 40, 0, 0, 0, 0, 0, 'Silithid Bait - Just summoned - call the nearest Hazzali Swarmer'),
(38718, 0, 1, 2, 38, 0, 100, 0, 2, 2, 0, 0, 0, 11, 72678, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Silithid Bait - Swarmer has arrived - the summoner ties it up'),
(38718, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Silithid Bait - Swarmer has arrived - despawn'),
(5451, 0, 2, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Hazzali Swarmer - Smells the bait - run to it'),
(5451, 0, 3, 4, 34, 0, 100, 0, 8, 1, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 19, 38718, 10, 0, 0, 0, 0, 0, 'Hazzali Swarmer - At the bait - tell the bait'),
(5451, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hazzali Swarmer - At the bait - is captured'),
(38739, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - Just summoned - follow the player'),
(38739, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - Just summoned - passive'),
(38739, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - Just summoned - cannot be attacked'),
(38739, 0, 3, 4, 75, 0, 100, 1, 0, 38742, 12, 1000, 0, 33, 38742, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - At Bootlegger Outpost - quest credit 38742'),
(38739, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 38706, 50, 0, 0, 0, 0, 0, 'Wrangled Swarmer - At Bootlegger Outpost - Zeke talks'),
(38739, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - At Bootlegger Outpost - despawn'),
(38739, 0, 6, 0, 60, 0, 100, 1, 900000, 900000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wrangled Swarmer - Not brought home within 15 minutes - despawn'),
(38706, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 3870600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zeke Bootscuff - Swarmer brought - talk'),
(3870600, 9, 0, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zeke Bootscuff - Script - Say line 0'),
(3870600, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zeke Bootscuff - Script - Say line 1'),
(3870600, 9, 2, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 11811, 100, 0, 0, 0, 0, 0, 'Zeke Bootscuff - Script - Narain says line 0'),
(3870600, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Zeke Bootscuff - Script - Say line 2');
-- The thrown bait (72659) lands 10 yards in front, its second spell reaches exactly 10 yards: on uneven ground it was refused and no bait appeared. Now the first spell also puts it down at the feet of the player, and there is never a second one
DELETE FROM `spell_linked_spell` WHERE `spell_trigger`=72659 AND `spell_effect`=72661;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(72659, 72661, 0, 'Bootlegger Bug Bait - put down the bait');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=72661 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 72661, 0, 0, 29, 0, 38718, 20, 0, 1, 0, 0, '', 'Create Silithid Bait - only one bait at a time');
DELETE FROM `creature_text` WHERE `CreatureID`=11811 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=38706 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38706, 0, 0, 'Holy cats! It worked! Soothfancy, come look at this!', 12, 0, 100, 0, 0, 0, 0, 38620, 0, 'Zeke Bootscuff'),
(38706, 1, 0, 'What''s it thinking?', 12, 0, 100, 0, 0, 0, 0, 38621, 0, 'Zeke Bootscuff'),
(38706, 2, 0, 'It''s afraid!', 12, 0, 100, 0, 0, 0, 0, 38622, 0, 'Zeke Bootscuff'),
(11811, 0, 0, 'It''s afraid.', 12, 0, 100, 0, 0, 0, 0, 38616, 0, 'Narain Soothfancy');

-- 24953 (Just Trying to Kill Some Bugs): the option of Narain led nowhere and the detonation point in the hive (202450, the spell focus of 73211) was not spawned. Now the option summons the Mind-Controlled Swarmer (spell 72976), the player steers it into the hive and detonates it there: spell 73215 gives the credit, 73214 brings the player back to Narain
-- ESTIMATE: vehicle 654 (hidden rider, steering seat, used by nobody else); the detonation point stands in the middle of the 18 bunnies 37522 of the hive
-- the core lets the bomb go off only within 5 yards of a point (half of the radius of 10 in the template), so the middle of the hall gets nine invisible points instead of one (the ring is an estimate)
DELETE FROM `gameobject` WHERE `guid` IN (471765, 471766, 471767, 471768, 471769, 471770, 471771, 471772, 471773);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `VerifiedBuild`) VALUES
(471765, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9236, -3994.2, -38.9, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471766, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9236, -3994.2, -32, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471767, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9228.0, -3994.2, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471768, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9231.0, -3987.9, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471769, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9237.8, -3986.4, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471770, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9243.2, -3990.7, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471771, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9243.2, -3997.7, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471772, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9237.8, -4002.0, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0),
(471773, 202450, 1, 0, 0, 1, 0, 1, 169, 0, -1, -9231.0, -4000.5, -36.5, 0, 0, 0, 0, 1, 120, 255, 1, '', 0);
UPDATE `creature_template` SET `AIName`='SmartAI', `VehicleId`=654, `spell1`=73207, `spell2`=73211 WHERE `entry`=38748;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11811;
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=6646 AND `OptionID`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=11811 AND `source_type`=0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38748 AND `source_type`=0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11811, 0, 0, 1, 62, 0, 100, 0, 6646, 2, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Narain Soothfancy - On gossip option 2 - close gossip'),
(11811, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 72976, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Narain Soothfancy - On gossip option 2 - the player gets the Mind-Controlled Swarmer'),
(38748, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Mind-Controlled Swarmer - Just summoned - whisper line 0'),
(38748, 0, 1, 2, 8, 0, 100, 512, 73211, 0, 0, 0, 0, 11, 73215, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mind-Controlled Swarmer - Detonated in the hive - quest credit 38996'),
(38748, 0, 2, 3, 61, 0, 100, 512, 0, 0, 0, 0, 0, 11, 73214, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mind-Controlled Swarmer - Detonated in the hive - player back to Narain'),
(38748, 0, 3, 0, 61, 0, 100, 512, 0, 0, 0, 0, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mind-Controlled Swarmer - Detonated in the hive - despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=6646 AND `SourceEntry`=2 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 6646, 2, 0, 0, 9, 0, 24953, 0, 0, 0, 0, 0, '', 'Narain Soothfancy - option only with quest 24953');
DELETE FROM `creature_text` WHERE `CreatureID`=38748 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38748, 0, 0, 'Sniff for pheromones to find your way into the hive!', 15, 0, 100, 0, 0, 0, 0, 39178, 0, 'Mind-Controlled Swarmer');

-- 24957 (Get The Centipaarty Started): Centipaarts had no source. ESTIMATE: chance like the other quest item 8587 of the same silithids
DELETE FROM `creature_loot_template` WHERE `Entry` IN (5455, 5456, 5457, 5458, 5459, 5460) AND `Item`=52041;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `IsCurrency`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(5455, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Wasp - Centipaarts'),
(5456, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Stinger - Centipaarts'),
(5457, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Swarmer - Centipaarts'),
(5458, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Worker - Centipaarts'),
(5459, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Tunneler - Centipaarts'),
(5460, 52041, 0, 80, 1, 0, 1, 0, 1, 1, 'Centipaar Sandreaver - Centipaarts');

-- 24963 (Maul 'Em With Kindness): the morsel (spell 73068) did nothing. A Dunemaul ogre that is weakened takes it, stops fighting and leaves. The spell itself wants a target at 35% health or less
DELETE FROM `smart_scripts` WHERE `entryorguid`=5471 AND `source_type`=0 AND `id` IN (10, 11, 12, 13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5472 AND `source_type`=0 AND `id` IN (10, 11, 12, 13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5473 AND `source_type`=0 AND `id` IN (10, 11, 12, 13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5474 AND `source_type`=0 AND `id` IN (10, 11, 12, 13);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5475 AND `source_type`=0 AND `id` IN (10, 11, 12, 13);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5471, 0, 10, 11, 8, 0, 100, 1, 73068, 0, 0, 0, 0, 33, 39073, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre - Weakened and fed - quest credit 39073'),
(5471, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre - Weakened and fed - friendly'),
(5471, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre - Weakened and fed - stop the fight'),
(5471, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre - Weakened and fed - leaves'),
(5472, 0, 10, 11, 8, 0, 100, 1, 73068, 0, 0, 0, 0, 33, 39073, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Enforcer - Weakened and fed - quest credit 39073'),
(5472, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Enforcer - Weakened and fed - friendly'),
(5472, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Enforcer - Weakened and fed - stop the fight'),
(5472, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Enforcer - Weakened and fed - leaves'),
(5473, 0, 10, 11, 8, 0, 100, 1, 73068, 0, 0, 0, 0, 33, 39073, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre Mage - Weakened and fed - quest credit 39073'),
(5473, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre Mage - Weakened and fed - friendly'),
(5473, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre Mage - Weakened and fed - stop the fight'),
(5473, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Ogre Mage - Weakened and fed - leaves'),
(5474, 0, 10, 11, 8, 0, 100, 1, 73068, 0, 0, 0, 0, 33, 39073, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Brute - Weakened and fed - quest credit 39073'),
(5474, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Brute - Weakened and fed - friendly'),
(5474, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Brute - Weakened and fed - stop the fight'),
(5474, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Brute - Weakened and fed - leaves'),
(5475, 0, 10, 11, 8, 0, 100, 1, 73068, 0, 0, 0, 0, 33, 39073, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Warlock - Weakened and fed - quest credit 39073'),
(5475, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Warlock - Weakened and fed - friendly'),
(5475, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Warlock - Weakened and fed - stop the fight'),
(5475, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dunemaul Warlock - Weakened and fed - leaves');

-- 25032 (Secrets in the Oasis): the chest gave no credit. Texts 38912-38915: the troll Mazoga has set a trap, attacks and flees when she loses, then Trenton Lighthammer is to be told
-- ESTIMATE: she stands beside the chest and flees at 20% health
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (202441, 202474);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=38968;
DELETE FROM `smart_scripts` WHERE `entryorguid`=202441 AND `source_type`=1 AND `id` IN (0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=38968 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(202441, 1, 0, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 12, 38968, 4, 60000, 1, 0, 0, 8, 0, 0, 0, -7455, -2881, 6.58, 5.9, 'Jang''thraze the Protector - On use - Mazoga attacks'),
(38968, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 42, 0, 10, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - Just summoned - cannot be killed'),
(38968, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - Just summoned - Say line 0'),
(38968, 0, 2, 0, 0, 0, 100, 1, 5000, 5000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - In combat - Say line 1'),
(38968, 0, 3, 0, 2, 0, 100, 1, 0, 60, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 60% health - Say line 2'),
(38968, 0, 4, 5, 2, 0, 100, 1, 0, 20, 0, 0, 0, 33, 39159, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 20% health - quest credit 39159'),
(38968, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 20% health - Say line 3'),
(38968, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 20% health - friendly'),
(38968, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 20% health - stop the fight'),
(38968, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mazoga - At 20% health - flees');
DELETE FROM `creature_text` WHERE `CreatureID`=38968 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(38968, 0, 0, 'Joke''s on you, mon. I found Jang''thraze long ago. Had both of de halves...''til some wily one come and steal one away in de night.', 12, 0, 100, 0, 0, 0, 0, 38912, 0, 'Mazoga'),
(38968, 1, 0, 'Now dat Sang''thraze is mine again, de only thing ya be findin'' here...is ya own fresh grave.', 12, 0, 100, 0, 0, 0, 0, 38913, 0, 'Mazoga'),
(38968, 2, 0, 'Behold! Sul''thraze the Lasher be rejoined!', 12, 0, 100, 0, 0, 0, 0, 38914, 0, 'Mazoga'),
(38968, 3, 0, 'Enough''a dis...Chief Sandscalp can''t reward me if I''m dead, yah? Farewell, mon...for good.', 12, 0, 100, 0, 0, 0, 0, 38915, 0, 'Mazoga');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=202441 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 202441, 1, 0, 9, 0, 25032, 0, 0, 0, 0, 0, '', 'Jang''thraze the Protector - Mazoga comes only with quest 25032'),
(22, 1, 202441, 1, 0, 29, 1, 38968, 60, 0, 1, 0, 0, '', 'Jang''thraze the Protector - Mazoga is not there yet');

-- 25070 (What Lies Within): the Antechamber Guardian never came. The chest summons it at the entrance of the chamber when the quest is taken, and again when the chest is touched while the quest is open (after a lost fight)
-- ESTIMATE: the place, 50 yards in front of the chest
DELETE FROM `smart_scripts` WHERE `entryorguid`=202474 AND `source_type`=1 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(202474, 1, 0, 0, 19, 0, 100, 0, 25070, 0, 0, 0, 0, 12, 39077, 4, 120000, 1, 0, 0, 8, 0, 0, 0, -9763, -2789, 9.62, 3.14, 'Antediluvean Chest - On quest 25070 accepted - summon the Antechamber Guardian'),
(202474, 1, 1, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39077, 4, 120000, 1, 0, 0, 8, 0, 0, 0, -9763, -2789, 9.62, 3.14, 'Antediluvean Chest - On use with quest 25070 - summon the Antechamber Guardian');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=202474 AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 202474, 1, 0, 9, 0, 25070, 0, 0, 0, 0, 0, '', 'Antediluvean Chest - guardian only with quest 25070'),
(22, 2, 202474, 1, 0, 29, 1, 39077, 100, 0, 1, 0, 0, '', 'Antediluvean Chest - the guardian is not there yet');

-- 25112, 25111 and 25115 (Butcherbot): the robot (item 52715, spell 74175) did nothing with the corpses. Now it comes to the corpse (39696), gives the credit once per corpse and the corpse is used up
-- ESTIMATE: the corpse is gone after 5 seconds
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=39696;
DELETE FROM `smart_scripts` WHERE `entryorguid`=5419 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5420 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5421 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5429 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5426 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=5427 AND `source_type`=0 AND `id` IN (10, 11, 12);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39696 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5419, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 39702, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Basilisk - Corpse butchered - quest credit'),
(5419, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Basilisk - Corpse butchered - Butcherbot'),
(5419, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Basilisk - Corpse butchered - used up'),
(5420, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 39702, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Gazer - Corpse butchered - quest credit'),
(5420, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Gazer - Corpse butchered - Butcherbot'),
(5420, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Gazer - Corpse butchered - used up'),
(5421, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 39702, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Petrifier - Corpse butchered - quest credit'),
(5421, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Petrifier - Corpse butchered - Butcherbot'),
(5421, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Glasshide Petrifier - Corpse butchered - used up'),
(5429, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 40507, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Fire Roc - Corpse butchered - quest credit'),
(5429, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fire Roc - Corpse butchered - Butcherbot'),
(5429, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Fire Roc - Corpse butchered - used up'),
(5426, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 40509, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Blisterpaw Hyena - Corpse butchered - quest credit'),
(5426, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Blisterpaw Hyena - Corpse butchered - Butcherbot'),
(5426, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Blisterpaw Hyena - Corpse butchered - used up'),
(5427, 0, 10, 11, 8, 0, 100, 1, 74175, 0, 0, 0, 0, 33, 40509, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Rabid Blisterpaw - Corpse butchered - quest credit'),
(5427, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39696, 3, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rabid Blisterpaw - Corpse butchered - Butcherbot'),
(5427, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Rabid Blisterpaw - Corpse butchered - used up'),
(39696, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Butcherbot - Just summoned - Say line 0');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5419 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5420 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5421 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5429 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5426 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=5427 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 5419, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Glasshide Basilisk - only a corpse can be butchered'),
(22, 11, 5420, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Glasshide Gazer - only a corpse can be butchered'),
(22, 11, 5421, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Glasshide Petrifier - only a corpse can be butchered'),
(22, 11, 5429, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Fire Roc - only a corpse can be butchered'),
(22, 11, 5426, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Blisterpaw Hyena - only a corpse can be butchered'),
(22, 11, 5427, 0, 0, 36, 1, 0, 0, 0, 1, 0, 0, '', 'Rabid Blisterpaw - only a corpse can be butchered');
DELETE FROM `creature_text` WHERE `CreatureID`=39696 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39696, 0, 0, 'Hooray for meat! HIP HIP HOORAY!', 12, 0, 100, 0, 0, 0, 0, 39697, 0, 'Butcherbot'),
(39696, 0, 1, 'Butcherbot will harvest meat, tra la la la la.', 12, 0, 100, 0, 0, 0, 0, 39698, 0, 'Butcherbot'),
(39696, 0, 2, 'I want the arterieeeeeeeeees!', 12, 0, 100, 0, 0, 0, 0, 39699, 0, 'Butcherbot'),
(39696, 0, 3, 'No part goes to waste! Yay!', 12, 0, 100, 0, 0, 0, 0, 39700, 0, 'Butcherbot'),
(39696, 0, 4, 'Chop chop chop!', 12, 0, 100, 0, 0, 0, 0, 39701, 0, 'Butcherbot'),
(39696, 0, 5, 'VWHHHHHRRRRRRRRRRRRRRRRHHHHHHMNNNGHHHGH', 12, 0, 100, 0, 0, 0, 0, 39702, 0, 'Butcherbot'),
(39696, 0, 6, 'Increase your profit potential with Butcherbot!', 12, 0, 100, 0, 0, 0, 0, 39703, 0, 'Butcherbot'),
(39696, 0, 7, 'Yaaaaaaaaaaaaaaaaaaaaaay!', 12, 0, 100, 0, 0, 0, 0, 39704, 0, 'Butcherbot');

-- 25067, 25094, 25095 and 25513 (Alliance) or 25591 (Horde), the Thunderdrome of Gadgetzan: Dr. Dealwell never sent an opponent. On accept he announces the fighter and the fighter stands in the cage; who lost the fight speaks to him again
-- The partner of the last fight (40876 Kelsey, 40875 Megs) comes too. ESTIMATE: places inside the cage (middle from bunny 37522), 3 minutes until an unused opponent leaves, Megs (who cannot be killed) gives up at 10% health
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (39034, 39075, 39148, 39149, 40542, 40547);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39034 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39075 AND `source_type`=0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39148 AND `source_type`=0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=39149 AND `source_type`=0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=40542 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4);
DELETE FROM `smart_scripts` WHERE `entryorguid`=40547 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39034, 0, 0, 1, 19, 0, 100, 0, 25067, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On quest 25067 accepted - announce the fight'),
(39034, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39075, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On quest 25067 accepted - summon The Ginormus'),
(39034, 0, 2, 3, 19, 0, 100, 0, 25094, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On quest 25094 accepted - announce the fight'),
(39034, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39148, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On quest 25094 accepted - summon Zumonga'),
(39034, 0, 4, 5, 19, 0, 100, 0, 25095, 0, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On quest 25095 accepted - announce the fight'),
(39034, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39149, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On quest 25095 accepted - summon Sarinexx'),
(39034, 0, 6, 7, 19, 0, 100, 0, 25513, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On quest 25513 accepted - announce the fight'),
(39034, 0, 7, 8, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40542, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On quest 25513 accepted - summon Megs Dreadshredder'),
(39034, 0, 8, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40876, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7133, -3791, 8.6, 2.7, 'Dr. Dealwell - On quest 25513 accepted - summon the partner Kelsey Steelspark'),
(39034, 0, 9, 10, 19, 0, 100, 0, 25591, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On quest 25591 accepted - announce the fight'),
(39034, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40547, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On quest 25591 accepted - summon Kelsey Steelspark'),
(39034, 0, 11, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40875, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7133, -3791, 8.6, 2.7, 'Dr. Dealwell - On quest 25591 accepted - summon the partner Megs Dreadshredder'),
(39034, 0, 12, 13, 64, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On talk with quest 25067 - Say line 0'),
(39034, 0, 13, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39075, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On talk with quest 25067 - summon The Ginormus'),
(39034, 0, 14, 15, 64, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On talk with quest 25094 - Say line 0'),
(39034, 0, 15, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39148, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On talk with quest 25094 - summon Zumonga'),
(39034, 0, 16, 17, 64, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On talk with quest 25095 - Say line 0'),
(39034, 0, 17, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 39149, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On talk with quest 25095 - summon Sarinexx'),
(39034, 0, 18, 19, 64, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On talk with quest 25513 - Say line 0'),
(39034, 0, 19, 20, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40542, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On talk with quest 25513 - summon Megs Dreadshredder'),
(39034, 0, 20, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40876, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7133, -3791, 8.6, 2.7, 'Dr. Dealwell - On talk with quest 25513 - summon the partner Kelsey Steelspark'),
(39034, 0, 21, 22, 64, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Dr. Dealwell - On talk with quest 25591 - Say line 0'),
(39034, 0, 22, 23, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40547, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7139, -3787, 9.05, 5.9, 'Dr. Dealwell - On talk with quest 25591 - summon Kelsey Steelspark'),
(39034, 0, 23, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 40875, 4, 180000, 0, 0, 0, 8, 0, 0, 0, -7133, -3791, 8.6, 2.7, 'Dr. Dealwell - On talk with quest 25591 - summon the partner Megs Dreadshredder'),
(39075, 0, 0, 1, 6, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25067, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'The Ginormus - On death - quest 25067'),
(39075, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 39034, 150, 0, 0, 0, 0, 0, 'The Ginormus - On death - Dr. Dealwell announces the winner'),
(39148, 0, 0, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Zumonga - On aggro - Say line 0'),
(39148, 0, 1, 2, 6, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25094, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'Zumonga - On death - quest 25094'),
(39148, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 19, 39034, 150, 0, 0, 0, 0, 0, 'Zumonga - On death - Dr. Dealwell announces the winner'),
(39149, 0, 0, 1, 6, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25095, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'Sarinexx - On death - quest 25095'),
(39149, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 19, 39034, 150, 0, 0, 0, 0, 0, 'Sarinexx - On death - Dr. Dealwell announces the winner'),
(40542, 0, 0, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On aggro - Say line 0'),
(40542, 0, 1, 2, 2, 0, 100, 1, 0, 10, 0, 0, 0, 15, 25513, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - At 10% health - quest 25513'),
(40542, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 2, 35, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - At 10% health - gives up'),
(40542, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - At 10% health - stop the fight'),
(40542, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - At 10% health - leaves'),
(40547, 0, 0, 0, 4, 0, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Kelsey Steelspark - On aggro - Say line 0'),
(40547, 0, 1, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 15, 25591, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 'Kelsey Steelspark - On death - quest 25591');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=13 AND `SourceEntry`=39034 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=15 AND `SourceEntry`=39034 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=17 AND `SourceEntry`=39034 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=19 AND `SourceEntry`=39034 AND `SourceId`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=22 AND `SourceEntry`=39034 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 13, 39034, 0, 0, 9, 0, 25067, 0, 0, 0, 0, 0, '', 'Dr. Dealwell - again only with quest 25067'),
(22, 13, 39034, 0, 0, 29, 1, 39075, 100, 0, 1, 0, 0, '', 'Dr. Dealwell - again only when The Ginormus is gone'),
(22, 15, 39034, 0, 0, 9, 0, 25094, 0, 0, 0, 0, 0, '', 'Dr. Dealwell - again only with quest 25094'),
(22, 15, 39034, 0, 0, 29, 1, 39148, 100, 0, 1, 0, 0, '', 'Dr. Dealwell - again only when Zumonga is gone'),
(22, 17, 39034, 0, 0, 9, 0, 25095, 0, 0, 0, 0, 0, '', 'Dr. Dealwell - again only with quest 25095'),
(22, 17, 39034, 0, 0, 29, 1, 39149, 100, 0, 1, 0, 0, '', 'Dr. Dealwell - again only when Sarinexx is gone'),
(22, 19, 39034, 0, 0, 9, 0, 25513, 0, 0, 0, 0, 0, '', 'Dr. Dealwell - again only with quest 25513'),
(22, 19, 39034, 0, 0, 29, 1, 40542, 100, 0, 1, 0, 0, '', 'Dr. Dealwell - again only when Megs Dreadshredder is gone'),
(22, 22, 39034, 0, 0, 9, 0, 25591, 0, 0, 0, 0, 0, '', 'Dr. Dealwell - again only with quest 25591'),
(22, 22, 39034, 0, 0, 29, 1, 40547, 100, 0, 1, 0, 0, '', 'Dr. Dealwell - again only when Kelsey Steelspark is gone');
DELETE FROM `creature_text` WHERE `CreatureID`=39034 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6);
DELETE FROM `creature_text` WHERE `CreatureID`=39148 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=40542 AND `GroupID` IN (0);
DELETE FROM `creature_text` WHERE `CreatureID`=40547 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39034, 0, 0, 'Into the Thunderdrome, $n! There''s no getting out until someone''s hit the sand. Let''s start the show!', 12, 0, 100, 0, 0, 0, 0, 39167, 0, 'Dr. Dealwell'),
(39034, 1, 0, 'Any Ladies and Gentlemen present should LEAVE NOW...for only REAL MEN AND WOMEN will be able to handle the gory spectacle about to unfold! Introducing the first fighter, the warrior of the Wastewander, the Ayatollah of Kaja-Cola...THE GINORMUS!', 14, 0, 100, 0, 0, 0, 0, 39183, 0, 'Dr. Dealwell'),
(39034, 2, 0, 'The Ginormus has fallen! $n looks like $Ghe''s:she''s; ready for more!', 14, 0, 100, 0, 0, 0, 0, 39196, 0, 'Dr. Dealwell'),
(39034, 3, 0, 'Our next fighter was found in the deepest tombs of Zul''Farrak! Gorged on cursed blood, raised from death countless times, he now knows only fury and violence! Dare you face the mindless wrath of...ZUMONGA!', 14, 0, 100, 0, 0, 0, 0, 39195, 0, 'Dr. Dealwell'),
(39034, 4, 0, '$n has done it again! Zumonga dies once more!', 14, 0, 100, 0, 0, 0, 0, 39232, 0, 'Dr. Dealwell'),
(39034, 5, 0, 'The faint of heart may wish to shield their eyes! Being brought into the ring now is a horror, captured from the dark tunnels of the Centipaar Hive! I give you the skittering death: SARINEXX!', 14, 0, 100, 0, 0, 0, 0, 39233, 0, 'Dr. Dealwell'),
(39034, 6, 0, 'There is no stopping $n! Sarinexx has been massacred!', 14, 0, 100, 0, 0, 0, 0, 39235, 0, 'Dr. Dealwell'),
(39148, 0, 0, 'ZUMONGA...KILL...', 14, 0, 100, 0, 0, 0, 0, 39197, 0, 'Zumonga'),
(40542, 0, 0, 'You think you''re all brave facing me, eh, Steelsparks?! Those pig tails won''t protect you from THE DOOMSAW!', 14, 0, 100, 0, 0, 0, 0, 41037, 0, 'Megs Dreadshredder'),
(40547, 0, 0, 'Let''s see how all of that dynamite in your pocket likes the KS-L10 Steelspark, Megs!', 14, 0, 100, 0, 0, 0, 0, 41051, 0, 'Kelsey Steelspark');
-- The fights follow each other ("Your next opponent", "the next one", "the grand finale"), all were offered at once
UPDATE `quest_template_addon` SET `PrevQuestID`=25067 WHERE `ID`=25094;
UPDATE `quest_template_addon` SET `PrevQuestID`=25094 WHERE `ID`=25095;
UPDATE `quest_template_addon` SET `PrevQuestID`=25095 WHERE `ID` IN (25513, 25591);
