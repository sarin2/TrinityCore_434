-- The World Pillar Fragment (26876): planting the Earthen Ring Banner (event 25943) now calls Abyssion, who lands in the snare and is fought there
-- Actors, positions, texts and the chest come from the sniffed spawns of phase 170, which were all visible at once and could not do anything
-- Estimates: flight speed, timers of the spells, the point where Mylra goes down, how long the chest stays

-- Phase 170 of the Twilight Overlook is used while the quest is active
DELETE FROM `phase_area` WHERE `AreaId`=5355 AND `PhaseId` IN (169, 170);
INSERT INTO `phase_area` (`AreaId`, `PhaseId`, `Comment`) VALUES
(5355, 169, 'Deepholm - Default phase without The World Pillar Fragment'),
(5355, 170, 'Deepholm - Phase 170 during The World Pillar Fragment');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceEntry`=5355 AND `SourceGroup` IN (169, 170);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=83934;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=82872;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `Comment`) VALUES
(26, 169, 5355, 0, 0, 47, 0, 26876, 65, 0, 0, 'Phase 169 in area 5355 if quest 26876 is not taken or rewarded'),
(26, 170, 5355, 0, 0, 47, 0, 26876, 10, 0, 0, 'Phase 170 in area 5355 if quest 26876 is taken or complete'),
(17, 0, 83934, 0, 0, 29, 0, 44289, 250, 0, 1, 'Plant Earthen Ring Banner - Abyssion is not there yet'),
(13, 1, 82872, 0, 0, 31, 0, 3, 44289, 0, 0, 'Lightning Channel targets Abyssion');

-- The actors of the event are summoned by it now, only the snares, the cultists and one spell focus stay
DELETE FROM `creature_addon` WHERE `guid` IN (354338, 354339, 354340, 354341, 354350, 354351);
DELETE FROM `creature` WHERE `guid` IN (354338, 354339, 354340, 354341, 354350, 354351);
DELETE FROM `gameobject_addon` WHERE `guid` IN (223877, 223878, 223879, 223880);
DELETE FROM `gameobject` WHERE `guid` IN (223877, 223878, 223879, 223880);
DELETE FROM `event_scripts` WHERE `id`=25943;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(25943, 1, 10, 44289, 900000, 0, 357.797, -547.51, 269.627, 2.84);
DELETE FROM `creature_summon_groups` WHERE `summonerId`=44289 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`, `summonerType`, `groupId`, `entry`, `position_x`, `position_y`, `position_z`, `orientation`, `summonType`, `summonTime`) VALUES
(44289, 0, 1, 44956, 204.632, -607.01, 171.123, 1.74, 1, 900000), -- Stormcaller Mylra
(44289, 0, 1, 44998, 202.2, -609.2, 171.1, 1.74, 1, 900000), -- Earthen Ring Shaman
(44289, 0, 1, 44998, 206.787, -605.693, 171.138, 1.74, 1, 900000),
(44289, 0, 1, 44998, 205.832, -608.576, 171.803, 1.74, 1, 900000);

UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=44289;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (44289, 44956, 44998);
DELETE FROM `smart_scripts` WHERE `entryorguid`=44289 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44956 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44998 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44289, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Summoned - Set Reactstate Passive'),
(44289, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 48, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Summoned - Set Active On'),
(44289, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Summoned - Disable Gravity'),
(44289, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Summoned - Say Line 0'),
(44289, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 107, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Summoned - Summon Creature Group 1'),
(44289, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 50, 205206, 900, 1, 0, 0, 0, 8, 0, 0, 0, 180.424, -510.451, 171.881, 0, 'Abyssion - On Just Summoned - Summon \'Earthen Ring Banner\''),
(44289, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 1, 0, 200, 0, 8, 0, 0, 0, 181.1, -511.1, 172.5, 0, 'Abyssion - On Just Summoned - Move to the Snare'),
(44289, 0, 7, 8, 34, 0, 100, 0, 8, 1, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Set Event Phase 1'),
(44289, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Enable Gravity'),
(44289, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 91, 3, 3, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Remove Fly Animation'),
(44289, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Set Home Position'),
(44289, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 82869, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Cast \'Twilight Snare\''),
(44289, 0, 12, 13, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Say Line 1'),
(44289, 0, 13, 14, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Remove Immunity Flags'),
(44289, 0, 14, 15, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Set Reactstate Aggressive'),
(44289, 0, 15, 16, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 44956, 200, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Set Data 1 1 on Mylra'),
(44289, 0, 16, 17, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 44998, 200, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Set Data 1 1 on Shamans'),
(44289, 0, 17, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 60, 0, 0, 0, 0, 0, 0, 'Abyssion - On Point 1 Reached - Start Attacking'),
(44289, 0, 18, 0, 0, 1, 100, 0, 5000, 8000, 12000, 16000, 0, 11, 82876, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - In Combat - Cast \'Twilight Breath\''),
(44289, 0, 19, 0, 0, 1, 100, 0, 2000, 4000, 6000, 9000, 0, 11, 82878, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - In Combat - Cast \'Rift Barrage\''),
(44289, 0, 20, 21, 0, 1, 100, 0, 20000, 25000, 35000, 40000, 0, 11, 82883, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - In Combat - Cast \'Shadow Nova\''),
(44289, 0, 21, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - In Combat - Say Line 2'),
(44289, 0, 22, 23, 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Just Died - Say Line 3'),
(44289, 0, 23, 24, 61, 0, 100, 0, 0, 0, 0, 0, 0, 50, 204967, 300, 1, 0, 0, 0, 8, 0, 0, 0, 185.203, -502.891, 171.705, 0, 'Abyssion - On Just Died - Summon \'The First Fragment of the World Pillar\''),
(44289, 0, 24, 25, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 11, 44956, 200, 0, 0, 0, 0, 0, 'Abyssion - On Just Died - Set Data 3 1 on Mylra'),
(44289, 0, 25, 26, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 11, 44998, 200, 0, 0, 0, 0, 0, 'Abyssion - On Just Died - Set Data 3 1 on Shamans'),
(44289, 0, 26, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 60000, 0, 0, 0, 0, 0, 20, 205206, 100, 0, 0, 0, 0, 0, 'Abyssion - On Just Died - Despawn Banner'),
(44289, 0, 27, 28, 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 11, 44956, 200, 0, 0, 0, 0, 0, 'Abyssion - On Evade - Despawn Mylra'),
(44289, 0, 28, 29, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 11, 44998, 200, 0, 0, 0, 0, 0, 'Abyssion - On Evade - Despawn Shamans'),
(44289, 0, 29, 30, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 20, 205206, 100, 0, 0, 0, 0, 0, 'Abyssion - On Evade - Despawn Banner'),
(44289, 0, 30, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - On Evade - Despawn'),
(44289, 0, 31, 32, 1, 1, 100, 0, 20000, 20000, 10000, 10000, 0, 41, 1000, 0, 0, 0, 0, 0, 11, 44956, 200, 0, 0, 0, 0, 0, 'Abyssion - Out of Combat - Despawn Mylra'),
(44289, 0, 32, 33, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 11, 44998, 200, 0, 0, 0, 0, 0, 'Abyssion - Out of Combat - Despawn Shamans'),
(44289, 0, 33, 34, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 20, 205206, 100, 0, 0, 0, 0, 0, 'Abyssion - Out of Combat - Despawn Banner'),
(44289, 0, 34, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Abyssion - Out of Combat - Despawn'),
(44956, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Just Summoned - Set Reactstate Passive'),
(44956, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Just Summoned - Set Run On'),
(44956, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Just Summoned - Say Line 0'),
(44956, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, -14, 72, 0.5, 0, 'Stormcaller Mylra - On Just Summoned - Move to the Snare'),
(44956, 0, 4, 5, 38, 0, 100, 0, 1, 1, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Data Set 1 1 - Set Event Phase 1'),
(44956, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Data Set 1 1 - Set Home Position'),
(44956, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 82872, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Data Set 1 1 - Cast \'Lightning Channel\''),
(44956, 0, 7, 0, 0, 1, 100, 0, 3000, 5000, 5000, 7000, 0, 11, 82872, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - In Combat - Cast \'Lightning Channel\''),
(44956, 0, 8, 9, 2, 0, 100, 1, 0, 30, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - At 30% Health - Set Event Phase 2'),
(44956, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 0, 82872, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - At 30% Health - Interrupt \'Lightning Channel\''),
(44956, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - At 30% Health - Say Line 1'),
(44956, 0, 11, 12, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - At 30% Health - Set Immunity Flags'),
(44956, 0, 12, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 90, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - At 30% Health - Set Stand State Dead'),
(44956, 0, 13, 14, 38, 0, 100, 0, 3, 1, 0, 0, 0, 91, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Data Set 3 1 - Remove Stand State Dead'),
(44956, 0, 14, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 30000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stormcaller Mylra - On Data Set 3 1 - Despawn'),
(44998, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - On Just Summoned - Set Reactstate Passive'),
(44998, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - On Just Summoned - Set Run On'),
(44998, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, -14, 72, 0.5, 0, 'Earthen Ring Shaman - On Just Summoned - Move to the Snare'),
(44998, 0, 3, 4, 38, 0, 100, 0, 1, 1, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - On Data Set 1 1 - Set Home Position'),
(44998, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 82872, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - On Data Set 1 1 - Cast \'Lightning Channel\''),
(44998, 0, 5, 0, 0, 0, 100, 0, 3000, 5000, 5000, 7000, 0, 11, 82872, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - In Combat - Cast \'Lightning Channel\''),
(44998, 0, 6, 0, 38, 0, 100, 0, 3, 1, 0, 0, 0, 41, 30000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Earthen Ring Shaman - On Data Set 3 1 - Despawn');
DELETE FROM `creature_text` WHERE `CreatureID`=44956 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(44956, 1, 0, 'I\'m down!  You must defeat him on your own!', 14, 0, 100, 0, 0, 0, 45149, 0, 'Stormcaller Mylra - Goes down');
