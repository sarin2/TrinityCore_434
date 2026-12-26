-- Quests of the Alliance start zones and cities that nobody could finish (Dun Morogh, New Tinkertown, Ironforge, Stormwind, one quest of Deepholm)
-- Creature guids 473100-473199, gameobject guids 472250-472299 (none used), waypoints 236400-236499

-- ################ 25792 Pushing Forward ################
-- The Rune of Fire (spell 77314) looks for a certain creature near the player. Without a condition it found nobody, and the totem had no script.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=77314 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 77314, 0, 0, 31, 0, 3, 41202, 0, 0, 0, 0, '', 'Burn Constriction Totem - hits Constriction Totem');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41202);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41202 AND `source_type`=0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41202, 0, 0, 1, 8, 0, 100, 513, 77314, 0, 0, 0, 0, 33, 41202, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Constriction Totem - On Spellhit ''Burn Constriction Totem'' - Quest Credit ''Pushing Forward'' (No Repeat)'),
(41202, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 41237, 6, 0, 0, 0, 0, 0, 'Constriction Totem - On Spellhit ''Burn Constriction Totem'' - Strangled Mountaineer Say Line 0'),
(41202, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 2500, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Constriction Totem - On Spellhit ''Burn Constriction Totem'' - Despawn After 2.5 Seconds, Respawn After 1 Minute');
-- The mountaineers under the totems thank the player
DELETE FROM `creature_text` WHERE `CreatureID`=41237 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41237, 0, 0, 'Thank you for freeing me!', 12, 0, 100, 0, 0, 0, 41181, 0, 'Kharanos Mountaineer - freed from the totem');

-- ################ 25839 Ultrasafe Personnel Launcher ################
-- Spell 77393 throws the player to the south-west and completes the quest, but nothing cast it: the launcher could be clicked without any effect.
-- The player gets in, so that he looks into the direction of the flight, is let out after 2 seconds and is thrown one second later.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=41398;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(41398, 46598, 1, 0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41398);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41398 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41398, 0, 0, 0, 27, 0, 100, 512, 0, 0, 0, 0, 0, 80, 4139800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ultrasafe Personnel Launcher - On Passenger Boarded - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4139800 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4139800, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 28, 46598, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ultrasafe Personnel Launcher - On Script - Remove Aura ''Ride Vehicle Hardcoded'''),
(4139800, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 134, 77393, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Ultrasafe Personnel Launcher - On Script - Invoker Cast ''Ultrasafe Personnel Launcher''');

-- ################ 25841 Strike From Above ################
-- The signal (spell 77488) had no condition and the two marks over the troll huts had no script
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=77488 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 77488, 0, 0, 31, 0, 3, 41372, 0, 0, 0, 0, '', 'Signal the air wing - hits the mark at the north end'),
(13, 1, 77488, 0, 1, 31, 0, 3, 41373, 0, 0, 0, 0, '', 'Signal the air wing - hits the mark at the south end');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41372, 41373, 41382);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41372 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41372, 0, 0, 0, 8, 0, 100, 512, 77488, 0, 0, 0, 0, 33, 41372, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat North End - On Spellhit - Quest Credit ''Strike From Above'''),
(41372, 0, 1, 0, 8, 0, 100, 512, 77488, 0, 20000, 20000, 0, 80, 4137200, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat North End - On Spellhit - Run Script');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41373 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41373, 0, 0, 0, 8, 0, 100, 512, 77488, 0, 0, 0, 0, 33, 41373, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat South End - On Spellhit - Quest Credit ''Strike From Above'''),
(41373, 0, 1, 0, 8, 0, 100, 512, 77488, 0, 20000, 20000, 0, 80, 4137300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat South End - On Spellhit - Run Script');
-- ESTIMATE: way and height of the flying machine
DELETE FROM `smart_scripts` WHERE `entryorguid`=4137200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4137200, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41382, 3, 12000, 0, 0, 0, 8, 0, 0, 0, -5641.8, -1005.3, 432.9, 3.54, 'Frostmane Retreat North End - On Script - Summon Creature ''Covert Ops Flying Machine'''),
(4137200, 9, 1, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat North End - On Script - Self Cast ''Cosmetic - Explosion'''),
(4137200, 9, 2, 0, 0, 0, 100, 0, 600, 600, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat North End - On Script - Self Cast ''Cosmetic - Explosion'''),
(4137200, 9, 3, 0, 0, 0, 100, 0, 600, 600, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat North End - On Script - Self Cast ''Cosmetic - Explosion''');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4137300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4137300, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41382, 3, 12000, 0, 0, 0, 8, 0, 0, 0, -5759.5, -919.7, 428, 3.54, 'Frostmane Retreat South End - On Script - Summon Creature ''Covert Ops Flying Machine'''),
(4137300, 9, 1, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat South End - On Script - Self Cast ''Cosmetic - Explosion'''),
(4137300, 9, 2, 0, 0, 0, 100, 0, 600, 600, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat South End - On Script - Self Cast ''Cosmetic - Explosion'''),
(4137300, 9, 3, 0, 0, 0, 100, 0, 600, 600, 0, 0, 0, 85, 46419, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Retreat South End - On Script - Self Cast ''Cosmetic - Explosion''');
-- The display of 41382 is only the gnomish pilot; without a mount he would fly without his machine (the same way as Gnomeregan Flying Machine 39259)
UPDATE `creature_template_addon` SET `mount`=22719 WHERE `entry`=41382;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41382 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41382, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Covert Ops Flying Machine - On Just Summoned - Disable Gravity'),
(41382, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 113, 236400, 236401, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Covert Ops Flying Machine - On Just Summoned - Start Closest Waypoint');
DELETE FROM `waypoints` WHERE `entry` IN (236400, 236401);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(236400, 1, -5641.8, -1005.3, 432.9, NULL, 0, 0, 0, 'Covert Ops Flying Machine, north end'),
(236400, 2, -5701.8, -1030.3, 426.9, NULL, 0, 0, 0, 'Covert Ops Flying Machine, north end'),
(236400, 3, -5791.8, -1067.8, 432.9, NULL, 0, 0, 0, 'Covert Ops Flying Machine, north end'),
(236401, 1, -5759.5, -919.7, 428, NULL, 0, 0, 0, 'Covert Ops Flying Machine, south end'),
(236401, 2, -5819.5, -944.7, 422, NULL, 0, 0, 0, 'Covert Ops Flying Machine, south end'),
(236401, 3, -5909.5, -982.2, 428, NULL, 0, 0, 0, 'Covert Ops Flying Machine, south end');

-- ################ 25905 Rams on the Lam ################
-- The rams did not listen to /whistle. The original asks the player to stand close; the ram runs home to the ranch.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41539);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41539 AND `source_type`=0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41539, 0, 0, 1, 22, 0, 100, 1, 104, 0, 0, 0, 0, 33, 43064, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Stolen Ram - On Emote ''Whistle'' - Quest Credit ''Rams on the Lam'' (No Repeat)'),
(41539, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stolen Ram - On Emote ''Whistle'' - Set Run On'),
(41539, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5520, -1330, 398.7, 0, 'Stolen Ram - On Emote ''Whistle'' - Move To Amberstill Ranch'),
(41539, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 60, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Stolen Ram - On Emote ''Whistle'' - Despawn After 8 Seconds, Respawn After 1 Minute');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=41539 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 41539, 0, 0, 9, 0, 25905, 0, 0, 0, 0, 0, '', 'Stolen Ram - listens to the whistle only when quest ''Rams on the Lam'' is taken'),
(22, 1, 41539, 0, 0, 35, 0, 1, 30, 4, 0, 0, 0, '', 'Stolen Ram - listens to the whistle only within 30 yards');

-- ################ 26078 Extinguish the Fires ################
-- The spray of the extinguisher (spell 78369) had no condition and the fires had no script
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=78369 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 78369, 0, 0, 31, 0, 3, 42046, 0, 0, 0, 0, '', 'Spray water - hits Burning Bomber Credit');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42046);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42046 AND `source_type`=0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42046, 0, 0, 1, 8, 0, 100, 513, 78369, 0, 0, 0, 0, 33, 42046, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Burning Bomber Credit - On Spellhit - Quest Credit ''Extinguish the Fires'' (No Repeat)'),
(42046, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 78357, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Burning Bomber Credit - On Spellhit - Remove Aura ''Burning'''),
(42046, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 45, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Burning Bomber Credit - On Spellhit - Despawn, Respawn After 45 Seconds');

-- ################ 28868 The View from Down Here ################
-- The script of the shrunk builder (4125100, with the credit) existed, nothing started it
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41251);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41251 AND `source_type`=0 AND `id` IN (3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41251, 0, 3, 0, 8, 0, 100, 513, 93773, 0, 0, 0, 0, 80, 4125100, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Builder - On Spellhit ''Shrink'' - Run Script (No Repeat)');

-- ################ 28826 The Eye of the Storm (Alliance) ################
-- The Waters of Farseeing in Stormwind showed the vision but gave no credit. The Horde quest 28805 uses the other object 207414 and is not changed here.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=207416;
DELETE FROM `smart_scripts` WHERE `entryorguid`=207416 AND `source_type`=1 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(207416, 1, 0, 0, 64, 0, 100, 0, 1, 0, 0, 0, 0, 134, 93107, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Waters of Farseeing - On Use - Invoker Cast ''Kill Credit'' (Quest ''The Eye of the Storm'')');

-- ################ 26205 A Job for the Multi-Bot ################
-- The bot carries aura 79415: every 3 seconds spell 79416 looks for pools within 5 yards. The aura, the condition and the script of the pools were missing.
-- Engineer Grindspark already casts 79435 on the hand-in, so that the bot leaves; that spell found nobody without a condition.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=79416 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 79416, 0, 0, 31, 0, 3, 42563, 0, 0, 0, 0, '', 'GS-9x Multi-Bot Aura Periodic - hits Toxic Pool');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=79435 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 79435, 0, 0, 31, 0, 3, 42598, 0, 0, 0, 0, '', 'Unsummon GS-9x Multi-Bot - hits only the bot of the caster'),
(13, 1, 79435, 0, 0, 33, 0, 1, 3, 0, 0, 0, 0, '', 'Unsummon GS-9x Multi-Bot - hits only the bot of the caster');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42598, 42563);
-- The bot runs to a geyser when it comes near one (its cleaning spell reaches only 5 yards) and comes back after 6 seconds. ESTIMATE: 12 yards
DELETE FROM `smart_scripts` WHERE `entryorguid`=42598 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42598, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 11, 79415, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Just Summoned - Cast ''GS-9x Multi-Bot Aura'''),
(42598, 0, 1, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 60, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Just Summoned - Follow Summoner'),
(42598, 0, 2, 0, 8, 0, 100, 0, 79435, 0, 0, 0, 0, 41, 500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Spellhit ''Unsummon GS-9x Multi-Bot'' - Despawn'),
(42598, 0, 3, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Just Summoned - Set Event Phase 1'),
(42598, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Just Summoned - Set Run On'),
(42598, 0, 4, 5, 75, 1, 100, 0, 0, 42563, 12, 1000, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - Within 12 Yards Of Toxic Pool - Set Event Phase 2 (Phase 1)'),
(42598, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - Within 12 Yards Of Toxic Pool - Stop Follow'),
(42598, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 1, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - Within 12 Yards Of Toxic Pool - Move To Toxic Pool'),
(42598, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 6000, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - Within 12 Yards Of Toxic Pool - Create Timed Event'),
(42598, 0, 8, 9, 59, 0, 100, 0, 1, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Timed Event Triggered - Set Event Phase 1'),
(42598, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 60, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'GS-9x Multi-Bot - On Timed Event Triggered - Follow Summoner');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42563 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42563, 0, 0, 0, 8, 0, 100, 1, 79416, 0, 0, 0, 0, 80, 4256300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Toxic Pool - On Spellhit ''GS-9x Multi-Bot Aura Periodic'' - Run Script (No Repeat)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4256300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4256300, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Toxic Pool - On Script - GS-9x Multi-Bot Say Line 0'),
(4256300, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 79424, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Toxic Pool - On Script - GS-9x Multi-Bot Cast ''Clean Up Toxic Pool'''),
(4256300, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 134, 79422, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Toxic Pool - On Script - GS-9x Multi-Bot Cast ''Toxic Pool Credit to Master'''),
(4256300, 9, 3, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 41, 0, 45, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Toxic Pool - On Script - Despawn, Respawn After 45 Seconds');

-- ################ 26960 My Son, the Prince and 26975 Rallying the Fleet ################
-- The options of Prince Anduin had no type and were never shown. Option 0 (first meeting) casts 83451: credit and escort. Option 1 calls him again when he was lost.
UPDATE `gossip_menu_option` SET `OptionType`=1, `OptionNpcflag`=1 WHERE `MenuID`=11874 AND `OptionID` IN (0, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11874 AND `SourceEntry`=0 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11874, 0, 0, 0, 9, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - first meeting while quest ''My Son, the Prince'' is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11874 AND `SourceEntry`=1 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11874, 1, 0, 0, 28, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - call him again after the first meeting'),
(15, 11874, 1, 0, 1, 8, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - call him again after the first meeting'),
(15, 11874, 1, 0, 1, 8, 0, 28807, 0, 0, 1, 0, 0, '', 'Anduin Wrynn - no longer after quest ''Expert Opinion''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11874 AND `SourceEntry`=16642 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 11874, 16642, 0, 0, 9, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - text of the first meeting');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11874 AND `SourceEntry`=16682 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 11874, 16682, 0, 0, 28, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - text for a player who lost him'),
(14, 11874, 16682, 0, 1, 8, 0, 26960, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - text for a player who lost him'),
(14, 11874, 16682, 0, 1, 8, 0, 28807, 0, 0, 1, 0, 0, '', 'Anduin Wrynn - no longer after quest ''Expert Opinion''');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (1747, 44293);
DELETE FROM `smart_scripts` WHERE `entryorguid`=1747 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1747, 0, 0, 1, 62, 0, 100, 0, 11874, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Gossip Option 0 Selected - Close Gossip'),
(1747, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 83451, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Gossip Option 0 Selected - Invoker Cast ''Force Player to Summon Anduin'''),
(1747, 0, 2, 3, 62, 0, 100, 0, 11874, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Gossip Option 1 Selected - Close Gossip'),
(1747, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 134, 82823, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Gossip Option 1 Selected - Invoker Cast ''Summon Anduin [Throne]'''),
(1747, 0, 4, 0, 10, 0, 100, 0, 1, 40, 1000, 1000, 1, 28, 82806, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Player In Sight - Remove Aura ''Escorting the Prince''');
-- While the prince walks with a player, that player does not see him at the throne. A player who lost him sees him there again.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=1747 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 1747, 0, 0, 1, 0, 82806, 0, 0, 0, 0, 0, '', 'Anduin Wrynn - only for a player who escorts the prince'),
(22, 5, 1747, 0, 0, 29, 0, 44293, 40, 0, 1, 0, 0, '', 'Anduin Wrynn - only when the escorted prince is not near the player');
DELETE FROM `spell_area` WHERE `spell`=82809 AND `area`=1519 AND `quest_start`=0 AND `aura_spell` IN (0, -82806);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(82809, 1519, 0, 0, -82806, 0, 2, 3, 64, 11);
-- Without "run" the prince only walks as soon as the player stands still, and arrives a minute later
DELETE FROM `smart_scripts` WHERE `entryorguid`=44293 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44293, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 150, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Just Summoned - Follow Summoner'),
(44293, 0, 1, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 82806, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Just Summoned - Cast ''Escorting the Prince'''),
(44293, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Just Summoned - Set Run On'),
(44293, 0, 2, 0, 60, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - On Update - Despawn Outside Of Stormwind'),
(44293, 0, 3, 0, 75, 0, 100, 0, 0, 44749, 15, 1000, 0, 15, 26975, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Anduin Wrynn - Within 15 Yards Of Supply Sergeant Graves - Quest Event ''Rallying the Fleet''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=44293 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 44293, 0, 0, 4, 1, 1519, 0, 0, 1, 0, 0, '', 'Anduin Wrynn - leaves when he is not in Stormwind');

-- ################ 26118 Seize the Ambassador ################
-- The manacles (spell 78628) found nobody without a condition, the prisoner did not follow and gave no credit
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=78628 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 78628, 0, 0, 31, 0, 3, 42146, 0, 0, 0, 0, '', 'Arrest - prisoner appears at Ambassador Slaghammer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=78628 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 78628, 0, 0, 31, 1, 3, 42146, 0, 0, 0, 0, '', 'Arrest - only on Ambassador Slaghammer');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42146, 42153);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42146 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42146, 0, 0, 0, 8, 0, 100, 0, 78628, 0, 0, 0, 0, 41, 100, 20, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Spellhit ''Arrest'' - Despawn, Respawn After 20 Seconds');
DELETE FROM `creature_text` WHERE `CreatureID`=42153 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42153, 0, 0, 'I go willingly, $c. My purpose in my master''s plan is fulfilled.', 12, 0, 100, 0, 0, 0, 42046, 0, 'Ambassador Slaghammer - arrested'),
(42153, 1, 0, 'Do as you will with me. I am not afraid. That halfbreed runt will never be my emperor! Long live Twilight''s Hammer!', 12, 0, 100, 0, 0, 0, 42043, 0, 'Ambassador Slaghammer - in the High Seat');
DELETE FROM `creature_text` WHERE `CreatureID`=42129 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42129, 0, 0, 'If we were in Shadowforge City, I would have you tossed into the Ring of Law for your transgressions, Ambassador. The darkest dungeons of Ironforge will have to do for now.', 12, 0, 100, 0, 0, 0, 42044, 0, 'Moira Thaurissan - to Ambassador Slaghammer');
DELETE FROM `creature_text` WHERE `CreatureID`=5595 AND `GroupID` IN (10, 11, 12);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(5595, 10, 0, 'Glad to see that Dark Iron scum is finally getting what he deserves!', 12, 0, 100, 0, 0, 0, 42039, 0, 'Ironforge Guard - Slaghammer passes'),
(5595, 11, 0, 'Quiet! Moira''s in a foul mood and if she hears you, she''ll have your head...', 12, 0, 100, 0, 0, 0, 42040, 0, 'Ironforge Guard - Slaghammer passes'),
(5595, 12, 0, 'I''ll escort you to your new ''accommodations'', Your Excellency.', 12, 0, 100, 0, 0, 0, 42048, 0, 'Ironforge Guard - takes Slaghammer away');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42153 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42153, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Just Summoned - Say Line 0'),
(42153, 0, 1, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 180, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Just Summoned - Follow Summoner'),
(42153, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Just Summoned - Set Run On'),
(42153, 0, 2, 3, 75, 0, 100, 1, 0, 42129, 14, 1000, 0, 85, 78642, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - Within 14 Yards Of Moira Thaurissan - Self Cast ''Slaghammer Arrested Credit'' (No Repeat)'),
(42153, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4215300, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - Within 14 Yards Of Moira Thaurissan - Run Script'),
(42153, 0, 4, 0, 75, 0, 100, 1, 307521, 0, 17, 1000, 0, 80, 4215301, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - Within 17 Yards Of The Guards At The Door - Run Script (No Repeat)');
-- ESTIMATE: place in front of the thrones, place and way of the guard
DELETE FROM `smart_scripts` WHERE `entryorguid`=4215300 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4215300, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Stop Follow'),
(4215300, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Set Run Off'),
(4215300, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -4864.5, -1034.5, 502.2, 0, 'Ambassador Slaghammer - On Script - Move To The Middle Of The High Seat'),
(4215300, 9, 3, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 19, 42129, 30, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Face Moira Thaurissan'),
(4215300, 9, 4, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 90, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Kneel'),
(4215300, 9, 5, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 42129, 30, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Moira Thaurissan Say Line 0'),
(4215300, 9, 6, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Say Line 1'),
(4215300, 9, 7, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 12, 5595, 3, 16000, 0, 0, 0, 8, 0, 0, 0, -4857, -1040, 502.2, 2.5, 'Ambassador Slaghammer - On Script - Summon Creature ''Ironforge Guard'''),
(4215300, 9, 8, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 19, 5595, 14, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Ironforge Guard Say Line 12'),
(4215300, 9, 9, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 91, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Stand Up'),
(4215300, 9, 10, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 69, 2, 0, 0, 0, 0, 0, 8, 0, 0, 0, -4837, -1056, 502.2, 0, 'Ambassador Slaghammer - On Script - Move To The Door'),
(4215300, 9, 11, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 114, 0, 0, 0, 0, 0, 0, 19, 5595, 14, 0, -3, -26, 0, 0, 'Ambassador Slaghammer - On Script - Ironforge Guard Move To The Door'),
(4215300, 9, 12, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4215301 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4215301, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 10, 307526, 5595, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Ironforge Guard Say Line 10'),
(4215301, 9, 1, 0, 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 10, 307521, 5595, 0, 0, 0, 0, 0, 'Ambassador Slaghammer - On Script - Ironforge Guard Say Line 11');

-- ################ 28488 Beneath the Surface ################
-- The Ruby Gemstone Clusters (48639) at the dead ends of the Crumbling Depths were missing. A click wakes the Enormous Gyreworm that carries the cluster.
-- ESTIMATE: exact places; the dead ends come from the quest map marks and from the falling rubble at the same places
DELETE FROM `creature` WHERE `guid` IN (473100, 473101, 473102, 473103, 473104, 473105, 473106, 473107);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(473100, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2061, -427, -142, 0.6, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473101, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2282, -233, -172.7, 2.4, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473102, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2255, -141.5, -175.8, 3.3, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473103, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 2147, -76, -190.4, 4.7, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473104, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1996, 0, -183, 5.3, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473105, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1796, -86, -160.2, 0.7, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473106, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1834, -312, -167.6, 0.7, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0),
(473107, 48639, 646, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, 1964, -361, -157.1, 0.6, 60, 0, 0, 1, 0, 0, 16777216, NULL, NULL, '', 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=48639 AND `SourceEntry`=90644 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 48639, 90644, 0, 0, 9, 0, 28488, 0, 0, 0, 0, 0, '', 'Ruby Gemstone Cluster - only when quest ''Beneath the Surface'' is taken');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (48639);
DELETE FROM `smart_scripts` WHERE `entryorguid`=48639 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48639, 0, 0, 1, 73, 0, 100, 1, 0, 0, 0, 0, 0, 12, 48533, 4, 60000, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ruby Gemstone Cluster - On Spellclick - Summon Creature ''Enormous Gyreworm'' (No Repeat)'),
(48639, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 100, 90, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Ruby Gemstone Cluster - On Spellclick - Despawn, Respawn After 90 Seconds');
-- Every member of a group on the quest can take the cluster
UPDATE `creature_loot_template` SET `QuestRequired`=1 WHERE `Entry`=48533 AND `Item`=64404;

-- ################ 25932 It's Raid Night Every Night ################
-- Nothing happened after the quest was accepted. The event is rebuilt from its texts: the raiders sneak into the stable, ride out with the rams, form a line and can be fought.
-- The invisible Amberstill Raid Controller (42169, also the credit) leads it. A player who still has the quest starts it again when he stands at the ranch.
-- ESTIMATE: places, ways and times
DELETE FROM `creature` WHERE `guid` IN (473110);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseUseFlags`, `phaseMask`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `ScriptName`, `VerifiedBuild`) VALUES
(473110, 42169, 0, 0, 0, 1, 0, 1, 169, 0, -1, 0, 0, -5543, -1318, 399.5, 0, 60, 0, 0, 1, 0, 0, NULL, NULL, NULL, '', 0);
DELETE FROM `creature_text` WHERE `CreatureID`=41578 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41578, 0, 0, 'The Frostmane trolls have been raiding the ranch continuously.', 12, 0, 100, 0, 0, 0, 41525, 0, 'Sergeant Flinthammer - raid'),
(41578, 1, 0, 'As it is, there are barely enough of us to keep them from taking everything.', 12, 0, 100, 0, 0, 0, 41526, 0, 'Sergeant Flinthammer - raid'),
(41578, 2, 0, 'They just take the rams and go. The herd can''t take any more.', 12, 0, 100, 0, 0, 0, 41527, 0, 'Sergeant Flinthammer - raid'),
(41578, 3, 0, 'One of the mountaineers has seen something. Keep your eyes open!', 14, 0, 100, 0, 0, 0, 41528, 0, 'Sergeant Flinthammer - raid');
DELETE FROM `creature_text` WHERE `CreatureID`=41611 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41611, 0, 0, 'Does anyone hear something strange?', 12, 0, 100, 0, 0, 0, 41521, 0, 'Amberstill Mountaineer - raid'),
(41611, 1, 0, 'There it is again! I know I heard something!', 12, 0, 100, 0, 0, 0, 41522, 0, 'Amberstill Mountaineer - raid'),
(41611, 2, 0, 'Frostmane raiders! Sound the alarm!', 14, 0, 100, 0, 0, 0, 41523, 0, 'Amberstill Mountaineer - raid'),
(41611, 3, 0, 'To arms, mountaineers! Take back those rams!', 14, 0, 100, 0, 0, 0, 41524, 0, 'Amberstill Mountaineer - raid');
DELETE FROM `creature_text` WHERE `CreatureID`=41603 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41603, 0, 0, 'If you want your rams back, come get them, cowards!', 14, 0, 100, 0, 0, 0, 41519, 0, 'Frostmane Raider - raid');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41578, 42169, 41603, 41604);
DELETE FROM `smart_scripts` WHERE `entryorguid`=41578 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41578, 0, 0, 0, 19, 0, 100, 0, 25932, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 10, 473110, 42169, 0, 0, 0, 0, 0, 'Sergeant Flinthammer - On Quest ''It''s Raid Night Every Night'' Taken - Set Data 1 1 At Amberstill Raid Controller');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42169 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42169, 0, 0, 0, 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Reset - Set Event Phase 1'),
(42169, 0, 1, 0, 38, 1, 100, 0, 1, 1, 0, 0, 0, 80, 4216900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Data Set 1 1 - Run Script (Phase 1)'),
(42169, 0, 2, 0, 10, 1, 100, 0, 1, 40, 1000, 1000, 1, 80, 4216900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Player In Sight - Run Script (Phase 1)'),
(42169, 0, 3, 0, 38, 2, 100, 0, 2, 2, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Data Set 2 2 (Raider Died) - Count'),
(42169, 0, 4, 0, 77, 2, 100, 0, 1, 4, 0, 0, 0, 80, 4216901, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Fourth Raider Dead - Run Script'),
(42169, 0, 5, 0, 59, 2, 100, 0, 1, 0, 0, 0, 0, 80, 4216902, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Timed Event Triggered - Run Script (Raid Failed)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=42169 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 42169, 0, 0, 9, 0, 25932, 0, 0, 0, 0, 0, '', 'Amberstill Raid Controller - only for a player with quest ''It''s Raid Night Every Night''');
-- The credit spell of the raid controller reaches everybody within 50 yards
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=77792 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 77792, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Credit for the defence of Amberstill Ranch - players only');
DELETE FROM `creature_summon_groups` WHERE `summonerId`=42169 AND `summonerType`=0;
INSERT INTO `creature_summon_groups` (`summonerId`, `summonerType`, `groupId`, `entry`, `position_x`, `position_y`, `position_z`, `orientation`, `summonType`, `summonTime`) VALUES
(42169, 0, 1, 41603, -5557, -1297, 399.3, 5, 4, 240000),
(42169, 0, 1, 41603, -5560, -1294.5, 399.5, 5, 4, 240000),
(42169, 0, 1, 41603, -5563, -1296, 399.6, 5, 4, 240000),
(42169, 0, 1, 41603, -5566, -1293.5, 400, 5, 4, 240000),
(42169, 0, 1, 41603, -5569, -1297, 400, 5, 4, 240000);
DELETE FROM `waypoints` WHERE `entry` IN (236410, 236411, 236412, 236413, 236414, 236415, 236416, 236417, 236418, 236419);
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `velocity`, `delay`, `smoothTransition`, `point_comment`) VALUES
(236410, 1, -5557, -1297, 399.3, NULL, 0, 0, 0, 'Frostmane Raider 1 sneaks into the stable'),
(236410, 2, -5552, -1312.0, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 1 sneaks into the stable'),
(236410, 3, -5545, -1330.0, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 1 sneaks into the stable'),
(236410, 4, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 1 sneaks into the stable'),
(236410, 5, -5511, -1328, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 1 sneaks into the stable'),
(236411, 1, -5560, -1294.5, 399.5, NULL, 0, 0, 0, 'Frostmane Raider 2 sneaks into the stable'),
(236411, 2, -5552, -1312.6, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 2 sneaks into the stable'),
(236411, 3, -5545, -1330.4, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 2 sneaks into the stable'),
(236411, 4, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 2 sneaks into the stable'),
(236411, 5, -5508, -1331, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 2 sneaks into the stable'),
(236412, 1, -5563, -1296, 399.6, NULL, 0, 0, 0, 'Frostmane Raider 3 sneaks into the stable'),
(236412, 2, -5552, -1313.2, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 3 sneaks into the stable'),
(236412, 3, -5545, -1330.8, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 3 sneaks into the stable'),
(236412, 4, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 3 sneaks into the stable'),
(236412, 5, -5505, -1328, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 3 sneaks into the stable'),
(236413, 1, -5566, -1293.5, 400, NULL, 0, 0, 0, 'Frostmane Raider 4 sneaks into the stable'),
(236413, 2, -5552, -1313.8, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 4 sneaks into the stable'),
(236413, 3, -5545, -1331.2, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 4 sneaks into the stable'),
(236413, 4, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 4 sneaks into the stable'),
(236413, 5, -5502, -1331, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 4 sneaks into the stable'),
(236414, 1, -5569, -1297, 400, NULL, 0, 0, 0, 'Frostmane Raider 5 sneaks into the stable'),
(236414, 2, -5552, -1314.4, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 5 sneaks into the stable'),
(236414, 3, -5545, -1331.6, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 5 sneaks into the stable'),
(236414, 4, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 5 sneaks into the stable'),
(236414, 5, -5499, -1328.5, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 5 sneaks into the stable'),
(236415, 1, -5511, -1328, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 1 rides out of the stable'),
(236415, 2, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 1 rides out of the stable'),
(236415, 3, -5543, -1331, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 1 rides out of the stable'),
(236415, 4, -5555, -1330, 399, NULL, 0, 0, 0, 'Frostmane Raider 1 rides out of the stable'),
(236416, 1, -5508, -1331, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 2 rides out of the stable'),
(236416, 2, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 2 rides out of the stable'),
(236416, 3, -5543, -1331, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 2 rides out of the stable'),
(236416, 4, -5555, -1324, 398.9, NULL, 0, 0, 0, 'Frostmane Raider 2 rides out of the stable'),
(236417, 1, -5505, -1328, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 3 rides out of the stable'),
(236417, 2, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 3 rides out of the stable'),
(236417, 3, -5543, -1331, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 3 rides out of the stable'),
(236417, 4, -5555, -1318, 398.8, NULL, 0, 0, 0, 'Frostmane Raider 3 rides out of the stable'),
(236418, 1, -5502, -1331, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 4 rides out of the stable'),
(236418, 2, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 4 rides out of the stable'),
(236418, 3, -5543, -1331, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 4 rides out of the stable'),
(236418, 4, -5555, -1312, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 4 rides out of the stable'),
(236419, 1, -5499, -1328.5, 397.5, NULL, 0, 0, 0, 'Frostmane Raider 5 rides out of the stable'),
(236419, 2, -5517, -1330, 398.1, NULL, 0, 0, 0, 'Frostmane Raider 5 rides out of the stable'),
(236419, 3, -5543, -1331, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 5 rides out of the stable'),
(236419, 4, -5555, -1306, 398.7, NULL, 0, 0, 0, 'Frostmane Raider 5 rides out of the stable');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41603 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41603, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Just Summoned - Set Flags Immune To Players & Immune To NPC''s'),
(41603, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Just Summoned - Set Reactstate Passive'),
(41603, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 77780, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Just Summoned - Cast ''Frostmane Raider Stealth'''),
(41603, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Just Summoned - Set Event Phase 1'),
(41603, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 113, 236410, 236411, 236412, 236413, 236414, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Just Summoned - Start Closest Waypoint'),
(41603, 0, 5, 6, 40, 1, 100, 0, 5, 0, 0, 0, 0, 54, 240000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Waypoint 5 Reached - Pause Waypoint (Phase 1)'),
(41603, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 3.1, 'Frostmane Raider - On Waypoint 5 Reached - Set Orientation'),
(41603, 0, 7, 8, 38, 0, 100, 0, 1, 1, 0, 0, 0, 55, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 1 1 - Stop Waypoint'),
(41603, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 1 1 - Set Event Phase 2'),
(41603, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 77780, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 1 1 - Remove Aura ''Frostmane Raider Stealth'''),
(41603, 0, 10, 11, 61, 0, 100, 0, 0, 0, 0, 0, 0, 43, 41604, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 1 1 - Mount Amberstill Ram'),
(41603, 0, 11, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 113, 236415, 236416, 236417, 236418, 236419, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 1 1 - Start Closest Waypoint'),
(41603, 0, 12, 0, 39, 2, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Waypoint Started - Set Run On (Phase 2)'),
(41603, 0, 13, 14, 40, 2, 100, 0, 4, 0, 0, 0, 0, 54, 240000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Waypoint 4 Reached - Pause Waypoint (Phase 2)'),
(41603, 0, 14, 15, 61, 0, 100, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0.1, 'Frostmane Raider - On Waypoint 4 Reached - Set Orientation'),
(41603, 0, 15, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 6000, 6000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Waypoint 4 Reached - Create Timed Event'),
(41603, 0, 16, 17, 59, 0, 100, 0, 1, 0, 0, 0, 0, 55, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Timed Event Triggered - Stop Waypoint'),
(41603, 0, 17, 18, 61, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Timed Event Triggered - Set Home Position'),
(41603, 0, 18, 19, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Timed Event Triggered - Remove Flags Immune To Players & Immune To NPC''s'),
(41603, 0, 19, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Timed Event Triggered - Set Reactstate Aggressive'),
(41603, 0, 20, 21, 4, 0, 100, 1, 0, 0, 0, 0, 0, 43, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Aggro - Dismount (No Repeat)'),
(41603, 0, 21, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 41604, 3, 8000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Aggro - Summon Creature ''Amberstill Ram'''),
(41603, 0, 22, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 10, 473110, 42169, 0, 0, 0, 0, 0, 'Frostmane Raider - On Death - Set Data 2 2 At Amberstill Raid Controller'),
(41603, 0, 23, 24, 38, 0, 100, 0, 3, 3, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Set Flags Immune To Players & Immune To NPC''s'),
(41603, 0, 24, 25, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Set Reactstate Passive'),
(41603, 0, 25, 26, 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Disable Evade'),
(41603, 0, 26, 27, 61, 0, 100, 0, 0, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Stop Combat'),
(41603, 0, 27, 28, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Set Run On'),
(41603, 0, 28, 29, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5569, -1297, 400, 0, 'Frostmane Raider - On Data Set 3 3 - Flee'),
(41603, 0, 29, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 5000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Frostmane Raider - On Data Set 3 3 - Despawn After 5 Seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41604 AND `source_type`=0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41604, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Ram - On Just Summoned - Set Run On'),
(41604, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5512, -1330, 397.6, 0, 'Amberstill Ram - On Just Summoned - Run Back To The Stable');
-- The mountaineers near the stable join the fight
DELETE FROM `smart_scripts` WHERE `entryorguid`=41611 AND `source_type`=0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41611, 0, 2, 3, 38, 0, 100, 0, 1, 1, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Mountaineer - On Data Set 1 1 - Set Run On'),
(41611, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 41603, 60, 0, 0, 0, 0, 0, 'Amberstill Mountaineer - On Data Set 1 1 - Attack Frostmane Raider');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4216900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4216900, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Event Phase 2'),
(4216900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 63, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Reset Counter'),
(4216900, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 220000, 220000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Create Timed Event'),
(4216900, 9, 3, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 107, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Summon Creature Group 1'),
(4216900, 9, 4, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 41578, 60, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Sergeant Flinthammer Say Line 0'),
(4216900, 9, 5, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 10, 306761, 41611, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Amberstill Mountaineer Say Line 0'),
(4216900, 9, 6, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 41578, 60, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Sergeant Flinthammer Say Line 1'),
(4216900, 9, 7, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 41578, 60, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Sergeant Flinthammer Say Line 2'),
(4216900, 9, 8, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 10, 306761, 41611, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Amberstill Mountaineer Say Line 1'),
(4216900, 9, 9, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 19, 41578, 60, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Sergeant Flinthammer Say Line 3'),
(4216900, 9, 10, 0, 0, 0, 100, 0, 9000, 9000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 41603, 80, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Data 1 1 At Frostmane Raiders'),
(4216900, 9, 11, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 10, 306761, 41611, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Amberstill Mountaineer Say Line 2'),
(4216900, 9, 12, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 10, 306761, 41611, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Amberstill Mountaineer Say Line 3'),
(4216900, 9, 13, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 41603, 60, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Frostmane Raider Say Line 0'),
(4216900, 9, 14, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 41611, 45, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Data 1 1 At Amberstill Mountaineers');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4216901 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4216901, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 74, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Remove Timed Event'),
(4216901, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 85, 77792, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Self Cast Credit Spell 77792 (Quest ''It''s Raid Night Every Night'')'),
(4216901, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 45, 3, 3, 0, 0, 0, 0, 19, 41603, 80, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Data 3 3 At The Last Frostmane Raider'),
(4216901, 9, 3, 0, 0, 0, 100, 0, 10000, 10000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 11, 41603, 100, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Despawn Frostmane Raiders'),
(4216901, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Event Phase 1');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4216902 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4216902, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 11, 41603, 100, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Despawn Frostmane Raiders'),
(4216902, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Amberstill Raid Controller - On Script - Set Event Phase 1');

-- ################ 26364 Down with Crushcog! ################
-- The option of High Tinker Mekkatorque did nothing. The battle is rebuilt from its texts and spells: walk to the island of Crushcog, four guardians, Crushcog, the cannon on the mark of the player.
-- ESTIMATE: places at the island and times
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42849, 42852, 42839, 42294, 43230, 42353);
-- The credit spell of the battle reaches everybody within 40 yards
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=79931 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 79931, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Credit for the victory over Razlo Crushcog - players only');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42849 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 7, 8);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42849, 0, 0, 1, 62, 0, 100, 0, 11662, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Gossip Option 0 Selected - Close Gossip'),
(42849, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 4284900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Gossip Option 0 Selected - Run Script (Speech)'),
(42849, 0, 2, 0, 34, 0, 100, 0, 8, 1, 0, 0, 0, 80, 4284901, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Point 1 Reached - Run Script (Battle)'),
(42849, 0, 3, 0, 38, 0, 100, 0, 2, 2, 0, 0, 0, 80, 4284902, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Data Set 2 2 (Crushcog Died) - Run Script (Victory)'),
(42849, 0, 4, 0, 75, 3, 100, 0, 0, 42929, 40, 3000, 0, 87, 4284903, 4284904, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - Within 40 Yards Of The Target Mark - Run Random Script (Phases 1 & 2)'),
(42849, 0, 5, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 80, 4284905, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Timed Event Triggered - Run Script (Start Over)'),
(42849, 0, 6, 0, 1, 1, 100, 0, 1000, 1000, 1500, 1500, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42294, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - Out Of Combat - Attack Crushcog''s Guardian (Phase 1)'),
(42849, 0, 7, 0, 38, 0, 100, 0, 3, 3, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Data Set 3 3 (Guardians Dead) - Set Event Phase 2'),
(42849, 0, 8, 0, 1, 2, 100, 0, 1000, 1000, 1500, 1500, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42839, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - Out Of Combat - Attack Razlo Crushcog (Phase 2)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284900, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Remove Npc Flag Gossip'),
(4284900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 300000, 300000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Create Timed Event'),
(4284900, 9, 2, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 0'),
(4284900, 9, 3, 0, 0, 0, 100, 0, 8000, 8000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 1'),
(4284900, 9, 4, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 2'),
(4284900, 9, 5, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Mountaineer Stonegrind Say Line 0'),
(4284900, 9, 6, 0, 0, 0, 100, 0, 3500, 3500, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Data 1 1 At Mountaineer Stonegrind'),
(4284900, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Run On'),
(4284900, 9, 8, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5264, 121, 393.8, 0, 'High Tinker Mekkatorque - On Script - Move To The Island Of Crushcog');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284901 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284901, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Home Position'),
(4284901, 9, 1, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 42839, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Razlo Crushcog Say Line 0'),
(4284901, 9, 2, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 42839, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Razlo Crushcog Say Line 1'),
(4284901, 9, 3, 0, 0, 0, 100, 0, 1500, 1500, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 42839, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Data 1 1 At Razlo Crushcog'),
(4284901, 9, 4, 0, 0, 0, 100, 0, 4500, 4500, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Event Phase 1'),
(4284901, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Data 2 2 At Mountaineer Stonegrind');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284902 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284902, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 74, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Remove Timed Event'),
(4284902, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 85, 79931, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Self Cast Credit Spell 79931 (Quest ''Down with Crushcog!'')'),
(4284902, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Set Event Phase 0'),
(4284902, 9, 3, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 3'),
(4284902, 9, 4, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Mountaineer Stonegrind Say Line 1'),
(4284902, 9, 5, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 4'),
(4284902, 9, 6, 0, 0, 0, 100, 0, 10000, 10000, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 42839, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Razlo Crushcog, Respawn After 5 Seconds'),
(4284902, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 42294, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Crushcog''s Guardians, Respawn After 5 Seconds'),
(4284902, 9, 8, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 43230, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Crushcog Technicians, Respawn After 5 Seconds'),
(4284902, 9, 9, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 133, 0, 305283, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284902, 9, 10, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305296, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284902, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305297, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284902, 9, 12, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305298, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284902, 9, 13, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305290, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284902, 9, 14, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305291, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284902, 9, 15, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305292, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284902, 9, 16, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305293, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284902, 9, 17, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Mountaineer Stonegrind, Respawn After 5 Seconds'),
(4284902, 9, 18, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn, Respawn After 5 Seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284903 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284903, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 5'),
(4284903, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 80098, 0, 0, 0, 0, 0, 19, 42929, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Cast ''Mekkatorque-Cannon'''),
(4284903, 9, 2, 0, 0, 0, 100, 0, 2400, 2400, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 42929, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn The Target Mark');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284904 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284904, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Say Line 7'),
(4284904, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 80110, 0, 0, 0, 0, 0, 19, 42929, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Cast ''Mekkatorque-Missiles'''),
(4284904, 9, 2, 0, 0, 0, 100, 0, 2400, 2400, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 19, 42929, 60, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn The Target Mark');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4284905 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4284905, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 42839, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Razlo Crushcog, Respawn After 5 Seconds'),
(4284905, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 42294, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Crushcog''s Guardians, Respawn After 5 Seconds'),
(4284905, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 11, 43230, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Crushcog Technicians, Respawn After 5 Seconds'),
(4284905, 9, 3, 0, 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 133, 0, 305283, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284905, 9, 4, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305296, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284905, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305297, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284905, 9, 6, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305298, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog''s Guardian'),
(4284905, 9, 7, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305290, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284905, 9, 8, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305291, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284905, 9, 9, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305292, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284905, 9, 10, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 133, 0, 305293, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Respawn Crushcog Technician'),
(4284905, 9, 11, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn Mountaineer Stonegrind, Respawn After 5 Seconds'),
(4284905, 9, 12, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'High Tinker Mekkatorque - On Script - Despawn, Respawn After 5 Seconds');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42852 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42852, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - On Data Set 1 1 - Set Run On'),
(42852, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 8, 0, 0, 0, -5266, 125, 393.6, 0, 'Mountaineer Stonegrind - On Data Set 1 1 - Move To The Island Of Crushcog'),
(42852, 0, 2, 0, 34, 0, 100, 0, 8, 1, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - On Point 1 Reached - Set Home Position'),
(42852, 0, 3, 0, 38, 0, 100, 0, 2, 2, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - On Data Set 2 2 - Set Event Phase 1'),
(42852, 0, 4, 0, 38, 0, 100, 0, 3, 3, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - On Data Set 3 3 - Set Event Phase 2'),
(42852, 0, 5, 0, 1, 1, 100, 0, 1000, 1000, 1500, 1500, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42294, 60, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - Out Of Combat - Attack Crushcog''s Guardian (Phase 1)'),
(42852, 0, 6, 0, 1, 2, 100, 0, 1000, 1000, 1500, 1500, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42839, 60, 0, 0, 0, 0, 0, 'Mountaineer Stonegrind - Out Of Combat - Attack Razlo Crushcog (Phase 2)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42839 AND `source_type`=0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42839, 0, 0, 0, 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 4283900, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Data Set 1 1 - Run Script (Guardians)'),
(42839, 0, 1, 0, 38, 0, 100, 0, 3, 3, 0, 0, 0, 63, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Data Set 3 3 (Guardian Died) - Count'),
(42839, 0, 2, 0, 77, 0, 100, 0, 1, 4, 0, 0, 0, 80, 4283901, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Fourth Guardian Dead - Run Script (Attack)'),
(42839, 0, 3, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 19, 42849, 100, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Death - Set Data 2 2 At High Tinker Mekkatorque');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4283900 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4283900, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 63, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Reset Counter'),
(4283900, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 43230, 40, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Set Data 1 1 At Crushcog Technicians'),
(4283900, 9, 2, 0, 0, 0, 100, 0, 2500, 2500, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 42294, 40, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Set Data 1 1 At Crushcog''s Guardians');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4283901 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4283901, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Say Line 2'),
(4283901, 9, 1, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 19, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Remove Flags Immune To Players & Immune To NPC''s'),
(4283901, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Set Reactstate Aggressive'),
(4283901, 9, 3, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42849, 100, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Attack High Tinker Mekkatorque'),
(4283901, 9, 4, 0, 0, 0, 100, 0, 500, 500, 0, 0, 0, 45, 3, 3, 0, 0, 0, 0, 19, 42852, 100, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Set Data 3 3 At Mountaineer Stonegrind'),
(4283901, 9, 5, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 3, 0, 0, 0, 0, 19, 42849, 100, 0, 0, 0, 0, 0, 'Razlo Crushcog - On Script - Set Data 3 3 At High Tinker Mekkatorque');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43230 AND `source_type`=0 AND `id` IN (1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43230, 0, 1, 2, 38, 0, 100, 0, 1, 1, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog Technician - On Data Set 1 1 - Set Run On'),
(43230, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 69, 1, 0, 0, 0, 0, 0, 19, 42294, 40, 0, 0, 0, 0, 0, 'Crushcog Technician - On Data Set 1 1 - Run To A Guardian'),
(43230, 0, 3, 0, 34, 0, 100, 0, 8, 1, 0, 0, 0, 41, 200, 300, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog Technician - On Point 1 Reached - Despawn (Sits In The Guardian)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42294 AND `source_type`=0 AND `id` IN (0, 1, 2, 3, 5, 6, 7, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42294, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 28, 16245, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Data Set 1 1 - Remove Aura ''Freeze Anim'''),
(42294, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 33555200, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Data Set 1 1 - Remove Flags Immune To Players & Immune To NPC''s & Not Selectable'),
(42294, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Data Set 1 1 - Set Reactstate Aggressive'),
(42294, 0, 3, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42849, 100, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Data Set 1 1 - Attack High Tinker Mekkatorque'),
(42294, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Data Set 1 1 - Set Event Phase 1'),
(42294, 0, 6, 7, 1, 1, 100, 0, 2000, 2000, 3000, 3000, 0, 28, 16245, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - Out Of Combat - Remove Aura ''Freeze Anim'' (Phase 1)'),
(42294, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 42849, 100, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - Out Of Combat - Attack High Tinker Mekkatorque'),
(42294, 0, 4, 0, 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 3, 3, 0, 0, 0, 0, 19, 42839, 100, 0, 0, 0, 0, 0, 'Crushcog''s Guardian - On Death - Set Data 3 3 At Razlo Crushcog');
-- Jarvi Shadowstep tells the village about the victory
DELETE FROM `creature_text` WHERE `CreatureID`=42353 AND `GroupID` IN (0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42353, 0, 0, '$n, along with High Tinker Mekkatorque and Mountaineer Stonegrind, has defeated Razlo Crushcog!', 14, 0, 100, 0, 0, 0, 42801, 0, 'Jarvi Shadowstep - Crushcog defeated');
DELETE FROM `smart_scripts` WHERE `entryorguid`=42353 AND `source_type`=0 AND `id` IN (0);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42353, 0, 0, 0, 20, 0, 100, 0, 26364, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Jarvi Shadowstep - On Quest ''Down with Crushcog!'' Rewarded - Say Line 0');
